// Episode 3: the 6 is asleep in the middle of the board. Loaded after
// friends.js; the functions below replace the ones with the same name there.
const SLEEPER = 4;

lonely = t => t < T.alone ? 0 : t < T.rewind[0] ? smooth(span(t, T.wake, 0.8)) : 1 - smooth(span(t, T.rewind[0], 0.5));
rewinding = t => t >= T.rewind[0] && t < T.rewind[1];
const between = (t, [a, b]) => t >= a && t < b;

function away(c, t) {
  if (c === SLEEPER) return 0;
  if (rewinding(t)) return 1 - span(t, T.rewind[0] + c * 0.03, 0.42);
  const m = (t < T.rewind[0] ? ep.wrong : ep.right).find(x => x.cells.includes(c));
  return m && m.clear !== null ? span(t, m.clear + m.cells.indexOf(c) * 0.05, 0.5) : 0;
}

function hand(t) {
  const [sx, sy] = at(SLEEPER), off = [1230, 1500], keys = [[T.pokes[0] - 0.45, off]];
  for (const p of T.pokes) keys.push([p - 0.12, [sx + 60, sy + 70]], [p, [sx + 22, sy + 8]]);
  // Slapped away.
  keys.push([T.slap, [sx + 60, sy + 60]], [T.slap + 0.28, [1330, 560]], [ep.wrong[0].start - 0.55, off]);
  for (const m of moves) {
    if (m === ep.right[0]) keys.push([ep.wrong[1].clear, at(0)], [ep.wrong[1].clear + 0.45, [1230, 1750]], [m.start - 0.4, [1010, 1720]]);
    m.cells.forEach((c, i) => { if (m.clear !== null || i < m.cells.length - 1) keys.push([m.start + i * m.step, at(c)]); });
    if (m.clear !== null) keys.push([m.clear, at(m.cells[m.cells.length - 1])]);
  }
  const [bx, by] = at(5);
  keys.push([ep.right[2].start + 1.1, [bx, by]], [T.freeze - 0.1, [mix(bx, sx, 0.4), by + 20]]);
  if (t < keys[0][0]) return null;
  const i = keys.findIndex(k => k[0] > t);
  if (i < 0) return [keys[keys.length - 1][1][0], keys[keys.length - 1][1][1] + 6 * Math.sin(t * 9)];
  const [t0, p0] = keys[i - 1], [t1, p1] = keys[i], k = smooth(span(t, t0, t1 - t0));
  return [mix(p0[0], p1[0], k), mix(p0[1], p1[1], k)];
}

// Asleep: slow breathing and a bubble that swells with it.
function sleeping(t) {
  const breath = 0.5 - 0.5 * Math.cos(t * Math.PI);
  return { mood: 'sleep', cap: Math.sin(t * 3.1) || 0.01, breath, arms: -1, look: [0, 0], squash: 0.05 - 0.07 * breath, bubble: 8 + 30 * breath, lift: 0 };
}

