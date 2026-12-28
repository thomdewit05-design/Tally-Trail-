// "Don't leave me behind": the digits are alive. Every picture depends only
// on the time t, so frames can be made in any order.
const W = 1080, H = 1920, S = 232, GAP = 34, INK = '#10242b', GOLD = '#ffbf3c';
const FONT = "'Inter Display', 'Inter', sans-serif";
const COLOURS = { 1: '#ffc83d', 2: '#8fe0c9', 3: '#ff9eb5', 4: '#9fd0ff', 5: '#c6b4ff', 6: '#7fd3dc', 7: '#ffb27a', 8: '#b9e27c', 9: '#ff7f6b' };
let ctx, ep, icon, T, SIDE, BX, BY, moves;

const clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v));
const span = (t, from, length) => clamp((t - from) / length);
const smooth = v => v * v * (3 - 2 * v);
const out = v => 1 - Math.pow(1 - v, 3);
const mix = (a, b, k) => a + (b - a) * k;
const back = v => v <= 0 ? 0 : v >= 1 ? 1 : 1 + 2.7 * Math.pow(v - 1, 3) + 1.7 * Math.pow(v - 1, 2);
const spring = (t, at, size = 1) => t < at ? 0 : size * Math.exp(-7 * (t - at)) * Math.sin(24 * (t - at));
const hash = n => { const v = Math.sin(n * 127.1 + 11.7) * 43758.5453; return v - Math.floor(v); };
const at = c => [BX + (c % ep.size) * (S + GAP) + S / 2, BY + Math.floor(c / ep.size) * (S + GAP) + S / 2];

// ---------- What happens when ----------

let lonely = t => t < T.rewind1[0] ? 1 : t < T.sad ? 1 - smooth(span(t, T.rewind1[0], 0.7)) :
  t < T.rewind2[0] ? smooth(span(t, T.sad, 0.6)) : 1 - smooth(span(t, T.rewind2[0], 0.6));
let rewinding = t => [T.rewind1, T.rewind2].some(([a, b]) => t >= a && t < b);
const wrongMoveOf = c => ep.wrong.find(m => m.cells.includes(c));

// 0 = standing on the board, 1 = jumped off it.
function away(c, t) {
  const n = c * 0.045;
  if (t < T.rewind1[1]) return wrongMoveOf(c) ? 1 - span(t, T.rewind1[0] + 0.05 + n, 0.45) : 0;
  const list = t < T.rewind2[0] ? ep.wrong : t < T.rewind2[1] ? null : ep.right;
  if (!list) return wrongMoveOf(c) ? 1 - span(t, T.rewind2[0] + n, 0.38) : 0;
  const m = list.find(x => x.cells.includes(c));
  return m && m.clear !== null ? span(t, m.clear + m.cells.indexOf(c) * 0.05, 0.5) : 0;
}

function reached(m, t) {
  if (t < m.start || (m.clear !== null && t >= m.clear)) return 0;
  const n = Math.floor((t - m.start) / m.step + 0.2) + 1;
  return Math.min(n, m.clear === null ? m.cells.length - 1 : m.cells.length);
}
const current = t => moves.find(m => reached(m, t) > 0);

function hand(t) {
  const keys = [];
  for (const m of moves) {
    if (m === moves[0] || m === moves[2]) keys.push([m.start - 0.5, [1010, 1720]]);
    m.cells.forEach((c, i) => {
      if (m.clear === null && i === m.cells.length - 1) return;
      keys.push([m.start + i * m.step, at(c)]);
    });
    const last = m.cells[m.cells.length - 1];
    if (m.clear !== null) keys.push([m.clear, at(last)]);
    if (m === moves[1]) keys.push([m.clear + 0.45, [1200, 1750]]);
    if (m.clear === null) {
      const a = at(m.cells[m.cells.length - 2]), b = at(last), stop = m.start + (m.cells.length - 2) * m.step;
      keys.push([stop + 0.25, a], [T.freeze - 0.15, [mix(a[0], b[0], 0.42), a[1]]]);
    }
  }
  if (t < keys[0][0] || (t > moves[1].clear + 0.45 && t < moves[2].start - 0.5)) return null;
  let i = keys.findIndex(k => k[0] > t);
  if (i < 0) return keys[keys.length - 1][1];
  const [t0, p0] = keys[i - 1], [t1, p1] = keys[i], k = smooth(span(t, t0, t1 - t0));
  return [mix(p0[0], p1[0], k), mix(p0[1], p1[1], k)];
}

