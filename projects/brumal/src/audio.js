import { rand, pick } from './util.js';
let ac, master, sfx, mus, noiseBuf, rev; export const Snd = { vol: .9, mus: .6, mode: 'campos', combat: 0, on: true };
export function unlock() { if (!ac) init(); if (ac && ac.state === 'suspended') ac.resume(); }
export function suspend(v) { if (ac) v ? ac.suspend() : ac.resume(); }
function init() {
  const A = window.AudioContext || window.webkitAudioContext; if (!A) return; ac = new A({ latencyHint: 'interactive' });
  master = ac.createDynamicsCompressor(); master.connect(ac.destination); sfx = ac.createGain(); mus = ac.createGain(); sfx.connect(master); mus.connect(master);
  noiseBuf = ac.createBuffer(1, ac.sampleRate, ac.sampleRate); const d = noiseBuf.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
  const len = ac.sampleRate * 1.6, ib = ac.createBuffer(2, len, ac.sampleRate); for (let c = 0; c < 2; c++) { const x = ib.getChannelData(c); for (let i = 0; i < len; i++) x[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / len, 2.6); }
  rev = ac.createConvolver(); rev.buffer = ib; const rg = ac.createGain(); rg.gain.value = .35; rev.connect(rg); rg.connect(mus); setVol(); next = ac.currentTime + .2;
}
export function setVol() { if (!ac) return; sfx.gain.value = Snd.vol * .8; mus.gain.value = Snd.mus * .42; }
function noise(f0, f1, d, g, type = 'bandpass', q = 1, at = 0) { const t = ac.currentTime + at, s = ac.createBufferSource(), f = ac.createBiquadFilter(), a = ac.createGain(); s.buffer = noiseBuf; s.loop = true; f.type = type; f.Q.value = q; f.frequency.setValueAtTime(f0, t); f.frequency.exponentialRampToValueAtTime(Math.max(30, f1), t + d); a.gain.setValueAtTime(0, t); a.gain.linearRampToValueAtTime(g, t + Math.min(.012, d * .2)); a.gain.exponentialRampToValueAtTime(.0008, t + d); s.connect(f); f.connect(a); a.connect(sfx); s.start(t, Math.random()); s.stop(t + d + .02); }
function tone(f0, f1, d, g, type = 'sine', at = 0) { const t = ac.currentTime + at, o = ac.createOscillator(), a = ac.createGain(); o.type = type; o.frequency.setValueAtTime(f0, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, f1), t + d); a.gain.setValueAtTime(0, t); a.gain.linearRampToValueAtTime(g, t + .005); a.gain.exponentialRampToValueAtTime(.0008, t + d); o.connect(a); a.connect(sfx); o.start(t); o.stop(t + d + .02); }
const S = {
  golpe: () => noise(rand(900, 1200), 3200, .16, .3, 'bandpass', 1.4), pesado: () => { noise(400, 1800, .28, .42, 'bandpass', 1.1); tone(120, 60, .2, .16); },
  acerto: () => { noise(2200, 300, .12, .55, 'lowpass', .7); tone(rand(170, 200), 60, .13, .5, 'triangle'); }, critico: () => { noise(3000, 260, .2, .7, 'lowpass', .8); tone(150, 44, .24, .7, 'triangle'); tone(900, 420, .14, .16, 'square'); },
  parry: () => { for (const [f, g] of [[2093, .3], [2794, .2], [4186, .14], [1396, .2]]) tone(f, f * .985, .7, g, 'sine'); noise(7000, 2500, .09, .6, 'highpass'); tone(260, 90, .12, .5, 'triangle'); },
  bloqueio: () => { noise(1600, 500, .1, .5, 'bandpass', 2); tone(420, 210, .1, .3, 'square'); tone(130, 70, .12, .4, 'triangle'); }, quebra: () => { noise(2600, 180, .4, .7, 'lowpass'); tone(340, 60, .4, .4, 'sawtooth'); },
  dano: () => { tone(200, 70, .2, .5, 'sawtooth'); noise(900, 200, .16, .5, 'lowpass'); }, esquiva: () => noise(500, 1500, .22, .3, 'bandpass', .8), passo: () => noise(rand(260, 420), 120, .07, .12, 'lowpass'), pulo: () => noise(300, 700, .12, .16), queda: () => { noise(300, 90, .14, .34, 'lowpass'); },
  aviso: () => { tone(1500, 1500, .09, .14, 'triangle'); tone(2250, 2250, .12, .1, 'triangle', .03); }, perigo: () => { tone(300, 260, .26, .24, 'sawtooth'); tone(150, 130, .3, .24, 'square'); },
  pedra: () => { noise(3200, 900, .07, .5, 'bandpass', 3); tone(rand(900, 1200), 500, .06, .24, 'square'); }, madeira: () => { noise(900, 260, .1, .5, 'lowpass'); tone(rand(200, 240), 110, .1, .4, 'triangle'); }, arvore: () => { noise(700, 90, .8, .5, 'lowpass'); for (let i = 0; i < 5; i++) noise(1800, 600, .06, .3, 'bandpass', 3, i * .07); },
  item: () => { tone(660, 660, .1, .16, 'triangle'); tone(990, 990, .16, .16, 'triangle', .07); }, moeda: () => { tone(1568, 1568, .08, .1, 'square'); tone(2093, 2093, .18, .1, 'square', .06); }, nivel: () => [523, 659, 784, 1047].forEach((f, i) => { tone(f, f, .5, .2, 'triangle', i * .1); tone(f * 2, f * 2, .4, .06, 'sine', i * .1); }),
  missao: () => [392, 587, 784].forEach((f, i) => tone(f, f, .6, .2, 'triangle', i * .14)), ui: () => tone(700, 760, .05, .1, 'triangle'), ok: () => { tone(620, 620, .06, .12, 'triangle'); tone(930, 930, .09, .12, 'triangle', .05); }, nao: () => tone(200, 160, .16, .2, 'square'),
  beber: () => { for (let i = 0; i < 3; i++) tone(300 + i * 60, 180, .1, .26, 'sine', i * .14); }, cura: () => [660, 880, 1320].forEach((f, i) => tone(f, f * 1.01, .4, .12, 'sine', i * .06)), forja: () => { for (let i = 0; i < 3; i++) { tone(1850, 1800, .3, .22, 'triangle', i * .22); noise(5000, 2000, .05, .4, 'highpass', 1, i * .22); } },
  impacto: () => { tone(90, 28, .6, .9, 'sine'); noise(700, 60, .6, .8, 'lowpass'); }, rugido: () => { tone(110, 60, .9, .4, 'sawtooth'); tone(116, 52, 1, .36, 'sawtooth'); noise(500, 160, .9, .4, 'bandpass', 1.6); }, uivo: () => { tone(420, 640, .5, .12, 'sine'); tone(640, 380, .7, .12, 'sine', .45); }, gosma: () => { tone(240, 90, .16, .36, 'sine'); noise(600, 200, .12, .2, 'lowpass'); }, fogueira: () => { noise(300, 1400, .8, .3, 'bandpass', .6); [523, 784].forEach((f, i) => tone(f, f, .9, .14, 'sine', .15 + i * .15)); }, morte: () => { [392, 330, 262, 196].forEach((f, i) => tone(f, f * .98, .9, .24, 'triangle', i * .22)); }, porta: () => { noise(200, 900, 1.2, .4, 'bandpass', .8); tone(70, 110, 1.2, .3); }, candeia: () => [262, 392, 523, 659, 784, 1047].forEach((f, i) => { tone(f, f, 1.8, .16, 'triangle', i * .16); tone(f * 2, f * 2, 1.2, .05, 'sine', i * .16); }), bau: () => { noise(400, 900, .2, .3); [523, 659, 988].forEach((f, i) => tone(f, f, .4, .16, 'triangle', .12 + i * .08)); }, lanca: () => noise(1400, 2600, .18, .24, 'bandpass', 2),
};
export const _S = S;
export function play(n, x, z, L) { if (!ac || ac.state !== 'running' || !S[n]) return; if (L && x !== undefined && Math.hypot(x - L.x, z - L.z) > 34) return; try { S[n](); } catch (e) { } }

