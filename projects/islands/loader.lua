-- V10: HUD Kuro Nature. Gerenciador e comportamento V9 preservados.
-- Kuro Controller | Version Manager v9 - troca durante BLOCOS e apoio temporario
-- HUD lista automaticamente apenas as cinco maiores versoes numericas, em ordem decrescente.
-- Arquivos antigos e canal estavel continuam disponiveis para recuperacao no GitHub.
-- Consulta ao manifesto usa identificador de tempo para tentar evitar cache; nao garante 5s de propagacao.
-- Cores em versions.json (hudTheme) sao aplicadas ao consultar o manifesto.
-- Execute o loader V9 uma vez em local seguro para substituir o anterior; cores anteriores permanecem intactas.
-- Minimizar oculta os HUDs Kuro do controlador sem pausar as tarefas.
-- DOCUMENTACAO: README.md, CHANGELOG.md, versions.json no repositorio.
-- Este HUD e independente do HUD de diagnostico das versoes antigas.
-- As versoes originais ficam intactas, cada uma fixada a um commit Git.
-- Nao coloque tokens, senhas ou credenciais neste arquivo.
-- ATENCAO: auto reload executa codigo publicado pelo dono do repositorio.
-- Desligue Auto Reload se desejar revisar cada atualizacao.
-- O loader nao sincroniza preferencias entre dispositivos.
-- .delete do controlador encerra tambem este gerenciador (ver watchdog).
-- Teste no ambiente autorizado antes de promover uma versao a stable.

-- ========================================================================
-- CONTEXTO DE CONTINUIDADE DO PROJETO (para manutencao em um novo chat)
-- Repositorio oficial: https://github.com/kurofunways-cpu/Kuro-Controller
-- Loader: https://raw.githubusercontent.com/kurofunways-cpu/Kuro-Controller/main/loader.lua
-- Leia REQUIREMENTS.md, README.md, CHANGELOG.md e versions.json atuais antes de editar.
-- REQUIREMENTS.md centraliza os requisitos cumulativos, pendencias e checklist.
-- Regras mais recentes nesse arquivo prevalecem sobre o resumo historico abaixo.
-- O loader e apenas o gerenciador; a logica das funcoes fica em versions/Vn.lua.
-- Consulte o maior ID numerico no manifesto para localizar a versao mais nova.
-- Leia o arquivo dessa versao e o historico dos testes antes de alterar.
--
-- CONTEXTO HISTORICO (registrado em 2026-11-28, V58 experimental):
-- Kuro Universal para Roblox/Luau, ambiente Delta, independente de Pilgrammed.
-- V40-V47 pertencem a linha antiga especifica de Pilgrammed; V48+ a linha universal.
-- Primeira categoria do HUD: ARVORES. Novas categorias podem ser acrescentadas.
-- Requisitos acumulados da linha universal:
--   Detectar arvores por nomes/tags/atributos; caminhar ate a mais proxima.
--   Sprint opcional Shift/Ctrl, sem modificar WalkSpeed.
--   Plataforma anti-void local 8x8 durante ARVORES; remover ao parar.
--   Aproximacao final por TP curto, somente se houver solo/espaco detectado.
--   Primeira pessoa somente durante corte; terceira pessoa durante percurso.
--   Mira central; verde quando raio atinge alvo, vermelho fora do alvo.
--   Clique automatico no centro (~6/s), Tool:Activate como alternativa.
--   Ao detectar destruicao/esgotamento, ir imediatamente para a proxima arvore.
--   P: desbloqueio de emergencia da camera, cancela automacao e libera cursor.
--   X: encerra tudo, inclusive conexoes, movimento, input e plataforma.
--   Ferramenta de corte equipada manualmente; modo inicia desligado em nova sessao.
--   V58+: hooks KuroUniversalGetState/ApplyState transferem ARVORES e posicao dos HUDs.
--   HUDs limitados a area util da tela e ajustados a resolucoes menores.
-- Preferencias universais: Kuro_Universal_Trees_Settings.json (separado do legado).
-- Evidencias: usuario confirmou que V48 chegou a arvore, mas nao cortou.
-- Usuario relatou mira desviada e camera presa em primeira pessoa nas iteracoes
-- seguintes. V53/V54 tentam corrigir esses pontos; sucesso nao confirmado.
-- V55 amplia deteccao e refaz rotas/saltos; V56 prioriza tronco horizontal e valida mira.
-- V4 consulta manifesto raw/refs e API de commits com limite de requisicoes.
-- Nao afirmar que as versoes novas foram testadas no Delta sem relato/evidencia.
-- Detecao/corte/camera/TP/plataforma dependem do jogo; universal nao e garantia.
--
-- FLUXO DE PUBLICACAO:
-- 1. Preservar arquivo antigo; criar versions/V<proximo numero>.lua.
-- 2. Manter hook getgenv().KuroKeyControllerStop e preferencias existentes.
-- 3. Publicar arquivo; registrar SHA completo do commit em versions.json, canal test.
-- 4. Atualizar README.md e CHANGELOG.md com mudancas, testes e limitacoes.
-- 5. Confirmar arquivos e manifesto no GitHub antes de informar publicacao.
-- V40 e stable historica; nao promover versao experimental sem teste/aprovacao.
-- HUD mostra as 5 versoes mais recentes, maior ID no topo; antigas ficam arquivadas.
-- Auto Update consulta a cada 5s; cache/rede podem atrasar. Auto Reload ON acompanha
-- maior ID (inclusive test). Escolha manual vale ate surgir novo ID; stable desliga reload.
-- Preserve hooks V58+ e estado durante a troca; nunca reative por arquivo em nova sessao.
-- Alteracoes no proprio loader exigem reexecucao; novos cores entram pelo manifesto.
-- Cores do HUD podem mudar via hudTheme; nao apagar configuracoes do usuario.
-- Este resumo e um ponto de partida, nao substitui os arquivos atuais do repo.
-- ========================================================================

