-- Islands Recomeço | V1 | protótipo independente
-- Use somente em experiências nas quais você tem autorização.
-- Primeiro teste: uma árvore marcada, sem deslocamento automático.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local W=workspace
local me=Players.LocalPlayer
local mouse=me:GetMouse()
local vim
pcall(function() vim=game:GetService("VirtualInputManager") end)
local env=type(getgenv)=="function" and getgenv() or _G
if type(env.IslandsRestartStop)=="function" then pcall(env.IslandsRestartStop) end
local gui=Instance.new("ScreenGui")
gui.Name="IslandsRestartV1";gui.ResetOnSpawn=false
gui.Parent=me:WaitForChild("PlayerGui")
local panel=Instance.new("Frame",gui)
panel.Size=UDim2.fromOffset(256,206)
panel.Position=UDim2.new(0,12,0.2,0)
panel.BackgroundColor3=Color3.fromRGB(33,33,33)
panel.BorderSizePixel=0
local function label(parent,t,x,y,w,h)
 local l=Instance.new("TextLabel",parent)
 l.Position=UDim2.fromOffset(x,y);l.Size=UDim2.fromOffset(w,h)
 l.BackgroundTransparency=1;l.TextColor3=Color3.fromRGB(235,235,235)
 l.Font=Enum.Font.Gotham;l.TextSize=12;l.TextWrapped=true;l.Text=t
 return l
end
local function button(parent,t,x,y,w,h)
 local b=Instance.new("TextButton",parent)
 b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(w,h)
 b.BackgroundColor3=Color3.fromRGB(60,60,60);b.BorderSizePixel=0
 b.TextColor3=Color3.fromRGB(245,245,245);b.TextSize=12;b.Font=Enum.Font.Gotham;b.Text=t
 return b
end
local title=label(panel,"Islands | V1",8,0,174,30)
title.TextXAlignment=Enum.TextXAlignment.Left;title.Font=Enum.Font.GothamBold
local mini=button(panel,"−",188,3,30,24)
local close=button(panel,"X",222,3,30,24)
local body=Instance.new("Frame",panel)
body.Position=UDim2.fromOffset(0,30);body.Size=UDim2.fromOffset(256,176);body.BackgroundTransparency=1
local mark=button(body,"MARCAR ÁRVORE / BASE",8,4,240,28)
local function field(y,caption)
 local l=label(body,caption,8,y,52,26);l.TextXAlignment=Enum.TextXAlignment.Left
 local b=Instance.new("TextBox",body)
 b.Position=UDim2.fromOffset(64,y);b.Size=UDim2.fromOffset(184,26)
 b.BackgroundColor3=Color3.fromRGB(48,48,48);b.BorderSizePixel=0
 b.TextColor3=Color3.fromRGB(240,240,240);b.PlaceholderColor3=Color3.fromRGB(170,170,170)
 b.Font=Enum.Font.Gotham;b.TextSize=11;b.Text="";b.PlaceholderText="Nome exato da Tool";b.ClearTextOnFocus=false
 return b
end
local blockName=field(36,"Bloco")
local seedName=field(66,"Muda")
local start=button(body,"INICIAR",8,98,240,28)
local status=label(body,"Marque a árvore e o bloco abaixo.",8,130,240,42)
status.TextSize=11
local alive,busy,active,collapsed=true,false,false,false
local generation,selection=0,0
local links={}
local tree,base,baseOwner
local saved,held
local function connect(sig,fn)
 local c=sig:Connect(fn);table.insert(links,c);return c
end
local function say(t) if alive then status.Text=t end end
local function owner(part)
 local p=part and part.Parent
 if p and p:IsA("Model") then
  local _,size=p:GetBoundingBox()
  if size.Magnitude<=40 and not p:FindFirstChildOfClass("Humanoid") then return p end
 end
 return part
