# Kuro-Controller

Gerenciador de versoes e arquivo historico de scripts Lua. Use apenas em ambientes em que voce tem autorizacao para executar os scripts. O repositorio e publico; nao inclua credenciais, tokens ou configuracoes pessoais.

## Gerenciador de versoes

- `loader.lua`: HUD independente **VERSOES**. Mostra a versao ativa, lista de versoes, Auto Update, Auto Reload, Verificar agora e Seguir estavel. X encerra o gerenciador e o controlador.
- `versions.json`: manifesto das versoes disponiveis, com identificador, canal e SHA completo do commit que contem o arquivo.
- `versions/`: arquivos originais arquivados. Nao sobrescreva uma versao publicada; crie um novo ID.
- `CHANGELOG.md`: historico, testes e regras de compatibilidade.

Padrao: V40 estavel (confirmada pelo usuario em teste de montaria), V45/V46/V47 experimentais. Auto Update e Auto Reload ligados; verificacao a cada 5 segundos enquanto o loader estiver aberto. Apenas a versao designada como estavel e instalada automaticamente. Selecionar uma versao na lista fixa seu ID e commit; para voltar a acompanhar o canal estavel, clique SEGUIR ESTAVEL. Verificar agora consulta o manifesto e pode aplicar uma nova estavel; para apenas consultar sem executar, abra versions.json no navegador.

## Publicar uma nova versao

1. Preserve os arquivos anteriores. Teste o novo codigo e adicione versions/V48.lua (ou o proximo ID).
2. Registre o SHA de 40 caracteres do commit que publicou esse arquivo.
3. Acrescente uma entrada em versions.json com id, channel (test ou stable), ref (SHA) e note.
4. So depois de testes, defina o campo stable para o ID aprovado e marque seu canal stable.
5. Atualize CHANGELOG.md e os comentarios no codigo. Nao remova os hooks de encerramento/salvamento.

As URLs dos scripts sao construidas somente a partir deste repositorio e do SHA fixado. O loader baixa e compila o candidato antes de encerrar a versao ativa. Se a inicializacao falhar e a limpeza for possivel, tenta reexecutar a versao anterior da memoria. Isso nao detecta falhas tardias nem garante rollback apos falhas de conexao/execucao. O loader nao foi validado em um cliente Delta real.

## Persistencia e ciclo de vida

- Configuracoes do controlador: Kuro_Key_Controller_V7_Settings.json; copia de sessao: getgenv().KuroKeyControllerSavedState.
- Configuracoes do loader: Kuro_Version_Manager_Settings.json.
- Backup do loader: Kuro_Version_Manager_CoreBackup.json; conserva snapshot e spinSpeed para retornar de versoes antigas.
- Hook principal: getgenv().KuroKeyControllerStop. Diagnostico: KuroMountMonitorStop. O loader tem KuroVersionManagerStop.
- O X do loader encerra o controlador e o gerenciador. O .delete do controlador encerra a sessao sem apagar preferencias. O loader observa o encerramento e fecha em seguida.
- A persistencia em disco depende de readfile/writefile. Se indisponiveis, a memoria do executor dura somente durante sua sessao. A troca de versoes preserva os campos comuns e a extensao spinSpeed; futuros campos exigem migracao explicita.
- Sincronizacao entre dispositivos nao faz parte desta entrega.

## Referencia para manutencao

V40: base que o usuario aprovou para mount. V45: confirmacao por modelo e HUD. V46: restaura spin experimental e altera comando mount. V47: animacao automatica durante orbit, experimental.

Leia o cabecalho do arquivo especifico antes de alterar comportamento. Consulte CHANGELOG.md para comandos, evidencias de testes e restricoes conhecidas. O jogo pode mudar suas implementacoes internas.

## Seguranca

O auto reload executa codigo publicado por quem controla este repositorio. Um SHA fixa o conteudo de uma versao, mas nao substitui a confianca no manifesto. Ative 2FA, revise commits e mantenha a branch protegida. Desative Auto Reload para revisar atualizacoes manualmente. Nao distribua tokens e nao grave segredos no GitHub. O uso de scripts externos em jogos de terceiros pode violar regras da plataforma.

## Tema do HUD (loader v2)

O loader v2 usa tema escuro roxo. As cores de `hudTheme` em `versions.json` podem ser editadas sem publicar uma nova versao do controlador. Os valores aceitos sao cores hexadecimais #RRGGBB. O HUD aplica as cores na proxima consulta ao manifesto (normalmente 5s, sujeito a cache e rede), mesmo com uma versao fixada. O Auto Update deve estar ligado, ou use Verificar agora. O loader v1 precisa ser executado novamente uma vez para instalar o v2; alterar o arquivo loader.lua nao atualiza a copia ja executada. O tema nao altera comandos ou configuracoes do controlador. Ainda nao testado no Delta.

Para continuar em outro chat, envie o link deste repositorio e peca para ler README.md, CHANGELOG.md e o codigo da versao relevante antes de fazer alteracoes.

## Linha universal (V48 TESTE)

A V48 e independente dos controladores especificos do Pilgrammed. Primeira categoria: ARVORES. Escolha V48 na lista VERSOES; V40 permanece no canal estavel. Equipe manualmente uma ferramenta de corte e ative ARVORES. Usa nomes/tags/atributos comuns, PathfindingService, Humanoid:Move e Tool:Activate; nao teleporta nem reorganiza o inventario. CORRER e opcional, desligado por padrao, tecla Shift ou Ctrl configuravel. Plataforma local de 8x8 acompanha os pes enquanto ativo, conserva altura de apoio quando nao ha chao e e removida ao desligar ou fechar. Nao garante protecao contra void em jogos com validacao do servidor. Arvores decorativas ou nao alcancaveis sao ignoradas temporariamente. Preferencias em Kuro_Universal_Trees_Settings.json; modo inicia desligado. X e hook KuroKeyControllerStop encerram HUD, movimento, sprint e plataforma. Sem teste no Delta; reconhecimento de arvores e corte dependem do jogo. Nenhuma versao antiga alterada.

## V49 TESTE — Corte universal

Usuario confirmou que V48 chegou a arvore, mas nao cortou. V49 prioriza troncos, calcula alcance ate a superficie, vira o personagem sem mudar a posicao e oferece CORTE: CLIQUE NO TRONCO (padrao) ou TOOL:ACTIVATE, sem combinar os dois no mesmo golpe. Exibe ferramenta, golpes enviados e HP quando replicado; envio de input nao confirma dano. Mantem sprint opcional, plataforma local e inventario manual. Preferencia method salva no mesmo JSON universal. Clique depende do executor, camera e controles do jogo; pode exigir mover HUD para nao cobrir alvo. Nao testada no Delta. V48 preservada, V49 experimental.

## V50 TESTE — Clique continuo e camera

Base V49 preservada. Durante corte, camera olha continuamente para a superficie do tronco a cada frame (apos atualizacao normal da camera), preserva posicao/zoom e nao altera CameraType. Clique direcionado com 70ms pressionado e 100ms de intervalo (cerca de 6 cliques/s, sujeito ao cliente); TOOL continua alternativa. Para ao esgotar alvo ou apos 15s sem progresso observavel; queda de HP replicado renova prazo. Libera mira e input ao desligar, fechar, trocar alvo ou respawn. Caminhada, sprint, plataforma e configuracoes mantidos. Se HUD cobrir centro da tela, mova-o/minimize o gerenciador. Sem validacao em Delta; envio de cliques nao garante dano. V50 experimental, V40 estavel inalterada.

## V51 TESTE — Aproximacao final e troca imediata

Base V50 preservada. Caminha ate ficar a 5,5 studs da superficie do tronco; tenta TP final para 1,6 studs da superficie horizontal, limitado a 7 studs de deslocamento e 3 de altura. Verifica solo, obstaculos e espaco do personagem; se nao houver posicao segura detectada, permanece no local. Reposiciona plataforma junto ao TP. Camera e cliques continuos mantidos. Ao detectar alvo removido/esgotado, libera mira e procura a proxima arvore sem pausa artificial; alvos sem progresso continuam com limite de 15s. Deteccao depende de estado replicado, TP pode ser recusado pelo jogo. Sem teste no Delta. V51 experimental; V40 continua estavel.

## V52 TESTE — Primeira pessoa durante corte

Base V51 preservada. Ao chegar ao alvo e concluir a aproximacao final, ativa Player.CameraMode LockFirstPerson antes do primeiro clique, mantendo mira continua no tronco. Ao liberar alvo, desativar, morrer ou fechar, restaura CameraMode anterior; nao modifica CameraType, CameraSubject nem limites de zoom. Jogos com camera personalizada podem ignorar o modo; zoom anterior exato nao garantido. Caminhada, sprint, TP final, cliques continuos, plataforma e troca imediata de alvo mantidos. V52 experimental, sem teste no Delta.

## Loader v3 — Cinco versoes mais recentes

O HUD ordena IDs numericamente, do maior para o menor, e exibe somente as cinco versoes mais recentes. Novas entradas retiram automaticamente a mais antiga da lista visivel. Preserve arquivos e entradas historicas em versions.json; o botao de canal estavel continua independente da lista (V40 atualmente). A versao fixada pode continuar ativa mesmo apos sair da lista. O manifesto usa parametro de tempo na consulta para tentar reduzir cache, com fallback para URL normal. Intervalo continua 5s, sem garantia de propagacao nesse prazo. Execute o novo loader uma vez; o loader v2 ja em execucao nao recebe mudancas do proprio loader. V51/V52 registradas; nenhuma versao de controlador alterada. Sem teste no Delta.

## V53 TESTE — Mira central e camera durante percurso

Base V52 preservada. Reticulo no centro da tela inteira sem GuiInset, visivel enquanto ARVORES esta ativa; verde quando o raio central atinge o alvo selecionado, vermelho quando nao. Cliques automaticos usam exclusivamente o centro do viewport (sem WorldToScreenPoint), com raycast verificando a arvore antes de enviar o golpe. Mira usa altura da camera. Nao remapeia cliques/toques manuais ou botoes do HUD. Primeira pessoa somente em alcance de corte; durante busca/caminhada, inclusive alvo quebrado antes da chegada, usa Classic e minimo temporario de zoom de 5 studs. Ao desligar restaura modo/limites originais. Mantem TP final, cliques continuos, plataforma e troca imediata. Jogos com camera/input customizado ou arvores sem CanQuery podem impedir mira/corte; ainda nao testado no Delta. V53 experimental, V52 preservada. HUD v3 exibe V53/V52/V51/V50/V49.

## V54 TESTE — Desbloqueio de camera pela tecla P

Base V53 preservada. P fora de caixas de texto cancela ARVORES, invalida worker, solta clique/sprint, retira plataforma e força CameraMode Classic, zoom minimo de pelo menos 5 studs e CameraType Custom com camera atras do personagem. Libera cursor. Funciona tambem com ARVORES desligado enquanto HUD estiver aberto. Para retomar, ative ARVORES novamente. O desbloqueio altera limites de zoom intencionalmente; cameras personalizadas podem sobrescrever o ajuste. Sem teste no Delta. V54 experimental; HUD v3 exibe V54/V53/V52/V51/V50.

## V55 TESTE — Busca ampliada, rotas distantes e saltos

Usuario relatou que nem todas as arvores eram visitadas, dificuldade com alvos distantes e subida por salto na linha universal. V55 amplia nomes, especies, tags e reconhecimento de modelos com tronco/copa, evita alguns agrupadores e mede distancia ate a superficie. HUD informa quantidade reconhecida quando procurando e distancia/numero da tentativa durante rota. Pathfinding aceita salto e escalada, tenta varios lados do tronco, recalcula caminho bloqueado ou sem progresso por 6s, ate 3 tentativas por alvo; sem limite fixo de 5s por waypoint. Salto repetido quando no chao e necessario, com intervalo de 0,65s; plataforma continua local e acompanha piso real abaixo dele, sem subir junto aos pes no salto. Alvos sem rota ficam em espera de 12s; corte mantem espera de 30s. Preserva P, mira, primeira pessoa no corte, TP final, sprint e preferencias. Nao garante detectar arvores com nomes/estrutura desconhecidos ou que nao estejam carregadas pelo streaming do Roblox; obstaculos acima da capacidade de salto do jogo ainda podem impedir o acesso. Sem teste no Delta. V54 preservada. HUD v3 exibe V55/V54/V53/V52/V51.

## V56 TESTE — Prioridade do tronco e mira validada

Usuario relatou escolha de arvores aparentemente distantes e mira lateral/voltada ao chao. V56 prioriza distancia horizontal ao eixo do tronco com pequeno desempate por distancia 3D; nao agrupa modelos de arvores entre si, evita partes nomeadas como chao, copa, raiz e hitbox ao selecionar tronco. Exibe quantidade disponivel/identificada na busca; alvos em cooldown continuam excluidos temporariamente. Mira busca pontos internos do tronco na altura dos olhos, com alternativas em altura/lateral, inclinacao maxima de 18 graus para baixo e rejeicao de faces quase horizontais e impactos proximos aos pes. Sem acerto validado, olha horizontalmente e nao clica. Confirma raio central antes do golpe e novamente depois de mover mouse; em dispositivos com mouse, valida cursor proximo ao centro e raio do cursor. Pode deixar de cortar arvores baixas, inclinadas ou malhas com geometria/nomes atipicos, e executores podem reportar coordenadas diferentes. Mantem navegacao e salto V55, plataforma, P, camera e TP final. Sem teste no Delta. V55 preservada, HUD v3 exibe V56/V55/V54/V53/V52.

## Loader V4 — Consulta redundante e diagnostico de atualizacao

Usuario relatou demora para V56 aparecer mesmo apos VERIFICAR AGORA. V4 consulta RAW main e RAW refs/heads/main a cada ciclo de 5s, com parametro anti-cache; consulta tambem a API publica de commits de versions.json e baixa manifesto fixado no SHA retornado. Compara maior ID e contagem de versoes, prefere API no empate quando consultada e conserva manifesto local se resposta regredir. API automatica limitada a uma consulta por 90s, manual a uma por 15s, teto de 40 por hora nesta sessao e pausa de 120s em falha. HUD exibe hora, maior versao, fonte, estado da API e ultimo SHA consultado. Sem token; API pode estar indisponivel ou sujeita a limites compartilhados. Nao garante propagacao em 5s, nem resolve conflitos de revisoes com mesmo ID em todos os casos. Mantem cinco versoes, configuracoes, tema dinamico, pin e canal estavel. Reexecutar loader.lua uma vez para usar V4. Nenhum core alterado; sem teste no Delta.

## V57 TESTE — Desbloqueio dos golpes