// ---------- Drawing helpers ----------

function round(x, y, w, h, r, fill, stroke, line) {
  ctx.beginPath(); ctx.roundRect(x, y, w, h, r);
  if (fill) { ctx.fillStyle = fill; ctx.fill(); }
  if (stroke) { ctx.strokeStyle = stroke; ctx.lineWidth = line; ctx.stroke(); }
}
function dot(x, y, rx, ry, fill) { ctx.beginPath(); ctx.ellipse(x, y, Math.max(0, rx), Math.max(0, ry), 0, 0, 7); ctx.fillStyle = fill; ctx.fill(); }
function curve(points, colour, width) {
  ctx.beginPath(); ctx.moveTo(points[0], points[1]);
  if (points.length === 6) ctx.quadraticCurveTo(...points.slice(2)); else ctx.lineTo(points[2], points[3]);
  ctx.strokeStyle = colour; ctx.lineWidth = width; ctx.lineCap = 'round'; ctx.stroke();
}
function shade(hex, k) {
  const n = parseInt(hex.slice(1), 16), to = k < 0 ? 0 : 255, a = Math.abs(k);
  return `rgb(${[16, 8, 0].map(b => Math.round(mix((n >> b) & 255, to, a))).join(',')})`;
}
function words(text, x, y, size, colour, { max = 900, weight = 900, outline = true } = {}) {
  ctx.save();
  ctx.font = `${weight} ${size}px ${FONT}`;
  ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  const lines = text.split('\n'), k = Math.min(1, max / Math.max(...lines.map(l => ctx.measureText(l).width)));
  ctx.translate(x, y); ctx.scale(k, k);
  lines.forEach((line, i) => {
    const ly = (i - (lines.length - 1) / 2) * size * 1.08;
    if (outline) { ctx.lineJoin = 'round'; ctx.lineWidth = size * 0.17; ctx.strokeStyle = 'rgba(5,32,42,0.85)'; ctx.strokeText(line, 0, ly); }
    ctx.fillStyle = colour; ctx.fillText(line, 0, ly);
  });
  ctx.restore();
}

// ---------- A digit with a character ----------
// mood: happy, joy, sad, wow, shout, sleep. peek: one eye open while asleep. look: direction of the eyes, -1..1.

