# REQUIREMENTS — Kuro-Controller

Fonte central dos requisitos permanentes do projeto. Revisão: 2026-11-29, base Controlador V182 arquivada (V181 no Loader), Profundidade V31 arquivada (V23 no Loader) e Loader V11. Este documento descreve o comportamento **desejado**, não certifica que o código atual o cumpre. Use exclusivamente em experiências autorizadas.

## Organização dos projetos — Loader V10 (2026-11-29)

- **SCRIPTS > Islands:** projeto em pausa, com duas linhas independentes: Controlador (V181 TESTE, manifesto histórico `versions.json`, V40 stable, gerenciador V9 arquivado em `projects/islands/loader.lua`) e Profundidade V20 (`projects/islands/depth/V20.lua`, cópia byte a byte do arquivo enviado pelo usuário). Não misturar seus números de versão.
- **SCRIPTS > Novo projeto:** reservado, sem nome definitivo nem script publicado. É o próximo trabalho; não inventar requisitos do novo jogo. Não iniciar Islands por padrão.
- `projects.json` é a fonte do catálogo de projetos: caminho, SHA completo, versão de cada linha. Ler esse catálogo e identificar o projeto correto antes de editar. O maior número em `versions.json` continua sendo apenas a linha histórica do controlador, não a versão global de todos os projetos. Novos projetos têm pastas, versões, preferências e hooks próprios; não alterar o catálogo de Islands nem reativar operações de outro projeto sem pedido.
- Loader V10 abre o menu de seleção explicitamente; botão Islands abre os dois scripts, botão Novo projeto mostra a reserva. Ao selecionar Controlador, o gerenciador V9 mantém sua lógica original de atualização, pin, stable e reload. Ao selecionar Profundidade, carrega V20 fixada pelo SHA. Não executar os dois ao mesmo tempo. Antes de trocar, compilar o destino, fechar o anterior pelos hooks e exigir piso real se estiver sobre apoio local. X do menu encerra os scripts quando seguro. Voltar ao menu não interrompe a operação. A nova estrutura não modifica os scripts arquivados nem transfere estado entre linhas.
- **CONT-01:** quando o usuário enviar análise, imagem de falha ou relato de problema sem pergunta, analisar e preparar a correção na mesma entrega, sem confirmação intermediária. Se fizer apenas uma pergunta, responder à pergunta. Registrar e arquivar continuamente conforme CONT-02; alterar a versão ativa do Loader somente com autorização expressa.
- A antiga proposta de correção de profundidade do controlador NÃO foi implementada nem incluída no manifesto. V182 arquivada trata exclusivamente da câmera. A imagem anterior mostrou plataforma acima da cabeça e pedras abaixo sem quebra. Pendências: BLO-06 (separar piso real e margem artificial; nunca plataforma acima dos pés; preservar proteção contra queda) e BLO-07 (procurar outro apoio real próximo antes de quebrar bloco que sustentava o personagem; preservar apoios da descida). Ao retomar, revisar a última base arquivada e essas pendências; a V182 de câmera não as resolve.
- Profundidade V20 conserva marcação A/B com superfície fina, grade 3 studs, áreas 8/10/12/16/20 e A/B livre até 400 células, slot 8 com confirmação estável até 5s, construção por faces e confirmação de blocos sólidos, apoio de descida e plataforma C que acompanha enquanto pressionada, fica parada ao soltar, OFF remove; respawn e X limpam. V20 não foi integralmente validada no Delta. Preservar também pausas, retorno SUBIR, verificação de colocação incerta e separação do controlador. Não assumir que o limite real do mapa é FallenPartsDestroyHeight.
- Verificar em qualquer futura publicação: projetos.json, manifesto próprio quando existir, SHA dos arquivos, hooks de encerramento, isolamento entre projetos e ausência de autoexecução ao abrir menu. Não mover ou sobrescrever versões antigas.

## 1. Continuidade entre chats e versões