Usuario relatou que V56 nao batia na arvore. V57 remove o bloqueio por GetMouseLocation, que pode divergir no Delta, e nao envia movimento virtual de mouse em primeira pessoa. Mantem clique central e verificacao do raio antes de golpear. Aceita partes genericas do proprio alvo proximas do tronco, rejeitando partes nomeadas como chao/copa/raiz; amplia pontos de mira e permite inclinacao de ate 32 graus para baixo, sem aceitar impactos proximos aos pes ou faces quase horizontais. Se chamada de clique virtual falhar, usa Tool:Activate como alternativa sem duplicar o golpe. Mantem P, navegacao, TP final e plataforma. Sem teste no Delta; se geometria nao for consultavel ou sistema de corte for especifico, pode continuar sem cortar. V56 preservada. HUD exibe V57/V56/V55/V54/V53.

## Loader V5 + V58 TESTE — Atualizacao automatica e continuidade

Solicitado: executar automaticamente nova versao, conservar posicoes dos HUDs e estado de ARVORES, e impedir HUDs fora da tela. Loader V5 segue maior ID numerico, inclusive experimental, quando AUTO RELOAD ON; AUTO UPDATE continua consulta automatica de 5s (API com limite V4). Se escolher versao manualmente, fica nela ate surgir ID maior que o maior ja visto no momento da escolha. AUTO RELOAD OFF permite manter versao; botao canal estavel desliga reload e escolhe stable. Ao reativar reload, segue ultima versao. Loader guarda posicao do painel e captura estado do core imediatamente antes de parar; V58+ expoem KuroUniversalGetState e KuroUniversalApplyState para transferir ARVORES, posicao e preferencias sprint/key/method, inclusive rollback quando suportado. Preservar hooks em todas as novas versoes. Migracao de V48-V57 tenta ler o HUD antigo antes de fechar; retomada garantida apenas como mecanismo implementado entre cores compativeis, sem garantia de execucao em Delta. Posicoes sao salvas no JSON respectivo; estado ativo e transferido apenas em memoria durante troca, nao liga automaticamente numa nova sessao. Ambos os HUDs V5/V58 usam area util da ScreenGui, UIScale em telas menores, limitacao do arraste e reajuste na mudanca de tamanho. Nao salva nem teleporta posicao do personagem, nao preserva alvo exato; busca reinicia no local atual. Versoes antigas permanecem intactas e nao recebem limitacao de HUD/hook retroativamente. Para instalar V5 execute loader.lua novamente uma vez; confirme que titulo mostra V5 e AUTO RELOAD ON. Nenhum teste executado no Delta. V58 experimental, V57 preservada. HUD exibe V58/V57/V56/V55/V54.

## V59 TESTE — Arvore mais proxima entre ilhas

Usuario pediu prioridade sempre para a arvore mais proxima em mapa com duas ilhas. V59 ordena candidatos de todo Workspace carregado por distancia tridimensional ate a superficie do tronco, desempata pela distancia ao centro. Testa candidatos nessa ordem, valida rota (ou proximidade com linha livre) antes de iniciar deslocamento e reutiliza rota encontrada. Sem caminho, tenta o proximo candidato e reconsidera o anterior apos 12s. Nao limita a busca a ilha atual, mas nao cria travessia artificial entre ilhas sem rota navegavel. Arvores nao replicadas/streaming continuam invisiveis ao cliente. Mantem V58 hooks de continuidade, HUD, P, corte, salto, plataforma e preferencias. Sem teste no Delta. V58 preservada; HUD exibe V59/V58/V57/V56/V55.

## V60 TESTE — Replantio e travessia pela plataforma

Usuario relatou demora para reconhecer arvores replantadas e falta de rota entre ilhas. Retira cooldown de 30s apos corte concluido; espera de falhas passa a 4–5s, cancelada se HP aumenta, tronco muda ou tamanho cresce. Reavalia alvos ociosos a cada 0,4s; respeita atributos de maturidade quando replicados. Mantem prioridade por distancia V59. Se nao houver caminho normal, tenta caminhada horizontal sobre plataforma local existente, com destino em piso real, diferenca de altura ate 3 studs, distancia ate 600 studs e verificacao de obstaculos e vao. Mantem apoio durante travessia, interrompe movimento ao detectar perda de apoio, parede ou falta de progresso. Nao faz TP entre ilhas nem sobe a plataforma no vazio. Colisao local pode falhar devido ao servidor; nao garante recuperacao de queda ou travessia em qualquer mapa. Arvores precisam estar replicadas. Reavalia apos cada alvo, nao interrompe corte em andamento. Mantem hooks V58, P, HUD e preferencias. Sem teste no Delta. V59 preservada; HUD exibe V60/V59/V58/V57/V56.

## V61 TESTE — SPEED adaptativo e persistente

Botao SPEED independente de ARVORES e sprint. Ao ligar, solicita WalkSpeed 100. Se jogo substituir por velocidade positiva menor, aceita o valor observado sem forcar a cada frame. Em movimento livre no chao, sem sprint, obstaculo, travessia ou proximidade do waypoint, mede deslocamento real; duas amostras lentas consecutivas reduzem meta em 10 ate a velocidade original do Humanoid. Nao tenta contornar limites do servidor. Preferencia e valor reduzido salvos em Kuro_Universal_Trees_Settings.json e transferidos pelos hooks V58+; reaplica no novo Humanoid apos reset/morte enquanto SPEED estiver ligado. Ao desligar/fechar, restaura velocidade original se a propriedade ainda tiver o ultimo valor escrito pelo script. OFF/ON inicia nova tentativa em 100. HUD ampliado e limitado a tela. Mantem V60 replantio, travessia, P e corte. Medicao de velocidade e heuristica e pode confundir lag/mecanicas customizadas; nao garante 100 nem deteccao precisa de limites. Sem teste no Delta. V60 preservada; HUD exibe V61/V60/V59/V58/V57.

## V62 TESTE — Desembarque entre ilhas

Usuario relatou duas arvores renascidas na outra ilha sem deslocamento. V62 procura piso para desembarque ao longo da direcao da arvore e em sete deslocamentos laterais, em vez de exigir piso e linha reta junto ao tronco. Procura ate 1200 studs, diferenca de altura ate 4 studs, somente em piso detectado e trajeto sem obstaculo alto. Apos desembarcar, recalcula rota normal ate a arvore. Durante travessia, reduz magnitude do movimento para velocidade nominal de ate 22 e solta sprint sem alterar SPEED salvo; conserva apoio e interrompe ao perder apoio, encontrar parede ou ficar sem progresso. HUD indica quantidade disponivel/identificada e motivo de falha de rota quando encontrado. Espera por falha de rota reduzida a 3s. Mantem prioridade por distancia, replantio, hooks V58 e SPEED V61. Nao garante travessia: streaming pode ocultar arvores/piso, altura ou obstaculos podem bloquear, colisao local depende do servidor. Sem teste no Delta. V61 preservada, HUD V62/V61/V60/V59/V58.

## V63 TESTE — Diagnostico WalkSpeed

HUD WALKSPEED exibe pedido inicial 100, ajuste adaptativo salvo, propriedade Humanoid.WalkSpeed e velocidade horizontal medida por deslocamento. Diagnostico tambem com modo OFF. Calibracao desconsidera Shift/Ctrl e sprint virtual, mais 1,2s apos soltar, salto, obstaculos e travessia; aceita propriedade menor apenas apos 0,8s estavel em caminhada livre. Nao interpreta 15/20 automaticamente como limites do servidor. Mantem valor salvo/respawn e hooks de continuidade; OFF/ON reinicia tentativa em 100. Medicao local aproximada; sem teste no Delta. V62 preservada.

## V64 TESTE — WalkSpeed apos ragdoll

Usuario relatou perda do WalkSpeed ajustado apos receber golpe e recuperar de ragdoll. V64 detecta estados Humanoid de ragdoll, physics, falling down, getting up, platform standing, seated, alem de atributos/BoolValues comuns de stun/ragdoll e WalkSpeed zero. Pausa calibracao e preserva ajuste durante incapacitacao. Apos recuperacao estavel por 0,8s, no chao e fora da janela de sprint, reaplica o ajuste uma vez, mantendo a adaptacao anterior se jogo limitar. HUD indica ragdoll/stun, recuperando e reaplicado. Nao cancela stun nem forca velocidade durante incapacitacao; jogos com ragdoll personalizado sem sinais reconheciveis podem exigir adaptacao especifica. Mantem respawn, hooks e demais funcoes. Sem teste no Delta; V63 preservada.

## V65 TESTE — WalkSpeed ao parar e retomar

Usuario relatou que WalkSpeed 100 funcionava andando, mas voltava ao normal ao parar. V65 distingue parado/andando, preserva ajuste enquanto parado e na primeira janela de 1s de movimento, e tenta reaplicar uma vez por transicao quando detectar alteracao. Nao reduz ajuste por estar parado nem insiste continuamente contra controle da experiencia. HUD mostra REAPLICADO ou JOGO ALTEROU quando a experiencia volta a substituir o valor em repouso. Mantem recuperacao de ragdoll V64, respawn e calibracao em movimento livre. Sem teste no Delta; se a experiencia sobrescrever continuamente WalkSpeed, nao garante valor fixo. V64 preservada.

## V66 TESTE — WalkSpeed apos skills e alteracoes temporarias

Usuario confirmou que uso de skill restaura velocidade normal e exige desligar/ligar manualmente. V66 preserva ajuste salvo em alteracoes temporarias, pausa durante sinais comuns de skill/casting e stun/ragdoll, e tenta restaurar apos recuperacao. Sem sinal explicito, aguarda divergencia por 0,8s; permite uma tentativa em repouso e ate duas durante caminhada com intervalo minimo de 2,5s. So aceita valor menor persistente apos tentativas esgotadas, mais 3s e condicoes de caminhada livre. Nao insiste continuamente nem altera velocidade durante incapacitacao detectada. HUD informa RESTAURANDO, AJUSTE GUARDADO ou LIMITE OBSERVADO. Mantem reset/respawn e hooks V58+. Nao garante identificar skills personalizadas, nem recuperar 100 se experiencia rejeitar. Sem teste no Delta. V65 preservada.

## V67 TESTE — Retomada rapida do WalkSpeed

Usuario relatou pequeno atraso ao comecar a andar. V67 verifica a velocidade em intervalos de aproximadamente 50ms (antes 200ms) e permite a primeira tentativa de restauracao ao detectar a transicao para movimento, sem esperar os 0,8s da divergencia normal. Mantem verificacoes de solo, travessia, sprint, skill e ragdoll, limites de tentativas e calibracao V66. Nao garante resposta instantanea se a experiencia controlar velocidade ou a protecao temporaria estiver ativa. Sem teste no Delta; V66 preservada.

## V68 TESTE — WalkSpeed e WASD rapido

Usuario relatou retorno a velocidade normal ao alternar WASD rapidamente. V68 invalida amostras em cada pressionamento/soltura de WASD/setas e em mudancas de direcao. So permite reduzir o ajuste apos pelo menos 3s de direcao estavel e sem alteracao das teclas, e exige tres amostras de deslocamento lento em vez de duas. Toques rapidos nao reiniciam o orcamento de tentativas de restauracao; repouso de 0,6s permite nova tentativa ao voltar a andar. Mantem monitor de 50ms, pausas de skill/stun/sprint e persistencia. Nao garante velocidade fixa quando a experiencia a substitui; sem teste no Delta. V67 preservada.

## V69 TESTE — Recuperacao na inversao de direcao

Video da V68 mostrou ajuste 100 preservado, mas WalkSpeed alternando entre 100 e 16 durante S/W. V69 adiciona tentativa rapida se o valor ajustado esteve presente por pelo menos 0,10s e a divergencia surgiu junto a troca recente de tecla/direcao. Uma tentativa por divergencia, intervalo minimo de 0,15s e maximo de cinco por janela de 2s. Mantem limites de recuperacao normal, pausas de skills/stun/sprint, calibracao em direcao estavel e persistencia. Evita gravar novamente configuracao se valor nao mudou. HUD indica TROCA DE DIRECAO. Nao garante eliminar oscilacao se o jogo sobrescrever velocidade continuamente; sem teste no Delta. V68 preservada.

## V70 TESTE — Recuperacao apos salto e dano

Usuario confirmou melhora da V69, mas relatou atraso apos dano ou salto. V70 pausa calibracao durante salto e dano recente, preserva ajuste e tenta restaurar ao detectar aterrissagem ou fim da reacao ao dano. Janela de recuperacao apos sair de estado de incapacitacao reduzida de 0,8s para 0,25s; tentativa adicional apos evento recente respeita intervalo de 1,5s, solo, sprint e restricoes detectadas. HUD indica SALTO, DANO, ATERRISSOU ou POS-DANO. Nao cancela ragdoll/stun nem altera velocidade durante incapacitacao detectada. Mantem V69 e limites de adaptacao. Sem teste no Delta; V69 preservada.

## V71 TESTE — WalkSpeed durante salto

Usuario relatou perda temporaria de velocidade no ar e atraso ao aterrissar. V71 preserva ajuste durante salto normal e permite uma tentativa de restauracao da propriedade por salto em Jumping/Freefall, sem alterar impulso vertical. Permite uma tentativa separada ao aterrissar, sem esperar intervalo de 1,5s de recuperacao de dano. Mantem pausas durante incapacitacao, sprint, dano recente no ar e travessia, e nao calibra velocidade usando deslocamento aereo. Nao garante velocidade horizontal no ar, que depende da fisica da experiencia. Sem teste no Delta. V70 preservada.

## V72 TESTE — Tool:Activate

Usuario relatou que modo TOOL:ACTIVATE nao funciona. V72 verifica ferramenta equipada, Enabled, Handle quando exigido e alinhamento da mira apos RenderStepped; observa evento Tool.Activated, mantem ativacao por ate 180ms e libera com Deactivate. Diferencia chamada enviada, evento confirmado e dano observado. Se tres tentativas sem evento, ou ao menos tres tentativas e 3s sem queda de HP observavel, usa clique alternativo em golpes posteriores quando disponivel e ManualActivationOnly falso. Fallback por alvo/ferramenta, sem alterar preferencia TOOL salva; nao combina os dois metodos no mesmo golpe. Sem HP observavel, evento confirmado nao garante dano. Nao modifica Enabled, Handle, cooldowns ou scripts da experiencia. Mantem WalkSpeed V71. Sem teste no Delta; V71 preservada.

## V73 TESTE — Ativacao sem golpe efetivo

Usuario relatou que o golpe consta enviado, mas nao bate. V73 separa envios de reducoes de HP observadas, consulta Health/HP/CurrentHealth em atributos ou valores numericos replicados no alvo e tronco. Se TOOL nao confirmar progresso apos pelo menos tres tentativas e 3s (ou tres ausencias de evento), testa clique em golpe posterior, inclusive sem HP replicado. Se clique nao estiver disponivel ou ManualActivationOnly impedir alternativa, informa limitacao. Nao retorna silenciosamente a Activate quando o clique alternativo falhar. Sem HP replicado, dano permanece desconhecido; reducao de HP nao prova autoria do golpe. Nao garante compatibilidade com ferramenta ou scripts personalizados. Mantem WalkSpeed V71. Sem teste no Delta; V72 preservada.