/* ---------- música: notas geradas na hora, uma escala por região ---------- */
const MODES = { campos: [62, [0, 2, 4, 7, 9]], vila: [62, [0, 2, 4, 7, 9]], bosque: [57, [0, 3, 5, 7, 10]], pedreira: [55, [0, 2, 3, 7, 8]], brejo: [52, [0, 1, 5, 7, 8]], neve: [59, [0, 2, 3, 7, 10]], acamp: [57, [0, 3, 5, 6, 10]], ninho: [50, [0, 1, 3, 7, 8]], trono: [47, [0, 2, 3, 7, 8]] };
let next = 0, step = 0, bar = 0, last = 0; const hz = m => 440 * Math.pow(2, (m - 69) / 12);
function mnote(f, t, d, g, type, wet = 1) { const o = ac.createOscillator(), a = ac.createGain(); o.type = type; o.frequency.value = f; a.gain.setValueAtTime(0, t); a.gain.linearRampToValueAtTime(g, t + (d > 1.5 ? d * .3 : .012)); a.gain.exponentialRampToValueAtTime(.0006, t + d); o.connect(a); a.connect(mus); if (wet) a.connect(rev); o.start(t); o.stop(t + d + .05); }
function drum(t, k) { const a = ac.createGain(); a.connect(mus); if (k === 0) { const o = ac.createOscillator(); o.frequency.setValueAtTime(130, t); o.frequency.exponentialRampToValueAtTime(42, t + .16); a.gain.setValueAtTime(.75, t); a.gain.exponentialRampToValueAtTime(.001, t + .24); o.connect(a); o.start(t); o.stop(t + .26); } else { const s = ac.createBufferSource(), f = ac.createBiquadFilter(); s.buffer = noiseBuf; f.type = k === 1 ? 'bandpass' : 'highpass'; f.frequency.value = k === 1 ? 900 : 6000; a.gain.setValueAtTime(k === 1 ? .4 : .1, t); a.gain.exponentialRampToValueAtTime(.001, t + (k === 1 ? .16 : .05)); s.connect(f); f.connect(a); s.start(t, Math.random()); s.stop(t + .2); } }
export function tickMusic() {
  if (!ac || ac.state !== 'running' || Snd.mus <= 0) return; const now = ac.currentTime; if (next < now - .5) next = now + .1;
  while (next < now + .25) {
    const [root, sc] = MODES[Snd.mode] || MODES.campos, fight = Snd.combat > .5, dur = fight ? .17 : .3, s = step % 16; if (s === 0) bar++;
    const ch = [0, 3, 1, 4][bar >> 1 & 3], deg = d => root + sc[((d % 5) + 5) % 5] + 12 * Math.floor(d / 5);
    if (s === 0 && (bar & 1 || fight)) { mnote(hz(deg(ch) - 24), next, dur * 15, .2, 'triangle'); mnote(hz(deg(ch) - 12), next, dur * 18, .07, 'sawtooth', 1); mnote(hz(deg(ch + 2) - 12), next, dur * 18, .06, 'triangle'); }
    if (fight) { if (s % 8 === 0 || s === 6 || s === 11) drum(next, 0); if (s === 4 || s === 12) drum(next, 1); if (s % 2 === 0) drum(next, 2); if (s % 2 === 0) mnote(hz(deg(ch + [0, 0, 2, 0, 3, 0, 2, 1][s >> 1]) - 12), next, .2, .13, 'sawtooth', 0); if (Math.random() < .2) mnote(hz(deg(ch + (Math.random() * 6 | 0)) + 12), next, .3, .06, 'square'); }
    else if (Math.random() < (s % 4 === 0 ? .55 : s % 2 === 0 ? .26 : .05)) { last = Math.max(-1, Math.min(9, last + pick([-2, -1, -1, 1, 1, 2]))); mnote(hz(deg(last + ch) + (Snd.mode === 'neve' ? 12 : 0)), next, 1.3, .13, 'triangle'); mnote(hz(deg(last + ch) + 12), next, .6, .03, 'sine'); }
    next += dur; step++;
  }
}
