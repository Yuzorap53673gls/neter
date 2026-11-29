--// LN HUB - VERSÃO COMPLETA AUTÔNOMA (Blox Fruits / Mobile)
local P=game:GetService("Players")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local L=game:GetService("Lighting")
local TPS=game:GetService("TeleportService")
local TS=game:GetService("TweenService")
local HS=game:GetService("HttpService")
local SG=game:GetService("StarterGui")
local LP=P.LocalPlayer
if not LP then return end
local Store=(typeof(getgenv)=="function" and getgenv()) or _G
if Store.LNHUB_STOP then pcall(Store.LNHUB_STOP) end
if Store.LNHUB_GUI then pcall(function() Store.LNHUB_GUI:Destroy() end) end
Store.LNHUB_RUNNING=true
Store.LNHUB_VER="1.0"

local U2=UDim2.new UD=UDim.new C=Color3.fromRGB F=Enum.Font EIT=Enum.UserInputType KC=Enum.KeyCode
local GD=C(255,199,64) GR=C(46,204,113) AC=C(226,54,74) PU=C(190,120,255) CY=C(60,220,255)
local BG=C(16,14,20) PN=C(11,9,14) RW=C(28,24,34) RV=C(40,34,50) TX=C(240,236,241) MU=C(150,142,152)
local LOGO="https://raw.githubusercontent.com/Yuzorap53673gls/neter/a50af84/hb2-logo.png"

local CFG={
 -- HUD
 HubName="Ln HUB",ShowHud=true,ShowFps=true,ShowPing=true,ShowClock=true,HudAlpha=0.35,
 -- AIMBOT
 Aim=false,AimMode="FOV",FOV=140,ShowCircle=true,CircleColor="Verde",Smooth=5,Prediction=0.15,
 AimPart="Head",TeamCheck=true,FriendCheck=true,WallCheck=false,TargetHud=true,LockCam=false,Rotate=false,
 -- COMBAT
 M1=false,M1Range=25,M1Ken=false,AutoSkill=false,SkillKeys="Z X C V F",SkillDelay=0.25,SkillRange=100,
 BreakKen=false,BreakKey="X",AutoWeapon=false,WeaponPref="",FlashStep=false,FlashDist=14,
 -- DEFENSE
 Dodge=false,DodgeTargetOnly=false,DodgeDist=90,WatchRange=150,DodgeCd=1,DodgeProj=false,
 -- VISUAL
 EspFruit=false,EspNpc=false,EspChest=false,EspRange=500,ShowRarity=true,ShowDistance=true,
 NpcMarker=true,FruitColor="Dourado",NpcColor="Ciano",
 -- MOVEMENT
 SpeedOn=false,Speed=200,JumpOn=false,Jump=100,Water=false,DashOn=false,DashLen=80,
 InfJump=false,Noclip=false,Fly=false,FlySpeed=120,
 -- AUTOS
 AutoBuso=false,AutoKen=false,AutoV3=false,AutoV4=false,AutoPvp=false,AutoQuest=false,QuestRange=500,AntiAfk=true,Rejoin=false,
 -- MACRO
 MacroSlot="1",MacroSpeed=1,MacroLoop=false,MacroStopNoTarget=true,RecordKey="F6",PlayKey="F7",
 -- SISTEMA
 MenuSize=1,Lang="Português",FpsBoost=false,Notify=true,Paused=false,
}
local MSLOTS={"2 Z | 1.5 M1 | 2.2 Sword X","","","",""}
local RARITY={Common=TX,Rare=C(255,120,60),Epic=PU,Legendary=GD,Mythic=C(255,80,120)}
local FRUITS={"rocket","spin","chop","spring","bomb","smoke","spike","flame","falcon","ice","sand","dark","diamond","light","rubber","barrier","magma","door","buddha","love","spider","sound","phoenix","portal","rumble","pain","blizzard","gravity","mammoth","trex","dough","shadow","venom","control","spirit","dragon","leopard","kitsune","yeti","gas","fruit"}
local ISLANDS={{n="Middle Town",p=Vector3.new(-1236,0,-573)},{n="Jungle",p=Vector3.new(-1500,0,-50)},{n="Pirate Village",p=Vector3.new(-1100,0,380)},{n="Desert",p=Vector3.new(-90,0,980)},{n="Snow Island",p=Vector3.new(1200,0,-250)},{n="Sea 2",p=Vector3.new(1500,0,50)},{n="Sea 3",p=Vector3.new(-280,0,-120)}}
local function copyMerge(dst,src)
 if type(src)~="table" then return end
 for k,v in pairs(src) do if dst[k]~=nil and type(v)==type(dst[k]) then dst[k]=v end end
end
pcall(function()
 if isfile and readfile and isfile("LnHub.json") then
  local d=HS:JSONDecode(readfile("LnHub.json"))
  if type(d)=="table" then
   copyMerge(CFG,d.cfg or {})
   if type(d.macro)=="table" then for i=1,5 do if type(d.macro[i])=="string" then MSLOTS[i]=d.macro[i] end end end
  end
 end
end)
copyMerge(CFG,Store.LNHUB_CFG or {})
if type(Store.LNHUB_MACRO)=="table" then for i=1,5 do if type(Store.LNHUB_MACRO[i])=="string" then MSLOTS[i]=Store.LNHUB_MACRO[i] end end end

local ST={cons={},esp={},target=nil,locked=nil,ken={},fps=60,ping=0,rec=false,recsteps={},recLast=0,
 playing=false,playStop=false,lastM1=0,lastSkill=0,lastDodge=0,lastAuto=0,skillIdx=0,
 baseSpeed=16,baseJump=50,speedConn=nil,ncSaved={},flyObj=nil,macroBox=nil,skipFocus=false,
 hud=nil,circle=nil,hudFrame=nil,logo=nil,infoFps=nil,infoPing=nil,infoPlayers=nil,infoTarget=nil,
 autoT={buso=0,ken=0,v3=0,v4=0,pvp=0},pvpUnknown=false,savePending=false,cap=nil,drop=nil,dropT=0}
local FN={}
local function T(a,b) if CFG.Lang=="English" then return b end return a end
local function saveCfg()
 Store.LNHUB_CFG={} for k,v in pairs(CFG) do Store.LNHUB_CFG[k]=v end
 Store.LNHUB_MACRO={} for i=1,5 do Store.LNHUB_MACRO[i]=MSLOTS[i] end
 if not ST.savePending then
  ST.savePending=true
  task.delay(1.2,function()
   ST.savePending=false
   pcall(function() if writefile then writefile("LnHub.json",HS:JSONEncode({cfg=CFG,macro=MSLOTS})) end end)
  end)
 end
end
local function conn(s,f) local c=s:Connect(f) table.insert(ST.cons,c) return c end
local function hrp() local c=LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c=LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function notify(a,b,d)
 if not CFG.Notify then return end
 pcall(function() SG:SetCore("SendNotification",{Title=tostring(a),Text=tostring(b),Duration=d or 3}) end)
 if ST.pushToast then pcall(ST.pushToast,tostring(a),tostring(b),d or 3) end
end
local function hasWord(s,list)
 s=string.lower(tostring(s or ""))
 for _,w in ipairs(list) do if string.find(s,w,1,true) then return true end end
 return false
end
local function trim(s) return (string.gsub(tostring(s or ""),"^%s*(.-)%s*$","%1")) end
local function keyCodeOf(k)
 if typeof(k)=="EnumItem" then return k end
 local ok,r=pcall(function() return KC[tostring(k):upper()] end)
 if ok and r then return r end
 return nil
end
local function press(key)
 if not key or key=="" then return false end
 local kc=keyCodeOf(key)
 if not kc then return false end
 if type(keypress)=="function" then
  if pcall(keypress,kc.Name) then return true end
  if pcall(keypress,kc) then return true end
 end
 if type(firekeypress)=="function" and pcall(firekeypress,kc) then return true end
 return pcall(function()
  local vim=game:GetService("VirtualInputManager")
  vim:SendKeyEvent(true,kc,false,game) task.wait(.05) vim:SendKeyEvent(false,kc,false,game)
 end)
end
local function m1()
 if type(mouse1click)=="function" and pcall(mouse1click) then return end
 local vp=workspace.CurrentCamera.ViewportSize
 pcall(function()
  local vim=game:GetService("VirtualInputManager")
  vim:SendMouseButtonEvent(vp.X-24,vp.Y-24,0,true,game,0)
  task.wait(.04)
  vim:SendMouseButtonEvent(vp.X-24,vp.Y-24,0,false,game,0)
 end)
end
local function plrLevel(p)
 local ls=p:FindFirstChild("leaderstats")
 if not ls then return 0 end
 for _,v in ipairs(ls:GetChildren()) do
  if v:IsA("ValueBase") and hasWord(v.Name,{"level","nivel","nível"}) then return tonumber(v.Value) or 0 end
 end
 return 0
end
local function plrPvp(p)
 for _,n in ipairs({"PvP","Pvp","PVP"}) do local v=p:FindFirstChild(n) if v and v:IsA("ValueBase") then return v.Value and true or false end end
 local a=p:GetAttribute("PvP") if a==nil then a=p:GetAttribute("Pvp") end if a~=nil then return a and true or false end
 local c=p.Character
 if c then for _,n in ipairs({"PvP","Pvp"}) do local v=c:FindFirstChild(n) if v and v:IsA("ValueBase") then return v.Value and true or false end end end
 return nil
end
local function plrKen(p)
 local c=p.Character
 if not c then return nil end
 local res=nil
 for _,n in ipairs({"Ken","Observation","KenActive","KenOn"}) do
  local v=c:FindFirstChild(n)
  if v then if v:IsA("ValueBase") then res=v.Value and true or false else res=true end break end
 end
 return res
end
local function islandOf(pos)
 local best,bd=nil,math.huge
 for _,i in ipairs(ISLANDS) do local d=(i.p-pos).Magnitude if d<bd then bd=d best=i.n end end
 return best or T("Desconhecida","Unknown")
end
FN.plrLevel=plrLevel FN.plrPvp=plrPvp FN.plrKen=plrKen FN.islandOf=islandOf
FN.press=press FN.m1=m1

--// GUI LN HUB COMPLETA: HUD superior + painel lateral + 8 abas
local VPS=workspace.CurrentCamera.ViewportSize
local gui=Instance.new("ScreenGui")
gui.Name="LnHubFull"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.DisplayOrder=9999
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local okp=pcall(function() gui.Parent=(gethui and gethui()) or game:GetService("CoreGui") end)
if not okp or not gui.Parent then pcall(function() gui.Parent=LP:WaitForChild("PlayerGui",10) end) end
if not gui.Parent then gui:Destroy() Store.LNHUB_RUNNING=false return end
Store.LNHUB_GUI=gui