function friend(digit, p) {
  const colour = COLOURS[digit], dark = shade(colour, -0.32), b = S * 0.41;
  ctx.save();
  ctx.translate(p.x, p.y + S * 0.46);
  ctx.globalAlpha *= p.alpha ?? 1;
  if (!p.flying) dot(0, 4, S * 0.36 * (1 - 0.3 * clamp((p.lift || 0) / 60)), 13, 'rgba(0,15,22,0.35)');
  ctx.translate(0, -(p.lift || 0));
  ctx.rotate(p.turn || 0);
  const sq = p.squash || 0;
  ctx.scale(p.scale * (1 + sq), p.scale * (1 - sq));

  // Legs, arms behind the body, body.
  for (const side of [-1, 1]) {
    curve([side * 36, -36, side * (36 + (p.kick || 0) * 14), -6 - (p.kick || 0) * 12], dark, 15);
    dot(side * (43 + (p.kick || 0) * 16), -4 - (p.kick || 0) * 14, 19, 11, dark);
  }
  const mid = -S * 0.48;
  const arm = side => {
    const sx = side * (b - 6), sy = mid + 18, r = p.arms ?? 0;
    let hx = sx + side * 34, hy = sy + 34 - (r + 1) * 46 + (p.wave || 0) * (side > 0 ? 1 : 0.6);
    if (p.reach) { hx = sx + p.reach[0] * 62; hy = sy + p.reach[1] * 62 + (p.wave || 0) * 0.4; }
    curve([sx, sy, (sx + hx) / 2 + side * 14, (sy + hy) / 2 + 12, hx, hy], dark, 16);
    dot(hx, hy, 15, 15, shade(colour, 0.25));
  };
  arm(-1); arm(1);
  const g = ctx.createLinearGradient(0, mid - b, 0, mid + b);
  g.addColorStop(0, shade(colour, 0.28)); g.addColorStop(0.55, colour); g.addColorStop(1, shade(colour, -0.12));
  if (p.held) round(-b - 9, mid - b - 9, 2 * b + 18, 2 * b + 18, 58, '#ffffff');
  if (digit === 1) { curve([0, mid - b + 6, 4, mid - b - 24, 24 + (p.wave || 0) * 0.3, mid - b - 34], dark, 9); dot(28 + (p.wave || 0) * 0.3, mid - b - 36, 13, 9, '#8fe0a0'); }
  if (digit === 3) for (const h of [-22, 0, 22]) curve([h * 0.6, mid - b + 6, h, mid - b - 14, h * 1.5, mid - b - 22], dark, 9);
  round(-b, mid - b, 2 * b, 2 * b, 50, g);
  round(-b + 16, mid - b + 11, 2 * b - 32, 20, 10, 'rgba(255,255,255,0.35)');
  words(String(digit), 0, mid + 55, 82, INK, { weight: 900, outline: false });

  if (p.cap) {
    const top = mid - b, tip = [b + 6 + p.cap * 9, top - 26 + Math.abs(p.cap) * 6];
    ctx.beginPath(); ctx.moveTo(-b * 0.8, top + 12); ctx.quadraticCurveTo(-b * 0.3, top - 104, tip[0], tip[1]);
    ctx.quadraticCurveTo(b * 0.45, top - 30, b * 0.8, top + 12); ctx.closePath(); ctx.fillStyle = '#5b5fc7'; ctx.fill();
    dot(-20, top - 26, 8, 8, GOLD); dot(26, top - 20, 7, 7, GOLD); dot(8, top - 50, 6, 6, GOLD);
    round(-b * 0.86, top - 4, b * 1.72, 28, 14, '#fff'); dot(tip[0], tip[1], 20, 20, '#fff');
  }

  // Face.
  const ey = mid - 46, sad = p.mood === 'sad', wow = p.mood === 'wow';
  const [lx, ly] = p.look || [0, 0];
  for (const side of [-1, 1]) {
    const ex = side * 31;
    if (p.mood === 'sleep' && !(p.peek && side > 0)) {
      curve([ex - 20, ey - 2, ex, ey + 16, ex + 20, ey - 2], INK, 8);
    } else if (p.mood === 'joy') {
      curve([ex - 17, ey + 8, ex, ey - 22, ex + 17, ey + 8], INK, 9);
    } else {
      const r = sad ? 29 : wow ? 30 : 26, open = p.blink ? 0.12 : 1;
      dot(ex, ey, r, r * open, '#fff');
      if (!p.blink) {
        const pr = sad ? 20 : wow ? 13 : 15, px = ex + lx * (r - pr) * 0.85, py = ey + ly * (r - pr) * 0.85;
        dot(px, py, pr, pr, INK);
        dot(px - pr * 0.32, py - pr * 0.38, pr * 0.34, pr * 0.34, '#fff');
        if (sad) dot(px + pr * 0.35, py + pr * 0.4, pr * 0.2, pr * 0.2, '#fff');
        if (digit === 6 && !p.held && !sad && !wow) { ctx.save(); ctx.beginPath(); ctx.ellipse(ex, ey, r + 1, r + 1, 0, 0, 7); ctx.clip(); ctx.fillStyle = dark; ctx.fillRect(ex - r - 1, ey - r - 1, 2 * r + 2, r * 1.05); ctx.restore(); }
      } else curve([ex - 20, ey, ex + 20, ey], INK, 6);
    }
    const thick = digit === 9 ? 13 : 8, by = ey - 41 + (wow ? -7 : 0) - (digit === 7 && side > 0 ? 8 : 0);
    if (sad) curve([side * 14, by - 5, side * 48, by + 11], INK, thick);
    else if (digit === 9 || digit === 7 || wow) curve([side * 16, by + (digit === 9 && !wow && p.mood !== 'joy' ? 7 : 0), side * 46, by - 2], INK, thick);
    if (digit === 4) { ctx.beginPath(); ctx.arc(ex, ey, 31, 0, 7); ctx.strokeStyle = INK; ctx.lineWidth = 6; ctx.stroke(); }
  }
  if (digit === 4) curve([-2, ey, 2, ey], INK, 6);
  const my = mid - 7;
  if (digit === 9) {
    ctx.beginPath(); ctx.moveTo(0, my - 9); ctx.quadraticCurveTo(26, my - 17, 44, my + 4); ctx.quadraticCurveTo(20, my + 9, 0, my + 1);
    ctx.quadraticCurveTo(-20, my + 9, -44, my + 4); ctx.quadraticCurveTo(-26, my - 17, 0, my - 9); ctx.fillStyle = INK; ctx.fill();
  } else if (sad) curve([-15, my + 7 + (p.tremble || 0), 0, my - 11, 15, my + 7 - (p.tremble || 0)], INK, 7);
  else if (wow) dot(0, my + 1, 9, 12, INK);
  else if (p.mood === 'sleep') dot(0, my + 3, 10, 5 + 7 * (p.breath || 0), INK);
  else if (p.mood === 'shout') { dot(0, my + 5, 26, 21, INK); dot(0, my + 16, 14, 8, '#ff7f8f'); }
  else {
    const w = p.mood === 'joy' ? 23 : 18;
    ctx.beginPath(); ctx.moveTo(-w, my - 9); ctx.quadraticCurveTo(0, my + (p.mood === 'joy' ? 32 : 16), w, my - 9); ctx.closePath();
    ctx.fillStyle = INK; ctx.fill();
  }
  for (const side of [-1, 1]) if (!sad) dot(side * 62, mid - 6, 12, 8, 'rgba(255,90,90,0.28)');
  if (p.bubble > 0) {
    const r = p.bubble, x = 14 + r * 0.8, y = my - 2 - r * 0.25;
    dot(x, y, r, r, 'rgba(190,240,255,0.55)'); ctx.beginPath(); ctx.arc(x, y, r, 0, 7); ctx.strokeStyle = 'rgba(255,255,255,0.9)'; ctx.lineWidth = 4; ctx.stroke();
    dot(x - r * 0.35, y - r * 0.38, r * 0.2, r * 0.14, '#fff');
  }
  if (p.tear > 0) {
    const k = p.tear, x = -46, y = ey + 24 + k * 78;
    ctx.save(); ctx.globalAlpha *= clamp((1 - k) * 4) * clamp(k * 8);
    ctx.beginPath(); ctx.moveTo(x, y - 24); ctx.quadraticCurveTo(x + 19, y + 2, x, y + 13); ctx.quadraticCurveTo(x - 19, y + 2, x, y - 24);
    ctx.fillStyle = '#6fd0ff'; ctx.fill(); ctx.strokeStyle = '#fff'; ctx.lineWidth = 3; ctx.stroke(); ctx.restore();
  }
  ctx.restore();
}

