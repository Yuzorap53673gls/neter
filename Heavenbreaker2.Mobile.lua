--// HEAVENBREAKER 2 - EDICAO MOBILE (Blox Fruits / Maru PvP)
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
if Store.HB2M_STOP then pcall(Store.HB2M_STOP) end
if Store.HB2M_OLD then pcall(function() Store.HB2M_OLD:Destroy() end) end
Store.HB2M_RUNNING=true

local U2=UDim2.new UD=UDim.new C=Color3.fromRGB F=Enum.Font EIT=Enum.UserInputType KC=Enum.KeyCode
local AC=C(226,54,74) GD=C(255,199,64) GR=C(46,204,113) BG=C(21,18,25)
local PN=C(15,13,19) RW=C(32,28,37) RV=C(42,36,48) TX=C(240,236,241) MU=C(152,144,154)
local LOGO="https://raw.githubusercontent.com/Yuzorap53673gls/neter/a50af84/hb2-logo.png"

local CFG={
 Aim=false,AimMode="FOV",FOV=180,ShowFOV=false,Sticky=true,AimPart="Head",
 Prediction=0.165,Smooth=4,WallCheck=false,TargetHud=false,LockCam=false,Rotate=false,
 AimSkill=false,AimGun=false,LockInRange=true,FlashStep=false,FlashDist=14,TeamCheck=true,FriendCheck=true,
 M1=false,M1Range=25,M1Ken=false,M1Fruit=false,AutoSkill=false,SkillRange=100,
 BreakKen=false,AutoWeapon=false,SkillDelay=0.25,WeaponPref="",SkillKeys="Z X C V F",
 Dodge=false,DodgeTargetOnly=false,DodgeDist=90,WatchRange=150,DodgeCd=1,DodgeProj=false,
 Esp=false,EspRange=350,Outline=true,OutlineColor="Vermelho",Avatar=true,Name=true,Level=true,Island=true,
 Health=true,Distance=true,FruitEsp=false,ChestEsp=false,AutoCollectFruit=false,AutoChestFarm=false,CollectRange=180,
 Water=false,SpeedOn=false,Speed=200,JumpOn=false,Jump=100,
 DashOn=false,DashLen=80,ExtraDash=150,InfJump=false,Noclip=false,Fly=false,FlySpeed=120,
 AutoBuso=false,AutoKen=false,AutoV3=false,AutoV4=false,AutoPvp=false,AutoPvpOnDeath=false,SkipSafe=false,
 MenuSize=1.15,Lang="Português",FpsBoost=false,AntiAfk=false,Rejoin=false,Notify=true,
 MacroSpeed=1,MacroLoop=false,MacroSlot="1",MacroStopNoTarget=true,
 --// ESPECIFICO MOBILE (sem binds de teclado)
 Vibro=true,AutoLockTarget=true,
}
local MSLOTS={"2 Z | 1.5 M1 | 2.2 Sword X","","","",""}
local function copyMerge(dst,src)
  if type(src)~="table" then return end
  for k,v in pairs(src) do if dst[k]~=nil and type(v)==type(dst[k]) then dst[k]=v end end
end
pcall(function()
  if isfile and readfile and isfile("Heavenbreaker2_Mobile.json") then
    local d=HS:JSONDecode(readfile("Heavenbreaker2_Mobile.json"))
    if type(d)=="table" then
      copyMerge(CFG,d.cfg or {})
      if type(d.macro)=="table" then for i=1,5 do if type(d.macro[i])=="string" then MSLOTS[i]=d.macro[i] end end end
    end
  end
end)
copyMerge(CFG,Store.HB2M_CFG or {})
if type(Store.HB2M_MACRO)=="table" then for i=1,5 do if type(Store.HB2M_MACRO[i])=="string" then MSLOTS[i]=Store.HB2M_MACRO[i] end end end

local ST={cons={},esp={},itemEsp={},target=nil,lockedTarget=nil,ken={},thumbs={},
 rec=false,recsteps={},recLast=0,playing=false,playStop=false,macroBox=nil,skipFocus=false,
 fov=nil,hud=nil,logo=nil,logoOk=false,fps=60,infoFps=nil,infoPing=nil,infoPlayers=nil,infoTarget=nil,
 flashT=0,dodgeT=0,skillT=0,m1T=0,skillIdx=0,weaponT=0,lastDash=0,flyBv=nil,ncSaved={},
 baseSpeed=16,baseJump=50,autoT={buso=0,ken=0,v3=0,v4=0,pvp=0},pvpUnknown=false,flyUp=false,flyDown=false,
 capDone=0,pad=nil,padButtons={},dragPad=nil,savePending=false}
local FN={}

local function saveCfg()
  Store.HB2M_CFG={}
  for k,v in pairs(CFG) do Store.HB2M_CFG[k]=v end
  if not ST.savePending then
    ST.savePending=true
    task.delay(1.2,function()
      ST.savePending=false
      pcall(function() if writefile then writefile("Heavenbreaker2_Mobile.json",HS:JSONEncode({cfg=CFG,macro=MSLOTS})) end end)
    end)
  end
end
local function saveMacro()
  Store.HB2M_MACRO={}
  for i=1,5 do Store.HB2M_MACRO[i]=MSLOTS[i] end
  saveCfg()
end
local function conn(sig,fn)
  local c=sig:Connect(fn)
  table.insert(ST.cons,c)
  return c
end
local function hrp() local c=LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c=LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function notify(a,b,d)
  if not CFG.Notify then return end
  pcall(function() SG:SetCore("SendNotification",{Title=tostring(a),Text=tostring(b),Duration=d or 4}) end)
  if ST.pushToast then pcall(ST.pushToast,tostring(a),tostring(b),d or 4) end
  if CFG.Vibro and type(game:GetService("UserInputService").Vibrate)=="function" then
    pcall(function() UIS:Vibrate(Enum.VibrationType.Small) end)
  end
end
local function T(a,b) if CFG.Lang=="English" then return b end return a end

local ALIAS={M1="MouseButton1",LMB="MouseButton1",CTRL="LeftControl",SHIFT="LeftShift",SPACE="Space",ESC="Escape",NUM0="Zero",NUM1="One",NUM2="Two",NUM3="Three",NUM4="Four",NUM5="Five",NUM6="Six",NUM7="Seven",NUM8="Eight",NUM9="Nine"}
local function keyCodeOf(k)
  if typeof(k)=="EnumItem" then return k end
  local s=tostring(k or "")
  s=ALIAS[s:upper()] or s
  local ok,r=pcall(function() return KC[s:upper()] end)
  if ok and r then return r end
  ok,r=pcall(function() return KC[s] end)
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
  local ok=pcall(function()
    local vim=game:GetService("VirtualInputManager")
    vim:SendKeyEvent(true,kc,false,game)
    task.wait(0.05)
    vim:SendKeyEvent(false,kc,false,game)
  end)
  return ok
end
local function m1()
  if type(mouse1click)=="function" and pcall(mouse1click) then return end
  local vp=workspace.CurrentCamera.ViewportSize
  local x,y=vp.X-20,vp.Y-20
  pcall(function()
    if ST.win and ST.win.Parent then
      local a=ST.win.AbsolutePosition local s=ST.win.AbsoluteSize
      if math.abs(a.X+s.X*0.5-x)<60 and math.abs(a.Y+s.Y*0.5-y)<60 then x,y=20,20 end
    end
  end)
  pcall(function()
    local vim=game:GetService("VirtualInputManager")
    vim:SendMouseButtonEvent(x,y,0,true,game,0)
    task.wait(0.045)
    vim:SendMouseButtonEvent(x,y,0,false,game,0)
  end)
end
local function hasWord(s,list)
  s=string.lower(tostring(s or ""))
  for _,w in ipairs(list) do if string.find(s,w,1,true) then return true end end
  return false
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
  for _,n in ipairs({"PvP","Pvp","PVP"}) do
    local v=p:FindFirstChild(n)
    if v and v:IsA("ValueBase") then return v.Value and true or false end
  end
  local a=p:GetAttribute("PvP") if a==nil then a=p:GetAttribute("Pvp") end
  if a~=nil then return a and true or false end
  local c=p.Character
  if c then for _,n in ipairs({"PvP","Pvp"}) do local v=c:FindFirstChild(n) if v and v:IsA("ValueBase") then return v.Value and true or false end end end
  return nil
end
local function plrKen(p)
  local c=p.Character
  if not c then return nil end
  local now=os.clock()
  local ca=ST.ken[p]
  if ca and now-ca.t<0.6 then return ca.v end
  local res=nil
  for _,n in ipairs({"Ken","Observation","KenActive","KenOn"}) do
    local v=c:FindFirstChild(n)
    if v then if v:IsA("ValueBase") then res=v.Value and true or false else res=true end break end
  end
  if res==nil then
    for _,o in ipairs(c:GetDescendants()) do if o.Name=="Observation" then res=true break end end
  end
  ST.ken[p]={t=now,v=res}
  return res
end
local FRUITS={"rocket","spin","chop","spring","bomb","smoke","spike","flame","falcon","ice","sand","dark","diamond","light","rubber","barrier","magma","door","buddha","love","spider","sound","phoenix","portal","rumble","pain","blizzard","gravity","mammoth","trex","t-rex","dough","shadow","venom","control","spirit","dragon","leopard","kitsune","yeti","gas","fruit"}
local ISLANDS={{n="Middle Town",p=Vector3.new(-1236,0,-573)},{n="Jungle",p=Vector3.new(-1500,0,-50)},{n="Pirate Village",p=Vector3.new(-1100,0,380)},{n="Desert",p=Vector3.new(-90,0,980)},{n="Snow Island",p=Vector3.new(1200,0,-250)},{n="Sea 2",p=Vector3.new(1500,0,50)},{n="Sea 3",p=Vector3.new(-280,0,-120)}}
local function islandOf(pos)
  local best,bd=nil,math.huge
  for _,i in ipairs(ISLANDS) do local d=(i.p-pos).Magnitude if d<bd then bd=d best=i.n end end
  return best or T("Desconhecida","Unknown")
end
local function trim(s) return (string.gsub(tostring(s or ""),"^%s*(.-)%s*$","%1")) end

--// JANELA MOBILE E COMPONENTES
local VPS=workspace.CurrentCamera.ViewportSize
local MW=math.min(VPS.X-16,560)
local MH=math.min(VPS.Y-24,760)

local gui=Instance.new("ScreenGui")
gui.Name="Heavenbreaker2Mobile"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.DisplayOrder=9999
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local okp=pcall(function() gui.Parent=(gethui and gethui()) or game:GetService("CoreGui") end)
if not okp or not gui.Parent then pcall(function() gui.Parent=LP:WaitForChild("PlayerGui",10) end) end
if not gui.Parent then gui:Destroy() Store.HB2M_RUNNING=false return end
Store.HB2M_OLD=gui

local function mk(c,p,t)
  local o=Instance.new(c)
  if o:IsA("GuiObject") then o.BorderSizePixel=0 end
  if c=="TextLabel" then
    o.BackgroundTransparency=1 o.Text="" o.Font=F.GothamBold
    o.TextXAlignment=Enum.TextXAlignment.Left o.TextTruncate=Enum.TextTruncate.AtEnd
  elseif c=="TextButton" then
    o.Text="" o.AutoButtonColor=false o.Font=F.GothamBold
  end
  if t then for k,v in pairs(t) do if not pcall(function() o[k]=v end) then warn("[HB2M] prop "..tostring(k)) end end end
  if p then o.Parent=p end
  return o
end

local LBL={}
local function tx(o,a,b)
  o.Text=(CFG.Lang=="English") and b or a
  table.insert(LBL,{o=o,a=a,b=b})
  return o