## V74 TESTE — Memoria de compatibilidade de ferramentas

A analise anterior da V73 indicou eventos Activate sem dano e reducao de HP com clique usando woodAxe. V74 renomeia modo TOOL para TOOL:ACTIVATE AUTO; se fallback de clique gerar duas reducoes de HP observadas, guarda preferencia pelo clique para aquela combinacao de PlaceId, nome e RequiresHandle da ferramenta. Nas arvores seguintes usa clique direto, sem repetir teste TOOL. Guarda mapa validado (maximo 128 entradas) no JSON e estado de troca de versao. Se clique memorizado nao produzir progresso durante prazo de corte e houver HP observavel, invalida entrada para reavaliacao futura. Modo CLIQUE manual preservado. Nao preconfigura woodAxe nem assume que nomes iguais em experiencias distintas tenham mesma compatibilidade; sem HP replicado nao aprende automaticamente. Reducao de HP e indicio, nao prova autoria. Mantem WalkSpeed V71. Sem teste no Delta; V73 preservada.

## V75 TESTE — Tool:Activate fixo

Solicitado manter TOOL sem alternar para clique. Modo TOOL:ACTIVATE FIXO executa exclusivamente Activate/Deactivate nos golpes; ignora a memoria de compatibilidade antiga, que permanece armazenada para retorno a V74. Mantem diagnostico de evento e reducoes de HP observadas, intervalo e limite de 15s sem progresso por alvo; sem HP replicado o dano nao pode ser confirmado. Modo CLIQUE selecionado manualmente conserva seu fallback anterior para TOOL se o clique falhar. Nenhuma mudanca em WalkSpeed, navegacao ou hooks de continuidade. Revisao estatica; nao executado no Delta. V74 preservada, V40 estavel inalterada.

## V76 TESTE — Ativacao prolongada e diagnostico de animacao

Usuario relata evento de ativacao sem golpe real. TOOL fixo mantem Activate por ate 600ms, observa por mais ate 150ms apos Deactivate e usa intervalo de 300ms entre tentativas; preserva cancelamento por alvo removido, personagem, ferramenta ou encerramento. HUD distingue envios/eventos, tentativas com nova animacao de prioridade Action ou superior e reducoes de HP observadas. Animacao pode nao corresponder ao machado e nao confirma dano; HP pode nao ser replicado. Mudanca de tempo e experimental, nao garante compatibilidade. Sem fallback TOOL para clique, sem invocar remotes privados ou alterar scripts da experiencia. Modo CLIQUE e demais funcoes preservados. Revisao estatica, sem teste Delta; V75 preservada, V40 estavel.

## V77 TESTE — Quatro metodos de corte manuais

O botao CORTE alterna VIRTUAL INPUT (metodo anterior), MOUSE1CLICK, MOUSE1 PRESS / RELEASE e TOOL:ACTIVATE FIXO. Nenhum modo usa fallback automatico. As duas novas opcoes dependem de funcoes disponiveis no executor; ausencia ou erro e informado no HUD. Pressionamento separado usa o mesmo intervalo de clique anterior, com liberacao ao cancelar, trocar modo ou encerrar. Preferencia salva e transferida pelos hooks do loader. Mantem navegacao, WalkSpeed e demais funcoes. Envio nao confirma dano; sem teste no Delta. V76 preservada, V40 estavel.

## V78 TESTE — Virtual Input padrao e rota mais rapida

Usuario confirmou que apenas Virtual Input executou o golpe e relatou pausas durante percurso, especialmente em descidas. Migracao para V78 seleciona Virtual Input uma vez, inclusive ao receber estado de V77; escolhas posteriores ficam salvas e os outros modos continuam manuais, sem fallback. Em rota descendente, busca piso real ate 14 studs abaixo dos pes e ajusta plataforma somente quando encontra apoio adequado; se necessario tenta avancar na direcao do waypoint seguinte com verificacao de parede e piso. Evita voltar a waypoints ja ultrapassados com tolerancia lateral e vertical, reduz espera sem progresso de 6s para 1,8s em solo ou 3s em salto/ar, reduz pausa entre recalculos para 50ms e evita saltos durante descida. Nao altera WalkSpeed, limite de TP final ou travessia entre ilhas. Descidas maiores e geometria complexa ainda podem exigir outro caminho; ajuste da plataforma pode aumentar altura de queda em descidas. Revisao estatica, sem teste no Delta. V77 preservada; V40 estavel.

## V79 TESTE — Entrega de itens a jogador

Nova categoria no HUD: nome de usuario exato (nao DisplayName), SLOT 1–9 e ENTREGA: TESTE (10 Q). Inicia somente por comando manual e pausa ARVORES; nao retoma entrega em auto reload, respawn ou nova sessao. Caminha por PathfindingService, recalcula quando jogador se move ou rota bloqueia, com limite de 60s; sem TP nem plataforma artificial para entrega. A menos de 5 studs, com diferenca vertical ate 3 e linha livre, seleciona slot por tecla Virtual Input e verifica ferramenta equipada. Se nao confirmar mudanca, pede desequipar manualmente; nao reorganiza inventario. Envia no maximo 10 tentativas Q, com intervalo de 350ms apos cada pressionamento/soltura; para se ferramenta mudar/acabar, jogador se afastar, alvo sair, cancelar, P, X ou respawn. Contador mede teclas, nao itens: cada Q pode soltar quantidade diferente ou nada, conforme jogo; nao confirma recolhimento pelo destinatario. Uso apenas autorizado e com destinatario de acordo. ARVORES e preferencias V78 preservadas. Revisao estatica, sem teste no Delta. V78 preservada; V40 estavel.

## V80 TESTE — Categorias separadas e selecao por nome

HUD com abas ARVORES e ENTREGA; somente os controles da categoria selecionada ficam visiveis. Trocar de aba cancela imediatamente a automacao anterior, incluindo movimento, mira e teclas; nao inicia a nova automaticamente. ENTREGA lista outros jogadores online (DisplayName e @usuario) e Tools disponiveis no Backpack/personagem, com selecao manual por linha e atualizacao a cada 0,5s enquanto aba aberta e entrega inativa. Seleciona instancia exata da ferramenta, exibindo DisplayName quando presente; usa Humanoid:EquipTool e confirma a ferramenta equipada antes de enviar Q, sem presumir ordem de slots. Se jogo nao aceitar equipagem, aborta. Mantem maximo de 10 tentativas Q, cancela quando item muda/acaba ou jogador se afasta, e nao confirma quantidade dropada. Preserva ARVORES, preferencias V78 e continuidade de aba; entrega nunca reinicia automaticamente. Revisao estatica, sem teste no Delta. V79 preservada; V40 estavel.

## V81 TESTE — Navegacao compartilhada na entrega

Usuario relatou 'sem rota ate o jogador'. ENTREGA deixa de calcular destino diretamente no centro do personagem e usa as mesmas funcoes de aproximacao por varios lados, waypoints, saltos, descidas e recalculo de ARVORES. Busca piso real perto do jogador, com raios limitados a 18 studs; tenta travessia pela plataforma existente se nao houver rota normal. Plataforma ativa somente durante percurso de entrega e removida ao chegar, cancelar ou trocar categoria. Recalcula se alvo se mover mais de 4 studs, preserva limite de 60s e tres falhas sem progresso; exige distancia de ate 5 studs e linha livre antes de equipar e pressionar Q. Nao usa TP de aproximacao final na entrega. Mantem listas, selecao por nome, limite de 10 Q e comportamento anterior de ARVORES. Rotas e travessias dependem do terreno, streaming e fisica da experiencia; nao garante acesso a todos os jogadores. Revisao estatica, sem teste no Delta. V80 preservada; V40 estavel.

## V82 TESTE — Corrida e equipagem da hotbar na entrega

Usuario relatou ausencia de corrida e ferramenta retornando imediatamente ao item anterior sem dropar. Mostra CORRER e TECLA tambem na aba ENTREGA (mesmas preferencias), solicita corrida apos comecar o movimento, inclusive travessia da entrega, mantendo limite de velocidade da travessia por seguranca. Elimina EquipTool na entrega; testa teclas normais 1–9 via Virtual Input, confirma a instancia exata selecionada equipada continuamente por pelo menos 450ms antes de Q. Nao envia Q para ferramenta diferente; se ela sair do personagem mas continuar no inventario, permite nova selecao pela tecla confirmada, senao encerra. Q pressionado 120ms e intervalo anterior de 350ms; maximo 10 tentativas. A busca pode selecionar temporariamente outros slots sem enviar Q. Inventarios personalizados fora da hotbar podem nao funcionar; se nao confirmar item, encerra com aviso. Nao garante que o servidor aceite o drop ou que uma tecla corresponda a um item. ARVORES preservado. Revisao estatica, sem teste no Delta. V81 preservada; V40 estavel.

## V83 TESTE — Velocidade de drop e modo continuo

ENTREGA tem botoes -/+ para ajustar intervalo apos soltar Q (700, 350, 200, 100 ou 50ms; padrao 350ms), inclusive durante entrega. Pressionamento permanece em 120ms; frequencia real depende do cliente e jogo. Preferencia salva e transferida entre versoes. TESTE envia no maximo 10 Q; DROPAR TUDO envia Q continuamente para a ferramenta/stack selecionada, com o mesmo botao mudando para PARAR DROP; qualquer botao de inicio durante entrega cancela. Para se item sair do inventario, quantidade Amount observada chegar a zero, jogador sair do alcance, trocar aba, cancelar ou respawn. No modo continuo, se Amount estiver disponivel e nao reduzir apos ao menos 20 tentativas e 5s sem progresso, interrompe para evitar repeticao sem efeito. Sem Amount observavel, depende da permanencia da ferramenta e parada manual. Nao troca para outro item; nao garante quantidade efetivamente dropada. Mantem corrida, navegacao e ARVORES. Revisao estatica, sem teste no Delta. V82 preservada; V40 estavel.

## V84 TESTE — Selecao persistente da entrega

Salva automaticamente jogador selecionado por UserId e item pelo nome interno e nome exibido, no mesmo PlaceId. Restaura a selecao quando disponivel ao reabrir HUD, apos respawn ou atualizar versao. Se jogador estiver offline ou item ausente, mostra a escolha salva e aguarda que volte; nao troca para outro automaticamente. Se houver varias ferramentas indistinguiveis, exige selecao manual em vez de adivinhar. Mantem selecao da instancia exata durante a sessao quando possivel. Preferencias em disco dependem de readfile/writefile; estado tambem transferido pelo loader. Nao inicia entrega automaticamente, nem altera Q, velocidade, corrida ou ARVORES. Revisao estatica, sem teste no Delta. V83 preservada; V40 estavel.

## V85 TESTE — Correção do limite de registradores Luau

Usuario relatou erro de compilacao da V83: Out of local registers, exceeded limit 200, em deliveryWorker. A V85 deriva da V84 e encapsula a inicializacao da categoria ENTREGA em uma funcao propria, separando seus registradores locais dos registradores do chunk principal. Preserva selecao persistente, modos de entrega, velocidade, corrida, ARVORES e hooks do loader. Revisao estatica das alteracoes; compilador Luau e ambiente Delta nao disponiveis para teste. V84 preservada; V40 estavel.

## V86 TESTE — Colheita prioritaria e replantio de trigo

Durante ARVORES, verifica culturas de trigo proximas a cada 350ms enquanto caminha ou corta. Reconhece Wheat por nome de instancia e ProximityPrompt Harvest com F ou interface visivel Wheat / [F] Harvest; para interface personalizada, exige cultura proxima e alinhada sem ambiguidade evidente. Interrompe rota/corte, libera mira/input, registra solo original e tenta colher com F. Aguarda evidencia de colheita e sementes de trigo no inventario, seleciona Wheat Seeds via hotbar 1–9, mira o solo original e envia um clique Virtual Input somente se raio central confirmar o local. Consumo de semente observado e indicio, nao prova de plantio. Evita repeticao no mesmo ponto por 20s. Tenta reequipar ferramenta anterior pela hotbar antes de retomar ARVORES; se nao confirmar ferramenta, desativa para evitar cortar com semente. P/X/troca de categoria cancelam. Reconhecimento limitado a trigo e sinais publicamente replicados; interfaces personalizadas, nomes genericos ou plantio com outro mecanismo podem impedir acao. Replantio experimental inferido das imagens, sem confirmacao de mecanismo ou teste Delta. ENTREGA preservada, modulo separado para limitar registradores; V85 preservada, V40 estavel.

## V87 TESTE — Caminhada ate o trigo

Usuario confirmou que colher e replantar funciona quando chega manualmente ao trigo, mas faltava aproximacao automatica. A busca de trigo passa a raio de 50 studs, a cada 800ms, sem exigir interface Harvest visivel ou linha de visao a distancia. Prioriza sinais de maturidade; culturas sem estado conhecido podem ser visitadas apenas para verificar disponibilidade. Ao detectar candidato, interrompe corte/rota e usa as funcoes compartilhadas approach/walkPath, com saltos, descidas, corrida configurada e ate tres tentativas de rota, prazo de 20s. Ao chegar, confirma prompt F Harvest ou interface de trigo antes de enviar F. Mantem replantio e retorno ao machado da V86. Se nao encontrar rota ou interacao, ignora a cultura temporariamente por 20s e retoma ARVORES. Nao inclui travessia artificial entre ilhas para trigo. Raio e limites escolhidos experimentalmente; nomes genericos, streaming e interfaces personalizadas ainda podem impedir reconhecimento. Revisao estatica, sem teste Delta ou compilador Luau. ENTREGA preservada; V86 preservada, V40 estavel.

## V88 TESTE — Registro de culturas e espera por crescimento

Remove limite de 50 studs da descoberta de trigo: registra modelos/partes Wheat carregados no Workspace, acompanhando DescendantAdded/Removing, e prioriza sinais positivos de maturidade e proximidade. Distancia continua usada para escolher percurso e alcance de F, nao como raio fixo de descoberta. Apos colheita confirmada, registra estado por local X/Z e geometria madura observada; nao volta ao mesmo ponto apenas por expirar 20s. Libera nova tentativa apos transicao observada de indisponivel para pronto ou alteracao de geometria seguida de retorno a forma madura previamente observada. Uma visita sem F nao se repete enquanto sinais e geometria permanecem iguais. Falha de rota recebe espera de 60s. Mantem caminhada, replantio, retorno a ARVORES e ENTREGA. Reconhecimento depende do que o jogo replica; se nao houver sinal ou mudanca de geometria reconhecivel, pode manter trigo bloqueado mesmo apos crescer. Estado de crescimento em memoria da sessao, nao persistido em disco. Revisao estatica, sem teste no Delta ou compilador Luau. V87 preservada; V40 estavel.

