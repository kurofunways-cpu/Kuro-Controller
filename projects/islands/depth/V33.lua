-- Kuro | Teste independente de profundidade - V33
-- V33: camera nativa livre durante trajetos; mira externa somente na acao.
-- V32: somente HUD Kuro Nature, branco e verde; operacoes V31 preservadas.
-- V31: contador permanente da area, com total, existentes e faltantes atualizados.
-- V30: chao rapido com apoio/TP de ate 10 studs, fronteira incremental e confirmacao em frames.
-- V29: inicializa apoio na altura atual, aproxima pelo ar em etapas validadas e recalibra a cada inicio.
-- V28: aproxima primeiro por piso real, recalibra apoio e tenta rotas curtas; diagnostico de A/B salvo.
-- V27: salva A/B, tamanho do chao e slot da picareta localmente por usuario e PlaceId.
-- V26: ocupacao geometrica precisa, TP com ajuste vertical seguro e diagnostico de acesso.
-- V25: camera quase vertical fixa na quebra, troca imediata apos confirmacao; cache de alvos.
-- V24: quebra por proximidade, TP sobre o alvo ate 10 studs e apoio estreito independente.
-- V23: apoio auxiliar e prioridade de proximidade.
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
local breakCameraUpdate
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
local frame=Instance.new('Frame',gui);frame.Size=UDim2.fromOffset(288,538);frame.Position=UDim2.new(0,20,0.5,-269);frame.BackgroundColor3=Color3.fromRGB(248,251,247);frame.BorderSizePixel=0
Instance.new('UICorner',frame).CornerRadius=UDim.new(0,14)
local hudStroke=Instance.new('UIStroke',frame);hudStroke.Color=Color3.fromRGB(159,212,139);hudStroke.Thickness=1
local function label(text,y,height,size)
 local l=Instance.new('TextLabel',frame);l.Position=UDim2.fromOffset(12,y);l.Size=UDim2.new(1,-24,0,height);l.BackgroundTransparency=1;l.TextColor3=Color3.fromRGB(32,69,43);l.Font=Enum.Font.Gotham;l.TextSize=size;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextWrapped=true;l.Text=text;return l
end
local title=label('Kuro | Profundidade V33',8,27,15);title.Font=Enum.Font.GothamBold;title.Active=true
title.TextSize=16
local stats=label('',43,105,12);stats.TextYAlignment=Enum.TextYAlignment.Top
local status=label('Coloque blocos cubicos no slot 8. Inicie sobre uma ilha.',149,73,12);status.TextColor3=Color3.fromRGB(73,104,83)
local function say(s) if alive then status.Text=s end end
local function button(name,x,y,w,color)
 local b=Instance.new('TextButton',frame);b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(w,31);b.BackgroundColor3=color;b.TextColor3=Color3.fromRGB(32,69,43);b.Font=Enum.Font.GothamBold;b.TextSize=12;b.Text=name;b.BorderSizePixel=0;Instance.new('UICorner',b).CornerRadius=UDim.new(0,8);return b
end
local go=button('INICIAR',12,229,128,Color3.fromRGB(182,226,162));local pause=button('PAUSAR',148,229,128,Color3.fromRGB(247,232,188))
local up=button('SUBIR',12,265,128,Color3.fromRGB(230,241,226));local delete=button('EXCLUIR',148,265,128,Color3.fromRGB(247,211,207))
local markEdge=button('MARCAR BORDA',12,301,128,Color3.fromRGB(230,241,226))
local autoEdge=button('BORDA AUTO',148,301,128,Color3.fromRGB(230,241,226))
local markA=button('PONTO A',12,337,82,Color3.fromRGB(230,241,226))
local markB=button('PONTO B',100,337,82,Color3.fromRGB(230,241,226))
local build=button('FAZER CHAO',188,337,88,Color3.fromRGB(182,226,162))
local selection=label('Borda: auto | Chao: marque A e B',370,20,10)
local areaCount=label('Total: 49 | Existentes: -- | Faltam: --',391,32,12);areaCount.TextColor3=Color3.fromRGB(39,99,52);areaCount.BackgroundTransparency=0;areaCount.BackgroundColor3=Color3.fromRGB(230,241,226);Instance.new('UICorner',areaCount).CornerRadius=UDim.new(0,8)
local manualButton=button('PLATAFORMA C: ON',12,431,264,Color3.fromRGB(182,226,162))
local sizeButton=button('CHAO: 7x7 BLOCOS',12,467,264,Color3.fromRGB(230,241,226))
local breakButton=button('QUEBRAR AREA',12,503,128,Color3.fromRGB(247,211,207))
local pickButton=button('PICARETA: SLOT 9',148,503,128,Color3.fromRGB(230,241,226))
local drag,dragStart,frameStart
connect(title.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=i;dragStart=i.Position;frameStart=frame.AbsolutePosition end end)
connect(UIS.InputChanged,function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i==drag) then local d=i.Position-dragStart;local cam=W.CurrentCamera;local v=cam and cam.ViewportSize or Vector2.new(800,600);frame.Position=UDim2.fromOffset(math.clamp(frameStart.X+d.X,0,math.max(0,v.X-288)),math.clamp(frameStart.Y+d.Y,0,math.max(0,v.Y-538))) end end)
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
 generation+=1;active=false;floorRunning=false;manualPadHeld=false;markMode=nil;targetY=nil;riseTarget=nil;descentRate=SPEED;padFollow=false;walkDirection=Vector3.zero;releaseInput();restoreCam();if hum and hum.Parent then hum:Move(Vector3.zero,false) end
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
 manualButton.BackgroundColor3=manualPadEnabled and Color3.fromRGB(182,226,162) or Color3.fromRGB(247,232,188)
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
 manualPad.Size=MANUAL_PAD_SIZE
 manualPad:SetAttribute("KuroBreakSupport",nil)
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
 if active and hum and hum.Parent and hum.Health>0 then
  hum:Move(walkDirection,false)
  if mode=='break' and savedCam and breakCameraUpdate then breakCameraUpdate() end
 end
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
-- Preferencias independentes do controlador e de outras experiencias.
-- Coordenadas absolutas podem mudar se a ilha for realocada pelo jogo.
local selectionPrefs={
 key=tostring(game.PlaceId)..'_'..tostring(me.UserId),
 http=game:GetService('HttpService')
}
selectionPrefs.file='Kuro_Islands_Depth_'..selectionPrefs.key..'.json'
local function saveSelectionPrefs()
 local d={schema=1,scope=selectionPrefs.key,sizeIndex=floorSizeIndex,pickSlot=pickSlot}
 if cornerA then d.a={x=cornerA.X,y=cornerA.Y,z=cornerA.Z} end
 if cornerA and cornerB then d.b={x=cornerB.x,z=cornerB.z} end
 if type(env.KuroDepthSelectionPrefs)~='table' then env.KuroDepthSelectionPrefs={} end
 env.KuroDepthSelectionPrefs[selectionPrefs.key]=d
 if type(writefile)=='function' then
  local ok=pcall(function() writefile(selectionPrefs.file,selectionPrefs.http:JSONEncode(d)) end)
  if ok then return ' | Salvo.' end
 end
 return ' | Salvo nesta sessao; disco indisponivel.'
