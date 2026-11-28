-- KURO KEY CONTROLLER V47 TESTE - CAMINHADA AUTOMATICA NO ORBIT
-- Base integral da V46; simula caminhada em .1, .x, .x1, sem novos comandos.
-- Quando .mount/.spin estiver executando, pausa a animacao para nao interferir.
-- Ao reviver, recria a animacao automaticamente.
-- Base: V45 com confirmacao da montaria. V40 e V45 originais preservadas.
-- V45: espera chegar a posicao em X antes de ativar a flauta;
-- confirma a montaria em Workspace.Mounts.<UserId>_Mount;
-- faz no maximo UMA nova tentativa se nao aparecer, sempre respeitando
-- o cooldown observado de 2.10s. Nunca ativa enquanto o modelo existir.
-- Preserva os comandos V45. .mount invoca slot 9; .spin inicia giro experimental no motorista.
-- .spin100/.spin200 etc. alteram a velocidade sem invocar outra vez. .spinstatus mostra a velocidade.

-- KURO KEY CONTROLLER V40 TESTE | DELTA | MOUNT RENOVAR COM COOLDOWN 2s
-- Administrador permanente: Kuro_funwaysclone1.
-- .give nome / give(nome): transfere temporariamente o centro do orbit.
-- .block e .unblock: somente o administrador libera comandos ao convidado.
-- .tp: retorna ao controlador original, para movimentos e preserva a tecla .key salva.
-- .key1 / .key2 / ... / .key9 / .key0 : simula a tecla correspondente UMA vez e guarda o numero.
-- .keyoff : limpa o numero salvo; nao ha re-equipagem apos respawn.
-- .mount7/.mount8/.mount9: quatro vagas DIAGONAIS em X, ao redor do controlador:
-- superior esquerda, superior direita, inferior esquerda, inferior direita.
-- Cada jogador olha PARA FORA do controlador, na diagonal correspondente.
-- A distribuicao e deterministica por UserId e inclui jogadores que ainda nao ativaram o mount.
-- V40 TESTE: a primeira ordem invoca UMA vez rapidamente. Se o comando
-- for usado novamente e a montaria parecer ativa, desinvoca e invoca outra vez.
-- Respeita intervalo de 2.10s entre acionamentos da flauta.
-- O original V38 e o V39 TESTE ficam preservados em arquivos separados.
-- Montarias personalizadas sem SeatPart/Sit precisam de estado ESTIMADO,
-- portanto nao existe confirmacao garantida do servidor.
-- Para mais de quatro jogadores, usa novos aneis diagonais, sem sobreposicao.
-- Comandos mount continuam manuais; nao se repetem automaticamente.
-- .mountoff: cancela qualquer sequencia mount em andamento, sem apagar .key.
-- Mount nao repete no respawn nem ao executar o script novamente.
-- Quando o personagem renasce, espera 2 segundos; verifica se equipou e tenta de novo quando necessario.
-- Nao usa Backpack para escolher slots, nem EquipTool, nem clique virtual para mount.
-- Outras funcoes permanecem: .1, .x, .x1, .keys, .no, .tp, .delete etc.
-- A tecla pode nao funcionar se o executor ou o proprio jogo ignorar input virtual.

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local localPlayer = Players.LocalPlayer
local CONTROLLER_NAME = "kuro_funwaysclone1"
local SAVE_FILE = "Kuro_Key_Controller_V7_Settings.json" -- mesmo arquivo: preserva dados das versoes antigas

-- Impede duas copias rodando ao mesmo tempo.
local env
if type(getgenv) == "function" then
    local ok, value = pcall(getgenv)
    if ok and type(value) == "table" then
        env = value
        -- Encerrar HUD antigo ANTES de registrar o novo controlador.
        -- Se a janela antiga for fechada depois, ela pode encerrar a nova execucao.
        if type(env.KuroMountMonitorStop) == "function" then
            pcall(env.KuroMountMonitorStop)
        end
        if type(env.KuroKeyControllerStop) == "function" then
            pcall(env.KuroKeyControllerStop)
        end
    end
end

local alive = true
local serial = 0
local lastSlot
local mountSlot = nil -- slot 7/8/9 SOMENTE durante execucao manual (nao salvo)
-- Nunca presumir que Tool:Activate() confirmou invocacao: o servidor pode recusar.
-- O retorno da tecla e o ataque automatico ficam separados para nao ativar
-- acidentalmente a flauta quando o spam de .keys retomar.
local mountAttackGuard = false
local mountLastPressAt = -math.huge
-- Este estado e uma ESTIMATIVA local. Tool:Activate nao confirma a montagem.
-- Reinicia no respawn e sobrevive a varias ordens .mount no mesmo personagem.
local mountStateCharacter = nil
local mountAssumedActive = false
local mountSeatWasObserved = false
local mountLastResult = "ainda nao testado"
local mountLastResultTime = 0
local mountLastResultSlot = nil
local function setMountResult(result, slot)
    mountLastResult = tostring(result)
    mountLastResultTime = os.clock()
    if slot then mountLastResultSlot = slot end
    print("[Kuro V45 Mount] " .. localPlayer.Name .. " | " .. mountLastResult)
    local notify = (env and env.KuroMountHUDLog) or _G.KuroMountHUDLog
    if type(notify) == "function" then
        pcall(notify, "STATUS MOUNT: " .. mountLastResult)
    end
end
local mountPoseConnection = nil
local mountSavedHumanoid = nil
local mountSavedAutoRotate = nil
local mountFormation = nil -- posicao exclusiva durante o .mount
local performMountSequence -- inicializada apos as funcoes de ativacao
local mountButtonTrigger -- chamada localmente pelo HUD de teste
local spin = {speed = 100, pending = false, active = false, generation = 0, lastStatus = "nao testado"}


-- V47 EXPERIMENTAL: faz as pernas andarem MESMO quando o CFrame do orbit
-- muda sem Humanoid:Move(). Nao toca na velocidade/raio do orbit.
-- Usa a animacao "walk" do proprio personagem quando existir; fallback R15/R6.
-- A trilha e carregada UMA unica vez por personagem (nao por frame).
local walkFX = {
    character = nil,
    track = nil,
    animation = nil,
    retryAfter = 0,
}

function walkFX:pause()
    if self.track and self.track.IsPlaying then
        pcall(function() self.track:Stop(0.14) end)
    end
end

function walkFX:reset()
    self:pause()
    if self.track then
        pcall(function() self.track:Destroy() end)
        self.track = nil
    end
    if self.animation then
        pcall(function() self.animation:Destroy() end)
        self.animation = nil
    end
    self.character = nil
    self.retryAfter = 0
end

function walkFX:sync(character, enabled)
    -- Trocar personagem limpa trilha anterior para funcionar depois da morte.
    if self.character ~= character then
        self:reset()
        self.character = character
    end
    if not enabled or not character then
        self:pause()
        return
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 or humanoid.Sit or humanoid.SeatPart then
        self:pause()
        return
    end
    if not self.track and os.clock() >= self.retryAfter then
        self.retryAfter = os.clock() + 1.0
        local animator = humanoid:FindFirstChildOfClass("Animator")
        if not animator then return end

        -- Tenta usar a caminhada original do jogo (Animate.walk.WalkAnim).
        local animationId
        local animate = character:FindFirstChild("Animate")
        local walkFolder = animate and animate:FindFirstChild("walk")
        local original = walkFolder and (
            walkFolder:FindFirstChild("WalkAnim") or walkFolder:FindFirstChildWhichIsA("Animation")
        )
        if original and original:IsA("Animation") and original.AnimationId ~= "" then
            animationId = original.AnimationId
        end
        if not animationId then
            animationId = humanoid.RigType == Enum.HumanoidRigType.R6
                and "rbxassetid://180426354" or "rbxassetid://507777826"
        end
        local anim = Instance.new("Animation")
        anim.Name = "KuroV47OrbitWalk"
        anim.AnimationId = animationId
        local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
        if ok and track then
            track.Looped = true
            track.Priority = Enum.AnimationPriority.Movement
            self.track = track
            self.animation = anim
            print("[Kuro V47] Caminhada do orbit pronta: " .. animationId)
        else
            anim:Destroy()
            warn("[Kuro V47] Nao conseguiu carregar animacao de caminhada; nova tentativa em 1s")
        end
    end
    if self.track and not self.track.IsPlaying then
        pcall(function() self.track:Play(0.14, 1, 1.15) end)
    end
end

local function releaseMountPose()
    if mountPoseConnection then
        mountPoseConnection:Disconnect()
        mountPoseConnection = nil
    end
    if mountSavedHumanoid and mountSavedHumanoid.Parent and mountSavedAutoRotate ~= nil then
        pcall(function() mountSavedHumanoid.AutoRotate = mountSavedAutoRotate end)
    end
    mountSavedHumanoid = nil
    mountSavedAutoRotate = nil
    mountFormation = nil
end
local lastToolName = nil -- legado: sempre ignorado na V22
local keySelectionMode = "none" -- none/slot; nunca identifica Tools
local keyInputPreference = "tecla virtual"
local triggerSlotInput -- definido apos as funcoes de entrada; usado no respawn
local readVisibleSlots -- extrai a hotbar para .tools quando nao existem Tools padrao
local selectedToolRef = nil -- mesma instancia, preservada quando equipa/desequipa
local trackedTools = {} -- apenas diagnostico; nao determina ordem visual da hotbar
local slotBindings = {} -- numero -> nome da Tool (configuravel com .bind)
local lastEquipActionAt = 0 -- impede alternancia muito rapida
local globalConnections = {}
local inventoryConnections = {}
local legacyControllerConnection
local recentCommands = {} -- debounce por jogador (chat moderno + legado)

-- Um jogador pode receber controle temporario, mas o administrador sempre manda.
-- Novo convidado comeca BLOQUEADO, inclusive apos reinjecao.
local delegatedUserId = nil
local delegatedName = nil
local delegateBlocked = true
local mainPreferences = nil -- preferencias originais protegidas durante a delegacao

-- Estado de orbit: conserva raio do controlador mesmo trocando de modo.
local DEFAULT_ORBIT_SPEED = 12 -- graus/segundo
-- Adaptacao de latencia: preve posicao futura do centro do circulo.
-- O ping local nao mede o ping do controlador; e somente uma estimativa.
local predictionMode = "auto" -- auto, manual, off
local manualPredictionSeconds = 0.14
local cachedNetworkPing = 0.08
local nextPingReadAt = 0
local predictionCache = setmetatable({}, {__mode = "k"})
local orbitSpeed = DEFAULT_ORBIT_SPEED
local lastSavedAtMs = 0 -- usado para escolher a configuracao realmente mais recente
local orbitEnabled = false
local orbitMode = "controller" -- "controller", "mobs" ou "zone"
local orbitControllerRadius = nil
local zoneTargetRadius = nil -- nil = distancia dinamica controlador->mob; .x1 N define distancia fixa ate o mob
-- true quando foi definido com .1NUM; false = medir distancia inicial real.
local radiusExplicit = false
local orbitControllerHeight = 0
local orbitAngle = 0
-- Na primeira ativacao, sempre sincronizar o angulo com a posicao REAL.
-- Vale igualmente para .1, .x e .x1, inclusive apos respawn/reexecucao.
local orbitNeedsAnchor = false
local orbitLastSafeCFrame
local orbitConnection
local orbitErrorAt = 0
-- Protecao para varios orbitadores (tanto no controlador quanto em NPCs).
-- A deteccao usa outros personagens REPLICADOS, sem depender de RemoteEvents.
local AVOID_DISTANCE = 5.5   -- espaco entre centros dos jogadores, em studs
local collisionFolder = nil
local collisionLastUpdate = 0
local collisionCharacter = nil
local collisionWarned = false
-- Ao orbitar mobs, o raio e a distancia horizontal atual ENTRE O CONTROLADOR E O MOB.
-- Nunca usar um raio fixo de 5 studs para os NPCs.

-- NPCs acompanhados por eventos para nao escanear todo Workspace a cada frame.
local npcHumanoids = {}
local currentMobHumanoid = nil
local nextTargetSearch = 0
local TARGET_REFRESH = 0.15 -- reavalia alvo proximo mais frequentemente
local ZONE_TARGET_GRACE = 5 -- aguarda 5s com o mesmo mob fora da area quando nao ha outro valido
local zoneExitAt = nil

-- Lista negra: IDs salvos no JSON, referencias ao NPC guardadas na sessao.
-- Atributo local preserva a identidade do mesmo Model ao reinjetar o script.
-- NPC novo apos respawn do mob sera considerado outro individuo, salvo se
-- o jogo expuser o mesmo ID estavel (NPCId/EntityId etc.).
local NPC_BLACKLIST_ATTRIBUTE = "KuroKeyControllerNoId"
local blacklistEntries = {}
local blacklistRefs = (env and type(env.KuroKeyControllerBlacklistRefs) == "table")
    and env.KuroKeyControllerBlacklistRefs or setmetatable({}, {__mode = "k"})
if env then env.KuroKeyControllerBlacklistRefs = blacklistRefs end

local function blacklistSnapshot()
    local list = {}
    for id, info in pairs(blacklistEntries) do
        table.insert(list, {
            id = id,
            name = info.name or "NPC",
            path = info.path or "",
        })
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

-- .keys configura, .x/.x1 executa; spamma somente enquanto alvo estiver vivo.
local configuredKeys = {}
local keysGeneration = 0
local keysActive = false
local keysWorkersRemaining = 0 -- permite reiniciar loops que terminaram prematuramente
local keysRetryAfter = 0 -- evita recomecar todo frame se algum metodo de input falhar
local keysErrorShown = false
local rng = Random.new()
local stopOrbit, stopKeys, syncAttackKeys

-- Preferencias configuradas pelo administrador nao serao substituidas por
-- alteracoes feitas pelo convidado. O convidado pode experimentar comandos
-- enquanto autorizado, mas .tp restaura os ajustes do administrador.
local function preferenceSnapshot()
    local tokens = {}
    for _, entry in ipairs(configuredKeys) do
        table.insert(tokens, entry.token)
    end
    return {
        orbitSpeed = orbitSpeed,
        spinSpeed = spin.speed,
        orbitRadius = orbitControllerRadius,
        orbitRadiusExplicit = radiusExplicit,
        zoneTargetRadius = zoneTargetRadius,
        orbitHeight = orbitControllerHeight,
        predictionMode = predictionMode,
        manualPredictionSeconds = manualPredictionSeconds,
        lastSlot = lastSlot,

        keySelectionMode = keySelectionMode,
        keys = tokens,
        blacklist = blacklistSnapshot(),
    }
end

-- Persistencia de configuracoes. Primeiro arquivo (entre sessoes), depois
-- getgenv (fallback somente durante a sessao atual do executor).
local function numberIsUsable(n)
    return type(n) == "number" and n == n and n > 0 and n < math.huge
end

local function stateSnapshot()
    local keys = {}
    for _, entry in ipairs(configuredKeys) do
        table.insert(keys, entry.token)
    end
    return {
        version = 24,
        delegatedUserId = delegatedUserId,
        delegatedName = delegatedName,
        delegateBlocked = delegateBlocked,
        mainPreferences = mainPreferences,
        predictionMode = predictionMode,
        manualPredictionSeconds = manualPredictionSeconds,
        savedAtMs = lastSavedAtMs,
        orbitEnabled = orbitEnabled,
        orbitMode = orbitMode,
        orbitSpeed = orbitSpeed,
        spinSpeed = spin.speed,
        orbitRadius = orbitControllerRadius,
        zoneTargetRadius = zoneTargetRadius,
        orbitRadiusExplicit = radiusExplicit,
        orbitHeight = orbitControllerHeight,
        orbitAngle = orbitAngle,
        lastSlot = lastSlot,

        keySelectionMode = keySelectionMode,
        keys = keys,
        blacklist = blacklistSnapshot(),
    }
end

-- Em alguns executores writefile existe, mas falha, deixando um JSON antigo.
-- Nessa situacao, a memoria da sessao e mais recente que o arquivo.
-- Por isso cada estado carrega um marcador de atualizacao e o carregamento
-- compara as duas copias, ao inves de escolher o arquivo sem verificar.
local function getTimestampMs()
    local ok, value = pcall(function()
        return DateTime.now().UnixTimestampMillis
    end)
    if ok and type(value) == "number" then return value end
    return os.time() * 1000
end

