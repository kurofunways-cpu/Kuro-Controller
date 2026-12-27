import { boot } from './run.mjs'; const p = await boot();
await p.evaluate(() => B.step(3)); await p.shot('titulo');
await p.start(); await p.evaluate(() => B.step(30)); await p.shot('jogo'); console.log(await p.evaluate(() => JSON.stringify(B.info())));
await p.done();
