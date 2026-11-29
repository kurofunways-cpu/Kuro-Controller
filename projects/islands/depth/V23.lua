-- Kuro | Teste independente de profundidade - V23
-- V23: quebra por proximidade; apoio local opcional para acessos horizontais sem piso.
-- V22: QUEBRAR AREA A/B e slot independente da picareta; protege apoio real.
-- V21: tamanhos impares 7x7, 9x9, 11x11, 15x15, 19x19 e A/B livre com centro unico.
-- V18: plataforma manual segue os pes enquanto C estiver pressionado, com opcao ON/OFF no HUD.
-- Somente em experiencias autorizadas. Nao usa remotes de construcao.
-- Blocos cubicos de 3 studs no slot 8; ajuste BLOCK se o jogo usar outra grade.
local Players=game:GetService('Players')
local Run=game:GetService('RunService')
local UIS=game:GetService('UserInputService')
local PF=game:GetService('PathfindingService')
local W=workspace
local me=Players.LocalPlayer
local env=type(getgenv)=='function' and getgenv() or _G
if type(env.KuroDepthTestStop)=='function' then pcall(env.KuroDepthTestStop) end
local vim
pcall(function() vim=game:GetService('VirtualInputManager') end)
local BLOCK,SPEED,MARGIN=3,6,18
-- V9: desce continuamente entre blocos; 6 studs/s livres, 2.7 durante a colocacao.
-- Limita a descida enquanto uma colocacao ainda nao foi confirmada.
local PLACE_SPEED=2.7
local descentRate=SPEED
-- V10: SUBIR controla o apoio mesmo sem personagem sobre ele.
local RISE_SPEED=2
local alive,active,generation=true,false,0
local pad,character,hum,root,edge,dir,anchor,tool,savedCam,pressed,keyDown
local startY,topY,lowestY,lastConfirmed,confirmed= nil,nil,nil,nil,0
local reused=0
local lowestBlockY
local supportY,targetY,mode=nil,nil,'idle'
local riseTarget=nil
local connections={}
local walkDirection=Vector3.zero
local walkBind='KuroDepthWalk_'..tostring(me.UserId)
local workerBusy=false
local toolName
local pendingPlacement
local measuredOffset
local padFollow=false
local descendBlocked=nil
local manualEdge,cornerA,cornerB,markMode
local marks={}
local floorPending
local floorRunning=false
local FLOOR_CAP=400
local floorSizes={7,9,11,15,19,0} -- 0 = A/B livre com lados impares
local floorSizeIndex=1
local pickSlot,pickName=9,nil
local pickKeys={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,Enum.KeyCode.Five,Enum.KeyCode.Six,Enum.KeyCode.Seven,Enum.KeyCode.Eight,Enum.KeyCode.Nine}
local manualPad,manualPadEnabled=nil,true
local manualPadHeld=false
local MANUAL_PAD_SIZE=Vector3.new(4.5,0.25,4.5)
local function connect(signal,fn) local c=signal:Connect(fn);table.insert(connections,c);return c end
local gui=Instance.new('ScreenGui');gui.Name='KuroDepthTest';gui.ResetOnSpawn=false;gui.DisplayOrder=70
local parent=me:WaitForChild('PlayerGui');if type(gethui)=='function' then local ok,p=pcall(gethui);if ok and p then parent=p end end
gui.Parent=parent
local frame=Instance.new('Frame',gui);frame.Size=UDim2.fromOffset(288,502);frame.Position=UDim2.new(0,20,0.5,-251);frame.BackgroundColor3=Color3.fromRGB(23,27,37);frame.BorderSizePixel=0
Instance.new('UICorner',frame).CornerRadius=UDim.new(0,9)
local function label(text,y,height,size)
 local l=Instance.new('TextLabel',frame);l.Position=UDim2.fromOffset(12,y);l.Size=UDim2.new(1,-24,0,height);l.BackgroundTransparency=1;l.TextColor3=Color3.fromRGB(230,234,243);l.Font=Enum.Font.Gotham;l.TextSize=size;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextWrapped=true;l.Text=text;return l
end
local title=label('KURO | PROFUNDIDADE V23',8,27,15);title.Font=Enum.Font.GothamBold;title.Active=true
local stats=label('',43,105,12);stats.TextYAlignment=Enum.TextYAlignment.Top
local status=label('Coloque blocos cubicos no slot 8. Inicie sobre uma ilha.',149,73,12);status.TextColor3=Color3.fromRGB(181,205,249)
local function say(s) if alive then status.Text=s end end
local function button(name,x,y,w,color)
 local b=Instance.new('TextButton',frame);b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(w,31);b.BackgroundColor3=color;b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextSize=12;b.Text=name;b.BorderSizePixel=0;Instance.new('UICorner',b).CornerRadius=UDim.new(0,5);return b