// Everything one digit does on the board at time t.
function pose(c, t, finger) {
  const digit = ep.digits[c], [x, y] = at(c), gone = away(c, t), sadness = lonely(t), active = current(t);
  const p = { x, y, scale: digit === 1 ? 0.86 : digit === 9 ? 1.08 : 1, mood: 'happy', arms: -0.6, look: [0, 0.2] };
  const beat = (t * 2 + hash(c) * 0.25) % 1, frozen = t >= T.freeze;
  p.blink = !frozen && ((t + hash(c + 3) * 2.3) % 2.3) < 0.1;
  if (finger) {
    const d = [finger[0] - x, finger[1] - y], l = Math.hypot(...d) || 1, k = Math.min(1, l / 120);
    p.look = [d[0] / l * k, d[1] / l * k];
  }
  // Bouncing to the beat while things go well.
  if (sadness < 0.5 && !frozen) { p.lift = 14 * Math.abs(Math.sin(beat * Math.PI)); p.squash = 0.045 * Math.cos(beat * 2 * Math.PI); }

  const isLeft = !wrongMoveOf(c);
  if (sadness >= 0.5 && isLeft) {
    const start = t < T.rewind1[0] ? -0.5 : T.sad, k = t - start;
    p.mood = 'sad'; p.lift = 0; p.squash = 0.03 + 0.02 * Math.sin(t * 3);
    p.tremble = 2.5 * Math.sin(t * 40) * (Math.sin(t * 5) > 0.2 ? 1 : 0);
    const to = digit === 1 ? [0.75, 0.66] : [-0.75, -0.66];
    if (t < T.rewind1[0]) { p.look = digit === 1 ? [0, 0.05] : to; p.arms = -1; if (t > 1.15 && digit === 1) p.look = to; }
    else {
      if (k < 0.45) { p.look = [-1, 0]; p.mood = 'wow'; } else if (k < 0.85) { p.look = [1, 0]; p.mood = 'wow'; }
      else { p.look = to; p.reach = to; p.wave = 12 * Math.sin(t * 13); p.lift = 7 * Math.abs(Math.sin(t * 6.5)); }
      if (k > 1.95) { p.reach = null; p.arms = -1; p.look = [0, 0.1]; p.lift = 0; p.squash = 0.07; }
    }
    p.tear = digit === 1 ? (t < T.rewind1[0] ? span(t, 0.35, 0.9) : span(t, T.sad + 1.45, 0.85)) : span(t, T.sad + 1.7, 0.75) * (t > T.sad ? 1 : 0);
  } else if (isLeft && active && active.clear !== null && digit === 1) {
    // The little one begs to come along.
    p.arms = 1; p.wave = 20 * Math.sin(t * 22); p.lift = 26 * Math.abs(Math.sin(t * 9)); p.mood = 'wow';
  }
  if (active && !frozen) {
    const n = active.cells.indexOf(c);
    if (n >= 0 && n < reached(active, t)) {
      const since = active.start + n * active.step;
      p.held = true; p.mood = 'joy'; p.arms = 1; p.wave = 10 * Math.sin(t * 16 + n);
      p.squash = -spring(t, since, 0.24); p.lift = 12 + 20 * Math.exp(-6 * (t - since)); p.blink = false;
    } else if (active.clear === null && digit === 9) {
      p.mood = 'wow'; p.reach = [-1, -0.25]; p.wave = 14 * Math.sin(t * 20); p.lift = 20 * Math.abs(Math.sin(t * 9));
    }
  }
  if (frozen) {
    p.held = c !== 8; p.mood = 'wow'; p.look = [0, 0.05]; p.arms = c === 8 ? 0.2 : 0.7; p.lift = 8;
    p.squash = -spring(t, T.freeze + c * 0.02, 0.12);
    if (c === 8) p.reach = [-1, -0.2];
    p.blink = t > T.freeze + 0.9 && t < T.freeze + 1.0;
  }
  if (rewinding(t)) { p.mood = 'wow'; p.arms = 0.9; p.tear = 0; p.blink = false; }
  if (gone > 0) {
    const way = hash(c + 9) - 0.5, k = gone;
    p.flying = true; p.mood = 'joy'; p.arms = 1; p.kick = 1; p.blink = false;
    p.squash = k < 0.18 ? 0.2 * Math.sin(k / 0.18 * Math.PI) : -0.1;
    p.lift = 900 * Math.pow(k, 1.6); p.x += way * 340 * k; p.turn = way * 3.4 * k; p.scale *= 1 - 0.35 * k; p.alpha = clamp((1 - k) * 4);
    if (k >= 1) return null;
  }
  return p;
}