end
local function applyLang()
  for _,v in ipairs(LBL) do if v.o and v.o.Parent then v.o.Text=(CFG.Lang=="English") and v.b or v.a end end
end

local win=mk("Frame",gui,{Size=U2(0,MW,0,MH),Position=U2(.5,-MW/2,.5,-MH/2),BackgroundColor3=BG,Active=true,ClipsDescendants=true})
ST.win=win
mk("UICorner",win,{CornerRadius=UD(0,14)})
mk("UIStroke",win,{Color=GD,Thickness=1,Transparency=.35})
local uisc=mk("UIScale",win,{Scale=CFG.MenuSize})

local bar=mk("Frame",win,{Size=U2(1,0,0,58),BackgroundColor3=PN,Active=true})
mk("Frame",bar,{Size=U2(1,0,0,14),Position=U2(0,0,1,-14),BackgroundColor3=PN})
local emblem=mk("Frame",bar,{Size=U2(0,34,0,34),Position=U2(0,10,.5,-17),BackgroundColor3=C(28,22,14)})
mk("UICorner",emblem,{CornerRadius=UD(0,8)})
mk("UIStroke",emblem,{Color=GD,Thickness=1})
mk("TextLabel",emblem,{Size=U2(1,0,1,0),Text="H2",Font=F.GothamBold,TextSize=15,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Center})
local logo=mk("ImageLabel",bar,{Size=U2(0,72,0,42),Position=U2(0,8,.5,-21),BackgroundTransparency=1,Image="",ScaleType=Enum.ScaleType.Fit,Visible=false})
ST.logo=logo
local title=mk("TextLabel",bar,{Size=U2(0,MW-110,0,20),Position=U2(0,88,0,7),Text="Heavenbreaker 2",Font=F.GothamBold,TextSize=16,TextColor3=TX})
local sub=mk("TextLabel",bar,{Size=U2(0,MW-110,0,14),Position=U2(0,88,0,29),Text="MOBILE  •  Blox Fruits PvP",Font=F.GothamMedium,TextSize=10,TextColor3=MU})
ST.title=title ST.sub=sub

local function headBtn(txt,x,fn)
  local b=mk("TextButton",bar,{Size=U2(0,38,0,38),Position=U2(1,x,.5,-19),BackgroundColor3=RV,Text=txt,Font=F.GothamBold,TextSize=15,TextColor3=TX})
  mk("UICorner",b,{CornerRadius=UD(0,8)})
  b.MouseButton1Click:Connect(fn)
  return b
end
local bMini=headBtn("-",-92,function() setMini(true) end)
local bClose=headBtn("X",-46,function() setMini(true) end)

local miniBtn=mk("TextButton",gui,{Size=U2(0,64,0,64),Position=U2(0,12,0,120),BackgroundColor3=PN,Visible=false,ZIndex=20,Text="H2",Font=F.GothamBold,TextSize=20,TextColor3=GD})
mk("UICorner",miniBtn,{CornerRadius=UD(1,0)})
mk("UIStroke",miniBtn,{Color=GD,Thickness=2})
function setMini(on) win.Visible=not on miniBtn.Visible=on end
miniBtn.MouseButton1Click:Connect(function() setMini(false) end)

--// ABAS HORIZONTAIS
local tabs=mk("ScrollingFrame",win,{Size=U2(1,0,0,48),Position=U2(0,0,0,58),BackgroundColor3=PN,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X})
mk("UIListLayout",tabs,{Padding=UD(0,4),FillDirection=Enum.FillDirection.Horizontal,SortOrder=Enum.SortOrder.LayoutOrder})
mk("UIPadding",tabs,{PaddingLeft=UD(0,6),PaddingTop=UD(0,6),PaddingBottom=UD(0,5)})
task.spawn(function()
  for _=1,40 do if not tabs.Parent then break end pcall(function() tabs.CanvasSize=U2(0,tabs.UIListLayout.AbsoluteContentSize.X+12,0,0) end) task.wait(0.15) end
end)

