-- Kuro Controller | Loader V12 - tema Kuro Nature; consulta de catalogo por commit e alternativas sem cache
-- Atualizar lista nao reinicia scripts. Selecione a nova versao manualmente.
-- Use somente em experiencias autorizadas. Leia REQUIREMENTS.md e projects.json.
-- O gerenciador V9 de Islands permanece intacto; nenhum projeto inicia sozinho.
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local UIS=game:GetService("UserInputService")
local W=workspace
local me=Players.LocalPlayer
local env=type(getgenv)=="function" and getgenv() or _G
local ROOT="https://raw.githubusercontent.com/kurofunways-cpu/Kuro-Controller/"
local parent=me:WaitForChild("PlayerGui")
if type(gethui)=="function" then local ok,p=pcall(gethui);if ok and p then parent=p end end
if type(env.KuroProjectMenuStop)=="function" then pcall(env.KuroProjectMenuStop) end
local alive,busy=true,false
local catalog,selected
local catalogSource,activeEntry
local refreshSerial=0
local API="https://api.github.com/repos/kurofunways-cpu/Kuro-Controller/commits?sha=main&path=projects.json&per_page=1"
local connections={}
local function connect(sig,fn) local c=sig:Connect(fn);table.insert(connections,c);return c end
local gui=Instance.new("ScreenGui")
gui.Name="KuroProjectMenu";gui.ResetOnSpawn=false;gui.DisplayOrder=55;gui.Parent=parent
local panel=Instance.new("Frame",gui)
panel.Size=UDim2.fromOffset(300,290);panel.Position=UDim2.new(1,-312,0,16)
panel.BackgroundColor3=Color3.fromRGB(248,251,247);panel.BorderSizePixel=0;panel.Active=true
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,14)
local edge=Instance.new("UIStroke",panel);edge.Color=Color3.fromRGB(159,212,139);edge.Thickness=1
local scale=Instance.new("UIScale",panel)
local function clamp()
 local cam=W.CurrentCamera;local v=cam and cam.ViewportSize or Vector2.new(800,600)
 scale.Scale=math.min(1,v.X/300,v.Y/290)
 local p=panel.AbsolutePosition
 panel.Position=UDim2.fromOffset(math.clamp(p.X,0,math.max(0,v.X-300*scale.Scale)),math.clamp(p.Y,0,math.max(0,v.Y-290*scale.Scale)))
end
local function label(t,x,y,w,h)
 local l=Instance.new("TextLabel",panel);l.Text=t;l.Position=UDim2.fromOffset(x,y);l.Size=UDim2.fromOffset(w,h)
 l.BackgroundTransparency=1;l.TextColor3=Color3.fromRGB(32,69,43);l.Font=Enum.Font.Gotham;l.TextSize=13;l.TextWrapped=true;return l
end
local function button(t,x,y,w,h,holder)
 local b=Instance.new("TextButton",holder or panel);b.Text=t;b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(w,h)
 b.BackgroundColor3=Color3.fromRGB(230,241,226);b.TextColor3=Color3.fromRGB(32,69,43);b.Font=Enum.Font.GothamBold;b.TextSize=13;b.TextWrapped=true;b.BorderSizePixel=0
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,8);return b
end
local title=label("Kuro | Projetos V12",10,4,242,30);title.Active=true;title.Font=Enum.Font.GothamBold
local x=button("×",260,5,32,28);x.BackgroundColor3=Color3.fromRGB(247,211,207)
title.TextSize=16
local category=label("SCRIPTS",12,39,276,24)
local status=label("Escolha um projeto. Nenhum inicia automaticamente.",12,224,276,58)
local back=button("SCRIPTS / VOLTAR",12,187,136,31)
local refresh=button("ATUALIZAR LISTA",152,187,136,31);refresh.BackgroundColor3=Color3.fromRGB(182,226,162)
local list=Instance.new("ScrollingFrame",panel)
list.Position=UDim2.fromOffset(12,66);list.Size=UDim2.fromOffset(276,113);list.BackgroundTransparency=1
list.BorderSizePixel=0;list.ScrollBarThickness=4;list.CanvasSize=UDim2.new();list.AutomaticCanvasSize=Enum.AutomaticSize.Y
local layout=Instance.new("UIListLayout",list);layout.Padding=UDim.new(0,5);layout.SortOrder=Enum.SortOrder.LayoutOrder
local function say(t) if alive then status.Text=t end end
local drag,dragStart,frameStart
connect(title.InputBegan,function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=i;dragStart=i.Position;frameStart=panel.AbsolutePosition end
end)
connect(UIS.InputChanged,function(i)
 if drag and (i==drag or i.UserInputType==Enum.UserInputType.MouseMovement) then
  local d=i.Position-dragStart;panel.Position=UDim2.fromOffset(frameStart.X+d.X,frameStart.Y+d.Y);clamp()
 end
end)
connect(UIS.InputEnded,function(i) if i==drag then drag=nil end end)
connect(gui:GetPropertyChangedSignal("AbsoluteSize"),clamp)
task.defer(clamp)
-- Nenhuma troca de projeto transfere estado ativo para outro script.
local hooks={"KuroVersionManagerStop","KuroKeyControllerStop","KuroMountMonitorStop","KuroDepthTestStop","KuroProjectScriptStop"}
local function stopExisting()
 for _,name in ipairs(hooks) do
  local fn=env[name]
  if type(fn)=="function" then
   local ok,err=pcall(fn)
   if not ok or type(env[name])=="function" then return false,name..": "..tostring(err or "nao encerrou") end
  end
 end
 return true
