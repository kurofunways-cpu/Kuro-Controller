// Itens, receitas, missões e falas. Tudo original de Brumal.
import { LINHAS, ficha, ZONAS } from './bestiario.js';
import { ARMADURAS, ACESSORIOS, ARMAS, VIS_ANTIGO, LOJA_ROUPA, LOJA_ARMAS, FORJA_EXTRA } from './roupas.js';
import { BAUS_ZONA } from './zonas.js';
import { ESPADAS, QUEDA, equilibrar, ajustar } from './combate.js';
export { LOJA_ROUPA, LOJA_ARMAS, ZONAS };
export const ITEMS = {
  // materiais
  madeira: { n: 'Madeira', t: 'mat', v: 1, cor: '#a5713f', ic: 'log', d: 'Serve para cabo, viga e fogueira.' },
  pedra: { n: 'Pedra', t: 'mat', v: 1, cor: '#8b9a9c', ic: 'rock', d: 'Dura, pesada e em todo lugar.' },
  cobre: { n: 'Cobre', t: 'mat', v: 3, cor: '#d4804a', ic: 'ore', d: 'Bate com picareta em rocha alaranjada.' },
  ferro: { n: 'Ferro', t: 'mat', v: 5, cor: '#c3cdd2', ic: 'ore', d: 'Só sai com picareta reforçada.' },
  cristal: { n: 'Cristal de bruma', t: 'mat', v: 12, cor: '#7fe3e2', ic: 'gem', d: 'Névoa que endureceu. Só sai com picareta reforçada.' },
  pano: { n: 'Pano roubado', t: 'mat', v: 2, cor: '#a8443a', ic: 'cloth', d: 'Ainda tem o nome do dono bordado.' },
  couro: { n: 'Couro', t: 'mat', v: 3, cor: '#9a6a42', ic: 'cloth', d: 'De lobo ou de bota de ladrão.' },
  gosma: { n: 'Gosma', t: 'mat', v: 2, cor: '#7fc48a', ic: 'drop', d: 'Mila jura que é remédio.' },
  presa: { n: 'Presa de lobo', t: 'mat', v: 4, cor: '#ece6d6', ic: 'fang', d: 'Fria ao toque, mesmo no verão.' },
  nucleo: { n: 'Núcleo de pedra', t: 'mat', v: 10, cor: '#ffb43c', ic: 'gem', d: 'O coração quente de um Pedregulho.' },
  cogumelo: { n: 'Cogumelo', t: 'mat', v: 1, cor: '#c5634a', ic: 'mush', d: 'Este não fala. Provavelmente.' },
  rubra: { n: 'Flor-rubra', t: 'mat', v: 2, cor: '#e0463c', ic: 'flower', d: 'Base de toda poção que presta.' },
  // chaves
  apito: { n: 'Apito de osso', t: 'chave', v: 0, cor: '#ece6d6', ic: 'key', d: 'A névoa do Ninho abre quando ouve isto.' },
  brasa1: { n: 'Brasa roubada', t: 'chave', v: 0, cor: '#ff8a3c', ic: 'ember', d: 'Metade do fogo da Candeia. Leve para Dona Candela.' },
  brasa2: { n: 'Brasa gelada', t: 'chave', v: 0, cor: '#9fe6ff', ic: 'ember', d: 'Queima azul. A outra metade da Candeia.' },
  // consumíveis
  pocao: { n: 'Poção rubra', t: 'uso', v: 12, cor: '#e0463c', ic: 'flask', d: 'Recupera 45% da vida.' },
  assado: { n: 'Cogumelo assado', t: 'uso', v: 5, cor: '#c98a4a', ic: 'mush', d: 'Recupera 20 de vida e deixa você mais rápido por 10 segundos.' },
  // armas
  espada_velha: { n: 'Espada velha', t: 'arma', v: 4, cor: '#b9b3a4', ic: 'sword', dmg: 14, tipo: 'espada', pal: { l: '#aaa594', d: '#8a8474' }, d: 'Pertenceu a alguém menos sortudo.' },
  espada_cobre: { n: 'Espada de cobre', t: 'arma', v: 25, cor: '#d4804a', ic: 'sword', dmg: 21, tipo: 'espada', pal: { l: '#e09a62', d: '#b86d3c', g: '#6b4a2e' }, d: 'Leve, rápida e sempre um pouco morna.' },
  lanca_ferro: { n: 'Lança de vigia', t: 'arma', v: 45, cor: '#c3cdd2', ic: 'spear', dmg: 25, tipo: 'lanca', pal: {}, d: 'Alcance longo. Golpe estreito.' },
  machadao: { n: 'Machadão', t: 'arma', v: 60, cor: '#c3cdd2', ic: 'axe', dmg: 40, tipo: 'machadao', pal: {}, d: 'Lento. Quando acerta, acerta.' },
  lamina_bruma: { n: 'Lâmina de bruma', t: 'arma', v: 140, cor: '#7fe3e2', ic: 'sword', dmg: 42, tipo: 'lamina', pal: { l: '#8feae8', d: '#4fb6bd', g: '#2f4a50' }, d: 'O corte chega antes do som.' },
  sabre_gralha: { n: 'Sabre da Gralha', t: 'arma', v: 90, cor: '#dfe6ea', ic: 'sabre', dmg: 32, tipo: 'sabre', pal: { g: '#d9a441' }, d: 'Muito rápido. Do Barão para você.' },
  martelo_geada: { n: 'Martelo de geada', t: 'arma', v: 200, cor: '#a7dcea', ic: 'hammer', dmg: 64, tipo: 'martelo', pal: { l: '#a7cbd9', d: '#7ea7bd', g: '#9ff2ff', c: '#3c5560' }, d: 'O pesado abre uma onda de gelo.' },
  // armaduras
  tunica: { n: 'Túnica de errante', t: 'corpo', v: 3, cor: '#5b7f86', ic: 'vest', def: 2, look: {}, d: 'Remendada três vezes.' },
  gibao: { n: 'Gibão de couro', t: 'corpo', v: 20, cor: '#9a6a42', ic: 'vest', def: 7, look: { capa: null, cachecol: null, camisa: '#6f4c33', manga: '#d8cdb0', peito: '#8a5d3b', friso: '#c9a06a', bracal: '#8a5d3b', ombro: '#7a5134', ombroTipo: 'pele', saia: '#7a5134', calca: '#5a4a3a', joelho: '#8a5d3b', bandoleira: '#4a3022', luva: '#5a3a24', hat: 'bandana', hatC: '#8a5d3b' }, d: 'Range um pouco, protege bastante.' },
  peitoral_cobre: { n: 'Peitoral de cobre', t: 'corpo', v: 45, cor: '#d4804a', ic: 'vest', def: 12, look: { cachecol: null, capa: '#2f6f6a', capaCurta: 1, camisa: '#4a5a5c', manga: '#4a5a5c', peito: '#cf7f4b', friso: '#eab380', bracal: '#cf7f4b', ombro: '#cf7f4b', greva: '#cf7f4b', tiras: '#8a4a2c', hat: 'elmo', hatC: '#cf7f4b', hatD: '#eab380' }, d: 'Brilha no sol. Se houvesse sol.' },
  armadura_ferro: { n: 'Armadura de ferro', t: 'corpo', v: 90, cor: '#c3cdd2', ic: 'vest', def: 18, look: { cachecol: null, capa: '#5a2a28', capaBarra: '#ffb43c', camisa: '#3b474c', manga: '#3b474c', placas: '#8d9a9f', friso: '#ffb43c', bracal: '#a9b6bb', ombro: '#a9b6bb', ombroTipo: 'grande', greva: '#a9b6bb', joelho: '#ffb43c', saia: '#59666a', luva: '#6a777c', hat: 'elmoFechado', hatC: '#97a5aa', hatD: '#ffb43c', bota: '#59666a' }, d: 'Pesa menos do que parece.' },
  manto_gralha: { n: 'Manto da Gralha', t: 'corpo', v: 80, cor: '#3a4148', ic: 'cape', def: 11, sta: 25, look: { cachecol: null, golaPele: '#1c2024', camisa: '#2f3a50', manga: '#46536a', peito: '#46536a', friso: '#ffcf4a', bracal: '#d9a441', capa: '#1f2327', capaPonta: '#55637c', ombro: '#2a3346', ombroTipo: 'folha', calca: '#23272b', bota: '#d99a2e', luva: '#23272b', capuz: '#1f2327', hat3: 'pena', hat3C: '#55637c' }, d: 'Quase dá para voar.' },
  // acessórios
  anel_vigor: { n: 'Anel de fôlego', t: 'acess', v: 30, cor: '#5aa0ea', ic: 'ring', sta: 25, d: 'Esquiva e golpe pesado voltam 10% antes.' },
  amuleto_rubro: { n: 'Amuleto rubro', t: 'acess', v: 30, cor: '#e0463c', ic: 'amulet', hp: 35, d: '+35 de vida.' },
  bracelete: { n: 'Bracelete do espelho', t: 'acess', v: 40, cor: '#ffe08a', ic: 'ring', parry: .09, d: 'Janela de aparo mais longa.' },
  botas_vento: { n: 'Fivelas do vento', t: 'acess', v: 40, cor: '#a9dfd6', ic: 'boot', spd: .1, d: '+10% de velocidade.' },
  pena_negra: { n: 'Pena negra', t: 'acess', v: 40, cor: '#5b6670', ic: 'feather', dodge: .35, d: 'A esquiva volta 35% antes.' },
  dente_norte: { n: 'Dente do Norte', t: 'acess', v: 50, cor: '#cfeaf2', ic: 'fang', dmgp: .12, d: '+12% de dano.' },
  concha: { n: 'Concha que canta', t: 'acess', v: 50, cor: '#f0b9a0', ic: 'shell', xp: .25, d: '+25% de experiência.' },
  panela: { n: 'Panela de ferro', t: 'acess', v: 2, cor: '#7a7266', ic: 'shell', def: 2, vis: { hat: 'panela', hatC: '#6f675c', hatD: '#565048', capuz: null, elmo: null }, d: 'Era para sopa. +2 de defesa e um eco engraçado.' },
  // ferramentas
  picareta: { n: 'Picareta velha', t: 'ferr', v: 1, cor: '#8b989c', ic: 'pick', tier: 1, d: 'Quebra pedra e cobre.' },
  picareta2: { n: 'Picareta reforçada', t: 'ferr', v: 1, cor: '#eba06a', ic: 'pick', tier: 2, d: 'Quebra ferro e cristal também.' },
  machado: { n: 'Machado de lenha', t: 'ferr', v: 1, cor: '#8b989c', ic: 'axe', tier: 1, d: 'Para árvores.' },
};
for (const k in VIS_ANTIGO) ITEMS[k].vis = VIS_ANTIGO[k];
for (const T of [ARMADURAS, ACESSORIOS, ARMAS, ESPADAS]) for (const k in T) ITEMS[k] = { ...T[k], cor: T[k].cor };
for (const k in ITEMS) if (ITEMS[k].t === 'arma') ITEMS[k].pal = ITEMS[k].pal || {};
equilibrar(ITEMS); for (const k in ESPADAS) { const o = ESPADAS[k].src; if (o && o.loja) LOJA_ARMAS.push({ out: k, p: o.loja }); if (o && o.forja) FORJA_EXTRA.push({ out: k, need: o.forja }); }
export const RECIPES = [
  { out: 'espada_cobre', need: { cobre: 6, madeira: 4 } },
  { out: 'gibao', need: { couro: 4, pano: 3 } },
  { out: 'picareta2', need: { cobre: 5, madeira: 4, pedra: 4 } },
  { out: 'lanca_ferro', need: { ferro: 6, madeira: 6, couro: 1 } },
  { out: 'peitoral_cobre', need: { cobre: 12, couro: 3 } },
  { out: 'anel_vigor', need: { cobre: 4, gosma: 3 } },
  { out: 'machadao', need: { ferro: 10, madeira: 6, nucleo: 1 } },
  { out: 'armadura_ferro', need: { ferro: 14, couro: 5, nucleo: 2 } },
  { out: 'lamina_bruma', need: { cristal: 6, ferro: 8, presa: 3 } },
];
RECIPES.push(...FORJA_EXTRA); RECIPES.sort((a, b) => (ITEMS[a.out].v || 0) - (ITEMS[b.out].v || 0));
export const SHOP = [{ out: 'pocao', p: 14 }, { out: 'assado', p: 6 }, { out: 'cobre', p: 6 }, { out: 'couro', p: 7 }, { out: 'amuleto_rubro', p: 85 }];
export const COOK = [{ out: 'assado', need: { cogumelo: 1, madeira: 1 } }, { out: 'pocao', need: { rubra: 1, cogumelo: 1 } }];
export const CHESTS = {
  campos: { pocao: 2, lascas: 30, cobre: 3 }, bosque: { pena_negra: 1, lascas: 40 }, pedreira: { nucleo: 1, ferro: 4, lascas: 50 }, neve: { cristal: 3, lascas: 70, pocao: 2 }, acamp: { lascas: 45, couro: 3, pano: 2 }, brejo: { botas_vento: 1, gosma: 3 }, praia: { cristal: 2, lascas: 55 }, oeste: { couro: 4, lascas: 45, pocao: 1 },
};
Object.assign(CHESTS, BAUS_ZONA);
export const QUESTS = {
  m1: { n: 'Fumaça na estrada', main: 1, giver: 'candela', goal: 5, kind: 'ladrao', d: 'Derrote 5 ladrões na estrada do Bosque Âmbar.', back: 'Volte para Dona Candela na vila.', at: [-86, -12], r: { lascas: 60, xp: 80, pocao: 2, apito: 1 } },
  m2: { n: 'O que brilha', main: 1, giver: 'candela', goal: 1, kind: 'barao', d: 'Entre no Ninho da Gralha e derrote o Barão Gralha.', back: 'Leve a brasa roubada para Dona Candela.', at: [-140, -86], r: { lascas: 120, xp: 200 } },
  m3: { n: 'Frio que anda', main: 1, giver: 'candela', goal: 1, kind: 'colosso', d: 'Suba o Alto Nevado e derrote o Colosso de Geada.', back: 'Leve a brasa gelada para Dona Candela.', at: [44, -160], r: { lascas: 300, xp: 500 } },
  tiao: { n: 'Braço de ferreiro', giver: 'tiao', bring: { madeira: 6, pedra: 6 }, d: 'Leve 6 madeiras e 6 pedras para Tião.', at: [40, 0], r: { picareta2: 1, xp: 45 } },
  mila: { n: 'Geleia para tosse', giver: 'mila', bring: { gosma: 4 }, d: 'Leve 4 gosmas do Brejo do Sussurro para Mila.', at: [-10, 128], r: { amuleto_rubro: 1, pocao: 3, xp: 60 } },
  quindim: { n: 'Dança do escudo', giver: 'quindim', goal: 3, kind: 'aparo_treino', d: 'Apare 3 vezes o boneco giratório: bloqueie no instante do golpe.', back: 'Fale com Mestre Quindim.', at: [22, 24], r: { bracelete: 1, xp: 50 } },
  ze: { n: 'Baús da maré', giver: 'ze', goal: 4, kind: 'bau', d: 'Abra 4 baús espalhados pela ilha.', back: 'Conte a novidade ao Zé Brisa no píer.', r: { concha: 1, lascas: 60, xp: 90 } },
  nilo: { n: 'Uivo no vento', giver: 'nilo', goal: 5, kind: 'lobo', d: 'Afaste 5 lobos do Alto Nevado.', back: 'Volte ao abrigo do Nilo.', at: [28, -130], r: { dente_norte: 1, xp: 120 } },
};
export const NPCS = {
  candela: { n: 'Dona Candela', look: { pele: '#b57f58', camisa: '#a8443a', saia: '#7c3230', calca: '#5a2a28', cabelo: '#d9dcd8', penteado: 'coque', cachecol: '#ffb43c', cinto: '#3a2a22', lanterna: 1 } },
  tiao: { n: 'Tião Bigorna', look: { pele: '#8a5a3c', camisa: '#4f5b5d', avental: '#6b4a30', cabelo: '#1f1a18', penteado: 'careca', barba: '#2a211d', luva: '#3a2a22', calca: '#3b3a38' }, sc: 1.12 },
  mila: { n: 'Mila Frasqueira', look: { pele: '#e0b08c', camisa: '#4f8a72', colete: '#2f5a4c', cabelo: '#c2592f', penteado: 'tranca', mochila: '#7a5a3c', calca: '#4a5a4c' }, sc: .94 },
  quindim: { n: 'Mestre Quindim', look: { pele: '#c9926a', camisa: '#d9a441', calca: '#33464a', cabelo: '#efe9dc', penteado: 'careca', barba: '#efe9dc', bandoleira: '#7a3b2e', bracal: '#7a5230' }, sc: .92 },
  ze: { n: 'Zé Brisa', look: { pele: '#a8704a', camisa: '#e6dcc4', calca: '#3f6f8a', chapeu: '#d8b970', cabelo: '#2a211d', bota: '#a8704a', barba: '#8b8a80' } },
  alinhavo: { n: 'Dona Alinhavo', look: { pele: '#8a5a3c', camisa: '#c07b8a', saia: '#7f9fc0', saiaFriso: '#ffd45e', calca: '#7f9fc0', cabelo: '#2b2522', penteado: 'rabo', avental: '#f2ead8', brinco: '#ffd45e', hat: 'oculos', hatC: '#d9a441', hatD: '#f4f7f3', remendos: '#ffd45e' }, sc: .96 },
  nilo: { n: 'Nilo', look: { pele: '#d9a47c', camisa: '#7a98a5', cachecol: '#ece4d2', gorro: '#a8443a', cabelo: '#6b4a30', barba: '#8a5a34', calca: '#4c5a62', luva: '#a8443a' } },
};
// falas: função do estado -> { txt:[...], opts:[...] }
export function talk(id, G) {
  const q = k => G.quest(k); const has = (k) => G.has(QUESTS[k].bring);
  const give = (k, txt, yes) => ({ txt, opts: [{ t: yes || 'Pode contar comigo', a: 'aceitar', q: k }, { t: 'Agora não', a: 'sair' }] });
  if (id === 'candela') {
    if (!q('m1')) return give('m1', ['Um errante! Chegou andando pela névoa, de trapos e panela na cabeça. Já vi começo pior.', 'Passe no ateliê da Dona Alinhavo, ali atrás. Ela não deixa ninguém andar assim e dá uma túnica de presente.', 'Está vendo a Candeia aí em cima? Era ela que mantinha a bruma longe. Uma noite apagou. No dia seguinte, os ladrões já estavam na estrada.', 'Tire cinco deles do caminho para o Bosque Âmbar, a oeste. Depois conversamos sobre fogo.'], 'Vou limpar a estrada');
    if (q('m1') === 1) return { txt: ['A estrada do bosque fica a oeste, seguindo as placas. Cinco ladrões, errante.', 'Se a coisa apertar, lembre do Quindim: bloqueie bem na hora do golpe.'], opts: [{ t: 'Já volto', a: 'sair' }] };
    if (q('m1') === 2) return { txt: ['Ouvi daqui a gritaria. Era deles, espero.', 'Tome. É um apito de osso. A névoa que tranca o Ninho da Gralha abre quando ouve este som.'], opts: [{ t: 'Receber recompensa', a: 'entregar', q: 'm1' }] };
    if (!q('m2')) return give('m2', ['O Barão Gralha rouba tudo o que brilha. E o que brilhava mais nesta ilha?', 'Pois é. Ele arrancou metade da brasa da Candeia e botou no ninho, no meio das colheres.', 'O Ninho fica depois do acampamento, a noroeste. Durma perto do fogo antes de entrar.'], 'Vou buscar a brasa');
    if (q('m2') === 1) return { txt: ['O Barão pula alto e cai pesado. Quando o chão ficar vermelho, saia de baixo.', 'Já a investida dele você consegue aparar.'], opts: [{ t: 'Certo', a: 'sair' }] };
    if (q('m2') === 2) return { txt: ['Está quente... É ela. É ela mesmo!', 'Afaste um pouco, errante. Faz tempo que não acendo isto.'], opts: [{ t: 'Acender a Candeia', a: 'entregar', q: 'm2' }] };
    if (!q('m3')) return give('m3', ['Viu a névoa recuar? Mas falta metade.', 'A outra brasa não foi roubada. Ela congelou e criou pernas. O Nilo chama de Colosso de Geada.', 'Fica no topo do Alto Nevado, ao norte. Vá com ferro no corpo e poção no bolso.'], 'Vou subir a montanha');
    if (q('m3') === 1) return { txt: ['Siga a trilha do norte até o abrigo do Nilo. Ele conhece o bicho.'], opts: [{ t: 'Estou indo', a: 'sair' }] };
    if (q('m3') === 2) return { txt: ['Uma chama azul. Nem minha avó viu uma destas.', 'Faça você desta vez. A mão que trouxe é a mão que acende.'], opts: [{ t: 'Acender a chama azul', a: 'entregar', q: 'm3' }] };
    return { txt: ['Olhe só. Dá para ver o mar daqui.', 'A ilha é sua para andar, errante. A Candeia fica acesa.'], opts: [{ t: 'Até mais', a: 'sair' }] };
  }
  if (id === 'tiao') {
    const forge = { t: 'Abrir a forja', a: 'forja' }, armas = { t: 'Ver armas', a: 'armas' }, bye = { t: 'Até mais', a: 'sair' };
    if (!q('tiao')) return { txt: ['Tião Bigorna. Faço espada, conserto panela e não dou desconto.', 'Essa sua picareta não arranha nem ferro. Traga 6 madeiras e 6 pedras que eu reforço.'], opts: [{ t: 'Combinado', a: 'aceitar', q: 'tiao' }, forge, armas, bye] };
    if (q('tiao') === 1) return has('tiao') ? { txt: ['Boa madeira. Pedra honesta. Passe para cá.'], opts: [{ t: 'Entregar material', a: 'entregar', q: 'tiao' }, forge] } : { txt: ['Seis madeiras, seis pedras. Encoste numa árvore ou numa rocha e bata.'], opts: [forge, armas, bye] };
    return { txt: ['O fogo está bom hoje. Aproveite.'], opts: [forge, armas, bye] };
  }
  if (id === 'alinhavo') { const op = [{ t: 'Ver roupas', a: 'roupas' }, { t: 'Ver acessórios', a: 'enfeites' }, { t: 'Até mais', a: 'sair' }]; if (!G.count('tunica') && !G.s.tips.tunica) return { txt: ['Credo. Trapo, pé no chão e uma panela na cabeça. Quem fez isso com você?', 'Tome esta túnica. É presente. A próxima você compra, ou arranca de quem estiver usando.'], opts: [{ t: 'Vestir a túnica', a: 'presente' }, ...op] }; return { txt: ['Vendo roupa e enfeite. O resto você arranca de quem estiver usando. Todo inimigo veste alguma coisa que vale a pena.'], opts: op }; }
  if (id === 'mila') {
    const shop = { t: 'Ver a banca', a: 'loja' }, bye = { t: 'Até mais', a: 'sair' };
    if (!q('mila')) return { txt: ['Poção para corte, para tombo e para coragem! A de coragem é só água, mas funciona.', 'Preciso de gosma. Fresca. Tem de sobra no brejo, ao sul. Quatro já dão uma panela.'], opts: [{ t: 'Trago as gosmas', a: 'aceitar', q: 'mila' }, shop, bye] };
    if (q('mila') === 1) return has('mila') ? { txt: ['Ai, que beleza! Olha como treme!'], opts: [{ t: 'Entregar gosmas', a: 'entregar', q: 'mila' }, shop] } : { txt: ['As gosmas pulam antes de morder. Espere cair e bata.'], opts: [shop, bye] };
    return { txt: ['Freguês com sorte volta. Você voltou!'], opts: [shop, bye] };
  }
  if (id === 'quindim') {
    if (!q('quindim')) return give('quindim', ['Você segura a espada como quem segura uma vassoura.', 'Escute: o escudo aguenta alguns golpes e depois quebra. Mas bloquear no instante exato do golpe é aparar. Não dói, não gasta a guarda e deixa o outro tonto.', 'O brilho amarelo na arma avisa a hora. Se o brilho for vermelho, não apare: esquive. Treine no boneco giratório.'], 'Vou treinar');
    if (q('quindim') === 1) return { txt: ['Fique perto do boneco giratório. Brilho amarelo... e aperte o bloqueio. Três vezes.'], opts: [{ t: 'De novo, então', a: 'sair' }] };
    if (q('quindim') === 2) return { txt: ['Três! E sem fechar os olhos. Quase.', 'Este bracelete era meu. Perdoa quem se atrasa um pouquinho.'], opts: [{ t: 'Receber o bracelete', a: 'entregar', q: 'quindim' }] };
    return { txt: ['Vermelho, esquiva. Amarelo, apara. O resto é enfeite.'], opts: [{ t: 'Obrigado, mestre', a: 'sair' }] };
  }
  if (id === 'ze') {
    if (!q('ze')) return give('ze', ['Shhh. Vai espantar o peixe que não existe.', 'Quando a bruma desceu, o povo escondeu os baús por aí. Em cima de pedra, na beira da praia, no fundo do brejo.', 'Abra quatro e me conte o que achou. Dou uma concha que canta.'], 'Vou procurar');
    if (q('ze') === 1) return { txt: ['Pedra empilhada é escada. Suba e olhe. Tem baú em cima.'], opts: [{ t: 'Boa dica', a: 'sair' }] };
    if (q('ze') === 2) return { txt: ['Quatro! E eu aqui há três anos sem um lambari.'], opts: [{ t: 'Receber a concha', a: 'entregar', q: 'ze' }] };
    return { txt: ['Ouviu a concha? Ela canta mais alto perto de quem aprende.'], opts: [{ t: 'Boa pesca', a: 'sair' }] };
  }
  if (id === 'nilo') {
    if (!q('nilo')) return give('nilo', ['Feche a barraca! Ah. Não tem porta. Esqueço sempre.', 'Os lobos desceram da crista e não me deixam dormir. Afaste uns cinco para mim?', 'E se vai atrás do Colosso: o braço que varre dá para aparar. O punho que desce, não.'], 'Deixe os lobos comigo');
    if (q('nilo') === 1) return { txt: ['Lobo abaixa antes de saltar. É a sua deixa.'], opts: [{ t: 'Entendi', a: 'sair' }] };
    if (q('nilo') === 2) return { txt: ['Silêncio. Silêncio de verdade! Tome, achei isto na neve.'], opts: [{ t: 'Receber o presente', a: 'entregar', q: 'nilo' }] };
    return { txt: ['Se o chão tremer, é ele. Se eu tremer, é o frio.'], opts: [{ t: 'Fique bem', a: 'sair' }] };
  }
}
export const ENEMIES = {
  ladrao: { n: 'Ladrão', hp: 82, sp: 4.6, r: .42, aggro: 15, xp: 16, gold: [4, 9], poise: 2, drop: [['pano', .55, 1], ['couro', .35, 1]], atk: [{ id: 'corte', c: 'corte1', w: .6, s: .16, e: .5, d: 14, rg: 2.3, lunge: 5, cd: .8, parry: 1 }, { id: 'dois', c: 'corte2', w: .5, s: .15, e: .3, d: 11, rg: 2.3, lunge: 5, cd: 1, parry: 1, next: 'corte' }] },
  bruto: { n: 'Brutamontes', hp: 240, sp: 3.4, r: .6, sc: 1.28, aggro: 14, xp: 36, gold: [10, 18], poise: 4, kind: 'ladrao', drop: [['couro', .8, 2], ['pano', .5, 1]], atk: [{ id: 'esmagar', c: 'esmagar', w: 1, s: .2, e: .9, d: 31, rg: 3, area: 2.6, off: 1.7, lunge: 3, cd: 2, parry: 0, snd: 'impacto' }, { id: 'varrer', c: 'varrer', w: .8, s: .22, e: .7, d: 23, rg: 3, lunge: 4, cd: 1.6, parry: 1 }] },
  atirador: { n: 'Atirador', hp: 58, sp: 4, r: .42, aggro: 20, xp: 20, gold: [5, 10], poise: 1, kind: 'ladrao', keep: 9, drop: [['pano', .6, 1], ['pedra', .5, 2]], atk: [{ id: 'pedrada', c: 'arremesso', w: .85, s: .12, e: .6, d: 13, rg: 16, shoot: 17, cd: 2.2, parry: 1 }] },
  gosma: { n: 'Gosma', hp: 74, sp: 3.4, r: .55, aggro: 11, xp: 13, gold: [1, 4], poise: 0, drop: [['gosma', .9, 1], ['cogumelo', .3, 1]], hop: 1, atk: [{ id: 'pulo', w: .7, s: .42, e: .8, d: 13, rg: 4.4, leap: 1, cd: 1, parry: 1, hitR: 1.25 }] },
  pedregulho: { n: 'Pedregulho', hp: 340, sp: 2.5, r: .95, aggro: 12, xp: 46, gold: [8, 14], poise: 6, drop: [['pedra', 1, 3], ['nucleo', .3, 1], ['cobre', .6, 2]], atk: [{ id: 'esmagar', c: 'esmagar', w: 1.1, s: .22, e: 1.1, d: 34, rg: 3.6, area: 3.1, off: 1.9, cd: 1.5, parry: 0, snd: 'impacto' }, { id: 'varrer', c: 'varrer', w: .95, s: .26, e: .8, d: 26, rg: 3.4, cd: 1.8, parry: 1 }] },
  lobo: { n: 'Lobo-da-crista', hp: 150, sp: 7.4, r: .5, aggro: 17, xp: 28, gold: [0, 0], poise: 2, drop: [['presa', .6, 1], ['couro', .65, 1]], atk: [{ id: 'bote', c: 'morder', w: .58, s: .34, e: .7, d: 22, rg: 5.6, leap: 1, cd: 1, parry: 1, hitR: 1.2 }, { id: 'mordida', c: 'morder', w: .42, s: .16, e: .5, d: 17, rg: 2.2, lunge: 5, cd: .8, parry: 1 }] },
  barao: { n: 'Barão Gralha', titulo: 'O que coleciona brilho', boss: 1, hp: 1450, sp: 5.6, r: .6, sc: 1.42, aggro: 40, xp: 260, gold: [120, 120], poise: 99, drop: [['sabre_gralha', 1, 1], ['manto_gralha', 1, 1], ['brasa1', 1, 1]], atk: [
    { id: 'rapido', c: 'corte1', w: .56, s: .16, e: .16, d: 19, rg: 3.4, lunge: 9, cd: .4, parry: 1, next: 'rapido2' }, { id: 'rapido2', c: 'corte2', w: .34, s: .16, e: .75, d: 19, rg: 3.6, lunge: 9, cd: 1, parry: 1, chain: 1 },
    { id: 'salto', c: 'saltoAr', w: .55, s: .85, e: 1.1, d: 34, rg: 15, jump: 1, area: 4.6, cd: 1.4, parry: 0, snd: 'impacto' },
    { id: 'investida', c: 'investida', w: .95, s: .5, e: .95, d: 28, rg: 17, min: 3.5, dash: 24, cd: 1.3, parry: 1, hitR: 1.7 }] },
  colosso: { n: 'Colosso de Geada', titulo: 'O frio que aprendeu a andar', boss: 1, hp: 3800, sp: 3, r: 2, sc: 2.5, aggro: 44, xp: 700, gold: [300, 300], poise: 99, drop: [['martelo_geada', 1, 1], ['cristal', 1, 5], ['brasa2', 1, 1]], atk: [
    { id: 'punho', c: 'esmagar', w: 1.15, s: .24, e: 1.3, d: 42, rg: 7, area: 5.2, off: 4.2, cd: 1, parry: 0, snd: 'impacto' }, { id: 'varrer', c: 'varrer', w: 1, s: .3, e: 1, d: 32, rg: 7, cd: .9, parry: 1, arc: 1.5 },
    { id: 'espinhos', c: 'esmagar', w: 1.25, s: .24, e: 1.2, d: 30, rg: 26, spikes: 1, cd: 1.6, parry: 0, snd: 'impacto' }] },
  boneco: { n: 'Boneco de palha', hp: 9999, sp: 0, r: .45, aggro: 0, xp: 0, gold: [0, 0], poise: 99, fixed: 1, drop: [], atk: [] },
  giratorio: { n: 'Boneco giratório', hp: 9999, sp: 0, r: .5, aggro: 4.2, xp: 0, gold: [0, 0], poise: 99, fixed: 1, drop: [], atk: [{ id: 'volta', w: .95, s: .3, e: 1, d: 3, rg: 3.6, cd: 1.1, parry: 1, arc: 7, spin: 1 }] },
};