local cont=mk("Frame",win,{Size=U2(1,-16,1,-114),Position=U2(0,8,0,110),BackgroundColor3=BG})
local pages,navs={},{}
local ord=0
local NAV={{k="Mira",pt="Mira",en="Aim"},{k="Combate",pt="Combate",en="Combat"},{k="Defesa",pt="Defesa",en="Defense"},{k="Visual",pt="Visual",en="Visual"},{k="Movimento",pt="Move",en="Move"},{k="Macro",pt="Macro",en="Macro"},{k="Config",pt="Config",en="Config"},{k="Info",pt="Info",en="Info"}}
local function newPage(k)
  local p=mk("ScrollingFrame",cont,{Size=U2(1,0,1,0),BackgroundTransparency=1,ScrollBarThickness=6,ScrollBarImageColor3=GD,CanvasSize=U2(0,0,0,0),ScrollingDirection=Enum.ScrollingDirection.Y,Visible=false})
  local ly=mk("UIListLayout",p,{Padding=UD(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
  mk("UIPadding",p,{PaddingTop=UD(0,4),PaddingBottom=UD(0,16),PaddingLeft=UD(0,4),PaddingRight=UD(0,8)})
  pcall(function() ly:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() pcall(function() p.CanvasSize=U2(0,0,0,ly.AbsoluteContentSize.Y+20) end) end) end)
  task.spawn(function() for _=1,50 do if not p.Parent then break end pcall(function() p.CanvasSize=U2(0,0,0,ly.AbsoluteContentSize.Y+20) end) task.wait(0.15) end end)
  pages[k]=p
  return p
end
local function show(k)
  for n,p in pairs(pages) do p.Visible=(n==k) end
  for n,v in pairs(navs) do
    local on=(n==k)
    v.bg.BackgroundColor3=on and C(70,48,40) or RW
    v.tx.TextColor3=on and GD or MU
  end
end
for i,it in ipairs(NAV) do
  local b=mk("TextButton",tabs,{Size=U2(0,82,0,36),BackgroundColor3=RW,Text=it.pt,Font=F.GothamBold,TextSize=11,TextColor3=MU,LayoutOrder=i})
  mk("UICorner",b,{CornerRadius=UD(0,8)})
  local l=tx(b,it.pt,it.en)
  navs[it.k]={bg=b,tx=l}
  b.MouseButton1Click:Connect(function() show(it.k) end)
  newPage(it.k)
end

--// COMPONENTES (botoes grandes para toque)
local function sect(par,t,en)
  ord=ord+1
  return tx(mk("TextLabel",par,{Size=U2(1,0,0,24),Text=t,Font=F.GothamBold,TextSize=12,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=ord}),t,en or t)
end
local function row(par,h)
  ord=ord+1
  local r=mk("TextButton",par,{Size=U2(1,0,0,h or 46),BackgroundColor3=RW,LayoutOrder=ord})
  mk("UICorner",r,{CornerRadius=UD(0,10)})
  return r
end
local function lab(r,t)
  return mk("TextLabel",r,{Size=U2(1,-96,1,0),Position=U2(0,10,0,0),Text=t,Font=F.GothamMedium,TextSize=13,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function tog(par,label,key,cb,en)
  local r=row(par,46)
  tx(lab(r,label),label,en or label)
  local pill=mk("Frame",r,{Size=U2(0,64,0,30),Position=U2(1,-75,.5,-15),BackgroundColor3=C(70,64,74)})
  mk("UICorner",pill,{CornerRadius=UD(1,0)})
  local t=mk("TextLabel",pill,{Size=U2(1,0,1,0),Text="OFF",Font=F.GothamBold,TextSize=12,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Center})
  local function paint()
    local on=CFG[key] and true or false
    pill.BackgroundColor3=on and GR or C(70,64,74)
    t.Text=on and "ON" or "OFF"
  end
  conn(r.MouseButton1Click,function()
    CFG[key]=not CFG[key]
    paint() saveCfg()
    if cb then pcall(cb,CFG[key]) end
  end)
  paint()
  return r
end
local function slider(par,label,key,mn,mx,st,cb,en,unit)
  ord=ord+1
  local r=mk("Frame",par,{Size=U2(1,0,0,64),BackgroundColor3=RW,LayoutOrder=ord})
  mk("UICorner",r,{CornerRadius=UD(0,10)})
  tx(mk("TextLabel",r,{Size=U2(1,-110,0,20),Position=U2(0,10,0,6),Text=label,Font=F.GothamMedium,TextSize=12,TextColor3=TX}),label,en or label)
  local val=mk("TextLabel",r,{Size=U2(0,104,0,20),Position=U2(1,-112,0,6),Text="",Font=F.GothamBold,TextSize=12,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Right})
  local track=mk("Frame",r,{Size=U2(1,-28,0,16),Position=U2(0,14,0,40),BackgroundColor3=C(58,50,60),Active=true})
  mk("UICorner",track,{CornerRadius=UD(1,0)})
  local fill=mk("Frame",track,{Size=U2(0,0,1,0),BackgroundColor3=GD})
  mk("UICorner",fill,{CornerRadius=UD(1,0)})
  local knob=mk("Frame",track,{Size=U2(0,20,0,20),Position=U2(0,-10,.5,-10),BackgroundColor3=TX})
  mk("UICorner",knob,{CornerRadius=UD(1,0)})
  local function fmt(v)
    local s
    if st<0.01 then s=string.format("%.3f",v) elseif st<1 then s=string.format("%.2f",v) else s=tostring(math.floor(v+0.5)) end
    return s..(unit or "")
  end
  local function paint()
    local v=tonumber(CFG[key]) or mn
    local a=math.clamp((v-mn)/math.max(mx-mn,0.0001),0,1)
    fill.Size=U2(a,0,1,0) knob.Position=U2(a,-10,.5,-10) val.Text=fmt(v)
  end
  local function set(v)
    v=math.floor((v-mn)/st+0.5)*st+mn
    v=math.clamp(v,mn,mx)
    CFG[key]=v paint() saveCfg()
    if cb then pcall(cb,v) end
  end
  local function fromX(x)
    set(mn+(mx-mn)*math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1))
  end
  local drag=false
  track.InputBegan:Connect(function(i) if i.UserInputType==EIT.Touch or i.UserInputType==EIT.MouseButton1 then drag=true fromX(i.Position.X) end end)
  conn(UIS.InputChanged,function(i) if drag and (i.UserInputType==EIT.Touch or i.UserInputType==EIT.MouseMovement) then fromX(i.Position.X) end end)
  conn(UIS.InputEnded,function(i) if i.UserInputType==EIT.Touch or i.UserInputType==EIT.MouseButton1 then drag=false end end)
  paint()
  return r
end
local function drop(par,label,key,options,cb,en)
  local r=row(par,46)
  tx(lab(r,label),label,en or label)
  local val=mk("TextLabel",r,{Size=U2(0,124,1,0),Position=U2(1,-138,0,0),Text=tostring(CFG[key]),Font=F.GothamBold,TextSize=12,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Right,TextTruncate=Enum.TextTruncate.AtEnd})
  mk("TextLabel",r,{Size=U2(0,18,1,0),Position=U2(1,-18,0,0),Text="▾",Font=F.GothamBold,TextSize=14,TextColor3=MU,TextXAlignment=Enum.TextXAlignment.Center})
  local function close() if ST.drop then pcall(function() ST.drop:Destroy() end) ST.drop=nil end end
  conn(r.MouseButton1Click,function()
    close()
    local w=math.max(r.AbsoluteSize.X,160)
    local h=#options*34+8
    local x=math.clamp(r.AbsolutePosition.X,8,VPS.X-w-8)
    local y=math.min(r.AbsolutePosition.Y+r.AbsoluteSize.Y+2,VPS.Y-h-8)
    local pop=mk("Frame",gui,{Size=U2(0,w,0,h),Position=U2(0,x,0,y),BackgroundColor3=PN,ZIndex=500})
    mk("UICorner",pop,{CornerRadius=UD(0,10)})
    mk("UIStroke",pop,{Color=GD,Thickness=1,Transparency=.5})
    mk("UIListLayout",pop,{Padding=UD(0,2),SortOrder=Enum.SortOrder.LayoutOrder})
    mk("UIPadding",pop,{PaddingTop=UD(0,4),PaddingLeft=UD(0,4),PaddingRight=UD(0,4)})
    for i,opt in ipairs(options) do
      local on=(tostring(CFG[key])==opt)
      local b=mk("TextButton",pop,{Size=U2(1,0,0,32),BackgroundColor3=on and RV or PN,Text=opt,Font=F.GothamMedium,TextSize=13,TextColor3=on and GD or TX,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=i,ZIndex=501})
      mk("UICorner",b,{CornerRadius=UD(0,6)})
      mk("UIPadding",b,{PaddingLeft=UD(0,10)})
      conn(b.MouseButton1Click,function() CFG[key]=opt val.Text=opt saveCfg() close() if cb then pcall(cb,opt) end end)
    end
    ST.drop=pop
  end)
  return r
end
local function inputBox(par,label,get,set,ph,en,h)
  ord=ord+1
  local r=mk("Frame",par,{Size=U2(1,0,0,h or 82),BackgroundColor3=RW,LayoutOrder=ord})
  mk("UICorner",r,{CornerRadius=UD(0,10)})
  tx(mk("TextLabel",r,{Size=U2(1,-24,0,18),Position=U2(0,10,0,6),Text=label,Font=F.GothamMedium,TextSize=11,TextColor3=TX}),label,en or label)
  local initial=type(get)=="function" and get() or get
  local box=mk("TextBox",r,{Size=U2(1,-24,0,36),Position=U2(0,12,0,32),BackgroundColor3=PN,Text=initial or "",PlaceholderText=ph or "",PlaceholderColor3=MU,Font=F.Gotham,TextSize=12,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,MultiLine=false})
  mk("UICorner",box,{CornerRadius=UD(0,6)})
  mk("UIPadding",box,{PaddingLeft=UD(0,10)})
  conn(box.FocusLost,function() if ST.skipFocus or ST.rec then return end set(box.Text) end)
  return box
end
local function btn(par,label,fn,en,h)
  local r=row(par,h or 46)
  tx(lab(r,label),label,en or label)
  mk("TextLabel",r,{Size=U2(0,18,1,0),Position=U2(1,-26,0,0),Text=">",Font=F.GothamBold,TextSize=16,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Center})
  conn(r.MouseButton1Click,function() local ok,e=pcall(fn) if not ok then warn("[HB2M] "..tostring(e)) end end)
  return r
end
local function note(par,t,en,h)
  ord=ord+1
  local l=mk("TextLabel",par,{Size=U2(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=RW,Text=t,Font=F.Gotham,TextSize=11,TextColor3=MU,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,LayoutOrder=ord})
  mk("UICorner",l,{CornerRadius=UD(0,10)})
  mk("UIPadding",l,{PaddingLeft=UD(0,12),PaddingRight=UD(0,10),PaddingTop=UD(0,10),PaddingBottom=UD(0,10)})
  tx(l,t,en or t)
  return l
end

--// TOASTS
local hold=mk("Frame",gui,{Size=U2(0,260,0,260),Position=U2(1,-268,0,8),BackgroundTransparency=1,ZIndex=300})
mk("UIListLayout",hold,{Padding=UD(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
local tN=0
local function pushToast(a,b,d)
  tN=tN+1
  local f=mk("Frame",hold,{Size=U2(1,0,0,58),BackgroundColor3=PN,LayoutOrder=tN,ZIndex=300})
  mk("UICorner",f,{CornerRadius=UD(0,10)})
  mk("UIStroke",f,{Color=GD,Thickness=1,Transparency=.5})
  mk("Frame",f,{Size=U2(0,3,1,-12),Position=U2(0,0,0,6),BackgroundColor3=GD})
  mk("TextLabel",f,{Size=U2(1,-20,0,18),Position=U2(0,10,0,6),Text=tostring(a),Font=F.GothamBold,TextSize=12,TextColor3=GD})
  mk("TextLabel",f,{Size=U2(1,-20,0,28),Position=U2(0,10,0,24),Text=tostring(b),Font=F.Gotham,TextSize=10,TextColor3=TX,TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top})
  task.delay(d or 4,function() pcall(function() f:Destroy() end) end)
end
ST.pushToast=pushToast

--// CAPTURA DE TECLA / FECHAR DROP
conn(UIS.InputBegan,function(i,gpe)
  if ST.drop then
    local pop=ST.drop
    local a=pop.AbsolutePosition s=pop.AbsoluteSize
    local mx,my=i.Position.X,i.Position.Y
    if not (mx>=a.X and mx<=a.X+s.X and my>=a.Y and my<=a.Y+s.Y) then
      pcall(function() pop:Destroy() end) ST.drop=nil
    end
  end
end)

--// PAGINAS: MIRA / COMBATE / DEFESA / VISUAL
local pgA=newPage("Mira")
sect(pgA,"MIRA","AIM")
tog(pgA,"Ativar Mira (Aimbot)","Aim",nil,"Enable Targeting")
drop(pgA,"Modo de Seleção","AimMode",{"FOV","Nearest"},nil,"Selection Mode")
slider(pgA,"Raio do FOV","FOV",30,800,5,nil,"FOV Radius"," px")
tog(pgA,"Mostrar Círculo do FOV","ShowFOV",nil,"Show FOV Circle")
tog(pgA,"Alvo Fixo (Sticky)","Sticky",nil,"Sticky Target")
sect(pgA,"MIRA AVANÇADA","ADVANCED AIM")
drop(pgA,"Parte do Corpo","AimPart",{"Head","Torso"},nil,"Target Part")
slider(pgA,"Predição de Movimento","Prediction",0,0.5,0.005,nil,"Prediction")
slider(pgA,"Suavização","Smooth",1,20,1,nil,"Smoothness")
tog(pgA,"Travar Câmera (Instantâneo)","LockCam",nil,"Lock Camera")
tog(pgA,"Fixar Alvo somente em Range","LockInRange",nil,"Lock Target In Range")
tog(pgA,"Aimbot de Skills","AimSkill",nil,"Skill Aimbot")
tog(pgA,"Aimbot de Armas / Tiro","AimGun",nil,"Gun Aimbot")
tog(pgA,"Girar Personagem (Auto Rotate)","Rotate",nil,"Auto Rotate Character")
tog(pgA,"Verificar Parede","WallCheck",nil,"Wall Check")
tog(pgA,"Checagem de Time","TeamCheck",nil,"Team Check")
tog(pgA,"Ignorar Amigos (Friend Check)","FriendCheck",nil,"Ignore Friends")
slider(pgA,"Distância do Flash Step","FlashDist",8,40,1,nil,"Flash Distance"," st")
tog(pgA,"Flash Step Automático","FlashStep",nil,"Auto Flash Step")
tog(pgA,"HUD do Alvo","TargetHud",nil,"Target HUD")
note(pgA,"No celular a mira usa a câmera do jogo. Use o botão LOCK no painel touch para fixar o inimigo atual.","On mobile the aim uses the game camera. Use the LOCK button on the touch pad to pin the current enemy.",60)

local pgC=newPage("Combate")
sect(pgC,"COMBATE","COMBAT")
tog(pgC,"Auto M1","M1",nil,"Auto M1")
slider(pgC,"Alcance do M1","M1Range",5,80,1,nil,"M1 Range"," st")
tog(pgC,"M1 só com Ken ligado","M1Ken",nil,"M1 Only When Ken On")
tog(pgC,"M1 só com Fruta equipada","M1Fruit",nil,"M1 Fruit Only")
tog(pgC,"Auto Skill","AutoSkill",nil,"Auto Skill")
slider(pgC,"Alcance das Skills","SkillRange",10,400,5,nil,"Skill Range"," st")
slider(pgC,"Velocidade das Skills","SkillDelay",0.1,1,0.05,nil,"Skill Speed"," s")
tog(pgC,"Quebrar Ken Primeiro","BreakKen",nil,"Break Ken First")
tog(pgC,"Auto Trocar Arma","AutoWeapon",nil,"Auto Change Weapon")
inputBox(pgC,"Armas Preferidas (separadas por vírgula)",function() return CFG.WeaponPref end,function(t) CFG.WeaponPref=t saveCfg() end,"Ex: Saber, Dragon Sword","Preferred Weapons",76)
inputBox(pgC,"Teclas de Skill do Auto Skill",function() return CFG.SkillKeys end,function(t) CFG.SkillKeys=t saveCfg() end,"Z X C V F","Skill Keys",76)
sect(pgC,"MACRO RÁPIDO","QUICK MACRO")
btn(pgC,"Gravar / Parar",function() FN.record() end,"Record / Stop")
btn(pgC,"Reproduzir / Parar",function() FN.play() end,"Play / Stop")
btn(pgC,"Limpar Slot Atual",function() FN.clearSlot() end,"Clear Current Slot")
btn(pgC,"Salvar no Slot Atual",function() FN.saveSlot() end,"Save to Current Slot")
note(pgC,"Use os botões Z X C V F do painel touch para atacar e gravar o macro. O combo é repetido na velocidade configurada.","Use the Z X C V F buttons on the touch pad to attack and record the macro. The combo replays at the configured speed.",60)

local pgD=newPage("Defesa")
sect(pgD,"DEFESA","DEFENSE")
tog(pgD,"Desviar de Skills Inimigas","Dodge",nil,"Dodge Enemy Skills")
tog(pgD,"Apenas do Alvo Atual","DodgeTargetOnly",nil,"Target Only")
slider(pgD,"Distância do Desvio","DodgeDist",10,300,5,nil,"Dodge Distance"," st")
slider(pgD,"Alcance de Vigilância","WatchRange",50,800,10,nil,"Watch Range"," st")
slider(pgD,"Cooldown do Desvio","DodgeCd",0.2,3,0.1,nil,"Dodge Cooldown"," s")
tog(pgD,"Desviar de Projéteis","DodgeProj",nil,"Dodge Projectiles")
note(pgD,"O desvio detecta animações de skill de jogadores dentro do alcance e teleporta para o lado.","Dodge detects enemy skill animations in range and teleports sideways.",48)

local pgV=newPage("Visual")
sect(pgV,"ESP","ESP")
tog(pgV,"Ativar ESP","Esp",nil,"Enable ESP")
slider(pgV,"Distância Máxima do ESP","EspRange",80,1200,20,nil,"ESP Range"," st")
tog(pgV,"Contorno dos Jogadores","Outline",nil,"Player Outline")
drop(pgV,"Cor do Alvo","OutlineColor",{"Vermelho","Dourado","Verde","Azul","Roxo"},nil,"Target Color")
tog(pgV,"Mostrar Avatar","Avatar",nil,"Show Avatar")
tog(pgV,"Mostrar Nome e @user","Name",nil,"Show Name")
tog(pgV,"Mostrar Nível","Level",nil,"Show Level")
tog(pgV,"Mostrar Ilha","Island",nil,"Show Island")
tog(pgV,"Mostrar Vida","Health",nil,"Show Health")
tog(pgV,"Mostrar Distância","Distance",nil,"Show Distance")
sect(pgV,"ESP DE ITENS","ITEM ESP")
tog(pgV,"ESP de Frutas","FruitEsp",nil,"Fruit ESP")
tog(pgV,"ESP de Baús","ChestEsp",nil,"Chest ESP")
sect(pgV,"COLETA","COLLECT")
tog(pgV,"Coletar Frutas Automaticamente","AutoCollectFruit",nil,"Auto Collect Fruits")
tog(pgV,"Farm de Baús (Voa e Coleta)","AutoChestFarm",nil,"Auto Chest Farm")
slider(pgV,"Distância de Coleta","CollectRange",40,500,10,nil,"Collect Range"," st")
btn(pgV,"Coletar Fruta Agora",function() FN.collectFruit() end,"Collect Fruit Now")
btn(pgV,"Armazenar Fruta",function() FN.storeFruit() end,"Store Fruit")
note(pgV,"O ESP mostra só frutas dropadas no chão (nome + distância). O farm de baús voa até cada baú, coleta e repete até você desligar.","ESP shows only fruits dropped on the ground (name + distance). Chest farm flies to each chest, collects and repeats until you turn it off.",56)

--// PAGINAS: MOVIMENTO / MACRO / CONFIG / INFO
local pgM=newPage("Movimento")
sect(pgM,"MOVIMENTO","MOVEMENT")
tog(pgM,"Andar Sobre a Água","Water",nil,"Walk On Water")
tog(pgM,"Alterar WalkSpeed","SpeedOn",function(v) FN.applySpeed() end,"Change WalkSpeed")
slider(pgM,"Velocidade (WalkSpeed)","Speed",16,500,1,function() FN.applySpeed() end,"WalkSpeed","")
tog(pgM,"Alterar JumpPower","JumpOn",function(v) FN.applyJump() end,"Change JumpPower")
slider(pgM,"Força do Pulo (JumpPower)","Jump",50,300,5,function() FN.applyJump() end,"JumpPower","")
sect(pgM,"DASH","DASH")
tog(pgM,"Dash Personalizado","DashOn",nil,"Custom Dash")
slider(pgM,"Distância do Dash","DashLen",20,250,5,nil,"Dash Length"," st")
slider(pgM,"Distância Extra (2x)","ExtraDash",20,350,5,nil,"Extra Dash"," st")
tog(pgM,"Pulo Infinito","InfJump",nil,"Infinite Jump")
tog(pgM,"Noclip","Noclip",function(v) FN.noclip(v) end,"Noclip")
tog(pgM,"Voar (Fly)","Fly",function(v) FN.fly(v) end,"Fly")
slider(pgM,"Velocidade do Voo","FlySpeed",20,600,5,nil,"Fly Speed","")
sect(pgM,"AUTOMÁTICOS","AUTOMATICS")
tog(pgM,"Auto Ligar Buso","AutoBuso",function(v) FN.autoBuso(v) end,"Auto Turn On Buso")
tog(pgM,"Auto Ligar Ken","AutoKen",function(v) FN.autoKen(v) end,"Auto Turn On Ken")
tog(pgM,"Auto Ligar V3","AutoV3",function(v) FN.autoV3(v) end,"Auto Turn On V3")
tog(pgM,"Auto Ligar V4","AutoV4",function(v) FN.autoV4(v) end,"Auto Turn On V4")
tog(pgM,"Auto Ativar PvP","AutoPvp",function(v) if v then FN.clickPvp() end end,"Auto Enable PvP")
tog(pgM,"Ativar PvP ao Reviver","AutoPvpOnDeath",nil,"Enable PvP On Respawn")
tog(pgM,"Atacar na Safe Zone (Skip Safe)","SkipSafe",nil,"Kill Players In Safe Zone")
note(pgM,"No celular use os botões BUSO, KEN, V3/V4 e PVP do painel touch. O voo usa o botão FLY e o direcional do Roblox.","On mobile use the BUSO, KEN, V3/V4 and PVP buttons on the touch pad. Fly uses the FLY button and the Roblox movement controls.",56)

local pgK=newPage("Macro")
sect(pgK,"GRAVAÇÃO","RECORDING")
btn(pgK,"Gravar / Parar",function() FN.record() end,"Record / Stop")
btn(pgK,"Reproduzir / Parar",function() FN.play() end,"Play / Stop")
sect(pgK,"SLOTS","SLOTS")
drop(pgK,"Slot Selecionado","MacroSlot",{"1","2","3","4","5"},function() FN.refreshSlot() end,"Selected Slot")
local mb=inputBox(pgK,"Passos do Slot","",function(t)
  local n=tonumber(CFG.MacroSlot) or 1
  MSLOTS[n]=t
  saveMacro()
end,"2 Z | 1.5 M1 | 2.2 Sword X","Slot Steps",84)
ST.macroBox=mb
slider(pgK,"Velocidade do Macro","MacroSpeed",0.25,3,0.25,nil,"Macro Speed","x")
tog(pgK,"Repetir Macro em Loop","MacroLoop",nil,"Loop Macro")
tog(pgK,"Parar se não houver Alvo","MacroStopNoTarget",nil,"Stop Without Target")
btn(pgK,"Limpar Slot",function() FN.clearSlot() end,"Clear Slot")
btn(pgK,"Copiar Slot",function() FN.copySlot() end,"Copy Slot")
btn(pgK,"Colar Slot (Clipboard)",function() FN.pasteSlot() end,"Paste Slot (Clipboard)")
btn(pgK,"Salvar no Slot",function() FN.saveSlot() end,"Save to Slot")
note(pgK,"Formato: atraso + tecla, separados por |. Exemplo: 2 Z | 1.5 M1 | 2.2 Sword X. Grave tocando nos botões do painel.","Format: delay + key, separated by |. Example: 2 Z | 1.5 M1 | 2.2 Sword X. Record by tapping the pad buttons.",60)

local pgS=newPage("Config")
sect(pgS,"INTERFACE","INTERFACE")
slider(pgS,"Tamanho do Menu","MenuSize",0.7,1.3,0.05,function(v) uisc.Scale=v end,"Menu Size","x")
drop(pgS,"Idioma","Lang",{"Português","English"},function() applyLang() end,"Language")
tog(pgS,"Notificações","Notify",nil,"Notifications")
tog(pgS,"Vibração ao Tocar","Vibro",nil,"Tap Vibration")
sect(pgS,"CONTROLE","CONTROL")
tog(pgS,"Fixar Alvo Automaticamente","AutoLockTarget",nil,"Auto Lock Target")
note(pgS,"O painel touch foi removido. Para abrir o menu, toque no botão H2 na tela. Use Auto Skill, Auto M1 e o macro para atacar.","The touch pad was removed. Tap the H2 button on screen to open the menu. Use Auto Skill, Auto M1 and the macro to attack.",52)
sect(pgS,"DESEMPENHO","PERFORMANCE")
tog(pgS,"FPS Boost","FpsBoost",function(v) FN.fpsBoost(v) end,"FPS Boost")
tog(pgS,"Anti-AFK","AntiAfk",nil,"Anti AFK")
tog(pgS,"Rejoin ao Desconectar","Rejoin",nil,"Rejoin On Disconnect")
sect(pgS,"SISTEMA","SYSTEM")
btn(pgS,"Salvar Configurações",function() FN.saveNow() end,"Save Settings")
btn(pgS,"Copiar Loader",function() FN.copyLoader() end,"Copy Loader")
btn(pgS,"Descarregar Script",function() FN.unload() end,"Unload Script")
note(pgS,"Tudo fica salvo em Heavenbreaker2_Mobile.json. O menu abre/fecha pelo botão H2 na tela.","Everything is saved to Heavenbreaker2_Mobile.json. The menu opens/closes with the H2 button on screen.",52)

local pgI=newPage("Info")
local infoLogo=mk("ImageLabel",pgI,{Size=U2(1,-30,0,150),BackgroundTransparency=1,Image="",ScaleType=Enum.ScaleType.Fit,LayoutOrder=ord})
ord=ord+1
ST.infoLogo=infoLogo
sect(pgI,"HEAVENBREAKER 2 MOBILE","HEAVENBREAKER 2 MOBILE")
tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="Versão 1.0 Mobile  •  Blox Fruits  •  Maru PvP",Font=F.GothamMedium,TextSize=11,TextColor3=MU,LayoutOrder=ord}),"Versão 1.0 Mobile  •  Blox Fruits  •  Maru PvP","Version 1.0 Mobile  •  Blox Fruits  •  Maru PvP")
ord=ord+1
local infoFps=tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="FPS: --",Font=F.GothamBold,TextSize=12,TextColor3=GD,LayoutOrder=ord}),"FPS: --","FPS: --")
ord=ord+1
local infoPing=tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="Ping: --",Font=F.GothamBold,TextSize=12,TextColor3=GD,LayoutOrder=ord}),"Ping: --","Ping: --")
ord=ord+1
local infoPlayers=tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="Jogadores: --",Font=F.GothamBold,TextSize=12,TextColor3=GD,LayoutOrder=ord}),"Jogadores: --","Players: --")
ord=ord+1
local infoTarget=tx(mk("TextLabel",pgI,{Size=U2(1,0,0,20),Text="Alvo: nenhum",Font=F.GothamBold,TextSize=12,TextColor3=GD,LayoutOrder=ord}),"Alvo: nenhum","Target: none")
ord=ord+1
ST.infoFps=infoFps ST.infoPing=infoPing ST.infoPlayers=infoPlayers ST.infoTarget=infoTarget
sect(pgI,"COMO USAR","HOW TO USE")
note(pgI,"Sem botões de teclado: use Auto M1, Auto Skill e Macro na aba Combate. Toque no botão H2 na tela para abrir/fechar o menu.","No keyboard binds: use Auto M1, Auto Skill and Macro on the Combat tab. Tap the H2 button on screen to open/close the menu.",70)
note(pgI,"Feito para Blox Fruits. Use com responsabilidade.","Made for Blox Fruits. Use responsibly.",40)