end
local go=button('INICIAR',12,229,128,Color3.fromRGB(37,115,83));local pause=button('PAUSAR',148,229,128,Color3.fromRGB(110,86,36))
local up=button('SUBIR',12,265,128,Color3.fromRGB(58,81,137));local delete=button('EXCLUIR',148,265,128,Color3.fromRGB(134,52,61))
local markEdge=button('MARCAR BORDA',12,301,128,Color3.fromRGB(58,81,137))
local autoEdge=button('BORDA AUTO',148,301,128,Color3.fromRGB(58,81,137))
local markA=button('PONTO A',12,337,82,Color3.fromRGB(58,81,137))
local markB=button('PONTO B',100,337,82,Color3.fromRGB(58,81,137))
local build=button('FAZER CHAO',188,337,88,Color3.fromRGB(37,115,83))
local selection=label('Borda: auto | Chao: marque A e B',370,20,10)
local manualButton=button('PLATAFORMA C: ON',12,395,264,Color3.fromRGB(37,115,83))
local sizeButton=button('CHAO: 7x7 BLOCOS',12,431,264,Color3.fromRGB(58,81,137))
local breakButton=button('QUEBRAR AREA',12,467,128,Color3.fromRGB(134,52,61))
local pickButton=button('PICARETA: SLOT 9',148,467,128,Color3.fromRGB(58,81,137))
local drag,dragStart,frameStart
connect(title.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=i;dragStart=i.Position;frameStart=frame.AbsolutePosition end end)
connect(UIS.InputChanged,function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i==drag) then local d=i.Position-dragStart;local cam=W.CurrentCamera;local v=cam and cam.ViewportSize or Vector2.new(800,600);frame.Position=UDim2.fromOffset(math.clamp(frameStart.X+d.X,0,math.max(0,v.X-288)),math.clamp(frameStart.Y+d.Y,0,math.max(0,v.Y-502))) end end)
connect(UIS.InputEnded,function(i) if i==drag then drag=nil end end)
local function killY() return W.FallenPartsDestroyHeight end
-- V12: remove a parada fixa em Y=-90; conserva a margem do limite de queda do motor.
local function safeY() return killY()+MARGIN end
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function footOffset() return measuredOffset or (hum.HipHeight+root.Size.Y*0.5) end
local function valid(t) return alive and active and t==generation and me.Character==character and hum and hum.Health>0 and root and root.Parent end
local function equipped() return character and character:FindFirstChildOfClass('Tool') end
-- O apoio manual nao e bloco de construcao nem entra nas sondagens automaticas.
local function queryExclusions(c)
 local list={}
 if c then list[#list+1]=c end
 if pad then list[#list+1]=pad end
 if manualPad then list[#list+1]=manualPad end
 return list
end
local function rayParams(collide)
 local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Exclude;p.FilterDescendantsInstances=queryExclusions(character);p.RespectCanCollide=collide;p.IgnoreWater=true;return p
end
local function boxFree(center,size)
 local p=OverlapParams.new();p.FilterType=Enum.RaycastFilterType.Exclude;p.FilterDescendantsInstances=queryExclusions(character);p.RespectCanCollide=true;p.MaxParts=1
 return #W:GetPartBoundsInBox(CFrame.new(center),size,p)==0
end
local function releaseInput()
 if pressed and vim then local p=pressed;pcall(function() vim:SendMouseButtonEvent(p.x,p.y,0,false,game,0) end) end;pressed=nil
 if keyDown and vim then pcall(function() vim:SendKeyEvent(false,keyDown==true and Enum.KeyCode.Eight or keyDown,false,game) end) end;keyDown=false
end
local function restoreCam()
 local s=savedCam;savedCam=nil;if not s then return end
 pcall(function() if s.cam==W.CurrentCamera then s.cam.CameraType=s.kind;s.cam.CameraSubject=s.subject end;me.CameraMode=s.mode;UIS.MouseBehavior=s.mouse;UIS.MouseIconEnabled=s.icon end)
end
local function freeze()
 generation+=1;active=false;floorRunning=false;markMode=nil;targetY=nil;riseTarget=nil;descentRate=SPEED;padFollow=false;walkDirection=Vector3.zero;releaseInput();restoreCam();if hum and hum.Parent then hum:Move(Vector3.zero,false) end
 if pad and pad.Parent then mode='paused' else mode='idle' end
end
local function halt(msg) freeze();say(msg) end
local function removePad() if pad then pad:Destroy();pad=nil end;supportY=nil;targetY=nil;riseTarget=nil end
local function removeManualPad()
 manualPadHeld=false
 if manualPad then manualPad:Destroy();manualPad=nil end
end
local function paintManualPad()
 manualButton.Text=manualPadEnabled and 'PLATAFORMA C: ON' or 'PLATAFORMA C: OFF'
 manualButton.BackgroundColor3=manualPadEnabled and Color3.fromRGB(37,115,83) or Color3.fromRGB(110,86,36)
end
local function manualPadCenter(c,h,r)
 local offset=h.HipHeight+r.Size.Y*0.5
 if h.RigType==Enum.HumanoidRigType.R6 then
  local leg=c:FindFirstChild('Left Leg')
  if leg and leg:IsA('BasePart') then offset+=leg.Size.Y end
 end
 if c==character and measuredOffset then offset=measuredOffset end
 offset=math.max(1,offset)
 local foot=r.Position.Y-offset
 if foot<safeY() then return nil,'Abaixo da margem de seguranca. Plataforma nao criada.' end
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances=queryExclusions(c);rp.RespectCanCollide=true;rp.IgnoreWater=true
 local ground=W:Raycast(r.Position,Vector3.new(0,-(offset+0.5),0),rp)
 local y=foot-0.06
 -- Se ja estiver apoiado em piso real, posiciona a placa fina sobre o piso.
 if ground and ground.Normal.Y>=0.65 and math.abs(foot-ground.Position.Y)<=0.35 and h.FloorMaterial~=Enum.Material.Air then
  y=ground.Position.Y+MANUAL_PAD_SIZE.Y+0.02
 end
 return Vector3.new(r.Position.X,y-MANUAL_PAD_SIZE.Y/2,r.Position.Z)
end
local function updateManualPad(silent)
 if not alive or not manualPadEnabled then return false end
 if active or workerBusy or riseTarget or markMode then if not silent then say('Pause a operacao ou termine a marcacao antes de usar C.') end;return false end
 if pad and pad.Parent then if not silent then say('Use o apoio de descida existente ou retorne ao piso antes de usar C.') end;return false end
 if env.KuroUniversalGetState and env.KuroKeyControllerStop then if not silent then say('Feche o controlador principal.') end;return false end
 local c=me.Character
 local h=c and c:FindFirstChildOfClass('Humanoid')
 local r=c and c:FindFirstChild('HumanoidRootPart')
 if not r or not h or h.Health<=0 then if not silent then say('Personagem indisponivel.') end;return false end
 local center,reason=manualPadCenter(c,h,r)
 if not center then if not silent then say(reason) end;return false end
 local q=OverlapParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances=queryExclusions(c);q.RespectCanCollide=true;q.MaxParts=1
 if #W:GetPartBoundsInBox(CFrame.new(center),MANUAL_PAD_SIZE-Vector3.new(0.04,0.04,0.04),q)>0 then
  if not silent then say('Sem espaco livre para a plataforma C. Apoio anterior mantido.') end
  return false
 end
 if not manualPad or not manualPad.Parent then
  manualPad=Instance.new('Part')
  manualPad.Name='KuroDepthManualPlatform'
  manualPad.Size=MANUAL_PAD_SIZE
  manualPad.Anchored=true
  manualPad.CanCollide=true
  manualPad.CanTouch=false
  manualPad.Transparency=0.45
  manualPad.Color=Color3.fromRGB(85,155,225)
  manualPad.Parent=W
 end
 manualPad.CFrame=CFrame.new(center)
 return true
end
local function createManualPad()
 if not manualPadEnabled then return end
 manualPadHeld=true
 if updateManualPad(false) then
  say('Plataforma C ativa. Segure C para seguir | solte para parar.')
 else
  manualPadHeld=false
 end
end
connect(manualButton.Activated,function()
 if active or workerBusy or riseTarget then say('Pause a operacao antes de mudar a plataforma C.');return end
 manualPadEnabled=not manualPadEnabled
 if not manualPadEnabled then removeManualPad() else manualPadHeld=false end
 paintManualPad()
 say(manualPadEnabled and 'Plataforma C ligada. Segure C para seguir.' or 'Plataforma C desligada e removida.')
end)
local function close()
 if not alive then return end;freeze();alive=false;Run:UnbindFromRenderStep(walkBind);removePad();removeManualPad();for _,c in ipairs(connections) do c:Disconnect() end;for _,m in pairs(marks) do m:Destroy() end;gui:Destroy();if env.KuroDepthTestStop==close then env.KuroDepthTestStop=nil end
end
env.KuroDepthTestStop=close
Run:BindToRenderStep(walkBind,Enum.RenderPriority.Character.Value+1,function()
 if active and hum and hum.Parent and hum.Health>0 then hum:Move(walkDirection,false) end
end)
local function updateStats()
 local y=root and root.Parent and root.Position.Y
 stats.Text=string.format('Y atual: %s | menor Y: %s\nDescida: %s studs\nNovos: %d | existentes: %d\nMenor bloco Y: %s\nLimite de queda: %.1f | parada: %.1f',y and string.format('%.1f',y) or '--',lowestY and string.format('%.1f',lowestY) or '--',startY and lowestY and string.format('%.1f',math.max(0,startY-lowestY)) or '--',confirmed,reused,lowestBlockY and string.format('%.1f',lowestBlockY) or '--',killY(),safeY())
end
local function onPad()
 if not pad or not pad.Parent or not supportY or not root or not root.Parent or not hum or hum.Health<=0 then return false end
 if me.Character~=character then return false end
 local localPos=pad.CFrame:PointToObjectSpace(root.Position)
 local gap=root.Position.Y-footOffset()-supportY
 return math.abs(localPos.X)<=pad.Size.X/2+0.45 and math.abs(localPos.Z)<=pad.Size.Z/2+0.45 and gap>=-0.6 and gap<=1.5
end
connect(Run.PreSimulation,function(dt)
 if not alive then return end
 if manualPadHeld then
  if not updateManualPad(true) then manualPadHeld=false end
 end
 -- A subida tem estado proprio: nao depende de valid(t), active, nem dos pes.
 if riseTarget and mode=='rising' then
  if not pad or not pad.Parent or not supportY then halt('Plataforma indisponivel.');return end
  local nextY=math.min(riseTarget,supportY+RISE_SPEED*math.min(dt,0.05))
  local step=nextY-supportY
  if step>0 then
   local rp=rayParams(true)
   local hit=W:Blockcast(pad.CFrame,Vector3.new(pad.Size.X-0.15,pad.Size.Y-0.08,pad.Size.Z-0.15),Vector3.new(0,step+0.06,0),rp)
   if not hit and onPad() then
    local head=character:FindFirstChild('Head')
    local headTop=head and head.Position.Y+head.Size.Y/2 or root.Position.Y+2.5
    hit=W:Blockcast(CFrame.new(root.Position.X,headTop-0.2,root.Position.Z),Vector3.new(2.2,0.4,2.2),Vector3.new(0,step+0.06,0),rp)
   end
   if hit then halt('Subida obstruida: '..hit.Instance.Name..'. Apoio mantido.');return end
   supportY=nextY
   pad.CFrame=CFrame.new(pad.Position.X,supportY-pad.Size.Y*0.5,pad.Position.Z)
  end
  if supportY>=riseTarget-0.001 then riseTarget=nil;mode='raised' end
  return
 end
 if root and root.Parent and hum and hum.Health>0 then
  if startY then lowestY=lowestY and math.min(lowestY,root.Position.Y) or root.Position.Y end
  if pad and pad.Parent and supportY then
   local foot=root.Position.Y-footOffset()
   if padFollow and active then
    pad.CFrame=CFrame.new(root.Position.X,supportY-pad.Size.Y*0.5,root.Position.Z)
   end
   if targetY and active then
    if targetY<supportY and root.Position.Y<=safeY() then halt('Margem de seguranca atingida. SUBIR para voltar.');return end
    local gap=foot-supportY
    if targetY<supportY and gap<=1.25 and gap>=-1.2 then
     local nextY=math.max(targetY,supportY-descentRate*math.min(dt,0.05))
     local step=supportY-nextY
     -- Testa apenas o segmento imediatamente abaixo do apoio, nao a caixa inteira da ilha.
     local hit=W:Blockcast(pad.CFrame,Vector3.new(pad.Size.X-0.15,pad.Size.Y-0.08,pad.Size.Z-0.15),Vector3.new(0,-(step+0.12),0),rayParams(true))
     if hit then descendBlocked=hit.Instance.Name else supportY=nextY;descendBlocked=nil end
    elseif targetY>supportY and math.abs(gap)<1.25 then supportY=math.min(targetY,supportY+RISE_SPEED*math.min(dt,0.05)) end
   end
   pad.CFrame=CFrame.new(pad.Position.X,supportY-pad.Size.Y*0.5,pad.Position.Z)
   if active and not floorRunning and foot<supportY-1.8 then halt('Perdeu contato com a plataforma. Descida interrompida.');return end
  end
 end
end)
local lastHud=0;connect(Run.Heartbeat,function() if os.clock()-lastHud>0.2 then lastHud=os.clock();updateStats() end end)
local function moveTo(t,pos,seconds,follow)
 local deadline=os.clock()+seconds
 padFollow=follow==true
 while valid(t) and os.clock()<deadline do
  local d=flat(pos-root.Position);if d.Magnitude<(follow and 0.35 or 0.55) then padFollow=false;walkDirection=Vector3.zero;hum:Move(Vector3.zero,false);return true end
  if follow and pad then pad.CFrame=CFrame.new(root.Position.X,supportY-pad.Size.Y*0.5,root.Position.Z) end
  walkDirection=d.Unit;Run.Heartbeat:Wait()
 end
 padFollow=false;if valid(t) then walkDirection=Vector3.zero;hum:Move(Vector3.zero,false) end;return false
end
local function settle(t,y)
 if y<safeY() then return false,'Margem de queda atingida.' end
 local delta=y-supportY
 if delta>0.05 then
  -- Na subida, confirma espaco para o corpo acima da posicao atual.
  local head=character:FindFirstChild('Head')
  local headTop=head and head.Position.Y+head.Size.Y/2 or root.Position.Y+2.5
  if W:Blockcast(CFrame.new(root.Position.X,headTop-0.2,root.Position.Z),Vector3.new(2.2,0.4,2.2),Vector3.new(0,delta,0),rayParams(true)) then return false,'Subida obstruida.' end
 end
 descendBlocked=nil;descentRate=SPEED
 walkDirection=Vector3.zero;targetY=y;local deadline=os.clock()+math.abs(delta)/(delta>0 and RISE_SPEED or SPEED)+12
 local lastSupport,lastProgress,nextStatus=supportY,os.clock(),0
 while valid(t) and os.clock()<deadline do
  hum:Move(Vector3.zero,false)
  local gap=root.Position.Y-footOffset()-supportY
  if math.abs(supportY-lastSupport)>0.1 then lastSupport=supportY;lastProgress=os.clock() end
  if math.abs(supportY-y)<0.06 and math.abs(gap)<1.0 and math.abs(root.AssemblyLinearVelocity.Y)<3 then targetY=nil;return true end
  if os.clock()>=nextStatus then
   nextStatus=os.clock()+0.5
   say(string.format('%s | apoio %.1f > %.1f | pes %.2f',delta<0 and 'Descendo' or 'Subindo',supportY,y,gap))
  end
  if os.clock()-lastProgress>4 then
   targetY=nil
   if descendBlocked then return false,'Obstaculo abaixo da plataforma: '..descendBlocked end
   return false,string.format('Apoio sem progresso: distancia dos pes %.2f studs.',gap)
  end
  Run.Heartbeat:Wait()
 end
 targetY=nil;return false,'Tempo limite na plataforma.' 
end
-- Nao espera a velocidade vertical zerar: inicia o clique ao entrar na janela.
-- O limite inferior protege o alcance caso a replicacao seja lenta.
local function enterPlacementWindow(t,y)
 local beginY=y+0.5
 local limit=math.max(safeY(),y-2.3)
 if y<safeY() or supportY<limit-0.1 then return false,'Apoio fora da janela segura; use SUBIR.' end
 walkDirection=Vector3.zero;descendBlocked=nil
 targetY=math.min(supportY,limit);descentRate=supportY<=beginY+0.06 and PLACE_SPEED or SPEED
 local lastSupport,lastProgress=supportY,os.clock()
 local deadline=os.clock()+math.max(0,supportY-beginY)/SPEED+12
 while valid(t) and os.clock()<deadline do
  local foot=root.Position.Y-footOffset()
  if supportY<=beginY+0.06 then
   descentRate=PLACE_SPEED
   if foot-supportY>=-1.2 and foot-supportY<=1.25 and foot<=beginY+0.15 then return true end
  end
  if math.abs(lastSupport-supportY)>0.1 then lastSupport=supportY;lastProgress=os.clock() end
  if os.clock()-lastProgress>4 then
   targetY=nil
   return false,descendBlocked and ('Obstaculo abaixo da plataforma: '..descendBlocked) or 'Sem progresso na janela de colocacao.'
  end
  Run.Heartbeat:Wait()
 end
 targetY=nil;return false,'Janela de colocacao interrompida.'
end
local function cube(p)
 return p and p:IsA('BasePart') and math.abs(p.Size.X-BLOCK)<0.25 and math.abs(p.Size.Y-BLOCK)<0.25 and math.abs(p.Size.Z-BLOCK)<0.25 and math.abs(p.CFrame.UpVector.Y)>0.99
end
local function findEdge(t)
 local origin=root.Position;local offset=footOffset();local rp=rayParams(true)
 local probeOrigin=manualEdge and manualEdge+Vector3.new(0,offset,0) or origin
 local base=W:Raycast(probeOrigin,Vector3.new(0,-offset-3,0),rp)
 if not base then return nil end
 local function floorAt(p)
  local h=W:Raycast(Vector3.new(p.X,base.Position.Y+3,p.Z),Vector3.new(0,-6,0),rp)
  return h and h.Normal.Y>0.55 and h or nil
 end
 local function directTo(rim)
  local delta=flat(rim-origin);if delta.Magnitude<0.1 then return true end
  for d=0,delta.Magnitude,1 do if not floorAt(origin+delta.Unit*d) then return false end end
  local body=Vector3.new(2,math.max(2,offset+1),2)
  return not W:Blockcast(CFrame.new(origin+Vector3.new(0,0.45,0)),body,delta,rp)
 end
 local choices={}
 for i=0,7 do
  local angle=i*math.pi/4;local d=Vector3.new(math.cos(angle),0,math.sin(angle))
  local last=0
  for dist=1,(manualEdge and 10 or 180) do
   if not valid(t) then return nil end
   if not floorAt(probeOrigin+d*dist) then
    local lo,hi=last,dist
    for _=1,6 do local mid=(lo+hi)/2;if floorAt(probeOrigin+d*mid) then lo=mid else hi=mid end end
    local boundary=probeOrigin+d*((lo+hi)/2)
    local inside=boundary-d*1.8
    local rimFloor=floorAt(inside)
    if rimFloor then
     local rim=Vector3.new(inside.X,rimFloor.Position.Y+offset,inside.Z)
     local out=boundary+d*3.0
     local outside=Vector3.new(out.X,rim.Y,out.Z)
     -- A borda pode ser MeshPart/terreno grande, nao necessariamente um cubo.
     -- Procura a face inferior real, perto da borda, com raio de baixo para cima.
     for _,inset in ipairs({0.8,1.4,2.0}) do
      local q=boundary-d*inset
      local y=math.max(safeY()+3,rimFloor.Position.Y-45)
      local below=Vector3.new(q.X,y,q.Z)
      local under=W:Raycast(below,Vector3.new(0,rimFloor.Position.Y+0.25-y,0),rp)
      if under and under.Normal.Y< -0.7 and under.Instance:IsA('BasePart') and not floorAt(outside) then
       local point=under.Position
       if cube(under.Instance) then point=under.Instance.Position-Vector3.new(0,BLOCK/2,0) end
       if flat(point-outside).Magnitude<=5.5 and math.abs(point.Y-rimFloor.Position.Y)<=45 then
        table.insert(choices,{part=under.Instance,point=point,dir=d,rim=rim,outside=outside,distance=flat(rim-(manualEdge or origin)).Magnitude})
        break
       end
      end
     end
    end
    break
   end
   last=dist;if dist%20==0 then Run.Heartbeat:Wait() end
  end
 end
 table.sort(choices,function(a,b) return a.distance<b.distance end)
 for _,e in ipairs(choices) do
  if not valid(t) then return nil end
  if directTo(e.rim) then e.waypoints={};return e end
  local p=PF:CreatePath({AgentRadius=1.5,AgentHeight=5,AgentCanJump=false,AgentCanClimb=false,WaypointSpacing=3})
  local ok=pcall(function() p:ComputeAsync(root.Position,e.rim-Vector3.new(0,offset-0.15,0)) end)
  if ok and p.Status==Enum.PathStatus.Success then local w=p:GetWaypoints();p:Destroy();if #w>0 then e.waypoints=w;return e end else p:Destroy() end
 end
 return nil
end
-- V20: confirma equipagem sem rejeitar estados intermediarios da hotbar.
local function equip8(t)
 if not vim or not valid(t) then return false,'Personagem ou input indisponivel.' end
 local held=equipped()
 if held and toolName and held.Name==toolName and held.Parent==character then
  tool=held;return true
 end
 -- Sem identidade confirmada, esvazia a mao antes de selecionar o slot.
 -- Nao aceita um item qualquer que ja estava equipado.
 hum:UnequipTools()
 local untilEmpty=os.clock()+2.5
 while valid(t) and equipped() and os.clock()<untilEmpty do Run.Heartbeat:Wait() end
 if not valid(t) then return false,'Cancelado.' end
 if equipped() then return false,'A mao nao esvaziou; item atual: '..equipped().Name end
 keyDown=true
 local ok=pcall(function() vim:SendKeyEvent(true,Enum.KeyCode.Eight,false,game) end)
 task.wait(0.07);releaseInput()
 if not ok then return false,'Falha ao enviar tecla 8.' end
 local deadline=os.clock()+5
 local observed,last,since=nil,nil,nil
 while valid(t) and os.clock()<deadline do
  local v=equipped()
  if v and v.Parent==character then
   observed=v.Name
   if not toolName or v.Name==toolName then
    if last~=v then last=v;since=os.clock()
    elseif os.clock()-since>=0.15 then
     tool=v;toolName=v.Name;return true
    end
   else last=nil;since=nil end
  else last=nil;since=nil end
  Run.Heartbeat:Wait()
 end
 if not valid(t) then return false,'Cancelado.' end
 if observed then return false,'Slot 8: item observado '..observed..' | esperado '..(toolName or 'confirmacao estavel') end
 return false,'Slot 8: nenhuma ferramenta replicada em 5s.'
end
local function ensure8(t)
 if not valid(t) then return false,'Cancelado.' end
 local held=equipped()
 if held and toolName and held.Name==toolName and held.Parent==character then tool=held;return true end
 say('Verificando bloco original no slot 8...')
 return equip8(t)
end
-- Camera externa: mantem a distancia de interacao medida pelo personagem,
-- mas valida a face a partir da posicao real da camera em terceira pessoa.
local function aimAt(point,part,normal)
 normal=normal or -Vector3.yAxis
 local cam=W.CurrentCamera;if not cam then return nil end
 local head=character:FindFirstChild('Head');local eye=head and head.Position or root.Position+Vector3.new(0,1.5,0)
 local delta=point-eye;if delta.Magnitude<0.05 or delta.Magnitude>7 then return nil end
 if not savedCam then savedCam={cam=cam,kind=cam.CameraType,subject=cam.CameraSubject,mode=me.CameraMode,mouse=UIS.MouseBehavior,icon=UIS.MouseIconEnabled} end
 if savedCam.cam~=cam then return nil end
 local outward=normal.Y< -0.8 and flat(eye-point) or flat(normal)
 if outward.Magnitude<0.1 then outward=dir or Vector3.zAxis end
 outward=outward.Unit
 local side=Vector3.new(-outward.Z,0,outward.X)
 local q=rayParams(true)
 local function usable(origin)
  if (origin-eye).Magnitude<3.5 or (origin-root.Position).Magnitude<3.5 then return false end
  if (origin-point):Dot(normal)<0.12 then return false end
  if W:Raycast(eye,origin-eye,q) then return false end
  local d=point-origin
  if d.Magnitude<0.05 then return false end
  local hit=W:Raycast(origin,d.Unit*(d.Magnitude+0.5),q)
  return hit and hit.Instance==part and hit.Normal:Dot(normal)>=0.8
 end
 local origin=savedCam.origin
 if origin and savedCam.eye then origin=origin+(eye-savedCam.eye) end
 if not origin or not usable(origin) then
  origin=nil
  -- Visao lateral/diagonal, evitando colocar o avatar entre camera e face.
  for _,distance in ipairs({6,5,4}) do
   for _,angle in ipairs({55,-55,85,-85,25,-25,0}) do
    local theta=math.rad(angle)
    local candidate=eye+(outward*math.cos(theta)+side*math.sin(theta))*distance
    if normal.Y< -0.8 then candidate=Vector3.new(candidate.X,math.min(eye.Y+0.4,point.Y-0.6),candidate.Z)
    else candidate=Vector3.new(candidate.X,eye.Y+0.4,candidate.Z) end
    if usable(candidate) then origin=candidate;break end
   end
   if origin then break end
  end
 end
 if not origin then return nil end
 savedCam.origin=origin;savedCam.eye=eye
 cam.CameraType=Enum.CameraType.Scriptable;me.CameraMode=Enum.CameraMode.Classic;UIS.MouseBehavior=Enum.MouseBehavior.Default
 local look=point-origin
 cam.CFrame=CFrame.lookAt(origin,point,math.abs(look.Unit.Y)>0.98 and Vector3.zAxis or Vector3.yAxis);cam.Focus=CFrame.new(point);return cam
end
-- O fantasma de colocacao pode ter o mesmo tamanho e posicao do bloco real.
-- Para este teste com blocos solidos, nunca confirme uma previa translucida
-- ou sem colisao, mesmo se ela permanecer durante varios frames.
local function solidBlock(v)
 return cube(v) and v:IsDescendantOf(W) and v.CanCollide and v.Transparency<=0.1
end
local function partsAt(pos,wide)
 local p=OverlapParams.new();p.FilterType=Enum.RaycastFilterType.Exclude;p.FilterDescendantsInstances=queryExclusions(character);p.MaxParts=0;p.RespectCanCollide=true
 local found={};local span=wide and 10 or 3.5
 for _,v in ipairs(W:GetPartBoundsInBox(CFrame.new(pos),Vector3.new(span,2.5,span),p)) do
  if solidBlock(v) and math.abs(v.Position.Y-pos.Y)<0.9 and flat(v.Position-pos).Magnitude<(wide and 3.2 or 0.9) then found[v]=true end
 end
 return found
end
-- Confirma somente uma peca nova na camada esperada. Guarda tentativa incerta
-- para nao duplicar clique quando a replicacao demora ou o usuario pausa.
local function confirmPlacement(t,attempt,seconds)
 local deadline=os.clock()+seconds
 local stable,since
 while valid(t) and os.clock()<deadline do
  local detected,count=nil,0
  for v in pairs(partsAt(attempt.expected,attempt.wide)) do
   if not attempt.existing[v] and v~=attempt.part then
    local top=v.Position.Y+v.Size.Y*0.5
    local d=v.CFrame:PointToObjectSpace(attempt.point)
    if math.abs(top-attempt.point.Y)<=0.9 and math.abs(d.X)<=v.Size.X*0.5+0.8 and math.abs(d.Z)<=v.Size.Z*0.5+0.8 then
     count+=1;detected=v
    end
   end
  end
  if count==1 then
   if stable~=detected then stable=detected;since=os.clock() end
   if os.clock()-since>=0.45 and solidBlock(detected) then return detected end
  else stable=nil;since=nil end
  Run.Heartbeat:Wait()
 end
 return nil,'Clique enviado, mas nenhum bloco solido confirmado (previa nao conta). Y esperado: '..string.format('%.1f',attempt.expected.Y)..'. INICIAR verifica novamente, sem repetir clique.'
end
local function placeBelow(t,part)
 if not valid(t) or equipped()~=tool or not part.Parent then return nil,'Ferramenta ou bloco de apoio mudou.' end
 local wide=not cube(part)
 local point=wide and edge.point or part.Position-Vector3.new(0,BLOCK/2,0)
 local expected=point-Vector3.new(0,BLOCK/2,0)
 if expected.Y-BLOCK/2<safeY() then return nil,'Margem de seguranca antes da altura de queda.' end
 local existing=partsAt(expected,wide)
 -- Reutiliza a peca ja presente somente se for a continuidade vertical real.
 -- Nao conta como construcao nova, nem envia clique em celula ocupada.
 local occupied,count=nil,0
 for v in pairs(existing) do
  local d=v.CFrame:PointToObjectSpace(point)
  if v~=part and math.abs(d.X)<v.Size.X*0.5-0.05 and math.abs(d.Z)<v.Size.Z*0.5-0.05 then
   if math.abs(v.Position.Y+v.Size.Y*0.5-point.Y)>0.25 or v.Position.Y>=point.Y then
    return nil,'Celula ocupada por bloco desalinhado; sem clique.'
   end
   if not wide and flat(v.Position-part.Position).Magnitude>0.25 then
    return nil,'Bloco existente fora da coluna vertical; sem clique.'
   end
   count+=1;occupied=v
  end
 end
 if count>1 then return nil,'Mais de um bloco na celula; sem clique.' end
 if occupied then
  Run.Heartbeat:Wait()
  if not valid(t) or not solidBlock(occupied) or not part:IsDescendantOf(W) then return nil,'Bloco existente mudou; tente novamente.' end
  if not partsAt(expected,wide)[occupied] then return nil,'Bloco existente mudou de posicao.' end
  return occupied,'existing'
 end
 local cam=aimAt(point,part);if not cam then return nil,'Sem visada externa segura ou face fora do alcance do personagem.' end
 Run.RenderStepped:Wait();if not valid(t) then return nil,'Cancelado.' end
 cam=aimAt(point,part);if not cam then return nil,'Camera indisponivel.' end
 local size=cam.ViewportSize;local x,y=math.floor(size.X/2+0.5),math.floor(size.Y/2+0.5)
 local fp,fs=frame.AbsolutePosition,frame.AbsoluteSize
 if x>=fp.X-8 and x<=fp.X+fs.X+8 and y>=fp.Y-8 and y<=fp.Y+fs.Y+8 then return nil,'HUD na frente da mira; arraste-o para o canto.' end
 if UIS:GetFocusedTextBox() then return nil,'Campo de texto ativo.' end
 local pg=me:FindFirstChildOfClass('PlayerGui')
 if pg then
  local inset=Vector2.zero;pcall(function() inset=game:GetService('GuiService'):GetGuiInset() end)
  for _,p in ipairs({Vector2.new(x,y),Vector2.new(x,y)-inset}) do
   local checked,objects=pcall(function() return pg:GetGuiObjectsAtPosition(p.X,p.Y) end)
   if checked then for _,item in ipairs(objects) do
    if item:IsA('GuiButton') or item:IsA('TextBox') or item:IsA('ScrollingFrame') or (item:IsA('Frame') and item.Active) then return nil,'Interface na frente da mira.' end
   end end
  end
 end
 local ok=pcall(function() vim:SendMouseMoveEvent(x,y,game) end);if not ok then return nil,'Cursor virtual indisponivel.' end
 -- Espera a previa atualizar, mas nao usa a previa como prova de construcao.
 local previewUntil=os.clock()+0.25
 repeat
  Run.RenderStepped:Wait()
  if not valid(t) or equipped()~=tool then return nil,'Cancelado.' end
  cam=aimAt(point,part);if not cam then return nil,'Camera indisponivel.' end
 until os.clock()>=previewUntil
 local ray=cam:ViewportPointToRay(x,y);local hit=W:Raycast(ray.Origin,ray.Direction*((point-ray.Origin).Magnitude+0.75),rayParams(true))
 if not hit or hit.Instance~=part or hit.Normal.Y>-0.8 then return nil,'Face inferior nao confirmada; sem clique.' end
 -- Um clique por etapa; nunca repete clique incerto.
 pendingPlacement={part=part,point=hit.Position,expected=expected,wide=wide,existing=existing}
 say('Previa ignorada | pressionando clique esquerdo...')
 pressed={x=x,y=y};ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
 if not ok then releaseInput();return nil,'Falha ao pressionar clique; resultado incerto.' end
 local releaseAt=os.clock()+0.16
 repeat Run.Heartbeat:Wait() until os.clock()>=releaseAt or not valid(t)
 if not valid(t) then releaseInput();return nil,'Cancelado.' end
 local released=pcall(function() vim:SendMouseButtonEvent(x,y,0,false,game,0) end)
 if not released then releaseInput();return nil,'Falha ao soltar clique; resultado incerto.' end
 pressed=nil
 say('Clique esquerdo enviado | aguardando bloco solido...')
 return confirmPlacement(t,pendingPlacement,7)
end
local function worker(t)
 if not pad then
  say(manualEdge and 'Validando borda marcada...' or 'Procurando borda acessivel (ate 180 studs)...');edge=findEdge(t)
  if not edge then return 'Nenhuma borda com face inferior e caminho validados. Aproxime-se da borda e tente.' end
  for _,w in ipairs(edge.waypoints) do if not moveTo(t,w.Position,5,false) then return 'Caminho ate a borda interrompido.' end end
  if not moveTo(t,edge.rim,4,false) then return 'Nao chegou na borda.' end
  if not valid(t) then return 'Cancelado.' end
  local equippedOK,equipReason=equip8(t);if not equippedOK then return equipReason end
  if not valid(t) then return 'Cancelado.' end
  -- Calibra a altura real dos pes sobre o piso antes de sair da ilha.
  local ground=W:Raycast(root.Position,Vector3.new(0,-(footOffset()+3),0),rayParams(true))
  if not ground or ground.Normal.Y<0.55 then return 'Piso da borda nao confirmado.' end
  measuredOffset=root.Position.Y-ground.Position.Y
  if measuredOffset<1 or measuredOffset>8 then measuredOffset=nil;return 'Altura do personagem invalida.' end
  topY=ground.Position.Y-0.04;supportY=topY
  pad=Instance.new('Part');pad.Name='KuroDepthLocalPlatform';pad.Size=Vector3.new(3.2,0.5,3.2);pad.Anchored=true;pad.CanCollide=true;pad.CanTouch=false;pad.Transparency=0.45;pad.Color=Color3.fromRGB(110,92,210);pad.CFrame=CFrame.new(root.Position.X,supportY-0.25,root.Position.Z);pad.Parent=W
  anchor=edge.part;dir=edge.dir;mode='edge';say('Saindo pela borda com apoio...')
  if not moveTo(t,edge.outside,5,true) then return 'Nao saiu da borda com seguranca.' end
  -- Confirma que a coluna e o corpo estao fora da ilha antes de iniciar a descida.
  local cleared=false
  for i=0,3 do
   if not valid(t) then return 'Cancelado.' end
   local pos=root.Position
   local remaining=flat(edge.point-pos).Magnitude
   local floor=W:Raycast(pos,Vector3.new(0,-(footOffset()+1.5),0),rayParams(true))
   local obstruction=W:Blockcast(CFrame.new(pos.X,supportY+0.25,pos.Z),Vector3.new(3.05,0.4,3.05),Vector3.new(0,-1.0,0),rayParams(true))
   if not floor and not obstruction then cleared=true;break end
   if i==3 or remaining+0.5>5.5 then break end
   if not moveTo(t,pos+dir*0.5,2,true) then break end
  end
  if not cleared then return 'Borda ainda tem piso/obstaculo sob o apoio. SUBIR para voltar.' end
  edge.outside=Vector3.new(root.Position.X,edge.outside.Y,root.Position.Z)
  pad.CFrame=CFrame.new(root.Position.X,supportY-0.25,root.Position.Z);mode='depth' 
 end
 if not anchor or not anchor.Parent then return 'Bloco de referencia desapareceu.' end
 if pendingPlacement then
  say('Conferindo a ultima colocacao antes de continuar...')
  local placed,why=confirmPlacement(t,pendingPlacement,7)
  if not placed then return why end
  anchor=placed;confirmed+=1;lastConfirmed=placed.Position.Y;lowestBlockY=lowestBlockY and math.min(lowestBlockY,lastConfirmed) or lastConfirmed;pendingPlacement=nil
 end
 while valid(t) do
  if not anchor.Parent then return 'Bloco de referencia desapareceu.' end
  local equippedOK,equipReason=ensure8(t);if not equippedOK then return equipReason end
  -- Se a grade encaixou o bloco mais perto do avatar, afasta o apoio da coluna
  -- antes da proxima descida. Mantem distancia de clique e corredor livre.
  if cube(anchor) then
   local away=flat(root.Position-anchor.Position)
   local outward=away.Magnitude>0.1 and away.Unit or dir
   local localPos=anchor.CFrame:PointToObjectSpace(root.Position)
   local clearance=math.max(math.abs(localPos.X),math.abs(localPos.Z))
   if clearance<3.35 then
    local axis=anchor.CFrame:VectorToWorldSpace(math.abs(localPos.X)>=math.abs(localPos.Z) and Vector3.new(localPos.X>=0 and 1 or -1,0,0) or Vector3.new(0,0,localPos.Z>=0 and 1 or -1))
    local step=math.min(2.5,3.6-clearance)
    local dest=root.Position+flat(axis).Unit*step
    if flat(dest-anchor.Position).Magnitude>5.5 then return 'Nao ha espaco lateral dentro do alcance do bloco.' end
    local delta=flat(dest-root.Position)
    if W:Blockcast(CFrame.new(root.Position),Vector3.new(1.8,2.8,1.8),delta,rayParams(true)) then return 'Corredor lateral obstruido pelo novo bloco.' end
    say('Ajustando plataforma ao lado da nova coluna...')
    targetY=nil -- somente para ajuste lateral indispensavel
    if not moveTo(t,dest,4,true) then return 'Nao conseguiu afastar plataforma do novo bloco.' end
    edge.outside=Vector3.new(root.Position.X,edge.outside.Y,root.Position.Z)
   end
  end
  -- Posiciona os olhos abaixo da face inferior, mantendo o corpo ao lado da coluna.
  local head=character:FindFirstChild('Head');local eyeOffset=head and head.Position.Y-root.Position.Y or 1.5
  local faceY=cube(anchor) and anchor.Position.Y-BLOCK/2 or edge.point.Y
  local target=faceY-1.65-eyeOffset-footOffset()
  say('Descendo continuamente ate a proxima face...')
  local ok,why=enterPlacementWindow(t,target);if not ok then return why end
  if not valid(t) then return 'Cancelado.' end
  say('Descendo e colocando bloco do slot 8...')
  local placed,reason=placeBelow(t,anchor)
  if not placed then return reason end
  anchor=placed;pendingPlacement=nil
  lowestBlockY=lowestBlockY and math.min(lowestBlockY,placed.Position.Y) or placed.Position.Y
  if reason=='existing' then
   reused+=1
   say(string.format("Bloco existente %d | Y %.1f | continuando descida",reused,placed.Position.Y))
  else
   confirmed+=1;lastConfirmed=placed.Position.Y
   say(string.format("Novo bloco %d confirmado | Y %.1f | preparando proximo",confirmed,lastConfirmed))
  end
  -- Sem pausa fixa: a proxima janela assume o movimento imediatamente.
 end
 return 'Cancelado.'
end
local function launch(fn)
 if workerBusy then say('Aguardando encerramento da operacao anterior; tente novamente.');return end
 generation+=1;local t=generation;active=true;workerBusy=true
 task.spawn(function() local ok,msg=pcall(fn,t);workerBusy=false;if valid(t) then halt(ok and (msg or 'Concluido.') or ('Erro: '..tostring(msg))) end end)
end
-- Marcacao local; os indicadores nunca participam de colisao ou raycast.
local function markVisual(name,pos,color)
 if marks[name] then marks[name]:Destroy() end
 local m=Instance.new('Part');m.Name='KuroDepthMark'..name;m.Size=Vector3.new(0.85,0.15,0.85);m.Anchored=true;m.CanCollide=false;m.CanTouch=false;m.CanQuery=false;m.Material=Enum.Material.Neon;m.Color=color;m.Position=pos+Vector3.new(0,0.12,0);m.Parent=W;marks[name]=m
end
-- V16: marcar um plano nao depende de reconhecer um cubo 3x3x3.
-- A grade continua com passo BLOCK; a altura usa a superficie real.
local function floorPartSolid(p)
 return p and p:IsA('BasePart') and p:IsDescendantOf(W) and p.CanCollide and p.Transparency<=0.1 and p~=pad
end
local function floorOwns(cell,p)
 return p and (p==cell.owner or p:IsDescendantOf(cell.owner))
end
local function aligned(cf)
 return cf.UpVector.Y>0.99 and math.max(math.abs(cf.RightVector.X),math.abs(cf.RightVector.Z))>0.99
end
local function floorCellFrom(raw)
 if not raw or not raw:IsA('BasePart') then return nil end
 if solidBlock(raw) and raw~=pad and aligned(raw.CFrame) then
  return {owner=raw,Position=raw.Position}
 end
 -- Procura somente agrupadores pequenos e proximos. Nao assume que toda a ilha e um bloco.
 local obj=raw.Parent
 for depth=1,3 do
  if not obj or obj==W then break end
  if obj:IsA('Model') or (depth==1 and obj:IsA('Folder')) then
   local pieces=obj:GetDescendants()
   if #pieces<=48 then
    local lo,hi,n=nil,nil,0
    local ok=true
    for _,p in ipairs(pieces) do
     if floorPartSolid(p) then
      if not aligned(p.CFrame) then ok=false;break end
      local cf,h=p.CFrame,p.Size*0.5
      local e=Vector3.new(math.abs(cf.RightVector.X)*h.X+math.abs(cf.UpVector.X)*h.Y+math.abs(cf.LookVector.X)*h.Z,
       math.abs(cf.RightVector.Y)*h.X+math.abs(cf.UpVector.Y)*h.Y+math.abs(cf.LookVector.Y)*h.Z,
       math.abs(cf.RightVector.Z)*h.X+math.abs(cf.UpVector.Z)*h.Y+math.abs(cf.LookVector.Z)*h.Z)
      local a,b=p.Position-e,p.Position+e
      lo=lo and Vector3.new(math.min(lo.X,a.X),math.min(lo.Y,a.Y),math.min(lo.Z,a.Z)) or a
      hi=hi and Vector3.new(math.max(hi.X,b.X),math.max(hi.Y,b.Y),math.max(hi.Z,b.Z)) or b
      n+=1
     end
    end
    if ok and n>0 then
     local size=hi-lo
     if math.abs(size.X-BLOCK)<=0.25 and math.abs(size.Y-BLOCK)<=0.35 and math.abs(size.Z-BLOCK)<=0.25 then
      local center=(hi+lo)*0.5
      -- A peca clicada precisa pertencer a esta celula, nao estar distante dela.
      if (raw.Position-center).Magnitude<=BLOCK*1.2 then
       return {owner=obj,Position=center}
      end
     end
    end
   end
  end
  obj=obj.Parent
 end
end
local function markFloorPoint(hit)
 local p=hit.Instance
 local point=hit.Position
 if p:IsA('BasePart') then
  local cf=p.CFrame
  -- Placas finas (Top) e cubos alinhados usam o centro horizontal
  -- da celula, mas a altura corresponde ao topo fisico, nao ao centro do cubo.
  if cf.UpVector.Y>0.99 and math.max(math.abs(cf.RightVector.X),math.abs(cf.RightVector.Z))>0.99
   and math.abs(p.Size.X-BLOCK)<=0.25 and math.abs(p.Size.Z-BLOCK)<=0.25 then
   point=Vector3.new(p.Position.X,p.Position.Y+p.Size.Y*0.5,p.Position.Z)
  end
 end
 return point
end
local function refreshSelection()
 local n=cornerA and cornerB and (math.abs(cornerB.x)+1)*(math.abs(cornerB.z)+1)
 local shape=n and (tostring(math.abs(cornerB.x)+1)..'x'..tostring(math.abs(cornerB.z)+1)..' ('..n..')')
 selection.Text=(manualEdge and 'Borda: manual' or 'Borda: auto')..' | '..(shape or (cornerA and 'A marcado' or 'Marque A e B'))
end
connect(sizeButton.Activated,function()
 if active or workerBusy or riseTarget or floorPending then say('Pause e confirme qualquer colocacao pendente antes de mudar a area.');return end
 floorSizeIndex=floorSizeIndex%#floorSizes+1
 local n=floorSizes[floorSizeIndex]
 sizeButton.Text=n==0 and 'CHAO: A/B LIVRE' or ('CHAO: '..n..'x'..n..' BLOCOS')
 -- Exige nova escolha de B; nao expande uma area marcada sem aviso.
 cornerB=nil;markMode=nil
 if marks.B then marks.B:Destroy();marks.B=nil end
 refreshSelection()
 say(n==0 and 'Modo A/B livre: lados pares diminuem 1 bloco para manter o centro. Ate 400 celulas.' or ('Chao '..n..'x'..n..': marque A e B para escolher a direcao.'))
end)
local function arm(which)
 if active or workerBusy or riseTarget then say('Pause antes de marcar.');return end
 if which=='edge' and pad then say('Retorne ao piso ou reinicie o teste antes de trocar a borda.');return end
 if floorPending and which~='edge' then say('Ha uma colocacao incerta. Retome FAZER CHAO para conferir.');return end
 markMode=which
 local c=me.Character;local h=c and c:FindFirstChildOfClass('Humanoid');if h then h:UnequipTools() end
 say(which=='edge' and 'Clique no piso perto da borda desejada (ate 10 studs da borda).' or which=='A' and 'Clique na superficie desejada para marcar A. A espessura nao importa.' or 'Clique no canto B ou aponte para o plano horizontal de A.')
end
connect(markEdge.Activated,function() arm('edge') end)
connect(autoEdge.Activated,function()
 if active or workerBusy or pad or riseTarget then say('Retorne ao piso antes de trocar a borda.');return end
 markMode=nil;manualEdge=nil;if marks.edge then marks.edge:Destroy();marks.edge=nil end;refreshSelection();say('Borda automatica selecionada.')
end)
connect(markA.Activated,function() arm('A') end)
connect(markB.Activated,function() if not cornerA then say('Marque A primeiro.');return end;arm('B') end)
connect(UIS.InputBegan,function(i,g)
 if not markMode or active or workerBusy or riseTarget or g then return end
 if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
 local cam=W.CurrentCamera;if not cam then return end
 local pos=i.UserInputType==Enum.UserInputType.Touch and Vector2.new(i.Position.X,i.Position.Y) or UIS:GetMouseLocation()
 local fp,fs=frame.AbsolutePosition,frame.AbsoluteSize
 if pos.X>=fp.X and pos.X<=fp.X+fs.X and pos.Y>=fp.Y and pos.Y<=fp.Y+fs.Y then return end
 local ray=cam:ViewportPointToRay(pos.X,pos.Y)
 local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances=queryExclusions(me.Character);q.RespectCanCollide=true
 if markMode=='A' then q.RespectCanCollide=false end
 local hit=W:Raycast(ray.Origin,ray.Direction*250,q)
 if markMode=='edge' then
  if not hit or hit.Normal.Y<0.7 then say('Clique na superficie superior perto da borda.');return end
  manualEdge=hit.Position;markVisual('edge',manualEdge,Color3.fromRGB(100,190,255));say('Borda marcada. INICIAR usa apenas essa regiao.')
 elseif markMode=='A' then
  if not hit then say('A: nenhuma superficie atingida. Clique na superficie inicial.');return end
  local point=markFloorPoint(hit)
  -- Centro logico: o plano de trabalho fica BLOCK/2 acima dele.
  cornerA=point-Vector3.new(0,BLOCK/2,0);cornerB=nil
  if marks.B then marks.B:Destroy();marks.B=nil end
  markVisual('A',point,Color3.fromRGB(70,255,140))
  say(string.format('A marcado | Y %.1f. Marque B para definir a direcao ou area.',point.Y))
 else
  local y=cornerA.Y+BLOCK/2;local point
  if hit and math.abs(hit.Position.Y-y)<0.4 then point=hit.Position
  elseif math.abs(ray.Direction.Y)>0.001 then local d=(y-ray.Origin.Y)/ray.Direction.Y;if d>0 and d<=250 then point=ray.Origin+ray.Direction*d end end
  if not point then say('Aponte para o plano de A olhando de cima.');return end
  local dx,dz=point.X-cornerA.X,point.Z-cornerA.Z
  local x=math.round(dx/BLOCK);local z=math.round(dz/BLOCK)
  local n=floorSizes[floorSizeIndex]
  -- Em tamanho fixo, B escolhe o quadrante; A conta como primeira celula.
  if n>0 then
   if math.abs(dx)<0.25 or math.abs(dz)<0.25 then say('Marque B na diagonal de A para definir os dois sentidos.');return end
   x=(dx<0 and -1 or 1)*(n-1);z=(dz<0 and -1 or 1)*(n-1)
  end
  -- A conta como primeira celula. Um deslocamento par gera um lado impar.
  -- No modo livre, reduz lados pares em uma celula, em direcao a A.
  if n==0 then
   if math.abs(x)%2==1 then x=x-(x<0 and -1 or 1) end
   if math.abs(z)%2==1 then z=z-(z<0 and -1 or 1) end
  end
  local width,length=math.abs(x)+1,math.abs(z)+1
  if width*length>FLOOR_CAP then say('Area maior que 400 celulas. Marque B mais perto.');return end
  cornerB={x=x,z=z};markVisual('B',cornerA+Vector3.new(x*BLOCK,BLOCK/2,z*BLOCK),Color3.fromRGB(255,180,70));say(string.format('Chao %dx%d (%d celulas). FAZER CHAO para iniciar.',width,length,width*length))
 end
 markMode=nil;refreshSelection()
end)
local function cellAt(pos)
 -- Confirma apoio na altura do plano, inclusive em placas finas.
 -- A marcacao so define a grade; nao autoriza caminhar sobre uma celula.
 local top=pos+Vector3.new(0,BLOCK/2,0)
 local q=rayParams(true)
 local owner
 for _,shift in ipairs({Vector3.zero,Vector3.new(0.8,0,0),Vector3.new(-0.8,0,0),Vector3.new(0,0,0.8),Vector3.new(0,0,-0.8)}) do
  local hit=W:Raycast(top+shift+Vector3.new(0,0.4,0),Vector3.new(0,-0.8,0),q)
  if not hit or hit.Normal.Y<0.7 or not floorPartSolid(hit.Instance)
   or math.abs(hit.Position.Y-top.Y)>0.25 then return nil end
  owner=owner or hit.Instance
 end
 local composite=floorCellFrom(owner)
 if composite and (composite.Position-pos).Magnitude<0.35 then owner=composite.owner end
 return {owner=owner,Position=pos}
end
local function floorSafeClick(cam)
 local size=cam.ViewportSize;local x,y=math.floor(size.X/2+0.5),math.floor(size.Y/2+0.5)
 local fp,fs=frame.AbsolutePosition,frame.AbsoluteSize
 if UIS:GetFocusedTextBox() or (x>=fp.X-8 and x<=fp.X+fs.X+8 and y>=fp.Y-8 and y<=fp.Y+fs.Y+8) then return nil end
 local pg=me:FindFirstChildOfClass('PlayerGui');if pg then
  local inset=Vector2.zero;pcall(function() inset=game:GetService('GuiService'):GetGuiInset() end)
  for _,v in ipairs({Vector2.new(x,y),Vector2.new(x,y)-inset}) do
   local ok,items=pcall(function() return pg:GetGuiObjectsAtPosition(v.X,v.Y) end)
   if ok then for _,item in ipairs(items) do if item:IsA('GuiButton') or item:IsA('TextBox') or item:IsA('ScrollingFrame') or item:IsA('Frame') and item.Active then return nil end end end
  end
 end
 return x,y
end
local function confirmFloor(t,pos,seconds)
 local deadline=os.clock()+seconds;local last,since
 while valid(t) and os.clock()<deadline do
  local b=cellAt(pos)
  if b then if b.owner~=last then last=b.owner;since=os.clock() elseif os.clock()-since>=0.45 then return b end else last=nil;since=nil end
  Run.Heartbeat:Wait()
 end
end
local function floorPlace(t,cell,pos)
 local equippedOK,equipReason=ensure8(t);if not equippedOK then return false,equipReason end
 if cellAt(pos) then return true end
 local normal=(pos-cell.Position).Unit
 local face=cell.Position+normal*(BLOCK/2)
 local part,point
 -- Preserva a face central e procura tambem junto ao topo de placas finas.
 -- O raio ainda precisa acertar a face real do apoio confirmado.
 for _,dy in ipairs({0,-0.5,0.5,-0.9,0.9,BLOCK/2-0.05,BLOCK/2-0.12,BLOCK/2-0.18}) do
  local sample=face+Vector3.new(0,dy,0)
  local hit=W:Raycast(sample+normal*0.4,-normal*0.8,rayParams(true))
  if hit and floorOwns(cell,hit.Instance) and floorPartSolid(hit.Instance) and hit.Normal:Dot(normal)>=0.8 then
   part=hit.Instance;point=hit.Position;break
  end
 end
 if not part then return false,'Face lateral fisica da celula nao confirmada.' end
 local cam=aimAt(point,part,normal);if not cam then return false,'Sem visada segura para a face lateral.' end
 local x,y=floorSafeClick(cam);if not x then return false,'HUD ou interface na mira; mova o HUD.' end
 if not pcall(function() vim:SendMouseMoveEvent(x,y,game) end) then return false,'Cursor indisponivel.' end
 local untilAt=os.clock()+0.25
 repeat Run.RenderStepped:Wait();if not valid(t) or equipped()~=tool then return false,'Cancelado.' end;cam=aimAt(point,part,normal);if not cam then return false,'Mira perdida.' end until os.clock()>=untilAt
 local nx,ny=floorSafeClick(cam);if nx~=x or ny~=y then return false,'Interface ou viewport mudou.' end
 local ray=cam:ViewportPointToRay(x,y);local hit=W:Raycast(ray.Origin,ray.Direction*((point-ray.Origin).Magnitude+0.75),rayParams(true))
 if not hit or hit.Instance~=part or hit.Normal:Dot(normal)<0.8 then return false,'Face lateral nao confirmada.' end
 if cellAt(pos) then return true end
 floorPending=pos;pressed={x=x,y=y}
 local ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
 if not ok then releaseInput();return false,'Clique incerto; retome para conferir.' end
 local endAt=os.clock()+0.16;repeat Run.Heartbeat:Wait() until os.clock()>=endAt or not valid(t)
 releaseInput();if not valid(t) then return false,'Cancelado.' end
 if not confirmFloor(t,pos,7) then return false,'Bloco nao confirmado. Retome para conferir; sem clique duplicado.' end
 floorPending=nil;return true
end
local function floorWorker(t)
 floorRunning=true;mode='floor';targetY=nil;padFollow=false
 if floorPending then if not confirmFloor(t,floorPending,7) then return 'Ultima colocacao ainda incerta; confira manualmente.' end;floorPending=nil end
 local equippedOK,equipReason=ensure8(t);if not equippedOK then return equipReason end
 local a,b=cornerA,cornerB;local minX,maxX=math.min(0,b.x),math.max(0,b.x);local minZ,maxZ=math.min(0,b.z),math.max(0,b.z)
 local function pos(x,z) return a+Vector3.new(x*BLOCK,0,z*BLOCK) end
 local function key(x,z) return x..':'..z end
 local offsets={{1,0},{-1,0},{0,1},{0,-1}}
 local total=(maxX-minX+1)*(maxZ-minZ+1)
 local new=0
 local function supportedWalk(target)
  restoreCam()
  local delta=flat(target-root.Position)
  if math.abs(root.Position.Y-footOffset()-(target.Y+BLOCK/2))>1.2 then return false end
  if delta.Magnitude>4.8 then return false end
  local q=rayParams(true)
  for i=0,math.ceil(delta.Magnitude/0.4) do
   local p=root.Position+(delta.Magnitude>0.01 and delta.Unit*math.min(i*0.4,delta.Magnitude) or Vector3.zero)
   local h=W:Raycast(p+Vector3.new(0,0.5,0),Vector3.new(0,-footOffset()-1.8,0),q)
   if not h and pad and pad.Parent and math.abs(p.Y-footOffset()-supportY)<1 then local pp=pad.CFrame:PointToObjectSpace(p);if math.abs(pp.X)<=pad.Size.X/2-0.05 and math.abs(pp.Z)<=pad.Size.Z/2-0.05 then h=true end end
   if not h or h~=true and (h.Normal.Y<0.65 or math.abs(h.Position.Y-(target.Y+BLOCK/2))>0.8) then return false end
  end
  if delta.Magnitude>0.1 and W:Blockcast(CFrame.new(root.Position+Vector3.new(0,0.5,0)),Vector3.new(1.7,2,1.7),delta,q) then return false end
  return moveTo(t,target,5,false)
 end
 -- A e o ponto inicial. Nao anda para celula vazia.
 if not cellAt(a) then return 'A marcado, mas sem piso solido confirmado na celula inicial. Ajuste A ou use um apoio real.' end
 if math.abs(root.Position.Y-footOffset()-(a.Y+BLOCK/2))>1.2 then return 'Fique na altura do piso marcado.' end
 local cx,cz=0,0
 local candidates={}
 for x=minX,maxX do for z=minZ,maxZ do
  local point=pos(x,z);local d=flat(point-root.Position).Magnitude
  if d<=4.8 and cellAt(point) then table.insert(candidates,{x=x,z=z,d=d}) end
 end end
 table.sort(candidates,function(u,v) return u.d<v.d end)
 local reached=false
 for _,v in ipairs(candidates) do
  if supportedWalk(pos(v.x,v.z)) then cx,cz=v.x,v.z;reached=true;break end
  if not valid(t) then return 'Cancelado.' end
 end
 if not reached then return 'Aproxime-se de um bloco confirmado da area na mesma altura.' end
 while valid(t) do
  local occupied={};local count,scanned=0,0
  for x=minX,maxX do for z=minZ,maxZ do
   if not valid(t) then return 'Cancelado.' end
   local v=cellAt(pos(x,z));if v then occupied[key(x,z)]=v;count+=1 end
   scanned+=1
   if scanned%32==0 then Run.Heartbeat:Wait() end
  end end
  if not valid(t) then return 'Cancelado.' end
  say(string.format('CHAO: %d/%d celulas | novos nesta execucao: %d',count,total,new))
  if count==total then return 'Chao completo: '..total..' celulas.' end
  -- BFS somente sobre blocos confirmados, ate uma face adjacente a celula vazia.
  local queue={{x=cx,z=cz}};local visited={[key(cx,cz)]=true};local head=1;local frontier,dest
  while head<=#queue and not frontier do
   local node=queue[head];head+=1
   if occupied[key(node.x,node.z)] then
    for _,d in ipairs(offsets) do local x,z=node.x+d[1],node.z+d[2];local k=key(x,z)
     if x>=minX and x<=maxX and z>=minZ and z<=maxZ then
      if not occupied[k] then frontier=node;dest={x=x,z=z};break
      elseif not visited[k] then visited[k]=true;queue[#queue+1]={x=x,z=z,prev=node} end
     end
    end
   end
  end
  if not frontier then return 'Sem fronteira conectada a A.' end
  local path={};local n=frontier;while n.prev do table.insert(path,1,n);n=n.prev end
  for _,step in ipairs(path) do
   local target=pos(step.x,step.z);if not cellAt(target) or not supportedWalk(target) then return 'Caminho sobre chao interrompido.' end
   cx,cz=step.x,step.z
  end
  -- A face lateral pode ficar abaixo dos olhos: camera externa olha para ela.
  local source=cellAt(pos(cx,cz));if not source then return 'Apoio de construcao desapareceu.' end
  local ok,why=floorPlace(t,source,pos(dest.x,dest.z));if not ok then return why end
  new+=1
 end
 return 'Cancelado.'
end
-- V22: remocao de uma camada da area A/B, sem reutilizar identidade do slot 8.
local function equipPick(t)
 if not valid(t) or not vim then return nil,'Personagem ou input indisponivel.' end
 local held=equipped()
 if held and pickName and held.Name==pickName and held.Parent==character then return held end
 hum:UnequipTools()
 local deadline=os.clock()+2.5
 while valid(t) and equipped() and os.clock()<deadline do Run.Heartbeat:Wait() end
 if not valid(t) or equipped() then return nil,'Nao conseguiu liberar a mao para selecionar a picareta.' end
 local key=pickKeys[pickSlot];keyDown=key
 local ok=pcall(function() vim:SendKeyEvent(true,key,false,game) end)
 task.wait(0.07);releaseInput()
 if not ok or not valid(t) then return nil,'Falha ou cancelamento ao selecionar slot '..pickSlot end
 deadline=os.clock()+5
 local last,since,observed
 while valid(t) and os.clock()<deadline do
  local v=equipped()
  if v and v.Parent==character then
   observed=v.Name
   if not pickName or v.Name==pickName then
    if v~=last then last=v;since=os.clock()
    elseif os.clock()-since>=0.15 then pickName=v.Name;return v end
   else last=nil;since=nil end
  else last=nil;since=nil end
  Run.Heartbeat:Wait()
 end
 return nil,'Picareta slot '..pickSlot..': '..(observed and ('item observado '..observed..' | esperado '..(pickName or 'estavel')) or 'nenhuma ferramenta confirmada em 5s')
end
-- Nao confundir uma ilha inteira ou uma placa grande com um bloco removivel.
-- A identidade deve caber na celula e na camada marcada; Top fino e aceito.
local function removableCell(pos)
 local cell=cellAt(pos)
 if not cell then return nil end
 local owner=cell.owner
 local parts=owner:IsA('BasePart') and {owner} or owner:GetDescendants()
 if #parts>48 then return nil end
 local count=0
 for _,p in ipairs(parts) do
  if p:IsA('BasePart') then
   count+=1
   local cf,h=p.CFrame,p.Size*0.5
   local e=Vector3.new(math.abs(cf.RightVector.X)*h.X+math.abs(cf.UpVector.X)*h.Y+math.abs(cf.LookVector.X)*h.Z,
    math.abs(cf.RightVector.Y)*h.X+math.abs(cf.UpVector.Y)*h.Y+math.abs(cf.LookVector.Y)*h.Z,
    math.abs(cf.RightVector.Z)*h.X+math.abs(cf.UpVector.Z)*h.Y+math.abs(cf.LookVector.Z)*h.Z)
   local d=p.Position-pos
   if math.abs(d.X)+e.X>BLOCK/2+0.25 or math.abs(d.Z)+e.Z>BLOCK/2+0.25
    or math.abs(d.Y)+e.Y>BLOCK/2+0.35 then return nil end
  end
 end
 if count==0 then return nil end
 return cell
end
local function realFootSafe(target)
 local foot=root.Position.Y-footOffset()
 if foot<safeY() then return false end
 local q=rayParams(true)
 for _,v in ipairs({Vector3.zero,Vector3.new(0.8,0,0),Vector3.new(-0.8,0,0),Vector3.new(0,0,0.8),Vector3.new(0,0,-0.8)}) do
  local origin=Vector3.new(root.Position.X,foot+0.65,root.Position.Z)+v
  local hit=W:Raycast(origin,Vector3.new(0,-1.8,0),q)
  if v==Vector3.zero and (not hit or hit.Normal.Y<0.65 or math.abs(hit.Position.Y-foot)>0.8) then return false end
  if hit and target and floorOwns(target,hit.Instance) then return false end
 end
 return true
end
-- O apoio manual existente pode ser usado durante a quebra. Nunca e
-- considerado bloco real, nunca segue para baixo nem remove piso sob os pes.
local function breakPadContact()
 if not manualPad or not manualPad.Parent or not manualPad.CanCollide or not root or not root.Parent then return false end
 local p=manualPad.CFrame:PointToObjectSpace(root.Position)
 local gap=root.Position.Y-footOffset()-(manualPad.Position.Y+manualPad.Size.Y/2)
 return math.abs(p.X)<=manualPad.Size.X/2-0.35 and math.abs(p.Z)<=manualPad.Size.Z/2-0.35
  and gap>=-0.45 and gap<=0.85 and math.abs(root.AssemblyLinearVelocity.Y)<4
end
local function breakFootSafe(target)
 if realFootSafe(target) then return true end
 if not breakPadContact() or root.Position.Y-footOffset()<safeY() then return false end
 -- Mesmo com apoio local, nao ataque a celula sob o corpo.
 if target then
  local d=root.Position-target.Position
  if math.abs(d.X)<=BLOCK/2+0.8 and math.abs(d.Z)<=BLOCK/2+0.8 then return false end
 end
 return true
end
local function breakCell(t,target,pick)
 local pos,owner=target.Position,target.owner
 local deadline=os.clock()+15
 local missingSince
 while valid(t) and os.clock()<deadline do
  if not owner:IsDescendantOf(W) then
   if not missingSince then missingSince=os.clock() end
   if os.clock()-missingSince>=0.45 then return true end
  else
   missingSince=nil
   local live=removableCell(pos)
   if not live or live.owner~=owner then return false,'Celula mudou; nao atacar substituto.' end
   if not breakFootSafe(target) then return false,'Apoio atual protegido.' end
   if equipped()~=pick then return false,'Picareta mudou ou saiu da mao.' end
   local q=rayParams(true)
   local top=pos+Vector3.new(0,BLOCK/2,0)
   local head=character:FindFirstChild('Head');local eye=head and head.Position or root.Position+Vector3.new(0,1.5,0)
   local cam,point,part,normal
   local candidates={top-Vector3.new(0,0.08,0),pos,top-Vector3.new(0,0.18,0)}
   for _,sample in ipairs(candidates) do
    local d=sample-eye
    if d.Magnitude>0.05 and d.Magnitude<=7 then
     local hit=W:Raycast(eye,d.Unit*(d.Magnitude+0.3),q)
     if hit and floorOwns(target,hit.Instance) and (hit.Position-eye).Magnitude<=7 then
      local c=aimAt(hit.Position,hit.Instance,hit.Normal)
      if c then cam,point,part,normal=c,hit.Position,hit.Instance,hit.Normal;break end
     end
    end
   end
   if not cam then return false,'Sem visada confirmada para o bloco.' end
   Run.RenderStepped:Wait()
   if not valid(t) or not breakFootSafe(target) or equipped()~=pick then return false,'Apoio, ferramenta ou operacao mudou.' end
   local x,y=floorSafeClick(cam)
   if not x then return false,'HUD ou interface na mira; mova o HUD.' end
   cam=aimAt(point,part,normal)
   if not cam then return false,'Mira perdida.' end
   local ray=cam:ViewportPointToRay(x,y)
   local hit=W:Raycast(ray.Origin,ray.Direction*((point-ray.Origin).Magnitude+0.75),q)
   if not hit or hit.Instance~=part or not floorOwns(target,hit.Instance) then return false,'Raio nao confirma o bloco selecionado.' end
   if not pcall(function() vim:SendMouseMoveEvent(x,y,game) end) then return false,'Cursor indisponivel.' end
   local press={x=x,y=y};pressed=press
   local ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
   if not ok then releaseInput();return false,'Falha ao usar picareta.' end
   local finish=os.clock()+0.16
   repeat Run.Heartbeat:Wait() until os.clock()>=finish or not valid(t) or not owner:IsDescendantOf(W) or not breakFootSafe(target) or equipped()~=pick
   releaseInput()
   if not valid(t) then return false,'Cancelado.' end
   task.wait(0.12)
  end
  Run.Heartbeat:Wait()
 end
 return false,'Quebra nao confirmada em 15s.'
end
local function breakWorker(t)
 floorRunning=true;mode='break';targetY=nil;padFollow=false;manualPadHeld=false
 local pick,why=equipPick(t);if not pick then return why end
 say('Picareta slot '..pickSlot..': '..pick.Name)
 local a,b=cornerA,cornerB
 local minX,maxX=math.min(0,b.x),math.max(0,b.x)
 local minZ,maxZ=math.min(0,b.z),math.max(0,b.z)
 local function pos(x,z) return a+Vector3.new(x*BLOCK,0,z*BLOCK) end
 local function key(x,z) return x..':'..z end
 local function inside(x,z) return x>=minX and x<=maxX and z>=minZ and z<=maxZ end
 local offsets={{1,0},{-1,0},{0,1},{0,-1}}
 local removed=0
 local failed={}
 local lastReason=''
 -- Apoio auxiliar da quebra: somente na camada selecionada, sem TP,
 -- sem descida forçada e sem passar por colisoes. Mantido ao pausar.
 local function platformWalk(target)
  if not valid(t) or pad and pad.Parent then return false end
  restoreCam()
  local plane=target.Y+BLOCK/2
  if plane<safeY() or math.abs(root.Position.Y-footOffset()-plane)>1.0 then return false end
  if not breakFootSafe(nil) then return false end
  local q=rayParams(true)
  local overlap=OverlapParams.new()
  overlap.FilterType=Enum.RaycastFilterType.Exclude
  overlap.FilterDescendantsInstances=queryExclusions(character)
  overlap.RespectCanCollide=true;overlap.MaxParts=1
  local size=MANUAL_PAD_SIZE
  local plateY=plane+0.04+size.Y/2
  if breakPadContact() then plateY=manualPad.Position.Y end
  if math.abs(plateY-(plane+0.04+size.Y/2))>0.5 then return false end
  local function center(p) return Vector3.new(p.X,plateY,p.Z) end
  local function clear(p)
   return #W:GetPartBoundsInBox(CFrame.new(center(p)),size-Vector3.new(0.05,0.04,0.05),overlap)==0
  end
  local function corridor(p,d)
   if not clear(p) or not clear(p+d) then return false end
   if d.Magnitude<=0.05 then return true end
   return not W:Blockcast(CFrame.new(center(p)),size-Vector3.new(0.05,0.04,0.05),d,q)
    and not W:Blockcast(CFrame.new(p+Vector3.new(0,0.5,0)),Vector3.new(1.7,2,1.7),d,q)
  end
  local from=root.Position
  local delta=flat(target-from)
  if delta.Magnitude>60 or not corridor(from,delta) then return false end
  if not manualPad or not manualPad.Parent then
   manualPad=Instance.new('Part');manualPad.Name='KuroDepthManualPlatform';manualPad.Size=size
   manualPad.Anchored=true;manualPad.CanCollide=true;manualPad.CanTouch=false
   manualPad.Transparency=0.45;manualPad.Color=Color3.fromRGB(85,155,225)
   manualPad.CFrame=CFrame.new(center(from));manualPad.Parent=W
   overlap.FilterDescendantsInstances=queryExclusions(character);q=rayParams(true)
  elseif not breakPadContact() then
   -- So reposiciona se o personagem estiver apoiado em piso real.
   if not realFootSafe(nil) then return false end
   manualPad.CFrame=CFrame.new(center(from))
  end
  local deadline=os.clock()+0.8
  while valid(t) and os.clock()<deadline and not breakPadContact() do Run.Heartbeat:Wait() end
  if not valid(t) or not breakPadContact() then return false end
  say('QUEBRAR AREA: atravessando com apoio auxiliar')
  deadline=os.clock()+math.max(5,delta.Magnitude/5+4)
  local last,lastAt=root.Position,os.clock()
  local reached=false
  while valid(t) and os.clock()<deadline do
   if not breakPadContact() or root.Position.Y-footOffset()<safeY() then break end
   local p=root.Position
   local d=flat(target-p)
   if d.Magnitude<=0.5 then reached=true;break end
   local step=d.Unit*math.min(0.6,d.Magnitude)
   if not corridor(p,step) then break end
   -- Adianta apenas o pequeno passo previsto; nunca muda Y do apoio.
   manualPad.CFrame=CFrame.new(center(p+step))
   walkDirection=d.Unit
   if (p-last).Magnitude>=0.15 then last,lastAt=p,os.clock() end
   if os.clock()-lastAt>2 then break end
   Run.Heartbeat:Wait()
  end
  walkDirection=Vector3.zero
  if valid(t) then
   hum:Move(Vector3.zero,false)
   if breakPadContact() and clear(root.Position) then manualPad.CFrame=CFrame.new(center(root.Position)) end
  end
  return reached and breakPadContact()
 end
 local function walk(target)
  restoreCam()
  local delta=flat(target-root.Position)
  if delta.Magnitude>4.8 or not cellAt(target) or not realFootSafe(nil) then return false end
  if math.abs(root.Position.Y-footOffset()-(target.Y+BLOCK/2))>1.2 then return false end
  local q=rayParams(true)
  for i=0,math.ceil(delta.Magnitude/0.4) do
   local p=root.Position+(delta.Magnitude>0.01 and delta.Unit*math.min(i*0.4,delta.Magnitude) or Vector3.zero)
   local h=W:Raycast(p+Vector3.new(0,0.5,0),Vector3.new(0,-footOffset()-1.8,0),q)
   if not h or h.Normal.Y<0.65 or math.abs(h.Position.Y-(target.Y+BLOCK/2))>0.8 then return false end
  end
  if delta.Magnitude>0.1 and W:Blockcast(CFrame.new(root.Position+Vector3.new(0,0.5,0)),Vector3.new(1.7,2,1.7),delta,q) then return false end
  local endAt=os.clock()+5
  while valid(t) and os.clock()<endAt do
   local d=flat(target-root.Position)
   if not realFootSafe(nil) or not cellAt(target) then break end
   if d.Magnitude<=0.5 then walkDirection=Vector3.zero;hum:Move(Vector3.zero,false);return true end
   walkDirection=d.Unit;Run.Heartbeat:Wait()
  end
  walkDirection=Vector3.zero;if valid(t) then hum:Move(Vector3.zero,false) end
  return false
 end
 while valid(t) do
  local nodes,targets={},{}
  local protected,scanned=0,0
  -- Um anel externo de piso real pode servir de saida. Nunca e alvo.
  for x=minX-1,maxX+1 do for z=minZ-1,maxZ+1 do
   if not valid(t) then return 'Cancelado.' end
   local p=pos(x,z);local c=cellAt(p)
   if c then
    local k=key(x,z);nodes[k]={x=x,z=z,k=k,p=p}
    if inside(x,z) then
     local target=removableCell(p)
     if target then targets[k]=target else protected+=1 end
    end
   end
   scanned+=1;if scanned%32==0 then Run.Heartbeat:Wait() end
  end end
  local remaining=0;for _ in pairs(targets) do remaining+=1 end
  if remaining==0 then return 'AREA: '..removed..' quebrados | '..protected..' celulas nao identificadas/protegidas.' end
  -- Mede antes de andar: o primeiro alvo e o mais proximo da posicao atual.
  local origin=root.Position
  local starts={}
  for _,node in pairs(nodes) do
   local d=flat(node.p-root.Position).Magnitude
   if d<=4.8 then table.insert(starts,{node=node,d=d}) end
  end
  table.sort(starts,function(u,v) return u.d<v.d end)
  local start
  for _,s in ipairs(starts) do if walk(s.node.p) then start=s.node;break end;if not valid(t) then return 'Cancelado.' end end
  local function bfs(seed,excluded)
   local queue,seen={seed},{[seed.k]={node=seed,depth=0}}
   local head=1
   while head<=#queue do
    local n=queue[head];head+=1
    for _,d in ipairs(offsets) do
     local k=key(n.x+d[1],n.z+d[2]);local p=nodes[k]
     if p and k~=excluded and not seen[k] then seen[k]={node=p,prev=n.k,depth=seen[n.k].depth+1};queue[#queue+1]=p end
    end
   end
   return seen
  end
  local reachable=start and bfs(start) or {}
  -- Se existe saida real, preserve uma rota ate ela apos a quebra.
  local exit
  for k,v in pairs(reachable) do if not inside(v.node.x,v.node.z) and (not exit or v.depth<reachable[exit.k].depth) then exit=v.node end end
  local candidates={}
  for k,target in pairs(targets) do
   if not failed[k] then
    local d=target.Position-origin
    local dx=math.max(0,math.abs(d.X)-BLOCK/2)
    local dz=math.max(0,math.abs(d.Z)-BLOCK/2)
    local dy=math.max(0,math.abs(d.Y)-BLOCK/2)
    table.insert(candidates,{k=k,target=target,d=dx*dx+dy*dy+dz*dz,center=d.Magnitude})
   end
  end
  table.sort(candidates,function(u,v)
   if u.d~=v.d then return u.d<v.d end
   if u.center~=v.center then return u.center<v.center end
   return u.k<v.k
  end)
  local chosen,reached
  for _,c in ipairs(candidates) do
   if not valid(t) then return 'Cancelado.' end
   local node=nodes[c.k]
   local stands={}
   for _,d in ipairs(offsets) do
    local x,z=node.x+d[1],node.z+d[2]
    local k=key(x,z)
    -- O anel externo pode ser apoio, nunca alvo.
    if x>=minX-1 and x<=maxX+1 and z>=minZ-1 and z<=maxZ+1 then
     table.insert(stands,{k=k,p=pos(x,z),d=flat(pos(x,z)-root.Position).Magnitude})
    end
   end
   table.sort(stands,function(u,v) return u.d<v.d end)
   if start then
    local paths=bfs(start,c.k)
    local routes={}
    for _,st in ipairs(stands) do
     local p=paths[st.k]
     if p and (not exit or bfs(p.node,c.k)[exit.k]) then
      local route={};local depth=p.depth
      while p.prev do table.insert(route,1,p.node);p=paths[p.prev] end
      table.insert(routes,{route=route,depth=depth})
     end
    end
    table.sort(routes,function(u,v) return u.depth<v.depth end)
    -- Uma falha parcial invalida a origem da busca; nao usa caminhos obsoletos.
    if routes[1] then
     reached=true
     for _,n in ipairs(routes[1].route) do if not walk(n.p) then reached=false;break end end
     if reached and breakFootSafe(c.target) then chosen=c;break end
     start=nil
    end
   end
   -- Sem rota real segura, tenta uma celula adjacente pela plataforma.
   for _,st in ipairs(stands) do
    if not valid(t) then return 'Cancelado.' end
    if platformWalk(st.p) and breakFootSafe(c.target) then chosen=c;reached=true;break end
   end
   if chosen then break end
   failed[c.k]=true;lastReason='Sem rota ou apoio auxiliar seguro.'
   -- Recalcula o grafo apos qualquer movimento de tentativa.
   if (root.Position-origin).Magnitude>0.7 then break end
  end
  if not chosen then
   local untried=false
   for k in pairs(targets) do if not failed[k] then untried=true;break end end
   if untried then restoreCam();Run.Heartbeat:Wait();continue end
   return 'AREA: '..removed..' quebrados | '..remaining..' restantes sem acesso seguro ou em falha | '..lastReason
  end
  if not valid(t) then return 'Cancelado.' end
  if reached and breakFootSafe(chosen.target) then
   if equipped()~=pick then pick,why=equipPick(t);if not pick then return why end end
   say('QUEBRAR AREA: '..removed..' feitos | '..remaining..' restantes | '..pick.Name)
   local ok,reason=breakCell(t,chosen.target,pick)
   if ok then removed+=1;failed={} else failed[chosen.k]=true;lastReason=reason end
  else failed[chosen.k]=true;lastReason='Rota ou apoio indisponivel.' end
  restoreCam();Run.Heartbeat:Wait()
 end
 return 'Cancelado.'
end
connect(pickButton.Activated,function()
 if active or workerBusy or riseTarget then say('Pause antes de mudar o slot da picareta.');return end
 pickSlot=pickSlot%#pickKeys+1;pickName=nil
 pickButton.Text='PICARETA: SLOT '..pickSlot
end)
connect(breakButton.Activated,function()
 if active or workerBusy or riseTarget then return end
 if not cornerA or not cornerB then say('Marque os pontos A e B primeiro.');return end
 if pendingPlacement or floorPending then say('Confirme a colocacao pendente antes de quebrar.');return end
 if env.KuroUniversalGetState and env.KuroKeyControllerStop then say('Feche o controlador principal.');return end
 if not vim then say('VirtualInputManager indisponivel.');return end
 if cornerA.Y+BLOCK/2<safeY() then say('Piso abaixo da margem de seguranca.');return end
 character=me.Character;hum=character and character:FindFirstChildOfClass('Humanoid');root=character and character:FindFirstChild('HumanoidRootPart')
 if not root or not hum or hum.Health<=0 then say('Personagem indisponivel.');return end
 if not pad then
  measuredOffset=nil
  local hit=W:Raycast(root.Position,Vector3.new(0,-8,0),rayParams(true))
  if hit and hit.Normal.Y>=0.65 and hum.FloorMaterial~=Enum.Material.Air then
   local offset=root.Position.Y-hit.Position.Y
   if offset>=1 and offset<=8 then measuredOffset=offset end
  end
 end
 markMode=nil;launch(breakWorker)
end)
connect(build.Activated,function()
 if active or workerBusy or riseTarget then return end
 if not cornerA or not cornerB then say('Marque os pontos A e B primeiro.');return end
 if env.KuroUniversalGetState and env.KuroKeyControllerStop then say('Feche o controlador principal.');return end
 if not vim then say('VirtualInputManager indisponivel.');return end
 if cornerA.Y+BLOCK/2<safeY() then say('Piso abaixo da margem de seguranca.');return end
 character=me.Character;hum=character and character:FindFirstChildOfClass('Humanoid');root=character and character:FindFirstChild('HumanoidRootPart')
 if not root or not hum or hum.Health<=0 then say('Personagem indisponivel.');return end
 if not pad then
  measuredOffset=nil
  local hit=W:Raycast(root.Position,Vector3.new(0,-8,0),rayParams(true))
  if hit and hit.Normal.Y>=0.65 and hum.FloorMaterial~=Enum.Material.Air then
   local offset=root.Position.Y-hit.Position.Y
   if offset>=1 and offset<=8 then measuredOffset=offset end
  end
 end
 markMode=nil;launch(floorWorker)
end)
connect(go.Activated,function()
 if active or workerBusy or riseTarget then return end
 if manualPad and manualPad.Parent then say('Desative PLATAFORMA C antes de iniciar a descida.');return end
 markMode=nil
 if env.KuroUniversalGetState and env.KuroKeyControllerStop then say('Feche o controlador principal antes de testar.');return end
 if not vim then say('VirtualInputManager indisponivel.');return end
 if pad then
  if mode~='paused' or not edge or not anchor then say('Use SUBIR ou EXCLUIR.');return end
  if not onPad() or flat(root.Position-edge.outside).Magnitude>1.5 then say('Nao esta sobre a plataforma de descida. Use SUBIR.');return end
 else
  character=me.Character;hum=character and character:FindFirstChildOfClass('Humanoid');root=character and character:FindFirstChild('HumanoidRootPart')
  if not root or not hum or hum.Health<=0 then say('Personagem indisponivel.');return end
  measuredOffset=nil;startY=root.Position.Y;lowestY=startY;confirmed=0;reused=0;lowestBlockY=nil;lastConfirmed=nil;anchor=nil;toolName=nil;tool=nil;pendingPlacement=nil
 end
 launch(worker)
end)
connect(pause.Activated,function() halt('Pausado. Apoio mantido. INICIAR ou SUBIR.') end)
connect(up.Activated,function()
 if not pad or not pad.Parent or not topY or not edge or not supportY then say('Sem plataforma para subir.');return end
 if riseTarget then return end
 -- Cancela a construcao imediatamente; a plataforma sobe no mesmo clique.
 freeze()
 local t=generation
 local thisPad=pad
 mode='rising';riseTarget=math.max(topY,supportY)
 say('Subindo plataforma, mesmo sem jogador sobre ela...')
 task.spawn(function()
  local nextStatus=0
  while alive and t==generation and pad==thisPad and mode=='rising' do
   if os.clock()>=nextStatus then
    nextStatus=os.clock()+0.5
    say(string.format('Subindo apoio | Y %.1f > %.1f',supportY,topY))
   end
   Run.Heartbeat:Wait()
  end
  if not alive or t~=generation or pad~=thisPad or mode~='raised' then return end
  -- Se o avatar estiver longe, nao tenta moveTo e nao remove o apoio.
  if not onPad() then mode='paused';say('Plataforma no topo. Aproxime-se para usar ou EXCLUIR.');return end
  while workerBusy and alive and generation==t do Run.Heartbeat:Wait() end
  if not alive or generation~=t or pad~=thisPad then return end
  if not onPad() then mode='paused';say('Plataforma no topo. Apoio mantido.');return end
  launch(function(token)
   say('Apoio no topo. Voltando ao piso...')
   if not moveTo(token,edge.rim,6,true) then return 'Nao voltou ao piso; apoio mantido.' end
   if not valid(token) then return 'Cancelado.' end
   local hit=W:Raycast(root.Position,Vector3.new(0,-footOffset()-2,0),rayParams(true))
   if not hit then return 'Piso nao confirmado; apoio mantido.' end
   removePad();anchor=nil;pendingPlacement=nil;return 'Retorno ao piso confirmado. Blocos colocados permanecem.'
  end)
 end)
end)
connect(delete.Activated,close)
connect(UIS.InputBegan,function(i,g)
 if g or UIS:GetFocusedTextBox() then return end
 if i.KeyCode==Enum.KeyCode.C then createManualPad()
 elseif i.KeyCode==Enum.KeyCode.P then halt('P: pausado, plataforma mantida.')
 elseif i.KeyCode==Enum.KeyCode.X then close() end
end)
connect(UIS.InputEnded,function(i,g)
 if g then return end
 if i.KeyCode==Enum.KeyCode.C and manualPadHeld then
  manualPadHeld=false
  if manualPad and manualPad.Parent then say('Plataforma C parada na ultima posicao.') end
 end
end)
connect(me.CharacterAdded,function() freeze();removePad();removeManualPad();character=nil;hum=nil;root=nil;anchor=nil;pendingPlacement=nil;toolName=nil;pickName=nil;tool=nil;measuredOffset=nil;say('Respawn: teste cancelado. Inicie novamente no piso.') end)
updateStats()