- Antes de analisar ou editar, leia este arquivo, README.md, CHANGELOG.md (incluindo entradas relevantes anteriores) e versions.json. Leia também projects.json, identifique primeiro a linha correta e leia o código completo da versão correspondente no SHA do respectivo manifesto. Não confunda o loader com o controlador.
- Os requisitos são cumulativos. Uma correção pontual não autoriza remover, reduzir ou alterar outras funcionalidades, configurações ou regras de segurança. Uma exigência mais recente do usuário substitui a anterior conflitante; registre a mudança aqui e no histórico.
- Toda nova exigência permanente relevante deve ser acrescentada ou atualizada neste arquivo na mesma entrega. Evite duplicar detalhes triviais ou registrar alterações sem impacto no comportamento. Registre também relatos de falha e testes em CHANGELOG.md. Não dependa da memória de um chat.
- Antes de publicar, compare a versão com a base, analise efeitos indiretos entre módulos e execute as verificações possíveis da seção 10. Liste regressões, riscos, limitações e testes não realizados. Não declare uma correção confirmada sem evidência.
- V40–V47: linha histórica Pilgrammed. V48+: linha universal. V40 é o canal estável histórico; não promova uma versão de teste sem aprovação.
- Não introduza credenciais, remotes privados, nem alterações não solicitadas. A detecção depende de objetos replicados e das APIs disponíveis; universal não significa compatível com todo jogo.

## 2. PEDRAS — requisitos prioritários

- **PED-01 — Movimento contínuo:** enquanto PEDRAS estiver ON, houver tipo habilitado e ferramenta adequada, e o personagem estiver em condições de andar, procurar recursos e patrulhar continuamente a mina quando não houver minério pronto/acessível, inclusive durante a espera de respawn. Não ficar imóvel apenas esperando spawn, cooldown de um alvo ou falta de candidato. Reavaliar rotas e alternativas seguras; interromper a marcha para atacar, cancelar, aguardar condição indispensável ou quando não houver movimento seguro possível. Nunca forçar caminhada cega contra paredes ou para o vazio.
- **PED-02 — Busca durante o percurso:** procurar minérios enquanto patrulha e enquanto caminha até outro alvo, inclusive os que acabaram de nascer; não passar por um recurso próximo e acessível sem considerar a prioridade. Patrulha da V175 verifica candidatos aproximadamente a cada 0,4s; V176 usa raio local de 45 studs. Evitar que planejamento prolongado paralise a exploração desnecessariamente.
- **PED-03 — Minérios elevados:** incluir recursos no chão, paredes e acima do personagem. Considerar distância 3D à superfície das partes do recurso inteiro e altura da cabeça, sem descartar só por elevação ou distância ao centro. Procurar acesso/apoio em alturas diferentes.
- **PED-04 — Câmera:** permanecer em terceira pessoa (Classic) durante caminhada e mineração. A câmera precisa efetivamente girar na horizontal e na vertical até centralizar o minério selecionado, acompanhar sua geometria e manter o foco; apenas trocar o modo para terceira pessoa não satisfaz o requisito. Reposicionar a câmera externamente ao personagem quando necessário, sem atravessar paredes; posicionar o cursor sobre o material e validar o raio antes do clique. Liberar controle da câmera ao terminar, parar, morrer, trocar categoria ou recarregar. Não forçar LockFirstPerson em PEDRAS. Ajustar o raio da câmera sem ampliar o alcance de ataque.
- **PED-05 — Alcance:** 10 studs nominais, medidos do personagem à superfície do recurso, não da câmera. A hipótese raiz/cabeça da V176 precisa de validação no jogo. A distância de busca não é a distância de ataque.
- **PED-06 — Seleção:** preservar tipos ON/OFF individuais, novos tipos OFF, lista negra (bloquear desativa, liberar mantém OFF), ordem editável e MAIS PERTO. MAIS PERTO ON ignora ordem dos tipos entre candidatos habilitados e acessíveis; OFF respeita ordem, com prioridade entre candidatos acessíveis. Não penalizar um alvo só porque foi abandonado em favor de outro melhor.
- **PED-07 — Navegação:** aproveitar trilhos mapeados e caminhos terrestres, preferir caminhos sem salto; validar piso e espaço para o corpo, evitar escalada de parede, saltos inúteis, TP final e travessia artificial em PEDRAS. Plataforma normalmente não colidível na mina. Reavaliar falhas e tentar outros acessos em vez de repetir um trajeto inválido. Conservar a preferência global de SPEED, sem sprint automático nesse percurso.
- **PED-08 — Ataque:** equipar picareta adequada, reavaliar geometria que muda durante dano, confirmar visada e pertencimento do raio ao recurso, rejeitar outros objetos; distinguir envio de clique de dano confirmado. Ao esgotar alvo, procurar outro sem pausa artificial. Falhas temporárias não devem virar blacklist permanente.
- **PED-09 — Estado:** manter preferências, prioridades, blacklist, ativação e MAIS PERTO no Auto Reload e no armazenamento disponível. Não ativar por arquivo em nova sessão.

