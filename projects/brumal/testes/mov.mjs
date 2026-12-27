import { boot } from './run.mjs'; const p = await boot({ w: 1600, h: 900 });
await p.start(); await p.evaluate(() => { B.step(20); document.querySelector('#hud').style.display = document.querySelector('#touch').style.display = 'none'; });
await p.evaluate(() => {
  const { THREE, renderer, G } = B; const P = G.player, R = P.rig; const sc = new THREE.Scene(); sc.background = new THREE.Color('#9fc4c4'); sc.add(new THREE.HemisphereLight('#fff', '#887', 2)); const d = new THREE.DirectionalLight('#fff', 2.4); d.position.set(3, 6, 5); sc.add(d); sc.add(R.mesh); const fl = new THREE.Mesh(new THREE.PlaneGeometry(20, 20).rotateX(-Math.PI / 2), new THREE.MeshLambertMaterial({ color: '#8a9' })); sc.add(fl);
  const out = document.createElement('canvas'); out.width = 1600; out.height = 900; const x = out.getContext('2d'); const cam = new THREE.PerspectiveCamera(30, 200 / 225, .1, 50); renderer.setPixelRatio(1); renderer.setSize(200, 225, false); renderer.shadowMap.enabled = false; let n = 0;
  const shot = (t, side) => { R.mesh.position.set(0, 0, 0); R.mesh.rotation.y = 0; R.mesh.visible = true; if (side) cam.position.set(5.2, 1.5, .4); else cam.position.set(3, 2, -4.4); cam.lookAt(0, .95, 0); cam.updateProjectionMatrix(); renderer.render(sc, cam); const X = (n % 8) * 200, Y = Math.floor(n / 8) * 225; x.drawImage(renderer.domElement, X, Y); x.fillStyle = '#123'; x.font = '14px sans-serif'; x.fillText(t, X + 6, Y + 16); n++; };
  const run = (o, secs) => { for (let i = 0; i < secs * 60; i++) { o.yaw = (o.yaw || 0) + (o.turn || 0) / 60; B.pose.poseHuman(R, o, 1 / 60); R.finish(o.k || 24, 1 / 60); } };
  const base = { fwd: 0, side: 0, ground: 1, vy: 0, armed: 1, yaw: 0 };
  let o = { ...base, fwd: 5.3 }; run(o, 1.5); for (let i = 0; i < 6; i++) { run(o, .08); shot('trote ' + i, 1); } o = { ...base, fwd: 2 }; run(o, 1); shot('andar', 1); run(o, .25); shot('andar', 1);
  o = { ...base, fwd: 8.4, run: 1 }; run(o, 1.5); for (let i = 0; i < 6; i++) { run(o, .07); shot('corrida ' + i, 1); } o.turn = 2.6; run(o, .5); shot('curva'); o.turn = -2.6; run(o, .6); shot('curva');
  o = { ...base, fwd: 0 }; run(o, .07); shot('freia', 1); run(o, .1); shot('freia', 1); run(o, 1); shot('parado'); run(o, 7.2); shot('gesto 1'); run(o, 9); shot('gesto 2'); run(o, 9); shot('gesto 3'); run(o, 9); shot('gesto 4'); o.tired = 1; run(o, 1); shot('cansado', 1);
  o = { ...base, fwd: 6, ground: 0, vy: 7 }; run(o, .15); shot('salto', 1); o.vy = 1; run(o, .15); shot('salto', 1); o.vy = -8; run(o, .3); shot('queda', 1); o.ground = 1; o.vy = 0; o.fwd = 0; run(o, .06); shot('pouso', 1); run(o, .12); shot('pouso', 1); o = { ...base, side: 3, guard: 1 }; run(o, .8); shot('lado'); o = { ...base, guard: 1 }; run(o, .8); shot('guarda'); o.block = 1; run(o, .5); shot('bloqueio');
  out.style.cssText = 'position:fixed;inset:0;z-index:99'; document.body.appendChild(out);
});
await p.screenshot({ path: 'shots/mov.png' }); await p.done();
