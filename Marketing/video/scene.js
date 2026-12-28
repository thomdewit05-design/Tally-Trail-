// Draws the riddle video. render(t) paints the picture at t seconds and
// depends on nothing else, so every frame can be made exactly.
const W = 1080, H = 1920;
const TEAL = '#0a6f82', TILE = '#f2f2f7', INK = '#0b1114', GOLD = '#ffbf3c';
const T = { rule: 1.6, search: 3.2, answer: 7.2, clear: 10.1, solved: 11.5, end: 12.9, total: 15.4 };
const PANEL = { x: 120, y: 470, w: 840, h: 1040 };
const FONT = "'Inter Display', 'Inter', sans-serif";
let ctx, ep, icon;

const clamp = v => Math.max(0, Math.min(1, v));
const span = (t, from, length) => clamp((t - from) / length);
const ease = v => 1 - Math.pow(1 - v, 3);
const pop = v => v <= 0 ? 0 : v >= 1 ? 1 : 1 + 2.2 * Math.pow(v - 1, 3) + 1.2 * Math.pow(v - 1, 2);
const sum = cells => cells.reduce((s, c) => s + ep.digits[c], 0);

const GAP = 20, BOARD = 760, BX = PANEL.x + (PANEL.w - BOARD) / 2, BY = PANEL.y + PANEL.h - BOARD - 34;
const tileSize = () => (BOARD - GAP * (ep.size - 1)) / ep.size;
function centre(cell) {
  const s = tileSize();
  return [BX + (cell % ep.size) * (s + GAP) + s / 2, BY + Math.floor(cell / ep.size) * (s + GAP) + s / 2];
}

function box(x, y, w, h, r, fill, stroke, line) {
  ctx.beginPath();
  ctx.roundRect(x, y, w, h, r);
  if (fill) { ctx.fillStyle = fill; ctx.fill(); }
  if (stroke) { ctx.strokeStyle = stroke; ctx.lineWidth = line; ctx.stroke(); }
}

function label(text, x, y, size, colour, { weight = 800, alpha = 1, scale = 1, max = 900 } = {}) {
  if (alpha <= 0) return;
  ctx.save();
  ctx.globalAlpha *= alpha;
  ctx.translate(x, y);
  ctx.font = `${weight} ${size}px ${FONT}`;
  const fit = Math.min(1, max / ctx.measureText(text).width);
  ctx.scale(scale * fit, scale * fit);
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillStyle = colour;
  ctx.fillText(text, 0, 0);
  ctx.restore();
}

function star(x, y, r, scale) {
  ctx.save();
  ctx.translate(x, y);
  ctx.scale(scale, scale);
  ctx.beginPath();
  for (let i = 0; i < 10; i++) {
    const a = -Math.PI / 2 + i * Math.PI / 5, d = i % 2 ? r * 0.45 : r;
    ctx.lineTo(Math.cos(a) * d, Math.sin(a) * d);
  }
  ctx.closePath();
  ctx.lineJoin = 'round';
  ctx.lineWidth = r * 0.16;
  ctx.fillStyle = ctx.strokeStyle = GOLD;
  ctx.fill();
  ctx.stroke();
  ctx.restore();
}

// What is selected, how far the line has come, and what is gone at time t.
function state(t) {
  const s = { path: [], tip: null, touch: 0, gone: new Map(), done: new Set() };
  const trace = (cells, start, step, hold) => {
    const p = (t - start) / step;
    if (p < 0 || t > start + step * (cells.length - 1) + hold) return;
    const last = Math.min(cells.length - 1, Math.floor(p + 0.25));
    s.path = cells.slice(0, last + 1);
    const i = Math.min(cells.length - 2, Math.floor(p)), f = clamp(p - i);
    const k = f * f * (3 - 2 * f), a = centre(cells[i]), b = centre(cells[i + 1]);
    s.tip = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k];
    s.touch = Math.min(span(t, start, 0.15), 1 - span(t, start + step * (cells.length - 1) + hold - 0.2, 0.2));
  };
  trace(ep.demo, T.rule + 0.2, 0.55, 0.65);
  trace(ep.answer, T.answer + 0.3, 0.6, T.clear - T.answer - 0.3 - 1.8);
  [ep.answer, ...ep.rest].forEach((cells, n) => {
    const at = T.clear + (n ? 0.1 + n * 0.24 : 0);
    if (n && t >= at - 0.2 && t < at) s.path = cells;
    if (t >= at) {
      s.done.add(sum(cells));
      cells.forEach((c, i) => s.gone.set(c, ease(span(t, at + i * 0.03, 0.22))));
    }
  });
  return s;
}