end
local function exists(obj) return obj and obj:IsDescendantOf(W) end
local function belongs(p,obj) return p and obj and (p==obj or p:IsDescendantOf(obj)) end
local function localCharacter()
 local c=me.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return c,h,r end
end
local function valid(t,c) return alive and active and generation==t and me.Character==c and localCharacter()~=nil end
local function release()
 local p=held;held=nil
 if p and vim then pcall(function() vim:SendMouseButtonEvent(p.x,p.y,0,false,game,0) end) end
end
local function stop()
 active=false;generation+=1;selection=0;release()
 if alive then start.Text="INICIAR" end
end
local function ray(origin,direction,c)
 local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude
 q.FilterDescendantsInstances={c};q.IgnoreWater=true
 return W:Raycast(origin,direction,q)
end
local function nearby(pos,size,c)
 local q=OverlapParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={c}
 return W:GetPartBoundsInBox(CFrame.new(pos),size,q)
end
local function onBase(p)
 local q=base.CFrame:PointToObjectSpace(p)
 return math.abs(q.X)<=base.Size.X/2+0.8 and math.abs(q.Z)<=base.Size.Z/2+0.8
  and q.Y>=base.Size.Y/2-1 and q.Y<=base.Size.Y/2+18
end
connect(mark.Activated,function()
 if busy then return end
 tree=nil;base=nil;baseOwner=nil;saved=nil
 selection=1;say("Clique no tronco da árvore (sem ferramenta).")
end)
connect(UIS.InputBegan,function(i,processed)
 if not alive or busy or selection==0 or processed then return end
 if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
 local c,h,r=localCharacter();local cam=W.CurrentCamera
 if not c or not cam then return end
 local pos=i.UserInputType==Enum.UserInputType.Touch and i.Position or UIS:GetMouseLocation()
 local cr=cam:ScreenPointToRay(pos.X,pos.Y)
 local hit=ray(cr.Origin,cr.Direction*30,c)
 local part=hit and hit.Instance
 if not part or not part:IsA("BasePart") or (hit.Position-r.Position).Magnitude>9 then say("Aproxime-se do alvo.");return end
 if selection==1 then
  tree=owner(part);saved={trunk=part,treeName=tree.Name,treePartName=part.Name}
  selection=2;say("Clique no bloco diretamente abaixo.")
 else
  if not exists(tree) or belongs(part,tree) then say("Escolha o bloco, não a árvore.");return end
  base=part;baseOwner=owner(part)
  if belongs(saved.trunk,baseOwner) or not onBase(saved.trunk.Position) then base=nil;baseOwner=nil;say("Bloco não está sob o tronco.");return end
  if math.abs(part.CFrame.UpVector.Y)<0.99 then base=nil;baseOwner=nil;say("Escolha um bloco horizontal.");return end
  saved.cf=part.CFrame;saved.size=part.Size;saved.name=part.Name;saved.ownerName=baseOwner.Name
  selection=0;say("Marcado. Equipe a ferramenta de quebra.")
 end
end)
local function equipped(c) return c:FindFirstChildOfClass("Tool") end
local function equipExact(t,c,h,name)
 if not valid(t,c) then return nil end
 local e=equipped(c)
 if e and e.Name==name then return e end
 local bag=me:FindFirstChildOfClass("Backpack")
 local found=bag and bag:FindFirstChild(name)
 if not found or not found:IsA("Tool") then return nil end
 pcall(function() h:EquipTool(found) end)
 local deadline=os.clock()+1.2
 repeat
  if not valid(t,c) then return nil end
  if equipped(c)==found then return found end
  Run.Heartbeat:Wait()
 until os.clock()>=deadline
 return nil