local function saveSettings()
    lastSavedAtMs = math.max(getTimestampMs(), lastSavedAtMs + 1)
    local data = stateSnapshot()
    -- Ao transferir o controle, salva sempre os ajustes do administrador,
    -- nunca os ajustes temporarios executados pelo convidado.
    if delegatedUserId and type(mainPreferences) == "table" then
        -- Atribuicao explicita inclui valores nil: um convidado nao pode
        -- gravar uma tecla/raio temporario sobre preferencia vazia do admin.
        for _, field in ipairs({
            "orbitSpeed", "spinSpeed", "orbitRadius", "orbitRadiusExplicit", "zoneTargetRadius",
            "orbitHeight", "predictionMode", "manualPredictionSeconds",
            "lastSlot", "keySelectionMode", "keys", "blacklist"
        }) do
            data[field] = mainPreferences[field]
        end
    end
    if env then env.KuroKeyControllerSavedState = data end

    if type(writefile) == "function" then
        local encoded, json = pcall(function() return HttpService:JSONEncode(data) end)
        if encoded then
            local wrote, err = pcall(writefile, SAVE_FILE, json)
            if not wrote then
                warn("[Kuro V13] Falha em writefile: " .. tostring(err)
                    .. "; preferencias podem durar apenas ate fechar o Delta.")
            elseif type(readfile) == "function" then
                -- Confere se o arquivo foi realmente atualizado. Alguns
                -- executores aceitam a chamada mas mantem o arquivo antigo.
                local verified, contents = pcall(readfile, SAVE_FILE)
                if verified and type(contents) == "string" then
                    local decoded, check = pcall(function()
                        return HttpService:JSONDecode(contents)
                    end)
                    if not decoded or type(check) ~= "table"
                        or check.savedAtMs ~= data.savedAtMs then
                        warn("[Kuro V13] O arquivo nao refletiu a ultima alteracao; "
                            .. "mantendo copia temporaria no executor.")
                    end
                end
            end
        else
            warn("[Kuro V13] Falha ao codificar configuracao: " .. tostring(json))
        end
    end
end

local function loadSettings()
    local fromDisk
    if type(readfile) == "function" then
        local ok, contents = pcall(readfile, SAVE_FILE)
        if ok and type(contents) == "string" then
            local decoded, data = pcall(function() return HttpService:JSONDecode(contents) end)
            if decoded and type(data) == "table" then fromDisk = data end
        end
    end
    local fromMemory = env and env.KuroKeyControllerSavedState
    if type(fromMemory) ~= "table" then fromMemory = nil end

    if fromMemory and fromDisk then
        -- Legado sem timestamp: memoria vence, pois e da execucao atual.
        local memoryTime = tonumber(fromMemory.savedAtMs) or 0
        local diskTime = tonumber(fromDisk.savedAtMs) or 0
        if memoryTime >= diskTime then
            return fromMemory, "memoria mais recente"
        end
        return fromDisk, "arquivo mais recente"
    end
    if fromMemory then return fromMemory, "memoria temporaria" end
    if fromDisk then return fromDisk, "arquivo" end
    return nil, nil
end

local function disconnectAll(list)
    for _, connection in ipairs(list) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(list)
end

local stop
stop = function()
    if not alive then return end
    alive = false
    serial += 1
    mountSlot = nil
    spin:stop("script encerrado")
    walkFX:reset() -- V47: apaga animacao ao encerrar
    releaseMountPose()
    stopKeys(true)
    table.clear(configuredKeys)
    stopOrbit(true)
    mountAttackGuard = false
    mountLastPressAt = -math.huge
    mountStateCharacter = nil
    mountAssumedActive = false
    mountSeatWasObserved = false
    disconnectAll(globalConnections)
    disconnectAll(inventoryConnections)
    if legacyControllerConnection then
        legacyControllerConnection:Disconnect()
        legacyControllerConnection = nil
    end
    table.clear(trackedTools)
    selectedToolRef = nil
    lastSlot = nil
    lastToolName = nil
    if env and env.KuroKeyControllerStop == stop then
        env.KuroKeyControllerStop = nil
    end
    if env and env.KuroKeyControllerMount9 == mountButtonTrigger then
        env.KuroKeyControllerMount9 = nil
    end
    if _G.KuroKeyControllerMount9 == mountButtonTrigger then
        _G.KuroKeyControllerMount9 = nil
    end
    -- Ao desligar o controlador pelo chat .delete, tambem fecha o HUD de teste.
    local closeHUD = env and env.KuroMountMonitorStop or _G.KuroMountMonitorStop
    if type(closeHUD) == "function" then pcall(closeHUD) end
    print("[Kuro V8] Script encerrado e conexoes removidas.")
end
if env then env.KuroKeyControllerStop = stop end

local function getOriginalController()
    for _, user in ipairs(Players:GetPlayers()) do
        if user.Name:lower() == CONTROLLER_NAME then
            return user
        end
    end
    return nil
end

local function getController()
    if delegatedUserId then
        local delegated = Players:GetPlayerByUserId(delegatedUserId)
        if delegated then return delegated end
    end
    return getOriginalController()
end

local function getLivingRoot(player)
    if not player then return nil end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if root and humanoid and humanoid.Health > 0 then
        return root, humanoid, character
    end
    return nil
end

-- TECLAS DA HOTBAR (V22): somente teclado virtual, sem interagir com Tools.
local KEY_CODES = {
    [1] = Enum.KeyCode.One, [2] = Enum.KeyCode.Two,
    [3] = Enum.KeyCode.Three, [4] = Enum.KeyCode.Four,
    [5] = Enum.KeyCode.Five, [6] = Enum.KeyCode.Six,
    [7] = Enum.KeyCode.Seven, [8] = Enum.KeyCode.Eight,
    [9] = Enum.KeyCode.Nine, [10] = Enum.KeyCode.Zero,
}

-- Respostas de .tools/.status/.nolist visiveis para o controlador no chat, quando permitido.
local toolsReplySerial = 0
local function sendPublicChatLine(line)
    local channels = TextChatService:FindFirstChild("TextChannels")
    local general = channels and (channels:FindFirstChild("RBXGeneral") or channels:FindFirstChild("General"))
    if general and general:IsA("TextChannel") then
        local ok, result = pcall(function() return general:SendAsync(line) end)
        if ok then
            if not result or result.Status == Enum.TextChatMessageStatus.Success
                or result.Status == Enum.TextChatMessageStatus.Sending then
                return true
            end
            return false
        end
    end
    local rs = game:GetService("ReplicatedStorage")
    local events = rs:FindFirstChild("DefaultChatSystemChatEvents")
    local say = events and events:FindFirstChild("SayMessageRequest")
    if say and say:IsA("RemoteEvent") then
        return pcall(function() say:FireServer(line, "All") end)
    end
    return false
end