--// ALVO / HUD / ESP / LOGO (escopo isolado)
do
  local function tryLogo()
    local path="hb2_logo.png"
    pcall(function()
      local data=game:HttpGet(LOGO)
      if writefile and type(data)=="string" and #data>1000 then writefile(path,data) end
    end)
    local cands={path}
    pcall(function() if getworkspacefolder then local f=getworkspacefolder() if f then table.insert(cands,f..path) end end end)
    local ok=false
    for _,p in ipairs(cands) do
      if not ok then pcall(function()
        if getcustomasset then
          local a=getcustomasset(p)
          if a and a~="" then
            ST.logo.Image=a ST.logo.Visible=true
            emblem.Visible=false
            if ST.title then ST.title.Position=U2(0,88,0,7) end
            if ST.sub then ST.sub.Position=U2(0,88,0,29) end
            if ST.infoLogo then ST.infoLogo.Image=a end
            ST.logoOk=true ok=true
          end
        end
      end) end
    end
    if not ok then pcall(function()
      ST.logo.Visible=false emblem.Visible=true
      if ST.infoLogo then ST.infoLogo.Visible=false end
      if ST.title then ST.title.Position=U2(0,54,0,7) end
      if ST.sub then ST.sub.Position=U2(0,54,0,29) end
    end) end
  end
  task.spawn(function() pcall(tryLogo) end)

  local function cam() return workspace.CurrentCamera end
  local function worldToScreen(pos)
    local c=cam()
    if not c then return Vector2.zero,false,0 end
    local v,on=c:WorldToScreenPoint(pos)
    return Vector2.new(v.X,v.Y),on,v.Z
  end
  local function partOf(c)
    if not c then return nil end
    if CFG.AimPart=="Torso" then return c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart") end
    return c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
  end
  local function validTarget(p)
    if p==LP then return false end
    local c=p.Character
    if not c then return false end
    local h=c:FindFirstChildOfClass("Humanoid")
    if not h or h.Health<=0 then return false end
    if CFG.TeamCheck and p.Team and LP.Team and p.Team==LP.Team then return false end
    if CFG.FriendCheck then
      local fr=false
      pcall(function() fr=p:IsFriendsWith(LP.UserId) end)
      if fr then return false end
    end
    return true
  end
  local function wallClear(from,part,targetChar)
    if not CFG.WallCheck then return true end
    local c=cam()
    if not c or not part then return true end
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
    if ST.lockedTarget then
      if validTarget(ST.lockedTarget) then return ST.lockedTarget end
      ST.lockedTarget=nil
    end
    local vp=c.ViewportSize
    local center=Vector2.new(vp.X*0.5,vp.Y*0.5)
    local fovPx=tonumber(CFG.FOV) or 180
    local cur=ST.target
    if cur and CFG.Sticky and validTarget(cur) then
      local part=partOf(cur.Character)
      if part then
        local sp,on,dp=worldToScreen(part.Position)
        if on and dp>0 and ((sp-center).Magnitude<=fovPx*1.35 or CFG.AimMode=="Nearest") and wallClear(c.CFrame.Position,part,cur.Character) then return cur end
      end
    end
    local best,bestScore=nil,math.huge
    for _,p in ipairs(P:GetPlayers()) do
      if validTarget(p) then
        local part=partOf(p.Character)
        if part then
          local sp,on,dp=worldToScreen(part.Position)
          if on and dp>0 then
            local dpx=(sp-center).Magnitude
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
  FN.partOf=partOf
  FN.validTarget=validTarget

  --// HUD DO ALVO
  local function buildHud()
    if ST.hud then return end
    local f=mk("Frame",gui,{Size=U2(0,240,0,78),Position=U2(0,14,1,-96),BackgroundColor3=PN,Visible=false,ZIndex=60})
    mk("UICorner",f,{CornerRadius=UD(0,10)})
    mk("UIStroke",f,{Color=GD,Thickness=1,Transparency=.4})
    local nm=mk("TextLabel",f,{Size=U2(1,-20,0,20),Position=U2(0,10,0,6),Text="",Font=F.GothamBold,TextSize=13,TextColor3=TX})
    local inf=mk("TextLabel",f,{Size=U2(1,-20,0,16),Position=U2(0,10,0,28),Text="",Font=F.Gotham,TextSize=10,TextColor3=MU})
    local stat=mk("TextLabel",f,{Size=U2(1,-20,0,16),Position=U2(0,10,0,46),Text="",Font=F.GothamBold,TextSize=10,TextColor3=GD})
    local bg=mk("Frame",f,{Size=U2(1,-20,0,6),Position=U2(0,10,0,66),BackgroundColor3=C(60,50,60)})
    local hf=mk("Frame",bg,{Size=U2(1,0,1,0),BackgroundColor3=AC})
    mk("UICorner",bg,{CornerRadius=UD(1,0)})
    ST.hud={f=f,nm=nm,inf=inf,stat=stat,hf=hf}
  end
  local function updateHud(t)
    buildHud()
    local h=ST.hud
    if not CFG.TargetHud or not t or not validTarget(t) then h.f.Visible=false return end
    local c=t.Character
    local humm=c and c:FindFirstChildOfClass("Humanoid")
    local root=c and c:FindFirstChild("HumanoidRootPart")
    local me=hrp()
    local d=(me and root) and math.floor((me.Position-root.Position).Magnitude) or 0
    local pv=plrPvp(t)
    local ken=plrKen(t)
    h.f.Visible=true
    h.nm.Text=t.DisplayName
    h.inf.Text="@"..t.Name.."  •  "..T("Nível","Lv").." "..plrLevel(t).."  •  "..d.." st"
    h.stat.Text=T("PvP","PvP")..": "..(pv==true and "ON" or pv==false and "OFF" or "?").."   "..T("Ken","Ken")..": "..(ken==true and "ON" or ken==false and "OFF" or "?")
    local hp=humm and math.clamp(humm.Health/math.max(humm.MaxHealth,1),0,1) or 0
    h.hf.Size=U2(hp,0,1,0)
  end
  FN.updateHud=updateHud

  --// ESP DE JOGADORES
  local ESPC={Vermelho=C(255,60,60),Dourado=GD,Verde=GR,Azul=C(70,150,255),Roxo=C(180,100,255)}
  local function targetColor() return ESPC[CFG.OutlineColor] or C(255,60,60) end
  local function dropEsp(e)
    if e then if e.bg then pcall(function() e.bg:Destroy() end) end if e.hl then pcall(function() e.hl:Destroy() end) end end
  end
  local function ensureEsp(p)
    local c=p.Character
    if not c then return nil end
    local head=c:FindFirstChild("Head")
    if not head then return nil end
    local e=ST.esp[p]
    if e and e.head==head and e.bg and e.bg.Parent and e.hl and e.hl.Parent then return e end
    if e then dropEsp(e) end
    local bg=Instance.new("BillboardGui")
    bg.Name="HB2M_ESP"
    bg.Size=U2(0,200,0,64)
    bg.StudsOffset=Vector3.new(0,3,0)
    bg.AlwaysOnTop=true
    bg.MaxDistance=1200
    bg.LightInfluence=0
    bg.ResetOnSpawn=false
    local nm=mk("TextLabel",bg,{Size=U2(1,0,0,20),Position=U2(0,0,0,0),Text=p.DisplayName,Font=F.GothamBold,TextSize=12,TextColor3=TX})
    local inf=mk("TextLabel",bg,{Size=U2(1,0,0,14),Position=U2(0,0,0,20),Text="",Font=F.Gotham,TextSize=10,TextColor3=MU})
    local isl=mk("TextLabel",bg,{Size=U2(1,0,0,14),Position=U2(0,0,0,34),Text="",Font=F.Gotham,TextSize=10,TextColor3=MU})
    local dst=mk("TextLabel",bg,{Size=U2(1,0,0,14),Position=U2(0,0,0,48),Text="",Font=F.GothamBold,TextSize=10,TextColor3=GD})
    local hb=mk("Frame",bg,{Size=U2(1,0,0,5),Position=U2(0,0,1,-5),BackgroundColor3=C(60,50,60)})
    local hf=mk("Frame",hb,{Size=U2(1,0,1,0),BackgroundColor3=AC})
    local av=mk("ImageLabel",bg,{Size=U2(0,38,0,38),Position=U2(0,0,0,3),Visible=false,BackgroundTransparency=1})
    bg.Parent=head
    local hl=Instance.new("Highlight")
    hl.Name="HB2M_HL"
    hl.FillTransparency=1
    hl.OutlineTransparency=0.2
    hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent=c
    e={bg=bg,nm=nm,inf=inf,isl=isl,dst=dst,hb=hb,hf=hf,av=av,hl=hl,head=head,char=c,uid=0}
    ST.esp[p]=e
    return e
  end
  local function updateEsp()
    if not CFG.Esp then
      for _,e in pairs(ST.esp) do if e.bg then e.bg.Enabled=false end if e.hl then e.hl.Enabled=false end end
      return
    end
    for _,p in ipairs(P:GetPlayers()) do
      if p~=LP and validTarget(p) then
        local e=ensureEsp(p)
        if e then
          local c=p.Character
          local h=c and c:FindFirstChildOfClass("Humanoid")
          local pos=c and c:FindFirstChild("HumanoidRootPart") and c.HumanoidRootPart.Position or Vector3.zero
          local me=hrp()
          local d=me and (me.Position-pos).Magnitude or 0
          local inRange=d<=(tonumber(CFG.EspRange) or 350) or p==ST.target
          e.bg.MaxDistance=math.clamp(tonumber(CFG.EspRange) or 350,50,2000)
          e.bg.Enabled=inRange
          e.nm.Visible=CFG.Name e.nm.Text=p.DisplayName
          e.inf.Visible=CFG.Name e.inf.Text="@"..p.Name.."  •  Lv "..plrLevel(p)
          e.isl.Visible=CFG.Island e.isl.Text=islandOf(pos)
          e.dst.Visible=CFG.Distance e.dst.Text=math.floor(d).." st"
          e.av.Visible=CFG.Avatar
          if CFG.Avatar then
            if e.uid~=p.UserId then e.uid=p.UserId pcall(function() local id=p.UserId task.spawn(function() local ok,img=pcall(function() return "rbxassetid://"..(game:GetService("Players"):GetUserThumbnailAsync(id,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)) end) if ok and e.av.Parent then e.av.Image=img end end) end) end
            e.nm.Position=U2(0,42,0,0) e.inf.Position=U2(0,42,0,20)
          else
            e.nm.Position=U2(0,0,0,0) e.inf.Position=U2(0,0,0,20)
          end
          local hp=h and math.clamp(h.Health/math.max(h.MaxHealth,1),0,1) or 0
          e.hf.Size=U2(hp,0,1,0)
          e.hb.Visible=CFG.Health e.hf.Visible=CFG.Health
          e.hl.Enabled=CFG.Outline and inRange
          e.hl.OutlineColor=(ST.target==p) and targetColor() or GD
        end
      end
    end
    for p,e in pairs(ST.esp) do
      if not validTarget(p) or not e.bg.Parent then dropEsp(e) ST.esp[p]=nil end
    end
  end
  FN.updateEsp=updateEsp

  --// ESP DE ITENS
  local function itemLabel(txt,col)
    local bg=Instance.new("BillboardGui")
    bg.Name="HB2M_ITEM"
    bg.Size=U2(0,120,0,22)
    bg.AlwaysOnTop=true
    bg.MaxDistance=900
    bg.LightInfluence=0
    bg.ResetOnSpawn=false
    local l=mk("TextLabel",bg,{Size=U2(1,0,1,0),BackgroundColor3=PN,BackgroundTransparency=.2,Text=txt,Font=F.GothamBold,TextSize=10,TextColor3=col or GD,TextXAlignment=Enum.TextXAlignment.Center})
    mk("UICorner",l,{CornerRadius=UD(0,5)})
    return bg,l
  end
  --// So frutas DROPADAS no chao (nao NPC, loja, acessorio ou UI)
  local BADN={"dealer","npc","vendor","shop","gacha","storage","caixa","caixas"}
  local function isDroppedFruit(o)
    if not o or o==LP.Character then return false end
    if not (o:IsA("Tool") or o:IsA("Model") or o:IsA("BasePart")) then return false end
    local nm=string.lower(o.Name)
    if not hasWord(nm,FRUITS) then return false end
    if hasWord(nm,BADN) then return false end
    local par=o.Parent
    if par then
      local pn=string.lower(par.Name)
      if par:IsA("Player") or hasWord(pn,BADN) or hasWord(pn,{"character","playergui","backpack"}) then return false end
    end
    local part=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
    if not part then return false end
    if part:FindFirstAncestorOfClass("Backpack") then return false end
    return true
  end
  FN.droppedFruits=function()
    local out={}
    for _,o in ipairs(workspace:GetDescendants()) do
      if isDroppedFruit(o) then
        local p=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
        if p then table.insert(out,{obj=o,part=p,name=o.Name}) end
      end
    end
    return out
  end
  local function scanItems()
    local me=hrp()
    if not me then return end
    local seen={}
    for _,o in ipairs(workspace:GetDescendants()) do
      if o:IsA("BasePart") or o:IsA("Model") then
        local nm=string.lower(o.Name)
        local isF=(CFG.FruitEsp or CFG.AutoCollectFruit) and isDroppedFruit(o)
        local isC=CFG.ChestEsp and (string.find(nm,"chest",1,true) or string.find(nm,"bau",1,true) or string.find(nm,"baú",1,true))
        if isF or isC then
          local part=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
          if part and (part.Position-me.Position).Magnitude<=math.min(tonumber(CFG.EspRange) or 350,600) then
            seen[o]=true
            local e=ST.itemEsp[o]
            local d=math.floor((part.Position-me.Position).Magnitude)
            if not e then
              local bg,l=itemLabel(isF and o.Name.."  ["..d.." st]" or "BAÚ • "..o.Name,isF and GR or GD)
              bg.Parent=part
              e={bg=bg,label=l}
              ST.itemEsp[o]=e
            end
            pcall(function() e.label.Text=isF and o.Name.."  ["..d.." st]" or "BAÚ • "..o.Name end)
          end
        end
      end
    end
    for o,e in pairs(ST.itemEsp) do
      if not seen[o] then pcall(function() if e.bg then e.bg:Destroy() end end) ST.itemEsp[o]=nil end
    end
  end
  FN.scanItems=scanItems
