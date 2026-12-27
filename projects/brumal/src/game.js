import { ITEMS, QUESTS, CHESTS, RECIPES, COOK, talk, NPCS, ENEMIES, ORDEM_B } from './data.js';
import { ZONA, PASSAGENS, OX, zonaDe, construirZona, zonaPronta } from './zonas.js';
import { W, PLACES, REGIONS, regionAt, heightAt } from './world.js';
import * as fx from './fx.js';
import { play, Snd } from './audio.js';
import { clamp, pick } from './util.js';
import { rumble, I } from './input.js';

const KEY = 'brumal_v1';
export const Store = {
  get(k) { try { if (window.AndroidSave) { const v = window.AndroidSave.get(k); if (v) return v; } } catch (e) { } try { return localStorage.getItem(k); } catch (e) { return null; } },
  set(k, v) { let ok = false; try { if (window.AndroidSave) { window.AndroidSave.set(k, v); ok = true; } } catch (e) { } try { localStorage.setItem(k, v); ok = true; } catch (e) { } return ok; },
};
export const SETDEF = { sens: 1, invY: 0, vol: .9, mus: .6, gfx: 1, vib: 1, size: 1, nums: 1, dif: 1, estilo: 0 };
export const settings = { ...SETDEF }; try { Object.assign(settings, JSON.parse(Store.get('brumal_cfg') || '{}')); } catch (e) { }
export const saveCfg = () => Store.set('brumal_cfg', JSON.stringify(settings));
const fresh = () => ({ v: 1, inv: { espada_velha: 1, panela: 1, picareta: 1, machado: 1, pocao: 3 }, eq: { arma: 'espada_velha', arma2: null, corpo: null, a1: 'panela', a2: null, a3: null }, lascas: 10, lvl: 1, xp: 0, pts: 0, at: { forca: 0, foco: 0, vida: 0, vigor: 0 }, best: {}, prem: 0, q: {}, chests: {}, fires: { vila: 1 }, fire: 'vila', candeia: 0, gates: {}, seen: {}, fog: '', day: .37, time: 1, kills: 0, deaths: 0, bosses: {}, tips: {}, hp: null, end: 0 });
export class Game {
  constructor() { this.s = fresh(); this.st = { ef: new Set() }; this.cine = 0; this.boss = null; this.slowT = 0; this.slowK = 1; this.dpsA = []; this.prompt = null; this.fogM = new Uint8Array(34 * 34); }
  get inv() { return this.s.inv; } get eq() { return this.s.eq; } get time() { return this.s.time; }
  count(k) { return this.s.inv[k] || 0; } has(d) { return Object.keys(d).every(k => this.count(k) >= d[k]); }
  take(k, n) { this.s.inv[k] = this.count(k) - n; if (this.s.inv[k] <= 0) delete this.s.inv[k]; this.ui.hot(); }
  gain(d, big, e) {
    for (const k in d) { const n = d[k]; if (!n) continue; if (k === 'lascas') { this.s.lascas += n; this.ui.toast(`+${n} lascas`, 'gold'); play('moeda'); continue; } if (k === 'xp') { this.xp(n); continue; } if (/^(arma|corpo|acess|ferr)$/.test(ITEMS[k].t) && this.count(k)) { this.s.lascas += ITEMS[k].v; this.ui.toast(`${ITEMS[k].n} repetido: +${ITEMS[k].v} lascas`, 'gold'); continue; } this.s.inv[k] = this.count(k) + n; const eq = /^(arma|corpo|acess)$/.test(ITEMS[k].t); this.ui.toast((n > 1 ? n + '× ' : '') + ITEMS[k].n, eq ? 'item raro' : 'item', k); if (eq) { this.s.novo = this.s.novo || {}; this.s.novo[k] = 1; if (e) { play('missao'); const P = e.pos; fx.burst(P.x, P.y + 1, P.z, 26, { c: [ITEMS[k].cor, '#ffffff', '#ffd45e'], sp: 3, up: 8, g: 6, s: .14, life: 1.2 }); } this.ui.tip('equipar', 'Item novo. Abra a mochila para equipar.'); if (ITEMS[k].t === 'arma' && !this.eq.arma2) { this.eq.arma2 = k; } } if (k === 'picareta2') { this.player.heldK = null; } }
    play('item'); this.ui.hot(); this.checkBring();
  }
  xpNeed(l = this.s.lvl) { return Math.round(42 * Math.pow(l, 1.38)); }
  xp(n) { n = Math.round(n * (1 + this.st.xp)); if (!n) return; const s = this.s; s.xp += n; let up = 0; while (s.xp >= this.xpNeed()) { s.xp -= this.xpNeed(); s.lvl++; s.pts++; up++; } if (up) { this.calc(); this.player.hp = this.st.hp; this.player.dodgeCd = this.player.heavyCd = this.player.guarda = 0; play('nivel'); this.ui.toast(`Nível ${s.lvl}! Você tem ${s.pts} ponto${s.pts > 1 ? 's' : ''} para gastar.`, 'big'); const P = this.player.pos; fx.burst(P.x, P.y + .4, P.z, 30, { c: ['#ffd45e', '#fff3c4', '#ffb43c'], sp: 3, up: 6, g: 2, life: 1.1, s: .13 }); } this.ui.lvl(); }
  calc() {
    const s = this.s, e = s.eq, L = s.lvl - 1, st = this.st, acc = [e.a1, e.a2, e.a3, e.corpo, e.arma].filter(Boolean).map(k => ITEMS[k]).filter(Boolean); const sum = k => acc.reduce((a, i) => a + (i[k] || 0), 0);
    st.hp = 100 + L * 4 + s.at.vida * 10 + sum('hp'); st.rec = Math.max(-.3, Math.min(.55, s.at.vigor * .04 + sum('sta') * .004)); const base = (1 + L * .01) * (1 + sum('dmgp')); st.dmg = base; st.melee = base * (1 + s.at.forca * .025 + sum('for')); st.dist = base * (1 + s.at.foco * .025 + sum('des')); st.magia = base * (1 + s.at.foco * .025 + sum('mag'));
    st.def = sum('def'); st.spd = sum('spd'); st.parry = sum('parry'); st.dodge = Math.min(.5, sum('dodge')); st.xp = sum('xp'); st.crit = sum('crit'); st.critd = sum('critd'); st.reg = sum('reg'); st.pulo = sum('pulo'); st.ouro = sum('ouro'); st.ef = new Set(acc.map(i => i.ef).filter(Boolean)); if (this.player) { this.player.hp = Math.min(this.player.hp, st.hp); }
  }
  // dano que a arma dá com os atributos de agora
  golpe(k = this.eq.arma) { const w = ITEMS[k], S = this.st; if (!w) return 5; const m = /arco|pistola/.test(w.tipo) ? S.dist : /cajado|pincel/.test(w.tipo) ? S.magia : /adaga|rapieira/.test(w.tipo) ? (S.melee + S.dist) / 2 : S.melee; return Math.round(w.dmg * m); }
  equip(k) {
    const e = this.eq, t = ITEMS[k].t; if (t === 'arma') { if (e.arma === k) return; if (e.arma2 === k) e.arma2 = e.arma; else if (!e.arma2 && e.arma) e.arma2 = e.arma; e.arma = k; this.player.heldK = null; this.player.forma = 0; this.player.wield(); }
    if (t === 'corpo') e.corpo = e.corpo === k ? null : k; if (t === 'acess') { const A = ['a1', 'a2', 'a3'], on = A.find(q => e[q] === k), free = A.find(q => !e[q]); if (on) e[on] = null; else if (free) e[free] = k; else { e.a1 = e.a2; e.a2 = e.a3; e.a3 = k; } } this.calc(); if (t !== 'arma') this.player.build(); play('ok'); this.ui.hot(); this.ui.bars(true);
  }
  /* ---------- bestiário ---------- */
  seen(type) { const B = this.s.best; if (B[type] !== undefined || !ENEMIES[type] || ENEMIES[type].papel === 'treino') return; B[type] = 0; if (!this.vistoT || this.s.time - this.vistoT > 1.2) { this.vistoT = this.s.time; this.ui.toast('Bestiário: ' + ENEMIES[type].n, 'bicho'); } this.ui.tip('bestiario', 'Criatura nova anotada. Abra o menu e veja a aba Bestiário.'); }
  especies() { return ORDEM_B.filter(k => this.s.best[k] > 0).length; }
  premio() { const P = [[10, { lascas: 120, xp: 120 }], [25, { lascas: 260, xp: 320, pocao: 3 }], [50, { colar_gatuno: 1, lascas: 400, xp: 800 }], [80, { botas_mola: 1, lascas: 700, xp: 1500 }], [120, { coracao_alma: 1, lascas: 1200, xp: 2600 }], [160, { asas_anjo: 1, lascas: 2000, xp: 4000 }], [190, { lascas: 5000, xp: 9000 }]]; const n = this.especies(); let q; while ((q = P[this.s.prem]) && n >= q[0]) { this.s.prem++; this.ui.toast(`${q[0]} criaturas diferentes derrotadas. Prêmio do bestiário!`, 'big'); play('missao'); this.gain(q[1]); } return P[this.s.prem] ? P[this.s.prem][0] : 0; }
  swapWeapon() { const e = this.eq; if (!e.arma2) { this.ui.toast('Você só tem uma arma equipada.'); return; } [e.arma, e.arma2] = [e.arma2, e.arma]; this.player.heldK = null; this.player.forma = 0; this.player.wield(); play('ok'); this.ui.hot(); }
  quest(k) { const q = this.s.q[k]; return q ? q.s : 0; }
  accept(k) { this.s.q[k] = { s: 1, n: 0 }; const q = QUESTS[k]; play('missao'); this.ui.toast('Nova missão: ' + q.n, 'big'); if (k === 'ze') this.s.q.ze.n = Math.min(4, Object.keys(this.s.chests).length); this.check(k); this.checkBring(); this.ui.quest(); this.save(); }
  check(k) { const q = this.s.q[k], Q = QUESTS[k]; if (q && q.s === 1 && Q.goal && q.n >= Q.goal) { q.s = 2; play('missao'); this.ui.toast(Q.back, 'big'); this.ui.quest(); } }
  checkBring() { this.ui.quest(); }
  event(kind, d) {
    if (kind === 'morte') { if (d.type !== 'boneco') { this.s.kills++; this.s.best[d.type] = (this.s.best[d.type] || 0) + 1; this.premio(); } const type = d.kind; for (const k in this.s.q) { const q = this.s.q[k], Q = QUESTS[k]; if (q.s === 1 && Q.goal && (Q.kind === type || Q.kind === d.type)) { q.n++; this.check(k); } } }
    if (kind === 'aparo_treino' || kind === 'bau') for (const k in this.s.q) { const q = this.s.q[k]; if (q.s === 1 && QUESTS[k].kind === kind) { q.n++; this.check(k); } } this.ui.quest();
  }
  deliver(k) {
    const Q = QUESTS[k]; if (Q.bring) for (const m in Q.bring) this.take(m, Q.bring[m]); this.s.q[k].s = 3; play('missao'); this.gain(Q.r); this.ui.quest();
    if (k === 'm2') { this.take('brasa1', 1); this.light(1); } if (k === 'm3') { this.take('brasa2', 1); this.light(2); } this.save();
  }
  light(n) { this.cine = 1; this.ui.close(); this.ceremony = { n, t: 0 }; }
  hitNode(n) {
    if (!n || !n.alive) return; const tier = this.count('picareta2') ? 2 : 1; const P = this.player.pos; const x = n.x + (P.x - n.x) * .35, z = n.z + (P.z - n.z) * .35, y = P.y + 1; rumble(.3, 50); fx.FX.shake = Math.max(fx.FX.shake, .12); n.wob = 1;
    if ((n.kind === 'ferro' || n.kind === 'cristal') && tier < 2) { play('nao'); fx.sparks(x, y, z, undefined, 5); this.ui.toast('Precisa da picareta reforçada. Fale com o Tião.', 'bad'); return; }
    n.hp--; const tree = n.type === 'arvore'; play(tree ? 'madeira' : 'pedra', n.x, n.z, P); const cc = { arvore: ['#a5713f', '#c39a68'], pedra: ['#8b9a9c', '#718083'], cobre: ['#d4804a', '#7b7166'], ferro: ['#c3cdd2', '#5f6466'], cristal: ['#9ff2ee', '#68d3d8'] }[tree ? 'arvore' : n.kind]; fx.burst(x, y, z, 8, { c: cc, sp: 4, up: 3.4, s: .13 }); if (tree) fx.burst(n.x, n.y + 4, n.z, 5, { c: n.kind === 'ambar' ? ['#d99636', '#b96a2b'] : n.kind === 'pinho' ? ['#e8f1f3', '#3d6a66'] : ['#72a256', '#547f45'], sp: 3, up: 1, g: 4, life: 1.4, s: .16 });
    if (n.hp <= 0) { const k = tree ? 'madeira' : n.kind, mais = this.st.ef.has('coleta') ? 2 : 0; this.gain({ [k]: 2 + mais + (Math.random() < .5 ? 1 : 0), xp: tree ? 3 : 5 }); fx.orb(n.x, n.y + 1, n.z, ITEMS[k].cor, 4); this.deplete(n); play(tree ? 'arvore' : 'pedra', n.x, n.z, P); fx.burst(n.x, n.y + 1, n.z, 16, { c: cc, sp: 5, up: 4, s: .22, life: .8 }); } else if (Math.random() < .35) this.gain({ [tree ? 'madeira' : n.kind]: 1 });
  }
  deplete(n) { n.alive = false; n.back = this.s.time + 150; if (n.col) n.col.on = false; W.setInst(n, 0); if (n.type === 'arvore' && n.x < 1000) W.refreshStumps(); }
  regrow() { const P = this.player.pos; for (const n of W.nodes) if (!n.alive && this.s.time > n.back && Math.hypot(n.x - P.x, n.z - P.z) > 14) { n.alive = true; n.hp = n.maxHp; if (n.col) n.col.on = true; W.setInst(n); if (n.type === 'arvore') W.refreshStumps(); } }
  /* ---------- interação ---------- */
  findPrompt() {
    const P = this.player.pos; if (this.cine || this.player.st === 'morto') return null; let best = null, bs = 1e9; const tryIt = (x, z, r, y, o, pri = 0) => { const d = Math.hypot(P.x - x, P.z - z); if (d < r && Math.abs(P.y - y) < 2.6 && d - pri < bs) { bs = d - pri; best = o; } };
    if (this.enemies.threat(P, 12)) return null;
    for (const n of this.npcs) tryIt(n.x, n.z, 2.9, n.y, { t: 'npc', id: n.id, a: 'Falar com', n: NPCS[n.id].n, x: n.x, y: n.y + 2.4, z: n.z }, 2);
    for (const c of W.chests) if (!this.s.chests[c.id]) tryIt(c.x, c.z, 2.3, c.y, { t: 'bau', c, a: 'Abrir', n: 'Baú', x: c.x, y: c.y + 1.2, z: c.z }, 2);
    for (const f of W.fires) if (f.id) tryIt(f.x, f.z, 2.5, f.y, { t: 'fogo', f, a: this.s.fires[f.id] ? 'Descansar em' : 'Acender fogueira', n: f.nome, x: f.x, y: f.y + 1.5, z: f.z }, .5);
    for (const g in W.gates) { const G = W.gates[g]; if (G.col.on && !this.boss) tryIt(G.x, G.z, 7.5, G.y, g === 'ninho' ? (this.count('apito') ? { t: 'porta', g, a: 'Tocar o', n: 'Apito de osso' } : { t: 'fechado', a: 'Névoa densa', n: 'Não dá para passar' }) : (this.quest('m3') >= 1 ? { t: 'porta', g, a: 'Atravessar a', n: 'Névoa gelada' } : { t: 'fechado', a: 'Névoa gelada', n: 'Ainda não é hora' }), -2); }
    for (const p of W.passagens) if (!p.cn || p.cn()) tryIt(p.x, p.z, 3.1, p.y, { t: 'passagem', p, a: p.para ? 'Entrar em' : 'Voltar para', n: p.para ? ZONA[p.para].nome : p.zona === 'oficina' ? 'Vale da Sucata' : 'Ilha de Brumal', x: p.x, y: p.y + 2.4, z: p.z }, .8);
    for (const n of W.nodes) if (n.type === 'planta' && n.alive && Math.abs(n.x - P.x) < 2 && Math.abs(n.z - P.z) < 2) tryIt(n.x, n.z, 1.9, n.y, { t: 'planta', node: n, a: 'Colher', n: ITEMS[n.kind].n, x: n.x, y: n.y + 1, z: n.z });
    return best;
  }
  use(p) {
    if (!p) return; const P = this.player;
    if (p.t === 'npc') { P.yaw = Math.atan2(p.x - P.pos.x, p.z - P.pos.z); this.ui.talk(p.id); }
    if (p.t === 'bau') { const c = p.c; this.s.chests[c.id] = 1; play('bau'); rumble(.4, 120); fx.burst(c.x, c.y + .8, c.z, 18, { c: ['#ffd45e', '#fff3c4'], sp: 2.4, up: 5, s: .11, life: .9 }); this.gain(CHESTS[c.id]); this.event('bau'); this.save(); }
    if (p.t === 'fogo') { if (!this.s.fires[p.f.id]) { this.s.fires[p.f.id] = 1; play('fogueira'); fx.burst(p.f.x, p.f.y + .5, p.f.z, 26, { c: ['#ffb43c', '#ff7a2a', '#ffe9a8'], sp: 2, up: 6, g: 3, life: .9 }); this.ui.region(p.f.nome, 'Fogueira acesa'); } this.rest(p.f); this.ui.fire(p.f); }
    if (p.t === 'planta') { play('item'); this.gain({ [p.node.kind]: 1 }); this.deplete(p.node); fx.burst(p.x, p.y - .5, p.z, 6, { c: [ITEMS[p.node.kind].cor, '#6f9a4a'], sp: 2, up: 2 }); }
    if (p.t === 'porta') { this.s.gates[p.g] = 1; W.gates[p.g].col.on = false; play('porta'); if (p.g === 'ninho') { play('uivo'); } fx.burst(W.gates[p.g].x, W.gates[p.g].y + 2, W.gates[p.g].z, 40, { c: ['#dfeceb', '#a9cbca'], sp: 5, up: 3, g: -1, s: .4, life: 1.4 }); this.ui.toast('A névoa abriu passagem.', 'big'); this.save(); }
    if (p.t === 'passagem') this.passar(p.p);
    if (p.t === 'fechado') play('nao');
  }
  /* ---------- regiões novas ---------- */
  irAte(o) { const x = o.pos.x, y = o.pos.y, z = o.pos.z; this.ui.fade(() => { if (x > 1000) this.abrir(zonaDe(x)); for (const e of [...this.enemies.list]) if (!e.c.arena) this.enemies.remove(e); this.chegar({ x: x + 1.2, y: heightAt(x + 1.2, z + 1.2) > y - 1.5 ? Math.max(y, heightAt(x + 1.2, z + 1.2)) : y, z: z + 1.2, yaw: Math.PI }); }); }
  abrir(id) { if (zonaPronta(id)) return; construirZona(id, this.scene); this.enemies.novos(); }
  passar(p) { if (this.passando) return; this.passando = 1; play('porta'); rumble(.4, 160); this.player.lock = null; this.cine = 1; this.ui.fade(() => { this.passando = 0; this.cine = 0; for (const e of [...this.enemies.list]) if (!e.c.arena) this.enemies.remove(e); this.enemies.clearShots(); if (p.para) { this.abrir(p.para); this.chegar({ x: OX(p.para), y: heightAt(OX(p.para), 75), z: 75, yaw: Math.PI }); } else { const q = W.passagens.find(k => k.para === p.zona); if (q.x > 1000) this.abrir(zonaDe(q.x)); const d = q.tipo === 'barco' ? 2.4 : 3; this.chegar({ x: q.x + Math.sin(q.ry) * d * (q.tipo === 'barco' ? -1 : 1), y: q.y, z: q.z + Math.cos(q.ry) * d * (q.tipo === 'barco' ? -1 : 1), yaw: q.tipo === 'barco' ? q.ry + Math.PI : q.ry }); } this.save(); }); }
  chegar(o) { const p = this.player; p.pos.set(o.x, o.y + .3, o.z); p.vel.set(0, 0, 0); p.yaw = o.yaw; p.lock = null; p.cam.yaw = o.yaw; p.cam.x = o.x; p.cam.y = o.y + 1.6; p.cam.z = o.z; if (p.st !== 'morto') p.st = 'livre'; }
  rest(f) { this.s.fire = f.id; this.calc(); this.player.hp = this.st.hp; this.player.dodgeCd = this.player.heavyCd = this.player.guarda = 0; if (this.count('pocao') < 3) { this.s.inv.pocao = 3; } this.enemies.resetAll(); this.ui.hot(); this.save(); play('fogueira'); }
  travel(id) { const f = W.fires.find(k => k.id === id); this.ui.close(); this.ui.fade(() => { if (f.zona) this.abrir(f.zona); this.place(f); this.s.fire = id; this.enemies.resetAll(); this.save(); }); }
  place(f) { const p = this.player; p.pos.set(f.x + 1.6, f.y + .3, f.z + 2.4); p.vel.set(0, 0, 0); p.yaw = Math.PI; p.lock = null; p.cam.yaw = Math.PI; p.cam.x = p.pos.x; p.cam.y = p.pos.y + 1.6; p.cam.z = p.pos.z; p.st = 'livre'; }
  craft(r, n = 1) { if (!this.has(r.need)) { play('nao'); return false; } for (const k in r.need) this.take(k, r.need[k]); this.gain({ [r.out]: n }); play(/pocao|assado/.test(r.out) ? 'cura' : 'forja'); this.save(); return true; }
  /* ---------- chefes ---------- */
  bossTick() {
    const P = this.player.pos; if (this.boss) { if (this.boss.dead) return; return; }
    for (const [g, type, q] of [['ninho', 'barao', 'm2'], ['trono', 'colosso', 'm3']]) {
      const pl = PLACES[g], d = Math.hypot(P.x - pl.x, P.z - pl.z); let e = this.enemies.list.find(k => k.type === type && !k.dead); if (this.s.bosses[type] && !(e && e.net && this.rede.on && this.rede.t - e.net.T < 3)) continue;
      if (!e && d < 70) { const gap = Math.atan2(W.gates[g].z - pl.z, W.gates[g].x - pl.x); e = this.enemies.make({ type, x: pl.x - Math.cos(gap) * 9, z: pl.z - Math.sin(gap) * 9, i: 1, boss: 1, dead: 0, ry: Math.atan2(Math.cos(gap), Math.sin(gap)) }); }
      if (e && d < pl.r - 4 && this.player.st !== 'morto') { this.boss = e; W.gates[g].col.on = true; this.arena = g; e.st = 'rugido'; e.t = 0; this.ui.boss(e); play('rugido'); play('porta'); this.player.lock = e; if (this.quest(q) === 0 && !this.s.q[q]) { this.s.q[q] = { s: 1, n: 0 }; } this.ui.quest(); }
    }
  }
  bossDown(e) { this.s.bosses[e.type] = 1; W.gates[this.arena || (e.type === 'barao' ? 'ninho' : 'trono')].col.on = false; this.boss = null; this.ui.boss(null); setTimeout(() => this.ui.region(e.c.n, 'Caiu diante de um errante'), 900); for (const k of this.enemies.list) if (k.sp.temp && !k.dead) this.enemies.kill(k); this.save(); }
  onDeath() { this.s.deaths++; const lost = Math.floor(this.s.lascas * .2); this.s.lascas -= lost; this.ui.lvl(); setTimeout(() => this.ui.dead(lost), 1500); }
  respawn() { const f = W.fires.find(k => k.id === this.s.fire) || W.fires[0]; if (f.zona) this.abrir(f.zona); if (this.boss) { this.boss = null; this.ui.boss(null); if (this.arena) W.gates[this.arena].col.on = !this.s.gates[this.arena]; } this.enemies.resetAll(); for (const e of [...this.enemies.list]) this.enemies.remove(e); this.place(f); this.calc(); this.player.hp = this.st.hp; this.player.dodgeCd = this.player.heavyCd = this.player.guarda = 0; if (this.count('pocao') < 3) this.s.inv.pocao = 3; this.ui.hot(); this.save(); }
  slow(d, k) { if (this.rede && this.rede.on && d > .1) return; this.slowT = d; this.slowK = k; }
  dps(d) { this.dpsA.push([this.s.time, d]); }
  diffDmg() { return [.6, 1, 1.45][settings.dif]; } pace() { return [1.4, 1, .75][settings.dif]; }
  /* ---------- névoa do mapa ---------- */
  reveal() { const P = this.player.pos, c = 16; if (P.x > 1000) return; const i0 = Math.floor((P.x + 272) / c), j0 = Math.floor((P.z + 272) / c); for (let j = -3; j <= 3; j++) for (let i = -3; i <= 3; i++) if (i * i + j * j < 11) { const a = i0 + i, b = j0 + j; if (a >= 0 && b >= 0 && a < 34 && b < 34) this.fogM[b * 34 + a] = 1; } }
  goal() { // para onde a bússola aponta
    if (this.player.pos.x > 1000) { const z = zonaDe(this.player.pos.x); return W.passagens.find(p => !p.para && p.zona === z) || null; }
    const q = this.s.q; const cur = ['m1', 'm2', 'm3'].find(k => q[k] && q[k].s < 3); if (cur) { if (q[cur].s === 2) return this.npcs.find(n => n.id === 'candela'); const a = QUESTS[cur].at; if (cur === 'm2' && Math.hypot(this.player.pos.x - PLACES.ninho.x, this.player.pos.z - PLACES.ninho.z) < 30) return PLACES.ninho; if (cur === 'm3' && Math.hypot(this.player.pos.x - PLACES.trono.x, this.player.pos.z - PLACES.trono.z) < 32) return PLACES.trono; return { x: a[0], z: a[1] }; } if (!(q.m3 && q.m3.s === 3)) return this.npcs.find(n => n.id === 'candela'); return null;
  }
  save() { if (!this.ready) return false; const s = this.s, P = this.player; s.hp = P.st === 'morto' ? null : Math.round(P.hp); s.pos = P.st === 'morto' || this.boss || this.cine ? null : [+P.pos.x.toFixed(1), +P.pos.y.toFixed(1), +P.pos.z.toFixed(1)]; s.fog = Array.from(this.fogM).join('').replace(/(.)\1*/g, (m, c) => c + m.length + ','); return Store.set(KEY, JSON.stringify(s)); }
  static has() { try { const s = JSON.parse(Store.get(KEY)); return s && s.v === 1 ? s : null; } catch (e) { return null; } }
  exportCode() { this.save(); return 'BRUMAL1.' + btoa(unescape(encodeURIComponent(JSON.stringify(this.s)))); }
  static importCode(t) { try { t = t.trim(); if (!t.startsWith('BRUMAL1.')) return false; const s = JSON.parse(decodeURIComponent(escape(atob(t.slice(8))))); if (s.v !== 1 || !s.inv || !s.eq) return false; return Store.set(KEY, JSON.stringify(s)); } catch (e) { return false; } }
  start(load) {
    const f = fresh(), s = load ? Game.has() : null; this.s = s ? { ...f, ...s, at: { ...f.at, ...s.at }, eq: { ...f.eq, ...s.eq } } : f; for (const k in this.s.inv) if (!ITEMS[k]) delete this.s.inv[k]; if (!s || !s.best) for (const b in this.s.bosses) this.s.best[b] = 1; for (const k in this.s.eq) if (this.s.eq[k] && !this.s.inv[this.s.eq[k]]) this.s.eq[k] = k === 'arma' ? 'espada_velha' : null;
    this.fogM.fill(0); if (this.s.fog) { let i = 0; for (const p of this.s.fog.split(',')) if (p) { const n = +p.slice(1); if (p[0] === '1') this.fogM.fill(1, i, i + n); i += n; } }
    this.calc(); this.boss = null; this.cine = 0; const p = this.player; p.heldK = null; p.build(); p.hp = this.s.hp || this.st.hp; p.dodgeCd = p.heavyCd = p.guarda = 0; const fr = W.fires.find(k => k.id === this.s.fire) || W.fires[0]; if (fr.zona) this.abrir(fr.zona); this.place(fr); if (this.s.pos) { if (this.s.pos[0] > 1000) this.abrir(zonaDe(this.s.pos[0])); p.pos.set(...this.s.pos); p.pos.y += .2; p.cam.x = p.pos.x; p.cam.y = p.pos.y + 1.6; p.cam.z = p.pos.z; }
    for (const g in W.gates) W.gates[g].col.on = !this.s.gates[g]; for (const n of W.nodes) if (!n.alive) { n.alive = true; n.hp = n.maxHp; if (n.col) n.col.on = true; W.setInst(n); } W.refreshStumps(); this.enemies.resetAll(); for (const e of [...this.enemies.list]) this.enemies.remove(e); this.ready = true; this.ui.all();
  }
}
