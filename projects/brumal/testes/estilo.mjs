// troca de estilo: tela inicial, ajustes, volta ao jogo no mesmo lugar, progresso igual
import { boot } from './run.mjs'; const p = await boot({ w: 844, h: 390, dpr: 1.5 }); // sem estilo: gravar no script de início confunde o localStorage do navegador de teste await p.waitForTimeout(600);
const roda = async (n = 10) => { for (let i = 0; i < n; i++) { await p.evaluate(() => B.draw && B.draw(.05)); await p.waitForTimeout(20); } };
const q = () => p.evaluate(() => ({ estilo: document.body.dataset.estilo || '0', cfg: JSON.parse(localStorage.brumal_cfg || '{}').estilo, tela: B.ui.scr ? B.ui.scr.k || B.ui.scr : null, x: +B.G.player.pos.x.toFixed(1), z: +B.G.player.pos.z.toFixed(1), lascas: B.G.s && B.G.s.lascas, arma: B.G.eq && B.G.eq.arma, titulo: !!document.querySelector('#title:not([hidden])') }));
await p.evaluate(() => B.step(3)); await roda(); await p.screenshot({ path: 'shots/e_titulo0.png' }); console.log('início', JSON.stringify(await q()));
console.log(await p.evaluate(() => [...document.querySelectorAll('button')].filter(b => b.offsetParent).map(b => b.textContent.trim().slice(0, 40) + '|' + (b.dataset.a || b.dataset.k || b.id || '')).join('\n')));
await p.evaluate(() => [...document.querySelectorAll('button')].find(b => b.offsetParent && /Estilo/.test(b.textContent)).click()); await roda(); await p.screenshot({ path: 'shots/e_escolha.png' });
console.log(await p.evaluate(() => [...document.querySelectorAll('button')].filter(b => b.offsetParent).map(b => b.textContent.trim().slice(0, 60)).join(' / ')));
const troca = async (f, nome) => { const t0 = await p.evaluate(() => performance.timeOrigin); await p.evaluate(f); await p.waitForFunction(t => performance.timeOrigin !== t && window.B && document.body.dataset.scr, t0, { timeout: 60000, polling: 100 }); await p.waitForTimeout(700); await p.evaluate(() => B.step(3)); await roda(); console.log(nome, JSON.stringify(await q()), await p.evaluate(() => document.body.dataset.scr)); await p.screenshot({ path: 'shots/e_' + nome + '.png' }); };
const mais = () => { const l = [...document.querySelectorAll('.set')].find(d => d.dataset.o === 'estilo'); l.querySelectorAll('button')[1].click(); };
await troca(() => [...document.querySelectorAll('button')].find(b => b.offsetParent && /Sombrio/.test(b.textContent)).click(), 'titulo1');
// começa, muda algo, vai a outro lugar e troca pelos ajustes
await p.start(false); await p.evaluate(() => { const { G, step } = B; G.enemies.stream = () => { }; for (const e of [...G.enemies.list]) G.enemies.remove(e); G.s.lascas = 777; G.s.inv.espadao = 1; G.equip('espadao'); G.s.tips = {}; G.player.pos.set(-60, B.heightAt(-60, 20) + .1, 20); step(30); B.ui.menu('ajustes'); }); await roda(); await p.screenshot({ path: 'shots/e_ajustes.png' }); console.log('antes', JSON.stringify(await q()));
console.log(await p.evaluate(() => [...document.querySelectorAll('button')].filter(b => b.offsetParent).map(b => b.textContent.trim().slice(0, 40)).join(' / ')));
await troca(mais, 'volta0'); await p.evaluate(() => { B.step(5); B.ui.menu('ajustes'); }); await roda(4); await troca(mais, 'volta1');
await p.done();
