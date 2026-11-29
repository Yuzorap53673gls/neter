-- Ln Hub Mobile - bootstrap com log de erro visivel
local function boot()

--// LN HUB MOBILE - inspirado no video (HUD + Aimbot + ESP + Combate)
local P=game:GetService("Players")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local L=game:GetService("Lighting")
local HS=game:GetService("HttpService")
local SG=game:GetService("StarterGui")
local LP=P.LocalPlayer
if not LP then return end
local Store=(typeof(getgenv)=="function" and getgenv()) or _G
if Store.LNH_STOP then pcall(Store.LNH_STOP) end
if Store.LNH_OLD then pcall(function() Store.LNH_OLD:Destroy() end) end
Store.LNH_RUNNING=true

local U2=UDim2.new UD=UDim.new C=Color3.fromRGB F=Enum.Font EIT=Enum.UserInputType
local GD=C(255,199,64) GR=C(46,204,113) AC=C(226,54,74) BG=C(18,16,22) PN=C(12,10,15)
local RW=C(30,26,34) RV=C(42,36,48) TX=C(240,236,241) MU=C(150,142,152) CY=C(60,220,255)

local CFG={
 HubName="Ln HUB",ShowHud=true,ShowClock=true,ShowFps=true,ShowPing=true,
 Aim=false,AimMode="FOV",FOV=140,ShowCircle=true,Smooth=5,Prediction=0.15,
 AimPart="Head",TeamCheck=true,FriendCheck=true,M1=false,M1Range=25,
 AutoSkill=false,SkillKeys="Z X C V F",SkillDelay=0.25,SkillRange=100,
 EspFruit=false,EspNpc=false,EspRange=500,ShowRarity=true,ShowDistance=true,
 NpcMarker=true,FruitMarker=true,
 SpeedOn=false,Speed=200,JumpOn=false,Jump=100,Water=false,
 AntiAfk=true,PauseOnTap=true,MenuSize=1,Lang="Português",
}
local RARITY={Rare=C(255,120,60),Epic=C(200,100,255),Legendary=C(255,200,60),Mythic=C(255,80,120)}
local FRUITS={"rocket","spin","chop","spring","bomb","smoke","spike","flame","falcon","ice","sand","dark","diamond","light","rubber","barrier","magma","door","buddha","love","spider","sound","phoenix","portal","rumble","pain","blizzard","gravity","mammoth","trex","dough","shadow","venom","control","spirit","dragon","leopard","kitsune","yeti","gas"}
pcall(function()
 if isfile and readfile and isfile("LnHub.json") then
  local d=HS:JSONDecode(readfile("LnHub.json"))
  if type(d)=="table" then for k,v in pairs(d) do if CFG[k]~=nil and type(v)==type(CFG[k]) then CFG[k]=v end end end
 end
end)
for k,v in pairs(Store.LNH_CFG or {}) do if CFG[k]~=nil and type(v)==type(CFG[k]) then CFG[k]=v end end
local ST={cons={},esp={},target=nil,paused=false,fps=60,ping=0,circle=nil,hud=nil,menu=nil,
 baseSpeed=16,baseJump=50,speedConn=nil,flyObj=nil,ncSaved={},lastM1=0,lastSkill=0,skillIdx=0,savePending=false}
local FN={}
local function T(a,b) if CFG.Lang=="English" then return b end return a end
local function saveCfg()
 Store.LNH_CFG={}
 for k,v in pairs(CFG) do Store.LNH_CFG[k]=v end
 if not ST.savePending then
  ST.savePending=true
  task.delay(1,function() ST.savePending=false pcall(function() if writefile then writefile("LnHub.json",HS:JSONEncode(CFG)) end end) end)
 end
end
local function conn(sig,fn) local c=sig:Connect(fn) table.insert(ST.cons,c) return c end
local function hrp() local c=LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c=LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function notify(a,b,d)
 pcall(function() SG:SetCore("SendNotification",{Title=tostring(a),Text=tostring(b),Duration=d or 3}) end)
 if ST.toast then pcall(ST.toast,tostring(a),tostring(b),d or 3) end
end
local function hasWord(s,list)
 s=string.lower(tostring(s or ""))
 for _,w in ipairs(list) do if string.find(s,w,1,true) then return true end end
 return false
end
local function keyCodeOf(k)
 if typeof(k)=="EnumItem" then return k end
 local ok,r=pcall(function() return Enum.KeyCode[tostring(k):upper()] end)
 if ok and r then return r end
 return nil
end
local function press(key)
 local kc=keyCodeOf(key)
 if not kc then return false end
 if type(keypress)=="function" then if pcall(keypress,kc.Name) then return true end if pcall(keypress,kc) then return true end end
 if type(firekeypress)=="function" and pcall(firekeypress,kc) then return true end
 return pcall(function()
  local vim=game:GetService("VirtualInputManager")
  vim:SendKeyEvent(true,kc,false,game) task.wait(0.05) vim:SendKeyEvent(false,kc,false,game)
 end)
