-- Islands Recomeço | V36 | mira estável, frenagem e espera de renascimento
-- Use somente em experiências nas quais você tem autorização.
-- Fila manual, caminhada sem teleporte e corte somente da peça marcada.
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
gui.Name="IslandsRestartV36";gui.ResetOnSpawn=false
gui.Parent=me:WaitForChild("PlayerGui")
local panel=Instance.new("Frame",gui)
panel.Size=UDim2.fromOffset(272,310)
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
local version=label(panel,"V36",139,0,37,38);version.TextColor3=Color3.fromRGB(145,145,145);version.TextSize=10
local mini=button(panel,"−",192,7,31,25)
local close=button(panel,"×",231,7,31,25);close.TextSize=18
mini.BackgroundTransparency=1;close.BackgroundTransparency=1
local body=Instance.new("Frame",panel)
body.Position=UDim2.fromOffset(0,38);body.Size=UDim2.fromOffset(272,216);body.BackgroundTransparency=1
local function divider(y)
 local d=Instance.new("Frame",body);d.Position=UDim2.fromOffset(14,y);d.Size=UDim2.fromOffset(244,1)
 d.BackgroundColor3=Color3.fromRGB(51,51,51);d.BorderSizePixel=0
end
divider(0)
local mark=button(body,"Adicionar árvores",12,9,164,29)
local clear=button(body,"Limpar",182,9,78,29)
local target=label(body,"Lista: 0 árvores",14,40,244,18)
target.TextXAlignment=Enum.TextXAlignment.Left;target.TextTruncate=Enum.TextTruncate.AtEnd;target.TextWrapped=false;target.TextSize=10;target.TextColor3=Color3.fromRGB(160,160,160)
local function selector(y,caption)
 local l=label(body,caption,14,y,60,26);l.TextXAlignment=Enum.TextXAlignment.Left;l.TextColor3=Color3.fromRGB(194,194,194);l.TextSize=11
 local b=button(body,"Selecionar  ▾",78,y,182,26);b.TextSize=11
 return b
end
local breakTool=selector(61,"Quebra")
local autoButton=button(body,"Auto: ON",12,93,81,23);autoButton.TextSize=10
local refresh=button(body,"Atualizar",98,93,76,23);refresh.TextSize=10
local inventoryCount=label(body,"0 itens",179,93,80,23);inventoryCount.TextSize=10;inventoryCount.TextColor3=Color3.fromRGB(165,165,165);inventoryCount.TextXAlignment=Enum.TextXAlignment.Right
local keyButton=button(body,"Atalho: escolher tecla",12,120,142,25);keyButton.TextSize=10
local sprintButton=button(body,"Correr: Shift",159,120,101,25);sprintButton.TextSize=10
local floorButton=button(body,"Definir piso",12,151,248,28)
local start=button(body,"INICIAR",12,183,248,30)
start.BackgroundColor3=Color3.fromRGB(235,235,235);start.TextColor3=Color3.fromRGB(25,25,25)
local status=label(panel,"Toque em Adicionar árvores.",14,254,244,36)
status.TextSize=10;status.TextColor3=Color3.fromRGB(190,190,190);status.TextXAlignment=Enum.TextXAlignment.Left
local padStatus=label(panel,"Piso: não definido | Plataforma: OFF",14,290,244,18)
padStatus.TextSize=10;padStatus.TextColor3=Color3.fromRGB(180,180,180);padStatus.TextXAlignment=Enum.TextXAlignment.Left;padStatus.TextTruncate=Enum.TextTruncate.AtEnd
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
local focused=true
local departingCharacter
local floorLevel=finite(prefs.floorLevel) and prefs.floorLevel or nil
local function paintFloorButton()
 floorButton.Text=selection==2 and "Toque no chão (cancelar)" or (floorLevel and string.format("Definir piso | Y %.2f",floorLevel) or "Definir piso")
end
paintFloorButton()
local links={}
local tree
local saved,held
local movingHumanoid,movingRoot
local moveBind="IslandsRestartWalk_"..Http:GenerateGUID(false)
local moveBound=false
local moveDirection=Vector3.zero
local queue={}
local highlights=Instance.new("Folder",W);highlights.Name="IslandsRestartHighlightsV36"
local lastTargets=type(prefs.targets)=="table" and prefs.targets or nil
local cameraSaved
local aimBind="IslandsRestartAim_"..Http:GenerateGUID(false)
local aimBound=false
local bodySaved
local aimTarget,aimFraction
local CUT_RANGE=10
local hotkey,capturing=nil,false
if type(prefs.hotkey)=="string" then
 local ok,value=pcall(function() return Enum.KeyCode[prefs.hotkey] end)
 if ok and value and value~=Enum.KeyCode.Unknown and value~=Enum.KeyCode.Escape then hotkey=value end
end
keyButton.Text=hotkey and ("Atalho: "..hotkey.Name) or "Atalho: escolher tecla"
local keyHeld=false
local sprintKeys={Enum.KeyCode.LeftShift,Enum.KeyCode.LeftControl,Enum.KeyCode.RightShift,false}
local sprintIndex=1
for i,k in ipairs(sprintKeys) do if (k and k.Name or "OFF")==prefs.sprint then sprintIndex=i end end
local sprintHeld,sprintSending
local function paintSprint()
 local k=sprintKeys[sprintIndex]
 sprintButton.Text="Correr: "..(k==Enum.KeyCode.LeftShift and "Shift" or k==Enum.KeyCode.LeftControl and "Ctrl" or k==Enum.KeyCode.RightShift and "RShift" or "OFF")
end
paintSprint()
local lastToggle=-math.huge
local function releaseCamera()
 if aimBound then Run:UnbindFromRenderStep(aimBind);aimBound=false end
 aimTarget=nil;aimFraction=nil
 local body=bodySaved;bodySaved=nil
 if body and body.h.Parent then pcall(function() body.h.AutoRotate=body.auto end) end
 local v=cameraSaved;cameraSaved=nil
 if v then pcall(function()
  if v.mode then me.CameraMode=v.mode end
  if W.CurrentCamera==v.cam then v.cam.CameraType=v.kind;v.cam.CameraSubject=v.subject;v.cam.CFrame=v.cf;v.cam.Focus=v.focus end
 end) end
end
local choices={}
if type(prefs.items)=="table" then
 for i=1,1 do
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
local selectors={breakTool}
local inventoryNames,inventorySet={},{}
local autoInventory=prefs.autoInventory~=false
autoButton.Text=autoInventory and "Auto: ON" or "Auto: OFF"
local lastSavedJson
local function savePrefs()
 if not alive then return end
 local p=panel.Position
 local items={}
 for i=1,1 do if choices[i] then items[tostring(i)]=choices[i] end end
 local data={schema=1,x=p.X.Offset,y=p.Y.Offset,minimized=collapsed,autoInventory=autoInventory,items=items,hotkey=hotkey and hotkey.Name or "",sprint=sprintKeys[sprintIndex] and sprintKeys[sprintIndex].Name or "OFF",targets=lastTargets,floorLevel=floorLevel}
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
 selection=0;paintFloorButton();mark.Text="Adicionar árvores";role=index;picker.Visible=true;list.CanvasPosition=Vector2.zero
 pickerTitle.Text="Ferramenta de corte"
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
-- Ocultar apenas a interface do Loader; manter instância, conexões e atualização.
local function syncLoaderVisibility(show)
 local pg=gui.Parent
 local loader=pg and pg:FindFirstChild("IslandsLoaderPanel")
 if loader and loader:IsA("ScreenGui") then loader.Enabled=show end
end
connect(gui.Parent.ChildAdded,function(child)
 if alive and child.Name=="IslandsLoaderPanel" and child:IsA("ScreenGui") then
  child.Enabled=not collapsed
 end
end)
syncLoaderVisibility(not collapsed)
body.Visible=not collapsed;status.Visible=not collapsed;padStatus.Visible=not collapsed
panel.Size=UDim2.fromOffset(272,collapsed and 38 or 310);mini.Text=collapsed and "+" or "−"
task.defer(function() if alive then clamp() end end)
local function exists(obj) return obj and obj:IsDescendantOf(W) end
local function belongs(p,obj) return p and obj and (p==obj or p:IsDescendantOf(obj)) end
local function localCharacter()
 local c=me.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return c,h,r end
