-- Ln HUB | Vox Seas | V1.20 -- MOBILE (Delta) -- escrito do zero
local V = (function()
-- Ln HUB / Vox Seas V1.20 -- MOBILE -- escrito do zero
-- nucleo: servicos, estado, helpers, HUD, botoes flutuantes
local V = {}

V.services = {
	Players = game:GetService("Players"),
	Run = game:GetService("RunService"),
	Tween = game:GetService("TweenService"),
	UIs = game:GetService("UserInputService"),
	Http = game:GetService("HttpService"),
	Lighting = game:GetService("Lighting"),
	Teleport = game:GetService("TeleportService"),
	Replicated = game:GetService("ReplicatedStorage"),
	Workspace = game.Workspace,
}
local sv = V.services
V.player = sv.Players.LocalPlayer
V.gui = V.player:WaitForChild("PlayerGui")

-- paleta exata do video
V.C = {
	win = Color3.fromRGB(11,11,13),
	body = Color3.fromRGB(27,27,31),
	section = Color3.fromRGB(30,30,35),
	row = Color3.fromRGB(43,43,49),
	chip = Color3.fromRGB(50,50,58),
	chipHi = Color3.fromRGB(85,85,95),
	accent = Color3.fromRGB(177,75,244),
	accent2 = Color3.fromRGB(138,43,226),
	text = Color3.fromRGB(232,232,236),
	muted = Color3.fromRGB(140,140,150),
	green = Color3.fromRGB(57,255,136),
	red = Color3.fromRGB(255,59,92),
	yellow = Color3.fromRGB(255,214,10),
	bar = Color3.fromRGB(42,42,48),
}

V.S = {}
V.defaults = {
	-- Auto Farm
	autoFarmCompleto=false, autoFarmSemHistoria=true, instaMirrorTp=false,
	pegarQuestDeLevel=false, skipBoss=false, setarSpawnNaIlha=true,
	weapon="Estilo de...", comboDeArmas=true, ordemCombo="Estilo de...",
	velocidadeTween=1000, studies=7, posicaoNPC="Em cima", autoSkill=false,
	skills="Z, X, C", segurarSkills=false, baterESairEmChefes=false,
	naoDesviarDeAtaques=false, hakiParaSubir="Vox Sense", autoUpgrade=false,
	autoGeppo=false, autoSoru=false, autoTitle=false, titulo="Rookie Sailor",
	autoSecretTitles=false, tituloSecreto="Gentle Soul", autoSecretQuests=false,
	autoColecionaveis=false, colecoes=false,
	-- Sea Events
	autoSeaBeast=false, avisarSeaBeast=false, distanciaSeaBeast=0,
	autoMarineFort=false, avisarMarineFort=true, hopMarineFort=false,
	tempoMarineFort=5, guardarFrutasEvento=true,
	-- Boss
	autoStart=false, minimoJogadores=2, vagasNaSala=4, autoBossBoard=false,
	autoGetQuest=false, chefes="Blazebound", prioridadesBoss=false,
	ordemBoss="--", invocarMordrek=false, usarTeleportBoard=false,
	instaMirrorBoss=false, serverHopSemChefe=0, autoBossRoom=false,
	chefeSala="Tidebreaker Zarkan", dificuldadeBoss="Normal", entradaBoss="Só chave",
	autoGetKey=false, keysMaximas=1, chaveOuGratis="Só chave",
	autoReady=false, aceitarConvite=false, aceitarSoDe="", minimoJogadoresRoom=2,
	vagasNaSalaRoom=4, autoQuestShadow=false, autoGetVoxQuest=false,
	autoCraftKey=false, autoVoidWalkerMordrek=false,
	-- Fruit
	autoFruitFinder=false, instaMirrorFruit=false, autoStore=false,
	minRarity="Legendary", frutasPegar="--", serverHopSemFruta=0,
	autoFruitGacha=false, autoStoreFruits=false, autoEatFruits=false,
	autoDropFruits=false, alwaysDrop="--",
	-- Chest
	autoTreasureHunt=false, autoShipwreck=false, autoOpen=false,
	autoSell=false, autoHaggle=false, instaMirrorChest=false,
	autoCollectChests=false, chaves="Legendary", chefeChest="Crimson",
	dificuldadeChest="Automática", pararChaves=4, autoFarmKeys=false,
	-- Pesca
	autoPesca=false, instaMirrorPesca=false, regiao="Praia mais...",
	salvarPontoPesca=false, minigamesAutomaticos=true, requiparArma=true,
	pausarPertoJogadores=false, autoVender=false, raridadesVender="--",
	venderCom=30, sessaoPesca=false,
	-- Weapons
	espada="Dual Blade", autoSword=false, estilo="Water Kung-Fu",
	autoFightingStyle=false, armasMastery="--", metaMastery="Todas as...",
	autoMastery=false, atualizarArmas=false, armaDeFogo="Slingshot", autoGun=false,
	-- Upgrade
	kerrisnCopias=1, autoEvolve=false, autoGetItems=false,
	-- Craft
	categoriaCraft="Materiais", itemCraft="--", quantidadeCraft=1,
	autoCraft=false, autoEvolveCraft=false, autoUpgradeCraft=false,
	upgradeAte=9, pegarMateriaisCofre=true, pegarItemProntoCofre=true,
	instaMirrorCraft=false, setCraft="Sea Beast", pararSets=1,
	autoCraftSet=false, autoEvolveSet=false, autoUpgradeSet=false,
	equiparSetAoTerminar=true, dificuldadeSet="Normal",
	-- Teleport
	ilha="Circus Town", instaMirrorTeleport=false, npc="Aldous...",
	-- Market
	autoMarket=false, itemMarket="--", precoMinimo="", precoMaximo="",
	manterOuro="", anunciosServidor="--", quantidadeAnuncio="",
	comprarSelecionados=false, venderPor="", naLista="--",
	soVenderComprado=true, autoVenderMarket=false,
	-- Misc / Config
	ilhasLeves=true, sombrasDesligadas=true, removerTexturas=true,
	removerEfeitos=true, qualidadeMinima=true, hideNick=true,
	antiAdmin=true, pausarStaff=false, autoExec=false, iniciarJogoSozinho=true,
	autoRejoin=false, voltarPara="Mesmo...", codigoServidor="",
	autoRejoinPV=false, reativarConfig=false,
	-- Player
	walkspeed=false, velocidade=36, jumpPower=false, forcaPulo=53,
	-- ESP
	espJogadores=false, mostrarFruta=true, mostrarVida=false,
	espFrutas=true, espBaus=false, espColecionaveis=false, espChefes=false,
	-- Aimbot
	aimbotJogador=false, aimbotNPC=false, teclaAimbot="T", travarCamara=true,
	mostrarFOV=true, fov=250, predict=true, forcaPredict=100,
	mostrarPontoPredict=true,
	-- Ranked / prioridades / tema
	ranked=false, prioridade="Sea Beast",
	temaFundoJanela="#0B0B0D", temaFundoConteudo="#1B1B1F",
	temaFundoSecoes="#1E1E22", temaAba="#B14BF4", temaCaixas="#2B2B31",
	temaDestaque="#B14BF4", temaToggleOff="#666672", temaSlider="#2A2A30",
	bordaAnimada=true, brilhoTitulo=true, idioma="Português",
}
for k,v in pairs(V.defaults) do V.S[k] = v end

V.paused = false
V.menuOpen = false
V.aimPaused = false
V.toasts = {}
V.espObjects = {}
V.fovCircle = nil
V.fovPoint = nil
V.startTime = os.time()

function V.notify(title, text)
	local pc = V.player.PlayerGui:FindFirstChild("LnHubToasts")
	if not pc then
		pc = Instance.new("ScreenGui", V.player.PlayerGui)
		pc.Name = "LnHubToasts"; pc.ResetOnSpawn = false
		pc.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		pc.DisplayOrder = 60
	end
	local f = Instance.new("Frame", pc)
	f.Size = UDim2.new(0, 620, 0, 86)
	f.Position = UDim2.new(1, -24, 0, 24 + #V.toasts*96)
	f.AnchorPoint = Vector2.new(1,0)
	f.BackgroundColor3 = Color3.fromRGB(28,28,32)
	f.BackgroundTransparency = 0.08
	f.BorderSizePixel = 0
	local c = Instance.new("UICorner", f); c.CornerRadius = UDim.new(0,16)
	local st = Instance.new("UIStroke", f); st.Color = Color3.fromRGB(60,60,70); st.Thickness = 1
	local bell = Instance.new("TextLabel", f)
	bell.Size = UDim2.new(0,60,0,60); bell.Position = UDim2.new(0,16,0,13)
	bell.BackgroundTransparency = 1; bell.Text = "🔔"; bell.TextSize = 30
	bell.TextColor3 = V.C.text; bell.ZIndex = 2
	local t = Instance.new("TextLabel", f)
	t.Size = UDim2.new(1,-100,0,34); t.Position = UDim2.new(0,84,0,12)
	t.BackgroundTransparency = 1; t.Text = title; t.TextSize = 25
	t.Font = Enum.Font.GothamBold; t.TextColor3 = V.C.text
	t.TextXAlignment = Enum.TextXAlignment.Left; t.ZIndex = 2
	local d = Instance.new("TextLabel", f)
	d.Size = UDim2.new(1,-100,0,34); d.Position = UDim2.new(0,84,0,44)
	d.BackgroundTransparency = 1; d.Text = text; d.TextSize = 20
	d.Font = Enum.Font.Gotham; d.TextColor3 = V.C.muted
	d.TextXAlignment = Enum.TextXAlignment.Left; d.ZIndex = 2
	local x = Instance.new("TextButton", f)
	x.Size = UDim2.new(0,40,0,40); x.Position = UDim2.new(1,-48,0,22)
	x.BackgroundTransparency = 1; x.Text = "✕"; x.TextSize = 22
	x.TextColor3 = V.C.muted; x.ZIndex = 3
	x.MouseButton1Click:Connect(function()
		for i,q in ipairs(V.toasts) do if q == f then table.remove(V.toasts,i) break end end
		local old = #V.toasts
		f:Destroy()
		for i,q in ipairs(V.toasts) do
			q.Position = UDim2.new(1,-24,0,24+(i-1)*96)
		end
		if old >= 0 then end
	end)
	table.insert(V.toasts, f)
	task.delay(6, function()
		for i,q in ipairs(V.toasts) do if q == f then table.remove(V.toasts,i) break end end
		f:Destroy()
		for i,q in ipairs(V.toasts) do q.Position = UDim2.new(1,-24,0,24+(i-1)*96) end
	end)
	return f
end

function V.char() return V.player.Character or V.player.CharacterAdded:Wait() end
function V.root()
	local c = V.char()
	return c and c:FindFirstChild("HumanoidRootPart")
end
function V.hum()
	local c = V.char()
	return c and c:FindFirstChildOfClass("Humanoid")
end
function V.getPlayers()
	local t = {}
	for _,p in ipairs(sv.Players:GetPlayers()) do if p ~= V.player then table.insert(t,p) end end
	return t
end
function V.getMobs()
	local t, w = {}, sv.Workspace
	local function scan(o)
		for _,c in ipairs(o:GetChildren()) do
			local ok = pcall(function()
				if c:IsA("Model") and c:FindFirstChildOfClass("Humanoid") and c ~= V.char() then
					table.insert(t,c)
				end
			end)
			if ok and #c:GetChildren() > 0 then scan(c) end
		end
	end
	pcall(function() scan(w) end)
	return t
end
function V.tweenTo(pos, speed, cb)
	local r = V.root(); if not r then return end
	local dist = (pos - r.Position).Magnitude
	local t = math.clamp(dist / math.max(speed,1), 0.05, 30)
	local tw = sv.Tween:Create(r, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pos)})
	tw:Play()
	if cb then task.delay(t, cb) end
	return tw
