import { boot } from './run.mjs'; const est = +(process.env.ESTILO || 0); const p = await boot({ w: 844, h: 390, dpr: 1.4 }); await p.start(false);
await p.evaluate(() => { const G = B.G; for (const k in B.ITEMS) if (/arma|corpo|acess/.test(B.ITEMS[k].t) && Math.random() < .6) G.s.inv[k] = 1; G.s.inv.norte = 1; G.s.inv.serra = 1; G.s.inv.catana = 1; let i = 0; for (const k in B.ENEMIES) { if (i++ % 3 !== 1 && B.ENEMIES[k].papel !== 'treino') G.s.best[k] = i % 5; } G.s.lascas = 500; G.s.lvl = 9; G.calc(); B.step(20); });
const roda = async (n = 8) => { for (let i = 0; i < n; i++) { await p.evaluate(() => B.draw(.05)); await p.waitForTimeout(20); } };
const t = async (n, f) => { await p.evaluate(f); await p.waitForTimeout(120); await roda(26); await p.screenshot({ path: `shots/t${est}_${n}.png` }); };
await t('best', () => B.ui.menu('bestiario')); await t('best2', () => { B.ui.bs = 'rei_sem_reino' in B.ENEMIES ? 'rei_sem_reino' : 'fenrir'; B.ui.menu('bestiario'); });
await t('moch', () => { B.ui.menu('mochila'); const b = document.querySelector('[data-k=serra]'); b.click(); }); await t('errante', () => B.ui.menu('errante')); await t('mapa', () => B.ui.menu('mapa')); await t('roupas', () => { B.ui.close(); B.ui.shop('roupas'); }); await t('armas', () => { B.ui.close(); B.ui.shop('armas'); });
await p.done();