local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local me = Players.LocalPlayer
local env = type(getgenv) == "function" and getgenv() or nil
assert(type(env) == "table", "O gerenciador exige getgenv")
assert(type(loadstring) == "function", "loadstring indisponivel")

local ROOT = "https://raw.githubusercontent.com/kurofunways-cpu/Kuro-Controller/"
local MANIFEST = ROOT .. "main/versions.json"
local MANIFEST_ALT = ROOT .. "refs/heads/main/versions.json"
local CONTENTS_API = "https://api.github.com/repos/kurofunways-cpu/Kuro-Controller/contents/versions.json?ref=main"
local COMMITS_API = "https://api.github.com/repos/kurofunways-cpu/Kuro-Controller/commits?sha=main&path=versions.json&per_page=1"
local PREF = "Kuro_Version_Manager_Settings.json"
local CORE = "Kuro_Key_Controller_V7_Settings.json"
local BACKUP = "Kuro_Version_Manager_CoreBackup.json"
local CHECK_SECONDS = 5
local MAX_VISIBLE_VERSIONS = 5
local API_AUTO_SECONDS, API_MANUAL_SECONDS, API_HOURLY_BUDGET = 90, 10, 40
local lastAPI, apiBackoffUntil = -math.huge, 0
local apiCalls = {}
local lastCommit, lastApiManifest
local lastManifestSource = "-"
local running, busy = true, false
local active, activeSource, manifest
local links = {}
local close
local serial = 0
local blocked = {}

local function diskRead(file)
    if type(readfile) ~= "function" then return nil end
    local ok, s = pcall(readfile, file)
    if ok and type(s) == "string" then return s end
end
local function diskWrite(file, value)
    if type(writefile) ~= "function" then return false end
    local ok = pcall(writefile, file, value)
    return ok
end
local function decode(s)
    if type(s) ~= "string" then return nil end
    local ok, t = pcall(function() return Http:JSONDecode(s) end)
    if ok and type(t) == "table" then return t end
end
local function clone(t)
    local ok, s = pcall(function() return Http:JSONEncode(t) end)
    if ok then return decode(s) end
end
local function writeJSON(file, t)
    local ok, s = pcall(function() return Http:JSONEncode(t) end)
    return ok and diskWrite(file, s)
end
local pref = clone(env.KuroVersionManagerPrefs) or decode(diskRead(PREF)) or {}
if pref.autoUpdate == nil then pref.autoUpdate = true end
if pref.autoReload == nil then pref.autoReload = true end
if pref.loaderSchema~=5 then
    pref.lastLoaded=pref.pin
    pref.pin=nil;pref.pinAt=nil
    pref.loaderSchema=5
end
local function savePref()
    env.KuroVersionManagerPrefs = clone(pref)
    return writeJSON(PREF, pref)
end

-- Preserve o estado original, nao confunda configuracao do loader com a do core.
-- A copia mais recente e definida por savedAtMs. Campos de versoes novas, como
-- spinSpeed, ficam no backup separado para nao sumir ao voltar para V40.
local function coreSnapshot()
    local mem = env.KuroKeyControllerSavedState
    local disk = decode(diskRead(CORE))
    if type(mem) ~= "table" then mem = nil end
    local chosen = mem
    if disk and (not chosen or (tonumber(disk.savedAtMs) or 0) > (tonumber(chosen.savedAtMs) or 0)) then
        chosen = disk
    end
    return clone(chosen)
end
local function preserve()
    local data = coreSnapshot()
    local archive = clone(env.KuroVersionManagerArchive) or decode(diskRead(BACKUP)) or {}
    if data then
        -- Somente extensoes conhecidas; nao restaurar campos removidos
        -- intencionalmente, por exemplo lastSlot depois de .keyoff.
        if data.spinSpeed ~= nil then archive.spinSpeed = data.spinSpeed end
        archive.lastSnapshot = data
    end
    env.KuroVersionManagerArchive = clone(archive)
    writeJSON(BACKUP, archive)
    return data, archive