end
-- Proteção local independente da fila e do estado INICIAR/PARAR.
local safetyPad,safeTop,padCharacter,groundNearby
local rootClearance
local function removeSafetyPad()
 if safetyPad then safetyPad:Destroy();safetyPad=nil end
end
local function clearSafetyPad()
 removeSafetyPad()
 safeTop=nil;padCharacter=nil;groundNearby=false;rootClearance=nil
 if alive then padStatus.Text="Piso: aguardando | Plataforma: OFF" end
end
local function footY(c,h,r)
 if rootClearance and padCharacter==c then return r.Position.Y-rootClearance end
 local leg=h.RigType==Enum.HumanoidRigType.R6 and c:FindFirstChild("Left Leg")
 return r.Position.Y-r.Size.Y/2-h.HipHeight-(leg and leg.Size.Y or 0)
end
local PAD_TOLERANCE=1.25
-- A posição real dos pés é uma segunda referência independente de HipHeight.
local function footParts(c)
 local result={}
 for _,name in ipairs({"LeftFoot","RightFoot","Left Leg","Right Leg"}) do
  local p=c:FindFirstChild(name)
  if p and p:IsA("BasePart") then result[#result+1]=p end
 end
 return result
end
local function lowerEdge(p)
 local cf=p.CFrame;local size=p.Size
 return p.Position.Y-(math.abs(cf.RightVector.Y)*size.X+math.abs(cf.UpVector.Y)*size.Y+math.abs(cf.LookVector.Y)*size.Z)/2
end
local function realFloor(c,h,r,depth)
 local q=RaycastParams.new()
 q.FilterType=Enum.RaycastFilterType.Exclude
 q.FilterDescendantsInstances={c,highlights}
 q.RespectCanCollide=true;q.IgnoreWater=true
 q.CollisionGroup=r.CollisionGroup
 local y=footY(c,h,r)
 local feet=footParts(c)
 local bottom=y
 for _,p in ipairs(feet) do bottom=math.min(bottom,lowerEdge(p)) end
 -- Piso central tem prioridade; pés e quatro raios próximos cobrem bordas,
 -- pequenas lacunas entre blocos e diferenças entre rigs R6/R15.
 local length=math.max(0.2,r.Position.Y-bottom)+(depth or 0.9)
 local origin=r.Position+Vector3.new(0,0.2,0)
 local function cast(x,z)
  local hit=W:Raycast(Vector3.new(x,origin.Y,z),Vector3.new(0,-length-0.2,0),q)
  if hit and hit.Normal.Y>=0.5 and hit.Position.Y<=math.max(y,bottom)+1.0 then return hit end
 end
 local center=cast(origin.X,origin.Z)
 if center then return center end
 local best
 local function consider(x,z)
  local hit=cast(x,z)
  if hit and (not best or hit.Position.Y>best.Position.Y) then best=hit end
 end
 for _,p in ipairs(feet) do
  local delta=Vector3.new(p.Position.X-r.Position.X,0,p.Position.Z-r.Position.Z)
  if delta.Magnitude<=2 then consider(p.Position.X,p.Position.Z) end
 end
 local side=math.clamp(r.Size.X*0.3,0.35,0.65)
 consider(origin.X+side,origin.Z);consider(origin.X-side,origin.Z)
 consider(origin.X,origin.Z+side);consider(origin.X,origin.Z-side)
 return best
end
local function groundedFloor(c,h,r)
 local floor=realFloor(c,h,r)
 if floor and (not floorLevel or floor.Position.Y>=floorLevel-0.2)
  and math.abs(footY(c,h,r)-floor.Position.Y)<=0.65
  and math.abs(r.AssemblyLinearVelocity.Y)<=2.5 then return floor end
end
-- Só verificar a presença de piso na altura definida ou acima dela.
-- Nenhum raycast altera a altura salva.
local function floorUnder(c,h,r)
 if not floorLevel then return nil end
 local q=RaycastParams.new()
 q.FilterType=Enum.RaycastFilterType.Exclude
 q.FilterDescendantsInstances={c,highlights}
 q.RespectCanCollide=true;q.IgnoreWater=true
 local origin=Vector3.new(r.Position.X,math.max(r.Position.Y+0.2,floorLevel+0.5),r.Position.Z)
 local hit=W:Raycast(origin,Vector3.new(0,-(origin.Y-floorLevel+0.2),0),q)
 if hit and hit.Normal.Y>=0.5 and hit.Position.Y>=floorLevel-0.2 then return hit end
end
local function relyingOnPad()
 local c,h,r=localCharacter()
 return c~=nil and safetyPad~=nil and safetyPad.Parent~=nil and not floorUnder(c,h,r)
end
local function updateSafetyPad()
 local c,h,r=localCharacter()
 if not alive or not c then clearSafetyPad();return end
 if padCharacter~=c then clearSafetyPad();padCharacter=c end
 if not floorLevel then
  removeSafetyPad();safeTop=nil;groundNearby=false
  padStatus.Text="Piso: não definido | Plataforma: OFF";return
 end
 safeTop=floorLevel-0.04
 local floor=floorUnder(c,h,r)
 groundNearby=floor~=nil
 if floor then
  removeSafetyPad()
  if h.FloorMaterial~=Enum.Material.Air and math.abs(r.AssemblyLinearVelocity.Y)<=2.5 then
   local clearance=r.Position.Y-floor.Position.Y
   if clearance>=0.5 and clearance<=8 then rootClearance=clearance end
  end
  padStatus.Text=string.format("Y %.2f | Chão: SIM | Plat: OFF",floorLevel)
  return
 end
 if footY(c,h,r)<safeTop-PAD_TOLERANCE then
  removeSafetyPad()
  padStatus.Text=string.format("Y %.2f | Abaixo do piso",floorLevel)
  return
 end
 if not safetyPad or not safetyPad.Parent then
  safetyPad=Instance.new("Part")
  safetyPad.Name="IslandsRestartSafetyPad"
  safetyPad.Size=Vector3.new(12,1,12)
  safetyPad.Anchored=true;safetyPad.Transparency=1
  safetyPad.CanTouch=false;safetyPad.CanCollide=true
  safetyPad.CFrame=CFrame.new(r.Position.X,safeTop-safetyPad.Size.Y/2,r.Position.Z)
  safetyPad.Parent=highlights
 else
  safetyPad.CFrame=CFrame.new(r.Position.X,safeTop-safetyPad.Size.Y/2,r.Position.Z)
 end
 padStatus.Text=string.format("Y %.2f | Chão: NÃO | Plat: ON",floorLevel)
end
connect(Run.PreSimulation,updateSafetyPad)
local function valid(t,c) return alive and active and focused and generation==t and me.Character==c and departingCharacter~=c and localCharacter()~=nil end
local function release()
 local p=held
 if not p then return true end
 if not vim then return false end
 local ok=pcall(function()
  if p.touch then
   vim:SendTouchEvent(p.id,Enum.UserInputState.End.Value,p.x,p.y)
  else
   vim:SendMouseButtonEvent(p.x,p.y,0,false,game,0)
  end
 end)
 if ok and held==p then held=nil end
 return ok
end
local function releaseSprint()
 if not sprintHeld then return true end
 sprintSending=true
 local ok=vim and pcall(function() vim:SendKeyEvent(false,sprintHeld,false,game) end)
 sprintSending=false
 if ok then sprintHeld=nil end
 return ok==true
end
local function startSprint()
 if not releaseSprint() then return false end
 local k=sprintKeys[sprintIndex]
 if not k or k==hotkey or not vim then return true end
 sprintHeld=k;sprintSending=true
 local ok=pcall(function() vim:SendKeyEvent(true,k,false,game) end)
 sprintSending=false
 if not ok then releaseSprint() end
 return ok
end
local function stopWalking()
 releaseSprint()
 if moveBound then Run:UnbindFromRenderStep(moveBind);moveBound=false end
 moveDirection=Vector3.zero
 local h,r=movingHumanoid,movingRoot;movingHumanoid=nil;movingRoot=nil
 if h and r and h.Parent and r.Parent then pcall(function() h:Move(Vector3.zero,false) end) end
end
local function stop()
 active=false;generation+=1;selection=0;paintFloorButton();stopWalking();release();releaseCamera();capturing=false
 mark.Text="Adicionar árvores"
 keyButton.Text=hotkey and ("Atalho: "..hotkey.Name) or "Atalho: escolher tecla"
 if alive then start.Text="INICIAR" end
end
local function ray(origin,direction,c,ignore)
 local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude
 q.FilterDescendantsInstances=ignore and {c,ignore,highlights} or {c,highlights};q.IgnoreWater=true
 return W:Raycast(origin,direction,q)
end
local function nearby(pos,size,c)
 local q=OverlapParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={c,highlights}
 return W:GetPartBoundsInBox(CFrame.new(pos),size,q)
end
-- Marcação explícita: não inferir relação por dimensões da malha.
-- Persistir descritores, nunca referências de Instances.
local function pack(v) return {v.X,v.Y,v.Z} end
local function unpackVec(v)
 if type(v)=="table" and finite(v[1]) and finite(v[2]) and finite(v[3]) then return Vector3.new(v[1],v[2],v[3]) end
end
-- Base do segmento vertical, independente de altura, inclinação e centro.
local function trunkGeometry(part)
 local cf,size=part.CFrame,part.Size
 local axes={{cf.RightVector,size.X,size.Y,size.Z},{cf.UpVector,size.Y,size.X,size.Z},{cf.LookVector,size.Z,size.X,size.Y}}
 local best
 for _,a in ipairs(axes) do
  if math.abs(a[1].Y)>=0.55 and a[2]>=math.max(a[3],a[4])*1.25 and a[2]>=1 then
   if not best or a[2]*math.abs(a[1].Y)>best[2]*math.abs(best[1].Y) then best=a end
  end
 end
 if not best then return nil end
 local dir=best[1].Y>=0 and best[1] or -best[1]
 return part.Position-dir*best[2]/2,best[2]*dir.Y,math.max(best[3],best[4]),dir
end
local function trunkName(name)
 local n=name:lower()
 return n=="trunk" or n=="log" or n=="wood" or n=="stem" or n=="tronco" or n:find("trunk",1,true)~=nil
end
local function excludedTreeName(name)
 local n=name:lower()
 for _,word in ipairs({"leaf","leaves","foliage","branch","folha","galho","sapling","seed","muda","grass","soil","dirt","stone","rock","ground","base"}) do
  if n:find(word,1,true) then return true end
 end
 return false
end
local function trunkSite(part,c)
 if not exists(part) or not part:IsA("BasePart") or not part.CanQuery or excludedTreeName(part.Name) then return nil end
 local base,height,width,dir=trunkGeometry(part)
 if not base or height<1.4 then return nil end
 -- Verificar contato próximo do pé do segmento, sem usar folhas ou galhos como piso.
 local q=RaycastParams.new()
 q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={c,highlights,part}
 q.RespectCanCollide=true;q.IgnoreWater=true
 local floor=W:Raycast(base+Vector3.new(0,0.55,0),Vector3.new(0,-2.3,0),q)
 if not floor or floor.Normal.Y<0.65 then return nil end
 if floor.Instance:IsA("BasePart") and (trunkName(floor.Instance.Name) or (trunkGeometry(floor.Instance) and floor.Instance.Position.Y<base.Y and math.abs(floor.Instance.Position.X-base.X)<1.2 and math.abs(floor.Instance.Position.Z-base.Z)<1.2)) then return nil end
 if math.abs(base.Y-floor.Position.Y)>1.4 then return nil end
 return Vector3.new(base.X,floor.Position.Y,base.Z),height,width,dir
end
local function describe(part,c)
 local d={name=part.Name,class=part.ClassName,parent=part.Parent and part.Parent:GetFullName() or "",pos=pack(part.Position),size=pack(part.Size)}
 local base,height,width=trunkSite(part,c)
 if base then d.site=pack(base);d.base=pack(base);d.height=height;d.width=width;d.kind="trunk" end
 return d
end
local function persistQueue()
 local records={}
 for _,entry in ipairs(queue) do
  records[#records+1]=entry.record
 end
 lastTargets={mode="queue",entries=records}
 savePrefs()
end
local function updateCount()
 local loaded,blocked=0,0
 for _,entry in ipairs(queue) do if entry.blocked then blocked+=1 elseif exists(entry.part) then loaded+=1 end end
 target.Text="Árvores: "..#queue.." | Prontas: "..loaded.." | Espera: "..(#queue-loaded-blocked)..(blocked>0 and (" | Inválidas: "..blocked) or "")
end
local function clearMark(entry)
 if entry.highlight then entry.highlight:Destroy();entry.highlight=nil end
 if entry.outline then entry.outline:Destroy();entry.outline=nil end
end
local function markColor(entry)
 if not exists(entry.part) then clearMark(entry);return end
 local h=entry.highlight
 if not h or not h.Parent or h.Adornee~=entry.part then
  if h then h:Destroy() end
  h=Instance.new("Highlight")
  h.Name="MarkedTree";h.Adornee=entry.part
  h.FillColor=Color3.fromRGB(70,200,105);h.OutlineColor=Color3.fromRGB(125,255,155)
  h.FillTransparency=0.55;h.OutlineTransparency=0.05;h.DepthMode=Enum.HighlightDepthMode.Occluded
  h.Parent=highlights;entry.highlight=h
 end
 h.Enabled=true
 -- Contorno local redundante se o renderizador não mostrar Highlight.
 local box=entry.outline
 if not box or not box.Parent or box.Adornee~=entry.part then
  if box then box:Destroy() end
  box=Instance.new("SelectionBox")
  box.Name="MarkedTreeOutline";box.Adornee=entry.part
  box.Color3=Color3.fromRGB(90,240,120);box.LineThickness=0.035
  box.SurfaceTransparency=1;box.Parent=highlights;entry.outline=box
 end
 box.Visible=true
end
local function removeEntry(index)
 local e=table.remove(queue,index)
 if e then clearMark(e) end
 updateCount();persistQueue()
end
local function descriptorBase(d)
 local base=unpackVec(d.site) or unpackVec(d.base)
 if base then return base end
 local pos,size=unpackVec(d.pos),unpackVec(d.size)
 if pos and size then return pos-Vector3.new(0,size.Y/2,0) end
end
local function resolve(d,c)
 if type(d)~="table" or type(d.name)~="string" or excludedTreeName(d.name) then return nil end
 local pos,size=unpackVec(d.pos),unpackVec(d.size)
 local anchor=descriptorBase(d)
 if not pos or not size or not anchor then return nil end
 local named=trunkName(d.name)
 local oldHeight=finite(d.height) and d.height or size.Y
 if oldHeight<1.4 then return nil end
 local best,bestScore,runnerUp
 local searchHeight=math.clamp(oldHeight*3+8,16,64)
 for _,part in ipairs(nearby(anchor+Vector3.new(0,searchHeight/2-3,0),Vector3.new(9,searchHeight,9),c)) do
  if part:IsA("BasePart") and not excludedTreeName(part.Name) and part.Parent then
   local sameName=part.Name==d.name
   local samePath=part.Parent:GetFullName()==d.parent
   local semantic=trunkName(part.Name)
   if sameName or semantic then
    local site,h,w=trunkSite(part,c)
    if site and h>=math.max(1.4,oldHeight*0.22) then
     local dx=Vector3.new(site.X-anchor.X,0,site.Z-anchor.Z).Magnitude
     local dy=math.abs(site.Y-anchor.Y)
     local exact=part.ClassName==d.class and sameName and samePath and (part.Position-pos).Magnitude<=0.2 and (part.Size-size).Magnitude<=0.2
     -- Local fixo e nome/semântica compatível; o caminho deixa de ser obrigatório.
     if exact or (dx<=2.8 and dy<=2.5 and (sameName or (named and semantic))) then
      local score=(exact and 12 or 0)+(sameName and 1.5 or 0)+(samePath and 0.5 or 0)+(semantic and 1 or 0)-dx*3-dy
      if not bestScore or score>bestScore then runnerUp=bestScore;bestScore=score;best=part
      elseif not runnerUp or score>runnerUp then runnerUp=score end
     end
    end
   end
  end
 end
 if best and (not runnerUp or bestScore-runnerUp>=1) then return best,"site" end
end
local function restoreEntry(entry,c)
 if entry.blocked then return nil end
 if exists(entry.part) then markColor(entry);return entry.part end
 entry.part=nil
 local now=os.clock()
 if now<(entry.resolveAfter or 0) then clearMark(entry);return nil end
 entry.resolveAfter=now+1
 local part=resolve(entry.record.tree,c)
 if part then
  -- Não vincular duas entradas ao mesmo tronco, nem reaproveitar a face antiga.
  for _,other in ipairs(queue) do
   if other~=entry and other.part==part then return nil end
  end
  entry.part=part
  entry.record.hit=nil;entry.record.normal=nil
  -- Migrar uma única vez; não deslocar a âncora a cada renascimento.
  local d=entry.record.tree
  if not unpackVec(d.site) then
   local anchor,h,w=trunkSite(part,c)
   if anchor then
    d.site=pack(anchor);d.base=pack(anchor);d.height=h;d.width=w;d.kind="trunk"
    persistQueue()
   end
  end
 end
 markColor(entry)
 return entry.part
end
local function restoreTargets()
 if not alive or busy then return end
 local c=me.Character
 if not c then return end
 for _,entry in ipairs(queue) do restoreEntry(entry,c) end
 updateCount()
end
-- Revalida a apresentação inclusive durante o corte, sem trocar o alvo ativo.
local lastMarkCheck=0
connect(Run.Heartbeat,function()
 if not alive or os.clock()-lastMarkCheck<0.8 then return end
 lastMarkCheck=os.clock()
 local c=me.Character
 for _,entry in ipairs(queue) do
  if exists(entry.part) then markColor(entry)
  elseif c and (not tree or entry.part~=tree) then restoreEntry(entry,c)
  else clearMark(entry) end
 end
 updateCount()
end)
local function importQueue()
 local records={}
 if lastTargets then
  if lastTargets.mode=="queue" and type(lastTargets.entries)=="table" then
   records=lastTargets.entries
  elseif type(lastTargets.tree)=="table" then
   records={{tree=lastTargets.tree,hit=lastTargets.mode=="tree" and lastTargets.hit or nil,normal=lastTargets.mode=="tree" and lastTargets.normal or nil}}
  end
 end
 for _,record in ipairs(records) do
  if #queue>=24 then break end
  if type(record)=="table" and type(record.tree)=="table" and type(record.tree.name)=="string" then
   queue[#queue+1]={record=record,blocked=excludedTreeName(record.tree.name)}
  end
 end
 updateCount()
end
local function hudContains(x,y)
 local inset=GuiService:GetGuiInset()
 local pp,ps=panel.AbsolutePosition,panel.AbsoluteSize
 local offset=gui.IgnoreGuiInset and Vector2.zero or inset
 local px,py=x-offset.X,y-offset.Y
 if px>=pp.X and px<=pp.X+ps.X and py>=pp.Y and py<=pp.Y+ps.Y then return true end
 local loader=gui.Parent and gui.Parent:FindFirstChild("IslandsLoaderPanel")
 local frame=loader and loader:IsA("ScreenGui") and loader.Enabled and loader:FindFirstChildOfClass("Frame")
 if frame and frame.Visible then
  local off=loader.IgnoreGuiInset and Vector2.zero or inset
  local p,sz=frame.AbsolutePosition,frame.AbsoluteSize
  local lx,ly=x-off.X,y-off.Y
  if lx>=p.X and lx<=p.X+sz.X and ly>=p.Y and ly<=p.Y+sz.Y then return true end
 end
 return false
end
local lastSelectedPart,lastSelectedAt
local function selectAt(pos,useMouse)
 if not alive or busy or picker.Visible or (selection~=1 and selection~=2) or hudContains(pos.X,pos.Y) then return end
 local c,h,r=localCharacter();local cam=W.CurrentCamera
 if not c or not cam then return end
 local cr=cam:ViewportPointToRay(pos.X,pos.Y)
 local hit=ray(cr.Origin,cr.Direction*160,c)
 if selection==2 then
  if not hit or hit.Normal.Y<0.85 or (hit.Instance:IsA("BasePart") and not hit.Instance.CanCollide) then
   say("Toque na superfície superior de um piso sólido.");return
  end
  if not finite(hit.Position.Y) then return end
  if relyingOnPad() then say("Volte ao chão real antes de mudar a altura.");return end
  floorLevel=hit.Position.Y
  selection=0;paintFloorButton();savePrefs();updateSafetyPad()
  say(string.format("Piso definido: Y %.2f. Altura salva.",floorLevel));return
 end
 local part,point,normal
 if useMouse and mouse.Target and mouse.Target:IsA("BasePart") then
  part=mouse.Target;point=mouse.Hit.Position
  normal=hit and hit.Instance==part and hit.Normal or part.CFrame:VectorToWorldSpace(Vector3.FromNormalId(mouse.TargetSurface))
 elseif hit then part=hit.Instance;point=hit.Position;normal=hit.Normal end
 if not part or not part:IsA("BasePart") or not exists(part) or part:IsDescendantOf(c) or not point or not normal then
  say("Toque diretamente no tronco.");return
 end
 if (point-r.Position).Magnitude>100 then say("Árvore distante demais para marcar.");return end
 local site=trunkSite(part,c)
 if not site then say("Marque a base do tronco, não folhas, galhos ou chão.");return end
 if part==lastSelectedPart and lastSelectedAt and os.clock()-lastSelectedAt<0.35 then return end
 lastSelectedPart=part;lastSelectedAt=os.clock()
 for i,entry in ipairs(queue) do
  if entry.part==part or (not exists(entry.part) and resolve(entry.record.tree,c)==part) then
   removeEntry(i);say("Árvore removida da lista.");return
  end
  local anchor=descriptorBase(entry.record.tree)
  if not entry.blocked and anchor and (Vector3.new(site.X-anchor.X,0,site.Z-anchor.Z)).Magnitude<=0.9 and math.abs(site.Y-anchor.Y)<=1 then
   say("Este local já está cadastrado.");return
  end
 end
 if #queue>=24 then say("Limite de 24 árvores.");return end
 local entry={part=part,record={tree=describe(part,c),hit=pack(part.CFrame:PointToObjectSpace(point)),normal=pack(part.CFrame:VectorToObjectSpace(normal))}}
 queue[#queue+1]=entry;markColor(entry);updateCount();persistQueue()
 say("Adicionada: "..part.Name.." | Toque em outra árvore.")
end
connect(floorButton.Activated,function()
 if busy then say("Pare a operação antes de definir o piso.");return end
 if relyingOnPad() then say("Volte ao chão real antes de mudar o piso.");return end
 hidePicker();capturing=false;mark.Text="Adicionar árvores"
 selection=selection==2 and 0 or 2;paintFloorButton()
 if selection==2 then local c,h=localCharacter();if h then pcall(function() h:UnequipTools() end) end;say("Toque na parte superior do bloco de chão.") else say("Seleção de piso cancelada.") end
end)
connect(mark.Activated,function()
 if busy then return end
 hidePicker()
 selection=selection==1 and 0 or 1
 paintFloorButton()
 mark.Text=selection==1 and "Concluir lista" or "Adicionar árvores"
 if selection==1 then
  local c,h=localCharacter();if h then pcall(function() h:UnequipTools() end) end
  say("Toque nos troncos. Toque novamente para remover.")
 else say("Lista pronta. Selecione a ferramenta e inicie.") end
end)
connect(clear.Activated,function()
 if busy then return end
 for _,entry in ipairs(queue) do clearMark(entry) end
 table.clear(queue);tree=nil;saved=nil;selection=0;paintFloorButton();mark.Text="Adicionar árvores"
 updateCount();persistQueue();say("Lista limpa.")
end)
connect(UIS.TouchTap,function(positions,processed)
 if not processed and #positions==1 then selectAt(positions[1],false) end
end)
connect(UIS.InputBegan,function(i,processed)
 if UIS.TouchEnabled or processed or i.UserInputType~=Enum.UserInputType.MouseButton1 then return end
 selectAt(UIS:GetMouseLocation(),true)
end)
importQueue()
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
 if (point-r.Position).Magnitude>CUT_RANGE then return nil,"Fora do alcance" end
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
  if equipped(c)~=tool or mouse.Target~=obj or (p.point-r.Position).Magnitude>CUT_RANGE then break end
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
 if (point-r.Position).Magnitude>CUT_RANGE then return false,"Fora do alcance" end
 local x,y=math.floor(pos.X+0.5),math.floor(pos.Y+0.5)
 held={x=x,y=y}
 local ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
 if not ok then release();return false,"Falha ao clicar" end
 local deadline=os.clock()+1.5
 repeat
  Run.Heartbeat:Wait()
  if not valid(t,c) or not exists(part) then break end
  if equipped(c)~=tool or mouse.Target~=part or (mouse.Hit.Position-r.Position).Magnitude>CUT_RANGE then break end
  local current=UIS:GetMouseLocation()
  if hudContains(current.X,current.Y) then break end
 until os.clock()>=deadline
 release()
 return valid(t,c),"Clique enviado na mira real"
end
-- No celular nao usar cursor virtual nem Mouse.Target para validar o toque.
local touchSerial=160000
-- Mira do centro do tronco a partir dos olhos, não de uma câmera lateral.
-- Usar o eixo longitudinal real do tronco, não o centro absoluto da peça.
-- Priorizar a altura dos olhos dentro da faixa central de 25 a 65 por cento.
local function trunkAimPoint(part,eye,fraction)
 local base,height,width,axis=trunkGeometry(part)
 if not base or not axis or axis.Y<=0 then return nil end
 local y=height*(fraction or math.clamp((eye.Y-base.Y)/height,0.15,0.65))
 return base+axis*(y/axis.Y)
end
local function acceptablePitch(eye,point)
 local v=point-eye
 local flat=Vector3.new(v.X,0,v.Z).Magnitude
 return flat>0.05 and v.Y<=flat*math.tan(math.rad(25))
end
local function middleHit(part,hit)
 if not hit or hit.Instance~=part then return false end
 local base,height,width,axis=trunkGeometry(part)
 if not base or not axis then return false end
 local fraction=(hit.Position-base):Dot(axis)/(height/axis.Y)
 return fraction>=0.12 and fraction<=0.75 and math.abs(hit.Normal:Dot(axis))<0.8
end
-- Distância horizontal conservadora até a projeção da caixa orientada.
-- Inclui peças não colidíveis: não atravessar o tronco marcado.
local MIN_TRUNK_GAP=3
local function trunkClearance(part,pos)
 local cf,sz=part.CFrame,part.Size
 local hx=(math.abs(cf.RightVector.X)*sz.X+math.abs(cf.UpVector.X)*sz.Y+math.abs(cf.LookVector.X)*sz.Z)/2
 local hz=(math.abs(cf.RightVector.Z)*sz.X+math.abs(cf.UpVector.Z)*sz.Y+math.abs(cf.LookVector.Z)*sz.Z)/2
 local x,z=pos.X-part.Position.X,pos.Z-part.Position.Z
 local dx,dz=math.abs(x)-hx,math.abs(z)-hz
 local gap=Vector3.new(math.max(0,dx),0,math.max(0,dz)).Magnitude
 local outward
 if gap>0.001 then outward=Vector3.new((x>=0 and 1 or -1)*math.max(0,dx),0,(z>=0 and 1 or -1)*math.max(0,dz)).Unit
 elseif dx>=dz then outward=Vector3.new(x>=0 and 1 or -1,0,0)
 else outward=Vector3.new(0,0,z>=0 and 1 or -1) end
 return gap,outward
end
local function centerSight(c,rootPosition,part,eye)
 if not exists(part) or trunkClearance(part,rootPosition)<MIN_TRUNK_GAP then return nil end
 local base,height=trunkGeometry(part)
 if not base then return nil end
 local preferred=math.clamp((eye.Y-base.Y)/height,0.15,0.65)
 -- Alternativas centrais baixas, nunca a copa; selecionar antes de tocar.
 for _,fraction in ipairs({preferred,math.clamp(preferred-0.08,0.15,0.65),math.clamp(preferred+0.08,0.15,0.65),0.20,0.35,0.5}) do
  local point=trunkAimPoint(part,eye,fraction)
  if point and acceptablePitch(eye,point) then
   local delta=point-eye
   if delta.Magnitude>0.05 then
    local hit=ray(eye,delta.Unit*(delta.Magnitude+0.5),c)
    if middleHit(part,hit) and (hit.Position-rootPosition).Magnitude<=CUT_RANGE then return hit.Position,fraction end
   end
  end
 end
end
local function eyePosition(c,r)
 -- Referência da raiz, sem oscilar com animação de cabeça ou machado.
 local head=c:FindFirstChild("Head")
 local h=c:FindFirstChildOfClass("Humanoid")
 local offset=head and math.clamp(r.Size.Y/2+head.Size.Y/2,0.8,2.5) or 1.5
 if h and h.RigType==Enum.HumanoidRigType.R15 then offset=math.clamp(offset,1,2.5) end
 return r.Position+Vector3.new(0,offset,0)
end
-- A trava é independente da caminhada e continua durante o corte.
local function lockTree(t,c,h,r,part)
 if not valid(t,c) or not exists(part) or not W.CurrentCamera then return false end
 if aimBound and aimTarget==part and cameraSaved and cameraSaved.cam==W.CurrentCamera then return true end
 releaseCamera()
 local cam=W.CurrentCamera
 cameraSaved={cam=cam,kind=cam.CameraType,subject=cam.CameraSubject,cf=cam.CFrame,focus=cam.Focus,mode=me.CameraMode}
 bodySaved={h=h,auto=h.AutoRotate}
 aimTarget=part
 me.CameraMode=Enum.CameraMode.LockFirstPerson
 cam.CameraType=Enum.CameraType.Scriptable
 h.AutoRotate=false
 local function follow()
  if not valid(t,c) or not exists(part) or W.CurrentCamera~=cam or aimTarget~=part then return end
  local eye=eyePosition(c,r)
  local target=trunkAimPoint(part,eye,aimFraction)
  if not target then return end
  local pos=r.Position
  local flat=Vector3.new(target.X-pos.X,0,target.Z-pos.Z)
  h.AutoRotate=false
  if flat.Magnitude>0.05 then
   local facing=Vector3.new(r.CFrame.LookVector.X,0,r.CFrame.LookVector.Z)
   if facing.Magnitude<0.05 or facing.Unit:Dot(flat.Unit)<0.9999 then
    local linear,angular=r.AssemblyLinearVelocity,r.AssemblyAngularVelocity
    r.CFrame=CFrame.lookAt(pos,pos+flat)
    r.AssemblyLinearVelocity=linear;r.AssemblyAngularVelocity=angular
   end
  end
  eye=eyePosition(c,r)
  target=trunkAimPoint(part,eye,aimFraction)
  if not target then return end
  local delta=target-eye
  local horizontal=Vector3.new(delta.X,0,delta.Z).Magnitude
  if horizontal>0.05 then
   -- Durante a aproximação limitar a inclinação mesmo fora do alcance.
   local aim=Vector3.new(target.X,math.min(target.Y,eye.Y+horizontal*math.tan(math.rad(25))),target.Z)
   cam.CameraType=Enum.CameraType.Scriptable
   cam.CFrame=CFrame.lookAt(eye,aim)
   cam.Focus=CFrame.new(aim)
  end
 end
 Run:BindToRenderStep(aimBind,Enum.RenderPriority.Character.Value+2,follow)
 aimBound=true
 follow()
 return true
end
local function mobileRay(cam,x,y,c,r,part)
 if not cam or x<0 or y<0 or x>=cam.ViewportSize.X or y>=cam.ViewportSize.Y or hudContains(x,y) then return nil end
 local cr=cam:ViewportPointToRay(x,y)
 local hit=ray(cr.Origin,cr.Direction*((part.Position-cr.Origin).Magnitude+part.Size.Magnitude+1),c)
 if middleHit(part,hit) and acceptablePitch(cr.Origin,hit.Position) and (hit.Position-r.Position).Magnitude<=CUT_RANGE then
  return {x=x,y=y,point=hit.Position,normal=hit.Normal}
 end
end
local function mobileAim(t,c,r,part)
 local h=c:FindFirstChildOfClass("Humanoid")
 if not h or not lockTree(t,c,h,r,part) then return nil,"Alvo ou câmera indisponível" end
 local cam=W.CurrentCamera
 local point,fraction=centerSight(c,r.Position,part,eyePosition(c,r))
 if not point then return nil,"Meio do tronco encoberto, alto ou fora de 10 studs" end
 local x,y=math.floor(cam.ViewportSize.X/2+0.5),math.floor(cam.ViewportSize.Y/2+0.5)
 if hudContains(x,y) then return nil,"Minimize o HUD para liberar o centro" end
 aimFraction=fraction
 Run.RenderStepped:Wait()
 Run.RenderStepped:Wait()
 if not valid(t,c) or W.CurrentCamera~=cam then return nil,"Cancelado ou câmera mudou" end
 local p=mobileRay(cam,x,y,c,r,part)
 if p then return p end
 return nil,"Centro da tela não confirmou o tronco"
end
local function holdTouch(t,c,r,part,tool,deadline)
 if not valid(t,c) or equipped(c)~=tool or not exists(part) or not vim then return false,"Alvo ou ferramenta indisponível" end
 if held and not release() then return false,"Falha ao clicar" end
 local p,why=mobileAim(t,c,r,part)
 if not p then return false,why end
 local cam=W.CurrentCamera
 local function confirmed()
  if not valid(t,c) or equipped(c)~=tool or not exists(part) or W.CurrentCamera~=cam or not cam or not groundedFloor(c,c:FindFirstChildOfClass("Humanoid"),r) then return false end
  return aimBound and aimTarget==part and trunkClearance(part,r.Position)>=MIN_TRUNK_GAP and mobileRay(cam,p.x,p.y,c,r,part)~=nil and (UIS.TouchEnabled or mouse.Target==part)
 end
 if not UIS.TouchEnabled then
  if not pcall(function() vim:SendMouseMoveEvent(p.x,p.y,game) end) then return false,"Cursor indisponível" end
  Run.RenderStepped:Wait()
 end
 if not confirmed() then return false,"Mira central não confirmou o tronco" end
 if os.clock()>=deadline then return false,"Tempo de corte esgotado" end
 touchSerial+=1
 local finger={touch=UIS.TouchEnabled,id=touchSerial,x=p.x,y=p.y}
 held=finger
 local ok=pcall(function()
  if finger.touch then vim:SendTouchEvent(finger.id,Enum.UserInputState.Begin.Value,p.x,p.y)
  else vim:SendMouseButtonEvent(p.x,p.y,0,true,game,0) end
 end)
 if not ok then release();return false,finger.touch and "Toque virtual indisponível" or "Falha ao clicar" end
 say("Primeira pessoa | Segurando centro do tronco")
 local segmentEnd=math.min(deadline,os.clock()+4)
 local lost=false
 repeat
  Run.Heartbeat:Wait()
  if held~=finger or not confirmed() then lost=true;break end
 until os.clock()>=segmentEnd
 if held==finger and not release() then return false,"Falha ao clicar" end
 if not valid(t,c) then return false,"Cancelado" end
 if not exists(part) then return true,"Tronco removido" end
 if not lost and os.clock()<deadline then return true,"Toque renovado" end
 return false,lost and "Mira saiu do tronco" or "Prazo de corte esgotado"
end
local function breakMarked(t,c,r,tool,deadline)
 local success,ok,reason=pcall(holdTouch,t,c,r,tree,tool,deadline)
 local released=release()
 if not success or not released then releaseCamera();return false,"Falha ao clicar" end
 return ok,reason
end
-- Planeja uma aproximação curta em piso real, sem atravessar obstáculo sólido.
-- A árvore deve estar carregada e a superfície real, visível e ao alcance.
local function shortApproach(t,c,h,r,part)
 if not valid(t,c) or not exists(part) then return false end
 local original=r.Position
 local base=trunkGeometry(part) or part.Position
 local horizontal=Vector3.new(base.X-original.X,0,base.Z-original.Z)
 if horizontal.Magnitude>15 then return false end
 local offsetY=original.Y-footY(c,h,r)
 local q=RaycastParams.new()
 q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={c,highlights}
 q.RespectCanCollide=true;q.IgnoreWater=true
 local overlap=OverlapParams.new()
 overlap.FilterType=Enum.RaycastFilterType.Exclude;overlap.FilterDescendantsInstances={c,highlights}
 overlap.RespectCanCollide=true
 local outward=horizontal.Magnitude>0.1 and -horizontal.Unit or Vector3.zAxis
 local width=math.max(part.Size.X,part.Size.Z)
 local near=math.clamp(width/2+7.5,7.5,9.5)
 local best
 for _,angle in ipairs({0,45,-45,90,-90,135,-135,180}) do
  local dir=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle)):VectorToWorldSpace(outward)
  for _,distance in ipairs({near,near+0.6}) do
   local p=base+dir*distance
   local floor=W:Raycast(Vector3.new(p.X,base.Y+5,p.Z),Vector3.new(0,-10,0),q)
   if floor and floor.Instance~=part and floor.Normal.Y>=0.7 and floorLevel and floor.Position.Y>=floorLevel-0.2 and math.abs(floor.Position.Y-base.Y)<=1.5 then
    local dest=Vector3.new(p.X,floor.Position.Y+offsetY+0.08,p.Z)
    if (dest-original).Magnitude<=15 and math.abs(dest.Y-original.Y)<=6 then
     local height=math.max(3,offsetY+2)
     local center=Vector3.new(dest.X,floor.Position.Y+0.22+height/2,dest.Z)
     local clear=#W:GetPartBoundsInBox(CFrame.new(center),Vector3.new(1.9,height,1.9),overlap)==0
     local travel=dest-original
     local blocked=travel.Magnitude>0.15 and W:Raycast(original,travel,q)
     if clear and not blocked then
      local eye=dest+(eyePosition(c,r)-original)
      local hit=centerSight(c,dest,part,eye)
      if hit then
       local score=(dest-original).Magnitude
       if not best or score<best.score then
        best={dest=dest,point=hit,score=score,part=part}
       end
      end
     end
    end
   end
  end
 end
 if not best or not valid(t,c) or not exists(part) then return false end
 stopWalking()
 if not releaseSprint() then return false end
 local look=Vector3.new(best.point.X,best.dest.Y,best.point.Z)
 if (look-best.dest).Magnitude<0.05 then return false end
 -- Único TP local de aproximação; não alterar velocidade de caminhada ou alcance.
 local targetCF=CFrame.lookAt(best.dest,look)
 local offset=r.CFrame:ToObjectSpace(c:GetPivot())
 c:PivotTo(targetCF*offset)
 r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero
 local deadline=os.clock()+0.8
 repeat
  Run.Heartbeat:Wait()
  if not valid(t,c) or not exists(part) or (r.Position-best.dest).Magnitude>1.5 then return false end
  updateSafetyPad()
  if groundedFloor(c,h,r) then return true end
 until os.clock()>=deadline
 return false
end
-- Caminhada reta até 15 studs; TP curto apenas com posição de corte validada.
local function walkStraight(t,c,h,r,part)
 local function flat(v) return Vector3.new(v.X,0,v.Z) end
 local probe=typeof(part)=="Vector3"
 local function destination() return probe and part or part.Position end
 local function targetValid() return probe or exists(part) end
 local radius=probe and 12 or 3.5
 local backingAway=false
 local deadline=os.clock()+45
 local lastProgress=os.clock()
 local best=math.huge
 stopWalking();releaseCamera()
 local function supportReady()
  return floorLevel~=nil and footY(c,h,r)>=floorLevel-PAD_TOLERANCE and (groundNearby or (safetyPad and safetyPad.Parent and safetyPad.CanCollide and safeTop))
 end
 -- Inicializar apoio antes de mover; não é necessário piso no trajeto.
 updateSafetyPad()
 if not supportReady() then return false,"Aguarde apoio da plataforma sob os pés." end
 if not probe and not lockTree(t,c,h,r,part) then return false,"Não foi possível travar a árvore." end
 movingHumanoid=h;movingRoot=r
 local jumpParams=RaycastParams.new()
 jumpParams.FilterType=Enum.RaycastFilterType.Exclude
 jumpParams.FilterDescendantsInstances={c,highlights}
 jumpParams.RespectCanCollide=true;jumpParams.IgnoreWater=true
 local lastJump=-math.huge
 local jumpRequested=false
 local approachTried=false
 local sprintOK=startSprint()
 if sprintHeld and not sprintOK then stopWalking();return false,"Liberação da corrida incerta." end
 local function readyTree()
  for _,e in ipairs(queue) do
   if exists(e.part) and os.clock()>=(e.retryAfter or 0) then return true end
  end
  return false
 end
 Run:BindToRenderStep(moveBind,Enum.RenderPriority.Character.Value+1,function(dt)
  if valid(t,c) and targetValid() and movingHumanoid==h and supportReady() then
   local direction=moveDirection
   if not probe then
    local gap,outward=trunkClearance(part,r.Position)
    local step=math.max(h.WalkSpeed,Vector3.new(r.AssemblyLinearVelocity.X,0,r.AssemblyLinearVelocity.Z).Magnitude)*math.clamp(tonumber(dt) or 0.03,0.02,0.12)
    if backingAway then direction=gap<MIN_TRUNK_GAP+1 and outward or Vector3.zero
    elseif gap<=MIN_TRUNK_GAP+step+0.8 then direction=Vector3.zero;jumpRequested=false end
   end
   h:Move(direction,false)
   if jumpRequested then
    jumpRequested=false
    h.Jump=true
    h:ChangeState(Enum.HumanoidStateType.Jumping)
   end
  else
   h:Move(Vector3.zero,false)
  end
 end)
 moveBound=true
 while valid(t,c) and targetValid() do
  if probe and readyTree() then stopWalking();return true end
  if not probe then
   local current=flat(part.Position-r.Position).Magnitude
   for _,e in ipairs(queue) do
    if not e.blocked and exists(e.part) and e.part~=part and os.clock()>=(e.retryAfter or 0) and flat(e.part.Position-r.Position).Magnitude+3<current then
     stopWalking();return false,"Alvo mais próximo disponível."
    end
   end
  end
  local delta=flat(destination()-r.Position)
  local distance=delta.Magnitude
  if not probe then
   local gap,outward=trunkClearance(part,r.Position)
   if gap<=12 and sprintHeld and not releaseSprint() then stopWalking();return false,"Liberação da corrida incerta." end
   if gap<MIN_TRUNK_GAP or (backingAway and gap<MIN_TRUNK_GAP+1) then
    if not backingAway then lastProgress=os.clock() end
    backingAway=true;releaseSprint();jumpRequested=false;moveDirection=outward
    if not supportReady() or os.clock()-lastProgress>4 or os.clock()>=deadline then stopWalking();return false,"Não foi possível afastar do tronco." end
    say("Recuando para sair do tronco");task.wait(0.08);continue
   elseif backingAway then backingAway=false;lastProgress=os.clock();best=math.huge end
   if groundedFloor(c,h,r) and centerSight(c,r.Position,part,eyePosition(c,r)) then stopWalking();return true end
  end
  if not probe and not approachTried and distance<=15 then
   approachTried=true
   -- Para o movimento antes de calcular/efetuar aproximação.
   moveDirection=Vector3.zero;h:Move(Vector3.zero,false)
   if shortApproach(t,c,h,r,part) then return true end
   -- Se o TP não foi possível, continuar andando normalmente.
   if not valid(t,c) or not exists(part) then stopWalking();return false,"Alvo desapareceu ou corte cancelado." end
   if not moveBound then stopWalking();return false,"Aproximação não confirmada." end
  end
  if distance<=radius or (not probe and trunkClearance(part,r.Position)<=MIN_TRUNK_GAP+0.75) then
   stopWalking()
   if probe then return true end
   if groundedFloor(c,h,r) and centerSight(c,r.Position,part,eyePosition(c,r)) then return true end
   local untilAt=os.clock()+0.7
   repeat Run.Heartbeat:Wait();if not valid(t,c) then return false,"Cancelado" end;if groundedFloor(c,h,r) and centerSight(c,r.Position,part,eyePosition(c,r)) then return true end until os.clock()>=untilAt
   return false,"Sem apoio real ou visão central para corte."
  end
  if not supportReady() then stopWalking();return false,"Apoio perdido. Caminhada interrompida." end
  if distance<best-0.12 then best=distance;lastProgress=os.clock() end
  if h.WalkSpeed<=0 or h.Sit or h.PlatformStand then stopWalking();return false,"Personagem sem movimento disponível." end
  if os.clock()-lastProgress>6 then stopWalking();return false,string.format("Sem avanço por 6 s | distância %.1f",distance) end
  if os.clock()>=deadline then stopWalking();return false,"Tempo de caminhada excedido." end
  -- Direção horizontal direta; colisões físicas normais continuam valendo.
  moveDirection=delta.Unit
  -- Detecta apenas obstáculo sólido frontal, não procura caminho nem chão.
  local y=footY(c,h,r)
  local padContact=safetyPad and safetyPad.CanCollide and safeTop and math.abs(y-safeTop)<0.45
  local grounded=h.FloorMaterial~=Enum.Material.Air or padContact or groundedFloor(c,h,r)~=nil
  if os.clock()-lastJump>=1 and grounded and math.abs(r.AssemblyLinearVelocity.Y)<3 and distance>radius+0.5 then
   local reach=math.clamp(h.WalkSpeed*0.2,2.5,5)
   local side=Vector3.yAxis:Cross(moveDirection)
   local blocked=false
   for _,height in ipairs({0.45,1.1,2}) do
    for _,lateral in ipairs({0,-0.55,0.55}) do
     local origin=Vector3.new(r.Position.X,y+height,r.Position.Z)+side*lateral
     local obstacle=W:Raycast(origin,moveDirection*reach,jumpParams)
     if obstacle and math.abs(obstacle.Normal.Y)<0.7 and (probe or obstacle.Instance~=part) then blocked=true;break end
    end
    if blocked then break end
   end
   if blocked or os.clock()-lastProgress>0.9 then
    local overhead=W:Raycast(Vector3.new(r.Position.X,r.Position.Y+1.5,r.Position.Z),Vector3.new(0,2,0),jumpParams)
    if not overhead then jumpRequested=true;lastJump=os.clock() end
   end
  end
  say(string.format("%s | %.1f studs",probe and "Procurando árvore no local" or (sprintHeld and "Correndo | Mira travada" or "Andando | Mira travada"),distance))
  task.wait(0.05)
 end
 stopWalking()
 return false,"Alvo desapareceu ou corte cancelado."
end
-- A lista é um cadastro permanente, não uma fila descartável.
local function execute(t,c,h,r,toolName)
 if not vim then return "Entrada automática indisponível no dispositivo." end
 local nextProbeAt=0
 local noReadySince
 local function distanceTo(p)
  local d=p-r.Position
  return Vector3.new(d.X,0,d.Z).Magnitude
 end
 while valid(t,c) and #queue>0 do
  if not releaseSprint() then return "Liberação da corrida incerta." end
  local entry,nearest,probeEntry,probePos,probeDistance
  local now=os.clock()
  for _,candidate in ipairs(queue) do
   if not candidate.blocked and now>=(candidate.retryAfter or 0) then
    local part=restoreEntry(candidate,c)
    if exists(part) then
     local d=distanceTo(part.Position)
     if not nearest or d<nearest then nearest=d;entry=candidate end
    elseif now>=(candidate.probeAfter or 0) then
     local anchor=descriptorBase(candidate.record.tree)
     if anchor then
      local d=distanceTo(anchor)
      if d>20 and (not probeDistance or d<probeDistance) then probeDistance=d;probePos=anchor;probeEntry=candidate end
     end
    end
   end
  end
  if not entry then
   tree=nil;saved=nil;updateCount()
   noReadySince=noReadySince or os.clock()
   if probeEntry and os.clock()-noReadySince>=5 and os.clock()>=nextProbeAt then
    nextProbeAt=os.clock()+15
    local walked,reason=walkStraight(t,c,h,r,probePos)
    if not valid(t,c) then return "Parado." end
    probeEntry.probeAfter=os.clock()+45
    probeEntry.resolveAfter=0
    restoreEntry(probeEntry,c)
    if not walked then
     say(tostring(reason))
     if reason=="Liberação da corrida incerta." then return reason end
    end
   else say("Aguardando árvores renascerem ou ficarem disponíveis...") end
   task.wait(1)
   continue
  end
  noReadySince=nil
  tree=entry.part
  saved={trunk=tree,hitLocal=unpackVec(entry.record.hit),normalLocal=unpackVec(entry.record.normal)}
  local walked,reason=walkStraight(t,c,h,r,tree)
  if not valid(t,c) then return "Parado." end
  if not releaseSprint() then return "Liberação da corrida incerta." end
  if walked then
   local deadline=os.clock()+35
   local misses=0
   while valid(t,c) and exists(tree) and os.clock()<deadline do
    local tool=equipExact(t,c,h,toolName)
    if not tool then
     say("Aguardando ferramenta: "..toolName);task.wait(0.5)
    elseif not valid(t,c) then break
    else
     if trunkClearance(tree,r.Position)<MIN_TRUNK_GAP then say("Muito perto do tronco; nova aproximação.");break end
     if not groundedFloor(c,h,r) then say("Sem apoio real para corte.");break end
     say("Cortando | "..#queue.." cadastradas")
     local ok,why=breakMarked(t,c,r,tool,deadline)
     if not valid(t,c) then break end
     if not exists(tree) then break end
     if not ok then
      if not release() then return "Liberação de entrada incerta." end
      
      if why=="Toque virtual indisponível" or why=="Falha ao clicar" then say(tostring(why));break end
      misses+=1
      say("Aguardando mira | "..tostring(why))
      if misses>=5 then break end
      task.wait(0.45)
     else misses=0;task.wait(0.2) end
    end
   end
  else
   say(tostring(reason))
   -- Falha de apoio: liberar a tentativa, aguardar e reavaliar sem desligar.
   if reason=="Alvo mais próximo disponível." then releaseCamera();tree=nil;saved=nil;continue end
  end
  if not valid(t,c) then return "Parado." end
  if not release() then return "Liberação de entrada incerta." end
  releaseCamera()
  if not exists(tree) then
   -- Ausência pode ser corte ou streaming: não declara recompensa nem remove cadastro.
   entry.part=nil;clearMark(entry);entry.resolveAfter=os.clock()+2
   entry.retryAfter=os.clock()+2
   say("Árvore indisponível | aguardando retorno")
  else
   entry.retryAfter=os.clock()+8
   say("Tentativa sem conclusão | próxima árvore disponível")
  end
  tree=nil;saved=nil
  updateCount()
  task.wait(0.25)
 end
 return valid(t,c) and "Nenhuma árvore cadastrada." or "Parado."
end
local function toggle()
 if not alive or os.clock()-lastToggle<0.35 then return end
 lastToggle=os.clock()
 if active then stop();say("Parado. Confira o local.");return end
 if busy then return end
 if not floorLevel then say("Defina o piso antes de iniciar.");return end
 if #queue==0 then say("Adicione árvores à lista.");return end
 selection=0;paintFloorButton();mark.Text="Adicionar árvores"
 local k=choices[1]
 if not k then say("Escolha a ferramenta de corte.");return end
 hidePicker()
 local c,h,r=localCharacter();if not c then say("Personagem indisponível.");return end
 generation+=1;local t=generation
 active=true;busy=true;start.Text="PARAR";say("Ativo | verificando alvo e ferramenta...")
 task.spawn(function()
  while alive and active and generation==t do
   local char,hum,root=localCharacter()
   if not focused or not char or char==departingCharacter then
    say(not focused and "Ativo | aguardando foco" or "Ativo | aguardando personagem")
   elseif not release() or not releaseSprint() then
    say("Ativo | aguardando liberação segura da entrada")
   else
    local ok,result=pcall(execute,t,char,hum,root,k)
    stopWalking();release();releaseCamera();tree=nil;saved=nil
    if alive and active and generation==t then say("Ativo | recuperando: "..tostring(result)) end
   end
   if alive and active and generation==t then task.wait(2) end
  end
  stopWalking();release();releaseCamera();busy=false
 end)
end
connect(start.Activated,toggle)
connect(sprintButton.Activated,function()
 if busy then return end
 if not releaseSprint() then say("Liberação da corrida incerta.");return end
 sprintIndex=sprintIndex%#sprintKeys+1;paintSprint();savePrefs()
 if sprintKeys[sprintIndex]==hotkey and hotkey then say("Tecla de corrida igual ao atalho; escolha outra.") end
end)
connect(keyButton.Activated,function()
 if busy then return end
 capturing=true;selection=0;paintFloorButton();mark.Text="Adicionar árvores";hidePicker();keyButton.Text="Pressione uma tecla (Esc cancela)"
end)
connect(UIS.InputBegan,function(i,processed)
 if not alive or sprintSending or (sprintHeld and i.KeyCode==sprintHeld) or i.UserInputType~=Enum.UserInputType.Keyboard then return end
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
connect(UIS.WindowFocusReleased,function() focused=false;keyHeld=false;if active then stopWalking();release();releaseCamera();say("Ativo | aguardando foco") end end)
connect(UIS.WindowFocused,function() focused=true end)
connect(mini.Activated,function()
 collapsed=not collapsed;body.Visible=not collapsed
 syncLoaderVisibility(not collapsed)
 hidePicker();status.Visible=not collapsed;padStatus.Visible=not collapsed;panel.Size=UDim2.fromOffset(272,collapsed and 38 or 310);mini.Text=collapsed and "+" or "−";clamp();savePrefs()
end)
local function destroy()
 if not alive then return end
 clamp();savePrefs();stop();alive=false;syncLoaderVisibility(true);clearSafetyPad();hidePicker();clearWatchers();highlights:Destroy()
 for _,c in ipairs(links) do c:Disconnect() end
 gui:Destroy()
 if env.IslandsRestartStop==destroy then env.IslandsRestartStop=nil;env.IslandsRestartBusy=nil end
end
env.IslandsRestartStop=destroy
env.IslandsRestartBusy=function() return alive and (active or busy or sprintHeld~=nil or relyingOnPad()) end
connect(close.Activated,function() if relyingOnPad() then say("Retorne ao chão real antes de fechar.") elseif not releaseSprint() then say("Liberação da corrida incerta.") else destroy() end end)
connect(me.CharacterRemoving,function(char) departingCharacter=char;stopWalking();release();releaseCamera();clearSafetyPad();tree=nil;saved=nil;say("Personagem mudou. Lista preservada.") end)
connect(me.CharacterAdded,function() departingCharacter=nil;task.delay(1,function() if alive and not busy then restoreTargets() end end) end)
task.defer(function() if alive then restoreTargets() end end)
