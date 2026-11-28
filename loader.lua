-- Kuro Controller | Version Manager v1
-- DOCUMENTACAO: README.md, CHANGELOG.md, versions.json no repositorio.
-- Este HUD e independente do HUD de diagnostico das versoes antigas.
-- As versoes originais ficam intactas, cada uma fixada a um commit Git.
-- Nao coloque tokens, senhas ou credenciais neste arquivo.
-- ATENCAO: auto reload executa codigo publicado pelo dono do repositorio.
-- Desligue Auto Reload se desejar revisar cada atualizacao.
-- O loader nao sincroniza preferencias entre dispositivos.
-- .delete do controlador encerra tambem este gerenciador (ver watchdog).
-- Teste no ambiente autorizado antes de promover uma versao a stable.

local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local me = Players.LocalPlayer
local env = type(getgenv) == "function" and getgenv() or nil
assert(type(env) == "table", "O gerenciador exige getgenv")
assert(type(loadstring) == "function", "loadstring indisponivel")

local ROOT = "https://raw.githubusercontent.com/kurofunways-cpu/Kuro-Controller/"
local MANIFEST = ROOT .. "main/versions.json"
local PREF = "Kuro_Version_Manager_Settings.json"
local CORE = "Kuro_Key_Controller_V7_Settings.json"
local BACKUP = "Kuro_Version_Manager_CoreBackup.json"
local CHECK_SECONDS = 120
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

-- Encerra o gerenciador anterior antes de criar o novo HUD.
if type(env.KuroVersionManagerStop) == "function" then
    pcall(env.KuroVersionManagerStop)
end

local parent = me:WaitForChild("PlayerGui")
if type(gethui) == "function" then
    local ok, value = pcall(gethui)
    if ok and value then parent = value end
end
local gui = Instance.new("ScreenGui")
gui.Name = "KuroVersionManager"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = parent
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(290, 350)
panel.Position = UDim2.new(0, 12, 0.25, 0)
panel.BackgroundColor3 = Color3.fromRGB(25, 29, 40)
panel.Active = true
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
local function label(text, pos, size)
    local t = Instance.new("TextLabel")
    t.Text = text
    t.Size = size
    t.Position = pos
    t.BackgroundTransparency = 1
    t.TextColor3 = Color3.new(1,1,1)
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
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(51, 66, 92)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = container or panel
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end
local function connect(sig, callback)
    local c = sig:Connect(callback)
    table.insert(links, c)
    return c
end
local title = label("VERSOES | KURO", UDim2.fromOffset(8,0), UDim2.fromOffset(205,35))
title.Active = true
local hide = button("-", UDim2.fromOffset(219,4), UDim2.fromOffset(30,28))
local x = button("X", UDim2.fromOffset(254,4), UDim2.fromOffset(30,28))
x.BackgroundColor3 = Color3.fromRGB(155,50,60)
local status = label("Iniciando...", UDim2.fromOffset(8,40), UDim2.fromOffset(274,52))
local update = button("", UDim2.fromOffset(8,96), UDim2.fromOffset(134,32))
local reload = button("", UDim2.fromOffset(148,96), UDim2.fromOffset(134,32))
local check = button("VERIFICAR AGORA", UDim2.fromOffset(8,134), UDim2.fromOffset(274,32))
local stable = button("SEGUIR ESTAVEL", UDim2.fromOffset(8,172), UDim2.fromOffset(274,32))
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.fromOffset(274,136)
list.Position = UDim2.fromOffset(8,210)
list.BackgroundTransparency = 1
list.ScrollBarThickness = 5
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.fromOffset(0,0)
list.Parent = panel
local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0,4)
local collapsed = false
local function say(t)
    if running then status.Text = tostring(t) end
    print("[Kuro Versions] " .. tostring(t))
end
local function showPrefs()
    update.Text = "AUTO UPDATE: " .. (pref.autoUpdate and "ON" or "OFF")
    reload.Text = "AUTO RELOAD: " .. (pref.autoReload and "ON" or "OFF")
    stable.Text = pref.pin and "VOLTAR AO CANAL ESTAVEL" or "CANAL ESTAVEL ATIVO"