end
local function restore(data, archive)
    if type(data) ~= "table" then return end
    data = clone(data)
    if not data then return end
    if data.spinSpeed == nil and type(archive) == "table" then
        data.spinSpeed = archive.spinSpeed
    end
    env.KuroKeyControllerSavedState = data
    writeJSON(CORE, data)
end

local function stopCore()
    local stopper = env.KuroKeyControllerStop
    if type(stopper) == "function" then
        local ok, err = pcall(stopper)
        if not ok then return false, tostring(err) end
    end
    local monitor = env.KuroMountMonitorStop
    if type(monitor) == "function" then
        local ok, err = pcall(monitor)
        if not ok then return false, tostring(err) end
    end
    if type(env.KuroKeyControllerStop) == "function" then
        return false, "o controlador anterior nao encerrou"
    end
    return true
end

local parent = me:WaitForChild("PlayerGui")
if type(gethui) == "function" then
    local ok, value = pcall(gethui)
    if ok and value then parent = value end
end
local function positionOf(frame)
    local p=frame.Position
    local size=frame.Parent.AbsoluteSize
    return {x=p.X.Scale*size.X+p.X.Offset,y=p.Y.Scale*size.Y+p.Y.Offset}
end
local function getCoreState()
    if type(env.KuroUniversalGetState)=="function" then
        local ok,state=pcall(env.KuroUniversalGetState)
        if ok and type(state)=="table" then return state end
    end
    -- Migracao unica de V48-V57: HUD antigo nao tinha hooks.
    for _,g in ipairs(parent:GetChildren()) do
        if g:IsA("ScreenGui") and g.Name:match("^KuroUniversalV%d+$") then
            local frame=g:FindFirstChildWhichIsA("Frame")
            if frame then
                for _,b in ipairs(frame:GetChildren()) do
                    if b:IsA("TextButton") and (b.Text=="ÁRVORES: ON" or b.Text=="ÁRVORES: OFF") then
                        return {active=b.Text=="ÁRVORES: ON",position=positionOf(frame)}
                    end
                end
            end
        end
    end
end
local function captureCore()
    local ok,state=pcall(getCoreState)
    if ok and type(state)=="table" then return state end
end
local initialState=captureCore()
local World=game:GetService("Workspace")
local Run=game:GetService("RunService")
local reloadBridge
local function clearReloadBridge()
    if reloadBridge then reloadBridge:Destroy();reloadBridge=nil end
end
local function holdReloadSupport(state)
    if not state or not state.blockActive then return end
    local old=World:FindFirstChild("KuroUniversalSafetyPlatform")
    local char=me.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not old or not old:IsA("BasePart") or not old.CanCollide or not root then return end
    local localPos=old.CFrame:PointToObjectSpace(root.Position)
    if math.abs(localPos.X)>old.Size.X/2+1 or math.abs(localPos.Z)>old.Size.Z/2+1
        or localPos.Y<0 or localPos.Y>10 then return end
    clearReloadBridge()
    local bridge=Instance.new("Part")
    bridge.Name="KuroVersionReloadSupport"
    bridge.Size=old.Size;bridge.CFrame=old.CFrame
    bridge.Anchored=true;bridge.CanCollide=true;bridge.CanTouch=false
    bridge.Transparency=1
    bridge.Parent=World
    reloadBridge=bridge
end
local function releaseReloadSupportWhenSafe()
    local bridge=reloadBridge
    if not bridge then return end
    task.spawn(function()
        while running and reloadBridge==bridge do
            local char=me.Character
            local root=char and char:FindFirstChild("HumanoidRootPart")
            if not root then clearReloadBridge();return end
            local delta=bridge.CFrame:PointToObjectSpace(root.Position)
            local replacement=World:FindFirstChild("KuroUniversalSafetyPlatform")
            if (replacement and replacement:IsA("BasePart") and replacement.CanCollide
                and math.abs(replacement.Position.Y-bridge.Position.Y)<0.8
                and (Vector3.new(replacement.Position.X,0,replacement.Position.Z)-Vector3.new(root.Position.X,0,root.Position.Z)).Magnitude<1.5)
                or math.abs(delta.X)>bridge.Size.X/2+2 or math.abs(delta.Z)>bridge.Size.Z/2+2
                or delta.Y>12 or delta.Y< -4 then
                clearReloadBridge();return
            end
            local p=RaycastParams.new()
            p.FilterType=Enum.RaycastFilterType.Exclude
            p.FilterDescendantsInstances={char,bridge}
            p.RespectCanCollide=true
            local hit=World:Raycast(root.Position,Vector3.new(0,-8,0),p)
            if hit and hit.Instance~=replacement and hit.Position.Y>=bridge.Position.Y-0.5 then
                clearReloadBridge();return
            end
            Run.Heartbeat:Wait()
        end
    end)