## 3. ÁRVORES e tarefas associadas

- **ARV-01:** reconhecer árvores por sinais replicados e escolher a mais próxima acessível pela superfície 3D; reavaliar durante percurso, procurar novos recursos após corte, liberar alvo e voltar a considerá-lo após crescimento. Excluir BerryBush e suportes de árvore indevidos.
- **ARV-02:** equipar Axe automaticamente quando necessário (V132+), confirmar ferramenta; câmera conforme CAM-01 durante caminhada e corte, mira central validada e cor verde/vermelha; aproximação final curta somente dentro dos limites e verificações já existentes. Preservar plataforma local e regras de travessia seguras da categoria; sem estender essa lógica a PEDRAS.
- **ARV-03:** preservar os quatro métodos manuais de ataque (Virtual Input padrão, mouse1click, mouse1press/release, Tool:Activate fixo); não combinar métodos no mesmo golpe nem mudar escolha salva silenciosamente. V78: usuário confirmou Virtual Input.
- **ARV-04:** manter prioridades editáveis e ON/OFF individuais de trigo, Berry, árvores e Vaca (Pet), com preferências persistentes. Tarefa indisponível permite tarefas inferiores; recuperação de solo pendente tem precedência de segurança. Não interromper uma ação incerta para duplicá-la.
- **TRI-01:** colher apenas trigo maduro confirmado; novos lotes exigem maturidade integral do canteiro. Autorizações de plantas restantes não se transferem às mudas novas. Preservar caminho rápido F + clique olhando para baixo, com câmera conforme CAM-01 (V182+), sementes durante lote e retorno ao machado.
- **TRI-02:** replantar exatamente no solo original, verificar nova muda/consumo; não repetir F nem clique incerto sem evidência de solo vazio estável. Registrar pendência antes de F e recuperar sem limite definitivo, com espera progressiva, revalidação de solo/ilha e transferência de pendências por Auto Reload (V171). Não plantar em buracos desconhecidos sem registro. Pendências em memória não persistem após reinício completo.
- **BER-01:** BerryBush apenas quando estágio atual e Harvestable ou interação real confirmarem maturidade (V151); não visitar repetidamente arbusto vazio/desconhecido; revalidar antes de F e observar resultado.
- **VAC-01:** tarefa de vaca é carinho Pet, não leite. Usar disponibilidade/LastPet quando replicado e confirmar prompt Pet antes de F; confirmar alteração e evitar repetição. 300s é hipótese documentada, não confirmação do servidor. Em desníveis validar apoio, visada e rota de retorno, sem TP novo.

## 4. BLOCOS

- Aba independente, múltiplos tipos e ferramenta exata; ordenar por quantidade, preservar seleção. ATUALIZAR inicia uma varredura manual parcelada, sem varredura automática periódica ou ao abrir. Revalidar alvos do cache antes de agir.
- Preservar índice entre versões compatíveis na mesma sessão (PlaceId, JobId, UserId e schema); não serializar instâncias em JSON. Nova sessão requer nova coleta.
- Fixar alvo durante a quebra, confirmar raio e destruição/HP, recuperar falhas e manter ON até comando de parada. Preservar acesso inferior/retorno com validações existentes, sem ampliar TP ou colisões indevidamente.
- Permitir troca automática e manual de versão mesmo enquanto BLOCOS estiver ativo. Em reload na mesma sessão, retomar BLOCOS se índice, seleção e ferramenta forem válidos; não iniciar em sessão nova. Preservar apoio temporário durante a troca quando necessário. P/X e troca de categoria cancelam.

- **BLO-01 — Descida rápida e segura:** acelerar plataforma em descidas profundas, com redução de velocidade se o personagem perder contato. Não soltar apoio para piso distante nem descer abaixo da margem segura; não contornar respawn.
- **BLO-02 — Apoios protegidos:** não quebrar o bloco que sustenta o personagem nem os blocos efetivamente identificados como apoios da descida. Revalidar apoio antes e durante ataque; manter seleção e contagens do HUD. Proteção por peças observadas é conservadora e pode excluir blocos válidos; não presumir autoria sem metadados.