end
showPrefs()
connect(hide.Activated, function()
    collapsed = not collapsed
    panel.Size = UDim2.fromOffset(290, collapsed and 36 or 350)
    hide.Text = collapsed and "+" or "-"
    for _, v in ipairs({status,update,reload,check,stable,list}) do v.Visible = not collapsed end
end)
local drag, start, original
connect(title.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag, start, original = i, i.Position, panel.Position
    end
end)
connect(UIS.InputChanged, function(i)
    if drag and (i == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1
        and i.UserInputType == Enum.UserInputType.MouseMovement)) then
        local d = i.Position-start
        panel.Position = UDim2.new(original.X.Scale,original.X.Offset+d.X,original.Y.Scale,original.Y.Offset+d.Y)
    end
end)
connect(UIS.InputEnded, function(i)
    if i == drag then drag = nil end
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
local function fetchManifest()
    local ok, raw = pcall(function() return game:HttpGet(MANIFEST, true) end)
    local m = ok and decode(raw)
    if not m or m.schema ~= 1 or type(m.versions) ~= "table" then
        return nil, "manifesto inacessivel/invalido"
    end
    local seen, stableVersion = {}, nil
    for _, v in ipairs(m.versions) do
        if not valid(v) or seen[v.id] then return nil, "versao invalida/duplicada" end
        seen[v.id] = true
        if v.id == m.stable and v.channel == "stable" then stableVersion = v end
    end
    if not stableVersion then return nil, "canal estavel nao encontrado" end
    return m, stableVersion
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
local function switch(v, pin)
    if busy or not running or not valid(v) then return end
    if same(active,v) and type(env.KuroKeyControllerStop) == "function" then
        pref.pin = pin and clone(v) or nil
        savePref(); showPrefs(); say("Atual: " .. v.id)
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
    local snapshot, archive = preserve()
    local stopped, err = stopCore()
    if not stopped then
        say("Nao foi possivel encerrar: " .. tostring(err))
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
        pref.pin = pin and clone(v) or nil
        savePref()
        say("Atual: " .. v.id .. (pin and " | FIXADA" or " | ESTAVEL"))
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
                else stopCore() end
            end
        end
        say("Falha " .. v.id .. ": " .. tostring(problem or "sem hook de encerramento")
            .. (active and (" | Restaurada " .. active.id) or " | Sem versao ativa"))
    end
    busy = false
    showPrefs()
    if redraw then redraw() end
end
redraw = function()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    if not manifest then return end
    for _, entry in ipairs(manifest.versions) do
        local v = clone(entry)
        local b = button(v.id .. " | " .. (v.channel == "stable" and "ESTAVEL" or "TESTE")
            .. (same(active,v) and " | ATUAL" or ""), UDim2.new(), UDim2.new(1,-6,0,34), list)
        b.Activated:Connect(function() task.spawn(switch, v, true) end)
    end
end
local function refresh(manual, initial, follow)
    if not running or busy then return end
    busy = true
    local m, s = fetchManifest()
    busy = false
    if not running then return end
    if not m then say(tostring(s)); return end
    manifest = m
    redraw()
    if follow then pref.pin = nil; savePref(); showPrefs() end
    local desired = pref.pin
    if not valid(desired) then desired = s end
    if initial or follow then
        switch(desired, valid(pref.pin))
    elseif pref.pin then
        say("Versao fixada: " .. tostring(pref.pin.id))
    elseif not same(active,s) then
        if (manual or pref.autoReload) and not blocked[s.ref] then
            switch(s,false)
        else
            say("Nova estavel: " .. s.id .. " | selecione na lista")
        end
    else say("Atualizado: " .. s.id) end
end
connect(update.Activated,function()
    pref.autoUpdate = not pref.autoUpdate; savePref(); showPrefs()
end)
connect(reload.Activated,function()
    pref.autoReload = not pref.autoReload; savePref(); showPrefs()
end)
connect(check.Activated,function() table.clear(blocked); task.spawn(refresh,true,false,false) end)
connect(stable.Activated,function() table.clear(blocked); task.spawn(refresh,true,false,true) end)
close = function()
    if not running then return end
    running = false
    serial += 1
    preserve()
    savePref()
    stopCore()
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
