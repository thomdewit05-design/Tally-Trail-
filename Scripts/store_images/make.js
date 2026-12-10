// Builds the App Store pictures from the raw simulator screenshots.
//   npm install            (once, for the fonts)
//   node make.js [language ...]
// Reads  AppStore/screenshots/raw/{iphone,ipad}/<language>-<screen>.png
// Writes AppStore/screenshots/<language>/...
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const root = path.resolve(__dirname, '../..');
const raw = path.join(root, 'AppStore/screenshots/raw');
const out = path.join(root, 'AppStore/screenshots');
const captions = JSON.parse(fs.readFileSync(path.join(__dirname, 'captions.json'), 'utf8'));
const icon = path.join(root, 'TallyTrail/Assets.xcassets/AppIcon.appiconset/icon-1024.png');
const screens = ['board', 'home', 'hard', 'win', 'archive'];
const devices = {
  iphone: { width: 1206, height: 2622, top: 500, bottom: 110, bezel: 22, radius: 150, font: 104 },
  ipad: { width: 2064, height: 2752, top: 430, bottom: 110, bezel: 26, radius: 90, font: 124 }
};
const fonts = {
  ja: 'noto-sans-jp', ko: 'noto-sans-kr', 'zh-Hans': 'noto-sans-sc', 'zh-Hant': 'noto-sans-tc',
  hi: 'noto-sans-devanagari', ar: 'noto-sans-arabic'
};
const families = {
  ja: 'Noto Sans JP', ko: 'Noto Sans KR', 'zh-Hans': 'Noto Sans SC', 'zh-Hant': 'Noto Sans TC',
  hi: 'Noto Sans Devanagari', ar: 'Noto Sans Arabic'
};
const url = file => 'file://' + file;

function head(language, width, height) {
  const font = fonts[language];
  const link = font
    ? `<link rel="stylesheet" href="${url(path.join(__dirname, 'node_modules/@fontsource', font, '800.css'))}">`
    : '';
  const family = families[language] ? `'${families[language]}', ` : '';
  return `<!DOCTYPE html><html lang="${language}" dir="${language === 'ar' ? 'rtl' : 'ltr'}"><head><meta charset="utf-8">${link}<style>
    * { margin: 0; box-sizing: border-box; }
    body { width: ${width}px; height: ${height}px; overflow: hidden; position: relative;
      background: linear-gradient(165deg, #0d7f94 0%, #0a6f82 45%, #07505f 100%);
      font-family: ${family}'Inter Display', 'Inter', sans-serif; font-weight: 800; color: #fff; }
    .caption { text-align: center; text-wrap: balance; line-height: 1.14; letter-spacing: -0.01em; }
    .device { background: #0b1f24; box-shadow: 0 30px 80px rgba(0, 0, 0, 0.35); overflow: hidden; }
    .device img { display: block; width: 100%; }
    .accent { color: #ffbf3c; }
  </style></head>`;
}

function screenshotPage(language, kind, screen) {
  const d = devices[kind];
  const file = path.join(raw, kind, `${language}-${screen}.png`);
  const frameHeight = d.height - d.top - d.bottom;
  return `${head(language, d.width, d.height)}<body>
    <div class="caption" id="caption" style="position:absolute; left:${d.width * 0.07}px; right:${d.width * 0.07}px; top:0; height:${d.top}px;
      display:flex; align-items:center; justify-content:center; font-size:${d.font}px; padding-top:${d.top * 0.12}px;"><span style="display:block">${captions[language][screen]}</span></div>
    <div class="device" id="device" style="position:absolute; top:${d.top}px; height:${frameHeight}px; left:50%; transform:translateX(-50%);
      padding:${d.bezel}px; border-radius:${d.radius}px;">
      <img src="${url(file)}" style="height:${frameHeight - 2 * d.bezel}px; width:auto; border-radius:${d.radius - d.bezel}px;">
    </div></body></html>`;
}

function phone(language, screen, height, extra = '') {
  const file = path.join(raw, 'iphone', `${language}-${screen}.png`);
  const bezel = Math.round(height * 0.011);
  const radius = Math.round(height * 0.075);
  return `<div class="device" style="padding:${bezel}px; border-radius:${radius}px; ${extra}">
    <img src="${url(file)}" style="height:${height - 2 * bezel}px; width:auto; border-radius:${radius - bezel}px;"></div>`;
}

