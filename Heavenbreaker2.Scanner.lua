--// HEAVENBREAKER 2 - SCANNER DO JOGO (uma unica opcao: ANALISAR TUDO)
local P=game:GetService("Players")
local HS=game:GetService("HttpService")
local LP=P.LocalPlayer
if not LP then return end
local Store=(typeof(getgenv)=="function" and getgenv()) or _G
if Store.HB2_SCAN_STOP then pcall(Store.HB2_SCAN_STOP) end
if Store.HB2_SCAN_GUI then pcall(function() Store.HB2_SCAN_GUI:Destroy() end) end
Store.HB2_SCAN_RUNNING=true

local U2=UDim2.new UD=UDim.new C=Color3.fromRGB
local GD=C(255,199,64) BG=C(18,16,22) PN=C(12,10,15) RW=C(30,26,34) TX=C(240,236,241) MU=C(150,142,152)
local gui=Instance.new("ScreenGui")
gui.Name="HB2_Scanner"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.DisplayOrder=9999
pcall(function() gui.Parent=(gethui and gethui()) or game:GetService("CoreGui") end)
if not gui.Parent then pcall(function() gui.Parent=LP:WaitForChild("PlayerGui",10) end) end
if not gui.Parent then gui:Destroy() return end
Store.HB2_SCAN_GUI=gui

local function mk(c,p,t)
  local o=Instance.new(c)
  if o:IsA("GuiObject") then o.BorderSizePixel=0 end
  if c=="TextLabel" then o.BackgroundTransparency=1 o.Text="" o.Font=Enum.Font.GothamBold o.TextXAlignment=Enum.TextXAlignment.Left o.TextTruncate=Enum.TextTruncate.AtEnd end
  if c=="TextButton" then o.Text="" o.AutoButtonColor=false o.Font=Enum.Font.GothamBold end
  if t then for k,v in pairs(t) do pcall(function() o[k]=v end) end end
  if p then o.Parent=p end
  return o
end

local win=mk("Frame",gui,{Size=U2(0,560,0,500),Position=U2(.5,-280,.5,-250),BackgroundColor3=BG,Active=true,ClipsDescendants=true})
mk("UICorner",win,{CornerRadius=UD(0,14)})
mk("UIStroke",win,{Color=GD,Thickness=2,Transparency=.3})
mk("TextLabel",win,{Size=U2(1,0,0,30),Position=U2(0,0,0,12),Text="HEAVENBREAKER 2  •  SCANNER",Font=Enum.Font.GothamBold,TextSize=16,TextColor3=GD,TextXAlignment=Enum.TextXAlignment.Center})
mk("TextLabel",win,{Size=U2(1,0,0,16),Position=U2(0,0,0,40),Text="Analisa missões, NPCs, história, ilhas e segredos",Font=Enum.Font.Gotham,TextSize=10,TextColor3=MU,TextXAlignment=Enum.TextXAlignment.Center})

local status=mk("TextLabel",win,{Size=U2(1,-24,0,22),Position=U2(0,12,0,64),Text="Pronto para analisar",Font=Enum.Font.GothamBold,TextSize=11,TextColor3=MU})
local btn=mk("TextButton",win,{Size=U2(1,-32,0,50),Position=U2(0,16,0,90),BackgroundColor3=C(120,88,30),Text="ANALISAR JOGO INTEIRO",Font=Enum.Font.GothamBold,TextSize=15,TextColor3=TX})
mk("UICorner",btn,{CornerRadius=UD(0,10)})
mk("UIStroke",btn,{Color=GD,Thickness=2})

--// ABAS
local tabs=mk("Frame",win,{Size=U2(1,-32,0,28),Position=U2(0,16,0,146),BackgroundColor3=RW})
mk("UICorner",tabs,{CornerRadius=UD(0,8)})
local tabBtns={}
local function tabBtn(txt,x,fn)
  local b=mk("TextButton",tabs,{Size=U2(0,180,0,22),Position=U2(0,x,0,3),BackgroundColor3=C(48,40,52),Text=txt,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=MU})
  mk("UICorner",b,{CornerRadius=UD(0,5)})
  b.MouseButton1Click:Connect(fn)
  table.insert(tabBtns,b)
  return b