end
local function refreshSelection()
 local n=cornerA and cornerB and (math.abs(cornerB.x)+1)*(math.abs(cornerB.z)+1)
 local shape=n and (tostring(math.abs(cornerB.x)+1)..'x'..tostring(math.abs(cornerB.z)+1)..' ('..n..')')
 selection.Text=(manualEdge and 'Borda: manual' or 'Borda: auto')..' | '..(shape or (cornerA and 'A marcado' or 'Marque A e B'))
 if n then
  areaCount.Text='Total: '..n..' | Conferindo area...'
 else
  local size=floorSizes[floorSizeIndex]
  areaCount.Text='Total: '..(size>0 and tostring(size*size) or '--')..' | Existentes: -- | Faltam: --'
 end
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
 say((n==0 and 'Modo A/B livre: lados pares diminuem 1 bloco para manter o centro. Ate 400 celulas.' or ('Chao '..n..'x'..n..': marque A e B para escolher a direcao.'))..saveSelectionPrefs())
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
  say(string.format('A marcado | Y %.1f. Marque B para definir a direcao ou area.',point.Y)..saveSelectionPrefs())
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
  cornerB={x=x,z=z};markVisual('B',cornerA+Vector3.new(x*BLOCK,BLOCK/2,z*BLOCK),Color3.fromRGB(255,180,70));say(string.format('Chao %dx%d (%d celulas). FAZER CHAO para iniciar.',width,length,width*length)..saveSelectionPrefs())
 end
 markMode=nil;refreshSelection()
end)
local function cellAt(pos,query,countOnly)
 -- Confirma apoio na altura do plano, inclusive em placas finas.
 -- A marcacao so define a grade; nao autoriza caminhar sobre uma celula.
 local top=pos+Vector3.new(0,BLOCK/2,0)
 local q=query or rayParams(true)
 local owner
 for _,shift in ipairs({Vector3.zero,Vector3.new(0.8,0,0),Vector3.new(-0.8,0,0),Vector3.new(0,0,0.8),Vector3.new(0,0,-0.8)}) do
  local hit=W:Raycast(top+shift+Vector3.new(0,0.4,0),Vector3.new(0,-0.8,0),q)
  if not hit or hit.Normal.Y<0.7 or not floorPartSolid(hit.Instance)
   or math.abs(hit.Position.Y-top.Y)>0.25 then return nil end
  owner=owner or hit.Instance
 end
 if countOnly then return true end -- mesmo teste de ocupacao, sem resolver o dono
 local composite=floorCellFrom(owner)
 if composite and (composite.Position-pos).Magnitude<0.35 then owner=composite.owner end
 return {owner=owner,Position=pos}
end
-- Contagem independente da operacao: nao muda alvo, ferramenta, camera ou ritmo.
-- Consulta somente celulas A/B; usa a mesma prova de piso da construcao.
-- Divide a sondagem em pequenos lotes para nao travar os frames.
task.spawn(function()
 local lastA,lastB,lastCharacter,lastPad,lastManual,nextScan
 while alive do
  local a,b=cornerA,cornerB
  local c=me.Character
  if a and b and (a~=lastA or b~=lastB or c~=lastCharacter or pad~=lastPad or manualPad~=lastManual or os.clock()>=(nextScan or 0)) then
   lastA,lastB,lastCharacter,lastPad,lastManual=a,b,c,pad,manualPad
   local minX,maxX=math.min(0,b.x),math.max(0,b.x)
   local minZ,maxZ=math.min(0,b.z),math.max(0,b.z)
   local total=(maxX-minX+1)*(maxZ-minZ+1)
   local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude
   q.FilterDescendantsInstances=queryExclusions(c);q.RespectCanCollide=true;q.IgnoreWater=true
   local scanned,existing=0,0
   for x=minX,maxX do
    for z=minZ,maxZ do
     if not alive or cornerA~=a or cornerB~=b or me.Character~=c or pad~=lastPad or manualPad~=lastManual then break end
     if cellAt(a+Vector3.new(x*BLOCK,0,z*BLOCK),q,true) then existing+=1 end
     scanned+=1
     if scanned%16==0 then Run.Heartbeat:Wait() end
    end
    if not alive or cornerA~=a or cornerB~=b or me.Character~=c or pad~=lastPad or manualPad~=lastManual then break end
   end
   if alive and cornerA==a and cornerB==b and me.Character==c and pad==lastPad and manualPad==lastManual and scanned==total then
    areaCount.Text=string.format('Total: %d | Existentes: %d | Faltam: %d',total,existing,total-existing)
   end
   nextScan=os.clock()+0.5
  end
  if not a or not b then lastA,lastB=nil,nil end
  Run.Heartbeat:Wait()
 end
end)
local function floorSafeClick(cam,px,py)
 local size=cam.ViewportSize;local x,y=math.floor((px or size.X/2)+0.5),math.floor((py or size.Y/2)+0.5)
 if x<0 or y<0 or x>=size.X or y>=size.Y then return nil end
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
local function confirmFloor(t,pos,seconds,fast)
 local deadline=os.clock()+seconds;local last,since
 while valid(t) and os.clock()<deadline do
  local b=cellAt(pos)
  if b then
   if b.owner~=last then last=b.owner;since=os.clock()
   elseif fast or os.clock()-since>=0.45 then return b end
  else last=nil;since=nil end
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
local function floorWorkerLegacy(t)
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
-- A plataforma de quebra tem colisao propria. A pedra diretamente abaixo
-- so pode ser atacada quando o apoio independente estiver realmente em contato.
local BREAK_PAD_SIZE=Vector3.new(1.8,0.22,1.8)
local BREAK_CLEARANCE=0.32
local function breakPadContact()
 if not manualPad or not manualPad.Parent or not manualPad.CanCollide or not root or not root.Parent then return false end
 if manualPad:GetAttribute('KuroBreakSupport')~=true then return false end
 local p=manualPad.CFrame:PointToObjectSpace(root.Position)
 local gap=root.Position.Y-footOffset()-(manualPad.Position.Y+manualPad.Size.Y/2)
 if math.abs(p.X)>manualPad.Size.X/2-0.2 or math.abs(p.Z)>manualPad.Size.Z/2-0.2 or gap< -0.45 or gap>0.75 or math.abs(root.AssemblyLinearVelocity.Y)>4 then return false end
 -- Inclui a plataforma no raio; nao confunde a pedra debaixo com o apoio.
 local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={character};q.RespectCanCollide=true
 local hit=W:Raycast(root.Position,Vector3.new(0,-footOffset()-0.85,0),q)
 return hit and hit.Instance==manualPad and hit.Normal.Y>0.8