function brand(language, size) {
  return `<div style="display:flex; align-items:center; gap:${size * 0.35}px; direction:ltr;">
      <img src="${url(icon)}" style="width:${size}px; height:${size}px; border-radius:${size * 0.225}px; box-shadow:0 10px 40px rgba(0,0,0,.3);">
      <div style="font-family:'Inter Display'; font-size:${size * 0.62}px; letter-spacing:-0.02em;">Tally Trail</div>
    </div>`;
}

// Wide header: everything that matters sits in the middle of the picture,
// because the store may crop the sides on narrow screens.
function headerPage(language) {
  const [w, h] = [3840, 1646];
  return `${head(language, w, h)}<body>
    <div style="position:absolute; inset:0; display:flex; align-items:center; justify-content:center; gap:150px;">
      <div style="width:1250px; display:flex; flex-direction:column; gap:70px; align-items:flex-start;">
        ${brand(language, 250)}
        <div class="caption accent" id="caption" style="text-align:start; font-size:150px; width:100%;"><span style="display:block">${captions[language].tagline}</span></div>
      </div>
      <div style="display:flex; gap:70px; align-self:flex-start; margin-top:150px; direction:ltr;">
        ${phone(language, 'board', 1900)}
        ${phone(language, 'home', 1900, 'margin-top:160px;')}
      </div>
    </div></body></html>`;
}

function searchPage(language) {
  const [w, h] = [3840, 2560];
  return `${head(language, w, h)}<body>
    <div style="position:absolute; inset:0; display:flex; flex-direction:column; align-items:center;">
      <div style="height:760px; display:flex; flex-direction:column; align-items:center; justify-content:center; gap:60px; padding-top:60px;">
        ${brand(language, 210)}
        <div class="caption accent" id="caption" style="font-size:150px; max-width:3000px;"><span style="display:block">${captions[language].tagline}</span></div>
      </div>
      <div style="display:flex; gap:110px; direction:ltr;">
        ${phone(language, 'board', 1640)}
        ${phone(language, 'home', 1640)}
        ${phone(language, 'win', 1640)}
      </div>
    </div></body></html>`;
}

// Shrinks the caption until it fits its box in at most two lines.
async function fit(page, maxLines) {
  await page.evaluate(async maxLines => {
    await document.fonts.ready;
    await Promise.all([...document.images].map(i => i.decode().catch(() => {})));
    const box = document.getElementById('caption');
    const text = box.querySelector('span');
    let size = parseFloat(getComputedStyle(box).fontSize);
    const lines = () => Math.round(text.offsetHeight / (size * 1.14));
    while ((lines() > maxLines || text.offsetWidth > box.clientWidth + 1) && size > 40) {
      size -= 4;
      box.style.fontSize = size + 'px';
    }
  }, maxLines);
}

(async () => {
  const wanted = process.argv.slice(2);
  const languages = Object.keys(captions).filter(l => wanted.length === 0 || wanted.includes(l));
  const browser = await chromium.launch();
  const tmp = path.join(__dirname, '.page.html');
  const render = async (html, width, height, file, maxLines) => {
    const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 });
    fs.writeFileSync(tmp, html);
    await page.goto(url(tmp));
    await fit(page, maxLines);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    await page.screenshot({ path: file, type: 'png' });
    await page.close();
  };
  for (const language of languages) {
    const folder = path.join(out, language);
    for (const kind of Object.keys(devices)) {
      const d = devices[kind];
      for (const [index, screen] of screens.entries()) {
        if (!fs.existsSync(path.join(raw, kind, `${language}-${screen}.png`))) {
          console.log(`missing ${kind}/${language}-${screen}.png`);
          continue;
        }
        await render(screenshotPage(language, kind, screen), d.width, d.height,
          path.join(folder, `${kind}-${index + 1}-${screen}.png`), 2);
      }
    }
    if (fs.existsSync(path.join(raw, 'iphone', `${language}-board.png`))) {
      await render(headerPage(language), 3840, 1646, path.join(folder, 'header-3840x1646.png'), 2);
      await render(searchPage(language), 3840, 2560, path.join(folder, 'search-results-3840x2560.png'), 1);
    }
    console.log(`done ${language}`);
  }
  fs.rmSync(tmp, { force: true });
  await browser.close();
})();
