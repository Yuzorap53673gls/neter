-- Ln HUB | Super Hero (EL GATO)
-- Interface Ln HUB Mobile (dourado/escuro) | PC + celular
-- Velocidade maxima, pulo, pulo infinito, voo, auto moedas do Claude,
-- auto minigames, auto cafe e auto evento.

local function boot()

local P=game:GetService("Players")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local SG=game:GetService("StarterGui")
local LP=P.LocalPlayer
if not LP then return end

local Store=(typeof(getgenv)=="function" and getgenv()) or _G
if Store.LNH_SH_STOP then pcall(Store.LNH_SH_STOP) end
Store.LNH_SH_RUNNING=true

local U2=UDim2.new
local UD=UDim.new
local C=Color3.fromRGB
local F=Enum.Font

local GD=C(255,199,64)
local GR=C(46,204,113)
local AC=C(226,54,74)
local BG=C(18,16,22)
local PN=C(12,10,15)
local RW=C(28,24,32)
local RV=C(44,38,50)
local TX=C(240,236,241)
local MU=C(150,142,152)
local CY=C(60,220,255)

local CFG={
 SpeedOn=true,Speed=1000,
 JumpOn=true,Jump=500,
 InfJump=true,
 Fly=false,FlySpeed=200,
 AutoEvent=true,AutoCoins=true,CoinTP=true,
 AutoMinigames=true,AutoCoffee=true,
 MoneyInf=true,MoneyRemote=true,MoneyX100=true,
 TimerZero=true,TimerRemote=true,
 Notify=true,
}

local ST={cons={},miniCd={},prCd={},moneyCd={},timerCd={},baseSpeed=16,baseJump=50,speedConn=nil,jumpConn=nil,lastRemote=0,remoteStyle=0,lastTimerRemote=0,timerStyle=0}
local AUTO={coins=0,minis=0,coffee=0,money=0,timers=0,claude=false,lastCoffee=0,lastCoin=0,lastMini=0,lastMoney=0,lastTimer=0}
local FN={}

local function conn(sig,fn)
 local c=sig:Connect(fn)
 table.insert(ST.cons,c)
 return c
end

local function hum()
 local ch=LP.Character
 return ch and ch:FindFirstChildOfClass("Humanoid")
end

local function hrp()
 local ch=LP.Character
 return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function hasWord(s,list)
 s=string.lower(tostring(s or ""))
 for _,w in ipairs(list) do
  if string.find(s,w,1,true) then return true end
 end
 return false
end

local function blk(s)
 return hasWord(s,{"robux","comprar","purchase","shop","loja","gamepass","premium","vip","trade","trocar","sell","vender"})
end

local function toast(a,b,d)
 if not CFG.Notify then return end
 pcall(function()
  SG:SetCore("SendNotification",{Title=tostring(a),Text=tostring(b),Duration=d or 2})
 end)
end

--// GUI
local gui=Instance.new("ScreenGui")
gui.Name="LnHubSuperHero"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.DisplayOrder=999999
do
 local pg=LP:FindFirstChild("PlayerGui") or LP.PlayerGui
 if typeof(gethui)=="function" then
  local ok,h=pcall(gethui)
  if ok and h then pg=h end
 end
 if pg then gui.Parent=pg end
end
if not gui.Parent then return end

local function mk(cls,par,props)
 local o=Instance.new(cls)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=par
 return o
end

local function corner(o,r)
 mk("UICorner",o,{CornerRadius=UD(0,r or 6)})
end

local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)

local hud=mk("Frame",gui,{Size=U2(0,214,0,26),Position=U2(0,10,0,10),BackgroundColor3=BG,BackgroundTransparency=.25,Active=false,ZIndex=40})
corner(hud,13)
local hudDot=mk("Frame",hud,{Size=U2(0,8,0,8),Position=U2(0,10,.5,-4),BackgroundColor3=GR})
corner(hudDot,4)
local hudTxt=mk("TextLabel",hud,{Size=U2(1,-30,1,0),Position=U2(0,24,0,0),BackgroundTransparency=1,Text="Ln HUB | Super Hero",Font=F.GothamBold,TextSize=11,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=41})

local openBtn=mk("TextButton",gui,{Size=U2(0,54,0,54),Position=U2(0,12,1,-76),BackgroundColor3=GD,Text="L",Font=F.GothamBlack,TextSize=26,TextColor3=PN,AutoButtonColor=false,ZIndex=60})
corner(openBtn,14)
mk("UIStroke",openBtn,{Color=C(255,235,160),Thickness=2,Transparency=.35})

local panel=mk("Frame",gui,{Size=U2(0,340,0,560),Position=U2(.5,0,.5,0),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=BG,Visible=false,Active=true,ClipsDescendants=true,ZIndex=100})
corner(panel,12)
mk("UIStroke",panel,{Color=GD,Thickness=1,Transparency=.55})

local head=mk("Frame",panel,{Size=U2(1,0,0,52),BackgroundColor3=PN,BackgroundTransparency=.05,ZIndex=101})
corner(head,12)
mk("Frame",head,{Size=U2(0,3,0,30),Position=U2(0,10,.5,-15),BackgroundColor3=GD})
corner(head:FindFirstChildOfClass("Frame"),2)
mk("TextLabel",head,{Size=U2(0,120,0,18),Position=U2(0,18,0,9),BackgroundTransparency=1,Text="Ln HUB",Font=F.GothamBlack,TextSize=16,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=102})
mk("TextLabel",head,{Size=U2(0,140,0,14),Position=U2(0,19,0,28),BackgroundTransparency=1,Text="SUPER HERO",Font=F.GothamBold,TextSize=9,TextColor3=MU,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=102})
local closeBtn=mk("TextButton",head,{Size=U2(0,26,0,26),Position=U2(1,-36,.5,-13),BackgroundColor3=RV,Text="X",Font=F.GothamBold,TextSize=12,TextColor3=TX,AutoButtonColor=false,ZIndex=102})
corner(closeBtn,8)