local function mk(c,p,t)
 local o=Instance.new(c)
 if o:IsA("GuiObject") then o.BorderSizePixel=0 end
 if c=="TextLabel" then o.BackgroundTransparency=1 o.Text="" o.Font=F.GothamBold o.TextXAlignment=Enum.TextXAlignment.Left o.TextTruncate=Enum.TextTruncate.AtEnd end
 if c=="TextButton" then o.Text="" o.AutoButtonColor=false o.Font=F.GothamBold end
 if t then for k,v in pairs(t) do pcall(function() o[k]=v end) end end
 if p then o.Parent=p end
 return o
end
local LBL={}
local function tx(o,a,b) o.Text=(CFG.Lang=="English") and b or a table.insert(LBL,{o=o,a=a,b=b}) return o end
local function applyLang() for _,v in ipairs(LBL) do if v.o and v.o.Parent then v.o.Text=(CFG.Lang=="English") and v.b or v.a end end end
FN.applyLang=applyLang

--// HUD SUPERIOR
local hud=mk("Frame",gui,{Size=U2(0,244,0,28),Position=U2(1,-252,0,6),BackgroundColor3=C(20,18,24),BackgroundTransparency=CFG.HudAlpha,ZIndex=100})
mk("UICorner",hud,{CornerRadius=UD(1,0)})
mk("UIStroke",hud,{Color=PU,Thickness=1,Transparency=.5})
ST.hud=hud
local hudTxt=mk("TextLabel",hud,{Size=U2(1,-58,1,0),Position=U2(0,6,0,0),Text="Ln HUB",Font=F.GothamBold,TextSize=10,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=101})
ST.hudTxt=hudTxt
local pauseBtn=mk("TextButton",hud,{Size=U2(0,52,0,20),Position=U2(1,-56,.5,-10),BackgroundColor3=C(110,60,160),Text="Pausar",Font=F.GothamBold,TextSize=9,TextColor3=TX,ZIndex=102})
mk("UICorner",pauseBtn,{CornerRadius=UD(0,5)})
pauseBtn.MouseButton1Click:Connect(function()
 CFG.Paused=not CFG.Paused
 pauseBtn.Text=CFG.Paused and "Retomar" or "Pausar"
 pauseBtn.BackgroundColor3=CFG.Paused and C(150,50,60) or C(110,60,160)
 notify("Ln HUB",CFG.Paused and T("Script pausado","Script paused") or T("Script retomado","Script resumed"),2)
end)

--// LOGO L FLUTUANTE
local logoBtn=mk("TextButton",gui,{Size=U2(0,54,0,54),Position=U2(0,10,0,96),BackgroundColor3=C(30,20,44),Text="L",Font=F.GothamBold,TextSize=24,TextColor3=PU,ZIndex=100})
mk("UICorner",logoBtn,{CornerRadius=UD(0,14)})
mk("UIStroke",logoBtn,{Color=PU,Thickness=2,Transparency=.2})
local logoImg=mk("ImageLabel",logoBtn,{Size=U2(1,-6,1,-6),Position=U2(0,3,0,3),BackgroundTransparency=1,Image="",ScaleType=Enum.ScaleType.Fit,ZIndex=99})
ST.logo=logoImg

--// PAINEL LATERAL
local panel=mk("Frame",gui,{Size=U2(0,330,1,-20),Position=U2(0,8,0,10),BackgroundColor3=BG,Visible=false,ZIndex=200,Active=true,ClipsDescendants=true})
ST.panel=panel
mk("UICorner",panel,{CornerRadius=UD(0,14)})
mk("UIStroke",panel,{Color=PU,Thickness=2,Transparency=.35})
local title=mk("TextLabel",panel,{Size=U2(1,-40,0,26),Position=U2(0,8,0,8),Text="Ln HUB  •  MOBILE",Font=F.GothamBold,TextSize=14,TextColor3=PU,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=201})
local closeBtn=mk("TextButton",panel,{Size=U2(0,26,0,22),Position=U2(1,-32,0,10),BackgroundColor3=RV,Text="X",Font=F.GothamBold,TextSize=11,TextColor3=TX,ZIndex=202})
mk("UICorner",closeBtn,{CornerRadius=UD(0,6)})
closeBtn.MouseButton1Click:Connect(function() panel.Visible=false end)
logoBtn.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)

local tabs=mk("ScrollingFrame",panel,{Size=U2(1,-14,0,34),Position=U2(0,7,0,40),BackgroundColor3=PN,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,ZIndex=201})
mk("UIListLayout",tabs,{Padding=UD(0,4),FillDirection=Enum.FillDirection.Horizontal})
mk("UIPadding",tabs,{PaddingLeft=UD(0,4),PaddingTop=UD(0,4)})
task.spawn(function() for _=1,30 do if not tabs.Parent then break end pcall(function() tabs.CanvasSize=U2(0,tabs.UIListLayout.AbsoluteContentSize.X+8,0,0) end) task.wait(.2) end end)