end
local content=mk("Frame",win,{Size=U2(1,-32,1,-190),Position=U2(0,16,0,180),BackgroundTransparency=1})
local out=mk("ScrollingFrame",content,{Size=U2(1,0,1,0),BackgroundColor3=PN,ScrollBarThickness=6,ScrollBarImageColor3=GD,CanvasSize=U2(0,0,0,0)})
local ly=mk("UIListLayout",out,{Padding=UD(0,3),SortOrder=Enum.SortOrder.LayoutOrder})
mk("UIPadding",out,{PaddingLeft=UD(0,8),PaddingRight=UD(0,8),PaddingTop=UD(0,8),PaddingBottom=UD(0,8)})
pcall(function() ly:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() pcall(function() out.CanvasSize=U2(0,0,0,ly.AbsoluteContentSize.Y+10) end) end) end)

local textPage=mk("Frame",content,{Size=U2(1,0,1,0),BackgroundColor3=PN,Visible=false})
local textBox=mk("TextBox",textPage,{Size=U2(1,-8,1,-8),Position=U2(0,4,0,4),BackgroundColor3=PN,Text="",Font=Enum.Font.Gotham,TextSize=10,TextColor3=TX,TextEditable=true,MultiLine=true,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
mk("UICorner",textBox,{CornerRadius=UD(0,6)})
mk("UIPadding",textBox,{PaddingLeft=UD(0,8),PaddingRight=UD(0,8),PaddingTop=UD(0,8),PaddingBottom=UD(0,8)})

local function showTab(n)
  out.Visible=(n=="resultados")
  textPage.Visible=(n=="texto")
  for i,b in ipairs(tabBtns) do b.BackgroundColor3=((n=="resultados" and i==1) or (n=="texto" and i==2)) and C(70,48,40) or C(48,40,52) b.TextColor3=((n=="resultados" and i==1) or (n=="texto" and i==2)) and GD or MU end
end
tabBtn("RESULTADOS",8,function() showTab("resultados") end)
tabBtn("TEXTO COMPLETO",196,function() showTab("texto") end)
showTab("resultados")

local RESULT={}
local function fullText() return table.concat(RESULT,"\n\n") end
local function refreshText() pcall(function() textBox.Text=fullText() end) end
local function saveAnalysis()
  local txt=fullText()
  if txt=="" then status.Text="Nada para salvar" return end
  local ok=false
  pcall(function()
    if writefile then
      writefile("HB2_Scan.txt",txt)
      local d=os.date("*t")
      writefile("HB2_Scan_"..tostring(d.year)..tostring(d.month)..tostring(d.day).."_"..tostring(d.hour)..tostring(d.min)..".txt",txt)
      ok=true
    end
  end)
  status.Text=ok and ("Análise guardada: HB2_Scan.txt ("..#RESULT.." itens)") or "Sem acesso a arquivo"
end

local bar=mk("Frame",win,{Size=U2(1,-32,0,32),Position=U2(0,16,1,-44),BackgroundColor3=RW})
mk("UICorner",bar,{CornerRadius=UD(0,8)})
local function barBtn(txt,x,w,fn)
  local b=mk("TextButton",bar,{Size=U2(0,w,0,24),Position=U2(0,x,0,4),BackgroundColor3=C(50,42,54),Text=txt,Font=Enum.Font.GothamBold,TextSize=9,TextColor3=GD})
  mk("UICorner",b,{CornerRadius=UD(0,6)})
  b.MouseButton1Click:Connect(fn)
  return b
end
barBtn("LIMPAR",6,86,function() RESULT={} out:ClearAllChildren() mk("UIListLayout",out,{Padding=UD(0,3),SortOrder=Enum.SortOrder.LayoutOrder}) ly=out:FindFirstChildOfClass("UIListLayout") refreshText() status.Text="Resultado limpo" end)
barBtn("COPIAR",96,96,function()
  local s=fullText()
  if type(setclipboard)=="function" then pcall(setclipboard,s) status.Text="Copiado ("..#RESULT.." itens)"
  else textBox.Text=s showTab("texto") status.Text="Sem clipboard — use a aba TEXTO" end
end)
barBtn("GUARDAR ANÁLISE",196,152,saveAnalysis)
barBtn("VER TEXTO",352,100,function() refreshText() showTab("texto") end)
barBtn("FECHAR",456,86,function() pcall(function() gui:Destroy() end) Store.HB2_SCAN_RUNNING=false end)

local function line(t,col)
  local l=mk("TextLabel",out,{Size=U2(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=RW,Text=t,Font=Enum.Font.Gotham,TextSize=11,TextColor3=col or TX,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
  mk("UICorner",l,{CornerRadius=UD(0,6)})
  mk("UIPadding",l,{PaddingLeft=UD(0,8),PaddingRight=UD(0,8),PaddingTop=UD(0,6),PaddingBottom=UD(0,6)})
  pcall(function() out.CanvasSize=U2(0,0,0,ly.AbsoluteContentSize.Y+10) end)
  return l
end

--// PASSES DE ANALISE
local WORDS_QUEST={"quest","mission","missao","missão","story","historia","história","secret","secreta","hidden","mystery","event","chapter","capitulo","capítulo","task","objetivo","goal","daily","diaria","diária"}
local WORDS_ISLAND={"island","ilha","sea","mar","village","aldeia","town","cidade","jungle","selva","desert","deserto","snow","neve","castle","castelo","temple","templo","cave","gruta","mountain","montanha","port","porto","area","área","zone","regiao","região","world","mundo"}
local WORDS_NPC={"npc","dealer","merchant","vendedor","questgiver","mestre","master","trainer","instrutor","boss","shusui","sensei","warrior","guarde","guard","pirate","marine","marinheiro","seller","buyer","blacksmith","ferreiro","chef","cook","doctor","medico","médico"}

local function pathOf(o)
  local parts={}
  local cur=o
  for _=1,12 do
    if not cur or cur==game then break end
    table.insert(parts,1,cur.Name)
    cur=cur.Parent
  end
  return table.concat(parts,"/")
end
local function hasAny(s,list)
  s=string.lower(tostring(s or ""))
  for _,w in ipairs(list) do if string.find(s,w,1,true) then return w end end
  return nil
end

local function analyze()
  RESULT={}
  out:ClearAllChildren()
  ly=mk("UIListLayout",out,{Padding=UD(0,3),SortOrder=Enum.SortOrder.LayoutOrder})
  local seen={}
  local n=0
  local function add(cat,obj,extra)
    local key=cat.."|"..pathOf(obj)
    if seen[key] then return end
    seen[key]=true
    n=n+1
    local txt="["..cat.."] "..obj.Name.."\n"..pathOf(obj)
    if extra and extra~="" then txt=txt.."\n"..extra end
    table.insert(RESULT,txt)
    line(txt,cat=="MISSÃO SECRETA" and C(220,120,255) or cat=="NPC" and GD or TX)
    if n%8==0 then status.Text="Analisando... "..n.." itens" task.wait() end
  end

  status.Text="Analisando Workspace..."
  local ws=workspace
  pcall(function()
    for _,o in ipairs(ws:GetDescendants()) do
      if o:IsA("Model") or o:IsA("BasePart") or o:IsA("Folder") then
        local nm=o.Name
        local wq=hasAny(nm,WORDS_QUEST)
        local wi=hasAny(nm,WORDS_ISLAND)
        local wn=hasAny(nm,WORDS_NPC)
        if wq then
          if hasAny(nm,{"secret","secreta","hidden","mystery"}) then add("MISSÃO SECRETA",o,"palavra: "..wq)
          elseif hasAny(nm,{"story","historia","história","chapter","capitulo","capítulo"}) then add("MODO HISTÓRIA",o,"palavra: "..wq)
          else add("MISSÃO",o,"palavra: "..wq) end
        elseif wi then add("ILHA / REGIÃO",o,"palavra: "..wi)
        elseif wn and o:IsA("Model") then add("NPC",o,"palavra: "..wn) end
        -- NPC real: Humanoid sem jogador
        if o:IsA("Model") then
          local h=o:FindFirstChildOfClass("Humanoid")
          if h then
            local isPlayer=false
            for _,p in ipairs(P:GetPlayers()) do if p.Character==o then isPlayer=true break end end
            if not isPlayer then add("NPC (Humanoid)",o,"vida: "..tostring(math.floor(h.Health)).."/"..tostring(math.floor(h.MaxHealth))) end
          end
        end
      end
    end
  end)

  status.Text="Analisando ReplicatedStorage..."
  for _,svc in ipairs({game:GetService("ReplicatedStorage"),game:GetService("ServerStorage"),game:GetService("ServerScriptService")}) do
    pcall(function()
      for _,o in ipairs(svc:GetDescendants()) do
        if o:IsA("Folder") or o:IsA("Model") or o:IsA("LocalScript") or o:IsA("Script") then
          local w=hasAny(o.Name,WORDS_QUEST)
          if w then add("SISTEMA DE MISSÃO",o,"serviço: "..svc.Name.." • palavra: "..w) end
        end
      end
    end)
  end

  status.Text="Analisando interfaces..."
  pcall(function()
    for _,p in ipairs(P:GetPlayers()) do
      local pg=p:FindFirstChild("PlayerGui")
      if pg then
        for _,o in ipairs(pg:GetDescendants()) do
          if o:IsA("TextLabel") or o:IsA("TextButton") then
            local t=tostring(o.Text or "")
            if #t>3 and #t<120 then
              local w=hasAny(t,WORDS_QUEST)
              if w then add("TEXTO DE MISSÃO",o,"texto: "..t) end
            end
          end
        end
      end
    end
  end)

  status.Text="Analisando ilhas por posição..."
  pcall(function()
    local me=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if me then
      local list={}
      for _,o in ipairs(ws:GetChildren()) do
        if (o:IsA("Model") or o:IsA("Part")) and hasAny(o.Name,WORDS_ISLAND) then
          local part=o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart",true)
          if part then table.insert(list,{o=o,d=(part.Position-me.Position).Magnitude,p=part}) end
        end
      end
      table.sort(list,function(a,b) return a.d<b.d end)
      for _,v in ipairs(list) do
        add("ILHA (distância)",v.o,math.floor(v.d).." studs • "..tostring(v.p.Position))
      end
    end
  end)

  table.insert(RESULT,"=== TOTAL: "..n.." itens ===")
  line("=== TOTAL: "..n.." itens ===",GD)
  pcall(function() out.CanvasSize=U2(0,0,0,ly.AbsoluteContentSize.Y+10) end)
  pcall(refreshText)
  pcall(saveAnalysis)
  status.Text="Concluído: "..n.." itens • guardado e disponível em TEXTO"
  return n
end

btn.MouseButton1Click:Connect(function()
  if Store.HB2_SCAN_BUSY then return end
  Store.HB2_SCAN_BUSY=true
  btn.Text="ANALISANDO..."
  task.spawn(function()
    pcall(analyze)
    btn.Text="ANALISAR JOGO INTEIRO"
    Store.HB2_SCAN_BUSY=false
  end)
end)

Store.HB2_SCAN_STOP=function() Store.HB2_SCAN_RUNNING=false pcall(function() gui:Destroy() end) end
status.Text="Pronto — toque em ANALISAR JOGO INTEIRO"