- **BLO-03 — Profundidade útil:** procurar posições de ataque válidas dentro da faixa segura; não descartar um bloco só porque a posição inferior ideal fica fora dela. Manter a margem conservadora atual até evidência específica do mapa. Não contornar retorno ao spawn, criar TP ou forçar descida sem apoio.
- **BLO-04 — Seleção vertical e recuperação:** considerar blocos selecionados acima e abaixo, priorizar alvos imediatamente acessíveis, tentar outra face/rota segura e liberar temporariamente alvos inacessíveis. Manter ON durante espera recuperável; se todos forem protegidos, inacessíveis ou estiverem em espera, informar sem forçar movimento.
- **BLO-05 — Diagnóstico:** indicar quantidades acima/abaixo, protegidos, em espera e Y dos pés quando não houver alvo elegível.

### Limite de profundidade observado

- Teste independente de profundidade V10 (28/11/2026): captura do HUD mostra Y atual do personagem = -97,3, menor Y registrado = -91,1 (contador aparentemente não atualizado durante pausa), menor bloco Y = -90,0 e FallenPartsDestroyHeight = -500. Usuário relata retorno ao spawn ao descer um pouco mais. Portanto, o limite prático observado do mapa é próximo de Y=-100, não -500; valor exato e mecanismo não confirmados. Para rotas inferiores e plataforma, adotar provisoriamente margem conservadora com Y do personagem >= -90 neste mapa, verificar também altura dos pés/plataforma e interromper descida antes de ultrapassar o limite; não tratar esse valor como universal. Não tentar contornar o retorno ao spawn.

## 5. ENTREGA

- Seleção persistente de destinatário e item exato; confirmar ferramenta/slot. Buscar posição frontal a 6 studs, câmera conforme CAM-01; manter ponto e direção fixos durante entrega, sem seguir destinatário, ancorar ou teleportar. Pausar se o ponto for deslocado ou destinatário sair do alcance.
- Não substituir slots ocupados intencionalmente. Preservar cache de slots confirmado e revalidar instância. Se interface não permitir seleção segura, solicitar ação manual.
- TESTE até 10 Q; modo contínuo até estoque acabar. Até três drops pendentes, repor uma vaga após desaparecimento confirmado, com ritmo adaptativo. Não enviar Q extra quando evidência é ambígua; desaparecimento não prova coleta pelo destinatário. Após possível envio, não reiniciar lote automaticamente nem duplicar contagem.
- Manter ON em falhas recuperáveis e ao aguardar comando após conclusão/ação incerta, conforme V131. Cancelamento libera movimento, inputs, AutoRotate e observadores.

## 6. SPEED, CORRER e inventário

- SPEED independente, adaptativo e persistente, inicia solicitando 100 ao ligar; respeitar limites observados e restaurar quando aplicável. Não calibrar com sprint, salto, obstáculos ou estados temporários; não disputar controle durante stun/ragdoll. Não confundir limite de caminhada automatizada com limite do jogo.
- CORRER opcional por Shift/Ctrl; não depender de alterar WalkSpeed. Manter cache de hotbar 1–9 por PlaceId, nome e rótulo, somente após confirmação; invalidar e procurar novamente se mudar. Não reorganizar slots sem necessidade.

## 7. HUD, câmera e ciclo de vida

- Abas separadas: ÁRVORES, PEDRAS, BLOCOS, ENTREGA, OBJETO. Troca de categoria encerra operação anterior. Modos começam OFF em nova sessão; recuperação de falhas não desliga automaticamente o modo, salvo parada explícita ou condições de segurança documentadas.
- P libera câmera/cursor e cancela automação; X encerra controlador e gerenciador, desconecta eventos, libera teclas/cliques, restaura câmera e remove plataforma/destaques. Preservar recuperação após respawn e proteger contra workers antigos.
- OBJETO é inspeção local somente de dados replicados: parte/modelo, fixação L, copiar, vizinhos, antes/depois e monitor. Limpar destaque ao sair/fechar/reload.
- Anti-AFK existente é independente, sem botão, com limpeza ao fechar; usar apenas em ambiente autorizado.
- Preservar posição dos HUDs, cores, escala e limites da tela. Minimizar gerenciador oculta HUDs/mira sincronizados sem pausar tarefas; restaurar visibilidade anterior.

## 8. Loader e publicação

- Loader V9: cinco maiores versões numéricas, Auto Update consulta a cada 5s (sem promessa de propagação), Auto Reload ON segue maior ID inclusive test; seleção manual fixa até nova ID, canal estável desliga reload. Não bloquear atualizações durante BLOCOS; preservar apoio durante a transição.
- Preservar hooks KuroKeyControllerStop, KuroUniversalGetState/ApplyState e preferências (Kuro_Universal_Trees_Settings.json, configurações do loader e legado separados); transferir estado de categorias compatíveis e HUD em memória, nunca iniciar modo ativo de arquivo.
- Preservar versões publicadas, criar novo versions/Vn.lua, registrar SHA completo no manifesto, canal test, atualizar README, CHANGELOG e este arquivo quando necessário; verificar conteúdo no GitHub antes de anunciar. V40 continua stable até aprovação.
- Revisar alterações antes de Auto Reload; código remoto requer confiança no manifesto. Mudanças executáveis no loader exigem reexecução; edição de comentários/documentação não exige.