function board(t, s) {
  const size = tileSize();
  if (s.path.length > 1) {
    ctx.beginPath();
    s.path.forEach(c => ctx.lineTo(...centre(c)));
    ctx.strokeStyle = TEAL;
    ctx.lineWidth = size * 0.34;
    ctx.lineCap = ctx.lineJoin = 'round';
    ctx.stroke();
  }
  ep.digits.forEach((digit, c) => {
    const gone = s.gone.get(c) || 0;
    if (gone >= 1) return;
    const on = s.path.includes(c), [x, y] = centre(c);
    ctx.save();
    ctx.globalAlpha *= 1 - gone;
    ctx.translate(x, y);
    const k = (1 - 0.8 * gone) * (on ? 1.05 : 1);
    ctx.scale(k, k);
    const line = on ? size * 0.05 : 0;
    box(-size / 2 + line / 2, -size / 2 + line / 2, size - line, size - line, size * 0.22,
      on || gone ? TEAL : TILE, on ? INK : null, line);
    label(String(digit), 0, size * 0.02, size * 0.54, on || gone ? '#fff' : INK, { weight: 700 });
    ctx.restore();
  });
  if (s.tip && s.touch > 0) {
    ctx.save();
    ctx.globalAlpha *= s.touch;
    ctx.beginPath();
    ctx.arc(s.tip[0] + 34, s.tip[1] + 74, 40, 0, 7);
    ctx.fillStyle = 'rgba(255,191,60,0.88)';
    ctx.shadowColor = 'rgba(0,0,0,0.35)';
    ctx.shadowBlur = 24;
    ctx.fill();
    ctx.shadowBlur = 0;
    ctx.lineWidth = 6;
    ctx.strokeStyle = '#fff';
    ctx.stroke();
    ctx.restore();
  }
}

function targets(t, s) {
  const n = ep.targets.length, w = 124, h = 92, gap = 22, left = W / 2 - (n * w + (n - 1) * gap) / 2;
  ep.targets.forEach((value, i) => {
    const x = left + i * (w + gap) + w / 2, y = PANEL.y + 80;
    const main = value === ep.target, done = s.done.has(value);
    const beat = main && !done ? 1 + 0.1 * Math.sin(Math.PI * span(t, 0.35, 0.4)) + 0.1 * Math.sin(Math.PI * span(t, 0.9, 0.4)) : 1;
    ctx.save();
    ctx.translate(x, y);
    ctx.scale(beat, beat);
    ctx.globalAlpha *= done ? 0.35 : 1;
    box(-w / 2, -h / 2, w, h, 24, main && !done ? TEAL : '#fff', main ? TEAL : '#c9ccd1', main ? 6 : 3);
    label(String(value), 0, 3, 48, main && !done ? '#fff' : INK);
    if (done) { ctx.fillStyle = INK; ctx.fillRect(-36, 0, 72, 5); }
    ctx.restore();
  });
}

function middle(t, s) {
  const y = PANEL.y + 184;
  if (t >= T.search && t < T.answer) {
    const left = T.answer - t, part = left / (T.answer - T.search);
    ctx.lineWidth = 11;
    ctx.lineCap = 'round';
    ctx.strokeStyle = '#e4e6ea';
    ctx.beginPath(); ctx.arc(W / 2, y, 44, 0, 7); ctx.stroke();
    ctx.strokeStyle = GOLD;
    ctx.beginPath(); ctx.arc(W / 2, y, 44, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * part); ctx.stroke();
    label(String(Math.ceil(left)), W / 2, y + 3, 50, INK);
  } else if (s.path.length && t < T.clear) {
    const total = sum(s.path), hit = total === ep.target;
    label(String(total), hit ? W / 2 - 38 : W / 2, y, 92, INK);
    if (hit) {
      ctx.beginPath(); ctx.arc(W / 2 + 58, y, 30, 0, 7); ctx.fillStyle = TEAL; ctx.fill();
      ctx.beginPath(); ctx.moveTo(W / 2 + 44, y + 1); ctx.lineTo(W / 2 + 54, y + 12); ctx.lineTo(W / 2 + 73, y - 11);
      ctx.strokeStyle = '#fff'; ctx.lineWidth = 7; ctx.lineCap = ctx.lineJoin = 'round'; ctx.stroke();
    }
  }
}