end
-- Nao remover um apoio local que ainda esteja sustentando o personagem ao trocar.
local function standingOnLocalSupport()
 local c=me.Character;local r=c and c:FindFirstChild("HumanoidRootPart")
 if not r then return false end
 local names={"KuroUniversalSafetyPlatform","KuroVersionReloadSupport","KuroDepthLocalPlatform","KuroDepthManualPlatform"}
 local supports={}
 for _,name in ipairs(names) do
  local p=W:FindFirstChild(name)
  if p and p:IsA("BasePart") and p.CanCollide then table.insert(supports,p) end
 end
 local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={c};q.RespectCanCollide=true
 local hit=W:Raycast(r.Position,Vector3.new(0,-8,0),q)
 if not hit or not table.find(supports,hit.Instance) then return false end
 local ex={c};for _,p in ipairs(supports) do table.insert(ex,p) end
 q.FilterDescendantsInstances=ex
 local real=W:Raycast(r.Position,Vector3.new(0,-8,0),q)
 return not real or real.Normal.Y<0.65 or real.Position.Y<hit.Position.Y-0.5
end
local function validScript(s)
 return type(s)=="table" and type(s.name)=="string" and type(s.id)=="string"
  and type(s.path)=="string" and s.path:match("^projects/[a-z0-9_/%-]+/[%w_%-]+%.lua$")
  and not s.path:find("..",1,true) and type(s.ref)=="string" and #s.ref==40 and s.ref:match("^%x+$")
  and (s.kind=="versions" or s.kind=="depth" or s.kind=="project")
end
local function loadScript(s)
 if busy or not alive or not validScript(s) then return end
 if s.kind=="versions" and type(env.KuroVersionManagerStop)=="function" then say("Gerenciador de versoes ja aberto.");return end
 if standingOnLocalSupport() then say("Retorne ao piso real antes de trocar de script.");return end
 busy=true;say("Baixando "..s.name.."...")
 local ok,code=pcall(function() return game:HttpGet(ROOT..s.ref.."/"..s.path) end)
 if not alive then busy=false;return end
 if not ok or type(code)~="string" then busy=false;say("Falha ao baixar. Script anterior mantido.");return end
 local compiled,fn,err=pcall(loadstring,code)
 if not compiled or type(fn)~="function" then busy=false;say("Falha de compilacao: "..tostring(err or fn));return end
 if standingOnLocalSupport() then busy=false;say("Retorne ao piso real antes de trocar.");return end
 local stopped,why=stopExisting()
 if not stopped then busy=false;say("Nao foi possivel encerrar: "..why);return end
 local ran,problem=pcall(fn)
 local expected=s.kind=="versions" and "KuroVersionManagerStop" or s.kind=="depth" and "KuroDepthTestStop" or "KuroProjectScriptStop"
 if not alive then stopExisting();busy=false;return end
 if ran and type(env[expected])=="function" then activeEntry=s;say("Aberto: "..s.name)
 else activeEntry=nil;stopExisting();say("Falha ao iniciar: "..tostring(problem or "hook ausente")) end
 busy=false
