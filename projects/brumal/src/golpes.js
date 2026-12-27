// Cada arma tem postura, sequência de golpes e um especial só dela. As animações são montadas aqui.
import { clip, CLIPS } from './rig.js';
/* ---------- traços: braço no preparo e no fim do golpe ----------
   [aR x,y,z, fR, we] preparo; idem fim; giro do tronco no preparo e no fim; inclinação */
const T = {
  dl: [[-78, -108, 0, -55, 55], [-84, 66, 0, -6, 84], -46, 46, 10], ld: [[-80, 88, 0, -58, 60], [-78, -84, 0, -4, 86], 50, -44, 8],
  dd: [[-168, -46, 0, -42, 14], [-38, 58, 0, -8, 80], -34, 44, 26], de: [[-160, 62, 0, -50, 20], [-30, -58, 0, -6, 82], 42, -44, 24],
  sd: [[14, -62, 0, -26, 74], [-158, 44, 0, -14, 62], -44, 36, -12], se: [[4, 66, 0, -34, 70], [-160, -52, 0, -12, 60], 44, -40, -12],
  cima: [[-198, 0, 8, -40, -14], [-46, 4, 0, -8, 70], -6, 8, 40], baixo: [[26, -8, 0, -18, 84], [-176, 6, 0, -14, 50], 6, -8, -18],
  est: [[34, -22, 0, -114, 80], [-88, 8, 0, -2, 88], -52, 36, 14], esta: [[-60, -40, 0, -124, 66], [-104, 10, 0, -2, 84], -46, 30, 4], estb: [[44, -10, 0, -96, 60], [-58, 6, 0, -2, 90], -40, 32, 30],
  crava: [[-186, 0, 0, -60, 150], [-52, 0, 0, -20, 118], -4, 4, 46], rev: [[-70, 92, 0, -88, -96], [-82, -70, 0, -10, -92], 46, -48, 6], rev2: [[-84, -80, 0, -70, -96], [-74, 78, 0, -30, -92], -40, 48, 10],
  soc: [[12, -30, 0, -126, 40], [-90, 14, 0, -4, 80], -46, 42, 12], gan: [[24, -20, 0, -100, 40], [-128, 20, 0, -60, 40], -40, 40, -8], marr: [[-190, -10, 0, -50, 20], [-60, 10, 0, -10, 60], -20, 24, 38],
  tira: [[-90, 4, 0, 0, 88], [-124, 4, 0, -24, 70], -24, -28, -8], arq: [[-84, -52, 0, -112, 0], [-70, -98, 0, -60, 0], -52, -60, -4], mag: [[-152, -10, 0, -30, -20], [-80, 12, 0, -4, 72], -20, 18, 16], magg: [[-60, -90, 0, -70, 10], [-96, 30, 0, 0, 80], -50, 30, 8], plant: [[-120, 0, 0, -60, -60], [-40, 0, 0, -50, -34], 0, 0, 12],
};
/* corpo: pernas e quadril de cada passo */
const P0 = { lR: [8, 0, 0], sR: [12, 0, 0], lL: [-14, 0, 0], sL: [14, 0, 0], ro: [0, 0, 0, 0, -.05, -.03] };
const C = {
  passo: [P0, { lR: [36, 0, 0], sR: [14, 0, 0], lL: [-54, 0, 0], sL: [44, 0, 0], ro: [0, 0, 0, 0, -.17, .17] }], curto: [P0, { lR: [20, 0, 0], sR: [10, 0, 0], lL: [-30, 0, 0], sL: [24, 0, 0], ro: [0, 0, 0, 0, -.07, .07] }],
  troca: [{ lL: [10, 0, 0], sL: [14, 0, 0], lR: [-16, 0, 0], sR: [16, 0, 0], ro: [0, 0, 0, 0, -.05, 0] }, { lL: [36, 0, 0], sL: [14, 0, 0], lR: [-52, 0, 0], sR: [42, 0, 0], ro: [0, 0, 0, 0, -.16, .16] }],
  agacha: [{ lR: [-30, 0, -10], sR: [70, 0, 0], lL: [-40, 0, 10], sL: [76, 0, 0], ro: [0, 0, 0, 0, -.3, 0] }, { lR: [30, 0, -8], sR: [66, 0, 0], lL: [-86, 0, 10], sL: [84, 0, 0], ro: [0, 0, 0, 0, -.42, .12] }],
  salto: [{ lR: [-50, 0, 0], sR: [90, 0, 0], lL: [-50, 0, 0], sL: [90, 0, 0], ro: [0, 0, 0, 0, -.3, 0] }, { lR: [20, 0, 0], sR: [70, 0, 0], lL: [-60, 0, 0], sL: [74, 0, 0], ro: [0, 0, 0, 0, -.26, .1] }, .62],
  recua: [P0, { lR: [-34, 0, 0], sR: [26, 0, 0], lL: [16, 0, 0], sL: [10, 0, 0], ro: [0, 0, 0, 0, -.08, -.14] }], fica: [P0, { ro: [0, 0, 0, 0, -.04, .02] }],
};
const VOLTA = { g: [0, 360, 0], G: [0, 720, 0], r: [0, -360, 0], R: [0, -720, 0], m: [360, 0, 0], M: [-360, 0, 0], p: [0, 0, -360] };
const esq = (a, modo, fim) => { const [x, y, z, f, w] = a; if (modo === 2) return { aL: [x + 8, y * .55 - 8, 0], fL: [f * .7 - 12, 0, 0] }; if (modo === 3) return { aL: [x, -y, -z], fL: [f, 0, 0], hL: [w, 0, 0] }; if (modo === 4) return { aL: [x + (fim ? 50 : -30), -y * .6, 20], fL: [f - 20, 0, 0], hL: [w, 0, 0] }; return fim ? { aL: [24, 0, 38], fL: [-24, 0, 0] } : { aL: [-52, 16, 26], fL: [-44, 0, 0] }; };
const br = ([x, y, z, f, w], k = 1) => ({ aR: [x, y * k, z], fR: [f, 0, 0], we: [w, 0, 0] });
const mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);
// monta uma animação: traço, corpo, volta, modo da mão esquerda, exagero
export function anima(tr, corpo = 'curto', vol = '', modo = 1, ex = 1) {
  const [a, b, t0, t1, inc] = T[tr], [c0, c1, alt] = C[corpo], v = vol && VOLTA[vol], pre = mix(a, b, .16), meio = mix(a, b, .55), fim = mix(b, b.map((q, i) => q + (q - a[i]) * .07), 1), sp = q => v ? { sp: v.map(z => z * q) } : {};
  const g = (q, y, h = .34) => ({ to: [q, y * ex, 0], hi: [0, y * h, 0], he: [-q * .4, -y * .55 * ex, 0] });
  const k = [[0, { ...br(pre), ...esq(pre, modo), ...g(2, t0 * .5), ...c0, ...sp(0) }], [.6, { ...br(a, .94), ...esq(a, modo), ...g(-4, t0 * .95), ...c0, ...sp(v ? -.05 : 0) }], [1, { ...br(a, 1.05), ...esq(a, modo), ...g(tr === 'cima' || tr === 'crava' || tr === 'marr' ? -24 : 2, t0 * 1.1), ...c0, ...sp(v ? -.08 : 0) }]];
  if (alt) k.push([1.25, { ...br(mix(a, b, .2)), lR: [-50, 0, 0], sR: [100, 0, 0], lL: [-70, 0, 0], sL: [90, 0, 0], ro: [0, 0, 0, 0, alt * ex, .1], ...sp(.3) }, 1]);
  k.push([alt ? 1.55 : 1.34, { ...br(meio), ...esq(meio, modo, 1), ...g(inc * .7, (t0 + t1) / 2 + t1 * .3), ...sp(.62) }, 1], [1.8, { ...br(b), ...esq(b, modo, 1), ...g(inc, t1), ...c1, ...sp(1) }, 1], [2.2, { ...br(fim), ...esq(fim, modo, 1), ...g(inc * .86, t1 * 1.12), ...c1, ...sp(1) }], [3, { ro: [0, 0, 0], ...sp(1) }]);
  return clip(k, 2.4);
}
/* ---------- arsenal ----------
   id: [postura, combo, especial]  combo: 'traço/corpo/volta' separados por espaço; '*n' muda a força, '!' acerta em volta
   especial: [nome, tipo, 'traço/corpo/volta', {opções}] */