## V89 TESTE — Recuperacao da deteccao de trigo

Usuario relata que V88 so corta arvores. Troca registro fraco de instancias por registro forte com remocao de objetos descarregados, reindexa Workspace a cada 15s e recupera busca espacial de V87 como complemento (50 studs, sem limitar registro global). Isola erros de leitura por cultura, registra avisos e evita considerar prompt desativado como crescimento quando ha outro sinal positivo. Mantem bloqueio de culturas replantadas ate evidencia de crescimento e verificacao F antes da colheita. HUD durante corte informa trigo visto, pronto, em espera e candidato. Causa exata do relato ainda nao confirmada em runtime; revisao estatica, sem teste Delta. V88 preservada, V40 estavel.

## V90 TESTE — Colheita e replantio mais rapidos

Cache em memoria das teclas da hotbar por nome de ferramenta, reaproveitando slot confirmado em ciclos seguintes e verificando sempre a instancia exata antes de usar; se mudar, procura novamente. Confirmacao de equipagem reduzida de 250ms para 120ms, sem pausa fixa apos selecionar slot: observa equipamento a cada Heartbeat ate o prazo. Verificacao de interacao, sementes recebidas e consumo no plantio passa de 100ms para 35ms entre leituras. Remove pausa de 250ms apos restaurar machado e permite nova busca imediata. Preserva duracao exigida pelo prompt F, clique de plantio, prazos maximos de confirmacao, protecao de crescimento e demais categorias. Velocidade real depende da resposta do jogo e do slot. Revisao estatica, sem teste Delta ou compilador Luau. V89 preservada; V40 estavel.

## V91 TESTE — Confirmacao de replantio e novas tentativas

Usuario observou uma cultura colhida sem replantio antes da V90. Corrige estado registrado como replantado antes do clique: agora registra pendencia e procura nova cultura no solo original. Ate tres tentativas de equipagem/mira/plantio, com verificacao da mesma superficie; repete clique somente se nenhuma cultura nova aparecer e estoque numerico da semente permanecer inalterado. Se semente for consumida, aguarda evidencia de nova cultura sem repetir clique; se estoque incerto, tambem nao repete. Se nao confirmar plantio, tenta restaurar machado e pausa ARVORES com aviso para verificar o local, em vez de abandonar silenciosamente; pendencia permanece bloqueada durante a sessao. Confirmacao depende de instancia Wheat replicada, posicao e estoque disponivel; jogo que reutiliza instancia ou replica tarde pode exigir verificacao manual. Preserva cache e velocidade da V90, crescimento e ENTREGA. Revisao estatica, sem teste Delta. V90 preservada; V40 estavel.

## V92 TESTE — Colheita por grupos maduros

Agrupa culturas carregadas por conectividade horizontal (vizinhos a ate 8 studs e 4 de diferenca vertical); distancia serve para agrupar, nao limitar descoberta global. Grupos de duas ou mais culturas so iniciam percurso se todos os membros estiverem elegiveis e com sinal de maturidade ou geometria igual a uma ja confirmada por colheita. Enquanto qualquer membro aguarda, continua ARVORES ou outro grupo pronto. Congela lote na partida, percorre membros mais proximos, colhe e replanta cada um antes de passar ao seguinte, sem deixar o primeiro replantio bloquear o restante do lote. Mantem verificacao F, replantio confirmado e pausa em falha da V91. Trigo isolado mantem verificacao anterior para aprender geometria madura. HUD mostra culturas e grupos prontos. Forma madura aprendida apenas na sessao; grupos sem sinais replicados ou geometria conhecida podem ficar aguardando. Limiares de agrupamento experimentais, sem teste Delta. ENTREGA preservada; V91 preservada; V40 estavel.

## V93 TESTE — Recuperacao de corte em terreno com degraus

Usuario relata bloqueio ao cortar arvore em terreno desnivelado. Se aproximacao final existente falhar, verifica linha de corte no ponto atual e procura apoios alternativos em dez direcoes e tres afastamentos do tronco, verificando piso, espaco e raio para a superficie lateral do tronco. Tenta ate seis candidatos ordenados por distancia via Pathfinding e walkPath, com saltos/descidas e corrida configurada, sem TP adicional. Se mira falhar por 0,8s ou golpes nao reduzirem HP replicado por 2,5s apos cinco envios, tenta outro apoio uma vez antes de abandonar alvo. Nao ignora colisao nem aumenta limite de TP existente. Preserva colheita por grupos, replantio e ENTREGA. Causa precisa do bloqueio da imagem nao confirmada; geometria e tempos experimentais, revisao estatica sem teste Delta ou compilador Luau. V92 preservada; V40 estavel.

## V94 TESTE — Verificacao de maturidade dos grupos

Corrige bloqueio de grupos que nao possuem sinal de maturidade replicado a distancia nem geometria madura previamente aprendida. Permite visita de verificacao ao grupo se nenhum membro estiver explicitamente indisponivel ou bloqueado. Confirma individualmente F Harvest em todos os membros antes de enviar qualquer F; se algum nao estiver pronto, volta a ARVORES e aguarda mudanca de geometria/sinal ou nova verificacao apos 90s (60s em falha de rota). O prazo nao autoriza colher, somente verificar. Aprende geometria madura confirmada durante verificacao e atualiza geometria antes de colher. Mantem lote completo, protecao de replantio, desníveis da V93 e ENTREGA. HUD mostra grupos para verificar. Interface personalizada pode exigir aproximacao mesmo se grupo nao estiver maduro; sem acesso ao estado real do jogo nao e possivel garantir deteccao remota. Revisao estatica, sem teste Delta. V93 preservada; V40 estavel.

## V95 TESTE — Prioridade de colheita independente do corte

Usuario relata sete trigos maduros sem deslocamento. Monitor Heartbeat independente da mira/rota busca grupos enquanto ARVORES ativo, a cada 800ms, e conserva candidato ate worker assumir. Interrompe intervalo de golpes e selecao de rota quando grupo detectado; suspende monitor durante lote. Prompt Harvest desativado a distancia deixa de ser interpretado isoladamente como imaturidade: permite verificar grupo sem colher antes de confirmar todos. Mantem bloqueio por atributos explicitos e replantio pendente. Nova verificacao sem mudanca de estado apos 45s (30s em falha de rota). HUD distingue crescimento, espera e replantio pendente. Causa exata ainda depende de observacao em jogo; revisao estatica, sem teste Delta. V94 preservada; V40 estavel.

## V96 TESTE — Verificacao de foco e lote incompleto

Usuario relata colheita parcial sem replantio e retorno prematuro a ARVORES apos chegar ao grupo. Verifica interacao em primeira pessoa, centraliza cursor virtual e confirma alvo por raio para interface personalizada; atualiza prompt e concede ate 2,5s, com segunda verificacao e tentativa de aproximacao se necessario. Verificacao inicial continua sem F ate confirmar todos os membros. Registra replantio pendente antes de F, aguarda ate 4s por evidencia de colheita (ganho de sementes, remocao ou atributo Harvested), sem considerar apenas desaparecimento do prompt como confirmacao. Amplia espera de nova cultura quando consumo/estoque incerto sem duplicar plantio. Se colheita iniciada permanecer incerta ou lote iniciado terminar incompleto, pausa ARVORES com aviso em vez de retomar silenciosamente. Grupo ainda nao confirmado retorna ao corte com diagnostico F nao visivel/sem rota, mantendo nova verificacao posterior. Preserva navegacao e ENTREGA. Causa real no jogo nao confirmada; revisao estatica, sem teste Delta. V95 preservada; V40 estavel.

## V97 TESTE — Colheita em portugues e recuperacao de falhas do lote

Video do usuario mostra HUD da V96 com 7/9 replantados e 2 falhas; interface exibe Trigo / [F] Colheita e Sementes de Trigo. Adiciona reconhecimento de nomes e interacao em portugues, alem do ingles. Testa pontos de mira de ate seis partes visiveis da cultura em vez de apenas o centro. Reduz celula de identificacao X/Z de 3 para 1,5 studs para reduzir colisao entre plantas adjacentes. Centraliza cursor tambem antes do clique de plantio. Repete uma vez a visita a cultura que falhou sem F incerto, preservando bloqueio e pausa em caso de replantio pendente. HUD mantem motivo da falha final. Preserva regra de maturidade do grupo, verificacao de plantio, ARVORES e ENTREGA. A causa interna das duas falhas nao pode ser confirmada pelo video; revisao estatica, sem teste Delta. V96 preservada; V40 estavel.

## V98 TESTE — Niveis de crescimento e maturidade

Usuario observou visita desnecessaria quando cultivo passou do level 1 para o 2. Le GrowthLevel/GrowthStage/Stage/Level e maximo/final correspondente de atributos ou valores diretamente na cultura, alem de nomes WheatLevel/Stage e TrigoLevel/Stage. Nao presume quantos niveis existem. Quando nao conhece nivel final, considera 0–2 imaturos conforme relato, salvo evidencia positiva de colheita; aprende nivel maduro somente apos F e colheita confirmada, salva por PlaceId e transfere estado. Para culturas replantadas, nao permite visita apenas por mudanca de tamanho ou estagio: exige evidencia de maturidade e transicao observada. Para culturas iniciais sem sinal conhecido, permite verificacao de calibracao somente apos 35s de estabilidade, respeitando cooldown anterior. Mantem grupos inteiros, replantio confirmado e prioridade de colheita. HUD mostra niveis e maximo conhecido, ou nao replicados. Se jogo nao disponibilizar nivel nem maturidade/geometria reconhecivel, pode nao detectar cultura madura apos replantar; nomes dos campos e tempo de calibracao experimentais. Revisao estatica, sem teste Delta. V97 preservada; V40 estavel.

## V99 TESTE — Primeira pessoa na colheita e replantio

Compartilha o controlador de camera de ARVORES com colheita/replantio: caminhada em terceira pessoa, LockFirstPerson e restauracao dos limites de zoom originais ao chegar. Mantem mira durante confirmacao de F, aponta para o solo antes de equipar sementes e reaplica primeira pessoa ao preparar o clique. Verifica modo de camera e raio central apos movimentar cursor, antes do clique Virtual Input; mostra cor de alinhamento no reticulo. Mantem mira ate verificar replantio; libera ao terminar, caminhar para proximo alvo ou cancelar. Preserva confirmacao de plantio, maturidade por grupo, corrida e ENTREGA. Revisao estatica, sem teste no Delta; camera personalizada pode ignorar o modo solicitado. V98 preservada; V40 estavel.

## V100 TESTE — Deteccao inicial imediata de trigo

Ao ativar ARVORES, invalida cache de busca e verifica culturas carregadas antes de selecionar arvore. Na primeira busca da sessao, permite uma verificacao imediata de grupo de maturidade desconhecida, sem esperar 35s, desde que nao haja indicio de imaturidade; exige F Harvest/Colheita em todos antes de colher. Janela inicial de 8s para culturas carregadas, sem reaplicar a excecao a mudancas de fase ou culturas replantadas. Prioriza grupos com maturidade reconhecida. Salva ate 32 assinaturas de geometria de trigo colhido com confirmacao, por PlaceId, alem dos niveis aprendidos, para reconhecer plantas maduras ao reexecutar. Mantem protecao de crescimento, primeira pessoa e confirmacao do replantio da V99. Sem sinais replicados, a primeira visita e verificacao, nao garantia de maturidade. Revisao estatica, sem teste Delta ou compilador Luau. V99 preservada; V40 estavel.

## V101 TESTE — Recuperacao de replantio bloqueado

Usuario relata nova colheita sem plantar. Atualiza superficie do solo nas coordenadas originais apos colher, inclusive se instancia do piso mudou; aguarda brevemente remocao de obstaculo. Nas tentativas seguintes procura outro apoio ao redor do mesmo local e caminha ate ele com Pathfinding, sem TP adicional. Reativa primeira pessoa, confirma ferramenta e raio central, incluindo partes nao colidiveis, antes do clique. Permite nova tentativa se ferramenta for desequipada antes do clique. Mantem limite de tres tentativas e nao repete quando ha consumo ou estoque incerto; exige evidencia de nova cultura e pausa ARVORES com motivo especifico se falhar. Preserva deteccao inicial da V100, crescimento, grupos e ENTREGA. Limiares geometricos experimentais; causa exata da falha ainda nao confirmada em jogo. Revisao estatica, sem teste Delta. V100 preservada; V40 estavel.

## V102 TESTE — Impede retorno prematuro ao machado

Usuario observou equipagem rapida da semente seguida do machado sem plantar. Exige clique de plantio enviado antes de aceitar evidencia de sucesso; captura culturas existentes imediatamente antes do clique, exclui partes de ferramentas do registro e exige nova muda no ponto original, distinta da cultura antiga, observada continuamente por 450ms. Equipagem de sementes deve permanecer estavel por 450ms (machado 120ms); clique mantido ate 180ms enquanto semente equipada. Detecta desequipagem durante confirmacao, nao repete se estoque incerto. Verifica pendencia antes de restaurar machado: se falhar, pausa sem selecionar machado. Preserva tentativas limitadas, camera, grupos, deteccao inicial e ENTREGA. A confirmacao depende de instancias e sinais replicados pelo jogo; pode pausar mesmo se plantio ocorreu sem evidencia reconhecivel. Revisao estatica, sem teste Delta. V101 preservada; V40 estavel.

## V103 TESTE — Mira no solo por regiao e verificacao inicial

Video da V102 indica falha de mira bloqueada ou fora do solo original. Substitui exigencia de identidade exata da peca por validacao geometrica da regiao original (0,85 stud horizontal, 0,9 vertical e normal superior). Verifica raios fisico e consultavel, aceita camadas distintas do mesmo solo quando ambas atingem a regiao, e testa cinco pontos proximos antes de reposicionar. Mantem primeira pessoa, sementes equipadas, confirmacao de clique e nova muda antes de restaurar machado. Diagnostico distingue raio fisico fora do solo e camada visual bloqueando. Ajusta verificacao inicial: a janela de 8s continua limitando descoberta inicial, mas o candidato ja descoberto nao expira antes de ser visitado; mudanca de fase remove excecao. Preserva grupos, crescimento, replantio pendente e ENTREGA. Limites geometricos experimentais; revisao estatica sem teste Delta. V102 preservada; V40 estavel.

## V104 TESTE — Camada visual e retomada de replantio pendente

