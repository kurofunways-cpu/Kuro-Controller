import { boot } from './run.mjs'; const p = await boot({ w: 900, h: 420 });
console.log(await p.evaluate(() => JSON.stringify({ semLugar: B.semLugar, spawns: B.G.enemies.spawns.length, best: Object.keys(B.ENEMIES).length })));
await p.start(false); await p.evaluate(() => { B.step(30); }); await p.shot('z_vila');
await p.done();