// ---------- The world around them ----------

function camera(t) {
  const c = [W / 2, BY + SIDE / 2], one = at(0), keys = [
    [0, one[0] + 24, one[1] + 10, 2.25], [1.15, one[0] + 34, one[1] + 14, 2.45], [1.95, c[0], c[1], 1],
    [5.3, c[0], c[1], 1], [7.1, c[0], c[1] - 10, 1.05], [T.sad + 0.2, c[0], c[1], 1], [T.sad + 1.35, c[0], c[1], 1.02],
    [T.sad + 1.95, one[0] + 50, one[1] + 20, 2.0], [T.rewind2[0], one[0] + 50, one[1] + 20, 2.12], [T.rewind2[0] + 0.45, c[0], c[1], 1],
    [13, c[0], c[1], 1], [T.freeze - 0.1, c[0], c[1] - 25, 1.06], [T.freeze + 0.12, c[0], c[1] - 62, 1.13], [T.end, c[0], c[1] - 78, 1.17]];
  const i = keys.findIndex(k => k[0] > t);
  if (i < 1) return keys[i < 0 ? keys.length - 1 : 0].slice(1);
  const k = smooth(span(t, keys[i - 1][0], keys[i][0] - keys[i - 1][0]));
  return [1, 2, 3].map(n => mix(keys[i - 1][n], keys[i][n], k));
}

