-- KURO UNIVERSAL V184 TESTE
-- V184: HUD claro Kuro Nature (branco/verde), menu lateral e prioridades separadas. Logica V183 preservada.
-- V183: descoberta regional/passiva de culturas, perfis persistentes e PEDRAS opcional na prioridade.
-- V182: tecnica de camera superior da Profundidade V31 em todas as automacoes; fallback original por visada.
-- Primeira categoria: ARVORES. Independente do Pilgrammed e dos controladores V40-V47.
-- Use somente em experiencias que autorizam automacao.
-- Detecao heuristica: nomes/tags/atributos replicados. Nao existe API universal de corte.
-- Caminhada normal via PathfindingService e Humanoid:Move; TP curto somente na chegada.
-- ARVORES equipa machado automaticamente; nao reorganiza slots da hotbar.
-- Sprint opcional via tecla configuravel; SPEED adaptativo e independente.
-- V61: SPEED inicia em 100, reduz quando rejeitado, guarda valor e reaplica no respawn.
-- V62: travessia ate borda de ilha, seguida de rota normal; diagnostico de alvos.
-- V63: diagnostico WalkSpeed solicitado, ajustado, observado e deslocamento real; ignora sprint na calibracao.
-- V64: pausa calibracao durante ragdoll/stun e reaplica ajuste uma vez apos recuperacao.
-- V65: preserva ajuste ao parar e retomar caminhada.
-- V66: recupera ajuste apos alteracoes temporarias de skill.
-- V67: primeira tentativa rapida ao retomar caminhada.
-- V68: protege ajuste contra WASD rapido; calibracao so em movimento estavel.
-- V69: recuperacao rapida por troca de direcao.
-- V70: recuperacao apos dano e aterrissagem.
-- V71: conserva WalkSpeed durante salto normal; nao calibra no ar.
-- V72: confirma evento Tool.Activated e oferece fallback de clique separado.
-- V73: distingue ativacao de dano e testa clique mesmo quando HP nao e replicado.
-- V74: memoria de compatibilidade por experiencia e ferramenta (historico).
-- V75: TOOL estrito, sem fallback de clique e sem consultar memoria de compatibilidade.
-- V76: TOOL mantido por 0.60s, intervalo de 0.30s e observacao de animacoes de acao.
-- V77: quatro modos manuais independentes; nenhum fallback automatico.
-- V78: VIRTUAL INPUT padrao na migracao; descidas e recuperacao de rota mais rapidas.
-- V79: entrega experimental por jogador/slot, ate 10 teclas Q por inicio manual.
-- V80: abas exclusivas, selecao de jogadores e ferramentas por lista.
-- V81: ENTREGA reutiliza a navegacao de ARVORES, com destino ao redor do jogador.
-- V82: corrida configuravel na entrega e equipagem por teclas da hotbar com confirmacao.
-- V83: intervalo Q ajustavel e entrega continua do item selecionado, com parada manual.
-- V84: salva jogador e item selecionados, restaura quando disponiveis sem iniciar entrega.
-- V85: inicializacao de ENTREGA em funcao separada, reduz registradores do escopo principal.
-- V86: prioridade temporaria de colheita de trigo e replantio experimental.
-- V87: procura trigo em raio de 50 studs e caminha ate ele antes de colher.
-- V88: registro de trigo carregado e bloqueio de replantio ate evidencia de crescimento.
-- V89: registro forte, busca espacial complementar e diagnostico de culturas.
-- V90: colheita mais rapida por cache de hotbar e confirmacoes sem pausas fixas.
-- V91: replantio confirmado por evidencia, tentativas limitadas e parada em falha.
-- V92: espera grupos de trigo proximos amadurecerem e colhe o lote completo.
-- V93: reposicionamento a pe em desníveis quando a aproximacao final falha.
-- V94: verifica lotes de maturidade desconhecida antes de colher qualquer planta.
-- V95: prioridade independente do foco de arvores e verifica prompts indisponiveis a distancia.
-- V96: verifica alvo de F, confirma colheita e replantio por local, nao abandona lote incompleto.
-- V97: reconhece Colheita/Trigo em portugues, mira em varios pontos e revisita falhas do lote.
-- V98: distingue niveis de crescimento e maturidade; aprende nivel final por F confirmado.
-- V99: camera de primeira pessoa compartilhada entre corte, colheita e replantio.
-- V100: verificacao inicial imediata e memoria persistente de formas maduras.
-- V101: recalcula solo e muda apoio para recuperar replantio bloqueado.
-- V102: mantem sementes equipadas ate confirmar plantio real, sem sucesso antes do clique.
-- V103: valida regiao do solo, busca varios pontos de mira e preserva verificacao inicial.
-- V104: solo fisico com camada nao colidivel; retoma replantio pendente antes de cortar.
-- V105: acelera ciclos confirmados de trigo sem remover evidencia de plantio.
-- V106: preserva primeira pessoa entre plantas proximas e evita esperas redundantes.
-- V107: categoria BLOCOS com descoberta por metadados/nome e ferramenta selecionada.
-- V108: restaura colheita, replantio e camera da V105; conserva BLOCOS da V107.
-- V109: indexacao de blocos em fatias, cache de HUD e busca linear de alvo.
-- V110: amplia descoberta de pedra por nomes normalizados, metadados e material.
-- V111: rota inferior de BLOCOS por borda livre e plataforma descendente.
-- V112: fixa alvo de BLOCOS, recupera mira e rota antes de trocar.
-- V113: procura borda por distancia ao jogador, reutiliza acesso e salva selecoes de BLOCOS.
-- V114: transicao imediata entre blocos proximos apos quebra confirmada.
-- V115: colheita em terceira pessoa com sementes equipadas e protecao de HUD; fallback V105.
-- V116: indice de BLOCOS atualizado somente por clique manual.
-- V117: sondagem rapida de borda, rota direta em piso livre e inicio prioritario para pedra.
-- V118: lote de trigo com sementes equipadas, primeira pessoa e pulsos rapidos F/clique.
-- V119: acesso inferior por faces expostas, apoio compacto e descida com progresso.
-- V120: conserva indice manual de BLOCOS em memoria entre recargas do core.
-- V121: recuperacao continua de mineracao, descoberta local e acesso na altura atual.
-- V122: ENTREGA posiciona na frente do destinatario e mantem corpo orientado durante Q.
-- V123: ENTREGA aceita item fora da hotbar com equipagem confirmada e alternativa manual.
-- V124: ENTREGA seleciona item pela interface da mochila e confirma novo slot.
-- V125: ENTREGA tenta arrastar para slot vazio identificado e mira distancia frontal de 6 studs.
-- V126: ENTREGA envia um Q por vez e aguarda o desaparecimento do drop identificado.
-- V127: ENTREGA conserva a posicao e a direcao iniciais durante todo o lote.
-- V128: ENTREGA detecta coleta por evento/frame e adapta o intervalo ao tempo de coleta.
-- V129: ENTREGA envia lotes de ate tres drops e espera todos desaparecerem.
-- V130: ENTREGA mantem ate tres drops pendentes e repoe um assim que um desaparece.
-- V131: modos permanecem ligados em falhas; recuperacao e espera sem desligamento automatico.
-- V132: ARVORES equipa automaticamente Tool com axe no nome, exceto pickaxe.
-- V133: procura F Harvest girando o corpo e caminhando em volta do trigo.
-- V134: ARVORES inclui Red Berry Bush, somente F, sem replantio.
-- V135: recuperacao corporal com rota alternativa e continuidade de trigo por planta.
-- V136: deteccao ampliada de Red Berry Bush e rota dedicada por diferentes alturas.
-- V137: reconhece o nome interno berrybrush informado pelo usuario.
-- V138: lista editavel de prioridades Trigo, Berry e Arvores.
-- V139: BerryBrush usa registro direto, elegibilidade propria e diagnostico persistente.
-- V140: cada tarefa da lista possui ON/OFF independente.
-- V141: descoberta direta de berrybrush, inclusive metadados e malhas, com diagnostico independente.
-- V142: corrige string de diagnostico Berry nao encerrada.
-- V143: cache persistente de slot por ferramenta, compartilhado entre modos.
-- V144: Berry exige evidencia de maturidade antes de iniciar a rota.
-- V145: detecta frutos vermelhos visiveis mesmo com nomes genericos.
-- V146: aprende estados replicados de BerryBrush com colheita confirmada.
-- V147: lote de trigo integral e visita Berry quando maturidade nao e replicada.
-- V148: sem visitas de sondagem Berry; estados vazios e falsos positivos bloqueados.
-- V149: categoria INSPECIONAR com destaque local e leitura de propriedades replicadas.
-- V150: inspecao espacial e comparacao de estados replicados antes/depois.
-- V151: BerryBush usa stage e Harvestable da fase atual, observados no inspetor.
-- V152: varredura 360 de trigo e replantio rapido com confirmacao.
-- V153: varredura robusta sobre trigo e retomada exclusiva de plantas do lote autorizado.
-- V154: trigo prioriza CollisionBoxes Targettable e malha da fase atual.
-- V155: recupera solos pendentes, valida ilha carregada e limita novas tentativas.
-- V156: anti-AFK automatico pelo evento Idled; sem alterar o HUD.
-- V157: coleta de vacas moveis, uma interacao por ciclo de producao.
-- V158: substitui coleta de leite por carinho Pet; confirma LastPet.
-- V159: inspetor com escopo isolado, alvo movel e historico Pet.
-- V160: filtra Pet por LastPet antes de caminhar; intervalo observado 660s.
-- V161: Pet somente com sinal direto; sem cooldown de producao presumido.
-- V162: disponibilidade remota por LastPet e regra documentada de 300s; F ainda exige sinal real.
-- V163: rota Pet considera desnivel, piso inferior e retorno.
-- V164: categoria Pedras, prioridades por tipo e lista negra persistente.
-- V165: pedras OFF por padrao, ativacao individual separada da lista negra.
-- V166: mira de pedras acompanha tamanho, posicao e partes atuais durante o dano.
-- V167: separa prioridade Targettable da validacao de hit na propria pedra.
-- V168: mineracao a 10 studs, pedras no chao e paredes, sem aproximacao final desnecessaria.
-- V169: reavalia alvos de arvores e pedras durante a caminhada.
-- V170: recuperacao de rotas bloqueadas e descida de copas.
-- V171: recuperacao continua de solos pendentes de trigo, inclusive Auto Reload.
-- V172: navegacao de mineracao separada, sem saltos repetidos em paredes.
-- V173: mapa de corredores da mina por trilhos, arestas validadas e memoria de trajetos.
-- V174: modo mais perto e registro incremental de pedras, rota direta rapida.
-- V175: patrulha continua nos trilhos quando nao ha pedra imediatamente acessivel.
-- V176: visada vertical, distancia ao recurso inteiro e rotas locais na patrulha.
-- V177: PEDRAS mira em terceira pessoa, com cursor central e alcance medido no personagem.
-- V178: PEDRAS assume temporariamente a camera Scriptable, com orbita externa e foco no alvo.
-- V179: BLOCOS descida ate 24 studs/s, piso seguro e protecao dos apoios de descida.
-- V180: BLOCOS recupera caminhada, restringe protecao e retoma apos troca de versao.
-- V181: BLOCOS testa posicao de ataque dentro da margem, considera alvos acima/abaixo e alterna apos falha de acesso.
-- Plataforma local sob os pes enquanto modo ativo; servidor pode limitar colisao.
-- Preferencias separadas; modo inicia desligado, exceto transferencia em atualizacao.
-- V60: reconhecimento rapido de replantio e travessia a pe sobre plataforma local.
-- Arvores ordenadas por distancia 3D ate a superficie real do tronco.
-- Testa a rota mais proxima primeiro, incluindo outras ilhas carregadas.
-- V58+: posicao do HUD salva, escala responsiva e hooks de continuidade do loader V5.
-- Hook KuroKeyControllerStop: necessario ao loader para trocar versoes e fechar tudo.
-- V57: corrige bloqueio de golpes por cursor virtual e partes de tronco com nomes genericos.
-- Prioridade por distancia horizontal ao tronco, sem agrupar modelos de arvores.
-- Mira em altura dos olhos/centro do tronco, rejeita chao e partes genericas.
-- Cliques somente com raio central confirmado; verifica novamente apos mover mouse.
-- Mantem busca ampliada, rotas recalculadas e salto adaptativo.
-- P cancela a automacao e força terceira pessoa de emergencia.
-- Mira central em coordenadas de viewport, sem usar WorldToScreenPoint.
-- Clique automatico exclusivamente no centro; raycast verifica a arvore antes de clicar.
-- Primeira pessoa somente em alcance de corte; terceira pessoa durante busca/caminhada.
-- Guarda modo e limites de zoom da sessao e restaura ao desligar.
-- A mira nao captura toques do HUD nem remapeia cliques manuais do sistema.
-- Camera personalizada pelo jogo pode ignorar LockFirstPerson.
-- TP final curto para 1.6 studs da superficie, com solo e espaco verificados.
-- Caminha ate perto primeiro; TP maximo 7 studs, sem atravessar obstaculos detectados.
-- Alvo esgotado: libera camera/input e procura proxima arvore sem pausa artificial.
-- Mantem camera e cliques continuos da V50.
-- Clique: 0.07s pressionado + 0.10s de intervalo (~6/s, depende do cliente).
-- Abandona alvo apos 15s sem progresso observavel; HP reduzido renova prazo.
-- Solta input e libera camera ao trocar alvo, desligar, morrer ou fechar.
-- Modo TOOL executa apenas Activate/Deactivate; nao troca automaticamente para clique.
-- A ativacao enviada nao confirma dano. Nao combina clique e Activate no mesmo golpe.
-- Nao acessa remotes privados; inventario continua manual.
-- README.md / CHANGELOG.md documentam o projeto e as limitacoes.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Pathfinding = game:GetService("PathfindingService")
local Collection = game:GetService("CollectionService")
local Http = game:GetService("HttpService")
local World = game:GetService("Workspace")
local me = Players.LocalPlayer
local env = type(getgenv) == "function" and getgenv() or _G
if type(env.KuroKeyControllerStop) == "function" then
    pcall(env.KuroKeyControllerStop)
end

local PREF = "Kuro_Universal_Trees_Settings.json"
local function validatedCompatibility(data)
    local result,count={},0
    if type(data)=="table" then
        for k,v in pairs(data) do
            if type(k)=="string" and #k<=240 and v=="click" and count<128 then
                result[k]=v;count+=1
            end
        end
    end
    return result
end
local methodLabels={click="VIRTUAL INPUT",mouseclick="MOUSE1CLICK",mousehold="MOUSE1 PRESS / RELEASE",tool="TOOL:ACTIVATE FIXO"}
local methodNext={click="mouseclick",mouseclick="mousehold",mousehold="tool",tool="click"}
local dropIntervals={700,350,200,100,50}
local function validDropInterval(value)
    return type(value)=="number" and table.find(dropIntervals,value)~=nil
end
local function validDeliverySelection(value)
    local result={placeId=game.PlaceId}
    if type(value)~="table" or value.placeId~=game.PlaceId then return result end
    if type(value.playerId)=="number" and value.playerId>0 and value.playerId%1==0 then
        result.playerId=value.playerId
        if type(value.playerName)=="string" and #value.playerName<=100 then result.playerName=value.playerName end
    end
    if type(value.itemName)=="string" and #value.itemName>0 and #value.itemName<=256
        and type(value.itemLabel)=="string" and #value.itemLabel<=512 then
        result.itemName=value.itemName
        result.itemLabel=value.itemLabel
    end
    return result
end
local function validBlockSelection(value)
    local result={placeId=game.PlaceId,types={}}
    if type(value)~="table" or value.placeId~=game.PlaceId then return result end
    if type(value.types)=="table" then
        local count=0
        for name,selected in pairs(value.types) do
            if type(name)=="string" and #name>0 and #name<=80 and selected==true and count<128 then
                result.types[name]=true;count+=1
            end
        end
    end
    if type(value.itemName)=="string" and #value.itemName>0 and #value.itemName<=256
        and type(value.itemLabel)=="string" and #value.itemLabel<=512 then
        result.itemName=value.itemName;result.itemLabel=value.itemLabel
    end
    return result
end
local function validatedHarvestStages(value)
    local result={placeId=game.PlaceId,levels={},shapes={}}
    if type(value)=="table" and value.placeId==game.PlaceId then
        if type(value.levels)=="table" then
            for _,key in ipairs({"growthlevel","growthstage","stage","level","namelevel","namestage"}) do
                local n=value.levels[key]
                if type(n)=="number" and n%1==0 and n>=0 and n<=10000 then result.levels[key]=n end
            end
        end
        if type(value.shapes)=="table" then
            local count=0
            for shape,confirmed in pairs(value.shapes) do
                if type(shape)=="string" and #shape>0 and #shape<=8192 and confirmed==true then
                    result.shapes[shape]=true
                    count+=1
                    if count>=32 then break end
                end
            end
        end
    end
    return result
end
local function validPriority(value)
    local result,seen={},{}
    if type(value)=="table" then
        for _,id in ipairs(value) do
            if (id=="wheat" or id=="berry" or id=="cow" or id=="trees" or id=="rocks") and not seen[id] then
                seen[id]=true;table.insert(result,id)
            end
        end
    end
    for _,id in ipairs({"wheat","berry","cow","trees"}) do
        if not seen[id] then table.insert(result,id) end
    end
    if not seen.cow then
        local cowIndex=table.find(result,"cow")
        if cowIndex then table.remove(result,cowIndex) end
        table.insert(result,table.find(result,"trees") or (#result+1),"cow")
    end
    return result
end
local function validTaskEnabled(value)
    local result={wheat=true,berry=true,cow=true,trees=true,rocks=true}
    if type(value)=="table" then
        for id in pairs(result) do
            if type(value[id])=="boolean" then result[id]=value[id] end
        end
    end
    return result
end
local function validHotbarCache(value)
    local result={placeId=game.PlaceId,slots={}}
    if type(value)=="table" and value.placeId==game.PlaceId and type(value.slots)=="table" then
        local count=0
        for name,slot in pairs(value.slots) do
            if type(name)=="string" and #name<=1024 and type(slot)=="number" and slot%1==0 and slot>=1 and slot<=9 then
                result.slots[name]=slot
                count+=1
                if count>=256 then break end
            end
        end
    end
    return result
end
local function validBerryLearning(value)
    local out={placeId=game.PlaceId,ripe={},empty={}}
    if type(value)=="table" and value.placeId==game.PlaceId then
        for _,key in ipairs({"ripe","empty"}) do
            if type(value[key])=="table" then
                local count=0
                for signature,yes in pairs(value[key]) do
                    if type(signature)=="string" and #signature<=16000 and yes==true then
                        out[key][signature]=true;count+=1
                        if count>=24 then break end
                    end
                end
            end
        end
    end
    return out
end
local mining={range=10,searchRange=45,routeFailures=setmetatable({}, {__mode="k"}),badStands=setmetatable({}, {__mode="k"}),railGood={},railBad={},localAttempts=setmetatable({}, {__mode="k"})}
mining.defaults={"rock","rockstone","rockcoal","rockiron","rockgold","rockcopper","rockdiamond","rockenchanteddiamond","rockemerald","rockbasalt","rocksandstone","rockredsandstone","rockaquamarine","rockclay","rockelectrite","rockmarble","rockslate","rockobsidian","rockopal","rockandesite","rockdiorite","rockgranite","rockvoidstone","rockamethyst","icespike","rockpile"}
mining.labels={rock="Rock",rockstone="Stone Rock",rockcoal="Coal Rock",rockiron="Iron Rock",rockgold="Gold Rock",rockcopper="Copper Rock",rockdiamond="Diamond Rock",rockenchanteddiamond="Enchanted Diamond",rockemerald="Emerald Rock",rockbasalt="Basalt Rock",rocksandstone="Sandstone Rock",rockredsandstone="Red Sandstone",rockaquamarine="Aquamarine Rock",rockclay="Clay Rock",rockelectrite="Electrite Rock",rockmarble="Marble Rock",rockslate="Slate Rock",rockobsidian="Obsidian Rock",rockopal="Opal Rock",rockandesite="Andesite Rock",rockdiorite="Diorite Rock",rockgranite="Granite Rock",rockvoidstone="Void Stone Rock",rockamethyst="Amethyst Rock",icespike="Ice Spike",rockpile="Rock Pile"}
function mining.valid(value)
    local result={order={},blacklist={},names={},enabled={},nearestOnly=type(value)=="table" and value.nearestOnly==true}
    local seen={}
    if type(value)=="table" then
        if type(value.order)=="table" then
            for _,id in ipairs(value.order) do
                if type(id)=="string" and #id<=60 and id:match("^[%w]+$") and not seen[id] and #result.order<180 then
                    seen[id]=true;table.insert(result.order,id)
                    if type(value.blacklist)=="table" and value.blacklist[id]==true then result.blacklist[id]=true end
                    result.enabled[id]=not result.blacklist[id] and type(value.enabled)=="table" and value.enabled[id]==true
                    if type(value.names)=="table" and type(value.names[id])=="string" then result.names[id]=value.names[id]:sub(1,60) end
                end
            end
        end
    end
    for _,id in ipairs(mining.defaults) do
        if not seen[id] then table.insert(result.order,id);result.enabled[id]=false end
    end
    return result
end
local preferences = {mining=mining.valid(nil),berryLearning=validBerryLearning(nil),hotbarCache=validHotbarCache(nil),taskEnabled=validTaskEnabled(nil),priority=validPriority(nil),blockSelection=validBlockSelection(nil),harvestStages=validatedHarvestStages(nil),deliverySelection=validDeliverySelection(nil),dropInterval=350,sprint=false,key="LeftShift",method="click",cutSchema=78,speedEnabled=false,speedValue=100,toolCompatibility={}}
if type(readfile) == "function" then
    pcall(function()
        local d = Http:JSONDecode(readfile(PREF))
        if type(d)=="table" then
            if type(d.hudPosition)=="table" then preferences.hudPosition=d.hudPosition end
            preferences.sprint = d.sprint == true
            if validDropInterval(d.dropInterval) then preferences.dropInterval=d.dropInterval end
            preferences.deliverySelection=validDeliverySelection(d.deliverySelection)
            preferences.blockSelection=validBlockSelection(d.blockSelection)
            preferences.harvestStages=validatedHarvestStages(d.harvestStages)
            preferences.cropProfiles=d.cropProfiles
            preferences.priority=validPriority(d.priority)
            preferences.mining=mining.valid(d.mining)
            preferences.taskEnabled=validTaskEnabled(d.taskEnabled)
            preferences.hotbarCache=validHotbarCache(d.hotbarCache)
            preferences.berryLearning=validBerryLearning(d.berryLearning)
            preferences.toolCompatibility=validatedCompatibility(d.toolCompatibility)
            preferences.speedEnabled=d.speedEnabled==true
            if type(d.speedValue)=="number" and d.speedValue>=1 and d.speedValue<=100 then preferences.speedValue=d.speedValue end
            if d.cutSchema==78 and methodLabels[d.method] then preferences.method=d.method end
            if d.key == "LeftShift" or d.key == "LeftControl" then
                preferences.key = d.key
            end
        end
    end)
end
local function save()
    if type(writefile)=="function" then
        pcall(function() writefile(PREF,Http:JSONEncode(preferences)) end)
    end
end
local hotbar={}
do
    hotbar.keys={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,Enum.KeyCode.Five,Enum.KeyCode.Six,Enum.KeyCode.Seven,Enum.KeyCode.Eight,Enum.KeyCode.Nine}
    local function identity(item)
        local display=item:FindFirstChild("DisplayName")
        local name=item.Name
        local label=display and display:IsA("StringValue") and display.Value or ""
        return tostring(#name)..":"..name..":"..label
    end
    function hotbar.get(item)
        local index=preferences.hotbarCache.slots[identity(item)]
        return index and hotbar.keys[index] or nil
    end
    function hotbar.remember(item,key)
        local index=table.find(hotbar.keys,key)
        if not index then return end
        local id=identity(item)
        local slots=preferences.hotbarCache.slots
        if slots[id]~=index then
            -- Uma posicao so pode conter um item. Remove entradas antigas conflitantes.
            for other,slot in pairs(slots) do
                if other~=id and slot==index then slots[other]=nil end
            end
            slots[id]=index
            save()
        end
    end
    function hotbar.forget(item,key)
        local id=identity(item)
        local slots=preferences.hotbarCache.slots
        if slots[id] and (not key or hotbar.keys[slots[id]]==key) then
            slots[id]=nil;save()
        end
    end
end
local running, active = true, false
local delivering=false
local deliveryWalking=false
local cancelDelivery
local category,selectCategory="trees",nil
function mining.isRockMode()
    return category=="rocks" or (category=="trees" and active and mining.workKind=="rocks")
end
local generation = 0
local platform, supportY, platformCharacter
local goal, goalCharacter
local routeDescending=false
local crossing=false
local heldKey
local connections = {}
local ignored = setmetatable({}, {__mode="k"})
local bindName = "KuroUniversalV184Walk_" .. tostring(me.UserId)
local aimBindName = "KuroUniversalV184Aim_" .. tostring(me.UserId)
local aimLock, heldAttack
local cameraSession
local CLICK_HOLD, CLICK_GAP, NO_PROGRESS = 0.07, 0.10, 15
local TOOL_HOLD, TOOL_GAP = 0.60, 0.30
local stopAim
local harvest
local stop
local function connect(sig,fn)
    local c=sig:Connect(fn)
    table.insert(connections,c)
    return c
end
local function character()
    local c = me.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health > 0 then return c,h,r end
end
local function current(token)
    return running and active and generation == token
end

local gui=Instance.new("ScreenGui")
gui.Name="KuroUniversalV184"
gui.ResetOnSpawn=false
gui.DisplayOrder=40
local parent=me:WaitForChild("PlayerGui")
if type(gethui)=="function" then
    local ok,p=pcall(gethui)
    if ok and p then parent=p end
end
gui.Parent=parent
-- Tela inteira sem inset: a mira coincide com o centro do viewport 3D.
local reticleGui=Instance.new("ScreenGui")
reticleGui.Name="KuroUniversalV184Reticle"
reticleGui.ResetOnSpawn=false
reticleGui.IgnoreGuiInset=true
pcall(function() reticleGui.ScreenInsets=Enum.ScreenInsets.None end)
reticleGui.DisplayOrder=39
reticleGui.Enabled=false
reticleGui.Parent=parent
local reticle=Instance.new("Frame")
reticle.Name="Center"
reticle.AnchorPoint=Vector2.new(0.5,0.5)
reticle.Position=UDim2.fromScale(0.5,0.5)
reticle.Size=UDim2.fromOffset(25,25)
reticle.BackgroundTransparency=1
reticle.Active=false
reticle.Parent=reticleGui
local reticleLines={}
for _,rect in ipairs({{11,0,3,8},{11,17,3,8},{0,11,8,3},{17,11,8,3},{11,11,3,3}}) do
    local line=Instance.new("Frame")
    line.Position=UDim2.fromOffset(rect[1],rect[2])
    line.Size=UDim2.fromOffset(rect[3],rect[4])
    line.BorderSizePixel=0
    line.BackgroundColor3=Color3.new(1,1,1)
    line.Active=false
    line.Parent=reticle
    local stroke=Instance.new("UIStroke",line)
    stroke.Color=Color3.new(0,0,0)
    stroke.Thickness=1
    table.insert(reticleLines,line)
end
local function reticleColor(color)
    for _,line in ipairs(reticleLines) do line.BackgroundColor3=color end
end
local frame=Instance.new("Frame")
frame.Size=UDim2.fromOffset(300,414)
frame.Position=UDim2.new(0,12,0.12,0)
frame.BackgroundColor3=Color3.fromRGB(248,251,247)
frame.BorderSizePixel=0
frame.Active=true
local bounds=Instance.new("Frame")
bounds.Name="HudBounds"
bounds.Size=UDim2.fromScale(1,1)
bounds.BackgroundTransparency=1
bounds.Active=false
bounds.Parent=gui
frame.Parent=bounds
local hudScale=Instance.new("UIScale",frame)
local function clampHUD(x,y)
    local size=bounds.AbsoluteSize
    if size.X<=0 or size.Y<=0 then return end
    local height=frame.Size.Y.Offset
    local width=frame.Size.X.Offset
    local scale=math.min(1,size.X/width,size.Y/height)
    hudScale.Scale=scale
    local pos=frame.Position
    x=x or pos.X.Scale*size.X+pos.X.Offset
    y=y or pos.Y.Scale*size.Y+pos.Y.Offset
    frame.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,size.X-width*scale)),math.clamp(y,0,math.max(0,size.Y-height*scale)))
end
local function hudPosition()
    local size=bounds.AbsoluteSize
    local p=frame.Position
    return {x=p.X.Scale*size.X+p.X.Offset,y=p.Y.Scale*size.Y+p.Y.Offset}
end
local function restoreHUD(p)
    if type(p)=="table" and type(p.x)=="number" and type(p.y)=="number" and math.abs(p.x)<1e6 and math.abs(p.y)<1e6 then
        frame.Position=UDim2.fromOffset(p.x,p.y)
    end
    clampHUD()
end
restoreHUD(preferences.hudPosition)
connect(bounds:GetPropertyChangedSignal("AbsoluteSize"),function() clampHUD() end)
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,14)
local border=Instance.new("UIStroke",frame)
border.Color=Color3.fromRGB(159,212,139)
border.Thickness=1.5
local function label(text,x,y,w,h)
    local a=Instance.new("TextLabel")
    a.Text=text
    a.Position=UDim2.fromOffset(x,y)
    a.Size=UDim2.fromOffset(w,h)
    a.BackgroundTransparency=1
    a.TextColor3=Color3.fromRGB(32,69,43)
    a.Font=Enum.Font.Gotham
    a.TextSize=13
    a.TextWrapped=true
    a.Parent=frame
    return a
end
local function button(text,x,y,w,h)
    local b=Instance.new("TextButton")
    b.Text=text
    b.Position=UDim2.fromOffset(x,y)
    b.Size=UDim2.fromOffset(w,h)
    b.BackgroundColor3=Color3.fromRGB(230,241,226)
    b.TextColor3=Color3.fromRGB(32,69,43)
    b.Font=Enum.Font.GothamBold
    b.TextSize=13
    b.BorderSizePixel=0
    b.Parent=frame
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    return b
end
local title=label("Kuro Controller  |  V184",14,0,246,42)
title.Font=Enum.Font.GothamBold
title.TextSize=18
title.TextXAlignment=Enum.TextXAlignment.Left
title.Active=true
local x=button("×",262,7,31,28)
x.BackgroundColor3=Color3.fromRGB(247,211,207)
local trees=button("ÁRVORES: OFF",12,88,276,42)
local sprint=button("",12,138,134,34)
local key=button("",152,138,136,34)
local method=button("",12,180,276,34)
local speedButton=button("",12,222,276,34)
local speedInfo=label("WalkSpeed: -- | Real: --",12,258,276,40)
speedInfo.TextSize=11
speedInfo.TextColor3=Color3.fromRGB(73,104,83)
local status=label("Equipe a ferramenta de corte e ative ÁRVORES.",12,302,276,78)
status.BackgroundTransparency=0
status.BackgroundColor3=Color3.fromRGB(230,241,226)
Instance.new("UICorner",status).CornerRadius=UDim.new(0,8)
local footer=label("Plataforma: OFF  |  P: LIBERAR CÂMERA",12,384,276,24)
footer.TextColor3=Color3.fromRGB(73,104,83)
footer.TextSize=11
local function say(s)
    if running then status.Text=s end
end
local function paint()
    speedButton.Text=preferences.speedEnabled and ("WALKSPEED: ON | AJUSTE "..tostring(preferences.speedValue)) or "WALKSPEED: OFF (100)"
    speedButton.BackgroundColor3=preferences.speedEnabled and Color3.fromRGB(182,226,162) or Color3.fromRGB(230,241,226)
    reticleGui.Enabled=active
    trees.Text=(category=="rocks" and "PEDRAS: " or "ÁRVORES: ")..(active and "ON" or "OFF")
    trees.BackgroundColor3=active and Color3.fromRGB(159,212,139) or Color3.fromRGB(230,241,226)
    sprint.Text="CORRER: "..(preferences.sprint and "ON" or "OFF")
    sprint.BackgroundColor3=preferences.sprint and Color3.fromRGB(182,226,162) or Color3.fromRGB(230,241,226)
    key.Text=preferences.key=="LeftShift" and "TECLA: SHIFT" or "TECLA: CTRL"
    method.Text=(category=="rocks" and "MINERAR: " or "CORTE: ")..methodLabels[preferences.method]
    footer.Text="Apoio: "..((active or deliveryWalking) and "ON" or "OFF").." | P: câmera | FPS: "..tostring(mining.hudFPS or "--")
end
paint()
do
    local frames,elapsed=0,0
    connect(Run.RenderStepped,function(dt)
        frames+=1;elapsed+=dt
        if elapsed>=1 then
            mining.hudFPS=math.floor(frames/elapsed+0.5)
            frames,elapsed=0,0
            footer.Text="Apoio: "..((active or deliveryWalking) and "ON" or "OFF").." | P: câmera | FPS: "..tostring(mining.hudFPS)
        end
    end)
end
connect(method.Activated,function()
    preferences.method=methodNext[preferences.method]
    save();paint()
end)

local drag,origin,first
connect(title.InputBegan,function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        drag,origin,first=i,i.Position,hudPosition()
    end
end)
connect(UIS.InputChanged,function(i)
    if drag and (i==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
        local d=i.Position-origin
        clampHUD(first.x+d.X,first.y+d.Y)
    end
end)
connect(UIS.InputEnded,function(i)
    if i==drag then drag=nil;preferences.hudPosition=hudPosition();save() end
end)

-- A tecla de sprint e opcional e independente de SPEED.
local vim
pcall(function() vim=game:GetService("VirtualInputManager") end)
local function releaseSprint()
    if heldKey and vim then
        pcall(function() vim:SendKeyEvent(false,heldKey,false,game) end)
    end
    heldKey=nil
end
local function setSprint(walking)
    if not walking or not preferences.sprint then releaseSprint(); return end
    if heldKey or not vim then return end
    local code=Enum.KeyCode[preferences.key]
    local ok=pcall(function() vim:SendKeyEvent(true,code,false,game) end)
    if ok then heldKey=code end
end
connect(sprint.Activated,function()
    preferences.sprint=not preferences.sprint
    if not preferences.sprint then releaseSprint() end
    save();paint()
end)
connect(key.Activated,function()
    releaseSprint()
    preferences.key=preferences.key=="LeftShift" and "LeftControl" or "LeftShift"
    save();paint()
end)

local function removePlatform()
    crossing=false;routeDescending=false
    if platform then platform:Destroy();platform=nil end
    supportY=nil
    platformCharacter=nil
end
local function floorOffset(c,h,r)
    local offset=h.HipHeight+r.Size.Y/2
    if h.RigType==Enum.HumanoidRigType.R6 then
        local leg=c:FindFirstChild("Left Leg")
        if leg and leg:IsA("BasePart") then offset+=leg.Size.Y end
    end
    return math.max(1,offset)
end
local function rayParams(c)
    local p=RaycastParams.new()
    p.FilterType=Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances=platform and {c,platform} or {c}
    p.RespectCanCollide=true
    p.IgnoreWater=true
    return p
end
-- SPEED: solicita um valor uma vez por tentativa, sem forcar a cada frame.
-- Se o jogo substituir WalkSpeed por um valor menor, respeita o valor observado.
-- Usa deslocamento real somente em movimento livre, sem sprint, salto ou obstaculo.
local speedHumanoid,speedOriginal,speedWritten
local speedSetAt=0
local speedSample=nil
local lowSamples=0
local diagnosticSample,overrideValue,overrideAt
local lastSprintAt=-math.huge
local recoveryHumanoid,recoveryPending,recoverySince
local lastHealth,wasAirborne,lastDamageAt,lastLandingAt=nil,false,-math.huge,-math.huge
local lastImpactRestore=-math.huge
local airRestoreUsed=false
local landingRestoreUsed=false
local motionMode,motionSince
local lastMoveInput=-math.huge
local directionReference,directionSince
local lastDirectionChange=-math.huge
local quickWindowStart,quickCount,lastQuickTry=0,0,-math.huge
local quickEligible=false
local moveKeys={[Enum.KeyCode.W]=true,[Enum.KeyCode.A]=true,[Enum.KeyCode.S]=true,[Enum.KeyCode.D]=true,
    [Enum.KeyCode.Up]=true,[Enum.KeyCode.Down]=true,[Enum.KeyCode.Left]=true,[Enum.KeyCode.Right]=true}
local mismatchSince,matchedSince,lastRecoveryTry,recoveryTries
local function resetMismatch()
    mismatchSince,matchedSince,lastRecoveryTry,recoveryTries=nil,nil,-math.huge,0
    quickEligible=false
end
resetMismatch()
local function resetMotion()
    motionMode,motionSince=nil,nil
    directionReference,directionSince=nil,nil
    lastDirectionChange=-math.huge
    quickEligible=false
    resetMismatch()
end
local function incapacitated(c,h)
    local state=h:GetState()
    if h.PlatformStand or h.Sit or h.Health<=0 or state==Enum.HumanoidStateType.Ragdoll
        or state==Enum.HumanoidStateType.FallingDown or state==Enum.HumanoidStateType.GettingUp
        or state==Enum.HumanoidStateType.Physics or state==Enum.HumanoidStateType.PlatformStanding
        or state==Enum.HumanoidStateType.Seated or state==Enum.HumanoidStateType.Dead then return true end
    for _,obj in ipairs({c,h}) do
        for _,name in ipairs({"Ragdoll","Ragdolled","IsRagdoll","IsRagdolled","Stunned","IsStunned","KnockedDown","Knocked","UsingSkill","IsUsingSkill","Casting","IsCasting","SkillActive"}) do
            if obj:GetAttribute(name)==true then return true end
            local flag=obj:FindFirstChild(name)
            if flag and flag:IsA("BoolValue") and flag.Value then return true end
        end
    end
    return false
end
local function clearSpeedSample()
    speedSample=nil
    lowSamples=0
    overrideValue,overrideAt=nil,nil
end
local function movementInput(input)
    if moveKeys[input.KeyCode] then
        lastMoveInput=os.clock()
        directionReference,directionSince=nil,nil
        clearSpeedSample()
    end
end
connect(UIS.InputBegan,movementInput)
connect(UIS.InputEnded,movementInput)
local function releaseSpeed()
    local h=speedHumanoid
    if h and h.Parent and speedOriginal and speedWritten and math.abs(h.WalkSpeed-speedWritten)<0.1 then
        pcall(function() h.WalkSpeed=speedOriginal end)
    end
    speedHumanoid,speedOriginal,speedWritten=nil,nil,nil
    quickWindowStart,quickCount,lastQuickTry=0,0,-math.huge
    recoveryHumanoid,recoveryPending,recoverySince=nil,false,nil
    lastHealth,wasAirborne,lastDamageAt,lastLandingAt=nil,false,-math.huge,-math.huge
    lastImpactRestore=-math.huge
    airRestoreUsed=false;landingRestoreUsed=false
    resetMotion()
    clearSpeedSample()
end
local function changeSpeed(h,value,write)
    value=math.clamp(math.floor(value+0.5),1,100)
    local changed=preferences.speedValue~=value
    preferences.speedValue=value
    if write then
        local ok=pcall(function() h.WalkSpeed=value end)
        if ok then speedWritten=value else speedWritten=nil end
    else
        speedWritten=nil
    end
    speedSetAt=os.clock()
    clearSpeedSample()
    if changed then save() end
    paint()
end
local function monitorSpeed()
    if not running then return end
    local c,h,r=character()
    if not h then
        diagnosticSample=nil
        speedInfo.Text="Aguardando personagem..."
        return
    end
    local now=os.clock()
    local sprinting=heldKey~=nil or UIS:IsKeyDown(Enum.KeyCode.LeftShift)
        or UIS:IsKeyDown(Enum.KeyCode.RightShift) or UIS:IsKeyDown(Enum.KeyCode.LeftControl)
        or UIS:IsKeyDown(Enum.KeyCode.RightControl)
    if sprinting then lastSprintAt=now end
    local real
    if diagnosticSample and diagnosticSample.root==r then
        local elapsed=now-diagnosticSample.time
        if elapsed>0.01 and elapsed<1 then
            local delta=r.Position-diagnosticSample.pos
            local measured=Vector3.new(delta.X,0,delta.Z).Magnitude/elapsed
            if measured<=250 then real=measured end
        end
    end
    diagnosticSample={root=r,time=now,pos=r.Position}
    speedInfo.Text="Pedido: "..(preferences.speedEnabled and "100" or "--")
        .." | Ajuste: "..(preferences.speedEnabled and tostring(preferences.speedValue) or "--")
        .."\nWalkSpeed: "..string.format("%.1f",h.WalkSpeed)
        .." | Real: "..(real and string.format("%.1f",real) or "--")
        ..(sprinting and " | CORRER" or "")
    if not preferences.speedEnabled then return end
    if recoveryHumanoid~=h then
        recoveryHumanoid=h;recoveryPending=false;recoverySince=nil
        lastHealth=h.Health;wasAirborne=false
        lastDamageAt,lastLandingAt,lastImpactRestore=-math.huge,-math.huge,-math.huge
        airRestoreUsed=false;landingRestoreUsed=false
    end
    local airborne=h.FloorMaterial==Enum.Material.Air
    local landed=wasAirborne and not airborne
    if airborne and not wasAirborne then airRestoreUsed=false end
    if landed then lastLandingAt=now;landingRestoreUsed=false end
    wasAirborne=airborne
    if lastHealth and h.Health<lastHealth then lastDamageAt=now end
    lastHealth=h.Health
    -- Nao escreve WalkSpeed nem aprende limite durante estados temporarios.
    if incapacitated(c,h) or h.WalkSpeed<=0 then
        recoveryPending=true;recoverySince=nil
        resetMotion()
        clearSpeedSample()
        speedInfo.Text=speedInfo.Text.." | SKILL/STUN"
        return
    end
    if recoveryPending then
        if not recoverySince then recoverySince=now end
        clearSpeedSample()
        if now-recoverySince<0.25 or now-lastSprintAt<1.2
            or h.FloorMaterial==Enum.Material.Air then
            speedInfo.Text=speedInfo.Text.." | RECUPERANDO"
            return
        end
        -- Uma tentativa por recuperacao; nao disputa com controle do jogo.
        if speedHumanoid~=h then
            releaseSpeed()
            speedHumanoid=h;speedOriginal=h.WalkSpeed
            recoveryHumanoid=h
        end
        recoveryPending=false;recoverySince=nil
        lastImpactRestore=now
        changeSpeed(h,preferences.speedValue,true)
        speedInfo.Text=speedInfo.Text.." | REAPLICADO"
        return
    end
    if speedHumanoid~=h then
        releaseSpeed()
        speedHumanoid=h;speedOriginal=h.WalkSpeed
        recoveryHumanoid=h
        changeSpeed(h,preferences.speedValue,true)
        return
    end
    local observed=h.WalkSpeed
    -- Caminhada e sprint nao compartilham amostras de calibracao.
    if now-lastSprintAt<1.2 then resetMotion();clearSpeedSample();return end
    -- Nao calibra durante salto ou logo apos impacto. Espera terminar a
    -- reacao de dano conhecida; nao cancela stun, ragdoll ou restricoes.
    local recentDamage=now-lastDamageAt<1.5
    local recentLanding=now-lastLandingAt<0.8
    if airborne or now-lastDamageAt<0.25 then
        clearSpeedSample()
        directionReference,directionSince=nil,nil
        -- Salto normal nao desliga o ajuste. Uma tentativa por salto
        -- quando a propriedade for alterada; sem alterar impulso vertical.
        local state=h:GetState()
        if airborne and not airRestoreUsed and not recentDamage and not crossing
            and (state==Enum.HumanoidStateType.Jumping or state==Enum.HumanoidStateType.Freefall)
            and math.abs(observed-preferences.speedValue)>0.5 then
            airRestoreUsed=true
            changeSpeed(h,preferences.speedValue,true)
            speedInfo.Text=speedInfo.Text.." | SALTO: REAPLICADO"
        else
            speedInfo.Text=speedInfo.Text..(airborne and " | SALTO" or " | DANO")
        end
        return
    end
    local landingReady=recentLanding and not landingRestoreUsed
    local damageReady=recentDamage and now-lastImpactRestore>=1.5
    if (landingReady or damageReady) and not crossing
        and math.abs(observed-preferences.speedValue)>0.5 then
        if landingReady then landingRestoreUsed=true end
        -- Uma tentativa por evento recente, com intervalo de seguranca.
        -- Se o jogo continuar rejeitando, a recuperacao normal permanece.
        lastImpactRestore=now
        lastRecoveryTry=now
        recoveryTries=math.min(2,recoveryTries+1)
        changeSpeed(h,preferences.speedValue,true)
        speedInfo.Text=speedInfo.Text..(recentLanding and " | ATERRISSOU" or " | POS-DANO")
        return
    end
    if recentDamage or recentLanding then
        clearSpeedSample()
        directionReference,directionSince=nil,nil
        return
    end
    -- Alteracoes temporarias podem ocorrer mesmo sem sinal de skill no Humanoid.
    -- Mantem o ajuste existente, e concede uma janela de recuperacao limitada.
    local mode=h.MoveDirection.Magnitude<0.1 and "idle" or "moving"
    local startedMoving=mode=="moving" and motionMode~=mode
    if motionMode~=mode then
        local wasIdle=motionMode=="idle" and motionSince and now-motionSince>=0.6
        motionMode,motionSince=mode,now
        directionReference,directionSince=nil,nil
        clearSpeedSample()
        -- Toques rapidos nao reiniciam o orcamento de tentativas.
        if startedMoving and wasIdle then resetMismatch() end
    end
    local flatDirection=Vector3.new(h.MoveDirection.X,0,h.MoveDirection.Z)
    if mode=="idle" or flatDirection.Magnitude<0.9 then
        directionReference,directionSince=nil,nil
        clearSpeedSample()
    else
        flatDirection=flatDirection.Unit
        if not directionReference or directionReference:Dot(flatDirection)<0.96 then
            directionReference,directionSince=flatDirection,now
            lastDirectionChange=now
            clearSpeedSample()
        end
    end
    local stableDirection=directionSince and now-directionSince>=3 and now-lastMoveInput>=3
    local mismatch=math.abs(observed-preferences.speedValue)>0.5
    if mismatch then
        -- Um valor que estava correto antes da inversao S/W (ou A/D)
        -- nao precisa esperar o mesmo prazo de uma rejeicao persistente.
        if matchedSince then
            quickEligible=now-matchedSince>=0.10
                and (now-lastMoveInput<=0.35 or now-lastDirectionChange<=0.35)
            mismatchSince=now
        elseif not mismatchSince then mismatchSince=now end
        matchedSince=nil
        clearSpeedSample()
        if now-quickWindowStart>=2 then quickWindowStart,quickCount=now,0 end
        -- Apenas uma tentativa rapida por nova divergencia depois de um
        -- periodo observado de sucesso. Limite separado de 5 em 2 segundos.
        if quickEligible and now-lastQuickTry>=0.15 and quickCount<5
            and mode=="moving" and h.FloorMaterial~=Enum.Material.Air and not crossing then
            quickEligible=false
            quickCount+=1;lastQuickTry=now;lastRecoveryTry=now
            recoveryTries=math.min(2,recoveryTries+1)
            changeSpeed(h,preferences.speedValue,true)
            speedInfo.Text=speedInfo.Text.." | TROCA DE DIRECAO"
            return
        end
        if (startedMoving or now-mismatchSince>=0.8) and now-lastRecoveryTry>=2.5
            and recoveryTries<(mode=="idle" and 1 or 2)
            and h.FloorMaterial~=Enum.Material.Air and not crossing then
            recoveryTries+=1
            lastRecoveryTry=now
            changeSpeed(h,preferences.speedValue,true)
            speedInfo.Text=speedInfo.Text.." | RESTAURANDO"
            return
        end
        -- Nao aprende um valor temporario enquanto a recuperacao esta pendente.
        if mode=="idle" or recoveryTries<2 or now-lastRecoveryTry<3 then
            speedInfo.Text=speedInfo.Text.." | AJUSTE GUARDADO"
            return
        end
    else
        quickEligible=false
        if not matchedSince then matchedSince=now end
        if now-matchedSince>=1.5 then resetMismatch();matchedSince=now end
    end
    if mode=="idle" or not stableDirection then
        clearSpeedSample()
        if mismatch then speedInfo.Text=speedInfo.Text.." | AJUSTE GUARDADO" end
        return
    end
    if now-speedSetAt<1 or h.FloorMaterial==Enum.Material.Air
        or h.MoveDirection.Magnitude<0.9 or h.WalkSpeed<=0
        or (goal and (Vector3.new(goal.X-r.Position.X,0,goal.Z-r.Position.Z).Magnitude<8)) then
        clearSpeedSample();return
    end
    local dir=h.MoveDirection
    local flat=Vector3.new(dir.X,0,dir.Z)
    if flat.Magnitude<0.9 then clearSpeedSample();return end
    flat=flat.Unit
    local p=rayParams(c)
    local foot=r.Position.Y-floorOffset(c,h,r)
    local checkDistance=math.max(4,preferences.speedValue*0.12)
    local low=World:Raycast(Vector3.new(r.Position.X,foot+0.6,r.Position.Z),flat*checkDistance,p)
    local high=World:Raycast(r.Position+Vector3.new(0,1,0),flat*checkDistance,p)
    local floor=World:Raycast(r.Position+flat*3,Vector3.new(0,-(floorOffset(c,h,r)+2),0),p)
    if low or high or not floor or floor.Normal.Y<0.85 or crossing then clearSpeedSample();return end
    -- Depois de duas tentativas de recuperacao sem sucesso, respeita uma
    -- substituicao persistente em caminhada livre. Nao insiste indefinidamente.
    if observed>0 and observed<preferences.speedValue-0.5 then
        changeSpeed(h,observed,false)
        resetMismatch()
        speedInfo.Text=speedInfo.Text.." | LIMITE OBSERVADO"
        return
    elseif mismatch then
        return
    end
    overrideValue,overrideAt=nil,nil
    if not speedSample or speedSample.dir:Dot(flat)<0.95 then
        speedSample={time=now,pos=r.Position,dir=flat}
        lowSamples=0
        return
    end
    local elapsed=now-speedSample.time
    if elapsed<0.7 then return end
    local delta=r.Position-speedSample.pos
    local actual=math.max(0,delta:Dot(speedSample.dir)/elapsed)
    speedSample={time=now,pos=r.Position,dir=flat}
    -- Descarta saltos, teleporte e amostras de reversao abrupta.
    if math.abs(delta.Y)>2 or actual>preferences.speedValue*1.5 then lowSamples=0;return end
    if actual<preferences.speedValue*0.65 then lowSamples+=1 else lowSamples=0 end
    if lowSamples>=3 then
        local native=math.max(1,math.min(100,speedOriginal or 16))
        local nextValue=math.max(native,preferences.speedValue-10)
        if nextValue<preferences.speedValue then changeSpeed(h,nextValue,true);resetMismatch()
        else clearSpeedSample() end
    end
end
connect(speedButton.Activated,function()
    if preferences.speedEnabled then
        preferences.speedEnabled=false;releaseSpeed()
    else
        preferences.speedEnabled=true;preferences.speedValue=100
    end
    save();paint()
end)
local speedTick=0
connect(Run.Heartbeat,function(dt)
    speedTick+=dt
    if speedTick<0.05 then return end
    speedTick=0
    local ok,err=pcall(monitorSpeed)
    if not ok then warn("[Kuro V184] speed:",err) end
end)

-- Limite observado no teste separado: respawn perto de Y=-100.
-- Margem conservadora apenas no acesso inferior de BLOCOS.
function mining.blockMinSupportY()
    return math.max(-90,World.FallenPartsDestroyHeight+18)
end
local function keepPlatform(dt)
    if not (active or deliveryWalking) or not running then return end
    local c,h,r=character()
    if not c then removePlatform();return end
    if platformCharacter~=c or not platform or not platform.Parent then
        removePlatform()
        platformCharacter=c
        platform=Instance.new("Part")
        platform.Name="KuroUniversalSafetyPlatform"
        platform.Size=category=="blocks" and Vector3.new(4.5,0.5,4.5) or Vector3.new(8,0.5,8)
        platform.Anchored=true
        platform.CanCollide=true
        platform.CanTouch=false
        platform.Transparency=0.55
        platform.Color=Color3.fromRGB(119,84,220)
        platform.Material=Enum.Material.SmoothPlastic
        supportY=r.Position.Y-floorOffset(c,h,r)-0.15
        platform.CFrame=CFrame.new(r.Position.X,supportY-0.25,r.Position.Z)
        platform.Parent=World
    end
    local wantedSize=category=="blocks" and Vector3.new(4.5,0.5,4.5) or ((mining.escape or (harvest and harvest.cowNarrow)) and Vector3.new(2,0.5,2) or Vector3.new(8,0.5,8))
    if mining.isRockMode() and not mining.escape then wantedSize=Vector3.new(2,0.5,2) end
    if platform.Size~=wantedSize then platform.Size=wantedSize end
    -- Na mina, a plataforma nao interfere com rampas, degraus ou o piso real.
    platform.CanCollide=not mining.isRockMode() or mining.escape==true
    local foot=r.Position.Y-floorOffset(c,h,r)
    local lower=category=="blocks" and active and platform:GetAttribute("KuroBlockSupportY")
    local raise=category=="blocks" and active and platform:GetAttribute("KuroBlockRaiseY")
    local maxDrop=(routeDescending and not crossing) and 14 or 7
    local ground=World:Raycast(r.Position,Vector3.new(0,-(floorOffset(c,h,r)+maxDrop),0),rayParams(c))
    -- Mantem a plataforma ativa, mas abaixo do piso real para nao impedir
    -- subida/descida de degraus. Durante salto, nunca sobe junto com o pe.
    -- Quando nao ha piso proximo conserva a ultima altura segura.
    if typeof(lower)~="number" and typeof(raise)~="number" and ground and ground.Normal.Y>=0.45 then
        local drop=foot-ground.Position.Y
        if drop>=-0.5 and drop<=(crossing and 1.5 or maxDrop) then
            local nextY=math.min(foot,ground.Position.Y)-0.35
            -- Restaura acompanhamento de degraus da V178, sem ultrapassar margem.
            if category=="blocks" then supportY=math.max(mining.blockMinSupportY(),nextY)
            else supportY=nextY end
        end
    end
    -- Descida exclusiva de BLOCOS: mais rapida em coluna livre, desacelera
    -- quando o avatar perde contato. Nunca atravessa a margem observada.
    if typeof(lower)=="number" and lower<supportY and foot-supportY<1.5 then
        local target=math.max(lower,mining.blockMinSupportY())
        local gap=math.max(0,foot-supportY)
        local speed=gap<0.55 and 24 or 12
        if supportY>target then
            supportY=math.max(target,supportY-math.min(0.8,speed*math.clamp(dt or 1/60,0,0.05)))
        end
    elseif typeof(raise)=="number" and raise>supportY and math.abs(foot-supportY)<1.0 then
        -- Pequeno ajuste ascendente exclusivo de BLOCOS, validado por rota.
        supportY=math.min(raise,supportY+4*math.clamp(dt or 1/60,0,0.05))
    end
    platform.CFrame=CFrame.new(r.Position.X,supportY-0.25,r.Position.Z)
end
connect(Run.PreSimulation,function(dt)
    if active or deliveryWalking then
        local ok,err=pcall(keepPlatform,dt)
        if not ok then warn("[Kuro V184] plataforma:",err) end
    end
end)

local function stopWalk()
    if harvest then harvest.cleanup() end
    if platform and category=="blocks" then
        platform:SetAttribute("KuroBlockSupportY",nil)
        platform:SetAttribute("KuroBlockRaiseY",nil)
    end
    goal=nil;goalCharacter=nil;crossing=false;routeDescending=false
    releaseSprint()
    if stopAim then stopAim() end
    local _,h=character()
    if h then h:Move(Vector3.zero,false) end
end
Run:BindToRenderStep(bindName,Enum.RenderPriority.Input.Value+1,function()
    if not (active or delivering) or not running or not goal then return end
    local c,h,r=character()
    if c~=goalCharacter or not h then return end
    local delta=goal-r.Position
    local horizontal=Vector3.new(delta.X,0,delta.Z)
    local limit=crossing and math.min(1,22/math.max(1,h.WalkSpeed)) or 1
    if mining.isRockMode() and not mining.escape then limit=math.min(limit,18/math.max(1,h.WalkSpeed)) end
    if deliveryWalking and horizontal.Magnitude<3 then
        limit=math.min(limit,math.max(0.02,horizontal.Magnitude*3/math.max(1,h.WalkSpeed)))
        releaseSprint()
    end
    h:Move(horizontal.Magnitude>0.25 and horizontal.Unit*math.min(limit,horizontal.Magnitude/0.8) or Vector3.zero,false)
    -- Na entrega, solicita sprint depois de iniciar o movimento real.
    if deliveryWalking and horizontal.Magnitude>=3 and h.MoveDirection.Magnitude>0.1 then setSprint(true) end
end)

-- Nomes e tags comuns; somente objetos replicados. Nao assume RemoteEvents.
local treeTags={"Tree","HarvestableTree","ChoppableTree","WoodTree","Arvore","ChopTree","LumberTree","CuttableTree","ResourceTree"}
local tagSet={}
for _,t in ipairs(treeTags) do tagSet[t:lower()]=true end
local function normalized(name)
    return name:lower():gsub("[%s_%-]","")
end
local function containerName(name)
    local n=normalized(name)
    return n=="trees" or n=="forest" or n=="woodland" or n=="arvores" or n=="árvores"
        or n=="treefolder" or n=="treemodels" or n=="treecollection" or n=="treegroup"
        or n:find("spawner",1,true)~=nil or n:find("treehouse",1,true)~=nil
end
local function trunkName(name)
    local n=normalized(name)
    return n:find("trunk",1,true)~=nil or n:find("tronco",1,true)~=nil
        or n=="stem" or n=="bark" or n=="log"
end
local function treeName(name)
    local n=normalized(name)
    if containerName(name) or n:find("stump",1,true) or n:find("street",1,true)
        or n:find("leaf",1,true) or n:find("leaves",1,true) or n:find("canopy",1,true)
        or n:find("sapling",1,true) or n:find("treehouse",1,true) then return false end
    if n:find("tree",1,true) or n:find("arvore",1,true) or n:find("árvore",1,true) then return true end
    for _,species in ipairs({"oak","pine","birch","palm","spruce","maple","willow","cedar","redwood","fir","acacia","cypress","eucalyptus","mahogany","bamboo","cherry","sequoia","carvalho","pinheiro","palmeira"}) do
        if n==species or n:match("^"..species.."%d+$") or n:match("^"..species.."large%d*$")
            or n:match("^"..species.."small%d*$") then return true end
    end
    return false
end
function mining.typeName(name)
    local n=tostring(name):lower():gsub("[^%w]",""):gsub("%d+$","")
    if n=="icespikes" then n="icespike" end
    if n=="rock" or n=="icespike" or n=="rockpile" then return n end
    if n:find("totem",1,true) or n:find("decor",1,true) or n:find("folder",1,true) or n:find("spawner",1,true) or n:find("hitbox",1,true) or n:find("block",1,true) or n:find("model",1,true) or n:find("mesh",1,true) or n:find("part",1,true) or n:find("stage",1,true) then return nil end
    if n=="rocks" or n=="orerock" or n=="rockore" then return nil end
    local suffix=n:match("^rock([a-z]+)$") or n:match("^([a-z]+)rock$")
    if suffix and #suffix<=40 then return "rock"..suffix end
    return nil
end
function mining.kind(obj)
    if not obj or not (obj:IsA("BasePart") or obj:IsA("Model")) then return nil end
    local id
    local tagged=false
    for _,tag in ipairs(Collection:GetTags(obj)) do
        local block=tag:match("^block:(.+)$")
        local k=block and mining.typeName(block)
        if k then id=k;tagged=true;break end
    end
    id=id or mining.typeName(obj.Name)
    if not id then return nil end
    if tagged then return id end
    -- Sem tag, exige evidencia de recurso (evita rocha decorativa, piso, ferramenta).
    for _,name in ipairs({"Health","HP","CurrentHealth"}) do
        local v=obj:FindFirstChild(name)
        if type(obj:GetAttribute(name))=="number" or (v and (v:IsA("IntValue") or v:IsA("NumberValue"))) then return id end
    end
    if obj:GetAttribute("IsOreRock")==true or obj:GetAttribute("Mineable")==true then return id end
    return nil
end
function mining.remember(id,name)
    if table.find(preferences.mining.order,id) then return end
    if #preferences.mining.order>=180 then return end
    table.insert(preferences.mining.order,id)
    preferences.mining.enabled[id]=false
    preferences.mining.names[id]=tostring(name):sub(1,60)
    mining.changed=true
end
function mining.tool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local name=tool.Name:lower():gsub("[^%w]","")
    return name:find("pickaxe",1,true)~=nil or name:find("mattock",1,true)~=nil or name:find("picareta",1,true)~=nil
end
local function namedOrTagged(obj)
    if mining.isRockMode() then return mining.kind(obj)~=nil end
    if obj:GetAttribute("IsTree")==true or obj:GetAttribute("ChoppableTree")==true or obj:GetAttribute("HarvestableTree")==true then return true end
    for _,t in ipairs(Collection:GetTags(obj)) do if tagSet[t:lower()] then return true end end
    if treeName(obj.Name) then return true end
    if obj:IsA("Model") and not containerName(obj.Name) then
        -- Modelos com nomes numericos/genericos dentro de uma pasta de arvores,
        -- ou com um tronco explicitamente nomeado e estrutura de copa.
        local hasTrunk,hasLeaves=false,false
        for _,child in ipairs(obj:GetChildren()) do
            local n=normalized(child.Name)
            if child:IsA("BasePart") and trunkName(child.Name) then hasTrunk=true end
            if n:find("leaf",1,true) or n:find("leaves",1,true) or n:find("foliage",1,true)
                or n:find("canopy",1,true) or n:find("copa",1,true) then hasLeaves=true end
        end
        if hasTrunk and hasLeaves then return true end
        if obj.Parent and containerName(obj.Parent.Name) and hasTrunk then return true end
    end
    return false
end
function mining.treeSupport(part)
    local node=part
    while node and node~=World do
        if node:IsA("Model") or node:IsA("BasePart") then
            if treeName(node.Name) or node:GetAttribute("IsTree")==true or node:GetAttribute("ChoppableTree")==true or node:GetAttribute("HarvestableTree")==true then return node end
            for _,tag in ipairs(Collection:GetTags(node)) do if tagSet[tag:lower()] then return node end end
        end
        node=node.Parent
    end
    return nil
end
function mining.failRoute(obj)
    if not obj or not obj:IsDescendantOf(World) then return end
    local old=mining.routeFailures[obj]
    local count=old and old.count+1 or 1
    local delay=math.min(300,30*2^math.min(4,count-1))
    mining.routeFailures[obj]={count=count,untilAt=os.clock()+delay}
    return delay
end
local function usableTree(obj)
    if not mining.isRockMode() and not preferences.taskEnabled.trees then return false end
    if not obj or not obj:IsDescendantOf(World) then return false end
    local blocked=mining.routeFailures[obj]
    if blocked and os.clock()<blocked.untilAt then return false end
    if mining.isRockMode() then
        if category=="trees" and (not preferences.taskEnabled.rocks or not table.find(preferences.priority,"rocks")) then return false end
        local id=mining.kind(obj)
        if not id or preferences.mining.enabled[id]~=true or preferences.mining.blacklist[id] or not table.find(preferences.mining.order,id) or obj:FindFirstAncestorWhichIsA("Tool") then return false end
        for _,name in ipairs({"Health","HP","CurrentHealth"}) do
            local v=obj:FindFirstChild(name)
            if v and (v:IsA("NumberValue") or v:IsA("IntValue")) and v.Value<=0 then return false end
        end
    end
    local bushAncestor=obj
    while bushAncestor and bushAncestor~=World do
        local name=normalized(bushAncestor.Name)
        if name:find("redberrybush",1,true) or name:match("^berrybrush%d*$") or name:match("^redberrybrush%d*$") or name:match("^berrybush%d*$") then return false end
        bushAncestor=bushAncestor.Parent
    end
    if obj:GetAttribute("Chopped")==true or obj:GetAttribute("Harvested")==true or obj:GetAttribute("Depleted")==true then
        ignored[obj]=nil
        return false
    end
    if obj:GetAttribute("CanHarvest")==false or obj:GetAttribute("IsMature")==false or obj:GetAttribute("Growing")==true then
        ignored[obj]=nil
        return false
    end
    local hp=obj:GetAttribute("Health")
    local retry=ignored[obj]
    if retry then
        if os.clock()>=retry.untilAt or (typeof(hp)=="number" and typeof(retry.hp)=="number" and hp>retry.hp) then
            ignored[obj]=nil
        else
            return false
        end
    end
    if typeof(hp)=="number" and hp<=0 then ignored[obj]=nil;return false end
    local ancestor=obj
    while ancestor and ancestor~=World do
        if ancestor:IsA("Model") and ancestor:FindFirstChildOfClass("Humanoid") then return false end
        ancestor=ancestor.Parent
    end
    return true
end
function mining.targetPart(p,obj)
    if not p or not p:IsA("BasePart") or not p.CanQuery or not p:IsDescendantOf(World) then return false end
    if p~=obj and not p:IsDescendantOf(obj) then return false end
    local name=p.Name:lower()
    if name:find("ground",1,true) or name:find("floor",1,true) or name:find("soil",1,true) then return false end
    -- Targettable pode descrever apenas uma subpeca, nao todo o recurso.
    -- Conserva a validacao de pertencimento do alvo da V165.
    return true
end
function mining.parts(obj)
    local parts={}
    local function add(p)
        if not mining.targetPart(p,obj) then return end
        local flag=p:FindFirstChild("Targettable")
        local explicit=(flag and flag:IsA("BoolValue") and flag.Value) or p:GetAttribute("Targettable")==true
        local negative=(flag and flag:IsA("BoolValue") and not flag.Value) or p:GetAttribute("Targettable")==false
        local score=(explicit and 10000 or 0)+(p.Transparency<0.98 and 100 or 0)+math.min(20,p.Size.Magnitude)-(negative and 200 or 0)
        parts[#parts+1]={part=p,score=score}
    end
    add(obj)
    for _,p in ipairs(obj:GetDescendants()) do
        if p:IsA("BasePart") then add(p) end
    end
    table.sort(parts,function(a,b) return a.score>b.score end)
    return parts
end
local function trunk(obj)
    if mining.isRockMode() then
        local parts=mining.parts(obj)
        return parts[1] and parts[1].part or nil
    end
    if obj:IsA("BasePart") then return obj end
    if not obj:IsA("Model") then return nil end
    local best, score
    for _,p in ipairs(obj:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency<0.98 then
            local n=p.Name:lower()
            local explicit=trunkName(p.Name)
            local isLeaf=n:find("leaf",1,true) or n:find("leaves",1,true) or n:find("foliage",1,true) or n:find("canopy",1,true)
                or n:find("copa",1,true) or n:find("branch",1,true) or n:find("stump",1,true)
                or n:find("ground",1,true) or n:find("floor",1,true) or n:find("soil",1,true)
                or n:find("root",1,true) or n:find("hitbox",1,true)
            if not isLeaf then
                local v=(explicit and 10000 or 0)+math.min(50,p.Size.Y/math.max(0.1,p.Size.X,p.Size.Z))*10
                if p.Material==Enum.Material.Wood or p.Material==Enum.Material.WoodPlanks then v+=30 end
                if p.CanQuery then v+=10 end
                if p==obj.PrimaryPart then v+=2 end
                if p.CanCollide then v+=3 end
                if not score or v>score then best,score=p,v end
            end
        end
    end
    return best
end
local function surfaceDistance(part,position)
    local q=part.CFrame:PointToObjectSpace(position)
    local half=part.Size*0.5
    local closest=Vector3.new(math.clamp(q.X,-half.X,half.X),math.clamp(q.Y,-half.Y,half.Y),math.clamp(q.Z,-half.Z,half.Z))
    return (q-closest).Magnitude
end
function mining.eye(c,pos)
    local head=c:FindFirstChild("Head")
    local root=c:FindFirstChild("HumanoidRootPart")
    local offset=head and root and math.clamp(head.Position.Y-root.Position.Y,0.5,3) or 1.5
    return pos+Vector3.new(0,offset,0)
end
function mining.reach(c,part,pos)
    return math.min(surfaceDistance(part,pos),surfaceDistance(part,mining.eye(c,pos)))
end
function mining.closest(c,obj,pos)
    local best,distance
    for _,item in ipairs(mining.parts(obj)) do
        local d=mining.reach(c,item.part,pos)
        if not distance or d<distance then best,distance=item.part,d end
    end
    return best,distance or math.huge
end
function mining.samplePoints(part,origin)
    local half=part.Size*0.5
    local eye=part.CFrame:PointToObjectSpace(origin)
    local points={Vector3.zero,Vector3.new(math.clamp(eye.X,-half.X*0.85,half.X*0.85),math.clamp(eye.Y,-half.Y*0.85,half.Y*0.85),math.clamp(eye.Z,-half.Z*0.85,half.Z*0.85))}
    for _,y in ipairs({0,-0.7,0.7}) do
        points[#points+1]=Vector3.new(0,half.Y*y,0)
        for _,xz in ipairs({{0.6,0},{-0.6,0},{0,0.6},{0,-0.6},{0.55,0.55},{-0.55,0.55},{0.55,-0.55},{-0.55,-0.55}}) do
            points[#points+1]=Vector3.new(half.X*xz[1],half.Y*y,half.Z*xz[2])
        end
    end
    return points
end
-- Mantem apenas recursos reconhecidos; atualiza por eventos e revisao parcelada.
mining.rockObjects=setmetatable({}, {__mode="k"})
mining.rockDirty=setmetatable({}, {__mode="k"})
function mining.trackRock(raw)
    if not raw or not raw:IsDescendantOf(World) then return end
    local node=raw
    local found
    for i=1,8 do
        if not node or node==World then break end
        if (node:IsA("Model") or node:IsA("BasePart")) and mining.kind(node) then found=node end
        node=node.Parent
    end
    if found then mining.rockObjects[found]=true end
end
connect(World.DescendantAdded,function(raw)
    if not running then return end
    if raw:IsA("Model") or raw:IsA("BasePart") or raw:IsA("ValueBase") then
        local node=raw
        for i=1,6 do
            if not node or node==World then break end
            if (node:IsA("Model") or node:IsA("BasePart")) and mining.typeName(node.Name) then mining.rockDirty[node]=true end
            node=node.Parent
        end
    end
end)
connect(World.DescendantRemoving,function(raw)
    mining.rockObjects[raw]=nil;mining.rockDirty[raw]=nil
end)
function mining.refreshRockRegistry()
    if mining.rockScanning then return end
    mining.rockScanning=true
    task.spawn(function()
        local ok,err=pcall(function()
            local objects=World:GetDescendants()
            for i,raw in ipairs(objects) do
                if not running then return end
                if (raw:IsA("Model") or raw:IsA("BasePart")) and raw:IsDescendantOf(World) and mining.kind(raw) then
                    mining.trackRock(raw)
                end
                if i%180==0 then task.wait() end
            end
            mining.rockReady=true
            mining.rockScanAt=os.clock()+15
        end)
        mining.rockScanning=false
        if not ok then warn("[Kuro V184] registro pedras:",err);mining.rockScanAt=os.clock()+3 end
    end)
end
function mining.rockList()
    if os.clock()>=(mining.rockScanAt or 0) then mining.refreshRockRegistry() end
    local processed=0
    for raw in pairs(mining.rockDirty) do
        mining.rockDirty[raw]=nil
        mining.trackRock(raw)
        processed+=1
        if processed>=80 then break end
    end
    local list={}
    for raw in pairs(mining.rockObjects) do
        if raw:IsDescendantOf(World) then list[#list+1]=raw else mining.rockObjects[raw]=nil end
    end
    return list
end
function mining.rank(id)
    if preferences.mining.nearestOnly then return 1 end
    return table.find(preferences.mining.order,id) or math.huge
end
local function nearest(c,r)
    local candidates={}
    local seen,recognized={},0
    local objects=mining.isRockMode() and mining.rockList() or World:GetDescendants()
    for _,raw in ipairs(objects) do
        if (raw:IsA("Model") or raw:IsA("BasePart")) and namedOrTagged(raw) then
            local obj=raw
            local ancestor=raw:FindFirstAncestorOfClass("Model")
            if mining.isRockMode() then
                local parent=raw.Parent
                while parent and parent~=World do
                    if parent:IsA("Model") and mining.kind(parent) then obj=parent end
                    parent=parent.Parent
                end
                local id=mining.kind(obj)
                if id then mining.remember(id,obj.Name) end
            elseif raw:IsA("BasePart") and ancestor and not containerName(ancestor.Name) and namedOrTagged(ancestor) then obj=ancestor end
            if not seen[obj] then
                seen[obj]=true
                if obj:IsDescendantOf(World) and not obj:IsDescendantOf(c) then
                    local part=trunk(obj)
                    if part and part:IsDescendantOf(World) then
                        recognized+=1
                        local retry=ignored[obj]
                        -- Mesmo modelo pode receber tronco novo ou crescer sem mudar de ID.
                        if retry and (retry.part~=part or (part.Size-retry.size).Magnitude>0.15) then ignored[obj]=nil end
                        if usableTree(obj) then
                            -- Distancia tridimensional ate a superficie, nao apenas X/Z.
                            -- Nao filtra ilha ou raio: considera todo Workspace replicado.
                            local distance=surfaceDistance(part,r.Position)
                            if mining.isRockMode() then
                                local closest,d=mining.closest(c,obj,r.Position)
                                if closest then part=closest;distance=d end
                            end
                            table.insert(candidates,{obj=obj,part=part,distance=distance,center=(part.Position-r.Position).Magnitude,rock=mining.isRockMode() and mining.kind(obj) or nil})
                        end
                    end
                end
            end
        end
    end
    if mining.changed then mining.changed=false;save();if mining.refresh then mining.refresh() end end
    table.sort(candidates,function(a,b)
        if mining.isRockMode() then
            local ap=mining.rank(a.rock)
            local bp=mining.rank(b.rock)
            if ap~=bp then return ap<bp end
        end
        if a.distance==b.distance then return a.center<b.center end
        return a.distance<b.distance
    end)
    return candidates,recognized
end
local function retryLater(obj,part,seconds)
    if obj and obj:IsDescendantOf(World) and part and part:IsDescendantOf(World) then
        ignored[obj]={untilAt=os.clock()+seconds,hp=obj:GetAttribute("Health"),part=part,size=part.Size}
    end
end
local function equipped(c)
    return c:FindFirstChildOfClass("Tool")
end
-- Distancia ate a superficie, nao ate o centro de um tronco alto/largo.
local function aimPoint(part,r)
    local localPos=part.CFrame:PointToObjectSpace(r.Position)
    local half=part.Size*0.5
    return part.CFrame:PointToWorldSpace(Vector3.new(
        math.clamp(localPos.X,-half.X,half.X),
        math.clamp(localPos.Y,-half.Y+math.min(0.1,half.Y),half.Y-math.min(0.1,half.Y)),
        math.clamp(localPos.Z,-half.Z,half.Z)
    ))
end
-- Alcance de mineracao medido em 3D; exige raio real sem obstaculo.
function mining.visibleFrom(c,obj,part,pos)
    if not obj or not obj:IsDescendantOf(World) then return false end
    local origin=mining.eye(c,pos)
    local params=rayParams(c);params.RespectCanCollide=false
    for _,item in ipairs(mining.parts(obj)) do
        local p=item.part
        if mining.reach(c,p,pos)<=mining.range then
            for _,v in ipairs(mining.samplePoints(p,origin)) do
                local delta=p.CFrame:PointToWorldSpace(v)-origin
                if delta.Magnitude>0.02 then
                    local hit=World:Raycast(origin,delta.Unit*(delta.Magnitude+0.5),params)
                    if hit and mining.targetPart(hit.Instance,obj) and mining.reach(c,hit.Instance,pos)<=mining.range then return true end
                end
            end
        end
    end
    return false
end
-- Verifica geometria real (incluindo malhas de cavernas), sem usar bounding box
-- de toda a parede como se fosse um bloco macico.
function mining.clearSegment(c,h,r,from,to)
    local offset=floorOffset(c,h,r)
    local delta=to-from
    local flat=Vector3.new(delta.X,0,delta.Z)
    if flat.Magnitude<0.25 then return math.abs(delta.Y)<=1.5 end
    if math.abs(delta.Y)>math.max(1.3,flat.Magnitude*0.65) then return false end
    local params=rayParams(c)
    local previous=from.Y-offset
    for j=1,math.max(1,math.ceil(flat.Magnitude/1.2)) do
        local alpha=j/math.max(1,math.ceil(flat.Magnitude/1.2))
        local pos=from:Lerp(to,alpha)
        local hit=World:Raycast(pos+Vector3.new(0,0.6,0),Vector3.new(0,-(offset+2.2),0),params)
        if not hit or hit.Normal.Y<0.55 or math.abs(hit.Position.Y-previous)>1.35 or math.abs(hit.Position.Y-(pos.Y-offset))>1.35 or mining.treeSupport(hit.Instance) then return false end
        previous=hit.Position.Y
    end
    local size=Vector3.new(math.max(1.5,r.Size.X*0.9),math.max(1.8,r.Size.Y*0.8),math.max(1.2,r.Size.Z*0.9))
    return not World:Blockcast(CFrame.new(from+Vector3.new(0,0.45,0)),size,delta,params)
end
function mining.rejectStand(obj,pos)
    if not obj or not pos then return end
    local list=mining.badStands[obj] or {}
    for i=#list,1,-1 do if os.clock()>=list[i].untilAt then table.remove(list,i) end end
    list[#list+1]={pos=pos,untilAt=os.clock()+35}
    if #list>8 then table.remove(list,1) end
    mining.badStands[obj]=list
end
-- Os trilhos sao referencias, nao autorizacao para atravessar uma parede.
function mining.mineModel()
    local node=World
    for _,name in ipairs({"spawnPrefabs","WildIslands","hub","Building","Permenant","Decoration","Random","Mine"}) do
        node=node and node:FindFirstChild(name)
        if not node then return nil end
    end
    return node:IsA("Model") and node or nil
end
function mining.railKey(pos)
    return string.format("%d:%d:%d",math.floor(pos.X*2+0.5),math.floor(pos.Y*2+0.5),math.floor(pos.Z*2+0.5))
end
function mining.railEdge(a,b)
    local x,y=mining.railKey(a),mining.railKey(b)
    if x>y then x,y=y,x end
    return x.."|"..y
end
function mining.railCell(p)
    return math.floor(p.X/10)..":"..math.floor(p.Y/10)..":"..math.floor(p.Z/10)
end
function mining.railNearby(graph,p,radius)
    local result={}
    local n=math.ceil(radius/10)
    local x,y,z=math.floor(p.X/10),math.floor(p.Y/10),math.floor(p.Z/10)
    for dx=-n,n do for dy=-n,n do for dz=-n,n do
        local cell=graph.grid[(x+dx)..":"..(y+dy)..":"..(z+dz)]
        for _,id in ipairs(cell or {}) do
            if (graph.nodes[id]-p).Magnitude<=radius then result[#result+1]=id end
        end
    end end end
    return result
end
function mining.railMap(token,c,h,r)
    local model=mining.mineModel()
    if not model then mining.railGraph=nil;mining.railStatus="trilhos nao carregados";return nil end
    local offset=floorOffset(c,h,r)
    local old=mining.railGraph
    if old and old.model==model and math.abs(old.offset-offset)<0.4 and os.clock()-old.built<45 then return old end
    local graph={model=model,offset=offset,nodes={},grid={},edges={},built=os.clock(),rails=0}
    local params=rayParams(c)
    local seen={}
    for _,rail in ipairs(model:GetDescendants()) do
        if not current(token) or me.Character~=c then return nil end
        if rail:IsA("BasePart") and rail.Name:lower()=="mineprop straight" and rail.CanQuery then
            graph.rails+=1
            local size=rail.Size
            local alongX=size.X>=size.Z
            local half=(alongX and size.X or size.Z)*0.5
            local width=(alongX and size.Z or size.X)*0.5
            local count=math.max(1,math.ceil(half*2/5))
            for i=0,count do
                local at=-half+2*half*i/count
                for _,side in ipairs({0,-width-0.65,width+0.65}) do
                    local localPoint=alongX and Vector3.new(at,size.Y*0.5,side) or Vector3.new(side,size.Y*0.5,at)
                    local pos=rail.CFrame:PointToWorldSpace(localPoint)
                    local hit=World:Raycast(pos+Vector3.new(0,2.2,0),Vector3.new(0,-5,0),params)
                    if hit and hit.Normal.Y>=0.55 and math.abs(hit.Position.Y-pos.Y)<=2.2
                        and not mining.treeSupport(hit.Instance) and not hit.Instance.Name:lower():find("minecart",1,true) then
                        local stand=hit.Position+Vector3.new(0,offset+0.05,0)
                        local key=mining.railKey(stand)
                        local clear=true
                        -- Espaco vertical no centro e nas laterais do corpo.
                        for _,v in ipairs({Vector3.zero,Vector3.new(0.65,0,0),Vector3.new(-0.65,0,0),Vector3.new(0,0,0.65),Vector3.new(0,0,-0.65)}) do
                            if World:Raycast(hit.Position+v+Vector3.new(0,0.3,0),Vector3.new(0,math.max(4,offset+1.4),0),params) then clear=false;break end
                        end
                        if clear and not seen[key] and #graph.nodes<1800 then
                            seen[key]=true
                            local id=#graph.nodes+1;graph.nodes[id]=stand
                            local cell=mining.railCell(stand)
                            graph.grid[cell]=graph.grid[cell] or {};table.insert(graph.grid[cell],id)
                        end
                    end
                end
            end
            if graph.rails%8==0 then task.wait() end
        end
    end
    if not current(token) or me.Character~=c then return nil end
    graph.built=os.clock()
    mining.railGraph=graph
    mining.railStatus=string.format("mapa: %d trilhos / %d pontos",graph.rails,#graph.nodes)
    -- Memoria de sucesso/falha permanece durante a sessao, mas tem validade.
    for key,value in pairs(mining.railGood) do if os.clock()-value>900 then mining.railGood[key]=nil end end
    for key,value in pairs(mining.railBad) do if os.clock()>=value then mining.railBad[key]=nil end end
    return graph
end
function mining.railLink(graph,c,h,r,a,b)
    local key=mining.railEdge(a,b)
    if (mining.railBad[key] or 0)>os.clock() then return false end
    local cached=graph.edges[key]
    if cached and os.clock()-cached.at<12 then return cached.ok end
    local ok=mining.clearSegment(c,h,r,a,b)
    graph.edges[key]={ok=ok,at=os.clock()}
    return ok
end
function mining.railRoute(token,c,h,r,obj,part,candidates,valid)
    local graph=mining.railMap(token,c,h,r)
    if not graph or #graph.nodes==0 or not valid() then return nil end
    local origin=r.Position
    local offset=graph.offset
    local starts=mining.railNearby(graph,origin,12)
    if #starts==0 then return nil end
    local ends={}
    for i=1,math.min(24,#candidates) do
        local target=candidates[i]
        for _,id in ipairs(mining.railNearby(graph,target.stand,10)) do
            ends[id]=ends[id] or {}
            table.insert(ends[id],target.stand)
        end
    end
    if not next(ends) then return nil end
    local dist,prev,done,open={},{},{},{}
    for _,id in ipairs(starts) do
        local node=graph.nodes[id]
        if mining.railLink(graph,c,h,r,origin,node) then
            dist[id]=(node-origin).Magnitude;open[id]=true
        end
    end
    local best,bestEnd,bestCost
    local expanded=0
    -- Dijkstra ponderado: segmentos ja percorridos recebem pequena preferencia.
    while next(open) and expanded<650 do
        if not valid() then return nil end
        local id,cost
        for k in pairs(open) do if not cost or dist[k]<cost then id,cost=k,dist[k] end end
        if bestCost and cost>=bestCost then break end
        open[id]=nil;done[id]=true;expanded+=1
        local pos=graph.nodes[id]
        for _,dest in ipairs(ends[id] or {}) do
            local total=cost+(dest-pos).Magnitude
            if (not bestCost or total<bestCost) and mining.railLink(graph,c,h,r,pos,dest) then
                best,bestEnd,bestCost=id,dest,total
            end
        end
        for _,other in ipairs(mining.railNearby(graph,pos,9)) do
            if other~=id and not done[other] then
                local dest=graph.nodes[other]
                local key=mining.railEdge(pos,dest)
                local learned=mining.railGood[key] and os.clock()-mining.railGood[key]<900
                local total=cost+(dest-pos).Magnitude*(learned and 0.85 or 1)
                if (not dist[other] or total<dist[other]) and mining.railLink(graph,c,h,r,pos,dest) then
                    dist[other]=total;prev[other]=id;open[other]=true
                end
            end
        end
        if expanded%25==0 then task.wait() end
    end
    if not best or not valid() then return nil end
    local chain={}
    while best do table.insert(chain,1,graph.nodes[best]);best=prev[best] end
    chain[#chain+1]=bestEnd
    local points={}
    local from=origin
    for _,pos in ipairs(chain) do
        if (pos-from).Magnitude>0.3 then
            points[#points+1]={Position=pos-Vector3.new(0,offset,0),Action=Enum.PathWaypointAction.Walk,railFrom=from,railTo=pos}
            from=pos
        end
    end
    if #points==0 then return nil end
    -- Mesmo contrato de limpeza do seguidor normal, sem evento de pathfinding.
    local path={railGraph=true,Destroy=function() end}
    mining.railStatus=string.format("mapa: %d pontos | rota: %d trechos",#graph.nodes,#points)
    return path,points
end
-- Caminho curto e direto, evita varrer dezenas de apoios a cada pedra.
function mining.quickStand(c,h,r,obj,part)
    if not part or not part:IsDescendantOf(World) then return nil end
    local offset=floorOffset(c,h,r)
    local from=r.Position
    local flat=Vector3.new(part.Position.X-from.X,0,part.Position.Z-from.Z)
    if flat.Magnitude<0.5 or flat.Magnitude>mining.searchRange then return nil end
    local params=rayParams(c)
    local need=math.clamp(mining.reach(c,part,from)-8,2,18)
    local badList=mining.badStands[obj] or {}
    for _,angle in ipairs({0,25,-25,50,-50}) do
        local direction=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(flat.Unit)
        for _,length in ipairs({need,math.min(18,need+3),math.min(18,need+6)}) do
            local sample=from+direction*math.min(length,flat.Magnitude)
            local hit=World:Raycast(sample+Vector3.new(0,1,0),Vector3.new(0,-(offset+4),0),params)
            if hit and hit.Normal.Y>=0.55 and not mining.treeSupport(hit.Instance) then
                local stand=hit.Position+Vector3.new(0,offset+0.05,0)
                local bad=false
                for _,item in ipairs(badList) do
                    if os.clock()<item.untilAt and (item.pos-stand).Magnitude<2.5 then bad=true;break end
                end
                if not bad and (stand-from).Magnitude>1.3 and mining.reach(c,part,stand)<=mining.range
                    and mining.clearSegment(c,h,r,from,stand) and mining.visibleFrom(c,obj,part,stand) then return hit.Position end
            end
        end
    end
end
function mining.approach(token,c,h,r,obj,part,attempt)
    local quick=mining.quickStand(c,h,r,obj,part)
    if quick and current(token) and me.Character==c and usableTree(obj) then
        return {Destroy=function() end},{{Position=quick,Action=Enum.PathWaypointAction.Walk}}
    end
    local offset=floorOffset(c,h,r)
    local function valid() return current(token) and me.Character==c and h.Health>0 and usableTree(obj) and part:IsDescendantOf(World) end
    local params=rayParams(c)
    local excluded=params.FilterDescendantsInstances
    table.insert(excluded,obj);params.FilterDescendantsInstances=excluded
    local delta=Vector3.new(r.Position.X-part.Position.X,0,r.Position.Z-part.Position.Z)
    local outward=delta.Magnitude>0.1 and delta.Unit or Vector3.xAxis
    local center=part.Position
    local feet=r.Position.Y-offset
    local candidates,seen={},{}
    for _,angle in ipairs({0,30,-30,60,-60,90,-90,135,-135,180}) do
        local dir=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(outward)
        for _,gap in ipairs({8,6,4,2,0}) do
            local base=center+dir*gap
            -- Amostra o piso da mina antes de procurar um nivel acima.
            for _,height in ipairs({feet+2.2,feet+5,center.Y+1,center.Y+5,center.Y-2}) do
                if not valid() then return nil end
                local hit=World:Raycast(Vector3.new(base.X,height,base.Z),Vector3.new(0,-18,0),params)
                if hit and hit.Normal.Y>=0.55 and not mining.treeSupport(hit.Instance) then
                    local stand=hit.Position+Vector3.new(0,offset+0.1,0)
                    local key=string.format("%.1f/%.1f/%.1f",stand.X,stand.Y,stand.Z)
                    if not seen[key] then
                        seen[key]=true
                        local blocked=false
                        for _,bad in ipairs(mining.badStands[obj] or {}) do
                            if os.clock()<bad.untilAt and (bad.pos-stand).Magnitude<2.5 then blocked=true;break end
                        end
                        local clearHead=not World:Raycast(hit.Position+Vector3.new(0,0.2,0),Vector3.new(0,math.max(4,offset+1.5),0),params)
                        if not blocked and clearHead and mining.reach(c,part,stand)<=mining.range
                            and mining.visibleFrom(c,obj,part,stand) then
                            local distance=(stand-r.Position).Magnitude
                            local direct=mining.clearSegment(c,h,r,r.Position,stand)
                            candidates[#candidates+1]={pos=hit.Position,stand=stand,score=distance+math.abs(stand.Y-r.Position.Y)*0.8+(direct and -3 or 0)}
                        end
                    end
                end
            end
        end
    end
    table.sort(candidates,function(a,b) return a.score<b.score end)
    -- Rota curta direta primeiro, depois corredores mapeados, depois pathfinding.
    for i=1,math.min(12,#candidates) do
        local target=candidates[i]
        if (target.stand-r.Position).Magnitude<=18 and mining.clearSegment(c,h,r,r.Position,target.stand) then
            local points={{Position=target.pos,Action=Enum.PathWaypointAction.Walk}}
            return {Destroy=function() end},points
        end
    end
    local mapped,mappedPoints=mining.railRoute(token,c,h,r,obj,part,candidates,valid)
    if mapped then return mapped,mappedPoints end
    -- Tenta caminhos sem salto primeiro. Somente permite salto se nao houver rota normal.
    for _,canJump in ipairs({false,true}) do
        local best,bestPoints,bestCost
        for i=1,math.min(canJump and 5 or 7,#candidates) do
            if not valid() then if best then best:Destroy() end;return nil end
            local target=candidates[i]
            local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=math.max(4,offset+1.5),AgentCanJump=canJump,AgentCanClimb=false,WaypointSpacing=4})
            local ok=pcall(function() path:ComputeAsync(r.Position,target.pos+Vector3.new(0,0.1,0)) end)
            if ok and valid() and path.Status==Enum.PathStatus.Success then
                local points=path:GetWaypoints()
                if #points>0 then
                    local cost=0
                    local previous=r.Position-Vector3.new(0,offset,0)
                    for _,wp in ipairs(points) do
                        cost+=(wp.Position-previous).Magnitude+(wp.Action==Enum.PathWaypointAction.Jump and 12 or 0)
                        previous=wp.Position
                    end
                    if not bestCost or cost<bestCost then
                        if best then best:Destroy() end
                        best,bestPoints,bestCost=path,points,cost
                    else path:Destroy() end
                    if bestCost<=math.max(4,(target.stand-r.Position).Magnitude*1.25) then break end
                else path:Destroy() end
            else path:Destroy() end
        end
        if best then return best,bestPoints end
    end
    return nil
end
local function approach(token,c,h,r,obj,part,attempt,route)
    if mining.isRockMode() and not route then return mining.approach(token,c,h,r,obj,part,attempt) end
    local function valid()
        if route then return route.valid() end
        return current(token) and me.Character==c and usableTree(obj) and part:IsDescendantOf(World)
    end
    local horizontal=Vector3.new(r.Position.X-part.Position.X,0,r.Position.Z-part.Position.Z)
    local outward=horizontal.Magnitude>0.1 and horizontal.Unit or Vector3.new(1,0,0)
    if route and route.front then outward=route.front end
    local p=rayParams(c)
    local excluded=p.FilterDescendantsInstances
    table.insert(excluded,obj)
    p.FilterDescendantsInstances=excluded
    local angles=route and route.front and (attempt==1 and {0,20,-20,35,-35} or {-35,35,-20,20,0})
        or (attempt==1 and {0,45,-45,90,-90,180} or {90,-90,135,-135,180,0,45,-45})
    local offset=floorOffset(c,h,r)
    for _,angle in ipairs(angles) do
        if not valid() then return nil end
        local dir=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(outward)
        local localDir=part.CFrame:VectorToObjectSpace(dir)
        local edge=math.min(part.Size.X/2/math.max(0.0001,math.abs(localDir.X)),part.Size.Z/2/math.max(0.0001,math.abs(localDir.Z)))
        local base=part.Position+dir*(route and route.deliveryDistance or (edge+2.5))
        -- Procura o piso perto da base real do tronco, mesmo em outra altura.
        local lowest=part.Position.Y-part.Size.Y*0.5
        local origin=Vector3.new(base.X,route and (part.Position.Y+3) or math.max(lowest+10,aimPoint(part,r).Y+5),base.Z)
        local hit=World:Raycast(origin,Vector3.new(0,route and -18 or -160,0),p)
        if hit and hit.Normal.Y>=0.45 and (route or not mining.treeSupport(hit.Instance)) then
            local dest=hit.Position+Vector3.new(0,0.1,0)
            local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=math.max(4,offset+1.5),AgentCanJump=true,AgentCanClimb=true,WaypointSpacing=4})
            local ok=pcall(function() path:ComputeAsync(r.Position,dest) end)
            if not valid() then path:Destroy();return nil end
            if ok and path.Status==Enum.PathStatus.Success then
                local waypoints=path:GetWaypoints()
                if #waypoints>0 then return path,waypoints end
            end
            path:Destroy()
        end
    end
    return nil
end
local FINAL_TRIGGER, FINAL_GAP, MAX_FINAL_TP = 5.5, 1.6, 7
local function nearTree(r,part,obj)
    if mining.isRockMode() then
        local c=me.Character
        return c and obj and part:IsDescendantOf(World) and mining.visibleFrom(c,obj,part,r.Position) or false
    end
    return part:IsDescendantOf(World) and (aimPoint(part,r)-r.Position).Magnitude<=FINAL_TRIGGER
end
-- Reavalia a selecao durante o trajeto, sem abandonar um golpe em andamento.
function mining.checkRetarget(token,c,h,r,obj,part)
    local state=mining.retarget
    if not state or state.token~=token or state.obj~=obj then return false end
    if state.changed then return true end
    if os.clock()<state.nextAt or not current(token) or me.Character~=c then return false end
    state.nextAt=os.clock()+(mining.isRockMode() and 1.0 or 0.7)
    -- Durante salto/queda ou travessia sem piso, aguarda apoio real.
    if h.FloorMaterial==Enum.Material.Air then return false end
    if crossing then
        local floor=World:Raycast(r.Position,Vector3.new(0,-(floorOffset(c,h,r)+1.5),0),rayParams(c))
        if not floor or floor.Normal.Y<0.5 then return false end
    end
    if not part:IsDescendantOf(World) or not usableTree(obj) then return false end
    local distance=mining.isRockMode() and mining.reach(c,part,r.Position) or surfaceDistance(part,r.Position)
    local priority=mining.isRockMode() and mining.rank(mining.kind(obj)) or 1
    local candidates=nearest(c,r)
    local checked=0
    for _,entry in ipairs(candidates) do
        if entry.obj~=obj then
            local rank=mining.isRockMode() and mining.rank(entry.rock) or 1
            if rank>priority then break end
            -- Margem pequena para evitar alternancia entre alvos quase empatados.
            if rank<priority or entry.distance+0.75<distance then
                checked+=1
                local candidate=entry.obj
                local target=entry.part
                local reachable=false
                if mining.isRockMode() then
                    reachable=mining.visibleFrom(c,candidate,target,r.Position)
                elseif nearTree(r,target,candidate) then
                    local delta=aimPoint(target,r)-r.Position
                    local hit=delta.Magnitude>0.05 and World:Raycast(r.Position,delta,rayParams(c))
                    reachable=not hit or hit.Instance==target or hit.Instance:IsDescendantOf(candidate)
                end
                if not reachable then
                    if mining.isRockMode() then
                        -- Nao chama ComputeAsync nem busca Dijkstra enquanto anda.
                        if entry.distance+3<distance or rank<priority then
                            reachable=mining.quickStand(c,h,r,candidate,target)~=nil
                        end
                    else
                        local path,points=approach(token,c,h,r,candidate,target,1)
                        reachable=path~=nil and points~=nil and #points>0
                        if path then path:Destroy() end
                    end
                end
                if not current(token) or me.Character~=c or mining.retarget~=state then return false end
                if reachable and usableTree(candidate) and target:IsDescendantOf(World) then
                    local newDistance=mining.isRockMode() and mining.reach(c,target,r.Position) or surfaceDistance(target,r.Position)
                    local oldDistance=part:IsDescendantOf(World) and (mining.isRockMode() and mining.reach(c,part,r.Position) or surfaceDistance(part,r.Position)) or math.huge
                    if rank<priority or newDistance+0.75<oldDistance then
                        state.changed=true
                        state.name=candidate.Name
                        goal=nil;goalCharacter=nil;releaseSprint()
                        h:Move(Vector3.zero,false)
                        say("Novo alvo mais vantajoso: "..candidate.Name)
                        return true
                    end
                end
                if checked>=2 then break end
            end
        end
    end
    return false
end
local function finalApproach(token,c,h,r,obj,part)
    if not current(token) or me.Character~=c or h.Health<=0 or not usableTree(obj)
        or not nearTree(r,part,obj) then return false end
    local delta=Vector3.new(r.Position.X-part.Position.X,0,r.Position.Z-part.Position.Z)
    local outward=delta.Magnitude>0.1 and delta.Unit or Vector3.new(1,0,0)
    local p=rayParams(c)
    local floorRay=rayParams(c)
    local excluded=floorRay.FilterDescendantsInstances
    table.insert(excluded,obj)
    floorRay.FilterDescendantsInstances=excluded
    local offset=floorOffset(c,h,r)
    local overlap=OverlapParams.new()
    overlap.FilterType=Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances=p.FilterDescendantsInstances
    overlap.RespectCanCollide=true
    overlap.MaxParts=20
    for _,angle in ipairs({0,25,-25,50,-50}) do
        local dir=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(outward)
        local localDir=part.CFrame:VectorToObjectSpace(dir)
        local edge=math.min(part.Size.X/2/math.max(0.0001,math.abs(localDir.X)),part.Size.Z/2/math.max(0.0001,math.abs(localDir.Z)))
        local base=part.Position+dir*(edge+FINAL_GAP)
        local origin=Vector3.new(base.X,r.Position.Y+2,base.Z)
        local ground=World:Raycast(origin,Vector3.new(0,-(offset+5),0),floorRay)
        if ground and ground.Normal.Y>=0.6 and not mining.treeSupport(ground.Instance) then
            local dest=Vector3.new(base.X,ground.Position.Y+offset+0.08,base.Z)
            local travel=dest-r.Position
            if travel.Magnitude<=MAX_FINAL_TP and math.abs(travel.Y)<=3 then
                local blocked=travel.Magnitude>0.05 and World:Raycast(r.Position,travel,p)
                local boxSize=Vector3.new(math.max(1.6,r.Size.X),math.max(2,r.Size.Y),math.max(1.2,r.Size.Z))
                local occupied=World:GetPartBoundsInBox(CFrame.new(dest),boxSize,overlap)
                if not blocked and #occupied==0 then
                    if not current(token) or me.Character~=c or not usableTree(obj) then return false end
                    local facing=Vector3.new(part.Position.X-dest.X,0,part.Position.Z-dest.Z)
                    r.CFrame=facing.Magnitude>0.05 and CFrame.lookAt(dest,dest+facing) or CFrame.new(dest)
                    r.AssemblyLinearVelocity=Vector3.zero
                    r.AssemblyAngularVelocity=Vector3.zero
                    -- Reposiciona o apoio no mesmo passo do TP.
                    if platform and platformCharacter==c then
                        supportY=ground.Position.Y-0.12
                        platform.CFrame=CFrame.new(dest.X,supportY-0.25,dest.Z)
                    end
                    return true
                end
            end
        end
    end
    -- Sem espaco seguro: permanece no ponto de caminhada.
    return false
end
local function rotateToward(r,point)
    local d=Vector3.new(point.X-r.Position.X,0,point.Z-r.Position.Z)
    if d.Magnitude>0.05 then
        -- So rotacao: conserva a posicao, nao teleporta.
        r.CFrame=CFrame.lookAt(r.Position,r.Position+d)
    end
end
-- A camera nativa aplica primeira pessoa; apenas a orientacao e sobreposta
-- depois do controlador de camera do Roblox. Ao liberar, nao restaura um
-- CFrame antigo que possa causar salto. CameraMode e restaurado separadamente.
local function releaseAttack(press)
    if not press or heldAttack~=press then return true end
    heldAttack=nil
    if press.tool then
        return pcall(function() press.tool:Deactivate() end)
    end
    if press.release then return pcall(press.release) end
    return pcall(function() vim:SendMouseButtonEvent(press.x,press.y,0,false,game,0) end)
end
-- Durante toda a sessao ARVORES, guarda o estado original da camera.
-- Minimo de 5 studs na caminhada evita permanecer com zoom de primeira pessoa.
local function saveCameraSession()
    if cameraSession then return end
    cameraSession={mode=me.CameraMode,min=me.CameraMinZoomDistance,max=me.CameraMaxZoomDistance}
end
local function setZoom(minimum,maximum)
    -- Ajusta limites em ordem segura, inclusive se o jogo usa limites estreitos.
    me.CameraMinZoomDistance=math.min(me.CameraMinZoomDistance,minimum)
    me.CameraMaxZoomDistance=math.max(me.CameraMaxZoomDistance,maximum)
    me.CameraMinZoomDistance=minimum
    me.CameraMaxZoomDistance=maximum
end
local function travelCamera(firstPerson)
    saveCameraSession()
    mining.viewPhase=firstPerson and "aim" or "travel"
    return pcall(function()
        if firstPerson then
            -- A primeira pessoa e apenas a alternativa de visada.
            mining.releaseCamera()
            setZoom(cameraSession.min,cameraSession.max)
            me.CameraMode=Enum.CameraMode.LockFirstPerson
        else
            local min=math.max(5,cameraSession.min)
            me.CameraMode=Enum.CameraMode.Classic
            setZoom(min,math.max(min,cameraSession.max))
        end
    end)
end
local function restoreCamera()
    mining.viewPhase=nil
    mining.releaseCamera()
    local saved=cameraSession
    cameraSession=nil
    if not saved then return end
    pcall(function()
        setZoom(saved.min,saved.max)
        me.CameraMode=saved.mode
    end)
end
function mining.releaseCamera()
    mining.topCam=nil
    local saved=mining.cameraControl
    mining.cameraControl=nil
    if not saved then return end
    pcall(function()
        if saved.cam.CameraType==Enum.CameraType.Scriptable then
            saved.cam.CameraType=saved.kind
            if saved.subject and saved.subject.Parent then saved.cam.CameraSubject=saved.subject end
        end
    end)
    pcall(function() UIS.MouseBehavior=saved.mouse;UIS.MouseIconEnabled=saved.icon end)
end
stopAim=function()
    mining.releaseCamera()
    aimLock=nil
    releaseAttack(heldAttack)
    reticleColor(Color3.new(1,1,1))
    if active and running then travelCamera() else restoreCamera() end
end
local function beginAim(lock)
    if not current(lock.token) or not usableTree(lock.obj)
        or not nearTree(lock.r,lock.part,lock.obj) then return false end
    -- PEDRAS usa terceira pessoa; ARVORES continua com primeira pessoa.
    local ok=travelCamera(not mining.isRockMode())
    if not ok then warn("[Kuro V184] Modo de camera indisponivel; mantendo mira normal.") end
    aimLock=lock
    return true
end
-- Nunca aceita uma parte qualquer do modelo (piso, copa ou hitbox).
-- A mira usa a face do tronco, acima da base, com limite de inclinacao para baixo.
local MAX_DOWN=math.sin(math.rad(32))
local function aimParams(lock)
    local p=RaycastParams.new()
    p.FilterType=Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances=platform and {lock.c,platform} or {lock.c}
    p.IgnoreWater=true
    return p
end
local function isTrunkHit(hit,lock)
    if not hit then return false end
    local inst=hit.Instance
    if mining.isRockMode() then
        return mining.hit(hit,lock)
    end
    if inst~=lock.part then
        if not inst:IsA("BasePart") or not inst:IsDescendantOf(lock.obj) then return false end
        local n=inst.Name:lower()
        if n:find("ground",1,true) or n:find("floor",1,true) or n:find("soil",1,true)
            or n:find("leaf",1,true) or n:find("leaves",1,true) or n:find("foliage",1,true)
            or n:find("canopy",1,true) or n:find("copa",1,true) or n:find("root",1,true)
            or n:find("stump",1,true) then return false end
        -- Alguns jogos usam MeshPart/Part sem nome de tronco; aceita somente
        -- partes do proprio alvo proximas do tronco e com superficie nao horizontal.
        if not trunkName(inst.Name) and surfaceDistance(lock.part,hit.Position)>2 then return false end
    end
    local foot=lock.r.Position.Y-floorOffset(lock.c,lock.h,lock.r)
    return math.abs(hit.Normal.Y)<0.95 and hit.Position.Y>=foot+0.45
end
local function rayHitsTrunk(origin,direction,lock,p)
    if direction.Magnitude<0.01 then return false end
    local unit=direction.Unit
    if not mining.isRockMode() and unit.Y < -MAX_DOWN then return false end
    local hit=World:Raycast(origin,unit*math.min(30,math.max(12,direction.Magnitude+2)),p)
    return isTrunkHit(hit,lock)
end
-- Mira de mineracao: coordenadas proporcionais ao volume atual, nao ao tamanho inicial.
function mining.hit(hit,lock)
    if not hit or not mining.targetPart(hit.Instance,lock.obj) then return false end
    -- Mesma verificacao para busca de ponto e mira central.
    return mining.reach(lock.c,hit.Instance,lock.r.Position)<=mining.range
end
-- A camera nativa nao deve disputar a orientacao da mira em PEDRAS.
-- Mantem uma posicao externa ao avatar, e volta ao controle original ao sair.
function mining.controlCamera(lock,cam)
    local saved=mining.cameraControl
    if saved and saved.cam~=cam then mining.releaseCamera();saved=nil end
    if not saved then
        local offset=cam.CFrame.Position-lock.r.Position
        local horizontal=Vector3.new(offset.X,0,offset.Z)
        local dir=horizontal.Magnitude>=2 and horizontal.Unit or -lock.r.CFrame.LookVector
        dir=Vector3.new(dir.X,0,dir.Z)
        if dir.Magnitude<0.1 then dir=Vector3.zAxis end
        saved={cam=cam,kind=cam.CameraType,subject=cam.CameraSubject,mouse=UIS.MouseBehavior,icon=UIS.MouseIconEnabled,
            direction=dir.Unit,distance=math.clamp(horizontal.Magnitude,5,9)}
        mining.cameraControl=saved
    end
    if cam.CameraType~=Enum.CameraType.Scriptable then cam.CameraType=Enum.CameraType.Scriptable end
    if me.CameraMode~=Enum.CameraMode.Classic then me.CameraMode=Enum.CameraMode.Classic end
    if UIS.MouseBehavior~=Enum.MouseBehavior.Default then UIS.MouseBehavior=Enum.MouseBehavior.Default end
    return saved
end
function mining.lookAt(cam,origin,target)
    local delta=target-origin
    if delta.Magnitude<=0.02 then return false end
    local up=math.abs(delta.Unit.Y)>0.98 and Vector3.zAxis or Vector3.yAxis
    cam.CFrame=CFrame.lookAt(origin,target,up)
    cam.Focus=CFrame.new(target)
    return true
end
-- Camera de Profundidade V31: orientacao fixa, quase vertical.
-- Durante deslocamento segue o avatar; durante interacao centraliza o ponto
-- de mira para preservar os protocolos existentes de cursor central/F.
-- Nenhum alcance de ataque e aumentado pela distancia da camera.
function mining.topActive(cam)
    return cam~=nil and mining.topCam==cam and cam.CameraType==Enum.CameraType.Scriptable
end
function mining.hasAimCamera()
    return me.CameraMode==Enum.CameraMode.LockFirstPerson or mining.topActive(World.CurrentCamera)
end
function mining.viewRayLength(length)
    return mining.topActive(World.CurrentCamera) and math.max(36,length) or length
end
function mining.topPose(c,r,focus,accept)
    local cam=World.CurrentCamera
    if not running or not cam or not c or not r or not r.Parent or me.Character~=c then return nil end
    local params=rayParams(c);params.RespectCanCollide=true
    local offset=Vector3.new(0,27,2.5)
    for _,factor in ipairs({1,0.75,0.5,0.3}) do
        local origin=focus+offset*factor
        local from=r.Position+Vector3.new(0,1,0)
        local delta=origin-from
        local obstacle=delta.Magnitude>0.1 and World:Raycast(from,delta,params)
        if not obstacle and (not accept or accept(origin)) then
            saveCameraSession()
            mining.controlCamera({r=r},cam)
            mining.topCam=cam
            cam.CFrame=CFrame.lookAt(origin,focus,Vector3.yAxis)
            cam.Focus=CFrame.new(focus)
            UIS.MouseIconEnabled=true
            return cam
        end
    end
end
-- Colheita, replantio, PET e BLOCOS mantem seus validadores individuais.
-- Antes de aceitar vista superior, confirma que o ponto nao esta oculto.
function mining.aimView(c,r,point)
    if not c or not r or not point then return false end
    mining.viewPhase="aim"
    local q=rayParams(c);q.RespectCanCollide=false
    local head=c:FindFirstChild("Head")
    local eye=head and head.Position or r.Position+Vector3.new(0,1.5,0)
    local d=point-eye
    local localHit=d.Magnitude>0.05 and World:Raycast(eye,d.Unit*(d.Magnitude+0.5),q)
    local cam=mining.topPose(c,r,point,function(origin)
        local delta=point-origin
        local hit=World:Raycast(origin,delta.Unit*(delta.Magnitude+0.5),q)
        return hit and ((hit.Position-point).Magnitude<=1.0
            or (localHit and localHit.Instance==hit.Instance))
    end)
    if cam then return true end
    if me.CameraMode~=Enum.CameraMode.LockFirstPerson or mining.cameraControl then
        if not travelCamera(true) then return false end
    end
    cam=World.CurrentCamera
    if not cam then return false end
    local delta=point-cam.CFrame.Position
    if delta.Magnitude<=0.05 then return false end
    local up=math.abs(delta.Unit.Y)>0.96 and Vector3.zAxis or Vector3.yAxis
    cam.CFrame=CFrame.lookAt(cam.CFrame.Position,point,up)
    return true
end
mining.viewBind="KuroUniversalV184Top_"..tostring(me.UserId)
Run:BindToRenderStep(mining.viewBind,Enum.RenderPriority.Camera.Value+1,function()
    if not running then return end
    if not (active or delivering) then
        if mining.viewPhase=="travel" then restoreCamera() end
        return
    end
    if aimLock or mining.viewPhase=="aim" then return end
    local c,h,r=character()
    if not r then restoreCamera();return end
    mining.viewPhase="travel"
    if not mining.topPose(c,r,r.Position) then
        mining.releaseCamera()
        me.CameraMode=Enum.CameraMode.Classic
    end
end)
function mining.aim(lock,cam)
    mining.viewPhase="aim"
    local topParams=aimParams(lock)
    for _,entry in ipairs(mining.parts(lock.obj)) do
        local part=entry.part
        if mining.reach(lock.c,part,lock.r.Position)<=mining.range then
            for _,localPoint in ipairs(mining.samplePoints(part,lock.r.Position+Vector3.new(0,27,2.5))) do
                local point=part.CFrame:PointToWorldSpace(localPoint)
                local top=mining.topPose(lock.c,lock.r,point,function(origin)
                    local delta=point-origin
                    return mining.hit(World:Raycast(origin,delta.Unit*(delta.Magnitude+0.5),topParams),lock)
                end)
                if top then lock.part=part;lock.aimValid=true;return top,point end
            end
        end
    end
    -- Mina coberta/face oculta: recupera a mira externa anterior.
    mining.topCam=nil
    local saved=mining.controlCamera(lock,cam)
    local params=aimParams(lock)
    local parts=mining.parts(lock.obj)
    local focus=mining.eye(lock.c,lock.r.Position)
    local reference=parts[1] and parts[1].part or lock.part
    if not reference or not reference:IsDescendantOf(World) then lock.aimValid=false;return cam end
    local direction=reference.Position-focus
    local horizontal=Vector3.new(direction.X,0,direction.Z)
    local behind=horizontal.Magnitude>0.1 and -horizontal.Unit or saved.direction
    local collision=rayParams(lock.c)
    local origins={}
    -- Procura posicoes externas com corredor de camera livre; nao atravessa paredes.
    for _,angle in ipairs({0,35,-35,75,-75,120,-120,180}) do
        local dir=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(behind)
        local offset=dir*saved.distance+Vector3.new(0,1.2,0)
        local hit=World:Raycast(focus,offset,collision)
        local length=hit and math.max(0,hit.Distance-0.45) or offset.Magnitude
        if length>=3.2 then origins[#origins+1]=focus+offset.Unit*length end
    end
    -- Conserva terceira pessoa mesmo se nao existir uma visada valida.
    local fallback=origins[1]
    if not fallback then
        lock.aimValid=false
        local origin=cam.CFrame.Position
        if (origin-focus).Magnitude>=3.2 and not World:Raycast(focus,origin-focus,collision) then
            mining.lookAt(cam,origin,reference.Position)
        end
        return cam
    end
    for _,origin in ipairs(origins) do
    for i=1,#parts do
        local part=parts[i].part
        if mining.reach(lock.c,part,lock.r.Position)<=mining.range then
            local cf=part.CFrame
            local points=mining.samplePoints(part,origin)
            for _,pos in ipairs(points) do
                local target=cf:PointToWorldSpace(pos)
                local delta=target-origin
                if delta.Magnitude>0.02 then
                    local hit=World:Raycast(origin,delta.Unit*(delta.Magnitude+0.5),params)
                    if hit and mining.hit(hit,lock) then
                        lock.part=part
                        lock.aimValid=true
                        mining.lookAt(cam,origin,target)
                        return cam,target
                    end
                end
            end
        end
    end
    end
    lock.aimValid=false
    -- Continua olhando para o recurso, mas nao autoriza ataque sem visada.
    lock.part=reference
    mining.lookAt(cam,fallback,reference.Position)
    return cam
end
local function aimCamera(lock)
    if not lock or not current(lock.token) or me.Character~=lock.c
        or lock.h.Health<=0 or not usableTree(lock.obj) then return nil end
    local cam=World.CurrentCamera
    if not cam then return nil end
    if mining.isRockMode() then return mining.aim(lock,cam) end
    if not lock.part:IsDescendantOf(World) or (aimPoint(lock.part,lock.r)-lock.r.Position).Magnitude>6 then return nil end
    mining.viewPhase="aim"
    local part=lock.part
    local topParams=aimParams(lock)
    local topPoint=aimPoint(part,lock.r)
    local top=mining.topPose(lock.c,lock.r,topPoint,function(origin)
        local delta=topPoint-origin
        local hit=World:Raycast(origin,delta.Unit*(delta.Magnitude+0.5),topParams)
        return isTrunkHit(hit,lock) and (hit.Position-lock.r.Position).Magnitude<=6
    end)
    if top then lock.aimValid=true;return top,topPoint end
    -- A copa pode ocultar o tronco: conserva a mira original como fallback.
    if mining.cameraControl or me.CameraMode~=Enum.CameraMode.LockFirstPerson then
        if not travelCamera(true) then return nil end
    end
    cam=World.CurrentCamera
    if not cam then return nil end
    local origin=cam.CFrame.Position
    local cf=part.CFrame
    local half=part.Size*0.5
    local eye=cf:PointToObjectSpace(origin)
    local foot=lock.r.Position.Y-floorOffset(lock.c,lock.h,lock.r)
    local minimum=-half.Y*0.85
    local maximum=half.Y*0.85
    local y=math.clamp(eye.Y,minimum,maximum)
    local p=aimParams(lock)
    -- Procura pontos internos e visiveis do tronco, nunca mira na base.
    -- Para malhas irregulares, testa alturas e pequenas variacoes laterais.
    local candidates={
        Vector3.new(0,y,0),
        Vector3.new(0,math.clamp(y+0.7,minimum,maximum),0),
        Vector3.new(0,math.clamp(y-0.35,minimum,maximum),0),
        Vector3.new(0,half.Y*0.45,0),
        Vector3.new(0,0,0),
        Vector3.new(0,-half.Y*0.45,0),
        Vector3.new(0,half.Y*0.75,0),
        Vector3.new(half.X*0.25,y,0),
        Vector3.new(-half.X*0.25,y,0),
        Vector3.new(0,y,half.Z*0.25),
        Vector3.new(0,y,-half.Z*0.25),
    }
    local point
    for _,localPoint in ipairs(candidates) do
        local target=cf:PointToWorldSpace(localPoint)
        if (mining.isRockMode() or target.Y>=foot+0.45) and rayHitsTrunk(origin,target-origin,lock,p) then
            point=target;break
        end
    end
    if not point then
        -- Sem ponto valido: olha horizontalmente para o tronco, sem clicar.
        local horizontal=Vector3.new(part.Position.X-origin.X,0,part.Position.Z-origin.Z)
        if horizontal.Magnitude>0.05 then cam.CFrame=CFrame.lookAt(origin,origin+horizontal) end
        lock.aimValid=false
        return cam
    end
    cam.CFrame=CFrame.lookAt(origin,point)
    lock.aimValid=true
    return cam,point
end
local function centerHitsTree(cam,lock)
    if not lock then return false end
    local size=cam.ViewportSize
    if size.X<=0 or size.Y<=0 then return false end
    local ray=cam:ViewportPointToRay(size.X*0.5,size.Y*0.5)
    if mining.isRockMode() then
        if not lock.aimValid then return false end
        -- O comprimento do raio da camera nao altera o alcance de ataque.
        local length=math.max(30,(ray.Origin-lock.r.Position).Magnitude+mining.range+4)
        return mining.hit(World:Raycast(ray.Origin,ray.Direction*length,aimParams(lock)),lock)
    end
    if mining.topActive(cam) then
        local hit=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(12),aimParams(lock))
        return lock.aimValid and isTrunkHit(hit,lock) and (hit.Position-lock.r.Position).Magnitude<=6
    end
    return rayHitsTrunk(ray.Origin,ray.Direction*12,lock,aimParams(lock))
end
Run:BindToRenderStep(aimBindName,Enum.RenderPriority.Camera.Value+1,function()
    if not aimLock then return end
    local cam=aimCamera(aimLock)
    if not cam then stopAim();return end
    local aligned=centerHitsTree(cam,aimLock)
    reticleColor(aligned and Color3.fromRGB(70,255,145) or Color3.fromRGB(255,95,95))
end)
-- Em terceira pessoa, mouse1click/press e Activate podem depender do cursor real.
function mining.moveCursor(x,y)
    if vim then
        local ok=pcall(function() vim:SendMouseMoveEvent(x,y,game) end)
        if ok then return true end
    end
    if type(mousemoveabs)=="function" then return pcall(mousemoveabs,x,y) end
    return false
end
local function cutOnce(token,c,r,part,tool)
    if not mining.isRockMode() and not preferences.taskEnabled.trees then return false,"corte OFF" end
    if mining.isRockMode() and (not mining.tool(tool) or not aimLock or not usableTree(aimLock.obj)) then return false,"mineracao OFF" end
    if not current(token) or me.Character~=c or tool.Parent~=c then return false,"cancelado" end
    if mining.isRockMode() then
        local currentPart=trunk(aimLock.obj)
        if not currentPart then return false,"mira indisponivel" end
        part=currentPart
        if not aimLock.part or not mining.targetPart(aimLock.part,aimLock.obj) then aimLock.part=part end
    elseif not part.Parent then return false,"cancelado" end
    local point=aimPoint(part,r)
    if not mining.isRockMode() and (point-r.Position).Magnitude>6 then return false,"longe do tronco" end
    rotateToward(r,part.Position)
    local cam=aimCamera(aimLock)
    if not cam then return false,"mira indisponivel" end
    if not centerHitsTree(cam,aimLock) then
        if mining.isRockMode() then
            local size=cam.ViewportSize
            local ray=cam:ViewportPointToRay(size.X*0.5,size.Y*0.5)
            local hit=World:Raycast(ray.Origin,ray.Direction*30,aimParams(aimLock))
            mining.lastAimDetail=hit and (" | raio: "..hit.Instance.Name) or " | raio: sem hit"
        end
        return false,"mira fora do alvo"
    end
    mining.lastAimDetail=nil
    local selected=preferences.method
    local function activateTool(reason)
        if not tool.Enabled then return false,"ferramenta desativada" end
        if tool.RequiresHandle and not tool:FindFirstChild("Handle") then
            return false,"TOOL sem Handle"
        end
        local lock=aimLock
        Run.RenderStepped:Wait()
        if not current(token) or me.Character~=c or tool.Parent~=c
            or not lock or aimLock~=lock or not usableTree(lock.obj) then return false,"cancelado" end
        local aimed=aimCamera(lock)
        if not aimed or not centerHitsTree(aimed,lock) then return false,"mira fora do alvo" end
        if mining.isRockMode() or mining.topActive(aimed) then
            local size=aimed.ViewportSize
            -- Activate tambem pode usar Mouse.Target; sincroniza quando disponivel.
            mining.moveCursor(math.floor(size.X*0.5+0.5),math.floor(size.Y*0.5+0.5))
            Run.RenderStepped:Wait()
            if not current(token) or me.Character~=c or tool.Parent~=c or aimLock~=lock or not usableTree(lock.obj) then return false,"cancelado" end
            aimed=aimCamera(lock)
            if not aimed or not centerHitsTree(aimed,lock) then return false,"mira fora do alvo" end
        end
        if preferences.method~=selected then return false,"modo alterado" end
        if not tool.Enabled then return false,"ferramenta desativada" end
        local fired,actionAnimation=false,false
        local observer=tool.Activated:Connect(function() fired=true end)
        local humanoid=c:FindFirstChildOfClass("Humanoid")
        local animator=humanoid and humanoid:FindFirstChildOfClass("Animator")
        local animationObserver
        if animator then
            animationObserver=animator.AnimationPlayed:Connect(function(track)
                if track.Priority.Value>=Enum.AnimationPriority.Action.Value then actionAnimation=true end
            end)
        end
        local function disconnectObservers()
            observer:Disconnect()
            if animationObserver then animationObserver:Disconnect() end
        end
        local press={tool=tool}
        heldAttack=press
        local ok=pcall(function() tool:Activate() end)
        if not ok then
            disconnectObservers();releaseAttack(press)
            return false,"Activate falhou","noevent"
        end
        -- Da tempo ao evento e a ferramentas que usam pressionamento.
        local untilAt=os.clock()+TOOL_HOLD
        repeat
            Run.Heartbeat:Wait()
        until os.clock()>=untilAt or not current(token) or heldAttack~=press or tool.Parent~=c or not usableTree(lock.obj) or preferences.method~=selected
        local released=releaseAttack(press)
        if current(token) and tool.Parent==c and usableTree(lock.obj) and preferences.method=="tool" then
            local observeUntil=os.clock()+0.15
            repeat Run.Heartbeat:Wait() until os.clock()>=observeUntil or not current(token) or tool.Parent~=c or not usableTree(lock.obj)
        end
        disconnectObservers()
        if not released then return false,"Deactivate falhou" end
        if not fired then return false,"TOOL sem evento","noevent",actionAnimation end
        return true,reason.." evento OK","event",actionAnimation
    end
    if selected=="tool" then return activateTool("Activate") end
    if selected=="click" and not vim then return false,"VIRTUAL INPUT indisponivel" end
    if selected=="mouseclick" and type(mouse1click)~="function" then
        return false,"mouse1click indisponivel"
    end
    if selected=="mousehold" and (type(mouse1press)~="function" or type(mouse1release)~="function") then
        return false,"mouse1press/release indisponivel"
    end
    local size=cam.ViewportSize
    if size.X<=0 or size.Y<=0 then return false,"viewport indisponivel" end
    local xPos,yPos=math.floor(size.X*0.5+0.5),math.floor(size.Y*0.5+0.5)
    if mining.isRockMode() or mining.topActive(cam) then
        if not mining.moveCursor(xPos,yPos) then return false,"movimento virtual falhou" end
    elseif selected=="click" and me.CameraMode~=Enum.CameraMode.LockFirstPerson then
        local moved=pcall(function() vim:SendMouseMoveEvent(xPos,yPos,game) end)
        if not moved then return false,"movimento virtual falhou" end
    end
    local lock=aimLock
    Run.RenderStepped:Wait()
    if not current(token) or me.Character~=c or tool.Parent~=c or aimLock~=lock or not lock
        or not usableTree(lock.obj) then return false,"cancelado" end
    cam=aimCamera(lock)
    if not cam or not centerHitsTree(cam,lock) then return false,"mira fora do alvo" end
    if preferences.method~=selected then return false,"modo alterado" end
    if (mining.isRockMode() or mining.topActive(cam)) and (selected=="mouseclick" or selected=="mousehold") then
        -- Estes metodos clicam na posicao do cursor, nao em coordenadas explicitas.
        local pos=UIS:GetMouseLocation()
        local ray=cam:ViewportPointToRay(pos.X,pos.Y)
        local length=math.max(30,(ray.Origin-lock.r.Position).Magnitude+mining.range+4)
        local hit=World:Raycast(ray.Origin,ray.Direction*length,aimParams(lock))
        if mining.isRockMode() then
            if not mining.hit(hit,lock) then return false,"mira fora do alvo" end
        elseif not isTrunkHit(hit,lock) or (hit.Position-lock.r.Position).Magnitude>6 then
            return false,"mira fora do alvo"
        end
    end
    if selected=="mouseclick" then
        local ok=pcall(mouse1click)
        return ok,ok and "mouse1click enviado" or "mouse1click falhou"
    end
    local press
    local down
    if selected=="mousehold" then
        press={release=mouse1release}
        heldAttack=press
        down=pcall(mouse1press)
    else
        press={x=xPos,y=yPos}
        heldAttack=press
        down=pcall(function() vim:SendMouseButtonEvent(xPos,yPos,0,true,game,0) end)
    end
    if not down then
        releaseAttack(press)
        return false,methodLabels[selected].." falhou"
    end
    local untilAt=os.clock()+CLICK_HOLD
    repeat Run.Heartbeat:Wait() until os.clock()>=untilAt or not current(token)
        or heldAttack~=press or preferences.method~=selected or tool.Parent~=c or not usableTree(lock.obj)
    local up=releaseAttack(press)
    return up,up and (methodLabels[selected].." enviado") or "soltar clique falhou"
end
-- Seguidor exclusivo das pedras: avanca pelo corredor, nao tenta escalar paredes.
function mining.walk(token,c,h,r,obj,part,path,points,route)
    local offset=floorOffset(c,h,r)
    local index=1
    local blocked=false
    local connection=path.Blocked and path.Blocked:Connect(function(i) if i>=index then blocked=true end end)
    local function owns() return current(token) and me.Character==c and h.Health>0 end
    local function valid()
        return owns() and usableTree(obj) and part:IsDescendantOf(World)
            and (not route or route.valid())
            and not (not route and mining.checkRetarget(token,c,h,r,obj,part))
    end
    local function arrived()
        if route then return route.arrived() end
        return nearTree(r,part,obj)
    end
    local endpoint=points[#points] and points[#points].Position+Vector3.new(0,offset,0)
    local failed=false
    local reason="rota interrompida"
    local failedEdge
    local ok,result=pcall(function()
        releaseSprint()
        while index<=#points do
            if not valid() then return false end
            if arrived() then return true end
            if blocked then failed=true;reason="rota bloqueada";return false end
            local wp=points[index]
            local jump=wp.Action==Enum.PathWaypointAction.Jump
            -- Pula waypoints intermediarios apenas se corpo e piso passarem livremente.
            if not jump and not path.railGraph then
                for j=math.min(#points,index+3),index+1,-1 do
                    local canSkip=true
                    for k=index,j do if points[k].Action==Enum.PathWaypointAction.Jump then canSkip=false;break end end
                    if canSkip and mining.clearSegment(c,h,r,r.Position,points[j].Position+Vector3.new(0,offset,0)) then
                        index=j;wp=points[j];break
                    end
                end
            end
            if path.railGraph then
                failedEdge=mining.railEdge(wp.railFrom,wp.railTo)
                if not mining.clearSegment(c,h,r,r.Position,wp.railTo) then failed=true;reason="corredor mudou";return false end
            end
            goalCharacter=c;goal=wp.Position
            local began=os.clock()
            local best=math.huge
            local progressAt=began
            local jumped=false
            local wallAt
            repeat
                if not valid() then return false end
                if arrived() then return true end
                if blocked then failed=true;reason="rota bloqueada";return false end
                local foot=r.Position-Vector3.new(0,offset,0)
                local diff=wp.Position-foot
                local flat=Vector3.new(diff.X,0,diff.Z)
                local distance=flat.Magnitude+math.abs(diff.Y)*0.5
                routeDescending=diff.Y< -1.25
                if flat.Magnitude<=1.25 and math.abs(diff.Y)<=1.8 then break end
                -- Antecipa a curva apenas quando o proximo trecho inteiro esta livre.
                local following=points[index+1]
                if not jump and following and following.Action~=Enum.PathWaypointAction.Jump and flat.Magnitude<=2.5 and math.abs(diff.Y)<=1.0
                    and mining.clearSegment(c,h,r,r.Position,following.Position+Vector3.new(0,offset,0)) then
                    -- Nao registra como percorrido um segmento encurtado.
                    failedEdge=nil;break
                end
                if distance<best-0.25 then best=distance;progressAt=os.clock() end
                local params=rayParams(c)
                if flat.Magnitude>0.25 then
                    local dir=flat.Unit*math.min(2.2,flat.Magnitude)
                    local chest=World:Raycast(r.Position+Vector3.new(0,0.5,0),dir,params)
                    local high=World:Raycast(r.Position+Vector3.new(0,1.8,0),dir,params)
                    if chest and high then
                        wallAt=wallAt or os.clock()
                        if os.clock()-wallAt>0.2 then failed=true;reason="parede alta";return false end
                    else wallAt=nil end
                    -- Um unico salto por waypoint, somente se o caminho pedir e houver espaco.
                    if jump and not jumped and not routeDescending and h.FloorMaterial~=Enum.Material.Air
                        and flat.Magnitude<=3.5 and diff.Y<=4 and not high then
                        local overhead=World:Raycast(r.Position+Vector3.new(0,1,0),Vector3.new(0,3,0),params)
                        if not overhead then
                            jumped=true;h.Jump=true
                            pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
                        end
                    end
                end
                if os.clock()-progressAt>(jumped and 2.2 or 1.25) or os.clock()-began>8 then
                    failed=true;reason="sem progresso";return false
                end
                task.wait(0.035)
            until false
            if path.railGraph and failedEdge then mining.railGood[failedEdge]=os.clock();mining.railBad[failedEdge]=nil;failedEdge=nil end
            index+=1
        end
        return arrived()
    end)
    if connection then connection:Disconnect() end;path:Destroy()
    if owns() then goal=nil;goalCharacter=nil;routeDescending=false;releaseSprint();h:Move(Vector3.zero,false) end
    if failed then
        if failedEdge then mining.railBad[failedEdge]=os.clock()+45;mining.railGood[failedEdge]=nil end
        mining.rejectStand(obj,endpoint);say("PEDRAS: "..reason.." | recalculando por outro lado")
    end
    if not ok then warn("[Kuro V184] rota de pedras:",result);return false end
    return result
end
local function walkPath(token,c,h,r,obj,part,path,waypoints,route)
    if mining.isRockMode() and (not route or route.mining) then
        return mining.walk(token,c,h,r,obj,part,path,waypoints,route)
    end
    local function arrived()
        if route then return route.arrived() end
        return nearTree(r,part,obj)
    end
    goalCharacter=c
    local index=1
    local blocked=false
    routeDescending=false
    local connection=path.Blocked:Connect(function(i)
        if i>=index then blocked=true end
    end)
    local lastJump=-math.huge
    local function valid()
        if route then return route.valid() end
        return current(token) and me.Character==c and h.Health>0 and usableTree(obj) and part:IsDescendantOf(World)
            and not (harvest and harvest.pending(token,c,r))
            and not mining.checkRetarget(token,c,h,r,obj,part)
    end
    local function requestJump(force)
        if os.clock()-lastJump<0.65 then return end
        local state=h:GetState()
        local grounded=h.FloorMaterial~=Enum.Material.Air
        if not grounded and platform and supportY then
            local foot=r.Position.Y-floorOffset(c,h,r)
            grounded=math.abs(foot-supportY)<0.45 and math.abs(r.AssemblyLinearVelocity.Y)<2
        end
        if not grounded or state==Enum.HumanoidStateType.Jumping or state==Enum.HumanoidStateType.Freefall then return end
        if not h:GetStateEnabled(Enum.HumanoidStateType.Jumping) then return end
        lastJump=os.clock()
        h.Jump=true
        pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
    local ok,result=pcall(function()
        for i,wp in ipairs(waypoints) do
            index=i
            if not valid() then return false end
            if arrived() then return true end
            goal=wp.Position
            if not route or route.harvest then setSprint(true) end
            local jump=wp.Action==Enum.PathWaypointAction.Jump
            if jump and wp.Position.Y>=r.Position.Y-floorOffset(c,h,r)-1.25 then requestJump(true) end
            local bestDistance=math.huge
            local progressAt=os.clock()
            local waypointAt=progressAt
            local motionAt=progressAt
            local motionPos=r.Position
            local offset=floorOffset(c,h,r)
            local previous=waypoints[i-1]
            local following=waypoints[i+1]
            repeat
                if not valid() then return false end
                if arrived() then return true end
                if blocked then return false end
                local foot=r.Position-Vector3.new(0,offset,0)
                local diff=wp.Position-foot
                local flat=Vector3.new(diff.X,0,diff.Z)
                local distance=flat.Magnitude+math.abs(diff.Y)*0.6
                routeDescending=diff.Y < -1.25
                goal=wp.Position
                local passed=false
                if previous and not jump and math.abs(diff.Y)<2.4 then
                    local segment=wp.Position-previous.Position
                    local horizontal=Vector3.new(segment.X,0,segment.Z)
                    if horizontal.Magnitude>0.5 then
                        local direction=horizontal.Unit
                        local beyond=-flat:Dot(direction)
                        local lateral=(flat+direction*beyond).Magnitude
                        passed=beyond>=0 and beyond<=3 and lateral<=1.8
                    end
                end
                -- Em descida, usa a direcao seguinte para sair da borda.
                if routeDescending and flat.Magnitude<0.8 and following then
                    local nextDelta=following.Position-foot
                    local nextFlat=Vector3.new(nextDelta.X,0,nextDelta.Z)
                    if nextFlat.Magnitude>0.8 and nextFlat.Magnitude<=6
                        and following.Position.Y<=wp.Position.Y+1 then
                        local direction=nextFlat.Unit*math.min(2,nextFlat.Magnitude)
                        local p=rayParams(c)
                        local wall=World:Raycast(r.Position,direction,p)
                        local head=World:Raycast(r.Position+Vector3.new(0,1,0),direction,p)
                        local landing=World:Raycast(r.Position+direction,Vector3.new(0,-(offset+14),0),p)
                        if not wall and not head and landing and landing.Normal.Y>=0.45
                            and landing.Position.Y<foot.Y-0.5 then
                            goal=Vector3.new(r.Position.X+direction.X,wp.Position.Y,r.Position.Z+direction.Z)
                        end
                    end
                end
                local closeEnough=flat.Magnitude<(route and route.deliveryDistance and not following and 0.35 or (following and not jump and 1.7 or 1.15)) and math.abs(diff.Y)<2.4
                if closeEnough or (passed and not (route and route.deliveryDistance and not following)) then
                    -- Em waypoint de salto, preserva o impulso rumo ao proximo.
                    if jump and not routeDescending then requestJump(true) end
                    break
                end
                if distance<bestDistance-0.25 then
                    bestDistance=distance
                    progressAt=os.clock()
                end
                local stalled=os.clock()-progressAt
                if not route then
                    if (r.Position-motionPos).Magnitude>=0.55 then motionPos=r.Position;motionAt=os.clock() end
                    if os.clock()-motionAt>3 or os.clock()-waypointAt>12 then
                        goal=nil;goalCharacter=nil;h:Move(Vector3.zero,false)
                        return false
                    end
                    if mining.treeSupport((World:Raycast(r.Position,Vector3.new(0,-(offset+1.5),0),rayParams(c)) or {}).Instance) then
                        return false
                    end
                end
                if not routeDescending and (jump or diff.Y>1.2 or stalled>0.5) then
                    if flat.Magnitude>0.25 then
                        local dir=flat.Unit
                        local p=rayParams(c)
                        local low=World:Raycast(foot+Vector3.new(0,0.7,0),dir*math.min(3,flat.Magnitude+0.5),p)
                        local high=World:Raycast(foot+Vector3.new(0,4.5,0),dir*math.min(3,flat.Magnitude+0.5),p)
                        if jump or diff.Y>1.2 or (low and not high) then requestJump(true) end
                    elseif jump or diff.Y>1.2 then requestJump(true) end
                end
                -- Recalcula cedo, mas concede tempo extra para saltar ou aterrissar.
                local airborne=h.FloorMaterial==Enum.Material.Air
                if stalled>((airborne or jump) and 3 or 1.8) then return false end
                task.wait(0.035)
            until false
        end
        return arrived()
    end)
    if not route or route.owns() then routeDescending=false end
    connection:Disconnect()
    path:Destroy()
    if not ok then warn("[Kuro V184] rota:",result);return false end
    return result
end
-- Fallback de travessia: somente caminhada horizontal normal sobre a
-- plataforma existente, sem TP entre ilhas e sem elevar a plataforma no vazio.
local function bridgeDestination(token,c,h,r,obj,part,route)
    local function valid()
        if route then return route.valid() end
        return current(token) and me.Character==c and usableTree(obj)
    end
    if not valid() then return nil,"cancelado" end
    if not platform or not platform.Parent or not supportY then
        keepPlatform()
        if not platform or not supportY then return nil,"sem plataforma" end
    end
    local offset=floorOffset(c,h,r)
    local foot=r.Position.Y-offset
    local p=rayParams(c)
    local groundParams=rayParams(c)
    local excluded=groundParams.FilterDescendantsInstances
    table.insert(excluded,obj)
    groundParams.FilterDescendantsInstances=excluded
    local origin=r.Position
    local horizontal=Vector3.new(part.Position.X-origin.X,0,part.Position.Z-origin.Z)
    local distance=horizontal.Magnitude
    if distance<3 then return nil,"alvo perto" end
    -- Procura pontos de desembarque ANTES do tronco, inclusive a borda da ilha.
    -- Nao exige que o caminho inteiro ate a arvore seja reto.
    local forward=horizontal.Unit
    local side=Vector3.new(-forward.Z,0,forward.X)
    local best,bestScore
    local maxDistance=math.min(distance+4,1200)
    local lastReason="sem piso na altura de travessia"
    for _,lateral in ipairs({0,6,-6,14,-14,25,-25}) do
        local gap=false
        local steps=math.ceil(maxDistance/5)
        for i=1,steps do
            if not valid() then return nil,"cancelado" end
            local along=math.min(maxDistance,i*5)
            local sample=origin+forward*along+side*lateral*math.min(1,along/20)
            local hit=World:Raycast(Vector3.new(sample.X,foot+7,sample.Z),Vector3.new(0,-14,0),groundParams)
            local floorOK=hit and hit.Normal.Y>=0.5 and math.abs(hit.Position.Y-foot)<=4 and (route or not mining.treeSupport(hit.Instance))
            if not floorOK then
                gap=true
            elseif gap then
                local dest=hit.Position+Vector3.new(0,offset,0)
                local travel=Vector3.new(dest.X-origin.X,0,dest.Z-origin.Z)
                local length=travel.Magnitude
                -- Testa a linha em altura de corpo/cabeca; evita atravessar parede.
                local high=World:Raycast(origin+Vector3.new(0,1,0),travel,p)
                local mid=World:Raycast(origin,travel,p)
                if not high and (not mid or mid.Distance>=length-3) then
                    local remaining=Vector3.new(part.Position.X-dest.X,0,part.Position.Z-dest.Z).Magnitude
                    if remaining<distance-2 then
                        local score=length+remaining*1.2+math.abs(hit.Position.Y-foot)*2
                        if not bestScore or score<bestScore then best,bestScore=dest,score end
                    end
                else lastReason="obstaculo na travessia" end
            end
        end
    end
    return best,best and "desembarque encontrado" or lastReason
end
local function walkBridge(token,c,h,r,obj,part,dest,route)
    local function valid()
        if route then return route.valid() end
        return current(token) and me.Character==c and h.Health>0 and usableTree(obj) and part:IsDescendantOf(World)
    end
    local function arrived()
        if route then return route.arrived() end
        return nearTree(r,part,obj)
    end
    if not valid() or not dest or not platform or not supportY then return false end
    crossing=true
    goalCharacter=c;goal=dest
    if not route then releaseSprint() end
    local best=math.huge
    local progressAt=os.clock()
    local lastJump=-math.huge
    local success=false
    local reason="sem progresso"
    say("Travessia: "..obj.Name.." | "..math.floor((dest-r.Position).Magnitude).." studs")
    while valid() and platform and platform.Parent and supportY do
        if not route and harvest and harvest.pending(token,c,r) then break end
        if not route and mining.checkRetarget(token,c,h,r,obj,part) then reason="novo alvo";break end
        local offset=floorOffset(c,h,r)
        local foot=r.Position.Y-offset
        if foot<supportY-1.5 then reason="apoio perdido";break end
        local flat=Vector3.new(dest.X-r.Position.X,0,dest.Z-r.Position.Z)
        local distance=flat.Magnitude
        local p=rayParams(c)
        local ground=World:Raycast(r.Position,Vector3.new(0,-(offset+1.5),0),p)
        if ground and ground.Normal.Y>=0.5 and (arrived() or distance<=2.5) then success=true;break end
        if distance<0.6 then reason="sem piso no desembarque";break end
        if distance<best-0.25 then best=distance;progressAt=os.clock() end
        if os.clock()-progressAt>6 then break end
        local direction=flat.Unit*math.min(2,distance)
        local wall=World:Raycast(r.Position+Vector3.new(0,1,0),direction,p)
        if wall then reason="parede";break end
        local low=World:Raycast(Vector3.new(r.Position.X,foot+0.5,r.Position.Z),direction,p)
        if low and h.FloorMaterial~=Enum.Material.Air and os.clock()-lastJump>0.7 then
            lastJump=os.clock();h.Jump=true
        end
        task.wait(0.05)
    end
    if (route and route.owns()) or (not route and current(token)) then
        crossing=false;goal=nil;goalCharacter=nil;releaseSprint()
        if me.Character==c then h:Move(Vector3.zero,false) end
        say(success and "Desembarque concluido. Calculando rota..." or ("Travessia: "..reason))
    end
    return success
end
local function navigate(token,c,h,r,obj,part,firstPath,firstPoints,bridge)
    if not mining.isRockMode() and bridge and not walkBridge(token,c,h,r,obj,part,bridge) then return false end
    for attempt=1,3 do
        if not current(token) or me.Character~=c or not usableTree(obj) or not part:IsDescendantOf(World)
            or (harvest and harvest.pending(token,c,r)) then if firstPath then firstPath:Destroy() end;return false end
        if mining.checkRetarget(token,c,h,r,obj,part) then if firstPath then firstPath:Destroy() end;return false end
        if nearTree(r,part,obj) then if firstPath then firstPath:Destroy() end;return true end
        goal=nil;goalCharacter=nil;releaseSprint()
        h:Move(Vector3.zero,false)
        say("Rota "..attempt.."/3: "..obj.Name.." | "..math.floor(Vector3.new(part.Position.X-r.Position.X,0,part.Position.Z-r.Position.Z).Magnitude).." studs")
        local path,points
        if attempt==1 and firstPath then path,points=firstPath,firstPoints;firstPath=nil
        else path,points=approach(token,c,h,r,obj,part,attempt) end
        if path then
            if walkPath(token,c,h,r,obj,part,path,points) then return true end
        end
        if not current(token) or me.Character~=c or (mining.retarget and mining.retarget.changed) then return false end
        goal=nil;goalCharacter=nil;releaseSprint()
        h:Move(Vector3.zero,false)
        if attempt<3 then task.wait(0.05) end
    end
    if not mining.isRockMode() and current(token) and usableTree(obj) and part:IsDescendantOf(World) and not (harvest and harvest.pending(token,c,r)) then
        local dest=bridgeDestination(token,c,h,r,obj,part)
        if dest and walkBridge(token,c,h,r,obj,part,dest) then
            if nearTree(r,part,obj) then return true end
            local path,points=approach(token,c,h,r,obj,part,1)
            if path then return walkPath(token,c,h,r,obj,part,path,points) end
        end
    end
    return nearTree(r,part,obj)
end
-- Seleciona o primeiro candidato em ordem de distancia com rota valida.
-- Sem rota normal, tenta travessia sobre plataforma se o caminho for livre.
local function selectReachable(token,c,h,r,candidates)
    local lastFailure
    for i,entry in ipairs(candidates) do
        if not current(token) or me.Character~=c or h.Health<=0 or (harvest and harvest.pending(token,c,r)) then return nil end
        local obj,part=entry.obj,entry.part
        if usableTree(obj) and part:IsDescendantOf(World) then
            say("Verificando "..i.."/"..#candidates..": "..obj.Name.." | "..math.floor(entry.distance).." studs")
            if nearTree(r,part,obj) then
                if mining.isRockMode() then return entry end
                -- Ainda exige linha livre ate a arvore para nao escolher atraves de parede.
                local point=aimPoint(part,r)
                local delta=point-r.Position
                local hit=delta.Magnitude>0.05 and World:Raycast(r.Position,delta,rayParams(c))
                if not hit or hit.Instance==part or hit.Instance==obj or hit.Instance:IsDescendantOf(obj) then
                    return entry
                end
            end
            local path,points=approach(token,c,h,r,obj,part,1)
            if path then return entry,path,points end
            if not current(token) then return nil end
            -- Sem rota: tenta novamente depois, inclusive se a outra ilha se tornar acessivel.
            local bridge,reason
            if not mining.isRockMode() then bridge,reason=bridgeDestination(token,c,h,r,obj,part) else reason="sem caminho livre na mina" end
            if bridge then return entry,nil,nil,bridge end
            lastFailure=obj.Name..": "..tostring(reason)
            mining.failRoute(obj)
        end
    end
    return nil,nil,nil,nil,lastFailure
end
-- Apenas sinais de vida publicamente replicados no alvo/tronco.
local function observedTreeHealth(obj,part)
    for _,instance in ipairs({obj,part}) do
        for _,name in ipairs({"Health","HP","CurrentHealth"}) do
            local value=instance:GetAttribute(name)
            if typeof(value)=="number" then return value,instance,name end
            local child=instance:FindFirstChild(name)
            if child and (child:IsA("NumberValue") or child:IsA("IntValue")) then
                return child.Value,child,"Value"
            end
        end
    end
    return nil,nil,nil
end
-- Modulo em funcao propria para preservar o limite de registradores Luau.
local function createHarvest()
    local api={}
    local lastScan=-math.huge
    local firstScanAt
    local pendingCrop
    local batchToken
    local authorizedWheat=setmetatable({}, {__mode="k"})
    local fastPlant=false
    local successfulLayers={}
    local ignoredCrops=setmetatable({}, {__mode="k"})
    local ignoredPlots={}
    local registered={}
    local berries={}
    api.cows={}
    api.cowCycles={}
    api.cowRuleSeconds=300 -- regra publicada na Wiki Islands/Cow; validar no jogo
    api.cowRetry=setmetatable({}, {__mode="k"})
    local berryRetry=setmetatable({}, {__mode="k"})
    local lastRefresh=-math.huge
    local lastScanWarning=-math.huge
    local counts={known=0,ready=0,waiting=0,eligible=0}
    local plotStates={}
    local matureShapes={}
    local observations={}
    local probeStates={}
    local groupSpacing=8
    local groupHeight=4
    local registryReady=false
    local held
    local aimName="KuroUniversalV184Harvest_"..tostring(me.UserId)
    local aiming=false
    local function norm(text)
        return tostring(text or ""):lower():gsub("[^%w]","")
    end
    -- Perfis apenas de metadados replicados, por PlaceId e especie.
    api.profiles={placeId=game.PlaceId,types={}}
    do
        local old=preferences.cropProfiles
        local n=0
        if type(old)=="table" and old.placeId==game.PlaceId and type(old.types)=="table" then
            for id,p in pairs(old.types) do
                if type(id)=="string" and #id<=80 and id:match("^[%w]+$") and type(p)=="table" and n<128 then
                    local clean={name=type(p.name)=="string" and p.name:sub(1,80) or id,stages={}}
                    if type(p.stages)=="table" then
                        for k,v in pairs(p.stages) do
                            local stage=tonumber(k)
                            if stage and stage>=0 and stage<=100 and stage%1==0 and type(v)=="boolean" then clean.stages[tostring(stage)]=v end
                        end
                    end
                    if type(p.seed)=="string" and #p.seed<=160 then clean.seed=p.seed end
                    clean.harvest=p.harvest==true;clean.replant=p.replant==true
                    api.profiles.types[id]=clean;n+=1
                end
            end
        end
        preferences.cropProfiles=api.profiles
    end
    function api.species(obj)
        if not obj then return nil end
        local n=norm(obj.Name)
        if n=="wheat" or n=="trigo" or n=="wheatcrop" or n=="wheatplant" or n:match("^wheat%d+$") or n:match("^trigo%d+$") or n:match("^wheatlevel%d+$") or n:match("^wheatstage%d+$") or n:match("^trigolevel%d+$") or n:match("^trigostage%d+$") then return "wheat" end
        if api.profiles.types[n] then return n end
    end
    function api.observeCrop(obj)
        if not obj or not obj:IsDescendantOf(World) or obj:FindFirstAncestorWhichIsA("Tool") then return false end
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
        local parent=obj.Parent
        -- Evita aprender arvores, entidades, ferramentas ou objetos sem contexto agricola.
        if not parent or parent.Name~="Blocks" or not parent.Parent or parent.Parent.Parent~=World:FindFirstChild("Islands") then return false end
        local id=norm(obj.Name)
        if #id==0 or #id>80 or id:find("berry",1,true) or id:find("tree",1,true) or id:find("sapling",1,true) then return false end
        id=api.species(obj) or id
        local stage=obj:FindFirstChild("stage")
        if not stage or not (stage:IsA("IntValue") or stage:IsA("NumberValue")) then return false end
        local n=stage.Value
        if n<0 or n>100 or n%1~=0 then return false end
        local phase=obj:FindFirstChild("stage-"..tostring(n))
        local flag=phase and phase:FindFirstChild("Harvestable")
        if not flag or not flag:IsA("BoolValue") then return false end
        local profile=api.profiles.types[id]
        if not profile then
            local count=0;for _ in pairs(api.profiles.types) do count+=1 end
            if count>=128 then return false end
            -- Estrutura de cultura + solo diretamente abaixo; nao basta stage sozinho.
            local part=obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart",true)
            if not part then return false end
            local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={obj}
            local hit=World:Raycast(part.Position+Vector3.new(0,2,0),Vector3.new(0,-10,0),q)
            if not hit or hit.Normal.Y<0.5 or not (hit.Instance.Name=="soil" or Collection:HasTag(hit.Instance,"block:soil")) then return false end
            profile={name=obj.Name,stages={}};api.profiles.types[id]=profile;api.profileDirty=true
        end
        if profile.stages[tostring(n)]~=flag.Value then profile.stages[tostring(n)]=flag.Value;api.profileDirty=true end
        return true
    end
    function api.seedSpecies(tool)
        if not tool or not tool:IsA("Tool") then return nil end
        local display=tool:FindFirstChild("DisplayName")
        for _,name in ipairs({tool.Name,display and display:IsA("StringValue") and display.Value or ""}) do
            local n=norm(name)
            if n=="wheatseed" or n=="wheatseeds" or n=="sementesdetrigo" or n=="sementestrigo" or n=="sementedetrigo" then return "wheat" end
            for id in pairs(api.profiles.types) do
                if n==id.."seed" or n==id.."seeds" or n=="seed"..id or n=="seeds"..id or n=="sementede"..id or n=="sementesde"..id then
                    return id
                end
            end
        end
    end
    function api.hasSpeciesSeed(c,id)
        if id=="wheat" then return true end
        for _,container in ipairs({c,me:FindFirstChildOfClass("Backpack") or false}) do
            if container then
                for _,tool in ipairs(container:GetChildren()) do
                    if api.seedSpecies(tool)==id then
                        local amount=tool:FindFirstChild("Amount")
                        local n=amount and (amount:IsA("IntValue") or amount:IsA("NumberValue")) and amount.Value or tool:GetAttribute("Amount")
                        if type(n)~="number" or n>0 then
                            local p=api.profiles.types[id]
                            if p and p.seed~=tool.Name then p.seed=tool.Name;api.profileDirty=true end
                            return true
                        end
                    end
                end
            end
        end
        return false
    end
    local function wheatName(text)
        local n=norm(text)
        return n=="wheat" or n=="wheatcrop" or n=="wheatplant" or n:match("^wheat%d+$")~=nil
            or n=="trigo" or n:match("^trigo%d+$")~=nil
            or n:match("^wheatlevel%d+$")~=nil or n:match("^wheatstage%d+$")~=nil
            or n:match("^trigolevel%d+$")~=nil or n:match("^trigostage%d+$")~=nil or api.profiles.types[n]~=nil
    end
    local function berryName(text)
        local n=norm(text)
        return n:find("redberrybush",1,true)~=nil or n:match("^redberriesbush%d*$")~=nil
            or n:match("^berrybushred%d*$")~=nil or n:match("^berrybrush%d*$")~=nil
            or n:match("^redberrybrush%d*$")~=nil or n:match("^berrybush%d*$")~=nil
            or n:match("^berrybrushclone%d*$")~=nil or n:match("^berrybushclone%d*$")~=nil
    end
    local function harvestText(text)
        local n=norm(text)
        return n:find("harvest",1,true)~=nil or n:find("colheita",1,true)~=nil
            or n:find("colher",1,true)~=nil
    end
    local function seedName(tool,species)
        if species and species~="wheat" then return api.seedSpecies(tool)==species end
        if not species and api.seedSpecies(tool) then return true end
        local display=tool:FindFirstChild("DisplayName")
        local name=norm(tool.Name)
        local label=display and display:IsA("StringValue") and norm(display.Value) or ""
        return (name:find("wheat",1,true) and name:find("seed",1,true))
            or (label:find("wheat",1,true) and label:find("seed",1,true))
            or (name:find("trigo",1,true) and name:find("semente",1,true))
            or (label:find("trigo",1,true) and label:find("semente",1,true))
    end
    local function axeName(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local name=norm(tool.Name)
        return name:find("axe",1,true)~=nil and not name:find("pickaxe",1,true) and not seedName(tool)
    end
    local function releaseKey()
        local key=held;held=nil
        if key and vim then pcall(function() vim:SendKeyEvent(false,key,false,game) end) end
    end
    function api.cleanup()
        releaseKey()
        if aiming then
            aiming=false
            Run:UnbindFromRenderStep(aimName)
            if not aimLock then
                if active or delivering then travelCamera() else restoreCamera() end
            end
        end
    end
    local function alive(token,c)
        local h=c and c:FindFirstChildOfClass("Humanoid")
        return current(token) and me.Character==c and h and h.Health>0
    end
    local function partOf(obj)
        if obj:IsA("BasePart") then return obj end
        if obj:IsA("Model") then return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart",true) end
        if obj:IsA("Folder") and berryName(obj.Name) then return obj:FindFirstChildWhichIsA("BasePart",true) end
    end
    local function berryPart(obj,r)
        if obj:IsA("BasePart") then return obj end
        local best,score
        for _,p in ipairs(obj:GetDescendants()) do
            if p:IsA("BasePart") and p.CanQuery and p.Transparency<0.95 then
                local n=norm(p.Name)
                local d=surfaceDistance(p,r.Position)
                local value=d+(n:find("hitbox",1,true) and 8 or 0)+(math.max(p.Size.X,p.Size.Y,p.Size.Z)<0.4 and 5 or 0)
                if not score or value<score then best,score=p,value end
            end
        end
        return best or partOf(obj)
    end
    local function namedCrop(part)
        local node=part
        for _=1,5 do
            if not node or node==World then break end
            if (node:IsA("Model") or node:IsA("BasePart")) and wheatName(node.Name) then return node end
            node=node.Parent
        end
    end
    local function textVisible(obj)
        local node=obj
        while node do
            if node:IsA("GuiObject") and not node.Visible then return false end
            if node:IsA("LayerCollector") then return node.Enabled end
            node=node.Parent
        end
        return false
    end
    local function guiSaysHarvest(root,berry,species)
        local wheat,action=false,false
        if not root then return false end
        for _,v in ipairs(root:GetDescendants()) do
            if (v:IsA("TextLabel") or v:IsA("TextButton")) and textVisible(v) then
                local text=v.Text:lower()
                if berry then
                    if berryName(text) then wheat=true end
                elseif species and species~="wheat" then
                    local p=api.profiles.types[species]
                    if norm(text)==species or (p and norm(text)==norm(p.name)) then wheat=true end
                elseif text:match("^%s*wheat%s*$") or text:match("^%s*trigo%s*$") then wheat=true end
                if harvestText(text) and text:match("%[%s*f%s*%]") then action=true end
            end
            if wheat and action then return true end
        end
        return false
    end
    local function plotKey(pos)
        -- Altura da planta muda durante crescimento; usa apenas X/Z.
        return math.floor(pos.X/1.5+0.5)..":"..math.floor(pos.Z/1.5+0.5)
    end
    local function register(instance)
        if instance:FindFirstAncestorWhichIsA("Tool") then return end
        if instance:IsA("Model") and norm(instance.Name)=="cow" and instance.Parent and instance.Parent.Name=="Entities" then
            api.cows[instance]=true
        end
        local function labeled(node)
            if berryName(node.Name) then return true end
            for _,key in ipairs({"DisplayName","ObjectText","ResourceName","ItemName","Type","ResourceType"}) do
                if berryName(node:GetAttribute(key)) then return true end
                local value=node:FindFirstChild(key)
                if value and value:IsA("StringValue") and berryName(value.Value) then return true end
            end
            for _,tag in ipairs(Collection:GetTags(node)) do if berryName(tag) then return true end end
            return false
        end
        local function spatialOwner(node)
            local nearestPart,nearestModel
            while node and node~=World do
                if node:IsA("Folder") and berryName(node.Name) then return node end
                if node:IsA("Model") or node:IsA("BasePart") then
                    if labeled(node) then return node end
                    if node:IsA("BasePart") then nearestPart=nearestPart or node
                    else nearestModel=nearestModel or node end
                end
                node=node.Parent
            end
            if nearestModel then
                local size=nearestModel:GetExtentsSize()
                if math.max(size.X,size.Y,size.Z)<=16 then return nearestModel end
            end
            return nearestPart
        end
        local berry
        if ((instance:IsA("Model") or instance:IsA("BasePart")) and labeled(instance))
            or (instance:IsA("Folder") and berryName(instance.Name)) then
            berry=instance
            local parent=instance.Parent
            while parent and parent~=World do
                if (parent:IsA("Model") and labeled(parent)) or (parent:IsA("Folder") and berryName(parent.Name)) then berry=parent end
                parent=parent.Parent
            end
        elseif instance:IsA("ProximityPrompt") and berryName(instance.ObjectText)
            and instance.KeyboardKeyCode==Enum.KeyCode.F and harvestText(instance.ActionText) then
            berry=spatialOwner(instance.Parent)
        elseif (instance:IsA("TextLabel") or instance:IsA("TextButton")) and berryName(instance.Text) then
            local billboard=instance:FindFirstAncestorWhichIsA("BillboardGui")
            if billboard then berry=spatialOwner(billboard.Adornee or billboard.Parent) end
        elseif instance:IsA("StringValue") and berryName(instance.Value)
            and ({DisplayName=true,ObjectText=true,ResourceName=true,ItemName=true,Type=true,ResourceType=true})[instance.Name] then
            berry=spatialOwner(instance.Parent)
        end
        if berry and (berry:IsA("Model") or berry:IsA("BasePart") or (berry:IsA("Folder") and berryName(berry.Name)))
            and not berry:FindFirstAncestorWhichIsA("Tool") then
            local model=berry:IsA("Model") and berry or berry:FindFirstAncestorOfClass("Model")
            if berry:IsDescendantOf(World) and (not model or not model:FindFirstChildOfClass("Humanoid")) then
                for existing in pairs(berries) do
                    if berry:IsDescendantOf(existing) then return end
                    if existing:IsDescendantOf(berry) then berries[existing]=nil end
                end
                berries[berry]=true
            end
            return
        end
        if (instance:IsA("Model") or instance:IsA("BasePart")) and wheatName(instance.Name) then
            -- Usa a cultura inteira, nao cada peca de trigo do mesmo modelo.
            local parent=instance.Parent
            while parent and parent~=World do
                if parent:IsA("Model") and wheatName(parent.Name) then
                    registered[parent]=true
                    return
                end
                parent=parent.Parent
            end
            registered[instance]=true
        end
    end
    connect(World.DescendantRemoving,function(instance) registered[instance]=nil;berries[instance]=nil;api.cows[instance]=nil end)
    -- Reconhecimento direto, independente das heuristicas de trigo e do registro antigo.
    local function discoverBerry(instance,countRaw)
        local named=berryName(instance.Name)
        if not named and instance:IsA("StringValue") then named=berryName(instance.Value) end
        if not named then return end
        if countRaw then api.berryRaw=(api.berryRaw or 0)+1 end
        local node=instance
        local target
        while node and node~=World do
            if node:IsA("Tool") or node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return end
            if not target then
                if node:IsA("BasePart") then target=node
                elseif node:IsA("Model") then
                    local size=node:GetExtentsSize()
                    if math.max(size.X,size.Y,size.Z)<=24 then target=node end
                elseif node:IsA("Folder") and berryName(node.Name) then
                    local part=node:FindFirstChildWhichIsA("BasePart",true)
                    if part then
                        -- Pastas podem agrupar muitos arbustos: registra cada modelo/parte.
                        local found=false
                        for _,child in ipairs(node:GetChildren()) do
                            if child:IsA("Model") and child:FindFirstChildWhichIsA("BasePart",true)
                                and not child:FindFirstChildOfClass("Humanoid") then
                                local size=child:GetExtentsSize()
                                if math.max(size.X,size.Y,size.Z)<=24 then berries[child]=true;found=true end
                            end
                        end
                        if found then berries[node]=nil else target=part end
                    end
                end
            elseif node:IsA("Model") and berryName(node.Name) then
                local size=node:GetExtentsSize()
                if math.max(size.X,size.Y,size.Z)<=24 then target=node end
            end
            node=node.Parent
        end
        if target and target:IsDescendantOf(World) then
            for existing in pairs(berries) do
                if target:IsDescendantOf(existing) and not existing:IsA("Folder") then return end
                if existing:IsDescendantOf(target) or (existing:IsA("Folder") and target:IsDescendantOf(existing)) then berries[existing]=nil end
            end
            berries[target]=true
        end
    end
    -- Descoberta passiva independente da aba e ON/OFF; sem GetDescendants do Workspace.
    do
        local queue,head,tail={},1,0
        local queued=setmetatable({}, {__mode="k"})
        local regionAt={}
        local playerAt=setmetatable({}, {__mode="k"})
        local knownRegions={}
        local watched,watchIndex={},1
        local watchedSet=setmetatable({}, {__mode="k"})
        local nextRegion,nextSave,nextWatch=0,0,0
        local playerCursor,regionCursor=0,0
        local function enqueue(obj)
            if not obj or queued[obj] or tail-head>=8192 then return end
            tail+=1;queue[tail]=obj;queued[obj]=true
        end
        connect(World.DescendantAdded,enqueue)
        local function process(obj)
            if not obj:IsDescendantOf(World) then return end
            local node=obj
            for _=1,7 do
                if not node or node==World then break end
                if node:IsA("Tool") then break end
                if api.observeCrop(node) then
                    if not watchedSet[node] then watchedSet[node]=true;watched[#watched+1]=node end
                    register(node)
                end
                register(node);discoverBerry(node,false)
                node=node.Parent
            end
        end
        local function query(pos)
            local key=math.floor(pos.X/40)..":"..math.floor(pos.Y/40)..":"..math.floor(pos.Z/40)
            local now=os.clock()
            if (regionAt[key] or -100)+5>now then return end
            if not regionAt[key] and #knownRegions<128 then knownRegions[#knownRegions+1]=pos end
            regionAt[key]=now
            local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances=platform and {platform} or {}
            params.MaxParts=0
            for _,part in ipairs(World:GetPartBoundsInRadius(pos,50,params)) do
                enqueue(part)
            end
        end
        connect(Run.Heartbeat,function()
            if not running then return end
            local now=os.clock()
            if now>=nextRegion and tail-head<1024 then
                nextRegion=now+0.4
                local players=Players:GetPlayers()
                if #players>0 then
                    playerCursor=playerCursor%#players+1
                    local p=players[playerCursor]
                    local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                    if r then
                        local old=playerAt[p]
                        if not old or now-old.at>=5 or (r.Position-old.pos).Magnitude>=20 then
                            playerAt[p]={at=now,pos=r.Position};pcall(query,r.Position)
                        end
                    end
                end
                local _,_,r=character()
                if r then pcall(query,r.Position) end
                if #knownRegions>0 and tail-head<256 then
                    regionCursor=regionCursor%#knownRegions+1
                    local pos=knownRegions[regionCursor]
                    local key=math.floor(pos.X/40)..":"..math.floor(pos.Y/40)..":"..math.floor(pos.Z/40)
                    if now-(regionAt[key] or 0)>=20 then pcall(query,pos) end
                end
            end
            local budget=os.clock()+0.002
            for _=1,32 do
                if head>tail or os.clock()>=budget then break end
                local obj=queue[head];queue[head]=nil;head+=1;queued[obj]=nil
                local ok,err=pcall(process,obj)
                if not ok then api.registryError=tostring(err) end
            end
            if head>tail then head,tail=1,0 end
            if now>=nextWatch then
                nextWatch=now+0.5
                for _=1,16 do
                    if #watched==0 then break end
                    watchIndex=(watchIndex-1)%#watched+1
                    local obj=watched[watchIndex]
                    if not obj:IsDescendantOf(World) then
                        watchedSet[obj]=nil;watched[watchIndex]=watched[#watched];table.remove(watched)
                    else
                        pcall(api.observeCrop,obj);watchIndex+=1
                    end
                    if os.clock()>=budget then break end
                end
            end
            if api.profileDirty and now>=nextSave then
                nextSave=now+5;api.profileDirty=false;save()
            end
        end)
    end
    local function initRegistry()
        -- O registro e mantido pelo worker passivo, nao por varredura global.
        registryReady=true
    end
    function api.summary()
        if category=="rocks" then return "PEDRAS | "..(preferences.mining.nearestOnly and "mais perto" or "prioridade").." | "..(mining.railStatus or "10 studs") end
        if preferences.taskEnabled.cow and not preferences.taskEnabled.berry and not preferences.taskEnabled.wheat and not preferences.taskEnabled.trees then return api.cowStatus or "Vacas: procurando" end
        if preferences.taskEnabled.berry and not preferences.taskEnabled.wheat and not preferences.taskEnabled.trees then
            return "BERRY | nomes: "..tostring(api.berryRaw or 0).." | alvos: "..tostring(counts.berries or 0)
                .."\nPartes: "..tostring(counts.berryPhysical or 0).." | elegiveis: "..tostring(counts.berryEligible or 0)
                .."\n"..(api.berryStatus or "--").." | "..(api.berryLastResult or "")
                ..(api.berryLearningStatus and ("\n"..api.berryLearningStatus) or "")
                ..(api.registryError and ("\nErro: "..api.registryError:sub(1,100)) or "")
        end
        return string.format("Trigo: %d/%d prontos | grupos %d/%d",
            counts.ready,counts.known,counts.readyGroups or 0,counts.groups or 0)
            .." | verificar: "..tostring(counts.probeGroups or 0)
            .."\nCrescendo: "..tostring(counts.growing or 0).." | espera: "..tostring(counts.cooldown or 0)
            .." | pendente: "..tostring(api.pendingCount and api.pendingCount() or 0)
            .."\nNiveis: "..(counts.stageSummary or "--").." | Berry: "..tostring(counts.berryReady or 0).."/"..tostring(counts.berries or 0).." (brush "..tostring(counts.berryBrush or 0)..")".."\nBerry: "..(api.berryLastResult or api.berryStatus or "--")
    end
    local function stageInfo(obj)
        local values={}
        local function add(name,value)
            local n=tonumber(value)
            if n and n%1==0 and n>=0 and n<=10000 then values[norm(name)]=n end
        end
        for name,value in pairs(obj:GetAttributes()) do
            if type(value)=="number" or type(value)=="string" then add(name,value) end
        end
        for _,child in ipairs(obj:GetChildren()) do
            if child:IsA("IntValue") or child:IsA("NumberValue") or child:IsA("StringValue") then add(child.Name,child.Value) end
        end
        for _,key in ipairs({"growthlevel","growthstage","stage","level"}) do
            if values[key]~=nil then
                local maximum=values["max"..key] or values["final"..key]
                if not maximum then
                    if key=="growthlevel" then maximum=values.maxlevel or values.finallevel
                    elseif key=="growthstage" then maximum=values.maxstage or values.finalstage end
                end
                return values[key],key,maximum
            end
        end
        local name=norm(obj.Name)
        local level=name:match("level(%d+)$")
        if level then return tonumber(level),"namelevel",nil end
        local stage=name:match("stage(%d+)$")
        if stage then return tonumber(stage),"namestage",nil end
        return nil,nil,nil
    end
    local function learnMature(entry)
        local changed=false
        local species=api.species(entry.obj) or entry.species or "wheat"
        local profile=api.profiles.types[species]
        if profile then profile.harvest=true;api.profileDirty=true end
        if species~="wheat" then return end
        if entry.shape then
            matureShapes[entry.shape]=true
            local shapes=preferences.harvestStages.shapes
            if not shapes[entry.shape] and #entry.shape<=8192 then
                local n=0
                for _ in pairs(shapes) do n+=1 end
                if n<32 then shapes[entry.shape]=true;changed=true end
            end
        end
        if entry.stage~=nil and entry.stageKey then
            local profile=preferences.harvestStages.levels
            if profile[entry.stageKey]~=entry.stage then
                profile[entry.stageKey]=entry.stage
                changed=true
                warn("[Kuro V184] Nivel de trigo maduro confirmado:",entry.stageKey,entry.stage)
            end
        end
        if changed then save() end
    end
    function api.wheatStage(obj)
        local stage=obj:FindFirstChild("stage")
        if not stage or not (stage:IsA("IntValue") or stage:IsA("NumberValue")) then return nil,nil,nil end
        local n=stage.Value
        if n<0 or n%1~=0 then return nil,nil,nil end
        local phase=obj:FindFirstChild("stage-"..tostring(n))
        local flag=phase and phase:FindFirstChild("Harvestable")
        if flag and flag:IsA("BoolValue") then return flag.Value,n,phase end
        -- O relatorio mostra varias fases coexistindo. Nunca usa o
        -- Harvestable de uma fase diferente para autorizar a fase atual.
        if api.species(obj)~="wheat" then return nil,n,phase end
        local mature=obj:FindFirstChild("stage-3")
        local matureFlag=mature and mature:FindFirstChild("Harvestable")
        if matureFlag and matureFlag:IsA("BoolValue") and matureFlag.Value and n<3 then
            return false,n,phase
        end
        return nil,n,phase
    end
    local function growthInfo(obj)
        local berry=berries[obj]==true or berryName(obj.Name)
        local ready=obj:GetAttribute("CanHarvest")==true or obj:GetAttribute("IsMature")==true
        local growing=obj:GetAttribute("CanHarvest")==false or obj:GetAttribute("IsMature")==false
            or obj:GetAttribute("Growing")==true or obj:GetAttribute("Harvested")==true
        local prompt
        local disabledPrompt=false
        local pieces={}
        local function addPart(part)
            local v=part.Size
            table.insert(pieces,string.format("%s:%.2f,%.2f,%.2f",part.Name,v.X,v.Y,v.Z))
        end
        if obj:IsA("BasePart") then addPart(obj) end
        for _,desc in ipairs(obj:GetDescendants()) do
            if desc:IsA("BasePart") then addPart(desc)
            elseif desc:IsA("ProximityPrompt") and desc.KeyboardKeyCode==Enum.KeyCode.F
                and harvestText(desc.ActionText) then
                if desc.Enabled then prompt=desc;ready=true else disabledPrompt=true end
            elseif desc:IsA("BillboardGui") and desc.Enabled and guiSaysHarvest(desc,berry,api.species(obj)) then ready=true end
        end
        table.sort(pieces)
        -- Prompt desativado pode depender da distancia/mira, nao do crescimento.
        -- Somente atributos explicitos bloqueiam como imaturo.
        local stage,stageKey,maximum=stageInfo(obj)
        if not berry then
            local explicit,currentStage=api.wheatStage(obj)
            if currentStage~=nil then stage=currentStage;stageKey="stage" end
            if explicit~=nil then
                ready=explicit
                growing=not explicit
                if explicit then maximum=stage end
            end
        end
        return ready and not growing,growing,prompt,#pieces>0 and table.concat(pieces,"|") or nil,stage,stageKey,maximum
    end
    function api.berrySignature(obj)
        if not obj or not obj:IsDescendantOf(World) then return nil end
        local pieces={}
        local nodes={obj}
        for _,node in ipairs(obj:GetDescendants()) do table.insert(nodes,node) end
        for _,node in ipairs(nodes) do
            if #pieces>=96 then return nil end
            local fields={node==obj and "ROOT" or node.Name,node.ClassName}
            local function add(key,value)
                if type(value)=="string" or type(value)=="boolean" or type(value)=="number" then
                    table.insert(fields,key.."="..tostring(value))
                end
            end
            if node:IsA("BasePart") then
                add("size",string.format("%.2f,%.2f,%.2f",node.Size.X,node.Size.Y,node.Size.Z))
                add("color",string.format("%.2f,%.2f,%.2f",node.Color.R,node.Color.G,node.Color.B))
                add("transparency",node.Transparency)
                if node:IsA("MeshPart") then add("mesh",node.MeshId);add("texture",node.TextureID) end
            elseif node:IsA("SpecialMesh") then
                add("mesh",node.MeshId);add("texture",node.TextureId);add("scale",tostring(node.Scale));add("vertex",tostring(node.VertexColor))
            elseif node:IsA("Decal") or node:IsA("Texture") then
                add("texture",node.Texture);add("transparency",node.Transparency)
            elseif node:IsA("SurfaceAppearance") then
                add("colorMap",node.ColorMap);add("normalMap",node.NormalMap)
            elseif node:IsA("BoolValue") or node:IsA("IntValue") or node:IsA("StringValue") or node:IsA("NumberValue") then
                local n=norm(node.Name)
                if n:find("berry",1,true) or n:find("fruit",1,true) or n:find("harvest",1,true)
                    or n:find("stage",1,true) or n:find("state",1,true) or n:find("mature",1,true) or n=="growth" then add("value",node.Value) end
            end
            for key,value in pairs(node:GetAttributes()) do
                local n=norm(key)
                if n:find("berry",1,true) or n:find("fruit",1,true) or n:find("harvest",1,true)
                    or n:find("stage",1,true) or n:find("state",1,true) or n:find("mature",1,true)
                    or n=="growth" or n=="depleted" then add(key,value) end
            end
            -- A UI de interacao depende da distancia; nao entra na assinatura.
            if not node:IsA("ProximityPrompt") and not node:IsA("GuiObject") and not node:IsA("LayerCollector") then
                table.sort(fields);table.insert(pieces,table.concat(fields,"|"))
            end
        end
        table.sort(pieces)
        local sig=table.concat(pieces,"\n")
        return #sig<=16000 and sig or nil
    end
    function api.berryLearn(before,after)
        if not before or not after or before==after then
            api.berryLearningStatus="sem mudanca replicada"
            return false
        end
        local learned=preferences.berryLearning
        learned.ripe[before]=true;learned.empty[after]=true
        -- Se o mesmo estado foi observado nos dois casos, nao e discriminante.
        if learned.empty[before] or learned.ripe[after] then
            api.berryLearningStatus="estados ambiguos"
        else api.berryLearningStatus="maturidade aprendida" end
        preferences.berryLearning=validBerryLearning(learned);save()
        return true
    end
    function api.berryUnderCursor(obj)
        local cam=World.CurrentCamera
        local c,h,r=character()
        if not cam or not r or not guiSaysHarvest(me:FindFirstChildOfClass("PlayerGui"),true) then return false end
        local function matches(part)
            return part and part:IsA("BasePart") and (part==obj or part:IsDescendantOf(obj)) and surfaceDistance(part,r.Position)<=5
        end
        local ok,target=pcall(function() return me:GetMouse().Target end)
        if ok and matches(target) then return true end
        local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
        local params=rayParams(c);params.RespectCanCollide=false
        local hit=World:Raycast(ray.Origin,ray.Direction*30,params)
        return hit and matches(hit.Instance) or false
    end
    -- A estrutura real observada: berryBush.stage (IntValue),
    -- berryBush["stage-2"].Harvestable (BoolValue).
    -- A fase atual, e nao a cor da hitbox ou o cronometro, determina a colheita.
    function api.berryStage(obj)
        if not obj or not obj:IsDescendantOf(World) then return false,false,nil,"removido" end
        local stage=obj:FindFirstChild("stage")
        if not stage or not (stage:IsA("IntValue") or stage:IsA("NumberValue")) then
            if norm(obj.Name)=="berrybush" then return true,false,nil,"aguardando stage" end
            return false,false,nil,"sem stage"
        end
        local n=stage.Value
        if n%1~=0 or n<0 then return true,false,n,"stage invalido" end
        local visual=obj:FindFirstChild("stage-"..tostring(n))
        if not visual then return true,false,n,"stage "..n.." | modelo aguardando" end
        local flag=visual:FindFirstChild("Harvestable")
        local ready=flag~=nil and flag:IsA("BoolValue") and flag.Value==true
        return true,ready,n,"stage "..n.." | Harvestable "..(ready and "true" or "false")
    end
    local function berrySignal(obj)
        -- Frutos podem ser pecas vermelhas com nomes genericos (Part/MeshPart).
        -- A cor/visibilidade e sinal para navegar, nao autorizacao para enviar F.
        if not obj or not obj:IsDescendantOf(World) then return false,nil,"removido" end
        local positive,negative=false,false
        local fruitKnown,fruitVisible,redVisible=false,false,false
        local prompt
        local function read(node,key)
            local value=node:GetAttribute(key)
            if value==nil then
                local child=node:FindFirstChild(key)
                if child and (child:IsA("BoolValue") or child:IsA("IntValue") or child:IsA("NumberValue")) then value=child.Value end
            end
            return value
        end
        local function inspect(node)
            for _,key in ipairs({"CanHarvest","ReadyToHarvest","HasBerries","HasFruit","IsMature"}) do
                local value=read(node,key)
                if value==true then positive=true elseif value==false then negative=true end
            end
            for _,key in ipairs({"BerryCount","FruitCount","BerriesCount","RemainingBerries"}) do
                local value=read(node,key)
                if type(value)=="number" then
                    if value>0 then positive=true else negative=true end
                end
            end
        end
        if read(obj,"Harvested")==true or read(obj,"Depleted")==true then return false,nil,"esgotado" end
        if api.berryUnderCursor(obj) then return true,nil,"F Harvest confirmado" end
        local okSig,sig=pcall(api.berrySignature,obj)
        if okSig and sig then
            local learned=preferences.berryLearning
            if learned.ripe[sig] and not learned.empty[sig] then return true,nil,"estado maduro aprendido" end
            if learned.empty[sig] and not learned.ripe[sig] then return false,nil,"estado vazio aprendido" end
        end
        inspect(obj)
        local function fruitPart(part)
            local named=false
            local node=part
            while node and node~=obj do
                local n=norm(node.Name)
                if n:match("^redberry%d*$") or n:match("^berry%d*$") or n:match("^redberries%d*$")
                    or n:match("^berries%d*$") or n:match("^fruit%d*$") or n:match("^fruits%d*$")
                    or n:match("^berryfruit%d*$") then named=true;break end
                node=node.Parent
            end
            local color=part.Color
            local red=color.R>=0.32 and color.R>=color.G*1.35 and color.R>=color.B*1.12
                and color.R-color.G>=0.12
            local shown=part.Transparency<0.9 and part.LocalTransparencyModifier<0.9
            if named then fruitKnown=true;if shown then fruitVisible=true end end
            if red and shown then redVisible=true end
        end
        if obj:IsA("BasePart") then fruitPart(obj) end
        for _,desc in ipairs(obj:GetDescendants()) do
            if desc:IsA("ProximityPrompt") and desc.KeyboardKeyCode==Enum.KeyCode.F
                and harvestText(desc.ActionText) and desc.Enabled then
                prompt=desc
            elseif desc:IsA("BillboardGui") and desc.Enabled and guiSaysHarvest(desc,true) then
                return true,nil,"F Harvest"
            elseif desc:IsA("BasePart") then
                fruitPart(desc)
            end
        end
        if prompt then return true,prompt,"F Harvest" end
        if redVisible then return true,nil,"frutos vermelhos" end
        if fruitVisible then return true,nil,"frutos visiveis" end
        if fruitKnown then return false,nil,"frutos ocultos" end
        if positive and not negative then return true,nil,"atributo de maturidade" end
        -- UI personalizada: aceita apenas texto associado ao alvo sob a mira.
        local cam=World.CurrentCamera
        local c,h,r=character()
        if cam and r and guiSaysHarvest(me:FindFirstChildOfClass("PlayerGui"),true) then
            local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
            local params=rayParams(c);params.RespectCanCollide=false
            local hit=World:Raycast(ray.Origin,ray.Direction*30,params)
            if hit and (hit.Instance==obj or hit.Instance:IsDescendantOf(obj)) and (hit.Position-r.Position).Magnitude<=5 then
                return true,nil,"F Harvest na mira"
            end
        end
        return false,nil,negative and "aguardando maturidade" or "sem sinal de fruto"
    end
    -- Bloqueios por ponto fisico sobrevivem a troca de instancia do arbusto.
    api.berryRejected={}
    api.berryStable={}
    function api.berryLocation(obj)
        local part=partOf(obj)
        return part and plotKey(part.Position) or nil
    end
    function api.berryReject(obj)
        local key=api.berryLocation(obj)
        if not key then return end
        local ok,sig=pcall(api.berrySignature,obj)
        api.berryRejected[key]={signature=ok and sig or nil}
        api.berryStable[key]=nil
    end
    local function berryReady(obj)
        local structured,harvestable,_,status=api.berryStage(obj)
        if structured then
            -- O estado explicito tem precedencia sobre todo aprendizado antigo.
            return harvestable,nil,status
        end
        local ready,prompt,reason=berrySignal(obj)
        local key=api.berryLocation(obj)
        if not key then return false,nil,"sem parte fisica" end
        if not ready then
            api.berryStable[key]=nil
            return false,nil,reason
        end
        -- A opcao real sob o ponteiro pode confirmar um novo estado mesmo
        -- quando o jogo nao replica uma assinatura distinguivel.
        if reason=="F Harvest confirmado" or reason=="F Harvest na mira" then
            api.berryRejected[key]=nil
            return true,prompt,reason
        end
        local ok,sig=pcall(api.berrySignature,obj)
        if not ok then sig=nil end
        local reject=api.berryRejected[key]
        if reject and (not sig or sig==reject.signature) then
            return false,nil,"estado ja verificado sem fruto"
        end
        local seen=api.berryStable[key]
        if not seen or seen.signature~=sig or seen.reason~=reason then
            seen={signature=sig,reason=reason,since=os.clock()}
            api.berryStable[key]=seen
        end
        if os.clock()-seen.since<1.5 then return false,nil,"confirmando maturidade" end
        return true,prompt,reason
    end
    local function cropAvailable(obj,part)
        if not obj or not part or not obj:IsDescendantOf(World) or not part:IsDescendantOf(World) then return false end
        if api.cows[obj] then return true end
        if berries[obj] or berryName(obj.Name) then
            -- Arbusto nao usa fases de crescimento de trigo. A interacao F
            -- continua obrigatoria antes de colher; nunca envia F por nome apenas.
            return obj:GetAttribute("Harvested")~=true and obj:GetAttribute("Depleted")~=true
        end
        return obj:GetAttribute("Harvested")~=true and obj:GetAttribute("CanHarvest")~=false
            and obj:GetAttribute("IsMature")~=false and obj:GetAttribute("Growing")~=true
    end
    function api.petAction(text)
        local n=norm(text)
        return n=="pet" or n=="carinho" or n=="fazercarinho" or n=="acariciar"
    end
    function api.petLabel(text)
        local t=tostring(text):lower()
        return t:match("%[%s*f%s*%]")~=nil and api.petAction((t:gsub("%[%s*f%s*%]","")))
    end
    function api.cowSignal(obj,part,r,diagnostic)
        local direct,hold
        local notes={}
        for _,desc in ipairs(obj:GetDescendants()) do
            if desc:IsA("ProximityPrompt") and desc.KeyboardKeyCode==Enum.KeyCode.F and api.petAction(desc.ActionText) then
                if diagnostic then notes[#notes+1]="Prompt "..desc.Name..": "..tostring(desc.Enabled) end
                if desc.Enabled and desc.HoldDuration<=1.95 then direct="prompt";hold=math.max(0.08,desc.HoldDuration+0.05) end
            elseif (desc:IsA("TextLabel") or desc:IsA("TextButton")) and api.petLabel(desc.Text) then
                local board=desc:FindFirstAncestorWhichIsA("BillboardGui")
                if board then
                    if diagnostic then notes[#notes+1]="Billboard "..desc.Name..": "..tostring(textVisible(desc)) end
                    if not direct and textVisible(desc) then direct="billboard";hold=0.12 end
                end
            end
        end
        local c=me.Character
        local near=r and surfaceDistance(part,r.Position)<=3.5
        local aimed=false
        if c and (near or diagnostic) then
            local cam=World.CurrentCamera
            if cam then
                local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
                local params=rayParams(c);params.RespectCanCollide=false
                local hit=World:Raycast(ray.Origin,ray.Direction*30,params)
                aimed=hit and hit.Instance:IsDescendantOf(obj) or false
            end
            if not aimed then
                local ok,target=pcall(function() return me:GetMouse().Target end)
                aimed=ok and target and target:IsDescendantOf(obj) or false
            end
        end
        local hud=false
        if (near and aimed) or diagnostic then
            local pg=me:FindFirstChildOfClass("PlayerGui")
            if pg then
                for _,desc in ipairs(pg:GetDescendants()) do
                    if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and api.petLabel(desc.Text) then
                        local visible=textVisible(desc)
                        if diagnostic and #notes<8 then notes[#notes+1]="HUD "..desc:GetFullName()..": "..(visible and "visivel" or "oculto") end
                        if visible and near and aimed then hud=true end
                    end
                end
            end
        end
        local source=direct or (hud and "HUD local" or nil)
        return source,hold or (hud and 0.12 or nil),#notes>0 and table.concat(notes," | ") or "nenhum F Pet encontrado",aimed
    end
    function api.cowReady(obj,r)
        if not obj or not obj:IsDescendantOf(World) then return false end
        local flag=obj:FindFirstChild("LastPet")
        local id=obj:FindFirstChild("EntityUUID")
        local part=obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
        if not flag or not flag:IsA("IntValue") or not id or not id:IsA("StringValue") or id.Value=="" or not part or not part:IsA("BasePart") then return false end
        local key=id.Value
        local last=flag.Value
        if last<0 then return false,part,flag,key end
        local now=os.time()
        local ok,serverNow=pcall(function() return World:GetServerTimeNow() end)
        if ok and type(serverNow)=="number" then now=serverNow end
        local remaining=last>0 and math.max(0,last+api.cowRuleSeconds-now) or 0
        local cycle=api.cowCycles[key]
        if cycle then
            if last~=cycle.last or os.clock()>=cycle.retryAt then api.cowCycles[key]=nil
            else remaining=math.max(remaining,cycle.retryAt-os.clock()) end
        end
        if remaining>0 then return false,part,flag,key,nil,remaining end
        -- LastPet e o relogio do servidor sao replicados; nao depende da mira.
        -- O prompt e validado de novo no local, antes de enviar F.
        return true,part,flag,key,"LastPet (regra 300s)",0
    end
    function api.cowBest(r)
        local best,distance
        local total,ready=0,0
        local nextReady
        for obj in pairs(api.cows) do
            if not obj:IsDescendantOf(World) then api.cows[obj]=nil
            else
                total+=1
                local available,part,_,_,source,remaining=api.cowReady(obj,r)
                if remaining and remaining>0 and (not nextReady or remaining<nextReady) then nextReady=remaining end
                if available then
                    ready+=1
                    if preferences.taskEnabled.cow and (api.cowRetry[obj] or 0)<=os.clock() then
                        local d=surfaceDistance(part,r.Position)
                        if not distance or d<distance then
                            distance=d;best={obj=obj,part=part,cow=true,pos=part.Position,cowSource=source}
                        end
                    end
                end
            end
        end
        api.cowStatus="Vacas (Pet): "..ready.."/"..total.." elegiveis por LastPet"..(nextReady and (" | proxima em "..math.ceil(nextReady).."s") or "")
        return best
    end
    local function scan(c,r,allowWheat)
        if not vim or UIS:GetFocusedTextBox() then return nil end
        initRegistry()
        if not firstScanAt then firstScanAt=os.clock() end
        counts={known=0,ready=0,waiting=0,eligible=0}
        local entries={}
        local unfinished={}
        for obj in pairs(registered) do
            if not allowWheat then break end
            if not obj:IsDescendantOf(World) then
                registered[obj]=nil
            else
                local anchor=partOf(obj)
                if anchor then
                    local key=plotKey(anchor.Position)
                    local state=plotStates[key]
                    counts.known+=1
                    local ok,ready,growing,prompt,shape,stage,stageKey,maximum=pcall(growthInfo,obj)
                    if not ok then
                        if os.clock()-lastScanWarning>5 then
                            lastScanWarning=os.clock()
                            warn("[Kuro V184] estado do trigo:",ready)
                        end
                        continue
                    end
                    local species=api.species(obj) or "wheat"
                    local learned=species=="wheat" and stageKey and preferences.harvestStages.levels[stageKey]
                    local finalStage=maximum or learned
                    local stageReady=stage~=nil and finalStage~=nil and stage==finalStage
                    local stageImmature=stage~=nil and ((finalStage~=nil and stage~=finalStage) or (finalStage==nil and stage<=2))
                    local shapeReady=species=="wheat" and shape~=nil and (matureShapes[shape]==true or preferences.harvestStages.shapes[shape]==true) and not growing
                    local knownMature=not growing and (ready or stageReady or (shapeReady and not stageImmature))
                    if stage~=nil then
                        counts.stages=counts.stages or {}
                        local label=tostring(stage).."/"..tostring(finalStage or "?")
                        counts.stages[label]=(counts.stages[label] or 0)+1
                    end
                    if knownMature then counts.ready+=1 end
                    local eligible=cropAvailable(obj,anchor) and not growing and (not stageImmature or ready)
                    if species~="wheat" then
                        -- Sem maturidade explicita ou semente correspondente, apenas aprende.
                        eligible=eligible and api.wheatStage(obj)==true and api.hasSpeciesSeed(c,species)
                        knownMature=eligible
                    end
                    local canProbe=eligible
                    local observation=observations[key]
                    if not observation or observation.stage~=stage or observation.shape~=shape then
                        local initial=not observation and not state and os.clock()-firstScanAt<=8
                        observation={stage=stage,shape=shape,since=os.clock(),initial=initial}
                        observations[key]=observation
                    end
                    -- Uma plantacao existente ao iniciar pode estar madura sem
                    -- sinais a distancia. Permite verificar imediatamente uma vez.
                    -- Mudanca de fase posterior nao recebe essa excecao.
                    -- A janela de 8s serve para descobrir culturas iniciais,
                    -- nao para expirar a visita antes de o worker chegar.
                    local initialProbe=observation.initial and not state and not stageImmature
                        and not probeStates[key]
                    if not knownMature and not initialProbe and os.clock()-observation.since<35 then canProbe=false end
                    if growing or (stageImmature and not ready) then counts.growing=(counts.growing or 0)+1 end
                    local probe=probeStates[key]
                    if probe and os.clock()<probe.nextAt then
                        canProbe=false;eligible=false
                        counts.cooldown=(counts.cooldown or 0)+1
                    end
                    if state then
                        -- Depois de colher/plantar, somente estado positivo que
                        -- mudou ou geometria madura previamente confirmada libera.
                        if growing or not knownMature then state.sawNotReady=true end
                        if shape and state.shape and shape~=state.shape then state.sawChangedShape=true end
                        if state.kind=="replant_pending" then
                            eligible=false;canProbe=false
                            counts.unplanted=(counts.unplanted or 0)+1
                        elseif state.kind=="replanted" then
                            local transitioned=knownMature and state.sawNotReady
                            local regrown=knownMature and state.matureShape and state.sawChangedShape and shape==state.matureShape
                            eligible=eligible and (transitioned or regrown)
                            -- Nunca verifica por simples mudanca de geometria apos replantar.
                            canProbe=eligible and knownMature
                        else
                            eligible=eligible and knownMature
                            canProbe=canProbe and (knownMature or os.clock()-observation.since>=35)
                        end
                    end
                    -- Cooldown de uma planta nao bloqueia as demais do lote iniciado.
                    local free=(ignoredCrops[obj] or 0)<=os.clock() and (ignoredPlots[key] or 0)<=os.clock()
                    eligible=eligible and free
                    canProbe=canProbe and free
                    if eligible then counts.eligible+=1 else counts.waiting+=1 end
                    local item={obj=obj,part=anchor,prompt=prompt,key=key,shape=shape,species=species,
                        ready=ready,mature=knownMature,eligible=eligible,canProbe=canProbe,pos=anchor.Position,
                        stage=stage,stageKey=stageKey,maximum=maximum}
                    table.insert(entries,item)
                    if authorizedWheat[obj] then
                        if growing or (stageImmature and not ready) or (state and (state.kind=="replant_pending" or state.kind=="replanted")) then
                            authorizedWheat[obj]=nil
                        elseif free and cropAvailable(obj,anchor) then
                            table.insert(unfinished,item)
                        end
                    end
                end
            end
        end
        local labels={}
        for label,n in pairs(counts.stages or {}) do table.insert(labels,label.."x"..n) end
        table.sort(labels)
        counts.stageSummary=#labels>0 and table.concat(labels," ") or "nao replicados"
        -- Componentes conectados por proximidade horizontal e nivel do solo.
        -- Plantas ainda crescendo participam do grupo e impedem a partida.
        local buckets={}
        local function cell(x,z) return x..":"..z end
        for i,entry in ipairs(entries) do
            local x,z=math.floor(entry.pos.X/groupSpacing),math.floor(entry.pos.Z/groupSpacing)
            entry.cx,entry.cz=x,z
            local key=cell(x,z)
            buckets[key]=buckets[key] or {}
            table.insert(buckets[key],i)
        end
        local visited={}
        local best,bestScore,bestConfirmed
        counts.groups=0;counts.readyGroups=0;counts.probeGroups=0
        for i=1,#entries do
            if not visited[i] then
                local queue={i}
                visited[i]=true
                local head=1
                local group={}
                local allReady=true
                local allProbe=true
                local nearestEntry,nearestDistance
                while head<=#queue do
                    local entry=entries[queue[head]]
                    head+=1
                    table.insert(group,entry)
                    if not entry.eligible or not entry.mature then allReady=false end
                    if not entry.canProbe then allProbe=false end
                    local distance=(entry.pos-r.Position).Magnitude
                    if not nearestDistance or distance<nearestDistance then nearestEntry,nearestDistance=entry,distance end
                    for x=entry.cx-1,entry.cx+1 do
                        for z=entry.cz-1,entry.cz+1 do
                            for _,j in ipairs(buckets[cell(x,z)] or {}) do
                                if not visited[j] then
                                    local delta=entries[j].pos-entry.pos
                                    if entries[j].species==entry.species and math.abs(delta.Y)<=groupHeight
                                        and Vector3.new(delta.X,0,delta.Z).Magnitude<=groupSpacing then
                                        visited[j]=true;table.insert(queue,j)
                                    end
                                end
                            end
                        end
                    end
                end
                counts.groups+=1
                -- Se o jogo nao replica maturidade longe do personagem,
                -- permite uma visita de verificacao sem colher nada.
                if allReady or allProbe then
                    local chosen=group
                    local nearest,score,confirmed=nil,math.huge,true
                    for _,item in ipairs(chosen) do
                        local d=(item.pos-r.Position).Magnitude
                        if d<score then nearest,score=item,d end
                        if not (item.eligible and item.mature) then confirmed=false end
                    end
                    if confirmed then counts.readyGroups+=1 else counts.probeGroups+=1 end
                    if not bestScore or (confirmed and not bestConfirmed) or (confirmed==bestConfirmed and score<bestScore) then
                        best,bestScore,bestConfirmed=nearest,score,confirmed
                        best.batch=chosen
                        best.needsProbe=not confirmed
                        best.group=group
                    end
                end
            end
        end
        -- Arbustos nao participam dos grupos de trigo nem dos estados de solo.
        -- Apenas instancias que ja passaram pela verificacao integral do lote.
        -- Mudas novas nunca herdam a autorizacao do trigo antigo.
        if #unfinished>0 then
            table.sort(unfinished,function(a,b) return (a.pos-r.Position).Magnitude<(b.pos-r.Position).Magnitude end)
            best=unfinished[1]
            best.batch=unfinished
            best.needsProbe=false
            best.resuming=true
            bestConfirmed=true
            bestScore=(best.pos-r.Position).Magnitude
        end
        local berryBest,berryDistance
        counts.berries=0;counts.berryReady=0;counts.berryBrush=0;counts.berryPhysical=0;counts.berryEligible=0
        api.berryStatus="nao detectado"
        for obj in pairs(berries) do
            if not obj:IsDescendantOf(World) then berries[obj]=nil
            else
                local part=berryPart(obj,r)
                counts.berries+=1
                if part then counts.berryPhysical+=1 end
                if norm(obj.Name):find("berrybrush",1,true) then counts.berryBrush+=1 end
                if cropAvailable(obj,part) and obj:GetAttribute("Depleted")~=true then
                    local ok,ready,prompt,reason=pcall(berryReady,obj)
                    if not ok then api.registryError=tostring(ready);ready=false;prompt=nil;reason="erro" end
                    if reason then counts.berryReason=reason end
                    if ready then counts.berryReady+=1 end
                    if ready and preferences.taskEnabled.berry and (berryRetry[obj] or 0)<=os.clock() then
                        counts.berryEligible+=1
                        local distance=surfaceDistance(part,r.Position)
                        if not berryDistance or distance<berryDistance then
                            berryDistance=distance
                            berryBest={obj=obj,part=part,prompt=prompt,berry=true,pos=part.Position,reason=reason}
                        end

                    end
                end
            end
        end
        if berryBest then
            api.berryStatus=berryBest.obj.Name.." "..math.floor(berryDistance).." studs | "..(berryBest.reason or "pronto")
            if not best or table.find(preferences.priority,"berry")<table.find(preferences.priority,"wheat") then best=berryBest
            else api.berryStatus=api.berryStatus.." | prioridade trigo" end
        elseif not preferences.taskEnabled.berry then
            api.berryStatus="OFF"
        elseif counts.berries>0 then
            api.berryStatus=counts.berryReason or "aguardando frutos/parte ou cooldown"
            if api.berryStatus=="sem sinal de fruto" then api.berryStatus="sem maturidade confirmada; aguardando" end
        end
        local cow=api.cowBest(r)
        if cow then
            local id=best and (best.berry and "berry" or "wheat")
            if not id or table.find(preferences.priority,"cow")<table.find(preferences.priority,id) then best=cow end
        end
        return best
    end
    function api.startup()
        api.berryLastResult=nil;api.registryError=nil
        lastScan=-math.huge
        pendingCrop=nil
        lastRefresh=-math.huge
        api.prioritySeen=preferences.priority
        api.treeCheckAt=0;api.treeBlockedUntil=0;api.treeAvailable=false
    end
    function api.treeUnavailable()
        api.treeBlockedUntil=os.clock()+3
        api.treeCheckAt=0;api.treeAvailable=false
    end
    local function treeBefore(id,c,r)
        if not preferences.taskEnabled.trees then return false end
        if table.find(preferences.priority,"trees")>table.find(preferences.priority,id) then return false end
        if os.clock()<(api.treeBlockedUntil or 0) then return false end
        -- A ausencia de machado nao impede colher Berry.
        local hasAxe=axeName(equipped(c))
        if not hasAxe then
            local bag=me:FindFirstChildOfClass("Backpack")
            if bag then
                for _,tool in ipairs(bag:GetChildren()) do
                    if axeName(tool) then hasAxe=true;break end
                end
            end
        end
        if not hasAxe then return false end
        if os.clock()>=(api.treeCheckAt or 0) then
            local candidates=nearest(c,r)
            api.treeAvailable=#candidates>0
            api.treeCheckAt=os.clock()+1
        end
        return api.treeAvailable==true
    end
    api.treeBefore=treeBefore
    local function cropHasPriority(entry,c,r)
        if not entry then return false end
        local id=entry.cow and "cow" or entry.berry and "berry" or "wheat"
        if not preferences.taskEnabled[id] then return false end
        if entry.cow and not api.cowReady(entry.obj,r) then return false end
        if entry.berry and not berryReady(entry.obj) then return false end
        local rockRank=table.find(preferences.priority,"rocks")
        if mining.mixedAvailable and rockRank and rockRank<table.find(preferences.priority,id) then return false end
        local blocked=treeBefore(id,c,r)
        if blocked and entry.berry then api.berryStatus="aguardando prioridade arvores" end
        return not blocked
    end
    function api.pending(token,c,r)
        if mining.isRockMode() then return false end
        if not alive(token,c) or batchToken==token then return false end
        if api.prioritySeen~=preferences.priority then
            api.prioritySeen=preferences.priority
            pendingCrop=nil;lastScan=-math.huge
            api.treeCheckAt=0;api.treeBlockedUntil=0;api.treeAvailable=false
        end
        local tool=equipped(c)
        local allowWheat=preferences.taskEnabled.wheat and axeName(tool)
        if pendingCrop and ((pendingCrop.cow and not preferences.taskEnabled.cow) or (pendingCrop.berry and not preferences.taskEnabled.berry) or (not pendingCrop.cow and not pendingCrop.berry and not allowWheat)) then pendingCrop=nil end
        -- Conserva o lote encontrado ate o worker assumir; nao perde a
        -- prioridade por uma nova leitura enquanto a arvore esta na mira.
        if pendingCrop and pendingCrop.token==token and cropAvailable(pendingCrop.obj,pendingCrop.part) then
            if os.clock()-lastScan<0.8 then return cropHasPriority(pendingCrop,c,r) end
        end
        pendingCrop=nil
        if os.clock()-lastScan>=0.8 then
            lastScan=os.clock()
            local ok,value=pcall(scan,c,r,allowWheat)
            if ok and value then value.token=token;pendingCrop=value end
            if not ok and os.clock()-lastScanWarning>5 then
                lastScanWarning=os.clock()
                warn("[Kuro V184] busca colheita:",value)
                api.registryError=tostring(value)
                counts={known=0,ready=0,waiting=0,eligible=0}
            end
        end
        return pendingCrop and cropAvailable(pendingCrop.obj,pendingCrop.part) and cropHasPriority(pendingCrop,c,r) or false
    end
    -- Monitor independente da mira/corte e dos waypoints das arvores.
    connect(Run.Heartbeat,function()
        if not running or not active or category~="trees" or batchToken==generation then return end
        if os.clock()-lastScan<0.8 then return end
        local c,h,r=character()
        if c and h and r and h.Health>0 then api.pending(generation,c,r) end
    end)
    local function tap(token,c,key,duration)
        if not alive(token,c) or not vim or UIS:GetFocusedTextBox() then return false end
        held=key
        local ok=pcall(function() vim:SendKeyEvent(true,key,false,game) end)
        local deadline=os.clock()+duration
        repeat Run.Heartbeat:Wait() until os.clock()>=deadline or not alive(token,c) or held~=key
        if held==key then releaseKey() end
        return ok and alive(token,c)
    end
    local function aim(token,c,position,bodyRoot)
        api.cleanup()
        if not alive(token,c) or not World.CurrentCamera then return false end
        -- Mesmo controlador de camera utilizado em ARVORES; reaplica ao
        -- equipar sementes, pois alguns jogos alteram o zoom/camera da Tool.
        if not travelCamera(true) then return false end
        aiming=true
        Run:BindToRenderStep(aimName,Enum.RenderPriority.Camera.Value+2,function()
            if not alive(token,c) then return end
            if bodyRoot and bodyRoot:IsDescendantOf(c) then
                rotateToward(bodyRoot,position)
            end
            local r=bodyRoot or c:FindFirstChild("HumanoidRootPart")
            mining.aimView(c,r,position)
        end)
        return true
    end
    local function inventory(c)
        local result={}
        for _,container in ipairs({c,me:FindFirstChildOfClass("Backpack") or false}) do
            if container then
                for _,tool in ipairs(container:GetChildren()) do
                    if tool:IsA("Tool") then table.insert(result,tool) end
                end
            end
        end
        return result
    end
    local function amount(tool)
        local v=tool:FindFirstChild("Amount")
        if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
        local n=tool:GetAttribute("Amount")
        return type(n)=="number" and n or nil
    end
    local function seeds(c,species)
        local result,total={},0
        for _,tool in ipairs(inventory(c)) do
            if seedName(tool,species or "wheat") then
                local n=amount(tool)
                if n==nil or n>0 then table.insert(result,tool);total+=n or 1 end
            end
        end
        return result,total
    end
    local keys=hotbar.keys
    -- Cache persistente compartilhado; confirma a instancia exata antes de usar.
    local function selectTool(token,c,item)
        if not item or not alive(token,c) then return false end
        local function stable()
            if equipped(c)~=item then return false end
            local deadline=os.clock()+(seedName(item) and (fastPlant and 0.12 or 0.22) or 0.12)
            repeat
                if not alive(token,c) or equipped(c)~=item then return false end
                Run.Heartbeat:Wait()
            until os.clock()>=deadline
            return alive(token,c) and equipped(c)==item
        end
        if equipped(c)==item then return true end
        local function trySlot(key)
            if not alive(token,c) or not table.find(inventory(c),item) then return false end
            if equipped(c)~=item then
                if not tap(token,c,key,0.10) then return false end
            end
            local deadline=os.clock()+0.25
            repeat
                if not alive(token,c) then return false end
                if equipped(c)==item and stable() then
                    hotbar.remember(item,key)
                    return true
                end
                Run.Heartbeat:Wait()
            until os.clock()>=deadline
            return false
        end
        local cached=hotbar.get(item)
        if cached then
            if trySlot(cached) then return true end
            if not alive(token,c) or UIS:GetFocusedTextBox() or not table.find(inventory(c),item) then return false end
            hotbar.forget(item,cached)
        end
        for _,key in ipairs(keys) do
            if not alive(token,c) or not table.find(inventory(c),item) then return false end
            if key~=cached and trySlot(key) then return true end
        end
        return false
    end
    local function walkToBerry(token,c,h,r,entry)
        local obj,part,prompt=entry.obj,entry.part,entry.prompt
        local deadline=os.clock()+40
        api.berryLastResult=nil
        say("BERRY: alvo maduro "..obj.Name.." | procurando rota")
        local function owns() return alive(token,c) end
        local checkedAt,stillReady=0,true
        local function valid()
            if not owns() or not preferences.taskEnabled.berry or not cropAvailable(obj,part) or os.clock()>=deadline then return false end
            if os.clock()>=checkedAt then
                stillReady=berryReady(obj)==true
                checkedAt=os.clock()+0.4
            end
            return stillReady
        end
        local range=prompt and math.min(5,prompt.MaxActivationDistance) or 4.0
        local function visibleAt(pos)
            local q=part.CFrame:PointToObjectSpace(pos)
            local half=part.Size*0.5
            local point=part.CFrame:PointToWorldSpace(Vector3.new(math.clamp(q.X,-half.X,half.X),math.clamp(q.Y,-half.Y,half.Y),math.clamp(q.Z,-half.Z,half.Z)))
            local delta=point-pos
            if delta.Magnitude<0.05 then return true end
            local p=rayParams(c)
            local hit=World:Raycast(pos,delta,p)
            return not hit or hit.Instance==part or hit.Instance:IsDescendantOf(obj)
        end
        local function arrived()
            return valid() and surfaceDistance(part,r.Position)<=range and visibleAt(r.Position)
        end
        local route={valid=valid,owns=owns,arrived=arrived,harvest=true}
        travelCamera()
        for attempt=1,2 do
            if not valid() then return false end
            if arrived() then return true end
            local outward=Vector3.new(r.Position.X-part.Position.X,0,r.Position.Z-part.Position.Z)
            outward=outward.Magnitude>0.1 and outward.Unit or Vector3.new(1,0,0)
            local floorParams=rayParams(c)
            local excluded=floorParams.FilterDescendantsInstances
            table.insert(excluded,obj);floorParams.FilterDescendantsInstances=excluded
            local offset=floorOffset(c,h,r)
            local candidates={}
            for _,angle in ipairs({0,45,-45,90,-90,135,-135,180}) do
                local dir=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(outward)
                local localDir=part.CFrame:VectorToObjectSpace(dir)
                local edge=math.min(part.Size.X/2/math.max(0.0001,math.abs(localDir.X)),part.Size.Z/2/math.max(0.0001,math.abs(localDir.Z)))
                for _,gap in ipairs({1.0,1.7,2.4}) do
                    local base=part.Position+dir*(edge+gap)
                    -- Comeca perto da altura do arbusto, nao no topo do degrau do jogador.
                    local ground=World:Raycast(base+Vector3.new(0,1.5,0),Vector3.new(0,-12,0),floorParams)
                    if ground and ground.Normal.Y>=0.45 then
                        local stand=ground.Position+Vector3.new(0,offset,0)
                        if surfaceDistance(part,stand)<=range and visibleAt(stand) then
                            table.insert(candidates,{pos=ground.Position,score=(stand-r.Position).Magnitude})
                        end
                    end
                end
            end
            table.sort(candidates,function(a,b) return a.score<b.score end)
            for i=1,math.min(8,#candidates) do
                if not valid() then return false end
                say("BERRY: indo ate arbusto | rota "..attempt.."."..i.." | "..math.floor((part.Position-r.Position).Magnitude).." studs")
                local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=math.max(4,offset+1.5),AgentCanJump=true,AgentCanClimb=true,WaypointSpacing=2})
                local ok=pcall(function() path:ComputeAsync(r.Position,candidates[i].pos+Vector3.new(0,0.1,0)) end)
                if not valid() then path:Destroy();return false end
                if ok and path.Status==Enum.PathStatus.Success then
                    local reached=walkPath(token,c,h,r,obj,part,path,path:GetWaypoints(),route)
                    if owns() then stopWalk() end
                    if reached or arrived() then return true end
                else path:Destroy() end
            end
            if not valid() then return false end
            local path,points=approach(token,c,h,r,obj,part,attempt,route)
            if path then
                local reached=walkPath(token,c,h,r,obj,part,path,points,route)
                if owns() then stopWalk() end
                if reached or arrived() then return true end
            end
        end
        return arrived()
    end
    local function walkToCrop(token,c,h,r,entry)
        if entry.berry then return walkToBerry(token,c,h,r,entry) end
        local obj,part,prompt=entry.obj,entry.part,entry.prompt
        local deadline=os.clock()+20
        local function owns() return alive(token,c) end
        local function valid()
            return owns() and preferences.taskEnabled.wheat and os.clock()<deadline and cropAvailable(obj,part)
        end
        local function arrived()
            if not valid() then return false end
            local delta=part.Position-r.Position
            local range=prompt and math.min(5,prompt.MaxActivationDistance) or 4.5
            if delta.Magnitude>range then return false end
            local hit=delta.Magnitude>0.1 and World:Raycast(r.Position,delta,rayParams(c))
            return not hit or hit.Instance==part or hit.Instance==obj or hit.Instance:IsDescendantOf(obj)
        end
        local route={valid=valid,owns=owns,arrived=arrived,harvest=true}
        for attempt=1,3 do
            if not valid() then return false end
            if arrived() then return true end
            say("COLHEITA: indo ate "..(entry.berry and "Red Berry Bush" or "Wheat").." | "..math.floor((part.Position-r.Position).Magnitude).." studs")
            local path,points=approach(token,c,h,r,obj,part,attempt,route)
            if path and walkPath(token,c,h,r,obj,part,path,points,route) then return true end
            if not owns() then return false end
            goal=nil;goalCharacter=nil;releaseSprint();h:Move(Vector3.zero,false)
            if arrived() then return true end
            task.wait(0.05)
        end
        return arrived()
    end
    local function interactionReady(token,c,r,entry)
        local obj,part,prompt=entry.obj,entry.part,entry.prompt
        if not alive(token,c) or not cropAvailable(obj,part) then return false end
        if not entry.berry then
            -- Gira a direcao da camera sobre o proprio canteiro, sem mover
            -- o personagem. Procura as espigas, nao o centro vazio do solo.
            local points={}
            local center=part.Position
            local explicit,_,phase=api.wheatStage(obj)
            if explicit==false then return false end
            local visual
            local camera=World.CurrentCamera
            local eye=camera and camera.CFrame.Position or r.Position
            local boxes=obj:FindFirstChild("CollisionBoxes")
            local direct={}
            local function addBox(box)
                if not box:IsA("BasePart") or not box.CanQuery then return end
                local flag=box:FindFirstChild("Targettable")
                if not flag or not flag:IsA("BoolValue") or not flag.Value then return end
                -- Centro e pontos internos, nunca altera hitbox ou Targettable.
                for _,offset in ipairs({Vector3.zero,Vector3.new(0,0.25,0),
                    Vector3.new(0.25,0,0),Vector3.new(-0.25,0,0),
                    Vector3.new(0,0,0.25),Vector3.new(0,0,-0.25)}) do
                    local p=box.CFrame:PointToWorldSpace(Vector3.new(offset.X*box.Size.X,offset.Y*box.Size.Y,offset.Z*box.Size.Z))
                    direct[#direct+1]={point=p,score=(eye-p).Magnitude+offset.Magnitude}
                end
            end
            if boxes then
                addBox(boxes)
                for _,box in ipairs(boxes:GetDescendants()) do addBox(box) end
            end
            table.sort(direct,function(a,b) return a.score<b.score end)
            for i=1,math.min(18,#direct) do points[#points+1]=direct[i].point end
            local directCount=#points
            local function consider(desc)
                if desc:IsA("BasePart") and desc.Transparency<0.95 and desc.CanQuery then
                    if not visual or desc.Size.Magnitude>visual.Size.Magnitude then visual=desc end
                end
            end
            if phase then
                consider(phase)
                for _,desc in ipairs(phase:GetDescendants()) do consider(desc) end
            else
                for _,desc in ipairs(obj:GetDescendants()) do consider(desc) end
            end
            if visual then center=visual.Position end
            local size=visual and visual.Size or part.Size
            -- Raios diferentes evitam varrer somente o vao entre as espigas.
            for _,ring in ipairs({{0.33,0.23},{0.22,-0.12},{0.43,0.10}}) do
                local rx=math.clamp(size.X*ring[1],0.25,1.35)
                local rz=math.clamp(size.Z*ring[1],0.25,1.35)
                for step=0,11 do
                    local angle=step*math.pi/6
                    points[#points+1]=center+Vector3.new(math.cos(angle)*rx,size.Y*ring[2],math.sin(angle)*rz)
                end
            end
            local target=points[1]
            if not aim(token,c,target) then
                say("TRIGO: camera indisponivel; nova tentativa")
                return false
            end
            say(directCount>0 and "TRIGO: mira direta Targettable | procurando F" or "TRIGO: varredura 360 | procurando F")
            -- Uma unica vinculacao de camera durante toda a varredura.
            Run:UnbindFromRenderStep(aimName)
            local function applyView()
                if not alive(token,c) then return false end
                return mining.aimView(c,r,target)
            end
            Run:BindToRenderStep(aimName,Enum.RenderPriority.Last.Value-1,applyView)
            local params=rayParams(c)
            params.RespectCanCollide=false
            local pg=me:FindFirstChildOfClass("PlayerGui")
            local function matches(hit)
                return hit and (hit==part or hit==obj or hit:IsDescendantOf(obj))
            end
            for i,point in ipairs(points) do
                if not alive(token,c) or not preferences.taskEnabled.wheat or not cropAvailable(obj,part) or api.wheatStage(obj)==false then break end
                if i==directCount+1 and directCount>0 then say("TRIGO: mira direta sem F | varredura 360") end
                target=point
                applyView()
                Run.RenderStepped:Wait()
                Run.RenderStepped:Wait()
                applyView()
                local cam=World.CurrentCamera
                if not cam then break end
                local x,y=math.floor(cam.ViewportSize.X/2+0.5),math.floor(cam.ViewportSize.Y/2+0.5)
                pcall(function() vim:SendMouseMoveEvent(x,y,game) end)
                local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
                local hit=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(30),params)
                -- Nao espera GUI quando o raio claramente acerta terra ou vizinho.
                if hit and matches(hit.Instance) and (part.Position-r.Position).Magnitude<=5 then
                    local deadline=os.clock()+(i<=directCount and 0.22 or 0.18)
                    repeat
                        if not alive(token,c) or not cropAvailable(obj,part) or api.wheatStage(obj)==false then break end
                        local ok,mouseTarget=pcall(function() return me:GetMouse().Target end)
                        if guiSaysHarvest(pg,false,api.species(obj)) and (not ok or matches(mouseTarget)) then
                            entry.prompt=prompt
                            return true
                        end
                        if prompt and prompt.Parent and prompt.Enabled and (part.Position-r.Position).Magnitude<=prompt.MaxActivationDistance then
                            return true
                        end
                        Run.Heartbeat:Wait()
                    until os.clock()>=deadline
                end
            end
            api.cleanup()
            return false
        end
        -- Berry conserva a mira e a confirmacao anteriores.
        local point=part.Position
        local closest=math.huge
        for _,desc in ipairs(obj:GetDescendants()) do
            if desc:IsA("BasePart") and desc.CanQuery and desc.Transparency<0.95 then
                local d=(desc.Position-r.Position).Magnitude
                if d<closest then point=desc.Position;closest=d end
            end
        end
        for _,pos in ipairs({point}) do
            if not alive(token,c) or not cropAvailable(obj,part) then break end
            rotateToward(r,pos)
            if not aim(token,c,pos,r) then break end
            Run.RenderStepped:Wait()
            Run.RenderStepped:Wait()
            local cam=World.CurrentCamera
            if cam then
                local x,y=math.floor(cam.ViewportSize.X/2+0.5),math.floor(cam.ViewportSize.Y/2+0.5)
                pcall(function() vim:SendMouseMoveEvent(x,y,game) end)
            end
            local deadline=os.clock()+0.75
            repeat
                if not alive(token,c) or not cropAvailable(obj,part) then break end
                local dist=entry.berry and surfaceDistance(part,r.Position) or (part.Position-r.Position).Magnitude
                local _,_,livePrompt=growthInfo(obj)
                prompt=livePrompt or prompt
                local ready=false
                if prompt and prompt.Parent and prompt.Enabled and (part.Position-r.Position).Magnitude<=prompt.MaxActivationDistance then
                    ready=true
                elseif dist<=5 then
                    local camera=World.CurrentCamera
                    if camera then
                        local ray=camera:ViewportPointToRay(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)
                        local params=rayParams(c)
                        params.RespectCanCollide=false
                        local hit=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(30),params)
                        local targetHit=hit and (hit.Instance==part or hit.Instance==obj or hit.Instance:IsDescendantOf(obj))
                        ready=targetHit and guiSaysHarvest(me:FindFirstChildOfClass("PlayerGui"),entry.berry) or false
                    end
                    if not ready then
                        for _,desc in ipairs(obj:GetDescendants()) do
                            if desc:IsA("BillboardGui") and desc.Enabled and guiSaysHarvest(desc,entry.berry) then ready=true;break end
                        end
                    end
                end
                if ready then entry.prompt=prompt;return alive(token,c) end
                task.wait(0.035)
            until os.clock()>=deadline
        end
        api.cleanup()
        return false
    end
    -- Passos curtos com piso continuo e sem obstaculo. Nao teleporta.
    local function moveCropBody(token,c,h,r,entry,dest)
        local obj,part=entry.obj,entry.part
        if not alive(token,c) or not cropAvailable(obj,part) then return false end
        local origin=r.Position
        local flat=Vector3.new(dest.X-origin.X,0,dest.Z-origin.Z)
        if flat.Magnitude<0.35 then return true end
        if flat.Magnitude>6 then return false end
        local offset=floorOffset(c,h,r)
        local p=rayParams(c)
        local groundParams=rayParams(c)
        local excluded=groundParams.FilterDescendantsInstances
        table.insert(excluded,obj);groundParams.FilterDescendantsInstances=excluded
        local foot=origin.Y-offset
        local steps=math.max(1,math.ceil(flat.Magnitude/0.45))
        for i=0,steps do
            local pos=origin+flat*(i/steps)
            local ground=World:Raycast(pos+Vector3.new(0,0.8,0),Vector3.new(0,-(offset+2),0),groundParams)
            if not ground or ground.Normal.Y<0.5 or math.abs(ground.Position.Y-foot)>0.8 then return false end
        end
        if World:Blockcast(CFrame.new(origin),Vector3.new(1.8,2,1.8),flat,p) then return false end
        api.cleanup()
        releaseSprint()
        goal=nil;goalCharacter=nil
        local reached=false
        aiming=true
        Run:BindToRenderStep(aimName,Enum.RenderPriority.Input.Value+2,function()
            if not alive(token,c) or not cropAvailable(obj,part) then return end
            local d=Vector3.new(dest.X-r.Position.X,0,dest.Z-r.Position.Z)
            if d.Magnitude<=0.32 then
                h:Move(Vector3.zero,false);reached=true
            else
                h:Move(d.Unit*math.min(1,math.max(0.02,d.Magnitude*4/math.max(1,h.WalkSpeed))),false)
            end
        end)
        local deadline=os.clock()+2
        repeat
            Run.Heartbeat:Wait()
        until reached or not alive(token,c) or not cropAvailable(obj,part) or os.clock()>=deadline
        if alive(token,c) then
            api.cleanup()
            h:Move(Vector3.zero,false)
            rotateToward(r,part.Position)
        end
        return reached and alive(token,c)
    end
    local function routeCropBody(token,c,h,r,entry,dest)
        local obj,part=entry.obj,entry.part
        local offset=floorOffset(c,h,r)
        local p=rayParams(c)
        local excluded=p.FilterDescendantsInstances
        table.insert(excluded,obj);p.FilterDescendantsInstances=excluded
        local ground=World:Raycast(dest+Vector3.new(0,2,0),Vector3.new(0,-(offset+6),0),p)
        if not ground or ground.Normal.Y<0.5 then return false end
        local deadline=os.clock()+8
        local function owns() return alive(token,c) end
        local function valid() return owns() and cropAvailable(obj,part) and os.clock()<deadline end
        local function arrived()
            local d=ground.Position-r.Position
            return valid() and Vector3.new(d.X,0,d.Z).Magnitude<=0.7 and math.abs(d.Y+offset)<=1.2
        end
        if not valid() then return false end
        if arrived() then return true end
        api.cleanup()
        local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=math.max(4,offset+1.5),AgentCanJump=true,WaypointSpacing=2})
        local ok=pcall(function() path:ComputeAsync(r.Position,ground.Position+Vector3.new(0,0.1,0)) end)
        if not valid() or not ok or path.Status~=Enum.PathStatus.Success then path:Destroy();return false end
        local route={valid=valid,owns=owns,arrived=arrived,harvest=true}
        local reached=walkPath(token,c,h,r,obj,part,path,path:GetWaypoints(),route)
        if owns() then stopWalk() end
        return reached and arrived()
    end
    local function checkCrop(token,c,h,r,entry)
        local obj,part=entry.obj,entry.part
        local function valid()
            return alive(token,c) and preferences.taskEnabled[entry.berry and "berry" or "wheat"] and cropAvailable(obj,part)
                and (not entry.berry or berryReady(obj))
        end
        if not valid() or not travelCamera(true) then return false end
        if interactionReady(token,c,r,entry) then return true end
        if not valid() then return false end
        -- Procura o F girando e dando passos para os lados/frente/atras.
        local center=part.Position
        local outward=Vector3.new(r.Position.X-center.X,0,r.Position.Z-center.Z)
        if outward.Magnitude<0.25 then
            outward=Vector3.new(-r.CFrame.LookVector.X,0,-r.CFrame.LookVector.Z)
        end
        if outward.Magnitude<0.05 then outward=Vector3.new(1,0,0) end
        outward=outward.Unit
        local range=entry.prompt and math.max(0.8,math.min(2.2,entry.prompt.MaxActivationDistance*0.6)) or 2.2
        local positions={{45,range},{-45,range},{90,range},{-90,range},{0,math.max(0.8,range*0.55)},{180,range},{0,range+1.4},{135,range+1.0},{-135,range+1.0}}
        for i,candidate in ipairs(positions) do
            if not valid() then return false end
            local dir=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(candidate[1])):VectorToWorldSpace(outward)
            local dest=center+dir*candidate[2]
            dest=Vector3.new(dest.X,r.Position.Y,dest.Z)
            api.cleanup()
            travelCamera()
            say("COLHEITA: movendo corpo | procurando F "..i.."/"..#positions)
            local moved=moveCropBody(token,c,h,r,entry,dest)
            if not moved and valid() and i<=5 then
                say("COLHEITA: passo bloqueado | rota alternativa "..i)
                moved=routeCropBody(token,c,h,r,entry,dest)
            end
            if moved and valid() then
                h:Move(Vector3.zero,false)
                task.wait(0.10)
                if travelCamera(true) and interactionReady(token,c,r,entry) then return true end
            end
        end
        if valid() then stopWalk() end
        return false
    end
    -- Coordenadas de viewport para VIM. Protege tanto a coordenada bruta
    -- quanto a variante com inset; nunca clica dentro do painel do controlador.
    local function safeCursor(x,y)
        local cam=World.CurrentCamera
        if not cam or UIS:GetFocusedTextBox() or x<8 or y<8
            or x>cam.ViewportSize.X-8 or y>cam.ViewportSize.Y-8 then return false end
        local inset=Vector2.zero
        pcall(function() inset=game:GetService("GuiService"):GetGuiInset() end)
        local function inPanel(px,py)
            if not gui.Enabled or not frame.Visible then return false end
            local p,z=frame.AbsolutePosition,frame.AbsoluteSize
            return px>=p.X-6 and px<=p.X+z.X+6 and py>=p.Y-6 and py<=p.Y+z.Y+6
        end
        local positions={Vector2.new(x,y),Vector2.new(x-inset.X,y-inset.Y),Vector2.new(x+inset.X,y+inset.Y)}
        for _,pos in ipairs(positions) do
            if inPanel(pos.X,pos.Y) then return false end
            local pg=me:FindFirstChildOfClass("PlayerGui")
            if pg then
                local ok,objects=pcall(function() return pg:GetGuiObjectsAtPosition(pos.X,pos.Y) end)
                if ok then
                    for _,item in ipairs(objects) do
                        if item:IsA("GuiButton") or item:IsA("TextBox") or item:IsA("ScrollingFrame")
                            or item:IsA("Frame") and item.Active then return false end
                    end
                end
            end
        end
        return true
    end
    -- Aproxima por cima do canteiro quando ha piso continuo e livre.
    -- Sem TP, sem atravessar degraus; conserva a rota normal como alternativa.
    local function stepToPlot(token,c,h,r,entry)
        local part=entry.part
        if not part:IsDescendantOf(World) then return end
        local delta=Vector3.new(part.Position.X-r.Position.X,0,part.Position.Z-r.Position.Z)
        if delta.Magnitude<=1.4 or delta.Magnitude>5 then return end
        local offset=floorOffset(c,h,r)
        local foot=r.Position.Y-offset
        local p=rayParams(c)
        local travel=delta.Unit*(delta.Magnitude-1.2)
        local dest=r.Position+travel
        for d=0,travel.Magnitude,0.8 do
            local pos=r.Position+travel.Unit*d
            local ground=World:Raycast(pos+Vector3.new(0,1,0),Vector3.new(0,-(offset+2),0),p)
            if not ground or ground.Normal.Y<0.5 or math.abs(ground.Position.Y-foot)>0.65 then return end
        end
        if World:Blockcast(CFrame.new(r.Position),Vector3.new(1.8,2,1.8),travel,p) then return end
        goalCharacter=c;goal=dest
        local deadline=os.clock()+1
        while alive(token,c) and cropAvailable(entry.obj,part) and os.clock()<deadline do
            if Vector3.new(dest.X-r.Position.X,0,dest.Z-r.Position.Z).Magnitude<=0.45 then break end
            Run.Heartbeat:Wait()
        end
        if alive(token,c) then goal=nil;goalCharacter=nil;h:Move(Vector3.zero,false) end
    end
    function api.pendingCount()
        local n=0
        for _,state in pairs(plotStates) do if state.kind=="replant_pending" then n+=1 end end
        return n
    end
    function api.exportPlots()
        local result={}
        for key,state in pairs(plotStates) do
            if state.kind=="replant_pending" then
                local copy=table.clone(state);copy.resume=nil;copy.retryAt=nil
                result[key]=copy
            end
        end
        return result
    end
    function api.importPlots(value)
        if type(value)~="table" then return end
        for key,state in pairs(value) do
            if type(key)=="string" and type(state)=="table" and state.kind=="replant_pending"
                and typeof(state.soil)=="Vector3" and typeof(state.soilPart)=="Instance"
                and typeof(state.cropParent)=="Instance" and typeof(state.oldCrop)=="Instance" then
                local copy=table.clone(state);copy.resume=nil;copy.retryAt=0
                plotStates[key]=copy
            end
        end
    end
    function api.soilLoaded(state)
        if not state.soilPart:IsDescendantOf(World) or not state.cropParent:IsDescendantOf(World) then return false end
        local island=state.cropParent.Parent
        local destroying=island and island:FindFirstChild("IslandDestroying")
        local finished=island and island:FindFirstChild("FinishedSpawning")
        return not (destroying and destroying:IsA("BoolValue") and destroying.Value)
            and not (finished and finished:IsA("BoolValue") and not finished.Value)
    end
    function api.rebindSoil(state)
        if api.soilLoaded(state) then return true end
        if not state.islandName or not state.soilCenter then return false end
        local islands=World:FindFirstChild("Islands")
        local island=islands and islands:FindFirstChild(state.islandName)
        local blocks=island and island:FindFirstChild("Blocks")
        if not blocks then return false end
        for _,p in ipairs(blocks:GetChildren()) do
            if p:IsA("BasePart") and (p.Name=="soil" or Collection:HasTag(p,"block:soil")) and (p.Position-state.soilCenter).Magnitude<=0.15 then
                state.soilPart=p;state.cropParent=blocks
                return api.soilLoaded(state)
            end
        end
        return false
    end
    local function harvestOne(token,c,h,r,entry,original,mode,recovery)
        local obj,part,prompt=entry.obj,entry.part,entry.prompt
        local key=entry.key
        local species=(recovery and recovery.species) or entry.species or api.species(obj) or "wheat"
        if species~="wheat" and not api.hasSpeciesSeed(c,species) then return "Semente correspondente indisponivel.",false end
        local soil,state,before,hold,fast
        local seedList,after
        local confirmed=recovery~=nil and recovery.harvestConfirmed==true
        local clicked=recovery and recovery.clickUncertain==true or false
        local usedLayer
        if recovery then
            state=recovery;soil=state.soil;fast=false
        else
        local pos=part.Position
        key=entry.key or plotKey(pos)
        ignoredCrops[obj]=os.clock()+20
        ignoredPlots[key]=os.clock()+20
        -- Guarda a forma observada antes de qualquer F, inclusive tentativa sem sucesso.
        plotStates[key]={kind="checked",shape=entry.shape,wasReady=entry.ready}
        -- Guarda o solo antes da cultura desaparecer; nao planta em outro local.
        local p=rayParams(c)
        local exclude=p.FilterDescendantsInstances
        table.insert(exclude,obj)
        p.FilterDescendantsInstances=exclude
        local ground=World:Raycast(pos+Vector3.new(0,2,0),Vector3.new(0,-10,0),p)
        if not ground or ground.Normal.Y<0.5 then
            -- Tenta os pontos internos do bloco antes de abandonar a mira.
            for i=0,7 do
                local angle=i*math.pi/4
                local sample=pos+Vector3.new(math.cos(angle)*0.45,2,math.sin(angle)*0.45)
                local hit=World:Raycast(sample,Vector3.new(0,-10,0),p)
                if hit and hit.Normal.Y>=0.5 then ground=hit;break end
            end
        end
        if not ground or ground.Normal.Y<0.5 then
            say("TRIGO: solo nao confirmado; recuperacao pendente")
            return "Solo do trigo nao confirmado."
        end
        soil=ground.Position
        local beforeSeeds
        beforeSeeds,before=seeds(c,species)
        if mode and mode.enabled and #beforeSeeds>0 then
            local seed=table.find(beforeSeeds,equipped(c)) and equipped(c) or beforeSeeds[1]
            if not (mode.seed==seed and equipped(c)==seed) and not selectTool(token,c,seed) then
                return "Sementes nao confirmadas na hotbar."
            end
            mode.seed=seed
        end
        if mode and mode.enabled then stepToPlot(token,c,h,r,entry) end
        if not checkCrop(token,c,h,r,entry) then
            if alive(token,c) and preferences.taskEnabled.wheat and cropAvailable(obj,part) then
                say("TRIGO: repetindo varredura 360")
                api.cleanup()
                if not travelCamera(true) or not interactionReady(token,c,r,entry) then
                    return "Wheat sem F Harvest disponivel."
                end
            else return "Wheat indisponivel." end
        end
        local _,_,freshPrompt,freshShape,stage,stageKey,maximum=growthInfo(obj)
        prompt=freshPrompt or prompt
        entry.shape=freshShape or entry.shape
        entry.stage=stage;entry.stageKey=stageKey;entry.maximum=maximum
        fast=mode and mode.enabled
        hold=prompt and math.max(fast and 0.05 or 0.12,prompt.HoldDuration+0.05) or (fast and 0.05 or 0.12)
        if not preferences.taskEnabled.wheat or hold>2 or not alive(token,c) or not part:IsDescendantOf(World) or api.wheatStage(obj)==false then api.cleanup();return "Colheita cancelada." end
        -- Registra a pendencia ANTES de F: mesmo resposta tardia nao
        -- permite abandonar um solo possivelmente colhido.
        state={kind="replant_pending",species=species,shape=entry.shape,matureShape=entry.shape,
            wasReady=entry.ready,sawNotReady=false,sawChangedShape=false,
            soil=soil,soilPart=ground.Instance,cropParent=obj.Parent,oldCrop=obj,stage=entry.stage,original=original}
        plotStates[key]=state
        authorizedWheat[obj]=nil
        local parent=state.cropParent
        if parent and parent.Name=="Blocks" and parent.Parent and parent.Parent.Parent==World:FindFirstChild("Islands") then
            if ground.Instance:IsA("BasePart") and (ground.Instance.Name=="soil" or Collection:HasTag(ground.Instance,"block:soil")) then
                state.islandName=parent.Parent.Name
                state.soilCenter=ground.Instance.Position
                soil=Vector3.new(ground.Instance.Position.X,soil.Y,ground.Instance.Position.Z);state.soil=soil
            end
        end
        state.oldPart=part
        state.key=key
        end
        local function doHarvest()
        say(fast and "COLHEITA RAPIDA: F + clique" or "COLHEITA: Wheat | F")
        local sent=tap(token,c,Enum.KeyCode.F,hold)
        local deadline=os.clock()+4
        local pulses=1
        local nextPulse=os.clock()+0.18
        if sent then repeat
            if not alive(token,c) then return "Cancelado." end
            seedList,after=seeds(c,species)
            confirmed=after>before or not obj:IsDescendantOf(World)
                or obj:GetAttribute("Harvested")==true
            if confirmed and #seedList>0 then break end
            -- Pulsos F adicionais apenas no mesmo trigo ainda presente,
            -- dentro do alcance, sob a mira e com Harvest disponivel.
            if preferences.taskEnabled.wheat and fast and not confirmed and pulses<3 and os.clock()>=nextPulse
                and cropAvailable(obj,part) and api.wheatStage(obj)~=false and (part.Position-r.Position).Magnitude<=5 then
                local cam=World.CurrentCamera
                if cam and mining.hasAimCamera() then
                    local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
                    local params=rayParams(c);params.RespectCanCollide=false
                    local hit=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(30),params)
                    local targetHit=hit and (hit.Instance==part or hit.Instance==obj or hit.Instance:IsDescendantOf(obj))
                    local _,_,livePrompt=growthInfo(obj)
                    local ready=livePrompt and livePrompt.Parent and livePrompt.Enabled
                        and (part.Position-r.Position).Magnitude<=livePrompt.MaxActivationDistance
                    if targetHit and (ready or guiSaysHarvest(me:FindFirstChildOfClass("PlayerGui"),false,species)) then
                        pulses+=1
                        if not tap(token,c,Enum.KeyCode.F,hold) then return "F adicional incerto.",false end
                    end
                end
                nextPulse=os.clock()+0.18
            end
            Run.Heartbeat:Wait()
        until os.clock()>=deadline end
        -- Registra a recuperacao mesmo quando F ou camera falham.
        if confirmed and state.soilPart:IsDescendantOf(World) and state.cropParent:IsDescendantOf(World) then learnMature(entry) end
        state.harvestConfirmed=confirmed
        return confirmed
        end
        local function plantResult(message,confirmed)
            confirmed=confirmed==true and clicked
            if confirmed then
                state.kind="replanted"
                local profile=api.profiles.types[species]
                if profile then profile.replant=true;api.profileDirty=true end
                fastPlant=true
                if usedLayer then successfulLayers[usedLayer]=true end
            else
                fastPlant=false
                if usedLayer then successfulLayers[usedLayer]=nil end
            end
            return message,confirmed
        end
        local function soilRegion(hit)
            if not hit or hit.Normal.Y<0.5 then return false end
            local d=hit.Position-soil
            return Vector3.new(d.X,0,d.Z).Magnitude<=0.85 and math.abs(d.Y)<=0.9
        end
        local function soilSurface(point)
            -- Mantem o local original, nao a identidade da peca. A
            -- superficie de plantio pode ser um collider ou uma camada.
            local params=rayParams(c)
            local hit=World:Raycast(point+Vector3.new(0,4,0),Vector3.new(0,-8,0),params)
            if soilRegion(hit) then return hit end
        end
        local function soilCandidates()
            local result={}
            local offsets={Vector3.zero}
            -- Centro primeiro; se obstruido, varre um circulo no mesmo solo.
            for step=0,7 do
                local angle=step*math.pi/4
                offsets[#offsets+1]=Vector3.new(math.cos(angle)*0.32,0,math.sin(angle)*0.32)
            end
            for _,offset in ipairs(offsets) do
                local hit=soilSurface(soil+offset)
                if hit then table.insert(result,hit) end
            end
            return result
        end
        local function aimPlant(seed)
            local candidates=soilCandidates()
            if #candidates==0 then
                local untilAt=os.clock()+1.2
                repeat
                    if not alive(token,c) then return nil,"cancelado" end
                    Run.Heartbeat:Wait()
                    candidates=soilCandidates()
                until #candidates>0 or os.clock()>=untilAt
            end
            if #candidates==0 then return nil,"solo ainda obstruido ou nao replicado" end
            local reason="nenhum ponto visivel no solo original"
            local fallback
            for _,surface in ipairs(candidates) do
                if not alive(token,c) or equipped(c)~=seed then return nil,"semente desequipada" end
                -- Mira na superficie real, com pequena penetracao para
                -- evitar que o raio termine acima do chao.
                if not aim(token,c,surface.Position-Vector3.new(0,0.04,0)) then
                    return nil,"mira de plantio indisponivel"
                end
                Run.RenderStepped:Wait()
                Run.RenderStepped:Wait()
                local cam=World.CurrentCamera
                if not cam then return nil,"camera indisponivel" end
                local x,y=math.floor(cam.ViewportSize.X/2+0.5),math.floor(cam.ViewportSize.Y/2+0.5)
                pcall(function() vim:SendMouseMoveEvent(x,y,game) end)
                Run.RenderStepped:Wait()
                if not alive(token,c) or equipped(c)~=seed then return nil,"semente desequipada" end
                cam=World.CurrentCamera
                if cam and mining.hasAimCamera() then
                    local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
                    local physical=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(30),rayParams(c))
                    local query=rayParams(c)
                    query.RespectCanCollide=false
                    local visual=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(30),query)
                    -- As duas consultas podem atingir pecas diferentes do
                    -- mesmo terreno. Confirma coordenada, altura e normal,
                    -- sem aceitar parede, trigo vizinho ou outro bloco longe.
                    if soilRegion(physical) and not namedCrop(physical.Instance) then
                        if not visual or (soilRegion(visual) and not namedCrop(visual.Instance)) then
                            return {x=x,y=y,point=physical.Position}
                        end
                        if visual.Instance:IsA("BasePart") and not visual.Instance.CanCollide then
                            -- Camada previamente validada por plantio real:
                            -- nao percorre os cinco pontos outra vez.
                            local layer=visual.Instance.ClassName..":"..visual.Instance.Name
                            if fastPlant and successfulLayers[layer] then
                                return {x=x,y=y,point=physical.Position,layer=layer}
                            end
                            fallback=fallback or surface.Position
                            reason="camada nao colidivel: "..visual.Instance.Name
                        else
                            reason="obstaculo visual: "..visual.Instance.Name
                        end
                    else
                        reason="raio fisico fora do solo"
                    end
                else
                    reason="primeira pessoa indisponivel"
                end
            end
            if fallback and alive(token,c) and equipped(c)==seed then
                if aim(token,c,fallback-Vector3.new(0,0.04,0)) then
                    Run.RenderStepped:Wait()
                    Run.RenderStepped:Wait()
                    local cam=World.CurrentCamera
                    if cam then
                        local x,y=math.floor(cam.ViewportSize.X/2+0.5),math.floor(cam.ViewportSize.Y/2+0.5)
                        pcall(function() vim:SendMouseMoveEvent(x,y,game) end)
                        Run.RenderStepped:Wait()
                        cam=World.CurrentCamera
                        if alive(token,c) and equipped(c)==seed and cam and mining.hasAimCamera() then
                            local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
                            local physical=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(30),rayParams(c))
                            local query=rayParams(c)
                            query.RespectCanCollide=false
                            local visual=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(30),query)
                            if soilRegion(physical) and not namedCrop(physical.Instance)
                                and (not visual or soilRegion(visual)
                                    or (visual.Instance:IsA("BasePart") and not visual.Instance.CanCollide)) then
                                say("REPLANTIO: solo fisico validado | "..(visual and visual.Instance.Name or "livre"))
                                return {x=x,y=y,point=physical.Position,
                                    layer=visual and visual.Instance.ClassName..":"..visual.Instance.Name or nil}
                            end
                        end
                    end
                end
            end
            return nil,reason
        end
        local function repositionPlant(attempt)
            api.cleanup()
            travelCamera()
            local offset=floorOffset(c,h,r)
            local delta=Vector3.new(r.Position.X-soil.X,0,r.Position.Z-soil.Z)
            local outward=delta.Magnitude>0.1 and delta.Unit or Vector3.new(1,0,0)
            local untilAt=os.clock()+10
            local function valid()
                return alive(token,c) and os.clock()<untilAt
            end
            for _,angle in ipairs(attempt==2 and {60,-60,120,-120} or {180,-90,90,0}) do
                if not valid() then return false end
                local dir=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(outward)
                local base=soil+dir*(attempt==2 and 1.8 or 2.8)
                local floor=World:Raycast(base+Vector3.new(0,5,0),Vector3.new(0,-10,0),rayParams(c))
                if floor and floor.Normal.Y>=0.5 then
                    local dest=floor.Position+Vector3.new(0,offset,0)
                    local eye=dest+Vector3.new(0,1.5,0)
                    local target=soil+Vector3.new(0,0.05,0)
                    local ray=World:Raycast(eye,target-eye,rayParams(c))
                    if (dest-r.Position).Magnitude>1.2 and (not ray or (ray.Position-soil).Magnitude<=0.8) then
                        local route={valid=valid,owns=function() return alive(token,c) end,harvest=true}
                        route.arrived=function()
                            return valid() and (r.Position-dest).Magnitude<=1.6
                        end
                        local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=math.max(4,offset+1.5),AgentCanJump=true,AgentCanClimb=true,WaypointSpacing=3})
                        local ok=pcall(function() path:ComputeAsync(r.Position,floor.Position+Vector3.new(0,0.1,0)) end)
                        if ok and valid() and path.Status==Enum.PathStatus.Success then
                            local points=path:GetWaypoints()
                            local reached=false
                            if #points>0 then
                                reached=walkPath(token,c,h,r,obj,part,path,points,route)
                            else path:Destroy() end
                            if not alive(token,c) then return false end
                            stopWalk()
                            if reached then return travelCamera(true) end
                        else path:Destroy() end
                    end
                end
            end
            return false
        end
        local function atSoil(crop)
            if api.species(crop)~=species or crop:FindFirstAncestorWhichIsA("Tool") or crop.Parent~=state.cropParent then return false end
            local anchor=partOf(crop)
            if not anchor or not anchor:IsDescendantOf(World) then return false end
            local delta=anchor.Position-soil
            return Vector3.new(delta.X,0,delta.Z).Magnitude<=0.85 and math.abs(delta.Y)<=5
        end
        -- Snapshot imediatamente antes de cada clique, inclusive instancias
        -- carregadas durante a equipagem. Nunca confirma antes de clicar.
        local beforeCrops={}
        local function snapshotSoil()
            table.clear(beforeCrops)
            for crop in pairs(registered) do
                if crop:IsDescendantOf(World) and atSoil(crop) then beforeCrops[crop]=true end
            end
        end
        local function newCropAtSoil()
            if not clicked then return false end
            for _,child in ipairs(state.cropParent:GetChildren()) do
                if wheatName(child.Name) then register(child) end
            end
            for crop in pairs(registered) do
                if not beforeCrops[crop] and crop~=obj and crop:IsDescendantOf(World) and atSoil(crop) then
                    local ready,growing,_,shape,stage= growthInfo(crop)
                    -- Nao confunde trigo maduro ou outra copia do alvo antigo
                    -- com uma muda recem-plantada.
                    if not ready and ((stage~=nil and stage<=1) or (stage==nil and growing and shape and entry.shape and shape~=entry.shape)) then
                        return crop
                    end
                end
            end
            return false
        end
        local function waitEvidence(seconds,beforeAmount,seed,consumptionKnown)
            local untilAt=os.clock()+seconds
            local cropSeen,cropSince
            local stableTime=fast and (consumptionKnown and 0.06 or 0.10) or (consumptionKnown and 0.25 or 0.45)
            repeat
                if not alive(token,c) then return "cancelled" end
                local crop=newCropAtSoil()
                if crop~=cropSeen then cropSeen=crop;cropSince=os.clock() end
                if crop and cropSince and os.clock()-cropSince>=stableTime then return "crop" end
                if seed then
                    local now=amount(seed)
                    if beforeAmount~=nil and now~=nil and now<beforeAmount then return "consumed" end
                    if not table.find(inventory(c),seed) then return "unknown" end
                    if equipped(c)~=seed then return "desequipped" end
                end
                Run.Heartbeat:Wait()
            until os.clock()>=untilAt
            return "none"
        end
        local function emptyOriginalSoil()
            if not api.soilLoaded(state) then return false end
            if obj:IsDescendantOf(World) then return false end
            for _,child in ipairs(state.cropParent:GetChildren()) do
                if wheatName(child.Name) then
                    register(child)
                    if not partOf(child) or atSoil(child) then return false end
                end
            end
            if state.islandName then
                local params=OverlapParams.new()
                params.FilterType=Enum.RaycastFilterType.Include
                params.FilterDescendantsInstances={state.cropParent}
                params.RespectCanCollide=false
                for _,p in ipairs(World:GetPartBoundsInBox(CFrame.new(soil+Vector3.new(0,1.35,0)),Vector3.new(2.2,2.5,2.2),params)) do
                    if p~=state.soilPart and not p:IsDescendantOf(state.soilPart) then return false end
                end
            end
            local surface=soilSurface(soil)
            return surface~=nil and not namedCrop(surface.Instance) and (not state.islandName or surface.Instance==state.soilPart)
        end
        local function plant()
        if not emptyOriginalSoil() then
            return plantResult("Solo original ocupado ou nao carregado; aguardando.",false)
        end
        seedList=seeds(c,species)
        if #seedList==0 then
            local waitUntil=os.clock()+2
            repeat
                if not alive(token,c) then return "Cancelado.",false end
                seedList=seeds(c,species)
                if #seedList>0 then break end
                Run.Heartbeat:Wait()
            until os.clock()>=waitUntil
        end
        if #seedList==0 then return plantResult("Colhido, mas sementes nao encontradas.",false) end
        local lastPlantFailure="sem confirmacao de plantio"
        for attempt=1,3 do
            if not alive(token,c) or not preferences.taskEnabled.wheat then return "Cancelado.",false end
            if clicked and newCropAtSoil() then
                if waitEvidence(0.8,nil,nil)=="crop" then return plantResult("Replantio: nova cultura observada.",true) end
            end
            if attempt>1 and (not fast or attempt==3) then
                say("REPLANTIO: procurando outro apoio | "..attempt.."/3")
                repositionPlant(attempt)
                if not alive(token,c) then return "Cancelado.",false end
            end
            say("REPLANTIO: Wheat Seeds | tentativa "..attempt.."/3")
            seedList=seeds(c,species)
            local seed=table.find(seedList,equipped(c)) and equipped(c) or seedList[1]
            if not seed then return plantResult("Sem sementes para replantar.",false) end
            if not (mode and mode.enabled and mode.seed==seed and equipped(c)==seed) and not selectTool(token,c,seed) then
                if not alive(token,c) then return "Cancelado.",false end
                lastPlantFailure="sementes nao permaneceram equipadas"
                task.wait(0.12)
                continue
            end
            if (soil-r.Position).Magnitude>10 then
                lastPlantFailure="solo original fora de alcance"
                continue
            end
            if mode then mode.seed=seed end
            local aligned,reason=aimPlant(seed)
            if not aligned then
                fastPlant=false
                lastPlantFailure=reason
                reticleColor(Color3.fromRGB(255,95,95))
                api.cleanup()
                continue
            end
            local x,y=aligned.x,aligned.y
            usedLayer=aligned.layer
            local beforePlant=amount(seed)
            if clicked and newCropAtSoil() and waitEvidence(0.8,nil,nil)=="crop" then
                api.cleanup();return plantResult("Replantio: nova cultura observada.",true)
            end
            if not alive(token,c) or not preferences.taskEnabled.wheat or equipped(c)~=seed then lastPlantFailure="semente desequipada ou trigo OFF";continue end
            if not emptyOriginalSoil() then
                if clicked and waitEvidence(0.8,nil,nil)=="crop" then return plantResult("Replantio: nova cultura observada.",true) end
                return plantResult("Solo original ocupado ou nao carregado; aguardando.",false)
            end
            snapshotSoil()
            beforePlant=amount(seed)
            -- Checagem imediatamente antes do clique, inclusive fallback.
            if not safeCursor(x,y) or (aligned.verify and not aligned.verify()) then
                if mode then mode.enabled=false end
                lastPlantFailure="HUD ou cursor bloqueando plantio; clique nao enviado"
                api.cleanup()
                continue
            end
            reticleColor(Color3.fromRGB(70,255,145))
            local press={x=x,y=y}
            heldAttack=press
            local ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
            if ok then clicked=true;state.clickUncertain=true end
            local releaseAt=os.clock()+(fast and 0.05 or 0.18)
            repeat Run.Heartbeat:Wait() until os.clock()>=releaseAt or not alive(token,c) or equipped(c)~=seed
            local released=releaseAttack(press)
            if not alive(token,c) then return "Cancelado.",false end
            -- Mantem a mira de primeira pessoa ate verificar o replantio.
            -- Mesmo erro de envio pode ter gerado acao; verifica antes de repetir.
            -- Repete clique somente apos ausencia de muda e estoque
            -- numerico inalterado; resposta incerta permanece bloqueada.
            local evidence=waitEvidence(fast and 0.75 or 1.5,beforePlant,seed)
            if evidence=="crop" then return plantResult("Replantio: nova cultura observada.",true) end
            if evidence=="consumed" then
                -- Consumo confirmado + muda nova: estabilidade de 250ms.
                -- Sem consumo conhecido, conserva os 450ms anteriores.
                if waitEvidence(3,nil,nil,true)=="crop" then
                    return plantResult("Replantio: nova cultura observada.",true)
                end
                return plantResult("Semente consumida; plantio sem confirmacao visual.",false)
            end
            if evidence=="cancelled" then return "Cancelado.",false end
            if evidence=="unknown" or evidence=="desequipped" or beforePlant==nil or amount(seed)~=beforePlant then
                if waitEvidence(3,nil,nil)=="crop" then return plantResult("Replantio: nova cultura observada.",true) end
                return plantResult("Estoque incerto; nao repete clique de plantio.",false)
            end
            fastPlant=false
            if attempt>=2 then fast=false end
            if usedLayer then successfulLayers[usedLayer]=nil end
            if not ok or not released then
                lastPlantFailure="falha no envio do clique"
            else
                lastPlantFailure="clique sem nova cultura e estoque inalterado"
            end
            -- Sem nova cultura e estoque numerico inalterado: permite outra tentativa.
            state.clickUncertain=false
        end
        return plantResult("Replantio falhou: "..lastPlantFailure.." (3 tentativas).",false)
        end
        -- Reativar ARVORES retoma a pendencia deste mesmo ponto, sem F extra.
        state.resume=function(newToken,newC,newH,newR)
            token,c,h,r=newToken,newC,newH,newR
            if mode then mode.enabled=false end
            fast=false
            if not preferences.taskEnabled.wheat then return "Trigo desativado.",false end
            if not api.rebindSoil(state) then
                return "Ilha/solo descarregado; aguardando.",false
            end
            if obj:IsDescendantOf(World) then
                if not confirmed and not state.clickUncertain then
                    state.kind="checked"
                    authorizedWheat[obj]=true
                    return "Colheita nao confirmada; trigo ainda presente.",false
                end
                return "Trigo original ainda presente; aguardando.",false
            end
            if state.clickUncertain then
                if clicked and newCropAtSoil() and waitEvidence(0.8,nil,nil)=="crop" then
                    return plantResult("Replantio tardio confirmado.",true)
                end
                -- Sem limite definitivo: so repete depois de confirmar o mesmo solo vazio.
                if not emptyOriginalSoil() then return "Solo original nao confirmado vazio.",false end
                local untilAt=os.clock()+1.2
                repeat
                    Run.Heartbeat:Wait()
                    if not alive(token,c) or not emptyOriginalSoil() then return "Solo alterado; aguardando.",false end
                until os.clock()>=untilAt
                state.recoveryAttempts=(state.recoveryAttempts or 0)+1
                state.clickUncertain=false
            end
            if (soil-r.Position).Magnitude>7 then
                if not repositionPlant(2) then return "Sem rota ate o solo pendente.",false end
            end
            return plant()
        end
        if recovery then return state.resume(token,c,h,r) end
        -- Callback de recuperacao instalado antes do primeiro F.
        doHarvest()
        if not alive(token,c) or not confirmed then api.cleanup();return "Colheita incerta; solo mantido em verificacao.",false end
        return plant()
    end
    local function harvestBerry(token,c,h,r,entry)
        local obj,part=entry.obj,entry.part
        -- Um F por visita. Nenhuma semente, clique ou estado de replantio.
        if not berryReady(obj) then return "Berry: aguardando maturidade." end
        berryRetry[obj]=os.clock()+60
        stopWalk()
        if not walkToCrop(token,c,h,r,entry) or not alive(token,c) then
            berryRetry[obj]=os.clock()+30
            return "Berry: rota indisponivel; nova verificacao em 30s."
        end
        stopWalk()
        if not api.berryUnderCursor(obj) and not checkCrop(token,c,h,r,entry) then
            local structured=api.berryStage(obj)
            berryRetry[obj]=os.clock()+(structured and 15 or 60)
            if not structured then api.berryReject(obj) end
            return structured and "Berry: F indisponivel; reavalia fase em 15s." or "Berry: sem F; bloqueado ate mudar de estado."
        end
        if not preferences.taskEnabled.berry or not alive(token,c) or not cropAvailable(obj,part) or not berryReady(obj) then return "Berry: indisponivel ou OFF." end
        -- A verificacao de interacao acima ja confirmou F Harvest no alvo.
        local function stock()
            local total=0
            for _,tool in ipairs(inventory(c)) do
                local name=norm(tool.Name)
                local display=tool:FindFirstChild("DisplayName")
                local label=display and display:IsA("StringValue") and norm(display.Value) or ""
                if name=="redberry" or name=="redberries" or label=="redberry" or label=="redberries" then
                    total+=amount(tool) or 1
                end
            end
            return total
        end
        local before=stock()
        local structured,_,beforeStage=api.berryStage(obj)
        local okSig,beforeSig=pcall(api.berrySignature,obj)
        if not okSig then beforeSig=nil end
        local prompt=entry.prompt
        local hold=prompt and math.max(0.08,prompt.HoldDuration+0.05) or 0.12
        if not preferences.taskEnabled.berry then return "Berry: OFF." end
        if hold>2 then return "Berry: interacao longa nao suportada." end
        say("RED BERRY BUSH: F Harvest")
        if not tap(token,c,Enum.KeyCode.F,hold) then return "Berry: envio F incerto." end
        if structured then
            -- Confirma a transicao da fase ou o aumento do inventario.
            -- Nenhum temporizador de crescimento inferido e usado.
            local untilAt=os.clock()+3
            repeat
                if not alive(token,c) then return "Cancelado." end
                local known,ripe,stage=api.berryStage(obj)
                if stock()>before or (known and stage~=nil and stage~=beforeStage and not ripe) then
                    berryRetry[obj]=os.clock()+1
                    return "Berry: colhido | aguardando Harvestable true."
                end
                Run.Heartbeat:Wait()
            until os.clock()>=untilAt
            berryRetry[obj]=os.clock()+15
            return "Berry: F enviado; fase/coleta nao confirmada."
        end
        local deadline=os.clock()+2
        repeat
            if not alive(token,c) then return "Cancelado." end
            if stock()>before or not cropAvailable(obj,part) or obj:GetAttribute("Depleted")==true
                or (prompt and (not prompt.Parent or not prompt.Enabled)) then
                berryRetry[obj]=os.clock()+60
                -- Aguarda a atualizacao visual, mas aprende somente apos coleta confirmada.
                local confirmed=stock()>before or obj:GetAttribute("Harvested")==true or obj:GetAttribute("Depleted")==true
                if confirmed and beforeSig and obj:IsDescendantOf(World) then
                    -- O primeiro estado depois de F pode ser transitorio.
                    -- Exige a mesma assinatura vazia por 1s antes de salvar.
                    local untilAt=os.clock()+4
                    local lastSig,since
                    repeat
                        local ok,afterSig=pcall(api.berrySignature,obj)
                        if ok and afterSig and afterSig~=beforeSig then
                            if afterSig~=lastSig then lastSig=afterSig;since=os.clock() end
                            if os.clock()-since>=1 then
                                api.berryLearn(beforeSig,afterSig)
                                api.berryReject(obj)
                                berryRetry[obj]=os.clock()+10
                                break
                            end
                        else lastSig=nil;since=nil end
                        task.wait(0.15)
                    until not alive(token,c) or os.clock()>=untilAt
                    if not api.berryLearningStatus then api.berryLearningStatus="sem mudanca replicada estavel" end
                end
                return "Berry: colheita observada."
            end
            Run.Heartbeat:Wait()
        until os.clock()>=deadline
        berryRetry[obj]=os.clock()+60
        api.berryReject(obj)
        return "Berry: F enviado; coleta sem confirmacao."
    end
    function api.petCow(token,c,h,r,entry)
        local obj,part=entry.obj,entry.part
        api.cowRetry[obj]=os.clock()+12
        local deadline=os.clock()+35
        local order=preferences.priority
        local function valid()
            return alive(token,c) and preferences.taskEnabled.cow and preferences.priority==order and os.clock()<deadline
                and api.cowReady(obj,r)==true and part:IsDescendantOf(obj)
        end
        local offset=floorOffset(c,h,r)
        local p=rayParams(c)
        local exclude=p.FilterDescendantsInstances;table.insert(exclude,obj);p.FilterDescendantsInstances=exclude
        local function visibleFrom(eye)
            for _,target in ipairs({obj:FindFirstChild("head") or part,obj:FindFirstChild("cow") or part,part}) do
                if target:IsA("BasePart") then
                    local delta=target.Position-eye
                    if delta.Magnitude>0.05 then
                        local params=rayParams(c);params.RespectCanCollide=false
                        local hit=World:Raycast(eye,delta.Unit*(delta.Magnitude+0.2),params)
                        if hit and hit.Instance:IsDescendantOf(obj) then return true end
                    end
                end
            end
            return false
        end
        local function animalFloor()
            local pos=part.Position
            local hit=World:Raycast(pos+Vector3.new(0,0.4,0),Vector3.new(0,-10,0),p)
            return hit and hit.Normal.Y>=0.5 and hit.Position.Y or nil
        end
        local function arrived()
            if not valid() or surfaceDistance(part,r.Position)>3.5 then return false end
            local floor=animalFloor()
            return floor and math.abs(r.Position.Y-offset-floor)<=1.5 and visibleFrom(r.Position+Vector3.new(0,1.2,0))
        end
        local function makePath(from,to)
            local path=Pathfinding:CreatePath({AgentRadius=1.5,AgentHeight=math.max(4,offset+1),AgentCanJump=true,AgentCanClimb=true,WaypointSpacing=2})
            local ok=pcall(function() path:ComputeAsync(from,to) end)
            if ok and path.Status==Enum.PathStatus.Success and #path:GetWaypoints()>0 then return path end
            path:Destroy()
            return nil
        end
        stopWalk()
        travelCamera()
        local initialFloor=World:Raycast(r.Position,Vector3.new(0,-(offset+3),0),p)
        local origin=initialFloor and initialFloor.Position or (r.Position-Vector3.new(0,offset,0))
        local attempt=0
        while valid() and not arrived() and attempt<5 do
            attempt+=1
            local snapshot=part.Position
            local floor=animalFloor()
            if not floor then break end
            local dir=Vector3.new(r.Position.X-snapshot.X,0,r.Position.Z-snapshot.Z)
            dir=dir.Magnitude>0.1 and dir.Unit or Vector3.new(1,0,0)
            local candidates={}
            local overlap=OverlapParams.new()
            overlap.FilterType=Enum.RaycastFilterType.Exclude
            overlap.FilterDescendantsInstances=platform and {c,platform} or {c}
            overlap.RespectCanCollide=true
            for _,angle in ipairs({0,45,-45,90,-90,135,-135,180}) do
                local side=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(dir)
                for _,gap in ipairs({1.4,2,2.8,3.4}) do
                    local base=snapshot+side*gap
                    -- Origem abaixo da borda: nao confunde o topo do bloco com o fundo.
                    local hit=World:Raycast(Vector3.new(base.X,floor+1.8,base.Z),Vector3.new(0,-4,0),p)
                    if hit and hit.Normal.Y>=0.5 and math.abs(hit.Position.Y-floor)<=0.8 then
                        local stand=hit.Position+Vector3.new(0,offset+0.12,0)
                        local size=Vector3.new(math.max(1.6,r.Size.X),math.max(2,r.Size.Y),math.max(1.2,r.Size.Z))
                        if surfaceDistance(part,stand)<=3.5 and visibleFrom(stand+Vector3.new(0,1.2,0))
                            and #World:GetPartBoundsInBox(CFrame.new(stand),size,overlap)==0 then
                            candidates[#candidates+1]={pos=hit.Position,score=(stand-r.Position).Magnitude}
                        end
                    end
                end
            end
            table.sort(candidates,function(a,b) return a.score<b.score end)
            local progressed=false
            for i=1,math.min(12,#candidates) do
                if not valid() or arrived() or (part.Position-snapshot).Magnitude>2.5 then break end
                local dest=candidates[i].pos
                local lower=origin.Y-dest.Y>1.8
                local path=makePath(r.Position,dest+Vector3.new(0,0.1,0))
                if lower then
                    -- Nao desce a um ponto sem rota de retorno calculada.
                    local back=makePath(dest+Vector3.new(0,0.2,0),origin+Vector3.new(0,0.1,0))
                    if not back then
                        if path then path:Destroy();path=nil end
                        continue
                    end
                    back:Destroy()
                end
                if path then
                    if not valid() then path:Destroy();break end
                    if lower then entry.cowExit=origin;api.cowNarrow=true end
                    local legEnd=os.clock()+8
                    local route={harvest=true,owns=function() return alive(token,c) end,arrived=arrived}
                    route.valid=function()
                        return valid() and (arrived() or (os.clock()<legEnd and (part.Position-snapshot).Magnitude<2.5))
                    end
                    say(lower and "VACA: descendo ao piso inferior" or "VACA: acompanhando")
                    local before=r.Position
                    walkPath(token,c,h,r,obj,part,path,path:GetWaypoints(),route)
                    stopWalk()
                    if arrived() then break end
                    if (r.Position-before).Magnitude>1 then progressed=true;break end
                elseif lower and (Vector3.new(dest.X-r.Position.X,0,dest.Z-r.Position.Z)).Magnitude<=5
                    and r.Position.Y-offset-dest.Y<=7 then
                    -- Queda curta, sem TP: exige corredor livre, fundo real e retorno.
                    local delta=Vector3.new(dest.X-r.Position.X,0,dest.Z-r.Position.Z)
                    local clear=delta.Magnitude>0.25 and not World:Blockcast(CFrame.new(r.Position),Vector3.new(1.5,2,1.5),delta,rayParams(c))
                    if clear then
                        local feet=r.Position.Y-offset
                        for j=1,math.max(1,math.ceil(delta.Magnitude/0.5)) do
                            local probe=r.Position+delta*(j/math.max(1,math.ceil(delta.Magnitude/0.5)))
                            local hit=World:Raycast(probe,Vector3.new(0,-(offset+7),0),p)
                            if not hit or hit.Normal.Y<0.5 or feet-hit.Position.Y>7 then clear=false;break end
                        end
                    end
                    if clear and valid() then
                        entry.cowExit=origin;api.cowNarrow=true;routeDescending=true
                        goalCharacter=c;goal=dest
                        local untilAt=os.clock()+5
                        say("VACA: descida curta validada")
                        repeat Run.Heartbeat:Wait()
                        until arrived() or not valid() or os.clock()>=untilAt
                        stopWalk()
                        progressed=true
                        break
                    end
                end
            end
            if not progressed and not arrived() then task.wait(0.15) end
        end
        -- Se o fundo for inacessivel, ainda tenta Pet da borda apenas com visada real.
        if not arrived() and not (valid() and surfaceDistance(part,r.Position)<=5 and visibleFrom(r.Position+Vector3.new(0,1.2,0))) then
            api.cowRetry[obj]=os.clock()+60
            return "Vaca: sem rota segura para o piso inferior."
        end
        local function interaction()
            if not valid() or surfaceDistance(part,r.Position)>5 then return nil end
            local cam=World.CurrentCamera
            if not cam then return nil end
            local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
            local params=rayParams(c);params.RespectCanCollide=false
            local hit=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(25),params)
            if not hit or not hit.Instance:IsDescendantOf(obj) then return nil end
            for _,desc in ipairs(obj:GetDescendants()) do
                if desc:IsA("ProximityPrompt") and desc.Enabled and desc.KeyboardKeyCode==Enum.KeyCode.F and api.petAction(desc.ActionText)
                    and (part.Position-r.Position).Magnitude<=desc.MaxActivationDistance then return math.max(0.08,desc.HoldDuration+0.05) end
            end
            for _,desc in ipairs(obj:GetDescendants()) do
                if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc:FindFirstAncestorWhichIsA("BillboardGui") and textVisible(desc) and api.petLabel(desc.Text) then return 0.12 end
            end
            local pg=me:FindFirstChildOfClass("PlayerGui")
            if pg then
                for _,desc in ipairs(pg:GetDescendants()) do
                    if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and textVisible(desc)
                        and api.petLabel(desc.Text) then return 0.12 end
                end
            end
            return nil
        end
        api.cleanup()
        if not travelCamera(true) then return "Vaca: camera indisponivel." end
        aiming=true
        Run:BindToRenderStep(aimName,Enum.RenderPriority.Camera.Value+2,function()
            if not valid() then return end
            local target=obj:FindFirstChild("head") or part
            if not target:IsA("BasePart") then target=part end
            local cam=World.CurrentCamera
            if cam then
                rotateToward(r,target.Position)
                mining.aimView(c,r,target.Position)
            end
        end)
        Run.RenderStepped:Wait()
        local cam=World.CurrentCamera
        if cam then pcall(function() vim:SendMouseMoveEvent(math.floor(cam.ViewportSize.X/2+0.5),math.floor(cam.ViewportSize.Y/2+0.5),game) end) end
        local untilAt=os.clock()+1.5
        local hold,since
        repeat
            local found=interaction()
            if found and found<=2 then
                since=since or os.clock()
                if os.clock()-since>=0.15 then hold=found;break end
            else since=nil end
            Run.Heartbeat:Wait()
        until not valid() or os.clock()>=untilAt
        local ready,_,flag,key=api.cowReady(obj,r)
        if not hold or not valid() or not ready or not interaction() then
            if key and flag then api.cowCycles[key]={last=flag.Value,retryAt=os.clock()+120} end
            api.cowRetry[obj]=os.clock()+120
            return "Vaca: elegivel por LastPet, mas sem F Pet; reavaliar em 120s."
        end
        -- Somente Pet. Uma tentativa por visita; LastPet confirma carinho.
        local before=flag.Value
        api.cowCycles[key]={last=before,retryAt=os.clock()+120}
        say("VACA: F Pet")
        local sent=tap(token,c,Enum.KeyCode.F,hold)
        api.cleanup()
        local waitUntil=os.clock()+4
        repeat
            if not alive(token,c) then return "Vaca: cancelado; F nao sera repetido agora." end
            if flag:IsDescendantOf(obj) and obj:IsDescendantOf(World) and flag.Value>before then
                api.cowCycles[key]=nil
                return "Vaca: carinho confirmado | LastPet atualizado."
            end
            Run.Heartbeat:Wait()
        until os.clock()>=waitUntil
        return sent and "Vaca: F Pet enviado; LastPet nao confirmado." or "Vaca: F Pet incerto."
    end
    function api.exitCow(token,c,h,r,entry)
        local dest=entry.cowExit
        if not dest or not alive(token,c) then return true end
        local offset=floorOffset(c,h,r)
        if r.Position.Y-offset>=dest.Y-1.2 then return true end
        travelCamera()
        local deadline=os.clock()+15
        local function owns() return alive(token,c) end
        local function arrived() return owns() and r.Position.Y-offset>=dest.Y-1.2 end
        local route={harvest=true,owns=owns,arrived=arrived,valid=function() return owns() and os.clock()<deadline end}
        for attempt=1,3 do
            if not route.valid() or arrived() then break end
            local path=Pathfinding:CreatePath({AgentRadius=1.5,AgentHeight=math.max(4,offset+1),AgentCanJump=true,AgentCanClimb=true,WaypointSpacing=2})
            local ok=pcall(function() path:ComputeAsync(r.Position,dest+Vector3.new(0,0.1,0)) end)
            if ok and route.valid() and path.Status==Enum.PathStatus.Success and #path:GetWaypoints()>0 then
                say("VACA: retornando ao piso superior")
                walkPath(token,c,h,r,entry.obj,entry.part,path,path:GetWaypoints(),route)
            else path:Destroy() end
            if owns() then stopWalk() end
        end
        return arrived()
    end
    local function runBatch(token,c,h,r)
        -- Uma pendencia pode existir mesmo sem trigo registrado no ponto.
        -- Nao deixa o grupo inteiro bloqueado enquanto corta outras arvores.
        for key,state in pairs(plotStates) do
            if preferences.taskEnabled.wheat and state.kind=="replant_pending" and (state.retryAt or 0)<=os.clock() then
                batchToken=token
                stopWalk()
                local repaired=false
                local message="Colheita/plantio anterior incerto; verifique o solo original."
                if state.soil and state.soilPart and state.cropParent and api.rebindSoil(state) then
                    initRegistry()
                    for _,child in ipairs(state.cropParent:GetChildren()) do if wheatName(child.Name) then register(child) end end
                    for crop in pairs(registered) do
                        local anchor=partOf(crop)
                        if api.species(crop)==(state.species or "wheat") and crop~=state.oldCrop and crop.Parent==state.cropParent and anchor and crop:IsDescendantOf(World)
                            and not crop:FindFirstAncestorWhichIsA("Tool") then
                            local d=anchor.Position-state.soil
                            if Vector3.new(d.X,0,d.Z).Magnitude<=0.85 and math.abs(d.Y)<=5 then
                                local ready,growing,_,shape,stage=growthInfo(crop)
                                if stage~=nil or ready or growing then
                                    state.kind="replanted"
                                    repaired=true;message="Muda no solo pendente confirmada."
                                    break
                                end
                            end
                        end
                    end
                end
                if not repaired then
                    local ok,result,planted
                    if state.resume then ok,result,planted=pcall(state.resume,token,c,h,r)
                    elseif api.rebindSoil(state) then
                        local entry={obj=state.oldCrop,part=state.oldPart or state.soilPart,key=key,shape=state.shape,stage=state.stage,species=state.species or "wheat"}
                        ok,result,planted=pcall(harvestOne,token,c,h,r,entry,state.original,{enabled=false},state)
                    else ok,result=true,"Ilha/solo descarregado; aguardando." end
                    if not alive(token,c) then return true end
                    message=ok and tostring(result) or tostring(result)
                    repaired=ok and planted==true and state.kind=="replanted"
                end
                api.cleanup()
                releaseAttack(heldAttack)
                if not alive(token,c) then return true end
                if repaired and state.original and selectTool(token,c,state.original) then
                    lastScan=-math.huge
                    say("REPLANTIO: pendencia resolvida")
                    return true
                end
                state.retryAt=os.clock()+math.min(60,8+4*(state.recoveryAttempts or 0))
                stopWalk()
                if state.original and equipped(c)~=state.original then selectTool(token,c,state.original) end
                if not alive(token,c) then return true end
                say(message.." | pendentes: "..api.pendingCount().." | nova verificacao programada")
                task.wait(0.35)
                return true
            end
        end
        if not api.pending(token,c,r) then return false end
        local entry=pendingCrop
        pendingCrop=nil
        if not entry then return false end
        if entry.cow then
            if not preferences.taskEnabled.cow then return false end
            batchToken=token
            local ok,result=pcall(api.petCow,token,c,h,r,entry)
            api.cleanup()
            if alive(token,c) then
                stopWalk()
                local returned,exitOK=pcall(api.exitCow,token,c,h,r,entry)
                if not returned or not exitOK then result=tostring(result).." | retorno nao confirmado" end
            end
            api.cowNarrow=false
            if alive(token,c) then
                stopWalk()
                travelCamera()
                say(ok and tostring(result) or ("Erro vaca: "..tostring(result)))
                lastScan=-math.huge
                task.wait(0.2)
            end
            return true
        end
        if entry.berry then
            if not preferences.taskEnabled.berry then return false end
            batchToken=token
            local ok,result=pcall(harvestBerry,token,c,h,r,entry)
            if alive(token,c) then
                stopWalk()
                api.berryLastResult=ok and tostring(result) or ("Erro Berry: "..tostring(result))
                say(api.berryLastResult.." | ARVORES ON")
                lastScan=-math.huge
                task.wait(0.2)
            end
            return true
        end
        local original=equipped(c)
        if not preferences.taskEnabled.wheat or not axeName(original) then return false end
        batchToken=token
        local batchPriority=preferences.priority
        local batch=entry.batch or {entry}
        local remaining=table.clone(batch)
        local done=0
        local failed={}
        local retried={}
        local lastFailure
        local total=#remaining
        local mode={enabled=true}
        if entry.needsProbe then
            local checked=0
            -- Verifica todos primeiro. Nenhum F e enviado nesta etapa.
            for _,item in ipairs(batch) do
                if not alive(token,c) then return true end
                if batchPriority~=preferences.priority then stopWalk();lastScan=-math.huge;return true end
                stopWalk()
                say("TRIGO: verificando grupo "..(checked+1).."/"..total)
                local reached=walkToCrop(token,c,h,r,item)
                if not alive(token,c) then return true end
                stopWalk()
                local ready=reached and checkCrop(token,c,h,r,item)
                api.cleanup()
                travelCamera()
                if not alive(token,c) then return true end
                local _,_,prompt,shape,stage,stageKey,maximum=growthInfo(item.obj)
                item.shape=shape or item.shape;item.prompt=prompt or item.prompt
                item.stage=stage;item.stageKey=stageKey;item.maximum=maximum
                if not ready then
                    probeStates[item.key]={shape=item.shape,nextAt=os.clock()+12}
                    -- Sem F em nenhuma planta ate o grupo inteiro estar confirmado.
                    stopWalk();lastScan=-math.huge
                    say("TRIGO: aguardando canteiro inteiro | "..(reached and "planta nao confirmada" or "sem rota"))
                    task.wait(0.3)
                    return true
                else
                    probeStates[item.key]=nil
                    checked+=1
                end
            end
            -- O grupo inteiro mostrou F Harvest nesta visita.
            -- Aprende nivel final somente apos F e colheita confirmada,
            -- nao apenas pela aparicao do texto de interacao.
        end
        -- Autoriza somente o lote integralmente confirmado, por instancia.
        for _,item in ipairs(batch) do
            if cropAvailable(item.obj,item.part) then authorizedWheat[item.obj]=true end
        end
        -- Congela o lote maduro no inicio; replantar o primeiro nao bloqueia
        -- a colheita dos demais que ja estavam prontos.
        while #remaining>0 and alive(token,c) do
            if batchPriority~=preferences.priority then break end
            local closestIndex,closestDistance=1,math.huge
            for i,item in ipairs(remaining) do
                if item.part:IsDescendantOf(World) then
                    local distance=(item.part.Position-r.Position).Magnitude
                    if distance<closestDistance then closestIndex,closestDistance=i,distance end
                end
            end
            local item=table.remove(remaining,closestIndex)
            if not cropAvailable(item.obj,item.part) then
                authorizedWheat[item.obj]=nil
                table.insert(failed,item)
                lastFailure="Cultura indisponivel ou removida."
                continue
            end
            stopWalk()
            say("COLHEITA: lote "..(done+1).."/"..total)
            local ok,result,planted=pcall(function()
                local reached=walkToCrop(token,c,h,r,item)
                if not alive(token,c) then return "Cancelado." end
                stopWalk()
                if not reached then
                    ignoredCrops[item.obj]=os.clock()+60
                    ignoredPlots[item.key]=os.clock()+60
                    return "Sem rota ate Wheat."
                end
                return harvestOne(token,c,h,r,item,original,mode)
            end)
            if not alive(token,c) then break end
            api.cleanup()
            releaseAttack(heldAttack)
            reticleColor(Color3.new(1,1,1))
            local state=plotStates[item.key]
            -- Nao equipa machado antes de verificar a pendencia.
            if state and state.kind=="replant_pending" then
                state.retryAt=os.clock()+8
                stopWalk()
                lastFailure=ok and tostring(result) or ("Erro replantio: "..tostring(result))
                table.insert(failed,item)
                say(lastFailure.." | solo em verificacao; seguindo outras plantas")
                -- O solo incerto fica bloqueado, mas nao o lote inteiro.
                continue
            elseif ok and planted then
                authorizedWheat[item.obj]=nil
                done+=1
                say("COLHEITA: lote "..done.."/"..total.." replantado")
            else
                lastFailure=ok and tostring(result) or ("Erro colheita: "..tostring(result))
                -- Revisita uma vez no fim do lote, somente se nenhum F
                -- incerto foi enviado e a cultura ainda esta presente.
                if (retried[item.obj] or 0)<2 and cropAvailable(item.obj,item.part)
                    and (not state or state.kind~="replant_pending") then
                    retried[item.obj]=(retried[item.obj] or 0)+1
                    mode.enabled=false
                    table.insert(remaining,item)
                    say("TRIGO: recuperacao "..retried[item.obj].."/2 | "..lastFailure)
                    task.wait(0.2)
                else
                    table.insert(failed,item)
                    say(lastFailure)
                end
            end
        end
        if alive(token,c) then
            stopWalk()
            if equipped(c)~=original and not selectTool(token,c,original) then
                stopWalk()
                say("ARVORES ON | aguardando machado")
                task.wait(0.7)
                return true
            end
            if #failed>0 then
                for _,item in ipairs(failed) do
                    ignoredCrops[item.obj]=os.clock()+3
                    ignoredPlots[item.key]=os.clock()+3
                end
                say("Lote incompleto: "..done.."/"..total.." replantados | "..#failed.." falhas\n"..(lastFailure or "Verifique o local.").." | retoma trigo restante")
                task.wait(0.35)
            else
                say("Lote finalizado: "..done.."/"..total.." replantados | retomando arvores")
            end
            lastScan=-math.huge
        end
        return true
    end
    function api.run(token,c,h,r)
        local ok,result=pcall(runBatch,token,c,h,r)
        if batchToken==token then batchToken=nil end
        if not ok then error(result) end
        return result
    end
    api.selectTool=selectTool
    api.canCut=function(c) if mining.isRockMode() then return mining.tool(equipped(c)) end;return axeName(equipped(c)) end
    api.equipAxe=function(token,c,h)
        if not alive(token,c) then return false end
        local accepts=mining.isRockMode() and mining.tool or axeName
        if accepts(equipped(c)) then return true end
        stopWalk()
        if UIS:GetFocusedTextBox() then return false end
        local axes={}
        for _,tool in ipairs(inventory(c)) do
            if accepts(tool) then table.insert(axes,tool) end
        end
        if #axes==0 then
            say(mining.isRockMode() and "PEDRAS ON | nenhuma Pickaxe no inventario" or "ARVORES ON | nenhum Axe no inventario")
            return false
        end
        table.sort(axes,function(a,b) return a.Name:lower()<b.Name:lower() end)
        for _,axe in ipairs(axes) do
            if not alive(token,c) or UIS:GetFocusedTextBox() then return false end
            say((mining.isRockMode() and "PEDRAS: equipando " or "ARVORES: equipando ")..axe.Name)
            if selectTool(token,c,axe) and equipped(c)==axe then return true end
            -- Alternativa normal para um machado fora dos slots 1-9.
            local bag=me:FindFirstChildOfClass("Backpack")
            if alive(token,c) and not UIS:GetFocusedTextBox() and bag and axe.Parent==bag then
                local ok=pcall(function() h:EquipTool(axe) end)
                if ok then
                    local deadline=os.clock()+0.65
                    local since
                    repeat
                        if not alive(token,c) then return false end
                        if equipped(c)==axe then
                            since=since or os.clock()
                            if os.clock()-since>=0.2 then return true end
                        else since=nil end
                        Run.Heartbeat:Wait()
                    until os.clock()>=deadline
                end
            end
        end
        say(mining.isRockMode() and "PEDRAS ON | aguardando Picareta" or "ARVORES ON | aguardando equipagem de Axe")
        return false
    end
    api.aimAt=aim
    return api
end
harvest=createHarvest()

-- A proximidade do tronco sozinha nao confirma um ponto de corte.
-- Procura apoios ao redor do tronco, em alturas diferentes; sem TP adicional.
local function recoverTreeStand(token,c,h,r,obj,part,alternate)
    local function valid()
        return current(token) and me.Character==c and h.Health>0
            and usableTree(obj) and part:IsDescendantOf(World)
            and not (harvest and harvest.pending(token,c,r))
    end
    if not valid() then return false end
    if mining.isRockMode() then
        if not alternate and mining.visibleFrom(c,obj,part,r.Position) then return true end
        if alternate then mining.rejectStand(obj,r.Position) end
        local path,points=mining.approach(token,c,h,r,obj,part,2)
        if not path then return false end
        local route={harvest=true,mining=true,valid=valid,owns=function() return current(token) and me.Character==c end}
        local dest=points[#points].Position
        route.arrived=function()
            return valid() and (r.Position-(dest+Vector3.new(0,floorOffset(c,h,r),0))).Magnitude<=2.5 and mining.visibleFrom(c,obj,part,r.Position)
        end
        local reached=walkPath(token,c,h,r,obj,part,path,points,route)
        if route.owns() then stopWalk() end
        return reached or (valid() and mining.visibleFrom(c,obj,part,r.Position))
    end
    local offset=floorOffset(c,h,r)
    local head=c:FindFirstChild("Head")
    local eyeOffset=head and head:IsA("BasePart") and math.clamp(head.Position.Y-r.Position.Y,0.5,3) or 1.5
    local floorRay=rayParams(c)
    local excluded=floorRay.FilterDescendantsInstances
    table.insert(excluded,obj)
    floorRay.FilterDescendantsInstances=excluded
    local overlap=OverlapParams.new()
    overlap.FilterType=Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances=rayParams(c).FilterDescendantsInstances
    overlap.RespectCanCollide=true
    overlap.MaxParts=20
    local lock={token=token,c=c,h=h,r=r,obj=obj,part=part}
    local function visibleFrom(pos)
        local origin=pos+Vector3.new(0,eyeOffset,0)
        local half=part.Size*0.5
        local localEye=part.CFrame:PointToObjectSpace(origin)
        local y=math.clamp(localEye.Y,-half.Y*0.85,half.Y*0.85)
        local params=aimParams(lock)
        for _,dy in ipairs({0,0.7,-0.35,1.5,-1}) do
            local target=part.CFrame:PointToWorldSpace(Vector3.new(0,math.clamp(y+dy,-half.Y*0.85,half.Y*0.85),0))
            local dir=target-origin
            if dir.Magnitude>0.05 and (mining.isRockMode() or dir.Unit.Y>=-MAX_DOWN) then
                local hit=World:Raycast(origin,dir.Unit*math.min(12,dir.Magnitude+1),params)
                if hit and (mining.isRockMode() and isTrunkHit(hit,lock) or (hit.Instance==part or (hit.Instance:IsDescendantOf(obj) and trunkName(hit.Instance.Name))) and math.abs(hit.Normal.Y)<0.95 and hit.Position.Y>=pos.Y-offset+0.45)
                    and (hit.Position-pos).Magnitude<=6 then return true end
            end
        end
        return false
    end
    if not alternate and visibleFrom(r.Position) and nearTree(r,part,obj) then return true end
    local horizontal=Vector3.new(r.Position.X-part.Position.X,0,r.Position.Z-part.Position.Z)
    local outward=horizontal.Magnitude>0.05 and horizontal.Unit or Vector3.new(1,0,0)
    local candidates={}
    local angles={0,30,-30,60,-60,90,-90,135,-135,180}
    for _,angle in ipairs(angles) do
        local dir=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(outward)
        local localDir=part.CFrame:VectorToObjectSpace(dir)
        local edge=math.min(part.Size.X/2/math.max(0.0001,math.abs(localDir.X)),part.Size.Z/2/math.max(0.0001,math.abs(localDir.Z)))
        for _,gap in ipairs(mining.isRockMode() and {1.4,2.1,3.2,4.2} or {2.1,3.2,4.2}) do
            local base=part.Position+dir*(edge+gap)
            local foot=r.Position.Y-offset
            local from=Vector3.new(base.X,math.max(foot+7,part.Position.Y-part.Size.Y/2+7),base.Z)
            local ground=World:Raycast(from,Vector3.new(0,-22,0),floorRay)
            if ground and ground.Normal.Y>=0.55 and not mining.treeSupport(ground.Instance) then
                local pos=Vector3.new(base.X,ground.Position.Y+offset+0.1,base.Z)
                local size=Vector3.new(math.max(1.6,r.Size.X),math.max(2,r.Size.Y),math.max(1.2,r.Size.Z))
                local bodyCenter=pos+Vector3.new(0,0.6,0)
                local change=(pos-r.Position).Magnitude
                if change>=1.3 and #World:GetPartBoundsInBox(CFrame.new(bodyCenter),size,overlap)==0 and visibleFrom(pos) then
                    table.insert(candidates,{pos=pos,foot=ground.Position+Vector3.new(0,0.1,0),
                        score=change+math.abs(pos.Y-r.Position.Y)*0.4+gap*0.3})
                end
            end
        end
    end
    table.sort(candidates,function(a,b) return a.score<b.score end)
    for i=1,math.min(6,#candidates) do
        if not valid() then return false end
        local dest=candidates[i]
        local route={harvest=true}
        route.valid=valid
        route.owns=function() return current(token) and me.Character==c end
        route.arrived=function()
            return valid() and (r.Position-dest.pos).Magnitude<=2
                and nearTree(r,part,obj) and visibleFrom(r.Position)
        end
        say("Arvores: contornando bloco | "..i.."/"..math.min(6,#candidates))
        local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=math.max(4,offset+1.5),AgentCanJump=true,AgentCanClimb=true,WaypointSpacing=4})
        local ok=pcall(function() path:ComputeAsync(r.Position,dest.foot) end)
        if not valid() then path:Destroy();return false end
        if ok and path.Status==Enum.PathStatus.Success then
            local points=path:GetWaypoints()
            if #points>0 then
                local reached=walkPath(token,c,h,r,obj,part,path,points,route)
                if not route.owns() then return false end
                stopWalk()
                if reached or route.arrived() then return true end
            else path:Destroy() end
        else path:Destroy() end
    end
    return false
end

-- Sai de uma copa apenas para piso real, sem TP nem desativar colisao.
function mining.escapeTree(token,c,h,r)
    local offset=floorOffset(c,h,r)
    local function support()
        local hit=World:Raycast(r.Position,Vector3.new(0,-(offset+2),0),rayParams(c))
        return hit and mining.treeSupport(hit.Instance)
    end
    local tree=support()
    if not tree then return false end
    if mining.escapeNext and os.clock()<mining.escapeNext then
        stopWalk();say("Recuperacao: aguardando saida segura da arvore");task.wait(0.4);return true
    end
    stopWalk()
    local origin=r.Position
    local foot=origin.Y-offset
    local p=rayParams(c)
    local candidates={}
    local overlap=OverlapParams.new()
    overlap.FilterType=Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances=p.FilterDescendantsInstances
    overlap.RespectCanCollide=true
    for i=0,15 do
        local angle=i*math.pi/8
        local dir=Vector3.new(math.cos(angle),0,math.sin(angle))
        for _,length in ipairs({3,5,7,9,12}) do
            local delta=dir*length
            local base=origin+delta
            local hit=World:Raycast(base,Vector3.new(0,-(offset+18),0),p)
            if hit and hit.Normal.Y>=0.5 and not mining.treeSupport(hit.Instance) and foot-hit.Position.Y>=0.7 and foot-hit.Position.Y<=14 then
                local stand=hit.Position+Vector3.new(0,offset+0.1,0)
                local size=Vector3.new(math.max(1.5,r.Size.X*0.85),math.max(2,r.Size.Y),math.max(1.2,r.Size.Z*0.85))
                local clear=not World:Blockcast(CFrame.new(origin),size,delta,p)
                if clear and #World:GetPartBoundsInBox(CFrame.new(stand),size,overlap)==0 then
                    local safe=true
                    for j=1,math.ceil(length) do
                        local probe=origin+delta*(j/math.ceil(length))
                        local below=World:Raycast(probe,Vector3.new(0,-(offset+14),0),p)
                        if not below or foot-below.Position.Y>14 then safe=false;break end
                    end
                    if safe then candidates[#candidates+1]={pos=stand,score=length+0.15*(foot-hit.Position.Y)} end
                end
            end
        end
    end
    table.sort(candidates,function(a,b) return a.score<b.score end)
    local function owns() return current(token) and me.Character==c and h.Health>0 end
    mining.escape=true
    for i=1,math.min(3,#candidates) do
        if not owns() then break end
        local target=candidates[i].pos
        goalCharacter=c;goal=target;routeDescending=true
        say("Recuperacao: descendo da arvore")
        local deadline=os.clock()+5
        repeat
            Run.Heartbeat:Wait()
            local real=World:Raycast(r.Position,Vector3.new(0,-(offset+1),0),rayParams(c))
            if real and not mining.treeSupport(real.Instance) and math.abs(r.Position.Y-offset-real.Position.Y)<0.9 then
                stopWalk();mining.escape=false;mining.escapeNext=nil;return true
            end
        until not owns() or os.clock()>=deadline
        if owns() then stopWalk() end
        -- Recalcula do ponto atual se a tentativa deslocou o personagem.
        if (r.Position-origin).Magnitude>1 then break end
    end
    mining.escape=false
    mining.escapeNext=os.clock()+8
    if owns() then stopWalk();say("Recuperacao: sem descida segura; nova tentativa em 8s") end
    return true
end
-- Patrulha nao altera a lista de prioridades nem ataca pedras desativadas.
function mining.anyEnabled()
    for id,on in pairs(preferences.mining.enabled) do
        if on and not preferences.mining.blacklist[id] then return true end
    end
    return false
end
function mining.fastTarget(c,h,r,candidates)
    local checked=0
    for _,entry in ipairs(candidates) do
        if entry.distance<=mining.searchRange and usableTree(entry.obj) and entry.part:IsDescendantOf(World) then
            if entry.distance<=mining.range and mining.visibleFrom(c,entry.obj,entry.part,r.Position) then return entry end
            if checked<10 then
                checked+=1
                local dest=mining.quickStand(c,h,r,entry.obj,entry.part)
                if dest then return entry,{Destroy=function() end},{{Position=dest,Action=Enum.PathWaypointAction.Walk}} end
            end
        end
    end
end
-- Nao deixa uma pedra perto de um trilho ser ignorada por exigir contorno.
-- Uma tentativa por ciclo, com espera por posicao; falha nao bloqueia o recurso todo.
function mining.localTarget(token,c,h,r,candidates)
    if os.clock()<(mining.nextLocalPlan or 0) then return nil end
    for _,entry in ipairs(candidates) do
        if entry.distance<=mining.searchRange and usableTree(entry.obj) and entry.part:IsDescendantOf(World) then
            local prev=mining.localAttempts[entry.obj]
            if not prev or os.clock()>=prev.untilAt or (r.Position-prev.pos).Magnitude>=7 then
                mining.nextLocalPlan=os.clock()+1.5
                mining.localAttempts[entry.obj]={pos=r.Position,untilAt=os.clock()+8}
                local savedGoal,savedCharacter=goal,goalCharacter
                goal=nil;goalCharacter=nil;h:Move(Vector3.zero,false)
                say("PEDRAS: procurando acesso a "..entry.obj.Name)
                local path,points=mining.approach(token,c,h,r,entry.obj,entry.part,1)
                if not current(token) or me.Character~=c or not mining.isRockMode() then
                    if path then path:Destroy() end
                    return nil
                end
                if path and points and #points>0 then
                    if usableTree(entry.obj) then return entry,path,points end
                    path:Destroy()
                end
                if savedGoal and savedCharacter==c and mining.anyEnabled() then
                    goal=savedGoal;goalCharacter=savedCharacter
                end
                return nil
            end
        end
    end
end
function mining.patrol(token,c,h,r,candidates)
    if not mining.anyEnabled() then return false end
    local graph=mining.railMap(token,c,h,r)
    if not graph or #graph.nodes==0 then return false end
    local function owns() return current(token) and mining.isRockMode() and me.Character==c and h.Health>0 end
    local function valid() return owns() and mining.anyEnabled() and mining.tool(equipped(c)) end
    if not valid() then return false end
    local origin=r.Position
    local visits=mining.patrolVisits or {}
    mining.patrolVisits=visits
    if mining.patrolModel~=graph.model then
        visits={};mining.patrolVisits=visits;mining.patrolModel=graph.model;mining.patrolDirection=nil
    end
    local nearby=mining.railNearby(graph,origin,12)
    local now=os.clock()
    local target,score,edge
    -- Marca a posicao atual para nao voltar ao mesmo ponto em cada ciclo.
    for _,id in ipairs(nearby) do
        local pos=graph.nodes[id]
        if (pos-origin).Magnitude<2.1 then visits[mining.railKey(pos)]=now end
    end
    local preferred=candidates and candidates[1]
    local direction=mining.patrolDirection
    for _,id in ipairs(nearby) do
        local pos=graph.nodes[id]
        local delta=pos-origin
        local distance=delta.Magnitude
        if distance>=3 and distance<=12 and math.abs(delta.Y)<=4 then
            local key=mining.railKey(pos)
            local age=now-(visits[key] or -1000)
            local flat=Vector3.new(delta.X,0,delta.Z)
            local forward=direction and flat.Magnitude>0.1 and flat.Unit:Dot(direction) or 0
            -- Prefere ponto ainda nao visitado e seguir em frente. A pedra
            -- de maior prioridade conhecida orienta a exploracao, sem forcar parede.
            local bias=preferred and preferred.part:IsDescendantOf(World)
                and math.clamp(((preferred.part.Position-origin).Magnitude-(preferred.part.Position-pos).Magnitude)*0.35,-3,3) or 0
            local value=math.min(age,120)*0.10+forward*2.5+math.min(distance,9)*0.25+bias
            if (not score or value>score) and mining.railLink(graph,c,h,r,origin,pos)
                and mining.clearSegment(c,h,r,origin,pos) then
                target,score,edge=pos,value,mining.railEdge(origin,pos)
            end
        end
    end
    if not target then return false end
    travelCamera()
    releaseSprint()
    goalCharacter=c;goal=target
    routeDescending=target.Y<origin.Y-1
    local delta=target-origin
    local flat=Vector3.new(delta.X,0,delta.Z)
    if flat.Magnitude>0.1 then mining.patrolDirection=flat.Unit end
    local best=math.huge
    local progressAt=os.clock()
    local deadline=os.clock()+6
    local nextCheck=0
    local failed=false
    say("PEDRAS: patrulhando trilhos | "..#graph.nodes.." pontos")
    while valid() and os.clock()<deadline do
        local d=target-r.Position
        local horizontal=Vector3.new(d.X,0,d.Z)
        if horizontal.Magnitude<1.25 and math.abs(d.Y)<1.6 then
            visits[mining.railKey(target)]=os.clock()
            mining.railGood[edge]=os.clock()
            mining.railBad[edge]=nil
            break
        end
        if d.Magnitude<best-0.2 then best=d.Magnitude;progressAt=os.clock() end
        if os.clock()-progressAt>1.25 then failed=true;break end
        if horizontal.Magnitude>0.25 then
            local p=rayParams(c)
            local dir=horizontal.Unit*math.min(2,horizontal.Magnitude)
            local chest=World:Raycast(r.Position+Vector3.new(0,0.5,0),dir,p)
            local head=World:Raycast(r.Position+Vector3.new(0,1.8,0),dir,p)
            if chest and head then failed=true;break end
        end
        if os.clock()>=nextCheck then
            nextCheck=os.clock()+0.4
            local fresh=nearest(c,r)
            local entry,path,points=mining.fastTarget(c,h,r,fresh)
            if not entry then
                local beforePlan=os.clock()
                entry,path,points=mining.localTarget(token,c,h,r,fresh)
                local spent=os.clock()-beforePlan
                deadline+=spent;progressAt+=spent
            end
            if entry then
                if owns() then goal=nil;goalCharacter=nil;routeDescending=false;h:Move(Vector3.zero,false) end
                return true,entry,path,points
            end
        end
        task.wait(0.035)
    end
    if failed or (valid() and os.clock()>=deadline) then
        mining.railBad[edge]=os.clock()+45
        mining.railGood[edge]=nil
        visits[mining.railKey(target)]=os.clock()
        mining.patrolDirection=nil
    end
    if owns() then
        -- Mantem a direcao ate o proximo ciclo selecionar outro trecho;
        -- nao deixa o personagem andar alem do ponto ja validado.
        goalCharacter=c;goal=target
        if failed or os.clock()>=deadline or not valid() then
            goal=nil;goalCharacter=nil;routeDescending=false;h:Move(Vector3.zero,false)
        end
    end
    return true
end
function mining.chooseMixed(c,r)
    mining.mixedAvailable=false
    if category~="trees" or not preferences.taskEnabled.rocks or not table.find(preferences.priority,"rocks")
        or not mining.anyEnabled() or os.clock()<(mining.mixedRetryAt or 0) then return end
    local hasTool=mining.tool(equipped(c))
    local bag=me:FindFirstChildOfClass("Backpack")
    if not hasTool and bag then
        for _,tool in ipairs(bag:GetChildren()) do if mining.tool(tool) then hasTool=true;break end end
    end
    if not hasTool then return end
    mining.workKind="rocks"
    local ok,candidates=pcall(nearest,c,r)
    mining.workKind=nil
    mining.mixedAvailable=ok and #candidates>0
end
function mining.startMixed(c,r)
    if not mining.mixedAvailable or not table.find(preferences.priority,"rocks") or not preferences.taskEnabled.rocks then return false end
    if harvest.treeBefore("rocks",c,r) then return false end
    mining.workKind="rocks"
    return true
end
local function worker(token)
    mining.retarget=nil
    mining.escape=false
    while current(token) do
        mining.workKind=nil;mining.mixedAvailable=false
        local c,h,r=character()
        if c and category=="trees" then
            mining.chooseMixed(c,r)
            if preferences.taskEnabled.wheat and not harvest.canCut(c) then harvest.equipAxe(token,c,h) end
        end
        if not current(token) then break end
        if not c then
            stopWalk();say("Aguardando personagem...");task.wait(0.5)
        elseif mining.escapeTree(token,c,h,r) then
            -- Desce antes de selecionar outro recurso.
        elseif not mining.isRockMode() and harvest.run(token,c,h,r) then
            -- A colheita teve prioridade; volta ao inicio para procurar arvores.
        elseif not mining.startMixed(c,r) and not mining.isRockMode() and not preferences.taskEnabled.trees then
            stopWalk()
            -- Trigo ainda pode precisar do machado para entrar no fluxo de colheita.
            if preferences.taskEnabled.wheat and not harvest.canCut(c) then
                harvest.equipAxe(token,c,h)
            else
                say("ARVORES ON | aguardando tarefas habilitadas\n"..harvest.summary())
            end
            task.wait(0.5)
        elseif not harvest.equipAxe(token,c,h) then
            if mining.workKind then mining.mixedRetryAt=os.clock()+8 else harvest.treeUnavailable() end
            stopWalk();task.wait(1)
        else
            say((mining.isRockMode() and "Procurando pedras..." or "Procurando árvores...").."\n"..harvest.summary())
            local candidates,recognized=nearest(c,r)
            if not current(token) then break end
            local entry,path,points,bridge,failure
            if mining.isRockMode() and mining.anyEnabled() then
                entry,path,points=mining.fastTarget(c,h,r,candidates)
                if not entry then entry,path,points=mining.localTarget(token,c,h,r,candidates) end
                if not entry and not mining.workKind then
                    local patrolled
                    patrolled,entry,path,points=mining.patrol(token,c,h,r,candidates)
                    if not current(token) then if path then path:Destroy() end;break end
                    if patrolled and not entry then continue end
                    -- Sem trecho seguro proximo: volta ao planejador normal.
                    if not entry then
                        stopWalk()
                        entry,path,points,bridge,failure=selectReachable(token,c,h,r,candidates)
                    end
                end
            elseif not mining.isRockMode() then
                entry,path,points,bridge,failure=selectReachable(token,c,h,r,candidates)
            end
            if not current(token) then if path then path:Destroy() end;break end
            if harvest.pending(token,c,r) then
                if path then path:Destroy() end
                stopWalk()
                continue
            end
            if not entry then
                if mining.workKind then mining.mixedRetryAt=os.clock()+8 else harvest.treeUnavailable() end
                stopWalk();say((mining.isRockMode() and "Pedras: " or "Árvores: ")..#candidates.."/"..recognized.." disponíveis\n"..(failure or "Aguardando recurso/rota."));task.wait(0.4)
            else
                local obj,part=entry.obj,entry.part
                say((mining.isRockMode() and "Pedras: " or "Árvores: ")..#candidates.."/"..recognized.." | "..obj.Name.." | "..math.floor(entry.distance).." studs")
                mining.retarget={token=token,obj=obj,nextAt=0,changed=false}
                local reached=navigate(token,c,h,r,obj,part,path,points,bridge)
                local switched=mining.retarget and mining.retarget.changed
                local newName=mining.retarget and mining.retarget.name
                mining.retarget=nil
                if not current(token) then break end
                stopWalk()
                if switched then
                    say("Redirecionando para "..tostring(newName))
                    -- Nao penaliza o alvo anterior: continua disponivel para a proxima busca.
                    continue
                end
                if harvest.pending(token,c,r) then continue end
                if mining.escapeTree(token,c,h,r) then continue end
                if not harvest.canCut(c) then continue end
                local completed=false
                if nearTree(r,part,obj) and usableTree(obj) and part:IsDescendantOf(World) and me.Character==c and h.Health>0 then
                    if mining.isRockMode() then
                        -- Ja esta ao alcance e com visada: minera sem TP ou aproximacao.
                    elseif finalApproach(token,c,h,r,obj,part) then
                        say("TP final: "..obj.Name)
                    else
                        recoverTreeStand(token,c,h,r,obj,part,false)
                    end
                    if not current(token) then break end
                    if harvest.pending(token,c,r) or not harvest.canCut(c) then stopWalk();continue end
                    beginAim({token=token,c=c,h=h,r=r,obj=obj,part=part})
                    -- Aguarda a camera nativa aplicar o modo da categoria antes do primeiro clique.
                    Run.RenderStepped:Wait()
                    local deadline=os.clock()+NO_PROGRESS
                    local sent=0
                    local lastReason="nenhum golpe"
                    local initialHealth,healthSource,healthKey=observedTreeHealth(obj,part)
                    local lastHealth=initialHealth
                    local damageEvents,animationEvents=0,0
                    local aimFailedAt
                    local repositioned=false
                    local lastDamageAt=os.clock()
                    local missingSince
                    local lastSize=part.Size
                    while current(token) and me.Character==c and h.Health>0
                        and aimLock and aimLock.token==token and usableTree(obj) and (mining.isRockMode() or part:IsDescendantOf(World)) and os.clock()<deadline
                        and not harvest.pending(token,c,r) do
                        if mining.isRockMode() then
                            local live=trunk(obj)
                            if not live then
                                missingSince=missingSince or os.clock()
                                if os.clock()-missingSince>=0.45 then lastReason="pedra sem geometria ativa";break end
                                Run.Heartbeat:Wait()
                                continue
                            end
                            missingSince=nil
                            part=live
                            if (part.Size-lastSize).Magnitude>0.12 then
                                lastDamageAt=os.clock();lastSize=part.Size
                            end
                            -- Evita ficar mirando indefinidamente um modelo residual.
                            if aimFailedAt and os.clock()-aimFailedAt>2 and repositioned then lastReason="mira sem progresso";break end
                        end
                        local tool=equipped(c)
                        if not harvest.canCut(c) then lastReason="Ferramenta correta nao equipada";break end
                        local ok,reason,eventState,actionAnimation=cutOnce(token,c,r,part,tool)
                        if not current(token) then break end
                        if ok then sent+=1;aimFailedAt=nil
                        elseif reason=="mira fora do alvo" or reason=="mira indisponivel" or reason=="longe do tronco" then
                            aimFailedAt=aimFailedAt or os.clock()
                        else aimFailedAt=nil end
                        if actionAnimation then animationEvents+=1 end
                        local hp,source,keyName=observedTreeHealth(obj,part)
                        if source==healthSource and keyName==healthKey and typeof(hp)=="number"
                            and typeof(lastHealth)=="number" and hp<lastHealth then
                            damageEvents+=1
                            mining.routeFailures[obj]=nil
                            lastDamageAt=os.clock()
                            deadline=os.clock()+NO_PROGRESS
                        end
                        healthSource,healthKey=source,keyName
                        lastReason=reason
                        lastHealth=hp
                        local detail=typeof(hp)=="number" and (" | HP: "..tostring(hp)) or " | HP: --"
                        if mining.isRockMode() and part:IsDescendantOf(World) then detail=detail..string.format(" | tam: %.2f",part.Size.Magnitude)..(mining.lastAimDetail or "") end
                        local actionDetail=preferences.method=="tool" and (" | anim: "..animationEvents) or ""
                        say(obj.Name.." / "..tool.Name.."\n"..reason.." | envios: "..sent..actionDetail.." | dano: "..damageEvents..detail.."\n"..harvest.summary())
                        if not usableTree(obj) or (not mining.isRockMode() and not part:IsDescendantOf(World)) then break end
                        -- Mira travada em bloco ou golpes sem dano replicado:
                        -- tenta outro apoio uma vez antes de desistir do alvo.
                        if not repositioned and ((aimFailedAt and os.clock()-aimFailedAt>=0.8)
                            or (typeof(hp)=="number" and sent>=5 and os.clock()-lastDamageAt>=2.5)) then
                            if mining.isRockMode() and not mining.targetPart(part,obj) then
                                lastReason="pedra sem parte ativa";break
                            end
                            repositioned=true
                            stopWalk()
                            local recovered=recoverTreeStand(token,c,h,r,obj,part,true)
                            if not current(token) or harvest.pending(token,c,r) then break end
                            if not recovered or not beginAim({token=token,c=c,h=h,r=r,obj=obj,part=part}) then
                                lastReason="sem apoio alternativo para corte";break
                            end
                            Run.RenderStepped:Wait()
                            aimFailedAt=nil
                            lastDamageAt=os.clock()
                            deadline=os.clock()+NO_PROGRESS
                            continue
                        end
                        if not ok and eventState~="noevent" and reason~="ferramenta desativada" and reason~="mira fora do alvo" and reason~="mira indisponivel" and reason~="longe do tronco" and reason~="modo alterado" then break end
                        -- Espera apenas o intervalo do clique, interrompido se alvo sumir.
                        local nextClick=os.clock()+(preferences.method=="tool" and TOOL_GAP or CLICK_GAP)
                        repeat
                            if not current(token) or not usableTree(obj) or (not mining.isRockMode() and not part:IsDescendantOf(World))
                                or harvest.pending(token,c,r) then break end
                            Run.Heartbeat:Wait()
                        until os.clock()>=nextClick
                    end
                    if current(token) then
                        stopAim()
                        if harvest.pending(token,c,r) then stopWalk();continue end
                        if not usableTree(obj) or (not mining.isRockMode() and not part:IsDescendantOf(World)) then
                            completed=true
                            say("Alvo removido ou esgotado: "..obj.Name.." | proximo...")
                        else
                            if damageEvents>0 then
                                say("Reducoes de HP observadas: "..damageEvents)
                            else
                                say("Corte nao confirmado: "..lastReason.." | "..sent.." envios | anim: "..animationEvents)
                            end
                        end
                        if not completed and not mining.isRockMode() then task.wait(1) end
                    end
                elseif not usableTree(obj) or not part:IsDescendantOf(World) then
                    completed=true
                end
                if not current(token) then break end
                -- Corte concluido: a arvore volta a ser elegivel assim que crescer.
                -- Falhas tem espera curta, cancelada por HP/tronco novo/crescimento.
                if completed then ignored[obj]=nil;mining.routeFailures[obj]=nil;mining.localAttempts[obj]=nil
                else
                    local delay=mining.failRoute(obj)
                    if delay then say("Alvo sem progresso: "..obj.Name.." | pausa "..delay.."s") end
                end
                if not completed and not mining.isRockMode() then task.wait(0.25) end
            end
        end
    end
end
local function toggle()
    if delivering and cancelDelivery then cancelDelivery("Entrega cancelada.") end
    if category~="trees" and not mining.isRockMode() and selectCategory then selectCategory("trees") end
    generation+=1
    mining.workKind=nil;mining.mixedAvailable=false
    active=not active
    paint()
    if active then
        travelCamera()
        harvest.startup()
        say("Verificando tarefas pela prioridade do HUD...")
        local token=generation
        task.spawn(function()
            while current(token) do
                local ok,err=pcall(worker,token)
                if not current(token) then break end
                stopWalk();paint()
                say((ok and "Aguardando" or ("Erro: "..tostring(err))).." | ARVORES ON; tentando novamente")
                task.wait(1)
            end
        end)
    else
        stopWalk();removePlatform();say(mining.isRockMode() and "Pedras desativado." or "Árvores desativado.")
    end
end
-- Entrega independente: apenas teclas normais, sem remotes ou TP.
-- Escopo de funcao proprio: o bloco do/end sozinho usa os registradores do chunk.
do
local function initializeDelivery()
    local treeTab=button("Árvores",12,56,106,34)
    local rockTab=button("Pedras",12,96,106,34)
    local blockTab=button("Blocos",12,136,106,34)
    local deliveryTab=button("Entrega",12,176,106,34)
    local inspectTab=button("Inspetor",12,216,106,34)
    for _,tab in ipairs({treeTab,rockTab,blockTab,deliveryTab,inspectTab}) do tab.TextSize=13 end
    local commonControls={trees,method,speedButton,speedInfo}
    local treeControls={}
    local rockControls={}
    do
        local heading=label("PEDRAS | ON/OFF",12,301,130,24)
        heading.TextSize=11;heading.Font=Enum.Font.GothamBold
        local nearestToggle=button("",146,300,142,26)
        nearestToggle.TextSize=11
        local list=Instance.new("ScrollingFrame")
        list.Size=UDim2.fromOffset(276,138)
        list.Position=UDim2.fromOffset(12,327)
        list.BackgroundColor3=Color3.fromRGB(230,241,226)
        list.BorderSizePixel=0
        list.ScrollBarThickness=5
        list.CanvasSize=UDim2.fromOffset(0,0)
        list.AutomaticCanvasSize=Enum.AutomaticSize.Y
        list.Parent=frame
        Instance.new("UICorner",list).CornerRadius=UDim.new(0,8)
        local layout=Instance.new("UIListLayout",list)
        layout.SortOrder=Enum.SortOrder.LayoutOrder
        local add=button("",12,463,276,26)
        add.TextSize=11
        rockControls={heading,nearestToggle,list,add}
        list.Size=UDim2.fromOffset(276,132)
        connect(add.Activated,function()
            if not table.find(preferences.priority,"rocks") then
                local order=table.clone(preferences.priority);table.insert(order,"rocks");preferences.priority=order;preferences.taskEnabled.rocks=true
                save();if harvest.refreshPriority then harvest.refreshPriority() end;if mining.refresh then mining.refresh() end
            end
        end)
        local function refresh()
            add.Text=table.find(preferences.priority,"rocks") and "PEDRAS NA PRIORIDADE: SIM" or "+ PEDRAS NA PRIORIDADE DE ARVORES"
            nearestToggle.Text=preferences.mining.nearestOnly and "MAIS PERTO: ON" or "MAIS PERTO: OFF"
            nearestToggle.BackgroundColor3=preferences.mining.nearestOnly and Color3.fromRGB(182,226,162) or Color3.fromRGB(216,231,211)
            local scroll=list.CanvasPosition
            for _,child in ipairs(list:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
            for i,id in ipairs(preferences.mining.order) do
                local row=Instance.new("Frame")
                row.Size=UDim2.new(1,-6,0,31);row.LayoutOrder=i;row.BackgroundTransparency=1;row.Parent=list
                local blocked=preferences.mining.blacklist[id]==true
                local enabled=preferences.mining.enabled[id]==true and not blocked
                local t=label((preferences.mining.nearestOnly and "" or i..". ")..(mining.labels[id] or preferences.mining.names[id] or id),3,1,105,29)
                t.Parent=row;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextSize=10
                t.TextColor3=enabled and Color3.fromRGB(32,69,43) or Color3.fromRGB(90,114,96)
                local enable=button(enabled and "ON" or "OFF",110,2,40,27)
                enable.Parent=row;enable.TextSize=10
                enable.BackgroundColor3=enabled and Color3.fromRGB(182,226,162) or Color3.fromRGB(247,211,207)
                local blacklist=button(blocked and "LIBERAR" or "NEGRA",154,2,55,27)
                blacklist.Parent=row;blacklist.TextSize=9
                blacklist.BackgroundColor3=blocked and Color3.fromRGB(247,211,207) or Color3.fromRGB(230,241,226)
                local up=button("↑",213,2,23,27);up.Parent=row
                local down=button("↓",240,2,23,27);down.Parent=row
                if preferences.mining.nearestOnly then
                    up.TextColor3=Color3.fromRGB(110,132,115);down.TextColor3=Color3.fromRGB(110,132,115)
                end
                local function move(d)
                    if preferences.mining.nearestOnly then return end
                    local index=table.find(preferences.mining.order,id)
                    local j=index and index+d
                    if not j or j<1 or j>#preferences.mining.order then return end
                    local order=preferences.mining.order
                    order[index],order[j]=order[j],order[index]
                    save();refresh()
                end
                enable.Activated:Connect(function()
                    if preferences.mining.blacklist[id] then return end
                    preferences.mining.enabled[id]=not preferences.mining.enabled[id]
                    save();refresh()
                end)
                blacklist.Activated:Connect(function()
                    preferences.mining.blacklist[id]=not preferences.mining.blacklist[id] or nil
                    preferences.mining.enabled[id]=false
                    save();refresh()
                end)
                up.Activated:Connect(function() move(-1) end)
                down.Activated:Connect(function() move(1) end)
            end
            list.CanvasPosition=scroll
        end
        nearestToggle.Activated:Connect(function()
            preferences.mining.nearestOnly=not preferences.mining.nearestOnly
            if mining.retarget then mining.retarget.nextAt=0 end
            save();refresh()
        end)
        mining.refresh=refresh
        refresh()
    end
    do
        local names={wheat="Plantação",berry="Red Berry Bush",cow="Vaca (Pet)",trees="Cortar árvores",rocks="Quebrar pedras"}
        local heading=label("PRIORIDADE  |  ON/OFF  |  ↑ ↓",12,301,276,24)
        heading.Text="Prioridade de ações"
        heading.TextSize=14;heading.TextXAlignment=Enum.TextXAlignment.Left
        heading.Font=Enum.Font.GothamBold
        table.insert(treeControls,heading)
        local rows={}
        local function refreshPriority()
            for i,row in ipairs(rows) do
                local id=preferences.priority[i]
                local enabled=id and preferences.taskEnabled[id]
                for _,control in pairs(row) do control.Visible=category=="trees" and id~=nil end
                row.remove.Visible=category=="trees" and id=="rocks"
                row.text.Text=id and (i..". "..names[id]) or ""
                row.text.TextColor3=enabled and Color3.fromRGB(32,69,43) or Color3.fromRGB(90,114,96)
                row.toggle.Text=enabled and "ON" or "OFF"
                row.toggle.BackgroundColor3=enabled and Color3.fromRGB(182,226,162) or Color3.fromRGB(247,211,207)
                row.up.TextColor3=i==1 and Color3.fromRGB(110,132,115) or Color3.fromRGB(32,69,43)
                row.down.TextColor3=i>=#preferences.priority and Color3.fromRGB(110,132,115) or Color3.fromRGB(32,69,43)
            end
        end
        local function movePriority(i,d)
            local j=i+d
            if j<1 or j>#preferences.priority or i>#preferences.priority then return end
            local order=table.clone(preferences.priority)
            order[i],order[j]=order[j],order[i]
            preferences.priority=order
            save();refreshPriority()
        end
        for i=1,5 do
            local y=327+(i-1)*28
            local row={text=label("",16,y,112,26),toggle=button("",130,y,44,26),up=button("↑",178,y,32,26),down=button("↓",214,y,32,26),remove=button("−",250,y,38,26)}
            row.text.TextXAlignment=Enum.TextXAlignment.Left
            row.text.TextSize=12
            rows[i]=row
            for _,control in pairs(row) do table.insert(treeControls,control) end
            local index=i
            connect(row.toggle.Activated,function()
                local id=preferences.priority[index]
                if not id then return end
                preferences.taskEnabled[id]=not preferences.taskEnabled[id]
                -- Invalida a selecao anterior e interrompe novos itens do lote.
                preferences.priority=table.clone(preferences.priority)
                save();refreshPriority()
            end)
            connect(row.remove.Activated,function()
                if preferences.priority[index]~="rocks" then return end
                local order=table.clone(preferences.priority);table.remove(order,index);preferences.priority=order
                mining.mixedAvailable=false;save();refreshPriority();if mining.refresh then mining.refresh() end
            end)
            connect(row.up.Activated,function() movePriority(index,-1) end)
            connect(row.down.Activated,function() movePriority(index,1) end)
        end
        refreshPriority()
        harvest.refreshPriority=refreshPriority
    end
    local playerTitle=label("JOGADORES ONLINE",12,126,276,22)
    local itemTitle=label("ITENS NO INVENTÁRIO",12,238,276,22)
    local function makeList(y)
        local list=Instance.new("ScrollingFrame")
        list.Size=UDim2.fromOffset(276,86)
        list.Position=UDim2.fromOffset(12,y)
        list.BackgroundColor3=Color3.fromRGB(230,241,226)
        list.BorderSizePixel=0
        list.ScrollBarThickness=5
        list.CanvasSize=UDim2.fromOffset(0,0)
        list.AutomaticCanvasSize=Enum.AutomaticSize.Y
        list.Parent=frame
        Instance.new("UICorner",list).CornerRadius=UDim.new(0,8)
        local layout=Instance.new("UIListLayout",list)
        layout.Padding=UDim.new(0,3)
        layout.SortOrder=Enum.SortOrder.LayoutOrder
        return list
    end
    local playerList=makeList(149)
    local itemList=makeList(261)
    local slower=button("-",12,354,40,34)
    local dropSpeed=label("",56,354,188,34)
    local faster=button("+",248,354,40,34)
    local deliveryButton=button("TESTE (10 Q)",12,396,134,38)
    local allButton=button("DROPAR TUDO",152,396,136,38)
    local deliveryControls={playerTitle,itemTitle,playerList,itemList,slower,dropSpeed,faster,deliveryButton,allButton}
    local deliveryMode
    local function paintDelivery()
        dropSpeed.Text="AUTO Q | 3 pend. | "..preferences.dropInterval.."ms"
        deliveryButton.Text=delivering and deliveryMode=="test" and "PARAR TESTE" or "TESTE (10 Q)"
        allButton.Text=delivering and deliveryMode=="all" and "PARAR DROP" or "DROPAR TUDO"
        deliveryButton.BackgroundColor3=delivering and deliveryMode=="test" and Color3.fromRGB(247,211,207) or Color3.fromRGB(230,241,226)
        allButton.BackgroundColor3=delivering and deliveryMode=="all" and Color3.fromRGB(247,211,207) or Color3.fromRGB(230,241,226)
    end
    local function changeDropSpeed(delta)
        local index=table.find(dropIntervals,preferences.dropInterval) or 2
        preferences.dropInterval=dropIntervals[math.clamp(index+delta,1,#dropIntervals)]
        save();paintDelivery()
    end
    connect(slower.Activated,function() changeDropSpeed(-1) end)
    connect(faster.Activated,function() changeDropSpeed(1) end)
    paintDelivery()
    local selectedPlayer,selectedItem
    local lastPlayers,lastItems={},{}
    local function itemLabel(item)
        local display=item:FindFirstChild("DisplayName")
        if display and display:IsA("StringValue") and display.Value~="" and display.Value~=item.Name then
            return display.Value.." ("..item.Name..")"
        end
        return item.Name
    end
    local function listPlayers()
        local result={}
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=me then table.insert(result,p) end
        end
        table.sort(result,function(a,b) return a.Name:lower()<b.Name:lower() end)
        return result
    end
    local function listItems()
        local result={}
        local backpack=me:FindFirstChildOfClass("Backpack")
        local c=me.Character
        for _,container in ipairs({backpack or false,c or false}) do
            if container then
                for _,item in ipairs(container:GetChildren()) do
                    if item:IsA("Tool") then table.insert(result,item) end
                end
            end
        end
        table.sort(result,function(a,b) return itemLabel(a):lower()<itemLabel(b):lower() end)
        return result
    end
    local function sameList(a,b)
        if #a~=#b then return false end
        for i,v in ipairs(a) do if b[i]~=v then return false end end
        return true
    end
    local function drawList(list,entries,selected,caption,onSelect,empty)
        for _,child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
        end
        if #entries==0 then
            local msg=Instance.new("TextLabel")
            msg.Size=UDim2.new(1,-8,0,32)
            msg.BackgroundTransparency=1
            msg.Text=empty
            msg.TextColor3=Color3.fromRGB(73,104,83)
            msg.TextSize=12
            msg.Parent=list
        end
        for i,entry in ipairs(entries) do
            local row=Instance.new("TextButton")
            row.Size=UDim2.new(1,-8,0,32)
            row.LayoutOrder=i
            row.Text=caption(entry)
            row.TextColor3=Color3.fromRGB(32,69,43)
            row.TextSize=12
            row.TextTruncate=Enum.TextTruncate.AtEnd
            row.Font=Enum.Font.GothamBold
            row.BackgroundColor3=entry==selected and Color3.fromRGB(159,212,139) or Color3.fromRGB(239,246,236)
            row.BorderSizePixel=0
            row.Parent=list
            Instance.new("UICorner",row).CornerRadius=UDim.new(0,6)
            row.Activated:Connect(function()
                if not delivering and category=="delivery" then onSelect(entry) end
            end)
        end
    end
    local function refreshLists(force)
        if delivering then return end
        local players,items=listPlayers(),listItems()
        if selectedPlayer and not table.find(players,selectedPlayer) then selectedPlayer=nil;force=true end
        if selectedItem and not table.find(items,selectedItem) then selectedItem=nil;force=true end
        local saved=preferences.deliverySelection
        if not selectedPlayer and saved.playerId then
            for _,p in ipairs(players) do
                if p.UserId==saved.playerId then selectedPlayer=p;force=true;break end
            end
        end
        local ambiguousItem=false
        if not selectedItem and saved.itemName then
            local match
            for _,item in ipairs(items) do
                if item.Name==saved.itemName and itemLabel(item)==saved.itemLabel then
                    if match then ambiguousItem=true;break end
                    match=item
                end
            end
            if match and not ambiguousItem then selectedItem=match;force=true end
        end
        if force or not sameList(players,lastPlayers) then
            lastPlayers=players
            drawList(playerList,players,selectedPlayer,function(p)
                return p.DisplayName~=p.Name and (p.DisplayName.." (@"..p.Name..")") or ("@"..p.Name)
            end,function(p)
                selectedPlayer=p
                preferences.deliverySelection.playerId=p.UserId
                preferences.deliverySelection.playerName=p.Name
                save();refreshLists(true)
            end,"Nenhum outro jogador")
        end
        if force or not sameList(items,lastItems) then
            lastItems=items
            drawList(itemList,items,selectedItem,itemLabel,function(item)
                selectedItem=item
                preferences.deliverySelection.itemName=item.Name
                preferences.deliverySelection.itemLabel=itemLabel(item)
                save();refreshLists(true)
            end,"Nenhuma ferramenta disponível")
        end
        playerTitle.Text=selectedPlayer and ("JOGADOR: @"..selectedPlayer.Name)
            or (saved.playerId and ("OFFLINE: @"..(saved.playerName or tostring(saved.playerId))) or "JOGADORES ONLINE")
        itemTitle.Text=selectedItem and ("ITEM: "..itemLabel(selectedItem))
            or (ambiguousItem and "ITENS IGUAIS: SELECIONE UM" or (saved.itemName and ("AUSENTE: "..saved.itemLabel) or "ITENS NO INVENTÁRIO"))
    end
    -- Modulo separado para nao aumentar registradores do escopo principal.
    local function initializeBlocks()
        local ui={}
        local typeTitle=label("BLOCOS CARREGADOS",12,126,276,22)
        local typeList=makeList(149)
        local toolTitle=label("FERRAMENTAS",12,238,276,22)
        local toolList=makeList(261)
        local refreshButton=button("ATUALIZAR",12,354,134,34)
        local startButton=button("QUEBRAR: OFF",152,354,136,34)
        ui.controls={typeTitle,typeList,toolTitle,toolList,refreshButton,startButton}
        local selectedTypes=preferences.blockSelection.types
        local selectedTool
        local savedSelection=preferences.blockSelection
        local lastEdge
        local failedEdges={}
        -- Apoios reais observados; nao confundir plataforma local com bloco do mapa.
        local supportGuard={parts=setmetatable({}, {__mode="k"}),current={},character=nil}
        function supportGuard.refresh(c,h,r,remember)
            if supportGuard.character~=c then
                supportGuard.character=c
                supportGuard.parts=setmetatable({}, {__mode="k"})
             end
            supportGuard.current={}
            local foot=r.Position.Y-floorOffset(c,h,r)
            local p=rayParams(c)
            for _,shift in ipairs({Vector3.zero,Vector3.new(0.9,0,0),Vector3.new(-0.9,0,0),Vector3.new(0,0,0.9),Vector3.new(0,0,-0.9)}) do
                local origin=Vector3.new(r.Position.X,foot+0.75,r.Position.Z)+shift
                local hit=World:Raycast(origin,Vector3.new(0,-2.6,0),p)
                if hit and hit.Normal.Y>=0.45 and hit.Instance:IsA("BasePart") then
                    local support=hit.Instance
                    supportGuard.current[support]=true
                    -- Somente apoios fisicos observados; nao bloqueia uma coluna infinita.
                    if remember then supportGuard.parts[support]=true end
                end
            end
        end
        function supportGuard.protected(obj,part)
            if not part or part==platform or supportGuard.parts[part] or supportGuard.current[part] then return true end
            -- Um Model grande pode conter o piso e muitos alvos diferentes.
            -- Protege a peca real, nao todos os descendentes do modelo.
            if obj and (supportGuard.parts[obj] or supportGuard.current[obj]) then return true end
            return false
        end
        local retry=setmetatable({}, {__mode="k"})
        local lastTypes,lastTools
        local cachedGroups={}
        local cachedParts,cachedObjects={},{}
        local scanning=false
        local scanRequested=false
        local hasScanned=false
        local scanEpoch=0
        -- Referencias de Instance so valem nesta sessao do jogo.
        -- Nao serializa o mapa em JSON e nao executa nova varredura no reload.
        local snapshot=env.KuroUniversalBlockIndex
        if type(snapshot)=="table" and snapshot.schema==1
            and snapshot.world==World and snapshot.placeId==game.PlaceId
            and snapshot.jobId==game.JobId and snapshot.userId==me.UserId
            and type(snapshot.groups)=="table" and type(snapshot.parts)=="table"
            and type(snapshot.objects)=="table" then
            cachedGroups=snapshot.groups
            cachedParts=snapshot.parts
            cachedObjects=snapshot.objects
            hasScanned=true
        else
            env.KuroUniversalBlockIndex=nil
        end
        local function preserveIndex()
            -- Publica somente indices completos, de forma atomica.
            env.KuroUniversalBlockIndex={
                schema=1,world=World,placeId=game.PlaceId,jobId=game.JobId,userId=me.UserId,
                groups=cachedGroups,parts=cachedParts,objects=cachedObjects
            }
        end
        local aliases={dirt="Terra",soil="Terra",earth="Terra",terra="Terra",
            grassblock="Grama",grass="Grama",grama="Grama",stone="Pedra",rock="Pedra",
            pedra="Pedra",cobblestone="Pedregulho",sand="Areia",areia="Areia",
            gravel="Cascalho",clay="Argila",coalore="Carvao",ironore="Ferro",
            copperore="Cobre",goldore="Ouro",diamondore="Diamante"}
        local function norm(v) return tostring(v):lower():gsub("[^%w]","") end
        local function namedType(value)
            local n=norm(value):gsub("%d+$","")
            if aliases[n] then return aliases[n] end
            for _,prefix in ipairs({"block","voxel","tile","ore","resource","mineable","breakable"}) do
                if n:sub(1,#prefix)==prefix then
                    local rest=n:sub(#prefix+1)
                    if aliases[rest] then return aliases[rest] end
                end
                if n:sub(-#prefix)==prefix then
                    local rest=n:sub(1,#n-#prefix)
                    if aliases[rest] then return aliases[rest] end
                end
            end
            if n=="stones" or n=="rocks" or n=="rocknode" or n=="stonenode"
                or n=="stonechunk" or n=="rockchunk" or n=="smoothstone" or n=="rawstone"
                or n=="boulder" or n=="granite" or n=="basalt" or n=="slate" then return "Pedra" end
        end
        local function stoneMaterial(part)
            local material=part.Material
            return material==Enum.Material.Rock or material==Enum.Material.Slate
                or material==Enum.Material.Granite or material==Enum.Material.Basalt
                or material==Enum.Material.Cobblestone or material==Enum.Material.Pebble
        end
        local function metadata(obj)
            for _,key in ipairs({"BlockType","BlockName","OreType","ResourceType","Block","Type","Material","DisplayName"}) do
                local value=obj:GetAttribute(key)
                local child=obj:FindFirstChild(key)
                if type(value)~="string" and child and child:IsA("StringValue") then value=child.Value end
                if type(value)=="string" and #value>0 and #value<=80 then
                    local known=namedType(value)
                    if known then return known end
                    if key=="BlockType" or key=="BlockName" or key=="OreType" or key=="ResourceType" then return value end
                end
            end
        end
        local function isBlockContainer(obj)
            local node=obj.Parent
            for _=1,5 do
                if not node or node==World then break end
                local n=norm(node.Name)
                if n=="blocks" or n=="ores" or n=="mineableblocks" or n=="breakableblocks" or n=="voxels"
                    or n=="stoneblocks" or n=="rockblocks" or n=="stones" or n=="rocks"
                    or n=="mining" or n=="mineables" then return true end
                node=node.Parent
            end
            return false
        end
        local function candidate(obj)
            if not (obj:IsA("BasePart") or obj:IsA("Model")) or obj==platform then return end
            local n=norm(obj.Name)
            local explicit=metadata(obj)
            local knownName=namedType(obj.Name)
            local tagged=Collection:HasTag(obj,"Mineable") or Collection:HasTag(obj,"BreakableBlock")
                or Collection:HasTag(obj,"Ore") or obj:GetAttribute("Mineable")==true or obj:GetAttribute("Breakable")==true
            local inFolder=isBlockContainer(obj)
            local materialHint=obj:IsA("BasePart") and stoneMaterial(obj)
            -- Material sozinho nao transforma paredes gigantes em blocos.
            if not explicit and not tagged and not inFolder and not knownName and not materialHint then return end
            if obj:FindFirstAncestorWhichIsA("Tool") then return end
            local node=obj
            while node and node~=World do
                if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return end
                node=node.Parent
            end
            local part=obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart",true)
            if not part or not part:IsDescendantOf(World) or not part.CanQuery then return end
            if obj:GetAttribute("Unbreakable")==true or obj:GetAttribute("Breakable")==false
                or obj:GetAttribute("Mineable")==false then return end
            local hp=observedTreeHealth(obj,part)
            local dims=part.Size
            local cube=math.min(dims.X,dims.Y,dims.Z)>=0.5 and math.max(dims.X,dims.Y,dims.Z)<=16
                and math.max(dims.X,dims.Y,dims.Z)/math.min(dims.X,dims.Y,dims.Z)<=2.5
            local materialStone=stoneMaterial(part) and cube
            local name=explicit or knownName
            if not name and materialStone then name="Pedra" end
            if not name and (tagged or inFolder) and n~="part" and n~="model" and n~="block" then name=obj.Name end
            if not name or not (explicit or tagged or (inFolder and cube) or (cube and knownName) or materialStone or (cube and hp~=nil)) then return end
            if type(hp)=="number" and hp<=0 then return end
            return name,part
        end
        local function scan(epoch)
            local groups,seen,byPart,byObject={},{},{},{}
            -- Percorre a arvore em pequenas fatias sem GetDescendants global.
            -- Cada pilha guarda a lista de filhos e o proximo indice.
            local stack={{children=World:GetChildren(),index=1}}
            local memo={}
            local function lookup(obj)
                local result=memo[obj]
                if result==nil then
                    local name,part=candidate(obj)
                    result=name and {name,part} or false
                    memo[obj]=result
                end
                if result then return result[1],result[2] end
            end
            local sliceAt=os.clock()
            local processed=0
            while #stack>0 do
                if not running or category~="blocks" or epoch~=scanEpoch then return nil end
                local top=stack[#stack]
                local raw=top.children[top.index]
                if not raw then
                    stack[#stack]=nil
                else
                    top.index+=1
                    if raw:IsDescendantOf(World) and raw~=platform
                        and not raw:IsA("Tool") and not (raw:IsA("Model") and raw:FindFirstChildOfClass("Humanoid")) then
                        local name,part=lookup(raw)
                        if name and part then
                            local obj=raw
                            if raw:IsA("BasePart") then
                                local parent=raw:FindFirstAncestorOfClass("Model")
                                if parent then
                                    local pn,pp=lookup(parent)
                                    if pn and pp then obj,name,part=parent,pn,pp end
                                end
                            end
                            if not seen[obj] then
                                seen[obj]=true
                                groups[name]=groups[name] or {}
                                local item={obj=obj,part=part,name=name}
                                table.insert(groups[name],item)
                                byPart[part]=item;byObject[obj]=item
                            end
                        end
                        local children=raw:GetChildren()
                        if #children>0 then table.insert(stack,{children=children,index=1}) end
                    end
                end
                processed+=1
                if processed>=96 or os.clock()-sliceAt>=0.0015 then
                    Run.Heartbeat:Wait()
                    processed=0;sliceAt=os.clock()
                end
            end
            return groups,byPart,byObject
        end
        function ui.requestScan()
            if scanning or scanRequested or category~="blocks" then return false end
            scanRequested=true
            return true
        end
        function ui.leave()
            scanEpoch+=1
            scanRequested=false
        end
        -- Um unico indexador cooperativo; nenhuma varredura em callbacks do HUD.
        task.spawn(function()
            while running do
                if category=="blocks" and not scanning and scanRequested then
                    scanning=true;scanRequested=false
                    local epoch=scanEpoch
                    local ok,result,byPart,byObject=pcall(scan,epoch)
                    scanning=false
                    if running and category=="blocks" and epoch==scanEpoch then
                        if ok and result then
                            cachedGroups=result
                            cachedParts,cachedObjects=byPart,byObject
                            hasScanned=true
                            preserveIndex()
                            ui.refresh(true)
                            if not active then say("BLOCOS: lista atualizada. Selecione blocos e ferramenta.") end
                        elseif not ok then
                            warn("[Kuro V184] indexacao de blocos:",result)
                            if not active then say("BLOCOS: falha ao atualizar. Tente novamente.") end
                        end
                    end
                end
                task.wait(0.25)
            end
        end)
        local function draw(list,entries,caption,chosen,onSelect,empty)
            for _,child in ipairs(list:GetChildren()) do
                if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
            end
            if #entries==0 then
                local msg=Instance.new("TextLabel")
                msg.Size=UDim2.new(1,-8,0,32);msg.BackgroundTransparency=1
                msg.Text=empty;msg.TextColor3=Color3.fromRGB(73,104,83);msg.TextSize=12;msg.Parent=list
            end
            for i,entry in ipairs(entries) do
                local row=Instance.new("TextButton")
                row.Size=UDim2.new(1,-8,0,32);row.LayoutOrder=i;row.Text=caption(entry)
                row.TextColor3=Color3.fromRGB(32,69,43);row.TextSize=12
                row.TextTruncate=Enum.TextTruncate.AtEnd;row.Font=Enum.Font.GothamBold
                row.BackgroundColor3=chosen(entry) and Color3.fromRGB(159,212,139) or Color3.fromRGB(239,246,236)
                row.BorderSizePixel=0;row.Parent=list
                Instance.new("UICorner",row).CornerRadius=UDim.new(0,6)
                row.Activated:Connect(function()
                    if running and category=="blocks" and not active then onSelect(entry) end
                end)
            end
        end
        function ui.refresh(force)
            if category~="blocks" then return end
            if savedSelection~=preferences.blockSelection then
                savedSelection=preferences.blockSelection
                selectedTypes=savedSelection.types
                selectedTool=nil;force=true
            end
            local groups=cachedGroups
            local busy=scanning or scanRequested
            typeTitle.Text=busy and "BLOCOS: INDEXANDO..." or "BLOCOS CARREGADOS"
            refreshButton.Text=busy and "ATUALIZANDO..." or "ATUALIZAR"
            refreshButton.AutoButtonColor=not busy
            local names,signature={},{}
            for name,items in pairs(groups) do table.insert(names,name) end
            table.sort(names,function(a,b)
                local ac,bc=#groups[a],#groups[b]
                if ac==bc then return a:lower()<b:lower() end
                return ac>bc
            end)
            for _,name in ipairs(names) do table.insert(signature,name..":"..#groups[name]) end
            local key=table.concat(signature,"|")..(busy and ":busy" or hasScanned and ":ready" or ":initial")
            if force or key~=lastTypes then
                lastTypes=key
                draw(typeList,names,function(name) return name.." ("..#groups[name]..")" end,
                    function(name) return selectedTypes[name]==true end,function(name)
                        selectedTypes[name]=not selectedTypes[name] or nil
                        save();ui.refresh(true)
                    end,busy and "Indexando mapa..." or (hasScanned and "Nenhum bloco reconhecido" or "Toque em ATUALIZAR"))
            end
            local items=listItems()
            if selectedTool and not table.find(items,selectedTool) and not active then selectedTool=nil;force=true end
            local ambiguous=false
            if not selectedTool and not active and savedSelection.itemName then
                local match
                for _,item in ipairs(items) do
                    if item.Name==savedSelection.itemName and itemLabel(item)==savedSelection.itemLabel then
                        if match then ambiguous=true;break end
                        match=item
                    end
                end
                if match and not ambiguous then selectedTool=match;force=true end
            end
            if force or not lastTools or not sameList(items,lastTools) then
                lastTools=items
                draw(toolList,items,itemLabel,function(item) return item==selectedTool end,function(item)
                    selectedTool=item
                    savedSelection.itemName=item.Name
                    savedSelection.itemLabel=itemLabel(item)
                    save();ui.refresh(true)
                end,"Nenhuma ferramenta")
            end
            toolTitle.Text=selectedTool and ("USAR: "..itemLabel(selectedTool))
                or (ambiguous and "ITENS IGUAIS: SELECIONE UM" or (savedSelection.itemLabel and ("AUSENTE: "..savedSelection.itemLabel) or "ESCOLHA A FERRAMENTA"))
            startButton.Text=active and "QUEBRAR: ON" or "QUEBRAR: OFF"
            startButton.BackgroundColor3=active and Color3.fromRGB(182,226,162) or Color3.fromRGB(159,212,139)
        end
        -- Rota observada no video: sair pela borda, descer no apoio e
        -- caminhar pelo lado inferior, sem atravessar os blocos.
        -- Procura posicao real de ataque sob a face exposta, inclusive
        -- pequenos deslocamentos laterais se o centro estiver obstruido.
        local function undersideStand(c,h,r,obj,part)
            local offset=floorOffset(c,h,r)
            local head=c:FindFirstChild("Head")
            local eyeOffset=head and math.clamp(head.Position.Y-r.Position.Y,0.5,3) or 1.5
            local cf,half=part.CFrame,part.Size*0.5
            local extentY=math.abs(cf.RightVector.Y)*half.X+math.abs(cf.UpVector.Y)*half.Y+math.abs(cf.LookVector.Y)*half.Z
            local bottom=part.Position.Y-extentY
            -- A posicao ideal pode ficar abaixo da margem mesmo quando
            -- uma face do bloco e alcancavel de uma posicao segura.
            local rootY=math.max(bottom-eyeOffset-1.35,mining.blockMinSupportY()+offset+0.1)
            local q=rayParams(c);q.RespectCanCollide=false
            local overlap=OverlapParams.new()
            overlap.FilterType=Enum.RaycastFilterType.Exclude
            overlap.FilterDescendantsInstances=platform and {c,platform} or {c}
            overlap.RespectCanCollide=true;overlap.MaxParts=1
            for _,shift in ipairs({Vector3.zero,Vector3.new(half.X*0.55,0,0),Vector3.new(-half.X*0.55,0,0),
                Vector3.new(0,0,half.Z*0.55),Vector3.new(0,0,-half.Z*0.55)}) do
                local point=part.Position+shift
                local root=Vector3.new(point.X,rootY,point.Z)
                local eye=root+Vector3.new(0,eyeOffset,0)
                local delta=point-eye
                if delta.Magnitude>0.05 then
                    local hit=World:Raycast(eye,delta.Unit*6,q)
                    if hit and surfaceDistance(part,root)<=5
                        and (hit.Instance==part or hit.Instance==obj or hit.Instance:IsDescendantOf(obj)) then
                        local boxCenter=root+Vector3.new(0,(eyeOffset-offset)*0.5,0)
                        local body=Vector3.new(2.4,math.max(2.8,offset+eyeOffset-0.15),2.4)
                        if #World:GetPartBoundsInBox(CFrame.new(boxCenter),body,overlap)==0 then
                            return root,rootY-offset-0.1
                        end
                    end
                end
            end
        end
        local function underRoute(token,c,h,r,obj,part,route)
            if not route.valid() then return false end
            keepPlatform()
            if not platform or not supportY then return false end
            local offset=floorOffset(c,h,r)
            local head=c:FindFirstChild("Head")
            local eyeOffset=head and math.clamp(head.Position.Y-r.Position.Y,0.5,3) or 1.5
            local p=rayParams(c)
            local overlap=OverlapParams.new()
            overlap.FilterType=Enum.RaycastFilterType.Exclude
            overlap.FilterDescendantsInstances={c,platform}
            overlap.RespectCanCollide=true
            overlap.MaxParts=1
            local deadline=os.clock()+45
            local shaftWidth=platform.Size.X+0.6
            local function valid()
                return route.valid() and platform and platform.Parent and supportY and os.clock()<deadline
            end
            local function freeBox(center,size)
                return #World:GetPartBoundsInBox(CFrame.new(center),size,overlap)==0
            end
            local function flat(v) return Vector3.new(v.X,0,v.Z) end
            local function visibleFrom(eye)
                local delta=part.Position-eye
                if delta.Magnitude<0.1 then return false end
                local query=rayParams(c);query.RespectCanCollide=false
                local hit=World:Raycast(eye,delta.Unit*6,query)
                return hit and (hit.Instance==part or hit.Instance==obj or hit.Instance:IsDescendantOf(obj)) or false
            end
            local function horizontalFree(from,to)
                local delta=flat(to-from)
                if delta.Magnitude<0.2 then return true end
                local body=Vector3.new(2.6,math.max(2.5,offset+eyeOffset-0.35),2.6)
                local center=from+Vector3.new(0,(eyeOffset-offset)*0.5+0.12,0)
                return not World:Blockcast(CFrame.new(center),body,delta,p)
            end
            local function walkSupport(dest)
                if not valid() then return false end
                if not horizontalFree(r.Position,dest) then return false end
                supportGuard.refresh(c,h,r,false)
                crossing=true
                releaseSprint()
                goalCharacter=c;goal=dest
                local last,best=os.clock(),math.huge
                while valid() do
                    local d=flat(dest-r.Position).Magnitude
                    if d<=0.28 then
                        goal=nil;goalCharacter=nil;crossing=false;h:Move(Vector3.zero,false)
                        return true
                    end
                    if d<best-0.2 then best=d;last=os.clock() end
                    if os.clock()-last>2.5 or r.Position.Y-offset<supportY-1.5 then break end
                    if not horizontalFree(r.Position,r.Position+flat(dest-r.Position).Unit*math.min(2,d)) then break end
                    task.wait(0.04)
                end
                if route.owns() then
                    goal=nil;goalCharacter=nil;crossing=false;h:Move(Vector3.zero,false)
                end
                return false
            end
            local function lowerTo(y)
                if not valid() or y>supportY+0.5 then return false end
                if y<mining.blockMinSupportY() then
                    say("BLOCOS: limite seguro de profundidade | Y "..tostring(mining.blockMinSupportY()))
                    return false
                end
                supportGuard.refresh(c,h,r,true)
                local drop=supportY-y
                if drop<=0.35 then return true end
                -- Confere toda a coluna da plataforma e do personagem.
                local top=r.Position.Y+eyeOffset+0.6
                if not freeBox(Vector3.new(r.Position.X,(top+y-0.5)*0.5,r.Position.Z),
                    Vector3.new(shaftWidth,top-y+0.5,shaftWidth)) then
                    say("BLOCOS: coluna de descida obstruida")
                    return false
                end
                platform:SetAttribute("KuroBlockSupportY",y)
                say("BLOCOS: descendo rapido | "..math.floor(drop).." studs | ate 24/s")
                local lastY,lastProgress=supportY,os.clock()
                while valid() do
                    if supportY<lastY-0.15 then lastY=supportY;lastProgress=os.clock() end
                    if os.clock()-lastProgress>2.5 then
                        say("BLOCOS: descida sem progresso")
                        break
                    end
                    if supportY<=y+0.1 and math.abs(r.Position.Y-offset-supportY)<0.8
                        and math.abs(r.AssemblyLinearVelocity.Y)<3 then
                        platform:SetAttribute("KuroBlockSupportY",nil)
                        return true
                    end
                    if r.Position.Y-offset<supportY-1.5 or r.Position.Y-offset<mining.blockMinSupportY()-0.75 then
                        say("BLOCOS: descida interrompida por seguranca")
                        break
                    end
                    task.wait(0.03)
                end
                if route.owns() and platform then platform:SetAttribute("KuroBlockSupportY",nil) end
                return false
            end
            -- A face inferior precisa estar realmente exposta; nao mira
            -- em pedra enterrada atras de outra. Usa o ponto central abaixo.
            local target,supportTarget=undersideStand(c,h,r,obj,part)
            if not target then say("BLOCOS: face inferior encoberta");return false end
            local rootY=target.Y
            -- Depois de quebrar uma camada, a proxima pode ficar mais alta.
            -- Tenta atacar na altura atual antes de procurar outra borda.
            if r.Position.Y<part.Position.Y and supportTarget>supportY+0.6 then
                for _,shift in ipairs({Vector3.zero,Vector3.new(1.5,0,0),Vector3.new(-1.5,0,0),
                    Vector3.new(0,0,1.5),Vector3.new(0,0,-1.5)}) do
                    if not valid() then return false end
                    local dest=Vector3.new(target.X,r.Position.Y,target.Z)+shift
                    local eye=dest+Vector3.new(0,eyeOffset,0)
                    if visibleFrom(eye) and freeBox(dest+Vector3.new(0,(eyeOffset-offset)*0.5+0.12,0),
                        Vector3.new(2.5,math.max(2.5,offset+eyeOffset-0.35),2.5))
                        and horizontalFree(r.Position,dest) then
                        if walkSupport(dest) and route.arrived() then return true end
                    end
                end
                -- Ajusta a plataforma somente em corredor vertical livre e
                -- apenas ate altura de ataque, sem subir atraves da ilha.
                local rise=supportTarget-supportY
                if rise<=12 and rise>0.6 then
                    local dest=Vector3.new(target.X,r.Position.Y,target.Z)
                    local top=rootY+eyeOffset+0.4
                    local bottom=supportY-0.5
                    if horizontalFree(r.Position,dest) and freeBox(Vector3.new(dest.X,(top+bottom)*0.5,dest.Z),
                        Vector3.new(shaftWidth,top-bottom,shaftWidth)) and walkSupport(dest) then
                        if not valid() then return false end
                        platform:SetAttribute("KuroBlockRaiseY",supportTarget)
                        local untilAt=os.clock()+math.min(5,rise/4+2)
                        while valid() and os.clock()<untilAt do
                            if supportY>=supportTarget-0.1 and math.abs(r.Position.Y-offset-supportY)<0.8 then break end
                            Run.Heartbeat:Wait()
                        end
                        if route.owns() and platform then platform:SetAttribute("KuroBlockRaiseY",nil) end
                        return route.arrived()
                    end
                end
                return false
            end
            if supportTarget<mining.blockMinSupportY() then
                say("BLOCOS: alvo abaixo da margem segura")
                return false
            end
            if supportTarget>supportY+0.6 then return false end
            -- Se ja estiver por baixo, nao volta a superficie.
            if math.abs(supportY-supportTarget)<=0.8 and horizontalFree(r.Position,target) then
                return walkSupport(target) and route.arrived()
            end
            -- Se ja estiver no vazio, desce onde esta em vez de procurar outra borda.
            if supportTarget<supportY-0.8 then
                local lowerRoot=Vector3.new(r.Position.X,rootY,r.Position.Z)
                if horizontalFree(lowerRoot,target) then
                    local top=r.Position.Y+eyeOffset+0.6
                    if freeBox(Vector3.new(r.Position.X,(top+supportTarget-0.5)*0.5,r.Position.Z),
                        Vector3.new(shaftWidth,top-supportTarget+0.5,shaftWidth)) then
                        if lowerTo(supportTarget) then return walkSupport(target) and route.arrived() end
                        return false
                    end
                end
            end
            -- Pesquisa virtual a partir do jogador, em aneis crescentes.
            -- Nao move o personagem ate confirmar uma saida utilizavel.
            local origin=r.Position
            local topY=origin.Y+eyeOffset+1
            local candidates,seenEdges={},{}
            local function edgeKey(v)
                return math.floor(v.X/4+0.5)..":"..math.floor(v.Y/4+0.5)..":"..math.floor(v.Z/4+0.5)
            end
            local function addEdge(xz,dir)
                local key=edgeKey(Vector3.new(xz.X,origin.Y,xz.Z))
                if seenEdges[key] or (failedEdges[key] or 0)>os.clock() then return end
                seenEdges[key]=true
                local shaft=Vector3.new(xz.X,(topY+supportTarget-0.5)*0.5,xz.Z)
                local lowerRoot=Vector3.new(xz.X,rootY,xz.Z)
                if not freeBox(shaft,Vector3.new(shaftWidth,topY-supportTarget+0.5,shaftWidth))
                    or not horizontalFree(lowerRoot,target) then return end
                -- O vazio precisa estar livre ate a altura de destino,
                -- nao somente um buraco raso no piso.
                for inward=5,23,3 do
                    local rimXZ=xz-dir*inward
                    local hit=World:Raycast(Vector3.new(rimXZ.X,origin.Y+4,rimXZ.Z),
                        Vector3.new(0,-(offset+10),0),p)
                    if hit and hit.Normal.Y>=0.5 then
                        local rim=hit.Position+Vector3.new(0,offset,0)
                        local outside=Vector3.new(xz.X,rim.Y,xz.Z)
                        if math.abs(rim.Y-origin.Y)<=6 and horizontalFree(rim,outside) then
                            table.insert(candidates,{rim=rim,outside=outside,key=key,dir=dir,
                                score=(rim-origin).Magnitude+inward+(lowerRoot-target).Magnitude*0.3})
                            return
                        end
                    end
                end
            end
            if lastEdge and math.abs(lastEdge.outside.Y-origin.Y)<=8
                and flat(lastEdge.outside-origin).Magnitude<=180 then
                addEdge(lastEdge.outside,lastEdge.dir)
            end
            if #candidates==0 then
                say("BLOCOS: localizando borda sem caminhar")
                local away=flat(origin-part.Position)
                local startAngle=away.Magnitude>0.2 and math.atan2(away.Z,away.X) or 0
                local sliceAt=os.clock()
                -- Sonda oito direcoes com raios baratos antes dos testes
                -- volumetricos: acha a transicao piso/vazio sem percorrer aneis.
                local probes={}
                local function floorAt(point)
                    return World:Raycast(Vector3.new(point.X,origin.Y+4,point.Z),
                        Vector3.new(0,-(offset+10),0),p)
                end
                for i=0,7 do
                    local angle=startAngle+i*math.pi/4
                    local dir=Vector3.new(math.cos(angle),0,math.sin(angle))
                    local lastSolid=0
                    for _,distance in ipairs({6,12,24,40,60,90,130,180}) do
                        if not valid() then return false end
                        local hit=floorAt(origin+dir*distance)
                        if not hit then
                            local lo,hi=lastSolid,distance
                            for _=1,5 do
                                local mid=(lo+hi)*0.5
                                if floorAt(origin+dir*mid) then lo=mid else hi=mid end
                            end
                            table.insert(probes,{dir=dir,distance=hi})
                            break
                        end
                        lastSolid=distance
                        if os.clock()-sliceAt>=0.0015 then Run.Heartbeat:Wait();sliceAt=os.clock() end
                    end
                end
                table.sort(probes,function(a,b) return a.distance<b.distance end)
                for _,probe in ipairs(probes) do
                    if not valid() then return false end
                    for _,extra in ipairs({shaftWidth*0.5+1.0,6,9,13}) do
                        local distance=probe.distance+extra
                        if distance<=180 then addEdge(origin+probe.dir*distance,probe.dir) end
                        if #candidates>0 then break end
                    end
                    if #candidates>0 then break end
                    if os.clock()-sliceAt>=0.0015 then Run.Heartbeat:Wait();sliceAt=os.clock() end
                end
                -- Busca detalhada somente se as sondas rapidas nao funcionarem.
                if #candidates==0 then
                for radius=6,180,6 do
                    if not valid() then return false end
                    local count=math.clamp(math.ceil(2*math.pi*radius/10),8,72)
                    for i=0,count-1 do
                        if not valid() then return false end
                        local angle=startAngle+i*2*math.pi/count
                        local dir=Vector3.new(math.cos(angle),0,math.sin(angle))
                        addEdge(origin+dir*radius,dir)
                        if os.clock()-sliceAt>=0.0015 then Run.Heartbeat:Wait();sliceAt=os.clock() end
                    end
                    -- A primeira faixa com borda valida ja basta.
                    if #candidates>0 then break end
                    Run.Heartbeat:Wait();sliceAt=os.clock()
                end
                end
            end
            table.sort(candidates,function(a,b) return a.score<b.score end)
            for i=1,math.min(3,#candidates) do
                if not valid() then return false end
                local edge=candidates[i]
                local function atRim()
                    return valid() and flat(r.Position-edge.rim).Magnitude<=1.2 and math.abs(r.Position.Y-edge.rim.Y)<=2
                end
                local rimRoute={valid=valid,owns=route.owns,arrived=atRim,harvest=true}
                if not atRim() then
                    -- Anda imediatamente se o piso ate a borda estiver livre.
                    -- Pathfinding continua como alternativa para obstaculos.
                    local delta=flat(edge.rim-r.Position)
                    local direct=math.abs(edge.rim.Y-r.Position.Y)<=2 and horizontalFree(r.Position,edge.rim)
                    if direct and delta.Magnitude>0.2 then
                        local from=r.Position
                        for d=0,delta.Magnitude,3 do
                            local sample=from+delta.Unit*d
                            local floor=World:Raycast(sample+Vector3.new(0,2,0),Vector3.new(0,-(offset+4),0),p)
                            if not floor or floor.Normal.Y<0.5 or math.abs(floor.Position.Y-(from.Y-offset))>1.5 then direct=false;break end
                        end
                    end
                    if direct then
                        say("BLOCOS: andando direto para a borda")
                        walkSupport(edge.rim)
                        if not route.owns() then return false end
                        stopWalk()
                    end
                end
                if not atRim() then
                    local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=math.max(4,offset+1.5),
                        AgentCanJump=true,AgentCanClimb=true,WaypointSpacing=3})
                    local ok=pcall(function() path:ComputeAsync(r.Position,edge.rim-Vector3.new(0,offset-0.1,0)) end)
                    if ok and valid() and path.Status==Enum.PathStatus.Success then
                        local points=path:GetWaypoints()
                        if #points>0 then walkPath(token,c,h,r,obj,part,path,points,rimRoute) else path:Destroy() end
                    else path:Destroy() end
                    if not route.owns() then return false end
                    stopWalk()
                end
                if atRim() then
                    say("BLOCOS: saindo pela borda")
                    if walkSupport(edge.outside) and lowerTo(supportTarget) then
                        lastEdge=edge
                        say("BLOCOS: aproximando por baixo")
                        return walkSupport(target) and route.arrived()
                    end
                    -- Se nem saiu da borda, pode tentar outro acesso.
                    -- Se ja desceu, mantem a altura e nao volta para cima.
                    failedEdges[edge.key]=os.clock()+60
                    if not atRim() then return false end
                end
                failedEdges[edge.key]=os.clock()+60
            end
            return false
        end
        -- Consulta espacial limitada: nao percorre o mapa inteiro entre
        -- dois blocos vizinhos. Prioriza um alvo ja visivel em alcance.
        -- Indice auxiliar somente para mineracao. Nao altera contagens do HUD.
        -- Novos blocos replicados perto do jogador podem ser reconhecidos sem
        -- disparar ATUALIZAR nem percorrer o mapa inteiro.
        local localTargets=setmetatable({}, {__mode="k"})
        local localProbeAt=setmetatable({}, {__mode="k"})
        local function nearbyTarget(c,h,r)
            local overlap=OverlapParams.new()
            overlap.FilterType=Enum.RaycastFilterType.Exclude
            overlap.FilterDescendantsInstances=platform and {c,platform} or {c}
            overlap.RespectCanCollide=false
            overlap.MaxParts=128
            local head=c:FindFirstChild("Head")
            local eye=head and head.Position or r.Position+Vector3.new(0,1.5,0)
            local p=rayParams(c);p.RespectCanCollide=false
            local seen={}
            local best,bestDistance,near,nearDistance
            for _,raw in ipairs(World:GetPartBoundsInRadius(r.Position,12,overlap)) do
                local item=cachedParts[raw] or cachedObjects[raw]
                if not item then
                    local model=raw:FindFirstAncestorOfClass("Model")
                    item=model and cachedObjects[model] or localTargets[raw]
                    if not item and (localProbeAt[raw] or 0)<=os.clock() then
                        localProbeAt[raw]=os.clock()+2
                        local name,part=candidate(raw)
                        local obj=raw
                        if model then
                            local mn,mp=candidate(model)
                            if mn and mp then obj,name,part=model,mn,mp end
                        end
                        if name and part and selectedTypes[name] then
                            item={obj=obj,part=part,name=name}
                            localTargets[raw]=item
                        end
                    end
                end
                if item and not seen[item.obj] and selectedTypes[item.name] then
                    seen[item.obj]=true
                    if item.obj:IsDescendantOf(World) and item.part:IsDescendantOf(World)
                        and (retry[item.obj] or 0)<=os.clock() and not supportGuard.protected(item.obj,item.part) then
                        local distance=surfaceDistance(item.part,r.Position)
                        -- Uma face inferior indisponivel nao prova que todas
                        -- as faces ou rotas de piso estejam bloqueadas.
                        if not nearDistance or distance<nearDistance then
                            near,nearDistance=item,distance
                        end
                        if distance<=5 and (not bestDistance or distance<bestDistance) then
                            local part=item.part
                            local q=part.CFrame:PointToObjectSpace(eye)
                            local half=part.Size*0.46
                            local point=part.CFrame:PointToWorldSpace(Vector3.new(
                                math.clamp(q.X,-half.X,half.X),math.clamp(q.Y,-half.Y,half.Y),math.clamp(q.Z,-half.Z,half.Z)))
                            for _,pos in ipairs({point,part.Position}) do
                                local delta=pos-eye
                                if delta.Magnitude>0.05 then
                                    local hit=World:Raycast(eye,delta.Unit*6,p)
                                    if hit and (hit.Instance==part or hit.Instance==item.obj or hit.Instance:IsDescendantOf(item.obj)) then
                                        best,bestDistance=item,distance
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end
            return best or near
        end
        local function work(token,tool)
            local broken=0
            local confirmedTool
            local nextStrikeAt=0
            while current(token) and category=="blocks" do
                local c,h,r=character()
                if not c or not table.find(listItems(),tool) then return "Ferramenta ou personagem indisponivel." end
                local function owns() return current(token) and category=="blocks" and me.Character==c and h.Health>0 end
                if r.Position.Y-floorOffset(c,h,r)<mining.blockMinSupportY()-0.75 then
                    stopWalk()
                    return "Abaixo da margem segura: retorne a superficie."
                end
                supportGuard.refresh(c,h,r,false)
                local groups=cachedGroups
                local entry=nearbyTarget(c,h,r)
                local bestDistance
                local origin=r.Position
                local sliceAt=os.clock()
                local checked=0
                if not entry then
                for name,items in pairs(groups) do
                    if selectedTypes[name] then
                        for _,item in ipairs(items) do
                            if not owns() then return "Cancelado." end
                            if item.obj:IsDescendantOf(World) and item.part:IsDescendantOf(World)
                                and (retry[item.obj] or 0)<=os.clock() and not supportGuard.protected(item.obj,item.part) then
                                local distance=surfaceDistance(item.part,origin)
                                if not bestDistance or distance<bestDistance then
                                    entry={obj=item.obj,part=item.part,name=name}
                                    bestDistance=distance
                                end
                            end
                            checked+=1
                            if checked>=128 or os.clock()-sliceAt>=0.0015 then
                                Run.Heartbeat:Wait()
                                checked=0;sliceAt=os.clock()
                            end
                        end
                    end
                end
                end
                if not owns() then return "Cancelado." end
                if not entry then
                    stopWalk()
                    local live,waiting=0,0
                    local above,below,protected=0,0,0
                    local soon=os.clock()+0.5
                    for name,items in pairs(groups) do
                        if selectedTypes[name] then
                            for i,item in ipairs(items) do
                                if not owns() then return "Cancelado." end
                                if item.obj:IsDescendantOf(World) and item.part:IsDescendantOf(World) then
                                    live+=1
                                    if item.part.Position.Y>=r.Position.Y then above+=1 else below+=1 end
                                    if supportGuard.protected(item.obj,item.part) then protected+=1 end
                                    local at=retry[item.obj] or 0
                                    if at>os.clock() then waiting+=1;soon=math.min(soon,at) end
                                end
                                if i%128==0 then Run.Heartbeat:Wait() end
                            end
                        end
                    end
                    say("BLOCOS: "..broken.." quebrados | "..live.." no indice | "..waiting.." aguardando | "..protected.." protegidos\n"
                        ..above.." acima | "..below.." abaixo | Y pe: "..string.format("%.1f",r.Position.Y-floorOffset(c,h,r)))
                    task.wait(math.clamp(soon-os.clock(),0.1,0.5));continue
                end
                local obj,part=entry.obj,entry.part
                local liveName,livePart=candidate(obj)
                if liveName~=entry.name or livePart~=part then
                    retry[obj]=os.clock()+20
                    task.wait(0.03)
                    continue
                end
                -- O alvo fica fixo neste ciclo; atualizacoes do indice nao o substituem.
                local function valid() return owns() and obj:IsDescendantOf(World) and part:IsDescendantOf(World) end
                local function destroyed()
                    local hp=observedTreeHealth(obj,part)
                    return not obj:IsDescendantOf(World) or not part:IsDescendantOf(World)
                        or (type(hp)=="number" and hp<=0)
                end
                local function hitTarget(hit)
                    return hit and not supportGuard.protected(obj,part)
                        and not supportGuard.protected(hit.Instance,hit.Instance)
                        and (hit.Instance==part or hit.Instance==obj or hit.Instance:IsDescendantOf(obj))
                end
                local function aimPoints(eye)
                    local half=part.Size*0.5
                    local q=part.CFrame:PointToObjectSpace(eye)
                    local nearest=Vector3.new(math.clamp(q.X,-half.X*0.92,half.X*0.92),
                        math.clamp(q.Y,-half.Y*0.92,half.Y*0.92),math.clamp(q.Z,-half.Z*0.92,half.Z*0.92))
                    local points={part.CFrame:PointToWorldSpace(nearest),part.Position}
                    for _,v in ipairs({Vector3.xAxis,-Vector3.xAxis,Vector3.yAxis,-Vector3.yAxis,Vector3.zAxis,-Vector3.zAxis}) do
                        table.insert(points,part.CFrame:PointToWorldSpace(v*half*0.90))
                    end
                    return points
                end
                local function visiblePoint(eye)
                    local p=rayParams(c);p.RespectCanCollide=false
                    for _,point in ipairs(aimPoints(eye)) do
                        local delta=point-eye
                        if delta.Magnitude>0.05 and hitTarget(World:Raycast(eye,delta.Unit*6,p)) then
                            return point
                        end
                    end
                end
                local function arrived()
                    if not valid() or surfaceDistance(part,r.Position)>5 then return false end
                    local head=c:FindFirstChild("Head")
                    local eye=head and head.Position or r.Position+Vector3.new(0,1.5,0)
                    return visiblePoint(eye)~=nil
                end
                local route={valid=valid,owns=owns,arrived=arrived,harvest=true}
                local function recover(attempt)
                    if arrived() then return true end
                    travelCamera()
                    -- A partir de baixo, tenta o acesso inferior antes de procurar piso superior.
                    local lower=r.Position.Y<part.Position.Y-part.Size.Y*0.5
                    local below=part.Position.Y+part.Size.Y*0.5<r.Position.Y-floorOffset(c,h,r)-0.5
                    local stoneBelow=entry.name=="Pedra" and part.Position.Y<r.Position.Y-floorOffset(c,h,r)
                    if lower or below or stoneBelow then
                        say("BLOCOS: acesso inferior direto | alvo fixo "..entry.name)
                        if underRoute(token,c,h,r,obj,part,route) then stopWalk();return arrived() end
                        if not owns() then return false end
                        stopWalk()
                        -- Se o acesso inferior falhar, ainda pode existir
                        -- uma rota terrestre ate outra face do bloco.
                    end
                    for i=1,2 do
                        if not valid() then return false end
                        local path,points=approach(token,c,h,r,obj,part,(attempt+i)%2+1,route)
                        if path and walkPath(token,c,h,r,obj,part,path,points,route) then break end
                        if not owns() then return false end
                        stopWalk()
                    end
                    if not owns() then return false end
                    stopWalk()
                    if not arrived() and valid() and not (lower or below or stoneBelow) then
                        say("BLOCOS: acesso inferior | alvo fixo "..entry.name)
                        underRoute(token,c,h,r,obj,part,route)
                        if not owns() then return false end
                        stopWalk()
                    end
                    return arrived()
                end
                say("BLOCOS: alvo fixo "..entry.name.." | "..broken.." quebrados")
                local sent=0
                local lastReason="sem rota"
                local hp=observedTreeHealth(obj,part)
                local recovery=0
                local noProgressAt=os.clock()
                local lockedPoint
                while valid() and not destroyed() and recovery<3 do
                    if not arrived() then
                        recovery+=1
                        lockedPoint=nil
                        say("BLOCOS: recuperando mesmo alvo | "..recovery.."/3")
                        local beforeRecovery=r.Position
                        if not recover(recovery) then
                            lastReason="sem acesso ao alvo"
                            -- Nao insiste no mesmo alvo se nenhuma tentativa
                            -- produziu movimento relevante; procura outro.
                            if (r.Position-beforeRecovery).Magnitude<0.75 then break end
                            task.wait(0.12)
                            continue
                        end
                        noProgressAt=os.clock()
                        -- Chegar com sucesso na terceira tentativa nao deve
                        -- encerrar os golpes no proximo ciclo.
                        recovery=math.min(recovery,2)
                    end
                    if not valid() or destroyed() then break end
                    supportGuard.refresh(c,h,r,false)
                    if supportGuard.protected(obj,part) then lastReason="apoio protegido";break end
                    if r.Position.Y-floorOffset(c,h,r)<mining.blockMinSupportY()-0.75 then lastReason="limite seguro";break end
                    if confirmedTool~=tool then
                        if not harvest.selectTool(token,c,tool) then return "Ferramenta selecionada nao confirmada na hotbar." end
                        confirmedTool=tool
                    elseif equipped(c)~=tool then
                        return "Ferramenta mudou; aguardando nova tentativa."
                    end
                    if not mining.hasAimCamera() and not travelCamera(true) then lastReason="camera indisponivel";break end
                    local cam=World.CurrentCamera
                    if not cam then lastReason="camera indisponivel";break end
                    local head=c:FindFirstChild("Head")
                    local point=visiblePoint(head and head.Position or r.Position+Vector3.new(0,1.5,0))
                    if point and (not lockedPoint or (lockedPoint-point).Magnitude>0.15) then
                        if harvest.aimAt(token,c,point) then
                            lockedPoint=point
                            Run.RenderStepped:Wait()
                            Run.RenderStepped:Wait()
                        else lockedPoint=nil end
                    end
                    if not owns() then return "Cancelado." end
                    if equipped(c)~=tool then return "Ferramenta mudou; aguardando nova tentativa." end
                    cam=World.CurrentCamera
                    local hit
                    if point and lockedPoint and cam and mining.hasAimCamera() then
                        local x,y=math.floor(cam.ViewportSize.X/2+0.5),math.floor(cam.ViewportSize.Y/2+0.5)
                        pcall(function() vim:SendMouseMoveEvent(x,y,game) end)
                        Run.RenderStepped:Wait()
                        if not valid() or equipped(c)~=tool then break end
                        cam=World.CurrentCamera
                        if cam and mining.hasAimCamera() then
                            local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
                            local p=rayParams(c);p.RespectCanCollide=false
                            hit=World:Raycast(ray.Origin,ray.Direction*mining.viewRayLength(6),p)
                        end
                        supportGuard.refresh(c,h,r,false)
                        if supportGuard.protected(obj,part) then lastReason="apoio protegido";break end
                        if hitTarget(hit) and os.clock()>=nextStrikeAt then
                            reticleColor(Color3.fromRGB(70,255,145))
                            local press={x=x,y=y};heldAttack=press
                            local ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
                            local releaseAt=os.clock()+CLICK_HOLD
                            repeat
                                Run.Heartbeat:Wait()
                                if owns() then supportGuard.refresh(c,h,r,false) end
                            until os.clock()>=releaseAt or not owns() or destroyed() or supportGuard.protected(obj,part)
                            releaseAttack(press)
                            nextStrikeAt=os.clock()+CLICK_GAP
                            if not owns() then return "Cancelado." end
                            if ok then sent+=1 else lastReason="falha de clique" end
                            -- Se a quebra ocorrer durante o intervalo, sai no
                            -- mesmo Heartbeat. O proximo alvo pode ser mirado
                            -- imediatamente, mantendo o intervalo de golpes.
                            while os.clock()<nextStrikeAt and owns() and not destroyed() do
                                Run.Heartbeat:Wait()
                            end
                        end
                    end
                    if not owns() then return "Cancelado." end
                    if destroyed() then break end
                    local now=observedTreeHealth(obj,part)
                    if type(now)=="number" and type(hp)=="number" and now<hp then
                        noProgressAt=os.clock()
                        recovery=0
                    end
                    hp=now
                    if not hitTarget(hit) then
                        lockedPoint=nil
                        lastReason="mira bloqueada"
                        -- Uma falha de raio nao troca o alvo: tenta outra face
                        -- e concede tempo para a camera estabilizar.
                        task.wait(0.10)
                    end
                    if os.clock()-noProgressAt>=15 then
                        recovery+=1
                        lockedPoint=nil
                        stopWalk()
                        lastReason="sem progresso apos 15s"
                        if recovery<3 then
                            say("BLOCOS: retomando mesmo alvo | "..recovery.."/3 | "..sent.." cliques")
                            recover(recovery)
                            if not owns() then return "Cancelado." end
                        end
                        noProgressAt=os.clock()
                    end
                end
                if not owns() then return "Cancelado." end
                if destroyed() then
                    -- Libera input e mira sem voltar a terceira pessoa.
                    -- A proxima rota so muda a camera se precisar caminhar.
                    harvest.cleanup()
                    releaseAttack(heldAttack)
                    goal=nil;goalCharacter=nil;crossing=false;routeDescending=false
                    releaseSprint()
                    h:Move(Vector3.zero,false)
                    if platform then platform:SetAttribute("KuroBlockSupportY",nil) end
                    broken+=1
                    retry[obj]=os.clock()+20
                    say("BLOCOS: "..entry.name.." quebrado | total "..broken)
                else
                    stopWalk()
                    -- Falha de rota e temporaria: permite testar outros
                    -- candidatos antes de reconsiderar o mesmo alvo.
                    retry[obj]=os.clock()+(lastReason=="sem acesso ao alvo" and 20 or 5)
                    say("BLOCOS: alvo liberado apos recuperacoes | "..lastReason.." | "..sent.." cliques")
                end
            end
            return "Blocos desativado."
        end
        function ui.stop(message)
            generation+=1;active=false
            stopWalk();removePlatform();paint()
            if category=="blocks" then ui.refresh(true) end
            if message then say(message) end
        end
        connect(refreshButton.Activated,function()
            if ui.requestScan() then
                ui.refresh(false)
                if not active then say("BLOCOS: atualizando indice uma vez...") end
            end
        end)
        function ui.start()
            if category~="blocks" or not running then return end
            if active then return end
            ui.refresh(true)
            if not hasScanned then say("Toque em ATUALIZAR para carregar os blocos.");return end
            local chosen=false
            for _,value in pairs(selectedTypes) do if value then chosen=true;break end end
            if not chosen or not selectedTool then say("Selecione blocos e uma ferramenta.");return end
            if not vim then say("Virtual Input indisponivel.");return end
            generation+=1;active=true;paint()
            supportGuard.character=nil
            say("BLOCOS: localizando alvo e acesso...")
            local token,tool=generation,selectedTool
            local toolName,toolLabel=tool.Name,itemLabel(tool)
            ui.refresh(false)
            task.spawn(function()
                while current(token) and category=="blocks" do
                    if not table.find(listItems(),tool) then
                        local match,ambiguous
                        for _,candidateTool in ipairs(listItems()) do
                            if candidateTool.Name==toolName and itemLabel(candidateTool)==toolLabel then
                                if match then ambiguous=true;break end
                                match=candidateTool
                            end
                        end
                        if match and not ambiguous then tool=match;selectedTool=match end
                    end
                    local ok,result=pcall(work,token,tool)
                    if not current(token) then break end
                    stopWalk();paint()
                    say("BLOCOS ON | "..(ok and tostring(result) or ("Erro: "..tostring(result))).." | nova tentativa")
                    task.wait(1)
                end
            end)
        end
        connect(startButton.Activated,function()
            if active then ui.stop("Blocos desativado.") else ui.start() end
        end)
        return ui
    end
    local blocks=initializeBlocks()
    mining.resumeBlocks=blocks.start
    local inspector=(function()
        local ui={controls={}}
        local heading=label("INSPECIONAR OBJETO | L: FIXAR",12,84,276,23)
        heading.Font=Enum.Font.GothamBold
        local pin=button("FIXAR (L)",12,111,133,31)
        local mode=button("ALVO: PARTE",151,111,137,31)
        local copy=button("COPIAR INFORMAÇÕES",12,148,276,30)
        local beforeButton=button("ANTES / GRAVAR",12,184,134,30)
        local diffButton=button("DEPOIS / DIFF",152,184,136,30)
        local nearbyButton=button("VIZINHOS: OFF",12,220,134,30)
        local liveButton=button("MONITOR: OFF",152,220,136,30)
        local scroll=Instance.new("ScrollingFrame")
        scroll.Position=UDim2.fromOffset(12,256)
        scroll.Size=UDim2.fromOffset(276,254)
        scroll.BackgroundColor3=Color3.fromRGB(230,241,226)
        scroll.BorderSizePixel=0
        scroll.ScrollBarThickness=6
        scroll.CanvasSize=UDim2.fromOffset(0,0)
        scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
        scroll.ScrollingDirection=Enum.ScrollingDirection.Y
        scroll.Parent=frame
        Instance.new("UICorner",scroll).CornerRadius=UDim.new(0,8)
        local info=Instance.new("TextLabel")
        info.Position=UDim2.fromOffset(8,6)
        info.Size=UDim2.new(1,-20,0,0)
        info.AutomaticSize=Enum.AutomaticSize.Y
        info.BackgroundTransparency=1
        info.Font=Enum.Font.Code
        info.TextSize=12
        info.TextColor3=Color3.fromRGB(32,69,43)
        info.TextWrapped=true
        info.TextXAlignment=Enum.TextXAlignment.Left
        info.TextYAlignment=Enum.TextYAlignment.Top
        info.Text="Passe o mouse sobre um objeto do mundo."
        info.Parent=scroll
        ui.controls={heading,pin,mode,copy,beforeButton,diffButton,nearbyButton,liveButton,scroll}
        local mark=Instance.new("Highlight")
        mark.Name="KuroLocalInspectorHighlight"
        mark.FillColor=Color3.fromRGB(48,235,155)
        mark.OutlineColor=Color3.fromRGB(230,255,245)
        mark.FillTransparency=0.78
        mark.OutlineTransparency=0
        mark.DepthMode=Enum.HighlightDepthMode.Occluded
        mark.Enabled=false
        mark.Parent=World
        -- A marca local e removida inclusive no Auto Reload e no X.
        gui.Destroying:Connect(function() mark:Destroy() end)
        local mouse=me:GetMouse()
        local hovered,selected
        local pinned,modelMode=false,false
        local lastText=""
        local nearby,monitor,showDiff=false,false,false
        local baseline,previous,center
        local fixedRoot
        local changes={}
        local petChanges={}
        local ids=setmetatable({}, {__mode="k"})
        local serial=0
        local radius=6
        local nextScan=0
        local cachedParts={}
        local function clean(v)
            local ok,value=pcall(tostring,v)
            if not ok then return "?" end
            value=value:gsub("[\r\n]"," ")
            return #value>240 and value:sub(1,237).."..." or value
        end
        local function vector(v)
            return string.format("%.2f, %.2f, %.2f",v.X,v.Y,v.Z)
        end
        local function describe(obj,part)
            local lines={}
            local function add(k,v) table.insert(lines,k..": "..clean(v)) end
            local function details(node)
                local attrs=node:GetAttributes()
                local names={}
                for name in pairs(attrs) do table.insert(names,name) end
                table.sort(names)
                if #names==0 then table.insert(lines,"  (nenhum atributo)") end
                for i,name in ipairs(names) do
                    if i>40 then table.insert(lines,"  ...");break end
                    add("  "..name,attrs[name])
                end
                local tags=Collection:GetTags(node)
                table.sort(tags)
                add("Tags",#tags>0 and table.concat(tags,", ") or "--")
            end
            add("Nome",obj.Name)
            add("Classe",obj.ClassName)
            add("Caminho",obj:GetFullName())
            add("Pai",obj.Parent and obj.Parent.Name or "--")
            if part and part:IsDescendantOf(World) then
                table.insert(lines,"\nPARTE SOB O MOUSE")
                add("Nome",part.Name)
                add("Classe",part.ClassName)
                add("Posição",vector(part.Position))
                add("Tamanho",vector(part.Size))
                add("Cor",string.format("%d, %d, %d",math.round(part.Color.R*255),math.round(part.Color.G*255),math.round(part.Color.B*255)))
                add("Material",part.Material.Name)
                add("Transparência",part.Transparency)
                add("Transp. local",part.LocalTransparencyModifier)
                add("Ancorado",part.Anchored)
                add("Colisão",part.CanCollide)
                add("CanQuery",part.CanQuery)
                local _,_,root=character()
                if root then add("Distância",string.format("%.1f studs",(part.Position-root.Position).Magnitude)) end
                if part:IsA("MeshPart") then
                    add("MeshId",part.MeshId);add("TextureID",part.TextureID)
                end
            end
            table.insert(lines,"\nATRIBUTOS DO OBJETO")
            details(obj)
            if part and part~=obj then
                table.insert(lines,"\nATRIBUTOS DA PARTE")
                details(part)
            end
            local ancestor=obj.Parent
            for i=1,3 do
                if not ancestor or ancestor==World then break end
                table.insert(lines,"\nANCESTRAL "..i.." | "..clean(ancestor.Name))
                add("Classe",ancestor.ClassName)
                details(ancestor)
                ancestor=ancestor.Parent
            end
            local children=obj:GetChildren()
            table.insert(lines,"\nFILHOS ("..#children..")")
            for i,child in ipairs(children) do
                if i>45 then table.insert(lines,"  ...");break end
                add("  "..child.Name,child.ClassName)
                if child:IsA("BoolValue") or child:IsA("IntValue") or child:IsA("NumberValue") or child:IsA("StringValue") then
                    add("    Valor",child.Value)
                elseif child:IsA("SpecialMesh") then
                    add("    MeshId",child.MeshId);add("    TextureId",child.TextureId)
                elseif child:IsA("Decal") or child:IsA("Texture") then
                    add("    Texture",child.Texture);add("    Transparência",child.Transparency)
                elseif child:IsA("SurfaceAppearance") then add("    ColorMap",child.ColorMap)
                elseif child:IsA("ProximityPrompt") then
                    add("    Objeto",child.ObjectText);add("    Ação",child.ActionText);add("    Ativo",child.Enabled)
                end
            end
            return table.concat(lines,"\n")
        end
        local function snapshot(pos,root,includeNeighbors)
            local rows,parts={},{}
            local excluded=me.Character
            -- Inclui partes visuais CanQuery=false, ausentes das consultas espaciais.
            -- Limita o raio e o volume do relatorio, sem tocar objetos.
            local function distance(part)
                local q=part.CFrame:PointToObjectSpace(pos)
                local half=part.Size*0.5
                local point=Vector3.new(math.clamp(q.X,-half.X,half.X),math.clamp(q.Y,-half.Y,half.Y),math.clamp(q.Z,-half.Z,half.Z))
                return (q-point).Magnitude
            end
            for _,node in ipairs(includeNeighbors and World:GetDescendants() or {}) do
                if node:IsA("BasePart") and node~=platform and (not excluded or not node:IsDescendantOf(excluded)) then
                    local d=distance(node)
                    if d<=radius and (node.Position-pos).Magnitude<=radius+math.max(3,node.Size.Magnitude*0.5) then
                        parts[#parts+1]={node=node,d=d}
                    end
                end
            end
            table.sort(parts,function(a,b)
                if a.node==root then return b.node~=root end
                if b.node==root then return false end
                if a.d==b.d then return (a.node.Position-pos).Magnitude<(b.node.Position-pos).Magnitude end
                return a.d<b.d
            end)
            local seen={}
            local recorded=0
            local function record(node)
                if seen[node] or recorded>=300 then return end
                recorded+=1
                seen[node]=true
                if not ids[node] then serial+=1;ids[node]=serial end
                local row={path=node:GetFullName(),class=node.ClassName,props={}}
                local p=row.props
                local function put(k,v) p[k]=clean(v) end
                local function property(k)
                    local ok,v=pcall(function() return node[k] end)
                    if ok then put(k,v) end
                end
                local attrs=node:GetAttributes()
                for k,v in pairs(attrs) do put("attr."..k,v) end
                local tags=Collection:GetTags(node);table.sort(tags)
                put("tags",table.concat(tags,", "))
                if node:IsA("BasePart") then
                    put("Position",vector(node.Position));put("Size",vector(node.Size))
                    put("Color",node.Color)
                    for _,k in ipairs({"Transparency","LocalTransparencyModifier","Material","CanQuery","CanCollide","Anchored"}) do property(k) end
                    if node:IsA("MeshPart") then property("MeshId");property("TextureID") end
                elseif node:IsA("SpecialMesh") then
                    for _,k in ipairs({"MeshId","TextureId","Scale","Offset","VertexColor"}) do property(k) end
                elseif node:IsA("Decal") or node:IsA("Texture") then
                    property("Texture");property("Transparency");property("Color3")
                elseif node:IsA("SurfaceAppearance") then
                    for _,k in ipairs({"ColorMap","NormalMap","RoughnessMap","MetalnessMap"}) do property(k) end
                elseif node:IsA("ValueBase") and not node:IsA("ObjectValue") then property("Value")
                elseif node:IsA("ProximityPrompt") then
                    for _,k in ipairs({"ObjectText","ActionText","Enabled","MaxActivationDistance","KeyboardKeyCode"}) do property(k) end
                elseif node:IsA("BillboardGui") then property("Enabled")
                elseif node:IsA("TextLabel") or node:IsA("TextButton") then property("Text");property("Visible") end
                rows[ids[node]]=row
            end
            local kept=math.min(#parts,80)
            if not includeNeighbors then
                -- Escopo exato: nunca visita ancestral, irmao ou objeto vizinho.
                local descendants=root:GetDescendants()
                record(root)
                for _,child in ipairs(root:GetChildren()) do
                    if child:IsA("ValueBase") or child:IsA("ProximityPrompt") then record(child) end
                end
                for _,child in ipairs(descendants) do
                    if child:IsA("ValueBase") or child:IsA("ProximityPrompt") then record(child) end
                end
                for _,child in ipairs(descendants) do
                    record(child)
                    if recorded>=300 then break end
                end
                local pet={}
                for _,name in ipairs({"LastPet","Happiness","AnimalProductReady","AnimalStatus","EntityUUID","NextProductProgress"}) do
                    local node=root:FindFirstChild(name)
                    if node and node:IsA("ValueBase") then pet[name]=clean(node.Value) end
                end
                if pet.LastPet and harvest and harvest.cowSignal then
                    local _,_,playerRoot=character()
                    local animalPart=root:FindFirstChild("HumanoidRootPart")
                    if animalPart and animalPart:IsA("BasePart") then
                        local source,_,detail,aimed=harvest.cowSignal(root,animalPart,playerRoot,true)
                        pet.PetSignal=source or "sem sinal direto"
                        local eligible,_,_,_,basis,remaining=harvest.cowReady(root,playerRoot)
                        pet.PetRemote=eligible and (basis or "elegivel") or (remaining and ("espera "..math.ceil(remaining).."s") or "indeterminado")
                        pet.PetGUI=detail
                        pet.PetAim=aimed and "sim" or "nao"
                        if playerRoot then pet.PetDistance=string.format("%.1f studs",(animalPart.Position-playerRoot.Position).Magnitude) end
                    end
                end
                return {rows=rows,total=#descendants+1,kept=recorded,pos=pos,scope="objeto",pet=pet,path=root:GetFullName()}
            end
            for i=1,kept do
                local node=parts[i].node
                record(node)
                for _,child in ipairs(node:GetDescendants()) do
                    if child:IsA("BasePart") or child:IsA("SpecialMesh") or child:IsA("Decal") or child:IsA("Texture")
                        or child:IsA("SurfaceAppearance") or child:IsA("ValueBase") or child:IsA("ProximityPrompt")
                        or child:IsA("BillboardGui") or child:IsA("TextLabel") then record(child) end
                    if recorded>=300 then break end
                end
            end
            if root and root:IsDescendantOf(World) then
                record(root)
                local parent=root.Parent
                for i=1,2 do
                    if not parent or parent==World then break end
                    record(parent)
                    for _,child in ipairs(parent:GetChildren()) do
                        if child:IsA("ValueBase") then record(child) end
                    end
                    parent=parent.Parent
                end
            end
            return {rows=rows,total=#parts,kept=kept,pos=pos,scope="vizinhos",path=root and root:GetFullName() or "--"}
        end
        local function difference(a,b)
            local out={}
            local function add(line) if #out<240 then out[#out+1]=line end end
            for id,row in pairs(a.rows) do
                local new=b.rows[id]
                if not new then add("- REMOVIDO: "..row.path.." ["..row.class.."]")
                else
                    if row.path~=new.path then add("~ CAMINHO: "..row.path.." -> "..new.path) end
                    for key,value in pairs(row.props) do
                        if new.props[key]~=value and not (a.scope=="objeto" and key=="Position") then add("~ "..new.path.." | "..key..": "..value.." -> "..(new.props[key] or "(removido)")) end
                    end
                    for key,value in pairs(new.props) do
                        if row.props[key]==nil then add("+ "..new.path.." | "..key..": "..value) end
                    end
                end
            end
            for id,row in pairs(b.rows) do
                if not a.rows[id] then
                    local props={}
                    for k,v in pairs(row.props) do props[#props+1]=k.."="..v end
                    table.sort(props)
                    add("+ ADICIONADO: "..row.path.." ["..row.class.."] | "..table.concat(props,"; "))
                end
            end
            table.sort(out)
            return out
        end
        local function targetRoot(part)
            if not part then return nil end
            local node=part
            while node and node~=World do
                if node:IsA("Model") and node:FindFirstChild("EntityUUID") and node:FindFirstChild("LastPet") then return node end
                node=node.Parent
            end
            return modelMode and (part:FindFirstAncestorOfClass("Model") or part) or part
        end
        local function capture()
            local root=pinned and fixedRoot or targetRoot(hovered)
            if not root or not root:IsDescendantOf(World) then return nil,"Alvo original descarregado; gravacao preservada." end
            center=root:IsA("Model") and root:GetPivot().Position or root.Position
            local ok,result=pcall(snapshot,center,root,nearby)
            if ok then return result end
            return nil,tostring(result)
        end
        local function petSummary(before,after)
            if not before or not after or not before.pet or not after.pet or not before.pet.LastPet then return "" end
            local out={"DADOS DO ANIMAL (ANTES -> AGORA)"}
            for _,name in ipairs({"LastPet","Happiness","AnimalProductReady","AnimalStatus","NextProductProgress","PetSignal","PetRemote","PetGUI","PetAim","PetDistance"}) do
                if before.pet[name] or after.pet[name] then out[#out+1]=name..": "..(before.pet[name] or "--").." -> "..(after.pet[name] or "--") end
            end
            return table.concat(out,"\n").."\n\n"
        end
        local function resetCapture()
            baseline=nil;previous=nil;center=nil;showDiff=false;changes={};petChanges={};cachedParts={};nextScan=0
            beforeButton.Text="ANTES / GRAVAR";diffButton.Text="DEPOIS / DIFF"
        end
        local function nearbyText(snap)
            local out={"VIZINHOS | raio 6 studs | "..snap.kept.."/"..snap.total.." partes"}
            local items={}
            for _,row in pairs(snap.rows) do
                local fields={}
                for k,v in pairs(row.props) do fields[#fields+1]=k.."="..v end
                table.sort(fields)
                items[#items+1]=row.path.." ["..row.class.."]\n  "..table.concat(fields," | ")
            end
            table.sort(items)
            for i=1,math.min(120,#items) do out[#out+1]=items[i] end
            return table.concat(out,"\n")
        end
        local function overHud()
            local p=UIS:GetMouseLocation()
            local a,z=frame.AbsolutePosition,frame.AbsoluteSize
            return p.X>=a.X and p.X<=a.X+z.X and p.Y>=a.Y and p.Y<=a.Y+z.Y
        end
        local function valid(part)
            return part and part:IsA("BasePart") and part:IsDescendantOf(World) and part~=platform
        end
        local function update()
            if category~="inspect" or not running then return end
            if not pinned and not overHud() then
                local target=mouse.Target
                hovered=valid(target) and target or nil
            end
            if not valid(hovered) and not (pinned and fixedRoot) then
                hovered=nil;selected=nil;pinned=false
                pin.Text="FIXAR (L)"
                mark.Adornee=nil;mark.Enabled=false
                lastText="Passe o mouse sobre um objeto do mundo."
                info.Text=lastText
                return
            end
            local obj=pinned and fixedRoot or (valid(hovered) and targetRoot(hovered) or nil)
            if obj and not obj:IsDescendantOf(World) then obj=nil end
            if selected~=obj then scroll.CanvasPosition=Vector2.zero end
            selected=obj
            mark.Adornee=obj;mark.Enabled=obj~=nil
            if obj then center=obj:IsA("Model") and obj:GetPivot().Position or obj.Position end
            if (nearby or monitor or showDiff) and (obj or pinned) and os.clock()>=nextScan then
                nextScan=os.clock()+(nearby and 1 or 0.25)
                local snap,err=capture()
                if snap then
                    cachedParts=snap
                    if monitor and previous then
                        if previous.pet and snap.pet then
                            for _,name in ipairs({"LastPet","Happiness","AnimalStatus","PetSignal","PetGUI","PetAim"}) do
                                if previous.pet[name]~=snap.pet[name] then
                                    petChanges[#petChanges+1]=os.date("%H:%M:%S").." "..name..": "..(previous.pet[name] or "--").." -> "..(snap.pet[name] or "--")
                                    if #petChanges>120 then table.remove(petChanges,1) end
                                end
                            end
                        end
                        for _,line in ipairs(difference(previous,snap)) do
                            changes[#changes+1]=os.date("%H:%M:%S").." "..line
                            if #changes>120 then table.remove(changes,1) end
                        end
                    end
                    if monitor then previous=snap end
                elseif err then cachedParts={error=err};previous=nil end
            end
            local ok,value
            if obj then ok,value=pcall(describe,obj,hovered) else ok,value=true,"Objeto original removido; centro mantido." end
            lastText=ok and value or ("Erro ao ler objeto: "..clean(value))
            if showDiff and baseline and cachedParts.rows then
                local diff=difference(baseline,cachedParts)
                lastText="COMPARAÇÃO ANTES / DEPOIS\nEscopo: "..cachedParts.scope.." | "..cachedParts.path.."\nCentro antes: "..vector(baseline.pos).."\nCentro agora: "..vector(cachedParts.pos).."\n"..petSummary(baseline,cachedParts).."Alterações: "..#diff.."\n"..(#diff>0 and table.concat(diff,"\n") or "Nenhuma alteração replicada observada.")
                if #petChanges>0 then lastText=lastText.."\n\nHISTÓRICO PET\n"..table.concat(petChanges,"\n") end
                if #changes>0 then lastText=lastText.."\n\nHISTÓRICO DO MONITOR\n"..table.concat(changes,"\n") end
            elseif nearby and cachedParts.rows then
                lastText=nearbyText(cachedParts).."\n\nOBJETO FIXADO\n"..lastText
            elseif cachedParts.error then
                lastText=lastText.."\nErro na região: "..cachedParts.error
            end
            if info.Text~=lastText then info.Text=lastText end
        end
        local function togglePin()
            if category~="inspect" then return end
            if pinned then
                pinned=false;fixedRoot=nil;resetCapture()
                monitor=false;liveButton.Text="MONITOR: OFF"
            elseif valid(hovered) then pinned=true;fixedRoot=targetRoot(hovered) end
            pin.Text=pinned and "SOLTAR (L)" or "FIXAR (L)"
            pin.BackgroundColor3=pinned and Color3.fromRGB(182,226,162) or Color3.fromRGB(230,241,226)
            update()
        end
        connect(beforeButton.Activated,function()
            if category~="inspect" or not (valid(hovered) or (pinned and fixedRoot and fixedRoot:IsDescendantOf(World))) then return end
            fixedRoot=pinned and fixedRoot or targetRoot(hovered)
            pinned=true;pin.Text="SOLTAR (L)"
            pin.BackgroundColor3=Color3.fromRGB(182,226,162)
            local snap,err=capture()
            if not snap then info.Text="Falha ao gravar: "..tostring(err);return end
            baseline=snap;previous=snap;cachedParts=snap;changes={};petChanges={}
            showDiff=false;monitor=true
            beforeButton.Text="ANTES: GRAVADO"
            liveButton.Text="MONITOR: ON"
            nextScan=0;update()
        end)
        connect(diffButton.Activated,function()
            if category~="inspect" or not baseline then return end
            showDiff=not showDiff
            diffButton.Text=showDiff and "VER OBJETO" or "DEPOIS / DIFF"
            nextScan=0;scroll.CanvasPosition=Vector2.zero;update()
        end)
        connect(nearbyButton.Activated,function()
            nearby=not nearby;resetCapture()
            nearbyButton.Text=nearby and "VIZINHOS: ON" or "VIZINHOS: OFF"
            nextScan=0;update()
        end)
        connect(liveButton.Activated,function()
            monitor=not monitor
            liveButton.Text=monitor and "MONITOR: ON" or "MONITOR: OFF"
            previous=nil;nextScan=0;update()
        end)
        connect(pin.Activated,togglePin)
        connect(mode.Activated,function()
            if pinned then return end
            modelMode=not modelMode
            mode.Text=modelMode and "ALVO: MODELO" or "ALVO: PARTE"
            update()
        end)
        connect(copy.Activated,function()
            if category~="inspect" then return end
            local fn=type(setclipboard)=="function" and setclipboard or (type(toclipboard)=="function" and toclipboard)
            local ok=fn and pcall(fn,lastText)
            copy.Text=ok and "COPIADO" or "CLIPBOARD INDISPONÍVEL"
            task.delay(1.2,function() if running and copy.Parent then copy.Text="COPIAR INFORMAÇÕES" end end)
        end)
        connect(UIS.InputBegan,function(input,processed)
            if not processed and not UIS:GetFocusedTextBox() and input.KeyCode==Enum.KeyCode.L then togglePin() end
        end)
        local nextAt=0
        connect(Run.Heartbeat,function()
            if category=="inspect" and os.clock()>=nextAt then
                nextAt=os.clock()+0.2
                update()
            end
        end)
        function ui.leave()
            hovered=nil;selected=nil;pinned=false;fixedRoot=nil
            baseline=nil;previous=nil;center=nil;changes={};petChanges={};cachedParts={}
            nearby=false;monitor=false;showDiff=false
            beforeButton.Text="ANTES / GRAVAR";diffButton.Text="DEPOIS / DIFF"
            nearbyButton.Text="VIZINHOS: OFF";liveButton.Text="MONITOR: OFF"
            pin.Text="FIXAR (L)"
            pin.BackgroundColor3=Color3.fromRGB(230,241,226)
            mark.Enabled=false;mark.Adornee=nil
        end
        return ui
    end)()
    -- Layout only: existing widgets, callbacks and inner list coordinates unchanged.
    do
        local function shift(group,dx,dy)
            for _,control in ipairs(group) do
                local p=control.Position
                control.Position=UDim2.new(p.X.Scale,p.X.Offset+dx,p.Y.Scale,p.Y.Offset+dy)
            end
        end
        shift(treeControls,330,-245)
        shift(rockControls,330,-245)
        shift(deliveryControls,114,-32)
        shift(blocks.controls,114,-32)
        shift(inspector.controls,114,-32)
    end
    selectCategory=function(nextCategory)
        if nextCategory~="trees" and nextCategory~="rocks" and nextCategory~="delivery" and nextCategory~="blocks" and nextCategory~="inspect" then return end
        if category~=nextCategory then
            if active then
                if category=="blocks" then blocks.stop() else toggle() end
            end
            if delivering and cancelDelivery then cancelDelivery() end
            if category=="blocks" then blocks.leave() end
            if category=="inspect" then inspector.leave() end
            mining.workKind=nil;mining.mixedAvailable=false
            category=nextCategory
            say(category=="delivery" and "Selecione jogador e item para entregar."
                or category=="blocks" and "Selecione os blocos e a ferramenta | ATUALIZAR se necessario."
                or "Árvores desativado. Ative quando desejar.")
        end
        local treeMode=category=="trees"
        local rockMode=category=="rocks"
        local resourceMode=treeMode or rockMode
        for _,control in ipairs(commonControls) do control.Visible=resourceMode end
        for _,control in ipairs(treeControls) do control.Visible=treeMode end
        for _,control in ipairs(rockControls) do control.Visible=rockMode end
        for _,control in ipairs(deliveryControls) do control.Visible=category=="delivery" end
        for _,control in ipairs(blocks.controls) do control.Visible=category=="blocks" end
        for _,control in ipairs(inspector.controls) do control.Visible=category=="inspect" end
        sprint.Visible=category~="inspect";key.Visible=category~="inspect";status.Visible=category~="inspect"
        inspectTab.BackgroundColor3=category=="inspect" and Color3.fromRGB(159,212,139) or Color3.fromRGB(230,241,226)
        treeTab.BackgroundColor3=treeMode and Color3.fromRGB(159,212,139) or Color3.fromRGB(230,241,226)
        rockTab.BackgroundColor3=rockMode and Color3.fromRGB(159,212,139) or Color3.fromRGB(230,241,226)
        blockTab.BackgroundColor3=category=="blocks" and Color3.fromRGB(159,212,139) or Color3.fromRGB(230,241,226)
        deliveryTab.BackgroundColor3=category=="delivery" and Color3.fromRGB(159,212,139) or Color3.fromRGB(230,241,226)
        local width=resourceMode and 630 or 414
        frame.Size=UDim2.fromOffset(width,resourceMode and 390 or 516)
        title.Size=UDim2.fromOffset(width-65,42)
        x.Position=UDim2.fromOffset(width-40,7)
        trees.Position=UDim2.fromOffset(130,56);trees.Size=UDim2.fromOffset(196,42)
        sprint.Position=UDim2.fromOffset(130,resourceMode and 106 or 56)
        sprint.Size=UDim2.fromOffset(resourceMode and 94 or 134,34)
        key.Position=UDim2.fromOffset(resourceMode and 228 or 266,resourceMode and 106 or 56)
        key.Size=UDim2.fromOffset(resourceMode and 98 or 136,34)
        method.Position=UDim2.fromOffset(130,148);method.Size=UDim2.fromOffset(196,34)
        speedButton.Position=UDim2.fromOffset(130,190);speedButton.Size=UDim2.fromOffset(196,34)
        speedInfo.Position=UDim2.fromOffset(130,226);speedInfo.Size=UDim2.fromOffset(196,42)
        status.Position=UDim2.fromOffset(130,resourceMode and 278 or 408)
        status.Size=UDim2.fromOffset(resourceMode and 488 or 272,78)
        footer.Position=UDim2.fromOffset(130,resourceMode and 358 or 488)
        footer.Size=UDim2.fromOffset(resourceMode and 488 or 272,24)
        paint()
        if rockMode and mining.refresh then mining.refresh() end
        if treeMode and harvest.refreshPriority then harvest.refreshPriority() end
        clampHUD();paintDelivery()
        if category=="delivery" then refreshLists(true) end
        if category=="blocks" then blocks.refresh(true) end
    end
    connect(blockTab.Activated,function() selectCategory("blocks") end)
    connect(treeTab.Activated,function() selectCategory("trees") end)
    connect(rockTab.Activated,function() selectCategory("rocks") end)
    connect(deliveryTab.Activated,function() selectCategory("delivery") end)
    connect(inspectTab.Activated,function() selectCategory("inspect") end)
    selectCategory("trees")
    task.spawn(function()
        while running do
            task.wait(0.5)
            if running and category=="delivery" and not delivering then refreshLists(false) end
            if running and category=="blocks" then blocks.refresh(false) end
        end
    end)
    local runId=0
    local deliverySent=0
    local pressedKey
    local facingLock
    local dropWatch
    local function clearDropWatch()
        if not dropWatch then return end
        local old=dropWatch;dropWatch=nil
        for _,link in ipairs(old.links) do link:Disconnect() end
        for _,link in pairs(old.nodeLinks or {}) do link:Disconnect() end
    end
    local function releaseFacing()
        local old=facingLock
        facingLock=nil
        if old and old.h.Parent then
            pcall(function() old.h.AutoRotate=old.autoRotate end)
        end
    end
    local function releaseKey()
        local code=pressedKey
        pressedKey=nil
        if code and vim then return pcall(function() vim:SendKeyEvent(false,code,false,game) end) end
        return true
    end
    cancelDelivery=function(message)
        runId+=1
        delivering=false;deliveryWalking=false
        clearDropWatch()
        releaseFacing()
        releaseKey()
        stopWalk();removePlatform();paint()
        deliveryMode=nil;paintDelivery()
        if message then say(message) end
        if category=="delivery" then refreshLists(true) end
    end
    local function targetRoot(p)
        if p.Parent~=Players then return nil end
        local c=p.Character
        local h=c and c:FindFirstChildOfClass("Humanoid")
        local r=c and c:FindFirstChild("HumanoidRootPart")
        if h and r and h.Health>0 then return r,c,h end
    end
    local function frontDirection(tr)
        local look=tr.CFrame.LookVector
        local flat=Vector3.new(look.X,0,look.Z)
        if flat.Magnitude<0.05 then return nil end
        return flat.Unit
    end
    local DELIVERY_DISTANCE,DELIVERY_TOLERANCE=6,0.65
    local function isNear(c,r,tr,tc)
        local delta=tr.Position-r.Position
        local horizontal=Vector3.new(-delta.X,0,-delta.Z)
        local front=frontDirection(tr)
        if not front or math.abs(horizontal.Magnitude-DELIVERY_DISTANCE)>DELIVERY_TOLERANCE or math.abs(delta.Y)>3
            or horizontal.Unit:Dot(front)<0.70 then return false end
        local p=rayParams(c)
        local excluded=p.FilterDescendantsInstances
        table.insert(excluded,tc)
        p.FilterDescendantsInstances=excluded
        return not World:Raycast(r.Position,delta,p)
    end
    local function valid(id,c,target)
        return running and delivering and runId==id and me.Character==c
            and target.Parent==Players and not UIS:GetFocusedTextBox()
    end
    -- A posicao e a direcao sao capturadas uma unica vez, apos a chegada.
    -- Nao segue nem gira com o destinatario durante o lote.
    local function fixedPoseValid(id,c,h,r,target)
        local lock=facingLock
        if not lock or lock.id~=id or lock.c~=c or lock.r~=r
            or not valid(id,c,target) or h.Health<=0 or deliveryWalking then return false end
        local tr=targetRoot(target)
        if not tr or (tr.Position-lock.position).Magnitude>10 then return false end
        local drift=r.Position-lock.position
        return Vector3.new(drift.X,0,drift.Z).Magnitude<=0.6 and math.abs(drift.Y)<=0.8
    end
    local function faceTarget(id,c,h,r,target)
        if not facingLock then
            local tr,tc=targetRoot(target)
            if not valid(id,c,target) or h.Health<=0 or not tr or not isNear(c,r,tr,tc) then return false end
            local d=tr.Position-r.Position
            local flat=Vector3.new(d.X,0,d.Z)
            if flat.Magnitude<0.05 then return false end
            facingLock={id=id,c=c,h=h,r=r,target=target,autoRotate=h.AutoRotate,position=r.Position,direction=flat.Unit}
        end
        if not fixedPoseValid(id,c,h,r,target) then return false end
        h.AutoRotate=false
        h:Move(Vector3.zero,false)
        rotateToward(r,r.Position+facingLock.direction)
        return r.CFrame.LookVector:Dot(facingLock.direction)>=0.995
    end
    connect(Run.PreSimulation,function()
        local lock=facingLock
        if not lock then return end
        if not valid(lock.id,lock.c,lock.target) or lock.h.Health<=0 or deliveryWalking then
            releaseFacing()
            return
        end
        -- Conserva a direcao original e neutraliza movimento sem ancorar/TP.
        -- Se houver deslocamento externo, a entrega pausa antes do proximo Q.
        lock.h.AutoRotate=false
        lock.h:Move(Vector3.zero,false)
        if fixedPoseValid(lock.id,lock.c,lock.h,lock.r,lock.target) then
            rotateToward(lock.r,lock.r.Position+lock.direction)
        end
    end)
    local function tap(id,c,target,code,hold)
        if not valid(id,c,target) then return false end
        if code==Enum.KeyCode.Q then
            local lock=facingLock
            if not lock or not fixedPoseValid(id,c,lock.h,lock.r,target)
                or not faceTarget(id,c,lock.h,lock.r,target) then return false end
        end
        pressedKey=code
        local ok=pcall(function() vim:SendKeyEvent(true,code,false,game) end)
        task.wait(hold or 0.12)
        if runId~=id then return false end
        local up=releaseKey()
        return ok and up
    end
    local function walkToPlayer(id,c,h,r,target)
        local deadline=os.clock()+60
        local failures=0
        local attempt=0
        local function owns()
            return running and delivering and runId==id
        end
        local function alive()
            return valid(id,c,target) and h.Health>0 and os.clock()<deadline
        end
        local function arrived()
            local tr,tc=targetRoot(target)
            return tr and isNear(c,r,tr,tc) or false
        end
        while alive() do
            local tr,tc=targetRoot(target)
            if not tr then return false,"Jogador indisponivel." end
            if arrived() then return true end
            attempt+=1
            local initialTarget=tr.Position
            local initialPosition=r.Position
            local front=frontDirection(tr)
            if not front then return false,"Direcao do jogador indisponivel." end
            local route={owns=owns,arrived=arrived,front=front,deliveryDistance=DELIVERY_DISTANCE}
            route.valid=function()
                local liveRoot,liveChar=targetRoot(target)
                local liveFront=liveRoot and frontDirection(liveRoot)
                return alive() and liveRoot==tr and liveChar==tc and (tr.Position-initialTarget).Magnitude<=2
                    and liveFront and liveFront:Dot(front)>=0.85
            end
            say("Entrega: indo para frente de "..target.Name.." | rota "..attempt.." | "..math.floor((tr.Position-r.Position).Magnitude).." studs")
            local path,points=approach(id,c,h,r,tc,tr,attempt%2==1 and 1 or 2,route)
            if not owns() then if path then path:Destroy() end;return false,"Cancelado." end
            if path then
                if walkPath(id,c,h,r,tc,tr,path,points,route) then return true end
            elseif route.valid() then
                local dest,why=bridgeDestination(id,c,h,r,tc,tr,route)
                if dest then
                    walkBridge(id,c,h,r,tc,tr,dest,route)
                else
                    say("Entrega: procurando outro acesso | "..tostring(why))
                end
            end
            if not owns() then return false,"Cancelado." end
            goal=nil;goalCharacter=nil;routeDescending=false;crossing=false
            releaseSprint();h:Move(Vector3.zero,false)
            if arrived() then return true end
            if (r.Position-initialPosition).Magnitude>2 or not route.valid() then
                failures=0
            else
                failures+=1
            end
            if failures>=3 then return false,"Sem rota segura ate jogador." end
            task.wait(0.05)
        end
        return false,"Tempo de percurso excedido ou cancelado."
    end
    -- Observa somente instancias novas e a Tool exata que pode sair do personagem.
    -- Um desaparecimento local nao prova quem recolheu o objeto.
    local function observeDrop(id,target,item,c,h,r)
        clearDropWatch()
        local origin=r.Position
        local tr=targetRoot(target)
        if not tr then return nil end
        local recipientOrigin=tr.Position
        local watch={links={},nodeLinks={},pending={},seen={},firstSeen={},goneAt={},retired=setmetatable({}, {__mode="k"}),collected=0,started=os.clock()}
        dropWatch=watch
        local names={[item.Name:lower()]=true,[itemLabel(item):lower()]=true}
        local display=item:FindFirstChild("DisplayName")
        if display and display:IsA("StringValue") then names[display.Value:lower()]=true end
        local function matches(v)
            return type(v)=="string" and names[v:lower()]==true
        end
        local function owner(node)
            for _,p in ipairs(Players:GetPlayers()) do
                local ch=p.Character
                local bag=p:FindFirstChildOfClass("Backpack")
                if (ch and node:IsDescendantOf(ch)) or (bag and node:IsDescendantOf(bag)) then return p end
            end
        end
        local function marked(node)
            local p=node
            while p and p~=World do
                local n=p.Name:lower():gsub("[^%w]","")
                if p:GetAttribute("Dropped")==true or p:GetAttribute("IsDropped")==true
                    or n=="drops" or n=="droppeditems" or n=="grounditems" or n=="worlddrops"
                    or n=="lootdrops" or n=="dropitems" then return true end
                p=p.Parent
            end
            return false
        end
        local function identifies(node)
            if node==item then return true end
            if not (node:IsA("Tool") or node:IsA("Model") or node:IsA("BasePart")) then return false end
            if not (matches(node.Name) or matches(node:GetAttribute("ItemName")) or matches(node:GetAttribute("ToolName"))) then return false end
            return node:IsA("Tool") or marked(node)
        end
        local function position(node)
            if node:IsA("BasePart") then return node.Position end
            local part=node:FindFirstChild("Handle",true)
            if not part or not part:IsA("BasePart") then part=node:FindFirstChildWhichIsA("BasePart",true) end
            return part and part.Position
        end
        local function ground(node)
            return node:IsDescendantOf(World) and not owner(node)
        end
        local function forget(node)
            watch.pending[node]=nil;watch.seen[node]=nil
            watch.firstSeen[node]=nil;watch.goneAt[node]=nil
            if watch.nodeLinks[node] then watch.nodeLinks[node]:Disconnect();watch.nodeLinks[node]=nil end
        end
        local function consider(node)
            if watch.retired[node] then return end
            if not watch.pending[node] or not ground(node) or not identifies(node) then return end
            local p=position(node)
            if not p or (p-origin).Magnitude>12 or (p-recipientOrigin).Magnitude>12 then return end
            -- Uma Tool/modelo e seus filhos podem ser notificados juntos.
            for other in pairs(watch.seen) do
                if node:IsDescendantOf(other) then return end
                if other:IsDescendantOf(node) then forget(other) end
            end
            if not watch.seen[node] then
                watch.seen[node]=true
                watch.firstSeen[node]=os.clock()
                watch.nodeLinks[node]=node.AncestryChanged:Connect(function()
                    if dropWatch~=watch or not watch.seen[node] then return end
                    if ground(node) then watch.goneAt[node]=nil
                    else watch.goneAt[node]=watch.goneAt[node] or os.clock() end
                end)
            end
        end
        local function added(node)
            if dropWatch~=watch then return end
            if identifies(node) and not watch.retired[node] then
                watch.pending[node]=true
                consider(node)
            end
            local p=node.Parent
            while p and p~=World do
                if watch.pending[p] then consider(p) end
                p=p.Parent
            end
        end
        table.insert(watch.links,World.DescendantAdded:Connect(added))
        watch.pending[item]=true
        table.insert(watch.links,item.AncestryChanged:Connect(function()
            if dropWatch==watch then consider(item) end
        end))
        -- expected: Q enviados na sessao; minimum: coletas necessarias
        -- para liberar a proxima vaga. Instancias confirmadas nao contam novamente.
        function watch.wait(expected,minimum,counter)
            local deadline=os.clock()+8
            local lastStatus=-math.huge
            while dropWatch==watch and valid(id,c,target) and h.Health>0 do
                if not fixedPoseValid(id,c,h,r,target) then
                    return false,"Ponto fixo alterado ou jogador se afastou durante a espera."
                end
                for node in pairs(watch.pending) do
                    consider(node)
                    if node~=item and not watch.seen[node] and not node:IsDescendantOf(World) then watch.pending[node]=nil end
                end
                local number=watch.collected
                local finished={}
                local totalTime=0
                for drop in pairs(watch.seen) do
                    number+=1
                    local collector=owner(drop)
                    if collector and collector~=target then return false,"Item entrou no inventario de outro jogador." end
                    if ground(drop) then
                        watch.goneAt[drop]=nil
                        local p=position(drop)
                        if p and (p-r.Position).Magnitude>16 then return false,"Drop saiu da area de observacao." end
                    else
                        local goneAt=watch.goneAt[drop] or os.clock()
                        watch.goneAt[drop]=goneAt
                        if os.clock()-goneAt>=(collector==target and 0.016 or 0.05) then
                            table.insert(finished,drop)
                            totalTime+=math.max(0,goneAt-(watch.firstSeen[drop] or watch.started))
                        end
                    end
                end
                if number>expected then return false,"Mais drops que Q enviados; confirmacao ambigua." end
                for _,drop in ipairs(finished) do
                    watch.retired[drop]=true
                    for node in pairs(watch.pending) do
                        if node~=drop and node:IsDescendantOf(drop) then
                            watch.retired[node]=true;forget(node)
                        end
                    end
                    forget(drop)
                    watch.collected+=1
                end
                if #finished>0 then watch.pickupTime=totalTime/#finished end
                if number==expected and watch.collected>=minimum then
                    return true,nil,watch.collected,watch.pickupTime
                end
                if number<expected and os.clock()>=deadline then
                    if os.clock()-lastStatus>=0.5 then
                        lastStatus=os.clock()
                        say("ENTREGA ON | aguardando drop nao identificado; sem Q extra")
                    end
                    Run.Heartbeat:Wait()
                    continue
                end
                if os.clock()-lastStatus>=0.25 then
                    lastStatus=os.clock()
                    say("Entrega: "..(expected-watch.collected).."/3 pendentes | "..watch.collected.." coletados | Q "..counter())
                end
                Run.Heartbeat:Wait()
            end
            return false,"Espera cancelada."
        end
        return watch
    end
    local function deliveryWorker(id,target,chosenItem,c,h,r,mode)
        say("Entrega: indo ate "..target.Name)
        deliveryWalking=true;paint()
        local arrived,why=walkToPlayer(id,c,h,r,target)
        if runId~=id then return "Cancelado." end
        deliveryWalking=false
        stopWalk();removePlatform();paint()
        if not arrived then return why end
        if not valid(id,c,target) then return "Cancelado." end
        -- Deixa o personagem parar antes de gravar o ponto fixo.
        local settleUntil=os.clock()+0.25
        repeat
            if not valid(id,c,target) or h.Health<=0 then return "Cancelado." end
            h:Move(Vector3.zero,false)
            Run.Heartbeat:Wait()
        until os.clock()>=settleUntil
        if not faceTarget(id,c,h,r,target) then return "Sem alinhamento frontal com jogador." end
        local function closeToTarget()
            return fixedPoseValid(id,c,h,r,target)
        end
        say("Entrega: ponto fixo definido | 6 studs")
        local function stillOwned()
            local backpack=me:FindFirstChildOfClass("Backpack")
            return chosenItem.Parent==c or (backpack and chosenItem.Parent==backpack)
        end
        if not stillOwned() then return "Item selecionado nao esta mais no inventario." end
        local keys=hotbar.keys
        local confirmedKey=hotbar.get(chosenItem)
        local function stableEquipped()
            local started=os.clock()
            repeat
                if not closeToTarget() or equipped(c)~=chosenItem then return false end
                task.wait(0.05)
            until os.clock()-started>=0.45
            return closeToTarget() and equipped(c)==chosenItem
        end
        local function scanHotbar(skipKey)
            if stableEquipped() then return true end
            for _,code in ipairs(keys) do
                if code==skipKey then continue end
                if not closeToTarget() or not stillOwned() then return false end
                say("Entrega: procurando "..itemLabel(chosenItem).." | "..code.Name)
                if not tap(id,c,target,code,0.12) then return false end
                task.wait(0.25)
                if stableEquipped() then confirmedKey=code;hotbar.remember(chosenItem,code);return true end
            end
            return false
        end
        -- Inventarios variam por jogo. Nunca clica por indice, nome parcial
        -- ou coordenada fixa. Aceita referencia exata ou rotulo unico.
        local function inventoryButton()
            local pg=me:FindFirstChildOfClass("PlayerGui")
            if not pg then return end
            local names={[chosenItem.Name:lower()]=true,[itemLabel(chosenItem):lower()]=true}
            local display=chosenItem:FindFirstChild("DisplayName")
            if display and display:IsA("StringValue") and display.Value~="" then names[display.Value:lower()]=true end
            local unique=true
            for _,other in ipairs(listItems()) do
                if other~=chosenItem then
                    local d=other:FindFirstChild("DisplayName")
                    if names[other.Name:lower()] or names[itemLabel(other):lower()]
                        or (d and d:IsA("StringValue") and names[d.Value:lower()]) then unique=false;break end
                end
            end
            local function visible(node)
                while node and node~=pg do
                    if node:IsA("GuiObject") and not node.Visible then return false end
                    if node:IsA("ScreenGui") and not node.Enabled then return false end
                    node=node.Parent
                end
                return node==pg
            end
            local function inventoryAncestor(node)
                while node and node~=pg do
                    local n=node.Name:lower()
                    if n:match("^kuro") or n:find("hotbar",1,true) or n:find("quickbar",1,true) then return nil end
                    if n:find("inventory",1,true) or n:find("backpack",1,true)
                        or n:find("mochila",1,true) or n:find("inventario",1,true) then
                        return node
                    end
                    node=node.Parent
                end
            end
            local function exactText(v)
                return type(v)=="string" and names[v:match("^%s*(.-)%s*$"):lower()]==true
            end
            local exact,labels={},{}
            for _,button in ipairs(pg:GetDescendants()) do
                if button:IsA("GuiButton") and button.Active and visible(button)
                    and not button:IsDescendantOf(gui) then
                    local container=inventoryAncestor(button)
                    if container then
                        local linked,label=false,false
                        if button:IsA("TextButton") then label=exactText(button.Text) end
                        for _,child in ipairs(button:GetDescendants()) do
                            if child:IsA("ObjectValue") and child.Value==chosenItem then linked=true end
                            if child:IsA("TextLabel") and visible(child) and exactText(child.Text) then label=true end
                        end
                        if linked then table.insert(exact,button)
                        elseif unique and label then table.insert(labels,button) end
                    end
                end
            end
            if #exact==1 then return exact[1] end
            if #exact==0 and #labels==1 then return labels[1] end
        end
        -- Apenas slots visiveis com evidencia explicita de estarem vazios.
        local function emptySlot(source)
            local pg=me:FindFirstChildOfClass("PlayerGui")
            if not pg then return end
            local candidates={}
            for _,slot in ipairs(pg:GetDescendants()) do
                if not slot:IsA("GuiObject") or not slot.Active or slot==source or slot:IsDescendantOf(gui) then continue end
                local node=slot
                local visible,bar=true,false
                while node and node~=pg do
                    local n=node.Name:lower():gsub("[^%w]","")
                    if node:IsA("GuiObject") and not node.Visible or node:IsA("ScreenGui") and not node.Enabled or n:match("^kuro") then visible=false;break end
                    if n:find("hotbar",1,true) or n:find("quickbar",1,true) or n=="toolbar" then bar=true end
                    node=node.Parent
                end
                if not visible or not bar then continue end
                local n=slot.Name:lower():gsub("[^%w]","")
                if not (n:find("slot",1,true) or n:match("^[1-9]$") or slot:GetAttribute("SlotIndex")~=nil) then continue end
                local empty=slot:GetAttribute("Empty")==true or slot:GetAttribute("IsEmpty")==true or slot:GetAttribute("Occupied")==false or n:match("^emptyslot%d*$")~=nil
                local occupied=false
                for _,v in ipairs(slot:GetDescendants()) do
                    if v:IsA("ObjectValue") and (v.Name:lower()=="tool" or v.Name:lower()=="item") then
                        if v.Value then occupied=true else empty=true end
                    end
                end
                if empty and not occupied and slot.AbsoluteSize.X>=12 and slot.AbsoluteSize.Y>=12 then table.insert(candidates,slot) end
            end
            table.sort(candidates,function(a,b) return a.AbsolutePosition.X<b.AbsolutePosition.X end)
            return candidates[1]
        end
        local function inventoryGesture(button,destination)
            if not button or not button.Parent or not closeToTarget() or not stillOwned() then return false end
            local pg=me:FindFirstChildOfClass("PlayerGui")
            local cam=World.CurrentCamera
            if not pg or not cam then return false end
            local inset=Vector2.zero
            pcall(function() inset=game:GetService("GuiService"):GetGuiInset() end)
            local function point(node)
                local pos=node.AbsolutePosition+node.AbsoluteSize*0.5
                local screen=node:FindFirstAncestorWhichIsA("ScreenGui")
                if screen and not screen.IgnoreGuiInset then pos+=inset end
                return math.floor(pos.X+0.5),math.floor(pos.Y+0.5)
            end
            local function safe(node,x,y)
                if not node.Parent or not closeToTarget() or not stillOwned()
                    or x<8 or y<8 or x>cam.ViewportSize.X-8 or y>cam.ViewportSize.Y-8 then return false end
                for _,root in ipairs(parent:GetChildren()) do
                    if root:IsA("ScreenGui") and root.Enabled and root.Name:match("^Kuro") then
                        for _,panel in ipairs(root:GetDescendants()) do
                            if (panel:IsA("GuiButton") or panel:IsA("Frame") and panel.Active) and panel.Visible then
                                local p,z=panel.AbsolutePosition,panel.AbsoluteSize
                                for _,v in ipairs({Vector2.new(x,y),Vector2.new(x,y)-inset}) do
                                    if v.X>=p.X-4 and v.X<=p.X+z.X+4 and v.Y>=p.Y-4 and v.Y<=p.Y+z.Y+4 then return false end
                                end
                            end
                        end
                    end
                end
                local ok,objects=pcall(function() return pg:GetGuiObjectsAtPosition(x,y) end)
                if not ok then return false end
                for _,v in ipairs(objects) do
                    if v==node or v:IsDescendantOf(node) then return true end
                    if v:IsA("GuiButton") or v:IsA("TextBox") or v:IsA("Frame") and v.Active then return false end
                end
                return false
            end
            local x,y=point(button)
            local dx,dy=x,y
            if destination then dx,dy=point(destination) end
            if inventoryButton()~=button or not safe(button,x,y) then return false end
            if destination and (emptySlot(button)~=destination or not safe(destination,dx,dy) or Vector2.new(dx-x,dy-y).Magnitude<12) then return false end
            if not pcall(function() vim:SendMouseMoveEvent(x,y,game) end) then return false end
            Run.RenderStepped:Wait()
            if inventoryButton()~=button or not safe(button,x,y) then return false end
            if destination and (emptySlot(button)~=destination or not safe(destination,dx,dy)) then return false end
            local press={x=x,y=y};heldAttack=press
            local ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
            task.wait(0.12)
            if destination and ok then
                for i=1,12 do
                    if heldAttack~=press or not closeToTarget() or not stillOwned() then ok=false;break end
                    local nx,ny=math.floor(x+(dx-x)*i/12+0.5),math.floor(y+(dy-y)*i/12+0.5)
                    press.x,press.y=nx,ny
                    if not pcall(function() vim:SendMouseMoveEvent(nx,ny,game) end) then ok=false;break end
                    task.wait(0.025)
                end
                task.wait(0.12)
            end
            local released=releaseAttack(press)
            return ok and released and closeToTarget()
        end
        local function selectItem(allowManual)
            if stableEquipped() then return true end
            local triedKey=confirmedKey or hotbar.get(chosenItem)
            if triedKey and closeToTarget() and stillOwned() then
                if tap(id,c,target,triedKey,0.12) then
                    task.wait(0.25)
                    if stableEquipped() then confirmedKey=triedKey;hotbar.remember(chosenItem,triedKey);return true end
                end
                if not closeToTarget() or not stillOwned() or UIS:GetFocusedTextBox() then return false end
                hotbar.forget(chosenItem,triedKey)
                confirmedKey=nil
            end
            if scanHotbar(triedKey) then return true end
            if not closeToTarget() or not stillOwned() then return false end
            say("Entrega: procurando item na mochila | "..itemLabel(chosenItem))
            local button=inventoryButton()
            local opened=false
            if not button and tap(id,c,target,Enum.KeyCode.Backquote,0.10) then
                opened=true
                local deadline=os.clock()+1
                repeat
                    if not closeToTarget() then return false end
                    button=inventoryButton()
                    if button then break end
                    task.wait(0.08)
                until os.clock()>=deadline
            end
            local clicked=false
            if button then
                local slot=emptySlot(button)
                if slot then
                    say("Entrega: movendo item para slot vazio")
                    clicked=inventoryGesture(button,slot)
                end
                if not clicked and closeToTarget() and stillOwned() then
                    button=inventoryButton()
                    if button then clicked=inventoryGesture(button) end
                end
                -- Permite que o inventario processe a transferencia antes de fechar.
                if clicked then task.wait(0.6) end
            end
            if opened and closeToTarget() then
                -- Fecha apenas a interface que tentamos abrir; nao altera
                -- a mochila quando ela ja estava aberta e identificada.
                tap(id,c,target,Enum.KeyCode.Backquote,0.10)
                task.wait(0.15)
            end
            if button or clicked then
                local deadline=os.clock()+1.2
                repeat
                    if not closeToTarget() or not stillOwned() then return false end
                    if equipped(c)==chosenItem and stableEquipped() then return true end
                    Run.Heartbeat:Wait()
                until os.clock()>=deadline
                -- Selecionar pela mochila pode transferir ao slot sem equipar.
                if scanHotbar() then return true end
            end
            if not allowManual then return false end
            say("Entrega: mova "..itemLabel(chosenItem).." para um slot/equipe | aguardando 20s")
            local deadline=os.clock()+20
            repeat
                if not closeToTarget() or not stillOwned() then return false end
                if equipped(c)==chosenItem and stableEquipped() then return true end
                task.wait(0.1)
            until os.clock()>=deadline
            -- Se a selecao manual so colocou no slot, procura a nova tecla.
            return scanHotbar()
        end
        say("Entrega: selecionando "..itemLabel(chosenItem))
        if not selectItem(true) then return "Item nao confirmado. Selecione pela mochila. Nenhum Q enviado." end
        local item=chosenItem
        local count=0
        local function counter()
            return tostring(count)..(mode=="test" and "/10" or "")
        end
        local function observedAmount()
            local amount=item:FindFirstChild("Amount")
            if amount and (amount:IsA("IntValue") or amount:IsA("NumberValue")) then
                return amount.Value
            end
            local value=item:GetAttribute("Amount")
            if type(value)=="number" then return value end
        end
        local confirmed=0
        local adaptiveGap=0.05
        local lastRelease=0
        local watch
        local stopReason
        while (mode=="all" or count<10) and valid(id,c,target) and h.Health>0 do
            if not closeToTarget() or not faceTarget(id,c,h,r,target) then
                return "Entrega pausada: ponto fixo alterado | "..counter().." Q."
            end
            if watch then
                -- Uma vaga e suficiente: nao espera os outros dois sumirem.
                local ok,why,total,pickupTime=watch.wait(count,math.max(0,count-2),counter)
                if not ok then return "Entrega pausada: "..why.." | "..watch.collected.." desaparecimentos confirmados." end
                confirmed=total
                adaptiveGap=math.min(preferences.dropInterval/1000,math.max(0.05,(pickupTime or 0.2)*0.25))
            end
            local amount=observedAmount()
            if not stillOwned() or (type(amount)=="number" and amount<=0) then
                stopReason="Item acabou ou saiu do inventario.";break
            end
            if equipped(c)~=item and not selectItem(true) then
                stopReason="Item nao confirmado.";break
            end
            while os.clock()-lastRelease<adaptiveGap do
                if not closeToTarget() then return "Entrega pausada: ponto fixo alterado." end
                Run.Heartbeat:Wait()
            end
            if not closeToTarget() or equipped(c)~=item or not faceTarget(id,c,h,r,target) then
                stopReason="Item ou ponto fixo nao confirmado.";break
            end
            if not watch then
                watch=observeDrop(id,target,item,c,h,r)
                if not watch then return "Entrega pausada: observador indisponivel." end
            end
            count+=1;deliverySent+=1
            if not tap(id,c,target,Enum.KeyCode.Q,0.06) then
                return "Entrega interrompida: "..counter().." tentativas Q."
            end
            lastRelease=os.clock()
            local ok,why,total=watch.wait(count,0,counter)
            if not ok then return "Entrega pausada: "..why.." | "..watch.collected.." desaparecimentos confirmados." end
            confirmed=total
            say("Entrega: "..(count-confirmed).."/3 pendentes | "..confirmed.." coletados")
        end
        -- No fim do estoque ou do TESTE, aguarda os ultimos drops.
        if watch and valid(id,c,target) then
            local ok,why,total=watch.wait(count,count,counter)
            if not ok then return "Entrega pausada: "..why.." | "..watch.collected.." desaparecimentos confirmados." end
            confirmed=total
            if dropWatch==watch then clearDropWatch() end
        end
        if stopReason then return "Entrega: "..stopReason.." | "..confirmed.." drops desapareceram." end
        return "Entrega finalizada: "..confirmed.." drops desapareceram (coleta presumida)."
    end
    local function startDelivery(mode)
        if not running then return end
        if delivering then cancelDelivery("Entrega cancelada.");return end
        if category~="delivery" then return end
        local target=selectedPlayer
        if not target or target.Parent~=Players then say("Selecione um jogador na lista.");return end
        local chosenItem=selectedItem
        if not chosenItem or not table.find(listItems(),chosenItem) then say("Selecione um item na lista.");return end
        if not vim then say("Virtual Input indisponivel.");return end
        local c,h,r=character()
        if not c then say("Personagem indisponivel.");return end
        if active then toggle() end
        delivering=true;deliveryMode=mode;runId+=1
        deliverySent=0
        local id=runId
        paintDelivery()
        task.spawn(function()
            while running and delivering and runId==id do
                local liveC,liveH,liveR=character()
                if not liveC or target.Parent~=Players then
                    say("ENTREGA ON | aguardando personagem/jogador")
                    task.wait(1)
                    continue
                end
                local ok,result=pcall(deliveryWorker,id,target,chosenItem,liveC,liveH,liveR,mode)
                if not delivering or runId~=id then break end
                deliveryWalking=false
                releaseFacing();releaseKey()
                stopWalk();removePlatform();paint();paintDelivery()
                local message=ok and tostring(result) or ("Erro entrega: "..tostring(result))
                if deliverySent>0 then
                    -- Nunca reinicia lote com Q possivelmente enviado.
                    -- Fica ON aguardando parada manual, inclusive TESTE concluido.
                    say("ENTREGA ON | "..message.." | aguardando comando")
                    break
                end
                clearDropWatch()
                say("ENTREGA ON | "..message.." | nova tentativa")
                task.wait(1)
            end
        end)
    end
    connect(deliveryButton.Activated,function() startDelivery("test") end)
    connect(allButton.Activated,function() startDelivery("all") end)
end
initializeDelivery()
end
-- Cancelamento de emergencia invalida o worker antes de liberar a camera,
-- evitando que a automacao volte imediatamente a LockFirstPerson.
local function emergencyCamera()
    if not running then return end
    if delivering and cancelDelivery then cancelDelivery() end
    generation+=1
    active=false
    stopWalk()
    removePlatform()
    -- Nao restaura um LockFirstPerson antigo: P sempre tenta Classic.
    mining.viewPhase=nil
    mining.releaseCamera()
    cameraSession=nil
    pcall(function()
        me.CameraMode=Enum.CameraMode.Classic
        setZoom(math.max(5,me.CameraMinZoomDistance),math.max(12,me.CameraMaxZoomDistance,me.CameraMinZoomDistance))
    end)
    local _,h,r=character()
    local cam=World.CurrentCamera
    if cam and h and r then
        pcall(function()
            cam.CameraSubject=h
            cam.CameraType=Enum.CameraType.Custom
            local focus=r.Position+Vector3.new(0,2,0)
            local eye=focus-r.CFrame.LookVector*8+Vector3.new(0,2,0)
            cam.CFrame=CFrame.lookAt(eye,focus)
            cam.Focus=CFrame.new(focus)
        end)
    end
    pcall(function() UIS.MouseBehavior=Enum.MouseBehavior.Default; UIS.MouseIconEnabled=true end)
    paint()
    say("P: câmera liberada. Automações pausadas.")
end
connect(UIS.InputBegan,function(input)
    if input.KeyCode==Enum.KeyCode.P and not UIS:GetFocusedTextBox() then
        emergencyCamera()
    end
end)
connect(trees.Activated,toggle)
connect(me.CharacterAdded,function()
    -- Workers percebem personagem novo e recuperam sem apagar o estado ON.
    stopWalk();removePlatform()
end)
stop=function()
    if not running then return end
    preferences.hudPosition=hudPosition()
    if delivering and cancelDelivery then cancelDelivery() end
    running=false;active=false;generation+=1
    stopWalk();removePlatform();releaseSpeed();save()
    Run:UnbindFromRenderStep(bindName)
    Run:UnbindFromRenderStep(aimBindName)
    Run:UnbindFromRenderStep(mining.viewBind)
    restoreCamera()
    for _,c in ipairs(connections) do c:Disconnect() end
    table.clear(connections)
    gui:Destroy()
    reticleGui:Destroy()
    if env.KuroKeyControllerStop==stop then
        env.KuroKeyControllerStop=nil
        env.KuroUniversalGetState=nil
        env.KuroUniversalApplyState=nil
    end
end
env.KuroKeyControllerStop=stop
-- Estado em memoria apenas para troca de versao. Nunca liga sozinho em uma nova sessao.
env.KuroUniversalGetState=function()
    return {wheatPending=harvest.exportPlots(),mining=mining.valid(preferences.mining),berryLearning=validBerryLearning(preferences.berryLearning),hotbarCache=validHotbarCache(preferences.hotbarCache),taskEnabled=table.clone(preferences.taskEnabled),priority=table.clone(preferences.priority),active=active and (category=="trees" or category=="rocks"),blockActive=active and category=="blocks",category=category,blockSelection=validBlockSelection(preferences.blockSelection),harvestStages=validatedHarvestStages(preferences.harvestStages),deliverySelection=table.clone(preferences.deliverySelection),dropInterval=preferences.dropInterval,position=hudPosition(),sprint=preferences.sprint,key=preferences.key,method=preferences.method,cutSchema=78,speedEnabled=preferences.speedEnabled,speedValue=preferences.speedValue,toolCompatibility=preferences.toolCompatibility}
end
env.KuroUniversalApplyState=function(state)
    if not running or type(state)~="table" then return end
    if type(state.berryLearning)=="table" and state.berryLearning.placeId==game.PlaceId then preferences.berryLearning=validBerryLearning(state.berryLearning) end
    if type(state.hotbarCache)=="table" and state.hotbarCache.placeId==game.PlaceId then preferences.hotbarCache=validHotbarCache(state.hotbarCache) end
    if type(state.mining)=="table" then preferences.mining=mining.valid(state.mining) end
    if type(state.wheatPending)=="table" then harvest.importPlots(state.wheatPending) end
    if type(state.priority)=="table" then preferences.priority=validPriority(state.priority) end
    if type(state.taskEnabled)=="table" then preferences.taskEnabled=validTaskEnabled(state.taskEnabled);preferences.priority=table.clone(preferences.priority) end
    if type(state.sprint)=="boolean" then preferences.sprint=state.sprint end
    if validDropInterval(state.dropInterval) then preferences.dropInterval=state.dropInterval end
    if type(state.deliverySelection)=="table" and state.deliverySelection.placeId==game.PlaceId then preferences.deliverySelection=validDeliverySelection(state.deliverySelection) end
    if type(state.blockSelection)=="table" and state.blockSelection.placeId==game.PlaceId then preferences.blockSelection=validBlockSelection(state.blockSelection) end
    if type(state.harvestStages)=="table" and state.harvestStages.placeId==game.PlaceId then preferences.harvestStages=validatedHarvestStages(state.harvestStages) end
    if state.key=="LeftShift" or state.key=="LeftControl" then preferences.key=state.key end
    if state.cutSchema==78 and methodLabels[state.method] then preferences.method=state.method end
    if type(state.toolCompatibility)=="table" then preferences.toolCompatibility=validatedCompatibility(state.toolCompatibility) end
    if type(state.speedEnabled)=="boolean" then
        releaseSpeed()
        preferences.speedEnabled=state.speedEnabled
        if type(state.speedValue)=="number" and state.speedValue>=1 and state.speedValue<=100 then preferences.speedValue=state.speedValue end
    end
    restoreHUD(state.position)
    preferences.hudPosition=hudPosition()
    save()
    if selectCategory then selectCategory(state.category=="rocks" and "rocks" or (state.active==true and "trees" or (state.category=="delivery" and "delivery" or state.category=="blocks" and "blocks" or state.category=="inspect" and "inspect" or "trees"))) end
    if state.category=="blocks" and state.blockActive==true and mining.resumeBlocks then
        mining.resumeBlocks()
    elseif type(state.active)=="boolean" and state.active~=active then toggle() else paint() end
end
connect(x.Activated,stop)
-- Anti-AFK independente das categorias; conexao removida pelo stop.
do
    local service
    pcall(function() service=game:GetService("VirtualUser") end)
    local lastAt=-math.huge
    if service then
        connect(me.Idled,function()
            if not running or os.clock()-lastAt<30 then return end
            local cam=World.CurrentCamera
            if not cam then return end
            lastAt=os.clock()
            local ok,err=pcall(function()
                service:ClickButton2(UIS:GetMouseLocation(),cam.CFrame)
            end)
            if not ok then warn("[Kuro V184] anti-AFK:",err) end
        end)
    else
        warn("[Kuro V184] anti-AFK indisponivel")
    end
end
print("[Kuro Universal V184] ARVORES equipa Axe automaticamente. X encerra tudo.")