// ficha de bestiário das criaturas da primeira versão
const B0 = { ladrao: ['campos', 2, 'ladino', 'Trabalha em bando e reclama do chefe.'], bruto: ['bosque', 4, 'bruto', 'Foi contratado pelo tamanho.'], atirador: ['bosque', 3, 'arqueiro', 'Pedra é de graça. Mira, nem tanto.'], gosma: ['brejo', 3, 'gosma', 'Mila jura que é remédio.'], pedregulho: ['pedreira', 5, 'bruto', 'Montanha pequena, raiva grande.'], lobo: ['neve', 6, 'fera', 'Abaixa antes de saltar. Preste atenção.'], barao: ['bosque', 6, 'chefe', 'O que coleciona brilho.'], colosso: ['neve', 12, 'chefe', 'O frio que aprendeu a andar.'], boneco: ['campos', 1, 'treino', 'Aguenta tudo calado.'], giratorio: ['campos', 1, 'treino', 'Gira, bate e não pede desculpa.'] };
for (const k in B0) Object.assign(ENEMIES[k], { zona: B0[k][0], nv: B0[k][1], papel: B0[k][2], d: B0[k][3] }); for (const k of ['barao', 'colosso']) Object.assign(ENEMIES[k], { arena: 1, mini: 1 });
for (const l of LINHAS) ENEMIES[l[0]] = ficha(l);
for (const k in QUEDA) for (const [e, p] of QUEDA[k]) if (ENEMIES[e]) ENEMIES[e].drop.push([k, p, 1]); else console.warn('sem dono', k, e);
ajustar(ENEMIES);
export const ORDEM_B = Object.keys(ZONAS).flatMap(z => Object.keys(ENEMIES).filter(k => ENEMIES[k].zona === z && ENEMIES[k].papel !== 'treino').sort((a, b) => ENEMIES[a].nv - ENEMIES[b].nv));
// onde conseguir cada peça
export const ORIGEM = {}; for (const k in ENEMIES) for (const [it, p] of ENEMIES[k].drop) if (ITEMS[it] && /arma|corpo|acess/.test(ITEMS[it].t)) (ORIGEM[it] = ORIGEM[it] || []).push(k);