end
local function m1()
 if type(mouse1click)=="function" and pcall(mouse1click) then return end
 local vp=workspace.CurrentCamera.ViewportSize
 pcall(function()
  local vim=game:GetService("VirtualInputManager")
  vim:SendMouseButtonEvent(vp.X-24,vp.Y-24,0,true,game,0)
  task.wait(0.04)
  vim:SendMouseButtonEvent(vp.X-24,vp.Y-24,0,false,game,0)
 end)
end
local function validTarget(p)
 if p==LP then return false end
 local c=p.Character
 if not c then return false end
 local h=c:FindFirstChildOfClass("Humanoid")
 if not h or h.Health<=0 then return false end
 if CFG.TeamCheck and p.Team and LP.Team and p.Team==LP.Team then return false end
 if CFG.FriendCheck then local fr=false pcall(function() fr=p:IsFriendsWith(LP.UserId) end) if fr then return false end end
 return true
end
local function partOf(c)
 if not c then return nil end
 if CFG.AimPart=="Torso" then return c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart") end
 return c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
end
local function worldToScreen(pos)
 local c=workspace.CurrentCamera
 if not c then return Vector2.zero,false,0 end
 local v,on=c:WorldToScreenPoint(pos)
 return Vector2.new(v.X,v.Y),on,v.Z
end
local function findTarget()
 local c=workspace.CurrentCamera
 if not c then return nil end
 if ST.target and validTarget(ST.target) then return ST.target end
 local vp=c.ViewportSize
 local center=Vector2.new(vp.X*0.5,vp.Y*0.5)
 local best,bestScore=nil,math.huge
 for _,p in ipairs(P:GetPlayers()) do
  if validTarget(p) then
   local part=partOf(p.Character)
   if part then
    local sp,on,dp=worldToScreen(part.Position)
    if on and dp>0 then
     local dpx=(sp-center).Magnitude
     local d3=(part.Position-c.CFrame.Position).Magnitude
     if CFG.AimMode=="FOV" and dpx>(tonumber(CFG.FOV) or 140) then continue end
     local score=(CFG.AimMode=="Nearest") and d3 or dpx
     if score<bestScore then bestScore=score best=p end
    end
   end
  end
 end
 return best
end
FN.findTarget=findTarget

--// UI: HUD SUPERIOR + MENU LATERAL
local VPS=workspace.CurrentCamera.ViewportSize
local gui=Instance.new("ScreenGui")
gui.Name="LnHubMobile"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.DisplayOrder=9999
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent=(gethui and gethui()) or game:GetService("CoreGui") end)
if not gui.Parent then pcall(function() gui.Parent=LP:WaitForChild("PlayerGui",10) end) end
if not gui.Parent then gui:Destroy() Store.LNH_RUNNING=false return end
Store.LNH_OLD=gui

local function mk(c,p,t)
 local o=Instance.new(c)
 if o:IsA("GuiObject") then o.BorderSizePixel=0 end
 if c=="TextLabel" then o.BackgroundTransparency=1 o.Text="" o.Font=F.GothamBold o.TextXAlignment=Enum.TextXAlignment.Left o.TextTruncate=Enum.TextTruncate.AtEnd end
 if c=="TextButton" then o.Text="" o.AutoButtonColor=false o.Font=F.GothamBold end
 if t then for k,v in pairs(t) do pcall(function() o[k]=v end) end end
 if p then o.Parent=p end
 return o
end

--// HUD TOPO
local hud=mk("Frame",gui,{Size=U2(0,232,0,28),Position=U2(1,-240,0,6),BackgroundColor3=C(20,18,24),BackgroundTransparency=.35,ZIndex=100})
mk("UICorner",hud,{CornerRadius=UD(1,0)})
mk("UIStroke",hud,{Color=C(90,70,110),Thickness=1,Transparency=.4})
ST.hud=hud
local hudTxt=mk("TextLabel",hud,{Size=U2(1,-58,1,0),Position=U2(0,8,0,0),Text="Ln HUB",Font=F.GothamBold,TextSize=11,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=101})
ST.hudTxt=hudTxt
local pauseBtn=mk("TextButton",hud,{Size=U2(0,50,0,20),Position=U2(1,-54,.5,-10),BackgroundColor3=C(110,60,160),Text="Pausar",Font=F.GothamBold,TextSize=10,TextColor3=TX,ZIndex=102})
mk("UICorner",pauseBtn,{CornerRadius=UD(0,6)})
pauseBtn.MouseButton1Click:Connect(function()
 ST.paused=not ST.paused
 pauseBtn.Text=ST.paused and "Retomar" or "Pausar"
 pauseBtn.BackgroundColor3=ST.paused and C(150,50,60) or C(110,60,160)
 notify("Ln HUB",ST.paused and T("Script pausado","Script paused") or T("Script retomado","Script resumed"),2)
end)

--// BOTÃO DE ABRIR MENU (logo L)
local openBtn=mk("TextButton",gui,{Size=U2(0,52,0,52),Position=U2(0,8,0,96),BackgroundColor3=C(30,20,44),Text="L",Font=F.GothamBold,TextSize=24,TextColor3=C(190,110,255),ZIndex=100})
mk("UICorner",openBtn,{CornerRadius=UD(0,12)})
mk("UIStroke",openBtn,{Color=C(190,110,255),Thickness=2,Transparency=.2})
local logoGlow=mk("ImageLabel",openBtn,{Size=U2(1,0,1,0),BackgroundTransparency=1,Image="",ZIndex=99})
ST.logoGlow=logoGlow

