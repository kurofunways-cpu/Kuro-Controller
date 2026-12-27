// Dois estilos de imagem para o mesmo mundo. 0: blocos (o original). 1: sombrio (modelos esculpidos no Blender, texturas, névoa dourada).
import * as THREE from 'three';
import { inflateSync } from 'three/examples/jsm/libs/fflate.module.js';
const lê = k => { try { if (window.AndroidSave) { const v = window.AndroidSave.get(k); if (v) return v; } } catch (e) { } try { return localStorage.getItem(k); } catch (e) { return null; } };
let cfg = {}; try { cfg = JSON.parse(lê('brumal_cfg') || '{}') || {}; } catch (e) { }
const dados = typeof document !== 'undefined' && document.getElementById ? id => document.getElementById(id) : () => null;
export const NOVO = !!dados('pac');
export const ESTILOS = [{ n: 'Blocos', d: 'Claro e colorido, feito de blocos.' }, { n: 'Sombrio', d: 'Realista e escuro, com névoa dourada.' }];
/* ---------- pacote de modelos ---------- */
let BIN = null, IDX = null; const mem = new Map();
if (NOVO) { document.body.dataset.estilo = '1'; const e = dados('pac'), s = atob(e.textContent.trim()); BIN = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) BIN[i] = s.charCodeAt(i); e.textContent = ''; IDX = JSON.parse(dados('pacI').textContent); }
export const molde = { id: null };
export const tem = k => NOVO && !!IDX.i[k];
export const OSSOS = NOVO ? { gente: IDX.gente, cavalo: IDX.cavalo } : null;
const LIN = new Float32Array(64); for (let i = 0; i < 64; i++) LIN[i] = Math.pow(i / 63, 2.2);
function abre(k) { // dados crus de um modelo
  const [o, n] = IDX.i[k], b = inflateSync(BIN.subarray(o, o + n)), v = new DataView(b.buffer, b.byteOffset, b.length), nv = v.getUint16(0, true), nt = v.getUint16(2, true), lo = [], sz = []; for (let i = 0; i < 3; i++) { lo.push(v.getFloat32(4 + i * 4, true)); sz.push(v.getFloat32(16 + i * 4, true)); } const gc = []; for (let i = 0; i < 5; i++) gc.push(v.getUint16(28 + i * 2, true)); let p = 38;
  const pl16 = n => { const r = new Int32Array(n); let a = 0; for (let i = 0; i < n; i++) { const z = b[p + i] | (b[p + n + i] << 8); a += (z >> 1) ^ -(z & 1); r[i] = a; } p += n * 2; return r; }, pl8 = () => { const r = new Uint8Array(nv); let a = 0; for (let i = 0; i < nv; i++) r[i] = a = (a + b[p + i]) & 255; p += nv; return r; };
  const pos = new Float32Array(nv * 3); for (let k = 0; k < 3; k++) { const q = pl16(nv); for (let i = 0; i < nv; i++) pos[i * 3 + k] = lo[k] + q[i] / 16383 * sz[k]; }
  const ox = pl8(), oy = pl8(), nor = new Int8Array(nv * 4); for (let i = 0; i < nv; i++) { let x = ox[i] / 63 * 2 - 1, y = oy[i] / 63 * 2 - 1, z = 1 - Math.abs(x) - Math.abs(y); if (z < 0) { const a = x; x = (1 - Math.abs(y)) * (x >= 0 ? 1 : -1); y = (1 - Math.abs(a)) * (y >= 0 ? 1 : -1); } const l = 127 / (Math.hypot(x, y, z) || 1); nor[i * 4] = x * l; nor[i * 4 + 1] = y * l; nor[i * 4 + 2] = z * l; }
  const g = pl8(), r = pl8(), bb = pl8(), col = new Float32Array(nv * 3); for (let i = 0; i < nv; i++) { col[i * 3] = LIN[(r[i] + g[i]) & 63]; col[i * 3 + 1] = LIN[g[i] & 63]; col[i * 3 + 2] = LIN[(bb[i] + g[i]) & 63]; }
  const m = pl8(), mx = new Uint8Array(nv * 4), i0 = pl8(), i1 = pl8(), f = pl8(), si = new Uint8Array(nv * 4), sw = new Uint8Array(nv * 4); let q = 0; for (let i = 0; i < nv; i++) { mx[i * 4] = m[i]; if (m[i] === 14 || m[i] === 20 || m[i] === 21) { const c = q++ & 3; mx[i * 4 + 1] = c === 1 || c === 2 ? 255 : 0; mx[i * 4 + 2] = c > 1 ? 255 : 0; } si[i * 4] = i0[i]; si[i * 4 + 1] = i1[i]; sw[i * 4 + 1] = Math.round(f[i] / 30 * 255); sw[i * 4] = 255 - sw[i * 4 + 1]; }
  const ix = pl16(nt * 3), idx = new Uint16Array(ix); return { nv, nt, pos, nor, col, mx, si, sw, idx, gc };
}
function geometria(L, pele) { // L: [{m, fora:Set}] ; junta peças numa geometria só
  let nv = 0, nt = 0; for (const { m, fora } of L) { nv += m.nv; m.gc.forEach((n, g) => { if (!fora || !fora.has(g)) nt += n; }); }
  const pos = new Float32Array(nv * 3), nor = new Int8Array(nv * 4), col = new Float32Array(nv * 3), mx = new Uint8Array(nv * 4), si = pele && new Uint8Array(nv * 4), sw = pele && new Uint8Array(nv * 4), idx = new (nv > 65535 ? Uint32Array : Uint16Array)(nt * 3); let v = 0, t = 0;
  for (const { m, fora } of L) { pos.set(m.pos, v * 3); nor.set(m.nor, v * 4); col.set(m.col, v * 3); mx.set(m.mx, v * 4); if (pele) { si.set(m.si, v * 4); sw.set(m.sw, v * 4); } let a = 0; m.gc.forEach((n, g) => { if (!fora || !fora.has(g)) for (let i = a * 3; i < (a + n) * 3; i++) idx[t++] = m.idx[i] + v; a += n; }); v += m.nv; }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(pos, 3)); g.setAttribute('normal', new THREE.BufferAttribute(nor, 4, true)); g.setAttribute('color', new THREE.BufferAttribute(col, 3)); g.setAttribute('mx', new THREE.BufferAttribute(mx, 4)); if (pele) { g.setAttribute('skinIndex', new THREE.BufferAttribute(si, 4)); g.setAttribute('skinWeight', new THREE.BufferAttribute(sw, 4, true)); } g.setIndex(new THREE.BufferAttribute(idx, 1)); g.computeBoundingSphere(); g.computeBoundingBox(); g.boundingBox.min.y = Math.min(0, g.boundingBox.min.y); return g;
}
export function modelo(k, pele) { let g = mem.get(k); if (!g) { g = geometria([{ m: abre(k) }], pele); mem.set(k, g); } return g; }
// herói: roupa e acessórios em camadas. grupos: 1 capa, 2 ombreira, 3 chapéu, 4 cabelo
export function heroi([corpo, ac, semChapeu], vis) {
  const roupa = tem('r:' + corpo) ? 'r:' + corpo : 'r:trapos', m = abre(roupa), fora = new Set(), pan = ac.includes('panela'); for (const a of ac) { const L = vis(a) || {}; if (L.capa) fora.add(1); if (L.ombro) fora.add(2); } if (semChapeu || pan) fora.add(3); if (pan || (m.gc[3] && !fora.has(3))) fora.add(4);
  return geometria([{ m, fora }, ...ac.filter(a => tem('a:' + a)).map(a => ({ m: abre('a:' + a) }))], 1);
}
/* ---------- material ---------- */
export const ar = { sol: { value: new THREE.Vector3(0, 1, 0) }, solC: { value: new THREE.Color('#ffb868') }, topo: { value: new THREE.Color() }, hor: { value: new THREE.Color() }, chao: { value: new THREE.Color('#2a2418') }, tex: { value: null }, t: { value: 0 }, brilho: { value: 1 } };
if (NOVO) {
  const cinza = new Uint8Array(24 * 4).fill(128); for (let i = 0; i < 24; i++) cinza[i * 4 + 3] = 255; ar.tex.value = new THREE.DataArrayTexture(cinza, 1, 1, 24); ar.tex.value.needsUpdate = true;
  const im = new Image(); im.onload = () => { const S = 256, c = document.createElement('canvas'); c.width = S * 6; c.height = S * 4; const x = c.getContext('2d', { willReadFrequently: true }); x.drawImage(im, 0, 0); const D = new Uint8Array(S * S * 4 * 24); for (let i = 0; i < 24; i++) D.set(x.getImageData((i % 6) * S, (i / 6 | 0) * S, S, S).data, i * S * S * 4); const t = new THREE.DataArrayTexture(D, S, S, 24); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.magFilter = THREE.LinearFilter; t.minFilter = THREE.LinearMipmapLinearFilter; t.generateMipmaps = true; t.anisotropy = 4; t.needsUpdate = true; ar.tex.value = t; ar.pronta = 1; }; im.src = 'data:image/webp;base64,' + dados('pacT').textContent.trim(); dados('pacT').textContent = '';
  // luz de cinema: sombras frias, claros quentes, menos cor
  THREE.ShaderChunk.tonemapping_pars_fragment = THREE.ShaderChunk.tonemapping_pars_fragment.replace('vec3 CustomToneMapping( vec3 color ) { return color; }', `vec3 CustomToneMapping( vec3 c ) { c*=toneMappingExposure; c=(c*(2.51*c+.03))/(c*(2.43*c+.59)+.14); c=mix(pow(max(c,0.),vec3(.8)),c,smoothstep(0.,.45,max(c.r,max(c.g,c.b)))); float l=dot(c,vec3(.2126,.7152,.0722)); c=mix(vec3(l),c,.92); c=mix(c*vec3(.9,.98,1.08),c*vec3(1.06,1.,.9),smoothstep(.04,.5,l)); return clamp(c,0.,1.); }`);
}
// escala da textura (1/m), relevo (m), brilho, metal
const MP = [[2.6, .0016, .25, 0], [3.2, .003, .06, 0], [2.4, .005, .28, 0], [1.6, .003, 1, 1], [2.2, .006, .16, 0], [.42, .05, .14, 0], [.55, .014, .14, 0], [1.6, .006, .3, 0], [1.3, .012, .9, 1], [.9, .008, .8, 0], [.8, .02, 1, .15], [2.2, .006, 1, 1], [.4, .05, .05, 0], [.32, .04, .08, 0], [1, 0, .2, 0], [.36, .045, .12, 0], [.3, .03, .1, 0], [.35, .02, .4, 0], [.34, .012, .06, 0], [.34, .04, .1, 0], [1, 0, .1, 0], [1, 0, .25, 0], [.26, .015, .35, 0], [.9, .03, .06, 0]];
while (MP.length < 32) MP.push([1, 0, 0, 0]); const f2 = v => (Number.isInteger(v) ? v + '.' : String(v));
const TABELA = `uniform vec4 uMP[32];
#if DBG>=1&&DBG<=6
const vec4 MPc[32]=vec4[32](${MP.map(m => `vec4(${m.map(f2).join(',')})`).join(',')});
#endif
vec3 dN=vec3(0.), dP=vec3(0.), dT=vec3(0.);
`, uMP = { value: MP.map(m => new THREE.Vector4(...m)) }; // como uniforme: tabela constante com índice variável falha em alguns drivers
const VTX = `attribute vec4 mx; attribute vec4 uvm; varying vec3 vRp; varying vec3 vRn; varying vec4 vUq; flat varying float vMid; flat varying float vAc; uniform float uT;\n#ifdef CHAO\nattribute vec4 pes; varying vec4 vPes;\n#endif\n`;
const VBEG = `#include <begin_vertex>
 vRp=position; vRn=normal; vUq=uvm; vMid=mx.x; vAc=mx.w; if(uvm.w==1. && uvm.z==0.) vUq=vec4(0.);
 if(mx.x==14.||mx.x==20.||mx.x==21.){ vUq=vec4(mx.yz/255.,-1.,0.);
  #ifdef USE_INSTANCING
   float fv=instanceMatrix[3][0]*.31+instanceMatrix[3][2]*.27;
  #else
   float fv=0.;
  #endif
  float wv=sin(uT*1.3+fv+position.y*.6)+.5*sin(uT*3.1+fv*2.+position.x*1.7); transformed+=vec3(wv*.035,wv*.02*sin(position.z),wv*.03)*clamp(position.y*.4,0.,1.6); }
 #ifdef CHAO
  vPes=pes;
 #endif
`;
const FPAR = `precision highp sampler2DArray; uniform sampler2DArray uTex; uniform vec3 uSol,uSolC,uTopo,uHor,uChao; uniform float uArea,uT; varying vec3 vRp; varying vec3 vRn; varying vec4 vUq; flat varying float vMid; flat varying float vAc;
#ifdef CHAO
varying vec4 vPes;
#endif
${TABELA}
vec3 pertN(vec3 sp, vec3 sn, vec2 dH, float fd){ vec3 sx=dFdx(sp), sy=dFdy(sp); vec3 R1=cross(sy,sn), R2=cross(sn,sx); float d=dot(sx,R1)*fd; vec3 g=sign(d)*(dH.x*R1+dH.y*R2); return normalize(abs(d)*sn-g); }
float qAlt=0., qBr=.1, qMet=0., qLuz=0.;
`;
const FCOR = `#include <color_fragment>
 { int M=int(vMid+.5); vec3 rx=dFdx(vRp), ry=dFdy(vRp);
 #ifdef CHAO
  vec2 q=vRp.xz, gx=rx.xz, gy=ry.xz; vec4 w=vPes; float ma=1.-smoothstep(30.,70.,length(vViewPosition));
  vec4 a=textureGrad(uTex,vec3(q*.21,12.),gx*.21,gy*.21), b=textureGrad(uTex,vec3(q*.23,13.),gx*.23,gy*.23), d=textureGrad(uTex,vec3(q*.19,uArea),gx*.19,gy*.19); vec3 an=abs(vRn); vec2 qr=an.x>an.z?vRp.zy:vRp.xy; vec2 grx=an.x>an.z?rx.zy:rx.xy, gry=an.x>an.z?ry.zy:ry.xy; if(an.y>.8){qr=q;grx=gx;gry=gy;} vec4 c=textureGrad(uTex,vec3(qr*.17,5.),grx*.17,gry*.17);
  vec4 h=w*(vec4(a.r,b.r,c.r,d.r)*.8+.25); float mxh=max(max(h.x,h.y),max(h.z,h.w)); h=max(h-mxh*.72,0.); h/=(h.x+h.y+h.z+h.w+1e-5); vec4 tx=a*h.x+b*h.y+c*h.z+d*h.w; float gr=textureGrad(uTex,vec3(q*.017,9.),gx*.017,gy*.017).r; float gr2=textureGrad(uTex,vec3(q*.06,9.),gx*.06,gy*.06).r;
  diffuseColor.rgb*=tx.g*2.*(.62+.76*gr)*(.8+.4*gr2); qAlt=(tx.r*.09+gr2*.12)*ma; qBr=tx.b*mix(.12,.3,h.w);
 #else
  
#if DBG>=1&&DBG<=6
 vec4 P=MPc[M];
#else
 vec4 P=uMP[M];
#endif
 dP=vec3(P.x*.25,P.z,P.w); vec4 tx;
  if(vUq.z<0.){ tx=texture(uTex,vec3(vUq.xy,vMid)); if(tx.a<.42) discard; diffuseColor.rgb*=.35+tx.g*1.5; qBr=.12; }
  else if(M==31){ diffuseColor.rgb*=1.; qLuz=1.; }
  else { vec2 q,gx,gy; if(vUq.z>0.){ q=vUq.xy+vAc*.37; gx=dFdx(vUq.xy); gy=dFdy(vUq.xy); } else { vec3 a=abs(vRn); if(a.y>a.x&&a.y>a.z){q=vRp.xz;gx=rx.xz;gy=ry.xz;} else if(a.x>a.z){q=vRp.zy;gx=rx.zy;gy=ry.zy;} else {q=vRp.xy;gx=rx.xy;gy=ry.xy;} }
   tx=textureGrad(uTex,vec3(q*P.x,vMid),gx*P.x,gy*P.x); float lj=1.-smoothstep(9.,26.,length(vViewPosition)); if(P.y>.025) lj=1.-smoothstep(28.,60.,length(vViewPosition)); if(M==5&&P.y>.0&&vUq.z<=0.){ vec4 t2=textureGrad(uTex,vec3(q*.095,5.),gx*.095,gy*.095); diffuseColor.rgb*=.55+.9*t2.g; qAlt=t2.r*.22*(1.-smoothstep(40.,90.,length(vViewPosition))); } diffuseColor.rgb*=mix(1.,tx.g*2.,.9); qAlt+=tx.r*P.y*lj; qBr=mix(.4,tx.b*1.3,.8)*P.z; qMet=P.w;
   if(vUq.z>0.){ vec2 e=vUq.zw-abs(vUq.xy); float m=min(e.x,e.y), L=min(.07,.22*min(vUq.z,vUq.w)); float k=smoothstep(L,0.,m); qAlt-=k*L*.55*lj; diffuseColor.rgb*=1.+k*(tx.r-.35)*.7*lj; float s2=textureGrad(uTex,vec3(q*.11,9.),gx*.11,gy*.11).r; diffuseColor.rgb*=.72+.56*s2; } }
 #endif
 }
 vec3 corM=diffuseColor.rgb; if(qLuz>.5){ totalEmissiveRadiance+=diffuseColor.rgb*1.5; diffuseColor.rgb*=.1; } diffuseColor.rgb*=1.-qMet*.62;
`;
const FNOR = `#include <normal_fragment_maps>
 #ifndef LEVE
  if(vUq.z<0.||vMid==4.) normal*=faceDirection;
  if(qLuz<.5&&vUq.z>=0.) normal=pertN(-vViewPosition,normal,vec2(dFdx(qAlt),dFdy(qAlt)),faceDirection);
 #endif
`;
const FFIM = ` dN=vec3(isnan(dot(outgoingLight,vec3(1.)))?1.:0.,isnan(dot(normal,vec3(1.)))?1.:0.,isnan(qBr+qMet+qAlt)?1.:0.); dT=texture(uTex,vec3(vRp.xz*.3,vMid)).rgb;
#if DBG!=7
 { vec3 V=normalize(vViewPosition), up=viewMatrix[1].xyz, R=reflect(-V,normal), S=(viewMatrix*vec4(uSol,0.)).xyz; float r=dot(R,up), nv=max(dot(normal,V),0.); vec3 amb=mix(uChao,mix(uHor,uTopo,smoothstep(0.,.7,r)),smoothstep(-.25,.2,r)); amb+=uSolC*pow(max(dot(R,S),0.),14.)*.7; float gel=(vMid==9.||vMid==10.)?1.:0.; amb*=mix(vec3(1.),corM*1.5+.1,gel); vec3 F=mix(vec3(.05),corM*1.5,qMet); F+=(1.-F)*pow(max(1.-nv,0.),5.)*.5; outgoingLight+=amb*F*qBr*2.2*(1.-qLuz); outgoingLight+=corM*(uHor*.7+uSolC*.55)*gel*(.3+.9*(1.-nv));
  float rim=pow(max(1.-nv,0.),3.); outgoingLight+=mix(uHor,uSolC,.35)*rim*.22*(.35+corM)*(1.-qLuz)*uRim; 
  if(vUq.z<0.) outgoingLight+=corM*uSolC*pow(max(dot(-V,S),0.),3.)*.55; }

#endif
 #include <opaque_fragment>
`;
const FOG = `#ifdef USE_FOG
 { float f=smoothstep(fogNear,fogFar,vFogDepth); vec3 S=(viewMatrix*vec4(uSol,0.)).xyz; float s=pow(max(dot(-normalize(vViewPosition),S),0.),5.); vec3 fc=mix(fogColor,uSolG,s*.5); gl_FragColor.rgb=mix(gl_FragColor.rgb,fc,f); }
#endif
`;
export const leve = { v: cfg.gfx === 0 ? 1 : 0 }; const solG = { value: new THREE.Color() }; ar.solG = solG;
export function pinta(m, o = {}) {
  const area = { value: o.area ?? 16 }, rim = { value: o.rim ?? 1 }; m.defines = { ...(m.defines || {}), ...(o.chao ? { CHAO: 1 } : {}), ...(leve.v ? { LEVE: 1 } : {}), DBG: __TESTE__ }; m.userData.novo = 1;
  m.onBeforeCompile = s => {
    Object.assign(s.uniforms, { uTex: ar.tex, uSol: ar.sol, uSolC: ar.solC, uSolG: solG, uTopo: ar.topo, uHor: ar.hor, uChao: ar.chao, uT: ar.t, uArea: area, uRim: rim, uMP });
    s.vertexShader = VTX + s.vertexShader.replace('#include <begin_vertex>', VBEG); s.fragmentShader = 'uniform float uRim; uniform vec3 uSolG;\n' + FPAR + s.fragmentShader.replace('#include <color_fragment>', FCOR).replace('#include <normal_fragment_maps>', FNOR).replace('#include <opaque_fragment>', FFIM).replace('#include <fog_fragment>', FOG).replace('#include <dithering_fragment>', `
#if DBG==1
 gl_FragColor=vec4(vMid/24.,vAc,vUq.z<0.?1.:0.,1.);
#elif DBG==2
 gl_FragColor=vec4(corM,1.);
#elif DBG==3
 gl_FragColor=vec4(dP,1.);
#elif DBG==4
 gl_FragColor=vec4(qBr,qMet,qLuz,1.);
#elif DBG==5
 gl_FragColor=vec4(dN,1.);
#elif DBG==6
 gl_FragColor=vec4(dT,1.);
#endif
`).replace('#include <lights_phong_fragment>', 'BlinnPhongMaterial material; material.diffuseColor=diffuseColor.rgb; material.specularColor=mix(vec3(.16),corM*1.6+.04,qMet); if(vMid==9.||vMid==10.){ material.specularColor=vec3(.035)+corM*.05; qBr=1.2; } material.specularShininess=mix(10.,58.,clamp(qBr,0.,1.)); material.specularStrength=clamp(qBr,0.,1.2)*(1.-qLuz);');
  }; m.customProgramCacheKey = () => 'novo'; return m;
}
export const matN = (o = {}) => pinta(new THREE.MeshPhongMaterial({ vertexColors: true, emissive: '#000000', side: o.duplo ? THREE.DoubleSide : THREE.FrontSide }), o);
// sombra que respeita o recorte das folhas
let prof = null; export function sombraFolha() { if (prof) return prof; prof = new THREE.MeshDepthMaterial({ depthPacking: THREE.RGBADepthPacking }); prof.onBeforeCompile = s => { s.uniforms.uTex = ar.tex; s.vertexShader = 'attribute vec4 mx; varying vec2 vF; flat varying float vMid;\n' + s.vertexShader.replace('#include <begin_vertex>', '#include <begin_vertex>\n vF=mx.yz/255.; vMid=mx.x;'); s.fragmentShader = 'precision highp sampler2DArray; uniform sampler2DArray uTex; varying vec2 vF; flat varying float vMid;\n' + s.fragmentShader.replace('#include <map_fragment>', '#include <map_fragment>\n if((vMid==14.||vMid==20.||vMid==21.)&&texture(uTex,vec3(vF,vMid)).a<.42) discard;'); }; return prof; }
/* ---------- as caixas do mundo ganham matéria ---------- */
const hsl = { h: 0, s: 0, l: 0 }, tc = new THREE.Color(), tipos = new Map();
// 0 pele 1 pano 2 couro 3 metal 5 pedra 6 madeira 7 osso 11 ouro 12 capim 13 terra 15 alvenaria 16 areia 17 neve 18 reboco 19 telha 22 piso
export function materia(hex, sx, sy, sz) {
  let t = tipos.get(hex); if (t === undefined) { tc.set(hex).getHSL(hsl, THREE.SRGBColorSpace); const h = hsl.h * 360, s = hsl.s, l = hsl.l; t = l > .86 && s < .45 ? 'neve' : s < .17 ? (l < .36 ? 'ferro' : 'pedra') : h < 14 || h > 330 ? 'pano' : h < 47 ? (l > .7 ? 'reboco' : s > .6 && l > .5 ? 'ouro' : 'madeira') : h < 65 ? (l > .6 ? 'reboco' : 'capim') : h < 170 ? (s < .22 ? 'pedra' : 'capim') : h < 260 ? (s < .3 ? (l < .36 ? 'ferro' : 'pedra') : 'pano') : 'pano'; tipos.set(hex, t); }
  const mn = Math.min(sx, sy, sz), mx = Math.max(sx, sy, sz);
  switch (t) { case 'neve': return mn < .25 ? 1 : 17; case 'ferro': return mx > 5 ? 5 : 3; case 'pedra': return mn < .16 ? 3 : mx > 2.4 && sy > 1.4 ? 15 : 5; case 'madeira': return mx > 7 && mn > 1.5 ? 5 : 6; case 'reboco': return mn < .22 && mx < 5 ? 1 : 18; case 'ouro': return mx > 4 ? 6 : 11; case 'capim': return mn > .5 && mx > 3 ? 12 : mn < .2 ? 4 : 12; default: return mn > 2 ? 18 : 1; }
}
export const ehRocha = hex => { const t = materia(hex, 9, 9, 9); return t === 5 || t === 15 || t === 6 || t === 18 || t === 1 || t === 16; };
// cores do mundo: menos vivas, verde vira palha
export function tom(c, k = 1) { const l = c.r * .2126 + c.g * .7152 + c.b * .0722; let r = l + (c.r - l) * .62, g = l + (c.g - l) * .62, b = l + (c.b - l) * .62; const v = Math.max(0, c.g - Math.max(c.r, c.b)); r += v * .55; b -= v * .12; c.r = Math.max(0, r) * .62 * k; c.g = Math.max(0, g) * .6 * k; c.b = Math.max(0, b) * .58 * k; return c; }
const h3 = (x, y, z) => { let h = Math.imul(x | 0, 374761393) + Math.imul(y | 0, 668265263) + Math.imul(z | 0, 1440662683); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
export function n3(x, y, z) { const i = Math.floor(x), j = Math.floor(y), k = Math.floor(z), a = x - i, b = y - j, c = z - k, u = a * a * (3 - 2 * a), v = b * b * (3 - 2 * b), w = c * c * (3 - 2 * c); let r = 0; for (let q = 0; q < 8; q++) { const e = q & 1, f = (q >> 1) & 1, g = q >> 2; r += h3(i + e, j + f, k + g) * (e ? u : 1 - u) * (f ? v : 1 - v) * (g ? w : 1 - w); } return r; }
const f3 = (x, y, z) => n3(x, y, z) * .55 + n3(x * 2.1, y * 2.1, z * 2.1) * .3 + n3(x * 4.3, y * 4.3, z * 4.3) * .15;
// penhasco no lugar da caixa: mesmo volume, contorno de rocha
export function rochedo(G, x, y, z, sx, sy, sz, cor, o = {}) {
  const S = Math.max(sx, sz) > 7 ? 22 : 14, H = Math.max(4, Math.min(11, Math.round(sy / 2.4))), ry = o.ry || 0, tp = o.taper ?? 1, cr = Math.cos(ry), sr = Math.sin(ry), P = [], c = tom(tc.set(cor)).clone(), mn = Math.min(sx, sz), base = G.pos.length / 3, amp = Math.min(3.6, mn * .26), ser = n3(x * .7, 1, z * .7);
  for (let j = 0; j <= H + 1; j++) { const t = Math.min(1, j / H), topo = j === H + 1, dg = Math.floor(t * 2.6 + ser) - Math.floor(ser), k = (1 + (tp - 1) * t * 1.5 - dg * .075) * (topo ? .6 : 1.06), y0 = y - sy / 2 + sy * t + (topo ? Math.min(1.2, mn * .08) : 0); for (let i = 0; i < S; i++) { const a = i / S * 6.2832, ca = Math.cos(a), sa = Math.sin(a), p = .42, ex = Math.sign(ca) * Math.abs(ca) ** p * sx / 2 * k, ez = Math.sign(sa) * Math.abs(sa) ** p * sz / 2 * k, wx = x + ex * cr + ez * sr, wz = z - ex * sr + ez * cr, jag = t * t * sy * .26 * (n3(wx * .17 + 9, 5, wz * .17) - .55), yy = y0 + jag, rg = 1 - Math.abs(n3(wx * .21, yy * .035, wz * .21) * 2 - 1), d = (f3(wx * .13, yy * .1, wz * .13) - .52) * amp * 1.7 - rg * rg * amp * .62 + (n3(wx * .05, yy * .7, wz * .05) - .5) * amp * .7, L = Math.hypot(wx - x, wz - z) || 1; P.push([wx + (wx - x) / L * d, yy + (n3(wx * .3, 3, wz * .3) - .5) * (j ? 1.4 : 0), wz + (wz - z) / L * d]); } }
  { let m = 0; for (let i = 0; i < S; i++) m += P[(H + 1) * S + i][1] / S; P.push([x, m + Math.min(.8, mn * .06), z]); } const N = P.map(() => [0, 0, 0]), F = [], add = (a, b, d) => { const A = P[a], B = P[b], D = P[d], ux = B[0] - A[0], uy = B[1] - A[1], uz = B[2] - A[2], vx = D[0] - A[0], vy = D[1] - A[1], vz = D[2] - A[2], n = [uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx]; for (const q of [a, b, d]) for (let e = 0; e < 3; e++) N[q][e] += n[e]; F.push(a, b, d); };
  for (let j = 0; j <= H; j++) for (let i = 0; i < S; i++) { const a = j * S + i, b = j * S + (i + 1) % S, e = a + S, f = b + S; if ((i + j) & 1) { add(a, e, b); add(b, e, f); } else { add(a, e, f); add(a, f, b); } } const t0 = (H + 1) * S, tt = P.length - 1; for (let i = 0; i < S; i++) add(t0 + i, tt, t0 + (i + 1) % S);
  const top = o.topo ? tom(tc.set(o.topo)).clone() : null, mt = o.topo ? (materia(o.topo, 9, 1, 9) === 17 ? 17 : 12) : 5; P.forEach((p, i) => { const n = N[i], l = Math.hypot(...n) || 1; n[0] /= l; n[1] /= l; n[2] /= l; const q = top && n[1] > .62, s = (q ? 1 : .55 + .5 * f3(p[0] * .3, p[1] * .3, p[2] * .3)) * (.6 + .4 * Math.min(1, (p[1] - y + sy / 2) / (sy * .6 + .1))), C = q ? top : c; G.pos.push(...p); G.nor.push(...n); G.col.push(C.r * s, C.g * s, C.b * s); G.mx.push(q ? mt : 5, 0, 0, 0); G.uvm.push(0, 0, 0, 0); }); for (const i of F) G.idx.push(base + i); return G;
}
/* ---------- chão ---------- */
export function chao({ N, CELL, H, ox = 0, half, cor, area, scene, blocos = 6, peso }) {
  const W = N + 1, no = [], al = (i, j) => H[Math.max(0, Math.min(N, j)) * W + Math.max(0, Math.min(N, i))], cc = new Float32Array(W * W * 3), pp = new Float32Array(W * W * 4), nn = new Float32Array(W * W * 3), mat = matN({ chao: 1, area, rim: 0 }), S = Math.ceil(N / blocos);
  for (let j = 0; j <= N; j++) for (let i = 0; i <= N; i++) { const q = j * W + i, h = al(i, j), nx = (al(i - 1, j) - al(i + 1, j)) / (2 * CELL), nz = (al(i, j - 1) - al(i, j + 1)) / (2 * CELL), l = Math.hypot(nx, 1, nz); nn[q * 3] = nx / l; nn[q * 3 + 1] = 1 / l; nn[q * 3 + 2] = nz / l; const x = i * CELL - half, z = j * CELL - half, c = tom(cor(x, z, h, 1 / l, i, j)), w = peso(x, z, h, 1 / l); cc[q * 3] = c.r; cc[q * 3 + 1] = c.g; cc[q * 3 + 2] = c.b; pp.set(w, q * 4); }
  for (let bj = 0; bj < blocos; bj++) for (let bi = 0; bi < blocos; bi++) { const m = new Map(), pos = [], nor = [], col = [], pes = [], idx = [], v = (i, j) => { const k = j * W + i; let q = m.get(k); if (q === undefined) { q = pos.length / 3; m.set(k, q); pos.push(ox + i * CELL - half, H[k], j * CELL - half); nor.push(nn[k * 3], nn[k * 3 + 1], nn[k * 3 + 2]); col.push(cc[k * 3], cc[k * 3 + 1], cc[k * 3 + 2]); pes.push(pp[k * 4], pp[k * 4 + 1], pp[k * 4 + 2], pp[k * 4 + 3]); } return q; };
    for (let j = bj * S; j < Math.min(N, (bj + 1) * S); j++) for (let i = bi * S; i < Math.min(N, (bi + 1) * S); i++) { if (Math.max(al(i, j), al(i + 1, j), al(i, j + 1), al(i + 1, j + 1)) < -5) continue; const a = v(i, j), c = v(i + 1, j), b = v(i, j + 1), d = v(i + 1, j + 1); idx.push(a, b, c, d, c, b); }
    if (!idx.length) continue; const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(nor, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(col, 3)); g.setAttribute('pes', new THREE.Float32BufferAttribute(pes, 4)); g.setIndex(idx); g.computeBoundingSphere(); const me = new THREE.Mesh(g, mat); me.receiveShadow = true; me.matrixAutoUpdate = false; scene.add(me); no.push(me); }
  return no;
}
/* ---------- céu, silhuetas e brasas ---------- */
export const CEU = `precision highp float; precision highp sampler2DArray; varying vec3 d; uniform vec3 top,hor,sd,sc; uniform float nt,uT,fe; uniform sampler2DArray uTex; float h(vec3 p){return fract(sin(dot(p,vec3(12.98,78.23,37.7)))*43758.5);} float nu(vec2 p){ return texture(uTex,vec3(p*.11,9.)).r*.6+texture(uTex,vec3(p*.27+.3,9.)).r*.27+texture(uTex,vec3(p*.7+.7,5.)).r*.13; }
void main(){ vec3 n=normalize(d); float y=clamp(n.y,0.,1.); vec3 c=mix(hor,top,smoothstep(0.,.5,y)); float s=max(dot(n,sd),0.); vec3 q=floor(n*110.); c+=step(.997,h(q))*nt*smoothstep(.1,.4,y)*.7;
 vec2 p=n.xz/(n.y+.22); vec2 o=normalize(sd.xz+1e-4)*1.1; vec2 r=p-o; float R=length(r), a=1.9*exp(-R*.85)+uT*.004; r=mat2(cos(a),-sin(a),sin(a),cos(a))*r; p=r+o+uT*vec2(.006,.003); vec2 w=vec2(nu(p*.7),nu(p*.7+5.))-.5; float f=nu(p*1.25+w*1.6), f2=nu(p*1.25+w*1.6+normalize(sd.xz-n.xz+1e-4)*.16); float de=smoothstep(.4,.66,f)*smoothstep(-.02,.13,n.y)*fe; float lu=clamp((f-f2)*4.5+.42,0.,1.); vec3 esc=mix(top*.5,hor*.4,.35), cla=mix(hor*1.05,sc,.42)*(.55+.75*pow(s,2.)); vec3 nv=mix(esc,cla,lu*lu); c=mix(c,nv,de*.92);
 float fr=1.-de*.75; c+=sc*(pow(s,5.)*.2+pow(s,30.)*.32+smoothstep(.9975,.9988,s)*1.4*fr); c=mix(c,hor,smoothstep(.27,.0,n.y)); gl_FragColor=vec4(c,1.);
 #include <colorspace_fragment>
}`;
export function castelos(ceuU) { // ruínas góticas no horizonte, só silhueta
  const pos = [], al = [], T = (a, b, c) => { for (const p of [a, b, c]) { pos.push(p[0], p[1], p[2]); al.push(p[1]); } }, D = 270, pt = (a, y, r = D) => [Math.sin(a) * r, y, Math.cos(a) * r], ret = (a, w, y0, y1, r) => { T(pt(a - w, y0, r), pt(a + w, y0, r), pt(a + w, y1, r)); T(pt(a - w, y0, r), pt(a + w, y1, r), pt(a - w, y1, r)); }, tri = (a, w, y0, y1, r) => T(pt(a - w, y0, r), pt(a + w, y0, r), pt(a, y1, r)); let s = 77; const R = () => { s = (s * 16807) % 2147483647; return s / 2147483647; };
  const torre = (a, w, h, r) => { ret(a, w, -30, h, r); if (R() < .7) { ret(a, w * 1.25, h - 2.4, h, r); tri(a, w * 1.15, h, h + w * D * (3.2 + R() * 2.4), r); } else for (let i = -1; i < 2; i++) ret(a + i * w * .72, w * .2, h, h + 2.2, r); };
  for (const [a0, k, r] of [[-2.55, 1.25, 270], [.62, .95, 285], [2.2, .8, 292], [-.9, .7, 295]]) { for (let i = 0; i < 9; i++) { const u = (i - 4) / 4; torre(a0 + u * .17 * k + (R() - .5) * .02, (.009 + R() * .008) * k, (62 - Math.abs(u) * 30 + R() * 14) * k, r); } ret(a0, .17 * k, -30, 20 * k, r); for (let i = 0; i < 6; i++) { const a = a0 + (i - 2.5) * .062 * k; tri(a, .02 * k, 20 * k, 31 * k, r); } }
  for (const [a0, n] of [[-1.7, 7], [1.45, 6], [3.0, 8]]) for (let i = 0; i < n; i++) { const a = a0 + i * .035, h = 26 - (i * 7 % 5) * 3.4; ret(a, .0042, -30, h, 280); if (i < n - 1 && i % 4 !== 2) { for (let k = 0; k < 5; k++) { const u = k / 5, v = (k + 1) / 5, ya = h + Math.sin(u * 3.14) * 6, yb = h + Math.sin(v * 3.14) * 6; T(pt(a + u * .035, ya, 280), pt(a + v * .035, yb, 280), pt(a + v * .035, yb + 3, 280)); T(pt(a + u * .035, ya, 280), pt(a + v * .035, yb + 3, 280), pt(a + u * .035, ya + 3, 280)); } } }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); const m = new THREE.Mesh(g, new THREE.ShaderMaterial({ side: THREE.DoubleSide, depthWrite: false, fog: false, transparent: true, uniforms: { hor: ceuU.hor, top: ceuU.top, sc: ceuU.sc, sd: ceuU.sd, vis: { value: 1 } }, vertexShader: 'varying float y; varying vec3 d; void main(){ y=position.y; d=normalize(position); gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }', fragmentShader: `varying float y; varying vec3 d; uniform vec3 hor,top,sc,sd; uniform float vis; void main(){ float s=pow(max(dot(normalize(d),sd),0.),6.); vec3 c=mix(hor,top*.55,.42*smoothstep(-6.,46.,y)+.12)*(.86); c+=sc*s*.1; gl_FragColor=vec4(c,vis*smoothstep(-12.,16.,y)*.92);
#include <colorspace_fragment>
}` })); m.renderOrder = -6; m.frustumCulled = false; return m;
}
export function pilar(U) { // coluna de brasa que sobe da Candeia até as nuvens
  const g = new THREE.CylinderGeometry(1.2, .55, 150, 14, 10, true).translate(0, 75, 0), m = new THREE.Mesh(g, new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending, fog: false, uniforms: { t: ar.t, k: { value: 0 }, c: { value: new THREE.Color('#ff9a3c') }, uTex: ar.tex }, vertexShader: 'varying vec2 u; varying vec3 n,v; uniform float t; void main(){ u=uv; vec3 p=position; p.x+=sin(t*.6+p.y*.05)*p.y*.012; p.z+=cos(t*.5+p.y*.04)*p.y*.012; n=normalize(normalMatrix*normal); vec4 q=modelViewMatrix*vec4(p,1.); v=-q.xyz; gl_Position=projectionMatrix*q; }', fragmentShader: `precision highp sampler2DArray; uniform sampler2DArray uTex; varying vec2 u; varying vec3 n,v; uniform float t,k; uniform vec3 c; void main(){ float f=abs(dot(normalize(n),normalize(v))); float a=texture(uTex,vec3(u.x*2.,u.y*5.-t*.22,9.)).r*.6+texture(uTex,vec3(u.x*4.+t*.05,u.y*13.-t*.5,9.)).r*.5; float b=pow(f,1.6)*smoothstep(.3,.8,a)*(1.-smoothstep(.55,1.,u.y))*smoothstep(0.,.02,u.y); gl_FragColor=vec4(c*b*k*1.3,1.);
#include <colorspace_fragment>
}` })); m.frustumCulled = false; m.renderOrder = 5; return m;
}
/* capim alto */
export function moita() { const pos = [], nor = [], col = [], idx = []; const N = 15; for (let b = 0; b < N; b++) { const a = b * 2.399, r = .06 + .4 * ((b * 7 % 13) / 13), h = .46 + .52 * ((b * 5 % 7) / 7), w = .01 + .0065 * (b % 3), lx = Math.cos(a * 1.7) * .26 * h, lz = Math.sin(a * 1.7) * .26 * h, x = Math.cos(a) * r, z = Math.sin(a) * r, sx = Math.cos(a + 1.2) * w, sz = Math.sin(a + 1.2) * w, i = pos.length / 3; pos.push(x - sx, 0, z - sz, x + sx, 0, z + sz, x - sx * .8 + lx * .35, h * .55, z - sz * .8 + lz * .35, x + sx * .8 + lx * .35, h * .55, z + sz * .8 + lz * .35, x + lx, h, z + lz); for (let q = 0; q < 5; q++) { nor.push(lx * .5, 1, lz * .5); const k = q < 2 ? .3 : q < 4 ? .85 : 1.5; col.push(k, k * (q === 4 ? .92 : 1), k * (q === 4 ? .7 : .95)); } idx.push(i, i + 1, i + 3, i, i + 3, i + 2, i + 2, i + 3, i + 4); } const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(nor, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(col, 3)); g.setIndex(idx); g.computeBoundingSphere(); return g; }
export function matCapim() { const m = new THREE.MeshLambertMaterial({ vertexColors: true, side: THREE.DoubleSide }); m.onBeforeCompile = s => { Object.assign(s.uniforms, { uT: ar.t, uSol: ar.sol, uSolC: ar.solC, uSolG: solG }); s.vertexShader = 'uniform float uT; varying float vAl; varying vec3 vVi;\n' + s.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>\n vAl=position.y; float ox=instanceMatrix[3][0], oz=instanceMatrix[3][2]; float wv=sin(uT*1.5+ox*.22+oz*.17)*.7+sin(uT*3.3+ox*.7)*.3; float k=position.y*position.y; transformed.x+=(wv*.24+.12)*k; transformed.z+=wv*.13*k;`).replace('#include <project_vertex>', '#include <project_vertex>\n vVi=-mvPosition.xyz;'); s.fragmentShader = 'uniform vec3 uSol,uSolC,uSolG; varying float vAl; varying vec3 vVi;\n' + s.fragmentShader.replace('#include <opaque_fragment>', `{ vec3 S=(viewMatrix*vec4(uSol,0.)).xyz; outgoingLight+=diffuseColor.rgb*uSolC*pow(max(dot(-normalize(vVi),S),0.),3.)*1.1*smoothstep(.1,.9,vAl); }\n#include <opaque_fragment>`).replace('#include <normal_fragment_begin>', 'float faceDirection=1.; vec3 normal=normalize(vNormal);').replace('#include <fog_fragment>', `#ifdef USE_FOG\n{ float f=smoothstep(fogNear,fogFar,vFogDepth); vec3 S=(viewMatrix*vec4(uSol,0.)).xyz; float s=pow(max(dot(-normalize(vVi),S),0.),5.); gl_FragColor.rgb=mix(gl_FragColor.rgb,mix(fogColor,uSolG,s*.5),f); }\n#endif`); }; m.customProgramCacheKey = () => 'capim'; return m; }