local content=mk("Frame",panel,{Size=U2(1,-14,1,-86),Position=U2(0,7,0,80),BackgroundTransparency=1,ZIndex=201})
local pages,navs={},{}
local ord=0
local NAV={
 {k="Aimbot",pt="Mira"},{k="Combat",pt="Combat"},{k="Defense",pt="Defesa"},{k="Visual",pt="Visual"},
 {k="Movement",pt="Move"},{k="Macro",pt="Macro"},{k="Settings",pt="Config"},{k="Info",pt="Info"},
}
local function newPage(k)
 local p=mk("ScrollingFrame",content,{Size=U2(1,0,1,0),BackgroundTransparency=1,ScrollBarThickness=5,ScrollBarImageColor3=PU,CanvasSize=U2(0,0,0,0),Visible=false,ZIndex=202})
 local ly=mk("UIListLayout",p,{Padding=UD(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
 mk("UIPadding",p,{PaddingLeft=UD(0,4),PaddingRight=UD(0,6),PaddingTop=UD(0,4),PaddingBottom=UD(0,10)})
 pcall(function() ly:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() pcall(function() p.CanvasSize=U2(0,0,0,ly.AbsoluteContentSize.Y+10) end) end) end)
 task.spawn(function() for _=1,40 do if not p.Parent then break end pcall(function() p.CanvasSize=U2(0,0,0,ly.AbsoluteContentSize.Y+10) end) task.wait(.15) end end)
 pages[k]=p
 return p
end
local function show(k)
 for n,p in pairs(pages) do p.Visible=(n==k) end
 for n,v in pairs(navs) do
  local on=(n==k)
  v.bg.BackgroundColor3=on and C(80,50,110) or RW
  v.tx.TextColor3=on and C(210,150,255) or MU
 end
end
FN.show=show
for i,it in ipairs(NAV) do
 local b=mk("TextButton",tabs,{Size=U2(0,78,0,28),BackgroundColor3=RW,Text=it.pt,Font=F.GothamBold,TextSize=10,TextColor3=MU,LayoutOrder=i,ZIndex=202})
 mk("UICorner",b,{CornerRadius=UD(0,6)})
 local l=mk("TextLabel",b,{Size=U2(1,0,1,0),BackgroundTransparency=1,Text=it.pt,Font=F.GothamBold,TextSize=10,TextColor3=MU,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=203})
 b.MouseButton1Click:Connect(function() show(it.k) end)
 navs[it.k]={bg=b,tx=l}
 newPage(it.k)
end
show("Aimbot")

--// COMPONENTES
local function sect(par,t,en)
 ord=ord+1
 return tx(mk("TextLabel",par,{Size=U2(1,0,0,22),Text=t,Font=F.GothamBold,TextSize=10,TextColor3=PU,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=ord,ZIndex=203}),t,en or t)
end
local function row(par,h)
 ord=ord+1
 local r=mk("TextButton",par,{Size=U2(1,0,0,h or 44),BackgroundColor3=RW,LayoutOrder=ord,ZIndex=203})
 mk("UICorner",r,{CornerRadius=UD(0,8)})
 return r
end
local function lab(r,t)
 return mk("TextLabel",r,{Size=U2(1,-92,1,0),Position=U2(0,10,0,0),Text=t,Font=F.GothamMedium,TextSize=11,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=204})
end
local function tog(par,label,key,cb,en)
 local r=row(par,44)
 tx(lab(r,label),label,en or label)
 local pill=mk("Frame",r,{Size=U2(0,54,0,26),Position=U2(1,-66,.5,-13),BackgroundColor3=C(70,64,74),ZIndex=204})
 mk("UICorner",pill,{CornerRadius=UD(1,0)})
 local t=mk("TextLabel",pill,{Size=U2(1,0,1,0),Text="OFF",Font=F.GothamBold,TextSize=10,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=205})
 local function paint() local on=CFG[key] and true or false pill.BackgroundColor3=on and GR or C(70,64,74) t.Text=on and "ON" or "OFF" end
 conn(r.MouseButton1Click,function() CFG[key]=not CFG[key] paint() saveCfg() if cb then pcall(cb,CFG[key]) end end)
 paint()
 return r
end
local function slider(par,label,key,mn,mx,st,cb,en,unit)
 ord=ord+1
 local r=mk("Frame",par,{Size=U2(1,0,0,56),BackgroundColor3=RW,LayoutOrder=ord,ZIndex=203})
 mk("UICorner",r,{CornerRadius=UD(0,8)})
 tx(mk("TextLabel",r,{Size=U2(1,-108,0,16),Position=U2(0,8,0,5),Text=label,Font=F.GothamMedium,TextSize=10,TextColor3=TX,ZIndex=204}),label,en or label)
 local val=mk("TextLabel",r,{Size=U2(0,102,0,16),Position=U2(1,-108,0,5),Text="",Font=F.GothamBold,TextSize=10,TextColor3=PU,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=204})
 local track=mk("Frame",r,{Size=U2(1,-24,0,10),Position=U2(0,12,0,36),BackgroundColor3=C(58,50,60),Active=true,ZIndex=204})
 mk("UICorner",track,{CornerRadius=UD(1,0)})
 local fill=mk("Frame",track,{Size=U2(0,0,1,0),BackgroundColor3=PU,ZIndex=205})
 mk("UICorner",fill,{CornerRadius=UD(1,0)})
 local function fmt(v) if st<0.01 then return string.format("%.3f",v) elseif st<1 then return string.format("%.2f",v) end return tostring(math.floor(v+0.5)) end
 local function paint()
  local v=tonumber(CFG[key]) or mn
  local a=math.clamp((v-mn)/math.max(mx-mn,.0001),0,1)
  fill.Size=U2(a,0,1,0)
  val.Text=fmt(v)..(unit or "")
 end
 local function set(v)
  v=math.floor((v-mn)/st+0.5)*st+mn v=math.clamp(v,mn,mx)
  CFG[key]=v paint() saveCfg() if cb then pcall(cb,v) end
 end
 local function fromX(x) set(mn+(mx-mn)*math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)) end
 local drag=false
 track.InputBegan:Connect(function(i) if i.UserInputType==EIT.Touch or i.UserInputType==EIT.MouseButton1 then drag=true fromX(i.Position.X) end end)
 conn(UIS.InputChanged,function(i) if drag and (i.UserInputType==EIT.Touch or i.UserInputType==EIT.MouseMovement) then fromX(i.Position.X) end end)
 conn(UIS.InputEnded,function(i) if i.UserInputType==EIT.Touch or i.UserInputType==EIT.MouseButton1 then drag=false end end)
 paint()
 return r
end
local function drop(par,label,key,options,cb,en)
 local r=row(par,44)
 tx(lab(r,label),label,en or label)
 local val=mk("TextLabel",r,{Size=U2(0,118,1,0),Position=U2(1,-126,0,0),Text=tostring(CFG[key]),Font=F.GothamBold,TextSize=10,TextColor3=PU,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=204})
 conn(r.MouseButton1Click,function()
  if ST.drop then pcall(function() ST.drop:Destroy() end) ST.drop=nil end
  local w=math.max(r.AbsoluteSize.X,150)
  local h=#options*32+8
  local x=math.clamp(r.AbsolutePosition.X,8,VPS.X-w-8)
  local y=math.min(r.AbsolutePosition.Y+r.AbsoluteSize.Y+2,VPS.Y-h-8)
  local pop=mk("Frame",gui,{Size=U2(0,w,0,h),Position=U2(0,x,0,y),BackgroundColor3=PN,ZIndex=500})
  mk("UICorner",pop,{CornerRadius=UD(0,8)})
  mk("UIListLayout",pop,{Padding=UD(0,2)})
  mk("UIPadding",pop,{PaddingTop=UD(0,4),PaddingLeft=UD(0,4),PaddingRight=UD(0,4)})
  for i,opt in ipairs(options) do
   local on=(tostring(CFG[key])==opt)
   local b=mk("TextButton",pop,{Size=U2(1,0,0,30),BackgroundColor3=on and RV or PN,Text=opt,Font=F.GothamMedium,TextSize=11,TextColor3=on and PU or TX,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=i,ZIndex=501})
   mk("UICorner",b,{CornerRadius=UD(0,5)})
   mk("UIPadding",b,{PaddingLeft=UD(0,10)})
   conn(b.MouseButton1Click,function()
    CFG[key]=opt val.Text=opt saveCfg()
    pcall(function() pop:Destroy() end) ST.drop=nil
    if cb then pcall(cb,opt) end
   end)
  end
  ST.drop=pop
 end)
 return r
end
local function inputBox(par,label,get,set,ph,en,h)
 ord=ord+1
 local r=mk("Frame",par,{Size=U2(1,0,0,h or 76),BackgroundColor3=RW,LayoutOrder=ord,ZIndex=203})
 mk("UICorner",r,{CornerRadius=UD(0,8)})
 tx(mk("TextLabel",r,{Size=U2(1,-24,0,16),Position=U2(0,8,0,5),Text=label,Font=F.GothamMedium,TextSize=10,TextColor3=TX,ZIndex=204}),label,en or label)
 local initial=type(get)=="function" and get() or get
 local box=mk("TextBox",r,{Size=U2(1,-24,0,34),Position=U2(0,12,0,28),BackgroundColor3=PN,Text=initial or "",PlaceholderText=ph or "",PlaceholderColor3=MU,Font=F.Gotham,TextSize=11,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,MultiLine=false,ZIndex=204})
 mk("UICorner",box,{CornerRadius=UD(0,5)})
 mk("UIPadding",box,{PaddingLeft=UD(0,8)})
 conn(box.FocusLost,function() if ST.skipFocus or ST.rec then return end set(box.Text) end)
 return box
end
local function bind(par,label,key,en)
 local r=row(par,44)
 tx(lab(r,label),label,en or label)
 local b=mk("TextButton",r,{Size=U2(0,118,0,26),Position=U2(1,-124,.5,-13),BackgroundColor3=RV,Text=tostring(CFG[key]),Font=F.GothamBold,TextSize=10,TextColor3=PU,ZIndex=204})
 mk("UICorner",b,{CornerRadius=UD(0,5)})
 conn(b.MouseButton1Click,function()
  if ST.cap then ST.cap.btn.Text=tostring(CFG[ST.cap.field]) end
  ST.cap={field=key,btn=b}
  b.Text="..."
 end)
 return r
end
local function btn(par,label,fn,en)
 local r=row(par,44)
 tx(lab(r,label),label,en or label)
 mk("TextLabel",r,{Size=U2(0,16,1,0),Position=U2(1,-24,0,0),Text=">",Font=F.GothamBold,TextSize=13,TextColor3=PU,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=204})
 conn(r.MouseButton1Click,function() local ok,e=pcall(fn) if not ok then warn("[LnHub] "..tostring(e)) end end)
 return r
end
local function note(par,t,en)
 ord=ord+1
 local l=mk("TextLabel",par,{Size=U2(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=RW,Text=t,Font=F.Gotham,TextSize=10,TextColor3=MU,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,LayoutOrder=ord,ZIndex=203})
 mk("UICorner",l,{CornerRadius=UD(0,8)})
 mk("UIPadding",l,{PaddingLeft=UD(0,9),PaddingRight=UD(0,8),PaddingTop=UD(0,7),PaddingBottom=UD(0,7)})
 tx(l,t,en or t)
 return l
end

--// TOASTS
local hold=mk("Frame",gui,{Size=U2(0,250,0,240),Position=U2(1,-258,0,44),BackgroundTransparency=1,ZIndex=300})
mk("UIListLayout",hold,{Padding=UD(0,5)})
local tN=0
local function pushToast(a,b,d)
 tN=tN+1
 local f=mk("Frame",hold,{Size=U2(1,0,0,56),BackgroundColor3=PN,LayoutOrder=tN,ZIndex=300})
 mk("UICorner",f,{CornerRadius=UD(0,8)})
 mk("UIStroke",f,{Color=PU,Thickness=1,Transparency=.5})
 mk("Frame",f,{Size=U2(0,3,1,-12),Position=U2(0,0,0,6),BackgroundColor3=PU})
 mk("TextLabel",f,{Size=U2(1,-18,0,18),Position=U2(0,10,0,5),Text=tostring(a),Font=F.GothamBold,TextSize=10,TextColor3=PU})
 mk("TextLabel",f,{Size=U2(1,-18,0,26),Position=U2(0,10,0,23),Text=tostring(b),Font=F.Gotham,TextSize=9,TextColor3=TX,TextWrapped=true})
 task.delay(d or 3,function() pcall(function() f:Destroy() end) end)
end
ST.pushToast=pushToast

--// FECHAR DROP / CAPTURA
conn(UIS.InputBegan,function(i)
 if ST.drop then
  local pop=ST.drop
  local a=pop.AbsolutePosition s=pop.AbsoluteSize
  local mx,my=i.Position.X,i.Position.Y
  if not (mx>=a.X and mx<=a.X+s.X and my>=a.Y and my<=a.Y+s.Y) then
   pcall(function() pop:Destroy() end) ST.drop=nil
  end
 end
 if ST.cap then
  if i.UserInputType==EIT.MouseButton1 or i.UserInputType==EIT.Touch then
   ST.cap.btn.Text=tostring(CFG[ST.cap.field]) ST.cap=nil
   return
  end
  if i.UserInputType==EIT.Keyboard then
   ST.cap.btn.Text=i.KeyCode.Name CFG[ST.cap.field]=i.KeyCode.Name ST.cap=nil saveCfg()
  end
 end
end)

--// PAGINAS: AIMBOT / COMBAT / DEFENSE
local pgA=pages["Aimbot"]
sect(pgA,"AIMBOT","AIMBOT")
tog(pgA,"Enable Aimbot","Aim",nil,"Enable Aimbot")
drop(pgA,"Selection Mode","AimMode",{"FOV","Nearest"},nil,"Selection Mode")
slider(pgA,"FOV Radius","FOV",40,400,5,nil,"FOV Radius"," px")
tog(pgA,"Show FOV Circle","ShowCircle",nil,"Show FOV Circle")
drop(pgA,"Circle Color","CircleColor",{"Verde","Vermelho","Dourado","Azul","Roxo"},nil,"Circle Color")
slider(pgA,"Smooth","Smooth",1,20,1,nil,"Smooth")
slider(pgA,"Prediction","Prediction",0,0.5,0.005,nil,"Prediction")
drop(pgA,"Aim Part","AimPart",{"Head","Torso"},nil,"Aim Part")
tog(pgA,"Wall Check","WallCheck",nil,"Wall Check")
tog(pgA,"Team Check","TeamCheck",nil,"Team Check")
tog(pgA,"Friend Check","FriendCheck",nil,"Friend Check")
tog(pgA,"Target HUD","TargetHud",nil,"Target HUD")
tog(pgA,"Lock Camera","LockCam",nil,"Lock Camera")
tog(pgA,"Auto Rotate","Rotate",nil,"Auto Rotate")
note(pgA,"AIMBOT: LIGADO (toque p/ pausar) — o botão dentro do círculo pausa e retoma a mira.","AIMBOT: ON (tap to pause) — the button inside the circle pauses and resumes the aim.",60)

local pgC=pages["Combat"]
sect(pgC,"COMBAT","COMBAT")
tog(pgC,"Auto Click (M1)","M1",nil,"Auto Click (M1)")
slider(pgC,"M1 Range","M1Range",5,80,1,nil,"M1 Range")
tog(pgC,"M1 Only When Ken On","M1Ken",nil,"M1 Only When Ken On")
tog(pgC,"Auto Skill","AutoSkill",nil,"Auto Skill")
slider(pgC,"Skill Range","SkillRange",10,400,5,nil,"Skill Range")
slider(pgC,"Skill Delay","SkillDelay",0.1,1,0.05,nil,"Skill Delay")
inputBox(pgC,"Skill Keys",function() return CFG.SkillKeys end,function(t) CFG.SkillKeys=t saveCfg() end,"Z X C V F","Skill Keys",66)
tog(pgC,"Break Ken First","BreakKen",nil,"Break Ken First")
bind(pgC,"Ken Break Key","BreakKey","Ken Break Key")
tog(pgC,"Auto Change Weapon","AutoWeapon",nil,"Auto Change Weapon")
inputBox(pgC,"Preferred Weapons",function() return CFG.WeaponPref end,function(t) CFG.WeaponPref=t saveCfg() end,"Sabre, Dragon Sword","Preferred Weapons",66)
tog(pgC,"Flash Step","FlashStep",nil,"Flash Step")
slider(pgC,"Flash Distance","FlashDist",8,40,1,nil,"Flash Distance")
note(pgC,"As skills usam as teclas configuradas em ordem. 'Break Ken First' quebra a Observação antes de continuar o combo.","Skills use the configured keys in order. 'Break Ken First' breaks Observation before continuing the combo.",60)

local pgD=pages["Defense"]
sect(pgD,"DEFENSE","DEFENSE")
tog(pgD,"Dodge (Enemy skills)","Dodge",nil,"Dodge (Enemy skills)")
tog(pgD,"Target Only","DodgeTargetOnly",nil,"Target Only")
slider(pgD,"Dodge Distance","DodgeDist",10,300,5,nil,"Dodge Distance")
slider(pgD,"Watch Range","WatchRange",50,800,10,nil,"Watch Range")
slider(pgD,"Dodge Cooldown","DodgeCd",0.2,3,0.1,nil,"Dodge Cooldown")
tog(pgD,"Dodge Projectiles","DodgeProj",nil,"Dodge Projectiles")
note(pgD,"Detecta animações de skill de inimigos dentro do alcance e teleporta para o lado.","Detects enemy skill animations in range and teleports sideways.",52)

--// PAGINAS: VISUAL / MOVEMENT / MACRO
local pgV=pages["Visual"]
sect(pgV,"PLAYER ESP","PLAYER ESP")
tog(pgV,"Enable ESP","Esp",nil,"Enable ESP")
slider(pgV,"ESP Range","EspRange",80,1200,20,nil,"ESP Range"," st")
tog(pgV,"Show Name","EspName",nil,"Show Name")
tog(pgV,"Show Level","EspLevel",nil,"Show Level")
tog(pgV,"Show Health","EspHealth",nil,"Show Health")
tog(pgV,"Show Distance","EspDistance",nil,"Show Distance")
tog(pgV,"Player Outline","PlayerOutline",nil,"Player Outline")
sect(pgV,"FRUIT ESP","FRUIT ESP")
tog(pgV,"Fruit ESP","EspFruit",nil,"Fruit ESP")
tog(pgV,"Show Rarity","ShowRarity",nil,"Show Rarity")
tog(pgV,"Fruit Marker","FruitMarker",nil,"Fruit Marker")
drop(pgV,"Fruit Color","FruitColor",{"Dourado","Verde","Vermelho","Azul","Roxo"},nil,"Fruit Color")
sect(pgV,"NPC ESP","NPC ESP")
tog(pgV,"NPC ESP","EspNpc",nil,"NPC ESP")
tog(pgV,"NPC Marker","NpcMarker",nil,"NPC Marker")
drop(pgV,"NPC Color","NpcColor",{"Ciano","Dourado","Verde","Vermelho"},nil,"NPC Color")
sect(pgV,"CHEST ESP","CHEST ESP")
tog(pgV,"Chest ESP","EspChest",nil,"Chest ESP")
note(pgV,"Frutas aparecem como no jogo: nome, raridade e distância em studs. NPCs aparecem com o nome do jogo e distância em metros.","Fruits appear as in-game: name, rarity and distance in studs. NPCs appear with the in-game name and distance in meters.",60)

local pgM=pages["Movement"]
sect(pgM,"SPEED / JUMP","SPEED / JUMP")
tog(pgM,"Change WalkSpeed","SpeedOn",function(v) FN.applySpeed() end,"Change WalkSpeed")
slider(pgM,"WalkSpeed","Speed",16,500,1,function() FN.applySpeed() end,"WalkSpeed")
tog(pgM,"Change JumpPower","JumpOn",function(v) FN.applyJump() end,"Change JumpPower")
slider(pgM,"JumpPower","Jump",50,300,5,function() FN.applyJump() end,"JumpPower")
sect(pgM,"DASH / FLASH","DASH / FLASH")
tog(pgM,"Custom Dash","DashOn",nil,"Custom Dash")
slider(pgM,"Dash Length","DashLen",20,250,5,nil,"Dash Length")
tog(pgM,"Infinite Jump","InfJump",nil,"Infinite Jump")
sect(pgM,"MOVE","MOVE")
tog(pgM,"Walk On Water","Water",nil,"Walk On Water")
tog(pgM,"Noclip","Noclip",function(v) FN.noclip(v) end,"Noclip")
tog(pgM,"Fly","Fly",function(v) FN.fly(v) end,"Fly")
slider(pgM,"Fly Speed","FlySpeed",20,600,5,nil,"Fly Speed")
sect(pgM,"AUTO","AUTO")
tog(pgM,"Auto Turn On Buso","AutoBuso",function(v) FN.autoBuso(v) end,"Auto Turn On Buso")
tog(pgM,"Auto Turn On Ken","AutoKen",function(v) FN.autoKen(v) end,"Auto Turn On Ken")
tog(pgM,"Auto Turn On V3","AutoV3",function(v) FN.autoV3(v) end,"Auto Turn On V3")
tog(pgM,"Auto Turn On V4","AutoV4",function(v) FN.autoV4(v) end,"Auto Turn On V4")
tog(pgM,"Auto Enable PvP","AutoPvp",function(v) if v then FN.clickPvp() end end,"Auto Enable PvP")
sect(pgM,"AUTO QUEST","AUTO QUEST")
tog(pgM,"Auto Quest (Voa até as missões)","AutoQuest",nil,"Auto Quest (Fly To Missions)")
note(pgM,"Ativa o Fly, encontra os NPCs de missão no mapa, voa até cada um, interage e repete em todas as missões até você desligar.","Enables Fly, finds quest NPCs on the map, flies to each one, interacts and repeats for all quests until you turn it off.",60)
note(pgM,"A velocidade é reaplicada quando o jogo tenta redefini-la. Os autos de Buso/Ken/V3/V4 pressionam a tecla ao ativar e ao reviver.","Speed is reapplied when the game tries to reset it. Buso/Ken/V3/V4 autos press the key when enabled and on respawn.",60)

local pgK=pages["Macro"]
sect(pgK,"RECORDING","RECORDING")
bind(pgK,"Record Key","RecordKey","Record Key")
bind(pgK,"Play Key","PlayKey","Play Key")
btn(pgK,"Record / Stop",function() FN.record() end,"Record / Stop")
btn(pgK,"Play / Stop",function() FN.play() end,"Play / Stop")
sect(pgK,"SLOTS","SLOTS")
drop(pgK,"Macro Slot","MacroSlot",{"1","2","3","4","5"},function() FN.refreshSlot() end,"Macro Slot")
local mb=inputBox(pgK,"Paste a Macro Here","",function(t) MSLOTS[tonumber(CFG.MacroSlot) or 1]=t saveCfg() end,"0 M1 2 | 1 Z | 2 X | 1 C","Paste a Macro Here",80)
ST.macroBox=mb
slider(pgK,"Macro Speed","MacroSpeed",0.25,3,0.25,nil,"Macro Speed","x")
tog(pgK,"Macro Loop","MacroLoop",nil,"Macro Loop")
tog(pgK,"Stop Without Target","MacroStopNoTarget",nil,"Stop Without Target")
btn(pgK,"Clear Slot",function() FN.clearSlot() end,"Clear Slot")
btn(pgK,"Copy Selected Slot",function() FN.copySlot() end,"Copy Selected Slot")
btn(pgK,"Save to selected Slot",function() FN.saveSlot() end,"Save to selected Slot")
note(pgK,"Formato do vídeo: 0 M1 2 | 1 Z | 2 X | 1 C. Ajuste a velocidade para diminuir o delay dos cliques.","Video format: 0 M1 2 | 1 Z | 2 X | 1 C. Adjust speed to reduce click delay.",56)

--// PAGINAS: SETTINGS / INFO
local pgS=pages["Settings"]
sect(pgS,"HUD","HUD")
tog(pgS,"Show HUD","ShowHud",function(v) if ST.hud then ST.hud.Visible=v end end,"Show HUD")
tog(pgS,"Show FPS","ShowFps",nil,"Show FPS")
tog(pgS,"Show Ping","ShowPing",nil,"Show Ping")
tog(pgS,"Show Clock","ShowClock",nil,"Show Clock")
slider(pgS,"HUD Transparency","HudAlpha",0,0.9,0.05,function() if ST.hud then ST.hud.BackgroundTransparency=CFG.HudAlpha end end,"HUD Transparency")
sect(pgS,"INTERFACE","INTERFACE")
slider(pgS,"Menu Size","MenuSize",0.7,1.3,0.05,function(v) panel.Size=U2(0,330*v,1,-20) end,"Menu Size","x")
drop(pgS,"Language","Lang",{"Português","English"},function() applyLang() end,"Language")
tog(pgS,"Notifications","Notify",nil,"Notifications")
sect(pgS,"SESSION","SESSION")
tog(pgS,"Anti AFK","AntiAfk",nil,"Anti AFK")
tog(pgS,"Rejoin","Rejoin",nil,"Rejoin")
tog(pgS,"FPS Boost","FpsBoost",function(v) FN.fpsBoost(v) end,"FPS Boost")
sect(pgS,"SYSTEM","SYSTEM")
btn(pgS,"Save Settings",function() saveCfg() notify("Ln HUB",T("Configurações salvas","Settings saved"),2) end,"Save Settings")
btn(pgS,"Copy Loader",function()
 local s='loadstring(game:HttpGet("https://raw.githubusercontent.com/Yuzorap53673gls/neter/main/LnHub.Full.min.lua"))()'
 if type(setclipboard)=="function" then pcall(setclipboard,s) notify("Ln HUB",T("Loader copiado","Loader copied"),2) else notify("Ln HUB",s,6) end
end,"Copy Loader")
btn(pgS,"Unload Script",function() if Store.LNHUB_STOP then pcall(Store.LNHUB_STOP) end end,"Unload Script")
note(pgS,"Tudo fica salvo em LnHub.json. Toque no botão L para abrir/fechar o menu.","Everything is saved to LnHub.json. Tap the L button to open/close the menu.",52)

local pgI=pages["Info"]
local infoLogo=mk("ImageLabel",pgI,{Size=U2(1,-30,0,160),BackgroundTransparency=1,Image="",ScaleType=Enum.ScaleType.Fit,LayoutOrder=ord})
ord=ord+1
ST.infoLogo=infoLogo
sect(pgI,"LN HUB","LN HUB")
tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="Versão 1.0  •  Blox Fruits  •  Mobile",Font=F.GothamMedium,TextSize=10,TextColor3=MU,LayoutOrder=ord}),"Versão 1.0  •  Blox Fruits  •  Mobile","Version 1.0  •  Blox Fruits  •  Mobile")
ord=ord+1
ST.infoFps=tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="FPS: --",Font=F.GothamBold,TextSize=11,TextColor3=PU,LayoutOrder=ord}),"FPS: --","FPS: --")
ord=ord+1
ST.infoPing=tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="Ping: --",Font=F.GothamBold,TextSize=11,TextColor3=PU,LayoutOrder=ord}),"Ping: --","Ping: --")
ord=ord+1
ST.infoPlayers=tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="Jogadores: --",Font=F.GothamBold,TextSize=11,TextColor3=PU,LayoutOrder=ord}),"Jogadores: --","Players: --")
ord=ord+1
ST.infoTarget=tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="Alvo: nenhum",Font=F.GothamBold,TextSize=11,TextColor3=PU,LayoutOrder=ord}),"Alvo: nenhum","Target: none")
ord=ord+1
sect(pgI,"CONTROLES","CONTROLES")
note(pgI,"Toque no botão L para abrir o menu. Toque no botão AIMBOT dentro do círculo verde para pausar/retomar. Toque em Pausar no HUD para pausar o script.","Tap the L button to open the menu. Tap the AIMBOT button inside the green circle to pause/resume aim. Tap Pausar on the HUD to pause the script.",60)
note(pgI,"Feito para Blox Fruits. Use com responsabilidade.","Made for Blox Fruits. Use responsibly.",40)

