// Makes a riddle video and its cover from an episode file.
//   node make.js episode-1.json            writes episode-1.mp4 and episode-1-cover.png
//   node make.js episode-1.json 2.5 8.2    writes only stills at those seconds, to the folder in $STILLS
const fs = require('fs');
const path = require('path');
const { spawn } = require('child_process');
const { once } = require('events');
const { chromium } = require('playwright');

const FPS = 60;
const [file, ...stills] = process.argv.slice(2);
const episode = JSON.parse(fs.readFileSync(file, 'utf8'));
const base = path.join(__dirname, path.basename(file, '.json'));
const icon = 'data:image/png;base64,' + fs.readFileSync(
  path.join(__dirname, '../../TallyTrail/Assets.xcassets/AppIcon.appiconset/icon-1024.png'), 'base64');

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  await page.setContent('<canvas></canvas>');
  await page.addScriptTag({ path: path.join(__dirname, 'scene.js') });
  const seconds = await page.evaluate(([e, i]) => window.setup(e, i), [episode, icon]);
  const still = async (t, to) => fs.writeFileSync(to, Buffer.from(await page.evaluate(x => window.still(x), t), 'base64'));
  if (stills.length) {
    for (const t of stills) await still(Number(t), path.join(process.env.STILLS || '.', `still-${t}.png`));
  } else {
    await still(1.5, `${base}-cover.png`);
    const ffmpeg = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-c:v', 'mjpeg', '-framerate', String(FPS), '-i', '-',
      '-f', 'lavfi', '-i', 'anullsrc=channel_layout=stereo:sample_rate=48000', '-shortest',
      '-vf', 'scale=in_color_matrix=bt601:in_range=pc:out_color_matrix=bt709:out_range=tv,format=yuv420p', '-c:v', 'libx264', '-preset', 'slow', '-crf', '17', '-profile:v', 'high',
      '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv',
      '-c:a', 'aac', '-b:a', '128k', '-movflags', '+faststart', `${base}.mp4`], { stdio: ['pipe', 'inherit', 'inherit'] });
    for (let n = 0; n < Math.round(seconds * FPS); n++) {
      const picture = Buffer.from(await page.evaluate(x => window.frame(x), n / FPS), 'base64');
      if (!ffmpeg.stdin.write(picture)) await once(ffmpeg.stdin, 'drain');
    }
    ffmpeg.stdin.end();
    const [code] = await once(ffmpeg, 'close');
    if (code) throw new Error(`ffmpeg stopped with code ${code}`);
  }
  await browser.close();
})().catch(e => { console.error(e); process.exit(1); });