Video da V103 em ingles: aos 21–24s, HUD indica camada visual bloqueia o solo; aos 51–60s, mostra 11/11 trigos prontos, niveis 3/3 e uma pendencia bloqueando grupo. Prioriza pontos livres de mira; se todos falharem por camada sem colisao, permite tentativa normal de clique com semente equipada e raio fisico validado no solo original. Continua exigindo confirmacao de nova muda, sem considerar clique sucesso automatico. Aproxima apoio na segunda tentativa para melhorar angulo. Ao reativar ARVORES na mesma sessao, verifica pendencia antes de cortar: reconhece muda manual ou retoma plantio no ponto original sem colher novamente se clique anterior nao for incerto; caso incerto, pausa com diagnostico. Pendencias nao persistem apos recarregar script. A camada visual pode ser parte de outra planta ou previa de plantio; o video nao identifica a instancia. Nomes e limites geometricos experimentais, revisao estatica, sem teste Delta. V103 preservada; V40 estavel.

## V105 TESTE — Velocidade de colheita e replantio

Video da V104 mostra a plantacao sendo processada aproximadamente entre 3 e 33 segundos. Otimiza repeticoes apos primeiro plantio confirmado: equipagem da semente de 450 para 300ms, reconhece camadas nao colidiveis ja associadas a plantio bem-sucedido na sessao sem repetir toda a busca de pontos; continua validando raio fisico e solo original. Estabilidade da nova muda de 450 para 250ms somente se consumo de semente confirmado. Mantem clique de 180ms, primeira pessoa, confirmacao de nova muda, pausa em pendencias e troca para machado somente apos sucesso. Falhas desativam caminho rapido. Ganho de velocidade ainda nao medido em jogo; revisao estatica sem teste Delta. V104 preservada; V40 estavel.

## V106 TESTE — Transicao rapida entre plantas

Mantem primeira pessoa entre plantas ja alcancaveis, sem alternar camera desnecessariamente; terceira pessoa somente quando precisa caminhar ou termina o lote. Evita reaplicar limites de zoom identicos. Tecla de hotbar de 100 para 60ms somente em slot conhecido apos plantio confirmado, com verificacao da instancia equipada. Nao repete espera do machado ja equipado. Reutiliza contagem de estabilidade da mesma muda ao passar de verificacao de estoque para confirmacao visual. Preserva tempos de equipagem da semente, clique de 180ms, estabilidade de 250ms com consumo confirmado ou 450ms sem consumo confirmado, pausa em pendencias, replantio antes de restaurar machado. Ganho real nao medido; revisao estatica sem teste Delta. V105 preservada; V40 estavel.

## V107 TESTE — Categoria BLOCOS

Nova aba exclusiva BLOCOS: lista tipos reconhecidos no Workspace carregado e respectivas quantidades, multisselecao de tipos e selecao de ferramenta exata do inventario. Reconhecimento experimental por atributos BlockType/BlockName/OreType/ResourceType, tags, pastas de blocos/minerios, nomes conhecidos (terra, pedra, areia, etc.) e geometria; nao lista o Terrain generico como blocos. Exclui personagens, ferramentas e plataforma local. Usa navegacao existente, equipagem via hotbar, primeira pessoa e clique Virtual Input somente quando o raio atinge alvo selecionado em alcance. Conta quebra por remocao ou HP zero, abandona alvo sem progresso e tenta outros. Nao usa remotes privados nem TP adicional. CORRER compartilhado; P/X e troca de aba cancelam. Selecao de blocos e ferramenta nesta sessao apenas, nao inicia BLOCOS automaticamente apos reload/respawn. Preserva ARVORES, colheita e ENTREGA. Nomes/metadados reais do jogo e compatibilidade de ferramentas ainda nao verificados; mapa apenas replicado, deteccao heuristica nao garante que todos os objetos sejam quebraveis. Revisao estatica sem teste Delta. V106 preservada; V40 estavel.

## V108 TESTE — Colheita V105 + BLOCOS V107

Usuario relatou regressao na colheita/replantio da V106. Restaura integralmente o modulo de colheita V105, inclusive temporizacao e transicoes de camera, e restaura funcoes compartilhadas stopWalk, stopAim e travelCamera da V105. Mantem apenas os dois exports necessarios para BLOCOS e identificadores da versao nova. Preserva aba BLOCOS, multisselecao e ferramenta da V107, bem como ENTREGA. Comparacao estatica do modulo com V105 confirmada, sem teste Delta. V105, V106 e V107 preservadas; V40 estavel.

## V109 TESTE — Reduz FPS drop na aba BLOCOS

Substitui varreduras completas sincronas do Workspace a cada 500ms e por alvo por um unico indexador cooperativo, apenas na aba BLOCOS, em fatias de ate 96 passos ou 1,5ms antes de ceder ao Heartbeat. Atualiza indice a cada 15s apos conclusao ou ao solicitar; cancela ao sair da aba. HUD consulta cache e redesenha apenas se necessario. Busca alvo mais proximo em passagem linear fatiada, sem ordenar todos os blocos; revalida alvo antes de agir. Contagens podem ficar temporariamente desatualizadas, e primeira indexacao pode demorar em mapas grandes. Orcamento por fatia aproximado, nao garante FPS fixo. Modulo de colheita da V105 preservado conforme V108; ENTREGA e ARVORES mantidas. Revisao estatica sem teste Delta. V108 preservada; V40 estavel.

## V110 TESTE — Reconhecimento ampliado de pedra

Corrige filtro que reconhecia StoneBlock como nome, mas rejeitava na validacao final. Aceita nomes normalizados com prefixos/sufixos Block, Tile, Voxel e numeros; Stone, Rock, StoneChunk, RockNode e variantes. Consulta metadados adicionais e material Rock, Slate, Granite, Basalt, Cobblestone e Pebble em partes de dimensoes compativeis com blocos. Mantem exclusoes de personagens, ferramentas e objetos marcados nao quebraveis; material e nome sao heuristicas, nao garantia de quebra. Preserva indexacao fatiada, cache e atualizacao de 15s da V109, colheita V105 e demais abas. Nomes reais do mapa ainda nao inspecionados no Delta. V109 preservada; V40 estavel.

## V111 TESTE — Acesso inferior a pedra pela borda da ilha

Video de 28/11: aproximadamente 18–30s mostra caminhada ate borda, descida e deslocamento sobre plataforma roxa sob a ilha; 31–38s mostra mira para cima e golpes na pedra. Mantem rota normal como primeira opcao; em falha, procura face inferior exposta e coluna livre fora da borda, caminha ate piso da borda, sai sobre apoio existente, baixa a plataforma a ate 8 studs/s e caminha sob a ilha para mirar para cima em primeira pessoa. Verifica coluna, espaco corporal e caminho horizontal, limita descida acima de FallenPartsDestroyHeight e revalida o raio antes do clique. Sem TP adicional. Busca experimental ate 70 studs e prazo de 45s; pedra enterrada ou sem corredor livre pode ser ignorada. Nao inclui retorno automatico para cima da ilha, e fisica/colisao da plataforma dependem do jogo. Preserva indexacao leve e colheita V105. Revisao estatica sem teste Delta. V110 preservada; V40 estavel.

## V112 TESTE — Alvo fixo em BLOCOS

Corrige abandono imediato de alvo quando raio falha ou rota nao chega. Mantem a instancia escolhida durante o ciclo, inclusive durante atualizacao do indice. Testa pontos na face proxima, centro e outras faces do bloco, reutiliza mira, confirma raio central antes de cada clique. Tolera falhas momentaneas de mira e tenta recuperar rota do mesmo alvo ate 3 recuperacoes; 15s sem progresso acionam recuperacao, dano confirmado reinicia contagem. So contabiliza quebra por remocao ou HP zero; alvo sem sucesso entra em espera de 60s. Preserva rota inferior V111, cache fatiado e colheita V105. Limites experimentais, sem teste Delta. V111 preservada; V40 estavel.

## V113 TESTE — Borda direta, ordenacao e selecao persistente

Pesquisa virtual da borda do void em aneis crescentes a partir do jogador, ate 180 studs, com fatias de 1,5ms; nao caminha ate encontrar coluna livre e acesso inferior validado. Prioriza a rota inferior se o bloco estiver abaixo do piso dos pes; reutiliza ultima borda bem-sucedida apos revalidacao e evita acessos falhos por 60s. Mantem limite de rota de 45s e geometria/colisao da V111/V112; nao garante acesso em ilhas maiores ou sem corredor livre. HUD de BLOCOS ordena tipos por quantidade decrescente, empate alfabetico. Salva tipos selecionados e nome/rotulo da ferramenta por PlaceId nas preferencias e transferencia do loader, exige selecao manual em caso de duplicatas ambiguas; nao ativa quebra automaticamente. Mantem alvo fixo, indexacao leve e colheita V105. Revisao estatica sem teste Delta. V112 preservada; V40 estavel.

## V114 TESTE — Transicao imediata apos quebra de bloco

Ao confirmar quebra, interrompe espera do golpe no proximo Heartbeat, libera input e mira sem alternar para terceira pessoa. Consulta espacial local de 12 studs, ate 128 partes, com cache de blocos por parte/modelo, priorizando alvo visivel e em alcance; se nenhum bloco selecionado local, usa busca global fatiada. Confirma ferramenta uma vez e verifica instancia em cada golpe; preserva intervalo minimo entre golpes, sem impedir inicio da mira/rota seguinte. Mantem alvo fixo, acesso ao void, preferencias de blocos e colheita V105. Transicao depende de replicacao da quebra, FPS, alcance e disponibilidade de outro bloco; nao garante tempo zero. Revisao estatica sem teste Delta. V113 preservada; V40 estavel.

## V115 TESTE — Colheita manual em terceira pessoa e protecao do HUD

Novo caminho rapido inspirado na colheita manual: equipa Wheat Seeds e mantem durante o lote, camera inclinada em terceira pessoa, projeta trigo/solo para coordenadas de viewport e move cursor; confirma F Harvest e alvo por raio, colhe F, planta por clique no solo original. Verifica limites do painel Kuro com margem e variantes de inset, e controles interativos do PlayerGui quando consultaveis; repete validacao imediatamente antes de clicar, inclusive no fallback. Se mira ou interacao falhar antes de F, restaura machado e usa caminho de primeira pessoa V105; se plantio rapido nao alinhar ou nao confirmar com estoque inalterado, usa fallback de plantio sem repetir F. Mantem evidencia de nova muda e consumo, nao repete clique incerto, pausa em pendencia e restaura machado ao finalizar lote. BLOCOS V114 e ENTREGA preservados. Metodo experimental: coordenadas VIM, camera e interfaces do jogo dependem do cliente; nao garante exclusao de overlays inacessiveis, nem ganho real de velocidade. Revisao estatica sem teste Delta. V114 preservada; V40 estavel.

## V116 TESTE — Atualização manual de BLOCOS

O botão ATUALIZAR dispara uma única varredura em fatias; remove atualização automática a cada 15 segundos e ao entrar na aba. Cliques repetidos durante a indexação são ignorados. A lista e as quantidades permanecem no cache até novo clique; alvos são revalidados antes de quebrar. O HUD ainda sincroniza controles e ferramentas sem varrer o mapa. Na primeira abertura, é necessário tocar em ATUALIZAR. Mantém seleção persistente, ordenação por quantidade, navegação e colheita V115. Revisão estática, sem teste Delta. V115 preservada; V40 estável.

## V117 TESTE — Inicio mais rapido rumo ao void

Prioriza acesso inferior para pedra abaixo dos pes, sem aguardar rotas normais desnecessarias. Sonda oito direcoes com raycasts baratos em distancias crescentes e refina a transicao piso/vazio; valida coluna e corredor inferior antes de caminhar. Busca detalhada permanece como fallback. Usa caminhada direta se piso e corredor ate a borda estiverem livres, recorrendo ao Pathfinding em obstaculos. Se ja estiver em coluna livre no void, desce no local. Preserva atualizacao manual V116, selecoes salvas, alvo fixo, colheita V115 e entrega. Selecionar Pedra nao inicia automacao sozinho; exige QUEBRAR. Tempo depende de geometria, replicacao e disponibilidade de rota, sem garantia de inicio instantaneo. Revisao estatica sem teste Delta. V116 preservada; V40 estavel.

## V118 TESTE — Colheita rapida F + clique

Substitui a tecnica de terceira pessoa pela primeira pessoa olhando para baixo, com aproximacao curta por cima do canteiro quando piso e caminho livres. Mantem sementes equipadas durante o lote, exceto se nao houver sementes no inicio; restaura machado ao final. F de 70ms (respeitando HoldDuration), ate tres pulsos no mesmo alvo maduro, com revalidacao de alcance e raio. Assim que confirma colheita, mira no solo original e clica por 80ms; espera evidencia de muda e verifica estoque antes de repetir. Intervalo de observacao rapido de 750ms, estabilidade da muda de 120/200ms; ultima tentativa retorna a tempos conservadores e reposicionamento. Bloqueio de clique no HUD preservado; pendencia incerta pausa a operacao, sem repetir clique se consumo incerto. Limites experimentais: velocidade e replicacao dependem do jogo; ganho de 80% nao medido. BLOCOS V117 e ENTREGA preservados. Revisao estatica sem teste Delta. V117 preservada; V40 estavel.

## Loader v6 — Atualização protegida durante BLOCOS

Corrige interrupção da mineração pelo Auto Reload: o hook das versões V107–V118 informa active apenas para ÁRVORES. Loader v6 verifica o botão QUEBRAR: ON no HUD e, quando a categoria é BLOCOS, a existência da plataforma de apoio; também aceita futuro campo blockActive. Adia troca automática e manual enquanto BLOCOS estiver ativo, inclusive revalidação depois de baixar o candidato e antes de encerrar o core. Continua consultando manifesto; com Auto Update e Auto Reload ligados, aplica versão pendente após desativar BLOCOS na próxima consulta. Para trocar manualmente, desative BLOCOS primeiro. Execute loader.lua atualizado uma vez em piso seguro: o loader v5 já em memória não se atualiza sozinho e sua substituição encerra o core anterior. A proteção não altera o comportamento de desligamento manual da plataforma, nem restaura personagem que já caiu. V118 e manifesto permanecem intactos. Revisão estática, sem teste Delta.

## V119 TESTE — Descida pelo void e pedras expostas

Prioriza pedras com face inferior realmente exposta, testa centro e quatro deslocamentos laterais para encontrar espaco de ataque; pedras enterradas nao bloqueiam a escolha de alvo acessivel. Plataforma de BLOCOS reduzida de 8x8 para 4,5x4,5 studs, com coluna de descida proporcional e chegada mais precisa ao ponto externo. Durante descida comandada, ajuste automatico de altura por piso nao interfere. Detecta falta de progresso apos 2,5s e exibe motivo no HUD. Mantem testes de colisao e limite de altura; nao atravessa obstaculos, nao garante acesso a todas as pedras. Se nao saiu da borda, tenta outro acesso; se ja desceu, nao tenta voltar para cima. Mantem atualizacao manual, preferencias, troca rapida de alvo, colheita V118 e Loader v6. Causa exata das imagens nao confirmada por logs. Revisao estatica sem teste Delta. V118 preservada; V40 estavel.