const M = (p, c, e, o = {}) => ({ p, c: c.split(' '), e, ...o });
export const ARSENAL = {
  espada_velha: M('baixa', 'dl/curto ld/curto cima/curto', ['Golpe de sorte', 'forte', 'cima/passo', {}]),
  espada_cobre: M('meio', 'dd/passo se/troca dl/passo/g!', ['Chama de cobre', 'onda', 'dl/passo/g', { cor: '#ffb070' }]),
  facao: M('provoca', 'de/curto dd/troca de/passo dl/curto/g!', ['Abrir caminho', 'corrida', 'ld/passo', { n: 3, cor: '#cfe4a0' }]),
  cutelo: M('ombro', 'marr/curto marr/troca cima/salto', ['Corte de açougue', 'execucao', 'cima/salto', { cor: '#ff8a6b' }]),
  bastarda: M('meio', 'dl/passo de/troca est/passo cima/salto', ['Meia-lua dupla', 'onda', 'ld/passo/r', { n: 2, cor: '#dfe6ea' }]),
  gladio: M('guarda', 'est/curto ld/curto est/passo', ['Investida da arena', 'investida', 'est/passo', { cor: '#ffd98a' }]),
  catana: M('saque', 'ld/passo dd/curto se/passo dl/agacha!', ['Saque do vento', 'relampago', 'ld/agacha', { cor: '#dff4ff' }]),
  gemeas_lua: M('duplas', 'dl/curto ld/troca dd/passo dl/curto/g!', ['Valsa das luas', 'danca', 'dl/passo/g', { n: 4, cor: '#cfd8ff' }], { modo: 4 }),
  serra: M('arrasta', 'sd/passo de/passo dl/agacha!', ['Motor ligado', 'moer', 'est/agacha', { cor: '#ff6a4a' }], { modo: 2 }),
  placa: M('arrasta', 'dl/passo ld/passo cima/salto', ['Porta fechada', 'terremoto', 'cima/salto/m', { cor: '#c9b795', n: 2 }], { modo: 2 }),
  dobradica: M('meio', 'dl/curto se/passo cima/salto/m', ['Trocar de forma', 'troca', 'dl/passo/G', { cor: '#ffb43c' }]),
  coral: M('esgrima', 'ld/curto est/passo dl/troca se/passo', ['Maré que morde', 'marca', 'crava/agacha', { cor: '#ff8f6b', fx: 'veneno' }]),
  obsidiana: M('reversa', 'rev/passo rev2/troca est/passo', ['Mil estilhaços', 'leque', 'rev/passo/r', { n: 9, cor: '#8a7ae0' }]),
  osso: M('baixa', 'se/curto dd/curto estb/passo', ['Banquete', 'sugar', 'dl/passo/g', { cor: '#ff5a5a' }]),
  ambar: M('meio', 'sd/curto dd/passo ld/passo/r!', ['Folha que cai', 'chuva', 'baixo/recua', { n: 7, cor: '#ffb43c' }]),
  cobalto: M('esgrima', 'est/curto est/troca ld/passo', ['Agulha de cobalto', 'erupcao', 'baixo/passo', { n: 6, cor: '#7fd8ff', fx: 'gelo' }]),
  meiodia: M('alta', 'cima/passo se/troca dl/passo/g!', ['Nasce o sol', 'nova', 'baixo/salto', { cor: '#ffd45e', fx: 'fogo' }], { modo: 2 }),
  ponteiro: M('esgrima', 'esta/curto est/curto estb/curto ld/recua', ['Onze e cinquenta e nove', 'parar', 'est/passo', { cor: '#ffe9a8' }]),
  moldura: M('provoca', 'dl/curto cima/curto ld/passo/r!', ['Obra-prima', 'orbita', 'dl/curto/g', { n: 5, cor: '#ffd45e' }]),
  vidro: M('esgrima', 'ld/troca se/curto est/passo', ['Reflexo', 'danca', 'est/passo', { n: 3, cor: '#e6fbff' }]),
  guarda_sol: M('guarda', 'est/curto dl/passo baixo/curto', ['Abrir o guarda-chuva', 'girar', 'dl/fica/G', { cor: '#c07be0' }]),
  montante: M('ombro', 'dl/passo/g! dd/passo cima/salto', ['Queda do montante', 'meteoro', 'cima/salto/m', { cor: '#dfe6ea', r: 4.6 }], { modo: 2 }),
  flamejante: M('alta', 'dd/passo de/passo dl/passo/g!', ['Labareda longa', 'erupcao', 'cima/passo', { n: 8, cor: '#ff8a3c', fx: 'fogo' }], { modo: 2 }),
  lua_longa: M('rasteira', 'sd/passo dl/passo/g! cima/salto/m', ['Lua que desce', 'onda', 'cima/salto/m', { n: 1, cor: '#bfc8ff', esc: 2.4 }], { modo: 2 }),
  mare_rubra: M('rasteira', 'dl/curto dd/troca ld/passo/r!', ['Corte da maré', 'corrida', 'sd/passo', { n: 4, cor: '#ff6a5a' }]),
  sabre_bordo: M('provoca', 'dl/curto ld/troca est/passo', ['Abordagem', 'gancho', 'baixo/passo', { cor: '#d9a441' }]),
  lamina_bruma: M('saque', 'dl/passo ld/passo se/salto', ['Atravessar a névoa', 'relampago', 'ld/passo/r', { cor: '#9ff6f4', n: 2 }]),
  sabre_gralha: M('esgrima', 'ld/curto dl/curto rev/passo/r!', ['Bando de gralhas', 'orbita', 'dl/salto/g', { n: 6, cor: '#8a9ac4' }]),
  lamina_sem_nome: M('alta', 'dl/passo ld/passo dd/salto cima/salto/m', ['O nome riscado', 'tempestade', 'crava/salto', { n: 12, cor: '#ffffff' }], { modo: 2 }),
  espadao: M('ombro', 'dl/passo ld/passo cima/passo', ['Fechar a porta', 'meteoro', 'cima/salto', { cor: '#c3cdd2', r: 4 }], { modo: 2 }),
  espadao_brasa: M('arrasta', 'sd/passo cima/passo dl/passo/g!', ['Forja aberta', 'nova', 'cima/salto', { cor: '#ff9a4a', fx: 'fogo' }], { modo: 2 }),
  lanca_ferro: M('lanca', 'est/passo esta/curto dl/passo/g!', ['Lança do vigia', 'lanca', 'marr/passo', { cor: '#dfe6ea' }], { modo: 2 }),
  tridente: M('lancaAlta', 'esta/passo est/troca baixo/curto', ['Chamar a maré', 'terremoto', 'crava/salto', { cor: '#8fe0e6', n: 3, fx: 'gelo' }], { modo: 2 }),
  machadao: M('ombro', 'dd/passo dl/passo/g! cima/salto', ['Derrubar árvore', 'redemoinho', 'dl/passo/G', { cor: '#c3cdd2' }], { modo: 2 }),
  foice: M('foice', 'dl/passo ld/troca sd/passo dl/agacha/g!', ['Colheita', 'puxar', 'dl/agacha/G', { cor: '#ffb070' }], { modo: 2 }),
  martelo_geada: M('arrasta', 'dl/passo ld/passo cima/salto/m', ['Inverno inteiro', 'terremoto', 'cima/salto', { cor: '#bdefff', n: 3, fx: 'gelo' }], { modo: 2 }),
  ancora: M('arrasta', 'sd/passo dl/passo/G! marr/salto', ['Lançar âncora', 'bumerangue', 'marr/passo', { cor: '#8b989c' }], { modo: 2 }),
  tacape: M('ombro', 'marr/curto dl/curto cima/passo', ['Batida de opinião', 'terremoto', 'marr/salto', { cor: '#c39a68', n: 1 }]),
  clava_ogro: M('arrasta', 'dl/passo marr/passo ld/passo', ['Pisada de ogro', 'meteoro', 'marr/salto', { cor: '#8a6340', r: 5 }]),
  chave_inglesa: M('provoca', 'marr/curto baixo/curto dl/passo/g!', ['Curto-circuito', 'trovao', 'crava/agacha', { n: 4, cor: '#ffe35e' }]),
  berrante: M('ombro', 'dl/curto ld/curto marr/passo', ['Toque de reunir', 'uivo', 'plant/fica', { cor: '#ffe9a8' }]),
  rapieira: M('esgrima', 'est/passo esta/curto estb/troca est/passo', ['Vinte estocadas', 'furia', 'est/fica', { n: 8, cor: '#ffd45e' }]),
  adaga_madeira: M('baixa', 'dl/curto ld/curto est/curto', ['Lasca', 'leque', 'dl/curto', { n: 3, cor: '#c9a06a' }]),
  adaga_noite: M('reversa', 'rev/curto rev2/curto rev/passo/r!', ['Sumir no escuro', 'costas', 'rev/agacha', { cor: '#8f9cc8' }]),
  adaga_gemeas: M('cruz', 'rev/curto rev2/troca dl/passo/g!', ['Bote duplo', 'furia', 'rev/passo', { n: 6, cor: '#a8e05a', fx: 'veneno' }], { modo: 4 }),
  soqueiras: M('boxe', 'soc/curto soc/troca gan/passo', ['Punho de pedra', 'terremoto', 'marr/agacha', { n: 1, cor: '#a3b0b2' }], { pe: 1, modo: 4 }),
  soqueiras_sol: M('garca', 'soc/troca gan/curto dl/passo/g! soc/salto', ['Soco do meio-dia', 'nova', 'gan/salto', { cor: '#ffc93c', fx: 'fogo' }], { modo: 4 }),
  arco_madeira: M('arco', 'arq/fica', ['Flecha caprichada', 'salva', 'arq/recua', { n: 1 }]), arco_caca: M('arco', 'arq/recua', ['Três ventos', 'salva', 'arq/agacha', { n: 3 }]), arco_estelar: M('arco', 'arq/curto', ['Chuva de estrelas', 'chuva', 'arq/salto', { n: 10, cor: '#cfd8ff', fx: 'raio' }]),
  galho_magico: M('cajado', 'mag/curto', ['Vaga-lumes', 'orbita', 'mag/fica', { n: 3, cor: '#a8f0b0' }]), cajado_chama: M('cajadoAlto', 'magg/curto', ['Bola de fogo', 'bola', 'cima/passo', { cor: '#ff9a3c', fx: 'fogo' }]), cajado_geada: M('cajado', 'magg/troca', ['Caminho de gelo', 'erupcao', 'plant/agacha', { n: 7, cor: '#cff6ff', fx: 'gelo' }]), cajado_vazio: M('cajadoAlto', 'mag/passo', ['Buraco no mundo', 'puxar', 'baixo/salto', { cor: '#e08aff', r: 7 }]),
  garrucha: M('pistola', 'tira/fica', ['Chumbo grosso', 'salva', 'tira/recua', { n: 6 }]), pistola_bronze: M('pistolaMira', 'tira/recua', ['Bala do sino', 'raio', 'tira/passo', { cor: '#ffd45e' }]),
  pincel: M('provoca', 'dl/curto se/curto ld/passo/r!', ['Tela em branco', 'marca', 'dl/passo/g', { cor: '#e07ab0', fx: 'tinta' }]),
};
// registra as animações com nome próprio
export const MOV = {};
for (const id in ARSENAL) { const A = ARSENAL[id]; const L = A.c.map((s, i) => { const em = s.endsWith('!'), [tr, co, vo] = s.replace('!', '').split('/'), nome = `${id}_${i}`; CLIPS[nome] = anima(tr, co, vo, A.modo || 1, 1 + i * .06); return { c: nome, tr, co, vo, full: em, over: /cima|marr|crava/.test(tr), stab: /^est|soc/.test(tr), dir: /^(ld|se|de|rev)$/.test(tr) ? -1 : 1 }; }); const [n, k, a, o] = A.e, [tr, co, vo] = a.split('/'); CLIPS[id + '_e'] = anima(tr, co, vo, A.modo || 1, 1.18); MOV[id] = { p: A.p, combo: L, esp: { ...o, nome: n, k, c: id + '_e', tr, co, vo } }; }