end
local oldGui=parent:FindFirstChild("KuroVersionManager")
if oldGui then
    local oldPanel=oldGui:FindFirstChildWhichIsA("Frame")
    if oldPanel and oldPanel.Name=="HudBounds" then oldPanel=oldPanel:FindFirstChildWhichIsA("Frame") end
    if oldPanel then
        local ok,pos=pcall(positionOf,oldPanel)
        if ok then pref.hudPosition=pos end
    end
end
-- Captura estado ANTES de encerrar o loader anterior.
if type(env.KuroVersionManagerStop) == "function" then
    holdReloadSupport(initialState)
    pcall(env.KuroVersionManagerStop)
end
local gui = Instance.new("ScreenGui")
gui.Name = "KuroVersionManager"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = parent
-- Tema apenas de dados: nenhuma execucao de codigo para atualizar a aparencia.
local defaultPalette = {
    background = Color3.fromRGB(248, 251, 247),
    surface = Color3.fromRGB(230, 241, 226),
    accent = Color3.fromRGB(159, 212, 139),
    text = Color3.fromRGB(32, 69, 43),
    muted = Color3.fromRGB(73, 104, 83),
    success = Color3.fromRGB(182, 226, 162),
    danger = Color3.fromRGB(247, 211, 207),
    warning = Color3.fromRGB(118, 83, 28)
}
local palette = table.clone(defaultPalette)
local function readPalette(theme)
    local nextPalette = table.clone(defaultPalette)
    if type(theme) == "table" then
        for k in pairs(defaultPalette) do
            local hex = theme[k]
            if type(hex) == "string" and hex:match("^#%x%x%x%x%x%x$") then
                nextPalette[k] = Color3.fromRGB(tonumber(hex:sub(2,3),16),tonumber(hex:sub(4,5),16),tonumber(hex:sub(6,7),16))
            end
        end
    end
    palette = nextPalette
end
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(320, 430)
panel.Position = UDim2.new(0, 12, 0.25, 0)
panel.BackgroundColor3 = palette.background
panel.BorderSizePixel = 0
panel.Active = true
local bounds=Instance.new("Frame")
bounds.Name="HudBounds"
bounds.Size=UDim2.fromScale(1,1)
bounds.BackgroundTransparency=1
bounds.Active=false
bounds.Parent=gui
panel.Parent=bounds
local hudScale=Instance.new("UIScale",panel)
local function clampHUD(x,y)
    local size=bounds.AbsoluteSize
    if size.X<=0 or size.Y<=0 then return end
    local height=panel.Size.Y.Offset
    local scale=math.min(1,size.X/320,size.Y/height)
    hudScale.Scale=scale
    local p=panel.Position
    x=x or p.X.Scale*size.X+p.X.Offset
    y=y or p.Y.Scale*size.Y+p.Y.Offset
    panel.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,size.X-320*scale)),math.clamp(y,0,math.max(0,size.Y-height*scale)))
end
local function saveHUD()
    pref.hudPosition=positionOf(panel)
    savePref()
end
local p=pref.hudPosition
if type(p)=="table" and type(p.x)=="number" and type(p.y)=="number" and math.abs(p.x)<1e6 and math.abs(p.y)<1e6 then
    panel.Position=UDim2.fromOffset(p.x,p.y)
end
clampHUD()
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
local border = Instance.new("UIStroke", panel)
border.Thickness = 1.5
border.Color = palette.accent
border.Transparency = 0.25
local function label(text, pos, size)
    local t = Instance.new("TextLabel")
    t.Text = text
    t.Size = size
    t.Position = pos
    t.BackgroundTransparency = 1
    t.TextColor3 = palette.text
    t.Font = Enum.Font.Gotham
    t.TextSize = 13
    t.TextWrapped = true
    t.Parent = panel
    return t
end
local function button(text, pos, size, container)
    local b = Instance.new("TextButton")
    b.Text = text
    b.Size = size
    b.Position = pos
    b.TextColor3 = palette.text
    b.BackgroundColor3 = palette.surface
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = container or panel
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
    return b
end
local function connect(sig, callback)
    local c = sig:Connect(callback)
    table.insert(links, c)
    return c