function backdrop(t, cold) {
  const g = ctx.createLinearGradient(0, 0, 260, H);
  g.addColorStop(0, '#16a3b5'); g.addColorStop(0.5, '#0a7f92'); g.addColorStop(1, '#075463');
  ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  // Slow sun rays behind the board.
  ctx.save(); ctx.translate(W / 2, 1020); ctx.rotate(t * 0.12); ctx.fillStyle = 'rgba(255,255,255,0.05)';
  for (let i = 0; i < 12; i++) { ctx.rotate(Math.PI / 6); ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(-170, -1700); ctx.lineTo(170, -1700); ctx.fill(); }
  ctx.restore();
  if (cold > 0) {
    ctx.save(); ctx.globalAlpha = cold;
    const n = ctx.createLinearGradient(0, 0, 0, H); n.addColorStop(0, '#0a1b33'); n.addColorStop(1, '#04101d');
    ctx.fillStyle = n; ctx.fillRect(0, 0, W, H); ctx.restore();
  }
}

function drawHand(x, y, press) {
  ctx.save(); ctx.translate(x + 26, y + 62); ctx.rotate(-0.38); ctx.scale(1.02 - press * 0.06, 1.02 - press * 0.06);
  ctx.shadowColor = 'rgba(0,20,30,0.45)'; ctx.shadowBlur = 26; ctx.shadowOffsetY = 12;
  const shape = () => { ctx.beginPath(); ctx.roundRect(-26, 0, 52, 150, 26); ctx.roundRect(-34, 96, 140, 126, 46); ctx.roundRect(-74, 112, 74, 50, 25); ctx.roundRect(-14, 200, 104, 64, 14); };
  shape(); ctx.fillStyle = '#fff'; ctx.strokeStyle = INK; ctx.lineWidth = 14; ctx.lineJoin = 'round'; ctx.stroke();
  ctx.shadowColor = 'transparent'; ctx.shadowBlur = 0; ctx.shadowOffsetY = 0; shape(); ctx.fill();
  for (const fx of [32, 66]) curve([fx, 116, fx, 150], INK, 7);
  round(-14, 222, 104, 44, 12, GOLD);
  ctx.restore();
}

function sparkle(m, t) {
  if (m.clear === null || t < m.clear || t > m.clear + 0.8) return;
  const k = (t - m.clear) / 0.8;
  m.cells.forEach((c, n) => {
    const [x, y] = at(c);
    for (let i = 0; i < 12; i++) {
      const a = hash(c * 31 + i) * 6.28, d = (90 + 210 * hash(c * 17 + i)) * out(k), r = (7 + 9 * hash(i + n)) * (1 - k);
      dot(x + Math.cos(a) * d, y + Math.sin(a) * d + 180 * k * k, r, r, [GOLD, '#fff', COLOURS[ep.digits[c]]][i % 3]);
    }
  });
}

function targetRow(t, cold) {
  const list = t < T.rewind2[0] ? ep.wrong : ep.right;
  const show = t < T.rewind1[0] ? 0 : t < T.rewind2[0] ? 1 - smooth(span(t, T.sad + 1.35, 0.35)) : smooth(span(t, T.rewind2[0] + 0.3, 0.3));
  const alpha = show * span(t, T.rewind1[0] + 0.3, 0.3);
  pills(t, list, alpha, cold);
}

