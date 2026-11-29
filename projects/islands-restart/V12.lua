-- Islands Recomeço | V12 | marcação pelo alvo real e diagnóstico explícito
-- Use somente em experiências nas quais você tem autorização.
-- Primeiro teste: uma árvore marcada, sem deslocamento automático.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local W=workspace
local me=Players.LocalPlayer
local mouse=me:GetMouse()
local vim
pcall(function() vim=game:GetService("VirtualInputManager") end)
local env=type(getgenv)=="function" and getgenv() or _G
if type(env.IslandsRestartStop)=="function" then pcall(env.IslandsRestartStop) end
-- Preferências e descritores de alvos por jogador/experiência; nunca salvar estado ativo.
local prefsKey="IslandsRestartPrefs_"..tostring(game.PlaceId).."_"..tostring(me.UserId)
local prefsFile=prefsKey..".json"
local prefs={}
if type(env[prefsKey])=="table" then prefs=env[prefsKey] end
if type(readfile)=="function" then
 local ok,data=pcall(function() return Http:JSONDecode(readfile(prefsFile)) end)
 if ok and type(data)=="table" then prefs=data end
end
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<100000 end
local gui=Instance.new("ScreenGui")
gui.Name="IslandsRestartV12";gui.ResetOnSpawn=false
gui.Parent=me:WaitForChild("PlayerGui")
local panel=Instance.new("Frame",gui)
panel.Size=UDim2.fromOffset(272,318)
panel.Position=finite(prefs.x) and finite(prefs.y) and UDim2.fromOffset(prefs.x,prefs.y) or UDim2.new(0,12,0.2,0)
panel.BackgroundColor3=Color3.fromRGB(25,25,25)
panel.BorderSizePixel=0
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,12)
local outline=Instance.new("UIStroke",panel);outline.Color=Color3.fromRGB(49,49,49);outline.Thickness=1
local scale=Instance.new("UIScale",panel)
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
 b.BackgroundColor3=Color3.fromRGB(43,43,43);b.BorderSizePixel=0;b.AutoButtonColor=true
 b.TextColor3=Color3.fromRGB(245,245,245);b.TextSize=12;b.Font=Enum.Font.GothamMedium;b.Text=t
 b.TextTruncate=Enum.TextTruncate.AtEnd;Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
 return b
end
local title=label(panel,"Islands",14,0,123,38)
title.TextXAlignment=Enum.TextXAlignment.Left;title.Font=Enum.Font.GothamBold;title.TextSize=16;title.Active=true
local version=label(panel,"V12",139,0,37,38);version.TextColor3=Color3.fromRGB(145,145,145);version.TextSize=10
local mini=button(panel,"−",192,7,31,25)
local close=button(panel,"×",231,7,31,25);close.TextSize=18
mini.BackgroundTransparency=1;close.BackgroundTransparency=1
local body=Instance.new("Frame",panel)
body.Position=UDim2.fromOffset(0,38);body.Size=UDim2.fromOffset(272,244);body.BackgroundTransparency=1
local function divider(y)
 local d=Instance.new("Frame",body);d.Position=UDim2.fromOffset(14,y);d.Size=UDim2.fromOffset(244,1)
 d.BackgroundColor3=Color3.fromRGB(51,51,51);d.BorderSizePixel=0
end
divider(0)
local mark=button(body,"Marcar árvore e base",12,9,248,29)
local target=label(body,"Nenhum alvo marcado",14,40,244,18)
target.TextXAlignment=Enum.TextXAlignment.Left;target.TextTruncate=Enum.TextTruncate.AtEnd;target.TextWrapped=false;target.TextSize=10;target.TextColor3=Color3.fromRGB(160,160,160)
local function selector(y,caption)
 local l=label(body,caption,14,y,60,26);l.TextXAlignment=Enum.TextXAlignment.Left;l.TextColor3=Color3.fromRGB(194,194,194);l.TextSize=11
 local b=button(body,"Selecionar  ▾",78,y,182,26);b.TextSize=11
 return b