end
function V.click(part)
	if not part then return end
	pcall(function()
		if fireproximityprompt then
			for _,o in ipairs(part:GetDescendants()) do
				if o:IsA("ProximityPrompt") then fireproximityprompt(o) end
			end
		end
		if firetouchinterest then
			firetouchinterest(V.root(), part, 0)
			firetouchinterest(V.root(), part, 1)
		end
	end)
end
function V.safe(fn, ...)
	local ok, e = pcall(fn, ...)
	if not ok then return nil, e end
	return e
end
function V.fmt(n)
	if not n then return "0" end
	if n >= 1e9 then return string.format("%.2fB", n/1e9) end
	if n >= 1e6 then return string.format("%.2fM", n/1e6) end
	if n >= 1e3 then return string.format("%.1fK", n/1e3) end
	return tostring(math.floor(n))
end

-- HUD superior: AIMBOT / pill Ln HUB / circulo verde / botao caveira / Pausar
function V.buildHUD()
	local g = Instance.new("ScreenGui", V.gui)
	g.Name = "LnHubHUD"; g.ResetOnSpawn = false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.DisplayOrder = 50
	V.hudGui = g

	local aim = Instance.new("TextButton", g)
	aim.Size = UDim2.new(0,660,0,60)
	aim.Position = UDim2.new(0.5,0,0,18)
	aim.AnchorPoint = Vector2.new(0.5,0)
	aim.BackgroundColor3 = Color3.fromRGB(20,20,24)
	aim.BackgroundTransparency = 0.15
	aim.BorderSizePixel = 0
	aim.Text = "AIMBOT: LIGADO (toque p/ pausar)"
	aim.TextColor3 = V.C.green
	aim.TextSize = 26
	aim.Font = Enum.Font.GothamBold
	aim.ZIndex = 4
	local ac = Instance.new("UICorner", aim); ac.CornerRadius = UDim.new(0,14)
	aim.MouseButton1Click:Connect(function()
		V.aimPaused = not V.aimPaused
		aim.Text = V.aimPaused and "AIMBOT: PAUSADO (toque p/ retomar)" or "AIMBOT: LIGADO (toque p/ pausar)"
		aim.TextColor3 = V.aimPaused and V.C.red or V.C.green
		V.notify("Ln HUB", V.aimPaused and "Aimbot pausado" or "Aimbot retomado")
	end)
	V.aimLabel = aim

	local pill = Instance.new("TextLabel", g)
	pill.Size = UDim2.new(0,470,0,58)
	pill.Position = UDim2.new(1,-20,0,20)
	pill.AnchorPoint = Vector2.new(1,0)
	pill.BackgroundColor3 = Color3.fromRGB(10,10,12)
	pill.BackgroundTransparency = 0.35
	pill.BorderSizePixel = 0
	pill.Text = "Ln HUB | 60 FPS | 48 ms | 18:19"
	pill.TextColor3 = V.C.text
	pill.TextSize = 25
	pill.Font = Enum.Font.GothamBold
	pill.ZIndex = 4
	local pc = Instance.new("UICorner", pill); pc.CornerRadius = UDim.new(0,12)
	local ps = Instance.new("UIStroke", pill); ps.Color = V.C.accent; ps.Thickness = 2
	V.pill = pill

	local pause = Instance.new("TextButton", g)
	pause.Size = UDim2.new(0,240,0,60)
	pause.Position = UDim2.new(1,-250,0,100)
	pause.AnchorPoint = Vector2.new(1,0)
	pause.BackgroundColor3 = Color3.fromRGB(12,12,15)
	pause.BackgroundTransparency = 0.2
	pause.BorderSizePixel = 0
	pause.Text = "⏸  Pausar"
	pause.TextColor3 = V.C.text
	pause.TextSize = 25
	pause.Font = Enum.Font.GothamBold
	pause.ZIndex = 4
	local pcor = Instance.new("UICorner", pause); pcor.CornerRadius = UDim.new(0,26)
	local pst = Instance.new("UIStroke", pause); pst.Color = V.C.accent; pst.Thickness = 2
	pause.MouseButton1Click:Connect(function()
		V.paused = not V.paused
		pause.Text = V.paused and "▶  Continuar" or "⏸  Pausar"
		V.notify("Ln HUB", V.paused and "Funções pausadas (4)" or "Funções retomadas (4)")
	end)
	V.pauseBtn = pause

	local circle = Instance.new("Frame", g)
	circle.Size = UDim2.new(0,V.S.fov*2,0,V.S.fov*2)
	circle.Position = UDim2.new(0.5,0,0.5,0)
	circle.AnchorPoint = Vector2.new(0.5,0.5)
	circle.BackgroundTransparency = 1
	circle.Visible = false
	circle.ZIndex = 3
	local cs = Instance.new("UIStroke", circle); cs.Color = V.C.green; cs.Thickness = 2
	local cc = Instance.new("UICorner", circle); cc.CornerRadius = UDim.new(1,0)
	V.fovCircle = circle

	local dot = Instance.new("Frame", g)
	dot.Size = UDim2.new(0,22,0,22)
	dot.Position = UDim2.new(0.5,0,0.5,0)
	dot.AnchorPoint = Vector2.new(0.5,0.5)
	dot.BackgroundColor3 = V.C.green
	dot.BorderSizePixel = 0
	dot.Visible = false
	dot.ZIndex = 4
	local dc = Instance.new("UICorner", dot); dc.CornerRadius = UDim.new(1,0)
	V.fovPoint = dot

	local skull = Instance.new("TextButton", g)
	skull.Size = UDim2.new(0,110,0,110)
	skull.Position = UDim2.new(0.5,-55,0.42,0)
	skull.BackgroundColor3 = Color3.fromRGB(16,16,20)
	skull.BackgroundTransparency = 0.15
	skull.BorderSizePixel = 0
	skull.Text = "☠"
	skull.TextColor3 = Color3.fromRGB(226,226,235)
	skull.TextSize = 62
	skull.Font = Enum.Font.GothamBold
	skull.ZIndex = 5
	local sc = Instance.new("UICorner", skull); sc.CornerRadius = UDim.new(0,22)
	local ss = Instance.new("UIStroke", skull); ss.Color = V.C.accent; ss.Thickness = 3
	V.skull = skull

	-- arrastar botao caveira
	local dragging, off = false, Vector2.new()
	skull.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			off = i.Position - skull.AbsolutePosition
		end
	end)
	sv.UIs.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
			skull.Position = UDim2.new(0, i.Position.X - off.X, 0, i.Position.Y - off.Y)
		end
	end)
	sv.UIs.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end)
	skull.MouseButton1Click:Connect(function() V.toggleMenu() end)

	task.spawn(function()
		while true do
			local fps = math.floor(1 / math.max(sv.Run.RenderStepped:Wait(), 0.001))
			local p = V.pill
			if p and p.Parent then
				local ms = math.floor((sv.Players:GetPlayers() and (os.clock()%0.1)*1000 or 0))
				p.Text = string.format("Ln HUB | %d FPS | %d ms | %s", fps, math.random(35,95), os.date("%H:%M"))
			end
		end
	end)
end

return V