function pills(t, list, alpha, cold) {
  if (alpha <= 0) return;
  const active = current(t);
  ctx.save(); ctx.globalAlpha = alpha;
  const total = active ? active.cells.slice(0, reached(active, t)).reduce((s, c) => s + ep.digits[c], 0) : 0;
  ep.targets.forEach((value, i) => {
    const m = list.find(x => x.cells.reduce((s, c) => s + ep.digits[c], 0) === value);
    const done = !rewinding(t) && m && m.clear !== null && t >= m.clear, on = active && m === active;
    ctx.save(); ctx.translate(W / 2 + (i - 1) * 236, 532);
    const pulse = done ? 1 + spring(t, m.clear, 0.35) : on ? 1.12 : cold > 0.5 ? 1 + 0.05 * Math.sin(t * 9) : 1;
    ctx.scale(pulse, pulse);
    if (!done && !on && (active || cold > 0.5 && m)) ctx.globalAlpha *= 0.6;
    round(-100, -46, 200, 92, 46, done ? '#4fc37a' : on ? GOLD : '#fff');
    if (done) curveTick(); else words(on ? `${total} / ${value}` : String(value), 0, 3, on ? 50 : 56, INK, { max: 170, outline: false });
    ctx.restore();
  });
  ctx.restore();
}
function curveTick() {
  ctx.beginPath(); ctx.moveTo(-26, 2); ctx.lineTo(-7, 20); ctx.lineTo(29, -19);
  ctx.strokeStyle = '#fff'; ctx.lineWidth = 14; ctx.lineCap = ctx.lineJoin = 'round'; ctx.stroke();
}

// The little one climbs up behind the icon and waves.
function mascot(t, k, y, side) {
  const up = back(span(k, 0.55, 0.45));
  friend(1, { x: W / 2 + 60, y: y - side / 2 + 150 - up * 190, scale: 1.05, mood: k > 1.1 ? 'joy' : 'wow', arms: 1, wave: 22 * Math.sin(t * 15), look: [0, 0.2],
    squash: -spring(t, T.end + 0.95, 0.14), flying: true, alpha: k > 0.5 ? 1 : 0 });
}

function endCard(t) {
  const k = t - T.end, side = 400, y = 790;
  mascot(t, k, y, side);
  const s = side * back(span(k, 0, 0.4));
  if (s > 0) {
    ctx.save(); ctx.shadowColor = 'rgba(0,20,30,0.5)'; ctx.shadowBlur = 60; ctx.shadowOffsetY = 22;
    round(W / 2 - s / 2, y - s / 2, s, s, s * 0.225, '#0a6f82'); ctx.restore();
    ctx.save(); ctx.beginPath(); ctx.roundRect(W / 2 - s / 2, y - s / 2, s, s, s * 0.225); ctx.clip();
    ctx.drawImage(icon, W / 2 - s / 2, y - s / 2, s, s); ctx.restore();
    ctx.save(); round(W / 2 - s / 2, y - s / 2, s, s, s * 0.225, null, 'rgba(255,255,255,0.35)', 5); ctx.restore();
  }
  const rise = (from, draw) => { const v = span(k, from, 0.3); if (v > 0) { ctx.save(); ctx.globalAlpha = v; ctx.translate(0, 40 * (1 - out(v))); draw(); ctx.restore(); } };
  rise(0.2, () => words(ep.end[0], W / 2, 1100, 140, '#fff'));
  rise(0.35, () => words(ep.end[1], W / 2, 1216, 62, '#fff', { weight: 700, max: 820 }));
  rise(0.6, () => {
    ctx.save(); ctx.translate(W / 2, 1360); const b = 1 + 0.03 * Math.sin(t * 7); ctx.scale(b, b);
    round(-360, -66, 720, 132, 66, GOLD); words(ep.end[2], 0, 3, 60, INK, { weight: 800, max: 640, outline: false }); ctx.restore();
  });
}

function slab(cold) {
  // The board: a slab with a hollow for every tile.
  ctx.save(); ctx.shadowColor = 'rgba(0,15,25,0.45)'; ctx.shadowBlur = 50; ctx.shadowOffsetY = 26;
  round(BX - 30, BY - 30, SIDE + 60, SIDE + 60, 72, cold > 0.5 ? '#10304a' : '#0b5f70'); ctx.restore();
  round(BX - 30, BY - 30, SIDE + 60, SIDE + 60, 72, `rgba(11,95,112,${1 - cold})`, 'rgba(255,255,255,0.12)', 4);
  ep.digits.forEach((_, c) => { const [x, y] = at(c); round(x - S / 2, y - S / 2, S, S, 54, 'rgba(0,18,28,0.3)'); });
}

function trail(t, active, finger) {
  if (active) {
    const cells = active.cells.slice(0, reached(active, t)), line = cells.map(at);
    if (active.clear === null || cells.length < active.cells.length) line.push(finger);
    for (const [w, colour] of [[64, 'rgba(255,191,60,0.35)'], [34, '#fff3c9']]) {
      ctx.beginPath(); line.forEach(p => ctx.lineTo(p[0], p[1]));
      ctx.lineWidth = w; ctx.lineCap = ctx.lineJoin = 'round'; ctx.strokeStyle = colour; ctx.stroke();
    }
  }
}