## 9. Pendências conhecidas — V181 (não confirmadas como corrigidas)

- Relato atual: personagem voltou a ficar parado esperando minérios. A função de patrulha da V177 é igual à V176; ainda existe caminho de parada quando nenhum trecho seguro é localizado, e planejamento local interrompe movimento. PED-01 e PED-02 exigem revisão; causa exata em jogo não confirmada.
- Relato do usuário na V177: terceira pessoa ativada, porém a câmera não se orientava diretamente para o minério. V178 tenta corrigir com controle temporário Scriptable, foco e orientação no alvo. Teste em jogo pendente; a seleção inicial ainda testa visada da cabeça. Verificar PED-03/04/05, liberação de câmera e desempenho.
- Revisão estática anterior: possível acesso inválido a path.railGraph em Path nativo; cooldown de 30–300s por falhas de recurso; alteração de tamanho não renova prazo geral de ataque; possível interação entre SPEED e mineração; comandos do loader podem ser ignorados enquanto ocupado. Investigar, não tratar hipóteses como bugs confirmados em execução.
- Relato na V178 em BLOCOS: descida lenta, tentativa de quebrar blocos usados como apoio e aparente contato com void. V179 aplica descida nominal até 24 studs/s, guarda de apoios e limite conservador da plataforma em -90; confirmar em jogo. Como o PlaceId específico não foi registrado, a margem vale provisoriamente para BLOCOS em todos os mapas até identificação confiável.
- V178 e V179 não foram validadas integralmente no Delta. Usuário relata V179 sem movimento, V178 ainda caminha mas apresenta problema de void. V180 restaura ajuste de piso da V178 e restringe proteção aos apoios físicos observados, removendo bloqueio de colunas inteiras. Confirmar movimento, descida e reload no jogo; causa exata da regressão não comprovada. O relato de V177 confirma terceira pessoa, não alinhamento da câmera. Não afirmar que testes em jogo foram feitos. Registre novas evidências e marque pendências resolvidas somente com indicação clara da verificação realizada.

- Relato V180: personagem parado no meio, com blocos acima e abaixo, descida aparentemente interrompida cedo. V181 tenta corrigir seleção vertical e recuperação de acesso sem reduzir margem de segurança. Teste em jogo e compilação pendentes; confirmar BLO-03/04/05.

## 10. Checklist antes de publicar (obrigatório)

- [ ] Ler requisitos, histórico relevante, manifesto e base completa; verificar conflitos entre versões.
- [ ] Comparar diff: nenhuma regressão não solicitada; preservar hooks, categorias, preferências e versões arquivadas.
- [ ] PEDRAS: com zero recursos disponíveis, continua patrulhando quando há caminho seguro; recurso nasce durante caminhada e é considerado; minério próximo/elevado; terceira pessoa no ataque com câmera realmente alinhada e acompanhando o minério; retorno ao controle normal; alcance a partir do personagem; ON/OFF, blacklist e MAIS PERTO.
- [ ] Testar ou revisar cancelamento P/X, respawn, troca de aba, Auto Reload, troca durante BLOCOS com retomada e apoio temporário, e limpeza de input/câmera/plataforma. Conferir descida rápida, apoio atual/coluna protegidos e limite de profundidade.
- [ ] BLOCOS: verificar alvos acima/abaixo, troca após falha de acesso, diagnóstico de espera/proteção e uso da faixa segura sem ultrapassar margem.
- [ ] Revisar fluxos de árvores, trigo/replantio, Berry, Pet, blocos, entrega, SPEED e inspetor que possam ser afetados.
- [ ] Verificar sintaxe/compilação Luau se ferramenta disponível; separar verificação estática de teste em Roblox/Delta. Declarar o que não foi possível testar.
- [ ] Atualizar documentação e pendências, conferir SHA/manifesto e manter canal test até aprovação.

## 11. Mensagem para novo chat