end
local function breakFootSafe(target)
 if root.Position.Y-footOffset()<safeY() then return false end
 return breakPadContact() or realFootSafe(target)
end
local function breakAimParams()
 local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Exclude;q.FilterDescendantsInstances={character};q.RespectCanCollide=true;q.IgnoreWater=true
 return q
end
-- Vista superior estavel: cursor mira as bordas expostas, nao gira a camera.
breakCameraUpdate=function()
 local cam=W.CurrentCamera
 if not cam or not root or not root.Parent then return nil end
 if not savedCam then savedCam={cam=cam,kind=cam.CameraType,subject=cam.CameraSubject,mode=me.CameraMode,mouse=UIS.MouseBehavior,icon=UIS.MouseIconEnabled} end
 if savedCam.cam~=cam then return nil end
 local focus=root.Position
 cam.CameraType=Enum.CameraType.Scriptable;me.CameraMode=Enum.CameraMode.Classic;UIS.MouseBehavior=Enum.MouseBehavior.Default
 cam.CFrame=CFrame.lookAt(focus+Vector3.new(0,27,2.5),focus,Vector3.yAxis)
 cam.Focus=CFrame.new(focus)
 return cam
end
local function aimBreakFace(target,point,part,normal)
 local cam=breakCameraUpdate();if not cam then return nil end
 local head=character:FindFirstChild('Head');local eye=head and head.Position or root.Position+Vector3.new(0,1.5,0)
 if (point-eye).Magnitude>7 then return nil end
 local screen,visible=cam:WorldToViewportPoint(point)
 if not visible or screen.Z<=0 then return nil end
 local x,y=floorSafeClick(cam,screen.X,screen.Y)
 if not x then return nil end
 local ray=cam:ViewportPointToRay(x,y)
 local hit=W:Raycast(ray.Origin,ray.Direction*((point-ray.Origin).Magnitude+0.75),breakAimParams())
 if hit and hit.Instance==part and floorOwns(target,hit.Instance) and hit.Normal:Dot(normal)>0.75 then return cam,x,y end
end
local function breakCell(t,target,pick)
 local pos,owner=target.Position,target.owner
 local deadline=os.clock()+15
 while valid(t) and os.clock()<deadline do
  if not owner:IsDescendantOf(W) then
   -- Identidade removida e celula vazia: sem cronometro artificial.
   if not cellAt(pos) then return true end
   return false,'Celula ainda ocupada apos remocao; nao atacar substituto.'
  else
   local live=removableCell(pos)
   if not live or live.owner~=owner then return false,'Celula mudou; nao atacar substituto.' end
   if not breakFootSafe(target) then return false,'Apoio atual protegido.' end
   if equipped()~=pick then return false,'Picareta mudou ou saiu da mao.' end
   local q=rayParams(true)
   local top=pos+Vector3.new(0,BLOCK/2,0)
   local head=character:FindFirstChild('Head');local eye=head and head.Position or root.Position+Vector3.new(0,1.5,0)
   local cam,point,part,normal,x,y
   local candidates={}
   -- A borda do topo fica exposta ao redor do apoio estreito.
   for _,v in ipairs({Vector3.new(1.25,0,0),Vector3.new(-1.25,0,0),Vector3.new(0,0,1.25),Vector3.new(0,0,-1.25),Vector3.new(1.2,0,1.2),Vector3.new(-1.2,0,1.2),Vector3.new(1.2,0,-1.2),Vector3.new(-1.2,0,-1.2),Vector3.zero}) do
    table.insert(candidates,top+v-Vector3.new(0,0.12,0))
   end
   table.insert(candidates,pos)
   for _,sample in ipairs(candidates) do
    local d=sample-eye
    if d.Magnitude>0.05 and d.Magnitude<=7 then
     local hit=W:Raycast(eye,d.Unit*(d.Magnitude+0.3),q)
     if hit and floorOwns(target,hit.Instance) and (hit.Position-eye).Magnitude<=7 then
      local c,cx,cy=aimBreakFace(target,hit.Position,hit.Instance,hit.Normal)
      if c then cam,point,part,normal,x,y=c,hit.Position,hit.Instance,hit.Normal,cx,cy;break end
     end
    end
   end
   if not cam then return false,'Sem visada confirmada para o bloco.' end
   Run.RenderStepped:Wait()
   if not valid(t) or not breakFootSafe(target) or equipped()~=pick then return false,'Apoio, ferramenta ou operacao mudou.' end
   if not owner:IsDescendantOf(W) then
    if not cellAt(pos) then return true end
    return false,'Celula mudou durante a mira.'
   end
   cam,x,y=aimBreakFace(target,point,part,normal)
   if not cam or not x then return false,'Mira perdida ou HUD sobre o alvo.' end
   local ray=cam:ViewportPointToRay(x,y)
   local hit=W:Raycast(ray.Origin,ray.Direction*((point-ray.Origin).Magnitude+0.75),breakAimParams())
   if not hit or hit.Instance~=part or not floorOwns(target,hit.Instance) then return false,'Raio nao confirma o bloco selecionado.' end
   if not pcall(function() vim:SendMouseMoveEvent(x,y,game) end) then return false,'Cursor indisponivel.' end
   local press={x=x,y=y};pressed=press
   local ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
   if not ok then releaseInput();return false,'Falha ao usar picareta.' end
   local finish=os.clock()+0.16
   repeat Run.Heartbeat:Wait() until os.clock()>=finish or not valid(t) or not owner:IsDescendantOf(W) or not breakFootSafe(target) or equipped()~=pick
   releaseInput()
   if not valid(t) then return false,'Cancelado.' end
   -- Intervalo de clique somente enquanto a mesma pedra existir.
   local nextClick=os.clock()+0.12
   while valid(t) and owner:IsDescendantOf(W) and os.clock()<nextClick do Run.Heartbeat:Wait() end
   if not owner:IsDescendantOf(W) then
    if not cellAt(pos) then return true end
    return false,'Celula ainda ocupada apos remocao.'
   end
  end
  Run.Heartbeat:Wait()
 end
 return false,'Quebra nao confirmada em 15s.'