function headline(t) {
  const lines = [[0, T.search, ep.text.hook, '#fff', 116], [T.search, T.answer, ep.text.search, '#fff', 96],
    [T.answer, T.solved, ep.text.answer, '#fff', 104], [T.solved, T.end, ep.text.solved, GOLD, 128]];
  for (const [from, to, text, colour, size] of lines) {
    if (t < from || t >= to) continue;
    const p = from === 0 ? 1 : span(t, from, 0.28);
    label(text, W / 2, 335, size, colour, { alpha: Math.min(1, p * 2), scale: 0.8 + 0.2 * pop(p), max: 900 });
  }
  if (t >= T.rule && t < T.search) {
    label(ep.text.rule, W / 2, 425, 50, GOLD, { weight: 700, alpha: span(t, T.rule, 0.2) });
  }
}

function render(t) {
  const g = ctx.createLinearGradient(0, 0, 300, H);
  g.addColorStop(0, '#0d7f94'); g.addColorStop(0.45, TEAL); g.addColorStop(1, '#07505f');
  ctx.globalAlpha = 1;
  ctx.fillStyle = g;
  ctx.fillRect(0, 0, W, H);

  const leave = ease(span(t, T.end, 0.35));
  if (leave < 1) {
    const s = state(t);
    ctx.save();
    ctx.globalAlpha = 1 - leave;
    ctx.translate(0, -120 * leave);
    headline(t);
    ctx.save();
    ctx.shadowColor = 'rgba(0,0,0,0.3)'; ctx.shadowBlur = 60; ctx.shadowOffsetY = 20;
    box(PANEL.x, PANEL.y, PANEL.w, PANEL.h, 64, '#fff');
    ctx.restore();
    targets(t, s);
    middle(t, s);
    board(t, s);
    if (t >= T.solved) {
      [-1, 0, 1].forEach((n, i) => star(W / 2 + n * 210, BY + BOARD / 2 - (n ? 0 : 30), 92, pop(span(t, T.solved + i * 0.16, 0.35))));
    }
    ctx.restore();
  }

  if (t >= T.end) {
    const p = span(t, T.end + 0.1, 0.45), k = 0.7 + 0.3 * pop(p), side = 380 * k;
    ctx.save();
    ctx.globalAlpha = clamp(p * 2);
    ctx.shadowColor = 'rgba(0,0,0,0.4)'; ctx.shadowBlur = 70; ctx.shadowOffsetY = 24;
    box(W / 2 - side / 2, 700 - side / 2, side, side, side * 0.225, TEAL);
    ctx.shadowColor = 'transparent';
    ctx.beginPath(); ctx.roundRect(W / 2 - side / 2, 700 - side / 2, side, side, side * 0.225); ctx.clip();
    ctx.drawImage(icon, W / 2 - side / 2, 700 - side / 2, side, side);
    ctx.restore();
    label(ep.text.name, W / 2, 1010, 136, '#fff', { alpha: span(t, T.end + 0.3, 0.25) });
    label(ep.text.pitch, W / 2, 1125, 56, '#d5eef2', { weight: 600, alpha: span(t, T.end + 0.5, 0.25), max: 860 });
    const c = span(t, T.end + 0.7, 0.3);
    if (c > 0) {
      ctx.save();
      ctx.globalAlpha = c;
      box(W / 2 - 350, 1230, 700, 130, 65, GOLD);
      label(ep.text.call, W / 2, 1297, 58, INK, { max: 620 });
      ctx.restore();
    }
  }
}

window.setup = async (episode, iconUrl) => {
  ep = episode;
  const canvas = document.querySelector('canvas');
  canvas.width = W; canvas.height = H;
  ctx = canvas.getContext('2d');
  icon = new Image();
  icon.src = iconUrl;
  await icon.decode();
  return T.total;
};
window.frame = t => { render(t); return document.querySelector('canvas').toDataURL('image/jpeg', 0.97).split(',')[1]; };
window.still = t => { render(t); return document.querySelector('canvas').toDataURL('image/png').split(',')[1]; };