--// MENU LATERAL
local panel=mk("Frame",gui,{Size=U2(0,320,1,-24),Position=U2(0,8,0,12),BackgroundColor3=BG,Visible=false,ZIndex=200,Active=true,ClipsDescendants=true})
ST.menu=panel
mk("UICorner",panel,{CornerRadius=UD(0,14)})
mk("UIStroke",panel,{Color=C(150,100,200),Thickness=2,Transparency=.3})
mk("TextLabel",panel,{Size=U2(1,0,0,26),Position=U2(0,0,0,10),Text="Ln HUB  •  MOBILE",Font=F.GothamBold,TextSize=15,TextColor3=C(190,120,255),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=201})
local closeBtn=mk("TextButton",panel,{Size=U2(0,28,0,24),Position=U2(1,-34,0,10),BackgroundColor3=RV,Text="X",Font=F.GothamBold,TextSize=12,TextColor3=TX,ZIndex=202})
mk("UICorner",closeBtn,{CornerRadius=UD(0,6)})
closeBtn.MouseButton1Click:Connect(function() panel.Visible=false end)
openBtn.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)

local tabsBar=mk("ScrollingFrame",panel,{Size=U2(1,-16,0,34),Position=U2(0,8,0,42),BackgroundColor3=PN,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,ZIndex=201})
mk("UIListLayout",tabsBar,{Padding=UD(0,4),FillDirection=Enum.FillDirection.Horizontal})
mk("UIPadding",tabsBar,{PaddingLeft=UD(0,4),PaddingTop=UD(0,4)})
task.spawn(function() for _=1,30 do if not tabsBar.Parent then break end pcall(function() tabsBar.CanvasSize=U2(0,tabsBar.UIListLayout.AbsoluteContentSize.X+8,0,0) end) task.wait(.2) end end)