end
local breakTool=selector(61,"Quebra")
local blockTool=selector(91,"Bloco")
local seedTool=selector(121,"Muda")
local autoButton=button(body,"Auto: ON",12,153,81,23);autoButton.TextSize=10
local refresh=button(body,"Atualizar",98,153,76,23);refresh.TextSize=10
local inventoryCount=label(body,"0 itens",179,153,80,23);inventoryCount.TextSize=10;inventoryCount.TextColor3=Color3.fromRGB(165,165,165);inventoryCount.TextXAlignment=Enum.TextXAlignment.Right
local keyButton=button(body,"Atalho: escolher tecla",12,180,248,25);keyButton.TextSize=11
local start=button(body,"INICIAR",12,211,248,30)
start.BackgroundColor3=Color3.fromRGB(235,235,235);start.TextColor3=Color3.fromRGB(25,25,25)
local status=label(panel,"Marque a árvore e a base.",14,282,244,36)
status.TextSize=10;status.TextColor3=Color3.fromRGB(190,190,190);status.TextXAlignment=Enum.TextXAlignment.Left
local picker=Instance.new("Frame",body);picker.Position=UDim2.fromOffset(10,6);picker.Size=UDim2.fromOffset(252,171)
picker.BackgroundColor3=Color3.fromRGB(35,35,35);picker.BorderSizePixel=0;picker.Visible=false;picker.ZIndex=10;picker.Active=true
Instance.new("UICorner",picker).CornerRadius=UDim.new(0,8)
local ps=Instance.new("UIStroke",picker);ps.Color=Color3.fromRGB(70,70,70);ps.Thickness=1
local pickerTitle=label(picker,"Itens",9,0,201,30);pickerTitle.ZIndex=11;pickerTitle.TextXAlignment=Enum.TextXAlignment.Left;pickerTitle.Font=Enum.Font.GothamMedium
local back=button(picker,"×",218,4,28,23);back.ZIndex=11
local list=Instance.new("ScrollingFrame",picker);list.Position=UDim2.fromOffset(6,33);list.Size=UDim2.fromOffset(240,132)
list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=3;list.CanvasSize=UDim2.new();list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.ZIndex=11
local layout=Instance.new("UIListLayout",list);layout.Padding=UDim.new(0,3);layout.SortOrder=Enum.SortOrder.LayoutOrder
local alive,busy,active,collapsed=true,false,false,prefs.minimized==true
local generation,selection=0,0
local links={}
local tree,base,baseOwner
local saved,held
local lastTargets=type(prefs.targets)=="table" and prefs.targets or nil
local cameraSaved
local hotkey,capturing=nil,false
if type(prefs.hotkey)=="string" then
 local ok,value=pcall(function() return Enum.KeyCode[prefs.hotkey] end)
 if ok and value and value~=Enum.KeyCode.Unknown and value~=Enum.KeyCode.Escape then hotkey=value end
end
keyButton.Text=hotkey and ("Atalho: "..hotkey.Name) or "Atalho: escolher tecla"
local keyHeld=false
local lastToggle=-math.huge
local function releaseCamera()
 local v=cameraSaved;cameraSaved=nil
 if v then pcall(function()
  if W.CurrentCamera==v.cam then v.cam.CameraType=v.kind;v.cam.CameraSubject=v.subject;v.cam.CFrame=v.cf;v.cam.Focus=v.focus end
 end) end
end
local choices={}
if type(prefs.items)=="table" then
 for i=1,3 do
  local name=prefs.items[tostring(i)]
  if type(name)=="string" and #name>0 and #name<=512 then choices[i]=name end
 end
end
local pickerLinks={}
local role=nil
local function connect(sig,fn)
 local c=sig:Connect(fn);table.insert(links,c);return c