--// RUNTIME: HUD / CIRCULO / AIMBOT / ESP / ALVO
local function runAimEsp()
  local function cam() return workspace.CurrentCamera end
  local function refreshHud()
    if not ST.hud then return end
    ST.hud.Visible=CFG.ShowHud
    ST.hud.BackgroundTransparency=CFG.HudAlpha
  end
  FN.refreshHud=refreshHud
  pcall(refreshHud)

  local CCOL={Verde=C(60,220,255),Vermelho=C(255,60,60),Dourado=GD,Azul=C(70,150,255),Roxo=PU}
  local circle=mk("Frame",gui,{Size=U2(0,180,0,180),Position=U2(.5,-90,.5,-90),BackgroundTransparency=1,ZIndex=50,Visible=false})
  ST.circle=circle
  local circleStroke=mk("UIStroke",circle,{Color=CCOL[CFG.CircleColor] or C(60,220,255),Thickness=2,Transparency=.25})
  mk("UICorner",circle,{CornerRadius=UD(1,0)})
  local aimBtn=mk("TextButton",circle,{Size=U2(0,190,0,26),Position=U2(.5,-95,.5,-13),BackgroundColor3=C(110,60,160),Text="AIMBOT: LIGADO (toque p/ pausar)",Font=F.GothamBold,TextSize=8,TextColor3=TX,ZIndex=51})
  mk("UICorner",aimBtn,{CornerRadius=UD(1,0)})
  aimBtn.MouseButton1Click:Connect(function()
    CFG.Aim=not CFG.Aim
    saveCfg()
    aimBtn.Text=CFG.Aim and "AIMBOT: LIGADO (toque p/ pausar)" or "AIMBOT: PAUSADO (toque p/ ligar)"
    aimBtn.BackgroundColor3=CFG.Aim and C(110,60,160) or C(90,50,60)
    notify("Ln HUB",CFG.Aim and "Aimbot ligado" or "Aimbot pausado",2)
  end)

  local function partOf(c)
    if not c then return nil end
    if CFG.AimPart=="Torso" then return c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart") end
    return c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
  end
  FN.partOf=partOf
  local function validTarget(p)
    if p==LP then return false end
    local c=p.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if not h or h.Health<=0 then return false end
    if CFG.TeamCheck and p.Team and LP.Team and p.Team==LP.Team then return false end
    if CFG.FriendCheck then
      local fr=false
      pcall(function() fr=p:IsFriendsWith(LP.UserId) end)
      if fr then return false end
    end
    return true
  end
  FN.validTarget=validTarget
  local function wallClear(from,part,targetChar)
    if not CFG.WallCheck then return true end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    local ex={}
    if LP.Character then table.insert(ex,LP.Character) end
    if targetChar then table.insert(ex,targetChar) end
    params.FilterDescendantsInstances=ex
    return workspace:Raycast(from,part.Position-from,params)==nil
  end
  local function findTarget()
    local c=cam()
    if not c then return nil end
    if ST.locked then
      if validTarget(ST.locked) then return ST.locked end
      ST.locked=nil
    end
    if ST.target and CFG.Sticky and validTarget(ST.target) then return ST.target end
    local vp=c.ViewportSize
    local center=Vector2.new(vp.X*.5,vp.Y*.5)
    local fovPx=tonumber(CFG.FOV) or 140
    local best,bestScore=nil,math.huge
    for _,p in ipairs(P:GetPlayers()) do
      if validTarget(p) then
        local part=partOf(p.Character)
        if part then
          local sp,on,dp=c:WorldToScreenPoint(part.Position)
          if on and dp>0 then
            local dpx=(Vector2.new(sp.X,sp.Y)-center).Magnitude
            local d3=(part.Position-c.CFrame.Position).Magnitude
            local ok=true
            if CFG.AimMode=="FOV" and dpx>fovPx then ok=false end
            if CFG.AimMode=="Nearest" and d3>600 then ok=false end
            if ok and not wallClear(c.CFrame.Position,part,p.Character) then ok=false end
            if ok then
              local score=(CFG.AimMode=="Nearest") and d3 or dpx
              if score<bestScore then bestScore=score best=p end
            end
          end
        end
      end
    end
    return best
  end
  FN.findTarget=findTarget

  --// MARCA DO ALVO (vermelha) E TARGET HUD
  local mark=nil
  local hudFrame=nil
  local function buildTargetHud()
    if hudFrame then return end
    hudFrame=mk("Frame",gui,{Size=U2(0,240,0,74),Position=U2(0,12,1,-92),BackgroundColor3=PN,Visible=false,ZIndex=60})
    mk("UICorner",hudFrame,{CornerRadius=UD(0,9)})
    mk("UIStroke",hudFrame,{Color=GD,Thickness=1,Transparency=.4})
    mk("TextLabel",hudFrame,{Size=U2(1,-18,0,18),Position=U2(0,9,0,5),Name="Nm",Text="",Font=F.GothamBold,TextSize=12,TextColor3=TX})
    mk("TextLabel",hudFrame,{Size=U2(1,-18,0,14),Position=U2(0,9,0,24),Name="Inf",Text="",Font=F.Gotham,TextSize=10,TextColor3=MU})
    mk("TextLabel",hudFrame,{Size=U2(1,-18,0,14),Position=U2(0,9,0,40),Name="Stat",Text="",Font=F.GothamBold,TextSize=10,TextColor3=GD})
    local bg=mk("Frame",hudFrame,{Size=U2(1,-18,0,5),Position=U2(0,9,0,60),BackgroundColor3=C(60,50,60),Name="Bg"})
    mk("Frame",bg,{Size=U2(1,0,1,0),BackgroundColor3=AC,Name="Fill"})
    ST.hudFrame=hudFrame
  end
  local function updateTargetHud(t)
    buildTargetHud()
    if not CFG.TargetHud or not t or not validTarget(t) then hudFrame.Visible=false return end
    local c=t.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    local root=c and c:FindFirstChild("HumanoidRootPart")
    local me=hrp()
    local d=(me and root) and math.floor((me.Position-root.Position).Magnitude) or 0
    local pv=FN.plrPvp(t)
    local ken=FN.plrKen(t)
    hudFrame.Visible=true
    hudFrame.Nm.Text=t.DisplayName
    hudFrame.Inf.Text="@"..t.Name.."  •  Lv "..FN.plrLevel(t).."  •  "..FN.islandOf(root and root.Position or Vector3.zero).."  •  "..d.." st"
    hudFrame.Stat.Text="PvP: "..(pv==true and "ON" or pv==false and "OFF" or "?").."   Ken: "..(ken==true and "ON" or ken==false and "OFF" or "?")
    local hp=h and math.clamp(h.Health/math.max(h.MaxHealth,1),0,1) or 0
    hudFrame.Bg.Fill.Size=U2(hp,0,1,0)
  end

  conn(RS.RenderStepped,function(dt)
    if not Store.LNHUB_RUNNING then return end
    if ST.hudTxt and ST.hudTxt.Parent then
      local s=CFG.HubName.."  |  "
      if CFG.ShowFps then s=s..math.floor(ST.fps).." FPS  |  " end
      if CFG.ShowPing then s=s..math.floor(ST.ping).." ms  |  " end
      if CFG.ShowClock then s=s..os.date("%H:%M") end
      ST.hudTxt.Text=s
    end
    ST.fps=ST.fps*.9+(1/math.max(dt,.0001))*.1
    circleStroke.Color=CCOL[CFG.CircleColor] or C(60,220,255)
    circle.Visible=(CFG.Aim and CFG.ShowCircle)
    if circle.Visible then
      local r=math.clamp(tonumber(CFG.FOV) or 140,20,800)
      circle.Size=U2(0,r*2,0,r*2)
      circle.Position=U2(.5,-r,.5,-r)
      aimBtn.Position=U2(.5,-95,.5,-r-13)
    end
    if CFG.Aim and not CFG.Paused then
      local t=findTarget()
      ST.target=t
      if t and validTarget(t) then
        local c=cam()
        local part=partOf(t.Character)
        if c and part then
          local pos=part.Position
          local pr=tonumber(CFG.Prediction) or 0
          if pr>0 then pos=pos+part.AssemblyLinearVelocity*pr end
          local want=CFrame.lookAt(c.CFrame.Position,pos)
          if CFG.LockCam then
            c.CFrame=want
          else
            local k=math.clamp(tonumber(CFG.Smooth) or 5,1,20)
            c.CFrame=c.CFrame:Lerp(want,math.clamp(1-math.exp(-dt*(18/k)),0,1))
          end
          if CFG.Rotate then
            local me=hrp()
            if me then
              local flat=Vector3.new(pos.X,me.Position.Y,pos.Z)
              if (flat-me.Position).Magnitude>0.15 then
                me.CFrame=CFrame.new(me.Position)*CFrame.lookAt(me.Position,flat).Rotation
              end
            end
          end
        end
      end
    end
  end)

  task.spawn(function()
    while Store.LNHUB_RUNNING and gui.Parent do
      if mark then
        if not CFG.Aim or not ST.target or not validTarget(ST.target) then
          pcall(function() mark:Destroy() end) mark=nil
        elseif mark.Parent~=ST.target.Character then
          pcall(function() mark:Destroy() end) mark=nil
        end
      end
      if CFG.Aim and ST.target and validTarget(ST.target) and ST.target.Character then
        if not mark then
          mark=Instance.new("Highlight")
          mark.Name="LNHUB_MARK"
          mark.FillTransparency=1
          mark.OutlineTransparency=0
          mark.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
          mark.Parent=ST.target.Character
        end
        pcall(function() mark.OutlineColor=C(255,60,60) mark.Enabled=true end)
      end
      pcall(updateTargetHud,ST.target)
      task.wait(.12)
    end
  end)
  task.spawn(function()
    while Store.LNHUB_RUNNING do
      pcall(function() ST.ping=math.floor((LP:GetNetworkPing() or 0)*1000) end)
      if ST.infoFps and ST.infoFps.Parent then
        ST.infoFps.Text="FPS: "..math.floor(ST.fps)
        ST.infoPing.Text="Ping: "..math.floor(ST.ping).." ms"
        ST.infoPlayers.Text=T("Jogadores: ","Players: ")..#P:GetPlayers()
        ST.infoTarget.Text=T("Alvo: ","Target: ")..(ST.target and ST.target.DisplayName or T("nenhum","none"))
      end
      task.wait(.6)
    end
  end)

  --// ESP: FRUTAS / NPC / BAUS / JOGADORES
  local function rarityOf(name)
    local n=string.lower(name)
    if hasWord(n,{"mythic","mítica","kitsune","dragon","yeti"}) then return "Mythic" end
    if hasWord(n,{"legendary","lendária","dough","venom","shadow","control","spirit"}) then return "Legendary" end
    if hasWord(n,{"epic","épica","portal","rumble","blizzard","gravity","mammoth","trex"}) then return "Epic" end
    if hasWord(n,{"rare","rara","ice","light","magma","buddha","phoenix","sound"}) then return "Rare" end
    return "Common"
  end
  local function makeLabel(txt,col)
    local bg=Instance.new("BillboardGui")
    bg.Name="LNHUB_ESP"
    bg.Size=U2(0,200,0,24)
    bg.AlwaysOnTop=true
    bg.MaxDistance=1500
    bg.LightInfluence=0
    local l=mk("TextLabel",bg,{Size=U2(1,0,1,0),BackgroundColor3=PN,BackgroundTransparency=.3,Text=txt,Font=F.GothamBold,TextSize=10,TextColor3=col or GD,TextXAlignment=Enum.TextXAlignment.Center})
    mk("UICorner",l,{CornerRadius=UD(0,5)})
    return bg,l
  end
  local ESPCOL={Dourado=GD,Verde=GR,Vermelho=AC,Azul=C(70,150,255),Roxo=PU,Ciano=CY}
  local function espStep()
    local me=hrp()
    if not me then return end
    local seen={}
    for _,o in ipairs(workspace:GetDescendants()) do
      local nm=string.lower(o.Name)
      local isFruit=false
      local isChest=false
      local isNpc=false
      if CFG.EspFruit and (o:IsA("Tool") or o:IsA("Model") or o:IsA("BasePart")) then
        if hasWord(nm,FRUITS) and not hasWord(nm,{"dealer","npc","vendor","shop"}) then
          local par=o.Parent
          if not par or not (par:IsA("Player") or hasWord(par.Name,{"backpack","playergui","npc"})) then isFruit=true end
        end
      end
      if CFG.EspChest and (o:IsA("Model") or o:IsA("BasePart")) then
        if string.find(nm,"chest",1,true) or string.find(nm,"bau",1,true) or string.find(nm,"baú",1,true) then isChest=true end
      end
      if CFG.EspNpc and (o:IsA("Model") or o:IsA("BasePart")) then
        local h=o:FindFirstChildOfClass("Humanoid")
        if h then
          local isPlayer=false
          for _,p in ipairs(P:GetPlayers()) do if p.Character==o then isPlayer=true break end end
          if not isPlayer then isNpc=true end
        end
      end
      if isFruit or isChest or isNpc then
        local part=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
        if part then
          local d=(part.Position-me.Position).Magnitude
          if d<=(tonumber(CFG.EspRange) or 500) then
            seen[o]=true
            local txt
            local col
            if isFruit then
              local r=CFG.ShowRarity and (" ["..rarityOf(o.Name).."]") or ""
              local dist=CFG.ShowDistance and (" • "..math.floor(d).." studs") or ""
              txt=o.Name..r..dist
              col=ESPCOL[CFG.FruitColor] or GD
              if CFG.ShowRarity then
                local rr=rarityOf(o.Name)
                col=RARITY[rr] or col
              end
            elseif isChest then
              txt="Chest • "..math.floor(d).." studs"
              col=GD
            else
              txt=o.Name..(CFG.ShowDistance and (" • "..math.floor(d).."m") or "")
              col=ESPCOL[CFG.NpcColor] or CY
            end
            local e=ST.esp[o]
            if not e or e.txt~=txt then
              if e and e.bg then pcall(function() e.bg:Destroy() end) end
              if e and e.hl then pcall(function() e.hl:Destroy() end) end
              local bg,l=makeLabel(txt,col)
              bg.Parent=part
              e={bg=bg,txt=txt}
              if isNpc and CFG.NpcMarker then
                local hl=Instance.new("Highlight")
                hl.Name="LNHUB_NPC"
                hl.FillTransparency=1
                hl.OutlineColor=col
                hl.OutlineTransparency=.3
                hl.Parent=o
                e.hl=hl
              end
              ST.esp[o]=e
            end
          end
        end
      end
    end
    for o,e in pairs(ST.esp) do
      if not seen[o] then
        if e.bg then pcall(function() e.bg:Destroy() end) end
        if e.hl then pcall(function() e.hl:Destroy() end) end
        ST.esp[o]=nil
      end
    end
  end
  task.spawn(function() while Store.LNHUB_RUNNING and not CFG.Paused do pcall(espStep) task.wait(.4) end end)
  FN.espStep=espStep
