--// GXT HUB DELTA - interface do Heavenbreaker 2 (simples e robusta)
local P=game:GetService("Players")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local LP=P.LocalPlayer
if not LP then return end
local Store=(typeof(getgenv)=="function" and getgenv()) or _G
if Store.GXT_STOP then pcall(Store.GXT_STOP) end
if Store.GXT_OLD then pcall(function() Store.GXT_OLD:Destroy() end) end
Store.GXT_RUNNING=true

local U2=UDim2.new UD=UDim.new C=Color3.fromRGB
local GD=C(255,199,64) GR=C(46,204,113) AC=C(226,54,74) BG=C(21,18,25)
local PN=C(15,13,19) RW=C(32,28,37) RV=C(42,36,48) TX=C(240,236,241) MU=C(152,144,154) CY=C(60,220,255)
local CFG={Aim=false,AimMode="FOV",FOV=140,ShowCircle=true,Smooth=5,Prediction=0.15,
 TeamCheck=true,M1=false,AutoSkill=false,SkillKeys="Z X C V F",SkillDelay=0.25,SkillRange=100,
 EspFruit=false,EspNpc=false,EspRange=500,SpeedOn=false,Speed=200,ShowHud=true,Paused=false}
local ST={cons={},esp={},target=nil,fps=60,ping=0,hud=nil,circle=nil,speedConn=nil,baseSpeed=16,
 lastM1=0,lastSkill=0,skillIdx=0,savePending=false}
local FN={}
local function conn(s,f) local c=s:Connect(f) table.insert(ST.cons,c) return c end
local function saveCfg() Store.GXT_CFG=CFG if not ST.savePending then ST.savePending=true task.delay(1,function() ST.savePending=false end) end end
for k,v in pairs(Store.GXT_CFG or {}) do if CFG[k]~=nil and type(v)==type(CFG[k]) then CFG[k]=v end end
local function hrp() local c=LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c=LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function notify(a,b,d) pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",{Title=tostring(a),Text=tostring(b),Duration=d or 3}) end) end

--// GUI (mesmo padrao do Heavenbreaker 2)
local gui=Instance.new("ScreenGui")
gui.Name="GXT"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.DisplayOrder=9999
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local ok=pcall(function() gui.Parent=(gethui and gethui()) or game:GetService("CoreGui") end)
if not ok or not gui.Parent then pcall(function() gui.Parent=LP:WaitForChild("PlayerGui",10) end) end
if not gui.Parent then gui:Destroy() Store.GXT_RUNNING=false return end
Store.GXT_OLD=gui

local function mk(c,p,t)
 local o=Instance.new(c)
 if o:IsA("GuiObject") then o.BorderSizePixel=0 end
 if c=="TextLabel" then o.BackgroundTransparency=1 o.Font=Enum.Font.GothamBold o.TextXAlignment=Enum.TextXAlignment.Left end
 if c=="TextButton" then o.AutoButtonColor=false o.Font=Enum.Font.GothamBold end
 if t then for k,v in pairs(t) do pcall(function() o[k]=v end) end end
 if p then o.Parent=p end
 return o
end

local VPS=workspace.CurrentCamera.ViewportSize
local WW=math.min(VPS.X-24,420)
local WH=math.min(VPS.Y-30,560)
local win=mk("Frame",gui,{Size=U2(0,WW,0,WH),Position=U2(.5,-WW/2,.5,-WH/2),BackgroundColor3=BG,Active=true,ClipsDescendants=true})
mk("UICorner",win,{CornerRadius=UD(0,12)})
mk("UIStroke",win,{Color=GD,Thickness=2,Transparency=.3})
local bar=mk("Frame",win,{Size=U2(1,0,0,42),BackgroundColor3=PN})
mk("TextLabel",bar,{Size=U2(1,0,0,20),Position=U2(0,0,0,10),Text="GXT HUB  •  DELTA",Font=Enum.Font.GothamBold,TextSize=14,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Center})
local miniBtn=mk("TextButton",win,{Size=U2(0,26,0,26),Position=U2(1,-32,0,8),BackgroundColor3=RV,Text="X",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=TX})
mk("UICorner",miniBtn,{CornerRadius=UD(0,6)})
miniBtn.MouseButton1Click:Connect(function() win.Visible=false openBtn.Visible=true end)
local openBtn=mk("TextButton",gui,{Size=U2(0,52,0,52),Position=U2(0,10,0,110),BackgroundColor3=PN,Text="L",Font=Enum.Font.GothamBold,TextSize=22,TextColor3=GD,Visible=false})
mk("UICorner",openBtn,{CornerRadius=UD(1,0)})
mk("UIStroke",openBtn,{Color=GD,Thickness=2})
openBtn.MouseButton1Click:Connect(function() win.Visible=true openBtn.Visible=false end)