end
connect(bounds:GetPropertyChangedSignal("AbsoluteSize"),function() clampHUD() end)
local title = label("Kuro | Versões V10", UDim2.fromOffset(12,0), UDim2.fromOffset(220,40))
title.Active = true
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
local hide = button("-", UDim2.fromOffset(240,6), UDim2.fromOffset(32,28))
local x = button("X", UDim2.fromOffset(278,6), UDim2.fromOffset(32,28))
local status = label("Iniciando...", UDim2.fromOffset(12,48), UDim2.fromOffset(296,54))
status.BackgroundTransparency = 0
Instance.new("UICorner",status).CornerRadius = UDim.new(0,10)
local update = button("", UDim2.fromOffset(12,110), UDim2.fromOffset(145,36))
local reload = button("", UDim2.fromOffset(163,110), UDim2.fromOffset(145,36))
local check = button("VERIFICAR AGORA", UDim2.fromOffset(12,154), UDim2.fromOffset(296,36))
local stable = button("SEGUIR ESTAVEL", UDim2.fromOffset(12,196), UDim2.fromOffset(296,36))
local diagnostic = label("Aguardando primeira consulta...", UDim2.fromOffset(12,234), UDim2.fromOffset(296,34))
diagnostic.TextSize = 11
local caption = label("ULTIMAS " .. MAX_VISIBLE_VERSIONS .. " VERSOES  /  " .. CHECK_SECONDS .. "s", UDim2.fromOffset(12,271), UDim2.fromOffset(296,23))
caption.Font = Enum.Font.GothamBold
caption.TextXAlignment = Enum.TextXAlignment.Left
caption.TextSize = 11
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.fromOffset(296,126)
list.Position = UDim2.fromOffset(12,296)
list.BorderSizePixel = 0
list.BackgroundTransparency = 1
list.ScrollBarThickness = 5
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.fromOffset(0,0)
list.Parent = panel
local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0,6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
local collapsed = false
-- Preserva a visibilidade original. A mira usa Visible no Frame para
-- permitir que o controlador continue atualizando ScreenGui.Enabled.
local coreHUDHidden=setmetatable({}, {__mode="k"})
local function coreHUDKind(root)
    if not root or not root:IsA("ScreenGui") then return nil end
    if root.Name:match("^KuroUniversalV%d+Reticle$") then return "reticle" end
    if root.Name:match("^KuroUniversalV%d+$") or root.Name=="KuroMountMonitor" then return "panel" end
end
local function conceal(object,property)
    if not coreHUDHidden[object] then
        coreHUDHidden[object]={property=property,value=object[property]}
    end
    if object[property] then object[property]=false end
end
local function syncCoreHUD()
    if not running or not collapsed then return end
    local function scan(container)
        if not container then return end
        for _,root in ipairs(container:GetChildren()) do
            local kind=coreHUDKind(root)
            if kind=="panel" then conceal(root,"Enabled")
            elseif kind=="reticle" then
                for _,child in ipairs(root:GetChildren()) do
                    if child:IsA("GuiObject") then conceal(child,"Visible") end
                end
            end
        end
    end
    scan(parent)
    local pg=me:FindFirstChildOfClass("PlayerGui")
    if pg~=parent then scan(pg) end
end
local function restoreCoreHUD()
    for object,saved in pairs(coreHUDHidden) do
        if object.Parent then pcall(function() object[saved.property]=saved.value end) end
    end
    table.clear(coreHUDHidden)
end
local function watchHUD(container)
    if not container then return end
    connect(container.DescendantAdded,function(node)
        if running and collapsed and (coreHUDKind(node) or coreHUDKind(node.Parent)=="reticle") then
            syncCoreHUD()
        end
    end)
end
watchHUD(parent)
local pg=me:FindFirstChildOfClass("PlayerGui")
if pg~=parent then watchHUD(pg) end
local function say(t)
    if running then status.Text = tostring(t) end
    print("[Kuro Versions] " .. tostring(t))
end
local function showPrefs()
    update.Text = "AUTO UPDATE: " .. (pref.autoUpdate and "ON" or "OFF")
    reload.Text = "AUTO RELOAD: " .. (pref.autoReload and "ON" or "OFF")
    stable.Text = "CANAL ESTAVEL (PAUSAR RELOAD)"
    update.BackgroundColor3 = pref.autoUpdate and palette.success or palette.surface
    reload.BackgroundColor3 = pref.autoReload and palette.success or palette.surface
    stable.BackgroundColor3 = not pref.autoReload and pref.pin and pref.pin.channel=="stable" and palette.success or palette.surface
end
local function applyTheme(theme)
    readPalette(theme)
    panel.BackgroundColor3 = palette.background
    border.Color = palette.accent
    title.TextColor3 = palette.text
    status.TextColor3 = palette.text
    status.BackgroundColor3 = palette.surface
    caption.TextColor3 = palette.muted
    diagnostic.TextColor3 = palette.muted
    hide.BackgroundColor3 = palette.surface
    x.BackgroundColor3 = palette.danger
    check.BackgroundColor3 = palette.accent
    list.ScrollBarImageColor3 = palette.accent
    for _, b in ipairs({hide,x,update,reload,check,stable}) do
        b.TextColor3 = palette.text
    end
    showPrefs()
end
applyTheme(nil)
connect(hide.Activated, function()
    collapsed = not collapsed
    panel.Size = UDim2.fromOffset(320, collapsed and 40 or 430)
    clampHUD();saveHUD()
    hide.Text = collapsed and "+" or "-"
    for _, v in ipairs({status,update,reload,check,stable,diagnostic,caption,list}) do v.Visible = not collapsed end
    if collapsed then syncCoreHUD() else restoreCoreHUD() end
end)
local drag, start, original
connect(title.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag, start, original = i, i.Position, positionOf(panel)
    end
end)
connect(UIS.InputChanged, function(i)
    if drag and (i == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1
        and i.UserInputType == Enum.UserInputType.MouseMovement)) then
        local d = i.Position-start
        clampHUD(original.x+d.X,original.y+d.Y)
    end