"Continue meu projeto Kuro-Controller: https://github.com/kurofunways-cpu/Kuro-Controller. Leia REQUIREMENTS.md, README.md, CHANGELOG.md, projects.json e o manifesto da linha relevante no GitHub. Islands está em pausa; o novo projeto é separado. Analise o código completo da versão correta, confira todos os requisitos e preserve as funcionalidades anteriores. Registre e arquive cada avanço no GitHub conforme CONT-02, sem esperar solicitação. Use latestArchived para a base de trabalho; não altere a versão ativa do Loader sem meu pedido."


## Islands — Profundidade V21–V23 (experimental)

- **PROF-01 — Centro único:** tamanhos fixos 7×7, 9×9, 11×11, 15×15 e 19×19; em A/B livre reduzir dimensões pares para ímpares, mantendo um bloco central. Preservar limite de 400 células, seleção A/B, reconhecimento de superfícies finas, construção no slot 8 e confirmação de colocação.
- **PROF-02 — Quebrar área:** botão QUEBRAR ÁREA separado da construção, usando a mesma área A/B e picareta no slot selecionável 1–9 (padrão 9). Revalidar ferramenta, camada, identidade e raio do alvo; não atacar área vizinha, apoio diretamente sob o personagem ou alvo substituído. Confirmar destruição antes de contabilizar.
- **PROF-03 — Prioridade de proximidade:** medir a distância à superfície do bloco antes de movimentar-se e tentar primeiro o mais próximo; desempatar pela distância ao centro. Se inacessível, tentar outra posição de ataque ou alvo. Recalcular após movimentação e manter caminhada normal em piso real como primeira opção.
- **PROF-04 — Apoio auxiliar:** se rota terrestre não for segura, usar plataforma local auxiliar na mesma altura da área marcada para tentar chegar ao lado de blocos isolados; verificar contato, margem de queda, obstáculos e corredor, sem TP, sem descida forçada, sem atravessar paredes ou remover o bloco diretamente sob os pés. Preservar o apoio ao pausar; OFF da plataforma C quando parado, X e respawn mantêm limpeza existente. A plataforma auxiliar reaproveita a plataforma manual C (nome KuroDepthManualPlatform); não interfere com o apoio de descida nem entra nos raycasts de blocos. Se não houver acesso seguro, informar e deixar os blocos restantes.
- V21 e V22 foram arquivadas exatamente como fornecidas; V23 é a nova versão experimental da linha Profundidade em `projects/islands/depth/V23.lua`, com histórico em `projects.json`. V20 preservada. O controlador principal continua V181 TESTE, V40 stable; V182 pendente. Loader V10 permanece inalterado. A seleção manual de Profundidade no catálogo carrega V23; não há autoexecução.
- Revisão estática: V23 altera apenas fluxo de quebra, prioridade, apoio auxiliar e identificação de versão. Não houve compilação Luau nem teste no Delta. A plataforma exige camada acessível, contato e rota horizontal livre de até 60 studs; não garante alcançar todos os blocos, nem atravessar a geometria do jogo. Testar com piso contínuo e blocos isolados, pausa, X, respawn e mudança de ferramenta.

## Loader V11 — catálogo desatualizado (2026-11-29)

Usuário relatou que ATUALIZAR LISTA no V10 ainda mostrava Profundidade V20, embora o catálogo no GitHub já apontasse V23. Causa provável: cache do executor/CDN; não confirmada no Delta. V11 consulta o último commit de projects.json via API do GitHub e lê o catálogo pelo SHA; consulta também URLs raw main e refs com nonce e seleciona a maior revisão, com versão de Profundidade como desempate. Mantém o catálogo mais novo já obtido durante a sessão e mostra revisão, versão e origem no HUD. Falha de consulta preserva a lista anterior. Toda alteração futura em projects.json deve incrementar revision (iniciada em 1). ATUALIZAR LISTA não reinicia o script ativo: selecionar a nova versão manualmente, com os controles de segurança existentes. Sem autoexecução/auto reload de projetos. V10 arquivado em projects/loader-history/V10.lua; gerenciador V9, controlador V181, stable V40 e Profundidade V23 intactos. Reexecutar loader.lua para receber V11; se cache persistir, usar o link fixo do commit 62f07217e63eb9f872628cff816b9005bb26878c. Código e catálogo conferidos no GitHub; sem compilação Luau ou teste no Delta. API sujeita a limite e cache não pode ser eliminado com garantia.

## Islands — Profundidade V24–V31: continuidade e construção rápida (2026-11-29)