function pose(c, t, finger) {
  const digit = ep.digits[c], [x, y] = at(c), active = current(t), frozen = t >= T.freeze;
  const base = { x, y, scale: digit === 1 ? 0.86 : digit === 9 ? 1.08 : 1 };

  if (c === SLEEPER) {
    const p = { ...base, ...sleeping(t), scale: 1.06 };
    if (t < T.shout[0]) { // The bubble pops, one eye opens, and off he goes again.
      const k = clamp(t / T.pop);
      p.breath = k; p.squash = 0.05 - 0.1 * k; p.bubble = t < T.pop ? 12 + 32 * k : 0;
      if (t >= T.pop) { p.squash = spring(t, T.pop, 0.12); p.peek = t < 1.9; p.look = [0, 0.1]; }
    }
    if (between(t, T.shout)) { p.turn = 0.05 * Math.sin(t * 60); p.lift = 5 * Math.abs(Math.sin(t * 30)); }
    for (const at of T.pokes) { p.squash += spring(t, at, 0.26); p.turn = (p.turn || 0) - spring(t, at, 0.14); }
    if (t > T.pokes[0] - 0.2 && t < T.slap + 0.5) p.bubble = 0;
    if (between(t, [T.slap - 0.12, T.slap + 0.4])) { p.reach = [1, mix(0.8, -1.1, back(span(t, T.slap - 0.06, 0.2)))]; p.squash = -0.06; }
    if (between(t, [T.wake, T.rewind[0]])) {
      const k = t - T.wake;
      Object.assign(p, { bubble: 0, breath: 0, squash: spring(t, T.wake, 0.12) - spring(t, T.wake + 0.35, 0.2) });
      if (k < 0.35) p.peek = true;
      else if (k < 1.25) Object.assign(p, { mood: 'wow', look: [k < 0.65 ? -1 : k < 0.95 ? 1 : 0, 0], arms: -0.2 });
      else Object.assign(p, { mood: 'sad', look: [0, 0.1], squash: 0.05, tremble: 2.5 * Math.sin(t * 40), tear: span(t, T.wake + 1.45, 0.9) });
    }
    if (rewinding(t)) Object.assign(p, { mood: 'wow', bubble: 0, arms: 0.8 });
    if (t >= T.peek) { p.peek = true; p.look = [0, 0.1]; p.bubble = 0; p.squash = spring(t, T.peek, 0.1); }
    return p;
  }

  const p = { ...base, mood: 'happy', arms: -0.6 }, beat = (t * 2 + hash(c) * 0.25) % 1, gone = away(c, t);
  p.blink = ((t + hash(c + 3) * 2.3) % 2.3) < 0.1 && !frozen;
  p.lift = 14 * Math.abs(Math.sin(beat * Math.PI)); p.squash = 0.045 * Math.cos(beat * 2 * Math.PI);
  const to = finger && active ? finger : at(SLEEPER), d = [to[0] - x, to[1] - y], l = Math.hypot(...d) || 1, n = Math.min(1, l / 120);
  p.look = [d[0] / l * n, d[1] / l * n];
  if (t < T.shout[0]) { p.lift = 0; p.squash = 0.02 * Math.sin(t * 6 + c); p.arms = -0.9; if (c % 2) p.mood = 'wow'; }
  if (between(t, T.shout)) Object.assign(p, { mood: 'shout', blink: false, arms: 1, wave: 22 * Math.sin(t * 34 + c), lift: 34 * Math.abs(Math.sin(t * 12 + c)), turn: 0.09 * Math.sin(t * 40 + c), squash: -0.05 });
  if (between(t, [T.pokes[0], T.slap])) p.mood = 'wow';
  if (between(t, [T.slap, T.slap + 0.8])) { p.mood = 'wow'; p.arms = 0.8; p.lift = 0; p.squash = -spring(t, T.slap, 0.25); }
  if (active && !frozen) {
    const i = active.cells.indexOf(c);
    if (i >= 0 && i < reached(active, t)) {
      const since = active.start + i * active.step;
      Object.assign(p, { held: true, mood: 'joy', arms: 1, blink: false, wave: 10 * Math.sin(t * 16 + i), squash: -spring(t, since, 0.24), lift: 12 + 20 * Math.exp(-6 * (t - since)) });
    }
  }
  if (frozen) Object.assign(p, { held: true, mood: t < T.peek ? 'shout' : 'wow', arms: 1, wave: 16 * Math.sin(t * 24 + c), lift: 8 + (t < T.peek ? 16 * Math.abs(Math.sin(t * 11 + c)) : 0) });
  if (rewinding(t)) Object.assign(p, { mood: 'wow', arms: 0.9, blink: false });
  if (gone > 0) {
    if (gone >= 1) return null;
    const way = hash(c + 9) - 0.5, k = gone;
    Object.assign(p, { flying: true, mood: 'joy', arms: 1, kick: 1, blink: false, squash: k < 0.18 ? 0.2 * Math.sin(k / 0.18 * Math.PI) : -0.1,
      lift: 900 * Math.pow(k, 1.6), turn: way * 3.4 * k, alpha: clamp((1 - k) * 4) });
    p.x += way * 340 * k; p.scale *= 1 - 0.35 * k;
  }
  return p;
}