## V120 TESTE — Preservação do índice de BLOCOS durante atualizações

Guarda o índice completo coletado por ATUALIZAR em memória do executor, com referências das instâncias e índices por parte/modelo. Restaura lista, quantidades e alvos quando uma nova versão compatível inicia na mesma sessão, validando Workspace, PlaceId, JobId, UserId e schema. Não grava instâncias em JSON, não faz varredura automática e mantém o último índice completo se uma atualização manual for cancelada. Alvos ainda são revalidados antes de quebrar. Expõe blockActive ao Loader v6, que adia atualizações durante mineração. Se vier de V119 ou anterior, precisa clicar ATUALIZAR uma última vez na V120, pois versões antigas não exportavam o índice. Nova sessão/servidor também exige nova coleta. Não retoma mineração automaticamente; seleção e ferramenta persistem conforme V113. Colheita V118 e rota V119 preservadas. Revisão estática sem teste Delta. V119 preservada; V40 estável.

## V121 TESTE — Continuidade de mineração

Reduz espera de alvos falhos de 60s para 5s; corrige abandono após terceira recuperação bem-sucedida. Reconhece blocos novos próximos durante mineração com consulta espacial limitada a 128 partes, cache auxiliar e intervalo de reconhecimento por instância, sem varredura global nem alterar quantidades do HUD. Se a próxima camada estiver mais alta, tenta acesso na altura atual ou ajusta apoio até 12 studs em coluna livre, sem atravessar obstáculos. HUD informa quantidade de alvos vivos e aguardando nova tentativa quando não há alvo acessível. Preserva índice manual da V120, Loader v6, colheita V118. Causa específica da parada ainda não confirmada por logs; blocos fora do alcance local ou inacessíveis podem exigir ATUALIZAR ou ação manual. Revisão estática sem teste Delta. V120 preservada; V40 estável.

## V122 TESTE — Entrega de frente para o destinatário

Aproximação usa a direção horizontal do HumanoidRootPart do jogador escolhido, com alternativas somente no setor frontal. Exige distância de até 5 studs, separação horizontal mínima de 2 studs e linha livre. Ao chegar, trava AutoRotate temporariamente e orienta o corpo para o destinatário, mantendo a orientação durante os Q. Se o destinatário virar ou se mover por perto, tenta reposicionamento antes de continuar; se afastar mais de 8 studs, pausa. Restaura AutoRotate no cancelamento. Sem TP novo. Preserva seleção e confirmação de ferramenta, intervalos e limites de Q; BLOCOS V121 e colheita V118 inalterados. A orientação depende da física e dos controles do jogo, sem garantia de alinhamento exato se o alvo se mover continuamente. Revisão estática sem teste Delta. V121 preservada; V40 estável.

## V123 TESTE — Entrega de itens fora da hotbar

Mantém a seleção por teclas 1–9 e confirmação da instância exata por 450ms. Se não localizar o item nos slots, tenta Humanoid:EquipTool na mochila; se o jogo reverter a equipagem, aguarda até 20s pela equipagem manual do item, sem enviar Q antes de confirmar. Reutiliza a mesma seleção se o item desequipar durante a entrega. Não assume a estrutura de inventários personalizados. Mantém alinhamento frontal, limites de drop, BLOCOS V121 e colheita V118. Revisão estática sem teste Delta; a equipagem direta pode ser rejeitada pelo jogo. V122 preservada; V40 estável.

## V124 TESTE — Seleção pela mochila e identificação do novo slot

Após procurar nas teclas 1–9, tenta identificar o botão visível do item na interface de inventário do PlayerGui, por referência exata à Tool ou rótulo exato sem duplicatas. Se necessário tenta abrir a mochila com Backquote. Valida a posição, sobreposição e HUD antes do clique Virtual Input, tenta fechar a interface que abriu e confirma a equipagem ou procura novamente o slot. Não usa EquipTool diretamente. Se a interface não for reconhecida ou estiver bloqueada, aguarda seleção manual por até 20s e verifica novamente os slots. Nunca envia Q sem confirmar a instância escolhida e alinhamento frontal. Inventários personalizados ou CoreGui inacessível podem exigir seleção manual; estrutura real deste jogo não inspecionada. BLOCOS e colheita preservados. Revisão estática sem teste Delta. V123 preservada; V40 estável.

## V125 TESTE — Slot da entrega e distância de 6 studs

A ENTREGA busca posição frontal a 6 studs horizontais do HumanoidRootPart do destinatário, com tolerância de 0,65 stud, aproximação final mais lenta, revalidação de distância e linha livre antes de Q. Na mochila, tenta arrastar o item identificado para um slot vazio explicitamente reconhecido na hotbar do PlayerGui; se o gesto não puder ser realizado, tenta clique normal. Aguarda processamento e verifica novamente as teclas 1–9 e a instância exata equipada. Não substitui slots ocupados intencionalmente nem usa remotes; interfaces personalizadas, slots sem indicação explícita ou CoreGui inacessível podem exigir seleção manual. Não foi possível inspecionar a UI real ou testar no Delta; correção experimental. V124 preservada, BLOCOS e colheita mantidos, V40 permanece estável.

## V126 TESTE — Um drop por vez, com confirmação de desaparecimento

ENTREGA (TESTE 10 Q e DROPAR TUDO): instala observador antes de cada Q, reconhece a Tool selecionada quando sai do personagem ou novas instâncias correspondentes próximas, com nome/atributo exato e identificação de drop para modelos/partes. Aguarda o objeto aparecer e depois desaparecer por pelo menos 350ms; só então permite outro Q, respeitando o intervalo configurado. Se o drop permanece no chão, aguarda sem limite até cancelamento; se não aparecer em 8s, houver ambiguidade ou jogador sair da área, pausa sem repetir Q. Desconecta observadores ao cancelar, fechar ou terminar. Se coleta por outro jogador for visível, pausa. Desaparecimento replicado é apenas indício de coleta, não prova de quem pegou (despawn/streaming podem causar falso positivo); objetos não replicados ou formatos desconhecidos podem não ser reconhecidos. Mantém distância frontal de 6 studs e lógica de slot da V125. Revisão estática, sem teste no Delta. V125 preservada; V40 estável.

## V127 TESTE — Ponto fixo de ENTREGA

Aproxima-se inicialmente pela frente do destinatário, a 6 studs horizontais (tolerância de 0,65). Depois de parar por 250ms, captura posição e direção do personagem uma única vez. Mantém a orientação original, AutoRotate desligado e movimento neutralizado durante o lote; não segue o destinatário nem recalcula o ponto a cada Q. Permite que o destinatário se mova até 10 studs do ponto fixo para recolher itens. Se o entregador for deslocado mais de 0,6 stud horizontal ou 0,8 vertical, ou o destinatário sair do alcance, pausa sem enviar novo Q. Não ancora, não teleporta nem modifica a câmera para fixar o ponto. Preserva confirmação de desaparecimento V126 e seleção de slot V125. Posição física e trajetória do drop dependem do jogo; não garante coordenada exata no chão. Revisão estática, sem teste Delta. V126 preservada; V40 estável.

## V128 TESTE — ENTREGA com ritmo adaptativo

Observa a remoção/reparenting por AncestryChanged e revalida a cada Heartbeat, em vez de sondar a cada 100ms. Confirma ausência do drop por 50ms (16ms se a instância estiver visível no inventário/personagem do destinatário), em vez de 350ms. Q pressionado por 60ms, antes 120ms. Mede tempo entre aparecimento e desaparecimento e ajusta o intervalo pós-Q para 25% desse tempo, com mínimo nominal de 50ms e teto definido pelo HUD AUTO Q. A espera pela coleta continua obrigatória; não dispara Q repetidos enquanto o item permanece no chão. Conserva ponto fixo V127, verificação de identidade, timeout de aparecimento de 8s e cancelamento por ambiguidade. Se coleta ocorrer antes de o drop ser replicado, ainda pode não ser reconhecida; desaparecimento não prova destinatário. Velocidade depende de FPS, latência e limites do jogo; sem medição ou teste Delta. V127 preservada, V40 estável.

## V129 TESTE — ENTREGA em lotes de três

Envia até três pulsos Q de 60ms por lote, confirmando a aparição de cada drop antes do próximo pulso, mas sem esperar sua coleta individual. Após o lote, aguarda o desaparecimento confirmado de todos os drops observados antes de iniciar outro lote. Ritmo adaptativo V128 baseado no tempo médio de coleta, com intervalo nominal mínimo de 50ms e teto configurável AUTO Q x3. Mantém ponto fixo V127, distância inicial de 6 studs, seleção V125, timeout de aparecimento de 8s e pausa por identificação ambígua. TESTE conserva limite de 10 Q (3+3+3+1); estoque insuficiente gera lote menor, sem repetir Q não confirmado. Depende de uma instância de drop identificável por Q; drops agrupados, não replicados ou formatos desconhecidos podem interromper a entrega. Desaparecimento é indício de coleta, não prova do destinatário. Revisão estática, sem teste no Delta. V128 preservada; V40 estável.

## V130 TESTE — Reposição de um drop por vez

Mantém até três drops pendentes em vez de esperar o lote inteiro. Confirma a aparição de cada novo drop; quando qualquer um dos três desaparece, libera uma vaga e envia mais um Q, respeitando o intervalo adaptativo V128. Ao fim do estoque ou dos 10 Q do TESTE, aguarda os restantes. Identidades já confirmadas são descartadas do observador para não contar duas vezes; conexões são limpas ao terminar ou cancelar. Mantém posição/direção fixas e distância inicial de 6 studs. Drops agrupados, não replicados ou ambíguos podem pausar; desaparecimento não prova coleta pelo destinatário. Revisão estática sem teste Delta. V129 preservada; V40 estável.

## V131 TESTE — Modos permanecem ON em falhas

ÁRVORES não desliga por colheita/replantio incerto, lote incompleto ou erro do worker. Reavalia o solo pendente a cada 8s, preserva a proteção contra repetir F/clique incerto, tenta restaurar a ferramenta original e segue outros alvos elegíveis; aguarda machado se necessário. BLOCOS conserva ON, libera inputs e tenta novamente após 1s em falhas, inclusive após respawn, procurando a ferramenta anterior por nome/rótulo exatos sem ambiguidade. ENTREGA conserva ON e tenta novamente após 1s se nenhum Q foi enviado; se um drop não for identificado em 8s, mantém o observador e aguarda sem enviar Q extra. Depois de Q possivelmente enviado e falha terminal, ou fim do estoque/TESTE, permanece ON aguardando comando manual, sem reiniciar contagem ou duplicar drops. P, X, parada manual e troca voluntária de categoria continuam encerrando a operação anterior. SPEED respeita limites observados, sem mudança de lógica. Não garante recuperação de falhas irreversíveis ou ações não replicadas. Revisão estática sem teste Delta. V130 preservada; V40 estável.

## V132 TESTE — Equipagem automática de Axe em ÁRVORES

Procura Tool com `axe` no nome sem distinguir maiúsculas/minúsculas, excluindo `pickaxe` e sementes. Mantém o machado já equipado; quando há vários, tenta em ordem alfabética. Usa seleção confirmada por teclas 1–9 e, como alternativa para machado na mochila, Humanoid:EquipTool com confirmação da instância. Não reorganiza slots. Reequipa ao voltar da colheita ou após troca de ferramenta/respawn. Antes de cada golpe verifica se há Axe equipado; sem machado ou se equipagem for rejeitada, permanece ON e tenta novamente. O fluxo de sementes, BLOCOS e ENTREGA permanece separado. Revisão estática, sem teste Delta; inventários personalizados podem recusar equipagem. V131 preservada; V40 estável.

## V133 TESTE — Colheita com movimento do corpo

Na busca por F Harvest, gira fisicamente o HumanoidRootPart para a cultura e alinha a câmera ao ponto selecionado, sem varrer vários pontos apenas com a câmera. Se F não aparecer, tenta até sete posições ao redor do trigo, com passos laterais, aproximação, afastamento e lado oposto. Usa caminhada curta com velocidade reduzida perto do destino, valida piso contínuo e colisões, sem TP. Ao identificar a interação, conserva a mira necessária para F e replantio. Mantém as verificações de colheita e plantio incertos, equipagem Axe V132, modos ON V131, BLOCOS e ENTREGA. A câmera ainda é usada para alinhar a interação e plantar; obstáculos ou regras do jogo podem impedir acesso. Revisão estática, sem teste Delta. V132 preservada; V40 estável.

## V134 TESTE — Red Berry Bush em ÁRVORES

Registra arbustos por nome Red Berry Bush (normalizado, inclusive sufixo numérico) ou ProximityPrompt F Harvest com ObjectText correspondente. Busca o arbusto elegível mais próximo, comparando com o alvo de trigo; a colheita continua tendo prioridade sobre corte de árvores. Usa caminhada e recuperação de posição corporal V133, confirma F Harvest do arbusto e envia um único F por visita. Não equipa sementes, não clica para plantar e não registra pendência de solo para arbustos. Observa aumento de Red Berry no inventário, mudança de disponibilidade ou desativação do prompt; reavalia após espera de 8–15s, mantendo ÁRVORES ON. Pode colher arbustos sem Axe; o corte e trigo conservam equipagem V132. HUD mostra quantidade de arbustos conhecidos/prontos segundo os sinais replicados. A estrutura do arbusto e o inventário real não foram inspecionados; nomes internos diferentes, UI personalizada ou streaming podem impedir reconhecimento/confirmacao. Revisão estática, sem teste Delta. V133 preservada; V40 estável.

## V135 TESTE — Recuperação de colheita e continuidade do canteiro

Se F Harvest não aparecer, verifica até nove posições corporais, com 750ms para observar a interação. Quando o passo direto falha por colisão ou piso, tenta Pathfinding para as primeiras cinco posições, sem TP. Após iniciar um grupo de trigo, pode colher individualmente plantas elegíveis, mesmo quando outras estão crescendo, em espera ou com plantio incerto. Falha de verificação de uma planta não aborta o grupo inteiro: reavalia em 5s e continua as demais. Falhas de colheita antes de F incerto permitem até duas revisitas, com modo conservador; cooldown final de 3s. Preserva bloqueio do solo com ação incerta, sem repetir F/clique às cegas; se não houver alvo elegível ou rota possível, ainda pode voltar às árvores e reavaliar depois. Red Berry Bush V134, BLOCOS e ENTREGA mantidos. Revisão estática, sem teste Delta; causa exata do relato não confirmada por logs. V134 preservada; V40 estável.