end
local function click(t,c,r,point,obj,tool)
 if not valid(t,c) or equipped(c)~=tool or not vim or (point-r.Position).Magnitude>7 then return false end
 local cam=W.CurrentCamera;if not cam then return false end
 local p,visible=cam:WorldToScreenPoint(point)
 if not visible or p.Z<=0 then return false end
 local x,y=math.floor(p.X+0.5),math.floor(p.Y+0.5)
 local pp,ps=panel.AbsolutePosition,panel.AbsoluteSize
 if x>=pp.X and x<=pp.X+ps.X and y>=pp.Y and y<=pp.Y+ps.Y then return false end
 local cr=cam:ScreenPointToRay(x,y)
 local hit=ray(cr.Origin,cr.Direction*((point-cr.Origin).Magnitude+0.6),c)
 if not hit or not belongs(hit.Instance,obj) then return false end
 if not pcall(function() vim:SendMouseMoveEvent(x,y,game) end) then return false end
 Run.RenderStepped:Wait()
 if not valid(t,c) or equipped(c)~=tool or not exists(obj) then return false end
 if not belongs(mouse.Target,obj) then return false end
 held={x=x,y=y}
 local ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
 local deadline=os.clock()+0.15
 repeat Run.Heartbeat:Wait() until not valid(t,c) or os.clock()>=deadline
 release()
 return ok and valid(t,c)
end
local function visibleFace(part,c,r)
 local cam=W.CurrentCamera;if not cam then return nil end
 for _,axis in ipairs({Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis,Vector3.yAxis}) do
  local p=part.CFrame:PointToWorldSpace(Vector3.new(axis.X*part.Size.X/2,axis.Y*part.Size.Y/2,axis.Z*part.Size.Z/2))
  local v=p-cam.CFrame.Position
  if v.Magnitude>0.01 and (p-r.Position).Magnitude<=7 then
   local hit=ray(cam.CFrame.Position,v.Unit*(v.Magnitude+0.3),c)
   if hit and hit.Instance==part then return hit.Position end
  end
 end
end
local function restored(c)
 for _,p in ipairs(nearby(saved.cf.Position,saved.size*0.7,c)) do
  if p~=base and p.Name==saved.name and owner(p).Name==saved.ownerName
   and (p.Position-saved.cf.Position).Magnitude<0.3 and (p.Size-saved.size).Magnitude<0.3 then return p end
 end
end
local function supportFace(c,r)
 local cf,size=saved.cf,saved.size
 for _,d in ipairs({Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis,-Vector3.yAxis}) do
  local edge=cf:PointToWorldSpace(Vector3.new(d.X*size.X/2,d.Y*size.Y/2,d.Z*size.Z/2))
  local n=cf:VectorToWorldSpace(d)
  local hit=ray(edge-n*0.12,n*0.7,c)
  if hit and hit.Instance:IsA("BasePart") and hit.Normal:Dot(-n)>0.9 and (hit.Position-r.Position).Magnitude<=7 then
   return hit.Position,hit.Instance
  end
 end
end
local function waitFor(t,c,seconds,fn)
 local deadline=os.clock()+seconds
 repeat
  if not valid(t,c) then return nil end
  local result=fn();if result then return result end
  Run.Heartbeat:Wait()
 until os.clock()>=deadline