local content=mk("Frame",panel,{Size=U2(1,-16,1,-90),Position=U2(0,8,0,82),BackgroundTransparency=1,ZIndex=201})
local pages,navs={},{}
local ord=0
local NAV={{k="Aimbot",pt="Aimbot"},{k="Combate",pt="Combate"},{k="ESP",pt="ESP"},{k="Move",pt="Move"},{k="Config",pt="Config"}}
local function newPage(k)
 local p=mk("ScrollingFrame",content,{Size=U2(1,0,1,0),BackgroundTransparency=1,ScrollBarThickness=5,ScrollBarImageColor3=C(190,120,255),CanvasSize=U2(0,0,0,0),Visible=false,ZIndex=202})
 local ly=mk("UIListLayout",p,{Padding=UD(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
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
for i,it in ipairs(NAV) do
 local b=mk("TextButton",tabsBar,{Size=U2(0,84,0,28),BackgroundColor3=RW,Text=it.pt,Font=F.GothamBold,TextSize=10,TextColor3=MU,LayoutOrder=i,ZIndex=202})
 mk("UICorner",b,{CornerRadius=UD(0,7)})
 local l=mk("TextLabel",b,{Size=U2(1,0,1,0),BackgroundTransparency=1,Text=it.pt,Font=F.GothamBold,TextSize=10,TextColor3=MU,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=203})
 b.MouseButton1Click:Connect(function() show(it.k) end)
 navs[it.k]={bg=b,tx=l}
 newPage(it.k)
end
show("Aimbot")

local LBL={}
local function tx(o,a,b) o.Text=(CFG.Lang=="English") and b or a table.insert(LBL,{o=o,a=a,b=b}) return o end
local function applyLang() for _,v in ipairs(LBL) do if v.o and v.o.Parent then v.o.Text=(CFG.Lang=="English") and v.b or v.a end end end

local function sect(par,t,en)
 ord=ord+1
 return tx(mk("TextLabel",par,{Size=U2(1,0,0,22),Text=t,Font=F.GothamBold,TextSize=11,TextColor3=C(190,120,255),TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=ord,ZIndex=203}),t,en or t)
end
local function row(par,h)
 ord=ord+1
 local r=mk("TextButton",par,{Size=U2(1,0,0,h or 44),BackgroundColor3=RW,LayoutOrder=ord,ZIndex=203})
 mk("UICorner",r,{CornerRadius=UD(0,9)})
 return r
end
local function lab(r,t)
 return mk("TextLabel",r,{Size=U2(1,-90,1,0),Position=U2(0,10,0,0),Text=t,Font=F.GothamMedium,TextSize=12,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=204})
end
local function tog(par,label,key,cb,en)
 local r=row(par,44)
 tx(lab(r,label),label,en or label)
 local pill=mk("Frame",r,{Size=U2(0,58,0,28),Position=U2(1,-68,.5,-14),BackgroundColor3=C(70,64,74),ZIndex=204})
 mk("UICorner",pill,{CornerRadius=UD(1,0)})
 local t=mk("TextLabel",pill,{Size=U2(1,0,1,0),Text="OFF",Font=F.GothamBold,TextSize=11,TextColor3=TX,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=205})
 local function paint() local on=CFG[key] and true or false pill.BackgroundColor3=on and GR or C(70,64,74) t.Text=on and "ON" or "OFF" end
 conn(r.MouseButton1Click,function() CFG[key]=not CFG[key] paint() saveCfg() if cb then pcall(cb,CFG[key]) end end)
 paint()
 return r
end
local function slider(par,label,key,mn,mx,st,cb,en,unit)
 ord=ord+1
 local r=mk("Frame",par,{Size=U2(1,0,0,60),BackgroundColor3=RW,LayoutOrder=ord,ZIndex=203})
 mk("UICorner",r,{CornerRadius=UD(0,9)})
 tx(mk("TextLabel",r,{Size=U2(1,-110,0,18),Position=U2(0,10,0,5),Text=label,Font=F.GothamMedium,TextSize=11,TextColor3=TX,ZIndex=204}),label,en or label)
 local val=mk("TextLabel",r,{Size=U2(0,104,0,18),Position=U2(1,-112,0,5),Text="",Font=F.GothamBold,TextSize=11,TextColor3=C(190,120,255),TextXAlignment=Enum.TextXAlignment.Right,ZIndex=204})
 local track=mk("Frame",r,{Size=U2(1,-28,0,12),Position=U2(0,14,0,38),BackgroundColor3=C(58,50,60),Active=true,ZIndex=204})
 mk("UICorner",track,{CornerRadius=UD(1,0)})
 local fill=mk("Frame",track,{Size=U2(0,0,1,0),BackgroundColor3=C(190,120,255),ZIndex=205})
 mk("UICorner",fill,{CornerRadius=UD(1,0)})
 local function paint()
  local v=tonumber(CFG[key]) or mn
  local a=math.clamp((v-mn)/math.max(mx-mn,.0001),0,1)
  fill.Size=U2(a,0,1,0)
  val.Text=(st<1 and string.format("%.2f",v) or tostring(math.floor(v+.5)))..(unit or "")
 end
 local function set(v)
  v=math.floor((v-mn)/st+.5)*st+mn v=math.clamp(v,mn,mx)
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
 local val=mk("TextLabel",r,{Size=U2(0,120,1,0),Position=U2(1,-132,0,0),Text=tostring(CFG[key]),Font=F.GothamBold,TextSize=11,TextColor3=C(190,120,255),TextXAlignment=Enum.TextXAlignment.Right,ZIndex=204})
 conn(r.MouseButton1Click,function()
  if ST.drop then pcall(function() ST.drop:Destroy() end) ST.drop=nil end
  local w=math.max(r.AbsoluteSize.X,160)
  local h=#options*34+8
  local x=math.clamp(r.AbsolutePosition.X,8,VPS.X-w-8)
  local y=math.min(r.AbsolutePosition.Y+r.AbsoluteSize.Y+2,VPS.Y-h-8)
  local pop=mk("Frame",gui,{Size=U2(0,w,0,h),Position=U2(0,x,0,y),BackgroundColor3=PN,ZIndex=500})
  mk("UICorner",pop,{CornerRadius=UD(0,9)})
  mk("UIListLayout",pop,{Padding=UD(0,2)})
  mk("UIPadding",pop,{PaddingTop=UD(0,4),PaddingLeft=UD(0,4),PaddingRight=UD(0,4)})
  for i,opt in ipairs(options) do
   local on=tostring(CFG[key])==opt
   local b=mk("TextButton",pop,{Size=U2(1,0,0,32),BackgroundColor3=on and RV or PN,Text=opt,Font=F.GothamMedium,TextSize=12,TextColor3=on and C(190,120,255) or TX,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=i,ZIndex=501})
   mk("UICorner",b,{CornerRadius=UD(0,6)})
   mk("UIPadding",b,{PaddingLeft=UD(0,10)})
   conn(b.MouseButton1Click,function() CFG[key]=opt val.Text=opt saveCfg() pcall(function() pop:Destroy() end) ST.drop=nil if cb then pcall(cb,opt) end end)
  end
  ST.drop=pop
 end)
 return r
end
local function btn(par,label,fn,en)
 local r=row(par,44)
 tx(lab(r,label),label,en or label)
 mk("TextLabel",r,{Size=U2(0,16,1,0),Position=U2(1,-24,0,0),Text=">",Font=F.GothamBold,TextSize=14,TextColor3=C(190,120,255),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=204})
 conn(r.MouseButton1Click,function() pcall(fn) end)
 return r
end
local function note(par,t,en,h)
 ord=ord+1
 local l=mk("TextLabel",par,{Size=U2(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=RW,Text=t,Font=F.Gotham,TextSize=10.5,TextColor3=MU,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,LayoutOrder=ord,ZIndex=203})
 mk("UICorner",l,{CornerRadius=UD(0,9)})
 mk("UIPadding",l,{PaddingLeft=UD(0,10),PaddingRight=UD(0,10),PaddingTop=UD(0,8),PaddingBottom=UD(0,8)})
 tx(l,t,en or t)
 return l
end

local function toast(a,b,d)
 local f=mk("Frame",gui,{Size=U2(0,250,0,52),Position=U2(.5,-125,0,42),BackgroundColor3=PN,ZIndex=600})
 mk("UICorner",f,{CornerRadius=UD(0,10)})
 mk("UIStroke",f,{Color=C(190,120,255),Thickness=1,Transparency=.4})
 mk("TextLabel",f,{Size=U2(1,-16,0,18),Position=U2(0,8,0,6),Text=tostring(a),Font=F.GothamBold,TextSize=11,TextColor3=C(190,120,255)})
 mk("TextLabel",f,{Size=U2(1,-16,0,24),Position=U2(0,8,0,24),Text=tostring(b),Font=F.Gotham,TextSize=10,TextColor3=TX,TextWrapped=true})
 task.delay(d or 3,function() pcall(function() f:Destroy() end) end)
end
ST.toast=toast

--// PAGINAS
local pgA=newPage("Aimbot")
sect(pgA,"AIMBOT","AIMBOT")
tog(pgA,"Ativar Aimbot","Aim",nil,"Enable Aimbot")
drop(pgA,"Modo","AimMode",{"FOV","Nearest"},nil,"Mode")
slider(pgA,"Raio do Círculo","FOV",40,400,5,nil,"Circle Radius"," px")
tog(pgA,"Mostrar Círculo Verde","ShowCircle",nil,"Show Green Circle")
slider(pgA,"Suavização","Smooth",1,20,1,nil,"Smoothness")
slider(pgA,"Predição","Prediction",0,0.5,0.005,nil,"Prediction")
drop(pgA,"Parte do Corpo","AimPart",{"Head","Torso"},nil,"Target Part")
tog(pgA,"Checar Time","TeamCheck",nil,"Team Check")
tog(pgA,"Ignorar Amigos","FriendCheck",nil,"Ignore Friends")
note(pgA,"Toque no botão AIMBOT no círculo para pausar/retomar. O círculo verde mostra o alcance da mira.","Tap the AIMBOT button on the circle to pause/resume. The green circle shows the aim range.",56)

local pgC=newPage("Combate")
sect(pgC,"COMBATE","COMBAT")
tog(pgC,"Auto M1","M1",nil,"Auto M1")
slider(pgC,"Alcance M1","M1Range",5,80,1,nil,"M1 Range")
tog(pgC,"Auto Skill","AutoSkill",nil,"Auto Skill")
slider(pgC,"Velocidade das Skills","SkillDelay",0.1,1,0.05,nil,"Skill Speed")
slider(pgC,"Alcance das Skills","SkillRange",10,400,5,nil,"Skill Range")
note(pgC,"As skills usam as teclas configuradas em ordem. O Aimbot garante que acertem o inimigo.","Skills use the configured keys in order. Aimbot makes them hit the enemy.",48)

local pgE=newPage("ESP")
sect(pgE,"FRUTAS","FRUITS")
tog(pgE,"ESP de Frutas","EspFruit",nil,"Fruit ESP")
tog(pgE,"Mostrar Raridade","ShowRarity",nil,"Show Rarity")
tog(pgE,"Mostrar Distância","ShowDistance",nil,"Show Distance")
sect(pgE,"NPC","NPC")
tog(pgE,"ESP de NPC","EspNpc",nil,"NPC ESP")
tog(pgE,"Marcador de NPC","NpcMarker",nil,"NPC Marker")
slider(pgE,"Distância do ESP","EspRange",50,1200,25,nil,"ESP Range"," st")
note(pgE,"Frutas mostram nome, raridade e distância. NPCs aparecem com marcador e distância.","Fruits show name, rarity and distance. NPCs appear with marker and distance.",52)

local pgM=newPage("Move")
sect(pgM,"MOVIMENTO","MOVEMENT")
tog(pgM,"Alterar Velocidade","SpeedOn",function(v) FN.applySpeed() end,"Change Speed")
slider(pgM,"Velocidade","Speed",16,500,1,function() FN.applySpeed() end,"Speed")
tog(pgM,"Alterar Pulo","JumpOn",function(v) FN.applyJump() end,"Change Jump")
slider(pgM,"Força do Pulo","Jump",50,300,5,function() FN.applyJump() end,"Jump Power")
tog(pgM,"Andar na Água","Water",nil,"Walk On Water")
note(pgM,"A velocidade é reaplicada automaticamente quando o jogo tenta redefini-la.","Speed is reapplied automatically when the game tries to reset it.",48)

local pgS=newPage("Config")
sect(pgS,"HUD","HUD")
tog(pgS,"Mostrar HUD","ShowHud",function(v) FN.refreshHud() end,"Show HUD")
tog(pgS,"Mostrar Relógio","ShowClock",nil,"Show Clock")
tog(pgS,"Mostrar FPS","ShowFps",nil,"Show FPS")
tog(pgS,"Mostrar Ping","ShowPing",nil,"Show Ping")
sect(pgS,"INTERFACE","INTERFACE")
slider(pgS,"Tamanho do Menu","MenuSize",0.7,1.3,0.05,function(v) panel.Size=U2(0,320*v,1,-24) end,"Menu Size","x")
drop(pgS,"Idioma","Lang",{"Português","English"},function() applyLang() end,"Language")
tog(pgS,"Anti-AFK","AntiAfk",nil,"Anti AFK")
sect(pgS,"SISTEMA","SYSTEM")
btn(pgS,"Salvar Configurações",function() saveCfg() notify("Ln HUB",T("Configurações salvas","Settings saved"),2) end,"Save Settings")
btn(pgS,"Copiar Loader",function()
 local s='loadstring(game:HttpGet("https://raw.githubusercontent.com/Yuzorap53673gls/neter/main/LnHub.Mobile.min.lua"))()'
 if type(setclipboard)=="function" then pcall(setclipboard,s) notify("Ln HUB",T("Loader copiado","Loader copied"),2) else notify("Ln HUB",s,6) end
end,"Copy Loader")
btn(pgS,"Descarregar",function()
 notify("Ln HUB",T("Script descarregado","Script unloaded"),2)
 task.delay(.1,function() if Store.LNH_STOP then pcall(Store.LNH_STOP) end end)
end,"Unload")
note(pgS,"Tudo salvo em LnHub.json. Toque no botão L para abrir/fechar o menu.","Everything saved to LnHub.json. Tap the L button to open/close the menu.",48)

--// RUNTIME: HUD / CIRCULO / AIMBOT / ESP / COMBATE
do
  local function refreshHud()
    if not ST.hud then return end
    ST.hud.Visible=CFG.ShowHud
  end
  FN.refreshHud=refreshHud
  pcall(refreshHud)

  --// CIRCULO VERDE COM BOTAO DE PAUSA
  local circle=mk("Frame",gui,{Size=U2(0,180,0,180),Position=U2(.5,-90,.5,-90),BackgroundTransparency=1,ZIndex=50,Visible=false})
  ST.circle=circle
  local stroke=mk("UIStroke",circle,{Color=C(60,220,255),Thickness=2,Transparency=.25})
  mk("UICorner",circle,{CornerRadius=UD(1,0)})
  local pauseCircle=mk("TextButton",circle,{Size=U2(0,128,0,26),Position=U2(.5,-64,.5,-13),BackgroundColor3=C(110,60,160),Text="AIMBOT: LIGADO",Font=F.GothamBold,TextSize=9,TextColor3=TX,ZIndex=51})
  mk("UICorner",pauseCircle,{CornerRadius=UD(1,0)})
  pauseCircle.MouseButton1Click:Connect(function()
    CFG.Aim=not CFG.Aim
    saveCfg()
    pauseCircle.Text=CFG.Aim and "AIMBOT: LIGADO (toque p/ pausar)" or "AIMBOT: PAUSADO (toque p/ ligar)"
    pauseCircle.BackgroundColor3=CFG.Aim and C(110,60,160) or C(90,50,60)
    notify("Ln HUB",CFG.Aim and T("Aimbot ligado","Aimbot on") or T("Aimbot pausado","Aimbot paused"),2)
  end)
  pauseCircle.Text="AIMBOT: LIGADO (toque p/ pausar)"

  conn(RS.RenderStepped,function(dt)
    if not Store.LNH_RUNNING then return end
    --// HUD
    if ST.hudTxt and ST.hudTxt.Parent then
      local s=CFG.HubName.."  |  "
      if CFG.ShowFps then s=s..math.floor(ST.fps).." FPS  |  " end
      if CFG.ShowPing then s=s..math.floor(ST.ping).." ms  |  " end
      if CFG.ShowClock then s=s..os.date("%H:%M") end
      ST.hudTxt.Text=s
    end
    --// CIRCULO
    circle.Visible=(CFG.Aim and CFG.ShowCircle)
    if circle.Visible then
      local r=math.clamp(tonumber(CFG.FOV) or 140,20,800)
      circle.Size=U2(0,r*2,0,r*2)
      circle.Position=U2(.5,-r,.5,-r)
      pauseCircle.Position=U2(.5,-64,.5,-r-13)
    end
    --// FPS
    ST.fps=ST.fps*0.9+(1/math.max(dt,0.0001))*0.1
    --// MIRA
    if CFG.Aim and not ST.paused then
      local t=FN.findTarget()
      ST.target=t
      if t and validTarget(t) then
        local c=workspace.CurrentCamera
        local part=partOf(t.Character)
        if c and part then
          local pos=part.Position
          local pr=tonumber(CFG.Prediction) or 0
          if pr>0 then pos=pos+part.AssemblyLinearVelocity*pr end
          local targetCF=CFrame.lookAt(c.CFrame.Position,pos)
          local k=math.clamp(tonumber(CFG.Smooth) or 5,1,20)
          local a=1-math.exp(-dt*(18/k))
          c.CFrame=c.CFrame:Lerp(targetCF,math.clamp(a,0,1))
        end
      end
    end
  end)

  task.spawn(function()
    while Store.LNH_RUNNING do
      pcall(function() ST.ping=math.floor((LP:GetNetworkPing() or 0)*1000) end)
      task.wait(1)
    end
  end)

  --// COMBATE
  local function skillKeys()
    local keys={}
    for k in string.gmatch(tostring(CFG.SkillKeys or "Z X C V F"),"%S+") do table.insert(keys,k) end
    if #keys==0 then keys={"Z","X","C","V","F"} end
    return keys
  end
  task.spawn(function()
    while Store.LNH_RUNNING and not ST.paused do
      pcall(function()
        local t=ST.target
        if t and validTarget(t) then
          local me=hrp()
          local root=t.Character and t.Character:FindFirstChild("HumanoidRootPart")
          if me and root then
            local d=(me.Position-root.Position).Magnitude
            if CFG.M1 and d<=(tonumber(CFG.M1Range) or 25) and os.clock()-ST.lastM1>0.12 then
              ST.lastM1=os.clock() m1()
            end
            if CFG.AutoSkill and d<=(tonumber(CFG.SkillRange) or 100) and os.clock()-ST.lastSkill>=(tonumber(CFG.SkillDelay) or 0.25) then
              ST.lastSkill=os.clock()
              local keys=skillKeys()
              ST.skillIdx=((ST.skillIdx or 0)%#keys)+1
              press(keys[ST.skillIdx])
            end
          end
        end
      end)
      task.wait(0.05)
    end
  end)

  --// ESP DE FRUTAS E NPCS
  local BAD={"dealer","npc","vendor","shop","gacha","storage","caixa","backpack","playergui"}
  local function isDroppedFruit(o)
    if not o or o==LP.Character then return false end
    if not (o:IsA("Tool") or o:IsA("Model") or o:IsA("BasePart")) then return false end
    local nm=string.lower(o.Name)
    if not hasWord(nm,FRUITS) then return false end
    if hasWord(nm,BAD) then return false end
    local par=o.Parent
    if par and (par:IsA("Player") or hasWord(par.Name,BAD)) then return false end
    local part=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
    if not part or part:FindFirstAncestorOfClass("Backpack") then return false end
    return true
  end
  local function rarityOf(name)
    local n=string.lower(name)
    if hasWord(n,{"mythic","mítica","kitsune","dragon","yeti"}) then return "Mythic",RARITY.Mythic end
    if hasWord(n,{"legendary","lendária","dough","venom","shadow","control","spirit"}) then return "Legendary",RARITY.Legendary end
    if hasWord(n,{"epic","épica","portal","rumble","blizzard","gravity","mammoth","trex"}) then return "Epic",RARITY.Epic end
    if hasWord(n,{"rare","rara","ice","light","magma","buddha","phoenix","sound"}) then return "Rare",RARITY.Rare end
    return "Common",TX
  end
  local function makeLabel(txt,col)
    local bg=Instance.new("BillboardGui")
    bg.Name="LNH_ESP"
    bg.Size=U2(0,190,0,26)
    bg.AlwaysOnTop=true
    bg.MaxDistance=1500
    bg.LightInfluence=0
    local l=mk("TextLabel",bg,{Size=U2(1,0,1,0),BackgroundColor3=PN,BackgroundTransparency=.35,Text=txt,Font=F.GothamBold,TextSize=10,TextColor3=col or GD,TextXAlignment=Enum.TextXAlignment.Center})
    mk("UICorner",l,{CornerRadius=UD(0,5)})
    return bg,l
  end
  local function espStep()
    local me=hrp()
    if not me then return end
    local seen={}
    local range=tonumber(CFG.EspRange) or 500
    --// FRUTAS
    for _,o in ipairs(workspace:GetDescendants()) do
      if (CFG.EspFruit or CFG.FruitMarker) and isDroppedFruit(o) then
        local part=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
        if part then
          local d=(part.Position-me.Position).Magnitude
          if d<=range then
            seen[o]=true
            local rname,rcol=rarityOf(o.Name)
            local txt=o.Name
            if CFG.ShowRarity then txt=txt.." ["..rname.."]" end
            if CFG.ShowDistance then txt=txt.." • "..math.floor(d).." studs" end
            local e=ST.esp[o]
            if not e or e.label~=txt then
              if e and e.bg then pcall(function() e.bg:Destroy() end) end
              local bg,l=makeLabel(txt,rcol)
              bg.Parent=part
              e={bg=bg,label=txt}
              ST.esp[o]=e
            end
          end
        end
      end
      --// NPCS
      if CFG.EspNpc and (o:IsA("Model") or o:IsA("BasePart")) then
        local h=o:FindFirstChildOfClass("Humanoid")
        if h and o~=LP.Character then
          local isPlayer=false
          for _,p in ipairs(P:GetPlayers()) do if p.Character==o then isPlayer=true break end end
          if not isPlayer then
            local part=o:IsA("BasePart") and o or o:FindFirstChild("HumanoidRootPart") or o:FindFirstChildWhichIsA("BasePart",true)
            if part then
              local d=(part.Position-me.Position).Magnitude
              if d<=range then
                seen[o]=true
                local txt=o.Name..(CFG.ShowDistance and (" • "..math.floor(d).."m") or "")
                local e=ST.esp[o]
                if not e or e.label~=txt then
                  if e and e.bg then pcall(function() e.bg:Destroy() end) end
                  local bg,l=makeLabel(txt,CY)
                  bg.Parent=part
                  if CFG.NpcMarker then
                    local mk2=Instance.new("Highlight")
                    mk2.Name="LNH_NPC"
                    mk2.FillTransparency=1
                    mk2.OutlineColor=CY
                    mk2.OutlineTransparency=.3
                    mk2.Parent=o
                    e={bg=bg,label=txt,hl=mk2}
                  else
                    e={bg=bg,label=txt}
                  end
                  ST.esp[o]=e
                end
              end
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
  task.spawn(function() while Store.LNH_RUNNING and not ST.paused do pcall(espStep) task.wait(.4) end end)

  --// MOVIMENTO
  local function applySpeed()
    local h=hum()
    if not h then return end
    h.WalkSpeed=CFG.SpeedOn and math.clamp(tonumber(CFG.Speed) or 200,1,1000) or (ST.baseSpeed or 16)
  end
  FN.applySpeed=applySpeed
  local function applyJump()
    local h=hum()
    if not h then return end
    if CFG.JumpOn then h.UseJumpPower=true h.JumpPower=math.clamp(tonumber(CFG.Jump) or 100,1,500)
    elseif ST.baseJump and ST.baseJump>0 then h.UseJumpPower=true h.JumpPower=ST.baseJump end
  end
  FN.applyJump=applyJump
  local function watchSpeed()
    if ST.speedConn then pcall(function() ST.speedConn:Disconnect() end) ST.speedConn=nil end
    local h=hum()
    if not h then return end
    pcall(function()
      ST.speedConn=h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if Store.LNH_RUNNING and CFG.SpeedOn and h.Parent then
          local want=math.clamp(tonumber(CFG.Speed) or 200,1,1000)
          if math.abs(h.WalkSpeed-want)>0.5 then h.WalkSpeed=want end
        end
      end)
    end)
  end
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
  task.spawn(function()
    while Store.LNH_RUNNING and not ST.paused do
      pcall(function()
        if CFG.SpeedOn then applySpeed() watchSpeed() end
        if CFG.JumpOn then applyJump() end
        if CFG.Water then waterStep() end
      end)
      task.wait(.12)
    end
  end)

  conn(LP.Idled,function()
    if not CFG.AntiAfk then return end
    pcall(function() local vu=game:GetService("VirtualUser") vu:CaptureController() vu:ClickButton2(Vector2.new()) end)
  end)

  local function onChar(c)
    local h=c and c:WaitForChild("Humanoid",10)
    if not h then return end
    task.wait(.5)
    if not h.Parent then return end
    ST.baseSpeed=h.WalkSpeed ST.baseJump=h.JumpPower
    if CFG.SpeedOn then applySpeed() end
    if CFG.JumpOn then applyJump() end
  end
  conn(LP.CharacterAdded,onChar)
  if LP.Character then task.spawn(function() pcall(onChar,LP.Character) end) end

  --// CLEANUP
  local function cleanup()
    Store.LNH_RUNNING=false
    pcall(saveCfg)
    for _,c in ipairs(ST.cons) do pcall(function() c:Disconnect() end) end
    ST.cons={}
    for _,e in pairs(ST.esp) do pcall(function() if e.bg then e.bg:Destroy() end if e.hl then e.hl:Destroy() end end) end
    ST.esp={}
    if ST.speedConn then pcall(function() ST.speedConn:Disconnect() end) ST.speedConn=nil end
    local h=hum()
    if h then
      if CFG.SpeedOn then h.WalkSpeed=ST.baseSpeed or 16 end
      if CFG.JumpOn then h.JumpPower=ST.baseJump or 50 end
    end
    pcall(function() if ST.circle then ST.circle:Destroy() end end)
    pcall(function() if gui then gui:Destroy() end end)
  end
  Store.LNH_STOP=cleanup

  task.delay(.6,function() notify("Ln HUB",T("Carregado! Toque no L para abrir o menu.","Loaded! Tap L to open the menu."),4) end)
end

end
local ok,err=pcall(boot)
if not ok then
 pcall(function()
  local g=Instance.new("ScreenGui")
  g.Name="LnHub_Error"
  g.IgnoreGuiInset=true
  g.DisplayOrder=99999
  g.Parent=(gethui and gethui()) or game:GetService("CoreGui") or LP:WaitForChild("PlayerGui")
  local f=Instance.new("TextLabel",g)
  f.Size=UDim2.new(1,-20,0,220)
  f.Position=UDim2.new(0,10,0,10)
  f.BackgroundColor3=Color3.fromRGB(50,12,12)
  f.TextColor3=Color3.fromRGB(255,140,140)
  f.Font=Enum.Font.GothamBold
  f.TextSize=13
  f.TextWrapped=true
  f.TextXAlignment=Enum.TextXAlignment.Left
  f.TextYAlignment=Enum.TextYAlignment.Top
  f.Text="LN HUB - ERRO:\n"..tostring(err)
 end)
end

