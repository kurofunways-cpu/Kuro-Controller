// Procura a versão nova no repositório público do jogo. O aplicativo baixa e o Android confirma a instalação.
export const RAIZ = 'https://raw.githubusercontent.com/kurofunways-cpu/Kuro-Controller/jogo-offline/projects/brumal/';
export const VERSAO = __VERSAO__; const num = v => v.split('.').reduce((a, b) => a * 100 + (+b || 0), 0);
export const novo = { v: null, info: null };
export async function procurar() { const c = new AbortController(), t = setTimeout(() => c.abort(), 9000); try { const r = await fetch(RAIZ + 'versao.json?t=' + Date.now(), { cache: 'no-store', signal: c.signal }); if (!r.ok) throw new Error('resposta ' + r.status); const i = await r.json(); novo.info = i; novo.v = num(String(i.versao)) > num(VERSAO) ? String(i.versao) : null; return novo; } finally { clearTimeout(t); } }
export const noApp = () => !!(window.AndroidUpdate && window.AndroidUpdate.baixar);
export function baixar(aviso) {
  const i = novo.info; if (!i) return; if (!noApp()) { const a = document.createElement('a'); a.href = i.html || RAIZ + 'Brumal.html'; a.download = 'Brumal.html'; a.target = '_blank'; a.rel = 'noopener'; a.click(); aviso('Abrindo o arquivo novo do jogo.', 1); return; }
  const U = window.AndroidUpdate; U.baixar(String(i.apk), String(i.sha256), i.tamanho | 0); const T = setInterval(() => { const e = U.estado(); if (e === 'baixando') aviso(`Baixando ${U.progresso()}%`); else if (e === 'conferindo') aviso('Conferindo o arquivo'); else if (e === 'instalando') aviso('Abrindo a instalação'); else if (e === 'pedido') { clearInterval(T); aviso('Confirme na tela do Android. Se ele pedir, permita instalar por este app. Seu progresso continua.', 1); } else if (/^erro/.test(e)) { clearInterval(T); aviso(e.replace('erro: ', 'Não deu certo: ') + '.', 1); } }, 250);
}
