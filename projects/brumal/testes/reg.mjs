import { boot } from './run.mjs'; const p = await boot();
await p.start(); const spots = process.argv[2] ? JSON.parse(process.argv[2]) : [['bosque', -80, 0, -1.6], ['acamp', -92, -12, -2.2], ['ninho', -140, -88, 3.6], ['pedreira', 88, 16, 1.6], ['brejo', -6, 116, -.3], ['neve', 4, -104, 3.1], ['trono', 48, -160, 2.6], ['pier', 58, 168, .5]];
for (const [n, x, z, yaw, cand, day] of spots) {
  await p.evaluate(([x, z, yaw, cand, day]) => { const P = B.G.player; P.pos.set(x, B.heightAt(x, z) + .3, z); P.vel.set(0, 0, 0); P.hp = 9999; P.yaw = yaw; P.cam.yaw = yaw; P.cam.pitch = .22; P.lock = null; B.G.s.candeia = cand ?? 0; B.G.s.day = day ?? .4; P.inv = 99; B.step(75, 1 / 30); document.querySelector('#region').classList.remove('on'); }, [x, z, yaw, cand, day]); await p.shot('r_' + n);
}
console.log(await p.evaluate(() => JSON.stringify(B.info()))); await p.done();