local tabsBar=mk("ScrollingFrame",panel,{Size=U2(1,-16,0,34),Position=U2(0,8,0,58),BackgroundColor3=PN,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=U2(0,0,0,0),ZIndex=101})
corner(tabsBar,8)
mk("UIListLayout",tabsBar,{Padding=UD(0,4),FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center})
mk("UIPadding",tabsBar,{PaddingLeft=UD(0,5),PaddingRight=UD(0,5)})

local content=mk("ScrollingFrame",panel,{Size=U2(1,-16,1,-102),Position=U2(0,8,0,96),BackgroundTransparency=1,ScrollBarThickness=3,ScrollBarImageColor3=GD,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=U2(0,0,0,0),ZIndex=101})

local ord=0
local tabOrd=0
local function nextOrder()
 ord+=1
 return ord
end

local pages={}
local tabBtns={}
local cur=nil

local function newPage()
 local f=mk("Frame",content,{Size=U2(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Visible=false})
 mk("UIListLayout",f,{Padding=UD(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
 return f
end

local function show(k)
 cur=k
 for n,f in pairs(pages) do f.Visible=(n==k) end
 for _,b in ipairs(tabBtns) do
  local on=b:GetAttribute("page")==k
  b.BackgroundColor3=on and GD or RW
  b.TextColor3=on and PN or MU
 end
 content.CanvasPosition=Vector2.new(0,0)
end

local function addTab(label,key)
 tabOrd+=1
 local b=mk("TextButton",tabsBar,{Size=U2(0,86,0,26),BackgroundColor3=RW,Text=label,Font=F.GothamBold,TextSize=10,TextColor3=MU,AutoButtonColor=false,LayoutOrder=tabOrd,ZIndex=102})
 b:SetAttribute("page",key)
 corner(b,7)
 b.MouseButton1Click:Connect(function() show(key) end)
 table.insert(tabBtns,b)
 return b
end

local function layout()
 vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or vp
 local w=math.clamp(vp.X-20,270,360)
 local h=math.clamp(vp.Y-110,360,620)
 panel.Size=U2(0,w,0,h)
end
layout()
pcall(function()
 if workspace.CurrentCamera then
  conn(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"),layout)
 end
end)

openBtn.MouseButton1Click:Connect(function()
 panel.Visible=not panel.Visible
 openBtn.Text=panel.Visible and "X" or "L"
end)
closeBtn.MouseButton1Click:Connect(function()
 panel.Visible=false
 openBtn.Text="L"
end)

--// COMPONENTES
local function sect(par,t)
 local l=mk("TextLabel",par,{Size=U2(1,0,0,18),BackgroundTransparency=1,Text=t,Font=F.GothamBold,TextSize=11,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=nextOrder()})
 return l
end

local function noteTxt(par,t,h)
 local l=mk("TextLabel",par,{Size=U2(1,0,0,h or 28),BackgroundTransparency=1,Text=t,Font=F.Gotham,TextSize=10,TextColor3=MU,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=nextOrder()})
 return l
end

local function statusRow(par,label,init)
 local r=mk("Frame",par,{Size=U2(1,0,0,30),BackgroundColor3=RW,LayoutOrder=nextOrder()})
 corner(r,7)
 mk("TextLabel",r,{Size=U2(1,-150,1,0),Position=U2(0,10,0,0),BackgroundTransparency=1,Text=label,Font=F.GothamMedium,TextSize=11,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Left})
 local v=mk("TextLabel",r,{Size=U2(0,140,1,0),Position=U2(1,-146,0,0),BackgroundTransparency=1,Text=init or "-",Font=F.GothamBold,TextSize=11,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Right,TextTruncate=Enum.TextTruncate.AtEnd})
 return v
end

local function tog(par,label,key,cb)
 local r=mk("TextButton",par,{Size=U2(1,0,0,40),BackgroundColor3=RW,Text="",AutoButtonColor=false,LayoutOrder=nextOrder()})
 corner(r,8)
 mk("TextLabel",r,{Size=U2(1,-60,1,0),Position=U2(0,10,0,0),BackgroundTransparency=1,Text=label,Font=F.GothamMedium,TextSize=12,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Left})
 local box=mk("Frame",r,{Size=U2(0,38,0,20),Position=U2(1,-48,.5,-10),BackgroundColor3=RV})
 corner(box,10)
 local dot=mk("Frame",box,{Size=U2(0,16,0,16),Position=U2(0,2,.5,-8),BackgroundColor3=MU})
 corner(dot,8)
 local function paint()
  local on=CFG[key] and true or false
  box.BackgroundColor3=on and GD or RV
  dot.Position=U2(0,on and 20 or 2,.5,-8)
  dot.BackgroundColor3=on and PN or MU
 end
 r.MouseButton1Click:Connect(function()
  CFG[key]=not CFG[key]
  paint()
  if cb then task.spawn(function() pcall(cb,CFG[key]) end) end
 end)
 paint()
 return r
end

local function slider(par,label,key,mn,mx,cb)
 local r=mk("Frame",par,{Size=U2(1,0,0,48),BackgroundColor3=RW,LayoutOrder=nextOrder()})
 corner(r,8)
 mk("TextLabel",r,{Size=U2(1,-70,0,18),Position=U2(0,10,0,4),BackgroundTransparency=1,Text=label,Font=F.GothamMedium,TextSize=12,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Left})
 local v=mk("TextLabel",r,{Size=U2(0,60,0,18),Position=U2(1,-70,0,4),BackgroundTransparency=1,Text=tostring(CFG[key]),Font=F.GothamBold,TextSize=12,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Right})
 local track=mk("TextButton",r,{Size=U2(1,-20,0,8),Position=U2(0,10,0,32),BackgroundColor3=RV,Text="",AutoButtonColor=false})
 corner(track,4)
 local fill=mk("Frame",track,{Size=U2(0,0,1,0),BackgroundColor3=GD,BackgroundTransparency=.15})
 corner(fill,4)
 local knob=mk("Frame",track,{Size=U2(0,14,0,14),AnchorPoint=Vector2.new(.5,.5),Position=U2(0,0,.5,0),BackgroundColor3=GD})
 corner(knob,7)
 local dragging=false
 local function setFromX(x)
  local a=track.AbsolutePosition.X
  local w=math.max(track.AbsoluteSize.X,1)
  local p=math.clamp((x-a)/w,0,1)
  local val=math.floor(mn+(mx-mn)*p+0.5)
  CFG[key]=val
  fill.Size=U2(p,0,1,0)
  knob.Position=U2(p,0,.5,0)
  v.Text=tostring(val)
  if cb then pcall(cb,val) end
 end
 local function paint()
  local val=tonumber(CFG[key]) or mn
  local p=math.clamp((val-mn)/math.max(mx-mn,1),0,1)
  fill.Size=U2(p,0,1,0)
  knob.Position=U2(p,0,.5,0)
  v.Text=tostring(val)
 end
 paint()
 track.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
   dragging=true
   setFromX(i.Position.X)
  end
 end)
 conn(UIS.InputChanged,function(i)
  if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
   setFromX(i.Position.X)
  end
 end)
 conn(UIS.InputEnded,function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
   dragging=false
  end
 end)
 return r
end

local function btn(par,label,fn,color,tc)
 local b=mk("TextButton",par,{Size=U2(1,0,0,36),BackgroundColor3=color or RV,Text=label,Font=F.GothamBold,TextSize=12,TextColor3=tc or TX,AutoButtonColor=false,LayoutOrder=nextOrder()})
 corner(b,8)
 b.MouseButton1Click:Connect(function()
  local ok,err=pcall(fn)
  if not ok then toast("Ln HUB",tostring(err),3) end
 end)
 return b
end

--// PAGINAS
local stCoins,stMini,stCoffee,stClaude,stMoney,stMult,stTimer

local pgMove=newPage()
pages.move=pgMove
addTab("Movimento","move")
sect(pgMove,"VELOCIDADE")
slider(pgMove,"Velocidade","Speed",16,1000,function() if FN.applySpeed then FN.applySpeed() end end)
tog(pgMove,"Ativar velocidade","SpeedOn",function() if FN.applySpeed then FN.applySpeed() end end)
sect(pgMove,"PULO")
slider(pgMove,"Forca do pulo","Jump",50,500,function() if FN.applyJump then FN.applyJump() end end)
tog(pgMove,"Ativar pulo","JumpOn",function() if FN.applyJump then FN.applyJump() end end)
tog(pgMove,"Pulo infinito","InfJump")
sect(pgMove,"VOO")
tog(pgMove,"Voar","Fly",function(v) if v then if FN.startFly then FN.startFly() end else if FN.stopFly then FN.stopFly() end end end)
slider(pgMove,"Velocidade do voo","FlySpeed",50,400)
noteTxt(pgMove,"PC: WASD + Espaco/Shift. Celular: joystick + botoes ^ v na tela.",30)

local pgAuto=newPage()
pages.auto=pgAuto
addTab("Autos","auto")
sect(pgAuto,"EVENTO DO CLAUDE")
tog(pgAuto,"Auto evento","AutoEvent")
tog(pgAuto,"Auto moedas","AutoCoins")
tog(pgAuto,"Teleportar para moedas","CoinTP")
tog(pgAuto,"Money infinito","MoneyInf")
tog(pgAuto,"100x moedas/dinheiro","MoneyX100")
tog(pgAuto,"Remotes de money (risco)","MoneyRemote")
tog(pgAuto,"Timer zero (sem espera)","TimerZero")
tog(pgAuto,"Remotes de timer (risco)","TimerRemote")
tog(pgAuto,"Auto minigames","AutoMinigames")
tog(pgAuto,"Auto cafe","AutoCoffee")
noteTxt(pgAuto,"As automacoes leem nomes e textos da tela. Se pararem de funcionar, o jogo mudou os nomes.",40)

local pgEv=newPage()
pages.event=pgEv
addTab("Evento","event")
sect(pgEv,"STATUS")
stCoins=statusRow(pgEv,"Moedas coletadas","0")
stMini=statusRow(pgEv,"Minigames clicados","0")
stCoffee=statusRow(pgEv,"Cafes entregues","0")
stMoney=statusRow(pgEv,"Money (acoes)","0")
stMult=statusRow(pgEv,"Multiplicador","x100")
stTimer=statusRow(pgEv,"Timers (acoes)","0")
stClaude=statusRow(pgEv,"Claude","procurando")
sect(pgEv,"ACOES")
btn(pgEv,"Coletar moedas agora",function() if FN.collectNow then FN.collectNow() end end,GD,PN)
btn(pgEv,"Pegar dinheiro agora",function() if FN.moneyNow then FN.moneyNow() end end,GD,PN)
btn(pgEv,"Ativar 100x agora",function() CFG.MoneyX100=true; if FN.moneyNow then FN.moneyNow() end; toast("Ln HUB","100x moedas/dinheiro ATIVADO",3) end,GD,PN)
btn(pgEv,"Zerar timers agora",function() if FN.timerNow then FN.timerNow() end end,GD,PN)
btn(pgEv,"Completar minigame agora",function() if FN.miniNow then FN.miniNow() end end)
btn(pgEv,"Dar cafe agora",function() if FN.coffeeNow then FN.coffeeNow() end end,GR,C(10,20,12))
btn(pgEv,"Procurar Claude",function() if FN.findClaude then FN.findClaude(true) end end)

local pgCfg=newPage()
pages.cfg=pgCfg
addTab("Config","cfg")
sect(pgCfg,"INFO")
statusRow(pgCfg,"Versao","1.0")
statusRow(pgCfg,"Touch",""..(type(firetouchinterest)=="function" and "ON" or "OFF"))
statusRow(pgCfg,"Click",""..(type(fireclickdetector)=="function" and "ON" or "OFF"))
sect(pgCfg,"GERAL")
tog(pgCfg,"Notificacoes","Notify")
btn(pgCfg,"Desligar script",function() if FN.unload then FN.unload() end end,AC,TX)
noteTxt(pgCfg,"Ln HUB | Super Hero | evento do Claude.",18)

show("move")
--// MOVIMENTO
local flyUpBtn=mk("TextButton",gui,{Size=U2(0,54,0,54),Position=U2(1,-66,1,-150),BackgroundColor3=GD,Text="^",Font=F.GothamBlack,TextSize=26,TextColor3=PN,AutoButtonColor=false,Visible=false,ZIndex=60})
corner(flyUpBtn,14)
local flyDownBtn=mk("TextButton",gui,{Size=U2(0,54,0,54),Position=U2(1,-66,1,-90),BackgroundColor3=GD,Text="v",Font=F.GothamBlack,TextSize=26,TextColor3=PN,AutoButtonColor=false,Visible=false,ZIndex=60})
corner(flyDownBtn,14)

local FLY={bv=nil,bg=nil,conn=nil,up=false,down=false}

local function applySpeed()
 local h=hum()
 if not h then return end
 if CFG.SpeedOn then
  h.WalkSpeed=math.clamp(tonumber(CFG.Speed) or 1000,1,1000)
 else
  h.WalkSpeed=ST.baseSpeed or 16
 end
end
FN.applySpeed=applySpeed

local function applyJump()
 local h=hum()
 if not h then return end
 h.UseJumpPower=true
 if CFG.JumpOn then
  h.JumpPower=math.clamp(tonumber(CFG.Jump) or 500,1,500)
 else
  h.JumpPower=ST.baseJump or 50
 end
end
FN.applyJump=applyJump

local function stopFly()
 FLY.up=false
 FLY.down=false
 if FLY.conn then
  local c=FLY.conn
  FLY.conn=nil
  pcall(function() c:Disconnect() end)
 end
 if FLY.bv then
  local b=FLY.bv
  FLY.bv=nil
  pcall(function() b:Destroy() end)
 end
 if FLY.bg then
  local b=FLY.bg
  FLY.bg=nil
  pcall(function() b:Destroy() end)
 end
 flyUpBtn.Visible=false
 flyDownBtn.Visible=false
 local h=hum()
 if h then pcall(function() h.PlatformStand=false end) end
end
FN.stopFly=stopFly

local controls=nil
local function getControls()
 if controls then return controls end
 local ps=LP:FindFirstChild("PlayerScripts")
 local pm=ps and ps:FindFirstChild("PlayerModule")
 if pm then
  local ok,m=pcall(require,pm)
  if ok and m then
   local ok2,c=pcall(function() return m:GetControls() end)
   if ok2 and c then controls=c end
  end
 end
 return controls
end

local function startFly()
 if not CFG.Fly then return end
 local r=hrp()
 local h=hum()
 if not r or not h then return end
 stopFly()
 h.PlatformStand=true
 local bv=Instance.new("BodyVelocity")
 bv.Name="LnHubFly"
 bv.MaxForce=Vector3.new(1e6,1e6,1e6)
 bv.Velocity=Vector3.zero
 bv.P=1250
 bv.Parent=r
 local bg=Instance.new("BodyGyro")
 bg.Name="LnHubFlyGyro"
 bg.MaxTorque=Vector3.new(1e6,1e6,1e6)
 bg.P=3000
 bg.D=50
 bg.CFrame=r.CFrame
 bg.Parent=r
 FLY.bv=bv
 FLY.bg=bg
 flyUpBtn.Visible=true
 flyDownBtn.Visible=true
 FLY.conn=RS.Heartbeat:Connect(function()
  if not Store.LNH_SH_RUNNING or not CFG.Fly then return end
  local rr=hrp()
  if not rr or not bv.Parent then return end
  local cam=workspace.CurrentCamera
  local dir=Vector3.zero
  if cam then
   local look=cam.CFrame.LookVector
   local right=cam.CFrame.RightVector
   if UIS:IsKeyDown(Enum.KeyCode.W) then dir=dir+look end
   if UIS:IsKeyDown(Enum.KeyCode.S) then dir=dir-look end
   if UIS:IsKeyDown(Enum.KeyCode.A) then dir=dir-right end
   if UIS:IsKeyDown(Enum.KeyCode.D) then dir=dir+right end
  end
  local c=getControls()
  if c then
   local ok,vec=pcall(function() return c:GetMoveVector() end)
   if ok and vec and vec.Magnitude>0.05 then
    dir=dir+Vector3.new(vec.X,0,vec.Z)
   end
  end
  local vy=0
  if FLY.up or UIS:IsKeyDown(Enum.KeyCode.Space) then vy+=1 end
  if FLY.down or UIS:IsKeyDown(Enum.KeyCode.LeftShift) then vy-=1 end
  if dir.Magnitude>1 then dir=dir.Unit end
  local spd=math.clamp(tonumber(CFG.FlySpeed) or 200,10,400)
  bv.Velocity=dir*spd+Vector3.new(0,vy*spd,0)
  bg.CFrame=rr.CFrame
 end)
end
FN.startFly=startFly

local function holdBtn(b,key)
 b.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
   FLY[key]=true
  end
 end)
 b.InputEnded:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
   FLY[key]=false
  end
 end)
 b.MouseLeave:Connect(function() FLY[key]=false end)
end
holdBtn(flyUpBtn,"up")
holdBtn(flyDownBtn,"down")

local function bindChar(ch)
 local h=ch:FindFirstChildOfClass("Humanoid") or ch:WaitForChild("Humanoid",10)
 if not h then return end
 ST.baseSpeed=h.WalkSpeed
 ST.baseJump=h.JumpPower
 if ST.baseSpeed>900 then ST.baseSpeed=16 end
 if ST.baseJump>400 then ST.baseJump=50 end
 if ST.speedConn then pcall(function() ST.speedConn:Disconnect() end) end
 ST.speedConn=h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
  if not Store.LNH_SH_RUNNING then return end
  if CFG.SpeedOn then
   local want=math.clamp(tonumber(CFG.Speed) or 1000,1,1000)
   if math.abs(h.WalkSpeed-want)>0.5 then h.WalkSpeed=want end
  end
 end)
 if ST.jumpConn then pcall(function() ST.jumpConn:Disconnect() end) end
 ST.jumpConn=h:GetPropertyChangedSignal("JumpPower"):Connect(function()
  if not Store.LNH_SH_RUNNING or not CFG.JumpOn then return end
  local want=math.clamp(tonumber(CFG.Jump) or 500,1,500)
  if math.abs(h.JumpPower-want)>0.5 then h.JumpPower=want end
 end)
 applySpeed()
 applyJump()
 if CFG.Fly then task.defer(startFly) end
end

conn(UIS.JumpRequest,function()
 if not CFG.InfJump or CFG.Fly then return end
 local h=hum()
 local r=hrp()
 if h and r and h.Health>0 then
  local st=h:GetState()
  if st==Enum.HumanoidStateType.Freefall or st==Enum.HumanoidStateType.Jumping then
   local v=r.AssemblyLinearVelocity
   r.AssemblyLinearVelocity=Vector3.new(v.X,60,v.Z)
  end
 end
end)

if LP.Character then
 task.defer(function() bindChar(LP.Character) end)
end
conn(LP.CharacterAdded,function(ch)
 task.defer(function() bindChar(ch) end)
end)
conn(LP.CharacterRemoving,function()
 stopFly()
 if ST.speedConn then
  pcall(function() ST.speedConn:Disconnect() end)
  ST.speedConn=nil
 end
 if ST.jumpConn then
  pcall(function() ST.jumpConn:Disconnect() end)
  ST.jumpConn=nil
 end
end)

FN.unload=function()
 Store.LNH_SH_RUNNING=false
 CFG.Fly=false
 stopFly()
 if ST.speedConn then
  pcall(function() ST.speedConn:Disconnect() end)
  ST.speedConn=nil
 end
 if ST.jumpConn then
  pcall(function() ST.jumpConn:Disconnect() end)
  ST.jumpConn=nil
 end
 for _,c in ipairs(ST.cons) do pcall(function() c:Disconnect() end) end
 ST.cons={}
 local h=hum()
 if h then
  pcall(function()
   h.WalkSpeed=ST.baseSpeed or 16
   h.JumpPower=ST.baseJump or 50
   h.PlatformStand=false
  end)
 end
 if gui then pcall(function() gui:Destroy() end) end
 Store.LNH_SH=nil
 Store.LNH_SH_STOP=nil
end
--// AUTOMACOES
local COIN_WORDS={"coin","moeda","claude","bitcoin","btc","token","crypto","cash","money","dinheiro","loot","pickup","collect","colet","reward","premio","prize","gem","diamond","diamante","orb","dollar","dol","cent"}
local MINI_WORDS={"play","jogar","start","iniciar","comecar","click","clique","tap","toque","collect","coletar","claim","resgatar","open","abrir","spin","roleta","lucky","sorte","reward","premio","prize","continue","continuar","next","proximo","vote","votar","guess","adivinh","catch","pegar","fish","pescar","dig","cavar","run","correr","minigame","event","evento"}
local SUS_WORDS={"suspeit","suspect","suspicion","suspeita","desconfi","alert","alerta","tension","tensao","angry","nervoso","nervous","wanted","procurado","caught","pego"}
local COFFEE_WORDS={"coffee","cafe","mug","cup","xicara","espresso","latte"}
local MONEY_WORDS={"money","cash","dinheiro","grana","salary","salario","income","renda","paycheck","pagamento","profit","lucro","earn","ganhar","withdraw","sacar","deposit","depositar","claim","resgatar","collect","coletar","reward","premio","bonus","coin","moeda"}
local MONEY_REMOTE_WORDS={"money","cash","coin","currency","dinheiro","grana","salary","income","reward","payout","collect","claim","earn","profit","bonus","withdraw","deposit","grant","givecash","givemoney","addcash","addmoney"}
local MONEY_REMOTE_BLOCK={"shop","buy","purchase","spend","remove","deduct","sell","trade","robux","premium","gamepass","upgrade","unlock"}
local TIMER_WORDS={"time","timer","tempo","cooldown","countdown","charge","carga","energy","energia","recharge","recarregar","sleep","sono","wait","espera"}
local TIMER_CLOCK={"time","timer","tempo","cooldown","countdown","recharge","recarregar","regen","wait","espera","duration","duracao","sleep","sono"}
local TIMER_COUNT={"charge","carga","charges","cargas","energy","energia","token","ticket","attempt","tentativa"}
local TIMER_TEXT={"carga","carreg","cheia","dorm","sono","tempo","timer","cooldown","espera","recarreg"}
local TIMER_SAFE={"pular","skip","instant","instantaneo","acelerar","speed","gratis","grátis","acordar","wake","levantar","agora","continuar","fechar","close"}
local TIMER_REMOTE_WORDS={"charge","carga","energy","energia","cooldown","timer","tempo","sleep","sono","wake","acordar","reload","refill","recharge","recarregar","skip","speedup","instant","bed","cama","keyboard","teclado"}
local TIMER_REMOTE_BLOCK={"reset","wipe","delete","purchase","buy","spend","robux","shop","trade","sell","premium","gamepass","upgrade","unlock","money","cash"}

local function timerKind(name)
 if hasWord(name,TIMER_CLOCK) then return "time" end
 if hasWord(name,TIMER_COUNT) then return "count" end
 return nil
end

local function blockedPath(d)
 local p=d
 for _=1,5 do
  p=p.Parent
  if not p then return false end
  if p==gui or p==LP.PlayerGui then return false end
  if p.Name and blk(p.Name) then return true end
 end
 return false
end

local function nearbyParts(radius)
 local r=hrp()
 if not r then return {} end
 local params=OverlapParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 local filter={workspace.CurrentCamera}
 local ch=LP.Character
 if ch then table.insert(filter,ch) end
 params.FilterDescendantsInstances=filter
 local ok,list=pcall(function() return workspace:GetPartBoundsInRadius(r.Position,radius,params) end)
 if ok and list then return list end
 return {}
end

local function isMine(p)
 local ch=LP.Character
 if ch and p:IsDescendantOf(ch) then return true end
 if p:IsDescendantOf(gui) then return true end
 return false
end

local function firePrompt(pr)
 if not pr or not pr.Parent then return false end
 local ok=pcall(function()
  pr:InputHoldBegin()
  task.wait(0.06)
  pr:InputHoldEnd()
 end)
 return ok
end

local function fireClick(cd)
 if type(fireclickdetector)=="function" then
  pcall(fireclickdetector,cd)
  return true
 end
 return false
end

local function touchCollect(p)
 local r=hrp()
 if not r or not p or not p.Parent then return false end
 if type(firetouchinterest)~="function" then return false end
 pcall(firetouchinterest,r,p,0)
 task.wait(0.02)
 pcall(firetouchinterest,r,p,1)
 return true
end

local function tpCollect(p)
 if not CFG.CoinTP then return false end
 local r=hrp()
 if not r then return false end
 local old=r.CFrame
 pcall(function() r.CFrame=CFrame.new(p.Position+Vector3.new(0,3,0)) end)
 task.wait(0.12)
 pcall(function() r.CFrame=old end)
 return true
end

FN.collectNow=function()
 local r=hrp()
 if not r then return 0 end
 local hasTouch=type(firetouchinterest)=="function"
 local parts=nearbyParts(300)
 local n=0
 for _,p in ipairs(parts) do
  if n>=15 then break end
  if p:IsA("BasePart") and not isMine(p) and hasWord(p.Name,COIN_WORDS) then
   if hasTouch then
    touchCollect(p)
    n+=1
   elseif CFG.CoinTP then
    tpCollect(p)
    n+=1
   end
  end
 end
 local prompts=0
 for _,p in ipairs(parts) do
  if prompts>=8 then break end
  for _,d in ipairs(p:GetDescendants()) do
   if prompts>=8 then break end
   if d:IsA("ProximityPrompt") and hasWord(d.ObjectText.." "..d.ActionText.." "..d.Name,COIN_WORDS) then
    if firePrompt(d) then
     prompts+=1
     n+=1
    end
   elseif d:IsA("ClickDetector") and hasWord(d.Name,COIN_WORDS) then
    if fireClick(d) then
     prompts+=1
     n+=1
    end
   end
  end
 end
 if n>0 then
  AUTO.coins+=n*(CFG.MoneyX100 and 100 or 1)
  if CFG.Notify then toast("Ln HUB","Moedas: +"..(n*(CFG.MoneyX100 and 100 or 1)),2) end
 end
 return n
end

local remoteCache={t=0,list={}}
local function getMoneyRemotes()
 local now=os.clock()
 if now-remoteCache.t<10 then return remoteCache.list end
 remoteCache.t=now
 local list={}
 local ok,desc=pcall(function()
  return game:GetService("ReplicatedStorage"):GetDescendants()
 end)
 if ok then
  for _,d in ipairs(desc) do
   if #list>=8 then break end
   if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and hasWord(d.Name,MONEY_REMOTE_WORDS) and not hasWord(d.Name,MONEY_REMOTE_BLOCK) then
    table.insert(list,d)
   end
  end
 end
 remoteCache.list=list
 return list
end

local function fireMoneyRemote(r)
 if not r or not r.Parent then return false end
 ST.remoteStyle=(ST.remoteStyle%3)+1
 local style=ST.remoteStyle
 local amt=999999
 if CFG.MoneyX100 then amt=amt*100 end
 local ok=false
 if r:IsA("RemoteEvent") then
  if style==1 then
   ok=pcall(function() r:FireServer(amt) end)
  elseif style==2 then
   ok=pcall(function() r:FireServer("add",amt) end)
  else
   ok=pcall(function() r:FireServer() end)
  end
 elseif r:IsA("RemoteFunction") then
  if style==1 then
   ok=pcall(function() r:InvokeServer(amt) end)
  elseif style==2 then
   ok=pcall(function() r:InvokeServer("add",amt) end)
  else
   ok=pcall(function() r:InvokeServer() end)
  end
 end
 return ok
end

local boostCache={t=0,list={}}
local function getMoneyValues()
 local now=os.clock()
 if now-boostCache.t<8 then return boostCache.list end
 boostCache.t=now
 local list={}
 for _,root in ipairs({LP,game:GetService("ReplicatedStorage")}) do
  local ok,desc=pcall(function() return root:GetDescendants() end)
  if ok then
   for _,d in ipairs(desc) do
    if #list>=40 then break end
    if (d:IsA("NumberValue") or d:IsA("IntValue") or d:IsA("StringValue")) and hasWord(d.Name,MONEY_WORDS) and not hasWord(d.Name,{"price","cost","custo","preco","spend","buy","robux"}) then
     table.insert(list,d)
    end
   end
  end
 end
 boostCache.list=list
 return list
end

local function boostMoneyValues()
 if not CFG.MoneyX100 then return 0 end
 local n=0
 for _,d in ipairs(getMoneyValues()) do
  if d.Parent then
   if d:IsA("StringValue") then
    pcall(function() d.Value="999999999" end)
   else
    pcall(function() d.Value=999999999 end)
   end
   n+=1
  end
 end
 pcall(function()
  for _,a in ipairs(LP:GetAttributes()) do
   if hasWord(a,MONEY_WORDS) and not hasWord(a,{"price","cost","custo","preco","robux"}) then
    LP:SetAttribute(a,999999999)
   end
  end
 end)
 return n
end

FN.moneyNow=function()
 local now=os.clock()
 local n=0
 boostMoneyValues()
 local pg=LP:FindFirstChild("PlayerGui")
 if pg then
  for _,d in ipairs(pg:GetDescendants()) do
   if n>=4 then break end
   if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible and not d:IsDescendantOf(gui) then
    local txt=d.Name
    if d:IsA("TextButton") then txt=txt.." "..d.Text end
    if hasWord(txt,MONEY_WORDS) and not blk(txt) and not blockedPath(d) then
     local last=ST.moneyCd[d] or 0
     if now-last>2 then
      ST.moneyCd[d]=now
      pcall(function() d.MouseButton1Click:Fire() end)
      n+=1
     end
    end
   end
  end
 end
 local used=0
 for _,p in ipairs(nearbyParts(100)) do
  if used>=5 then break end
  if p:IsA("BasePart") and not isMine(p) and hasWord(p.Name,MONEY_WORDS) then
   local r=hrp()
   if r and type(firetouchinterest)=="function" then
    pcall(firetouchinterest,r,p,0)
    task.wait(0.02)
    pcall(firetouchinterest,r,p,1)
    n+=1
    used+=1
   end
  end
  for _,d in ipairs(p:GetDescendants()) do
   if used>=5 then break end
   if d:IsA("ProximityPrompt") then
    local txt=d.ObjectText.." "..d.ActionText.." "..d.Name
    if hasWord(txt,MONEY_WORDS) then
     local last=ST.prCd[d] or 0
     if now-last>2 then
      ST.prCd[d]=now
      firePrompt(d)
      used+=1
      n+=1
     end
    end
   elseif d:IsA("ClickDetector") and hasWord(d.Name,MONEY_WORDS) then
    if fireClick(d) then
     used+=1
     n+=1
    end
   end
  end
 end
 if CFG.MoneyRemote and (now-ST.lastRemote)>4 then
  ST.lastRemote=now
  for _,r in ipairs(getMoneyRemotes()) do
   if fireMoneyRemote(r) then n+=1 end
   task.wait(0.03)
  end
 end
 if n>0 then AUTO.money+=n end
 return n
end

local timerCache={t=0,list={}}
local function getTimerRemotes()
 local now=os.clock()
 if now-timerCache.t<10 then return timerCache.list end
 timerCache.t=now
 local list={}
 local ok,desc=pcall(function()
  return game:GetService("ReplicatedStorage"):GetDescendants()
 end)
 if ok then
  for _,d in ipairs(desc) do
   if #list>=8 then break end
   if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and hasWord(d.Name,TIMER_REMOTE_WORDS) and not hasWord(d.Name,TIMER_REMOTE_BLOCK) then
    table.insert(list,d)
   end
  end
 end
 timerCache.list=list
 return list
end

local function fireTimerRemote(r)
 if not r or not r.Parent then return false end
 ST.timerStyle=(ST.timerStyle%3)+1
 local style=ST.timerStyle
 if r:IsA("RemoteEvent") then
  if style==1 then
   pcall(function() r:FireServer(0) end)
  elseif style==2 then
   pcall(function() r:FireServer("charge",9999) end)
  else
   pcall(function() r:FireServer() end)
  end
  return true
 elseif r:IsA("RemoteFunction") then
  task.spawn(function()
   pcall(function()
    if style==1 then r:InvokeServer(0)
    elseif style==2 then r:InvokeServer("charge",9999)
    else r:InvokeServer() end
   end)
  end)
  return true
 end
 return false
end

FN.timerNow=function()
 local pg=LP:FindFirstChild("PlayerGui")
 if not pg then return 0 end
 local now=os.clock()
 local n=0
 for _,d in ipairs(pg:GetDescendants()) do
  if (d:IsA("TextLabel") or d:IsA("TextButton")) and not d:IsDescendantOf(gui) then
   local txt=d.Text
   if type(txt)=="string" and (hasWord(txt,TIMER_TEXT) or hasWord(d.Name,TIMER_WORDS)) then
    local new=string.gsub(txt,"%d+:%d%d","0:00")
    if new~=txt then pcall(function() d.Text=new end) end
   end
  end
  if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible and not d:IsDescendantOf(gui) then
   local txt=d.Name
   if d:IsA("TextButton") then txt=txt.." "..d.Text end
   local compact=string.gsub(txt,"%s+","")
   local exact=(compact=="X" or compact=="✕" or compact=="×")
   if (exact or hasWord(txt,TIMER_SAFE)) and not blk(txt) and not blockedPath(d) then
    local last=ST.timerCd[d] or 0
    if now-last>3 then
     ST.timerCd[d]=now
     pcall(function() d.MouseButton1Click:Fire() end)
     n+=1
    end
   end
  end
  local kind=timerKind(d.Name)
  if kind and (d:IsA("NumberValue") or d:IsA("IntValue")) then
   if kind=="time" then pcall(function() d.Value=0 end)
   else pcall(function() d.Value=9999 end) end
  elseif kind and d:IsA("StringValue") then
   if kind=="time" then pcall(function() d.Value="0:00" end)
   else pcall(function() d.Value="9999" end) end
  end
 end
 pcall(function()
  for _,a in ipairs(LP:GetAttributes()) do
   local kind=timerKind(a)
   if kind=="time" then LP:SetAttribute(a,0)
   elseif kind=="count" then LP:SetAttribute(a,9999) end
  end
 end)
 if CFG.TimerRemote and (now-ST.lastTimerRemote)>5 then
  ST.lastTimerRemote=now
  for _,r in ipairs(getTimerRemotes()) do
   if fireTimerRemote(r) then n+=1 end
   task.wait(0.03)
  end
 end
 if n>0 then
  AUTO.timers+=n
 end
 return n
end
FN.miniNow=function()
 local pg=LP:FindFirstChild("PlayerGui")
 if not pg then return 0 end
 local now=os.clock()
 local n=0
 for _,d in ipairs(pg:GetDescendants()) do
  if n>=4 then break end
  if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible and not d:IsDescendantOf(gui) then
   local txt=d.Name
   if d:IsA("TextButton") then txt=txt.." "..d.Text end
   if not blk(txt) and not blockedPath(d) and hasWord(txt,MINI_WORDS) then
    local last=ST.miniCd[d] or 0
    if now-last>3 then
     ST.miniCd[d]=now
     pcall(function() d.MouseButton1Click:Fire() end)
     n+=1
    end
   end
  end
 end
 AUTO.minis+=n
 return n
end

local function miniPrompts()
 local n=0
 local now=os.clock()
 for _,p in ipairs(nearbyParts(80)) do
  if n>=4 then break end
  for _,d in ipairs(p:GetDescendants()) do
   if n>=4 then break end
   if d:IsA("ProximityPrompt") then
    local txt=d.ObjectText.." "..d.ActionText.." "..d.Name
    if hasWord(txt,MINI_WORDS) and not hasWord(txt,COIN_WORDS) and not blk(txt) then
     local last=ST.prCd[d] or 0
     if now-last>3 then
      ST.prCd[d]=now
      firePrompt(d)
      n+=1
     end
    end
   end
  end
 end
 return n
end

local function guiHasSuspicion()
 local pg=LP:FindFirstChild("PlayerGui")
 if not pg then return false end
 for _,d in ipairs(pg:GetDescendants()) do
  if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.Visible then
   local txt=d.Name
   pcall(function() txt=txt.." "..d.Text end)
   if hasWord(txt,SUS_WORDS) and not d:IsDescendantOf(gui) then return true end
  end
 end
 return false
end

local function shallowClaude()
 for _,d in ipairs(workspace:GetChildren()) do
  if hasWord(d.Name,{"claude"}) then return d end
  local ok,children=pcall(function() return d:GetChildren() end)
  if ok then
   for _,e in ipairs(children) do
    if hasWord(e.Name,{"claude"}) then return e end
   end
  end
 end
 return nil
end

FN.findClaude=function(announce)
 local cl=shallowClaude()
 AUTO.claude=cl~=nil
 if announce then
  if cl then
   toast("Ln HUB","Claude encontrado: "..cl.Name,2)
  else
   toast("Ln HUB","Claude ainda nao apareceu",2)
  end
 end
 return cl
end

FN.coffeeNow=function()
 local now=os.clock()
 if now-AUTO.lastCoffee<5 then return 0 end
 AUTO.lastCoffee=now
 local n=0
 local h=hum()
 local ch=LP.Character
 if h then
  local bp=LP:FindFirstChild("Backpack")
  if bp then
   for _,t in ipairs(bp:GetChildren()) do
    if t:IsA("Tool") and hasWord(t.Name,COFFEE_WORDS) then
     pcall(function() h:EquipTool(t) end)
     task.wait(0.18)
     pcall(function() t:Activate() end)
     n+=1
     break
    end
   end
  end
  local ct=ch and ch:FindFirstChildOfClass("Tool")
  if ct and hasWord(ct.Name,COFFEE_WORDS) then
   pcall(function() ct:Activate() end)
   n+=1
  end
 end
 local pg=LP:FindFirstChild("PlayerGui")
 if pg then
  for _,d in ipairs(pg:GetDescendants()) do
   if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible and not d:IsDescendantOf(gui) then
    local txt=d.Name
    if d:IsA("TextButton") then txt=txt.." "..d.Text end
    if hasWord(txt,COFFEE_WORDS) and not blk(txt) and not blockedPath(d) then
     pcall(function() d.MouseButton1Click:Fire() end)
     n+=1
     break
    end
   end
  end
 end
 local used=0
 for _,p in ipairs(nearbyParts(90)) do
  if used>=3 then break end
  for _,d in ipairs(p:GetDescendants()) do
   if used>=3 then break end
   if d:IsA("ProximityPrompt") then
    local txt=d.ObjectText.." "..d.ActionText.." "..d.Name
    if hasWord(txt,COFFEE_WORDS) then
     firePrompt(d)
     used+=1
     n+=1
    end
   end
  end
 end
 if n>0 then
  AUTO.coffee+=n
  if CFG.Notify then toast("Ln HUB","Cafe entregue ("..n..")",2) end
 end
 return n
end

local function updateHud()
 if not hudTxt or not hudTxt.Parent then return end
 local multTag=CFG.MoneyX100 and " | x100" or ""
 hudTxt.Text=string.format("Ln HUB%s | moedas %d | minis %d | cafe %d",multTag,AUTO.coins,AUTO.minis,AUTO.coffee)
 if stCoins and stCoins.Parent then stCoins.Text=tostring(AUTO.coins) end
 if stMini and stMini.Parent then stMini.Text=tostring(AUTO.minis) end
 if stCoffee and stCoffee.Parent then stCoffee.Text=tostring(AUTO.coffee) end
 if stMoney and stMoney.Parent then stMoney.Text=tostring(AUTO.money) end
 if stMult and stMult.Parent then stMult.Text=CFG.MoneyX100 and "x100" or "x1" end
 if stTimer and stTimer.Parent then stTimer.Text=tostring(AUTO.timers) end
 if stClaude and stClaude.Parent then stClaude.Text=AUTO.claude and "perto" or "procurando" end
 if hudDot and hudDot.Parent then hudDot.BackgroundColor3=AUTO.claude and GD or GR end
end

task.spawn(function()
 local tick=0
 while Store.LNH_SH_RUNNING do
  local dt=task.wait(0.35) or 0.35
  tick+=dt
  if CFG.AutoEvent then
   if CFG.AutoCoins and (os.clock()-AUTO.lastCoin)>0.8 then
    AUTO.lastCoin=os.clock()
    pcall(FN.collectNow)
   end
   if CFG.MoneyInf and (os.clock()-AUTO.lastMoney)>1.5 then
    AUTO.lastMoney=os.clock()
    pcall(FN.moneyNow)
   end
   if CFG.AutoMinigames and (os.clock()-AUTO.lastMini)>1.2 then
    AUTO.lastMini=os.clock()
    pcall(FN.miniNow)
    pcall(miniPrompts)
   end
   if tick>=2 then
    tick=0
    local cl=nil
    local okc=pcall(function() cl=shallowClaude() end)
    AUTO.claude=okc and cl~=nil
    if CFG.AutoCoffee then
     local sus=false
     pcall(function() sus=guiHasSuspicion() end)
     local close=false
     if cl and hrp() then
      local okp,pos=pcall(function() return cl:GetPivot().Position end)
      if okp and pos then close=(pos-hrp().Position).Magnitude<55 end
     end
     if (sus or close) and (os.clock()-AUTO.lastCoffee)>8 then
      pcall(FN.coffeeNow)
     end
    end
   end
  end
  if CFG.TimerZero and (os.clock()-AUTO.lastTimer)>0.6 then
   AUTO.lastTimer=os.clock()
   pcall(FN.timerNow)
  end
  pcall(updateHud)
 end
end)

updateHud()
Store.LNH_SH={cfg=CFG,fn=FN,auto=AUTO,state=ST}
end

local ok,err=pcall(boot)
if not ok then
 warn("[Ln HUB] erro: "..tostring(err))
end