end)
connect(UIS.InputEnded, function(i)
    if i == drag then drag = nil;saveHUD() end
end)

-- URLs sempre limitadas ao repositorio e a commits hexadecimais completos.
local function valid(v)
    return type(v) == "table" and type(v.id) == "string"
        and v.id:match("^V%d+$") ~= nil
        and type(v.ref) == "string" and #v.ref == 40 and v.ref:match("^%x+$") ~= nil
        and (v.channel == "stable" or v.channel == "test")
end
local function same(a,b)
    return a and b and a.id == b.id and a.ref == b.ref
end
local function validateManifest(m)
    if type(m) ~= "table" or m.schema ~= 1 or type(m.versions) ~= "table" then return nil end
    local seen, stableVersion, latest = {}, nil, -1
    for _, v in ipairs(m.versions) do
        if not valid(v) or seen[v.id] then return nil end
        seen[v.id] = true
        latest = math.max(latest,tonumber(v.id:sub(2)))
        if v.id == m.stable and v.channel == "stable" then stableVersion = v end
    end
    if not stableVersion then return nil end
    return {data=m, stable=stableVersion, latest=latest, count=#m.versions}
end
local function httpJSON(url,preferRequest)
    if preferRequest then
        local requestFn=(type(request)=="function" and request)
            or (type(http_request)=="function" and http_request)
            or (type(http)=="table" and type(http.request)=="function" and http.request)
            or (type(syn)=="table" and type(syn.request)=="function" and syn.request)
        if requestFn then
            local ok,response=pcall(requestFn,{Url=url,Method="GET",Headers={
                ["Cache-Control"]="no-cache, no-store, max-age=0",["Pragma"]="no-cache",
                ["Accept"]="application/json",["User-Agent"]="Kuro-Version-Manager"}})
            if ok and type(response)=="table" and tonumber(response.StatusCode or response.Status)==200 then
                local parsed=decode(response.Body or response.body)
                if parsed then return parsed end
            end
        end
    end
    local ok, raw = pcall(function() return game:HttpGet(url, true) end)
    if not ok then return nil end
    return decode(raw)
end
local function decodeBase64(value)
    if type(value)~="string" or #value>800000 then return nil end
    local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lookup={}
    for i=1,#alphabet do lookup[alphabet:sub(i,i)]=i-1 end
    local out,acc,bits={},0,0
    for i=1,#value do
        local ch=value:sub(i,i)
        if ch=="=" then break end
        local n=lookup[ch]
        if n~=nil then
            acc=acc*64+n;bits+=6
            if bits>=8 then
                bits-=8
                local power=2^bits
                out[#out+1]=string.char(math.floor(acc/power))
                acc=acc%power
            end
        elseif not ch:match("%s") then return nil end
    end
    return table.concat(out)
end
local function fresh(url)
    local separator = url:find("?",1,true) and "&" or "?"
    return url .. separator .. "t=" .. tostring(DateTime.now().UnixTimestampMillis)
end
local function fetchRaw(url,source,preferRequest)
    local result=validateManifest(httpJSON(fresh(url),preferRequest))
    if result then result.source=source end
    return result
end
local function apiAllowed(manual)
    local now=os.clock()
    while #apiCalls>0 and now-apiCalls[1]>=3600 do table.remove(apiCalls,1) end
    if now<apiBackoffUntil or #apiCalls>=API_HOURLY_BUDGET then return false end
    return now-lastAPI >= (manual and API_MANUAL_SECONDS or API_AUTO_SECONDS)
end
local function fetchAPI(manual)
    if not apiAllowed(manual) then return nil,"API intervalo/limite" end
    lastAPI=os.clock()
    table.insert(apiCalls,lastAPI)
    -- Contents le o proprio arquivo, sem depender do CDN raw.
    local contents=httpJSON(fresh(CONTENTS_API),true)
    if type(contents)=="table" and contents.encoding=="base64" then
        local raw=decodeBase64(contents.content)
        local result=raw and validateManifest(decode(raw))
        if result then
            result.source="API CONTENTS"
            lastApiManifest=result
            return result,"API Contents confirmada"
        end
    end
    if #apiCalls>=API_HOURLY_BUDGET then return nil,"API limite" end
    table.insert(apiCalls,os.clock())
    local entries=httpJSON(fresh(COMMITS_API),true)
    local commit=type(entries)=="table" and type(entries[1])=="table" and entries[1].sha
    if type(commit)~="string" or #commit~=40 or not commit:match("^%x+$") then
        -- API sem autenticacao pode limitar chamadas ou nao estar acessivel no executor.
        apiBackoffUntil=os.clock()+120
        return nil,"API indisponivel"
    end
    if commit==lastCommit and lastApiManifest and lastApiManifest.commit==commit then
        return lastApiManifest,"API confirmada"
    end
    -- Endereco fixado no commit que alterou versions.json: nao depende do cache de main.
    local result=fetchRaw(ROOT .. commit .. "/versions.json","API")
    if not result then
        result=validateManifest(httpJSON(ROOT .. commit .. "/versions.json"))
        if result then result.source="API" end
    end
    if not result then return nil,"API: manifesto inacessivel" end
    result.commit=commit
    lastCommit,lastApiManifest=commit,result
    return result,"API confirmada"
end
local function newestCandidate(a,b)
    if not a then return b end
    if not b then return a end
    if a.latest~=b.latest then return a.latest>b.latest and a or b end
    if a.count~=b.count then return a.count>b.count and a or b end
    -- No empate de versao/contagem, o commit verificado pela API tem prioridade.
    if b.source=="API" or b.source=="API CONTENTS" then return b end
    return a
end
local function fetchManifest(manual)
    local raw=fetchRaw(MANIFEST,"RAW",true)
    local alt=fetchRaw(MANIFEST_ALT,"REFS",true)
    local best=newestCandidate(raw,alt)
    if not best then
        best=validateManifest(httpJSON(MANIFEST))
        if best then best.source="RAW fallback" end
    end
    local api,apiStatus=fetchAPI(manual)
    best=newestCandidate(best,api)
    -- Uma resposta atrasada nunca deve fazer sumir uma versao ja encontrada.
    local previous=validateManifest(manifest)
    if not api and lastApiManifest then best=newestCandidate(best,lastApiManifest) end
    if previous and (not best or previous.latest>best.latest
        or (previous.latest==best.latest and previous.count>best.count)) then
        previous.source="CACHE LOCAL"
        best=previous
    end
    if not best then return nil,"manifesto inacessivel/invalido",apiStatus end
    lastManifestSource=best.source or "-"
    return best.data,best.stable,apiStatus,best.latest
end
local function fetchSource(v)
    local ok, code = pcall(function()
        return game:HttpGet(ROOT .. v.ref .. "/versions/" .. v.id .. ".lua", true)
    end)
    if not ok or type(code) ~= "string" or #code == 0 then return nil, "download falhou" end
    local compiled, fn, err = pcall(loadstring, code)
    if not compiled or type(fn) ~= "function" then return nil, tostring(err or fn) end
    return code, fn
end
local redraw
local function newestVersion()
    local latest
    for _,v in ipairs(manifest and manifest.versions or {}) do
        if not latest or tonumber(v.id:sub(2))>tonumber(latest.id:sub(2)) then latest=v end
    end
    return latest
end
local function remember(v,pin)
    pref.pin=pin and clone(v) or nil
    local newest=newestVersion()
    pref.pinAt=pin and newest and tonumber(newest.id:sub(2)) or nil
    pref.lastLoaded=clone(v)
    savePref()
end
local function transfer(state)
    if not state then return true end
    if type(env.KuroUniversalApplyState)~="function" then return false end
    local ok,err=pcall(env.KuroUniversalApplyState,state)
    if not ok then warn("[Kuro V5] continuidade:",err) end
    return ok
end
local function switch(v, pin)
    if busy or not running or not valid(v) then return end
    if same(active,v) and type(env.KuroKeyControllerStop) == "function" then
        remember(v,pin)
        showPrefs(); say("Atual: " .. v.id)
        return
    end
     busy = true
    serial += 1
    local ticket = serial
    say("Baixando " .. v.id .. "...")
    local code, fn = fetchSource(v)
    if not running or ticket ~= serial then busy = false; return end
    if not code then
        say("Erro " .. v.id .. ": " .. tostring(fn))
        blocked[v.ref] = true
        busy = false; return
    end
     local old, oldSource = active, activeSource
    local continuity=captureCore() or initialState
    local snapshot, archive = preserve()
    holdReloadSupport(continuity)
    local stopped, err = stopCore()
    if not stopped then
        say("Nao foi possivel encerrar: " .. tostring(err))
        releaseReloadSupportWhenSafe()
        busy = false; return
    end
    restore(snapshot, archive)
    say("Iniciando " .. v.id .. "...")
    local ok, problem = pcall(fn)
    if not running or ticket ~= serial then
        stopCore(); busy = false; return
    end
    if ok and type(env.KuroKeyControllerStop) == "function" then
        active, activeSource = clone(v), code
        local resumed=transfer(continuity)
        initialState=nil
        remember(v,pin)
        say("Atual: " .. v.id .. (pin and " | MANUAL" or " | AUTO") .. (continuity and (continuity.active or continuity.blockActive) and (resumed and " | ESTADO TRANSFERIDO" or " | SEM RETOMADA") or ""))
    else
        -- Rollback somente da inicializacao detectavel. Nao detecta
        -- automaticamente bugs de jogo apos o script iniciar.
        blocked[v.ref] = true
        local clean = stopCore()
        restore(snapshot, archive)
        active, activeSource = nil, nil
        if clean and oldSource then
            local compiled, previous = pcall(loadstring, oldSource)
            if compiled and type(previous) == "function" then
                local restored = pcall(previous)
                if restored and type(env.KuroKeyControllerStop) == "function" then
                    active, activeSource = old, oldSource
                    transfer(continuity)
                else stopCore() end
            end
        end
        say("Falha " .. v.id .. ": " .. tostring(problem or "sem hook de encerramento")
            .. (active and (" | Restaurada " .. active.id) or " | Sem versao ativa"))
    end
    syncCoreHUD()
    releaseReloadSupportWhenSafe()
    busy = false
    showPrefs()
    if redraw then redraw() end
end
redraw = function()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    if not manifest then return end
    local newest = table.clone(manifest.versions)
    table.sort(newest, function(a,b)
        return tonumber(a.id:sub(2)) > tonumber(b.id:sub(2))
    end)
    for i = 1, math.min(MAX_VISIBLE_VERSIONS, #newest) do
        local v = clone(newest[i])
        local current = same(active,v)
        local b = button(v.id .. "   /   " .. (v.channel == "stable" and "ESTAVEL" or "TESTE")
            .. (current and "   /   ATUAL" or ""), UDim2.new(), UDim2.new(1,-6,0,36), list)
        b.LayoutOrder = i
        b.BackgroundColor3 = current and palette.accent or palette.surface
        b.TextColor3 = current and palette.text or (v.channel == "test" and palette.warning or palette.text)
        b.Activated:Connect(function() task.spawn(switch, v, true) end)
    end
end
local function refresh(manual, initial, follow)
    if not running or busy then return end
    busy = true
    local m, s, apiStatus, latest = fetchManifest(manual)
    busy = false
    if not running then return end
    local clock=os.date("%H:%M:%S")
    if not m then
        diagnostic.Text=clock .. " | consulta falhou\n" .. tostring(apiStatus or "")
        say(tostring(s)); return
    end
    diagnostic.Text=clock .. " | V" .. tostring(latest) .. " | " .. lastManifestSource
        .. "\n" .. tostring(apiStatus or "")
        .. (lastCommit and (" | " .. lastCommit:sub(1,7)) or "")
    manifest = m
    applyTheme(nil) -- Kuro Nature; ignora tema legado escuro do manifesto.
    redraw()
    local newest=newestVersion() or s
    if follow then
        pref.autoReload=false
        savePref();showPrefs()
        switch(s,true)
        return
    end
    local desired=newest
    local pinValid=valid(pref.pin)
    if not pref.autoReload then
        if pinValid then desired=pref.pin
        elseif valid(pref.lastLoaded) then desired=pref.lastLoaded
        else desired=newest end
    elseif pinValid and tonumber(newest.id:sub(2))<=(tonumber(pref.pinAt) or -1) then
        desired=pref.pin
    end
    if not active or (pref.autoReload and not same(active,desired)) then
        if not blocked[desired.ref] then
            switch(desired,pinValid and same(desired,pref.pin))
        end
    elseif same(active,desired) then
        say("Atual: "..active.id .. (pref.autoReload and " | AUTO RELOAD ON" or " | MANUAL"))
    else
        say("Nova versao: "..newest.id.." | RELOAD OFF")
    end
end
connect(update.Activated,function()
    pref.autoUpdate = not pref.autoUpdate; savePref(); showPrefs()
end)
connect(reload.Activated,function()
    pref.autoReload = not pref.autoReload
    if pref.autoReload then pref.pin=nil;pref.pinAt=nil end
    savePref(); showPrefs()
    if pref.autoReload then task.spawn(refresh,true,false,false) end
end)
connect(check.Activated,function() table.clear(blocked); task.spawn(refresh,true,false,false) end)
connect(stable.Activated,function() table.clear(blocked); task.spawn(refresh,true,false,true) end)
close = function()
    if not running then return end
    running = false
    serial += 1
    preserve()
    saveHUD()
    stopCore()
    clearReloadBridge()
    restoreCoreHUD()
    for _, c in ipairs(links) do pcall(function() c:Disconnect() end) end
    table.clear(links)
    gui:Destroy()
    if env.KuroVersionManagerStop == close then env.KuroVersionManagerStop = nil end
end
env.KuroVersionManagerStop = close
connect(x.Activated,close)
task.spawn(function()
    refresh(true,true,false)
    local last = os.clock()
    while running do
        task.wait(1)
        if not running then break end
        syncCoreHUD()
        if active and not busy and type(env.KuroKeyControllerStop) ~= "function" then
            close() -- .delete / X do core nao deve relancar o script
            break
        end
        if pref.autoUpdate and not busy and os.clock()-last >= CHECK_SECONDS then
            last = os.clock()
            refresh(false,false,false)
        end
    end
end)
