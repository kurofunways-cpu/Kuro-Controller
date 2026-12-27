import { boot } from './run.mjs'; const p = await boot(); await p.start();
const r = await p.evaluate((MODE) => {
  const { G, press, step } = B, P = G.player, out = []; const place = (x, z) => { P.pos.set(x, B.heightAt(x, z) + .2, z); P.vel.set(0, 0, 0); P.hp = G.st.hp; P.sta = G.st.sta; P.st = 'livre'; P.lock = null; };
  // bot: apara quando o golpe está para acertar, ataca no resto
  window.fight = (type, o = {}) => {
    G.enemies.resetAll(); G.enemies.spawns.forEach(s => { s.gone0 = s.gone; s.gone = 1; }); const x = o.x ?? 60, z = o.z ?? -10; place(x, z); const e = G.enemies.make({ type, x: x + 5, z, i: 3, dead: 0, boss: 1 }); if (e.c.boss) { G.boss = e; e.st = 'caça'; } e.cd = .3; P.lock = e; let t = 0, parry = 0, dodge = 0, hit = 0, blk = 0; const h0 = P.hurt.bind(P); P.hurt = (...a) => { const r = h0(...a); if (r === 'aparo') parry++; else if (r === 'esquiva') dodge++; else if (r === 'bloqueio') blk++; else hit++; return r; }; const hp0 = P.hp; let min = P.hp; const states = {}, atks = {};
    while (t < (o.max || 60) && !e.dead && P.st !== 'morto') {
      for (const a of ['atk', 'heavy', 'block', 'dodge']) press(a, 0); press('none', 0); const threats = G.enemies.list.filter(k => k.st === 'golpe' && k.atk); let act = null;
      for (const k of threats) { const a = k.atk, w = a.w / k.rate, s = a.s / (a.jump || a.dash || a.leap ? 1 : k.rate); const tl = a.area || a.jump ? w + s - k.t : a.shoot ? 99 : a.leap ? w + s * .5 - k.t : a.dash ? w + .22 - k.t : a.spin ? w + s * .45 - k.t : w + s * .3 - k.t; atks[a.id] = 1; if (o.passive) continue; if (a.parry && tl < .16 && tl > -.02) act = 'block'; else if (!a.parry && tl < .2 && tl > 0) act = 'dodge'; }
      if (o.parry === false && act === 'block') act = null; if (!act && !o.passive && (t * 60 | 0) % 9 === 0) act = e.stunned() && P.sta > 40 && Math.random() < .3 ? 'heavy' : 'atk'; if (act) press(act, 1);
      step(1); t += 1 / 60; if (P.lock !== e) P.lock = e.dead ? null : e; min = Math.min(min, P.hp); states[e.st] = (states[e.st] || 0) + 1; if (o.god) P.hp = G.st.hp;
    }
    P.hurt = h0; for (const a of ['atk', 'heavy', 'block', 'dodge']) press(a, 0); G.boss = null; B.ui.boss(null); return { type, t: +t.toFixed(1), morto: !!e.dead, hpE: Math.round(e.hp), min: Math.round(min), eu: P.st, parry, dodge, blk, hit, atks: Object.keys(atks).join(), states };
  };
  if (MODE === 'boss') { const set = (l, a, c) => { G.s.lvl = l; G.s.inv[a] = 1; G.s.inv[c] = 1; G.eq.arma = a; G.eq.corpo = c; G.calc(); }; set(5, 'espada_cobre', 'gibao'); out.push(fight('barao', { x: -148, z: -104, max: 150 })); out.push({ semAparo: 1, ...fight('barao', { x: -148, z: -104, max: 90, parry: false }) }); out.push({ passivo: 1, ...fight('barao', { x: -148, z: -104, max: 60, passive: 1, god: 1 }) }); set(10, 'machadao', 'armadura_ferro'); G.s.at.vida = 5; G.calc(); out.push(fight('colosso', { x: 62, z: -178, max: 200 })); out.push({ passivo: 1, ...fight('colosso', { x: 62, z: -178, max: 60, passive: 1, god: 1 }) }); return out; }
  for (const ty of ['ladrao', 'bruto', 'atirador', 'gosma', 'pedregulho', 'lobo']) out.push(fight(ty)); for (const ty of ['ladrao', 'bruto', 'lobo']) out.push({ passivo: 1, ...fight(ty, { passive: 1, max: 25 }) });
  return out;
}, process.argv[2]); r.forEach(x => console.log(JSON.stringify(x))); await p.done();