function camera(t) {
  const [x, y] = at(SLEEPER), keys = [
    [0, x, y - 105, 1.62], [T.shout[0] - 0.1, x, y - 112, 1.74], [T.shout[0] + 0.15, x, y, 1], [T.pokes[0] - 0.3, x, y, 1], [T.pokes[0], x, y - 40, 1.3],
    [T.slap + 0.3, x, y - 40, 1.3], [T.slap + 0.9, x, y, 1], [T.alone, x, y, 1], [T.wake, x, y - 60, 1.22], [T.wake + 1.25, x, y - 70, 1.27], [T.rewind[0], x, y - 105, 1.36],
    [T.rewind[0] + 0.45, x, y, 1], [15.3, x, y, 1], [T.freeze - 0.1, x, y - 25, 1.06], [T.freeze + 0.12, x, y - 62, 1.13], [T.peek, x, y - 70, 1.15], [T.peek + 0.3, x, y - 70, 1.5], [T.end, x, y - 70, 1.54]];
  const i = keys.findIndex(k => k[0] > t);
  if (i < 0) return keys[keys.length - 1].slice(1);
  const k = smooth(span(t, keys[i - 1][0], keys[i][0] - keys[i - 1][0]));
  return [1, 2, 3].map(n => mix(keys[i - 1][n], keys[i][n], k));
}

// Letters Z that drift up from the sleeper.
function snores(t, x, y) {
  for (let i = 0; i < 3; i++) {
    const k = (t * 0.5 + i / 3) % 1;
    ctx.save(); ctx.globalAlpha *= clamp(k * 6) * clamp((1 - k) * 3); ctx.translate(x + 70 * k + 16 * Math.sin(k * 7), y - 130 * k); ctx.rotate(0.25 * Math.sin(k * 6));
    words('Z', 0, 0, 34 + 34 * k, '#ffffff'); ctx.restore();
  }
}

// On the end card he sleeps on top of the icon.
function mascot(t, k, y, side) {
  const drop = back(span(k, 0.3, 0.4)), p = { ...sleeping(t), x: W / 2, y: y - side / 2 - 96 - 700 * (1 - drop), scale: 1.05, flying: true, alpha: k > 0.3 ? 1 : 0 };
  p.squash += spring(t, T.end + 0.6, 0.2);
  p.peek = k > 1.6 && k < 1.95; if (p.peek) { p.bubble = 0; p.look = [0, 0.2]; }
  friend(6, p);
  if (k > 0.8) snores(t, p.x + 80, p.y - 60);
}

function render(t) {
  ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalAlpha = 1;
  const cold = t >= T.end ? 0 : lonely(t);
  backdrop(t, cold);
  if (t >= T.end) return endCard(t);
  const finger = hand(t), active = current(t), [cx, cy, zoom] = camera(t);
  const shake = between(t, T.shout) ? 9 * Math.sin(t * 75) : 0, jolt = shake + spring(t, T.slap, 26) + spring(t, T.freeze, 16);
  ctx.save();
  ctx.translate(W / 2 + jolt, BY + SIDE / 2 + jolt * 0.5); ctx.scale(zoom, zoom); ctx.translate(-cx, -cy);
  slab(cold);
  trail(t, active, finger);
  const all = ep.digits.map((digit, c) => [digit, pose(c, t, finger), c]).filter(x => x[1]);
  const depth = ([, p, c]) => p.flying ? 2 : c === SLEEPER ? 1 : 0;
  all.sort((a, b) => depth(a) - depth(b)).forEach(([digit, p]) => friend(digit, p));
  const awake = between(t, [T.wake, T.rewind[1]]) || t >= T.peek || between(t, [T.pop, T.shout[1]]) || between(t, [T.pokes[0], T.slap + 0.4]);
  if (!awake) snores(t, at(SLEEPER)[0] + 62, at(SLEEPER)[1] - 96);
  moves.forEach(m => sparkle(m, t));
  if (finger) drawHand(finger[0], finger[1], active ? 1 : 0);
  ctx.restore();
  const dim = Math.max(cold, span(t, T.freeze, 0.15), 0.8 * (1 - span(t, T.shout[0], 0.2)));
  if (dim > 0) {
    const g = ctx.createRadialGradient(W / 2, 1020, 420, W / 2, 1020, 1150);
    g.addColorStop(0, 'rgba(0,8,18,0)'); g.addColorStop(1, 'rgba(0,8,18,0.75)');
    ctx.save(); ctx.globalAlpha = dim; ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); ctx.restore();
  }
  const close = Math.max(1 - span(t, T.shout[0], 0.2), smooth(span(t, T.pokes[0] - 0.3, 0.2)) - smooth(span(t, T.slap + 0.6, 0.3)), span(t, T.peek, 0.2));
  pills(t, t < T.rewind[0] ? ep.wrong : ep.right, 1 - clamp(close), cold);
  rewindLines(t);
  captions(t, cold);
}