end
runAimEsp()

--// RUNTIME: COMBATE / DEFESA / MOVIMENTO / FLY / AUTO MISSAO / AUTOS
local function runCombatMove()
  local function distTo(p)
    local me=hrp()
    local c=p and p.Character
    local r=c and c:FindFirstChild("HumanoidRootPart")
    if not me or not r then return nil end
    return (me.Position-r.Position).Magnitude,r
  end
  local function equipBest(force)
    local c=LP.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    local current=c:FindFirstChildWhichIsA("Tool")
    if current and not force then return false end
    local bp=LP:FindFirstChild("Backpack")
    if not bp then return false end
    local list={}
    for _,t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then table.insert(list,t) end end
    if #list==0 then return false end
    local pref={}
    for w in string.gmatch(tostring(CFG.WeaponPref or ""),"[^,]+") do table.insert(pref,trim(w):lower()) end
    local function score(t)
      local n=string.lower(t.Name)
      for i,w in ipairs(pref) do if w~="" and string.find(n,w,1,true) then return i end end
      if string.find(n,"sword",1,true) or string.find(n,"blade",1,true) or string.find(n,"saber",1,true) then return 20 end
      return 30
    end
    table.sort(list,function(a,b) return score(a)<score(b) end)
    local best=list[1]
    if force and current then
      local ok=pcall(function() h:UnequipTools() end)
      if not ok then return false end
      task.wait(.05)
    end
    return pcall(function() h:EquipTool(best) end)
  end
  local function skillKeys()
    local keys={}
    for k in string.gmatch(tostring(CFG.SkillKeys or "Z X C V F"),"%S+") do table.insert(keys,k) end
    if #keys==0 then keys={"Z","X","C","V","F"} end
    return keys
  end
  FN.skillKeys=skillKeys
  local function snapAim()
    local t=ST.target
    local c=workspace.CurrentCamera
    if not t or not FN.validTarget(t) or not c then return end
    local part=FN.partOf(t.Character)
    if not part then return end
    local pos=part.Position
    local pr=tonumber(CFG.Prediction) or 0
    if pr>0 then pos=pos+part.AssemblyLinearVelocity*pr end
    pcall(function() c.CFrame=CFrame.lookAt(c.CFrame.Position,pos) end)
  end

  --// COMBATE
  task.spawn(function()
    while Store.LNHUB_RUNNING and not CFG.Paused do
      pcall(function()
        local t=ST.target
        if t and FN.validTarget(t) then
          local d,root=distTo(t)
          local me=hrp()
          if d and root and me then
            if CFG.M1 and d<=(tonumber(CFG.M1Range) or 25) then
              local go=true
              if CFG.M1Ken and FN.plrKen(LP)==false then go=false end
              if go and os.clock()-ST.lastM1>0.12 then
                ST.lastM1=os.clock()
                snapAim()
                FN.m1()
              end
            end
            if CFG.AutoSkill and d<=(tonumber(CFG.SkillRange) or 100) and os.clock()-ST.lastSkill>=(tonumber(CFG.SkillDelay) or .25) then
              ST.lastSkill=os.clock()
              snapAim()
              if CFG.BreakKen and FN.plrKen(t)==true then
                FN.press(CFG.BreakKey)
              else
                local keys=skillKeys()
                ST.skillIdx=((ST.skillIdx or 0)%#keys)+1
                FN.press(keys[ST.skillIdx])
              end
            end
            if CFG.AutoWeapon and d<=(tonumber(CFG.SkillRange) or 100) and os.clock()-(ST.lastAuto or 0)>1.6 then
              ST.lastAuto=os.clock()
              pcall(equipBest,true)
            end
            if CFG.FlashStep and d>(tonumber(CFG.FlashDist) or 14) and d<90 and os.clock()-(ST.flashT or 0)>.45 then
              ST.flashT=os.clock()
              local dir=root.Position-me.Position
              dir=Vector3.new(dir.X,0,dir.Z)
              if dir.Magnitude>.5 then
                dir=dir.Unit
                local dest=root.Position-dir*(tonumber(CFG.FlashDist) or 14)
                pcall(function() me.CFrame=CFrame.new(dest+Vector3.new(0,2.5,0))*me.CFrame.Rotation end)
              end
            end
          end
        end
      end)
      task.wait(.04)
    end
  end)

  --// DEFESA
  local EX={"idle","run","walk","jump","fall","swim","climb","sit","lay","death","equip","unequip","tool","pose","emote"}
  local function animDanger(p)
    local c=p.Character
    if not c then return false end
    local h=c:FindFirstChildOfClass("Humanoid")
    local an=h and h:FindFirstChildOfClass("Animator")
    if not an then return false end
    local ok,list=pcall(function() return an:GetPlayingAnimationTracks() end)
    if not ok or type(list)~="table" then return false end
    for _,tr in ipairs(list) do
      local a=nil
      pcall(function() a=tr.Animation end)
      local nm=string.lower((a and a.Name) or "")
      if nm~="" then
        local bad=false
        for _,w in ipairs(EX) do if string.find(nm,w,1,true) then bad=true break end end
        if not bad then
          local tp=0
          pcall(function() tp=tr.TimePosition end)
          if tp<.2 then return true end
        end
      end
    end
    return false
  end
  local function tryDodge()
    local now=os.clock()
    if now-(ST.lastDodge or 0)<(tonumber(CFG.DodgeCd) or 1) then return end
    local me=hrp()
    if not me then return end
    local best,bd=nil,math.huge
    for _,p in ipairs(P:GetPlayers()) do
      if p~=LP and FN.validTarget(p) then
        if (not CFG.DodgeTargetOnly) or p==ST.target then
          local d,root=distTo(p)
          if d and root and d<=(tonumber(CFG.WatchRange) or 150) and d<bd and animDanger(p) then bd=d best=root end
        end
      end
    end
    if not best then return end
    ST.lastDodge=now
    local dir=me.Position-best.Position
    dir=Vector3.new(dir.X,0,dir.Z)
    if dir.Magnitude<1 then dir=Vector3.new(1,0,0) end
    dir=dir.Unit
    local side=Vector3.new(-dir.Z,0,dir.X)
    local dest=me.Position+side*(tonumber(CFG.DodgeDist) or 90)+dir*6
    pcall(function() me.CFrame=CFrame.new(dest+Vector3.new(0,3,0))*me.CFrame.Rotation end)
  end
  local PROJ={"projectile","bullet","beam","rocket","kame","fireball","sphere","orb","missile","wave","bomb","shot","blast"}
  local function projStep()
    local me=hrp()
    if not me then return end
    for _,o in ipairs(workspace:GetChildren()) do
      if o~=LP.Character and o~=workspace.CurrentCamera then
        if hasWord(o.Name,PROJ) then
          local base=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
          if base and (base.Position-me.Position).Magnitude<=(tonumber(CFG.WatchRange) or 150) then tryDodge() return end
        end
      end
    end
  end
  task.spawn(function()
    while Store.LNHUB_RUNNING and not CFG.Paused do
      if CFG.Dodge then pcall(tryDodge) end
      if CFG.DodgeProj then pcall(projStep) end
      task.wait(.14)
    end
  end)

  --// MOVIMENTO / FLY
  local function applySpeed()
    local h=hum()
    if not h then return end
    h.WalkSpeed=CFG.SpeedOn and math.clamp(tonumber(CFG.Speed) or 200,1,1000) or (ST.baseSpeed or 16)
  end
  FN.applySpeed=applySpeed
  local function applyJump()
    local h=hum()
    if not h then return end
    if CFG.JumpOn then
      h.UseJumpPower=true
      h.JumpPower=math.clamp(tonumber(CFG.Jump) or 100,1,500)
    elseif ST.baseJump and ST.baseJump>0 then
      h.UseJumpPower=true
      h.JumpPower=ST.baseJump
    end
  end
  FN.applyJump=applyJump
  local function watchSpeed()
    if ST.speedConn then pcall(function() ST.speedConn:Disconnect() end) ST.speedConn=nil end
    local h=hum()
    if not h then return end
    pcall(function()
      ST.speedConn=h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if Store.LNHUB_RUNNING and CFG.SpeedOn and h.Parent then
          local want=math.clamp(tonumber(CFG.Speed) or 200,1,1000)
          if math.abs(h.WalkSpeed-want)>0.5 then h.WalkSpeed=want end
        end
      end)
    end)
  end
  local function noclip(on)
    local c=LP.Character
    if not c then return end
    if on then
      for _,p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
          if p.CanCollide then ST.ncSaved[p]=true end
          p.CanCollide=false
        end
      end
    else
      for p in pairs(ST.ncSaved) do if p and p.Parent then pcall(function() p.CanCollide=true end) end end
      ST.ncSaved={}
    end
  end
  FN.noclip=noclip
  local function setFlyVel(v)
    if not ST.flyObj then return end
    pcall(function()
      if ST.flyObj:IsA("LinearVelocity") then ST.flyObj.VectorVelocity=v else ST.flyObj.Velocity=v end
    end)
  end
  local function fly(on)
    if on==nil then on=CFG.Fly end
    if on then
      local me=hrp()
      local h=hum()
      if not me or not h then CFG.Fly=false return end
      if ST.flyObj then pcall(function() ST.flyObj:Destroy() end) ST.flyObj=nil end
      local ok=pcall(function()
        local att=Instance.new("Attachment")
        att.Name="LNHUB_FlyAtt"
        att.Parent=me
        local lv=Instance.new("LinearVelocity")
        lv.Name="LNHUB_Fly"
        lv.Attachment0=att
        lv.MaxForce=100000
        lv.VectorVelocity=Vector3.zero
        lv.Parent=me
        ST.flyObj=lv
      end)
      if not ok or not ST.flyObj then
        pcall(function()
          local bv=Instance.new("BodyVelocity")
          bv.Name="LNHUB_Fly"
          bv.MaxForce=Vector3.new(1e5,1e5,1e5)
          bv.Velocity=Vector3.zero
          bv.Parent=me
          ST.flyObj=bv
        end)
      end
      h.PlatformStand=true
    else
      if ST.flyObj then pcall(function() ST.flyObj:Destroy() end) ST.flyObj=nil end
      local me=hrp()
      if me then pcall(function() local a=me:FindFirstChild("LNHUB_FlyAtt") if a then a:Destroy() end end) end
      local h=hum()
      if h then
        h.PlatformStand=false
        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
      end
    end
  end
  FN.fly=fly
  conn(RS.RenderStepped,function()
    if not Store.LNHUB_RUNNING then return end
    if CFG.SpeedOn then
      local h=hum()
      local want=math.clamp(tonumber(CFG.Speed) or 200,1,1000)
      if h and h.Parent and math.abs(h.WalkSpeed-want)>.5 then h.WalkSpeed=want end
    end
    if CFG.Fly then
      if not ST.flyObj or not ST.flyObj.Parent then
        pcall(fly,true)
      else
        local h=hum()
        local dir=Vector3.zero
        if ST.flyTarget and (ST.flyTarget.Position-hrp().Position).Magnitude>5 then
          local dest=ST.flyTarget.Position+Vector3.new(0,ST.flyHeight or 16,0)
          dir=(dest-hrp().Position).Unit
        else
          ST.flyTarget=nil
          if h then local md=h.MoveDirection if md.Magnitude>.1 then dir=dir+md end end
          if UIS:IsKeyDown(KC.Space) or ST.flyUp then dir=dir+Vector3.new(0,1,0) end
          if UIS:IsKeyDown(KC.LeftShift) or ST.flyDown then dir=dir-Vector3.new(0,1,0) end
        end
        setFlyVel(dir.Magnitude>0 and dir.Unit*(tonumber(CFG.FlySpeed) or 120) or Vector3.zero)
      end
    end
  end)

  local function waterStep()
    local me=hrp()
    local h=hum()
    if not me or not h or h.Health<=0 then return end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={LP.Character}
    local r=workspace:Raycast(me.Position+Vector3.new(0,60,0),Vector3.new(0,-160,0),params)
    local y=r and r.Material==Enum.Material.Water and r.Position.Y or nil
    if not y then
      for _,o in ipairs(workspace:GetChildren()) do
        if o:IsA("BasePart") and string.find(string.lower(o.Name),"water",1,true) and (o.Position-me.Position).Magnitude<=180 then y=o.Position.Y+o.Size.Y*.5 break end
      end
    end
    if y then
      local target=y+2.5
      if me.Position.Y<target+1.5 then
        pcall(function()
          me.CFrame=CFrame.new(me.Position.X,target,me.Position.Z)*me.CFrame.Rotation
          me.AssemblyLinearVelocity=Vector3.new(me.AssemblyLinearVelocity.X,0,me.AssemblyLinearVelocity.Z)
        end)
      end
    end
  end

  --// AUTO MISSAO: pega a missao e vai voando ate todas
  local QUESTWORDS={"quest","mission","missão","missao","npc","dealer","giver"}
  local function findQuestNpcs()
    local out={}
    local me=hrp()
    for _,o in ipairs(workspace:GetDescendants()) do
      if o:IsA("Model") then
        local h=o:FindFirstChildOfClass("Humanoid")
        local nm=string.lower(o.Name)
        if h and hasWord(nm,QUESTWORDS) then
          local isPlayer=false
          for _,p in ipairs(P:GetPlayers()) do if p.Character==o then isPlayer=true break end end
          if not isPlayer then
            local root=o:FindFirstChild("HumanoidRootPart") or o:FindFirstChildWhichIsA("BasePart",true)
            if root then
              local d=me and (root.Position-me.Position).Magnitude or 0
              table.insert(out,{obj=o,root=root,d=d,name=o.Name})
            end
          end
        end
      end
    end
    table.sort(out,function(a,b) return a.d<b.d end)
    return out
  end
  local function interact(part)
    local done=false
    if type(firetouchinterest)=="function" then
      pcall(function()
        local me=hrp()
        if me then firetouchinterest(me,part,0) firetouchinterest(me,part,1) done=true end
      end)
    end
    if not done then
      pcall(function()
        for _,d in ipairs(part:GetDescendants()) do
          if d:IsA("ProximityPrompt") and type(fireproximityprompt)=="function" then fireproximityprompt(d) done=true end
          if d:IsA("ClickDetector") and type(fireclickdetector)=="function" then fireclickdetector(d) done=true end
        end
      end)
    end
    return done
  end
  FN.interact=interact
  local function questStep()
    if not CFG.AutoQuest then return end
    local me=hrp()
    if not me then return end
    local list=findQuestNpcs()
    if #list==0 then return end
    local t=list[1]
    if t.d>6 then
      if not CFG.Fly then CFG.Fly=true pcall(fly,true) end
      ST.flyTarget=t.root
      ST.flyHeight=12
    else
      ST.flyTarget=nil
      interact(t.root)
      notify("Ln HUB",T("Missão: ","Quest: ")..t.name,2)
      ST.questCooldown=os.clock()+1.5
    end
  end
  FN.questStep=questStep

  task.spawn(function()
    while Store.LNHUB_RUNNING and not CFG.Paused do
      pcall(function()
        if CFG.Water then waterStep() end
        if CFG.Noclip then noclip(true) end
        if CFG.SpeedOn then applySpeed() watchSpeed() end
        if CFG.JumpOn then applyJump() end
        if CFG.AutoQuest and os.clock()>=(ST.questCooldown or 0) then questStep() end
      end)
      task.wait(.14)
    end
  end)

  --// AUTOS
  local function autoBuso(on) if on then FN.press("B") end end
  local function autoKen(on) if on then FN.press("K") end end
  local function autoV3(on) if on then FN.press("V") end end
  local function autoV4(on) if on then FN.press("V") end end
  FN.autoBuso=autoBuso FN.autoKen=autoKen FN.autoV3=autoV3 FN.autoV4=autoV4
  local function findPvpButton()
    local pg=LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    for _,d in ipairs(pg:GetDescendants()) do
      if d:IsA("GuiButton") then
        local n=string.lower(d.Name)
        if n=="pvp" or n=="pvpbutton" or n=="pvp toggle" or n=="pvp_toggle" then return d end
      end
    end
    return nil
  end
  local function clickPvp()
    local b=findPvpButton()
    if not b then return false end
    local fired=false
    if type(getconnections)=="function" then
      pcall(function() local cs=getconnections(b.MouseButton1Click) if cs and cs[1] then cs[1]:Fire() fired=true end end)
    end
    if not fired then
      pcall(function()
        local vim=game:GetService("VirtualInputManager")
        local p=b.AbsolutePosition+b.AbsoluteSize*.5
        vim:SendMouseButtonEvent(p.X,p.Y,0,true,game,0)
        task.wait(.06)
        vim:SendMouseButtonEvent(p.X,p.Y,0,false,game,0)
      end)
    end
    return true
  end
  FN.clickPvp=clickPvp
  task.spawn(function()
    while Store.LNHUB_RUNNING and not CFG.Paused do
      pcall(function()
        local now=os.clock()
        if CFG.AutoKen and now-(ST.autoT.ken or 0)>3 then
          ST.autoT.ken=now
          if FN.plrKen(LP)~=true then FN.press("K") end
        end
        if CFG.AutoPvp and now-(ST.autoT.pvp or 0)>2.5 then
          ST.autoT.pvp=now
          local on=FN.plrPvp(LP)
          if on==false then ST.pvpUnknown=false clickPvp()
          elseif on==nil and not ST.pvpUnknown then ST.pvpUnknown=true clickPvp() end
        end
      end)
      task.wait(.5)
    end
  end)
  conn(LP.Idled,function()
    if not CFG.AntiAfk then return end
    pcall(function() local vu=game:GetService("VirtualUser") vu:CaptureController() vu:ClickButton2(Vector2.new()) end)
  end)
  task.spawn(function()
    while Store.LNHUB_RUNNING do
      if CFG.Rejoin then
        local ok,off=pcall(function()
          local cg=game:GetService("CoreGui")
          local pr=cg:FindFirstChild("RobloxPromptGui")
          local ov=pr and pr:FindFirstChild("promptOverlay")
          return ov and #ov:GetChildren()>0 or false
        end)
        if ok and off then pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId,LP) end) break end
      end
      task.wait(2)
    end
  end)
  local function onChar(c)
    local h=c and c:WaitForChild("Humanoid",10)
    if not h then return end
    task.wait(.6)
    if not h.Parent then return end
    ST.baseSpeed=h.WalkSpeed ST.baseJump=h.JumpPower
    ST.ncSaved={}
    if CFG.SpeedOn then applySpeed() end
    if CFG.JumpOn then applyJump() end
    if CFG.Fly then task.wait(.3) pcall(fly,true) end
    task.delay(1.2,function()
      if not Store.LNHUB_RUNNING then return end
      if CFG.AutoBuso then autoBuso(true) end
      if CFG.AutoKen then autoKen(true) end
      if CFG.AutoV4 then autoV4(true) elseif CFG.AutoV3 then autoV3(true) end
      if CFG.AutoPvp then ST.pvpUnknown=false clickPvp() end
    end)
  end
  conn(LP.CharacterAdded,onChar)
  if LP.Character then task.spawn(function() pcall(onChar,LP.Character) end) end