end
local function makeAreaMover(t,a,b,action)
 local minX,maxX=math.min(0,b.x),math.max(0,b.x)
 local minZ,maxZ=math.min(0,b.z),math.max(0,b.z)
 local function pos(x,z) return a+Vector3.new(x*BLOCK,0,z*BLOCK) end
 local function key(x,z) return x..':'..z end
 local plane=a.Y+BLOCK/2
 -- Calibra tambem ao retomar sobre a plataforma local (inclusive R6).
 local nominal=hum.HipHeight+root.Size.Y/2
 if hum.RigType==Enum.HumanoidRigType.R6 then
  local leg=character:FindFirstChild('Left Leg')
  if leg and leg:IsA('BasePart') then nominal+=leg.Size.Y end
 end
 measuredOffset=math.max(1,nominal)
 local supportHit=W:Raycast(root.Position,Vector3.new(0,-(measuredOffset+0.8),0),breakAimParams())
 if supportHit and supportHit.Normal.Y>0.7 and math.abs(root.AssemblyLinearVelocity.Y)<3 then
  local observed=root.Position.Y-supportHit.Position.Y
  if observed>=1 and observed<=8 and math.abs(observed-measuredOffset)<=0.8 then measuredOffset=observed end
 end
 local offset=footOffset()
 local basePadTop=plane+BREAK_CLEARANCE+BREAK_PAD_SIZE.Y
 local padTop=basePadTop
 if breakPadContact() then padTop=manualPad.Position.Y+manualPad.Size.Y/2 end
 local head=character:FindFirstChild('Head')
 local headTop=head and head.Position.Y+head.Size.Y/2-root.Position.Y or 2.5
 local bodyHeight=math.max(2,offset+headTop-0.2)
 local bodySize=Vector3.new(math.max(1.8,root.Size.X+0.1),bodyHeight,math.max(1.8,root.Size.Z+0.1))
 local function rootAt(p,y) return Vector3.new(p.X,(y or padTop)+offset+0.04,p.Z) end
 local function plateAt(p,y) return Vector3.new(p.X,(y or padTop)-BREAK_PAD_SIZE.Y/2,p.Z) end
 local function bodyAt(p,y) return Vector3.new(p.X,(y or padTop)+0.15+bodyHeight/2,p.Z) end
 local plateSize=BREAK_PAD_SIZE-Vector3.new(0.04,0.04,0.04)
 -- A caixa ampla pode interceptar a caixa envolvente de uma MeshPart sem
 -- tocar a sua geometria. Confirma intersecao real quando houver suspeita.
 local function obstruction(center,size)
  local q=OverlapParams.new();q.FilterType=Enum.RaycastFilterType.Exclude
  q.FilterDescendantsInstances=queryExclusions(character);q.RespectCanCollide=true;q.MaxParts=1
  local hits=W:GetPartBoundsInBox(CFrame.new(center),size,q)
  if #hits==0 then return nil end
  local probe=Instance.new('Part');probe.Name='KuroBreakGeometryProbe'
  probe.Anchored=true;probe.CanCollide=false;probe.CanTouch=false;probe.CanQuery=false;probe.Transparency=1
  probe.Size=size;probe.CFrame=CFrame.new(center);probe.Parent=W
  local ok,precise=pcall(function() return W:GetPartsInPart(probe,q) end)
  probe:Destroy()
  -- Se a API precisa nao estiver disponivel, conserva a verificacao ampla.
  if ok then return precise[1] end
  return hits[1]
 end
 local function clear(p,y)
  if (y or padTop)<safeY() then return false,'Margem de queda.' end
  local block=obstruction(plateAt(p,y),plateSize)
  if block then return false,'Apoio obstruido: '..block.Name end
  block=obstruction(bodyAt(p,y),bodySize)
  if block then return false,'Corpo obstruido: '..block.Name end
  return true
 end
 local function sweep(from,to,size)
  local d=to-from
  if d.Magnitude<0.03 then return true end
  local hit=W:Blockcast(CFrame.new(from),size,d,rayParams(true))
  if hit then return false,'Corredor obstruido: '..hit.Instance.Name end
  return true
 end
 local function corridor(p,dest)
  local ok,why=clear(dest);if not ok then return false,why end
  -- A placa sera reposicionada no destino, nao arrastada pelo corredor.
  -- O corpo, porem, precisa de passagem livre em toda a trajetoria.
  local y=padTop
  if flat(p-root.Position).Magnitude<0.4 then y=root.Position.Y-offset-0.04 end
  return sweep(bodyAt(p,y),bodyAt(dest),bodySize)
 end
 local function stopWalk() walkDirection=Vector3.zero;if hum and hum.Parent then hum:Move(Vector3.zero,false) end end
 local function setPlate(p)
  if not manualPad or not manualPad.Parent then
   manualPad=Instance.new('Part');manualPad.Name='KuroDepthManualPlatform';manualPad.Anchored=true;manualPad.CanCollide=true;manualPad.CanTouch=false
   manualPad.Transparency=0.45;manualPad.Color=Color3.fromRGB(85,155,225)
  end
  manualPad.Size=BREAK_PAD_SIZE;manualPad:SetAttribute('KuroBreakSupport',true)
  manualPad.CFrame=CFrame.new(plateAt(p));manualPad.Parent=W
 end
 -- TP direto ao centro superior, nunca ao lado. Verifica destino e corredor.
 -- A plataforma fica pronta antes do movimento, sem yield entre os dois.
 local function hop(p,requestedTop)
  if not valid(t) then return false,'Cancelado.' end
  if not manualPadEnabled then return false,'PLATAFORMA C OFF.' end
  if not breakFootSafe(nil) then return false,'Sem apoio inicial confirmado (Y pes '..string.format('%.1f',root.Position.Y-offset)..').' end
  local original=root.Position
  local currentTop=original.Y-offset-0.04
  local lastWhy='Destino acima de 10 studs.'
  local dest,chosenTop
  -- Testa primeiro a altura normal; pequenos ajustes permitem passar por
  -- irregularidades do piso. Sempre mede a distancia real do TP (max 10).
  for _,extra in ipairs({0,0.30,0.60,0.90}) do
   local y=(requestedTop or basePadTop)+extra
   local candidate=rootAt(p,y)
   if (candidate-original).Magnitude<=10.001 then
    local ok,why=clear(p,y)
    if ok then
     local from=bodyAt(original,currentTop)
     local to=bodyAt(p,y)
     -- Nao exige plataforma ficticia no ponto de origem: ela pode estar
     -- acima de uma pedra ou sobre um vao ja aberto. Confere corpo real.
     ok,why=sweep(from,to,bodySize)
     if not ok then
      -- Alternativa de subida curta, translacao horizontal e descida.
      -- Cada trecho deve estar livre; nunca ignora paredes ou tetos.
      local travel=math.max(currentTop,y)
      local raisedFrom=bodyAt(original,travel)
      local raisedTo=bodyAt(p,travel)
      if not obstruction(raisedFrom,bodySize) and not obstruction(raisedTo,bodySize) then
       ok,why=sweep(from,raisedFrom,bodySize)
       if ok then ok,why=sweep(raisedFrom,raisedTo,bodySize) end
       if ok then ok,why=sweep(raisedTo,to,bodySize) end
      end
     end
     if ok then dest,chosenTop=candidate,y;break end
    end
    lastWhy=why or 'Espaco insuficiente no topo.'
   end
  end
  if not dest then return false,lastWhy end
  restoreCam()
  stopWalk()
  local old=root.CFrame
  local previous=manualPad and {cf=manualPad.CFrame,size=manualPad.Size,kind=manualPad:GetAttribute('KuroBreakSupport'),top=padTop} or nil
  padTop=chosenTop;setPlate(p)
  root.CFrame=CFrame.new(dest)*old.Rotation;root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
  local deadline=os.clock()+1.1
  repeat
   if valid(t) and flat(root.Position-p).Magnitude<0.35 and breakPadContact() then return true end
   Run.Heartbeat:Wait()
  until not valid(t) or os.clock()>=deadline
  if valid(t) and previous and (root.Position-previous.cf.Position).Magnitude<offset+2 and flat(root.Position-previous.cf.Position).Magnitude<previous.size.X/2 then
   manualPad.Size=previous.size;manualPad.CFrame=previous.cf;manualPad:SetAttribute('KuroBreakSupport',previous.kind);padTop=previous.top
  end
  return false,'TP nao confirmado pelo contato com o apoio.'
 end
 -- Inicializa o apoio na posicao atual sem exigir a altura de A/B.
 -- O apoio C comum tambem e valido como origem se o raio confirmar contato.
 local function initBreakSupport()
  if not valid(t) or not manualPadEnabled then return false,'PLATAFORMA C OFF ou operacao cancelada.' end
  if breakPadContact() then padTop=manualPad.Position.Y+manualPad.Size.Y/2;return true end
  local here=root.Position
  local foot=here.Y-offset
  if foot<safeY()+BREAK_PAD_SIZE.Y then return false,'Margem de queda na origem.' end
  if math.abs(root.AssemblyLinearVelocity.Y)>4 then return false,'Personagem em queda; aguarde apoio estavel.' end
  local hit=W:Raycast(here,Vector3.new(0,-(offset+0.9),0),breakAimParams())
  local top=foot-0.04
  if hit and hit.Normal.Y>=0.65 and math.abs(hit.Position.Y-foot)<=0.8 then
   if hit.Instance==manualPad then top=hit.Position.Y
   else top=hit.Position.Y+BREAK_PAD_SIZE.Y+0.05 end
  end
  local dest=rootAt(here,top)
  local ok,why=clear(here,top)
  if not ok then return false,why end
  local currentTop=here.Y-offset-0.04
  ok,why=sweep(bodyAt(here,currentTop),bodyAt(here,top),bodySize)
  if not ok then return false,why end
  restoreCam();stopWalk();padTop=top;setPlate(here)
  -- Pequeno ajuste para assentar sobre o apoio, sem salto ate o alvo.
  root.CFrame=CFrame.new(dest)*root.CFrame.Rotation
  root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
  local deadline=os.clock()+0.9
  repeat
   if valid(t) and breakPadContact() then return true end
   Run.Heartbeat:Wait()
  until not valid(t) or os.clock()>=deadline
  return false,'Apoio inicial criado, contato nao confirmado.'
 end
 -- Percurso auxiliar na mesma camada, por celulas reais ou vazias.
 -- Primeiro testa linha direta; BFS testa desvios sem atravessar obstaculos.
 local function routeTo(goal)
  local start=root.Position
  if (flat(goal-start)).Magnitude>60 then return nil end
  if corridor(start,goal) then
   local result={};local delta=flat(goal-start)
   local count=math.max(1,math.ceil(delta.Magnitude/7))
   for i=1,count do result[i]=start+delta*(i/count) end
   return result
  end
  local sx,sz=math.round((start.X-a.X)/BLOCK),math.round((start.Z-a.Z)/BLOCK)
  local gx,gz=math.round((goal.X-a.X)/BLOCK),math.round((goal.Z-a.Z)/BLOCK)
  local queue,seen={},{}
  local function add(x,z,prev)
   local k=key(x,z);if seen[k] then return end
   if x<minX-2 or x>maxX+2 or z<minZ-2 or z>maxZ+2 then return end
   local p=pos(x,z);local from=prev and prev.p or start
   if not corridor(from,p) then return end
   local n={x=x,z=z,p=p,prev=prev};seen[k]=true;queue[#queue+1]=n
  end
  for dx=-1,1 do for dz=-1,1 do add(sx+dx,sz+dz,nil) end end
  local i=1
  while i<=#queue and valid(t) do
   local n=queue[i];i+=1
   if n.x==gx and n.z==gz then local path={};while n do table.insert(path,1,n.p);n=n.prev end;return path end
   for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do add(n.x+d[1],n.z+d[2],n) end
   if i%16==0 then Run.Heartbeat:Wait() end
  end
 end
 local function walkPlate(dest)
  if not valid(t) or not breakPadContact() then return false end
  local deadline=os.clock()+math.max(5,flat(dest-root.Position).Magnitude/4+4)
  local last,progress=root.Position,os.clock()
  while valid(t) and os.clock()<deadline do
   if not breakPadContact() or root.Position.Y-offset<safeY() then break end
   local p=root.Position;local d=flat(dest-p)
   if d.Magnitude<=0.35 then stopWalk();return true end
   local step=d.Unit*math.min(0.25,d.Magnitude)
   if not corridor(p,p+step) or not sweep(plateAt(p),plateAt(p+step),plateSize) then break end
   setPlate(p+step);walkDirection=d.Unit
   if (p-last).Magnitude>0.12 then last=p;progress=os.clock() end
   if os.clock()-progress>2 then break end
   Run.Heartbeat:Wait()
  end
  stopWalk();return false
 end
 -- Alternativa terrestre apenas para distancias fora do alcance auxiliar.
 local function approachGround(p)
  if not valid(t) or not realFootSafe(nil) then return false,'Sem piso real para aproximacao inicial.' end
  local q=rayParams(true)
  local goal=Vector3.new(p.X,plane+0.1,p.Z)
  local path=PF:CreatePath({AgentRadius=1.2,AgentHeight=math.max(3,bodyHeight),AgentCanJump=false,AgentCanClimb=false,WaypointSpacing=2})
  local ok=pcall(function() path:ComputeAsync(root.Position,goal) end)
  if not valid(t) then path:Destroy();return false,'Cancelado.' end
  if not ok or path.Status~=Enum.PathStatus.Success then path:Destroy();return false,'Sem caminho terrestre ate a camada marcada.' end
  local points=path:GetWaypoints();path:Destroy()
  say('Aproximando pelo piso real...')
  for _,w in ipairs(points) do
   if w.Action~=Enum.PathWaypointAction.Walk then stopWalk();return false,'Caminho exige salto.' end
   local deadline=os.clock()+4
   while valid(t) and os.clock()<deadline do
    if not realFootSafe(nil) then stopWalk();return false,'Piso real perdido na aproximacao.' end
    if math.abs(root.Position.Y-offset-plane)<=1.2 and (rootAt(p,basePadTop)-root.Position).Magnitude<=10 then stopWalk();return true end
    local delta=flat(w.Position-root.Position)
    if delta.Magnitude<=0.6 then break end
    local ahead=root.Position+delta.Unit*math.min(1,delta.Magnitude)
    local foot=root.Position.Y-offset
    local hit=W:Raycast(Vector3.new(ahead.X,foot+1.3,ahead.Z),Vector3.new(0,-2.5,0),q)
    if not hit or hit.Normal.Y<0.65 or math.abs(hit.Position.Y-foot)>1.0 then stopWalk();return false,'Sem piso seguro adiante.' end
    walkDirection=delta.Unit;Run.Heartbeat:Wait()
   end
   stopWalk()
   if not valid(t) then return false,'Cancelado.' end
   if flat(w.Position-root.Position).Magnitude>0.8 then return false,'Sem progresso no caminho terrestre.' end
  end
  return math.abs(root.Position.Y-offset-plane)<=2.5 and (rootAt(p,basePadTop)-root.Position).Magnitude<=10,'Caminho nao chegou ao alcance da pedra.'
 end
 -- Aproxima pelo ar mesmo quando o piso real nao conecta origem e alvo.
 -- Cada etapa exige apoio confirmado, destino livre e deslocamento <=10.
 local function reach(target)
  local p=target.Position
  if not manualPadEnabled then return false,'Ative PLATAFORMA C para '..action..'.' end
  if flat(p-root.Position).Magnitude>60 and realFootSafe(nil) then
   local groundOK,groundWhy=approachGround(p)
   if not groundOK then return false,groundWhy end
  end
  local ok,reason=initBreakSupport()
  if not ok then return false,'Inicializacao do apoio: '..tostring(reason) end
  if (rootAt(p,basePadTop)-root.Position).Magnitude<=10.001 then
   ok,reason=hop(p,basePadTop);if ok then return true end
   if not valid(t) or not breakPadContact() then return false,reason end
  end
  if flat(p-root.Position).Magnitude>60 or math.abs(padTop-basePadTop)>60 then
   return false,'Alvo fora do alcance auxiliar de 60 studs.'
  end
  -- Se estiver abaixo da area, sobe pelo corredor livre antes de avancar.
  -- Se estiver acima, mantem a altura ate ficar sobre o alvo.
  while valid(t) and padTop<basePadTop-0.2 do
   local nextTop=math.min(basePadTop,padTop+6)
   local oldTop=padTop
   ok,reason=hop(root.Position,nextTop)
   if not ok then return false,'Subida auxiliar: '..tostring(reason) end
   if padTop<=oldTop+0.05 then return false,'Subida auxiliar sem progresso.' end
  end
  if not valid(t) then return false,'Cancelado.' end
  local travelTop=padTop
  say(action..': aproximando pelo ar | Y '..string.format('%.1f',travelTop))
  local route=routeTo(p)
  if not route then
   local _,why=corridor(root.Position,p)
   return false,why or reason or 'Sem corredor auxiliar livre.'
  end
  for _,step in ipairs(route) do
   if not valid(t) or not breakPadContact() then return false,'Apoio perdido na rota auxiliar.' end
   if (rootAt(p,basePadTop)-root.Position).Magnitude<=10.001 then
    ok,reason=hop(p,basePadTop);if ok then return true end
    if not valid(t) or not breakPadContact() then return false,reason end
   end
   ok,reason=hop(step,travelTop)
   if not ok then
    if not valid(t) or not breakPadContact() then return false,reason end
    if not walkPlate(step) then return false,reason or 'Percurso auxiliar interrompido.' end
   end
   travelTop=padTop
  end
  -- Desce em etapas curtas acima da pedra, sem atravessar a geometria.
  while valid(t) and padTop>basePadTop+6 do
   local oldTop=padTop
   ok,reason=hop(p,math.max(basePadTop,padTop-6))
   if not ok then return false,'Descida auxiliar: '..tostring(reason) end
   if padTop>=oldTop-0.05 then return false,'Descida auxiliar sem progresso.' end
  end
  return hop(p,basePadTop)
 end
 return reach,rootAt,basePadTop
end
local function breakWorker(t)
 floorRunning=true;mode='break';targetY=nil;padFollow=false;manualPadHeld=false
 if pad and pad.Parent then return 'Use SUBIR e retorne ao piso antes de QUEBRAR AREA.' end
 local pick,why=equipPick(t);if not pick then return why end
 local a,b=cornerA,cornerB
 local minX,maxX=math.min(0,b.x),math.max(0,b.x)
 local minZ,maxZ=math.min(0,b.z),math.max(0,b.z)
 local function pos(x,z) return a+Vector3.new(x*BLOCK,0,z*BLOCK) end
 local function key(x,z) return x..':'..z end
 local plane=a.Y+BLOCK/2
 local reach,rootAt,basePadTop=makeAreaMover(t,a,b,'QUEBRAR AREA')
 local removed,failed,lastReason=0,{},''
 local function scanTargets()
  local targets,protected,scanned={},0,0
  for x=minX,maxX do for z=minZ,maxZ do
   if not valid(t) then return nil,0 end
   local p=pos(x,z);local target=removableCell(p)
   if target then table.insert(targets,{k=key(x,z),target=target}) elseif cellAt(p) then protected+=1 end
   scanned+=1;if scanned%32==0 then Run.Heartbeat:Wait() end
  end end
  return targets,protected
 end
 local targets,protected=scanTargets()
 if not targets then return 'Cancelado.' end
 if #targets==0 then return 'Nenhuma pedra na area A/B (Y '..string.format('%.1f',plane)..'). Confira os pontos salvos e marque novamente se a ilha mudou.' end
 say('Area: '..#targets..' pedras | buscando a mais proxima.')
 while valid(t) do
  -- Reusa a lista inicial; confirma cada alvo imediatamente antes do TP.
  local origin=root.Position
  local chosen,bestDistance
  for _,c in ipairs(targets) do
   if not failed[c.k] then
    local d=(rootAt(c.target.Position,basePadTop)-origin).Magnitude
    if not chosen or d<bestDistance-0.001 or (math.abs(d-bestDistance)<=0.001 and c.k<chosen.k) then chosen,bestDistance=c,d end
   end
  end
  if not chosen then
   -- Uma varredura final detecta alteracoes externas sem atrasar cada quebra.
   targets,protected=scanTargets()
   if not targets then return 'Cancelado.' end
   if #targets==0 then return 'AREA: '..removed..' quebrados | '..protected..' protegidos. Apoio mantido.' end
   local available=false
   for _,c in ipairs(targets) do if not failed[c.k] then available=true;break end end
   if not available then return 'AREA: '..removed..' quebrados | '..#targets..' restantes | '..lastReason end
   continue
  end
  local live=removableCell(chosen.target.Position)
  if not live or live.owner~=chosen.target.owner then
   failed[chosen.k]=true;if lastReason=='' then lastReason='Celula mudou; nao atacar substituto.' end
   continue
  end
  say('QUEBRAR AREA: proximo bloco | '..removed..' feitos')
  restoreCam()
  local reached,reason=reach(chosen.target)
  if not valid(t) then return 'Cancelado.' end
  if not reached and reason and reason:find('Inicializacao do apoio:',1,true)==1 then return reason end
  if not breakFootSafe(nil) then return reason or 'Apoio perdido durante a aproximacao. Quebra interrompida.' end
  if reached and breakPadContact() then
   if equipped()~=pick then pick,why=equipPick(t);if not pick then return why end end
   say('QUEBRAR AREA: '..removed..' feitos | sobre o alvo')
   local ok,reason=breakCell(t,chosen.target,pick)
   restoreCam()
   if ok then
    removed+=1;failed={};lastReason=''
    for i,c in ipairs(targets) do if c==chosen then table.remove(targets,i);break end end
    -- Sem espera artificial: camera liberada antes da proxima selecao/TP.
   else failed[chosen.k]=true;if lastReason=='' then lastReason=reason or 'Quebra nao confirmada.' end end
  else failed[chosen.k]=true;if lastReason=='' then lastReason=reason or 'Apoio ou rota indisponivel.' end end
 end
 return 'Cancelado.'
end
-- V30: tenta vista superior primeiro, mas uma face lateral precisa de
-- visada fisica real. Usa a camera externa anterior quando necessario.
local function fastFloorAim(cell,point,part,normal)
 local cam=breakCameraUpdate()
 local function verify(c,x,y)
  if not c or not x then return false end
  local ray=c:ViewportPointToRay(x,y)
  local hit=W:Raycast(ray.Origin,ray.Direction*((point-ray.Origin).Magnitude+0.75),breakAimParams())
  return hit and hit.Instance==part and floorOwns(cell,hit.Instance) and hit.Normal:Dot(normal)>=0.8
 end
 local head=character:FindFirstChild('Head')
 local eye=head and head.Position or root.Position+Vector3.new(0,1.5,0)
 if (point-eye).Magnitude>7 then return nil end
 if cam then
  local screen,visible=cam:WorldToViewportPoint(point)
  if visible and screen.Z>0 then
   local x,y=floorSafeClick(cam,screen.X,screen.Y)
   if verify(cam,x,y) then return cam,x,y end
  end
 end
 cam=aimAt(point,part,normal)
 if cam then
  local x,y=floorSafeClick(cam)
  if verify(cam,x,y) then return cam,x,y end
 end
end
local function fastFloorPlace(t,cell,pos)
 local ok,why=ensure8(t);if not ok then return false,why end
 if cellAt(pos) then return true,'existing' end
 if not breakPadContact() then return false,'Apoio de construcao nao confirmado.' end
 local source=cellAt(cell.Position)
 if not source or source.owner~=cell.owner then return false,'Bloco de apoio mudou.' end
 local normal=(pos-cell.Position).Unit
 local face=cell.Position+normal*(BLOCK/2)
 local cam,x,y,part,point
 -- Prioriza a borda superior para manter a camera quase vertical.
 for _,dy in ipairs({BLOCK/2-0.05,BLOCK/2-0.12,BLOCK/2-0.18,0,0.5,-0.5,0.9,-0.9}) do
  local sample=face+Vector3.new(0,dy,0)
  local hit=W:Raycast(sample+normal*0.4,-normal*0.8,rayParams(true))
  if hit and floorOwns(source,hit.Instance) and floorPartSolid(hit.Instance) and hit.Normal:Dot(normal)>=0.8 then
   local c,px,py=fastFloorAim(source,hit.Position,hit.Instance,normal)
   if c then cam,x,y,part,point=c,px,py,hit.Instance,hit.Position;break end
  end
 end
 if not cam then return false,'Sem visada segura para a face lateral.' end
 if not pcall(function() vim:SendMouseMoveEvent(x,y,game) end) then return false,'Cursor indisponivel.' end
 -- Deixa a previa receber a mira por um frame; nao conta previa como bloco.
 Run.RenderStepped:Wait()
 if not valid(t) or equipped()~=tool or not breakPadContact() then return false,'Apoio, ferramenta ou operacao mudou.' end
 local live=cellAt(cell.Position)
 if not live or live.owner~=source.owner then return false,'Bloco de apoio mudou.' end
 local nx,ny=floorSafeClick(cam,x,y)
 if nx~=x or ny~=y then return false,'HUD ou interface na mira.' end
 local ray=cam:ViewportPointToRay(x,y)
 local hit=W:Raycast(ray.Origin,ray.Direction*((point-ray.Origin).Magnitude+0.75),breakAimParams())
 if not hit or hit.Instance~=part or not floorOwns(live,hit.Instance) or hit.Normal:Dot(normal)<0.8 then return false,'Face lateral nao confirmada.' end
 if cellAt(pos) then return true,'existing' end
 floorPending=pos;pressed={x=x,y=y}
 ok=pcall(function() vim:SendMouseButtonEvent(x,y,0,true,game,0) end)
 if not ok then releaseInput();return false,'Clique incerto; retome para conferir.' end
 local endAt=os.clock()+0.16
 repeat Run.Heartbeat:Wait() until not valid(t) or equipped()~=tool or not breakPadContact() or cellAt(pos) or os.clock()>=endAt
 releaseInput()
 if not valid(t) then return false,'Cancelado.' end
 if not breakPadContact() then return false,'Apoio perdido; colocacao pendente.' end
 if not confirmFloor(t,pos,7,true) then return false,'Bloco nao confirmado. Retome para conferir; sem clique duplicado.' end
 floorPending=nil;return true,'new'
end
local function floorWorker(t)
 -- Conserva a construcao terrestre anterior quando o apoio automatico esta OFF
 -- ou a plataforma de descida continua em uso.
 if not manualPadEnabled or (pad and pad.Parent) then return floorWorkerLegacy(t) end
 floorRunning=true;mode='floor';targetY=nil;padFollow=false;manualPadHeld=false
 if floorPending then
  if not confirmFloor(t,floorPending,7,true) then return 'Ultima colocacao ainda incerta; confira manualmente.' end
  floorPending=nil
 end
 local ok,why=ensure8(t);if not ok then return why end
 local a,b=cornerA,cornerB
 local minX,maxX=math.min(0,b.x),math.max(0,b.x)
 local minZ,maxZ=math.min(0,b.z),math.max(0,b.z)
 local function pos(x,z) return a+Vector3.new(x*BLOCK,0,z*BLOCK) end
 local function key(x,z) return x..':'..z end
 local function inside(x,z) return x>=minX and x<=maxX and z>=minZ and z<=maxZ end
 local offsets={{1,0},{-1,0},{0,1},{0,-1}}
 local total=(maxX-minX+1)*(maxZ-minZ+1)
 local reach,rootAt,basePadTop=makeAreaMover(t,a,b,'FAZER CHAO')
 local occupied,frontier,failed={},{},{}
 local count,new=0,0
 local function scan()
  occupied={};frontier={};count=0
  local scanned=0
  for x=minX,maxX do for z=minZ,maxZ do
   if not valid(t) then return false end
   local c=cellAt(pos(x,z));if c then occupied[key(x,z)]=c;count+=1 end
   scanned+=1;if scanned%32==0 then Run.Heartbeat:Wait() end
  end end
  return valid(t)
 end
 local function update(x,z)
  if not inside(x,z) then return end
  local k=key(x,z);frontier[k]=nil
  if occupied[k] then return end
  local sources={}
  for _,d in ipairs(offsets) do
   local sx,sz=x+d[1],z+d[2];local sk=key(sx,sz)
   if occupied[sk] then sources[#sources+1]={key=sk,cell=occupied[sk],x=sx,z=sz} end
  end
  if #sources>0 then frontier[k]={x=x,z=z,p=pos(x,z),sources=sources,k=k} end
 end
 local function rebuild()
  for x=minX,maxX do for z=minZ,maxZ do update(x,z) end end
 end
 local function add(x,z,c)
  local k=key(x,z);if not occupied[k] then count+=1 end
  occupied[k]=c;update(x,z)
  for _,d in ipairs(offsets) do update(x+d[1],z+d[2]) end
 end
 local function remove(x,z)
  local k=key(x,z);if occupied[k] then occupied[k]=nil;count-=1 end
  update(x,z);for _,d in ipairs(offsets) do update(x+d[1],z+d[2]) end
 end
 if not scan() then return 'Cancelado.' end
 if count==0 then return 'Nenhum bloco real na area A/B. Confira a selecao salva.' end
 rebuild()
 local rescanned=false
 local lastWhy=''
 while valid(t) do
  local best,dist
  for _,f in pairs(frontier) do
   for _,src in ipairs(f.sources) do
    local edgeKey=f.k..'/'..src.key
    if not failed[edgeKey] then
     local d=(rootAt(f.p,basePadTop)-root.Position).Magnitude
     if not best or d<dist or (d==dist and edgeKey<best.id) then best={f=f,src=src,id=edgeKey};dist=d end
    end
   end
  end
  if not best then
   if rescanned then
    if count==total then return 'Chao completo: '..total..' celulas. Apoio mantido.' end
    return string.format('CHAO: %d/%d | %s',count,total,lastWhy~='' and lastWhy or 'Sem fronteira acessivel.')
   end
   if not scan() then return 'Cancelado.' end
   rebuild();rescanned=true;continue
  end
  local f,src=best.f,best.src
  local existing=cellAt(f.p)
  if existing then add(f.x,f.z,existing);rescanned=false;continue end
  local live=cellAt(src.cell.Position)
  if not live then remove(src.x,src.z);continue end
  if live.owner~=src.cell.owner then add(src.x,src.z,live);continue end
  say(string.format('CHAO RAPIDO: %d/%d | novos %d',count,total,new))
  -- Posiciona sobre a celula vazia com apoio independente; se a visada
  -- nao funcionar tenta a celula solida vizinha, sem clicar duas vezes.
  local placed,reason,kind
  for _,stand in ipairs({f.p,live.Position}) do
   restoreCam()
   local reached,problem=reach({Position=stand})
   if not valid(t) then return 'Cancelado.' end
   if reached and breakPadContact() then
    placed,kind=fastFloorPlace(t,live,f.p);reason=kind
    restoreCam()
    if placed then break end
    if floorPending then return reason end
   else reason=problem or 'Apoio ou rota indisponivel.' end
   if not breakFootSafe(nil) then return reason or 'Apoio perdido.' end
  end
  if placed then
   local c=cellAt(f.p)
   if not c then return 'Bloco confirmado desapareceu; retome para conferir.' end
   add(f.x,f.z,c);if kind=='new' then new+=1 end
   failed={};rescanned=false;lastWhy=''
   -- Sem varredura integral ou espera fixa entre colocacoes.
  else failed[best.id]=true;lastWhy=reason or 'Sem acesso.' end
 end
 return 'Cancelado.'
end
connect(pickButton.Activated,function()
 if active or workerBusy or riseTarget then say('Pause antes de mudar o slot da picareta.');return end
 pickSlot=pickSlot%#pickKeys+1;pickName=nil
 pickButton.Text='PICARETA: SLOT '..pickSlot
 say('Picareta: slot '..pickSlot..saveSelectionPrefs())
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
 if i.KeyCode==Enum.KeyCode.C and manualPadHeld then
  manualPadHeld=false
  if manualPad and manualPad.Parent then say('Plataforma C parada na ultima posicao.') end
 end
end)
connect(me.CharacterAdded,function() freeze();removePad();removeManualPad();character=nil;hum=nil;root=nil;anchor=nil;pendingPlacement=nil;toolName=nil;pickName=nil;tool=nil;measuredOffset=nil;say('Respawn: teste cancelado. Inicie novamente no piso.') end)
-- Restaura apenas configuracoes; nenhuma automacao inicia sozinha.
do
 local function validData(d)
  return type(d)=='table' and d.schema==1 and d.scope==selectionPrefs.key
 end
 local function finite(v)
  return type(v)=='number' and v==v and math.abs(v)<1e8
 end
 local function integer(v,lo,hi)
  return finite(v) and v%1==0 and v>=lo and v<=hi
 end
 local d
 if type(env.KuroDepthSelectionPrefs)=='table' then
  local mem=env.KuroDepthSelectionPrefs[selectionPrefs.key]
  if validData(mem) then d=mem end
 end
 if not d and type(readfile)=='function' then
  local ok,decoded=pcall(function() return selectionPrefs.http:JSONDecode(readfile(selectionPrefs.file)) end)
  if ok and validData(decoded) then d=decoded end
 end
 if d then
  if integer(d.pickSlot,1,#pickKeys) then pickSlot=d.pickSlot end
  if integer(d.sizeIndex,1,#floorSizes) then floorSizeIndex=d.sizeIndex end
  local n=floorSizes[floorSizeIndex]
  pickButton.Text='PICARETA: SLOT '..pickSlot
  sizeButton.Text=n==0 and 'CHAO: A/B LIVRE' or ('CHAO: '..n..'x'..n..' BLOCOS')
  local a,b=d.a,d.b
  if type(a)=='table' and finite(a.x) and finite(a.y) and finite(a.z) and a.y+BLOCK/2>=safeY() then
   cornerA=Vector3.new(a.x,a.y,a.z)
   markVisual('A',cornerA+Vector3.new(0,BLOCK/2,0),Color3.fromRGB(70,255,140))
   if type(b)=='table' and integer(b.x,-FLOOR_CAP+1,FLOOR_CAP-1) and integer(b.z,-FLOOR_CAP+1,FLOOR_CAP-1)
    and math.abs(b.x)%2==0 and math.abs(b.z)%2==0
    and (math.abs(b.x)+1)*(math.abs(b.z)+1)<=FLOOR_CAP
    and (n==0 or (math.abs(b.x)+1==n and math.abs(b.z)+1==n)) then
    cornerB={x=b.x,z=b.z}
    markVisual('B',cornerA+Vector3.new(b.x*BLOCK,BLOCK/2,b.z*BLOCK),Color3.fromRGB(255,180,70))
   end
  end
  refreshSelection()
  say((cornerB and 'A/B restaurados. Confira a ilha antes de iniciar.' or cornerA and 'A restaurado. Marque B.' or 'Preferencias restauradas. Marque A e B.')..' | Picareta: '..pickSlot)
 end
end
refreshSelection()
updateStats()