end

--// RUNTIME MOBILE (escopo isolado)
do
  local function camera() return workspace.CurrentCamera end
  local function snapAim()
    if not (CFG.AimSkill or CFG.AimGun) then return end
    local t=ST.target
    if not t or not FN.validTarget(t) then return end
    local part=FN.partOf(t.Character)
    if not part then return end
    local pos=part.Position
    local pr=tonumber(CFG.Prediction) or 0
    if pr>0 then pos=pos+part.AssemblyLinearVelocity*pr end
    local c=camera()
    if c then pcall(function() c.CFrame=CFrame.lookAt(c.CFrame.Position,pos) end) end
  end
  local function aimPos(p)
    local part=FN.partOf(p.Character)
    if not part then return nil end
    local pos=part.Position
    local pr=tonumber(CFG.Prediction) or 0
    if pr>0 then pos=pos+part.AssemblyLinearVelocity*pr end
    return pos
  end
  local function fovStep()
    local f=ST.fov
    if not f then return end
    f.Visible=(CFG.ShowFOV and gui.Enabled) and true or false
    if f.Visible then
      local r=math.clamp(tonumber(CFG.FOV) or 90,10,2000)
      f.Size=U2(0,r*2,0,r*2)
      f.Position=U2(.5,-r,.5,-r)
    end
  end
  local function aimStep(dt)
    if not CFG.Aim then return end
    local t=ST.target
    if not t or not FN.validTarget(t) then return end
    local pos=aimPos(t)
    local c=camera()
    if not pos or not c then return end
    local targetCF=CFrame.lookAt(c.CFrame.Position,pos)
    if CFG.LockCam then
      c.CFrame=targetCF
    else
      local k=math.clamp(tonumber(CFG.Smooth) or 4,1,20)
      local a=1-math.exp(-dt*(18/k))
      c.CFrame=c.CFrame:Lerp(targetCF,math.clamp(a,0,1))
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
  local function targetMark()
    if not CFG.Aim then return nil end
    local t=ST.target
    if t and FN.validTarget(t) and t.Character then return t.Character end
    return nil
  end

  conn(RS.RenderStepped,function(dt)
    if not Store.HB2M_RUNNING or not gui.Parent then return end
    fovStep()
    aimStep(dt)
    local f=ST.fps
    if type(f)~="number" then f=60 end
    ST.fps=f*0.9+(1/math.max(dt,0.0001))*0.1
  end)

  --// ALVO / MARCA VERMELHA / HUD / ESP
  local mark=nil
  task.spawn(function()
    while Store.HB2M_RUNNING and gui.Parent do
      local ok,res=pcall(FN.findTarget)
      if ok then ST.target=res else ST.target=nil end
      if ST.target and not FN.validTarget(ST.target) then ST.target=nil end
      local c=targetMark()
      if not c then
        if mark then pcall(function() mark:Destroy() end) mark=nil end
      else
        if not mark or mark.Parent~=c then
          if mark then pcall(function() mark:Destroy() end) end
          mark=Instance.new("Highlight")
          mark.Name="HB2M_TARGET_MARK"
          mark.FillTransparency=1
          mark.OutlineTransparency=0
          mark.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
          mark.Parent=c
        end
        pcall(function() mark.OutlineColor=ESPC[CFG.OutlineColor] or C(255,60,60) mark.Enabled=true end)
      end
      task.wait(0.1)
    end
  end)
  task.spawn(function() while Store.HB2M_RUNNING and gui.Parent do pcall(FN.updateHud,ST.target) task.wait(0.14) end end)
  task.spawn(function() while Store.HB2M_RUNNING and gui.Parent do pcall(FN.updateEsp) task.wait(0.35) end end)
  task.spawn(function() while Store.HB2M_RUNNING and gui.Parent do pcall(FN.scanItems) task.wait(1.5) end end)
  task.spawn(function()
    while Store.HB2M_RUNNING and gui.Parent do
      if ST.infoFps and ST.infoFps.Parent then
        local ping=0
        pcall(function() ping=math.floor((LP:GetNetworkPing() or 0)*1000) end)
        ST.infoFps.Text="FPS: "..math.floor(ST.fps or 0)
        ST.infoPing.Text="Ping: "..ping.." ms"
        ST.infoPlayers.Text=T("Jogadores: ","Players: ")..#P:GetPlayers()
        ST.infoTarget.Text=T("Alvo: ","Target: ")..(ST.target and ST.target.DisplayName or T("nenhum","none"))
      end
      task.wait(0.5)
    end
  end)

  --// ARMAS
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
      if string.find(n,"gun",1,true) or string.find(n,"bow",1,true) then return 21 end
      return 30
    end
    table.sort(list,function(a,b) return score(a)<score(b) end)
    local best=list[1]
    if force and current then
      local ok=pcall(function() h:UnequipTools() end)
      if not ok then return false end
      task.wait(0.05)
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

  --// COMBATE
  local function distTo(p)
    local me=hrp()
    local c=p and p.Character
    local r=c and c:FindFirstChild("HumanoidRootPart")
    if not me or not r then return nil end
    return (me.Position-r.Position).Magnitude,r
  end
  local function combatStep()
    local t=ST.target
    if t and FN.validTarget(t) then
      local d,root=distTo(t)
      if d and root then
        local me=hrp()
        if CFG.M1 and me and d<=(tonumber(CFG.M1Range) or 25) then
          local go=true
          if CFG.M1Ken and plrKen(LP)==false then go=false end
          if CFG.M1Fruit then
            local tool=LP.Character and LP.Character:FindFirstChildWhichIsA("Tool")
            if not tool or not string.find(string.lower(tool.Name),"fruit",1,true) then go=false end
          end
          if go and os.clock()-(ST.m1T or 0)>0.12 then
            ST.m1T=os.clock()
            if CFG.AimGun then snapAim() end
            m1()
          end
        end
        if CFG.AutoSkill and me and d<=(tonumber(CFG.SkillRange) or 100) then
          if os.clock()-(ST.skillT or 0)>=(tonumber(CFG.SkillDelay) or 0.25) then
            ST.skillT=os.clock()
            if CFG.AimSkill then snapAim() end
            if CFG.BreakKen and plrKen(t)==true then press("X")
            else
              local keys=skillKeys()
              ST.skillIdx=((ST.skillIdx or 0)%#keys)+1
              press(keys[ST.skillIdx])
            end
          end
        end
        if CFG.AutoWeapon and d<=(tonumber(CFG.SkillRange) or 100) and os.clock()-(ST.weaponT or 0)>1.6 then
          ST.weaponT=os.clock()
          pcall(equipBest,true)
        end
        if CFG.FlashStep and me and d>(tonumber(CFG.FlashDist) or 14) and d<90 and os.clock()-(ST.flashT or 0)>0.45 then
          ST.flashT=os.clock()
          local dir=root.Position-me.Position
          dir=Vector3.new(dir.X,0,dir.Z)
          if dir.Magnitude>0.5 then
            dir=dir.Unit
            local dest=root.Position-dir*(tonumber(CFG.FlashDist) or 14)
            pcall(function() me.CFrame=CFrame.new(dest+Vector3.new(0,2.5,0))*me.CFrame.Rotation end)
          end
        end
        return
      end
    end
    if CFG.AutoWeapon and os.clock()-(ST.weaponT or 0)>2 then ST.weaponT=os.clock() pcall(equipBest,true) end
  end
  task.spawn(function() while Store.HB2M_RUNNING and gui.Parent do pcall(combatStep) task.wait(0.04) end end)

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
          if tp<0.2 then return true end
        end
      end
    end
    return false
  end
  local function tryDodge()
    local now=os.clock()
    if now-(ST.dodgeT or 0)<(tonumber(CFG.DodgeCd) or 1) then return end
    local me=hrp()
    if not me then return end
    local best,bd=nil,math.huge
    for _,p in ipairs(P:GetPlayers()) do
      if p~=LP and FN.validTarget(p) then
        if (not CFG.DodgeTargetOnly) or p==ST.target then
          local c=p.Character
          local root=c and c:FindFirstChild("HumanoidRootPart")
          if root then
            local d=(root.Position-me.Position).Magnitude
            if d<=(tonumber(CFG.WatchRange) or 350) and d<bd and animDanger(p) then bd=d best=root end
          end
        end
      end
    end
    if not best then return end
    ST.dodgeT=now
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
    local watch=tonumber(CFG.WatchRange) or 350
    for _,o in ipairs(workspace:GetChildren()) do
      if o~=LP.Character and o~=workspace.CurrentCamera then
        local nm=string.lower(o.Name)
        if hasWord(nm,PROJ) then
          local base=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
          if base and (base.Position-me.Position).Magnitude<=watch then tryDodge() return end
        end
      end
    end
  end
  task.spawn(function()
    while Store.HB2M_RUNNING and gui.Parent do
      if CFG.Dodge then pcall(tryDodge) end
      if CFG.DodgeProj then pcall(projStep) end
      task.wait(0.14)
    end
  end)

--// MOVIMENTO / AUTOS / MACRO / SISTEMA (continuacao do runtime)
  local function applySpeed()
    local h=hum()
    if not h then return end
    h.WalkSpeed=CFG.SpeedOn and math.clamp(tonumber(CFG.Speed) or 200,1,1000) or (ST.baseSpeed or 16)
  end
  FN.applySpeed=applySpeed

  --// Watchdog: o Blox Fruits redefine WalkSpeed, entao reaplicamos
  local speedConn=nil
  local function watchSpeed()
    if speedConn then pcall(function() speedConn:Disconnect() end) speedConn=nil end
    local h=hum()
    if not h then return end
    pcall(function()
      speedConn=h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if Store.HB2M_RUNNING and CFG.SpeedOn and h.Parent then
          local want=math.clamp(tonumber(CFG.Speed) or 200,1,1000)
          if math.abs(h.WalkSpeed-want)>0.5 then h.WalkSpeed=want end
        end
      end)
    end)
  end
  FN.watchSpeed=watchSpeed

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

  local flyObj=nil
  local function setFlyVel(v)
    if not flyObj then return end
    pcall(function()
      if flyObj:IsA("LinearVelocity") then flyObj.VectorVelocity=v else flyObj.Velocity=v end
    end)
  end
  local function fly(on)
    if on==nil then on=CFG.Fly end
    if on then
      local me=hrp()
      local h=hum()
      if not me or not h then
        CFG.Fly=false
        notify(T("Voo","Fly"),T("Personagem não encontrado","Character not found"),2.5)
        return
      end
      if flyObj then pcall(function() flyObj:Destroy() end) flyObj=nil end
      local ok=pcall(function()
        local att=Instance.new("Attachment")
        att.Name="HB2M_FlyAtt"
        att.Parent=me
        local lv=Instance.new("LinearVelocity")
        lv.Name="HB2M_Fly"
        lv.Attachment0=att
        lv.MaxForce=100000
        lv.VectorVelocity=Vector3.zero
        lv.Parent=me
        flyObj=lv
      end)
      if not ok or not flyObj then
        pcall(function()
          local bv=Instance.new("BodyVelocity")
          bv.Name="HB2M_Fly"
          bv.MaxForce=Vector3.new(1e5,1e5,1e5)
          bv.Velocity=Vector3.zero
          bv.Parent=me
          flyObj=bv
        end)
      end
      h.PlatformStand=true
    else
      if flyObj then pcall(function() flyObj:Destroy() end) flyObj=nil end
      local me=hrp()
      if me then pcall(function() local a=me:FindFirstChild("HB2M_FlyAtt") if a then a:Destroy() end end) end
      local h=hum()
      if h then
        h.PlatformStand=false
        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
      end
    end
  end
  FN.fly=fly

  conn(RS.RenderStepped,function()
    if not Store.HB2M_RUNNING then return end
    if CFG.SpeedOn then
      local h=hum()
      local want=math.clamp(tonumber(CFG.Speed) or 200,1,1000)
      if h and h.Parent and math.abs(h.WalkSpeed-want)>0.5 then h.WalkSpeed=want end
    end
    if CFG.Fly then
      if not flyObj or not flyObj.Parent then
        pcall(fly,true)
      else
        local h=hum()
        local c=camera()
        local dir=Vector3.zero
        if c then
          if UIS:IsKeyDown(KC.W) then dir=dir+c.CFrame.LookVector end
          if UIS:IsKeyDown(KC.S) then dir=dir-c.CFrame.LookVector end
          if UIS:IsKeyDown(KC.A) then dir=dir-c.CFrame.RightVector end
          if UIS:IsKeyDown(KC.D) then dir=dir+c.CFrame.RightVector end
          if UIS:IsKeyDown(KC.Space) or ST.flyUp then dir=dir+Vector3.new(0,1,0) end
          if UIS:IsKeyDown(KC.LeftShift) or ST.flyDown then dir=dir-Vector3.new(0,1,0) end
        end
        if h then local md=h.MoveDirection if md.Magnitude>0.1 then dir=dir+md end end
        setFlyVel(dir.Magnitude>0 and dir.Unit*(tonumber(CFG.FlySpeed) or 120) or Vector3.zero)
      end
    end
  end)

  local function dash(extra)
    local me=hrp()
    local h=hum()
    if not me or not h then return end
    local c=camera()
    local dir=h.MoveDirection
    if dir.Magnitude<0.1 then dir=c and c.CFrame.LookVector or me.CFrame.LookVector end
    dir=Vector3.new(dir.X,0,dir.Z)
    if dir.Magnitude<0.1 then
      local f=me.CFrame.LookVector
      dir=Vector3.new(f.X,0,f.Z)
    end
    if dir.Magnitude<0.1 then dir=Vector3.new(0,0,-1) end
    dir=dir.Unit
    local dist=extra and (tonumber(CFG.ExtraDash) or 150) or (tonumber(CFG.DashLen) or 80)
    pcall(function()
      me.CFrame=CFrame.new(me.Position+dir*dist+Vector3.new(0,1.5,0))*me.CFrame.Rotation
      me.AssemblyLinearVelocity=Vector3.new(0,0,0)
    end)
  end
  FN.dash=dash

  local function waterY()
    local me=hrp()
    if not me then return nil end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={LP.Character}
    local r=workspace:Raycast(me.Position+Vector3.new(0,60,0),Vector3.new(0,-160,0),params)
    if r and r.Material==Enum.Material.Water then return r.Position.Y end
    for _,o in ipairs(workspace:GetChildren()) do
      if o:IsA("BasePart") and string.find(string.lower(o.Name),"water",1,true)
        and (o.Position-me.Position).Magnitude<=180 then
        return o.Position.Y+o.Size.Y*0.5
      end
    end
    return nil
  end
  local function waterStep()
    local me=hrp()
    local h=hum()
    if not me or not h or h.Health<=0 then return end
    local y=waterY()
    if not y then return end
    local target=y+2.5
    if me.Position.Y<target+1.5 then
      pcall(function()
        me.CFrame=CFrame.new(me.Position.X,target,me.Position.Z)*me.CFrame.Rotation
        me.AssemblyLinearVelocity=Vector3.new(me.AssemblyLinearVelocity.X,0,me.AssemblyLinearVelocity.Z)
      end)
    end
  end
  FN.waterStep=waterStep

  task.spawn(function()
    while Store.HB2M_RUNNING and gui.Parent do
      pcall(function()
        if CFG.Water then waterStep() end
        if CFG.Noclip then noclip(true) end
        if CFG.SpeedOn then applySpeed() watchSpeed() end
        if CFG.JumpOn then applyJump() end
      end)
      task.wait(0.12)
    end
  end)

  --// AUTOS
  local function autoBuso(on) if on then press("B") end end
  local function autoKen(on) if on then press("K") end end
  local function autoV3(on) if on then press("V") end end
  local function autoV4(on) if on then press("V") end end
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
        local p=b.AbsolutePosition+b.AbsoluteSize*0.5
        vim:SendMouseButtonEvent(p.X,p.Y,0,true,game,0)
        task.wait(0.06)
        vim:SendMouseButtonEvent(p.X,p.Y,0,false,game,0)
      end)
    end
    return true
  end
  FN.clickPvp=clickPvp

  task.spawn(function()
    while Store.HB2M_RUNNING and gui.Parent do
      pcall(function()
        local now=os.clock()
        if CFG.AutoKen and now-(ST.autoT.ken or 0)>3 then
          ST.autoT.ken=now
          if plrKen(LP)~=true then press("K") end
        end
        if (CFG.AutoPvp or CFG.AutoPvpOnDeath or CFG.SkipSafe) and now-(ST.autoT.pvp or 0)>2.5 then
          ST.autoT.pvp=now
          local on=plrPvp(LP)
          if on==false then
            ST.pvpUnknown=false
            clickPvp()
          elseif on==nil and not ST.pvpUnknown then
            ST.pvpUnknown=true
            clickPvp()
          end
        end
      end)
      task.wait(0.5)
    end
  end)

  conn(LP.Idled,function()
    if not CFG.AntiAfk then return end
    pcall(function()
      local vu=game:GetService("VirtualUser")
      vu:CaptureController()
      vu:ClickButton2(Vector2.new())
    end)
  end)
  task.spawn(function()
    local cg=game:GetService("CoreGui")
    while Store.HB2M_RUNNING and gui.Parent do
      if CFG.Rejoin then
        local ok,off=pcall(function()
          local pr=cg:FindFirstChild("RobloxPromptGui")
          local ov=pr and pr:FindFirstChild("promptOverlay")
          return ov and #ov:GetChildren()>0 or false
        end)
        if ok and off then pcall(function() TPS:Teleport(game.PlaceId,LP) end) break end
      end
      task.wait(2)
    end
  end)

  --// MACRO
  local function addStep(key,dt)
    if not ST.recsteps then ST.recsteps={} end
    local now=os.clock()
    local d=dt or math.max(now-(ST.recLast or now),0.05)
    if d>8 then d=0.6 end
    ST.recLast=now
    table.insert(ST.recsteps,{t=d,key=tostring(key)})
  end
  FN.addStep=addStep
  local function encodeSteps()
    local out={}
    for _,s in ipairs(ST.recsteps or {}) do table.insert(out,string.format("%.2f %s",s.t,s.key)) end
    return table.concat(out," | ")
  end
  local function refreshSlot()
    local n=tonumber(CFG.MacroSlot) or 1
    if ST.macroBox then
      ST.skipFocus=true
      ST.macroBox.Text=MSLOTS[n] or ""
      task.delay(0.08,function() ST.skipFocus=false end)
    end
  end
  FN.refreshSlot=refreshSlot
  local function record()
    if ST.rec then
      ST.rec=false
      local n=tonumber(CFG.MacroSlot) or 1
      MSLOTS[n]=encodeSteps()
      saveMacro() refreshSlot()
      notify(T("Macro","Macro"),T("Gravação salva no slot ","Recording saved to slot ")..n.." ("..#ST.recsteps..T(" passos"," steps")..")",4)
    else
      ST.rec=true ST.recsteps={} ST.recLast=os.clock()
      pcall(function() if ST.macroBox then ST.macroBox:ReleaseFocus() end end)
      notify(T("Macro","Macro"),T("Gravando... toque nos botões para gravar","Recording... tap the pad buttons"),3)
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
        pcall(equipBest,true) task.wait(0.12)
        if string.upper(trim(second))=="M1" then m1() else press(trim(second)) end
        return
      end
    end
    if string.upper(rest)=="M1" then m1() else press(rest) end
  end
  FN.runStep=runStep
  local function play()
    if ST.playing then ST.playStop=true return end
    local n=tonumber(CFG.MacroSlot) or 1
    local txt=MSLOTS[n]
    if not txt or txt=="" then notify(T("Macro","Macro"),T("Slot vazio","Empty slot"),3) return end
    ST.playing=true ST.playStop=false
    task.spawn(function()
      local speed=math.clamp(tonumber(CFG.MacroSpeed) or 1,0.1,5)
      local passes=0
      repeat
        passes=passes+1
        for seg in string.gmatch(txt,"[^|]+") do
          if ST.playStop or not Store.HB2M_RUNNING then break end
          seg=trim(seg)
          if seg~="" then
            local dl,rest=seg:match("^([%d%.]+)%s*(.+)$")
            if not dl then rest=seg dl="0.5" end
            local delay=math.clamp((tonumber(dl) or 0.5)/speed,0,10)
            if delay>0 then task.wait(delay) end
            if ST.playStop or not Store.HB2M_RUNNING then break end
            if CFG.MacroStopNoTarget and not (ST.target and FN.validTarget(ST.target)) then
              ST.playStop=true
              notify(T("Macro","Macro"),T("Parado: sem alvo","Stopped: no target"),3)
              break
            end
            pcall(runStep,rest)
          end
        end
        if CFG.MacroLoop and not ST.playStop then task.wait(0.4) end
      until not CFG.MacroLoop or ST.playStop or not Store.HB2M_RUNNING or passes>500
      ST.playing=false
    end)
  end
  FN.play=play
  local function saveSlot() saveMacro() refreshSlot() notify(T("Macro","Macro"),T("Slot ","Slot ")..(tonumber(CFG.MacroSlot) or 1)..T(" salvo"," saved"),3) end
  FN.saveSlot=saveSlot
  local function clearSlot()
    local n=tonumber(CFG.MacroSlot) or 1
    MSLOTS[n]="" saveMacro() refreshSlot()
    notify(T("Macro","Macro"),T("Slot ","Slot ")..n..T(" limpo"," cleared"),3)
  end
  FN.clearSlot=clearSlot
  local function copySlot()
    if type(setclipboard)~="function" then return end
    pcall(setclipboard,MSLOTS[tonumber(CFG.MacroSlot) or 1] or "")
    notify(T("Macro","Macro"),T("Slot copiado","Slot copied"),3)
  end
  FN.copySlot=copySlot
  local function pasteSlot()
    if type(getclipboard)~="function" then notify(T("Macro","Macro"),T("Clipboard indisponível","Clipboard unavailable"),3) return end
    local ok,txt=pcall(getclipboard)
    if not ok or type(txt)~="string" or txt=="" then notify(T("Macro","Macro"),T("Clipboard vazio","Empty clipboard"),3) return end
    local n=tonumber(CFG.MacroSlot) or 1
    MSLOTS[n]=txt saveMacro() refreshSlot()
    notify(T("Macro","Macro"),T("Macro colada no slot ","Macro pasted to slot ")..n,3)
  end
  FN.pasteSlot=pasteSlot

  --// COLETA / ARMAZENAR / FARM DE BAUS
  local function collectAt(part)
    if not part then return false end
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
  FN.collectAt=collectAt

  local function collectFruit()
    if type(FN.droppedFruits)~="function" then return false end
    local me=hrp()
    if not me then return false end
    local list=FN.droppedFruits()
    if #list==0 then
      notify(T("Coleta","Collect"),T("Nenhuma fruta no chão","No fruit on the ground"),2)
      return false
    end
    table.sort(list,function(a,b) return (a.part.Position-me.Position).Magnitude<(b.part.Position-me.Position).Magnitude end)
    local target=list[1]
    if (target.part.Position-me.Position).Magnitude>4 then
      pcall(function()
        me.CFrame=CFrame.new(target.part.Position+Vector3.new(0,2,0))*me.CFrame.Rotation
        me.AssemblyLinearVelocity=Vector3.zero
      end)
      task.wait(0.2)
    end
    local ok=collectAt(target.part)
    notify(T("Coleta","Collect"),target.name..(ok and T(" coletada"," collected") or T(" (interação enviada)"," (interaction sent)")),2)
    return true
  end
  FN.collectFruit=collectFruit

  local function storeFruit()
    local pg=LP:FindFirstChild("PlayerGui")
    if not pg then notify(T("Armazenar","Store"),T("Interface não encontrada","Interface not found"),3) return false end
    for _,d in ipairs(pg:GetDescendants()) do
      if d:IsA("GuiButton") then
        local text=d:IsA("TextButton") and tostring(d.Text) or ""
        local n=string.lower(d.Name.." "..text)
        if string.find(n,"store",1,true) or string.find(n,"armazen",1,true) or string.find(n,"guardar",1,true) then
          local fired=false
          if type(getconnections)=="function" then
            pcall(function() local cs=getconnections(d.MouseButton1Click) if cs and cs[1] then cs[1]:Fire() fired=true end end)
          end
          if not fired then pcall(function() d.MouseButton1Click:Fire() fired=true end) end
          notify(T("Armazenar","Store"),T("Fruta armazenada","Fruit stored"),2)
          return fired
        end
      end
    end
    notify(T("Armazenar","Store"),T("Botão de armazenar não encontrado","Store button not found"),3)
    return false
  end
  FN.storeFruit=storeFruit

  local function findChests()
    local list={}
    local me=hrp()
    for _,o in ipairs(workspace:GetDescendants()) do
      local nm=string.lower(o.Name)
      if (o:IsA("Model") or o:IsA("BasePart")) and (string.find(nm,"chest",1,true) or string.find(nm,"bau",1,true) or string.find(nm,"baú",1,true)) then
        local p=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
        if p and (not me or (p.Position-me.Position).Magnitude<=(tonumber(CFG.CollectRange) or 180)) then
          table.insert(list,{obj=o,part=p})
        end
      end
    end
    return list
  end
  local function chestFarmStep()
    if not CFG.AutoChestFarm then return end
    local me=hrp()
    if not me then return end
    local list=findChests()
    if #list==0 then return end
    table.sort(list,function(a,b) return (a.part.Position-me.Position).Magnitude<(b.part.Position-me.Position).Magnitude end)
    local t=list[1]
    if (t.part.Position-me.Position).Magnitude>4 then
      pcall(function()
        me.CFrame=CFrame.new(t.part.Position+Vector3.new(0,3,0))*me.CFrame.Rotation
        me.AssemblyLinearVelocity=Vector3.zero
      end)
      task.wait(0.3)
    else
      collectAt(t.part)
      task.wait(0.5)
    end
  end
  FN.chestFarmStep=chestFarmStep

  task.spawn(function()
    while Store.HB2M_RUNNING and gui.Parent do
      pcall(function()
        if CFG.AutoCollectFruit then FN.collectFruit() end
        if CFG.AutoChestFarm then chestFarmStep() end
      end)
      task.wait(0.4)
    end
  end)

  --// FLASH STEP PELO ALVO (igual ao PC)
  local function flashStep()
    local t=ST.target
    local me=hrp()
    local d,root=t and distTo(t)
    if not me or not root or not d then
      notify(T("Flash Step","Flash Step"),T("Sem alvo válido","No valid target"),2)
      return
    end
    if os.clock()-(ST.flashT or 0)<0.35 then return end
    ST.flashT=os.clock()
    local dir=root.Position-me.Position
    dir=Vector3.new(dir.X,0,dir.Z)
    if dir.Magnitude<0.5 then return end
    dir=dir.Unit
    local dest=root.Position-dir*math.min(tonumber(CFG.FlashDist) or 14,d*0.85)
    pcall(function() me.CFrame=CFrame.new(dest+Vector3.new(0,2.5,0))*me.CFrame.Rotation end)
  end
  FN.flashStep=flashStep
  FN.clearTargetMark=function() end

  --// BOTOES TOUCH -> ACOES
  local function tapSkill(key)
    if ST.rec then addStep(key) end
    if string.upper(key)=="M1" then m1() else press(key) end
  end
  FN.tapSkill=tapSkill
  local function tapAction(a)
    if ST.rec and a~="REC" and a~="PLAY" then addStep(a) end
    if a=="BUSO" then press("B")
    elseif a=="KEN" then press("K")
    elseif a=="V3" then press("V")
    elseif a=="V4" then press("V")
    elseif a=="PVP" then clickPvp()
    elseif a=="DASH" then dash(false)
    elseif a=="FLASH" then
      FN.flashStep()
    elseif a=="LOCK" then
      if ST.lockedTarget and FN.validTarget(ST.lockedTarget) then
        ST.lockedTarget=nil
        notify(T("Mira","Aim"),T("Alvo livre","Target freed"),2)
      elseif ST.target and FN.validTarget(ST.target) and (not CFG.LockInRange or distTo(ST.target)<=(tonumber(CFG.SkillRange) or 100)) then
        ST.lockedTarget=ST.target
        notify(T("Mira","Aim"),T("Alvo fixado: ","Target locked: ")..ST.target.DisplayName,2)
      end
    elseif a=="REC" then record()
    elseif a=="PLAY" then play()
    elseif a=="FLY" then
      CFG.Fly=not CFG.Fly
      fly(CFG.Fly)
      saveCfg()
    end
  end
  FN.tapAction=tapAction

  --// FPS / SISTEMA
  local fxSaved=nil
  local function fpsBoost(on)
    if on then
      if not fxSaved then
        local q=nil
        pcall(function() q=settings().Rendering.QualityLevel end)
        fxSaved={shadow=L.GlobalShadows,diff=L.EnvironmentDiffuseScale,spec=L.EnvironmentSpecularScale,quality=q}
      end
      pcall(function()
        L.GlobalShadows=false L.EnvironmentDiffuseScale=0 L.EnvironmentSpecularScale=0
        settings().Rendering.QualityLevel=1
      end)
    elseif fxSaved then
      pcall(function()
        L.GlobalShadows=fxSaved.shadow L.EnvironmentDiffuseScale=fxSaved.diff L.EnvironmentSpecularScale=fxSaved.spec
        if fxSaved.quality then settings().Rendering.QualityLevel=fxSaved.quality end
      end)
      fxSaved=nil
    end
  end
  FN.fpsBoost=fpsBoost
  local function saveNow()
    Store.HB2M_CFG={} for k,v in pairs(CFG) do Store.HB2M_CFG[k]=v end
    Store.HB2M_MACRO={} for i=1,5 do Store.HB2M_MACRO[i]=MSLOTS[i] end
    local done=false
    pcall(function() if writefile then writefile("Heavenbreaker2_Mobile.json",HS:JSONEncode({cfg=CFG,macro=MSLOTS})) done=true end end)
    notify(T("Configurações","Settings"),done and T("Salvo","Saved") or T("Salvo na sessão","Saved for session"),3)
  end
  FN.saveNow=saveNow
  local LOADERURL="https://raw.githubusercontent.com/Yuzorap53673gls/neter/main/Heavenbreaker2.Mobile.min.lua"
  local function copyLoader()
    local s='loadstring(game:HttpGet("'..LOADERURL..'"))()'
    if type(setclipboard)=="function" then pcall(setclipboard,s) notify(T("Loader","Loader"),T("Loader copiado","Loader copied"),3)
    else notify(T("Loader","Loader"),s,6) end
  end
  FN.copyLoader=copyLoader
  local function cleanup()
    Store.HB2M_RUNNING=false
    pcall(saveCfg)
    for _,c in ipairs(ST.cons) do pcall(function() c:Disconnect() end) end
    ST.cons={}
    for _,e in pairs(ST.esp) do pcall(dropEsp,e) end
    ST.esp={}
    for _,e in pairs(ST.itemEsp) do pcall(function() if e.bg then e.bg:Destroy() end end) end
    ST.itemEsp={}
    if mark then pcall(function() mark:Destroy() end) mark=nil end
    if speedConn then pcall(function() speedConn:Disconnect() end) speedConn=nil end
    if flyObj then pcall(function() flyObj:Destroy() end) flyObj=nil end
    pcall(fly,false)
    pcall(noclip,false)
    pcall(function()
      local h=hum()
      if h then
        if CFG.SpeedOn then h.WalkSpeed=ST.baseSpeed or 16 end
        if CFG.JumpOn then h.JumpPower=ST.baseJump or 50 end
      end
    end)
    pcall(fpsBoost,false)
    pcall(function() if ST.fov then ST.fov:Destroy() end end)
    pcall(function() if ST.pad then ST.pad:Destroy() end end)
    pcall(function() if gui then gui:Destroy() end end)
  end
  Store.HB2M_STOP=cleanup
  local function unload()
    notify("Heavenbreaker 2 Mobile",T("Script descarregado","Script unloaded"),2)
    task.delay(0.1,cleanup)
  end
  FN.unload=unload

  --// MOBILE SEM TECLAS: sem binds, sem captura de teclado
  FN.refreshPad=function() end
  conn(UIS.JumpRequest,function()
    if CFG.InfJump then
      local h=hum()
      if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    end
  end)

  --// PERSONAGEM
  local function onChar(c)
    local h=c and c:WaitForChild("Humanoid",10)
    if not h then return end
    task.wait(0.6)
    if not h.Parent then return end
    ST.baseSpeed=h.WalkSpeed ST.baseJump=h.JumpPower
    ST.ncSaved={}
    if CFG.SpeedOn then applySpeed() end
    if CFG.JumpOn then applyJump() end
    if CFG.Fly then task.wait(0.35) fly(true) end
    task.delay(1.2,function()
      if not Store.HB2M_RUNNING then return end
      if CFG.AutoBuso then autoBuso(true) end
      if CFG.AutoKen then autoKen(true) end
      if CFG.AutoV4 then autoV4(true) elseif CFG.AutoV3 then autoV3(true) end
      if CFG.AutoPvp or CFG.AutoPvpOnDeath or CFG.SkipSafe then ST.pvpUnknown=false clickPvp() end
    end)
  end
  conn(LP.CharacterAdded,onChar)
  if LP.Character then task.spawn(function() pcall(onChar,LP.Character) end) end

  --// INICIO
  pcall(function() uisc.Scale=CFG.MenuSize end)
  pcall(show,"Mira")
  pcall(refreshSlot)
  if CFG.FpsBoost then pcall(fpsBoost,true) end
  task.delay(0.6,function()
    if CFG.Notify then notify("Heavenbreaker 2 Mobile",T("Carregado! Use o painel touch.","Loaded! Use the touch pad."),5) end
  end)
end