end
runCombatMove()

--// RUNTIME: MACRO / FPS BOOST / SISTEMA / CLEANUP
local function runSystem()
  local function encodeSteps()
    local out={}
    for _,s in ipairs(ST.recsteps or {}) do table.insert(out,string.format("%.2f %s",s.t,s.key)) end
    return table.concat(out," | ")
  end
  local function addStep(key,dt)
    if not ST.recsteps then ST.recsteps={} end
    local now=os.clock()
    local d=dt or math.max(now-(ST.recLast or now),.05)
    if d>8 then d=.6 end
    ST.recLast=now
    table.insert(ST.recsteps,{t=d,key=tostring(key)})
  end
  FN.addStep=addStep
  local function refreshSlot()
    local n=tonumber(CFG.MacroSlot) or 1
    if ST.macroBox then
      ST.skipFocus=true
      ST.macroBox.Text=MSLOTS[n] or ""
      task.delay(.08,function() ST.skipFocus=false end)
    end
  end
  FN.refreshSlot=refreshSlot
  local function record()
    if ST.rec then
      ST.rec=false
      local n=tonumber(CFG.MacroSlot) or 1
      MSLOTS[n]=encodeSteps()
      saveCfg()
      refreshSlot()
      notify("Ln HUB",T("Gravação salva no slot ","Recording saved to slot ")..n.." ("..#ST.recsteps..T(" passos"," steps")..")",4)
    else
      ST.rec=true ST.recsteps={} ST.recLast=os.clock()
      pcall(function() if ST.macroBox then ST.macroBox:ReleaseFocus() end end)
      notify("Ln HUB",T("Gravando... aperte ","Recording... press ")..tostring(CFG.RecordKey)..T(" para parar"," to stop"),3)
    end
  end
  FN.record=record
  local function runStep(rest)
    rest=trim(rest)
    if rest=="" then return end
    local first,second=rest:match("^(%S+)%s+(.+)$")
    if first then
      local a=string.lower(first)
      if a=="sword" or a=="arma" or a=="weapon" or a=="eq" then
        FN.press("1")
        task.wait(.12)
        if string.upper(trim(second))=="M1" then FN.m1() else FN.press(trim(second)) end
        return
      end
    end
    if string.upper(rest)=="M1" then FN.m1() else FN.press(rest) end
  end
  FN.runStep=runStep
  local function play()
    if ST.playing then ST.playStop=true return end
    local n=tonumber(CFG.MacroSlot) or 1
    local txt=MSLOTS[n]
    if not txt or txt=="" then notify("Ln HUB",T("Slot vazio","Empty slot"),3) return end
    ST.playing=true ST.playStop=false
    task.spawn(function()
      local speed=math.clamp(tonumber(CFG.MacroSpeed) or 1,.1,5)
      local passes=0
      repeat
        passes=passes+1
        for seg in string.gmatch(txt,"[^|]+") do
          if ST.playStop or not Store.LNHUB_RUNNING then break end
          seg=trim(seg)
          if seg~="" then
            local dl,rest=seg:match("^([%d%.]+)%s*(.+)$")
            if not dl then rest=seg dl="0.5" end
            local delay=math.clamp((tonumber(dl) or .5)/speed,0,10)
            if delay>0 then task.wait(delay) end
            if ST.playStop or not Store.LNHUB_RUNNING then break end
            if CFG.MacroStopNoTarget and not (ST.target and FN.validTarget(ST.target)) then
              ST.playStop=true
              notify("Ln HUB",T("Parado: sem alvo","Stopped: no target"),3)
              break
            end
            pcall(runStep,rest)
          end
        end
        if CFG.MacroLoop and not ST.playStop then task.wait(.4) end
      until not CFG.MacroLoop or ST.playStop or not Store.LNHUB_RUNNING or passes>500
      ST.playing=false
    end)
  end
  FN.play=play
  local function saveSlot() saveCfg() refreshSlot() notify("Ln HUB",T("Slot ","Slot ")..(tonumber(CFG.MacroSlot) or 1)..T(" salvo"," saved"),3) end
  FN.saveSlot=saveSlot
  local function clearSlot()
    local n=tonumber(CFG.MacroSlot) or 1
    MSLOTS[n]="" saveCfg() refreshSlot()
    notify("Ln HUB",T("Slot ","Slot ")..n..T(" limpo"," cleared"),3)
  end
  FN.clearSlot=clearSlot
  local function copySlot()
    if type(setclipboard)~="function" then return end
    pcall(setclipboard,MSLOTS[tonumber(CFG.MacroSlot) or 1] or "")
    notify("Ln HUB",T("Slot copiado","Slot copied"),3)
  end
  FN.copySlot=copySlot

  --// FPS BOOST
  local fxSaved=nil
  local function fpsBoost(on)
    if on then
      if not fxSaved then
        local q=nil
        pcall(function() q=settings().Rendering.QualityLevel end)
        fxSaved={shadow=L.GlobalShadows,diff=L.EnvironmentDiffuseScale,spec=L.EnvironmentSpecularScale,quality=q}
      end
      pcall(function()
        L.GlobalShadows=false
        L.EnvironmentDiffuseScale=0
        L.EnvironmentSpecularScale=0
        settings().Rendering.QualityLevel=1
      end)
    elseif fxSaved then
      pcall(function()
        L.GlobalShadows=fxSaved.shadow
        L.EnvironmentDiffuseScale=fxSaved.diff
        L.EnvironmentSpecularScale=fxSaved.spec
        if fxSaved.quality then settings().Rendering.QualityLevel=fxSaved.quality end
      end)
      fxSaved=nil
    end
  end
  FN.fpsBoost=fpsBoost

  --// TECLAS (somente atalhos de macro, sem menu de binds)
  local function keyOf(name,fallback)
    local ok,k=pcall(function() return KC[name] end)
    if ok and k then return k end
    return fallback
  end
  conn(UIS.InputBegan,function(i,gpe)
    if ST.cap or ST.drop then return end
    if i.UserInputType==EIT.Keyboard then
      local rk=keyOf(CFG.RecordKey,KC.F6)
      local pk=keyOf(CFG.PlayKey,KC.F7)
      if i.KeyCode==rk then record() return end
      if i.KeyCode==pk then play() return end
      if ST.rec then addStep(i.KeyCode.Name) end
    elseif i.UserInputType==EIT.Touch and ST.rec then
      addStep("M1")
    end
  end)
  conn(UIS.JumpRequest,function()
    if CFG.InfJump then
      local h=hum()
      if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    end
  end)
  conn(UIS.InputBegan,function(i,gpe)
    if i.UserInputType~=EIT.Keyboard then return end
    if i.KeyCode==KC.RightControl and not gpe then
      if ST.panel then ST.panel.Visible=not ST.panel.Visible end
    end
  end)

  --// LOGO
  local function tryLogo()
    local path="hb2_logo.png"
    pcall(function()
      local data=game:HttpGet(LOGO)
      if writefile and type(data)=="string" and #data>1000 then writefile(path,data) end
    end)
    local cands={path}
    pcall(function() if getworkspacefolder then local f=getworkspacefolder() if f then table.insert(cands,f..path) end end end)
    for _,p in ipairs(cands) do
      pcall(function()
        if getcustomasset then
          local a=getcustomasset(p)
          if a and a~="" then
            if ST.logo then ST.logo.Image=a end
            if ST.infoLogo then ST.infoLogo.Image=a end
          end
        end
      end)
    end
  end
  task.spawn(function() pcall(tryLogo) end)

  --// CLEANUP
  local function cleanup()
    Store.LNHUB_RUNNING=false
    pcall(saveCfg)
    for _,c in ipairs(ST.cons) do pcall(function() c:Disconnect() end) end
    ST.cons={}
    for _,e in pairs(ST.esp) do
      pcall(function() if e.bg then e.bg:Destroy() end end)
      pcall(function() if e.hl then e.hl:Destroy() end end)
    end
    ST.esp={}
    if ST.speedConn then pcall(function() ST.speedConn:Disconnect() end) ST.speedConn=nil end
    if ST.flyObj then pcall(function() ST.flyObj:Destroy() end) ST.flyObj=nil end
    local me=hrp()
    if me then pcall(function() local a=me:FindFirstChild("LNHUB_FlyAtt") if a then a:Destroy() end end) end
    local h=hum()
    if h then
      h.PlatformStand=false
      if CFG.SpeedOn then h.WalkSpeed=ST.baseSpeed or 16 end
      if CFG.JumpOn then h.JumpPower=ST.baseJump or 50 end
      pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
    pcall(function() if ST.hudFrame then ST.hudFrame:Destroy() end end)
    pcall(function() if ST.circle then ST.circle:Destroy() end end)
    pcall(function() if ST.hud then ST.hud:Destroy() end end)
    pcall(function() if gui then gui:Destroy() end end)
    pcall(fpsBoost,false)
  end
  Store.LNHUB_STOP=cleanup

  --// INICIO
  pcall(function() panel.Size=U2(0,330*(tonumber(CFG.MenuSize) or 1),1,-20) end)
  pcall(function() ST.hud.BackgroundTransparency=CFG.HudAlpha end)
  pcall(show,"Aimbot")
  pcall(refreshSlot)
  if CFG.FpsBoost then pcall(fpsBoost,true) end
  task.delay(.6,function()
    notify("Ln HUB",T("Script carregado. RightControl esconde/mostra a janela.","Script loaded. RightControl hides/shows the window."),5)
  end)
end
runSystem()