**CONT-02 — Registro obrigatório contínuo (2026-11-29):** por solicitação expressa do usuário, registrar no GitHub, na mesma entrega de cada avanço, todo novo requisito, versão preparada, relato de teste, erro, hipótese, correção e pendência relevante. Arquivar o código completo disponível em versão imutável, verificar o arquivo publicado e atualizar o histórico e o catálogo de arquivos; não esperar pedido adicional para registrar. Se o arquivo não estiver disponível ou o GitHub falhar, documentar a lacuna e informar ao usuário. Distinguir hipótese, revisão estática e resultado de teste relatado. Esta autorização permanente é para registro e arquivo, não para trocar a versão ativa do Loader, promover stable ou executar scripts automaticamente; essas mudanças continuam exigindo pedido explícito. Ler os documentos e latestArchived antes de retomar o trabalho em novo chat.

### Histórico e evidências
- V24: pedido de TP sobre a pedra (não ao lado) até 10 studs; proteção antes de quebrar, prioridade por proximidade e sequência de alvos. C ON durante a operação.
- V25: vídeo 2026-11-29_05-07-10.mp4 serviu de referência para câmera quase vertical em terceira pessoa, fixa em orientação e acompanhando personagem; remover pausas artificiais entre quebras, avançar após confirmar destruição, manter visada e apoio. Usuário enviou imagem de falha de acesso após duas quebras.
- V26: tentativa de corrigir falsas colisões com testes geométricos e ajuste vertical, rotas alternativas e diagnóstico.
- V27: persistência local de A/B, tamanho e slot da picareta por usuário/PlaceId; o usuário relatou posteriormente que V27 funcionou após excluir e executar novamente.
- V28: tentativa de corrigir falta de movimento, aproximação terrestre e diagnóstico de seleção antiga; usuário relatou recorrência do erro e suspeitou da falta de plataforma para aproximar pelo ar.
- V29: tentativa de corrigir a inicialização do apoio na altura atual, aproximação pelo ar em etapas e recalibração por início. Causa exata do erro de reinicialização ainda não confirmada.
- V30: construção rápida inspirada na quebra, apoio automático, TP curto até 10 studs, fronteira incremental, prioridade de posição próxima, confirmação em frames, câmera superior com alternativa lateral. Não remover confirmação de colocação nem proteções para obter velocidade.
- V31: contador permanente de total, existentes e faltantes da área, atualizado durante construção e quebra; por exemplo 11×11 = 121 células. Usuário relatou que a construção ficou muito rápida após esta entrega. Este é um resultado qualitativo positivo, sem medição de velocidade, sem confirmação de todas as outras funções e sem teste direto pelo assistente.

### Requisitos permanentes adicionais
- PROF-05: TP sobre o alvo até 10 studs, apoio antes de quebrar e transição sem espera artificial após confirmação; preservar obstáculos, margem de queda e verificação de alvo. Não garantir tempo zero de servidor.
- PROF-06: câmera de quebra quase vertical em terceira pessoa; preservar orientação e acompanhamento do personagem, restaurar câmera ao encerrar. Construção pode usar vista lateral se necessário.
- PROF-07: preservar A/B, tamanho e slot selecionado em armazenamento local por usuário e PlaceId quando disponível; não iniciar operação automaticamente ao restaurar; remarcar se ilha mudar.
- PROF-08: suporte automático de aproximação em espaço vazio e recalibração em cada início; testar repetidas execuções sem excluir/recarregar, aproximação em altura diferente e limpeza de apoios.
- PROF-09: preservar velocidade da construção rápida V30/V31 relatada pelo usuário, confirmação de cada bloco, evitar buracos e quedas; contador permanente total/existentes/faltantes.
- Pendências: validar no Delta as correções de acesso/reinício V29+, contador V31, seleção salva, cancelamento, troca e respawn. Não tratar hipótese sobre plataforma como causa confirmada.