local function printAvailableTools()
    toolsReplySerial += 1
    local myId = toolsReplySerial
    local items = {}
    local character = localPlayer.Character
    local backpack = localPlayer:FindFirstChildOfClass("Backpack")
    for _, container in ipairs({character, backpack}) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("Tool") then
                    table.insert(items, child.Name .. (container == character and " [equipada]" or ""))
                end
            end
        end
    end
    task.spawn(function()
        if not alive or myId ~= toolsReplySerial then return end
        if not sendPublicChatLine("Ferramentas detectadas: " .. tostring(#items)) then return end
        for i, item in ipairs(items) do
            task.wait(1.6)
            if not alive or myId ~= toolsReplySerial then return end
            if not sendPublicChatLine(i .. ") " .. item:sub(1, 120)) then return end
        end
    end)
end

local function emitHotbarKey(slot)
    local code = KEY_CODES[slot]
    if not code then return false end
    local vim
    pcall(function() vim = game:GetService("VirtualInputManager") end)
    if vim then
        local pressed = pcall(function() vim:SendKeyEvent(true, code, false, game) end)
        if pressed then
            task.wait(0.08)
            pcall(function() vim:SendKeyEvent(false, code, false, game) end)
            return true
        end
    end
    -- Tecla virtual equivalente em executores que expoem keypress/keyrelease.
    if type(keypress) == "function" and type(keyrelease) == "function" then
        local vk = slot == 10 and 0x30 or (0x30 + slot)
        return pcall(function()
            keypress(vk)
            task.wait(0.08)
            keyrelease(vk)
        end)
    end
    return false
end

local function chooseHotbarSlot(slot)
    serial += 1 -- substitui a ultima tecla sem continuar tarefas antigas
    local request = serial
    lastSlot = slot
    lastToolName = nil
    selectedToolRef = nil
    keySelectionMode = "slot"
    saveSettings()
    task.spawn(function()
        if not alive or request ~= serial then return end
        if not emitHotbarKey(slot) then
            warn("[Kuro V23] Entrada virtual indisponivel para tecla " .. tostring(slot == 10 and 0 or slot))
        end
    end)
end

-- V25: usa APENAS a tecla virtual; jamais EquipTool, Backpack ou clique na GUI.
-- Roblox replica a Tool equipada como filha direta do Character. Inventarios
-- personalizados podem nao expor uma Tool; nesse caso nao e possivel ter
-- certeza de que a tecla equipou, por isso ha limite de tentativas.
local RESPAWN_KEY_DELAY = 2       -- segundos apos CharacterAdded
local KEY_CONFIRM_DELAY = 0.75    -- esperar resposta do jogo apos a tecla
local KEY_RETRY_DELAY = 1.30     -- pausa extra antes da proxima tentativa
local MAX_KEY_ATTEMPTS = 5       -- evita alternar equipar/desequipar para sempre

local function equippedTool(character)
    if not character then return nil end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then return child end
    end
    return nil
end

-- Apenas ao renascer: aguarda 2s, tenta equipar, confere e repete se necessario.
-- Trocar .keyN, usar .keyoff, .tp, .delete ou morrer cancela tentativas EM ANDAMENTO.
-- .tp nao apaga a tecla escolhida: o proximo respawn volta a tentar equipar.
local function onCharacterRespawn(character)
    -- O mount nao repete ao renascer e nenhuma pose antiga pode ficar ligada.
    mountSlot = nil
    spin:stop("respawn")
    walkFX:reset() -- V47: nova animacao sera carregada no novo personagem
    releaseMountPose()
    mountAttackGuard = false
    mountLastPressAt = -math.huge
    mountStateCharacter = character
    mountAssumedActive = false
    mountSeatWasObserved = false
    serial += 1
    local request = serial
    task.delay(RESPAWN_KEY_DELAY, function()
        if not alive or request ~= serial or localPlayer.Character ~= character then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
            or character:WaitForChild("Humanoid", 2)
        if not humanoid or humanoid.Health <= 0 then return end

        -- Mount e EXCLUSIVAMENTE manual: nao ativar ao renascer.
        -- O .key continua fazendo a tentativa normal depois de 2 segundos.
        local slot = lastSlot
        if keySelectionMode ~= "slot" or not slot then return end

        local function valid()
            return alive and serial == request
                and localPlayer.Character == character
                and humanoid.Parent == character and humanoid.Health > 0
                and keySelectionMode == "slot" and lastSlot == slot
        end

        -- Se o jogo ja equipou algo depois do respawn, nao pressiona uma tecla
        -- que poderia causar o efeito contrario (desequipar).
        if equippedTool(character) then
            print("[Kuro V25] Arma ja equipada apos respawn; nenhuma tecla repetida.")
            return
        end

        for attempt = 1, MAX_KEY_ATTEMPTS do
            if not valid() then return end
            if equippedTool(character) then return end

            if not emitHotbarKey(slot) then
                warn("[Kuro V25] VirtualInputManager/key press indisponivel; interrompendo tentativas.")
                return
            end
            task.wait(KEY_CONFIRM_DELAY)
            if not valid() then return end
            local tool = equippedTool(character)
            if tool then
                print("[Kuro V25] Equipamento confirmado: " .. tool.Name
                    .. " (tentativa " .. attempt .. ").")
                return
            end
            if attempt < MAX_KEY_ATTEMPTS then
                task.wait(KEY_RETRY_DELAY)
            end
        end
        if valid() then
            warn("[Kuro V25] Nao foi possivel confirmar equipamento apos "
                .. MAX_KEY_ATTEMPTS .. " teclas. Pilgrammed pode usar arma sem Tool; "
                .. "parando para nao alternar equipar/desequipar sem fim.")
        end
    end)
end

local function resetCharacter()
    spin:stop("reset")
    local _, humanoid = getLivingRoot(localPlayer)
    if humanoid then
        pcall(function() humanoid.Health = 0 end)
    else
        warn("[Kuro V8] .reset: personagem indisponivel.")
    end
end

local function teleportToController()
    -- .tp SEMPRE retorna ao administrador original.
    local targetRoot = getLivingRoot(getOriginalController())
    local myRoot = getLivingRoot(localPlayer)
    if not myRoot or not targetRoot then
        warn("[Kuro V8] .tp: aguarde ambos os personagens aparecerem.")
        return
    end
    pcall(function()
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
        myRoot.CFrame = targetRoot.CFrame
    end)
end

-- Anticolisao MULTIJOGADOR ----------------------------------------------
-- NoCollisionConstraint evita contato fisico LOCAL com outros personagens.
-- O servidor ainda pode impor suas proprias colisoes. Por isso, alem das
-- constraints, o orbit escolhe um arco sem jogadores no caminho.
local function releaseCharacterNoCollision()
    if collisionFolder then
        pcall(function() collisionFolder:Destroy() end)
        collisionFolder = nil
    end
    collisionCharacter = nil
    collisionLastUpdate = 0
end

local function refreshCharacterNoCollision(myCharacter, myRoot)
    if not alive or not orbitEnabled or not myCharacter or not myRoot then return end
    local now = os.clock()
    if collisionCharacter == myCharacter and collisionFolder and now - collisionLastUpdate < 1.1 then
        return
    end
    -- Renovar para incluir novos personagens e partes apos respawn.
    releaseCharacterNoCollision()
    collisionLastUpdate = now
    collisionCharacter = myCharacter
    local folder = Instance.new("Folder")
    folder.Name = "Kuro_Orbit_AntiColisao"
    folder.Parent = myCharacter
    collisionFolder = folder

    local myParts = {}
    for _, item in ipairs(myCharacter:GetDescendants()) do
        if item:IsA("BasePart") and item.CanCollide then
            table.insert(myParts, item)
        end
    end
    if #myParts == 0 then return end

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= localPlayer and other.Character then
            local otherCharacter = other.Character
            local otherRoot = otherCharacter:FindFirstChild("HumanoidRootPart")
            if otherRoot and (otherRoot.Position - myRoot.Position).Magnitude < 65 then
                for _, part in ipairs(otherCharacter:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        for _, mine in ipairs(myParts) do
                            local ok, err = pcall(function()
                                local constraint = Instance.new("NoCollisionConstraint")
                                constraint.Part0 = mine
                                constraint.Part1 = part
                                constraint.Parent = folder
                            end)
                            if not ok and not collisionWarned then
                                collisionWarned = true
                                warn("[Kuro V15] Anti-colisao fisica indisponivel:", err)
                            end
                        end
                    end
                end
            end
        end
    end
end

-- Calcula um ponto seguro no MESMO CIRCULO. Apenas se um jogador estiver
-- proximo demais do destino, avanca/recua alguns graus, mantendo o raio.
-- Id de usuario desempata a direcao para dois orbitadores nao desviarem
-- simetricamente para o MESMO lugar.
local function separationAngle(targetRoot, radius, wantedAngle, myRoot, predictedCenter)
    if radius <= 0 then return wantedAngle, radius end
    local otherRoots = {}
    -- A protecao de colisao precisa usar o MESMO centro previsto do orbit.
    -- Caso contrario, em movimento ela puxa o seguidor para tras.
    local center = predictedCenter or targetRoot.Position
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= localPlayer then
            local otherRoot, _, _ = getLivingRoot(other)
            if otherRoot then
                local delta = otherRoot.Position - center
                local planar = Vector3.new(delta.X, 0, delta.Z).Magnitude
                -- Considera quem esta perto da trajetoria circular e na
                -- mesma altura. Nao desvia de jogadores muito acima/abaixo.
                if planar <= radius + AVOID_DISTANCE + 4
                    and math.abs(otherRoot.Position.Y - myRoot.Position.Y) < 7 then
                    table.insert(otherRoots, {
                        position = otherRoot.Position,
                        userId = other.UserId,
                    })
                end
            end
        end
    end
    if #otherRoots == 0 then return wantedAngle, radius end

    local function clearance(angle, useRadius)
        local radians = math.rad(angle)
        local x = center.X + math.cos(radians) * useRadius
        local z = center.Z - math.sin(radians) * useRadius
        local lowestScore = math.huge
        for _, other in ipairs(otherRoots) do
            local dx = x - other.position.X
            local dz = z - other.position.Z
            local distance = math.sqrt(dx * dx + dz * dz)
            -- Quem tiver UserId menor tem preferencia no proprio percurso.
            -- Isso evita que dois seguidores tentem desviar ao mesmo tempo.
            local minimum = other.userId < localPlayer.UserId and AVOID_DISTANCE or 1.9
            lowestScore = math.min(lowestScore, distance - minimum)
        end
        return lowestScore
    end

    if clearance(wantedAngle, radius) >= 0 then
        return wantedAngle, radius
    end
    -- Ajuste com deslocamentos de arco ~1.5 studs, inclusive para raios grandes.
    local step = math.clamp(math.deg(1.5 / math.max(radius, 0.1)), 0.15, 18)
    local sign = (localPlayer.UserId % 2 == 0) and 1 or -1
    local bestAngle, bestScore = wantedAngle, clearance(wantedAngle, radius)
    for i = 1, math.min(120, math.ceil(180 / step)) do
        for _, side in ipairs({sign, -sign}) do
            local candidate = wantedAngle + side * i * step
            local score = clearance(candidate, radius)
            if score >= 0 then
                return candidate % 360, radius
            end
            if score > bestScore then
                bestAngle, bestScore = candidate, score
            end
        end
    end
    -- Circulo lotado ou pequeno demais: desvia um pouco radialmente SOMENTE
    -- para evitar sobreposicao inevitavel. Quando houver espaco, volta ao raio.
    for ring = 1, 5 do
        local extraRadius = radius + ring * 1.7
        if clearance(bestAngle, extraRadius) >= 0 then
            return bestAngle % 360, extraRadius
        end
    end
    return bestAngle % 360, radius
end

-- Previsao de movimento para compensar atraso de replicacao -------------
-- So GetNetworkPing do proprio LocalPlayer pode ser lido num LocalScript.
-- AssemblyLinearVelocity geralmente fornece o melhor sinal; quando nao
-- fornece, usamos a variacao de posicao observada como estimativa.
local function finiteVector(v)
    return typeof(v) == "Vector3"
        and v.X == v.X and v.Y == v.Y and v.Z == v.Z
        and math.abs(v.X) < math.huge
        and math.abs(v.Y) < math.huge
        and math.abs(v.Z) < math.huge
end

local function effectiveLeadSeconds()
    if predictionMode == "off" then return 0 end
    if predictionMode == "manual" then return manualPredictionSeconds end

    local now = os.clock()
    if now >= nextPingReadAt then
        nextPingReadAt = now + 1
        local ok, ping = pcall(function() return localPlayer:GetNetworkPing() end)
        if ok and type(ping) == "number" and ping == ping and ping >= 0
            and ping < math.huge then
            cachedNetworkPing = ping
        end
    end
    -- RTT do seguidor/2 + reserva para controller->servidor e buffers
    -- de replicacao. Auto limitado para nao extrapolar uma eternidade
    -- se houver pico de ping ou congelamento temporario.
    return math.clamp(cachedNetworkPing * 0.55 + 0.07, 0.07, 0.32)
end

local function predictedPartPosition(part, leadSeconds)
    local position = part.Position
    if leadSeconds <= 0 then return position end
    local now = os.clock()
    local state = predictionCache[part]
    local rawVelocity = part.AssemblyLinearVelocity
    if not finiteVector(rawVelocity) or rawVelocity.Magnitude > 350 then
        rawVelocity = Vector3.zero
    end
    local horizontalReported = Vector3.new(rawVelocity.X, 0, rawVelocity.Z)

    if not state then
        predictionCache[part] = {
            lastPos = position,
            lastMotionPos = position,
            lastMovedAt = now,
            velocity = horizontalReported,
            estimated = horizontalReported,
            lastFrameAt = now,
        }
        return position + horizontalReported * leadSeconds
    end

    local delta = position - state.lastPos
    if delta.Magnitude > 45 then
        -- Teleporte do controlador/mob: nao continuar extrapolando
        -- a velocidade antiga nem causar disparos para fora do mapa.
        state.lastPos = position
        state.lastMotionPos = position
        state.lastMovedAt = now
        state.velocity = Vector3.zero
        state.estimated = Vector3.zero
        return position
    end

    if delta.Magnitude > 0.004 then
        local interval = now - state.lastMovedAt
        if interval > 0.006 then
            local measured = (position - state.lastMotionPos) / interval
            measured = Vector3.new(measured.X, 0, measured.Z)
            if finiteVector(measured) and measured.Magnitude <= 180 then
                -- Segue curvas rapidamente sem aceitar espasmos enormes.
                local alpha = 1 - math.exp(-interval / 0.06)
                state.estimated = state.estimated:Lerp(measured, math.clamp(alpha, 0, 1))
            end
            -- Acumular amostras ate 6ms: em 120/240 FPS nao se perde
            -- a estimativa de velocidade por dividir por intervalos minimos.
            state.lastMotionPos = position
            state.lastMovedAt = now
        end
    elseif now - state.lastMovedAt > 0.18 then
        -- Se parou mesmo, eliminar cauda de velocidade estimada.
        state.estimated = state.estimated * 0.85
    end
    state.lastPos = position

    -- A preferencia pela velocidade fisica evita falsa aceleracao quando
    -- a posicao remota chega em pequenos pacotes ou em FPS irregular.
    local chosenVelocity
    if horizontalReported.Magnitude > 0.8 then
        chosenVelocity = horizontalReported * 0.85 + state.estimated * 0.15
    else
        chosenVelocity = state.estimated
    end
    local frameDt = math.max(0, now - (state.lastFrameAt or now))
    state.lastFrameAt = now
    local blend = math.clamp(1 - math.exp(-frameDt / 0.04), 0, 1)
    state.velocity = state.velocity:Lerp(chosenVelocity, blend)
    return position + state.velocity * leadSeconds
end

-- Anti-fall e orbit -----------------------------------------------------
local function groundRayParams(myCharacter, targetCharacter)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local excluded = {}
    if myCharacter then table.insert(excluded, myCharacter) end
    if targetCharacter then table.insert(excluded, targetCharacter) end
    -- Nunca usar corpo/cabeca de OUTRO jogador como superficie do chao.
    for _, user in ipairs(Players:GetPlayers()) do
        if user.Character and user.Character ~= myCharacter and user.Character ~= targetCharacter then
            table.insert(excluded, user.Character)
        end
    end
    params.FilterDescendantsInstances = excluded
    params.IgnoreWater = true
    pcall(function() params.RespectCanCollide = true end)
    return params
end

-- Calcula o Y REAL no terreno sob o ponto do circulo, nao a altura do
-- HumanoidRootPart do NPC. Em boss gigante o root costuma ficar muito alto.
-- A superficie e procurada em XY do orbit e o personagem fica apoiado nela.
local function desiredGroundPosition(root, humanoid, desiredXZ, myCharacter, targetCharacter, controllerRoot, controllerHumanoid)
    local params = groundRayParams(myCharacter, targetCharacter)
    local x, z = desiredXZ.X, desiredXZ.Z
    local origins = {
        math.max(controllerRoot.Position.Y + 35, root.Position.Y + 12),
        controllerRoot.Position.Y + 120,
    }
    -- O segundo raycast ajuda quando o piso no destino estiver mais alto.
    local hit
    for _, originY in ipairs(origins) do
        hit = Workspace:Raycast(
            Vector3.new(x, originY, z),
            Vector3.new(0, -1500, 0),
            params
        )
        if hit then break end
    end
    local standingOffset = humanoid.HipHeight + root.Size.Y * 0.5 + 0.06
    if hit then
        return Vector3.new(x, hit.Position.Y + standingOffset, z), true
    end
    -- Se o mapa nao usar colisao detectavel: adota o mesmo plano dos pes
    -- do controlador, NUNCA a altura do centro do mob.
    local controllerFeet = controllerRoot.Position.Y
        - (controllerHumanoid.HipHeight + controllerRoot.Size.Y * 0.5)
    return Vector3.new(x, controllerFeet + standingOffset, z), false
end

local function antiFallBeforeGround(root, humanoid, myCharacter, targetCharacter)
    if not orbitEnabled or root.AssemblyLinearVelocity.Y >= -3 then return end
    local params = groundRayParams(myCharacter, targetCharacter)
    local hit = Workspace:Raycast(
        root.Position + Vector3.new(0, 2, 0),
        Vector3.new(0, -30, 0),
        params
    )
    local safeGap = humanoid.HipHeight + root.Size.Y * 0.5 + 0.06
    if hit and root.Position.Y - hit.Position.Y <= safeGap + 3 then
        local y = math.max(root.Position.Y, hit.Position.Y + safeGap)
        root.CFrame = root.CFrame + Vector3.new(0, y - root.Position.Y, 0)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    elseif not hit and orbitLastSafeCFrame and
        root.Position.Y < orbitLastSafeCFrame.Position.Y - 8 then
        root.CFrame = orbitLastSafeCFrame
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
end

-- Cadastro de NPCs -----------------------------------------------------
local function trackNpc(descendant)
    if descendant:IsA("Humanoid") then
        npcHumanoids[descendant] = true
    end
end

for _, descendant in ipairs(Workspace:GetDescendants()) do
    trackNpc(descendant)
end

table.insert(globalConnections, Workspace.DescendantAdded:Connect(trackNpc))
table.insert(globalConnections, Workspace.DescendantRemoving:Connect(function(descendant)
    if npcHumanoids[descendant] then
        npcHumanoids[descendant] = nil
        if currentMobHumanoid == descendant then
            currentMobHumanoid = nil
            zoneExitAt = nil
            nextTargetSearch = 0
        end
    end
end))

local function belongsToPlayer(model)
    for _, user in ipairs(Players:GetPlayers()) do
        local character = user.Character
        if character and (model == character or model:IsDescendantOf(character)) then
            return true
        end
    end
    return false
end

-- Identifica o NPC individual. Prefere um ID unico que o jogo forneca;
-- sem ID do jogo, cria um atributo local no proprio Model e salva sua chave.
-- Assim, NPCs diferentes com o mesmo Name nao sao bloqueados em conjunto.
local function npcBlacklistId(model, create)
    if not model or not model:IsA("Model") then return nil end

    local existing = blacklistRefs[model]
    if type(existing) == "string" then return existing end

    -- Quando o criador do jogo identifica as instancias, essa chave tambem
    -- pode sobreviver a futuras sessoes (se o ID for realmente estavel).
    for _, attributeName in ipairs({"NPCId", "EntityId", "SpawnId", "UniqueId"}) do
        local ok, value = pcall(function() return model:GetAttribute(attributeName) end)
        if ok and (type(value) == "string" or type(value) == "number")
            and tostring(value) ~= "" then
            local key = "game:" .. attributeName .. ":" .. tostring(value)
            blacklistRefs[model] = key
            return key
        end
    end

    local ok, marker = pcall(function() return model:GetAttribute(NPC_BLACKLIST_ATTRIBUTE) end)
    if ok and type(marker) == "string" and marker ~= "" then
        local key = "local:" .. marker
        blacklistRefs[model] = key
        return key
    end
    if not create then return nil end

    local markerNew = HttpService:GenerateGUID(false)
    local newKey = "local:" .. markerNew
    local setOK = pcall(function()
        model:SetAttribute(NPC_BLACKLIST_ATTRIBUTE, markerNew)
    end)
    if not setOK then
        warn("[Kuro V14] Atributo do NPC indisponivel; o bloqueio desta instancia "
            .. "pode durar apenas enquanto o Delta estiver aberto.")
    end
    blacklistRefs[model] = newKey
    return newKey
end

local function isNpcBlacklisted(model)
    local key = npcBlacklistId(model, false)
    return key ~= nil and blacklistEntries[key] ~= nil
end

-- >=10 HP para ENTRAR na lista de novos alvos.
-- >0 HP para CONTINUAR em um alvo ja selecionado.
-- Antes, mobRootOf() exigia 10 HP em todas as situacoes, o que fazia
-- orbit e .keys pararem quando o mob chegava em 9 HP, ainda vivo.
-- Suporta NPC R6, R15 e models com PrimaryPart configurada.
local function mobRootOf(humanoid, requireMinimumForNewTarget)
    if not humanoid or not npcHumanoids[humanoid] then return nil end
    if not humanoid:IsDescendantOf(Workspace) or humanoid.Health <= 0 then return nil end
    if requireMinimumForNewTarget and humanoid.Health < 10 then return nil end
    local model = humanoid.Parent
    if not model or not model:IsA("Model") or belongsToPlayer(model)
        or isNpcBlacklisted(model) then return nil end
    local root = model:FindFirstChild("HumanoidRootPart")
        or model.PrimaryPart
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Torso")
        or model:FindFirstChild("Head")
    if root and root:IsA("BasePart") and root:IsDescendantOf(Workspace) then
        return root, model
    end
    return nil
end

-- Compara distancia HORIZONTAL, usando o mesmo circulo do orbit.
-- O mob selecionado e sempre o mais proximo do controlador, nao do cliente.
local function horizontalDistance(a, b)
    local d = a - b
    return Vector3.new(d.X, 0, d.Z).Magnitude
end

local function closestMobToController(controllerRoot, zoneRadius, controllerCenter)
    local nearest, best = nil, math.huge
    for humanoid in pairs(npcHumanoids) do
        local root = mobRootOf(humanoid, true) -- novos alvos precisam de >=10 HP
        if root then
            local dist = horizontalDistance(root.Position, controllerCenter or controllerRoot.Position)
            if (zoneRadius == nil or dist <= zoneRadius) and dist < best then
                best = dist
                nearest = humanoid
            end
        end
    end
    return nearest
end

local function updateMobSelection(controllerRoot, controllerCenter)
    if not controllerRoot then
        currentMobHumanoid = nil
        zoneExitAt = nil
        return nil
    end

    local now = os.clock()
    -- .x procura por todo o mapa; .x1 limita a busca ao raio .1NUM.
    local zoneRadius = (orbitMode == "zone") and orbitControllerRadius or nil
    local oldRoot = mobRootOf(currentMobHumanoid)
    if currentMobHumanoid and not oldRoot then
        -- Alvo morto (<=0 HP), excluido ou destruido: nao guardar por 5s.
        currentMobHumanoid = nil
        zoneExitAt = nil
        nextTargetSearch = 0
    end

    if now >= nextTargetSearch then
        nextTargetSearch = now + TARGET_REFRESH
        local old = currentMobHumanoid
        local nearestInArea = closestMobToController(controllerRoot, zoneRadius, controllerCenter)

        -- O NPC atual pode ter menos de 10 HP e ainda estar vivo.
        -- Nao abandonamos esse NPC so porque outro NPC com >=10 HP existe:
        -- mudamos apenas quando o novo candidato fica MAIS PERTO do controlador
        -- (ou quando o atual esta fora da area do .x1).
        local center = controllerCenter or controllerRoot.Position
        local oldDist = oldRoot and horizontalDistance(oldRoot.Position, center) or math.huge
        local candidateRoot = mobRootOf(nearestInArea, true)
        local candidateDist = candidateRoot and horizontalDistance(candidateRoot.Position, center) or math.huge
        local oldIsInZone = (zoneRadius == nil or oldDist <= zoneRadius)
        local candidateIsCloser = candidateRoot and (
            not oldRoot or not oldIsInZone or candidateDist + 0.05 < oldDist
        )

        if orbitMode ~= "zone" then
            -- .x: nao ha limite de distancia, mas preserva o mob ainda vivo
            -- se ele continuar sendo o mais proximo, mesmo com <10 HP.
            if candidateIsCloser then currentMobHumanoid = nearestInArea end
            zoneExitAt = nil
        elseif candidateIsCloser then
            -- .x1: troca imediatamente se o mob novo e o mais proximo
            -- ou se o antigo saiu da area e outro valido entrou.
            currentMobHumanoid = nearestInArea
            zoneExitAt = nil
        elseif currentMobHumanoid and oldRoot then
            -- Nenhum mob dentro da area. Continuar seguindo o alvo anterior
            -- por ate 5 segundos depois que ele cruzar a borda da area.
            if zoneRadius and horizontalDistance(oldRoot.Position, controllerCenter or controllerRoot.Position) > zoneRadius then
                if not zoneExitAt then
                    zoneExitAt = now
                    print("[Kuro V10] Alvo fora da area; mantendo por 5 segundos.")
                end
                if now - zoneExitAt >= ZONE_TARGET_GRACE then
                    currentMobHumanoid = nil
                    zoneExitAt = nil
                end
            else
                zoneExitAt = nil
            end
        else
            currentMobHumanoid = nil
            zoneExitAt = nil
        end

        if old ~= currentMobHumanoid then
            if currentMobHumanoid then
                print(string.format("[Kuro V10] .%s mob: %s (%.1f HP)",
                    (orbitMode == "zone") and "x1" or "x",
                    currentMobHumanoid.Parent.Name, currentMobHumanoid.Health))
            else
                print("[Kuro V10] Sem mob na area: orbit no controlador e teclas pausadas.")
            end
        end
    end
    return mobRootOf(currentMobHumanoid)
end

local function captureControllerRadius(myRoot, controllerRoot, force)
    local delta = myRoot.Position - controllerRoot.Position
    local horizontal = Vector3.new(delta.X, 0, delta.Z)
    -- Preserva o ultimo raio usado, inclusive se foi medido automaticamente.
    -- .1NUM e a unica maneira de mudar manualmente um raio ja salvo.
    if force or orbitControllerRadius == nil then
        orbitControllerRadius = (horizontal.Magnitude > 0.05) and horizontal.Magnitude or 6
    end
    -- O angulo inicial parte da posicao real do jogador.
    if horizontal.Magnitude > 0.05 then
        orbitAngle = math.deg(math.atan2(-horizontal.Z, horizontal.X))
    end
    orbitControllerHeight = delta.Y
    print(string.format("[Kuro V8] Raio controlador: %.2f studs (%s)",
        orbitControllerRadius, radiusExplicit and "manual" or "medido"))
    saveSettings()
end

-- Esta preparacao e IDENTICA para .1, .x e .x1.
-- Preserva raio salvo mesmo quando nao foi definido manualmente.
-- Calcula o angulo a partir da posicao de AGORA, evitando o salto causado
-- por orbitAngle gravado em uma sessao antiga.
local function prepareControllerOrbit(myRoot, controllerRoot)
    if not myRoot or not controllerRoot then return false end
    if orbitControllerRadius == nil then
        captureControllerRadius(myRoot, controllerRoot, false)
    end
    local delta = myRoot.Position - controllerRoot.Position
    local horizontal = Vector3.new(delta.X, 0, delta.Z)
    if horizontal.Magnitude > 0.05 then
        orbitAngle = math.deg(math.atan2(-horizontal.Z, horizontal.X)) % 360
    end
    orbitControllerHeight = delta.Y
    orbitNeedsAnchor = false
    return true
end

local function orbitStep(_, deltaTime)
    if not alive or not orbitEnabled then return end
    -- Funciona no orbit controlador, .x e .x1, inclusive sem alvo encontrado.
    -- Pausa durante .mount ou .spin para nao impedir animacoes de sentar.
    walkFX:sync(localPlayer.Character, not (mountSlot or spin.pending or spin.active))
    if mountSlot or spin.pending or spin.active then
        -- Impede o orbit de substituir a posicao/direcao do mount a cada frame.
        syncAttackKeys(false)
        return
    end
    local myRoot, humanoid, myCharacter = getLivingRoot(localPlayer)
    if not myRoot then
        -- Morte local: para temporariamente input; orbit continua pronto para respawn.
        syncAttackKeys(false)
        return
    end

    local controllerRoot, controllerHumanoid, controllerCharacter = getLivingRoot(getController())
    if not controllerRoot then
        currentMobHumanoid = nil
        zoneExitAt = nil
        syncAttackKeys(false)
        antiFallBeforeGround(myRoot, humanoid, myCharacter, nil)
        return -- aguarda o controlador renascer; nao desliga o orbit
    end

    if orbitNeedsAnchor or orbitControllerRadius == nil then
        prepareControllerOrbit(myRoot, controllerRoot)
    end

    local leadSeconds = effectiveLeadSeconds()
    local controllerCenter = predictedPartPosition(controllerRoot, leadSeconds)
    local targetRoot = controllerRoot
    local targetCharacter = controllerCharacter
    local predictedCenter = controllerCenter
    local radius = orbitControllerRadius
    local hasNpc = false

    if orbitMode == "mobs" or orbitMode == "zone" then
        local npcRoot, npcModel = updateMobSelection(controllerRoot, controllerCenter)
        if npcRoot and npcModel then
            targetRoot, targetCharacter = npcRoot, npcModel
            predictedCenter = predictedPartPosition(npcRoot, leadSeconds)
            -- .x usa a distancia controller->mob, mas com posicoes
            -- previstas para nao oscilar quando o controlador anda.
            local mobDistance = horizontalDistance(controllerCenter, predictedCenter)
            radius = (mobDistance > 0.05) and mobDistance or 0.5
            -- Apenas no .x1, a distancia personalizada ate o alvo tem prioridade.
            -- .140 continua controlando somente a zona de procura e o orbit do controlador.
            if orbitMode == "zone" and zoneTargetRadius ~= nil then
                radius = zoneTargetRadius
            end
            hasNpc = true
        end
    end

    -- Envia teclas enquanto .x/.x1 tem mob vivo (>=10 HP ao adquirir, >0 depois).
    syncAttackKeys((orbitMode == "mobs" or orbitMode == "zone") and hasNpc)

    antiFallBeforeGround(myRoot, humanoid, myCharacter, targetCharacter)
    if humanoid.Sit then humanoid.Sit = false end
    -- O limite antigo de 0.1s fazia .1 200 girar mais devagar em FPS baixo.
    -- Usamos o tempo REAL de cada frame para manter graus/segundo.
    local dt = (type(deltaTime) == "number" and deltaTime > 0
        and deltaTime < math.huge) and deltaTime or 1 / 60
    -- Mantem a conta finita mesmo com velocidades extremamente altas;
    -- nao aplica teto artificial para .1 NUM.
    local turnsPerFrame = 360 / dt
    local advance = (orbitSpeed % turnsPerFrame) * dt
    orbitAngle = (orbitAngle + advance) % 360

    -- Mantem varios seguidores separados ao redor do controlador OU mob.
    -- O raio normal e preservado; se nao houver espaco usa um desvio minimo.
    refreshCharacterNoCollision(myCharacter, myRoot)
    local safeAngle, safeRadius = separationAngle(targetRoot, radius, orbitAngle, myRoot, predictedCenter)
    orbitAngle = safeAngle -- lembrar desvio: evita oscilacoes no proximo frame
    local orbitX = predictedCenter.X + math.cos(math.rad(orbitAngle)) * safeRadius
    local orbitZ = predictedCenter.Z - math.sin(math.rad(orbitAngle)) * safeRadius
    local desired = desiredGroundPosition(
        myRoot, humanoid, Vector3.new(orbitX, 0, orbitZ),
        myCharacter, targetCharacter, controllerRoot, controllerHumanoid
    )

    local lookAt = Vector3.new(predictedCenter.X, desired.Y, predictedCenter.Z)
    if (desired - lookAt).Magnitude < 0.05 then
        lookAt = desired + targetRoot.CFrame.LookVector
    end
    local destination = CFrame.lookAt(desired, lookAt)
    myRoot.AssemblyLinearVelocity = Vector3.zero
    myRoot.AssemblyAngularVelocity = Vector3.zero
    myRoot.CFrame = destination
    orbitLastSafeCFrame = destination
end

stopOrbit = function(silent)
    walkFX:pause()
    orbitNeedsAnchor = false
    orbitEnabled = false
    orbitMode = "controller"
    currentMobHumanoid = nil
    zoneExitAt = nil
    -- Nao apagar raio configurado: .140 continua valido apos .1stop/.tp.
    orbitLastSafeCFrame = nil
    nextTargetSearch = 0
    releaseCharacterNoCollision()
    stopKeys(true) -- .1stop tambem interrompe .keys; conserva configuracao
    if orbitConnection then
        orbitConnection:Disconnect()
        orbitConnection = nil
    end
    if not silent then
        print("[Kuro V8] .1stop: orbit, busca de mobs e teclas desativados.")
    end
end

local function startOrbit(mode)
    if not alive then return end
    if mode ~= "mobs" and mode ~= "zone" then mode = "controller" end
    -- Reset de todos os loops antigos. Sem isso, ao trocar .x <-> .x1,
    -- keysActive podia permanecer true com os workers ja encerrados,
    -- impedindo .keys click,q de reiniciar corretamente.
    stopKeys(true)
    local attacking = (mode == "mobs" or mode == "zone")
    zoneExitAt = nil
    if not attacking then
        currentMobHumanoid = nil
        syncAttackKeys(false)
    else
        nextTargetSearch = 0 -- .x/.x1 procura imediatamente
        currentMobHumanoid = nil
    end
    local startingFromOff = not orbitEnabled
    local myRoot = getLivingRoot(localPlayer)
    local controllerRoot = getLivingRoot(getController())
    -- .x1 sozinho liga o MESMO orbit inicial de .1.
    -- Valores de orbitSpeed/orbitControllerRadius foram restaurados ANTES
    -- de conectar RunService e nunca sao redefinidos nesta funcao.
    if startingFromOff then
        orbitNeedsAnchor = true
        prepareControllerOrbit(myRoot, controllerRoot)
    end
    orbitEnabled = true
    orbitMode = mode
    walkFX:sync(localPlayer.Character, not (mountSlot or spin.pending or spin.active))
    if not orbitConnection then
        -- Heartbeat e executado apos a simulacao fisica. Isso evita uma
        -- etapa extra de atraso antes de reposicionar o personagem.
        orbitConnection = RunService.Heartbeat:Connect(function(dt)
            local ok, err = pcall(orbitStep, 0, dt)
            if not ok and os.clock() - orbitErrorAt > 3 then
                orbitErrorAt = os.clock()
                warn("[Kuro V8] Orbit: erro recuperavel:", err)
            end
        end)
    end
    if mode == "mobs" then
        print("[Kuro V8] .x: mob mais proximo; raio = distancia controlador ate o mob.")
    elseif mode == "zone" then
        print("[Kuro V13] .x1: velocidade=" .. tostring(orbitSpeed)
            .. " graus/s; raio controlador/area=" .. tostring(orbitControllerRadius or "a medir")
            .. " studs; distancia mob=" .. tostring(zoneTargetRadius or "dinamica")
            .. "; alvo mantido ate 5s fora da area.")
    else
        print("[Kuro V13] Orbit no controlador: velocidade " .. tostring(orbitSpeed)
            .. " graus/s; raio " .. tostring(orbitControllerRadius or "aguardando")
            .. " studs. Use .1stop para desligar.")
    end
    saveSettings()
end

-- Simulacao de teclas/cliques ------------------------------------------
local function getVIM()
    local ok, vim = pcall(function()
        return game:GetService("VirtualInputManager")
    end)
    return ok and vim or nil
end

local function sendKey(code, token)
    local vim = getVIM()
    if vim then
        local down = pcall(function() vim:SendKeyEvent(true, code, false, game) end)
        if down then
            task.wait(0.022)
            pcall(function() vim:SendKeyEvent(false, code, false, game) end)
            return true
        end
    end
    -- Alternativa comum em executores; nao e uma API nativa do Roblox.
    if type(keypress) == "function" and type(keyrelease) == "function" then
        local virtualCode = nil
        if token:match("^[a-z]$") then
            virtualCode = string.byte(token:upper())
        elseif token:match("^%d$") then
            virtualCode = string.byte(token)
        elseif token == "space" then
            virtualCode = 0x20
        elseif token == "enter" then
            virtualCode = 0x0D
        end
        if virtualCode then
            local down = pcall(keypress, virtualCode)
            if down then
                task.wait(0.022)
                pcall(keyrelease, virtualCode)
                return true
            end
        end
    end
    return false
end

local function activateEquippedTool()
    local character = localPlayer.Character
    if not character then return false end
    local tool = character:FindFirstChildOfClass("Tool")
    if not tool or not tool.Enabled then return false end
    local ok = pcall(function()
        tool:Activate()
        task.wait(0.018)
        tool:Deactivate()
    end)
    return ok
end

-- Envia mouse virtual na metade da tela + aciona a ferramenta equipada.
-- Isso funciona com jogos baseados em Tool.Activated mesmo no celular, quando
-- um clique injetado pelo executor e ignorado. Teclas continuam em loops separados.
local function sendClick()
    local camera = Workspace.CurrentCamera
    if not camera then return activateEquippedTool() end
    local viewport = camera.ViewportSize
    local x, y = math.floor(viewport.X / 2), math.floor(viewport.Y / 2)
    local mouseSent = false

    -- APIs especificas de executor, quando expostas.
    if type(mousemoveabs) == "function" then
        pcall(mousemoveabs, x, y)
    elseif type(mousemoverel) == "function" then
        local ok, cursor = pcall(function()
            return game:GetService("UserInputService"):GetMouseLocation()
        end)
        if ok and cursor then pcall(mousemoverel, x - cursor.X, y - cursor.Y) end
    end
    if type(mouse1click) == "function" then
        mouseSent = pcall(mouse1click)
    elseif type(mouse1press) == "function" and type(mouse1release) == "function" then
        local down = pcall(mouse1press)
        if down then
            task.wait(0.018)
            mouseSent = pcall(mouse1release)
        end
    else
        local vim = getVIM()
        if vim then
            local down = pcall(function()
                vim:SendMouseButtonEvent(x, y, 0, true, game, 0)
            end)
            if down then
                task.wait(0.018)
                mouseSent = pcall(function()
                    vim:SendMouseButtonEvent(x, y, 0, false, game, 0)
                end)
            end
        end
        if not mouseSent then
            local ok, user = pcall(function() return game:GetService("VirtualUser") end)
            if ok and user then
                local down = pcall(function()
                    user:CaptureController()
                    user:Button1Down(Vector2.new(x, y), camera.CFrame)
                end)
                if down then
                    task.wait(0.018)
                    mouseSent = pcall(function()
                        user:Button1Up(Vector2.new(x, y), camera.CFrame)
                    end)
                end
            end
        end
    end

    -- Chamar Tool:Activate() mesmo se um metodo virtual retornou sucesso:
    -- em alguns executores o input e enviado mas nao aciona Tools.
    local toolSent = activateEquippedTool()
    return mouseSent or toolSent
end

-- V32: ativa o item de montaria diretamente com Tool:Activate().
-- NAO usa mouse virtual, nem reparenta Tools, nem chama Humanoid:EquipTool.
-- Aguarda o slot equipar uma Tool e evita ativar a arma anterior caso
-- o input do slot seja ignorado pelo inventario personalizado.
local function currentlyEquippedTool(character)
    if not character then return nil end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then return child end
    end
    return nil
end

local function looksLikeMountTool(tool)
    if not tool then return false end
    local name = tool.Name:lower()
    return name:find("flute", 1, true) ~= nil
        or name:find("mount", 1, true) ~= nil
        or name:find("whistle", 1, true) ~= nil
end

local function waitForMountTool(character, previousTool, stillValid, timeout)
    local untilTime = os.clock() + (timeout or 1.2) -- resposta rapida, com limite curto
    repeat
        if not stillValid() then return nil end
        local tool = currentlyEquippedTool(character)
        -- Se o item mudou depois de apertar a hotbar, ou tem nome de montaria,
        -- podemos ativa-lo sem clicar. Se for a MESMA arma de antes, nao ativa.
        -- Nao confundir troca de arma comum com flauta no Pilgrammed.
        if tool and tool.Enabled and looksLikeMountTool(tool) then
            return tool
        end
        task.wait(0.06)
    until os.clock() >= untilTime
    return nil
end

-- V34: formacao em X vista de cima, como no desenho do usuario.
--                       1      2
--                          C
--                       3      4
-- C = controlador; cada numero e um jogador virado na diagonal PARA FORA.
-- A ordenacao por UserId garante que todos os clientes obtenham a mesma vaga
-- para os mesmos Players. Quando houver mais de quatro seguidores, abre
-- aneis adicionais, preservando as diagonais e a separacao.
local MOUNT_X_DISTANCE = 6.5 -- distancia em cada eixo local do controlador (studs)
local MOUNT_X_RING_SPACING = 9 -- distancia extra por anel quando ha mais de 4
local MOUNT_STABLE_SECONDS = 0.09 -- TESTE: organizacao rapida sem exigir convergencia de ping
local MOUNT_CLEARANCE = 5.2 -- distancia minima de outros personagens no chao
local MOUNT_POSITION_TOLERANCE = 5.0 -- permite oscilacao causada por ping
local MOUNT_TURN_SPACING = 0.045 -- TESTE: pequena defasagem sem fila lenta
-- mountFormation e fixado no INICIO do comando: nao muda durante a sequencia.

local MOUNT_X_DIRECTIONS = {
    {side = -1, front =  1}, -- superior esquerda, olhando para superior esquerda
    {side =  1, front =  1}, -- superior direita, olhando para superior direita
    {side = -1, front = -1}, -- inferior esquerda, olhando para inferior esquerda
    {side =  1, front = -1}, -- inferior direita, olhando para inferior direita
}

local function calculateMountFormation(controllerPlayer)
    local participants = {}
    for _, user in ipairs(Players:GetPlayers()) do
        if user ~= controllerPlayer then
            table.insert(participants, user)
        end
    end
    table.sort(participants, function(a, b)
        return a.UserId < b.UserId
    end)

    local position = 1
    for index, user in ipairs(participants) do
        if user == localPlayer then
            position = index
            break
        end
    end
    local directionIndex = ((position - 1) % 4) + 1
    local ring = math.floor((position - 1) / 4)
    local direction = MOUNT_X_DIRECTIONS[directionIndex]
    local distance = MOUNT_X_DISTANCE + ring * MOUNT_X_RING_SPACING
    -- A ancora e obtida UMA vez quando o comando chega, impedindo que
    -- a fila persiga um controlador que andou durante o preparo do mount.
    local controllerRoot = getLivingRoot(controllerPlayer)
    local anchorCF = controllerRoot and controllerRoot.CFrame or nil

    return {
        anchorCF = anchorCF,
        position = position,
        directionIndex = directionIndex,
        ring = ring,
        side = direction.side * distance,
        front = direction.front * distance,
    }
end

-- Cada personagem fica na diagonal da sua vaga e olha PARA FORA do centro.
-- A altura e ajustada ao solo, ignorando jogadores no raycast.
local function positionForMount(character)
    local myRoot, myHumanoid = getLivingRoot(localPlayer)
    local controllerPlayer = getController()
    local controllerRoot, controllerHumanoid, controllerCharacter = getLivingRoot(controllerPlayer)
    if not myRoot or not myHumanoid or not controllerRoot or not controllerHumanoid
        or localPlayer.Character ~= character then
        return false
    end

    local formation = mountFormation or calculateMountFormation(controllerPlayer)
    local originCF = formation.anchorCF or controllerRoot.CFrame
    local look = originCF.LookVector
    local forward = Vector3.new(look.X, 0, look.Z)
    if forward.Magnitude < 0.0001 then forward = Vector3.new(0, 0, -1) end
    forward = forward.Unit
    local right = Vector3.new(-forward.Z, 0, forward.X)

    local offset = forward * formation.front + right * formation.side
    local horizontal = originCF.Position + offset
    local outward = Vector3.new(offset.X, 0, offset.Z)
    if outward.Magnitude < 0.001 then outward = forward end
    outward = outward.Unit

    local footOffset = myHumanoid.HipHeight + myRoot.Size.Y * 0.5
    local controllerFoot = originCF.Position.Y
        - (controllerHumanoid.HipHeight + controllerRoot.Size.Y * 0.5)
    local desiredY = controllerFoot + footOffset

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local excluded = {character, controllerCharacter}
    for _, player in ipairs(Players:GetPlayers()) do
        local otherCharacter = player.Character
        if otherCharacter and otherCharacter ~= character
            and otherCharacter ~= controllerCharacter then
            table.insert(excluded, otherCharacter)
        end
    end
    rayParams.FilterDescendantsInstances = excluded
    local result = Workspace:Raycast(
        Vector3.new(horizontal.X, originCF.Position.Y + 14, horizontal.Z),
        Vector3.new(0, -100, 0), rayParams
    )
    if result and result.Normal.Y > 0.25 then
        desiredY = result.Position.Y + footOffset
    end

    local pos = Vector3.new(horizontal.X, desiredY, horizontal.Z)
    local positionErrorBeforeMove = (myRoot.Position - pos).Magnitude
    local facingOutward = CFrame.lookAt(pos, pos + outward)
    local moved = pcall(function()
        if mountSavedHumanoid ~= myHumanoid then
            if mountSavedHumanoid and mountSavedAutoRotate ~= nil then
                pcall(function() mountSavedHumanoid.AutoRotate = mountSavedAutoRotate end)
            end
            mountSavedHumanoid = myHumanoid
            mountSavedAutoRotate = myHumanoid.AutoRotate
        end
        myHumanoid.AutoRotate = false
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
        myRoot.CFrame = facingOutward
    end)
    return moved, positionErrorBeforeMove
end

-- Verifica se ninguem esta sobreposto na vaga. O controlador fica excluido,
-- pois os mountadores devem posicionar-se nas proximidades dele.
local function mountSlotIsClear()
    local myRoot = getLivingRoot(localPlayer)
    if not myRoot then return false end
    local controllerPlayer = getController()
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= localPlayer and other ~= controllerPlayer then
            local otherRoot = getLivingRoot(other)
            if otherRoot then
                local delta = otherRoot.Position - myRoot.Position
                local horizontal = Vector3.new(delta.X, 0, delta.Z).Magnitude
                if horizontal < MOUNT_CLEARANCE and math.abs(delta.Y) < 4.5 then
                    return false
                end
            end
        end
    end
    return true
end

-- So libera o uso da montaria depois de passar o tempo minimo alinhado
-- na vaga e sem outros jogadores por cima. Nenhuma repeticao de ativacao.
local function waitUntilMountReady(character, stillValid, stableSeconds, maxWait)
    -- V36: a V35 exigia que o erro ANTES da correcao de posicao fosse pequeno.
    -- Com lag, o servidor pode corrigir a posicao continuamente mesmo quando
    -- o jogador ja aparece na vaga. Isso bloqueava a tecla do mount para 3/4.
    -- Agora a estabilizacao eh uma pausa fixa COM A POSE ATIVA, sem usar o
    -- erro de rede como motivo para cancelar o comando.
    local started = os.clock()
    local placedOnce = false
    while stillValid() and os.clock() - started < maxWait do
        local ok, placed = pcall(positionForMount, character)
        if ok and placed then placedOnce = true end
        if placedOnce and os.clock() - started >= stableSeconds then
            return true
        end
        task.wait(0.075)
    end
    return false
end

-- Detecao conservadora: so considera MONTADO quando ha estado observavel.
-- Nunca usar a ultima chamada de Activate como confirmacao de summon.
local function isPhysicallyMounted(humanoid)
    if not humanoid or not humanoid.Parent then return false end
    if humanoid.SeatPart ~= nil or humanoid.Sit then return true end
    local ok, state = pcall(function() return humanoid:GetState() end)
    return ok and state == Enum.HumanoidStateType.Seated
end

-- Chama exatamente 1 vez. Tool:Deactivate apenas encerra o estado do botao,
-- nao conta como uma segunda invocacao da flauta.
local function activateMountOnce(tool)
    if not tool or not tool.Parent or not tool.Enabled then return false end
    local ok, err = pcall(function()
        tool:Activate()
        task.wait(0.12)
        if tool.Parent then tool:Deactivate() end
    end)
    if not ok then warn("[Kuro V38] Falha Tool:Activate: " .. tostring(err)) end
    return ok
end

-- Se a flauta continuar equipada, o spam de click/Q deve continuar pausado:
-- do contrario ele pode desmontar a montaria imediatamente.
local function waitWeaponAfterMount(character, valid, timeout)
    local deadline = os.clock() + timeout
    repeat
        if not valid() then return false end
        local tool = currentlyEquippedTool(character)
        if tool and not looksLikeMountTool(tool) then
            mountAttackGuard = false
            return true
        end
        task.wait(0.06)
    until os.clock() >= deadline
    return false
end

-- V39 TESTE: Detecta sucesso REAL somente se o Roblox expuser estado sentado.
-- Uma Tool:Activate() bem-sucedida NAO garante summon do servidor.
-- Para mounts customizadas, "sem confirmacao" nao significa necessariamente falha.
local function observeMountAfterActivation(humanoid, valid, seconds)
    -- Escuta eventos de assento e tambem verifica periodicamente a propriedade,
    -- pois o evento pode ter acontecido ANTES desta funcao comecar.
    local seen = isPhysicallyMounted(humanoid)
    local seatedEvent = humanoid.Seated:Connect(function(active)
        if active then seen = true end
    end)
    local seatChanged = humanoid:GetPropertyChangedSignal("SeatPart"):Connect(function()
        if isPhysicallyMounted(humanoid) then seen = true end
    end)
    local deadline = os.clock() + seconds
    while valid() and not seen and os.clock() < deadline do
        if isPhysicallyMounted(humanoid) then seen = true break end
        task.wait(0.045)
    end
    seatedEvent:Disconnect()
    seatChanged:Disconnect()
    return seen or (valid() and isPhysicallyMounted(humanoid))
end

-- V40 TESTE: reaproveita a formacao da V39. Primeira ordem -> 1 ativacao.
-- Ordem seguinte: se o estado parece ativo, ativa uma vez para DESMONTAR,
-- aguarda o cooldown e ativa mais uma vez para INVOCAR. Nenhum loop cego.
-- Se Pilgrammed nao expuser SeatPart/Sit, a flag e apenas uma estimativa
-- baseada na ultima ativacao. Isso explica por que ainda pode exigir ajuste.
local MOUNT_TOGGLE_COOLDOWN = 2.10  -- usuario observou 2 segundos ate o proximo toggle
local MOUNT_DISMOUNT_SETTLE = 0.20

-- V44: evidencia positiva do modelo do jogador, quando esse nome existe.
-- Sem modelo identificavel, preserva a logica da V40 sem ativacoes extras.
local function mountLikelyActive(character, humanoid)
    if mountStateCharacter ~= character then
        mountStateCharacter = character
        mountAssumedActive = false
        mountSeatWasObserved = false
    end
    -- Nao presumir que a ultima ativacao realmente criou uma montaria.
    -- O Pilgrammed mostrou a instancia <UserId>_Mount em Workspace.Mounts.
    local folder = Workspace:FindFirstChild("Mounts")
    local own = folder and folder:FindFirstChild(tostring(localPlayer.UserId) .. "_Mount")
    if own and own:IsA("Model") then
        mountAssumedActive = true
        return true
    end
    if isPhysicallyMounted(humanoid) then
        mountSeatWasObserved = true
        mountAssumedActive = true
        return true
    end
    mountAssumedActive = false
    mountSeatWasObserved = false
    return false
end

local function waitMountCooldown(valid)
    while valid() do
        local remaining = MOUNT_TOGGLE_COOLDOWN - (os.clock() - mountLastPressAt)
        if remaining <= 0 then return true end
        task.wait(math.min(0.06, remaining))
    end
    return false
end

-- V46: Spin experimental. Nao altera a rotina normal do .mount.
-- Procura primeiro o VehicleSeat da montaria especifica do jogador,
-- confirmada em Workspace.Mounts/<UserId>_Mount. Nao usa banco alheio.
do
    local function ownMountModel()
        local folder = Workspace:FindFirstChild("Mounts")
        return folder and folder:FindFirstChild(tostring(localPlayer.UserId) .. "_Mount")
    end
    local function seatPrompt(seat)
        local model = ownMountModel()
        if not model then return nil end
        local found, best = nil, -math.huge
        for _, obj in ipairs(model:GetDescendants()) do
            if obj:IsA("ProximityPrompt") and obj.Enabled then
                local part = obj.Parent
                if part and part:IsA("Attachment") then part = part.Parent end
                local position = part and part:IsA("BasePart") and part.Position or nil
                if position then
                    local distance = (position - seat.Position).Magnitude
                    if distance < 10 then
                        local label = (obj.ActionText .. " " .. obj.ObjectText .. " " .. obj.Name):lower()
                        local score = -distance
                        if label:find("drive", 1, true) or label:find("dirig", 1, true)
                            or label:find("pilot", 1, true) then score += 30 end
                        if label:find("passenger", 1, true) or label:find("passageir", 1, true) then
                            score -= 100
                        end
                        if score > best then found, best = obj, score end
                    end
                end
            end
        end
        return found
    end
    local function driverSeat(model)
        if not model then return nil end
        local oneSeat, n = nil, 0
        for _, obj in ipairs(model:GetDescendants()) do
            if obj:IsA("VehicleSeat") then return obj end
            if obj:IsA("Seat") then n += 1; oneSeat = obj end
        end
        -- Nao escolher passageiros em montarias com dois assentos comuns.
        return n == 1 and oneSeat or nil
    end
    function spin:stop(why)
        self.generation += 1
        self.pending, self.active = false, false
        if self.connection then self.connection:Disconnect(); self.connection = nil end
        if self.constraint then pcall(function() self.constraint:Destroy() end); self.constraint = nil end
        if self.attachment then pcall(function() self.attachment:Destroy() end); self.attachment = nil end
        if self.seat and self.seat.Parent then
            pcall(function() self.seat.AssemblyAngularVelocity = Vector3.zero end)
        end
        self.seat, self.mountRequest = nil, nil
        if why then self.lastStatus = why end
    end
    function spin:setSpeed(value)
        if type(value) ~= "number" or value ~= value or value <= 0 or value == math.huge then
            return false
        end
        self.speed = value
        if self.active and self.constraint and self.constraint.Parent then
            self.constraint.AngularVelocity = Vector3.new(0, value, 0)
            self.lastStatus = "girando com " .. tostring(value) .. " rad/s"
        elseif self.pending then
            self.lastStatus = "esperando assento (velocidade " .. tostring(value) .. " rad/s)"
        else
            self.lastStatus = "velocidade guardada; use .spin para iniciar"
        end
        return true
    end
    function spin:status()
        local phase = self.active and "ATIVO" or (self.pending and "AGUARDANDO" or "DESLIGADO")
        return "SPIN " .. phase .. " | velocidade " .. tostring(self.speed)
            .. " rad/s | " .. self.lastStatus
    end
    function spin:begin()
        self:stop()
        self.pending = true
        self.lastStatus = "esperando invocar montaria"
    end
    function spin:startAfterSummon(request, character)
        local token = self.generation
        self.mountRequest = request
        task.spawn(function()
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local function valid()
                return alive and spin.pending and spin.generation == token
                    and serial == request and localPlayer.Character == character
                    and humanoid and humanoid.Health > 0 and humanoid.Parent == character
            end
            local deadline = os.clock() + 4.5
            local model, seat
            while valid() and os.clock() < deadline do
                model = ownMountModel()
                seat = driverSeat(model)
                if seat then break end
                task.wait(0.09)
            end
            if not valid() then return end
            if not seat then
                spin:stop("nao encontrou VehicleSeat da propria montaria")
                return
            end
            if seat.Occupant and seat.Occupant ~= humanoid then
                spin:stop("assento de motorista ocupado")
                return
            end
            spin.lastStatus = "tentando sentar no assento de motorista"
            local prompt = seatPrompt(seat)
            local root = character:FindFirstChild("HumanoidRootPart")
            if root and humanoid.SeatPart ~= seat and seat.Occupant ~= humanoid then
                local offset = root.Position - seat.Position
                local dir = Vector3.new(offset.X, 0, offset.Z)
                if dir.Magnitude < 0.1 then
                    dir = Vector3.new(seat.CFrame.RightVector.X, 0, seat.CFrame.RightVector.Z)
                end
                if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
                local near = seat.Position + dir.Unit * 2.0
                    + Vector3.new(0, humanoid.HipHeight + root.Size.Y * 0.5, 0)
                pcall(function() root.CFrame = CFrame.lookAt(near, seat.Position) end)
            end
            task.wait(0.10)
            for attempt = 1, 2 do
                if not valid() then return end
                if humanoid.SeatPart == seat or seat.Occupant == humanoid then break end
                local triggered = false
                if prompt and prompt.Enabled then
                    if type(fireproximityprompt) == "function" then
                        triggered = pcall(fireproximityprompt, prompt)
                    end
                    if not triggered then
                        triggered = pcall(function()
                            prompt:InputHoldBegin()
                            task.wait(math.max(0.08, math.min(0.7, prompt.HoldDuration + 0.08)))
                            prompt:InputHoldEnd()
                        end)
                    end
                end
                if not triggered and prompt then
                    local code = prompt.KeyboardKeyCode
                    if code ~= Enum.KeyCode.Unknown then
                        triggered = sendKey(code, "e")
                    end
                end
                -- Fallback final: a segunda tentativa tenta Seat:Sit mesmo
                -- se o ProximityPrompt foi enviado, mas nao sentou.
                if not triggered or attempt == 2 then
                    pcall(function() seat:Sit(humanoid) end)
                end
                local untilTime = os.clock() + 0.85
                while valid() and os.clock() < untilTime do
                    if humanoid.SeatPart == seat or seat.Occupant == humanoid then break end
                    task.wait(0.045)
                end
                if humanoid.SeatPart == seat or seat.Occupant == humanoid then break end
            end
            if not valid() then return end
            if humanoid.SeatPart ~= seat and seat.Occupant ~= humanoid then
                spin:stop("nao conseguiu sentar no motorista")
                return
            end
            -- Aplica torque apenas enquanto o bot esta no assento confirmado.
            local attachment = Instance.new("Attachment")
            attachment.Name = "KuroV46SpinAttachment"
            attachment.Parent = seat
            local angular = Instance.new("AngularVelocity")
            angular.Name = "KuroV46SpinAngular"
            angular.Attachment0 = attachment
            angular.RelativeTo = Enum.ActuatorRelativeTo.World
            angular.AngularVelocity = Vector3.new(0, spin.speed, 0)
            angular.MaxTorque = 1e9
            angular.Parent = seat
            if not valid() then
                angular:Destroy(); attachment:Destroy()
                return
            end
            spin.attachment, spin.constraint, spin.seat = attachment, angular, seat
            spin.pending, spin.active = false, true
            spin.lastStatus = "motorista confirmado: girando"
            local lostAt = nil
            spin.connection = RunService.Heartbeat:Connect(function()
                if not alive or localPlayer.Character ~= character or not seat.Parent or humanoid.Health <= 0 then
                    spin:stop("personagem ou montaria indisponivel")
                    return
                end
                if humanoid.SeatPart ~= seat and seat.Occupant ~= humanoid then
                    lostAt = lostAt or os.clock()
                    if os.clock() - lostAt > 0.65 then
                        spin:stop("saiu do assento")
                    end
                else
                    lostAt = nil
                end
            end)
        end)
    end
end

performMountSequence = function(slot, request, character)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local function valid()
        return alive and serial == request
            and localPlayer.Character == character
            and humanoid and humanoid.Parent == character and humanoid.Health > 0
            and mountSlot == slot
    end
    local function guardAgainstFluteSpam()
        local tool = currentlyEquippedTool(character)
        mountAttackGuard = tool ~= nil and looksLikeMountTool(tool)
    end
    -- Nome confirmado pelo log real do Pilgrammed (Rat Flute).
    -- Cada cliente observa somente o seu proprio <UserId>_Mount.
    local function ownMount()
        local folder = Workspace:FindFirstChild("Mounts")
        local model = folder and folder:FindFirstChild(tostring(localPlayer.UserId) .. "_Mount")
        return model and model:IsA("Model") and model or nil
    end
    local function awaitOwnMount(wantPresent, seconds)
        local deadline = os.clock() + seconds
        while valid() and os.clock() < deadline do
            if (ownMount() ~= nil) == wantPresent then return true end
            task.wait(0.05)
        end
        return valid() and ((ownMount() ~= nil) == wantPresent)
    end
    local function getFlute()
        local current = currentlyEquippedTool(character)
        if current and current.Enabled and looksLikeMountTool(current) then
            return current
        end
        setMountResult("equipando flauta do slot " .. tostring(slot), slot)
        if not emitHotbarKey(slot) then
            setMountResult("ERRO: tecla do slot nao foi enviada", slot)
            return nil
        end
        local flute = waitForMountTool(character, current, valid, 1.50)
        if not valid() then return nil end
        if not flute or flute.Parent ~= character or not flute.Enabled then
            setMountResult("ERRO: flauta nao equipou no slot " .. tostring(slot), slot)
            task.spawn(function()
                sendPublicChatLine("mount: " .. localPlayer.Name .. " nao equipou a flauta " .. tostring(slot))
            end)
            return nil
        end
        return flute
    end
    local function pressFlute(flute)
        if not waitMountCooldown(valid) then return false end
        -- Aguarda a Tool sair do cooldown local sem disparar varias vezes.
        local deadline = os.clock() + 0.80
        while valid() and flute and flute.Parent == character
            and not flute.Enabled and os.clock() < deadline do
            task.wait(0.05)
        end
        if not valid() or not flute or flute.Parent ~= character or not flute.Enabled then
            return false
        end
        if not activateMountOnce(flute) then
            setMountResult("ERRO: Tool:Activate falhou", slot)
            return false
        end
        mountLastPressAt = os.clock()
        return true
    end
    local function holdFormationUntilNear()
        -- Corrige a primeira falha observada: usar a flauta ANTES de chegar
        -- ao controlador. Primeiro fixa a formacao, depois libera e confere.
        local ok, moved = pcall(positionForMount, character)
        if not ok or not moved then return false end
        mountPoseConnection = RunService.Heartbeat:Connect(function()
            if not valid() then
                releaseMountPose()
                return
            end
            local positioned, success = pcall(positionForMount, character)
            if not positioned or not success then releaseMountPose() end
        end)
        local slotIndex = mountFormation and mountFormation.position or 1
        task.wait(0.32 + math.min((slotIndex - 1) * 0.045, 0.14))
        local rootBefore = getLivingRoot(localPlayer)
        local placedPos = rootBefore and rootBefore.Position
        releaseMountPose()
        -- Pequeno tempo de replicacao: o personagem ja esta na vaga antes
        -- de solicitar a invocacao no servidor.
        task.wait(0.18)
        if not valid() then return false end
        local rootAfter = getLivingRoot(localPlayer)
        local ctrlRoot = getLivingRoot(getController())
        if not rootAfter or not ctrlRoot then return false end
        local displacement = placedPos and (rootAfter.Position - placedPos).Magnitude or math.huge
        local controllerDistance = (rootAfter.Position - ctrlRoot.Position).Magnitude
        if controllerDistance <= 27 and displacement <= 8 then
            return true
        end
        -- Se o servidor corrigiu o teleporte antes do summon, tentar
        -- reposicionar (sem ativar a flauta enquanto estiver longe).
        setMountResult("aguardando chegada ao controlador antes de invocar", slot)
        for _ = 1, 3 do
            if not valid() then return false end
            local corrected, placed = pcall(positionForMount, character)
            task.wait(0.22)
            local checkRoot = getLivingRoot(localPlayer)
            local checkCenter = getLivingRoot(getController())
            releaseMountPose()
            if corrected and placed and checkRoot and checkCenter
                and (checkRoot.Position - checkCenter.Position).Magnitude <= 27 then
                return true
            end
        end
        setMountResult("FALHA: nao chegou perto do controlador; nao ativar flauta", slot)
        return false
    end

    local ok, err = pcall(function()
        if not valid() then return end
        mountAttackGuard = true -- pausa .keys click durante TODA a sequencia
        local hadModel = ownMount() ~= nil
        local hadSeat = isPhysicallyMounted(humanoid)
        local wasMounted = hadModel or hadSeat
        if wasMounted then
            local fluteToDismount = getFlute()
            if not fluteToDismount or not valid() then return end
            setMountResult("montaria existente: desmontando primeiro", slot)
            if not pressFlute(fluteToDismount) then return end
            mountAssumedActive = false
            mountSeatWasObserved = false
            if hadModel then
                if not awaitOwnMount(false, 2.20) then
                    setMountResult("montaria antiga ainda existe: NAO repetir ativacao", slot)
                    return
                end
            else
                task.wait(0.28)
            end
            local unseatDeadline = os.clock() + 0.85
            while valid() and isPhysicallyMounted(humanoid)
                and os.clock() < unseatDeadline do
                task.wait(0.05)
            end
            if not valid() then return end
        end

        setMountResult("chegando na formacao X ANTES de invocar", slot)
        if not holdFormationUntilNear() then return end
        if not valid() then return end
        local flute = getFlute()
        if not flute or not valid() then return end

        -- Nunca invocar se o modelo ja apareceu enquanto se posicionava.
        local confirmed = ownMount() ~= nil
        if not confirmed then
            setMountResult(wasMounted and "reinvocando apos desmontar"
                or "primeira invocacao (uma ativacao)", slot)
            if not pressFlute(flute) then return end
            confirmed = awaitOwnMount(true, 2.20)
        end

        -- Se nao surgiu modelo nem assento apos o tempo de replicacao,
        -- permite NO MAXIMO uma nova tentativa; nunca ativar se ja surgiu.
        if not confirmed and not isPhysicallyMounted(humanoid) and valid() then
            if not waitMountCooldown(valid) then return end
            if ownMount() then
                confirmed = true
            else
                setMountResult("sem montaria confirmada: uma tentativa extra", slot)
                -- Revalidar chegada para nao repetir a flauta longe do centro.
                if not holdFormationUntilNear() then return end
                if not valid() then return end
                if ownMount() then
                    confirmed = true
                else
                    flute = getFlute()
                    if not flute or not valid() then return end
                    if not pressFlute(flute) then return end
                    confirmed = awaitOwnMount(true, 2.20)
                end
            end
        end

        local seated = isPhysicallyMounted(humanoid)
        mountStateCharacter = character
        mountSeatWasObserved = seated
        mountAssumedActive = confirmed or seated
        if not valid() then return end
        if spin.pending and spin.mountRequest == request then
            if confirmed then
                spin:startAfterSummon(request, character)
            elseif seated then
                spin:stop("assento detectado, mas modelo nao identificado")
            else
                spin:stop("mount nao confirmado; spin nao iniciado")
            end
        end
        if confirmed then
            setMountResult("CONFIRMADO em Workspace.Mounts: " .. tostring(localPlayer.UserId) .. "_Mount", slot)
        elseif seated then
            setMountResult("CONFIRMADO no assento; modelo nao encontrado", slot)
        else
            setMountResult("NAO CONFIRMADO: parou apos 2 tentativas, sem toggle extra", slot)
        end

        -- Volta para .key sem mexer nos slots do inventario diretamente.
        local elapsed = os.clock() - mountLastPressAt
        if elapsed < 1.0 then task.wait(1.0 - elapsed) end
        if not valid() then return end
        if lastSlot and keySelectionMode == "slot" and lastSlot ~= slot then
            local equipped = currentlyEquippedTool(character)
            if not equipped or looksLikeMountTool(equipped) then
                if emitHotbarKey(lastSlot) then
                    waitWeaponAfterMount(character, valid, 0.35)
                end
            end
        end
        guardAgainstFluteSpam()
    end)
    if not ok then
        setMountResult("ERRO na sequencia: " .. tostring(err), slot)
        warn("[Kuro V45] " .. tostring(err))
    end
    if serial == request and mountSlot == slot then
        mountSlot = nil
        releaseMountPose()
        if spin.pending and spin.mountRequest == request
            and spin.lastStatus == "esperando invocar montaria" then
            spin:stop("mount interrompido antes do spin")
        end
    end
    if alive and localPlayer.Character == character then
        guardAgainstFluteSpam()
    end
end

local function chooseMountSlot(slot, wantsSpin)
    if mountSlot ~= nil then
        setMountResult("EM ANDAMENTO: ignorando comando repetido", slot)
        return
    end
    local character = localPlayer.Character
    local root, humanoid = getLivingRoot(localPlayer)
    if not character or not root or not humanoid then
        setMountResult("ERRO: personagem nao disponivel", slot)
        return
    end
    if wantsSpin then
        spin:begin()
        stopKeys(true)
    else
        spin:stop("mount normal")
    end
    releaseMountPose()
    serial += 1
    local request = serial
    mountSlot = slot
    mountFormation = calculateMountFormation(getController())
    setMountResult(mountLikelyActive(character, humanoid)
        and "atualizando montaria: desmontar + reinvocar"
        or "primeira invocacao rapida", slot)
    if wantsSpin then spin.mountRequest = request end
    task.spawn(function()
        performMountSequence(slot, request, character)
    end)
end

-- V40+HUD: ponte direta para o botao do diagnostico.
-- Usa exatamente a mesma funcao de .mount9, sem inventar comando no chat.
mountButtonTrigger = function()
    if not alive then return false, "script encerrado" end
    if mountSlot ~= nil then return false, "mount anterior ainda em andamento" end
    local character = localPlayer.Character
    local root, hum = getLivingRoot(localPlayer)
    if not character or not root or not hum then
        return false, "personagem indisponivel"
    end
    chooseMountSlot(9)
    return true, "sequencia .mount iniciada"
end
if env then env.KuroKeyControllerMount9 = mountButtonTrigger end
_G.KuroKeyControllerMount9 = mountButtonTrigger

local aliases = {
    space = "Space", enter = "Return", returnkey = "Return",
    tab = "Tab", shift = "LeftShift", ctrl = "LeftControl",
    control = "LeftControl", alt = "LeftAlt", esc = "Escape",
    escape = "Escape", backspace = "Backspace"
}
local digitNames = {
    ["0"] = "Zero", ["1"] = "One", ["2"] = "Two", ["3"] = "Three",
    ["4"] = "Four", ["5"] = "Five", ["6"] = "Six", ["7"] = "Seven",
    ["8"] = "Eight", ["9"] = "Nine"
}

local function parseKeys(payload)
    local result = {}
    local seen = {}
    for token in payload:lower():gmatch("[^,%s%.;]+") do
        local code = nil
        if token == "click" then
            code = "click"
        else
            local enumName = aliases[token] or digitNames[token]
            if not enumName and token:match("^[a-z]$") then
                enumName = token:upper()
            end
            if enumName then
                local ok, value = pcall(function() return Enum.KeyCode[enumName] end)
                if ok and value then code = value end
            end
        end
        if code and not seen[token] then
            seen[token] = true
            table.insert(result, { token = token, code = code })
        elseif not code then
            warn("[Kuro V8] .keys: entrada ignorada: " .. token)
        end
    end
    return result
end

stopKeys = function(silent)
    keysActive = false
    keysWorkersRemaining = 0
    keysGeneration += 1 -- todos os loops antigos se encerram
    if not silent then
        print("[Kuro V8] Spam de teclas parado.")
    end
end

local function runConfiguredKeys()
    if keysActive or not alive or not orbitEnabled or
        (orbitMode ~= "mobs" and orbitMode ~= "zone") then return end
    if not mobRootOf(currentMobHumanoid) or #configuredKeys == 0 then return end

    keysActive = true
    keysErrorShown = false
    local generation = keysGeneration
    keysWorkersRemaining = #configuredKeys
    for _, entry in ipairs(configuredKeys) do
        task.spawn(function()
            local workerOK, workerError = pcall(function()
                while alive and keysActive and keysGeneration == generation
                    and orbitEnabled and (orbitMode == "mobs" or orbitMode == "zone")
                    and mobRootOf(currentMobHumanoid) and mountSlot == nil
                    and not mountAttackGuard do

                    local startedAt = os.clock()
                    local ok
                    if entry.code == "click" then
                        ok = sendClick()
                    else
                        ok = sendKey(entry.code, entry.token)
                    end
                    if not ok and not keysErrorShown then
                        keysErrorShown = true
                        warn("[Kuro V27] Delta/jogo pode nao aceitar input virtual neste dispositivo.")
                    end
                    local interval = rng:NextInteger(100, 150) / 1000
                    local remaining = interval - (os.clock() - startedAt)
                    if remaining > 0 then task.wait(remaining) else task.wait() end
                end
            end)
            if generation == keysGeneration then
                if not workerOK then
                    -- Se um worker quebrou, reiniciar TODOS juntos para
                    -- nao deixar somente Q funcionando e o click parado.
                    warn("[Kuro V27] Worker de .keys falhou; tentando recuperar: "
                        .. tostring(workerError))
                    keysRetryAfter = os.clock() + 1
                    stopKeys(true)
                else
                    keysWorkersRemaining = math.max(0, keysWorkersRemaining - 1)
                    if keysWorkersRemaining == 0 then keysActive = false end
                end
            end
        end)
    end
    print("[Kuro V8] .x: spam ativo (" .. #configuredKeys .. " entradas, 100-150ms cada).")
end

syncAttackKeys = function(hasNpc)
    if mountAttackGuard then
        local equipped = currentlyEquippedTool(localPlayer.Character)
        if equipped and not looksLikeMountTool(equipped) then
            mountAttackGuard = false
            print("[Kuro V38] Arma selecionada; .keys liberado.")
        end
    end
    local shouldRun = alive and not mountSlot and not spin.pending and not spin.active and not mountAttackGuard
        and orbitEnabled and (orbitMode == "mobs" or orbitMode == "zone")
        and hasNpc and #configuredKeys > 0 and mobRootOf(currentMobHumanoid) ~= nil
    if shouldRun then
        if os.clock() >= keysRetryAfter then runConfiguredKeys() end
    elseif keysActive then
        stopKeys(true)
    end
end

local function configureKeys(payload)
    local entries = parseKeys(payload)
    if #entries == 0 then
        warn("[Kuro V8] Use .keys f,w,a,1 ou .keys click,w.e.t.g")
        return
    end
    stopKeys(true)
    configuredKeys = entries
    print("[Kuro V27] .keys: " .. #entries .. " entradas salvas. .x/.x1 usam >=10 HP para adquirir e >0 HP para continuar.")
    saveSettings()
    if orbitEnabled and (orbitMode == "mobs" or orbitMode == "zone") then
        syncAttackKeys(mobRootOf(currentMobHumanoid) ~= nil)
    end
end

local function clearKeys()
    stopKeys(true)
    table.clear(configuredKeys)
    print("[Kuro V8] .keysstop: configuracao apagada e spam parado.")
    saveSettings()
end

-- Marcar mob orbitado como ignorado, tanto para .x quanto .x1.
-- Ao bloquear, interrompe imediatamente o ataque e libera o alvo atual.
local function blacklistCurrentMob()
    if (orbitMode ~= "mobs" and orbitMode ~= "zone") or not currentMobHumanoid then
        warn("[Kuro V14] .no: nenhum mob sendo orbitado. Use .x ou .x1 primeiro.")
        return
    end
    local humanoid = currentMobHumanoid
    local model = humanoid.Parent
    if not model or not model:IsA("Model") then
        warn("[Kuro V14] .no: o alvo ja desapareceu.")
        return
    end
    local id = npcBlacklistId(model, true)
    if not id then return end
    local fullName = ""
    pcall(function() fullName = model:GetFullName() end)
    blacklistEntries[id] = {name = model.Name, path = fullName}
    -- O loop do orbit vai tentar selecionar outro mob imediatamente.
    currentMobHumanoid = nil
    zoneExitAt = nil
    nextTargetSearch = 0
    syncAttackKeys(false)
    saveSettings()
    print("[Kuro V14] .no: " .. model.Name .. " adicionado a lista negra. "
        .. "Agora sera ignorado em .x e .x1.")
end

local function printBlacklist()
    local list = blacklistSnapshot()
    print("[Kuro V20] Lista negra (" .. #list .. " NPCs):")
    if #list == 0 then print("[Kuro V20] (vazia)") end
    for index, info in ipairs(list) do
        print("[Kuro V20] " .. index .. ". " .. info.name
            .. ((info.path ~= "") and (" | " .. info.path) or ""))
    end
    -- Resposta visivel para quem enviou .nolist pelo chat.
    task.spawn(function()
        if not alive then return end
        if not sendPublicChatLine("Lista negra: " .. tostring(#list) .. " mobs") then return end
        for index, info in ipairs(list) do
            if not alive then return end
            task.wait(1.6)
            if not sendPublicChatLine(tostring(index) .. ") " .. info.name:sub(1, 125)) then return end
        end
    end)
end

local function clearBlacklist()
    table.clear(blacklistEntries)
    nextTargetSearch = 0
    saveSettings()
    print("[Kuro V14] Lista negra limpa; mobs podem ser selecionados novamente.")
end

-- Restaura as preferencias originais depois que o convidado devolve
-- o controle. Nao liga orbit/spam automaticamente: .tp interrompe tudo.
local function applyMainPreferences()
    local prefs = mainPreferences
    if type(prefs) ~= "table" then return end
    if numberIsUsable(prefs.orbitSpeed) then orbitSpeed = prefs.orbitSpeed end
    if numberIsUsable(prefs.spinSpeed) then spin:setSpeed(prefs.spinSpeed) end
    orbitControllerRadius = numberIsUsable(prefs.orbitRadius)
        and prefs.orbitRadius or nil
    radiusExplicit = prefs.orbitRadiusExplicit == true
    if numberIsUsable(prefs.zoneTargetRadius) then
        zoneTargetRadius = prefs.zoneTargetRadius
    else
        zoneTargetRadius = nil
    end
    if type(prefs.orbitHeight) == "number" and prefs.orbitHeight == prefs.orbitHeight then
        orbitControllerHeight = prefs.orbitHeight
    end
    if prefs.predictionMode == "auto" or prefs.predictionMode == "manual"
        or prefs.predictionMode == "off" then
        predictionMode = prefs.predictionMode
    end
    if numberIsUsable(prefs.manualPredictionSeconds) then
        manualPredictionSeconds = prefs.manualPredictionSeconds
    end
    -- A preferencia mountSlot de versoes antigas e ignorada: mount e manual.
    mountSlot = nil
    local slot = tonumber(prefs.lastSlot)
    if slot and slot >= 1 and slot <= 10 and slot % 1 == 0
        and prefs.keySelectionMode == "slot" then
        lastSlot = slot
        keySelectionMode = "slot"
    else
        lastSlot = nil
        keySelectionMode = "none"
    end
    local keyTokens = {}
    if type(prefs.keys) == "table" then
        for _, token in ipairs(prefs.keys) do
            if type(token) == "string" then table.insert(keyTokens, token) end
        end
    end
    stopKeys(true)
    configuredKeys = parseKeys(table.concat(keyTokens, ","))
    table.clear(blacklistEntries)
    if type(prefs.blacklist) == "table" then
        for _, entry in ipairs(prefs.blacklist) do
            if type(entry) == "table" and type(entry.id) == "string" and entry.id ~= "" then
                blacklistEntries[entry.id] = {
                    name = type(entry.name) == "string" and entry.name or "NPC",
                    path = type(entry.path) == "string" and entry.path or "",
                }
            end
        end
    end
end

-- Carregar estado uma unica vez depois das funcoes de teclado estarem prontas.
local restoredActive = false
local restoredMode = "controller"
do
    local data, source = loadSettings()
    if type(data) == "table" then
        if data.predictionMode == "auto" or data.predictionMode == "manual"
            or data.predictionMode == "off" then
            predictionMode = data.predictionMode
        end
        if numberIsUsable(data.manualPredictionSeconds) then
            manualPredictionSeconds = data.manualPredictionSeconds
        end
        if numberIsUsable(data.orbitSpeed) then orbitSpeed = data.orbitSpeed end
        if numberIsUsable(data.spinSpeed) then spin:setSpeed(data.spinSpeed) end
        if type(data.savedAtMs) == "number" and data.savedAtMs > 0 then
            lastSavedAtMs = data.savedAtMs
        end
        if numberIsUsable(data.zoneTargetRadius) then zoneTargetRadius = data.zoneTargetRadius end
        radiusExplicit = (data.orbitRadiusExplicit == true)
        -- Restaurar tambem raio medido, nao somente o raio manual .1NUM.
        if numberIsUsable(data.orbitRadius) then
            orbitControllerRadius = data.orbitRadius
        end
        if type(data.orbitHeight) == "number" and data.orbitHeight == data.orbitHeight then
            orbitControllerHeight = data.orbitHeight
        end
        if type(data.orbitAngle) == "number" and data.orbitAngle == data.orbitAngle then
            orbitAngle = data.orbitAngle % 360
        end
        -- Ignora mountSlot salvo por V28: nunca repetir mount automaticamente.
        mountSlot = nil
        -- V22: preserva so o numero escolhido; ignora vinculacoes de armas antigas.
        local savedSlot = tonumber(data.lastSlot)
        if data.keySelectionMode ~= "none" and savedSlot
            and savedSlot >= 1 and savedSlot <= 10 and savedSlot % 1 == 0 then
            lastSlot = savedSlot
            keySelectionMode = "slot"
        end
        if type(data.blacklist) == "table" then
            for _, entry in pairs(data.blacklist) do
                if type(entry) == "table" and type(entry.id) == "string"
                    and entry.id ~= "" then
                    blacklistEntries[entry.id] = {
                        name = type(entry.name) == "string" and entry.name or "NPC",
                        path = type(entry.path) == "string" and entry.path or "",
                    }
                end
            end
        end
        if type(data.keys) == "table" then
            local tokens = {}
            for _, token in ipairs(data.keys) do
                if type(token) == "string" then table.insert(tokens, token) end
            end
            configuredKeys = parseKeys(table.concat(tokens, ","))
        end
        if type(data.delegatedUserId) == "number" and data.delegatedUserId > 0 then
            delegatedUserId = data.delegatedUserId
            delegatedName = type(data.delegatedName) == "string" and data.delegatedName or nil
            delegateBlocked = true -- regra: sempre bloqueado ao executar o script
            mainPreferences = type(data.mainPreferences) == "table"
                and data.mainPreferences or preferenceSnapshot()
        end
        restoredActive = data.orbitEnabled == true
        if data.orbitMode == "mobs" or data.orbitMode == "zone" then
            restoredMode = data.orbitMode
        end
        print("[Kuro V13] Restaurado de " .. tostring(source)
            .. ": velocidade=" .. tostring(orbitSpeed)
            .. "; raio=" .. tostring(orbitControllerRadius or "a medir")
            .. "; distancia .x1=" .. tostring(zoneTargetRadius or "dinamica")
            .. "; modo salvo=" .. tostring(restoredMode)
            .. "; lista negra=" .. tostring(#blacklistSnapshot()) .. ".")
    else
        if type(readfile) ~= "function" or type(writefile) ~= "function" then
            warn("[Kuro V8] Sem readfile/writefile: configuracoes so podem persistir na sessao atual, se getgenv existir.")
        end
    end
end

-- Funcao de resolucao do convidado: username exato, display name exato,
-- ou prefixo unico. Nao supoe que dois jogadores com nome igual sao o mesmo.
local function findPlayerByLabel(raw)
    local query = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
    if query == "" then return nil, "nome vazio" end
    local partial = nil
    for _, user in ipairs(Players:GetPlayers()) do
        if user.Name:lower() == query then return user end
    end
    for _, user in ipairs(Players:GetPlayers()) do
        if user.DisplayName:lower() == query then
            if partial and partial ~= user then return nil, "nome de exibicao ambiguo" end
            partial = user
        end
    end
    if partial then return partial end
    for _, user in ipairs(Players:GetPlayers()) do
        if user.Name:lower():sub(1, #query) == query then
            if partial and partial ~= user then return nil, "prefixo ambiguo" end
            partial = user
        end
    end
    return partial, partial and nil or "jogador nao encontrado"
end

local function teleportToPlayer(user)
    local targetRoot = getLivingRoot(user)
    local myRoot = getLivingRoot(localPlayer)
    if not targetRoot or not myRoot then return false end
    local ok = pcall(function()
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
        myRoot.CFrame = targetRoot.CFrame
    end)
    return ok
end

local function transferControlTo(rawName)
    local user, err = findPlayerByLabel(rawName)
    if not user then
        warn("[Kuro V24] give: " .. tostring(err))
        return
    end
    if user == localPlayer or user.Name:lower() == CONTROLLER_NAME then
        warn("[Kuro V24] give: escolha outro jogador, diferente do bot e do administrador.")
        return
    end
    if delegatedUserId and mainPreferences then
        applyMainPreferences() -- descarta mudancas temporarias do convidado anterior
    end
    mainPreferences = preferenceSnapshot()
    delegatedUserId = user.UserId
    delegatedName = user.Name
    delegateBlocked = true -- todo novo give volta ao bloqueio padrao
    orbitNeedsAnchor = orbitEnabled
    currentMobHumanoid = nil
    nextTargetSearch = 0
    syncAttackKeys(false)
    local ok = teleportToPlayer(user)
    saveSettings()
    local reply = "give: " .. user.Name .. " selecionado; BLOQUEADO. Use .unblock."
    print("[Kuro V24] " .. reply)
    if not ok then warn("[Kuro V24] Alvo sem personagem vivo; orbit aguardara respawn.") end
    task.spawn(function() sendPublicChatLine(reply) end)
end

local function endDelegation()
    if delegatedUserId then
        applyMainPreferences()
    end
    delegatedUserId = nil
    delegatedName = nil
    delegateBlocked = true
    mainPreferences = nil
    orbitNeedsAnchor = true
    currentMobHumanoid = nil
    nextTargetSearch = 0
end

-- .tp interrompe movimentos e tentativas de tecla EM ANDAMENTO.
-- A tecla configurada pelo .keyN pertence as preferencias e so .keyoff a limpa.
-- Assim, no proximo respawn o script aguarda 2s e tenta usar a mesma tecla.
local function stopActivitiesForTP()
    spin:stop("tp")
    mountSlot = nil
    releaseMountPose()
    stopOrbit(true)
    stopKeys(true)
    serial += 1  -- cancela apenas os retries de equipagem em andamento
    -- NAO alterar lastSlot e keySelectionMode aqui.
    -- NAO chamar .keyoff nem limpar a preferencia salva.
    currentMobHumanoid = nil
    orbitMode = "controller"
    orbitEnabled = false
    saveSettings() -- guarda orbit desligado, preservando .key e demais ajustes
    print("[Kuro V26] .tp: movimentos e retries parados; .key mantido="
        .. tostring(lastSlot and (lastSlot == 10 and 0 or lastSlot) or "nenhum")
        .. ". Proximo respawn reequipara apos 2s.")
end

-- Diagnostico consistente: mostra quais configuracoes estao em uso.
local function printStatus(shareInChat)
    local keyNames = {}
    for _, key in ipairs(configuredKeys) do
        table.insert(keyNames, key.token)
    end
    print(string.format(
        "[Kuro V13] CONFIG | velocidade=%s graus/s | raio controlador/area=%s studs "
        .. "| raio mob .x1=%s | orbit=%s | modo=%s | slot=%s | arma=%s | keys=%s | ignorados=%s "
        .. "| previsao=%s (%s s) | ping local=%.3fs",
        tostring(orbitSpeed),
        tostring(orbitControllerRadius or "a medir"),
        tostring(zoneTargetRadius or "dinamico"),
        tostring(orbitEnabled), tostring(orbitMode),
        tostring(lastSlot or "nenhum"),
        "sem vinculo de arma",
        table.concat(keyNames, ","),
        tostring(#blacklistSnapshot()),
        predictionMode, tostring(effectiveLeadSeconds()), cachedNetworkPing
    ))
    print("[Kuro V28] KEY SIMPLES | tecla salva=" .. tostring(lastSlot and (lastSlot == 10 and 0 or lastSlot) or "nenhuma")
        .. " | mount=" .. (mountSlot and "executando" or "manual/desligado")
        .. " | respawn=2s; somente .key automatico")
    print("[Kuro V24] Controlador original=" .. CONTROLLER_NAME
        .. " | convidado=" .. tostring(delegatedName or "nenhum")
        .. " | convidado bloqueado=" .. tostring(delegateBlocked))
    if shareInChat then task.spawn(function()
        if not alive then return end
        sendPublicChatLine("Status: vel=" .. tostring(orbitSpeed)
            .. " raio=" .. tostring(orbitControllerRadius or "a medir")
            .. " mob=" .. tostring(zoneTargetRadius or "dinamico")
            .. " modo=" .. tostring(orbitEnabled and orbitMode or "desligado"))
    end) end
end

-- Comandos pelo chat ----------------------------------------------------
local function handleCommand(speaker, message)
    if not alive or not speaker or type(message) ~= "string" then return end
    local isMain = speaker.Name:lower() == CONTROLLER_NAME
    local isDelegate = delegatedUserId and speaker.UserId == delegatedUserId
    if not isMain and (not isDelegate or delegateBlocked) then return end
    local command = message:lower():gsub("^%s+", ""):gsub("%s+$", "")
    local compact = command:gsub("%s+", "")
    -- Aceita give(nome), .give(nome), give nome e .give nome.
    local giveName = command:match("^%.?give%s*%((.-)%)$")
        or command:match("^%.?give%s+(.+)$")
    local wantsBlock = compact == "block" or compact == ".block"
    local wantsUnblock = compact == "unblock" or compact == ".unblock"
    -- Administracao pertence apenas ao controlador principal.
    if (giveName or wantsBlock or wantsUnblock or compact == ".delete") and not isMain then
        return
    end

    -- .1 40 -> VELOCIDADE; .140 -> RAIO (40); nunca confundir os dois.
    local speedText = command:match("^%.1%s+([%+%-]?[%d%.eE]+)$")
    local radiusText = command:match("^%.1([%+%-]?[%d%.eE]+)$")
    local speed = speedText and tonumber(speedText) or nil
    local radius = radiusText and tonumber(radiusText) or nil

    -- .x1 15 e .x1(15) definem distancia DO ALVO; nao alteram a area de deteccao.
    local zoneTargetText = command:match("^%.x1%s+([%+%-]?[%d%.eE]+)$")
        or command:match("^%.x1%(([%+%-]?[%d%.eE]+)%)$")
    local zoneTargetNumber = zoneTargetText and tonumber(zoneTargetText) or nil

    local slotText = command:match("^%.key%s+(%d+)$") or compact:match("^%.key(%d+)$")
    local slot = slotText and tonumber(slotText) or nil
    local mountText = compact:match("^%.mount([789])$")
    local mountNumber = compact == ".mount" and 9 or (mountText and tonumber(mountText) or nil)
    local spinSpeedText = command:match("^%.spin%s+([%+%-]?[%d%.eE]+)$")
        or command:match("^%.spin%(([%+%-]?[%d%.eE]+)%)$")
        or compact:match("^%.spin([%+%-]?[%d%.eE]+)$")
    local spinSpeedNumber = spinSpeedText and tonumber(spinSpeedText) or nil
    local validSlot = slot and slot >= 0 and slot <= 10 and slot % 1 == 0
    local predText = command:match("^%.pred%s+([%+%-]?[%d%.eE]+)$")
    local predNumber = predText and tonumber(predText) or nil
    local keysPayload = command:match("^%.keys%s+(.+)$")
    local recognized = giveName or wantsBlock or wantsUnblock or validSlot or mountNumber
        or spinSpeedText or compact == ".spin" or compact == ".spinoff" or compact == ".spinstatus"
        or compact == ".mountoff" or compact == ".mountstatus"
        or speed or radius or keysPayload or zoneTargetText or predText
        or compact == ".predauto" or compact == ".predoff"
        or compact == ".pred"
        or compact == ".1" or compact == ".x" or compact == ".x1"
        or compact == ".xoff" or compact == ".1stop"
        or compact == ".keysstop" or compact == ".reset"
        or compact == ".keyoff" or compact == ".tools"
        or compact == ".tp" or compact == ".delete"
        or compact == ".status"
        or compact == ".no" or compact == ".nolist" or compact == ".noclear"
    if not recognized then return end

    local dedupeKey = tostring(speaker.UserId)
    local previous = recentCommands[dedupeKey]
    if previous and previous.message == command and os.clock() - previous.at < 0.4 then return end
    recentCommands[dedupeKey] = {message = command, at = os.clock()}

    -- Quando o administrador altera algo, parte SEMPRE das suas preferencias
    -- anteriores (e nao de ajustes temporarios do convidado).
    local mainPreferenceCommand = validSlot or mountNumber or compact == ".mountoff"
        or spinSpeedText or compact == ".spin" or compact == ".spinoff"
        or speedText or radiusText or zoneTargetText
        or keysPayload or predText or compact == ".predauto" or compact == ".pred"
        or compact == ".predoff" or compact == ".keysstop" or compact == ".keyoff"
        or compact == ".no" or compact == ".noclear"
        or compact == ".1" or compact == ".x" or compact == ".x1"
    if isMain and delegatedUserId and mainPreferenceCommand and mainPreferences then
        applyMainPreferences()
    end

    if giveName then
        transferControlTo(giveName)
    elseif wantsBlock then
        delegateBlocked = true
        saveSettings()
        print("[Kuro V24] Convidado BLOQUEADO. Somente o administrador pode comandar.")
        task.spawn(function() sendPublicChatLine("Controle temporario BLOQUEADO.") end)
    elseif wantsUnblock then
        if not delegatedUserId then
            print("[Kuro V24] Use give(nome) para escolher o convidado antes de .unblock.")
        else
            delegateBlocked = false
            saveSettings()
            print("[Kuro V24] Convidado " .. tostring(delegatedName) .. " autorizado.")
            task.spawn(function() sendPublicChatLine(tostring(delegatedName) .. " pode usar comandos.") end)
        end
    elseif compact == ".status" then
        printStatus(true)
    elseif compact == ".predauto" or compact == ".pred" then
        predictionMode = "auto"
        saveSettings()
        print("[Kuro V16] Previsao automatica por ping ativada.")
    elseif compact == ".predoff" then
        predictionMode = "off"
        saveSettings()
        print("[Kuro V16] Previsao desligada.")
    elseif predText then
        if not numberIsUsable(predNumber) then
            warn("[Kuro V16] Use .pred 0.15 (segundos, positivo e finito).")
            return
        end
        predictionMode = "manual"
        manualPredictionSeconds = predNumber
        saveSettings()
        print("[Kuro V16] Previsao manual = " .. tostring(manualPredictionSeconds)
            .. "s. Use .predauto para ajuste por ping.")
    elseif compact == ".no" then
        blacklistCurrentMob()
    elseif compact == ".nolist" then
        printBlacklist()
    elseif compact == ".noclear" then
        clearBlacklist()
    elseif compact == ".delete" then
        -- Nao limpar o arquivo JSON nem getgenv: .1 precisa continuar
        -- na ultima velocidade mesmo depois de remover o script e executar de novo.
        -- Guarda o estado como INATIVO, para nao orbitar automaticamente
        -- ao reiniciar; apenas o proximo .1 ativa o movimento.
        endDelegation()
        orbitEnabled = false
        orbitMode = "controller"
        saveSettings()
        print("[Kuro V12] .delete: salvando velocidade " .. tostring(orbitSpeed)
            .. " graus/s e encerrando o script (preferencias mantidas).")
        stop()
    elseif compact == ".reset" then
        resetCharacter()
    elseif compact == ".tp" then
        -- Volta SEMPRE ao original; encerra a delegacao e restaura preferencias.
        endDelegation()
        stopActivitiesForTP()
        teleportToController()
    elseif compact == ".1stop" then
        stopOrbit(false)
        saveSettings()
    elseif compact == ".xoff" then
        startOrbit("controller")
    elseif compact == ".keysstop" then
        clearKeys()
    elseif compact == ".tools" then
        printAvailableTools()
    elseif compact == ".mountstatus" then
        local _, currentHumanoid = getLivingRoot(localPlayer)
        local state = mountLikelyActive(localPlayer.Character, currentHumanoid)
            and "provavelmente ATIVA" or "provavelmente INATIVA"
        local status = "mount " .. localPlayer.Name .. " [" .. state .. "]: " .. mountLastResult
        print("[Kuro V39] " .. status)
        task.spawn(function() sendPublicChatLine(status:sub(1, 175)) end)
    elseif compact == ".spinstatus" then
        local info = spin:status()
        print("[Kuro V46] " .. info)
        task.spawn(function() sendPublicChatLine(info:sub(1, 175)) end)
    elseif compact == ".spinoff" then
        spin:stop("parado por .spinoff")
        print("[Kuro V46] " .. spin:status())
    elseif spinSpeedText then
        if not numberIsUsable(spinSpeedNumber) then
            warn("[Kuro V46] Velocidade deve ser positiva e finita. Exemplo: .spin200")
            return
        end
        spin:setSpeed(spinSpeedNumber)
        saveSettings()
        print("[Kuro V46] " .. spin:status())
    elseif compact == ".spin" then
        chooseMountSlot(9, true)
    elseif compact == ".mountoff" then
        spin:stop("mountoff")
        serial += 1 -- cancela a sequencia atual; nao apaga .key
        mountSlot = nil
        releaseMountPose()
        local equipped = currentlyEquippedTool(localPlayer.Character)
        mountAttackGuard = equipped ~= nil and looksLikeMountTool(equipped)
        setMountResult("sequencia cancelada por .mountoff")
        print("[Kuro V39] .mountoff: cancelado; .key preservado.")
    elseif mountNumber then
        chooseMountSlot(mountNumber)
    elseif compact == ".keyoff" then
        serial += 1 -- cancela as tentativas pendentes
        lastSlot = nil
        lastToolName = nil
        selectedToolRef = nil
        keySelectionMode = "none"
        saveSettings()
        print("[Kuro V23] .keyoff: tecla salva apagada, sem re-equipagem no respawn.")
    elseif compact == ".1" then
        startOrbit("controller")
    elseif compact == ".x" then
        startOrbit("mobs")
    elseif compact == ".x1" then
        startOrbit("zone")
    elseif zoneTargetText then
        if not numberIsUsable(zoneTargetNumber) then
            warn("[Kuro V9] Distancia .x1 precisa ser um numero positivo e finito.")
            return
        end
        zoneTargetRadius = zoneTargetNumber
        saveSettings() -- persiste inclusive quando .x1 esta desativado
        print("[Kuro V9] .x1: distancia ate o mob = " .. tostring(zoneTargetRadius) .. " studs.")
        if orbitMode ~= "zone" or not orbitEnabled then
            startOrbit("zone")
        end
    elseif speedText then
        if not numberIsUsable(speed) then
            warn("[Kuro V8] Velocidade precisa ser um numero positivo e finito.")
            return
        end
        orbitSpeed = speed -- sem limite maximo artificial
        saveSettings()
        print("[Kuro V11] Velocidade configurada e salva: " .. tostring(orbitSpeed)
            .. " graus/s. Ao usar .1, esta velocidade sera reutilizada.")
        if not orbitEnabled then startOrbit("controller") end
    elseif radiusText then
        if not numberIsUsable(radius) then
            warn("[Kuro V8] Raio precisa ser um numero positivo e finito.")
            return
        end
        orbitControllerRadius = radius -- sem limite maximo artificial
        radiusExplicit = true
        nextTargetSearch = 0
        -- Nao descartar o mob antigo imediatamente: se o novo raio o
        -- colocar fora da area, aplica a tolerancia normal de 5 segundos.
        syncAttackKeys(mobRootOf(currentMobHumanoid) ~= nil)
        saveSettings()
        print("[Kuro V8] Raio do controlador/area .x1: " .. tostring(radius) .. " studs")
        if not orbitEnabled then startOrbit("controller") end
    elseif keysPayload then
        configureKeys(keysPayload)
    elseif validSlot then
        local nextSlot = (slot == 0) and 10 or slot
        chooseHotbarSlot(nextSlot)
    end
    -- Qualquer ajuste do administrador enquanto ha um convidado vira a
    -- referencia definitiva. O convidado nunca substitui essa referencia.
    if alive and isMain and delegatedUserId and mainPreferenceCommand then
        mainPreferences = preferenceSnapshot()
        saveSettings()
    end
end

-- Chat moderno + legado: escuta todos, mas handleCommand so aceita
-- administrador ou convidado explicitamente autorizado.
table.insert(globalConnections, TextChatService.MessageReceived:Connect(function(message)
    local source = message.TextSource
    if not source then return end
    handleCommand(Players:GetPlayerByUserId(source.UserId), message.Text)
end))

local legacyChatConnections = {}
local function attachControllerChat(user)
    if not alive or legacyChatConnections[user] then return end
    legacyChatConnections[user] = user.Chatted:Connect(function(message)
        handleCommand(user, message)
    end)
end

for _, user in ipairs(Players:GetPlayers()) do attachControllerChat(user) end
table.insert(globalConnections, Players.PlayerAdded:Connect(attachControllerChat))
table.insert(globalConnections, Players.PlayerRemoving:Connect(function(user)
    local connection = legacyChatConnections[user]
    if connection then
        connection:Disconnect()
        legacyChatConnections[user] = nil
    end
    if delegatedUserId == user.UserId then
        -- Convidado saiu: devolver centro ao original e bloquear nova entrada.
        endDelegation()
        saveSettings()
        print("[Kuro V24] Convidado saiu; controle retornou ao original.")
    end
end))
table.insert(globalConnections, {
    Disconnect = function()
        for user, connection in pairs(legacyChatConnections) do
            pcall(function() connection:Disconnect() end)
            legacyChatConnections[user] = nil
        end
    end
})
table.insert(globalConnections, localPlayer.CharacterAdded:Connect(function(character)
    if alive then
        orbitNeedsAnchor = orbitEnabled
        releaseCharacterNoCollision()
        onCharacterRespawn(character)
    end
end))

-- Restaura o modo ativo antes da proxima execucao, mas nao repete .tp/.reset.
if restoredActive then
    task.defer(function()
        if alive then startOrbit(restoredMode) end
    end)
end

print("[Kuro V26] Admin=" .. CONTROLLER_NAME .. "; give(nome) / .give nome / .block / .unblock / .tp.")
print("[Kuro V24] Convidado bloqueado por padrao; .tp retorna ao admin e restaura preferencias originais.")
print("[Kuro V46] .mount: usa slot 9, confirma montaria; .mount7/.mount8 permanecem compatibilidade.")
print("[Kuro V40 TESTE] Primeiro .mount: 1 ativacao. Proximo .mount: desmonta, espera cooldown >=2.1s e reinvoca.")
print("[Kuro V46 TESTE] .spin inicia mount+motorista+giro. .spin200 muda velocidade; .spinstatus informa velocidade; .spinoff para.")
print("[Kuro V27] .x/.x1: novos mobs exigem 10+ HP; mob atual e atacado ate 0 HP ou troca por mob mais proximo. .x1 conserva tolerancia de 5s fora da area.")
printStatus()


-- ============================================================================
-- HUD DE DIAGNOSTICO COM BOTAO MOUNT
-- ============================================================================

-- KURO MOUNT DIAGNOSTICO INTEGRADO A V40
-- Botao TESTAR MOUNT chama a mesma funcao do comando .mount, localmente.
-- Copia log; X remove o HUD e desliga o controlador dessa execucao.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Me = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G

if type(env.KuroMountMonitorStop) == "function" then
    pcall(env.KuroMountMonitorStop)
end

local running = true
local links = {}
local knownTools = setmetatable({}, {__mode = "k"})
local knownModels = setmetatable({}, {__mode = "k"})
local lines = {}
local lastActivate = 0
local lastToolName = ""
local startedAt = os.clock()
local testAt = -math.huge

local function listen(signal, fn)
    local conn = signal:Connect(fn)
    table.insert(links, conn)
    return conn
end

local guiParent = Me:WaitForChild("PlayerGui")
if type(gethui) == "function" then
    local ok, p = pcall(gethui)
    if ok and p then guiParent = p end
end

local gui = Instance.new("ScreenGui")
gui.Name = "KuroMountMonitor"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = guiParent

local box = Instance.new("Frame")
box.Size = UDim2.fromOffset(355, 310)
box.Position = UDim2.new(0.5, -177, 0.45, -155)
box.BackgroundColor3 = Color3.fromRGB(22, 24, 31)
box.BorderSizePixel = 0
box.Active = true
box.Parent = gui
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -42, 0, 36)
header.Position = UDim2.fromOffset(10, 0)
header.BackgroundTransparency = 1
header.Text = "MOUNT TESTE V45 | V40 BASE"
header.Font = Enum.Font.GothamBold
header.TextSize = 15
header.TextColor3 = Color3.new(1, 1, 1)
header.TextXAlignment = Enum.TextXAlignment.Left
header.Active = true
header.Parent = box

local function button(name, x, y, w, h, color)
    local b = Instance.new("TextButton")
    b.Text = name
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextColor3 = Color3.new(1, 1, 1)
    b.BackgroundColor3 = color
    b.Size = UDim2.fromOffset(w, h)
    b.Position = UDim2.fromOffset(x, y)
    b.Parent = box
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    return b
end

local close = button("X", 318, 4, 32, 29, Color3.fromRGB(180, 48, 60))
local mark = button("TESTAR MOUNT", 10, 42, 159, 31, Color3.fromRGB(64, 99, 187))
local copy = button("COPIAR LOG", 179, 42, 166, 31, Color3.fromRGB(55, 123, 92))

local list = Instance.new("ScrollingFrame")
list.Position = UDim2.fromOffset(8, 83)
list.Size = UDim2.new(1, -16, 1, -112)
list.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.fromOffset(0, 0)
list.Parent = box
Instance.new("UICorner", list).CornerRadius = UDim.new(0, 6)

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 3)
layout.Parent = list

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -16, 0, 20)
footer.Position = UDim2.new(0, 8, 1, -23)
footer.BackgroundTransparency = 1
footer.Text = "MOUNT | confirma montaria | X encerra"
footer.TextColor3 = Color3.fromRGB(185, 185, 195)
footer.TextSize = 11
footer.Font = Enum.Font.Gotham
footer.Parent = box

local function log(message)
    if not running then return end
    local stamp = string.format("+%.2fs", os.clock() - startedAt)
    local text = stamp .. " | " .. tostring(message)
    table.insert(lines, text)
    if #lines > 100 then table.remove(lines, 1) end
    print("[KURO MOUNT DEBUG] " .. text)
    local row = Instance.new("TextLabel")
    row.Name = "Log"
    row.LayoutOrder = #lines
    row.Size = UDim2.new(1, -9, 0, 38)
    row.BackgroundTransparency = 1
    row.TextWrapped = true
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.TextYAlignment = Enum.TextYAlignment.Top
    row.TextColor3 = Color3.fromRGB(229, 231, 239)
    row.TextSize = 12
    row.Font = Enum.Font.Code
    row.Text = text
    row.Parent = list
    local rows = {}
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextLabel") then table.insert(rows, child) end
    end
    if #rows > 45 then rows[1]:Destroy() end
    task.defer(function()
        if running and list.Parent then
            list.CanvasPosition = Vector2.new(0, math.max(0, layout.AbsoluteContentSize.Y))
        end
    end)
end

-- Estado do mount tambem aparece no HUD e no relatorio copiado.
if env then env.KuroMountHUDLog = log end
_G.KuroMountHUDLog = log

local dragging, dragStart, firstPos = false, nil, nil
listen(header.InputBegan, function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inp.Position
        firstPos = box.Position
    end
end)
listen(UIS.InputEnded, function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
listen(UIS.InputChanged, function(inp)
    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement
        or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - dragStart
        box.Position = UDim2.new(firstPos.X.Scale, firstPos.X.Offset + d.X,
            firstPos.Y.Scale, firstPos.Y.Offset + d.Y)
    end
end)

local function stop()
    if not running then return end
    running = false
    for _, c in ipairs(links) do pcall(function() c:Disconnect() end) end
    table.clear(links)
    gui:Destroy()
    if env and env.KuroMountHUDLog == log then env.KuroMountHUDLog = nil end
    if _G.KuroMountHUDLog == log then _G.KuroMountHUDLog = nil end
    if env.KuroMountMonitorStop == stop then env.KuroMountMonitorStop = nil end
    if _G.KuroMountMonitorStop == stop then _G.KuroMountMonitorStop = nil end
    -- Fechar X para esta versao combinada encerra tambem V40.
    local endController = env.KuroKeyControllerStop or _G.KuroKeyControllerStop
    if type(endController) == "function" then pcall(endController) end
end
env.KuroMountMonitorStop = stop
_G.KuroMountMonitorStop = stop
listen(close.MouseButton1Click, stop)
listen(mark.MouseButton1Click, function()
    testAt = os.clock()
    log("=== MOUNT PELO HUD: inicio do teste ===")
    local trigger = env.KuroKeyControllerMount9 or _G.KuroKeyControllerMount9
    if type(trigger) ~= "function" then
        log("ERRO: rotina do mount nao encontrada")
        return
    end
    local ok, success, reason = pcall(trigger)
    if not ok then
        log("ERRO no botao: " .. tostring(success))
    elseif not success then
        log("MOUNT nao iniciado: " .. tostring(reason))
    else
        log("Comando local enviado: " .. tostring(reason))
    end
end)
listen(copy.MouseButton1Click, function()
    local output = table.concat(lines, "\n")
    if type(setclipboard) == "function" then
        local ok = pcall(setclipboard, output)
        log(ok and "LOG COPIADO" or "Nao foi possivel copiar")
    else
        log("Delta nao oferece setclipboard; consulte o HUD")
    end
end)

local function monitorTool(t)
    if not t:IsA("Tool") or knownTools[t] then return end
    knownTools[t] = true
    listen(t.Equipped, function() log("EQUIPOU: " .. t.Name) end)
    listen(t.Unequipped, function() log("GUARDOU: " .. t.Name) end)
    listen(t.Activated, function()
        local now = os.clock()
        local delta = now - lastActivate
        local name = t.Name
        log("ATIVOU: " .. name .. " (intervalo " .. string.format("%.2fs", delta) .. ")")
        if delta < 2.6 and name == lastToolName then
            log("! Duas ativacoes proximas: pode invocar e desmontar")
        end
        lastActivate = now
        lastToolName = name
        testAt = now
    end)
    listen(t:GetPropertyChangedSignal("Enabled"), function()
        log("ITEM " .. t.Name .. " Enabled=" .. tostring(t.Enabled))
    end)
end

local function monitorCharacter(character)
    log("PERSONAGEM: " .. character.Name)
    for _, obj in ipairs(character:GetChildren()) do monitorTool(obj) end
    listen(character.ChildAdded, monitorTool)
    local hum = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 8)
    if hum and running then
        listen(hum.Seated, function(sitting, seat)
            log(sitting and ("SENTOU: " .. (seat and seat:GetFullName() or "assento?"))
                or "LEVANTOU DO ASSENTO")
        end)
        listen(hum:GetPropertyChangedSignal("SeatPart"), function()
            local seat = hum.SeatPart
            log(seat and ("SEATPART: " .. seat.Name) or "SEATPART: vazio")
        end)
    end
end

local function getNearPosition(obj)
    if obj:IsA("BasePart") then return obj.Position end
    local p = obj:FindFirstAncestorWhichIsA("BasePart")
    if p then return p.Position end
    local m = obj:FindFirstAncestorOfClass("Model")
    if m then
        local bp = m:FindFirstChildWhichIsA("BasePart", true)
        if bp then return bp.Position end
    end
    return nil
end

listen(Workspace.DescendantAdded, function(obj)
    if os.clock() - testAt > 12 then return end
    if not (obj:IsA("Seat") or obj:IsA("VehicleSeat")
        or obj:IsA("ProximityPrompt")) then return end
    task.delay(0.07, function()
        if not running or not obj.Parent then return end
        local root = Me.Character and Me.Character:FindFirstChild("HumanoidRootPart")
        local pos = getNearPosition(obj)
        if not root or not pos or (pos - root.Position).Magnitude > 80 then return end
        local model = obj:FindFirstAncestorOfClass("Model")
        if model and model == Me.Character then return end
        if model and knownModels[model] then return end
        if model then
            knownModels[model] = true
            log("APARECEU MODELO: " .. model:GetFullName()
                .. " / " .. obj.ClassName)
            listen(model.AncestryChanged, function(_, parent)
                if not parent then log("SUMIU MODELO: " .. model.Name) end
            end)
        else
            log("APARECEU " .. obj.ClassName .. ": " .. obj:GetFullName())
        end
    end)
end)

local backpack = Me:WaitForChild("Backpack")
for _, obj in ipairs(backpack:GetChildren()) do monitorTool(obj) end
listen(backpack.ChildAdded, monitorTool)
listen(Me.CharacterAdded, monitorCharacter)
if Me.Character then task.spawn(monitorCharacter, Me.Character) end
log("V46 ATIVA. Clique TESTAR MOUNT no HUD")
log("V46 confirma a montaria. .spinstatus mostra velocidade configurada.")