end
local function execute(t,c,h,r,blockToolName,saplingToolName)
 if not exists(tree) or not exists(base) then return "Marque novamente." end
 local pick=equipped(c)
 if not pick then return "Equipe a ferramenta de quebra." end
 if pick.Name==blockToolName or pick.Name==saplingToolName then return "Equipe a ferramenta de quebra correta." end
 if not vim then return "Entrada automática indisponível." end
 local foot=r.Position.Y-h.HipHeight-r.Size.Y/2
 local fp=ray(r.Position,Vector3.new(0,-(h.HipHeight+r.Size.Y/2+1),0),c)
 if fp and belongs(fp.Instance,baseOwner) then return "Saia de cima do bloco marcado." end
 if math.abs(foot-saved.cf.Position.Y)>8 or (r.Position-saved.cf.Position).Magnitude>7 then return "Aproxime-se do bloco." end
 -- Confirma uma face de reposição antes de iniciar a quebra.
 local supportPoint,support=supportFace(c,r)
 if not supportPoint then return "Sem bloco vizinho para reposição." end
 say("1/3 | Quebrando a base...")
 local deadline=os.clock()+15
 while valid(t,c) and exists(base) and os.clock()<deadline do
  if equipped(c)~=pick then return "Ferramenta mudou. Pare e confira." end
  local point=visibleFace(base,c,r)
  if not point or not click(t,c,r,point,base,pick) then return "Base sem mira segura. Confira o bloco." end
  task.wait(0.12)
 end
 if not valid(t,c) then return "Parado. Confira o local." end
 if exists(base) then return "Quebra não confirmada." end
 if not waitFor(t,c,4,function() return not exists(tree) end) then return "Base removida; árvore não confirmou. Reponha manualmente." end
 say("2/3 | Repondo o bloco...")
 local blockTool=waitFor(t,c,4,function() return equipExact(t,c,h,blockToolName) end)
 if not blockTool then return "Base removida; bloco não encontrado. Reponha manualmente." end
 if not exists(support) then return "Apoio vizinho mudou. Reponha manualmente." end
 if not click(t,c,r,supportPoint,support,blockTool) then return "Base removida; reposição não enviada. Confira." end
 local newBase=waitFor(t,c,5,function() return restored(c) end)
 if not newBase then return "Reposição não confirmada. Não vou repetir o clique." end
 say("3/3 | Plantando a muda...")
 local seed=waitFor(t,c,4,function() return equipExact(t,c,h,saplingToolName) end)
 if not seed then return "Bloco reposto; muda não encontrada." end
 local top=newBase.CFrame:PointToWorldSpace(Vector3.new(0,newBase.Size.Y/2,0))
 local before={}
 for _,p in ipairs(nearby(top+Vector3.new(0,2,0),Vector3.new(saved.size.X,4,saved.size.Z),c)) do before[p]=true end
 if not click(t,c,r,top,newBase,seed) then return "Bloco reposto; plantio não enviado." end
 local plant=waitFor(t,c,5,function()
  for _,p in ipairs(nearby(top+Vector3.new(0,2,0),Vector3.new(saved.size.X,4,saved.size.Z),c)) do
   if not before[p] and p~=newBase then
    local obj=owner(p)
    if obj.Name==saved.treeName or obj.Name==saplingToolName then return obj end
   end
  end
 end)
 if plant then return "Ciclo concluído. Marque outra árvore." end
 return "Plantio enviado; muda não confirmada. Confira."
end
connect(start.Activated,function()
 if active then stop();say("Parado. Confira o local.");return end
 if busy then return end
 if not tree or not base or not saved or selection~=0 then say("Marque árvore e base primeiro.");return end
 local b,s=blockName.Text:match("^%s*(.-)%s*$"),seedName.Text:match("^%s*(.-)%s*$")
 if b=="" or s=="" or b==s then say("Informe os nomes exatos do bloco e da muda.");return end
 local c,h,r=localCharacter();if not c then return end
 generation+=1;local t=generation
 active=true;busy=true;start.Text="PARAR"
 task.spawn(function()
  local ok,result=pcall(execute,t,c,h,r,b,s)
  release();busy=false
  if generation==t and alive then
   stop();say(ok and tostring(result) or "Erro: "..tostring(result))
  end
 end)
end)
connect(mini.Activated,function()
 collapsed=not collapsed;body.Visible=not collapsed
 panel.Size=UDim2.fromOffset(256,collapsed and 30 or 206);mini.Text=collapsed and "+" or "−"
end)
local function destroy()
 if not alive then return end
 stop();alive=false
 for _,c in ipairs(links) do c:Disconnect() end
 gui:Destroy()
 if env.IslandsRestartStop==destroy then env.IslandsRestartStop=nil end
end
env.IslandsRestartStop=destroy
connect(close.Activated,destroy)
connect(me.CharacterRemoving,function() stop();say("Personagem mudou. Marque novamente.") tree=nil;base=nil;saved=nil end)
