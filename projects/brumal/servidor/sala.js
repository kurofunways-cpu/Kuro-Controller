// Salas do Brumal: cada código é um Durable Object que repassa mensagens entre quem está perto.
// Não existe limite de jogadores no código. O que limita é a cota diária do plano da conta.
import { DurableObject } from 'cloudflare:workers';
const LETRAS = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789', CORS = { 'access-control-allow-origin': '*', 'access-control-allow-methods': 'GET, OPTIONS', 'cache-control': 'no-store' };
const json = (o, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { 'content-type': 'application/json', ...CORS } });
const novoCodigo = () => { const b = crypto.getRandomValues(new Uint8Array(5)); return [...b].map(x => LETRAS[x % LETRAS.length]).join(''); };
export default {
  async fetch(req, env) {
    const u = new URL(req.url), p = u.pathname.split('/').filter(Boolean); if (req.method === 'OPTIONS') return new Response(null, { headers: CORS });
    if (p[0] === 'nova') { for (let i = 0; i < 6; i++) { const c = novoCodigo(); if (await env.SALA.get(env.SALA.idFromName(c)).criar()) return json({ codigo: c }); } return json({ erro: 'tente de novo' }, 503); }
    if (p[0] === 'sala' && /^[A-Z0-9]{5}$/.test(p[1] || '')) { const s = env.SALA.get(env.SALA.idFromName(p[1])); if (req.headers.get('upgrade') === 'websocket') return s.fetch(req); return json(await s.ver()); }
    return json({ jogo: 'Brumal', ok: true });
  },
};
const LONGE = 130, DIAS = 30 * 864e5;
const n = v => (typeof v === 'number' && isFinite(v) ? v : 0), txt = (v, m) => String(v ?? '').replace(/[\u0000-\u001f<>&"'`]/g, '').slice(0, m);
export class Sala extends DurableObject {
  constructor(ctx, env) { super(ctx, env); this.pos = new Map(); this.sujo = false; this.rel = null; for (const w of ctx.getWebSockets()) { const a = w.deserializeAttachment(); if (a) this.pos.set(w, { ...a, s: null, fila: [], cota: 0 }); } }
  async criar() { if (await this.ctx.storage.get('criada')) return false; await this.ctx.storage.put('criada', Date.now()); await this.ctx.storage.setAlarm(Date.now() + DIAS); return true; }
  async ver() { const c = await this.ctx.storage.get('criada'); return c ? { existe: true, jogadores: this.ctx.getWebSockets().length } : { existe: false }; }
  // salas sem ninguém por 30 dias somem
  async alarm() { if (this.ctx.getWebSockets().length) await this.ctx.storage.setAlarm(Date.now() + DIAS); else await this.ctx.storage.deleteAll(); }
  async fetch() {
    if (!(await this.ctx.storage.get('criada'))) return json({ erro: 'sala não existe' }, 404); await this.ctx.storage.setAlarm(Date.now() + DIAS);
    const par = new WebSocketPair(), w = par[1]; this.ctx.acceptWebSocket(w); let id = 0; for (const q of this.pos.values()) id = Math.max(id, q.id); id++; const a = { id, i: null }; w.serializeAttachment(a); this.pos.set(w, { ...a, s: null, fila: [], cota: 0 });
    w.send(JSON.stringify({ t: 'oi', id, gente: [...this.pos.values()].filter(q => q.i && q.id !== id).map(q => ({ id: q.id, i: q.i })) })); return new Response(null, { status: 101, webSocket: par[0] });
  }
  todos(m, fora) { const s = typeof m === 'string' ? m : JSON.stringify(m); for (const [w] of this.pos) if (w !== fora) try { w.send(s); } catch { } }
  perto(a, b) { return a.s && b.s && Math.abs(a.s[0] - b.s[0]) < LONGE && Math.abs(a.s[2] - b.s[2]) < LONGE; }
  webSocketMessage(w, m) {
    const eu = this.pos.get(w); if (!eu || typeof m !== 'string' || m.length > 12000) return; const agora = Date.now(); if (agora - (eu.jan || 0) > 1000) { eu.jan = agora; eu.cota = 0; } if (++eu.cota > 60) return; let d; try { d = JSON.parse(m); } catch { return; }
    if (d.t === 'i') { const e = d.i || {}; eu.i = { n: txt(e.n, 14) || 'Errante', e: Object.fromEntries(['arma', 'corpo', 'a1', 'a2', 'a3'].map(k => [k, e.e && e.e[k] ? txt(e.e[k], 24) : null])), c: e.c ? 1 : 0, g: e.g ? 1 : 0, f: e.f ? 1 : 0, l: Math.max(1, Math.min(999, n(e.l) | 0)) }; w.serializeAttachment({ id: eu.id, i: eu.i }); this.todos({ t: 'i', id: eu.id, i: eu.i }, w); return; }
    if (d.t === 's' && Array.isArray(d.s)) { eu.s = d.s.slice(0, 12).map((v, k) => (k === 5 ? txt(v, 30) : n(v))); eu.novo = 1; this.agenda(); return; }
    if (d.t === 'n' && Array.isArray(d.n)) { eu.n = d.n.slice(0, 60); this.agenda(); return; } // criaturas de quem está cuidando delas
    if (d.t === 'f') { this.todos({ t: 'f', id: eu.id, f: n(d.f) | 0 }, w); return; } if (d.t === 'dia') { this.todos({ t: 'dia', d: n(d.d) }, w); return; }
    if (/^(d|a|e|k|h|m)$/.test(d.t)) { d.id = eu.id; const s = JSON.stringify(d); for (const [o, q] of this.pos) if (o !== w && (d.p ? q.id === d.p : this.perto(eu, q))) try { o.send(s); } catch { } }
  }
  // junta tudo em um pacote só, dez vezes por segundo
  agenda() { if (this.rel) return; this.rel = setTimeout(() => { this.rel = null; const L = [...this.pos.entries()]; for (const [w, eu] of L) { if (!eu.s) continue; const s = [], c = []; for (const [, q] of L) { if (q === eu || !this.perto(eu, q)) continue; if (q.novo) s.push([q.id, ...q.s]); if (q.n) c.push([q.id, q.n]); } if (s.length || c.length) try { w.send(JSON.stringify({ t: 'l', s, n: c })); } catch { } } for (const [, q] of L) { q.novo = 0; q.n = null; } }, 100); }
  sai(w) { const q = this.pos.get(w); if (!q) return; this.pos.delete(w); this.todos({ t: 'x', id: q.id }); }
  webSocketClose(w, c) { this.sai(w); try { w.close(c === 1005 || c === 1006 ? 1000 : c, 'até mais'); } catch { } }
  webSocketError(w) { this.sai(w); }
}