end
local function draw()
 for _,o in ipairs(list:GetChildren()) do if o:IsA("TextButton") then o:Destroy() end end
 category.Text=selected and ("SCRIPTS / "..selected.name) or "SCRIPTS"
 if not catalog then return end
 local entries=selected and selected.scripts or catalog.projects
 if #entries==0 then say("Projeto reservado. Nenhum script publicado.");return end
 for i,item in ipairs(entries) do
  local b=button(item.name,0,0,270,34,list);b.LayoutOrder=i
  b.Activated:Connect(function()
   if busy then return end
   if selected then task.spawn(loadScript,item) else selected=item;draw() end
  end)
 end
end
-- Consulta a API de commits e carrega o JSON pelo SHA imutavel.
-- Alternativas raw com nonce ajudam quando o executor/CDN mantem cache.
-- A revisao do catalogo deve subir em toda publicacao futura.
local function decodeCatalog(url)
 local ok,d=pcall(function() return Http:JSONDecode(game:HttpGet(url,true)) end)
 if not ok or type(d)~="table" then return nil end
 return d
end
local function validCatalog(data)
 if type(data)~="table" or data.schema~=1 or type(data.projects)~="table" then return false end
 if data.revision~=nil and (type(data.revision)~="number" or data.revision<0 or data.revision%1~=0) then return false end
 local seen={}
 for _,p in ipairs(data.projects) do
  if type(p)~="table" or type(p.id)~="string" or type(p.name)~="string" or type(p.scripts)~="table" or seen[p.id] then return false end
  seen[p.id]=true
  local ids={}
  for _,s in ipairs(p.scripts) do
   if not validScript(s) or ids[s.id] then return false end
   ids[s.id]=true
  end
 end
 return #data.projects>0
end
local function depthVersion(data)
 for _,p in ipairs(data.projects) do
  if p.id=="islands" then
   for _,s in ipairs(p.scripts) do
    if s.id=="depth" then return tonumber(tostring(s.latest):match("^V(%d+)$")) or 0 end
   end
  end
 end
 return 0
end
local function compare(a,b)
 local ar,br=a.revision or 0,b.revision or 0
 if ar~=br then return ar>br end
 return depthVersion(a)>depthVersion(b)
end
local function refreshCatalog()
 if busy or not alive then return end
 busy=true;refreshSerial+=1
 say("Consultando GitHub...")
 local nonce=tostring(os.time()).."_"..tostring(math.floor(os.clock()*1000)).."_"..refreshSerial
 local best,source
 local function consider(d,label)
  if validCatalog(d) and (not best or compare(d,best)) then best,source=d,label end
 end
 local commits=decodeCatalog(API.."&_kuro="..nonce)
 local commit=commits and commits[1] and commits[1].sha
 if type(commit)=="string" and #commit==40 and commit:match("^%x+$") then
  consider(decodeCatalog(ROOT..commit.."/projects.json"),"Git "..commit:sub(1,7))
 end
 if alive then consider(decodeCatalog(ROOT.."main/projects.json?_kuro="..nonce),"raw main") end
 if alive then consider(decodeCatalog(ROOT.."refs/heads/main/projects.json?_kuro="..nonce),"raw refs") end
 busy=false
 if not alive then return end
 if not best then say("Consulta falhou. Lista anterior mantida; tente novamente.");return end
 if catalog and compare(catalog,best) then say("GitHub retornou lista antiga; mantive a mais nova.");return end
 local previous=selected and selected.id
 catalog=best;catalogSource=source;selected=nil
 for _,p in ipairs(catalog.projects) do if p.id==previous then selected=p end end
 draw()
 local message="Catalogo r"..tostring(catalog.revision or 0).." | Islands V"..depthVersion(catalog).." | "..catalogSource
 if activeEntry then message=message.."\nAberto: "..activeEntry.name..". Selecione a nova versao para trocar."
 else message=message.."\nSelecione o script para abrir." end
 say(message)
end
connect(back.Activated,function() if not busy then selected=nil;draw();say("Escolha um projeto.") end end)
connect(refresh.Activated,function() task.spawn(refreshCatalog) end)
local function closeMenu()
 if not alive then return end
 alive=false
 for _,c in ipairs(connections) do c:Disconnect() end
 gui:Destroy()
 if env.KuroProjectMenuStop==closeMenu then env.KuroProjectMenuStop=nil end
end
env.KuroProjectMenuStop=closeMenu
connect(x.Activated,function()
 if busy then say("Aguarde o fim da troca.");return end
 if standingOnLocalSupport() then say("Retorne ao piso real antes de fechar.");return end
 local ok,err=stopExisting();if not ok then say(err);return end
 closeMenu()
end)
task.spawn(refreshCatalog)