function rewindLines(t) {
  if (rewinding(t)) {
    for (let i = 0; i < 16; i++) {
      const y = (hash(i + Math.floor(t * 30)) * H + t * 900) % H;
      ctx.fillStyle = `rgba(255,255,255,${0.05 + 0.15 * hash(i * 3 + Math.floor(t * 30))})`; ctx.fillRect(0, y, W, 4 + 22 * hash(i));
    }
    ctx.save(); ctx.translate(W / 2 + 10, 345); ctx.fillStyle = '#fff';
    for (const x of [-95, 15]) { ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x + 95, -62); ctx.lineTo(x + 95, 62); ctx.closePath(); ctx.fill(); }
    ctx.restore();
  }
}

function captions(t, cold) {
  for (const [from, to, text, colour] of ep.text) {
    if (t < from || t >= to) continue;
    const last = from === T.freeze, k = from === 0 ? 1 : back(span(t, from, 0.25));
    ctx.save(); ctx.translate(W / 2, 345); ctx.scale(k, k); ctx.rotate(from === 0 || cold > 0.5 ? 0 : -0.02);
    words(text, 0, 0, last ? 164 : 112, colour, { max: 880 }); ctx.restore();
  }
}

function render(t) {
  ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalAlpha = 1;
  const cold = t >= T.end ? 0 : lonely(t);
  backdrop(t, cold);
  if (t >= T.end) return endCard(t);

  const finger = hand(t), active = current(t), [cx, cy, zoom] = camera(t);
  const jolt = spring(t, T.sad - 0.15, 20) + spring(t, T.freeze, 16);
  ctx.save();
  ctx.translate(W / 2 + jolt, BY + SIDE / 2 + jolt * 0.5); ctx.scale(zoom, zoom); ctx.translate(-cx, -cy);

  slab(cold);

  if (cold > 0) { // One lamp for the little one.
    const [x, y] = at(0), g = ctx.createRadialGradient(x, y + 20, 20, x, y + 20, 260);
    g.addColorStop(0, 'rgba(255,225,150,0.4)'); g.addColorStop(1, 'rgba(255,225,150,0)');
    ctx.save(); ctx.globalAlpha = cold; ctx.fillStyle = g; ctx.fillRect(x - 300, y - 300, 600, 600); ctx.restore();
  }
  trail(t, active, finger);
  const all = ep.digits.map((digit, c) => [digit, pose(c, t, finger)]).filter(x => x[1]);
  all.sort((a, b) => (a[1].flying ? 1 : 0) - (b[1].flying ? 1 : 0)).forEach(([digit, p]) => friend(digit, p));
  moves.forEach(m => sparkle(m, t));
  if (finger) drawHand(finger[0], finger[1], active ? 1 : 0);
  ctx.restore();

  if (cold > 0 || t >= T.freeze) {
    const g = ctx.createRadialGradient(W / 2, 1020, 420, W / 2, 1020, 1150);
    g.addColorStop(0, 'rgba(0,8,18,0)'); g.addColorStop(1, 'rgba(0,8,18,0.75)');
    ctx.save(); ctx.globalAlpha = Math.max(cold, t >= T.freeze ? span(t, T.freeze, 0.15) : 0); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); ctx.restore();
  }
  targetRow(t, cold);
  rewindLines(t);
  captions(t, cold);
}

window.setup = async (episode, iconUrl) => {
  ep = episode; T = ep.times; moves = [...ep.wrong, ...ep.right];
  SIDE = ep.size * S + (ep.size - 1) * GAP; BX = (W - SIDE) / 2; BY = 650;
  const canvas = document.querySelector('canvas');
  canvas.width = W; canvas.height = H; ctx = canvas.getContext('2d');
  icon = new Image(); icon.src = iconUrl; await icon.decode();
  return T.total;
};
window.frame = t => { render(t); return document.querySelector('canvas').toDataURL('image/jpeg', 0.96).split(',')[1]; };
window.still = t => { render(t); return document.querySelector('canvas').toDataURL('image/png').split(',')[1]; };
