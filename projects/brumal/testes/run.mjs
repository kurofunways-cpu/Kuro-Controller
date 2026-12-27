import { createRequire } from 'module'; const require = createRequire(import.meta.url); import { execSync } from 'child_process';
const { chromium } = require(execSync('npm root -g').toString().trim() + '/playwright');
export async function boot(o = {}) {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const ctx = await b.newContext({ viewport: { width: o.w || 844, height: o.h || 390 }, deviceScaleFactor: o.dpr || 1, hasTouch: !o.desk, isMobile: !o.desk });
  const p = await ctx.newPage(); const errs = []; p.on('pageerror', e => { errs.push(e.message + '\n' + (e.stack || '').split('\n').slice(0, 4).join('\n')); }); p.on('console', m => { if (m.type() === 'error' || m.type() === 'warning') errs.push(m.text().slice(0, 400)); });
  await p.addInitScript(([live, est]) => { if (est !== undefined && est !== null) try { if (!localStorage.getItem('brumal_cfg')) localStorage.setItem('brumal_cfg', JSON.stringify({ estilo: est, ...(window.__cfg || {}) })); } catch (e) { } if (!live) { window.__noloop = 1; window.__stop = 1; } window.__pad = null; navigator.getGamepads = () => window.__pad ? [window.__pad] : []; }, [!!o.live, o.estilo ?? (process.env.ESTILO ? +process.env.ESTILO : null)]); const t0 = Date.now(); await p.goto('file://' + process.cwd() + '/dist/debug.html'); await p.waitForFunction(() => window.B && document.body.dataset.scr === 'titulo', null, { timeout: 120000 }); console.log('boot ms', Date.now() - t0);
  p.errs = errs; p.shot = async (n) => { await p.evaluate(() => B.draw()); await p.screenshot({ path: 'shots/' + n + '.png' }); };
  p.start = async (load = false) => { await p.evaluate((l) => { B.G.start(l); B.ui.close(); B.setScr('jogo'); }, load); };
  p.done = async () => { if (errs.length) console.log('ERROS:\n' + [...new Set(errs)].slice(0, 8).join('\n---\n')); await b.close(); };
  return p;
}