--// ABAS
local tabs=mk("Frame",win,{Size=U2(1,-12,0,32),Position=U2(0,6,0,46),BackgroundColor3=RW})
mk("UICorner",tabs,{CornerRadius=UD(0,8)})
local content=mk("Frame",win,{Size=U2(1,-12,1,-88),Position=U2(0,6,0,84),BackgroundTransparency=1})
local pages,navs={},{}
local NAV={{"Aimbot","Aimbot"},{"Combate","Combate"},{"ESP","ESP"},{"Config","Config"}}
local ord=0
local function page(k)
 local p=mk("ScrollingFrame",content,{Size=U2(1,0,1,0),BackgroundTransparency=1,ScrollBarThickness=5,ScrollBarImageColor3=GD,CanvasSize=U2(0,0,0,0),Visible=false})
 local ly=mk("UIListLayout",p,{Padding=UD(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
 mk("UIPadding",p,{PaddingLeft=UD(0,4),PaddingRight=UD(0,6),PaddingTop=UD(0,4),PaddingBottom=UD(0,8)})
 conn(ly:GetPropertyChangedSignal("AbsoluteContentSize"),function() pcall(function() p.CanvasSize=U2(0,0,0,ly.AbsoluteContentSize.Y+10) end) end)
 pages[k]=p return p
end
local function show(k)
 for n,p in pairs(pages) do p.Visible=(n==k) end
 for n,b in pairs(navs) do b.BackgroundColor3=(n==k) and C(70,48,40) or RW end
end
for i,it in ipairs(NAV) do
 local b=mk("TextButton",tabs,{Size=U2(0,96,0,26),Position=U2(0,6+(i-1)*100,0,3),BackgroundColor3=RW,Text=it[2],Font=Enum.Font.GothamBold,TextSize=10,TextColor3=TX})
 mk("UICorner",b,{CornerRadius=UD(0,6)})
 b.MouseButton1Click:Connect(function() show(it[1]) end)
 navs[it[1]]=b
 page(it[1])
end
show("Aimbot")

local function sect(p,t) ord=ord+1 return mk("TextLabel",p,{Size=U2(1,0,0,20),Text=t,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=GD,LayoutOrder=ord}) end
local function row(p,h) ord=ord+1 local r=mk("TextButton",p,{Size=U2(1,0,0,h or 40),BackgroundColor3=RW,LayoutOrder=ord}) mk("UICorner",r,{CornerRadius=UD(0,8)}) return r end
local function tog(p,label,key,cb)
 local r=row(p,40)
 mk("TextLabel",r,{Size=U2(1,-86,1,0),Position=U2(0,10,0,0),Text=label,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=TX})
 local pill=mk("Frame",r,{Size=U2(0,50,0,24),Position=U2(1,-60,.5,-12),BackgroundColor3=C(70,64,74)})
 mk("UICorner",pill,{CornerRadius=UD(1,0)})
 local t=mk("TextLabel",pill,{Size=U2(1,0,1,0),Text="OFF",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Center})
 local function paint() local on=CFG[key] and true or false pill.BackgroundColor3=on and GR or C(70,64,74) t.Text=on and "ON" or "OFF" end
 conn(r.MouseButton1Click,function() CFG[key]=not CFG[key] paint() saveCfg() if cb then pcall(cb) end end)
 paint()
end
local function slider(p,label,key,mn,mx,st)
 ord=ord+1
 local r=mk("Frame",p,{Size=U2(1,0,0,54),BackgroundColor3=RW,LayoutOrder=ord})
 mk("UICorner",r,{CornerRadius=UD(0,8)})
 mk("TextLabel",r,{Size=U2(1,-100,0,16),Position=U2(0,8,0,5),Text=label,Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=TX})
 local val=mk("TextLabel",r,{Size=U2(0,94,0,16),Position=U2(1,-100,0,5),Text="",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Right})
 local track=mk("Frame",r,{Size=U2(1,-24,0,10),Position=U2(0,12,0,34),BackgroundColor3=C(58,50,60),Active=true})
 mk("UICorner",track,{CornerRadius=UD(1,0)})
 local fill=mk("Frame",track,{Size=U2(0,0,1,0),BackgroundColor3=GD})
 mk("UICorner",fill,{CornerRadius=UD(1,0)})
 local function paint() local v=tonumber(CFG[key]) or mn local a=math.clamp((v-mn)/math.max(mx-mn,.0001),0,1) fill.Size=U2(a,0,1,0) val.Text=tostring(math.floor(v+.5)) end
 local function set(v) v=math.floor((v-mn)/st+.5)*st+mn v=math.clamp(v,mn,mx) CFG[key]=v paint() saveCfg() end
 local function fromX(x) set(mn+(mx-mn)*math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)) end
 local drag=false
 track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true fromX(i.Position.X) end end)
 conn(UIS.InputChanged,function(i) if drag and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then fromX(i.Position.X) end end)
 conn(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
 paint()
end
local function drop(p,label,key,opts)
 local r=row(p,40)
 mk("TextLabel",r,{Size=U2(1,-86,1,0),Position=U2(0,10,0,0),Text=label,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=TX})
 local val=mk("TextLabel",r,{Size=U2(0,116,1,0),Position=U2(1,-124,0,0),Text=tostring(CFG[key]),Font=Enum.Font.GothamBold,TextSize=10,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Right})
 conn(r.MouseButton1Click,function()
  if ST.drop then pcall(function() ST.drop:Destroy() end) ST.drop=nil end
  local w=math.max(r.AbsoluteSize.X,140) local h=#opts*30+8
  local pop=mk("Frame",gui,{Size=U2(0,w,0,h),Position=U2(0,math.clamp(r.AbsolutePosition.X,8,VPS.X-w-8),0,math.min(r.AbsolutePosition.Y+42,VPS.Y-h-8)),BackgroundColor3=PN,ZIndex=500})
  mk("UICorner",pop,{CornerRadius=UD(0,8)})
  mk("UIListLayout",pop,{Padding=UD(0,2)})
  mk("UIPadding",pop,{PaddingTop=UD(0,4),PaddingLeft=UD(0,4)})
  for i,o in ipairs(opts) do
   local b=mk("TextButton",pop,{Size=U2(1,0,0,28),BackgroundColor3=(tostring(CFG[key])==o) and RV or PN,Text=o,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=(tostring(CFG[key])==o) and GD or TX,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=i,ZIndex=501})
   mk("UICorner",b,{CornerRadius=UD(0,5)})
   b.MouseButton1Click:Connect(function() CFG[key]=o val.Text=o saveCfg() pcall(function() pop:Destroy() end) ST.drop=nil end)
  end
  ST.drop=pop
 end)
end
local function note(p,t) ord=ord+1 local l=mk("TextLabel",p,{Size=U2(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=RW,Text=t,Font=Enum.Font.Gotham,TextSize=10,TextColor3=MU,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=ord}) mk("UICorner",l,{CornerRadius=UD(0,8)}) mk("UIPadding",l,{PaddingLeft=UD(0,8),PaddingRight=UD(0,8),PaddingTop=UD(0,6),PaddingBottom=UD(0,6)}) end

--// PAGINAS
local pgA=pages["Aimbot"]
sect(pgA,"MIRA")
tog(pgA,"Ativar Aimbot","Aim")
drop(pgA,"Modo","AimMode",{"FOV","Nearest"})
slider(pgA,"Raio do Circulo","FOV",40,400,5)
tog(pgA,"Mostrar Circulo","ShowCircle")
slider(pgA,"Suavizacao","Smooth",1,20,1)
slider(pgA,"Predicao","Prediction",0,0.5,0.005)
tog(pgA,"Checar Time","TeamCheck")
note(pgA,"Toque no botao AIMBOT dentro do circulo verde para pausar ou retomar a mira.")

local pgC=pages["Combate"]
sect(pgC,"COMBATE")
tog(pgC,"Auto M1","M1")
tog(pgC,"Auto Skill","AutoSkill")
slider(pgC,"Delay das Skills","SkillDelay",0.1,1,0.05)
slider(pgC,"Alcance das Skills","SkillRange",10,400,5)

local pgE=pages["ESP"]
sect(pgE,"ESP")
tog(pgE,"ESP de Frutas","EspFruit")
tog(pgE,"ESP de NPC","EspNpc")
slider(pgE,"Distancia","EspRange",50,1200,25)

local pgS=pages["Config"]
sect(pgS,"HUD")
tog(pgS,"Mostrar HUD","ShowHud",function() if ST.hud then ST.hud.Visible=CFG.ShowHud end end)
btn=btn or function(p,label,fn) local r=row(p,40) mk("TextLabel",r,{Size=U2(1,0,1,0),Position=U2(0,0,0,0),Text=label,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Center}) conn(r.MouseButton1Click,function() pcall(fn) end) end
btn(pgS,"Salvar Configuracoes",function() saveCfg() notify("GXT HUB","Salvo",2) end)
btn(pgS,"Descarregar",function() if Store.GXT_STOP then pcall(Store.GXT_STOP) end end)

--// HUD SUPERIOR
local hud=mk("Frame",gui,{Size=U2(0,220,0,26),Position=U2(1,-228,0,6),BackgroundColor3=C(20,18,24),BackgroundTransparency=.35,ZIndex=100})
mk("UICorner",hud,{CornerRadius=UD(1,0)})
ST.hud=hud
local hudTxt=mk("TextLabel",hud,{Size=U2(1,-56,1,0),Position=U2(0,6,0,0),Text="GXT HUB",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=101})
ST.hudTxt=hudTxt
local pauseBtn=mk("TextButton",hud,{Size=U2(0,50,0,20),Position=U2(1,-54,.5,-10),BackgroundColor3=C(110,60,160),Text="Pausar",Font=Enum.Font.GothamBold,TextSize=9,TextColor3=TX,ZIndex=102})
mk("UICorner",pauseBtn,{CornerRadius=UD(0,5)})
pauseBtn.MouseButton1Click:Connect(function() CFG.Paused=not CFG.Paused pauseBtn.Text=CFG.Paused and "Retomar" or "Pausar" notify("GXT HUB",CFG.Paused and "Pausado" or "Ativado",2) end)

--// CIRCULO VERDE
local circle=mk("Frame",gui,{Size=U2(0,160,0,160),Position=U2(.5,-80,.5,-80),BackgroundTransparency=1,Visible=false,ZIndex=50})
ST.circle=circle
mk("UIStroke",circle,{Color=CY,Thickness=2,Transparency=.25})
mk("UICorner",circle,{CornerRadius=UD(1,0)})
local aimBtn=mk("TextButton",circle,{Size=U2(0,132,0,24),Position=U2(.5,-66,.5,-12),BackgroundColor3=C(110,60,160),Text="AIMBOT: ATIVO",Font=Enum.Font.GothamBold,TextSize=8,TextColor3=TX,ZIndex=51})
mk("UICorner",aimBtn,{CornerRadius=UD(1,0)})
aimBtn.MouseButton1Click:Connect(function() CFG.Aim=not CFG.Aim saveCfg() aimBtn.Text=CFG.Aim and "AIMBOT: ATIVO (toque p/ pausar)" or "AIMBOT: PAUSADO (toque p/ ligar)" notify("GXT HUB",CFG.Aim and "Aimbot ON" or "Aimbot OFF",2) end)
aimBtn.Text="AIMBOT: ATIVO (toque p/ pausar)"

--// HELPERS DE MIRA
local function partOf(c)
 if not c then return nil end
 return c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
end
local function valid(p)
 if p==LP then return false end
 local c=p.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 if not h or h.Health<=0 then return false end
 if CFG.TeamCheck and p.Team and LP.Team and p.Team==LP.Team then return false end
 return true
end
local function findTarget()
 local cam=workspace.CurrentCamera
 if not cam then return nil end
 local vp=cam.ViewportSize
 local center=Vector2.new(vp.X*.5,vp.Y*.5)
 local best,bscore=nil,math.huge
 for _,p in ipairs(P:GetPlayers()) do
  if valid(p) then
   local part=partOf(p.Character)
   if part then
    local sp,on=cam:WorldToScreenPoint(part.Position)
    if on then
     local d=(Vector2.new(sp.X,sp.Y)-center).Magnitude
     if CFG.AimMode=="FOV" and d>(tonumber(CFG.FOV) or 140) then d=nil end
     if d and d<bscore then bscore=d best=p end
    end
   end
  end
 end
 return best
end
local function press(k)
 local kc=Enum.KeyCode[tostring(k):upper()]
 if not kc then return end
 if type(keypress)=="function" and pcall(keypress,kc.Name) then return end
 pcall(function() local v=game:GetService("VirtualInputManager") v:SendKeyEvent(true,kc,false,game) task.wait(.05) v:SendKeyEvent(false,kc,false,game) end)
end
local function m1()
 if type(mouse1click)=="function" and pcall(mouse1click) then return end
 local vp=workspace.CurrentCamera.ViewportSize
 pcall(function() local v=game:GetService("VirtualInputManager") v:SendMouseButtonEvent(vp.X-24,vp.Y-24,0,true,game,0) task.wait(.04) v:SendMouseButtonEvent(vp.X-24,vp.Y-24,0,false,game,0) end)
end

--// RUNTIME
conn(RS.RenderStepped,function(dt)
 if not Store.GXT_RUNNING then return end
 if ST.hudTxt and ST.hudTxt.Parent then
  ST.hudTxt.Text="GXT HUB  |  "..math.floor(ST.fps).." FPS  |  "..math.floor(ST.ping).." ms  |  "..os.date("%H:%M")
 end
 ST.fps=ST.fps*.9+(1/math.max(dt,.0001))*.1
 circle.Visible=(CFG.Aim and CFG.ShowCircle)
 if circle.Visible then
  local r=math.clamp(tonumber(CFG.FOV) or 140,20,800)
  circle.Size=U2(0,r*2,0,r*2)
  circle.Position=U2(.5,-r,.5,-r)
  aimBtn.Position=U2(.5,-66,.5,-r-12)
 end
 if CFG.Aim and not CFG.Paused then
  local t=findTarget()
  ST.target=t
  if t then
   local cam=workspace.CurrentCamera
   local part=partOf(t.Character)
   if cam and part then
    local pos=part.Position
    local pr=tonumber(CFG.Prediction) or 0
    if pr>0 then pos=pos+part.AssemblyLinearVelocity*pr end
    local want=CFrame.lookAt(cam.CFrame.Position,pos)
    local k=math.clamp(tonumber(CFG.Smooth) or 5,1,20)
    cam.CFrame=cam.CFrame:Lerp(want,math.clamp(1-math.exp(-dt*(18/k)),0,1))
   end
  end
 end
end)
task.spawn(function() while Store.GXT_RUNNING do pcall(function() ST.ping=math.floor((LP:GetNetworkPing() or 0)*1000) end) task.wait(1) end end)
task.spawn(function()
 while Store.GXT_RUNNING and not CFG.Paused do
  pcall(function()
   local t=ST.target
   local me=hrp()
   if t and me and valid(t) then
    local root=t.Character and t.Character:FindFirstChild("HumanoidRootPart")
    if root then
     local d=(me.Position-root.Position).Magnitude
     if CFG.M1 and d<=(tonumber(CFG.SkillRange) or 100) and os.clock()-ST.lastM1>0.12 then ST.lastM1=os.clock() m1() end
     if CFG.AutoSkill and d<=(tonumber(CFG.SkillRange) or 100) and os.clock()-ST.lastSkill>=(tonumber(CFG.SkillDelay) or .25) then
      ST.lastSkill=os.clock()
      local keys={}
      for k in string.gmatch(CFG.SkillKeys or "Z X C V F","%S+") do keys[#keys+1]=k end
      if #keys==0 then keys={"Z","X","C","V","F"} end
      ST.skillIdx=(ST.skillIdx%#keys)+1
      press(keys[ST.skillIdx])
     end
    end
   end
  end)
  task.wait(.05)
 end
end)

--// ESP SIMPLES
local function espStep()
 local me=hrp()
 if not me then return end
 local seen={}
 for _,o in ipairs(workspace:GetDescendants()) do
  local isF=false
  local isN=false
  local nm=string.lower(o.Name)
  if CFG.EspFruit and (o:IsA("Tool") or o:IsA("Model") or o:IsA("BasePart")) then
   if string.find(nm,"fruit",1,true) and not string.find(nm,"dealer",1,true) and not string.find(nm,"npc",1,true) then isF=true end
  end
  if CFG.EspNpc and (o:IsA("Model") or o:IsA("BasePart")) then
   local h=o:FindFirstChildOfClass("Humanoid")
   if h then
    local pl=false
    for _,p in ipairs(P:GetPlayers()) do if p.Character==o then pl=true break end end
    if not pl then isN=true end
   end
  end
  if isF or isN then
   local part=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
   if part then
    local d=(part.Position-me.Position).Magnitude
    if d<=(tonumber(CFG.EspRange) or 500) then
     seen[o]=true
     local txt=(isF and o.Name or o.Name).."  ["..math.floor(d).." st]"
     local e=ST.esp[o]
     if not e or e.txt~=txt then
      if e and e.bg then pcall(function() e.bg:Destroy() end) end
      local bg=Instance.new("BillboardGui")
      bg.Name="GXT_ESP"
      bg.Size=U2(0,180,0,22)
      bg.AlwaysOnTop=true
      bg.MaxDistance=1200
      local l=mk("TextLabel",bg,{Size=U2(1,0,1,0),BackgroundColor3=PN,BackgroundTransparency=.3,Text=txt,Font=Enum.Font.GothamBold,TextSize=9,TextColor3=isF and GD or CY,TextXAlignment=Enum.TextXAlignment.Center})
      bg.Parent=part
      e={bg=bg,txt=txt}
      ST.esp[o]=e
     end
    end
   end
  end
 end
 for o,e in pairs(ST.esp) do if not seen[o] then pcall(function() if e.bg then e.bg:Destroy() end end) ST.esp[o]=nil end end
end
task.spawn(function() while Store.GXT_RUNNING and not CFG.Paused do pcall(espStep) task.wait(.4) end end)

--// VELOCIDADE
local function applySpeed()
 local h=hum()
 if h then h.WalkSpeed=CFG.SpeedOn and math.clamp(tonumber(CFG.Speed) or 200,1,1000) or ST.baseSpeed end
end
FN.applySpeed=applySpeed
task.spawn(function()
 while Store.GXT_RUNNING and not CFG.Paused do
  pcall(function() if CFG.SpeedOn then applySpeed() end end)
  task.wait(.15)
 end
end)
conn(LP.CharacterAdded,function(c)
 local h=c:WaitForChild("Humanoid",10)
 if h then task.wait(.5) ST.baseSpeed=h.WalkSpeed if CFG.SpeedOn then applySpeed() end end
end)
if LP.Character then local h=LP.Character:FindFirstChildOfClass("Humanoid") if h then ST.baseSpeed=h.WalkSpeed end end
conn(LP.Idled,function() pcall(function() local v=game:GetService("VirtualUser") v:CaptureController() v:ClickButton2(Vector2.new()) end) end)

local function cleanup()
 Store.GXT_RUNNING=false
 if ST.speedConn then pcall(function() ST.speedConn:Disconnect() end) end
 for _,c in ipairs(ST.cons) do pcall(function() c:Disconnect() end) end
 for _,e in pairs(ST.esp) do pcall(function() if e.bg then e.bg:Destroy() end end) end
 pcall(function() if circle then circle:Destroy() end end)
 pcall(function() if gui then gui:Destroy() end end)
end
Store.GXT_STOP=cleanup
notify("GXT HUB","Carregado! Toque no X para abrir/fechar.",4)