### Arquivo e versão ativa
V24–V31 arquivadas integralmente a partir dos arquivos entregues nesta conversa, com leitura de todos os intervalos e conferência do conteúdo no GitHub. A última base de desenvolvimento é V31; a versão atualmente selecionada pelo Loader permanece V23, pois arquivar não altera o script ativo. O controlador V181 e o Loader V11 permanecem intactos. O catálogo contém latestArchived e histórico; incrementar revision em toda alteração futura.
- V24: `projects/islands/depth/V24.lua` — commit `8681e887b8509882ec415ccca01c6b04d759fb85`.
- V25: `projects/islands/depth/V25.lua` — commit `56cd7fa738fc430b1f609abfd71713b866711aa7`.
- V26: `projects/islands/depth/V26.lua` — commit `8eb82b672d75bb3f35638527c513aa277b6a5b4c`.
- V27: `projects/islands/depth/V27.lua` — commit `6895f15bbad3f54436f7bf221fa81b4fea6f3fd5`.
- V28: `projects/islands/depth/V28.lua` — commit `ffc571b0bb945f4576a0c89cb105bf49f31a017c`.
- V29: `projects/islands/depth/V29.lua` — commit `3d839c9cc734968befe20090f35e17152d0ce77b`.
- V30: `projects/islands/depth/V30.lua` — commit `94d2c53b2956bad1e5394d7caa0ae1d84e7f6387`.
- V31: `projects/islands/depth/V31.lua` — commit `1dfa0db4b30201c7c47b9233df8083d1af97cad5`.

## Controlador V182 — câmera superior compartilhada (experimental)

**CAM-01 (requisito permanente):** por solicitação do usuário, reutilizar a técnica de câmera superior da Profundidade V31 em todas as automações do controlador principal: ÁRVORES, PEDRAS, TRIGO (colheita/replantio), BERRY, PET/VACA, BLOCOS e ENTREGA. Preferir orientação estável, visão quase vertical em terceira pessoa e acompanhamento do personagem. Durante interação, a V182 centraliza o ponto validado com o mesmo ângulo (em vez de deslocar o cursor livremente como V31); durante percurso acompanha a raiz. Não aumentar o alcance de ação por causa da altura da câmera. Se teto/copa/parede impedir a visada, manter alternativa anterior com raio confirmado: terceira pessoa externa em PEDRAS; primeira pessoa quando necessária nas outras interações. Não alterar direção corporal, regras de ferramenta, seleção, limites, apoios, confirmação ou tempo de ação. SPEED e INSPETOR sem automação ativa não tomam controle da câmera; inspeção manual mantém câmera livre. P, X, troca e respawn devem liberar o controle e restaurar o estado. Este requisito substitui a preferência anterior de primeira pessoa obrigatória nas interações e câmera intocada durante ENTREGA.

V182 foi preparada a partir de V181 (não a partir do antigo rascunho de correção de profundidade). Reutiliza deslocamento da V31 (0,27,2.5 studs), testa alturas reduzidas e visada, usa um controlador comum e mantém as confirmações individuais. As pendências BLO-06/BLO-07 continuam abertas; a antiga proposta não foi publicada. Arquivo completo: `versions/V182.lua`, commit `510d3bbde7da7eb405791f93f5e0e7dad69fd1c3`, blob `750e23fb9712e468cd6fb9695d1df5129de5c27c`. 25 alterações por âncoras e conferência do conteúdo após arquivamento; sem compilação Luau nem teste no Delta. Testar todas as categorias, foco em minas cobertas, troncos sob copa, seleção de trigo e solo original, F Harvest/Pet, blocos inferiores, entrega, desempenho e restauração após P/X/respawn. V182 é a base arquivada mais recente do controlador. Manifesto versions.json permanece V181 experimental e V40 stable; Profundidade V31 arquivada/V23 no Loader não foi alterada. Sem promoção automática, conforme CONT-02.

## Diagnóstico de outras sementes e culturas (2026-11-29)

Usuário perguntou se precisa enviar dados sempre que outro tipo de semente for plantado e relatou uma ocorrência antiga em que outra cultura plantada não foi colhida. Espécie e versão daquela ocorrência não identificadas. Revisão da V182 arquivada (base do fluxo V181): wheatName e register restringem o registro de culturas a Wheat/Trigo e variações de nome previstas; seedName e seeds restringem sementes a trigo. A leitura de stage, stage-N.Harvestable, atributos, prompt F e geometria permite reconhecer automaticamente maturidade de trigo compatível; não constitui descoberta genérica de culturas. O aprendizado de nível é por chave de estágio e PlaceId, não por espécie. O reconhecimento de outras culturas exigiria extensão separada, descoberta por metadados/estrutura e perfis por espécie, validação da semente correspondente, maturidade e confirmação de replantio no solo original; dados do inspetor seriam necessários apenas se a estrutura ou interação não puder ser identificada automaticamente. A restrição atual é uma explicação plausível, não confirmação da causa do relato antigo. Pergunta respondida; nenhuma mudança de código ou promoção de versão realizada. Pendência de possível suporte genérico a culturas, não autorizada nesta pergunta.