end
local function say(t) if alive then status.Text=t end end
-- A peça clicada é a identidade. Nunca agrupar pelo Model pai:
-- o Model pode conter o tronco, a base e outros blocos.
local function owner(part) return part end
local function toolNames()
 local result,seen={},{}
 for _,container in ipairs({me.Character or false,me:FindFirstChildOfClass("Backpack") or false}) do
  if container then for _,obj in ipairs(container:GetChildren()) do
   if obj:IsA("Tool") and not seen[obj.Name] then seen[obj.Name]=true;result[#result+1]=obj.Name end
  end end
 end
 table.sort(result,function(a,b) return a:lower()<b:lower() end)
 return result
end
local selectors={breakTool,blockTool,seedTool}
local inventoryNames,inventorySet={},{}
local autoInventory=prefs.autoInventory~=false
autoButton.Text=autoInventory and "Auto: ON" or "Auto: OFF"
local lastSavedJson
local function savePrefs()
 if not alive then return end
 local p=panel.Position
 local items={}
 for i=1,3 do if choices[i] then items[tostring(i)]=choices[i] end end
 local data={schema=1,x=p.X.Offset,y=p.Y.Offset,minimized=collapsed,autoInventory=autoInventory,items=items,hotkey=hotkey and hotkey.Name or "",targets=lastTargets}
 env[prefsKey]=data
 local ok,encoded=pcall(function() return Http:JSONEncode(data) end)
 if ok and encoded~=lastSavedJson and type(writefile)=="function" then
  local written=pcall(writefile,prefsFile,encoded)
  if written then lastSavedJson=encoded end
 end
end
local inventoryLinks,renameLinks={},{}
local queued=false
local function clearPicker()
 for _,link in ipairs(pickerLinks) do link:Disconnect() end;table.clear(pickerLinks)
 for _,child in ipairs(list:GetChildren()) do if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end end
end
local function hidePicker() picker.Visible=false;role=nil;clearPicker() end
local function paintChoices()
 for i,b in ipairs(selectors) do
  local name=choices[i]
  b.Text=name and (name..(inventorySet[name] and "  ▾" or "  (ausente)")) or "Selecionar  ▾"
  b.TextColor3=Color3.fromRGB(name and not inventorySet[name] and 160 or 245,name and not inventorySet[name] and 160 or 245,name and not inventorySet[name] and 160 or 245)
 end
end
local function drawPicker()
 if not picker.Visible or not role then return end
 local index=role
 local oldScroll=list.CanvasPosition
 clearPicker()
 if #inventoryNames==0 then
  local l=label(list,"Nenhum item disponível.",0,0,230,28);l.ZIndex=12
 end
 for i,name in ipairs(inventoryNames) do
  local b=button(list,name,0,0,230,28);b.LayoutOrder=i;b.ZIndex=12
  if choices[index]==name then b.BackgroundColor3=Color3.fromRGB(76,76,76) end
  table.insert(pickerLinks,b.Activated:Connect(function()
   if busy or role~=index or not inventorySet[name] then return end
   choices[index]=name;paintChoices();hidePicker();savePrefs()
  end))
 end
 list.CanvasPosition=oldScroll
end
local function refreshInventory(force)
 if not alive then return end
 local names=toolNames()
 local changed=#names~=#inventoryNames
 if not changed then for i,name in ipairs(names) do if name~=inventoryNames[i] then changed=true;break end end end
 inventoryNames=names;inventorySet={}
 for _,name in ipairs(names) do inventorySet[name]=true end
 inventoryCount.Text=tostring(#names).." tipos"
 paintChoices()
 if changed or force then drawPicker() end
end
local function scheduleInventory()
 if not alive or not autoInventory or queued then return end
 queued=true
 task.delay(0.18,function()
  queued=false
  if alive and autoInventory then refreshInventory(false) end
 end)
end
local function clearWatchers()
 for _,link in ipairs(inventoryLinks) do link:Disconnect() end;table.clear(inventoryLinks)
 for _,link in pairs(renameLinks) do link:Disconnect() end;table.clear(renameLinks)
end
local function bindInventory()
 clearWatchers()
 if not alive or not autoInventory then return end
 local function watchTool(obj)
  if obj:IsA("Tool") and not renameLinks[obj] then
   renameLinks[obj]=obj:GetPropertyChangedSignal("Name"):Connect(scheduleInventory)
  end
 end
 for _,container in ipairs({me.Character or false,me:FindFirstChildOfClass("Backpack") or false}) do
  if container then
   for _,obj in ipairs(container:GetChildren()) do watchTool(obj) end
   inventoryLinks[#inventoryLinks+1]=container.ChildAdded:Connect(function(obj)
    if obj:IsA("Tool") then watchTool(obj);scheduleInventory() end
   end)
   inventoryLinks[#inventoryLinks+1]=container.ChildRemoved:Connect(function(obj)
    local conn=renameLinks[obj];if conn then conn:Disconnect();renameLinks[obj]=nil end
    if obj:IsA("Tool") then scheduleInventory() end
   end)
  end
 end
end
local function inventoryChangedContainer()
 if alive and autoInventory then bindInventory();scheduleInventory() end
end
connect(me.CharacterAdded,inventoryChangedContainer)
connect(me.ChildAdded,function(obj) if obj:IsA("Backpack") then inventoryChangedContainer() end end)
connect(me.ChildRemoved,function(obj) if obj:IsA("Backpack") then inventoryChangedContainer() end end)
connect(autoButton.Activated,function()
 autoInventory=not autoInventory
 autoButton.Text=autoInventory and "Auto: ON" or "Auto: OFF"
 if autoInventory then bindInventory();refreshInventory(true) else clearWatchers() end
 savePrefs()
end)
connect(refresh.Activated,function() refreshInventory(true) end)
local function openPicker(index)
 if busy then return end
 selection=0;role=index;picker.Visible=true;list.CanvasPosition=Vector2.zero
 pickerTitle.Text=({"Item de quebra","Bloco para repor","Muda para plantar"})[index]
 if autoInventory then refreshInventory(true) else drawPicker() end
end
for i,b in ipairs(selectors) do local index=i;connect(b.Activated,function() openPicker(index) end) end
connect(back.Activated,hidePicker)
bindInventory();refreshInventory(false)
local function clamp()
 local cam=W.CurrentCamera;if not cam then return end
 local v=cam.ViewportSize;local h=panel.Size.Y.Offset
 scale.Scale=math.min(1,v.X/272,v.Y/h)
 local p=panel.Position
 local x=p.X.Scale*v.X+p.X.Offset;local y=p.Y.Scale*v.Y+p.Y.Offset
 panel.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,v.X-272*scale.Scale)),math.clamp(y,0,math.max(0,v.Y-h*scale.Scale)))
