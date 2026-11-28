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
