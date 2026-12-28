// Makes a riddle video and its cover from an episode file.
//   node make.js episode-1.json            writes episode-1.mp4 and episode-1-cover.png
//   node make.js episode-1.json 2.5 8.2    writes only stills at those seconds, to the folder in $STILLS
const fs = require('fs');
const path = require('path');
const { spawn, execFileSync } = require('child_process');
const os = require('os');
const { once } = require('events');
const { chromium } = require('playwright');

const FPS = 60;
const [file, ...stills] = process.argv.slice(2);
const episode = JSON.parse(fs.readFileSync(file, 'utf8'));
const base = path.join(__dirname, path.basename(file, '.json'));
const icon = 'data:image/png;base64,' + fs.readFileSync(
  path.join(__dirname, '../../TallyTrail/Assets.xcassets/AppIcon.appiconset/icon-1024.png'), 'base64');

const WORKERS = 4;

async function open() {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  await page.setContent('<canvas></canvas>');
  // Later scripts reuse the functions of earlier ones and replace those with the same name.
  for (const script of [episode.scene || 'scene.js'].flat()) await page.addScriptTag({ path: path.join(__dirname, script) });
  const seconds = await page.evaluate(([e, i]) => window.setup(e, i), [episode, icon]);
  const picture = async (kind, t) => Buffer.from(await page.evaluate(([k, x]) => window[k](x), [kind, t]), 'base64');
  return { browser, seconds, picture };
}

(async () => {
  const pages = await Promise.all(Array.from({ length: stills.length ? 1 : WORKERS }, open));
  if (stills.length) {
    for (const t of stills) fs.writeFileSync(path.join(process.env.STILLS || '.', `still-${t}.png`), await pages[0].picture('still', Number(t)));
  } else {
    fs.writeFileSync(`${base}-cover.png`, await pages[0].picture('still', episode.cover ?? 1.5));
    // Sound made for this episode, or silence.
    let sound = ['-f', 'lavfi', '-i', 'anullsrc=channel_layout=stereo:sample_rate=48000'];
    if (episode.sound) {
      const wav = path.join(os.tmpdir(), `${path.basename(base)}-${process.pid}.wav`);
      execFileSync('python3', [path.join(__dirname, episode.sound), file, wav], { stdio: 'inherit' });
      sound = ['-i', wav];
    }
    const ffmpeg = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-c:v', 'mjpeg', '-framerate', String(FPS), '-i', '-', ...sound, '-shortest',
      '-vf', 'scale=in_color_matrix=bt601:in_range=pc:out_color_matrix=bt709:out_range=tv,format=yuv420p', '-c:v', 'libx264', '-preset', 'medium', '-crf', '18', '-profile:v', 'high',
      '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv',
      '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', `${base}.mp4`], { stdio: ['pipe', 'inherit', 'inherit'] });
    const count = Math.round(pages[0].seconds * FPS);
    for (let n = 0; n < count; n += WORKERS) {
      const batch = await Promise.all(pages.filter((_, i) => n + i < count).map((p, i) => p.picture('frame', (n + i) / FPS)));
      for (const picture of batch) if (!ffmpeg.stdin.write(picture)) await once(ffmpeg.stdin, 'drain');
    }
    ffmpeg.stdin.end();
    const [code] = await once(ffmpeg, 'close');
    if (code) throw new Error(`ffmpeg stopped with code ${code}`);
  }
  await Promise.all(pages.map(p => p.browser.close()));
})().catch(e => { console.error(e); process.exit(1); });