## V136 TESTE — Red Berry Bush: descoberta e rota dedicada

Reconhece nomes internos contendo RedBerryBush, atributos/rótulos de recurso, tags, ProximityPrompt e texto associado a BillboardGui com referência espacial. Reavalia o registro a cada 8s. Para Berry, procura posições de aproximação ao redor do arbusto, em diferentes direções e distâncias, verifica piso e linha livre, e calcula rotas de caminhada com saltos/descidas conforme Pathfinding. Se não encontrar rota, tenta novamente após 5s; permanece ON. O arbusto pode ter prioridade sobre um grupo de trigo ainda não confirmado; trigo pronto e Berry são comparados por distância. Colhe apenas com F, sem sementes ou replantio. Preserva V135. Não foi possível inspecionar estrutura interna do jogo ou testar Delta; se o nome só existir em UI sem referência espacial, ou o alvo não estiver replicado, ainda pode não ser detectado. V135 preservada, V40 estável.

## V137 TESTE — Nome interno berrybrush

Inclui `berrybrush` e `redberrybrush` (sem distinguir maiúsculas e minúsculas, com sufixos numéricos opcionais) no registro de arbustos. Aceita Model, BasePart e Folder com parte física para aproximação. Exclui esses nomes do corte normal de árvores; usa a rota dedicada da V136 e F Harvest, sem replantio. HUD informa quantos arbustos registrados têm berrybrush no nome. Preserva as rotinas de trigo, BLOCOS e ENTREGA. O nome foi informado pelo usuário; estrutura e comportamento não foram testados no Delta. V136 preservada, V40 estável.

## V138 TESTE — Prioridades editáveis no HUD de ÁRVORES

Lista com três tarefas ordenáveis por botões ↑/↓: Plantação (Trigo), Red Berry Bush e Cortar árvores. Ordem inicial trigo > berry > árvores, salva nas preferências e transferida no Auto Reload. O seletor prefere a tarefa mais alta disponível; árvores podem ficar acima da colheita, e indisponibilidade de ferramenta/alvo/rota libera temporariamente tarefas inferiores. A seleção é reavaliada durante corte e deslocamento, com cache curto de candidatos; alterações durante lote de trigo aplicam-se entre plantas, sem interromper F/replantio já iniciado. Recuperação de solo pendente continua tendo prioridade de segurança. BLOCOS e ENTREGA não fazem parte da lista e permanecem separados. HUD de ÁRVORES ampliado para acomodar a lista. Revisão estática, sem teste Delta; disponibilidade depende da detecção e das rotas existentes. V137 preservada, V40 estável.

## V139 TESTE — Diagnóstico e aproximação BerryBrush

Busca também ancestrais berrybrush das partes próximas. Seleciona a parte física visível mais próxima, com preferência por partes que não sejam hitbox ou detalhes pequenos. Arbustos deixam de depender de IsMature, Growing e CanHarvest usados no trigo; ainda exige F Harvest antes de enviar F e respeita Harvested/Depleted. Aproximação usa distância à superfície e linha de visão do ponto de chegada. HUD informa detecção, prioridade e último resultado da rota/coleta. Prioridades V138, trigo, BLOCOS e ENTREGA mantidos. Revisão estática sem teste Delta; causa exata ainda não confirmada por dados de execução. V138 preservada; V40 estável.

## V140 TESTE — ON/OFF individual na lista de prioridades

Cada tarefa (Plantação/Trigo, Red Berry Bush, Cortar árvores) recebe um botão ON/OFF independente, mantendo posição na lista e setas. Tarefas OFF não entram na seleção; todas podem ficar OFF sem desligar o modo principal. O estado é salvo nas preferências e transferido no Auto Reload. Desativar trigo impede novos F e novas recuperações de solo; um replantio já iniciado pode concluir. Desativar Berry impede novos F; desativar corte impede novos golpes. Trigo ainda pode equipar Axe quando o corte estiver OFF. Alterações aplicam-se na seleção e nos pontos de verificação, não necessariamente interrompem instantaneamente uma ação em andamento. BLOCOS e ENTREGA mantidos. Revisão estática, sem teste Delta. V139 preservada; V40 estável.

## V141 TESTE — Descoberta direta BerryBrush e diagnóstico

Busca nomes internos de berrybrush/berrybush e variantes em todos os descendentes replicados do Workspace, inclusive nomes de malhas e valores StringValue, resolvendo partes/modelos físicos. Complementa o registro anterior e isola erros de registro por objeto. Com somente Red Berry ON, o HUD mostra nomes encontrados, alvos registrados, partes físicas, alvos elegíveis e último resultado ou erro. Mantém a exigência de F Harvest e as prioridades V140. Não foi possível verificar o tipo, caminho ou estrutura real de berrybrush no jogo nem executar no Delta; a correção é experimental. V140 preservada; V40 estável.

## Loader V7 — Atualização automática do catálogo

O manifesto contém V140 e V141 válidas. Para reduzir atrasos de cache, o loader consulta RAW/REFS com cabeçalhos sem cache quando o executor disponibiliza request, e usa GitHub Contents API (base64) como fonte alternativa ao CDN; conserva fallback por commit e orçamento de API. Mantém consulta de 5s, cinco versões recentes, preferências e proteção de BLOCOS. O cliente precisa reexecutar o loader uma vez para obter V7. Não há garantia de atualização instantânea em caso de cache/rede/limite de API. Sem teste Delta; V40 estável e versões de controlador preservadas.

## V142 TESTE — Correção de sintaxe V141

Corrige aspas abertas indevidamente no retorno de api.summary (linha 2043 da V141), que causavam `Malformed string` no Delta. Verificação léxica de strings e delimitadores do arquivo completo passou; não é compilação Luau nem teste de execução. Mantém descoberta BerryBrush e demais rotinas V141. V141 preservada como histórico; V40 estável.

## V143 TESTE — Memória persistente de slots

Salva o índice 1–9 confirmado por instância da ferramenta equipada, identificado por nome e DisplayName, separado por PlaceId. Reutiliza o slot salvo na colheita, corte, BLOCOS e ENTREGA; se já equipado não troca. Se o slot não confirmar o item, invalida e procura nos demais slots, salvando a nova posição. Não repete o slot já testado na mesma busca. Preserva cache em arquivo de preferências e Auto Reload. Se o executor não suportar gravação, mantém memória apenas na sessão/transferência de estado. Ferramentas homônimas podem exigir nova busca; confirmação de instância continua obrigatória. Verificação léxica de strings e delimitadores aprovada, sem compilação ou teste Delta. V142 preservada; V40 estável.

## V144 TESTE — Berry somente quando pronto

Exige sinal positivo de colheita antes de selecionar um arbusto: atributos/BoolValue de maturidade ou frutos, prompt F ativo, Billboard Harvest ou partes de fruto nomeadas e visíveis. Sinais negativos explícitos e frutos nomeados ocultos bloqueiam. Revalida a cada 0,4s durante a rota e antes de F; se indisponível, cancela e permite a próxima tarefa habilitada. Arbustos sem sinal de maturidade replicado ficam em espera, mesmo que tenham fruto no servidor. Preserva prioridades e cache de slots. Verificação léxica aprovada; sinais internos reais do jogo e execução Delta não validados. V143 preservada, V40 estável.

## V145 TESTE — Reconhecimento de frutos vermelhos

Detecta partes vermelhas visíveis do BerryBrush mesmo com nomes genéricos, grupos de frutos nomeados, contadores positivos e sinais de F Harvest associados ao alvo. Frutos ocultos sem evidência positiva permanecem em espera. A aparência é uma heurística de aproximação; F Harvest continua obrigatório antes da coleta. HUD informa o motivo da maturidade/espera. A textura de uma malha única pode não expor a cor dos frutos como BasePart.Color, e os sinais reais do jogo não foram inspecionados. Verificação léxica aprovada; sem teste Delta. V144 preservada; V40 estável.

## V146 TESTE — Aprendizado de maturidade BerryBrush

Relato do HUD: nomes 1, alvos 1, partes 1, elegíveis 0, sem sinal de fruto. Reconhece F Harvest quando o usuário aproxima e mira um arbusto, por alvo do mouse ou raio central associado. Com Berry ON, a coleta confirmada pode aprender a assinatura replicada antes/depois (malha, textura, cor, transparência, atributos de estado e filhos relevantes). Armazena estados maduros/vazios distintos por PlaceId, preservando no Auto Reload; assinaturas ambíguas não são usadas isoladamente. Sem evidência positiva, não visita arbustos às cegas. Se a aparência não mudar em propriedades replicadas ou a coleta não for confirmada, não há garantia de reconhecer maturidade à distância. Verificação léxica aprovada; sem compilação/teste Delta. V145 preservada; V40 estável.

## V147 TESTE — Canteiro completo e verificação presencial Berry

Restabelece a regra de aguardar a maturidade de todo o grupo de trigo antes de iniciar a colheita. Remove a exceção de grupos iniciados anteriormente e impede qualquer F no lote quando uma verificação inicial falha; replantios do lote já autorizado não bloqueiam sua conclusão. Para Berry, quando não há sinal remoto de maturidade, permite uma aproximação para verificar F Harvest no próprio alvo. Prefere arbustos confirmados e respeita prioridades/ON-OFF. Se F não aparecer, espera 60s antes de revisitar; falha de rota espera 30s. Após coleta sem estado distinguível, espera 60s; com aprendizado de estados diferentes, volta a usar a maturidade detectada após cooldown de 2s. Estados vazios reconhecidos não provocam visita. O relato confirma F somente após aproximação e mira; se o jogo não replica maturidade, não é possível garantir ausência de visitas a arbustos ainda vazios. Verificação léxica aprovada, sem compilação ou teste Delta. V146 preservada; V40 estável.

## V148 TESTE — Berry sem visitas a estados desconhecidos

No vídeo do usuário, após colheita observada, o HUD mostrou estado vazio aprendido e voltou ao mesmo arbusto poucos segundos depois quando o estado ficou desconhecido. Remove a sondagem de estados desconhecidos introduzida na V147. Exige evidência positiva estável de maturidade por 1,5s, ou F Harvest local confirmado. Se a aproximação não confirmar F, bloqueia a assinatura naquele ponto físico até mudar ou F ser confirmado. Após coleta confirmada, aguarda assinatura vazia estável por 1s, até 4s, e mantém cooldown mínimo de 10s quando aprendido (60s caso contrário). Sem sinal remoto distinguível, permanece aguardando em vez de visitar arbustos vazios; pode precisar de aproximação manual para aprender. Mantém regra de canteiro inteiro V147, prioridades e cache de slots. Verificação léxica aprovada; sem compilação/teste Delta. V147 preservada, V40 estável.

## V149 TESTE — Aba OBJETO (inspeção)

Nova categoria OBJETO: destaca localmente em verde o objeto sob o mouse e exibe, em painel rolável atualizado a cada 0,2s, nome, classe, caminho, posição, tamanho, cor, material, transparência, distância, MeshId/TextureID, atributos, tags, ancestrais e filhos/valores relevantes. Alterna parte/modelo, fixa seleção com L ou botão e copia informações se o executor disponibilizar clipboard. Inspeção apenas de dados replicados ao cliente; não modifica objetos do jogo. A troca de categoria encerra a automação anterior como nas outras abas; destaque removido ao sair, fechar ou recarregar. V148 preservada, V40 estável. Verificação léxica aprovada; sem compilação/teste no Delta.

## V150 TESTE — Inspeção de vizinhos e comparação de estados

A aba OBJETO ganha ANTES / GRAVAR, DEPOIS / DIFF, VIZINHOS e MONITOR. Grava uma região fixa de raio 6 studs ao redor do alvo, incluindo partes com CanQuery desativado, propriedades de malhas/texturas, atributos, tags, valores e objetos de interação. Compara alterações de propriedades, adições e remoções por identidade de instância; histórico atualizado a cada segundo. Limites de 80 partes e 300 registros, com relatório resumido. Fixação preserva o centro mesmo se o objeto original desaparecer; sair da aba ou soltar a seleção limpa a captura. Apenas leitura de dados replicados ao cliente. Sem acesso a estados exclusivos do servidor. V149 preservada; V40 estável. Verificação léxica da criação aprovada; sem teste Delta.

## V151 TESTE — BerryBush: maturidade pela fase real

O relatório do inspetor fornecido pelo usuário revelou berryBush.stage (IntValue), malha stage-2 e Harvestable (BoolValue) true na fase atual, além de HarvestToStage=1. A seleção agora lê a fase atual e exige Harvestable=true no filho stage-N correspondente, sem depender de cor, assinatura aprendida ou sondagem de arbusto vazio. Revalida no percurso e antes de F; após F observa alteração de fase ou inventário. Se a fase/filho ainda não estiver replicado, aguarda. Exclui berryBush do corte de árvores. Mantém regra do trigo e inspetor V150. Verificação léxica aprovada, sem compilação/teste no Delta. V150 preservada, V40 estável.

## V152 TESTE — Varredura 360° e colheita/replantio mais rápidos

Trigo: mira a malha visível com dois círculos de 12 pontos em alturas distintas, sem deslocar o corpo durante a varredura. Descarta raios que acertam solo ou outro alvo e para ao confirmar F Harvest no trigo desejado; mantém recuperação corporal se necessário. No plantio tenta o centro e oito pontos em círculo no solo original. Reduz espera de equipagem de sementes, evita revalidar ferramenta já equipada, diminui F/clique rápidos para 50ms e confirmação de muda rápida para 60–100ms. Usa Harvestable da fase atual do trigo quando disponível. Preserva confirmação de colheita e muda, regra de canteiro inteiro e maturidade Berry V151. Verificação léxica da criação aprovada, sem compilação/teste Delta; velocidade depende da replicação do jogo. V151 preservada, V40 estável.

## V153 TESTE — Varredura robusta e retomada do lote de trigo

Reaplica a orientação de câmera em prioridade tardia e diretamente após os frames, com vetor vertical alternativo para mirar quase reto para baixo. Varre três círculos de 12 pontos, com raios/alturas diferentes; aguarda até 180ms por confirmação em pontos que atingem o alvo. Repete a varredura após falha, procura pontos alternativos de solo e mantém recuperação corporal. Guarda em memória apenas instâncias de trigo pertencentes a um lote integralmente autorizado, permitindo retomar plantas restantes mesmo após replantar as vizinhas. Remove autorização após iniciar F, observar indisponibilidade ou replantio; mudas novas não herdam autorização. A regra de maturidade integral continua valendo para novos lotes. Respeita ON/OFF, prioridades e cooldowns; não força colheita sem confirmação. A retomada não persiste após Auto Reload. Berry V151 preservado. Verificação léxica aprovada; sem compilação/teste Delta. V152 preservada, V40 estável.