end
local drag,dragOrigin,panelOrigin
connect(title.InputBegan,function(i)
 if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=i;dragOrigin=i.Position;panelOrigin=panel.AbsolutePosition end
end)
connect(UIS.InputChanged,function(i)
 if drag and (i==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
  local d=i.Position-dragOrigin;panel.Position=UDim2.fromOffset(panelOrigin.X+d.X,panelOrigin.Y+d.Y);clamp()
 end
end)
connect(UIS.InputEnded,function(i) if i==drag then drag=nil;savePrefs() end end)
connect(gui:GetPropertyChangedSignal("AbsoluteSize"),clamp)
body.Visible=not collapsed;status.Visible=not collapsed
panel.Size=UDim2.fromOffset(272,collapsed and 38 or 318);mini.Text=collapsed and "+" or "−"
task.defer(function() if alive then clamp() end end)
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
 active=false;generation+=1;selection=0;release();releaseCamera();capturing=false
 keyButton.Text=hotkey and ("Atalho: "..hotkey.Name) or "Atalho: escolher tecla"
 if alive then start.Text="INICIAR" end
end
local function ray(origin,direction,c,ignore)
 local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude
 q.FilterDescendantsInstances=ignore and {c,ignore} or {c};q.IgnoreWater=true
 return W:Raycast(origin,direction,q)
end
local function nearby(pos,size,c)
 local q=OverlapParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={c}
 return W:GetPartBoundsInBox(CFrame.new(pos),size,q)
end
-- Marcação explícita: não inferir relação por dimensões da malha.
-- Persistir descritores, nunca referências de Instances.
local function pack(v) return {v.X,v.Y,v.Z} end
local function unpackVec(v)
 if type(v)=="table" and finite(v[1]) and finite(v[2]) and finite(v[3]) then return Vector3.new(v[1],v[2],v[3]) end
end
local function describe(part)
 return {name=part.Name,class=part.ClassName,parent=part.Parent and part.Parent:GetFullName() or "",pos=pack(part.Position),size=pack(part.Size)}
end
local function describeTargets()
 lastTargets={tree=describe(tree),base=describe(base),hit=pack(saved.hitLocal),normal=pack(saved.normalLocal)}
 savePrefs()
end
local function resolve(d,c)
 if type(d)~="table" or type(d.name)~="string" or type(d.parent)~="string" then return nil end
 local pos,size=unpackVec(d.pos),unpackVec(d.size)
 if not pos or not size or size.X<=0 or size.Y<=0 or size.Z<=0 then return nil end
 local result
 for _,part in ipairs(nearby(pos,Vector3.new(2,2,2),c)) do
  if part:IsA("BasePart") and part.Name==d.name and part.ClassName==d.class
   and part.Parent and part.Parent:GetFullName()==d.parent
   and (part.Position-pos).Magnitude<=0.2 and (part.Size-size).Magnitude<=0.2 then
   if result then return nil end -- não adivinhar entre alvos iguais
   result=part
  end
 end
 return result
end
local function restoreTargets()
 if not alive or busy or selection~=0 or not lastTargets then return false end
 local c=me.Character
 if not c then return false end
 local t,b=resolve(lastTargets.tree,c),resolve(lastTargets.base,c)
 local hit,normal=unpackVec(lastTargets.hit),unpackVec(lastTargets.normal)
 if not t or not b or t==b or not hit or not normal or normal.Magnitude<0.9 or normal.Magnitude>1.1 then
  target.Text="Última marcação salva"
  say("Alvos não localizados. Aproxime-se ou marque novamente.")
  return false
 end
 tree=t;base=b;baseOwner=b
 saved={trunk=t,treeName=t.Name,treeParentName=t.Parent and t.Parent.Name,cf=b.CFrame,size=b.Size,name=b.Name,ownerName=b.Name,hitLocal=hit,normalLocal=normal}
 target.Text="Árvore: "..t.Name.."   |   Base: "..b.Name
 say("Última marcação recuperada. Pronto para iniciar.")
 return true
end
connect(mark.Activated,function()
 if busy then return end
 hidePicker();tree=nil;base=nil;baseOwner=nil;saved=nil
 target.Text="Nenhum alvo marcado"
 selection=1;say("Clique no tronco da árvore (sem ferramenta).")
end)
connect(UIS.InputBegan,function(i,processed)
 if not alive or busy or picker.Visible or selection==0 or processed then return end
 if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
 local c,h,r=localCharacter();local cam=W.CurrentCamera
 if not c or not cam then return end
 local pos=i.UserInputType==Enum.UserInputType.Touch and i.Position or UIS:GetMouseLocation()
 local cr=cam:ViewportPointToRay(pos.X,pos.Y)
 local hit=ray(cr.Origin,cr.Direction*math.max(30,(cam.CFrame.Position-r.Position).Magnitude+10),c)
 local part,point,normal
 if i.UserInputType==Enum.UserInputType.MouseButton1 then
  part=mouse.Target
  if part and part:IsA("BasePart") then
   point=mouse.Hit.Position
   if hit and hit.Instance==part then normal=hit.Normal
   else
    -- A face indicada pelo próprio Mouse corresponde ao alvo real.
    local axis=Vector3.FromNormalId(mouse.TargetSurface)
    normal=part.CFrame:VectorToWorldSpace(axis)
   end
  end
 elseif hit then
  part=hit.Instance;point=hit.Position;normal=hit.Normal
 end
 if not part or not part:IsA("BasePart") or not exists(part) or not point or not normal then say("V12 | Nenhuma peça selecionada.");return end
 if (point-r.Position).Magnitude>9 then say("V12 | Aproxime-se do alvo: "..part.Name);return end
 if selection==1 then
  tree=part;saved={trunk=part,treeName=part.Name,treeParentName=part.Parent and part.Parent.Name}
  target.Text="Árvore: "..part.Name.."   |   Base: —"
  selection=2;say("V12 | Agora clique no bloco que deseja quebrar.")
 else
  if not exists(tree) then selection=1;say("V12 | Árvore desapareceu. Marque novamente.");return end
  if part==tree then say("V12 | Mesmo objeto: "..part.Name..". Clique na face do bloco.");return end
  base=part;baseOwner=part
  saved.cf=part.CFrame;saved.size=part.Size;saved.name=part.Name;saved.ownerName=part.Name
  saved.hitLocal=part.CFrame:PointToObjectSpace(point);saved.normalLocal=part.CFrame:VectorToObjectSpace(normal)
  target.Text="Árvore: "..tree.Name.."   |   Base: "..part.Name
  selection=0;describeTargets();say("V12 | Base selecionada: "..part.Name)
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
-- Coordenadas físicas da viewport para raycast e entrada; inset só para o HUD.
local function hudContains(x,y)
 local inset=GuiService:GetGuiInset()
 local pp,ps=panel.AbsolutePosition,panel.AbsoluteSize
 local offset=gui.IgnoreGuiInset and Vector2.zero or inset
 local px,py=x-offset.X,y-offset.Y
 return px>=pp.X and px<=pp.X+ps.X and py>=pp.Y and py<=pp.Y+ps.Y
end
local function hitFromCamera(cam,point,obj,c,normal)
 local screen,visible=cam:WorldToViewportPoint(point)
 if not visible or screen.Z<=0 then return nil,"Fora da tela" end
 local x,y=math.floor(screen.X+0.5),math.floor(screen.Y+0.5)
 if hudContains(x,y) then return nil,"HUD na frente do alvo" end
 local cr=cam:ViewportPointToRay(x,y)
 local hit=ray(cr.Origin,cr.Direction*((point-cr.Origin).Magnitude+0.75),c)
 if not hit or hit.Instance~=obj then return nil,"Raycast: "..(hit and hit.Instance.Name or "sem alvo") end
 if normal and hit.Normal:Dot(normal)<0.85 then return nil,"Face diferente" end
 return {x=x,y=y,point=hit.Position,normal=hit.Normal}
end
local function aimPoint(t,c,r,point,obj,normal)
 local cam=W.CurrentCamera
 if not cam or not exists(obj) or not valid(t,c) then return nil,"Alvo indisponível" end
 if (point-r.Position).Magnitude>7 then return nil,"Fora do alcance" end
 local hit,why=hitFromCamera(cam,point,obj,c,normal)
 if hit then return hit end
 -- Câmera temporária apenas na ação; não move o personagem.
 local head=c:FindFirstChild("Head")
 local eye=head and head.Position or r.Position+Vector3.new(0,1.5,0)
 local n=normal or (eye-point).Unit
 local side=Vector3.yAxis:Cross(n)
 if side.Magnitude<0.1 then side=Vector3.xAxis else side=side.Unit end
 for _,offset in ipairs({n*4+Vector3.new(0,2,0),n*3+side*2,n*3-side*2,n*3+Vector3.new(0,0.5,0),n*2}) do
  if not valid(t,c) then return nil,"Cancelado" end
  local origin=point+offset
  local delta=origin-eye
  local obstruction=delta.Magnitude>0.05 and ray(eye,delta,c)
  local to=point-origin
  local face=ray(origin,to.Unit*(to.Magnitude+0.4),c)
  if not obstruction and face and face.Instance==obj and (not normal or face.Normal:Dot(normal)>0.85) then
   if not cameraSaved then cameraSaved={cam=cam,kind=cam.CameraType,subject=cam.CameraSubject,cf=cam.CFrame,focus=cam.Focus} end
   if cameraSaved.cam~=cam then return nil,"Câmera mudou" end
   cam.CameraType=Enum.CameraType.Scriptable
   cam.CFrame=CFrame.lookAt(origin,point,math.abs(to.Unit.Y)>0.98 and Vector3.zAxis or Vector3.yAxis);cam.Focus=CFrame.new(point)
   Run.RenderStepped:Wait()
   if not valid(t,c) then return nil,"Cancelado" end
   hit,why=hitFromCamera(cam,point,obj,c,normal)
   if hit then return hit end
  end
 end
 return nil,why or "Sem visada para a face marcada"
end
local function clickRaw(t,c,r,point,obj,tool,normal,holdSeconds)
 if not valid(t,c) or equipped(c)~=tool or not vim then return false,"Ferramenta ou operação indisponível" end
 local p,reason=aimPoint(t,c,r,point,obj,normal)
 if not p then return false,reason end
 if not pcall(function() vim:SendMouseMoveEvent(p.x,p.y,game) end) then return false,"Cursor indisponível" end
 Run.RenderStepped:Wait()
 if not valid(t,c) or equipped(c)~=tool or not exists(obj) then return false,"Alvo ou ferramenta mudou" end
 local cam=W.CurrentCamera;if not cam then return false,"Câmera indisponível" end
 local cr=cam:ViewportPointToRay(p.x,p.y)
 local check=ray(cr.Origin,cr.Direction*((p.point-cr.Origin).Magnitude+0.75),c)
 if not check or check.Instance~=obj or (normal and check.Normal:Dot(normal)<0.85) then return false,"Mira mudou antes do clique" end
 if mouse.Target~=obj then return false,"Cursor não confirmou a peça: "..tostring(mouse.Target and mouse.Target.Name or "nil") end
 held={x=p.x,y=p.y}
 local ok=pcall(function() vim:SendMouseButtonEvent(p.x,p.y,0,true,game,0) end)
 if not ok then release();return false,"Falha ao clicar" end
 local deadline=os.clock()+(holdSeconds or 0.15)
 repeat
  Run.Heartbeat:Wait()
  if not valid(t,c) or not exists(obj) then break end
  -- Nunca manter o botão pressionado se a mira sair da peça marcada.
  if equipped(c)~=tool or mouse.Target~=obj or (p.point-r.Position).Magnitude>7 then break end
  local actual=UIS:GetMouseLocation()
  if hudContains(actual.X,actual.Y) then break end
 until os.clock()>=deadline
 release()
 return valid(t,c),"Clique enviado"
end
local function click(t,c,r,point,obj,tool,normal,holdSeconds)
 local success,ok,reason=pcall(clickRaw,t,c,r,point,obj,tool,normal,holdSeconds)
 release();releaseCamera()
 if not success then return false,"Falha ao clicar" end
 return ok,reason
end
-- Quando o Mouse.Target do jogo já é a peça exata escolhida,
-- não reprojetar a mira nem mover o cursor/câmera.
local function breakAtCursor(t,c,r,tool,part)
 if not valid(t,c) or equipped(c)~=tool or not exists(part) then return false,"Alvo ou ferramenta indisponível" end
 if mouse.Target~=part then return false,"Cursor: "..(mouse.Target and mouse.Target.Name or "sem alvo") end
 local pos=UIS:GetMouseLocation()
 if hudContains(pos.X,pos.Y) then return false,"Cursor sobre HUD" end
 local point=mouse.Hit.Position
 if (point-r.Position).Magnitude>7 then return false,"Fora do alcance" end
 local x,y=math.floor(pos.X+0.5),math.floor(pos.Y+0.5)
 held={x=x,y=y}
 local ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
 if not ok then release();return false,"Falha ao clicar" end
 local deadline=os.clock()+1.5
 repeat
  Run.Heartbeat:Wait()
  if not valid(t,c) or not exists(part) then break end
  if equipped(c)~=tool or mouse.Target~=part or (mouse.Hit.Position-r.Position).Magnitude>7 then break end
  local current=UIS:GetMouseLocation()
  if hudContains(current.X,current.Y) then break end
 until os.clock()>=deadline
 release()
 return valid(t,c),"Clique enviado na mira real"
end
local function breakMarked(t,c,r,tool)
 local part=base
 if mouse.Target==part then
  local success,ok,reason=pcall(breakAtCursor,t,c,r,tool,part)
  release();releaseCamera()
  if not success then return false,"Falha ao clicar" end
  return ok,reason
 end
 local cf,size=part.CFrame,part.Size
 local samples={}
 if saved.hitLocal and saved.normalLocal then samples[#samples+1]={cf:PointToWorldSpace(saved.hitLocal),cf:VectorToWorldSpace(saved.normalLocal)} end
 for _,n in ipairs({Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis,Vector3.yAxis}) do
  local center=Vector3.new(n.X*size.X/2,n.Y*size.Y/2,n.Z*size.Z/2)
  local u=math.abs(n.X)>0.5 and Vector3.zAxis or Vector3.xAxis
  local v=math.abs(n.Y)>0.5 and Vector3.zAxis or Vector3.yAxis
  local function span(axis) return math.abs(axis.X)*size.X+math.abs(axis.Y)*size.Y+math.abs(axis.Z)*size.Z end
  for _,p in ipairs({Vector2.zero,Vector2.new(.32,.32),Vector2.new(-.32,.32),Vector2.new(.32,-.32),Vector2.new(-.32,-.32)}) do
   samples[#samples+1]={cf:PointToWorldSpace(center+u*span(u)*p.X+v*span(v)*p.Y),cf:VectorToWorldSpace(n)}
  end
 end
 local last="Sem face visível"
 for _,p in ipairs(samples) do
  if not valid(t,c) or not exists(part) then return false,"Cancelado ou alvo mudou" end
  local ok,why=click(t,c,r,p[1],part,tool,p[2],1.5)
  if ok then return true end
  last=why or last
  -- Falha de cursor ou de envio não justifica tentar vários cliques.
  if last:find("Cursor",1,true) or last=="Falha ao clicar" then break end
 end
 return false,last.." | Cursor: "..(mouse.Target and mouse.Target.Name or "sem alvo")
end
local function restored(c)
 for _,p in ipairs(nearby(saved.cf.Position,saved.size*0.7,c)) do
  if p~=base and p.Name==saved.name and owner(p).Name==saved.ownerName
   and (p.Position-saved.cf.Position).Magnitude<0.3 and (p.Size-saved.size).Magnitude<0.3 then return p end
 end
end
local function supportFaces(c,r)
 local faces={}
 local cf,size=saved.cf,saved.size
 for _,d in ipairs({Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis,-Vector3.yAxis}) do
  local edge=cf:PointToWorldSpace(Vector3.new(d.X*size.X/2,d.Y*size.Y/2,d.Z*size.Z/2))
  local n=cf:VectorToWorldSpace(d)
  local hit=ray(edge-n*0.12,n*0.7,c,base)
  if hit and hit.Instance:IsA("BasePart") and hit.Normal:Dot(-n)>0.9 and (hit.Position-r.Position).Magnitude<=7 then
   faces[#faces+1]={point=hit.Position,obj=hit.Instance,normal=hit.Normal}
  end
 end
 return faces
end
local function waitFor(t,c,seconds,fn)
 local deadline=os.clock()+seconds
 repeat
  if not valid(t,c) then return nil end
  local result=fn();if result then return result end
  task.wait(0.10)
 until os.clock()>=deadline
end
local function execute(t,c,h,r,pickName,blockToolName,saplingToolName)
 if not vim then return "Entrada automática indisponível." end
 if not exists(tree) or not exists(base) then return "Marque novamente." end
 if pickName==blockToolName or pickName==saplingToolName then return "Escolha itens distintos." end
 local pick
 -- Condições transitórias não desligam o modo ativo.
 local function ready()
  if not exists(tree) or not exists(base) then return false,"A marcação não existe mais." end
  local foot=r.Position.Y-h.HipHeight-r.Size.Y/2
  local fp=ray(r.Position,Vector3.new(0,-(h.HipHeight+r.Size.Y/2+1),0),c)
  if fp and belongs(fp.Instance,baseOwner) then return false,"Saia de cima do bloco marcado." end
  local localP=base.CFrame:PointToObjectSpace(r.Position)
  local half=base.Size/2
  local nearest=base.CFrame:PointToWorldSpace(Vector3.new(math.clamp(localP.X,-half.X,half.X),math.clamp(localP.Y,-half.Y,half.Y),math.clamp(localP.Z,-half.Z,half.Z)))
  if math.abs(foot-saved.cf.Position.Y)>8 or (r.Position-nearest).Magnitude>7 then return false,"Aproxime-se do bloco." end
  if #supportFaces(c,r)==0 then return false,"Sem face vizinha para reposição." end
  if not pick or equipped(c)~=pick then pick=equipExact(t,c,h,pickName) end
  if not pick then return false,"Item de quebra indisponível." end
  return true
 end
 local sent=0
 local deadline
 while valid(t,c) and exists(base) do
  local ok,reason=ready()
  if not ok then
   release();releaseCamera()
   say("Aguardando | "..reason)
   task.wait(0.45)
  else
   say("1/3 | Segurando a quebra: "..pick.Name)
   local hit,why=breakMarked(t,c,r,pick)
   if hit then
    sent+=1;deadline=deadline or os.clock()+25
    say("1/3 | "..(why=="Clique enviado na mira real" and "Mira real" or "Mira automática").." | Tentativa "..sent)
    task.wait(0.12)
   else
    release();releaseCamera()
    if not exists(base) then break end
    if why=="Falha ao clicar" then return "Envio incerto; confira antes de tentar novamente." end
    say("Aguardando mira | "..tostring(why))
    task.wait(0.45)
   end
  end
  if deadline and os.clock()>=deadline and exists(base) then return "Quebra não confirmada após "..sent.." tentativas." end
 end
 if not valid(t,c) then return "Parado. Confira o local." end
 if exists(base) then return "Quebra não confirmada." end
 if sent==0 then return "Base removida externamente; confira o local." end
 release();releaseCamera()
 -- Priorizar recuperação do terreno: não bloquear reposição se tronco
 -- demorar a desaparecer. Plantio ainda exige a confirmação da árvore.
 say("2/3 | Aguardando bloco: "..blockToolName)
 local blockTool=waitFor(t,c,12,function() return equipExact(t,c,h,blockToolName) end)
 if not blockTool then return "Base removida; item "..blockToolName.." indisponível." end
 task.wait(0.25)
 if not valid(t,c) then return "Parado. Confira a base." end
 local newBase=restored(c)
 if not newBase then
  local sentPlacement=false
  local placeWhy="Sem face vizinha acessível"
  local placeDeadline=os.clock()+12
  repeat
   if not valid(t,c) then return "Parado. Confira a base." end
   newBase=restored(c)
   if newBase then break end
   if equipped(c)~=blockTool then blockTool=equipExact(t,c,h,blockToolName) end
   if blockTool then
    for _,face in ipairs(supportFaces(c,r)) do
     if not valid(t,c) then return "Parado. Confira a base." end
     if exists(face.obj) then
      say("2/3 | Mirando face vizinha...")
      local placed,why=click(t,c,r,face.point,face.obj,blockTool,face.normal)
      placeWhy=why or placeWhy
      if placed then sentPlacement=true;break end
      if why=="Falha ao clicar" then return "Reposição: envio incerto. Confira manualmente." end
     end
    end
   else placeWhy="Item de reposição indisponível" end
   if sentPlacement then break end
   say("2/3 | Aguardando: "..placeWhy)
   task.wait(0.45)
  until os.clock()>=placeDeadline
  if sentPlacement then
   say("2/3 | Clique enviado; aguardando confirmação...")
   newBase=waitFor(t,c,8,function() return restored(c) end)
   if not newBase then return "Reposição enviada; não confirmada. Confira sem repetir." end
  elseif not newBase then return "Reposição: "..placeWhy..". Reponha manualmente." end
 end
 if not waitFor(t,c,5,function() return not exists(tree) end) then return "Bloco reposto; árvore ainda não confirmou. Confira antes de plantar." end
 say("3/3 | Plantando a muda...")
 local seed=waitFor(t,c,12,function() return equipExact(t,c,h,saplingToolName) end)
 if not seed then return "Bloco reposto; muda não encontrada." end
 task.wait(0.25)
 if not valid(t,c) then return "Parado. Bloco reposto." end
 local top=newBase.CFrame:PointToWorldSpace(Vector3.new(0,newBase.Size.Y/2,0))
 local before={}
 for _,p in ipairs(nearby(top+Vector3.new(0,2,0),Vector3.new(saved.size.X,4,saved.size.Z),c)) do before[p]=true end
 local planted,plantWhy=click(t,c,r,top,newBase,seed,newBase.CFrame.UpVector)
 if not planted then return "Plantio: "..tostring(plantWhy) end
 local plant=waitFor(t,c,5,function()
  for _,p in ipairs(nearby(top+Vector3.new(0,2,0),Vector3.new(saved.size.X,4,saved.size.Z),c)) do
   if not before[p] and p~=newBase then
    local obj=owner(p)
    if obj.Name==saved.treeName or obj.Name==saplingToolName or (obj.Parent and obj.Parent.Name==saplingToolName) then return obj end
   end
  end
 end)
 if plant then return "Ciclo concluído. Marque outra árvore." end
 return "Plantio enviado; muda não confirmada. Confira."
end
local function toggle()
 if not alive or os.clock()-lastToggle<0.35 then return end
 lastToggle=os.clock()
 if active then stop();say("Parado. Confira o local.");return end
 if busy then return end
 if selection~=0 then say("Conclua a marcação primeiro.");return end
 if not exists(tree) or not exists(base) or not saved then
  if not restoreTargets() then say("Alvos ausentes. Aproxime-se ou marque novamente.");return end
 end
 local k,b,s=choices[1],choices[2],choices[3]
 if not k or not b or not s or b==s or k==b or k==s then say("Escolha o item de quebra, bloco e muda.");return end
 hidePicker()
 local c,h,r=localCharacter();if not c then say("Personagem indisponível.");return end
 generation+=1;local t=generation
 active=true;busy=true;start.Text="PARAR";say("Ativo | verificando alvo e ferramenta...")
 task.spawn(function()
  local ok,result=pcall(execute,t,c,h,r,k,b,s)
  release();releaseCamera();busy=false
  if generation==t and alive then
   stop();say(ok and tostring(result) or "Erro: "..tostring(result))
  end
 end)
end
connect(start.Activated,toggle)
connect(keyButton.Activated,function()
 if busy then return end
 capturing=true;selection=0;hidePicker();keyButton.Text="Pressione uma tecla (Esc cancela)"
end)
connect(UIS.InputBegan,function(i,processed)
 if not alive or i.UserInputType~=Enum.UserInputType.Keyboard then return end
 if UIS:GetFocusedTextBox() then return end
 if capturing then
  if i.KeyCode~=Enum.KeyCode.Escape and i.KeyCode~=Enum.KeyCode.Unknown then hotkey=i.KeyCode;keyHeld=true end
  capturing=false;keyButton.Text=hotkey and ("Atalho: "..hotkey.Name) or "Atalho: escolher tecla"
  savePrefs()
  return
 end
 if hotkey and i.KeyCode==hotkey and not keyHeld then
  keyHeld=true
  if not processed and selection==0 and not picker.Visible then toggle() end
 end
end)
connect(UIS.InputEnded,function(i) if hotkey and i.KeyCode==hotkey then keyHeld=false end end)
connect(UIS.WindowFocusReleased,function() keyHeld=false end)
connect(mini.Activated,function()
 collapsed=not collapsed;body.Visible=not collapsed
 hidePicker();status.Visible=not collapsed;panel.Size=UDim2.fromOffset(272,collapsed and 38 or 318);mini.Text=collapsed and "+" or "−";clamp();savePrefs()
end)
local function destroy()
 if not alive then return end
 clamp();savePrefs();stop();alive=false;hidePicker();clearWatchers()
 for _,c in ipairs(links) do c:Disconnect() end
 gui:Destroy()
 if env.IslandsRestartStop==destroy then env.IslandsRestartStop=nil end
end
env.IslandsRestartStop=destroy
connect(close.Activated,destroy)
connect(me.CharacterRemoving,function() stop();tree=nil;base=nil;baseOwner=nil;saved=nil;target.Text="Última marcação salva";say("Personagem mudou. Alvos serão procurados ao iniciar.") end)
connect(me.CharacterAdded,function() task.delay(1,function() if alive and not busy and selection==0 and not exists(tree) then restoreTargets() end end) end)
task.defer(function() if alive then restoreTargets() end end)