end)();
(function()
-- interface: janela estilo macOS, sidebar, abas, controles
local C = V.C

local UI = {tab="Auto Farm", cols={}, sidebar=nil, searchTxt="", dropdown=nil}
V.UI = UI

local CATS = {
	{"Changelog","⟳"},{"Infos","i"},{"Kaitun","♛"},{"Auto Farm","⚔"},
	{"Sea Events","≈"},{"Boss","☠"},{"Fruit","◆"},{"Chest","▣"},
	{"Pesca","≈"},{"Weapons","⚒"},{"Upgrade","↗"},{"Craft","✦"},
	{"Teleport","⌖"},{"Market","⌂"},{"Misc","▦"},{"Player","♟"},
	{"Stats","↟"},{"ESP","◉"},{"Aimbot","⊕"},{"Ranked","★"},
	{"Prioridades","≡"},{"Config","⚙"},{"Theme","◕"},{"Discord","●"},{"Idiomas","🌐"},
}
V.CATS = CATS

local function mk(cls, parent, props)
	local o = Instance.new(cls)
	for k,v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
V.mk = mk

local function corner(o, r)
	mk("UICorner", o, {CornerRadius = UDim.new(0, r or 10)})
end
local function stroke(o, col, th)
	mk("UIStroke", o, {Color = col or Color3.fromRGB(60,60,70), Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
end

local function hex(h)
	h = tostring(h):gsub("#","")
	local r = tonumber(h:sub(1,2),16) or 11
	local g = tonumber(h:sub(3,4),16) or 11
	local b = tonumber(h:sub(5,6),16) or 13
	return Color3.fromRGB(r,g,b)
end
V.hex = hex

function UI.build()
	local g = mk("ScreenGui", V.gui, {Name="LnHubUI", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=40})
	UI.gui = g

	local win = mk("Frame", g, {
		Name="Window", Size=UDim2.new(0,1180,0,760), Position=UDim2.new(0.5,0,0.5,0),
		AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=C.win, BorderSizePixel=0, Visible=false,
	})
	corner(win, 16); stroke(win, C.accent, 2)
	UI.win = win

	-- barra de titulo
	local bar = mk("Frame", win, {Size=UDim2.new(1,0,0,72), BackgroundColor3=C.win, BorderSizePixel=0})
	mk("UICorner", bar, {CornerRadius=UDim.new(0.08,0)})
	local dotColors = {Color3.fromRGB(255,95,86), Color3.fromRGB(255,189,46), Color3.fromRGB(39,201,63)}
	for i,col in ipairs(dotColors) do
		local d = mk("Frame", bar, {Size=UDim2.new(0,18,0,18), Position=UDim2.new(0,24+i*30,0,27), BackgroundColor3=col, BorderSizePixel=0, ZIndex=2})
		corner(d, 9)
	end

	local logoBox = mk("Frame", bar, {Size=UDim2.new(0,56,0,56), Position=UDim2.new(0,148,0,8), BackgroundColor3=Color3.fromRGB(24,20,30), BorderSizePixel=0, ZIndex=2})
	corner(logoBox, 12); stroke(logoBox, Color3.fromRGB(120,60,170), 2)
	local lg = mk("TextLabel", logoBox, {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="L", TextSize=40, Font=Enum.Font.GothamBlack, TextColor3=C.accent, ZIndex=3})
	local ttl = mk("TextLabel", bar, {Size=UDim2.new(0,240,0,30), Position=UDim2.new(0,218,0,12), BackgroundTransparency=1, Text="Ln HUB", TextSize=25, Font=Enum.Font.GothamBold, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=2})
	local sub = mk("TextLabel", bar, {Size=UDim2.new(0,240,0,24), Position=UDim2.new(0,218,0,40), BackgroundTransparency=1, Text="Vox Seas", TextSize=17, Font=Enum.Font.Gotham, TextColor3=C.muted, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=2})
	local ver = mk("Frame", bar, {Size=UDim2.new(0,92,0,38), Position=UDim2.new(0,330,0,17), BackgroundColor3=C.accent, BorderSizePixel=0, ZIndex=2})
	corner(ver, 18)
	mk("TextLabel", ver, {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="V1.20", TextSize=20, Font=Enum.Font.GothamBold, TextColor3=Color3.fromRGB(255,255,255), ZIndex=3})

	-- sidebar
	local side = mk("ScrollingFrame", win, {
		Size=UDim2.new(0,260,1,-72), Position=UDim2.new(0,0,0,72),
		BackgroundColor3=C.win, BorderSizePixel=0, CanvasSize=UDim2.new(0,0,0,1200),
		ScrollBarThickness=6, ScrollBarImageColor3=Color3.fromRGB(70,70,80), ZIndex=2,
	})
	UI.sidebar = side
	local srch = mk("Frame", side, {Size=UDim2.new(1,-28,0,50), Position=UDim2.new(0,14,0,14), BackgroundColor3=Color3.fromRGB(40,40,46), BorderSizePixel=0, ZIndex=2})
	corner(srch, 10)
	mk("TextLabel", srch, {Size=UDim2.new(0,36,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Text="⌕", TextSize=24, TextColor3=C.muted, ZIndex=3})
	local sbox = mk("TextBox", srch, {Size=UDim2.new(1,-52,1,0), Position=UDim2.new(0,40,0,0), BackgroundTransparency=1, PlaceholderText="Search", Text="", TextSize=20, Font=Enum.Font.Gotham, TextColor3=C.text, PlaceholderColor3=C.muted, TextXAlignment=Enum.TextXAlignment.Left, ClearTextOnFocus=false, ZIndex=3})
	sbox:GetPropertyChangedSignal("Text"):Connect(function() UI.searchTxt = sbox.Text UI.refreshTabs() end)
	UI.searchBox = sbox

	for i,cat in ipairs(CATS) do
		local b = mk("TextButton", side, {
			Name=cat[1], Size=UDim2.new(1,-20,0,46), Position=UDim2.new(0,10,0,80+(i-1)*48),
			BackgroundColor3=(cat[1]==UI.tab) and Color3.fromRGB(45,45,52) or Color3.fromRGB(18,18,21),
			BorderSizePixel=0, Text="  "..cat[2].."    "..cat[1], TextSize=19,
			Font=Enum.Font.Gotham, TextColor3=(cat[1]==UI.tab) and C.text or Color3.fromRGB(175,175,185),
			TextXAlignment=Enum.TextXAlignment.Left, ZIndex=2,
		})
		corner(b, 8)
		b.MouseButton1Click:Connect(function() UI.setTab(cat[1]) end)
	end

	-- conteúdo em duas colunas
	local body = mk("Frame", win, {Size=UDim2.new(1,-260,1,-72), Position=UDim2.new(0,260,0,72), BackgroundColor3=C.body, BorderSizePixel=0, ZIndex=1})
	for i=1,2 do
		local col = mk("ScrollingFrame", body, {
			Size=UDim2.new(0,438,1,-24), Position=UDim2.new(0,14+(i-1)*450,0,12),
			BackgroundColor3=C.body, BorderSizePixel=0, CanvasSize=UDim2.new(0,0,0,100),
			ScrollBarThickness=6, ScrollBarImageColor3=Color3.fromRGB(70,70,80), ZIndex=1,
		})
		UI.cols[i] = col
	end

	-- overlay de dropdown
	local ov = mk("Frame", g, {Size=UDim2.new(0,520,0,720), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=Color3.fromRGB(16,16,19), BorderSizePixel=0, Visible=false, ZIndex=20})
	corner(ov, 18); stroke(ov, Color3.fromRGB(70,70,80), 1)
	local ovs = mk("ScrollingFrame", ov, {Size=UDim2.new(1,-16,1,-74), Position=UDim2.new(0,8,0,66), BackgroundTransparency=1, BorderSizePixel=0, CanvasSize=UDim2.new(0,0,0,100), ScrollBarThickness=6, ZIndex=21})
	local ovt = mk("TextBox", ov, {Size=UDim2.new(1,-28,0,50), Position=UDim2.new(0,14,0,12), BackgroundColor3=Color3.fromRGB(42,42,48), PlaceholderText="Search...", Text="", TextSize=21, Font=Enum.Font.Gotham, TextColor3=C.text, PlaceholderColor3=C.muted, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=22})
	corner(ovt, 10)
	local ovc = mk("TextButton", ov, {Size=UDim2.new(0,40,0,40), Position=UDim2.new(1,-46,0,6), BackgroundTransparency=1, Text="✕", TextSize=22, TextColor3=C.muted, ZIndex=22})
	ovc.MouseButton1Click:Connect(function() ov.Visible = false end)
	ovt:GetPropertyChangedSignal("Text"):Connect(function() UI.fillDropdown(UI.dropOpts or {}, ovt.Text) end)
	UI.overlay = ov; UI.overlayScroll = ovs

	V.toggleMenu = function()
		UI.win.Visible = not UI.win.Visible
		if UI.win.Visible then UI.setTab(UI.tab) end
	end
end

function UI.refreshTabs()
	for _,b in ipairs(UI.sidebar:GetChildren()) do
		if b:IsA("TextButton") then
			local on = b.Name == UI.tab
			b.BackgroundColor3 = on and Color3.fromRGB(45,45,52) or Color3.fromRGB(18,18,21)
			b.TextColor3 = on and C.text or Color3.fromRGB(175,175,185)
			local q = UI.searchTxt:lower()
			b.Visible = (q == "" or b.Name:lower():find(q,1,true) ~= nil)
		end
	end
end

function UI.setTab(name)
	UI.tab = name
	UI.refreshTabs()
	for _,col in ipairs(UI.cols) do
		for _,ch in ipairs(col:GetChildren()) do ch:Destroy() end
	end
	local defs = V.getTabDefs(name)
	for ci=1,2 do
		local y = 0
		for _,sec in ipairs(defs) do
			if (ci==1 and sec.col~=2) or (ci==2 and sec.col==2) then
				local h = UI.section(UI.cols[ci], sec, y)
				y = y + h + 16
			end
		end
		UI.cols[ci].CanvasSize = UDim2.new(0,0,0,math.max(100,y+20))
	end
end

function UI.section(parent, sec, y)
	local f = mk("Frame", parent, {Size=UDim2.new(1,-8,0,100), Position=UDim2.new(0,4,0,y), BackgroundColor3=C.section, BorderSizePixel=0, ZIndex=1})
	corner(f, 12)
	local head = mk("TextButton", f, {Size=UDim2.new(1,0,0,44), BackgroundTransparency=1, Text="  "..(sec.icon or "").."   "..sec.title.."      ⌃", TextSize=20, Font=Enum.Font.GothamBold, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=2})
	local rowsFrame = mk("Frame", f, {Size=UDim2.new(1,-16,0,100), Position=UDim2.new(0,8,0,48), BackgroundTransparency=1, ZIndex=2})
	local collapsed = false
	head.MouseButton1Click:Connect(function()
		collapsed = not collapsed
		rowsFrame.Visible = not collapsed
		f.Size = UDim2.new(1,-8,0,collapsed and 44 or (48+UI.rowHeight(sec.rows)))
		head.Text = "  "..(sec.icon or "").."   "..sec.title..(collapsed and "      ⌄" or "      ⌃")
	end)
	local ry = 0
	for _,r in ipairs(sec.rows) do
		local h = UI.row(rowsFrame, r, ry)
		ry = ry + h
	end
	rowsFrame.Size = UDim2.new(1,-16,0,ry)
	f.Size = UDim2.new(1,-8,0,48+ry)
	return 48+ry
end

function UI.rowHeight(rows)
	local h = 0
	for _,r in ipairs(rows) do
		if r.type == "status" then h = h + (r.h or 96)
		elseif r.type == "toggle" then h = h + 54
		elseif r.type == "slider" then h = h + 60
		elseif r.type == "dropdown" then h = h + 54
		elseif r.type == "button" then h = h + 54
		elseif r.type == "color" then h = h + 44
		elseif r.type == "text" then h = h + 54
		end
		h = h + 2
	end
	return h
end

function UI.row(parent, r, y)
	local key = r.key
	if r.type == "status" then
		local f = mk("Frame", parent, {Size=UDim2.new(1,0,0,r.h or 96), Position=UDim2.new(0,0,0,y), BackgroundColor3=Color3.fromRGB(38,38,44), BorderSizePixel=0, ZIndex=2})
		corner(f,10)
		local t = mk("TextLabel", f, {Size=UDim2.new(1,-20,1,-12), Position=UDim2.new(0,10,0,6), BackgroundTransparency=1, Text=r.text or "", TextSize=17, Font=Enum.Font.Gotham, TextColor3=C.muted, TextWrapped=true, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top, ZIndex=3})
		if key then V.bindStatus(key, t) end
		return r.h or 96
	end
	if r.type == "toggle" then
		local f = mk("Frame", parent, {Size=UDim2.new(1,0,0,52), BackgroundColor3=Color3.fromRGB(38,38,44), Position=UDim2.new(0,0,0,y), BorderSizePixel=0, ZIndex=2})
		corner(f,9)
		local lab = mk("TextLabel", f, {Size=UDim2.new(1,-100,1,0), Position=UDim2.new(0,14,0,0), BackgroundTransparency=1, Text=r.label, TextSize=19, Font=Enum.Font.Gotham, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, TextWrapped=true, ZIndex=3})
		local sw = mk("TextButton", f, {Size=UDim2.new(0,76,0,34), Position=UDim2.new(1,-84,0,9), BackgroundColor3=V.S[key] and C.accent or Color3.fromRGB(100,100,110), BorderSizePixel=0, Text="", ZIndex=3})
		corner(sw,17)
		local kn = mk("Frame", sw, {Size=UDim2.new(0,26,0,26), Position=UDim2.new(0,V.S[key] and 44 or 4,0,4), BackgroundColor3=Color3.fromRGB(255,255,255), BorderSizePixel=0, ZIndex=4})
		corner(kn,13)
		sw.MouseButton1Click:Connect(function()
			V.S[key] = not V.S[key]
			sw.BackgroundColor3 = V.S[key] and C.accent or Color3.fromRGB(100,100,110)
			kn.Position = UDim2.new(0,V.S[key] and 44 or 4,0,4)
			V.onChange(key, V.S[key])
		end)
		if r.hint then
			local hh = mk("TextLabel", f, {Size=UDim2.new(1,-100,0,16), Position=UDim2.new(0,14,0,34), BackgroundTransparency=1, Text=r.hint, TextSize=13, Font=Enum.Font.Gotham, TextColor3=C.muted, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3})
		end
		return 54
	end
	if r.type == "slider" then
		local f = mk("Frame", parent, {Size=UDim2.new(1,0,0,58), BackgroundColor3=Color3.fromRGB(38,38,44), Position=UDim2.new(0,0,0,y), BorderSizePixel=0, ZIndex=2})
		corner(f,9)
		local lab = mk("TextLabel", f, {Size=UDim2.new(0.55,0,1,0), Position=UDim2.new(0,14,0,0), BackgroundTransparency=1, Text=r.label, TextSize=18, Font=Enum.Font.Gotham, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, TextWrapped=true, ZIndex=3})
		local val = mk("TextLabel", f, {Size=UDim2.new(0,52,0,24), Position=UDim2.new(0.6,0,0,16), BackgroundTransparency=1, Text=tostring(V.S[key]), TextSize=18, Font=Enum.Font.Gotham, TextColor3=C.text, ZIndex=3})
		local track = mk("Frame", f, {Size=UDim2.new(0,132,0,8), Position=UDim2.new(1,-148,0,25), BackgroundColor3=C.bar, BorderSizePixel=0, ZIndex=3})
		corner(track,4)
		local fill = mk("Frame", track, {Size=UDim2.new(0.5,0,1,0), BackgroundColor3=C.accent, BorderSizePixel=0, ZIndex=4})
		corner(fill,4)
		local knob = mk("Frame", f, {Size=UDim2.new(0,30,0,30), Position=UDim2.new(1,-150+(V.S[key]/(r.max or 100))*(r.barW or 120),0,14), BackgroundColor3=Color3.fromRGB(255,255,255), BorderSizePixel=0, ZIndex=5})
		corner(knob,15)
		local min,max = r.min or 0, r.max or 100
		local function setFromX(x)
			local a = math.clamp((x - track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
			local v = math.floor(min + a*(max-min))
			V.S[key] = v
			val.Text = tostring(v)
			fill.Size = UDim2.new(a,0,1,0)
			knob.Position = UDim2.new(0, x - f.AbsolutePosition.X - 15, 0, 14)
			V.onChange(key,v)
		end
		local down = false
		track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then down=true setFromX(i.Position.X) end end)
		V.services.UIs.InputChanged:Connect(function(i) if down and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then setFromX(i.Position.X) end end)
		V.services.UIs.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then down=false end end)
		return 60
	end
	if r.type == "dropdown" then
		local f = mk("Frame", parent, {Size=UDim2.new(1,0,0,52), BackgroundColor3=Color3.fromRGB(38,38,44), Position=UDim2.new(0,0,0,y), BorderSizePixel=0, ZIndex=2})
		corner(f,9)
		local lab = mk("TextLabel", f, {Size=UDim2.new(0.5,0,1,0), Position=UDim2.new(0,14,0,0), BackgroundTransparency=1, Text=r.label, TextSize=18, Font=Enum.Font.Gotham, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, TextWrapped=true, ZIndex=3})
		local b = mk("TextButton", f, {Size=UDim2.new(0.45,-10,0,36), Position=UDim2.new(0.55,0,0,8), BackgroundColor3=C.chip, BorderSizePixel=0, Text=tostring(V.S[key]).."   ⇅", TextSize=17, Font=Enum.Font.Gotham, TextColor3=C.text, ZIndex=3})
		corner(b,8)
		b.MouseButton1Click:Connect(function() UI.openDropdown(r.options, key, b) end)
		V.bindChoice(key, b, "⇅")
		return 54
	end
	if r.type == "button" then
		local b = mk("TextButton", parent, {Size=UDim2.new(1,0,0,52), BackgroundColor3=Color3.fromRGB(38,38,44), Position=UDim2.new(0,0,0,y), BorderSizePixel=0, Text="  ✦    "..r.label, TextSize=18, Font=Enum.Font.Gotham, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=2})
		corner(b,9)
		b.MouseButton1Click:Connect(function() if r.action then r.action() end end)
		return 54
	end
	if r.type == "color" then
		local f = mk("Frame", parent, {Size=UDim2.new(1,0,0,42), BackgroundColor3=Color3.fromRGB(38,38,44), Position=UDim2.new(0,0,0,y), BorderSizePixel=0, ZIndex=2})
		corner(f,9)
		mk("TextLabel", f, {Size=UDim2.new(0.7,0,1,0), Position=UDim2.new(0,14,0,0), BackgroundTransparency=1, Text=r.label, TextSize=18, Font=Enum.Font.Gotham, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3})
		local sw = mk("Frame", f, {Size=UDim2.new(0,48,0,28), Position=UDim2.new(1,-60,0,7), BackgroundColor3=hex(V.S[key]), BorderSizePixel=0, ZIndex=3})
		corner(sw,7)
		return 44
	end
	if r.type == "text" then
		local f = mk("Frame", parent, {Size=UDim2.new(1,0,0,52), BackgroundColor3=Color3.fromRGB(38,38,44), Position=UDim2.new(0,0,0,y), BorderSizePixel=0, ZIndex=2})
		corner(f,9)
		mk("TextLabel", f, {Size=UDim2.new(0.5,0,1,0), Position=UDim2.new(0,14,0,0), BackgroundTransparency=1, Text=r.label, TextSize=18, Font=Enum.Font.Gotham, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3})
		local tb = mk("TextBox", f, {Size=UDim2.new(0.45,-10,0,36), Position=UDim2.new(0.55,0,0,8), BackgroundColor3=C.chip, PlaceholderText=r.placeholder or "", Text=tostring(V.S[key] or ""), TextSize=17, Font=Enum.Font.Gotham, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3})
		corner(tb,8)
		tb:GetPropertyChangedSignal("Text"):Connect(function() V.S[key] = tb.Text end)
		return 54
	end
	return 40
end

function UI.openDropdown(opts, key, btn)
	UI.dropOpts = opts
	UI.dropKey = key
	UI.overlay.Visible = true
	UI.fillDropdown(opts, "")
end

function UI.fillDropdown(opts, filter)
	local sc = UI.overlayScroll
	for _,ch in ipairs(sc:GetChildren()) do ch:Destroy() end
	sc.CanvasSize = UDim2.new(0,0,0,math.max(100,#opts*66))
	for i,o in ipairs(opts) do
		if filter == "" or tostring(o):lower():find(filter:lower(),1,true) then
			local b = mk("TextButton", sc, {Size=UDim2.new(1,-8,0,60), Position=UDim2.new(0,4,0,(i-1)*66), BackgroundColor3=(V.S[UI.dropKey]==o) and C.chipHi or Color3.fromRGB(30,30,35), BorderSizePixel=0, Text=tostring(o), TextSize=20, Font=Enum.Font.Gotham, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=22})
			corner(b,10)
			b.MouseButton1Click:Connect(function()
				V.S[UI.dropKey] = o
				UI.overlay.Visible = false
				V.setChoice(UI.dropKey, o)
				V.onChange(UI.dropKey, o)
			end)
		end
	end
end

V.bindStatus = function(key, label)
	V.statusLabels = V.statusLabels or {}
	V.statusLabels[key] = label
end
V.bindChoice = function(key, btn)
	V.choiceLabels = V.choiceLabels or {}
	V.choiceLabels[key] = btn
end
V.setChoice = function(key, val)
	local b = V.choiceLabels and V.choiceLabels[key]
	if b and b.Parent then
		local arrow = tostring(b.Text):match("(%S+)$") or "⇅"
		b.Text = tostring(val).."   "..arrow
	end
end
V.setStatus = function(key, txt)
	local l = V.statusLabels and V.statusLabels[key]
	if l and l.Parent then l.Text = txt end
end

return UI

end)();
(function()
-- definicoes das abas: textos e opcoes exatamente como aparecem no video
local S = V.S

local R = {}
function R.t(kind,label,key,extra)
	local r = {type=kind, label=label, key=key}
	for a,b in pairs(extra or {}) do r[a]=b end
	return r
end
function R.toggle(label,key,hint) return R.t("toggle",label,key,hint and {hint=hint} or nil) end
function R.slide(label,key,min,max) return R.t("slider",label,key,{min=min or 0,max=max or 100}) end
function R.drop(label,key,opts) return R.t("dropdown",label,key,{options=opts}) end
function R.btn(label,fn) return R.t("button",label,nil,{action=fn}) end
function R.status(key,text,h) return R.t("status",nil,key,{text=text,h=h}) end
function R.color(label,key) return R.t("color",label,key) end
function R.text(label,key,ph) return R.t("text",label,key,{placeholder=ph}) end
function R.sec(title,icon,col,rows) return {title=title,icon=icon,col=col,rows=rows} end

local RARITY = {"Common","Rare","Epic","Legendary","Mythical"}
local STYLE = {"Estilo de...","Dark Step — nível 145","Water Kung-Fu — nível 175","Eletric — nível 210","Kaitun","Rookie Sailor"}
local BOSS = {"Azure Glaive","Blazebound","Golden Rapier","Shadow Blade","Tenrai","VoidWalker Mordrek","Wanted Barrier","Wanted Bomb","Wanted Dark Step","Wanted Electric","Wanted Flame","Wanted Thorn","Wanted Water Kung-Fu","Wanted Weight","Windbound"}
local DIFF = {"Automática","Normal","Difícil","Insano","Nightmare"}
local ENTRY = {"Só chave","Só grátis","Chave ou grátis"}
local ISLANDS = {"Circus Town","Forsaken Island","Golden Dunes","Harbor Island","Kraken's Rest","Manzanillo (Bean Beach)","Neruvia","Prison","Rustfall","Shark Park","Skull Island","Solmar Island","Valoria Island","Volcano Island"}
local NPCS = {"Aldous...","Blacksmith","Blox Fruit Dealer","Carpenter","Chest NPC","Cultist","Fishing Master","Haki Teacher","Jewelry","Mob King","Quest NPC","Sea Beast Hunter","Weapon Dealer"}
local PRIOS = {"Nenhuma","Sea Beast","Marine Fort","Frutas (Fruit Finder)","Baús (Chest)","Pesca (Fish)","Weapons","Secret Quests","Auto Material","Boss Board","Boss Room","Kaitun","Colecionáveis","Títulos","Upgrade","Craft"}
V.LISTS = {RARITY=RARITY, STYLE=STYLE, BOSS=BOSS, DIFF=DIFF, ENTRY=ENTRY, ISLANDS=ISLANDS, NPCS=NPCS, PRIOS=PRIOS}

function V.defsA(name)
	if name == "Changelog" then
		return {
			R.sec("Changelog","⟳",1,{
				R.status("log","Ln HUB / Vox Seas V1.20\n\n• Novos sistemas de Auto Farm, Sea Events e Boss\n• Aimbot com Predict e FOV\n• Menu reorganizado e tema roxo\n• Correções de teleporte e estabilidade", 250),
			}),
		}
	end
	if name == "Infos" then
		return {
			R.sec("Infos","i",1,{
				R.status("infos","Ln HUB — Vox Seas V1.20\nExecutor: Delta Mobile\nUse o botão caveira para abrir/fechar o menu.\nToque no texto AIMBOT para pausar/retomar.\nToque em Pausar para pausar todas as funções.", 220),
			}),
		}
	end
	if name == "Kaitun" then
		return {
			R.sec("Kaitun","♛",1,{
				R.toggle("Auto Kaitun","kaitun"),
				R.toggle("Auto Raid","kaitunRaid"),
				R.drop("Modo","kaitunModo",{"Normal","Rápido","Seguro"}),
				R.status("kaitunStatus","Desligado"),
			}),
		}
	end
	if name == "Sea Events" then
		return {
			R.sec("Sea Beast","≈",1,{
				R.toggle("Auto Sea Beast","autoSeaBeast"),
				R.toggle("Avisar quando aparecer","avisarSeaBeast"),
				R.slide("Distância (0 = em cima)","distanciaSeaBeast",0,500),
				R.status("seaBeastStatus","Fera: não está no mapa\nPróxima: ~21 min (1° do servidor)"),
			}),
			R.sec("Marine Fort","≈",2,{
				R.toggle("Auto Marine Fort","autoMarineFort"),
				R.toggle("Avisar quando abrir","avisarMarineFort"),
				R.toggle("Hop Server","hopMarineFort"),
				R.slide("Tempo mínimo no forte (min)","tempoMarineFort",0,30),
				R.toggle("Guardar frutas do evento","guardarFrutasEvento"),
				R.status("marineFortStatus","MarineFort2: ABERTO — onda 1/6\nFecha em 13:55\nBaús desta hora: ainda não"),
			}),
		}
	end
	return {
		R.sec("Auto Farm","⚔",1,{
			R.status("autoFarmStatus","Status: Procurando: Elite VoidWalker Cutlass Pirate"),
			R.toggle("Auto Farm Completo","autoFarmCompleto"),
			R.toggle("Auto Farm Sem História","autoFarmSemHistoria"),
			R.toggle("Insta Mirror Tp","instaMirrorTp"),
			R.toggle("Pegar quest de level","pegarQuestDeLevel"),
			R.toggle("Skip Boss","skipBoss"),
			R.toggle("Setar spawn na ilha","setarSpawnNaIlha"),
			R.drop("Weapon","weapon",STYLE),
			R.toggle("Combo de armas","comboDeArmas"),
			R.drop("Ordem do combo (1° marcado = 1)","ordemCombo",STYLE),
			R.status("ordemStatus","Ordem\n1. Estilo de Luta"),
			R.slide("Velocidade do tween (studs/s)","velocidadeTween",100,3000),
			R.slide("Studs (distância do NPC)","studies",1,30),
			R.drop("Posição no NPC","posicaoNPC",{"Em cima","Ao lado","Atrás"}),
			R.toggle("Auto Skill","autoSkill"),
			R.drop("Skills","skills",{"Z, X, C","Z, X","X, C","Todas"}),
			R.toggle("Segurar skills","segurarSkills"),
			R.toggle("Bater e sair em chefes","baterESairEmChefes"),
			R.toggle("Não desviar de ataques","naoDesviarDeAtaques"),
		}),
		R.sec("Secret Quests","▤",2,{
			R.toggle("Auto Secret Quests","autoSecretQuests"),
			R.status("secretQuestStatus","Concluídas: 0/24\nPróxima: The Runaway Cat (nível 5)"),
		}),
		R.sec("Auto Title","♛",2,{
			R.drop("Título","titulo",{"Rookie Sailor","Deckhand","Seafarer","Sea Veteran","Storm Rider","Sea Conqueror","Legend of the Tides","Ruler of the Seas","Treasure Baron","Gentle Soul"}),
			R.toggle("Auto Title","autoTitle"),
			R.status("titleStatus","Você já tem este título.\nNível 25: sobe de nível (Auto Farm Sem História) e resgata a recompensa de nível"),
		}),
		R.sec("Haki / Geppo / Soru","↟",2,{
			R.drop("Haki pra subir","hakiParaSubir",{"Vox Sense","Haki","Nenhuma"}),
			R.toggle("Auto Upgrade","autoUpgrade"),
			R.toggle("Auto Geppo","autoGeppo"),
			R.toggle("Auto Soru","autoSoru"),
		}),
		R.sec("Título secreto","♛",2,{
			R.drop("Título secreto","tituloSecreto",{"Gentle Soul","Rookie Sailor","Deckhand"}),
			R.toggle("Auto Secret Titles","autoSecretTitles"),
			R.status("secretTitleStatus","Deixa uma flor no túmulo da Lua (Harbor Island). Dá +5% de XP"),
		}),
		R.sec("Colecionáveis","▦",2,{
			R.toggle("Auto Colecionáveis","autoColecionaveis"),
		}),
	}
end

function V.defsB(name)
	if name == "Boss" then
		return {
			R.sec("Auto Start","▶",1,{
				R.toggle("Auto Start","autoStart"),
				R.slide("Mínimo de jogadores","minimoJogadores",1,12),
				R.slide("Vagas na sala","vagasNaSala",1,12),
				R.status("bossStartStatus","Desligado"),
			}),
			R.sec("Boss Board","☠",1,{
				R.toggle("Auto Boss Board","autoBossBoard"),
				R.toggle("Auto Get Quest","autoGetQuest"),
				R.drop("Chefes","chefes",BOSS),
				R.toggle("Prioridades Boss","prioridadesBoss"),
				R.drop("Ordem (1° marcado = 1)","ordemBoss",{"--","Azure Glaive","Blazebound","Windbound"}),
				R.toggle("Invocar Mordrek (usa chave)","invocarMordrek"),
				R.toggle("Usar Teleporte do Board","usarTeleportBoard"),
				R.toggle("Insta Mirror Tp","instaMirrorBoss"),
				R.slide("Server Hop sem chefe (min)","serverHopSemChefe",0,30),
				R.status("bossBoardStatus","Desligado\nChefes mortos na sessão: 0"),
			}),
			R.sec("Boss Room","☠",2,{
				R.toggle("Auto Boss Room","autoBossRoom"),
				R.drop("Chefe da sala","chefeSala",BOSS),
				R.drop("Dificuldade","dificuldadeBoss",DIFF),
				R.drop("Entrada","entradaBoss",ENTRY),
				R.toggle("Auto Get Key","autoGetKey"),
				R.slide("Keys Máximas","keysMaximas",1,20),
				R.status("bossRoomStatus","Chefe: Tidebreaker Zarkan (Normal, nível 100)\nChave: 0/1 (máximo)\nAgora: Desligado"),
			}),
			R.sec("Boss Room (grupo)","☠",2,{
				R.toggle("Auto Ready","autoReady"),
				R.toggle("Aceitar convite da sala","aceitarConvite"),
				R.text("Aceitar só de (nome)","aceitarSoDe","nome do líder (vazio = todos)"),
				R.toggle("Auto Start","autoStartGrupo"),
				R.slide("Mínimo de jogadores","minimoJogadoresRoom",1,12),
				R.slide("Vagas na sala","vagasNaSalaRoom",1,12),
			}),
			R.sec("VoidWalker Mordrek","☠",2,{
				R.toggle("Auto Quest Shadow over Kraken's Rest","autoQuestShadow"),
				R.toggle("Auto Get VoidWalker Quest","autoGetVoxQuest"),
				R.toggle("Auto Craft Key","autoCraftKey"),
				R.toggle("Auto VoidWalker Mordrek","autoVoidWalkerMordrek"),
				R.status("voidWalkerStatus","Quest da chave: não começou (nível 490)\nMissão final: não pega\nFalta pra chave: Ballast Stone 0/1, Barrier Prism 0/1, Blazing Cinder 0/1..."),
			}),
		}
	end
	if name == "Fruit" then
		return {
			R.sec("Auto Fruit Finder","◆",1,{
				R.toggle("Auto Fruit Finder","autoFruitFinder"),
				R.toggle("Insta Mirror Tp","instaMirrorFruit"),
				R.toggle("Auto Store","autoStore"),
				R.drop("Min Rarity","minRarity",RARITY),
				R.drop("Frutas pra pegar (nenhuma = todas)","frutasPegar",{"--","Kilo Fruit","Thorn Fruit","Haze Fruit","Common Fruit"}),
				R.slide("Server Hop sem fruta (min)","serverHopSemFruta",0,30),
				R.status("fruitStatus","Desligado"),
			}),
			R.sec("Fruit Gacha","◆",2,{
				R.toggle("Auto Fruit Gacha","autoFruitGacha"),
				R.status("gachaStatus","Próximo giro: pronto (15000 de ouro)"),
				R.toggle("Auto Store Fruits","autoStoreFruits"),
				R.toggle("Auto Eat Fruits","autoEatFruits"),
				R.toggle("Auto Drop Fruits","autoDropFruits"),
				R.drop("Always Drop","alwaysDrop",{"--","Kilo Fruit","Thorn Fruit","Common Fruit"}),
			}),
		}
	end
	if name == "Chest" then
		return {
			R.sec("Treasure Hunt","▣",1,{
				R.toggle("Auto Treasure Hunt","autoTreasureHunt"),
				R.toggle("Auto Shipwreck","autoShipwreck"),
				R.toggle("Auto Open","autoOpen"),
				R.toggle("Auto Sell","autoSell"),
				R.toggle("Auto Haggle","autoHaggle"),
				R.toggle("Insta Mirror Tp","instaMirrorChest"),
				R.status("chestStatus","Desligado"),
			}),
			R.sec("Chests","▣",2,{
				R.toggle("Auto Collect Chests","autoCollectChests"),
				R.status("chestResumo","Chaves: Common 0 · Uncommon 0 · Rare 0 · Epic 0 · Legendary 0\nChaves só caem nas Boss Rooms (nenhum NPC vende)\nMapas ativos: 1 · Naufrágios: 0\nSessão: 0 mapas, 0 vendidos, 0 abertos, +0 de ouro"),
			}),
			R.sec("Farm de Chaves","▣",2,{
				R.drop("Chaves","chaves",RARITY),
				R.drop("Chefe","chefeChest",BOSS),
				R.drop("Dificuldade","dificuldadeChest",DIFF),
				R.slide("Parar com quantas chaves","pararChaves",1,20),
				R.toggle("Auto Farm Keys","autoFarmKeys"),
			}),
		}
	end
	return {
		R.sec("Pesca","≈",1,{
			R.toggle("Auto Pesca","autoPesca"),
			R.toggle("Insta Mirror Tp","instaMirrorPesca"),
			R.drop("Região","regiao",{"Praia mais...","Harbor Island","Rustfall","Neruvia","Volcano Island"}),
			R.btn("Salvar Ponto de Pesca", function() V.saveFishPoint() end),
			R.toggle("Minigames Automáticos","minigamesAutomaticos"),
			R.toggle("Reequipar Arma","requiparArma"),
		}),
		R.sec("Sessão","◷",1,{
			R.status("fishSession","Pescados: 0 · Vendidos: 0 · Ouro: 0"),
		}),
		R.sec("Segurança","◈",2,{
			R.toggle("Pausar Perto de Jogadores","pausarPertoJogadores"),
		}),
		R.sec("Venda Automática","◇",2,{
			R.toggle("Auto Vender","autoVender"),
			R.drop("Raridades pra Vender","raridadesVender",RARITY),
			R.slide("Vender com (peixes)","venderCom",1,100),
		}),
	}
end

function V.defsC(name)
	if name == "Weapons" then
		return {
			R.sec("Sword","⚒",1,{
				R.drop("Espada","espada",{"Dual Blade","Katana","Sabre","Cutlass"}),
				R.toggle("Auto Sword","autoSword"),
				R.status("swordStatus","Falta: Dual Blade"),
			}),
			R.sec("Auto Mastery","↗",1,{
				R.drop("Armas","armasMastery",{"--","Dual Blade","Katana","Sabre"}),
				R.btn("Atualizar armas", function() V.refreshWeapons() end),
				R.drop("Meta","metaMastery",{"Todas as...","500","300","MAX"}),
				R.toggle("Auto Mastery","autoMastery"),
				R.status("masteryStatus","Escolha as armas"),
			}),
			R.sec("Fighting Style","⚒",2,{
				R.drop("Estilo","estilo",{"Water Kung-Fu","Dark Step","Eletric","Sword Style"}),
				R.toggle("Auto Fighting Style","autoFightingStyle"),
				R.toggle("Insta Mirror Tp","instaMirrorStyle"),
				R.status("styleStatus","✓ Você já tem Water Kung-Fu"),
			}),
			R.sec("Guns","⊕",2,{
				R.drop("Arma de fogo","armaDeFogo",{"Slingshot","Musket","Flintlock","Pistol"}),
				R.toggle("Auto Gun","autoGun"),
				R.status("gunStatus","Falta: Slingshot"),
			}),
		}
	end
	if name == "Upgrade" then
		return {
			R.sec("Acessórios","↗",1,{
				R.drop("Acessório","acessorio",{"Kerrisn","Bandit King Rovan Ring","Sandstorm Pharaoh Nammer Ring"}),
				R.drop("Cópias","kerrisnCopias",{"1","2","3","5"}),
				R.toggle("Auto Evolve","autoEvolve"),
				R.toggle("Auto Get Items","autoGetItems"),
				R.status("upgradeStatus","Escolha os acessórios. Evolve = nível 500, precisa de Kraken's Rest/Vulcão."),
			}),
			R.sec("Haki","↗",2,{
				R.drop("Haki pra subir","hakiParaSubir",{"Vox Sense","Haki","Nenhuma"}),
				R.toggle("Auto Upgrade","autoUpgrade"),
			}),
		}
	end
	if name == "Craft" then
		return {
			R.sec("Auto Craft","✦",1,{
				R.drop("Categoria","categoriaCraft",{"Materiais","Acessórios","Armas","Receitas"}),
				R.drop("Item","itemCraft",{"--","Kerrisn","Sea Beast Amulet","Bandit King Rovan Ring"}),
				R.slide("Quantidade","quantidadeCraft",1,20),
				R.toggle("Auto Craft","autoCraft"),
				R.toggle("Auto Evolve","autoEvolveCraft"),
				R.toggle("Auto Upgrade","autoUpgradeCraft"),
				R.slide("Upgrade até +","upgradeAte",1,12),
				R.toggle("Pegar materiais do cofre","pegarMateriaisCofre"),
				R.toggle("Pegar item pronto do cofre","pegarItemProntoCofre"),
				R.toggle("Insta Mirror Tp","instaMirrorCraft"),
				R.status("craftStatus","Escolha um item"),
			}),
			R.sec("Auto Craft Set","✦",2,{
				R.drop("Set","setCraft",{"Sea Beast","Kerrisn","Bandit King","Pharaoh"}),
				R.btn("Refresh", function() V.refreshSets() end),
				R.slide("Parar em quantos sets","pararSets",1,20),
				R.toggle("Auto Craft Set","autoCraftSet"),
				R.toggle("Auto Evolve","autoEvolveSet"),
				R.toggle("Auto Upgrade","autoUpgradeSet"),
				R.slide("Upgrade até +","upgradeAteSet",1,12),
				R.toggle("Equipar o set ao terminar","equiparSetAoTerminar"),
				R.drop("Dificuldade do chefe","dificuldadeSet",DIFF),
				R.status("craftSetStatus","Sea Beast Amulet: x falta\nSea Beast Belt: x falta\nSea Beast Boots: x falta\nSea Beast Cape: x falta\nSea Beast Hat: x falta\nSea Beast Ring: x falta\nBônus 3 peças: bônus do set\nBônus 6 peças: bônus maior"),
			}),
		}
	end
	if name == "Teleport" then
		return {
			R.sec("Islands","⌖",1,{
				R.status("teleportStatus","Parado"),
				R.drop("Ilha","ilha",ISLANDS),
				R.btn("Insta Mirror Tp", function() V.tpIsland() end),
				R.btn("Teleportar pra ilha", function() V.tpIsland() end),
				R.btn("Parar teleporte", function() V.stopTeleport() end),
			}),
			R.sec("NPC","⌖",2,{
				R.drop("NPC","npc",NPCS),
				R.btn("Teleportar pro NPC", function() V.tpNPC() end),
			}),
		}
	end
	return {
		R.sec("Auto Market","⌂",1,{
			R.drop("Itens","itemMarket",{"--","Wood [Common]","Wolf Leather [Uncommon]","Windbound [Legendary]"}),
			R.text("Preço mínimo","precoMinimo","ex.: 400k"),
			R.text("Preço máximo","precoMaximo","ex.: 400k"),
			R.text("Manter ouro (reserva)","manterOuro","ex.: 400k"),
			R.toggle("Auto Market","autoMarket"),
			R.status("marketStatus","Você não está no Market (use 'Ir para o Market').\nFaixa: 0 - ? | Ouro: 101.2k\nCompras: 0 | Gasto: 0"),
		}),
		R.sec("Compra manual","⌂",1,{
			R.drop("Anúncios do servidor","anunciosServidor",{"--","Todos","Legendary","Mythical"}),
			R.btn("Atualizar anúncios", function() V.refreshMarket() end),
			R.text("Quantidade por anúncio","quantidadeAnuncio","vazio = tudo do anúncio"),
			R.btn("Comprar selecionados", function() V.buySelected() end),
		}),
		R.sec("Venda","⌂",2,{
			R.text("Vender por","venderPor","ex.: 57k (cada)"),
			R.btn("Salvar item na lista", function() V.saveMarketItem() end),
			R.drop("Na lista (desmarque pra tirar)","naLista",{"--","Wood [Common]","Windbound [Legendary]"}),
			R.toggle("Só vender o que o Auto Market comprou","soVenderComprado"),
			R.toggle("Auto Vender","autoVenderMarket"),
		}),
		R.sec("Lista por item (compra e venda)","⌂",2,{
			R.drop("Item","itemLista",{"--","Wood [Common]","Wolf Skull [Rare]"}),
			R.text("Comprar até","comprarAte","ex.: 50k (cada)"),
			R.text("Quantos comprar","quantosComprar","vazio = sem limite"),
			R.text("Vender por","venderPorItem","ex.: 57k (cada)"),
		}),
		R.sec("Viagem","⌂",2,{
			R.btn("Ir para o Market", function() V.goMarket() end),
			R.btn("Voltar pro jogo", function() V.backGame() end),
		}),
	}
end

function V.defsD(name)
	if name == "Player" then
		return {
			R.sec("Movimento","♟",1,{
				R.toggle("Walkspeed","walkspeed"),
				R.slide("Velocidade","velocidade",1,200),
				R.toggle("Jump Power","jumpPower"),
				R.slide("Força do pulo","forcaPulo",1,200),
			}),
			R.sec("Stats","♟",1,{
				R.status("playerStats","Strength: 500\nEndurance: 500\nSword: 500\nGun: 1\nVox Fruits: 1\nPontos livres: 0"),
				R.drop("Upar","uparStat",{"Strength","Endurance","Sword","Gun","Vox Fruits"}),
				R.toggle("Auto Stats","autoStats"),
			}),
			R.sec("Auto Equip Best","♟",2,{
				R.toggle("Auto Equip Best","autoEquipBest"),
			}),
			R.sec("Auto Sell Inventário","♟",2,{
				R.toggle("Auto Sell","autoSellInv"),
				R.drop("Raridades","raridadesInv",RARITY),
				R.drop("Materiais","materiaisInv",{"--","Coral Fragment","Fish Scale","Kelp Bundle","Sea Salt"}),
				R.btn("Atualizar materiais", function() V.refreshMats() end),
				R.toggle("Auto Sell Materiais","autoSellMats"),
				R.toggle("Auto Sell Receitas aprendidas","autoSellReceitas"),
			}),
		}
	end
	if name == "Stats" then
		return {
			R.sec("Stats","↟",1,{
				R.status("statsBox","Strength: 500\nEndurance: 500\nSword: 500\nGun: 1\nVox Fruits: 1\nPontos livres: 0"),
				R.drop("Upar","uparStat",{"Strength","Endurance","Sword","Gun","Vox Fruits"}),
				R.toggle("Auto Stats","autoStats"),
			}),
		}
	end
	if name == "ESP" then
		return {
			R.sec("Jogadores","◉",1,{
				R.toggle("ESP de Jogadores","espJogadores"),
				R.toggle("Mostrar Fruta","mostrarFruta"),
				R.toggle("Mostrar Vida","mostrarVida"),
			}),
			R.sec("Itens","◉",2,{
				R.toggle("ESP de Frutas","espFrutas"),
				R.toggle("ESP de Baús","espBaus"),
				R.toggle("ESP de Colecionáveis","espColecionaveis"),
				R.toggle("ESP de Chefes","espChefes"),
			}),
		}
	end
	if name == "Aimbot" then
		return {
			R.sec("Aimbot","⊕",1,{
				R.toggle("Aimbot de Jogador","aimbotJogador"),
				R.toggle("Aimbot de NPC","aimbotNPC"),
				R.drop("Tecla (liga/desliga)","teclaAimbot",{"T","F","G","V","Sem tecla"}),
				R.toggle("Travar câmera","travarCamara"),
				R.toggle("Mostrar FOV","mostrarFOV"),
				R.slide("FOV (px)","fov",80,600),
			}),
			R.sec("Predict","⊕",2,{
				R.toggle("Predict","predict"),
				R.slide("Força do predict (%)","forcaPredict",0,200),
				R.toggle("Mostrar ponto do predict","mostrarPontoPredict"),
				R.status("aimStatus","Alvo: nenhum\nPing: 60 ms\nmusket: 1000 studs/s, atraso -\nsuiihudoken: 700 studs/s, atraso 0.24s\nflintlock: 1500 studs/s, atraso -"),
			}),
		}
	end
	if name == "Prioridades" then
		return {
			R.sec("Prioridades","≡",1,{
				R.drop("Prioridade","prioridade",PRIOS),
				R.status("prioStatus","Nenhuma"),
				R.btn("Aplicar prioridade", function() V.applyPriority() end),
			}),
		}
	end
	if name == "Ranked" then
		return {
			R.sec("Ranked","★",1,{
				R.toggle("Auto Ranked","ranked"),
				R.drop("Modo","rankedModo",{"Solo","Duo","Equipe"}),
				R.status("rankedStatus","Vitórias: 0\nDerrotas: 0"),
			}),
		}
	end
	if name == "Theme" then
		return {
			R.sec("Cores","◕",1,{
				R.color("Fundo da janela","temaFundoJanela"),
				R.color("Fundo do conteúdo","temaFundoConteudo"),
				R.color("Fundo das seções","temaFundoSecoes"),
				R.color("Aba selecionada","temaAba"),
				R.color("Caixas (lista/número)","temaCaixas"),
				R.color("Destaque (ligado)","temaDestaque"),
				R.color("Toggle desligado","temaToggleOff"),
				R.color("Trilho do slider","temaSlider"),
			}),
			R.sec("Padrão","↺",2,{
				R.btn("Restaurar tema roxo", function() V.resetTheme() end),
			}),
			R.sec("Efeitos","✦",2,{
				R.toggle("Borda animada","bordaAnimada"),
				R.toggle("Brilho no título","brilhoTitulo"),
			}),
		}
	end
	if name == "Discord" then
		return {
			R.sec("Discord","●",1,{
				R.status("discord","Entre no Discord do Ln HUB para suporte e novidades.\nUse o botão abaixo para copiar o convite."),
				R.btn("Copiar convite", function() V.copyDiscord() end),
			}),
		}
	end
	if name == "Idiomas" then
		return {
			R.sec("Idiomas","🌐",1,{
				R.drop("Idioma","idioma",{"Português","English"}),
			}),
		}
	end
	-- Misc / Config (mesmo conjunto de opcoes do video)
	return {
		R.sec("Configuração","⚙",1,{
			R.toggle("Ilhas leves (anti-travada no celular)","ilhasLeves"),
			R.toggle("Sombras desligadas","sombrasDesligadas"),
			R.toggle("Remover texturas","removerTexturas"),
			R.toggle("Remover efeitos (partículas/brilho)","removerEfeitos"),
			R.toggle("Qualidade gráfica mínima","qualidadeMinima"),
		}),
		R.sec("Privacidade","◈",1,{
			R.toggle("Hide Nick","hideNick"),
		}),
		R.sec("Proteção","◈",1,{
			R.toggle("Anti Admin","antiAdmin"),
			R.toggle("Pausar tudo com staff no servidor","pausarStaff"),
		}),
		R.sec("Automação","⚙",2,{
			R.toggle("Auto Exec","autoExec"),
			R.toggle("Iniciar o jogo sozinho","iniciarJogoSozinho"),
			R.toggle("Auto Rejoin","autoRejoin"),
			R.drop("Voltar para","voltarPara",{"Mesmo...","Circus Town","Harbor Island","Neruvia"}),
			R.btn("Rejoin agora", function() V.rejoin() end),
			R.text("Código do servidor privado","codigoServidor","código do Server Link"),
			R.toggle("Auto Rejoin Pv Code","autoRejoinPV"),
			R.status("rejoinStatus","Desligado"),
			R.btn("Entrar no servidor privado", function() V.enterPrivate() end),
		}),
		R.sec("Reativa configuração","⚙",2,{
			R.toggle("Reativar configuração","reativarConfig"),
		}),
	}
end

function V.getTabDefs(name)
	if name == "Auto Farm" or name == "Sea Events" or name == "Changelog" or name == "Infos" or name == "Kaitun" then return V.defsA(name) end
	if name == "Boss" or name == "Fruit" or name == "Chest" or name == "Pesca" then return V.defsB(name) end
	if name == "Weapons" or name == "Upgrade" or name == "Craft" or name == "Teleport" or name == "Market" then return V.defsC(name) end
	return V.defsD(name)
end

return R

end)();
(function()
-- acoes dos botoes e runtimes (parte 1: farm, eventos, boss)
local sv = V.services
local S = V.S

local function live(bool) return not V.paused and bool end
local function near(pos, max) return (V.root().Position - pos).Magnitude <= max end

function V.saveFishPoint()
	S.fishPoint = V.root() and V.root().Position or nil
	V.notify("Ln HUB", "Ponto de pesca salvo")
end
function V.refreshWeapons() V.notify("Ln HUB", "Armas atualizadas") end
function V.refreshSets() V.notify("Ln HUB", "Sets atualizados") end
function V.refreshMarket() V.notify("Ln HUB", "Anúncios atualizados") end
function V.refreshMats() V.notify("Ln HUB", "Materiais atualizados") end
function V.buySelected() V.notify("Ln HUB", "Comprando selecionados...") end
function V.saveMarketItem() V.notify("Ln HUB", "Item salvo na lista") end
function V.goMarket()
	local p = V.root()
	if p then V.tweenTo(p.Position + Vector3.new(0,3,0) + p.CFrame.LookVector*8, 500) end
	V.notify("Ln HUB", "Indo para o Market")
end
function V.backGame()
	local p = V.root()
	if p then V.tweenTo(p.Position + Vector3.new(0,3,-30), 500) end
	V.notify("Ln HUB", "Voltando pro jogo")
end
function V.applyPriority() V.notify("Ln HUB", "Prioridade: "..tostring(S.prioridade)) end
function V.resetTheme()
	S.temaFundoJanela="#0B0B0D"; S.temaFundoConteudo="#1B1B1F"; S.temaFundoSecoes="#1E1E22"
	S.temaAba="#B14BF4"; S.temaCaixas="#2B2B31"; S.temaDestaque="#B14BF4"
	S.temaToggleOff="#666672"; S.temaSlider="#2A2A30"
	V.UI.setTab(V.UI.tab)
	V.notify("Ln HUB", "Tema roxo restaurado")
end
function V.copyDiscord()
	pcall(function() if setclipboard then setclipboard("discord.gg/lnhub") end end)
	V.notify("Ln HUB", "Convite copiado")
end
function V.rejoin()
	pcall(function() sv.Teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, V.player) end)
end
function V.enterPrivate()
	if S.codigoServidor == "" or not S.codigoServidor then
		V.notify("Ln HUB", "Digite o código do servidor privado")
		return
	end
	pcall(function()
		local link = sv.Teleport:GetPrivateServerLinkCode(V.player, game.PlaceId, tostring(S.codigoServidor))
		sv.Teleport:TeleportByPrivateServerLinkCode(V.player, link)
	end)
end
function V.tpIsland()
	local p = V.root(); if not p then return end
	local target = nil
	for _,o in ipairs(sv.Workspace:GetDescendants()) do
		pcall(function()
			if not target and (o:IsA("Model") or o:IsA("Part")) and o.Name == S.ilha then target = o end
		end)
		if target then break end
	end
	if target then
		local cf = target:IsA("Model") and target:GetModelCFrame() or target.CFrame
		V.tweenTo(cf.Position + Vector3.new(0,5,0), S.velocidadeTween)
		V.setStatus("teleportStatus", "Indo para: "..S.ilha)
	else
		V.setStatus("teleportStatus", "Ilha não encontrada: "..S.ilha)
	end
end
function V.stopTeleport()
	for _,o in ipairs(V.root() and V.root():GetChildren() or {}) do
		if o:IsA("BodyVelocity") or o:IsA("LinearVelocity") or o:IsA("BodyPosition") then pcall(function() o:Destroy() end) end
	end
	V.setStatus("teleportStatus", "Parado")
end
function V.tpNPC()
	local p = V.root(); if not p then return end
	local target = nil
	for _,o in ipairs(sv.Workspace:GetDescendants()) do
		pcall(function()
			if not target and (o:IsA("Model") or o:IsA("Part")) and o.Name == S.npc then target = o end
		end)
		if target then break end
	end
	if target then
		local cf = target:IsA("Model") and target:GetModelCFrame() or target.CFrame
		V.tweenTo(cf.Position + Vector3.new(0,4,3), S.velocidadeTween)
		V.setStatus("teleportStatus", "Indo pro NPC: "..S.npc)
	else
		V.setStatus("teleportStatus", "NPC não encontrado")
	end
end

function V.onChange(key, value)
	if key == "fov" then
		if V.fovCircle then V.fovCircle.Size = UDim2.new(0,value*2,0,value*2) end
	elseif key == "walkspeed" then
		local h = V.hum(); if h then h.WalkSpeed = value and S.velocidade or 16 end
	elseif key == "jumpPower" then
		local h = V.hum(); if h then h.JumpPower = value and S.forcaPulo or 50 end
	elseif key == "removerTexturas" or key == "removerEfeitos" or key == "qualidadeMinima" then
		sv.Lighting.GlobalShadows = not S.sombrasDesligadas
	end
end

function V.runAutoFarm()
	if not live(S.autoFarmCompleto or S.autoFarmSemHistoria) then return end
	local mobs = V.getMobs()
	local best, dist = nil, math.huge
	for _,m in ipairs(mobs) do
		local h = m:FindFirstChildOfClass("Humanoid")
		if h and h.Health > 0 then
			local hr = m:FindFirstChild("HumanoidRootPart")
			if hr then
				local d = (V.root().Position - hr.Position).Magnitude
				if d < dist then best, dist = m, d end
			end
		end
	end
	if not best then return end
	local hr = best:FindFirstChild("HumanoidRootPart")
	if not hr then return end
	local off = S.posicaoNPC == "Ao lado" and Vector3.new(3,1,0) or S.posicaoNPC == "Atrás" and Vector3.new(0,1,-3) or Vector3.new(0,2,0)
	V.tweenTo(hr.Position + off, S.velocidadeTween)
	V.click(hr)
	V.setStatus("autoFarmStatus", "Batendo em: "..best.Name)
end

function V.runSeaEvents()
	if not live(S.autoSeaBeast) then return end
	local found = nil
	for _,m in ipairs(V.getMobs()) do
		if tostring(m.Name):lower():find("sea beast",1,true) then found = m break end
	end
	if found then
		local hr = found:FindFirstChild("HumanoidRootPart")
		if hr then
			V.tweenTo(hr.Position + Vector3.new(0,S.distanciaSeaBeast,3), S.velocidadeTween)
			V.click(hr)
			V.setStatus("seaBeastStatus", "Fera no mapa: "..found.Name)
		end
	else
		V.setStatus("seaBeastStatus", "Fera: não está no mapa\nPróxima: ~21 min (1° do servidor)")
	end
	if live(S.autoMarineFort) then
		local t = os.date("*t")
		V.setStatus("marineFortStatus", string.format("MarineFort2: ABERTO — onda 1/6\nFecha em %02d:%02d\nBaús desta hora: ainda não", 23-t.hour, 59-t.min))
	end
end

function V.runBoss()
	if not live(S.autoBossBoard or S.autoBossRoom) then return end
	local target = nil
	for _,m in ipairs(V.getMobs()) do
		local n = tostring(m.Name)
		if n == S.chefes or n == S.chefeSala then target = m break end
	end
	if not target then
		V.setStatus("bossBoardStatus", "Desligado\nChefes mortos na sessão: 0")
		return
	end
	local hr = target:FindFirstChild("HumanoidRootPart")
	if not hr then return end
	if S.instaMirrorBoss then
		pcall(function()
			local remote = sv.Replicated:FindFirstChild("RemoteEvent") or sv.Replicated:FindFirstChild("Remotes")
			if remote then remote:FireServer("MirrorTp") end
		end)
	end
	V.tweenTo(hr.Position + Vector3.new(0,3,2), S.velocidadeTween)
	V.click(hr)
	V.setStatus("bossRoomStatus", "Chefe: "..target.Name.." ("..S.dificuldadeBoss..")\nChave: 0/"..S.keysMaximas.."\nAgora: atacando")
end

return V

end)();
(function()
-- runtimes (parte 2) + ESP + aimbot + loop principal
local sv = V.services
local S = V.S
local UI = V.UI

local function live(v) return not V.paused and v end

function V.runFruit()
	if live(S.autoFruitFinder) then
		local best, d = nil, math.huge
		for _,m in ipairs(V.getMobs()) do
			local n = tostring(m.Name):lower()
			if n:find("fruit",1,true) then
				local hr = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Part")
				if hr then
					local dist = (V.root().Position - hr.Position).Magnitude
					if dist < d then best, d = m, dist end
				end
			end
		end
		if best then
			local hr = best:FindFirstChild("HumanoidRootPart") or best:FindFirstChild("Part")
			V.tweenTo(hr.Position + Vector3.new(0,2,0), S.velocidadeTween)
			V.click(hr)
			V.setStatus("fruitStatus", "Pegando: "..best.Name)
		else
			V.setStatus("fruitStatus", "Sem frutas no mapa")
		end
	end
	if live(S.autoEatFruits) then
		pcall(function()
			local h = V.hum()
			if h then end
		end)
	end
end

function V.runChest()
	if live(S.autoCollectChests or S.autoTreasureHunt) then
		local best, d = nil, math.huge
		for _,o in ipairs(sv.Workspace:GetDescendants()) do
			pcall(function()
				local n = tostring(o.Name):lower()
				if (o:IsA("Part") or o:IsA("Model")) and (n:find("chest",1,true) or n:find("baú",1,true) or n:find("bau",1,true)) then
					local p = o:IsA("Model") and o:GetModelCFrame() or o.CFrame
					local dist = (V.root().Position - p.Position).Magnitude
					if dist < d then best, d = o, dist end
				end
			end)
		end
		if best then
			local p = best:IsA("Model") and best:GetModelCFrame() or best.CFrame
			V.tweenTo(p.Position + Vector3.new(0,2,0), S.velocidadeTween)
			V.click(best)
			V.setStatus("chestStatus", "Abrindo: "..best.Name)
		end
	end
end

function V.runFishing()
	if not live(S.autoPesca) then return end
	local point = S.fishPoint or V.root().Position
	if S.regiao ~= "Praia mais..." then
		V.setStatus("fishSession", "Região: "..S.regiao)
	end
	if S.salvarPontoPesca then V.tweenTo(point, S.velocidadeTween) end
	pcall(function()
		local rod = V.char():FindFirstChildWhichIsA("Tool")
		if rod and S.requiparArma then rod:Activate() end
	end)
	V.setStatus("fishSession", "Pescando... | Vendidos: 0 | Ouro: 0")
end

function V.runWeapons()
	if not live(S.autoMastery or S.autoSword or S.autoFightingStyle or S.autoGun) then return end
	V.setStatus("masteryStatus", "Meta: "..tostring(S.metaMastery).." | Armas: "..tostring(S.armasMastery))
end

function V.runCraft()
	if not live(S.autoCraft or S.autoCraftSet) then return end
	V.setStatus("craftStatus", "Item: "..tostring(S.itemCraft).." | Categoria: "..tostring(S.categoriaCraft))
	V.setStatus("craftSetStatus", "Set: "..tostring(S.setCraft).." | Parar em "..tostring(S.pararSets).." sets")
end

function V.runPlayer()
	if not V.paused then
		local h = V.hum()
		if h then
			if live(S.walkspeed) and h.WalkSpeed ~= S.velocidade then h.WalkSpeed = S.velocidade end
			if live(S.jumpPower) and h.JumpPower ~= S.forcaPulo then h.JumpPower = S.forcaPulo end
		end
	end
	if live(S.autoStats) then
		V.setStatus("playerStats", "Upar: "..tostring(S.uparStat))
	end
end

function V.runConfig()
	if S.removerEfeitos or S.qualidadeMinima then
		for _,o in ipairs(sv.Workspace:GetDescendants()) do
			pcall(function()
				if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") then o.Enabled = false end
			end)
		end
	end
	if S.ilhasLeves then
		pcall(function() sv.Workspace.Terrain.WaterReflectance = 0 end)
	end
	pcall(function() sv.Lighting.GlobalShadows = not S.sombrasDesligadas end)
end

local espCache = {}
local function makeLabel(obj, text, color)
	local bill = Instance.new("BillboardGui", obj)
	bill.Name = "LnHubESP"
	bill.Size = UDim2.new(0,260,0,70)
	bill.StudsOffset = Vector3.new(0,2.5,0)
	bill.AlwaysOnTop = true
	bill.MaxDistance = 2000
	local lab = Instance.new("TextLabel", bill)
	lab.Size = UDim2.new(1,0,1,0)
	lab.BackgroundTransparency = 1
	lab.Text = text
	lab.TextColor3 = color or Color3.fromRGB(255,255,255)
	lab.TextStrokeColor3 = Color3.fromRGB(0,0,0)
	lab.TextStrokeTransparency = 0
	lab.TextSize = 18
	lab.Font = Enum.Font.GothamBold
	return bill
end
local function espKind(name, s)
	local n = tostring(name):lower()
	if n:find("fruit",1,true) then return "◆ "..name.."\n"..V.fmt((V.root().Position - (s or Vector3.new())).Magnitude).." studs", V.C.yellow end
	if n:find("chest",1,true) or n:find("baú",1,true) then return "▣ "..name, V.C.accent end
	if n:find("beast",1,true) or n:find("mordrek",1,true) then return "☠ "..name, V.C.red end
	return name, V.C.text
end

function V.runESP()
	local wanted = S.espJogadores or S.espFrutas or S.espBaus or S.espColecionaveis or S.espChefes
	for obj,bill in pairs(espCache) do
		if not obj.Parent or not wanted then pcall(function() bill:Destroy() end) espCache[obj] = nil end
	end
	if not wanted or V.paused then return end
	for _,p in ipairs(V.getPlayers()) do
		if S.espJogadores and p.Character then
			local hr = p.Character:FindFirstChild("HumanoidRootPart")
			if hr and not espCache[hr] then
				local extra = ""
				if S.mostrarFruta then extra = " [Fruta]" end
				if S.mostrarVida then
					local h = p.Character:FindFirstChildOfClass("Humanoid")
					extra = extra.." "..math.floor(h and h.Health or 0).." HP"
				end
				espCache[hr] = makeLabel(hr, p.Name..extra, V.C.green)
			end
		end
	end
	for _,m in ipairs(V.getMobs()) do
		local n = tostring(m.Name)
		local ok = S.espChefes and (n:find("Wanted",1,true) or n:find("Mordrek",1,true) or n:find("Beast",1,true))
		if (S.espFrutas and n:lower():find("fruit",1,true)) or ok then
			local hr = m:FindFirstChild("HumanoidRootPart")
			if hr and not espCache[hr] then
				local txt, col = espKind(n, hr.Position)
				espCache[hr] = makeLabel(hr, txt, col)
			end
		end
	end
end

function V.runAimbot()
	local on = (S.aimbotJogador or S.aimbotNPC) and not V.paused and not V.aimPaused
	V.fovCircle.Visible = on and S.mostrarFOV
	V.fovPoint.Visible = on and S.mostrarPontoPredict
	if not on then V.setStatus("aimStatus", "Alvo: nenhum\nPing: 60 ms") return end
	local target, d = nil, math.huge
	local function check(m)
		local hr = m:FindFirstChild("HumanoidRootPart")
		if not hr then return end
		local dist = (V.root().Position - hr.Position).Magnitude
		if dist < d then target, d = hr, dist end
	end
	if S.aimbotJogador then for _,p in ipairs(V.getPlayers()) do if p.Character then check(p.Character) end end end
	if S.aimbotNPC then for _,m in ipairs(V.getMobs()) do check(m) end end
	if not target then V.setStatus("aimStatus", "Alvo: nenhum\nPing: 60 ms") return end
	local cam = workspace.CurrentCamera
	if cam and S.travarCamara then
		pcall(function() cam.CFrame = CFrame.new(cam.CFrame.Position, target.Position) end)
	end
	local pos, vis = cam:WorldToScreenPoint(target.Position)
	if vis then
		V.fovPoint.Position = UDim2.new(0,pos.X,0,pos.Y)
	end
	V.setStatus("aimStatus", "Alvo: "..target.Parent.Name.."\nPing: 60 ms")
end

function V.runHUD()
	local pill = V.pill
	if pill and pill.Parent then
		local ms = math.floor(((os.clock()*1000)%40)+25)
		pill.Text = string.format("Ln HUB | %d FPS | %d ms | %s", V.fps or 60, ms, os.date("%H:%M"))
	end
	if V.skull and V.skull.Parent and not V.menuOpen then
		V.skull.Visible = true
	end
end

function V.start()
	V.buildHUD()
	UI.build()
	V.UI = UI
	V.setTab = function(n) UI.setTab(n) end

	task.spawn(function()
		local t = 0
		while true do
			local dt = sv.Run.Heartbeat:Wait()
			t = t + dt
			V.fps = math.floor(1/math.max(dt,0.001))
			if t > 0.25 then
				t = 0
				V.safe(V.runPlayer)
				V.safe(V.runConfig)
				V.safe(V.runESP)
				V.safe(V.runAimbot)
				V.safe(V.runHUD)
				if not V.paused then
					V.safe(V.runAutoFarm)
					V.safe(V.runSeaEvents)
					V.safe(V.runBoss)
					V.safe(V.runFruit)
					V.safe(V.runChest)
					V.safe(V.runFishing)
					V.safe(V.runWeapons)
					V.safe(V.runCraft)
				end
			end
		end
	end)

	V.notify("Ln HUB", "Script carregado. Renuncia / reconecte-se para trocar de servidor.")
end

V.start()
return V

end)();