## V154 TESTE — Mira direta nas partes selecionáveis do trigo

Relatório do inspetor confirma a existência de wheat.CollisionBoxes.Part.Targettable, stage, secondsInStage e stage-3.Harvestable, mas não informa os valores de Targettable/Harvestable. Consulta esses BoolValue durante a execução. Prioriza até 18 pontos internos das hitboxes com Targettable=true e CanQuery=true, e depois mantém a varredura 360° da V153, priorizando a malha da fase atual. F continua condicionado à confirmação da interação no alvo; verifica a maturidade explícita antes de F e de pulsos adicionais. A fase atual é consultada por stage, sem autorizar colheita por Harvestable de uma fase diferente. Mantém o lote integral, retomada das plantas autorizadas, replantio, prioridades e Berry V151. Não modifica hitboxes nem propriedades do jogo. Verificação léxica aprovada; sem compilação/teste Delta. V153 preservada; V40 estável.

## V155 TESTE — Recuperação de replantio do trigo

Base V154 preservada. Registra recuperação após F incerto e evita saída prematura por falha inicial da câmera. Valida presença do solo e do grupo original, verifica culturas no mesmo ponto e prioriza stage inicial como evidência. Após clique incerto, permite até duas recuperações adicionais apenas com solo original observado vazio continuamente por 0,6s, sem repetir F. Se o solo ou ilha descarregar, permanece pendente. Não garante replicação completa nem plantio no servidor; sem teste no Delta. Canal test; V40 permanece stable.

## V156 TESTE — Anti-AFK automático

Base V155 preservada. Anti-AFK pelo evento Idled, sem botão, opção ou alteração de layout no HUD. Conexão encerrada pelo X e na troca de versão. Depende da disponibilidade de VirtualUser no cliente; não testado no Delta. V40 permanece stable.

## V157 TESTE — Vaca (Leite)

Base V156 preservada, inclusive anti-AFK. Nova tarefa Vaca (Leite) na lista de prioridades, ON por padrão e inserida antes de Árvores em configurações antigas. Detecta modelos cow em Entities com EntityUUID, HumanoidRootPart e AnimalProductReady. Valor positivo é hipótese experimental; o relatório fornecido só mostra zero. Recalcula caminho ao mover o alvo e acompanha a cabeça com a câmera; exige F de coleta visível e raio no animal. Envia um único F por UUID até observar AnimalProductReady=0, sem interagir com menu nem alimentar o animal. Se o estado não mudar, mantém bloqueio na sessão; a coleta não é garantida. Sem teste em Delta. V40 permanece stable.

## Loader V8 — Minimização sincronizada

O botão − do gerenciador oculta também o HUD Universal, a mira e o KuroMountMonitor das versões antigas, preservando a visibilidade original para restaurar com +. As tarefas e Anti-AFK continuam; novos HUDs são ocultados durante Auto Reload. Não altera versões arquivadas nem o manifesto. Execute loader.lua novamente uma vez para substituir o loader anterior; o Auto Reload de controladores não atualiza o próprio loader. Sem teste em Delta.

## V158 TESTE — Vaca (Pet)

Corrige a finalidade da tarefa V157: somente carinho (Pet), não leite. Acompanha o animal em movimento, exige interação explícita Pet e mira no animal, confirma alteração de LastPet e evita F repetido. Intervalos experimentais locais: 60s após confirmação, 120s se incerto, 30s sem prompt; o intervalo real do jogo não foi confirmado. Mantém outras tarefas, Anti-AFK e compatibilidade com Loader V8. Sem teste em Delta.

## V159 TESTE — Inspetor isolado e diagnóstico Pet

Corrige ANTES / GRAVAR que ligava VIZINHOS automaticamente e captura regional que ignorava OFF. OFF registra exclusivamente o alvo e descendentes; animais com EntityUUID e LastPet são selecionados como modelo completo, com centro atualizado. Capturas isoladas a cada 0,25s; mudanças de posição das peças omitidas do diff para reduzir ruído, posição do modelo antes/agora preservada. Resumo e histórico Pet priorizam LastPet, Happiness e AnimalStatus. Trocar escopo reinicia comparação; alvo descarregado preserva baseline e exige nova seleção se a instância não voltar. V158 Pet automático e seus intervalos não foram alterados. Sem teste em Delta.

## V160 TESTE — Pet com espera antes da caminhada

Relatório V159 confirmou LastPet de 1795871332 para 1795871992 (660 segundos), aumento de Happiness e AnimalProductReady inalterado. Usa 660s como intervalo conservador observado, não mínimo confirmado. Compara LastPet com relógio do servidor (fallback os.time) antes de selecionar e durante a rota. Após F confirmado aplica espera local de 660s; sem prompt ou F incerto, espera 180s. Continua exigindo Pet visível. Mostra próxima verificação no status quando somente Pet está ativo. Mantém demais tarefas e inspetor. Sem teste em Delta.

## V161 TESTE — Pet por disponibilidade direta

Remove intervalo presumido de 660s. Seleciona vaca somente com ProximityPrompt Pet F ativo, BillboardGui do animal com [F] Pet visível, ou HUD [F] Pet visível com animal próximo e sob a mira. LastPet confirma a ação, não define maturidade. Bloqueia repetição enquanto o sinal permanece, reavalia após ausência e retorno. Mantém pausa curta de falha de rota/visita, não como cooldown de Pet. Inspetor registra PetSignal, PetGUI, PetAim e PetDistance, inclusive texto oculto encontrado em PlayerGui; o histórico registra transições de sinal e mira. Limitação: se o jogo só expõe Pet quando o jogador mira de perto, não inicia deslocamento a distância sem indicador replicado. Ausência de sinal não significa indisponibilidade real. Teste no Delta ainda pendente. Demais funções e loader preservados.

## V162 TESTE — Pet à distância por LastPet

Usa LastPet replicado e relógio do servidor (fallback os.time) para calcular elegibilidade sem depender da câmera ou de aproximação. Regra de 300 segundos documentada pela wiki comunitária https://robloxislands.fandom.com/wiki/Cow#Petting, ainda não validada em Delta; não é um flag real de disponibilidade. F continua condicionado ao prompt Pet real. Falha de confirmação espera 120s antes de nova visita, falha de rota 60s. Inspetor preserva diagnóstico PetSignal e inclui PetRemote para comparar elegibilidade calculada com o prompt. V161 preservada, demais funções mantidas. Sem teste em Delta.

## V163 TESTE — Pet em buracos e desníveis

Base V162 preservada. Procura piso na altura da vaca, com múltiplas distâncias e ângulos, verifica espaço para o corpo e visada, evita chegada falsa pelo piso superior. Para descida, exige rota de retorno calculada e reduz a plataforma de apoio temporariamente; permite queda curta até 7 studs quando corredor e piso são validados. Tenta retornar ao piso superior após a visita, inclusive falha de Pet. Se o fundo não for acessível, pode tentar pela borda com visada e F Pet confirmados. Sem teleporte novo; sem garantia de retorno se geometria mudar ou pathfinding falhar. Intervalo LastPet de V162 e demais tarefas preservados. Sem teste em Delta.

## V164 TESTE — Pedras e lista negra

Nova categoria PEDRAS, independente de ÁRVORES, com equipagem de Pickaxe/Mattock e reaproveitamento do caminho, mira, ataque, HP e recuperação das árvores. Permite mira inclinada para baixo nas pedras. Lista rolável com prioridades individuais, botão NEGRA/LIBERAR, tipos conhecidos da wiki comunitária https://robloxislands.fandom.com/wiki/Ore_Rock e descoberta de nomes rockIron, IronRock etc. Exige tag de bloco de rocha, Health/HP ou atributo de recurso; não minera blocos comuns de construção só por serem stone. Prioridades e lista negra salvas no arquivo de preferências quando writefile está disponível, transferidas no Auto Reload por hooks. Prioridade por tipo precede distância; categoria separada e não executa Pet, trigo ou árvores enquanto minera. Nomes internos e comportamento ainda precisam ser confirmados no Delta. V163 preservada.

## V165 TESTE — Ativação individual de pedras

Todos os tipos de pedra começam OFF, inclusive novas descobertas e migração da V164 sem estado de ativação. ON/OFF ao lado de NEGRA/LIBERAR; bloquear desativa, liberar mantém OFF até ativação manual. Prioridade, ativação e lista negra persistem nas preferências e nos hooks de Auto Reload. Outras categorias não alteradas. Sem teste em Delta.

## V166 TESTE — Mira dinâmica de pedras

Base V165 preservada. Recalcula CFrame e Size das partes atuais a cada frame de mira e antes de atacar. Prioriza Targettable verdadeiro, testa centro e pontos proporcionais às dimensões, permite olhar para baixo e exige raycast no próprio recurso. Reavalia peças substituídas durante dano sem considerar automaticamente a remoção de uma peça como fim do recurso. Tenta apoio mais próximo se necessário e mostra dimensão atual no status. Não garante correspondência de malha visual quando o servidor usa colisão fixa ou SpecialMesh sem mudança de Size; precisa de teste em Delta. Configurações de ativação, prioridades, lista negra e demais categorias preservadas.

## V167 TESTE — Mira vermelha das pedras

Corrige regressão possível da V166: Targettable falso reduz prioridade da peça, mas não invalida automaticamente um raio que atingiu a própria rocha. Busca dinâmica e mira central compartilham a validação de pertencimento e alcance; mantém ajuste proporcional ao tamanho e rejeita outras rochas e obstáculos. Remove bloqueio redundante por aimValid, ajusta orientação da câmera para ângulos verticais e mostra nome da peça atingida ou ausência de hit no status de falha. Causa exata ainda não confirmada no cliente. Demais categorias, prioridades e lista negra preservadas. Sem teste em Delta.

## V168 TESTE — Alcance e rota das pedras

Alcance de mineração de 10 studs informado pelo usuário, medido até a superfície 3D. Exige visada real e alvo correto; para de caminhar quando consegue mirar no recurso. Para pedras de chão e parede procura apoios transitáveis em diferentes alturas e distâncias, priorizando o menor deslocamento. Remove TP final na mineração; árvores preservam seus limites originais. Mira dinâmica, ativação individual e lista negra mantidas. Alcance real do servidor e eficácia em paredes ainda precisam de teste no Delta.

## V169 TESTE — Redirecionamento de árvores e pedras

Durante deslocamento, reavalia recursos elegíveis a cada 0,7s (varredura replicada e validação de visada/rota, que pode demorar mais). Troca de alvo se houver recurso acessível de mesma prioridade pelo menos 0,75 stud mais próximo, ou pedra de prioridade superior. Preserva ON/OFF, lista negra, precedência das tarefas e alcance da V168. Não penaliza alvo abandonado, não interrompe ataque em andamento e evita troca no ar ou travessia sem piso. Reavaliação não é instantânea; custo da varredura e comportamento de rota precisam ser testados em Delta. V168 preservada.

## V170 TESTE — Recuperação de movimento

Base V169 preservada. Caminhada de árvores/pedras aborta waypoint após 3s sem deslocamento significativo ou 12s no mesmo ponto. Falhas de acesso/ataque sem conclusão suspendem o alvo temporariamente por 30s, aumentando até 300s em falhas consecutivas; dano confirmado ou conclusão limpa falhas. Não altera lista negra permanente. Rejeita apoios de árvore/copa nas rotas de recursos, aproximação e travessia. Se estiver sobre árvore detectada, tenta sair por caminhada com plataforma estreita, piso real validado, corredor livre e desnível até 14 studs; sem teleporte novo ou noclip. Sem descida validada, reavalia em 8s sem forçar movimento. Mantém seleção dinâmica V169, alcance de mineração de 10 studs e preferências. Limitações: identificação de árvores por nomes/tags/atributos replicados, recuperação depende de geometria acessível e não garante saída de toda posição; sem teste prolongado ou execução no Delta.

## V171 TESTE — Replantio de trigo

Instala callback de recuperação antes do primeiro F; remove limite definitivo de duas recuperações, exige solo vazio estável antes de repetir cliques incertos, verifica ocupação e mantém pendências com espera progressiva. Reconecta solo identificado de Islands/Blocks pelo nome da ilha e posição original, aguarda ilha carregada, conta todos os solos pendentes no HUD mesmo sem trigo presente. Transfere dados de pendências em memória nos hooks de Auto Reload, sem reutilizar funções da versão antiga. Não planta em solo vazio desconhecido (buracos anteriores à V171 sem registro não são recuperados automaticamente). V170 preservada; não testado no Delta. A causa exata dos seis pontos vazios não foi confirmada em execução.

## V172 TESTE — Caminhada na mina

Após vídeo do usuário mostrando tentativas repetidas de subir parede e saltos desnecessários, separa o seguidor de rota de PEDRAS. Busca primeiro rotas sem saltos, sem escalada, avalia comprimento do caminho e valida atalhos por piso e varredura do corpo. Um salto por waypoint somente quando indicado pelo pathfinding e com espaço acima. Cancela rota após parede alta persistente ou falta de progresso; posição final de rota falha fica suspensa por 35s. Limita comando de movimento na mineração a 18 studs/s nominais, sem sprint automático nesse trajeto; mantém preferência global de velocidade. Plataforma de segurança fica não colidível na mineração normal, e travessia artificial é desabilitada para PEDRAS; pode não alcançar recursos em ilhas separadas ou locais sem caminho terrestre. Árvores, trigo, lista negra e alcance 10 studs mantidos. Verificação estática apenas, sem teste no Delta; melhora da fluidez e geometria real precisam de validação em jogo.

## V173 TESTE — Mapa automático da mina

Usa o modelo Workspace.spawnPrefabs.WildIslands.hub.Building.Permenant.Decoration.Random.Mine identificado no relatório do usuário, amostrando peças mineprop straight pelo eixo longitudinal real (CFrame e Size), centro e laterais. Gera pontos somente com piso colidível e espaço vertical, rejeita carrinhos como apoio. Conecta pontos próximos em 3D com validação de piso, inclinação, altura e varredura do corpo; pesquisa o caminho por Dijkstra com preferência moderada por trechos percorridos com sucesso. Revalida antes de caminhar, sem saltos nas rotas do mapa. Memoriza sucessos em RAM por 15 min e bloqueia arestas que falharam por 45s; atualiza mapa a cada 45s quando necessário. HUD mostra quantidade de trilhos/pontos ou trechos da rota. Caminho direto validado primeiro; se não houver conexão no mapa, preserva pathfinding da V172. Mantém alcance de 10 studs, prioridades, blacklist e demais categorias. Sem alteração das colisões do cenário, sem TP ou noclip novos. Limitações: trilhos são referência, não garantia de caminho; memória não persistida após reinício/Auto Reload; custo e geometria real precisam de teste no Delta. V172 preservada.
