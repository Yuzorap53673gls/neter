--[[
	Ln HUB | Vox Seas | V1.23
	Mobile build (Delta)
	Story Mode completo (Solmar 1-4, Forbidden 1-5, Circus Town 1) + mapa do mundo.
]]

local H = {}
H.version = "V1.23"
H.build = "2026.11.30"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	return
end

H.Players = Players
H.RunService = RunService
H.UserInputService = UserInputService
H.TweenService = TweenService
H.ReplicatedStorage = ReplicatedStorage
H.player = LocalPlayer

H.accent = Color3.fromRGB(168, 85, 247)
H.accent2 = Color3.fromRGB(124, 58, 237)
H.themeName = "Roxo"
H.lang = "pt"
H.running = false
H.menuOpen = true
H.craftQueue = {}
H.espObjects = {}
H.lastNotify = {}
H.flags = {}
H.values = {}
H.collapsed = {}
H.statusText = {}
H.switchFills = {}
H.accentStatic = {}
H.accentDynamic = {}
H.statusLinks = {}
H.configFile = "LnHub_Vox_Config.json"

H.colors = {
	bg = Color3.fromRGB(8, 8, 12),
	panel = Color3.fromRGB(12, 12, 17),
	card = Color3.fromRGB(21, 21, 27),
	card2 = Color3.fromRGB(27, 27, 34),
	line = Color3.fromRGB(38, 38, 48),
	text = Color3.fromRGB(245, 243, 255),
	muted = Color3.fromRGB(155, 152, 170),
	green = Color3.fromRGB(34, 197, 94),
	red = Color3.fromRGB(239, 68, 68),
	yellow = Color3.fromRGB(254, 188, 46),
	off = Color3.fromRGB(51, 51, 61),
}

H.themeMap = {
	Roxo = Color3.fromRGB(168, 85, 247),
	Azul = Color3.fromRGB(59, 130, 246),
	Rosa = Color3.fromRGB(236, 72, 153),
	Vermelho = Color3.fromRGB(239, 68, 68),
	Verde = Color3.fromRGB(34, 197, 94),
	Laranja = Color3.fromRGB(249, 115, 22),
	Ciano = Color3.fromRGB(34, 211, 238),
}

function H.new(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			obj[k] = v
		end
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

function H.corner(obj, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = obj
	return c
end

function H.stroke(obj, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or H.colors.line
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

function H.getChar()
	local char = H.player.Character
	if not char then
		return nil
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	return char, root, hum
end

function H.dist(a, b)
	if not a or not b then
		return 9999
	end
	local ok, d = pcall(function()
		return (a - b).Magnitude
	end)
	return ok and d or 9999
end

function H.setStatus(id, text)
	H.statusText[id] = tostring(text)
end

function H.getStatus(id)
	return H.statusText[id] or "Desligado"
end

function H.notify(text, color)
	if not H.toast or not H.toastText then
		return
	end
	H.toastText.Text = tostring(text)
	H.toastText.TextColor3 = color or H.colors.text
	H.toast.Visible = true
	local token = (H.toastToken or 0) + 1
	H.toastToken = token
	task.delay(2.6, function()
		if H.toastToken == token and H.toast then
			H.toast.Visible = false
		end
	end)
end

function H.copy(text)
	local ok = pcall(function()
		if setclipboard then
			setclipboard(text)
		elseif Clipboard and Clipboard.set then
			Clipboard.set(text)
		end
	end)
	H.notify(ok and ("Copiado: " .. tostring(text)) or "Não foi possível copiar.", ok and H.colors.green or H.colors.red)
end

function H.executorName()
	local ok, name = pcall(function()
		if identifyexecutor then
			return identifyexecutor()
		end
		return "Mobile"
	end)
	return ok and tostring(name) or "Mobile"
end

function H.fire(keyword, ...)
	local args = { ... }
	local ok = pcall(function()
		for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
			if obj:IsA("RemoteEvent") and string.find(string.lower(obj.Name), keyword, 1, true) then
				obj:FireServer(table.unpack(args))
				return true
			end
		end
	end)
	return ok
end

function H.invoke(keyword, ...)
	local args = { ... }
	local ok, result = pcall(function()
		for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
			if obj:IsA("RemoteFunction") and string.find(string.lower(obj.Name), keyword, 1, true) then
				return obj:InvokeServer(table.unpack(args))
			end
		end
	end)
	return ok and result
end

function H.findRemote(keyword)
	for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
		if obj:IsA("RemoteEvent") and string.find(string.lower(obj.Name), keyword, 1, true) then
			return obj
		end
	end
	return nil
end

function H.getOptions(row)
	if type(row.options) == "function" then
		local ok, list = pcall(row.options)
		if ok and type(list) == "table" then
			return list
		end
		return {}
	end
	return row.options or {}
end

function H.fmtNum(n)
	n = tonumber(n) or 0
	if n >= 1e9 then
		return string.format("%.1fB", n / 1e9)
	elseif n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif n >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(math.floor(n))
end

function H.uptime()
	local s = math.floor((os.clock() - (H.startedAt or os.clock())))
	local m = math.floor(s / 60)
	return string.format("%02d:%02d", m, s % 60)
end

function H.saveConfig()
	if not (writefile and HttpService) then
		return false
	end
	local data = {
		flags = H.flags,
		values = H.values,
		theme = H.themeName,
		lang = H.lang,
	}
	local ok = pcall(function()
		writefile(H.configFile, HttpService:JSONEncode(data))
	end)
	return ok
end

function H.loadConfig()
	if not (readfile and HttpService) then
		return false
	end
	local ok, data = pcall(function()
		local raw = readfile(H.configFile)
		if not raw then
			return nil
		end
		return HttpService:JSONDecode(raw)
	end)
	if not ok or type(data) ~= "table" then
		return false
	end
	if type(data.flags) == "table" then
		for k, v in pairs(data.flags) do
			if H.flags[k] ~= nil then
				H.flags[k] = v and true or false
			end
		end
	end
	if type(data.values) == "table" then
		for k, v in pairs(data.values) do
			if H.values[k] ~= nil then
				H.values[k] = v
			end
		end
	end
	if type(data.theme) == "string" then
		H.themeName = data.theme
	end
	if type(data.lang) == "string" then
		H.lang = data.lang
	end
	return true
end

function H.resetConfig()
	for _, id in ipairs(H.tabOrder or {}) do
		local tab = H.tabs[id]
		if tab then
			for _, sec in ipairs(tab.sections) do
				for _, row in ipairs(sec.rows) do
					if row.type == "toggle" then
						H.flags[row.id] = row.default and true or false
					elseif row.type == "dropdown" or row.type == "text" then
						H.values[row.id] = row.default or ""
					end
				end
			end
		end
	end
	H.notify("Configurações restauradas.", H.colors.green)
	H.saveConfig()
end

H.i18n = {
	pt = {
		search = "Search",
		paused = "BOT: PAUSADO",
		running = "BOT: LIGADO",
		cont = "Continuar",
		saved = "Config salva.",
		loaded = "Config carregada.",
		reset = "Config restaurada.",
		copied = "Copiado!",
		lang = "Idioma alterado para Português.",
		close = "Fechar",
		off = "Desligado",
		on = "Ligado",
	},
	en = {
		search = "Search",
		paused = "BOT: PAUSED",
		running = "BOT: RUNNING",
		cont = "Continue",
		saved = "Config saved.",
		loaded = "Config loaded.",
		reset = "Config reset.",
		copied = "Copied!",
		lang = "Language changed to English.",
		close = "Close",
		off = "Off",
		on = "On",
	},
	es = {
		search = "Buscar",
		paused = "BOT: PAUSADO",
		running = "BOT: ACTIVO",
		cont = "Continuar",
		saved = "Config guardada.",
		loaded = "Config cargada.",
		reset = "Config restaurada.",
		copied = "Copiado!",
		lang = "Idioma cambiado a Español.",
		close = "Cerrar",
		off = "Apagado",
		on = "Encendido",
	},
}

H.catNames = {
	en = {
		changelog = "Changelog", infos = "Infos", story = "Story", kaitun = "Kaitun", autoFarm = "Auto Farm",
		combate = "Combat", pvp = "PvP", seaEvents = "Sea Events", boss = "Boss", fruit = "Fruit",
		chest = "Chest", pesca = "Fishing", weapons = "Weapons", craft = "Craft & Upgrade",
		teleport = "Teleport", mapa = "Map", market = "Market", autoSell = "Auto Sell", misc = "Misc",
		player = "Player", esp = "ESP", ranked = "Ranked", priorities = "Priorities",
		config = "Config", theme = "Theme", discord = "Discord", languages = "Languages",
	},
	es = {
		changelog = "Changelog", infos = "Infos", story = "Historia", kaitun = "Kaitun", autoFarm = "Auto Farm",
		combate = "Combate", pvp = "PvP", seaEvents = "Eventos Mar", boss = "Jefes", fruit = "Frutas",
		chest = "Cofres", pesca = "Pesca", weapons = "Armas", craft = "Craft y Mejora",
		teleport = "Teletransporte", mapa = "Mapa", market = "Mercado", autoSell = "Auto Venta", misc = "Extras",
		player = "Jugador", esp = "ESP", ranked = "Ranked", priorities = "Prioridades",
		config = "Config", theme = "Tema", discord = "Discord", languages = "Idiomas",
	},
}

function H.t(key)
	local lang = H.i18n[H.lang] or H.i18n.pt
	return lang[key] or H.i18n.pt[key] or key
end

function H.catName(id)
	local tab = H.tabs[id]
	local base = tab and tab.name or id
	if H.lang == "pt" then
		return base
	end
	local map = H.catNames[H.lang]
	return (map and map[id]) or base
end

function H.trackAccent(obj, prop)
	table.insert(H.accentDynamic, { obj = obj, prop = prop or "TextColor3" })
	return obj
end

function H.trackStatic(obj, prop)
	table.insert(H.accentStatic, { obj = obj, prop = prop or "TextColor3" })
	return obj
end

function H.applyTheme(color, name)
	if not color and name and H.themeMap[name] then
		color = H.themeMap[name]
	end
	if color then
		H.accent = color
	end
	if name then
		H.themeName = name
	end
	local all = {}
	for _, item in ipairs(H.accentStatic) do
		table.insert(all, item)
	end
	for _, item in ipairs(H.accentDynamic) do
		table.insert(all, item)
	end
	for _, item in ipairs(all) do
		pcall(function()
			item.obj[item.prop] = H.accent
		end)
	end
	for _, fill in ipairs(H.switchFills) do
		pcall(function()
			local flag = fill:FindFirstChild("Flag")
			local on = true
			if flag then
				on = H.flags[flag.Value] and true or false
			end
			fill.BackgroundColor3 = on and H.accent or H.colors.off
		end)
	end
	if H.badge then
		H.badge.BackgroundColor3 = H.accent
	end
	if H.continueBtn then
		H.continueBtn.BackgroundColor3 = H.accent
	end
	if H.statusPillStroke then
		H.statusPillStroke.Color = H.accent
	end
	if H.skullStroke then
		H.skullStroke.Color = H.accent
	end
	if H.windowStroke then
		H.windowStroke.Color = H.accent
	end
	if H.logoStroke then
		H.logoStroke.Color = H.accent
	end
	H.saveConfig()
end

H.tabs = {}
H.tabOrder = {}

H.bossList = {
	"Azure Glaive", "Blazebound", "Golden Rapier", "Shadow Blade", "Wanted Dark Step",
	"Wanted Electric", "Wanted Flame", "Wanted Thorn", "Wanted Water Kung-Fu", "Wanted Weight",
	"Windbound", "Tidebreaker Zarkan", "Iron Lotus Master Renshu", "Shattered Titan Gronar",
	"Crimson Jester Noctis", "Sand Tyrant Varkas", "Sandstorm Pharaoh Nammer",
	"Blizzard Colossus Yeti", "Ice King Kael", "Golem",
}

H.weaponList = {
	"Katana", "Cutlass", "Dual Katana", "Shadow Blade", "Azure Glaive", "Golden Rapier",
	"Blazebound", "Windbound", "Tenrai", "Dual Sword", "Viking Warrior", "Old Viking Warrior",
	"Haunted Knight", "Doomed Armor", "Frozen Viking Warrior", "Frozen Haunted Knight",
	"Boar", "Flintlock", "Slingshot", "Musket", "CyBurst Seven",
}

H.islandList = {
	"Bastion Reach", "Circus Town", "Forbidden Island", "Frost Island", "Golden Dunes",
	"Harbor Island", "Ilha da Caverna", "Kraken's rest", "Neruvia", "Prison",
	"Rustfall", "Shark Park", "Skull Island", "Solmar Island", "Valoria Island",
	"Volcano Island", "Wandering Bastille", "Windhaven",
}

-- Posicoes normalizadas (0-1) do mapa do mundo mostrado no video.
-- lx/ly = deslocamento do rotulo em pixels a partir do ponto.
H.worldMapPoints = {
	{ name = "Bastion Reach", x = 0.228, y = 0.208, lx = -24, ly = 10 },
	{ name = "Circus Town", x = 0.375, y = 0.252, lx = -20, ly = 10 },
	{ name = "Valoria Island", x = 0.509, y = 0.258, lx = 8, ly = 10 },
	{ name = "Wandering Bastille", x = 0.455, y = 0.359, lx = -34, ly = -18 },
	{ name = "Ilha Proibida", x = 0.585, y = 0.353, lx = -24, ly = 10 },
	{ name = "Frost Island", x = 0.219, y = 0.428, lx = -16, ly = 10 },
	{ name = "Solmar Island", x = 0.493, y = 0.460, lx = -18, ly = -18 },
	{ name = "Prison", x = 0.656, y = 0.479, lx = 10, ly = -6 },
	{ name = "Harbor Island", x = 0.578, y = 0.523, lx = -18, ly = 10 },
	{ name = "Ilha da Caverna", x = 0.386, y = 0.529, lx = -26, ly = 10 },
	{ name = "Kraken's rest", x = 0.727, y = 0.491, lx = 8, ly = 2 },
	{ name = "Shark Park", x = 0.508, y = 0.598, lx = -18, ly = 10 },
	{ name = "Volcano Island", x = 0.252, y = 0.655, lx = -20, ly = 10 },
	{ name = "Rustfall", x = 0.593, y = 0.655, lx = -12, ly = 10 },
	{ name = "Golden Dunes", x = 0.386, y = 0.718, lx = -22, ly = 10 },
	{ name = "Neruvia", x = 0.605, y = 0.170, lx = -12, ly = 10 },
}

H.rarityList = { "Common", "Uncommon", "Rare", "Epic", "Legendary" }

H.difficultyList = { "Automatica", "Normal", "Medium", "Hard", "Insane", "Nightmare" }

H.tabs.changelog = {
	name = "Changelog",
	icon = "◷",
	sections = {
		{ title = "V1.23", icon = "✦", rows = {
			{ type = "label", label = "Story Mode completo", desc = "Solmar 1-4, Ilha Proibida 1-5 e Circus Town 1, com leitura do tracker, NPC, combate, coleta, diálogo e viagem." },
			{ type = "label", label = "Mapa do mundo", desc = "Mapa clicável com as 16 ilhas e teleporte por ilha." },
			{ type = "label", label = "Rotas e ritmo", desc = "Escolha a rota, a velocidade e reinicie ou pule etapas quando precisar." },
			{ type = "label", label = "Mobile", desc = "Tudo continua no build Delta, sem versão PC e sem scripts antigos." },
		}},
		{ title = "V1.22", icon = "✦", rows = {
			{ type = "label", label = "Novo visual Vox Seas", desc = "Menu reconstruído do zero, tema escuro com destaque roxo, duas colunas e busca." },
			{ type = "label", label = "Combate e PvP", desc = "Aimbot, auto ataque, auto skill, dodge e prioridade de alvo." },
			{ type = "label", label = "Auto Sell e Craft", desc = "Venda automática com blacklist e raridades. Craft individual com fila." },
			{ type = "label", label = "Mobile", desc = "Interface escala sozinha e abre no carregamento. Botão flutuante para reabrir." },
		}},
		{ title = "V1.21", icon = "◷", rows = {
			{ type = "label", label = "Boss Board e Boss Room", desc = "Auto boss, auto quest, entrada por chave e grupo." },
			{ type = "label", label = "Fruit Finder", desc = "Procura frutas, guarda e faz hop quando não encontra." },
			{ type = "label", label = "Correções", desc = "HUD enxuto, menu abre sozinho e fechar pelo ponto vermelho." },
		}},
	},
}

H.tabs.infos = {
	name = "Infos",
	icon = "ⓘ",
	sections = {
		{ title = "Jogador", icon = "♟", rows = {
			{ type = "status", id = "infoPlayer", label = "Jogador" },
			{ type = "status", id = "infoLevel", label = "Nível" },
			{ type = "status", id = "infoMoney", label = "Dinheiro" },
			{ type = "status", id = "infoFruit", label = "Fruta" },
			{ type = "status", id = "infoHealth", label = "Vida" },
		}},
		{ title = "Sessão", icon = "⚙", rows = {
			{ type = "status", id = "infoServer", label = "Servidor" },
			{ type = "status", id = "infoExecutor", label = "Executor" },
			{ type = "status", id = "infoUptime", label = "Uptime" },
			{ type = "button", id = "copyDiscordInfo", label = "Copiar Discord", desc = "discord.gg/lnhub", onClick = function()
				H.copy("discord.gg/lnhub")
			end },
			{ type = "button", id = "rejoinInfo", label = "Rejoin Server", onClick = function()
				local ok = pcall(function()
					game:GetService("TeleportService"):Teleport(game.PlaceId)
				end)
				H.notify(ok and "Rejoin enviado." or "Rejoin indisponível.", ok and H.colors.green or H.colors.red)
			end },
		}},
	},
}

H.tabs.kaitun = {
	name = "Kaitun",
	icon = "♛",
	sections = {
		{ title = "Auto Kaitun", icon = "♛", rows = {
			{ type = "toggle", id = "autoKaitun", label = "Auto Kaitun", desc = "Faz tudo sozinho: quests, stats, chefes e level." },
			{ type = "toggle", id = "autoStats", label = "Auto Stats", desc = "Distribui os pontos automáticamente." },
			{ type = "dropdown", id = "kaitunBossRoom", label = "Boss Room pra upar", options = { "--", "Mordrek", "Yeti", "Kael", "Gronar", "Zarkan" }, default = "--" },
			{ type = "status", id = "kaitunStatus", label = "Status" },
		}},
		{ title = "Stats", icon = "≡", rows = {
			{ type = "dropdown", id = "statFocus", label = "Foco", options = { "Melee", "Defense", "Sword", "Gun", "Fruit" }, default = "Melee" },
			{ type = "text", id = "statAmount", label = "Pontos por vez", default = "1", numeric = true },
			{ type = "toggle", id = "autoBuyStats", label = "Comprar stats", desc = "Gasta o dinheiro em stats quando sobrar." },
		}},
	},
}

H.tabs.autoFarm = {
	name = "Auto Farm",
	icon = "⚔",
	sections = {
		{ title = "Auto Farm", icon = "⚙", rows = {
			{ type = "status", id = "farmStatus", label = "Status" },
			{ type = "toggle", id = "autoFarmFull", label = "Auto Farm Completo", desc = "Quests, mobs, materiais e armas.", default = true },
			{ type = "toggle", id = "autoFarmNoStory", label = "Auto Farm Sem História" },
			{ type = "toggle", id = "autoQuestLevel", label = "Pegar quest de level", default = true },
			{ type = "toggle", id = "skipBoss", label = "Skip Boss" },
		}},
		{ title = "Secret Quests", icon = "▤", rows = {
			{ type = "toggle", id = "autoSecretQuests", label = "Auto Secret Quests" },
			{ type = "status", id = "secretStatus", label = "Status" },
		}},
		{ title = "Materials", icon = "❖", rows = {
			{ type = "dropdown", id = "material", label = "Material", options = { "--", "Wood", "Iron", "Gold", "Crystal", "Obsidian" }, default = "--" },
			{ type = "toggle", id = "autoMaterial", label = "Auto Material" },
			{ type = "text", id = "materialStop", label = "Parar quando tiver", default = "500", numeric = true },
			{ type = "status", id = "materialStatus", label = "Status" },
		}},
		{ title = "Farm de Mob", icon = "☠", rows = {
			{ type = "dropdown", id = "mob", label = "Mobs", options = { "--", "Todos", "Bandit", "Pirate", "Marine", "Zombie", "Golem" }, default = "Todos" },
			{ type = "toggle", id = "farmChosenMobs", label = "Farmar mobs escolhidos" },
		}},
		{ title = "Armas", icon = "⚒", rows = {
			{ type = "dropdown", id = "weaponType", label = "Weapon", options = { "Estilo de Luta", "Espada", "Fruta", "Arma" }, default = "Espada" },
			{ type = "toggle", id = "weaponCombo", label = "Combo de armas", desc = "Alterna entre as armas equipadas." },
		}},
		{ title = "Posicionamento", icon = "✛", rows = {
			{ type = "text", id = "farmStuds", label = "Studs", default = "12", numeric = true },
			{ type = "dropdown", id = "npcPosition", label = "Posição no NPC", options = { "Em cima", "Atras" }, default = "Atras" },
		}},
		{ title = "Skills", icon = "✦", rows = {
			{ type = "toggle", id = "autoSkillFarm", label = "Auto Skill" },
			{ type = "toggle", id = "skillZ", label = "Skill Z" },
			{ type = "toggle", id = "skillX", label = "Skill X" },
			{ type = "toggle", id = "skillC", label = "Skill C" },
			{ type = "toggle", id = "holdSkills", label = "Segurar skills" },
			{ type = "toggle", id = "equippedSkills", label = "Skills da arma equipada" },
		}},
		{ title = "Auto Farm Player", icon = "◎", rows = {
			{ type = "dropdown", id = "farmPlayerMode", label = "Modo", options = { "Todos", "Bounty", "Especifico" }, default = "Bounty" },
			{ type = "dropdown", id = "farmPlayerTarget", label = "Player", options = function()
				local out = { "--" }
				for _, p in ipairs(H.Players:GetPlayers()) do
					if p ~= H.player then
						table.insert(out, p.Name)
					end
				end
				return out
			end, default = "--" },
			{ type = "button", id = "refreshFarmPlayers", label = "Atualizar", desc = "Recarrega a lista de jogadores.", onClick = function()
				H.notify("Lista de jogadores atualizada.", H.accent)
			end },
			{ type = "text", id = "minBounty", label = "Bounty mínimo", default = "0", numeric = true },
			{ type = "toggle", id = "ignoreFriends", label = "Ignorar amigos e crew", default = true },
			{ type = "toggle", id = "autoFarmPlayer", label = "Auto Farm Player" },
			{ type = "status", id = "farmPlayerStatus", label = "Status" },
		}},
		{ title = "Segurança", icon = "⛨", rows = {
			{ type = "text", id = "safeDistance", label = "Safe Distance", default = "30", numeric = true },
			{ type = "toggle", id = "serverHopFarm", label = "Server Hop", desc = "Troca de servidor quando o farm travar." },
		}},
	},
}

H.tabs.combate = {
	name = "Combate",
	icon = "⚔",
	sections = {
		{ title = "Combate", icon = "⚔", rows = {
			{ type = "toggle", id = "autoAttack", label = "Auto Attack", desc = "Ataca o alvo mais proximo com a arma equipada.", default = true },
			{ type = "toggle", id = "autoSkillCombat", label = "Auto Skill" },
			{ type = "dropdown", id = "combatWeapon", label = "Weapon", options = { "Estilo de Luta", "Espada", "Fruta", "Arma" }, default = "Espada" },
			{ type = "text", id = "combatRange", label = "Distância", default = "45", numeric = true },
			{ type = "toggle", id = "autoHaki", label = "Auto Haki" },
			{ type = "toggle", id = "autoBuso", label = "Auto Buso" },
			{ type = "toggle", id = "autoObservation", label = "Auto Observation" },
			{ type = "status", id = "combatStatus", label = "Status" },
		}},
		{ title = "Combos", icon = "✦", rows = {
			{ type = "toggle", id = "autoCombo", label = "Combo automático" },
			{ type = "toggle", id = "useWeaponSkills", label = "Usar skills da arma", default = true },
			{ type = "toggle", id = "prioritizeBoss", label = "Priorizar boss" },
			{ type = "text", id = "comboDelay", label = "Delay do combo", default = "0.25", numeric = true },
		}},
	},
}

H.tabs.pvp = {
	name = "PvP",
	icon = "◎",
	sections = {
		{ title = "PvP", icon = "◎", rows = {
			{ type = "toggle", id = "aimbot", label = "Aimbot", desc = "Trava a camera no jogador mais proximo." },
			{ type = "text", id = "aimFov", label = "Aim FOV", default = "120", numeric = true },
			{ type = "text", id = "prediction", label = "Prediction", default = "0.15", numeric = true },
			{ type = "toggle", id = "teamCheck", label = "Team Check", default = true },
			{ type = "toggle", id = "autoDodge", label = "Auto Dodge" },
			{ type = "toggle", id = "autoComboPvp", label = "Auto Combo" },
			{ type = "toggle", id = "autoRetaliate", label = "Auto Retaliate" },
			{ type = "status", id = "pvpStatus", label = "Status" },
		}},
		{ title = "Alvo", icon = "♟", rows = {
			{ type = "dropdown", id = "pvpPriority", label = "Prioridade", options = { "Mais proximo", "Menor vida", "Maior nível" }, default = "Mais proximo" },
			{ type = "toggle", id = "ignoreFriendsPvp", label = "Ignorar amigos e crew", default = true },
			{ type = "toggle", id = "autoAttackPvp", label = "Auto Attack no alvo" },
			{ type = "text", id = "pvpRange", label = "Distância", default = "60", numeric = true },
		}},
	},
}

H.tabs.seaEvents = {
	name = "Sea Events",
	icon = "≈",
	sections = {
		{ title = "Sea Beast", icon = "≈", rows = {
			{ type = "toggle", id = "autoSeaBeast", label = "Auto Sea Beast", desc = "Ataca o Sea Beast assim que ele nascer." },
			{ type = "toggle", id = "notifySeaBeast", label = "Avisar quando aparecer" },
			{ type = "text", id = "seaBeastDistance", label = "Distância", default = "500", numeric = true },
			{ type = "status", id = "seaBeastStatus", label = "Status" },
		}},
		{ title = "Marine Fort", icon = "⛨", rows = {
			{ type = "toggle", id = "autoMarineFort", label = "Auto Marine Fort" },
			{ type = "toggle", id = "notifyMarineFort", label = "Avisar quando abrir" },
			{ type = "toggle", id = "hopMarineFort", label = "Hop Server" },
			{ type = "text", id = "fortMinTime", label = "Tempo mínimo no forte", default = "60", numeric = true },
			{ type = "toggle", id = "storeEventFruit", label = "Guardar frutas do evento" },
			{ type = "status", id = "marineFortStatus", label = "Status" },
		}},
	},
}

H.tabs.boss = {
	name = "Boss",
	icon = "☠",
	sections = {
		{ title = "Boss Board", icon = "☠", rows = {
			{ type = "toggle", id = "autoBossBoard", label = "Auto Boss Board", desc = "Mata os chefes escolhidos sempre que nascerem no BossBoard (a tela da caveira)." },
			{ type = "toggle", id = "autoGetQuest", label = "Auto Get Quest" },
			{ type = "dropdown", id = "bossChoice", label = "Chefes", options = function()
				local out = { "--" }
				for _, name in ipairs(H.bossList) do
					table.insert(out, name)
				end
				return out
			end, default = "--" },
			{ type = "toggle", id = "bossPriority", label = "Prioridades Boss" },
			{ type = "dropdown", id = "bossOrder", label = "Ordem (1º marcado = 1)", options = function()
				local out = { "--" }
				for _, name in ipairs(H.bossList) do
					table.insert(out, name)
				end
				return out
			end, default = "--" },
			{ type = "toggle", id = "summonMordrek", label = "Invocar Mordrek (usa chave)" },
			{ type = "toggle", id = "useBoardTp", label = "Usar Teleporte do Board" },
			{ type = "toggle", id = "instaMirrorTp", label = "Insta Mirror Tp" },
			{ type = "toggle", id = "hopNoBoss", label = "Server Hop sem chefe" },
			{ type = "status", id = "bossBoardStatus", label = "Status" },
		}},
		{ title = "Boss Room", icon = "⛨", rows = {
			{ type = "toggle", id = "autoBossRoom", label = "Auto Boss Room" },
			{ type = "dropdown", id = "bossRoomChoice", label = "Chefe da sala", options = function()
				local out = { "--" }
				for _, name in ipairs(H.bossList) do
					table.insert(out, name)
				end
				return out
			end, default = "--" },
			{ type = "dropdown", id = "bossRoomDifficulty", label = "Dificuldade", options = H.difficultyList, default = "Automatica" },
			{ type = "dropdown", id = "bossRoomEntry", label = "Entrada", options = { "Só chave", "Só grátis", "Chave ou grátis" }, default = "Chave ou grátis" },
			{ type = "toggle", id = "autoGetKey", label = "Auto Get Key" },
			{ type = "text", id = "maxKeys", label = "Keys Máximas", default = "10", numeric = true },
			{ type = "status", id = "bossRoomStatus", label = "Status" },
		}},
		{ title = "Boss Room (Grupo)", icon = "♟", rows = {
			{ type = "toggle", id = "autoReady", label = "Auto Ready" },
			{ type = "toggle", id = "acceptInvite", label = "Aceitar convite" },
			{ type = "dropdown", id = "acceptOnly", label = "Aceitar so de", options = { "Amigos", "Crew", "Qualquer" }, default = "Qualquer" },
			{ type = "toggle", id = "autoStart", label = "Auto Start" },
			{ type = "text", id = "minPlayers", label = "Mínimo de jogadores", default = "2", numeric = true },
			{ type = "text", id = "roomSlots", label = "Vagas na sala", default = "4", numeric = true },
		}},
		{ title = "Chefes agora", icon = "◉", rows = {
			{ type = "status", id = "bossNow", label = "Chefes agora" },
		}},
	},
}

H.tabs.fruit = {
	name = "Fruit",
	icon = "❖",
	sections = {
		{ title = "Fruit Finder", icon = "❖", rows = {
			{ type = "toggle", id = "autoFruitFinder", label = "Auto Fruit Finder", desc = "Procura frutas no mapa e pega automáticamente." },
			{ type = "toggle", id = "autoStoreFruit", label = "Auto Store" },
			{ type = "dropdown", id = "minFruitRarity", label = "Min Rarity", options = H.rarityList, default = "Rare" },
			{ type = "dropdown", id = "fruitPick", label = "Frutas pra pegar", options = { "--", "Todas", "Raras", "Lendarias", "Mythical" }, default = "Todas" },
			{ type = "toggle", id = "hopNoFruit", label = "Server Hop sem fruta" },
			{ type = "status", id = "fruitStatus", label = "Status" },
		}},
		{ title = "Fruta", icon = "◉", rows = {
			{ type = "status", id = "fruitEquipped", label = "Equipada" },
			{ type = "button", id = "storeFruitNow", label = "Guardar fruta agora", onClick = function()
				H.fire("store")
				H.notify("Pedido de guardar fruta enviado.", H.accent)
			end },
			{ type = "button", id = "dropFruit", label = "Dropar fruta", onClick = function()
				H.fire("drop")
				H.notify("Pedido de drop enviado.", H.accent)
			end },
		}},
	},
}

H.tabs.chest = {
	name = "Chest",
	icon = "▣",
	sections = {
		{ title = "Chest", icon = "▣", rows = {
			{ type = "toggle", id = "autoChest", label = "Auto Open", desc = "Abre todos os baus proximos." },
			{ type = "toggle", id = "autoSellChest", label = "Auto Sell" },
			{ type = "toggle", id = "autoHaggle", label = "Auto Pechinchar" },
			{ type = "status", id = "chestStatus", label = "Status" },
			{ type = "dropdown", id = "chestRarity", label = "Raridades", options = H.rarityList, default = "Rare" },
			{ type = "dropdown", id = "chestBoss", label = "Chefe", options = function()
				local out = { "--" }
				for _, name in ipairs(H.bossList) do
					table.insert(out, name)
				end
				return out
			end, default = "--" },
			{ type = "dropdown", id = "chestDifficulty", label = "Dificuldade", options = H.difficultyList, default = "Automatica" },
		}},
	},
}

H.tabs.pesca = {
	name = "Pesca",
	icon = "⌁",
	sections = {
		{ title = "Pesca", icon = "⌁", rows = {
			{ type = "toggle", id = "autoPesca", label = "Auto Pesca", desc = "Pesca sozinho na regiao escolhida." },
			{ type = "dropdown", id = "fishRegion", label = "Região", options = H.islandList, default = "Harbor Island" },
			{ type = "button", id = "saveFishPoint", label = "Salvar Ponto de Pesca", desc = "Salva a posição atual para voltar depois.", onClick = function()
				local _, root = H.getChar()
				if root then
					H.values.fishPoint = tostring(root.Position.X) .. "," .. tostring(root.Position.Y) .. "," .. tostring(root.Position.Z)
					H.notify("Ponto de pesca salvo.", H.colors.green)
				else
					H.notify("Personagem não encontrado.", H.colors.red)
				end
			end },
			{ type = "toggle", id = "autoMinigame", label = "Minigames Automáticos" },
			{ type = "toggle", id = "requipRod", label = "Requipar Arma", default = true },
		}},
		{ title = "Segurança", icon = "⛨", rows = {
			{ type = "toggle", id = "pauseNearPlayers", label = "Pausar Perto de Jogadores", default = true },
			{ type = "text", id = "fishSafeDistance", label = "Distância segura", default = "40", numeric = true },
			{ type = "status", id = "fishStatus", label = "Status" },
		}},
		{ title = "Avisos de Captura", icon = "◉", rows = {
			{ type = "toggle", id = "notifyCatch", label = "Avisar Capturas", default = true },
			{ type = "dropdown", id = "catchRarity", label = "Raridades", options = H.rarityList, default = "Epic" },
		}},
	},
}

H.tabs.weapons = {
	name = "Weapons",
	icon = "⚒",
	sections = {
		{ title = "Sword", icon = "⚒", rows = {
			{ type = "dropdown", id = "swordChoice", label = "Espada", options = function()
				local out = { "--" }
				for _, name in ipairs(H.weaponList) do
					table.insert(out, name)
				end
				return out
			end, default = "--" },
			{ type = "toggle", id = "autoSword", label = "Auto Sword", desc = "Equipa e usa a espada escolhida." },
			{ type = "status", id = "swordStatus", label = "Status" },
		}},
		{ title = "Auto Mastery", icon = "✦", rows = {
			{ type = "dropdown", id = "masteryWeapon", label = "Armas", options = function()
				local out = { "--" }
				for _, name in ipairs(H.weaponList) do
					table.insert(out, name)
				end
				return out
			end, default = "--" },
			{ type = "button", id = "refreshMastery", label = "Atualizar", desc = "Recarrega as armas do inventario.", onClick = function()
				H.notify("Armas atualizadas.", H.accent)
			end },
			{ type = "text", id = "masteryGoal", label = "Meta", default = "300", numeric = true },
			{ type = "toggle", id = "autoMastery", label = "Auto Mastery" },
			{ type = "status", id = "masteryStatus", label = "Status" },
		}},
	},
}

H.tabs.craft = {
	name = "Craft e Upgrade",
	icon = "⚙",
	sections = {
		{ title = "Craft individual", icon = "⚙", rows = {
			{ type = "dropdown", id = "craftType", label = "Tipo", options = { "Set", "Arma", "Acessorio", "Material" }, default = "Set" },
			{ type = "dropdown", id = "craftItem", label = "Item", options = { "--", "Viking Set", "Haunted Set", "Frozen Set", "Shadow Blade", "Azure Glaive" }, default = "--" },
			{ type = "text", id = "craftQty", label = "Quantidade", default = "1", numeric = true },
			{ type = "button", id = "addCraft", label = "Adicionar à fila", onClick = function()
				local item = H.values.craftItem or "--"
				local qty = tonumber(H.values.craftQty) or 1
				if item == "--" then
					H.notify("Escolha um item primeiro.", H.colors.red)
					return
				end
				table.insert(H.craftQueue, { item = item, qty = qty })
				H.setStatus("craftStatus", "Fila: " .. tostring(#H.craftQueue) .. " item(ns)")
				H.notify("Adicionado a fila: " .. item .. " x" .. tostring(qty), H.colors.green)
			end },
			{ type = "status", id = "craftStatus", label = "Fila de craft" },
			{ type = "toggle", id = "autoCraft", label = "Auto Craft" },
			{ type = "status", id = "autoCraftStatus", label = "Status" },
		}},
		{ title = "Set", icon = "▣", rows = {
			{ type = "dropdown", id = "setDifficulty", label = "Dificuldade do chefe", options = H.difficultyList, default = "Automatica" },
			{ type = "dropdown", id = "setChoice", label = "Set", options = { "--", "Viking Set", "Haunted Set", "Frozen Set" }, default = "--" },
			{ type = "status", id = "setBônus", label = "Bônus 3/6 peças" },
		}},
		{ title = "Upgrade", icon = "✦", rows = {
			{ type = "toggle", id = "autoUpgrade", label = "Auto Upgrade" },
			{ type = "dropdown", id = "upgradePriority", label = "Prioridade", options = { "Arma", "Armadura", "Acessorio", "Tudo" }, default = "Arma" },
			{ type = "status", id = "upgradeStatus", label = "Status" },
		}},
	},
}

H.tabs.teleport = {
	name = "Teleport",
	icon = "✈",
	sections = {
		{ title = "Islands", icon = "✈", rows = {
			{ type = "status", id = "tpStatus", label = "Status" },
			{ type = "dropdown", id = "islandChoice", label = "Ilha", options = H.islandList, default = "Harbor Island" },
			{ type = "button", id = "tpIsland", label = "Teleportar pra ilha", onClick = function()
				H.teleportIsland(H.values.islandChoice)
			end },
			{ type = "button", id = "stopTp", label = "Parar teleporte", onClick = function()
				H.autoTeleport = false
				H.setStatus("tpStatus", "Parado")
				H.notify("Teleporte parado.", H.colors.red)
			end },
		}},
		{ title = "NPC", icon = "♟", rows = {
			{ type = "dropdown", id = "npcChoice", label = "NPC", options = { "Quest NPC", "Boss Board", "Blacksmith", "Merchant", "Fruit Dealer", "Fish Merchant" }, default = "Quest NPC" },
			{ type = "button", id = "tpNpc", label = "Teleportar pro NPC", onClick = function()
				H.teleportNpc(H.values.npcChoice)
			end },
		}},
		{ title = "Players", icon = "◎", rows = {
			{ type = "dropdown", id = "tpPlayerChoice", label = "Player", options = function()
				local out = { "--" }
				for _, p in ipairs(H.Players:GetPlayers()) do
					if p ~= H.player then
						table.insert(out, p.Name)
					end
				end
				return out
			end, default = "--" },
			{ type = "button", id = "tpPlayer", label = "Teleportar pro player", onClick = function()
				H.teleportPlayer(H.values.tpPlayerChoice)
			end },
		}},
	},
}

H.tabs.market = {
	name = "Market",
	icon = "⛁",
	sections = {
		{ title = "Auto Market", icon = "⛁", rows = {
			{ type = "dropdown", id = "marketItem", label = "Itens", options = { "--", "Fruit", "Material", "Weapon", "Accessory", "Set" }, default = "--" },
			{ type = "text", id = "marketMin", label = "Preço mínimo", default = "0", numeric = true },
			{ type = "text", id = "marketMax", label = "Preço máximo", default = "1000000", numeric = true },
			{ type = "text", id = "marketKeepGold", label = "Manter ouro", default = "0", numeric = true },
			{ type = "toggle", id = "autoMarket", label = "Auto Market" },
			{ type = "status", id = "marketStatus", label = "Status" },
		}},
		{ title = "Compra manual", icon = "▣", rows = {
			{ type = "text", id = "buyItem", label = "Item", placeholder = "Nome do item" },
			{ type = "text", id = "buyPrice", label = "Preço", default = "0", numeric = true },
			{ type = "button", id = "buyNow", label = "Comprar", onClick = function()
				local item = H.values.buyItem or ""
				if item == "" then
					H.notify("Digite o nome do item.", H.colors.red)
					return
				end
				H.fire("buy", item, tonumber(H.values.buyPrice) or 0)
				H.notify("Compra enviada: " .. item, H.accent)
			end },
		}},
	},
}

H.tabs.autoSell = {
	name = "Auto Sell",
	icon = "⌫",
	sections = {
		{ title = "Geral", icon = "⚙", rows = {
			{ type = "toggle", id = "autoSell", label = "Auto Sell", desc = "Chave geral: desligado não vende nada." },
			{ type = "dropdown", id = "sellBlacklist", label = "Blacklist (não vender)", options = { "--", "Frutas", "Materiais", "Armas", "Acessórios", "Duplicados" }, default = "--" },
			{ type = "status", id = "sellStatus", label = "Status" },
		}},
		{ title = "Raridades", icon = "❖", rows = {
			{ type = "dropdown", id = "sellRarities", label = "Raridades", options = H.rarityList, default = "Common" },
		}},
		{ title = "Outros", icon = "▣", rows = {
			{ type = "toggle", id = "sellLearned", label = "Auto Sell Receitas aprendidas" },
			{ type = "toggle", id = "sellDuplicates", label = "Auto Sell Duplicados", desc = "Vender automáticamente itens duplicados para não lotar o inventario." },
		}},
		{ title = "Auto Craft", icon = "⚒", rows = {
			{ type = "toggle", id = "keepCraftItems", label = "Não vender o que o Auto Craft usa", default = true },
		}},
	},
}

H.tabs.misc = {
	name = "Misc",
	icon = "▦",
	sections = {
		{ title = "Equipamentos", icon = "⚒", rows = {
			{ type = "toggle", id = "autoEquipBest", label = "Auto Equip Best", desc = "Equipa a melhor arma e acessorios do inventario." },
			{ type = "status", id = "equipStatus", label = "Status" },
		}},
		{ title = "Inventário Cheio", icon = "▣", rows = {
			{ type = "toggle", id = "bankWhenFull", label = "Guardar no banco quando encher" },
			{ type = "dropdown", id = "bankWhat", label = "Guardar", options = { "Acessórios", "Armas", "Frutas", "Materiais", "Tudo" }, default = "Acessórios" },
			{ type = "text", id = "bankFreeSlots", label = "Espaços livres pra guardar", default = "3", numeric = true },
			{ type = "text", id = "bankMaxPerItem", label = "Máximo por item", default = "10", numeric = true },
			{ type = "status", id = "bankStatus", label = "Status" },
		}},
	},
}

H.tabs.player = {
	name = "Player",
	icon = "♟",
	sections = {
		{ title = "Jogador", icon = "♟", rows = {
			{ type = "status", id = "pName", label = "Nome" },
			{ type = "status", id = "pLevel", label = "Nível" },
			{ type = "status", id = "pHealth", label = "Vida" },
			{ type = "status", id = "pMoney", label = "Dinheiro" },
			{ type = "status", id = "pFruit", label = "Fruta" },
		}},
		{ title = "Ações", icon = "✈", rows = {
			{ type = "dropdown", id = "playerTarget", label = "Player", options = function()
				local out = { "--" }
				for _, p in ipairs(H.Players:GetPlayers()) do
					if p ~= H.player then
						table.insert(out, p.Name)
					end
				end
				return out
			end, default = "--" },
			{ type = "button", id = "goPlayer", label = "Teleportar até o player", onClick = function()
				H.teleportPlayer(H.values.playerTarget)
			end },
			{ type = "toggle", id = "followPlayer", label = "Seguir player" },
			{ type = "toggle", id = "spectatePlayer", label = "Spectar player" },
			{ type = "button", id = "copyPlayerName", label = "Copiar nome", onClick = function()
				local name = H.values.playerTarget or "--"
				if name == "--" then
					name = H.player.Name
				end
				H.copy(name)
			end },
		}},
	},
}

H.tabs.esp = {
	name = "ESP",
	icon = "◉",
	sections = {
		{ title = "ESP", icon = "◉", rows = {
			{ type = "toggle", id = "espPlayers", label = "Players" },
			{ type = "toggle", id = "espFruits", label = "Frutas" },
			{ type = "toggle", id = "espChests", label = "Baús" },
			{ type = "toggle", id = "espBosses", label = "Chefes" },
			{ type = "toggle", id = "espSeaBeasts", label = "Sea Beasts" },
			{ type = "toggle", id = "espNpcs", label = "NPCs" },
			{ type = "status", id = "espStatus", label = "Status" },
		}},
		{ title = "Visual", icon = "✦", rows = {
			{ type = "text", id = "espDistance", label = "Distância", default = "500", numeric = true },
			{ type = "toggle", id = "espNames", label = "Nomes", default = true },
			{ type = "toggle", id = "espHealth", label = "Vida", default = true },
			{ type = "toggle", id = "espTracer", label = "Tracer" },
			{ type = "toggle", id = "espBox", label = "Caixa", default = true },
			{ type = "dropdown", id = "espColor", label = "Cor", options = { "Roxo", "Vermelho", "Verde", "Azul", "Amarelo" }, default = "Roxo" },
		}},
	},
}

H.tabs.ranked = {
	name = "Ranked",
	icon = "♜",
	sections = {
		{ title = "Ranked", icon = "♜", rows = {
			{ type = "toggle", id = "autoRanked", label = "Auto Ranked", desc = "Entra na fila e joga sozinho." },
			{ type = "toggle", id = "autoQueue", label = "Auto Queue" },
			{ type = "toggle", id = "autoReadyRanked", label = "Auto Ready" },
			{ type = "toggle", id = "leaveOnLose", label = "Sair ao perder" },
			{ type = "dropdown", id = "rankedMode", label = "Modo", options = { "1v1", "2v2", "3v3" }, default = "1v1" },
			{ type = "status", id = "rankedStatus", label = "Status" },
		}},
		{ title = "Estatísticas", icon = "≡", rows = {
			{ type = "status", id = "rankedWins", label = "Vitórias" },
			{ type = "status", id = "rankedLosses", label = "Derrotas" },
			{ type = "status", id = "rankedRank", label = "Rank" },
		}},
	},
}

H.tabs.priorities = {
	name = "Prioridades",
	icon = "≡",
	sections = {
		{ title = "Prioridades", icon = "≡", rows = {
			{ type = "toggle", id = "prioBoss", label = "Boss primeiro" },
			{ type = "toggle", id = "prioFruit", label = "Fruta primeiro" },
			{ type = "toggle", id = "prioChest", label = "Chest primeiro" },
			{ type = "toggle", id = "prioSeaBeast", label = "Sea Beast primeiro" },
			{ type = "toggle", id = "prioQuest", label = "Quest primeiro", default = true },
		}},
		{ title = "Pesos", icon = "⚙", rows = {
			{ type = "dropdown", id = "mobPriority", label = "Prioridade de mobs", options = { "Mais proximo", "Menor vida", "Maior nível" }, default = "Mais proximo" },
			{ type = "dropdown", id = "weaponPriority", label = "Prioridade de armas", options = { "Maior dano", "Mais rapida", "Maior raridade" }, default = "Maior dano" },
			{ type = "text", id = "priorityRange", label = "Distância máxima", default = "120", numeric = true },
		}},
	},
}

H.tabs.config = {
	name = "Config",
	icon = "⚙",
	sections = {
		{ title = "Configurações", icon = "⚙", rows = {
			{ type = "toggle", id = "autoSave", label = "Auto Save", desc = "Salva tudo quando você muda uma opcao.", default = true },
			{ type = "button", id = "saveConfig", label = "Salvar config", onClick = function()
				H.saveConfig()
				H.notify(H.t("saved"), H.colors.green)
			end },
			{ type = "button", id = "loadConfig", label = "Carregar config", onClick = function()
				local ok = H.loadConfig()
				H.applyTheme()
				H.renderTab(H.currentTab)
				H.notify(ok and H.t("loaded") or "Nenhuma config encontrada.", ok and H.colors.green or H.colors.red)
			end },
			{ type = "button", id = "resetConfig", label = "Resetar config", onClick = function()
				H.resetConfig()
				H.renderTab(H.currentTab)
			end },
		}},
		{ title = "Interface", icon = "▣", rows = {
			{ type = "text", id = "uiScale", label = "Escala da UI", default = "1", numeric = true },
			{ type = "toggle", id = "hideHud", label = "Esconder HUD" },
			{ type = "text", id = "menuKey", label = "Tecla do menu", default = "K" },
			{ type = "toggle", id = "pauseOnOpen", label = "Pausar ao abrir", default = true },
		}},
	},
}

H.tabs.theme = {
	name = "Theme",
	icon = "◐",
	sections = {
		{ title = "Tema", icon = "◐", rows = {
			{ type = "colors", id = "themeColors", label = "Cor de destaque" },
			{ type = "text", id = "themeTransparency", label = "Transparência", default = "0", numeric = true },
			{ type = "toggle", id = "darkBg", label = "Fundo escuro", default = true },
			{ type = "status", id = "themeStatus", label = "Tema atual" },
		}},
		{ title = "Efeitos", icon = "✦", rows = {
			{ type = "toggle", id = "glow", label = "Brilho no logo", default = true },
			{ type = "toggle", id = "animations", label = "Animações", default = true },
		}},
	},
}

H.tabs.discord = {
	name = "Discord",
	icon = "✉",
	sections = {
		{ title = "Comunidade", icon = "✉", rows = {
			{ type = "label", label = "discord.gg/lnhub", desc = "Suporte, atualizacoes, scripts e avisos." },
			{ type = "button", id = "copyDiscord", label = "Copiar link do Discord", onClick = function()
				H.copy("discord.gg/lnhub")
			end },
			{ type = "button", id = "openDiscord", label = "Abrir Discord", onClick = function()
				H.copy("discord.gg/lnhub")
				H.notify("Link copiado. Cole no navegador ou no app.", H.accent)
			end },
		}},
		{ title = "Suporte", icon = "ⓘ", rows = {
			{ type = "status", id = "discordVersion", label = "Versão" },
			{ type = "status", id = "discordDev", label = "Desenvolvedor" },
			{ type = "status", id = "discordBuild", label = "Build" },
		}},
	},
}

H.tabs.languages = {
	name = "Idiomas",
	icon = "⌘",
	sections = {
		{ title = "Idiomas", icon = "⌘", rows = {
			{ type = "button", id = "langPt", label = "Português", desc = "Idioma atual: Português", onClick = function()
				H.setLanguage("pt")
			end },
			{ type = "button", id = "langEn", label = "English", desc = "Change the interface language.", onClick = function()
				H.setLanguage("en")
			end },
			{ type = "button", id = "langEs", label = "Español", desc = "Cambiar el idioma de la interfaz.", onClick = function()
				H.setLanguage("es")
			end },
		}},
		{ title = "Aviso", icon = "ⓘ", rows = {
			{ type = "label", label = "Algumas opções continuam em portugues", desc = "Os nomes das funções do jogo são mantidos no idioma original para evitar erros." },
		}},
	},
}

H.tabs.story = {
	name = "História",
	icon = "❖",
	sections = {
		{ title = "Story Mode", icon = "❖", rows = {
			{ type = "toggle", id = "autoStory", label = "Auto Story completo", desc = "Solmar 1-4, Ilha Proibida 1-5 e Circus Town 1, etapa por etapa." },
			{ type = "dropdown", id = "storyRoute", label = "Rota", options = { "Rota completa", "Solmar 1-4", "Ilha Proibida 1-5", "Circus Town 1" }, default = "Rota completa" },
			{ type = "dropdown", id = "storySpeed", label = "Ritmo", options = { "Normal", "Rápido", "Turbo" }, default = "Rápido" },
			{ type = "toggle", id = "storyTravel", label = "Teleportar até objetivos", desc = "Vai até NPC, marcador, coleta e barco.", default = true },
			{ type = "toggle", id = "storyCombat", label = "Lutar pelas etapas", default = true },
			{ type = "toggle", id = "storyDialogue", label = "Avançar diálogos", desc = "Clica em Continuar/Sim/Aceitar quando aparecer.", default = true },
			{ type = "status", id = "storyStatus", label = "Status" },
			{ type = "status", id = "storyIsland", label = "Ilha / capítulo" },
			{ type = "status", id = "storyStep", label = "Etapa atual" },
		}},
		{ title = "Controles", icon = "⚙", rows = {
			{ type = "button", id = "storySkip", label = "Pular etapa atual", desc = "Força a próxima etapa por 20 segundos.", onClick = function()
				H.storySkip()
			end },
			{ type = "button", id = "storyNextChapter", label = "Próximo capítulo", desc = "Vai para a primeira etapa do próximo capítulo.", onClick = function()
				H.storyNextChapter()
			end },
			{ type = "button", id = "storyReset", label = "Reiniciar rota", desc = "Volta para a primeira etapa da rota escolhida.", onClick = function()
				H.storyReset()
			end },
		}},
		{ title = "Rota coberta", icon = "⌖", rows = {
			{ type = "label", label = "Solmar Island 1-4", desc = "6 + 7 + 7 + 12 etapas" },
			{ type = "label", label = "Forbidden Island 1-5", desc = "8 + 4 + 11 + 4 + 4 etapas" },
			{ type = "label", label = "Circus Town 1", desc = "7 etapas, incluindo o henchman e a entrega dos documentos." },
		}},
	},
}

H.tabs.mapa = {
	name = "Mapa",
	icon = "⌖",
	sections = {
		{ title = "Mapa do mundo", icon = "⌖", rows = {
			{ type = "worldmap", id = "worldMap" },
			{ type = "status", id = "mapStatus", label = "Ilha selecionada" },
			{ type = "toggle", id = "mapTapTp", label = "Teleportar ao tocar", desc = "Tocar numa ilha do mapa já teleporta.", default = true },
		}},
		{ title = "Teleporte por ilha", icon = "➤", rows = {
			{ type = "dropdown", id = "mapIsland", label = "Ilha", options = H.islandList, default = "Harbor Island" },
			{ type = "button", id = "mapTeleport", label = "Teleportar pra ilha", onClick = function()
				H.mapTeleport(H.values.mapIsland)
			end },
		}},
		{ title = "Ilhas do mapa", icon = "⚑", rows = {
			{ type = "label", label = "16 ilhas", desc = "Bastion Reach, Circus Town, Valoria, Wandering Bastille, Ilha Proibida, Frost, Solmar, Prison, Harbor, Caverna, Shark Park, Rustfall, Volcano, Golden Dunes, Neruvia e Kraken's rest." },
		}},
	},
}

H.tabOrder = {
	"changelog", "infos", "story", "kaitun", "autoFarm", "combate", "pvp", "seaEvents", "boss",
	"fruit", "chest", "pesca", "weapons", "craft", "teleport", "mapa", "market", "autoSell",
	"misc", "player", "esp", "ranked", "priorities", "config", "theme", "discord", "languages",
}

-- defaults + limpeza de builds antigos
for _, tabId in ipairs(H.tabOrder) do
	local tab = H.tabs[tabId]
	for _, sec in ipairs(tab.sections) do
		for _, row in ipairs(sec.rows) do
			if row.type == "toggle" then
				H.flags[row.id] = row.default and true or false
			elseif row.type == "dropdown" or row.type == "text" then
				H.values[row.id] = row.default or ""
			end
		end
	end
end

H.statusText.discordVersion = "V1.23"
H.statusText.discordDev = "Ln Hub"
H.statusText.discordBuild = H.build
H.statusText.themeStatus = "Roxo"
H.statusText.infoExecutor = H.executorName()
H.statusText.infoUptime = "00:00"

pcall(function()
	local pg = H.player.PlayerGui or H.player:WaitForChild("PlayerGui")
	for _, name in ipairs({ "LnHubVox", "LnHubVox22", "LnHubMobile", "LnHub" }) do
		local old = pg:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
end)

local pg = H.player.PlayerGui or H.player:WaitForChild("PlayerGui")
H.gui = H.new("ScreenGui", {
	Name = "LnHubVox22",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, pg)

function H.dot(parent, x, color, callback)
	local dot = H.new("TextButton", {
		Position = UDim2.new(0, x, 0, 28),
		Size = UDim2.new(0, 12, 0, 12),
		BackgroundColor3 = color,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 3,
	}, parent)
	H.corner(dot, 6)
	if callback then
		dot.MouseButton1Click:Connect(callback)
	end
	return dot
end

function H.buildWindow()
	H.window = H.new("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 900, 0, 720),
		BackgroundColor3 = H.colors.bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = true,
		ZIndex = 10,
	}, H.gui)
	H.corner(H.window, 16)
	H.windowStroke = H.stroke(H.window, H.accent, 1.5, 0.1)
	H.windowScale = H.new("UIScale", { Scale = 1 }, H.window)

	local header = H.new("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 72),
		BackgroundColor3 = Color3.fromRGB(11, 11, 16),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, H.window)
	local headerLine = H.new("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = H.colors.line,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, header)

	H.dot(header, 20, Color3.fromRGB(255, 95, 87), function()
		H.closeMenu()
	end)
	H.dot(header, 42, Color3.fromRGB(254, 188, 46), function()
		H.notify("Ln HUB V1.23", H.accent)
	end)
	H.dot(header, 64, Color3.fromRGB(40, 200, 64), function()
		H.notify("Tudo pronto. Bora farmar!", H.colors.green)
	end)

	local logo = H.new("Frame", {
		Position = UDim2.new(0, 98, 0, 10),
		Size = UDim2.new(0, 52, 0, 52),
		BackgroundColor3 = Color3.fromRGB(26, 16, 38),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, header)
	H.corner(logo, 13)
	H.logoStroke = H.stroke(logo, H.accent, 1.6, 0.1)
	H.trackStatic(H.logoStroke, "Color")
	local logoText = H.new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "L",
		TextColor3 = H.accent,
		TextSize = 36,
		Font = Enum.Font.GothamBlack,
		ZIndex = 4,
	}, logo)
	local grad = H.new("UIGradient", { Rotation = 90 }, logoText)
	pcall(function()
		grad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), H.accent)
	end)
	H.trackStatic(logoText, "TextColor3")

	H.new("TextLabel", {
		Position = UDim2.new(0, 160, 0, 14),
		Size = UDim2.new(0, 180, 0, 22),
		BackgroundTransparency = 1,
		Text = "Ln HUB",
		TextColor3 = H.colors.text,
		TextSize = 20,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	}, header)
	H.new("TextLabel", {
		Position = UDim2.new(0, 161, 0, 36),
		Size = UDim2.new(0, 150, 0, 16),
		BackgroundTransparency = 1,
		Text = "Vox Seas",
		TextColor3 = H.colors.muted,
		TextSize = 12,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	}, header)

	H.badge = H.new("Frame", {
		Position = UDim2.new(0, 310, 0, 20),
		Size = UDim2.new(0, 70, 0, 28),
		BackgroundColor3 = H.accent,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, header)
	H.corner(H.badge, 14)
	H.trackStatic(H.badge, "BackgroundColor3")
	H.new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "V1.23",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		ZIndex = 4,
	}, H.badge)

	H.sidebar = H.new("Frame", {
		Name = "Sidebar",
		Position = UDim2.new(0, 0, 0, 72),
		Size = UDim2.new(0, 220, 1, -72),
		BackgroundColor3 = Color3.fromRGB(10, 10, 15),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, H.window)
	H.new("Frame", {
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = H.colors.line,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, H.sidebar)

	local searchFrame = H.new("Frame", {
		Position = UDim2.new(0, 12, 0, 12),
		Size = UDim2.new(0, 196, 0, 40),
		BackgroundColor3 = Color3.fromRGB(23, 23, 29),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, H.sidebar)
	H.corner(searchFrame, 11)
	H.stroke(searchFrame, H.colors.line, 1, 0.3)
	local searchIcon = H.new("TextLabel", {
		Position = UDim2.new(0, 10, 0, 8),
		Size = UDim2.new(0, 22, 0, 24),
		BackgroundTransparency = 1,
		Text = "⌕",
		TextColor3 = H.accent,
		TextSize = 22,
		Font = Enum.Font.Gotham,
		ZIndex = 4,
	}, searchFrame)
	H.trackStatic(searchIcon, "TextColor3")
	H.searchBox = H.new("TextBox", {
		Position = UDim2.new(0, 36, 0, 0),
		Size = UDim2.new(1, -44, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = H.t("search"),
		PlaceholderColor3 = Color3.fromRGB(110, 106, 122),
		TextColor3 = H.colors.text,
		TextSize = 14,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 4,
	}, searchFrame)
	pcall(function()
		H.searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			H.filterSidebar(H.searchBox.Text)
		end)
	end)

	H.sidebarList = H.new("ScrollingFrame", {
		Name = "Tabs",
		Position = UDim2.new(0, 8, 0, 64),
		Size = UDim2.new(0, 204, 1, -72),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = H.accent,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ZIndex = 2,
	}, H.sidebar)

	H.content = H.new("ScrollingFrame", {
		Name = "Content",
		Position = UDim2.new(0, 234, 0, 84),
		Size = UDim2.new(1, -248, 1, -96),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = H.accent,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ZIndex = 2,
	}, H.window)

	H.buildSidebar()
	H.renderTab("autoFarm")
end

function H.buildHUD()
	H.botLabel = H.new("TextLabel", {
		Name = "BotStatus",
		Position = UDim2.new(0, 16, 0, 54),
		Size = UDim2.new(0, 220, 0, 22),
		BackgroundTransparency = 1,
		Text = H.t("paused"),
		TextColor3 = H.colors.red,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, H.gui)

	H.statusPill = H.new("Frame", {
		Name = "StatusPill",
		Position = UDim2.new(0, 16, 0, 80),
		Size = UDim2.new(0, 232, 0, 28),
		BackgroundColor3 = Color3.fromRGB(18, 14, 27),
		BorderSizePixel = 0,
		ZIndex = 5,
	}, H.gui)
	H.corner(H.statusPill, 14)
	H.statusPillStroke = H.stroke(H.statusPill, H.accent, 1, 0.25)
	H.trackStatic(H.statusPillStroke, "Color")
	H.pillText = H.new("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1,
		Text = "Ln HUB | 68 FPS | 12 ms",
		TextColor3 = H.colors.text,
		TextSize = 12,
		Font = Enum.Font.GothamMedium,
		ZIndex = 6,
	}, H.statusPill)

	H.continueBtn = H.new("TextButton", {
		Name = "Continue",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 1, -78),
		Size = UDim2.new(0, 220, 0, 54),
		BackgroundColor3 = H.accent,
		BorderSizePixel = 0,
		Text = "▶  " .. H.t("cont"),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Visible = true,
		ZIndex = 5,
	}, H.gui)
	H.corner(H.continueBtn, 27)
	H.stroke(H.continueBtn, Color3.fromRGB(255, 255, 255), 1, 0.7)
	H.trackStatic(H.continueBtn, "BackgroundColor3")
	H.continueBtn.MouseButton1Click:Connect(function()
		H.resume()
	end)

	H.skull = H.new("TextButton", {
		Name = "Skull",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.new(0, 62, 0, 62),
		BackgroundColor3 = Color3.fromRGB(18, 14, 27),
		BorderSizePixel = 0,
		Text = "☠",
		TextColor3 = H.accent,
		TextSize = 30,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		ZIndex = 6,
	}, H.gui)
	H.corner(H.skull, 31)
	H.skullStroke = H.stroke(H.skull, H.accent, 1.4, 0.1)
	H.trackStatic(H.skull, "TextColor3")
	H.trackStatic(H.skullStroke, "Color")
	H.skull.MouseButton1Click:Connect(function()
		H.toggleMenu()
	end)

	H.toast = H.new("Frame", {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.new(0, 380, 0, 36),
		BackgroundColor3 = Color3.fromRGB(18, 14, 27),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 200,
	}, H.gui)
	H.corner(H.toast, 10)
	H.stroke(H.toast, H.accent, 1, 0.2)
	H.toastText = H.new("TextLabel", {
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.new(0, 10, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = H.colors.text,
		TextSize = 13,
		Font = Enum.Font.GothamMedium,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 201,
	}, H.toast)
end

function H.updateScale()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local mult = tonumber(H.values.uiScale) or 1
	if mult < 0.5 then
		mult = 0.5
	elseif mult > 1.6 then
		mult = 1.6
	end
	local s = math.min((vp.X - 18) / 900, (vp.Y - 18) / 720, 1.4)
	s = math.max(s, 0.4) * mult
	if H.windowScale then
		H.windowScale.Scale = s
	end
end

function H.updateHud()
	if not H.botLabel then
		return
	end
	H.botLabel.Text = H.running and H.t("running") or H.t("paused")
	H.botLabel.TextColor3 = H.running and H.colors.green or H.colors.red
	if H.continueBtn then
		H.continueBtn.Visible = not H.running
		H.continueBtn.Text = "▶  " .. H.t("cont")
	end
	if H.statusPill then
		H.statusPill.Visible = not H.flags.hideHud
	end
	if H.botLabel then
		H.botLabel.Visible = not H.flags.hideHud
	end
	if H.continueBtn and H.flags.hideHud then
		H.continueBtn.Visible = false
	end
end

function H.showMenu(open)
	H.menuOpen = open and true or false
	if H.window then
		H.window.Visible = H.menuOpen
	end
end

function H.pause()
	H.running = false
	H.showMenu(true)
	H.updateHud()
end

function H.resume()
	H.running = true
	H.showMenu(false)
	H.updateHud()
	H.notify("Bot ligado. Bom farm!", H.colors.green)
end

function H.closeMenu()
	H.running = false
	H.showMenu(false)
	H.updateHud()
end

function H.toggleMenu()
	if H.window and H.window.Visible then
		H.closeMenu()
	else
		if H.flags.pauseOnOpen then
			H.pause()
		else
			H.showMenu(true)
			H.updateHud()
		end
	end
end

function H.updateStatusLinks()
	for _, link in ipairs(H.statusLinks) do
		pcall(function()
			link.label.Text = H.getStatus(link.id)
		end)
	end
end

function H.rowHeight(row)
	if row.type == "label" then
		local lines = 1 + math.floor(#(row.desc or "") / 44)
		return 26 + lines * 16 + 8
	elseif row.type == "colors" then
		return 84
	elseif row.type == "worldmap" then
		return 232
	elseif row.type == "toggle" then
		local lines = row.desc and (1 + math.floor(#row.desc / 34)) or 1
		return 24 + lines * 16 + (row.desc and 14 or 6)
	elseif row.type == "button" then
		return row.desc and 60 or 50
	elseif row.type == "status" then
		return 62
	else
		return 58
	end
end

function H.sectionHeight(section, key)
	if H.collapsed[key] then
		return 44
	end
	local h = 44 + 4
	for _, row in ipairs(section.rows) do
		h = h + H.rowHeight(row)
	end
	return h
end

function H.filterSidebar(text)
	local q = string.lower(tostring(text or ""))
	if not H.sidebarButtons then
		return
	end
	for id, item in pairs(H.sidebarButtons) do
		local name = string.lower(H.catName(id) .. " " .. (H.tabs[id] and H.tabs[id].name or ""))
		item.btn.Visible = (q == "" or string.find(name, q, 1, true) ~= nil)
	end
end

function H.updateSidebarSelection()
	if not H.sidebarButtons then
		return
	end
	for id, item in pairs(H.sidebarButtons) do
		local selected = (id == H.currentTab)
		pcall(function()
			item.btn.BackgroundTransparency = selected and 0 or 1
			item.bar.Visible = selected
			item.icon.TextColor3 = selected and H.accent or Color3.fromRGB(150, 130, 180)
			item.label.TextColor3 = selected and H.colors.text or H.colors.muted
		end)
	end
end

function H.buildSidebar()
	if not H.sidebarList then
		return
	end
	for _, ch in ipairs(H.sidebarList:GetChildren()) do
		ch:Destroy()
	end
	H.sidebarButtons = {}
	local y = 0
	for _, id in ipairs(H.tabOrder) do
		local tab = H.tabs[id]
		local btn = H.new("TextButton", {
			Position = UDim2.new(0, 0, 0, y),
			Size = UDim2.new(1, -4, 0, 42),
			BackgroundColor3 = Color3.fromRGB(28, 24, 38),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 2,
		}, H.sidebarList)
		H.corner(btn, 10)
		local bar = H.new("Frame", {
			Position = UDim2.new(0, 0, 0.5, -10),
			Size = UDim2.new(0, 3, 0, 20),
			BackgroundColor3 = H.accent,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 3,
		}, btn)
		H.corner(bar, 2)
		local icon = H.new("TextLabel", {
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(0, 24, 1, 0),
			BackgroundTransparency = 1,
			Text = tab.icon,
			TextColor3 = Color3.fromRGB(150, 130, 180),
			TextSize = 16,
			Font = Enum.Font.GothamBold,
			ZIndex = 3,
		}, btn)
		local label = H.new("TextLabel", {
			Position = UDim2.new(0, 42, 0, 0),
			Size = UDim2.new(1, -48, 1, 0),
			BackgroundTransparency = 1,
			Text = H.catName(id),
			TextColor3 = H.colors.muted,
			TextSize = 14,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
		}, btn)
		btn.MouseButton1Click:Connect(function()
			H.selectTab(id)
		end)
		H.sidebarButtons[id] = { btn = btn, bar = bar, icon = icon, label = label }
		y = y + 44
	end
	H.sidebarList.CanvasSize = UDim2.new(0, 0, 0, y + 8)
	H.updateSidebarSelection()
end

function H.selectTab(id)
	if H.dropdown then
		H.dropdown:Destroy()
		H.dropdown = nil
	end
	H.renderTab(id)
end

function H.openDropdown(anchor, options, current, callback)
	if H.dropdown then
		H.dropdown:Destroy()
		H.dropdown = nil
	end
	if not H.window or not anchor then
		return
	end
	local overlay = H.new("TextButton", {
		Name = "DropdownOverlay",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 80,
	}, H.window)
	H.dropdown = overlay
	local x, y, w = 420, 220, 180
	pcall(function()
		local sc = (H.windowScale and H.windowScale.Scale) or 1
		if sc <= 0 then
			sc = 1
		end
		x = (anchor.AbsolutePosition.X - H.window.AbsolutePosition.X) / sc
		y = (anchor.AbsolutePosition.Y - H.window.AbsolutePosition.Y + anchor.AbsoluteSize.Y + 4) / sc
		w = math.max(anchor.AbsoluteSize.X / sc, 168)
	end)
	if x + w > 884 then
		x = 884 - w
	end
	if x < 8 then
		x = 8
	end
	local listH = math.min(#options * 36 + 8, 252)
	if y + listH > 708 then
		y = math.max(8, y - listH - 38)
	end
	local pop = H.new("Frame", {
		Position = UDim2.new(0, x, 0, y),
		Size = UDim2.new(0, w, 0, listH),
		BackgroundColor3 = Color3.fromRGB(32, 30, 42),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 82,
	}, overlay)
	H.corner(pop, 10)
	H.stroke(pop, H.accent, 1, 0.2)
	local scroll = H.new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = H.accent,
		CanvasSize = UDim2.new(0, 0, 0, #options * 36 + 4),
		ZIndex = 83,
	}, pop)
	for i, opt in ipairs(options) do
		local optText = tostring(opt)
		local ob = H.new("TextButton", {
			Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 36),
			Size = UDim2.new(1, -8, 0, 32),
			BackgroundColor3 = (optText == tostring(current)) and Color3.fromRGB(48, 38, 64) or Color3.fromRGB(32, 30, 42),
			BackgroundTransparency = (optText == tostring(current)) and 0 or 1,
			Text = "",
			TextColor3 = (optText == tostring(current)) and H.accent or H.colors.text,
			TextSize = 13,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
			ZIndex = 84,
		}, scroll)
		H.corner(ob, 7)
		ob.TextXAlignment = Enum.TextXAlignment.Left
		H.new("TextLabel", {
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(1, -14, 1, 0),
			BackgroundTransparency = 1,
			Text = optText,
			TextColor3 = (optText == tostring(current)) and H.accent or H.colors.text,
			TextSize = 13,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 85,
		}, ob)
		ob.MouseButton1Click:Connect(function()
			overlay:Destroy()
			H.dropdown = nil
			if callback then
				callback(optText)
			end
		end)
	end
	overlay.MouseButton1Click:Connect(function()
		overlay:Destroy()
		H.dropdown = nil
	end)
end

function H.buildRow(parent, row, y, width)
	local h = H.rowHeight(row)
	local holder = H.new("Frame", {
		Position = UDim2.new(0, 0, 0, y),
		Size = UDim2.new(1, 0, 0, h),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, parent)

	if row.type == "toggle" then
		H.new("TextLabel", {
			Position = UDim2.new(0, 14, 0, 10),
			Size = UDim2.new(1, -86, 0, 18),
			BackgroundTransparency = 1,
			Text = row.label,
			TextColor3 = H.colors.text,
			TextSize = 14,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
		}, holder)
		if row.desc then
			H.new("TextLabel", {
				Position = UDim2.new(0, 14, 0, 30),
				Size = UDim2.new(1, -86, 0, h - 34),
				BackgroundTransparency = 1,
				Text = row.desc,
				TextColor3 = H.colors.muted,
				TextSize = 11,
				Font = Enum.Font.Gotham,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true,
				ZIndex = 4,
			}, holder)
		end
		local on = H.flags[row.id] and true or false
		local sw = H.new("TextButton", {
			Position = UDim2.new(1, -60, 0, math.floor((h - 26) / 2)),
			Size = UDim2.new(0, 46, 0, 26),
			BackgroundColor3 = on and H.accent or H.colors.off,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 4,
		}, holder)
		H.corner(sw, 13)
		local flag = H.new("StringValue", { Name = "Flag", Value = row.id }, sw)
		local knob = H.new("Frame", {
			Position = UDim2.new(0, on and 22 or 2, 0, 3),
			Size = UDim2.new(0, 20, 0, 20),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			ZIndex = 5,
		}, sw)
		H.corner(knob, 10)
		table.insert(H.switchFills, sw)
		sw.MouseButton1Click:Connect(function()
			local value = not H.flags[row.id]
			H.flags[row.id] = value
			sw.BackgroundColor3 = value and H.accent or H.colors.off
			knob.Position = UDim2.new(0, value and 22 or 2, 0, 3)
			if H.flags.autoSave then
				H.saveConfig()
			end
			if H.onFlagChanged then
				H.onFlagChanged(row.id, value)
			end
		end)
	elseif row.type == "dropdown" then
		H.new("TextLabel", {
			Position = UDim2.new(0, 14, 0, math.floor((h - 18) / 2)),
			Size = UDim2.new(1, -182, 0, 18),
			BackgroundTransparency = 1,
			Text = row.label,
			TextColor3 = H.colors.text,
			TextSize = 14,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
		}, holder)
		local btn = H.new("TextButton", {
			Position = UDim2.new(1, -164, 0, math.floor((h - 34) / 2)),
			Size = UDim2.new(0, 150, 0, 34),
			BackgroundColor3 = Color3.fromRGB(35, 33, 44),
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 4,
		}, holder)
		H.corner(btn, 8)
		local value = H.values[row.id] or row.default or "--"
		local valueLabel = H.new("TextLabel", {
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(1, -32, 1, 0),
			BackgroundTransparency = 1,
			Text = tostring(value),
			TextColor3 = H.colors.text,
			TextSize = 12,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		}, btn)
		local chev = H.new("TextLabel", {
			Position = UDim2.new(1, -26, 0, 0),
			Size = UDim2.new(0, 18, 1, 0),
			BackgroundTransparency = 1,
			Text = "⌄",
			TextColor3 = H.accent,
			TextSize = 16,
			Font = Enum.Font.GothamBold,
			ZIndex = 5,
		}, btn)
		H.trackAccent(chev, "TextColor3")
		btn.MouseButton1Click:Connect(function()
			local opts = H.getOptions(row)
			H.openDropdown(btn, opts, valueLabel.Text, function(opt)
				H.values[row.id] = opt
				valueLabel.Text = opt
				if H.flags.autoSave then
					H.saveConfig()
				end
				if H.onValueChanged then
					H.onValueChanged(row.id, opt)
				end
			end)
		end)
	elseif row.type == "text" then
		H.new("TextLabel", {
			Position = UDim2.new(0, 14, 0, math.floor((h - 18) / 2)),
			Size = UDim2.new(1, -182, 0, 18),
			BackgroundTransparency = 1,
			Text = row.label,
			TextColor3 = H.colors.text,
			TextSize = 14,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
		}, holder)
		local box = H.new("TextBox", {
			Position = UDim2.new(1, -164, 0, math.floor((h - 34) / 2)),
			Size = UDim2.new(0, 150, 0, 34),
			BackgroundColor3 = Color3.fromRGB(35, 33, 44),
			BorderSizePixel = 0,
			Text = tostring(H.values[row.id] or ""),
			PlaceholderText = row.placeholder or "Digite",
			PlaceholderColor3 = Color3.fromRGB(110, 106, 122),
			TextColor3 = H.colors.text,
			TextSize = 12,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 4,
		}, holder)
		H.corner(box, 8)
		pcall(function()
			box.FocusLost:Connect(function()
				H.values[row.id] = box.Text
				if H.flags.autoSave then
					H.saveConfig()
				end
				if H.onValueChanged then
					H.onValueChanged(row.id, box.Text)
				end
			end)
		end)
	elseif row.type == "status" then
		H.new("TextLabel", {
			Position = UDim2.new(0, 14, 0, 10),
			Size = UDim2.new(1, -28, 0, 18),
			BackgroundTransparency = 1,
			Text = row.label,
			TextColor3 = H.colors.text,
			TextSize = 14,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		}, holder)
		local val = H.new("TextLabel", {
			Position = UDim2.new(0, 14, 0, 30),
			Size = UDim2.new(1, -28, 0, h - 34),
			BackgroundTransparency = 1,
			Text = H.getStatus(row.id),
			TextColor3 = H.colors.muted,
			TextSize = 11,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			ZIndex = 4,
		}, holder)
		table.insert(H.statusLinks, { label = val, id = row.id })
	elseif row.type == "button" then
		local btn = H.new("TextButton", {
			Position = UDim2.new(0, 14, 0, 6),
			Size = UDim2.new(1, -28, 0, h - 12),
			BackgroundColor3 = Color3.fromRGB(33, 31, 42),
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 4,
		}, holder)
		H.corner(btn, 8)
		H.new("TextLabel", {
			Position = UDim2.new(0, 12, 0, row.desc and 8 or 0),
			Size = UDim2.new(1, -40, 0, row.desc and 18 or (h - 12)),
			BackgroundTransparency = 1,
			Text = row.label,
			TextColor3 = H.colors.text,
			TextSize = 13,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
		}, btn)
		if row.desc then
			H.new("TextLabel", {
				Position = UDim2.new(0, 12, 0, 26),
				Size = UDim2.new(1, -40, 0, 16),
				BackgroundTransparency = 1,
				Text = row.desc,
				TextColor3 = H.colors.muted,
				TextSize = 10,
				Font = Enum.Font.Gotham,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			}, btn)
		end
		local arrow = H.new("TextLabel", {
			Position = UDim2.new(1, -26, 0, 0),
			Size = UDim2.new(0, 18, 1, 0),
			BackgroundTransparency = 1,
			Text = "›",
			TextColor3 = H.accent,
			TextSize = 18,
			Font = Enum.Font.GothamBold,
			ZIndex = 5,
		}, btn)
		H.trackAccent(arrow, "TextColor3")
		btn.MouseButton1Click:Connect(function()
			if row.onClick then
				row.onClick()
			end
		end)
	elseif row.type == "worldmap" then
		local canvasW = width - 28
		local canvasH = 190
		local canvas = H.new("TextButton", {
			Position = UDim2.new(0, 14, 0, 6),
			Size = UDim2.new(0, canvasW, 0, canvasH),
			BackgroundColor3 = Color3.fromRGB(10, 38, 64),
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 4,
		}, holder)
		H.corner(canvas, 10)
		H.stroke(canvas, H.colors.line, 1, 0.15)
		for i = 1, 5 do
			H.new("Frame", {
				Position = UDim2.new(i / 6, 0, 0, 0),
				Size = UDim2.new(0, 1, 1, 0),
				BackgroundColor3 = Color3.fromRGB(34, 76, 112),
				BackgroundTransparency = 0.6,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, canvas)
		end
		for i = 1, 3 do
			H.new("Frame", {
				Position = UDim2.new(0, 0, i / 4, 0),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = Color3.fromRGB(34, 76, 112),
				BackgroundTransparency = 0.6,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, canvas)
		end
		H.new("TextLabel", {
			Position = UDim2.new(0, 10, 0, 5),
			Size = UDim2.new(0, 140, 0, 14),
			BackgroundTransparency = 1,
			Text = "MAPA DO MUNDO",
			TextColor3 = H.colors.muted,
			TextSize = 10,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
		}, canvas)
		H.new("TextLabel", {
			Position = UDim2.new(1, -26, 0, 5),
			Size = UDim2.new(0, 16, 0, 14),
			BackgroundTransparency = 1,
			Text = "N",
			TextColor3 = H.colors.muted,
			TextSize = 10,
			Font = Enum.Font.GothamBold,
			ZIndex = 6,
		}, canvas)
		for _, point in ipairs(H.worldMapPoints or {}) do
			local px = math.floor(point.x * (canvasW - 18)) + 9
			local py = math.floor(point.y * (canvasH - 24)) + 18
			local selected = (H.selectedMapIsland == point.name)
			local dot = H.new("TextButton", {
				Position = UDim2.new(0, px - 5, 0, py - 5),
				Size = UDim2.new(0, 10, 0, 10),
				BackgroundColor3 = selected and H.accent or Color3.fromRGB(232, 202, 140),
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 7,
			}, canvas)
			H.corner(dot, 5)
			if selected then
				H.stroke(dot, Color3.fromRGB(255, 255, 255), 2, 0)
			end
			local label = H.new("TextLabel", {
				Position = UDim2.new(0, px + (point.lx or -20), 0, py + (point.ly or 10)),
				Size = UDim2.new(0, #point.name * 5 + 10, 0, 12),
				BackgroundTransparency = 1,
				Text = point.name,
				TextColor3 = selected and H.accent or H.colors.muted,
				TextSize = 9,
				Font = Enum.Font.GothamMedium,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 6,
			}, canvas)
			dot.MouseButton1Click:Connect(function()
				H.selectMapIsland(point.name, true)
				label.TextColor3 = H.accent
			end)
		end
		H.new("TextLabel", {
			Position = UDim2.new(0, 14, 0, 200),
			Size = UDim2.new(1, -28, 0, 16),
			BackgroundTransparency = 1,
			Text = "Toque numa ilha para selecionar e teleportar.",
			TextColor3 = H.colors.muted,
			TextSize = 10,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		}, holder)
	elseif row.type == "label" then
		H.new("TextLabel", {
			Position = UDim2.new(0, 14, 0, 10),
			Size = UDim2.new(1, -28, 0, 18),
			BackgroundTransparency = 1,
			Text = row.label,
			TextColor3 = H.colors.text,
			TextSize = 13,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		}, holder)
		if row.desc then
			H.new("TextLabel", {
				Position = UDim2.new(0, 14, 0, 28),
				Size = UDim2.new(1, -28, 0, h - 32),
				BackgroundTransparency = 1,
				Text = row.desc,
				TextColor3 = H.colors.muted,
				TextSize = 11,
				Font = Enum.Font.Gotham,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true,
				ZIndex = 4,
			}, holder)
		end
	elseif row.type == "colors" then
		H.new("TextLabel", {
			Position = UDim2.new(0, 14, 0, 10),
			Size = UDim2.new(1, -28, 0, 18),
			BackgroundTransparency = 1,
			Text = row.label,
			TextColor3 = H.colors.text,
			TextSize = 13,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		}, holder)
		local colors = {
			{ "Roxo", Color3.fromRGB(168, 85, 247) },
			{ "Azul", Color3.fromRGB(59, 130, 246) },
			{ "Rosa", Color3.fromRGB(236, 72, 153) },
			{ "Vermelho", Color3.fromRGB(239, 68, 68) },
			{ "Verde", Color3.fromRGB(34, 197, 94) },
			{ "Laranja", Color3.fromRGB(249, 115, 22) },
			{ "Ciano", Color3.fromRGB(34, 211, 238) },
		}
		for i, entry in ipairs(colors) do
			local sw = H.new("TextButton", {
				Position = UDim2.new(0, 14 + (i - 1) * 38, 0, 38),
				Size = UDim2.new(0, 30, 0, 30),
				BackgroundColor3 = entry[2],
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 4,
			}, holder)
			H.corner(sw, 15)
			if entry[1] == H.themeName then
				H.stroke(sw, Color3.fromRGB(255, 255, 255), 2, 0)
			else
				H.stroke(sw, H.colors.line, 1, 0.2)
			end
			sw.MouseButton1Click:Connect(function()
				H.applyTheme(entry[2], entry[1])
				H.setStatus("themeStatus", entry[1])
				H.notify("Tema: " .. entry[1], entry[2])
				H.renderTab("theme")
			end)
		end
	end
	return holder
end

function H.buildSection(section, key, width, height, parent)
	local frame = H.new("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = H.colors.card,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
	}, parent)
	H.corner(frame, 12)
	H.stroke(frame, H.colors.line, 1, 0.45)

	local head = H.new("TextButton", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
	}, frame)
	local icon = H.new("TextLabel", {
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(0, 20, 1, 0),
		BackgroundTransparency = 1,
		Text = section.icon or "•",
		TextColor3 = H.accent,
		TextSize = 15,
		Font = Enum.Font.GothamBold,
		ZIndex = 5,
	}, head)
	H.trackAccent(icon, "TextColor3")
	H.new("TextLabel", {
		Position = UDim2.new(0, 40, 0, 0),
		Size = UDim2.new(1, -80, 1, 0),
		BackgroundTransparency = 1,
		Text = section.title,
		TextColor3 = H.colors.text,
		TextSize = 14,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, head)
	local chev = H.new("TextLabel", {
		Position = UDim2.new(1, -32, 0, 0),
		Size = UDim2.new(0, 20, 1, 0),
		BackgroundTransparency = 1,
		Text = H.collapsed[key] and "›" or "⌃",
		TextColor3 = H.accent,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		ZIndex = 5,
	}, head)
	H.trackAccent(chev, "TextColor3")
	head.MouseButton1Click:Connect(function()
		H.collapsed[key] = not H.collapsed[key]
		H.renderTab(H.currentTab)
	end)

	if H.collapsed[key] then
		return frame
	end
	local y = 44
	for i, row in ipairs(section.rows) do
		if i > 1 then
			H.new("Frame", {
				Position = UDim2.new(0, 12, 0, y),
				Size = UDim2.new(1, -24, 0, 1),
				BackgroundColor3 = H.colors.line,
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				ZIndex = 3,
			}, frame)
		end
		H.buildRow(frame, row, y, width)
		y = y + H.rowHeight(row)
	end
	return frame
end

function H.renderTab(id)
	if not H.tabs[id] then
		id = "autoFarm"
	end
	H.currentTab = id
	if not H.content then
		return
	end
	for _, ch in ipairs(H.content:GetChildren()) do
		ch:Destroy()
	end
	H.accentDynamic = {}
	H.switchFills = {}
	H.statusLinks = {}
	local tab = H.tabs[id]
	local colW = 319
	local left = H.new("Frame", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(0, colW, 0, 10),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, H.content)
	local right = H.new("Frame", {
		Position = UDim2.new(0, colW + 14, 0, 0),
		Size = UDim2.new(0, colW, 0, 10),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, H.content)
	local ly, ry = 0, 0
	for i, section in ipairs(tab.sections) do
		local key = id .. ":" .. i
		local h = H.sectionHeight(section, key)
		local useLeft = ly <= ry
		local target = useLeft and left or right
		local frame = H.buildSection(section, key, colW, h, target)
		frame.Position = UDim2.new(0, 0, 0, useLeft and ly or ry)
		if useLeft then
			ly = ly + h + 12
		else
			ry = ry + h + 12
		end
	end
	left.Size = UDim2.new(0, colW, 0, math.max(ly, 10))
	right.Size = UDim2.new(0, colW, 0, math.max(ry, 10))
	H.content.CanvasSize = UDim2.new(0, 0, 0, math.max(ly, ry) + 10)
	H.updateSidebarSelection()
end

function H.setLanguage(lang)
	if not H.i18n[lang] then
		return
	end
	H.lang = lang
	H.searchBox.PlaceholderText = H.t("search")
	H.buildSidebar()
	H.renderTab(H.currentTab)
	H.updateHud()
	H.setStatus("infoUptime", H.uptime())
	H.notify(H.t("lang"), H.accent)
	H.saveConfig()
end

H.buildWindow()
H.buildHUD()
H.updateScale()
H.updateHud()
H.setStatus("infoPlayer", H.player.Name)
H.setStatus("infoServer", tostring(game.JobId or "mobile"))
H.setStatus("themeStatus", H.themeName)

H.cache = { mobs = {}, bosses = {}, fruits = {}, chests = {}, sea = {}, npcs = {}, at = 0 }
H.fps = 68
H.ping = 12
H.startedAt = os.clock()
H.lastSell = 0
H.lastQuest = 0
H.lastFish = 0
H.lastMarket = 0
H.lastCraft = 0
H.lastUpgrade = 0
H.lastStats = 0
H.lastSummon = 0
H.lastKey = 0
H.lastRanked = 0
H.lastReady = 0
H.lastAccept = 0
H.lastStart = 0
H.lastHaki = 0
H.lastMaterial = 0
H.lastHop = 0
H.lastRoom = 0
H.lastSword = 0
H.lastMastery = 0
H.lastFishPoint = 0

function H.dot3(a, b)
	return a.X * b.X + a.Y * b.Y + a.Z * b.Z
end

function H.instPos(inst)
	if not inst then
		return nil
	end
	local ok, pos = pcall(function()
		if inst:IsA("Model") then
			local p = inst.PrimaryPart or inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChildWhichIsA("BasePart")
			return p and p.Position
		elseif inst:IsA("BasePart") then
			return inst.Position
		elseif inst:IsA("Tool") then
			local h = inst:FindFirstChild("Handle")
			return h and h.Position
		end
		return nil
	end)
	return ok and pos or nil
end

function H.modelPart(model)
	if not model then
		return nil
	end
	local ok, part = pcall(function()
		return model.PrimaryPart or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart")
	end)
	return ok and part or nil
end

function H.getLeaderstats()
	local out = { level = 0, money = 0, bounty = 0 }
	local ok = pcall(function()
		local ls = H.player:FindFirstChild("leaderstats")
		if not ls then
			return
		end
		for _, v in ipairs(ls:GetChildren()) do
			local n = string.lower(v.Name)
			if n == "level" or n == "lvl" then
				out.level = tonumber(v.Value) or 0
			elseif n == "money" or n == "cash" or n == "beli" or n == "coins" then
				out.money = tonumber(v.Value) or 0
			elseif n == "bounty" then
				out.bounty = tonumber(v.Value) or 0
			end
		end
	end)
	if not ok then
		return out
	end
	return out
end

function H.isFriend(p)
	if p == H.player then
		return true
	end
	local ok, friends = pcall(function()
		return H.player:IsFriendsWith(p.UserId or 0)
	end)
	if ok and friends then
		return true
	end
	local ok2, sameTeam = pcall(function()
		return p.Team ~= nil and H.player.Team ~= nil and p.Team == H.player.Team
	end)
	return ok2 and sameTeam or false
end

function H.nearestPlayer(range, ignoreFriends)
	local _, root = H.getChar()
	if not root then
		return nil
	end
	local best, bestD = nil, range
	for _, p in ipairs(H.Players:GetPlayers()) do
		if p ~= H.player and p.Character then
			local r = p.Character:FindFirstChild("HumanoidRootPart")
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if r and h and h.Health > 0 then
				if not (ignoreFriends and H.isFriend(p)) then
					local d = H.dist(root.Position, r.Position)
					if d < bestD then
						best, bestD = p, d
					end
				end
			end
		end
	end
	return best
end

function H.playerByName(name)
	for _, p in ipairs(H.Players:GetPlayers()) do
		if p.Name == name then
			return p
		end
	end
	return nil
end

function H.nearestFrom(list, range)
	local _, root = H.getChar()
	if not root then
		return nil
	end
	local best, bestD = nil, range
	for _, inst in ipairs(list or {}) do
		local pos = H.instPos(inst)
		if pos then
			local d = H.dist(root.Position, pos)
			if d < bestD then
				best, bestD = inst, d
			end
		end
	end
	return best
end

function H.farmMobs()
	local chosen = H.values.mob or "Todos"
	if not H.flags.farmChosenMobs or chosen == "--" or chosen == "Todos" then
		return H.cache.mobs
	end
	local out = {}
	local needle = string.lower(chosen)
	for _, model in ipairs(H.cache.mobs) do
		if string.find(string.lower(model.Name), needle, 1, true) then
			table.insert(out, model)
		end
	end
	return out
end

function H.pickBoss()
	local choice = H.values.bossChoice or "--"
	if choice ~= "--" then
		for _, model in ipairs(H.cache.bosses) do
			if string.find(string.lower(model.Name), string.lower(choice), 1, true) then
				return model
			end
		end
	end
	if H.flags.bossPriority and (H.values.bossOrder or "--") ~= "--" then
		local order = H.values.bossOrder
		for _, model in ipairs(H.cache.bosses) do
			if string.find(string.lower(model.Name), string.lower(order), 1, true) then
				return model
			end
		end
	end
	return H.nearestFrom(H.cache.bosses, 700)
end

function H.bestTool()
	local backpack = H.player:FindFirstChild("Backpack")
	if not backpack then
		return nil
	end
	local best, bestScore = nil, 9999
	for _, tool in ipairs(backpack:GetChildren()) do
		if tool:IsA("Tool") then
			local n = string.lower(tool.Name)
			for i, weapon in ipairs(H.weaponList) do
				if string.find(n, string.lower(weapon), 1, true) and i < bestScore then
					best, bestScore = tool, i
				end
			end
		end
	end
	return best
end

function H.serverHop(reason)
	if os.clock() - (H.lastHop or 0) < 45 then
		return
	end
	H.lastHop = os.clock()
	H.notify("Server hop: " .. tostring(reason), H.colors.yellow)
	pcall(function()
		game:GetService("TeleportService"):Teleport(game.PlaceId)
	end)
end

function H.teleportTo(pos)
	if not pos then
		return false
	end
	local _, root = H.getChar()
	if not root then
		return false
	end
	local ok = pcall(function()
		root.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
	end)
	return ok
end

function H.findModelByName(name)
	if not name or name == "--" or name == "" then
		return nil
	end
	local target = string.lower(name)
	local ok, found = pcall(function()
		local direct = workspace:FindFirstChild(name)
		if direct then
			return direct
		end
		for _, obj in ipairs(workspace:GetDescendants()) do
			if (obj:IsA("Model") or obj:IsA("BasePart")) and string.find(string.lower(obj.Name), target, 1, true) then
				return obj
			end
		end
		return nil
	end)
	return ok and found or nil
end

function H.teleportIsland(name)
	local model = H.findModelByName(name)
	local pos = H.instPos(model)
	if pos then
		H.teleportTo(pos)
		H.setStatus("tpStatus", "Teleportado: " .. tostring(name))
		H.notify("Teleportado para " .. tostring(name), H.colors.green)
	else
		H.fire("teleport", name)
		H.setStatus("tpStatus", "Pedido enviado: " .. tostring(name))
		H.notify("Ilha não encontrada. Pedido enviado.", H.colors.yellow)
	end
end

function H.teleportNpc(name)
	local model = H.findModelByName(name)
	local pos = H.instPos(model)
	if pos then
		H.teleportTo(pos)
		H.setStatus("tpStatus", "NPC: " .. tostring(name))
		H.notify("Teleportado ao NPC " .. tostring(name), H.colors.green)
	else
		H.fire("teleport", name)
		H.notify("NPC não encontrado. Pedido enviado.", H.colors.yellow)
	end
end

function H.teleportPlayer(name)
	local p = H.playerByName(name)
	if not p or not p.Character then
		H.notify("Jogador não encontrado.", H.colors.red)
		return
	end
	local r = p.Character:FindFirstChild("HumanoidRootPart")
	if r then
		H.teleportTo(r.Position)
		H.setStatus("tpStatus", "Player: " .. p.Name)
		H.notify("Teleportado ate " .. p.Name, H.colors.green)
	end
end

function H.equipTool(keyword)
	local char = H.player.Character
	local backpack = H.player:FindFirstChild("Backpack")
	if not char then
		return nil
	end
	local function matches(tool)
		if not keyword then
			return true
		end
		return string.find(string.lower(tool.Name), string.lower(keyword), 1, true) ~= nil
	end
	if backpack then
		for _, tool in ipairs(backpack:GetChildren()) do
			if tool:IsA("Tool") and matches(tool) then
				tool.Parent = char
				return tool
			end
		end
	end
	for _, tool in ipairs(char:GetChildren()) do
		if tool:IsA("Tool") and matches(tool) then
			return tool
		end
	end
	return nil
end

function H.equipWeapon(kind)
	local map = {
		["Espada"] = { "sword", "katana", "cutlass", "blade", "rapier", "glaive", "saber" },
		["Arma"] = { "gun", "flintlock", "musket", "slingshot", "cyburst", "rifle" },
		["Fruta"] = { "fruit", "devil" },
		["Estilo de Luta"] = { "combat", "fist", "melee", "boxing" },
	}
	local list = map[kind] or map["Espada"]
	local backpack = H.player:FindFirstChild("Backpack")
	local char = H.player.Character
	if not char then
		return nil
	end
	if backpack then
		for _, tool in ipairs(backpack:GetChildren()) do
			if tool:IsA("Tool") then
				local n = string.lower(tool.Name)
				for _, key in ipairs(list) do
					if string.find(n, key, 1, true) then
						tool.Parent = char
						return tool
					end
				end
			end
		end
	end
	return nil
end

function H.activateTool(keyword)
	local char = H.player.Character
	if not char then
		return false
	end
	local tool = char:FindFirstChildOfClass("Tool")
	if keyword and (not tool or not string.find(string.lower(tool.Name), string.lower(keyword), 1, true)) then
		tool = H.equipTool(keyword)
	end
	if tool then
		local ok = pcall(function()
			tool:Activate()
		end)
		return ok
	end
	return false
end

function H.promptIn(model)
	if not model then
		return false
	end
	local fired = false
	pcall(function()
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				if fireproximityprompt then
					fireproximityprompt(d)
				else
					d:InputHoldBegin()
				end
				fired = true
				break
			end
		end
	end)
	return fired
end

function H.refreshCache()
	local chars = {}
	for _, p in ipairs(H.Players:GetPlayers()) do
		if p.Character then
			chars[p.Character] = true
		end
	end
	local mobs, bosses, fruits, chests, sea, npcs = {}, {}, {}, {}, {}, {}
	local count = 0
	pcall(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			count = count + 1
			if count > 9000 then
				break
			end
			local name = string.lower(obj.Name)
			if obj:IsA("Model") and not chars[obj] then
				local hum = obj:FindFirstChildOfClass("Humanoid")
				if hum then
					local isBoss = false
					for _, b in ipairs(H.bossList) do
						if string.find(name, string.lower(b), 1, true) then
							isBoss = true
							break
						end
					end
					if isBoss then
						table.insert(bosses, obj)
					else
						table.insert(mobs, obj)
					end
				end
				if string.find(name, "fruit", 1, true) or string.find(name, "devil", 1, true) then
					table.insert(fruits, obj)
				end
				if string.find(name, "chest", 1, true) or string.find(name, "bau", 1, true) then
					table.insert(chests, obj)
				end
				if string.find(name, "sea beast", 1, true) or string.find(name, "kraken", 1, true) or string.find(name, "marine", 1, true) or string.find(name, "fort", 1, true) then
					table.insert(sea, obj)
				end
				if string.find(name, "npc", 1, true) or string.find(name, "quest", 1, true) or string.find(name, "merchant", 1, true) or string.find(name, "blacksmith", 1, true) then
					table.insert(npcs, obj)
				end
			elseif obj:IsA("Tool") then
				if string.find(name, "fruit", 1, true) or string.find(name, "devil", 1, true) then
					table.insert(fruits, obj)
				end
			end
		end
	end)
	H.cache = { mobs = mobs, bosses = bosses, fruits = fruits, chests = chests, sea = sea, npcs = npcs, at = os.clock() }
end

function H.refreshCacheIfNeeded()
	if os.clock() - (H.cache.at or 0) > 1 then
		H.refreshCache()
	end
end

function H.clearESP()
	for model, data in pairs(H.espObjects or {}) do
		pcall(function()
			if data.hl then
				data.hl:Destroy()
			end
			if data.gui then
				data.gui:Destroy()
			end
		end)
		H.espObjects[model] = nil
	end
end

function H.espAdd(model, color, label)
	if not model or H.espObjects[model] then
		return false
	end
	local ok = pcall(function()
		local hl = Instance.new("Highlight")
		hl.Name = "LnESP"
		hl.FillColor = color
		hl.OutlineColor = color
		hl.FillTransparency = 0.72
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = model
		local gui = nil
		local part = H.modelPart(model)
		if part and H.flags.espNames then
			local labelText = label or model.Name
			local hum = model:FindFirstChildOfClass("Humanoid")
			if H.flags.espHealth and hum then
				labelText = labelText .. "  [" .. tostring(math.floor(hum.Health)) .. "]"
			end
			gui = Instance.new("BillboardGui")
			gui.Name = "LnESPName"
			gui.Adornee = part
			gui.Size = UDim2.new(0, 160, 0, 30)
			gui.StudsOffset = Vector3.new(0, 3, 0)
			gui.AlwaysOnTop = true
			gui.Parent = part
			local txt = Instance.new("TextLabel")
			txt.Size = UDim2.new(1, 0, 1, 0)
			txt.BackgroundTransparency = 1
			txt.Text = labelText
			txt.TextColor3 = color
			txt.TextSize = 12
			txt.Font = Enum.Font.GothamBold
			txt.TextStrokeTransparency = 0.4
			txt.Parent = gui
		end
		H.espObjects[model] = { hl = hl, gui = gui }
	end)
	return ok
end

function H.refreshESP()
	local any = H.flags.espPlayers or H.flags.espFruits or H.flags.espChests or H.flags.espBosses or H.flags.espSeaBeasts or H.flags.espNpcs
	if not any then
		H.clearESP()
		H.setStatus("espStatus", "Desligado")
		return
	end
	local colors = {
		Roxo = Color3.fromRGB(168, 85, 247),
		Vermelho = Color3.fromRGB(239, 68, 68),
		Verde = Color3.fromRGB(34, 197, 94),
		Azul = Color3.fromRGB(59, 130, 246),
		Amarelo = Color3.fromRGB(250, 204, 21),
	}
	local color = colors[H.values.espColor] or colors.Roxo
	local wanted = {}
	if H.flags.espPlayers then
		for _, p in ipairs(H.Players:GetPlayers()) do
			if p ~= H.player and p.Character then
				wanted[p.Character] = true
				H.espAdd(p.Character, color, p.Name)
			end
		end
	end
	local groups = {
		{ flag = H.flags.espFruits, list = H.cache.fruits },
		{ flag = H.flags.espChests, list = H.cache.chests },
		{ flag = H.flags.espBosses, list = H.cache.bosses },
		{ flag = H.flags.espSeaBeasts, list = H.cache.sea },
		{ flag = H.flags.espNpcs, list = H.cache.npcs },
	}
	for _, group in ipairs(groups) do
		if group.flag then
			for _, model in ipairs(group.list or {}) do
				wanted[model] = true
				H.espAdd(model, color, model.Name)
			end
		end
	end
	for model, data in pairs(H.espObjects) do
		if not wanted[model] or not model.Parent then
			pcall(function()
				if data.hl then
					data.hl:Destroy()
				end
				if data.gui then
					data.gui:Destroy()
				end
			end)
			H.espObjects[model] = nil
		end
	end
	local n = 0
	for _ in pairs(H.espObjects) do
		n = n + 1
	end
	H.setStatus("espStatus", tostring(n) .. " alvo(s)")
end

function H.doCombat()
	local char, root, hum = H.getChar()
	if not char or not root then
		return
	end
	local target, targetChar = nil, nil
	if H.flags.autoAttackPvp or H.flags.aimbot then
		local p = H.nearestPlayer(tonumber(H.values.pvpRange) or 60, H.flags.ignoreFriendsPvp or H.flags.teamCheck)
		if p and p.Character then
			target, targetChar = p, p.Character
		end
	end
	if not target and H.flags.autoAttack then
		targetChar = H.nearestFrom(H.cache.mobs, tonumber(H.values.combatRange) or 45)
	end
	if not targetChar then
		H.setStatus("combatStatus", "Procurando alvo...")
		return
	end
	local troot = targetChar:FindFirstChild("HumanoidRootPart") or H.modelPart(targetChar)
	local thum = targetChar:FindFirstChildOfClass("Humanoid")
	if not troot or (thum and thum.Health <= 0) then
		return
	end
	H.equipWeapon(H.values.combatWeapon)
	local d = H.dist(root.Position, troot.Position)
	if d > 9 and hum and hum.MoveTo then
		pcall(function()
			hum:MoveTo(troot.Position)
		end)
	end
	H.activateTool()
	if H.flags.autoSkillCombat and os.clock() - (H.lastSkill or 0) > 1.2 then
		H.lastSkill = os.clock()
		H.fire("skill", "Z")
	end
	if os.clock() - H.lastHaki > 5 then
		H.lastHaki = os.clock()
		if H.flags.autoHaki then
			H.fire("haki")
		end
		if H.flags.autoBuso then
			H.fire("buso")
		end
		if H.flags.autoObservation then
			H.fire("observation")
		end
	end
	H.setStatus("combatStatus", "Atacando: " .. tostring(targetChar.Name))
end

function H.doFarm()
	local _, root, hum = H.getChar()
	if not root then
		return
	end
	if H.flags.autoFarmPlayer then
		local target
		local mode = H.values.farmPlayerMode or "Bounty"
		if mode == "Especifico" then
			target = H.playerByName(H.values.farmPlayerTarget)
		else
			local best, bestD = nil, 9999
			for _, p in ipairs(H.Players:GetPlayers()) do
				if p ~= H.player and p.Character and not (H.flags.ignoreFriends and H.isFriend(p)) then
					local r = p.Character:FindFirstChild("HumanoidRootPart")
					local h = p.Character:FindFirstChildOfClass("Humanoid")
					local bounty = 0
					pcall(function()
						local ls = p:FindFirstChild("leaderstats")
						local b = ls and ls:FindFirstChild("Bounty")
						bounty = b and tonumber(b.Value) or 0
					end)
					if r and h and h.Health > 0 and bounty >= (tonumber(H.values.minBounty) or 0) then
						local d = H.dist(root.Position, r.Position)
						if d < bestD then
							best, bestD = p, d
						end
					end
				end
			end
			target = best
		end
		if target and target.Character then
			local r = target.Character:FindFirstChild("HumanoidRootPart")
			if r then
				if hum and hum.MoveTo then
					pcall(function()
						hum:MoveTo(r.Position)
					end)
				end
				H.activateTool()
				H.setStatus("farmPlayerStatus", "Perseguindo: " .. target.Name)
				return
			end
		end
		H.setStatus("farmPlayerStatus", "Sem alvo valido")
	end
	if H.flags.autoQuestLevel and os.clock() - H.lastQuest > 6 then
		H.lastQuest = os.clock()
		H.fire("quest", "level")
	end
	if H.flags.autoSecretQuests and os.clock() - H.lastQuest > 9 then
		H.lastQuest = os.clock()
		H.fire("quest", "secret")
	end
	if H.flags.autoMaterial and (H.values.material or "--") ~= "--" and os.clock() - H.lastMaterial > 1.5 then
		H.lastMaterial = os.clock()
		local model = H.findModelByName(H.values.material)
		if model then
			local pos = H.instPos(model)
			if pos and hum and hum.MoveTo then
				pcall(function()
					hum:MoveTo(pos)
				end)
			end
			H.promptIn(model)
			H.setStatus("materialStatus", "Coletando: " .. tostring(H.values.material))
		else
			H.setStatus("materialStatus", "Procurando " .. tostring(H.values.material) .. "...")
		end
	end
	if H.flags.autoFarmFull or H.flags.autoFarmNoStory or H.flags.autoKaitun then
		local mob = H.nearestFrom(H.farmMobs(), 120)
		if mob then
			local pos = H.instPos(mob)
			if pos and hum and hum.MoveTo then
				pcall(function()
					hum:MoveTo(pos)
				end)
			end
			H.activateTool()
			H.setStatus("farmStatus", "Farmando: " .. mob.Name)
		else
			H.setStatus("farmStatus", "Procurando mobs...")
			if H.flags.serverHopFarm then
				H.serverHop("sem mobs")
			end
		end
	end
end

function H.doBoss()
	if not (H.flags.autoBossBoard or H.flags.autoBossRoom) then
		return
	end
	local _, root, hum = H.getChar()
	if not root then
		return
	end
	local boss = H.pickBoss()
	if boss then
		local pos = H.instPos(boss)
		if pos then
			if H.flags.useBoardTp or H.flags.instaMirrorTp then
				H.teleportTo(pos)
			elseif hum and hum.MoveTo then
				pcall(function()
					hum:MoveTo(pos)
				end)
			end
			H.activateTool()
			H.setStatus("bossBoardStatus", "Matando: " .. boss.Name)
		end
	else
		H.setStatus("bossBoardStatus", "Nenhum chefe no mapa")
		if H.flags.hopNoBoss then
			H.serverHop("sem chefe")
		end
	end
	if H.flags.autoGetQuest and os.clock() - H.lastQuest > 8 then
		H.lastQuest = os.clock()
		H.fire("quest", "boss")
	end
	if H.flags.summonMordrek and os.clock() - H.lastSummon > 15 then
		H.lastSummon = os.clock()
		H.fire("summon", "Mordrek")
		H.notify("Invocando Mordrek...", H.accent)
	end
	if H.flags.autoGetKey and os.clock() - H.lastKey > 10 then
		H.lastKey = os.clock()
		H.fire("key")
	end
	if H.flags.autoReady and os.clock() - H.lastReady > 3 then
		H.lastReady = os.clock()
		H.fire("ready")
	end
	if H.flags.acceptInvite and os.clock() - H.lastAccept > 3 then
		H.lastAccept = os.clock()
		H.fire("accept")
	end
	if H.flags.autoStart and os.clock() - H.lastStart > 3 then
		H.lastStart = os.clock()
		H.fire("start")
	end
	H.setStatus("bossRoomStatus", "Sala: " .. tostring(H.values.bossRoomChoice or "--"))
end

function H.doFruit()
	if not H.flags.autoFruitFinder then
		return
	end
	local _, root, hum = H.getChar()
	if not root then
		return
	end
	local fruit = H.nearestFrom(H.cache.fruits, 700)
	if fruit then
		local pos = H.instPos(fruit)
		if pos then
			H.teleportTo(pos)
			H.promptIn(fruit)
			H.fire("pick")
			if H.flags.autoStoreFruit then
				H.fire("store")
			end
			H.setStatus("fruitStatus", "Pegando: " .. fruit.Name)
		end
	else
		H.setStatus("fruitStatus", H.flags.hopNoFruit and "Sem fruta - hop" or "Procurando fruta...")
		if H.flags.hopNoFruit then
			H.serverHop("sem fruta")
		end
	end
end

function H.doChest()
	if not H.flags.autoChest then
		return
	end
	local _, root = H.getChar()
	if not root then
		return
	end
	local chest = H.nearestFrom(H.cache.chests, 400)
	if chest then
		local pos = H.instPos(chest)
		if pos then
			if H.dist(root.Position, pos) > 18 then
				H.teleportTo(pos)
			end
			H.promptIn(chest)
			if H.flags.autoHaggle then
				H.fire("haggle")
			end
			if H.flags.autoSellChest then
				H.fire("sell", "chest")
			end
			H.setStatus("chestStatus", "Abrindo: " .. chest.Name)
		end
	else
		H.setStatus("chestStatus", "Nenhum bau proximo")
	end
end

function H.doSea()
	local sea = H.cache.sea or {}
	if #sea > 0 then
		local _, root = H.getChar()
		local first, firstD = sea[1], 99999
		for _, model in ipairs(sea) do
			local pos = H.instPos(model)
			if pos and root then
				local d = H.dist(root.Position, pos)
				if d < firstD then
					first, firstD = model, d
				end
			end
		end
		H.setStatus("seaBeastStatus", "Ativo: " .. first.Name)
		H.setStatus("marineFortStatus", "Ativo: " .. first.Name)
		if H.flags.notifySeaBeast or H.flags.notifyMarineFort then
			local key = first.Name
			if not H.lastNotify[key] then
				H.lastNotify[key] = true
				H.notify("Evento maritimo: " .. key, H.accent)
			end
		end
		if H.flags.autoSeaBeast or H.flags.autoMarineFort then
			local _, root2, hum = H.getChar()
			local pos = H.instPos(first)
			if root2 and pos then
				if H.flags.autoSeaBeast then
					H.teleportTo(pos)
				elseif hum and hum.MoveTo then
					pcall(function()
						hum:MoveTo(pos)
					end)
				end
				H.activateTool()
			end
		end
		if H.flags.storeEventFruit then
			H.fire("store")
		end
	else
		H.setStatus("seaBeastStatus", "Nenhum Sea Beast")
		H.setStatus("marineFortStatus", "Forte fechado")
		if H.flags.hopMarineFort then
			H.serverHop("sem evento maritimo")
		end
	end
end

function H.fishPointPos()
	local raw = H.values.fishPoint
	if type(raw) ~= "string" or raw == "" then
		return nil
	end
	local x, y, z = string.match(raw, "^([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)$")
	x, y, z = tonumber(x), tonumber(y), tonumber(z)
	if not x or not y or not z then
		return nil
	end
	return Vector3.new(x, y, z)
end

function H.doFishing()
	if not H.flags.autoPesca then
		return
	end
	local char, root = H.getChar()
	if not char or not root then
		return
	end
	if H.flags.pauseNearPlayers then
		local near = H.nearestPlayer(tonumber(H.values.fishSafeDistance) or 40, false)
		if near then
			H.setStatus("fishStatus", "Pausado perto de " .. near.Name)
			return
		end
	end
	local point = H.fishPointPos()
	if point and os.clock() - H.lastFishPoint > 6 then
		H.lastFishPoint = os.clock()
		if H.dist(root.Position, point) > 40 then
			H.teleportTo(point)
			H.setStatus("fishStatus", "Voltando ao ponto de pesca...")
		end
	end
	if H.flags.requipRod then
		H.equipTool("rod")
	end
	if os.clock() - H.lastFish > 2.5 then
		H.lastFish = os.clock()
		H.activateTool()
		H.fire("fish")
		if H.flags.autoMinigame then
			H.fire("minigame")
		end
	end
	H.setStatus("fishStatus", "Pescando em " .. tostring(H.values.fishRegion or "--"))
end

function H.doAutoSell()
	if not H.flags.autoSell then
		return
	end
	if os.clock() - H.lastSell < 10 then
		return
	end
	H.lastSell = os.clock()
	H.fire("sell", H.values.sellRarities, H.values.sellBlacklist)
	H.setStatus("sellStatus", "Vendendo itens...")
end

function H.doMisc()
	if H.flags.autoEquipBest then
		local char = H.player.Character
		if char then
			local best = H.bestTool()
			local equipped = char:FindFirstChildOfClass("Tool")
			if best and (not equipped or best.Name ~= equipped.Name) then
				best.Parent = char
				H.setStatus("equipStatus", "Equipado: " .. best.Name)
			elseif equipped then
				H.setStatus("equipStatus", "Equipado: " .. equipped.Name)
			else
				H.setStatus("equipStatus", "Nenhuma arma encontrada")
			end
		end
	end
	if H.flags.bankWhenFull then
		local backpack = H.player:FindFirstChild("Backpack")
		if backpack and #backpack:GetChildren() > 80 then
			H.fire("bank", H.values.bankWhat)
			H.setStatus("bankStatus", "Guardando: " .. tostring(H.values.bankWhat))
		end
	end
end

function H.doKaitun()
	if not H.flags.autoKaitun then
		return
	end
	if H.flags.autoStats and os.clock() - H.lastStats > 5 then
		H.lastStats = os.clock()
		H.fire("stat", H.values.statFocus, tonumber(H.values.statAmount) or 1)
	end
	H.setStatus("kaitunStatus", "Kaitun ativo")
end

function H.doMarket()
	if not H.flags.autoMarket then
		return
	end
	if os.clock() - H.lastMarket < 10 then
		return
	end
	H.lastMarket = os.clock()
	H.fire("market", H.values.marketItem, tonumber(H.values.marketMin) or 0, tonumber(H.values.marketMax) or 0)
	H.setStatus("marketStatus", "Monitorando mercado...")
end

function H.doRanked()
	if not (H.flags.autoRanked or H.flags.autoQueue) then
		return
	end
	if os.clock() - H.lastRanked < 8 then
		return
	end
	H.lastRanked = os.clock()
	H.fire("ranked", H.values.rankedMode)
	H.fire("queue", H.values.rankedMode)
	if H.flags.autoReadyRanked then
		H.fire("ready")
	end
	H.setStatus("rankedStatus", "Na fila: " .. tostring(H.values.rankedMode))
end

function H.doCraft()
	if H.flags.autoCraft and #H.craftQueue > 0 then
		if os.clock() - H.lastCraft > 3 then
			H.lastCraft = os.clock()
			local item = table.remove(H.craftQueue, 1)
			if item then
				H.fire("craft", item.item, item.qty)
				H.setStatus("craftStatus", "Craftando: " .. item.item)
			end
		end
	end
	if H.flags.autoUpgrade and os.clock() - H.lastUpgrade > 8 then
		H.lastUpgrade = os.clock()
		H.fire("upgrade", H.values.upgradePriority)
		H.setStatus("upgradeStatus", "Upgrade: " .. tostring(H.values.upgradePriority))
	end
end

function H.doFollow()
	local name = H.values.playerTarget
	if H.flags.followPlayer and name and name ~= "--" then
		local p = H.playerByName(name)
		if p and p.Character then
			local r = p.Character:FindFirstChild("HumanoidRootPart")
			local _, root, hum = H.getChar()
			if r and root and hum and hum.MoveTo and H.dist(root.Position, r.Position) > 8 then
				pcall(function()
					hum:MoveTo(r.Position)
				end)
			end
		end
	end
	if H.flags.spectatePlayer and name and name ~= "--" then
		local p = H.playerByName(name)
		local cam = workspace.CurrentCamera
		if p and p.Character and cam then
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if h then
				cam.CameraSubject = h
			end
		end
	end
end

function H.doSwordMastery()
	if H.flags.autoSword and os.clock() - H.lastSword > 2 then
		H.lastSword = os.clock()
		local choice = H.values.swordChoice or "--"
		local tool
		if choice ~= "--" then
			tool = H.equipTool(choice)
		end
		if not tool then
			tool = H.equipWeapon("Espada")
		end
		if tool then
			H.activateTool()
			H.setStatus("swordStatus", "Usando: " .. tool.Name)
		else
			H.setStatus("swordStatus", "Nenhuma espada no inventario")
		end
	end
	if H.flags.autoMastery and os.clock() - H.lastMastery > 3 then
		H.lastMastery = os.clock()
		local choice = H.values.masteryWeapon or "--"
		local tool
		if choice ~= "--" then
			tool = H.equipTool(choice)
		else
			tool = H.bestTool()
			if tool and H.player.Character then
				tool.Parent = H.player.Character
			end
		end
		if tool then
			H.activateTool()
			H.setStatus("masteryStatus", "Treinando: " .. tool.Name .. " (meta " .. tostring(H.values.masteryGoal or "300") .. ")")
		else
			H.setStatus("masteryStatus", "Nenhuma arma para treinar")
		end
	end
end

function H.tickFeatures()
	if H.doStory and H.doStory() then
		H.refreshESP()
		return
	end
	H.doCombat()
	H.doFarm()
	H.doBoss()
	H.doFruit()
	H.doChest()
	H.doSea()
	H.doFishing()
	H.doAutoSell()
	H.doMisc()
	H.doKaitun()
	H.doMarket()
	H.doRanked()
	H.doCraft()
	H.doFollow()
	H.doSwordMastery()
	H.refreshESP()
end

function H.updatePill()
	if not H.pillText then
		return
	end
	local ping = H.ping or 12
	H.pillText.Text = string.format("Ln HUB | %d FPS | %d ms", math.floor(H.fps or 68), math.floor(ping))
end

function H.onFlagChanged(id, value)
	if id == "hideHud" then
		H.updateHud()
	elseif id == "autoSave" and value then
		H.saveConfig()
	elseif id == "aimbot" then
		H.notify(value and "Aimbot ligado." or "Aimbot desligado.", value and H.colors.green or H.colors.red)
	elseif id == "darkBg" and H.window then
		H.window.BackgroundColor3 = value and H.colors.bg or Color3.fromRGB(30, 26, 40)
	elseif id == "glow" and H.logoStroke then
		H.logoStroke.Transparency = value and 0.1 or 1
	elseif id == "autoStory" then
		if H.story then
			local wasDone = H.story.done
			H.story.done = false
			if wasDone and H.storyInit then
				H.storyInit()
			end
			H.story.lastAction = 0
			H.story.actionStarted = os.clock()
			H.story.ignoreTrackerUntil = 0
		end
		H.notify(value and "Story Mode ligado." or "Story Mode desligado.", value and H.colors.green or H.colors.red)
	end
end

function H.onValueChanged(id, value)
	if id == "uiScale" then
		H.updateScale()
	elseif id == "themeTransparency" and H.window then
		local n = tonumber(value) or 0
		if n < 0 then
			n = 0
		elseif n > 50 then
			n = 50
		end
		H.window.BackgroundTransparency = n / 100
	elseif id == "mapIsland" then
		if H.selectMapIsland then
			H.selectMapIsland(value, false)
		end
	elseif id == "storyRoute" and H.story then
		H.story.done = false
		H.story.routeIndex = H.storyRangeStart()
		H.story.stepIndex = 1
		H.story.total = nil
		H.story.objective = nil
		H.story.actionDoneAt = nil
		H.story.fallbackAt = nil
		H.story.skipLock = nil
		H.story.chapterLock = nil
		H.story.ignoreTrackerUntil = os.clock() + 5
		if H.storyOnStepChanged then
			H.storyOnStepChanged()
		end
	end
end

function H.updateStatuses()
	local char, root, hum = H.getChar()
	local stats = H.getLeaderstats()
	H.setStatus("infoPlayer", H.player.Name)
	H.setStatus("infoLevel", tostring(stats.level))
	H.setStatus("infoMoney", "$" .. H.fmtNum(stats.money))
	H.setStatus("infoHealth", hum and (tostring(math.floor(hum.Health)) .. " / " .. tostring(math.floor(hum.MaxHealth or 100))) or "--")
	H.setStatus("infoServer", tostring(game.JobId or "mobile"))
	H.setStatus("infoExecutor", H.executorName())
	H.setStatus("infoUptime", H.uptime())
	H.setStatus("pName", H.player.Name)
	H.setStatus("pLevel", tostring(stats.level))
	H.setStatus("pMoney", "$" .. H.fmtNum(stats.money))
	H.setStatus("pHealth", hum and tostring(math.floor(hum.Health)) or "--")
	local fruit = "--"
	if char then
		for _, tool in ipairs(char:GetChildren()) do
			if tool:IsA("Tool") and string.find(string.lower(tool.Name), "fruit", 1, true) then
				fruit = tool.Name
				break
			end
		end
	end
	H.setStatus("pFruit", fruit)
	H.setStatus("infoFruit", fruit)
	H.setStatus("fruitEquipped", fruit)
	H.setStatus("themeStatus", H.themeName)
	H.setStatus("rankedWins", H.rankedWins and tostring(H.rankedWins) or "0")
	H.setStatus("rankedLosses", H.rankedLosses and tostring(H.rankedLosses) or "0")
	H.setStatus("rankedRank", H.rankedRank or "--")
	H.setStatus("setBônus", "3 peças: +5% | 6 peças: +12%")
	H.setStatus("bossNow", #H.cache.bosses > 0 and (#H.cache.bosses .. " chefe(s) no mapa") or "Nenhum chefe")
	H.setStatus("fruitStatus", #H.cache.fruits > 0 and (#H.cache.fruits .. " fruta(s) no mapa") or "Procurando fruta...")
	H.setStatus("chestStatus", #H.cache.chests > 0 and (#H.cache.chests .. " bau(s) no mapa") or "Nenhum bau proximo")
	H.setStatus("sellStatus", H.flags.autoSell and "Auto Sell ligado" or "Desligado")
	H.setStatus("marketStatus", H.flags.autoMarket and "Monitorando mercado..." or "Desligado")
	H.setStatus("fishStatus", H.flags.autoPesca and ("Pescando em " .. tostring(H.values.fishRegion or "--")) or "Desligado")
	H.setStatus("kaitunStatus", H.flags.autoKaitun and "Kaitun ativo" or "Desligado")
	H.setStatus("craftStatus", #H.craftQueue > 0 and ("Fila: " .. #H.craftQueue .. " item(ns)") or "Fila vazia")
	H.setStatus("autoCraftStatus", H.flags.autoCraft and "Craftando..." or "Desligado")
	H.setStatus("upgradeStatus", H.flags.autoUpgrade and "Upgrade ligado" or "Desligado")
	H.setStatus("equipStatus", H.flags.autoEquipBest and "Auto Equip ligado" or "Desligado")
	H.setStatus("bankStatus", H.flags.bankWhenFull and "Guardando quando encher" or "Desligado")
	H.setStatus("rankedStatus", (H.flags.autoRanked or H.flags.autoQueue) and ("Na fila: " .. tostring(H.values.rankedMode)) or "Desligado")
	H.setStatus("swordStatus", H.flags.autoSword and ("Usando: " .. tostring(H.values.swordChoice)) or "Desligado")
	H.setStatus("masteryStatus", H.flags.autoMastery and ("Meta: " .. tostring(H.values.masteryGoal)) or "Desligado")
	H.setStatus("bossBoardStatus", H.flags.autoBossBoard and "Procurando chefe..." or "Desligado")
	H.setStatus("bossRoomStatus", H.flags.autoBossRoom and ("Sala: " .. tostring(H.values.bossRoomChoice)) or "Desligado")
	H.setStatus("farmStatus", H.flags.autoFarmFull and "Auto Farm completo" or (H.flags.autoFarmNoStory and "Sem historia" or "Desligado"))
	H.setStatus("secretStatus", H.flags.autoSecretQuests and "Auto Secret ligado" or "Desligado")
	H.setStatus("materialStatus", H.flags.autoMaterial and ("Coletando: " .. tostring(H.values.material)) or "Desligado")
	H.setStatus("farmPlayerStatus", H.flags.autoFarmPlayer and "Procurando player..." or "Desligado")
	H.setStatus("pvpStatus", H.flags.aimbot and "Aimbot ligado" or "Desligado")
	if H.updateStoryStatus then
		H.updateStoryStatus()
	end
	if H.running then
		H.setStatus("tpStatus", "Pronto")
	end
	H.updateStatusLinks()
end

-- config salva
if H.loadConfig() then
	H.applyTheme(nil, H.themeName)
	H.searchBox.PlaceholderText = H.t("search")
	H.buildSidebar()
	H.renderTab(H.currentTab)
	H.updateScale()
	H.updateHud()
end

H.updateStatuses()
H.refreshCache()
H.updatePill()
H.updateHud()

-- FPS + aimbot
local frameCount, frameTime = 0, 0
pcall(function()
	H.RunService.RenderStepped:Connect(function(dt)
		frameCount = frameCount + 1
		frameTime = frameTime + (tonumber(dt) or 0.016)
		if frameTime >= 1 then
			H.fps = math.floor(frameCount / frameTime)
			frameCount, frameTime = 0, 0
		end
		if H.running and H.flags.aimbot then
			local p = H.nearestPlayer(tonumber(H.values.aimFov) or 120, H.flags.ignoreFriendsPvp)
			if p and p.Character then
				local target = p.Character:FindFirstChild("HumanoidRootPart")
				local cam = workspace.CurrentCamera
				if target and cam and CFrame.lookAt then
					local pos = target.Position
					local pred = tonumber(H.values.prediction) or 0
					if pred > 0 then
						local vel = target.AssemblyLinearVelocity
						if vel then
							pos = pos + vel * pred
						end
					end
					pcall(function()
						cam.CFrame = CFrame.lookAt(cam.CFrame.Position, pos)
					end)
				end
			end
		end
	end)
end)

-- ping real quando o executor permite
task.spawn(function()
	while true do
		task.wait(2)
		pcall(function()
			local stats = game:GetService("Stats")
			local net = stats and stats.Network
			local item = net and net.ServerStatsItem and net.ServerStatsItem["Data Ping"]
			if item then
				H.ping = item:GetValue()
			end
		end)
	end
end)

-- loop principal
task.spawn(function()
	while true do
		task.wait(0.35)
		pcall(function()
			H.updateScale()
			H.updatePill()
			H.updateStatuses()
			if H.running then
				H.refreshCacheIfNeeded()
				H.tickFeatures()
			end
			H.updateHud()
			H.updateStatusLinks()
		end)
	end
end)

H.setStatus("tpStatus", "Pronto")
H.notify("Ln HUB V1.23 carregado. Story Mode e mapa prontos!", H.accent)

--[[
	Ln HUB | Vox Seas | V1.23
	Story Mode: Solmar Island 1-4, Forbidden Island 1-5 e Circus Town 1.
	O tracker do jogo manda; a rota abaixo serve de fallback e de display.
	Mapa do mundo com as ilhas do video e teleporte.
]]

H.story = {
	routeIndex = 1,
	stepIndex = 1,
	total = 6,
	objective = "Talk to the Village Chief",
	act = "idle",
	lastAction = 0,
	lastTrackerScan = 0,
	tracker = nil,
	trackerObj = nil,
	lastKey = "",
	lastNotify = 0,
	lastSkill = 0,
	lastRemote = 0,
	lastDialogue = 0,
	lastTp = 0,
	lastTouch = 0,
	anchors = {},
	done = false,
	ignoreTrackerUntil = 0,
}
H.selectedMapIsland = "Harbor Island"

H.storyIslandOrder = { "Solmar Island", "Forbidden Island", "Circus Town" }

H.storyRoute = {
	{ island = "Solmar Island", chapter = 1, title = "Solmar 1", steps = {
		"Talk to the Village Chief",
		"Talk to the Supplies Lady",
		"Deliver the Supplies",
		"The Runaway Chicken",
		"Ask the Marines for Help",
		"An Old Acquaintance",
	} },
	{ island = "Solmar Island", chapter = 2, title = "Solmar 2", steps = {
		"Go to the marked spot",
		"Defeat the bandits",
		"Listen in on the bandits' plan",
		"Get out without being spotted",
		"Defeat the bandits",
		"Examine what the bandits left...",
		"Return to Vasco",
	} },
	{ island = "Solmar Island", chapter = 3, title = "Solmar 3", steps = {
		"Help Vasco",
		"Defeat the bandits",
		"Talk to Vasco",
		"Face the Corrupt Marines",
		"Talk to Vasco again",
		"Sabotage the Fireworks Crates",
		"Return to the Village Chief",
	} },
	{ island = "Solmar Island", chapter = 4, title = "Solmar 4", steps = {
		"The Festival Begins",
		"Check the Outskirts",
		"The First Bandits",
		"Go After the Bandit Boss",
		"Enter the Hut",
		"The Bandit Boss",
		"Defeat the Corrupt Marines",
		"The Marines Step In",
		"Return to the Festival",
		"Enjoy the Festival",
		"The End of the Festival",
		"What Comes Next",
	} },
	{ island = "Forbidden Island", chapter = 1, title = "Forbidden 1", steps = {
		"Set Sail",
		"The Crying Girl",
		"The Crossing",
		"Supplies for the Crossing",
		"The Cursed Coast",
		"Cursed Blood",
		"The Infected Brother",
		"The Hunter's Hope",
	} },
	{ island = "Forbidden Island", chapter = 2, title = "Forbidden 2", steps = {
		"Through the Pack",
		"Cursed Blood",
		"The Infected Brother",
		"The Hunter's Hope",
	} },
	{ island = "Forbidden Island", chapter = 3, title = "Forbidden 3", steps = {
		"The Elder's Lair",
		"The Bait",
		"Back to Darius",
		"The Nine Runes",
		"The Broken Seal",
		"The Elder Wolf",
		"The Essence",
		"The Witch's Craft",
		"Herbs for the Cure",
		"The Antidote",
		"At Last, the Cure",
	} },
	{ island = "Forbidden Island", chapter = 4, title = "Forbidden 4", steps = {
		"The Brother's Story",
		"Where It Grows",
		"The Old Guardian",
		"The Sacred Flower",
	} },
	{ island = "Forbidden Island", chapter = 5, title = "Forbidden 5", steps = {
		"Good News",
		"A Debt of Gratitude",
		"Heading Home",
		"A Mother Saved",
	} },
	{ island = "Circus Town", chapter = 1, title = "Circus Town 1", steps = {
		"Urgent News",
		"Bound for Circus Town",
		"Voices of the Town",
		"The Mayor",
		"Lost Documents",
		"Jester's Henchman",
		"Return the Documents",
	} },
}

H.storyActionByObjective = {
	["talk to the village chief"] = "talk",
	["talk to the supplies lady"] = "talk",
	["deliver the supplies"] = "interact",
	["the runaway chicken"] = "collect",
	["ask the marines for help"] = "talk",
	["an old acquaintance"] = "talk",
	["go to the marked spot"] = "travel",
	["defeat the bandits"] = "fight",
	["listen in on the bandits plan"] = "listen",
	["get out without being spotted"] = "travel",
	["examine what the bandits left"] = "interact",
	["return to vasco"] = "talk",
	["help vasco"] = "talk",
	["talk to vasco"] = "talk",
	["face the corrupt marines"] = "fight",
	["talk to vasco again"] = "talk",
	["sabotage the fireworks crates"] = "interact",
	["return to the village chief"] = "talk",
	["the festival begins"] = "wait",
	["check the outskirts"] = "travel",
	["the first bandits"] = "fight",
	["go after the bandit boss"] = "fight",
	["enter the hut"] = "travel",
	["the bandit boss"] = "fight",
	["defeat the corrupt marines"] = "fight",
	["the marines step in"] = "wait",
	["return to the festival"] = "travel",
	["enjoy the festival"] = "wait",
	["the end of the festival"] = "wait",
	["what comes next"] = "talk",
	["set sail"] = "sail",
	["the crying girl"] = "talk",
	["the crossing"] = "sail",
	["supplies for the crossing"] = "collect",
	["the cursed coast"] = "travel",
	["cursed blood"] = "fight",
	["the infected brother"] = "fight",
	["the hunters hope"] = "talk",
	["through the pack"] = "fight",
	["the elders lair"] = "travel",
	["the bait"] = "interact",
	["back to darius"] = "talk",
	["the nine runes"] = "collect",
	["the broken seal"] = "interact",
	["the elder wolf"] = "fight",
	["the essence"] = "collect",
	["the witchs craft"] = "talk",
	["herbs for the cure"] = "collect",
	["the antidote"] = "wait",
	["at last the cure"] = "talk",
	["the brothers story"] = "talk",
	["where it grows"] = "travel",
	["the old guardian"] = "fight",
	["the sacred flower"] = "collect",
	["good news"] = "talk",
	["a debt of gratitude"] = "talk",
	["heading home"] = "sail",
	["a mother saved"] = "talk",
	["urgent news"] = "talk",
	["bound for circus town"] = "sail",
	["voices of the town"] = "talk",
	["the mayor"] = "talk",
	["lost documents"] = "collect",
	["jesters henchman"] = "fight",
	["return the documents"] = "talk",
}

H.storyStopWords = {
	["the"] = true, ["a"] = true, ["an"] = true, ["to"] = true, ["of"] = true, ["for"] = true, ["and"] = true,
	["or"] = true, ["in"] = true, ["on"] = true, ["at"] = true, ["by"] = true, ["with"] = true, ["from"] = true,
	["up"] = true, ["down"] = true, ["out"] = true, ["into"] = true, ["off"] = true, ["over"] = true, ["under"] = true,
	["again"] = true, ["then"] = true, ["than"] = true, ["that"] = true, ["this"] = true, ["what"] = true,
	["your"] = true, ["you"] = true, ["are"] = true, ["is"] = true, ["be"] = true, ["been"] = true, ["was"] = true,
	["were"] = true, ["it"] = true, ["its"] = true, ["his"] = true, ["her"] = true, ["their"] = true, ["them"] = true,
	["they"] = true, ["we"] = true, ["our"] = true, ["us"] = true, ["me"] = true, ["my"] = true, ["as"] = true,
	["if"] = true, ["not"] = true, ["no"] = true, ["yes"] = true, ["all"] = true, ["any"] = true, ["some"] = true,
	["more"] = true, ["most"] = true, ["very"] = true, ["just"] = true, ["only"] = true, ["have"] = true,
	["has"] = true, ["had"] = true, ["do"] = true, ["does"] = true, ["did"] = true, ["will"] = true, ["would"] = true,
	["can"] = true, ["could"] = true, ["should"] = true, ["about"] = true, ["there"] = true, ["here"] = true,
	["when"] = true, ["where"] = true, ["while"] = true, ["after"] = true, ["before"] = true,
}

H.storyActLabel = {
	idle = "Aguardando",
	talk = "Falando com NPC",
	fight = "Lutando",
	collect = "Coletando",
	interact = "Interagindo",
	travel = "Viajando",
	sail = "Navegando",
	listen = "Ouvindo",
	wait = "Aguardando sequência",
}

H.storyNpcAliases = {
	{ "old marine chief", { "Old Marine Chief", "Marine Chief" } },
	{ "marine chief", { "Old Marine Chief", "Marine Chief" } },
	{ "village chief", { "Hango", "Village Chief", "Chief" } },
	{ "supplies lady", { "Supplies Lady", "Supply Lady", "Supplies" } },
	{ "supply lady", { "Supplies Lady", "Supply Lady" } },
	{ "crying girl", { "Beatriz", "Crying Girl", "Girl" } },
	{ "captain ryu", { "Captain Ryu", "Ryu" } },
	{ "marines", { "Captain Ryu", "Ryu", "Marine" } },
	{ "marine", { "Captain Ryu", "Ryu", "Marine" } },
	{ "boat seller", { "Boat Seller", "Shipwright" } },
	{ "old hunter", { "Old Hunter Werewolf", "Hunter" } },
	{ "hunter", { "Old Hunter Werewolf", "Hunter" } },
	{ "girl", { "Beatriz", "Crying Girl", "Girl" } },
	{ "mother", { "Mother", "Beatriz" } },
	{ "vasco", { "Vasco" } },
	{ "hango", { "Hango" } },
	{ "ryu", { "Captain Ryu", "Ryu" } },
	{ "darius", { "Darius" } },
	{ "morgana", { "Morgana" } },
	{ "witch", { "Morgana", "Witch" } },
	{ "luca", { "Luca" } },
	{ "mayor", { "Mayor" } },
	{ "resident", { "Circus Town Resident", "Resident" } },
	{ "brutus", { "Brutus" } },
	{ "jester", { "Captain Jester", "Jester" } },
}

H.storyObjectMap = {
	{ "supplies", { "supply", "supplies", "crate", "box", "bag" } },
	{ "supply", { "supply", "supplies", "crate", "box" } },
	{ "chicken", { "chicken", "hen", "rooster" } },
	{ "document", { "document", "paper", "file", "folder" } },
	{ "runes", { "rune", "runestone", "stone" } },
	{ "rune", { "rune", "runestone", "stone" } },
	{ "herbs", { "herb", "plant", "leaf", "flower" } },
	{ "herb", { "herb", "plant", "leaf" } },
	{ "flower", { "flower", "sacred" } },
	{ "essence", { "essence", "orb", "crystal" } },
	{ "bait", { "bait", "meat", "trap" } },
	{ "fireworks", { "firework", "crate", "barrel" } },
	{ "barrel", { "barrel" } },
	{ "crate", { "crate", "barrel" } },
	{ "chest", { "chest", "treasure" } },
	{ "c4", { "c4", "bomb", "explosive" } },
	{ "seal", { "seal", "stone", "rune" } },
	{ "blood", { "blood", "essence" } },
	{ "cursed", { "cursed", "blood" } },
}

H.mapAliases = {
	["Bastion Reach"] = { "Bastion Reach", "MarineFord", "Bastion" },
	["Circus Town"] = { "Circus Town", "Circus" },
	["Forbidden Island"] = { "Forbidden Island", "Ilha Proibida", "Forbidden" },
	["Frost Island"] = { "Frost Island", "Frost" },
	["Golden Dunes"] = { "Golden Dunes", "Dunes" },
	["Harbor Island"] = { "Harbor Island", "Harbor" },
	["Ilha da Caverna"] = { "Ilha da Caverna", "Caverna", "Cave" },
	["Kraken's rest"] = { "Kraken's rest", "Kraken" },
	["Neruvia"] = { "Neruvia" },
	["Prison"] = { "Prison", "Prisio" },
	["Rustfall"] = { "Rustfall" },
	["Shark Park"] = { "Shark Park", "Shark" },
	["Skull Island"] = { "Skull Island", "Skull" },
	["Solmar Island"] = { "Solmar Island", "Solmar" },
	["Valoria Island"] = { "Valoria Island", "Valoria" },
	["Volcano Island"] = { "Volcano Island", "Volcano" },
	["Wandering Bastille"] = { "Wandering Bastille", "Bastille" },
	["Windhaven"] = { "Windhaven" },
}

function H.storyNorm(s)
	s = string.lower(tostring(s or ""))
	s = string.gsub(s, "'", "")
	s = string.gsub(s, "\226\128\153", "")
	s = string.gsub(s, "[^%w%s]", " ")
	s = string.gsub(s, "%s+", " ")
	return string.gsub(s, "^%s*(.-)%s*$", "%1")
end

function H.storyPos(inst)
	if not inst then
		return nil
	end
	local ok, pos = pcall(function()
		if inst:IsA("Attachment") then
			return inst.WorldPosition
		elseif inst:IsA("BasePart") then
			return inst.Position
		elseif inst:IsA("Model") then
			local p = inst.PrimaryPart or inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChildWhichIsA("BasePart")
			return p and p.Position
		elseif inst:IsA("Tool") then
			local h = inst:FindFirstChild("Handle")
			return h and h.Position
		end
		return nil
	end)
	return ok and pos or nil
end

function H.storyIsMine(obj)
	if not H.gui or not obj then
		return false
	end
	local ok, res = pcall(function()
		return obj:IsDescendantOf(H.gui)
	end)
	return ok and res
end

function H.storyPlayerGui()
	local ok, pg = pcall(function()
		return H.player.PlayerGui
	end)
	if ok and pg then
		return pg
	end
	local ok2, found = pcall(function()
		return H.player:FindFirstChild("PlayerGui")
	end)
	return ok2 and found or nil
end

function H.storyIsPlayerModel(obj)
	for _, p in ipairs(H.Players:GetPlayers()) do
		if p.Character == obj then
			return true
		end
	end
	return false
end

function H.storyHasPrompt(model)
	if not model then
		return nil
	end
	local ok, res = pcall(function()
		return model:FindFirstChildWhichIsA("ProximityPrompt", true)
	end)
	return ok and res or nil
end

function H.storyBeyondRoute(island, chapter)
	local order = { ["Solmar Island"] = 1, ["Forbidden Island"] = 2, ["Circus Town"] = 3 }
	local oi = order[island]
	if not oi then
		return false
	end
	local last = H.storyRoute[#H.storyRoute]
	local lo = order[last.island] or 0
	if oi > lo then
		return true
	end
	if oi == lo and chapter > last.chapter then
		return true
	end
	return false
end

function H.storyFindChapter(island, chapter)
	for i, ch in ipairs(H.storyRoute) do
		if ch.island == island and ch.chapter == chapter then
			return i
		end
	end
	return nil
end

function H.storyInRange(ch)
	local mode = H.values.storyRoute or "Rota completa"
	if mode == "Solmar 1-4" then
		return ch.island == "Solmar Island"
	elseif mode == "Ilha Proibida 1-5" then
		return ch.island == "Forbidden Island"
	elseif mode == "Circus Town 1" then
		return ch.island == "Circus Town"
	end
	return true
end

function H.storyRangeStart()
	for i, ch in ipairs(H.storyRoute) do
		if H.storyInRange(ch) then
			return i
		end
	end
	return 1
end

function H.storyInterval()
	local speed = H.values.storySpeed or "Rápido"
	if speed == "Turbo" then
		return 0.15
	elseif speed == "Normal" then
		return 0.6
	end
	return 0.3
end

function H.storyAnchorKey(ch)
	return tostring(ch.island) .. "#" .. tostring(ch.chapter)
end

function H.storySaveAnchor(pos)
	local ch = H.storyRoute[H.story.routeIndex]
	if ch and pos then
		H.story.anchors[H.storyAnchorKey(ch)] = pos
	end
end

function H.storyMarkDone()
	local st = H.story
	if not st.actionDoneAt then
		st.actionDoneAt = os.clock()
	end
end

function H.storyObjectiveKey(obj)
	local n = H.storyNorm(obj)
	n = string.gsub(n, "%d+", " ")
	n = string.gsub(n, "%s+", " ")
	return string.gsub(n, "^%s*(.-)%s*$", "%1")
end

function H.storySyncSwitch()
	for _, fill in ipairs(H.switchFills or {}) do
		pcall(function()
			local flag = fill:FindFirstChild("Flag")
			if flag and flag.Value == "autoStory" then
				local on = H.flags.autoStory and true or false
				fill.BackgroundColor3 = on and H.accent or H.colors.off
				local knob = fill:FindFirstChild("Knob") or fill:FindFirstChildWhichIsA("Frame")
				if knob then
					knob.Position = UDim2.new(0, on and 22 or 2, 0, 3)
				end
			end
		end)
	end
end

function H.storyParseTracker(text)
	if type(text) ~= "string" or #text < 10 or #text > 420 then
		return nil
	end
	if not string.find(text, "|", 1, true) then
		return nil
	end
	text = string.gsub(text, "<[^>]->", "")
	local parts = {}
	for part in string.gmatch(text, "([^|]+)") do
		table.insert(parts, part)
	end
	if #parts < 3 then
		return nil
	end
	local head = parts[1]
	local mid = parts[2]
	local objective = parts[3]
	local step, total = string.match(mid, "(%d+)%s*/%s*(%d+)")
	if not step then
		return nil
	end
	step, total = tonumber(step), tonumber(total)
	if not step or not total or total < 1 or step < 1 or step > total then
		return nil
	end
	local low = string.lower(head)
	local aliases = {
		{ "solmar island", "Solmar Island" },
		{ "solmar", "Solmar Island" },
		{ "forbidden island", "Forbidden Island" },
		{ "ilha proibida", "Forbidden Island" },
		{ "forbidden", "Forbidden Island" },
		{ "circus town", "Circus Town" },
		{ "circus", "Circus Town" },
	}
	local island, chapter = nil, 1
	for _, entry in ipairs(aliases) do
		local at = string.find(low, entry[1], 1, true)
		if at then
			island = entry[2]
			local tail = string.sub(low, at + #entry[1])
			local num = string.match(tail, "(%d+)")
			if num then
				chapter = tonumber(num)
			end
			break
		end
	end
	if not island then
		return nil
	end
	objective = string.gsub(objective, "^%s*[Oo]bjective:%s*", "")
	objective = string.gsub(objective, "%s*%d+%%%s*$", "")
	objective = string.gsub(objective, "^%s*(.-)%s*$", "%1")
	if #objective < 2 then
		return nil
	end
	return { island = island, chapter = chapter, step = step, total = total, objective = objective, raw = text }
end

function H.storyParseLoose(text)
	if type(text) ~= "string" or #text < 10 or #text > 1500 then
		return nil
	end
	text = string.gsub(text, "<[^>]->", "")
	local low = string.lower(text)
	local aliases = {
		{ "solmar island", "Solmar Island" },
		{ "solmar", "Solmar Island" },
		{ "forbidden island", "Forbidden Island" },
		{ "ilha proibida", "Forbidden Island" },
		{ "forbidden", "Forbidden Island" },
		{ "circus town", "Circus Town" },
		{ "circus", "Circus Town" },
	}
	local island, at, aliasLen = nil, nil, 0
	for _, entry in ipairs(aliases) do
		local p = string.find(low, entry[1], 1, true)
		if p then
			island, at, aliasLen = entry[2], p, #entry[1]
			break
		end
	end
	if not island then
		return nil
	end
	local sPos, ePos, step, total = string.find(low, "(%d+)%s*/%s*(%d+)")
	if not sPos then
		return nil
	end
	step, total = tonumber(step), tonumber(total)
	if not step or not total or total < 1 or step < 1 or step > total then
		return nil
	end
	local between = string.sub(low, at + aliasLen, sPos - 1)
	local chapter = 1
	local num = string.match(between, "(%d+)")
	if num then
		chapter = tonumber(num) or 1
	end
	local objective = string.sub(text, ePos + 1)
	objective = string.gsub(objective, "^[%s|%-:]+", "")
	objective = string.gsub(objective, "^%s*[Oo]bjective:%s*", "")
	objective = string.gsub(objective, "%s*%d+%%%s*$", "")
	objective = string.gsub(objective, "^%s*(.-)%s*$", "%1")
	if #objective < 2 then
		return nil
	end
	if #objective > 120 then
		objective = string.sub(objective, 1, 120)
	end
	return { island = island, chapter = chapter, step = step, total = total, objective = objective, raw = text }
end

function H.storyTextOf(obj)
	if not obj then
		return nil
	end
	local ok, text = pcall(function()
		if obj:IsA("TextLabel") or obj:IsA("TextButton") then
			return obj.Text
		end
		local parts = {}
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				local t = d.Text
				if type(t) == "string" and #t > 0 and #t < 90 then
					table.insert(parts, t)
					if #parts >= 40 then
						break
					end
				end
			end
		end
		return table.concat(parts, " ")
	end)
	return ok and text or nil
end

function H.storyFindTracker()
	local roots = {}
	local pg = H.storyPlayerGui()
	if pg then
		table.insert(roots, pg)
	end
	pcall(function()
		local cg = game:GetService("CoreGui")
		if cg then
			table.insert(roots, cg)
		end
	end)
	local best, bestScore = nil, 0
	local function consider(obj, text, base)
		local parsed = H.storyParseTracker(text) or H.storyParseLoose(text)
		if parsed then
			local score = base + 2 + math.min(#parsed.objective, 60) / 30
			local low = string.lower(text)
			if string.find(low, "story", 1, true) then
				score = score + 6
			end
			if string.find(low, "quest", 1, true) or string.find(low, "objective", 1, true) then
				score = score + 2
			end
			if score > bestScore then
				best, bestScore = obj, score
			end
		end
	end
	local seen = {}
	for _, root in ipairs(roots) do
		local ok, list = pcall(function()
			return root:GetDescendants()
		end)
		if ok and type(list) == "table" then
			for _, obj in ipairs(list) do
				if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and not H.storyIsMine(obj) then
					local ok2, text = pcall(function()
						return obj.Text
					end)
					if ok2 and type(text) == "string" and #text > 0 then
						if string.find(text, "|", 1, true) then
							consider(obj, text, 2)
						end
						if bestScore < 20 and string.find(text, "%d+%s*/%s*%d+") then
							local node = obj
							for _ = 1, 4 do
								local par = node.Parent
								if not par or par == root or seen[par] or H.storyIsMine(par) then
									break
								end
								seen[par] = true
								node = par
								local ctext = H.storyTextOf(par)
								if ctext then
									consider(par, ctext, 1)
								end
							end
						end
					end
				end
			end
		end
	end
	if best then
		return best
	end
	for _, root in ipairs(roots) do
		local ok, list = pcall(function()
			return root:GetDescendants()
		end)
		if ok and type(list) == "table" then
			for _, obj in ipairs(list) do
				if not H.storyIsMine(obj) then
					local nm = string.lower(obj.Name)
					local named = string.find(nm, "story", 1, true) or string.find(nm, "quest", 1, true) or string.find(nm, "tracker", 1, true) or string.find(nm, "objective", 1, true)
					if named then
						local kind = obj:IsA("ScreenGui") or obj:IsA("Frame") or obj:IsA("Folder") or obj:IsA("BillboardGui") or obj:IsA("TextLabel")
						if kind then
							local text = H.storyTextOf(obj)
							if text then
								consider(obj, text, 3)
							end
						end
					end
				end
			end
		end
	end
	return best
end

function H.storyUpdateTracker()
	local st = H.story
	local now = os.clock()
	if st.trackerObj and not st.trackerObj.Parent then
		st.trackerObj = nil
		st.tracker = nil
	end
	local stale = (not st.trackerObj) or (not st.trackerObj.Parent) or (not st.tracker)
	local scanEvery = stale and 1.25 or 6
	if now - (st.lastTrackerScan or 0) > scanEvery then
		st.lastTrackerScan = now
		local found = H.storyFindTracker()
		if found then
			st.trackerObj = found
		end
	end
	local obj = st.trackerObj
	if not obj or not obj.Parent then
		st.tracker = nil
		st.missingSince = st.missingSince or now
		return nil
	end
	local text = H.storyTextOf(obj)
	if type(text) ~= "string" then
		st.tracker = nil
		return nil
	end
	local parsed = H.storyParseTracker(text) or H.storyParseLoose(text)
	if parsed then
		st.tracker = parsed
		st.missingSince = nil
		st.lastSeenAt = now
		return parsed
	end
	st.tracker = nil
	st.missingSince = st.missingSince or now
	return nil
end

function H.storyClassify(obj)
	local n = H.storyNorm(obj)
	if n == "" then
		return "wait"
	end
	local act = H.storyActionByObjective[n]
	if act then
		return act
	end
	for key, value in pairs(H.storyActionByObjective) do
		if string.find(n, key, 1, true) == 1 then
			return value
		end
	end
	if string.find(n, "defeat", 1, true) or string.find(n, "face the", 1, true) or string.find(n, "fight", 1, true) or string.find(n, "kill", 1, true) or string.find(n, "bandit", 1, true) or string.find(n, "henchman", 1, true) or string.find(n, "werewolf", 1, true) or string.find(n, "elder wolf", 1, true) or string.find(n, "guardian", 1, true) or string.find(n, "pack", 1, true) then
		return "fight"
	end
	if string.find(n, "set sail", 1, true) or string.find(n, "bound for", 1, true) or string.find(n, "heading home", 1, true) or string.find(n, "crossing", 1, true) then
		return "sail"
	end
	if string.find(n, "talk", 1, true) or string.find(n, "speak", 1, true) or string.find(n, "ask ", 1, true) or string.find(n, "return to", 1, true) or string.find(n, "report", 1, true) then
		return "talk"
	end
	if string.find(n, "collect", 1, true) or string.find(n, "gather", 1, true) or string.find(n, "supplies", 1, true) or string.find(n, "herbs", 1, true) or string.find(n, "flower", 1, true) or string.find(n, "documents", 1, true) or string.find(n, "runes", 1, true) or string.find(n, "essence", 1, true) then
		return "collect"
	end
	if string.find(n, "examine", 1, true) or string.find(n, "sabotage", 1, true) or string.find(n, "activate", 1, true) or string.find(n, "place", 1, true) or string.find(n, "use ", 1, true) then
		return "interact"
	end
	if string.find(n, "go to", 1, true) or string.find(n, "enter", 1, true) or string.find(n, "check", 1, true) or string.find(n, "travel", 1, true) or string.find(n, "reach", 1, true) or string.find(n, "lair", 1, true) then
		return "travel"
	end
	return "interact"
end

function H.storyNpcNames(obj)
	local n = H.storyNorm(obj)
	local out = {}
	for _, entry in ipairs(H.storyNpcAliases) do
		if string.find(n, entry[1], 1, true) then
			for _, name in ipairs(entry[2]) do
				table.insert(out, name)
			end
		end
	end
	for word in string.gmatch(tostring(obj or ""), "%u%a+") do
		if #word >= 3 then
			table.insert(out, word)
		end
	end
	return out
end

function H.storyNpcCandidates()
	local st = H.story
	local now = os.clock()
	if st.npcCache and now - (st.npcCacheAt or 0) < 5 then
		return st.npcCache
	end
	st.npcCacheAt = now
	local out = {}
	local count = 0
	pcall(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			count = count + 1
			if count > 12000 then
				break
			end
			if obj:IsA("Model") and not H.storyIsPlayerModel(obj) then
				local hum = obj:FindFirstChildOfClass("Humanoid")
				if hum or H.storyHasPrompt(obj) then
					table.insert(out, obj)
				end
			end
		end
	end)
	st.npcCache = out
	return out
end

function H.storyFindNpc(names)
	local _, root = H.getChar()
	local best, bestScore = nil, 1e9
	for _, model in ipairs(H.storyNpcCandidates()) do
		local score = nil
		local nm = H.storyNorm(model.Name)
		for _, want in ipairs(names or {}) do
			local w = H.storyNorm(want)
			if w ~= "" and #w >= 3 then
				if nm == w then
					score = 0
				elseif string.find(nm, w, 1, true) then
					score = 1
				elseif string.find(w, nm, 1, true) and #nm >= 3 then
					score = 2
				end
				if score then
					break
				end
			end
		end
		if score then
			local pos = H.storyPos(model)
			local d = (pos and root) and H.dist(root.Position, pos) or 1e8
			local total = score * 1000 + d
			if total < bestScore then
				best, bestScore = model, total
			end
		end
	end
	if best then
		return best
	end
	for _, model in ipairs(H.storyNpcCandidates()) do
		if H.storyHasPrompt(model) then
			local pos = H.storyPos(model)
			local d = (pos and root) and H.dist(root.Position, pos) or 1e8
			if d < bestScore then
				best, bestScore = model, d
			end
		end
	end
	return best
end

function H.storyIsFriendly(nm)
	local list = {
		"hango", "village chief", "supplies lady", "supply lady", "captain ryu", "ryu",
		"vasco", "beatriz", "darius", "morgana", "luca", "mayor", "circus town resident",
		"resident", "old marine chief", "marine chief", "boat seller", "shipwright",
		"blacksmith", "merchant", "quest npc", "fruit dealer", "fish dealer", "fish merchant",
		"brutus",
	}
	for _, k in ipairs(list) do
		if string.find(nm, k, 1, true) then
			return true
		end
	end
	return false
end

function H.storyEnemyCandidates()
	local st = H.story
	local now = os.clock()
	if st.enemyCache and now - (st.enemyCacheAt or 0) < 2 then
		return st.enemyCache
	end
	st.enemyCacheAt = now
	local out = {}
	local count = 0
	pcall(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			count = count + 1
			if count > 10000 then
				break
			end
			if obj:IsA("Model") and not H.storyIsPlayerModel(obj) then
				local hum = obj:FindFirstChildOfClass("Humanoid")
				if hum then
					local nm = H.storyNorm(obj.Name)
					if not H.storyIsFriendly(nm) then
						table.insert(out, obj)
					end
				end
			end
		end
	end)
	st.enemyCache = out
	return out
end

function H.storyEnemyKeywords(obj)
	local n = H.storyNorm(obj)
	local out = {}
	local map = {
		{ "bandit", { "bandit" } },
		{ "marine", { "corrupt marine", "marine" } },
		{ "werewolf", { "werewolf", "wolf" } },
		{ "wolf", { "werewolf", "wolf" } },
		{ "pack", { "werewolf", "wolf" } },
		{ "henchman", { "henchman" } },
		{ "jester", { "jester" } },
		{ "guardian", { "guardian", "old hunter" } },
		{ "brother", { "infected brother", "brother" } },
		{ "cursed", { "cursed", "werewolf" } },
		{ "boss", { "boss" } },
		{ "pirate", { "pirate" } },
	}
	for _, entry in ipairs(map) do
		if string.find(n, entry[1], 1, true) then
			for _, k in ipairs(entry[2]) do
				table.insert(out, k)
			end
		end
	end
	if #out == 0 then
		for w in string.gmatch(n, "%a+") do
			if #w >= 4 and not H.storyStopWords[w] then
				table.insert(out, w)
			end
		end
	end
	return out
end

function H.storyFindEnemy(obj)
	local keys = H.storyEnemyKeywords(obj)
	local _, root = H.getChar()
	local best, bestD = nil, 1e9
	for _, model in ipairs(H.storyEnemyCandidates()) do
		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			local nm = H.storyNorm(model.Name)
			local match = false
			for _, k in ipairs(keys) do
				if string.find(nm, k, 1, true) then
					match = true
					break
				end
			end
			if match then
				local pos = H.storyPos(model)
				local d = (pos and root) and H.dist(root.Position, pos) or 1e8
				if d < bestD then
					best, bestD = model, d
				end
			end
		end
	end
	return best
end

function H.storyObjectCandidates()
	local st = H.story
	local now = os.clock()
	if st.objCache and now - (st.objCacheAt or 0) < 3 then
		return st.objCache
	end
	st.objCacheAt = now
	local out = {}
	local count = 0
	pcall(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			count = count + 1
			if count > 10000 then
				break
			end
			if (obj:IsA("Model") or obj:IsA("BasePart")) and not H.storyIsPlayerModel(obj) then
				table.insert(out, obj)
			end
		end
	end)
	st.objCache = out
	return out
end

function H.storyFindObject(obj)
	local n = H.storyNorm(obj)
	local keys = {}
	for _, entry in ipairs(H.storyObjectMap) do
		if string.find(n, entry[1], 1, true) then
			for _, k in ipairs(entry[2]) do
				table.insert(keys, k)
			end
		end
	end
	local _, root = H.getChar()
	local best, bestScore = nil, 1e9
	for _, model in ipairs(H.storyObjectCandidates()) do
		local hum = model:FindFirstChildOfClass("Humanoid")
		local nm = H.storyNorm(model.Name)
		local allowHum = string.find(nm, "chicken", 1, true) or string.find(nm, "animal", 1, true)
		if not hum or allowHum then
			local score = nil
			for _, k in ipairs(keys) do
				if nm == k then
					score = 0
				elseif string.find(nm, k, 1, true) then
					score = 1
				end
				if score then
					break
				end
			end
			if score then
				if H.storyHasPrompt(model) then
					score = score - 0.5
				end
				local pos = H.storyPos(model)
				local d = (pos and root) and H.dist(root.Position, pos) or 1e8
				local total = score * 1000 + d
				if total < bestScore then
					best, bestScore = model, total
				end
			end
		end
	end
	if best then
		return best
	end
	for _, model in ipairs(H.storyObjectCandidates()) do
		if not model:FindFirstChildOfClass("Humanoid") and H.storyHasPrompt(model) then
			local pos = H.storyPos(model)
			local d = (pos and root) and H.dist(root.Position, pos) or 1e8
			if d < bestScore then
				best, bestScore = model, d
			end
		end
	end
	if best then
		return best
	end
	local names = H.storyNpcNames(obj)
	if #names > 0 then
		return H.storyFindNpc(names)
	end
	return nil
end

function H.storyFindMarker()
	local st = H.story
	local now = os.clock()
	if st.markerCache and st.markerCache.Parent and now - (st.markerCacheAt or 0) < 2 then
		return st.markerCache
	end
	st.markerCacheAt = now
	local _, root = H.getChar()
	local best, bestD = nil, 1e9
	local count = 0
	pcall(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			count = count + 1
			if count > 10000 then
				break
			end
			if obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("Attachment") then
				local nm = string.lower(obj.Name)
				local isMarker = false
				if string.find(nm, "story", 1, true) and (string.find(nm, "marker", 1, true) or string.find(nm, "objective", 1, true) or string.find(nm, "quest", 1, true) or string.find(nm, "waypoint", 1, true) or string.find(nm, "book", 1, true)) then
					isMarker = true
				elseif string.find(nm, "yellow book", 1, true) or string.find(nm, "questmarker", 1, true) or string.find(nm, "storymarker", 1, true) then
					isMarker = true
				end
				if isMarker then
					local pos = H.storyPos(obj)
					local d = (pos and root) and H.dist(root.Position, pos) or 1e8
					if d < bestD then
						best, bestD = obj, d
					end
				end
			end
		end
	end)
	st.markerCache = best
	return best
end

function H.storyFindBoat()
	local st = H.story
	local now = os.clock()
	if st.boatCache and st.boatCache.Parent and now - (st.boatCacheAt or 0) < 5 then
		return st.boatCache
	end
	st.boatCacheAt = now
	local _, root = H.getChar()
	local best, bestD = nil, 1e9
	local count = 0
	pcall(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			count = count + 1
			if count > 10000 then
				break
			end
			if obj:IsA("Model") or obj:IsA("BasePart") then
				local nm = string.lower(obj.Name)
				local isBoat = string.find(nm, "boat", 1, true) or string.find(nm, "ship", 1, true) or string.find(nm, "sail", 1, true) or string.find(nm, "chalupa", 1, true) or string.find(nm, "ferry", 1, true)
				if isBoat and not string.find(nm, "seller", 1, true) and not string.find(nm, "shop", 1, true) and not obj:FindFirstChildOfClass("Humanoid") then
					local pos = H.storyPos(obj)
					local d = (pos and root) and H.dist(root.Position, pos) or 1e8
					if d < bestD then
						best, bestD = obj, d
					end
				end
			end
		end
	end)
	st.boatCache = best
	return best
end

function H.storyTeleportNear(pos, offset)
	if not pos then
		return false
	end
	local _, root = H.getChar()
	if not root then
		return false
	end
	local st = H.story
	local now = os.clock()
	if now - (st.lastTp or 0) < 0.8 then
		return false
	end
	st.lastTp = now
	offset = offset or 6
	local ok = pcall(function()
		root.CFrame = CFrame.new(pos + Vector3.new(offset, 4, offset))
	end)
	return ok
end

function H.storyClickButton(btn)
	if not btn then
		return false
	end
	local done = false
	pcall(function()
		if getconnections then
			local conns = getconnections(btn.MouseButton1Click)
			for _, c in ipairs(conns) do
				if c.Fire then
					c:Fire()
					done = true
				elseif c.Function then
					c.Function()
					done = true
				end
			end
		end
	end)
	if not done then
		pcall(function()
			if firesignal then
				firesignal(btn.MouseButton1Click)
				done = true
			end
		end)
	end
	return done
end

function H.storyClickDialogue()
	local pg = H.storyPlayerGui()
	if not pg then
		return 0
	end
	local clicked = 0
	local wanted = {
		continue = true, next = true, yes = true, accept = true, ok = true,
		confirm = true, talk = true, advance = true, done = true, leave = true,
		close = true, start = true, begin = true, complete = true, turnin = true,
	}
	for _, obj in ipairs(pg:GetDescendants()) do
		if obj:IsA("TextButton") and not H.storyIsMine(obj) then
			local ok, vis, text = pcall(function()
				return obj.Visible, obj.Text
			end)
			if ok and vis and type(text) == "string" then
				local n = string.gsub(string.lower(text), "[^%w]", "")
				if wanted[n] or string.find(n, "continue", 1, true) or string.find(n, "accept", 1, true) then
					if H.storyClickButton(obj) then
						clicked = clicked + 1
						if clicked >= 2 then
							break
						end
					end
				end
			end
		end
	end
	return clicked
end

function H.storyClickDetector(inst)
	if not inst then
		return false
	end
	local done = false
	pcall(function()
		for _, d in ipairs(inst:GetDescendants()) do
			if d:IsA("ClickDetector") then
				local fired = false
				if getconnections then
					local conns = getconnections(d.MouseClick)
					for _, c in ipairs(conns) do
						if c.Fire then
							c:Fire()
							fired = true
						elseif c.Function then
							c.Function()
							fired = true
						end
					end
				end
				if not fired and fireclickdetector then
					fireclickdetector(d)
					fired = true
				end
				if fired then
					done = true
				end
			end
		end
	end)
	return done
end

function H.storyFireNamed(keys)
	local st = H.story
	local now = os.clock()
	if now - (st.lastRemote or 0) < 2 then
		return
	end
	st.lastRemote = now
	pcall(function()
		for _, obj in ipairs(H.ReplicatedStorage:GetDescendants()) do
			if obj:IsA("RemoteEvent") then
				local n = string.lower(obj.Name)
				for _, k in ipairs(keys) do
					if string.find(n, k, 1, true) then
						obj:FireServer()
						return
					end
				end
			end
		end
	end)
end

function H.storyFireExact(names)
	local st = H.story
	local now = os.clock()
	if now - (st.lastRemote or 0) < 2 then
		return
	end
	st.lastRemote = now
	local set = {}
	for _, n in ipairs(names) do
		set[n] = true
	end
	pcall(function()
		for _, obj in ipairs(H.ReplicatedStorage:GetDescendants()) do
			if obj:IsA("RemoteEvent") and set[string.lower(obj.Name)] then
				obj:FireServer()
				return
			end
		end
	end)
end

function H.storySkill()
	local st = H.story
	local now = os.clock()
	if now - (st.lastSkill or 0) < 2 then
		return
	end
	st.lastSkill = now
	pcall(function()
		for _, obj in ipairs(H.ReplicatedStorage:GetDescendants()) do
			if obj:IsA("RemoteEvent") then
				local n = string.lower(obj.Name)
				if string.find(n, "skill", 1, true) then
					obj:FireServer()
					return
				end
			end
		end
	end)
end

function H.storyDoTalk(obj)
	local st = H.story
	local target = st.npcTarget
	if target and not target.Parent then
		target = nil
		st.npcTarget = nil
	end
	if not target then
		target = H.storyFindNpc(H.storyNpcNames(obj))
		st.npcTarget = target
		st.npcAt = target and os.clock() or nil
	end
	if not target then
		H.setStatus("storyStatus", "Procurando NPC...")
		if st.npcAt and os.clock() - st.npcAt > 12 then
			H.storyFireExact({ "dialogue", "dialog", "storydialogue" })
		end
		return
	end
	local pos = H.storyPos(target)
	if pos then
		H.storySaveAnchor(pos)
		local _, root = H.getChar()
		if root and H.flags.storyTravel and H.dist(root.Position, pos) > 10 then
			H.storyTeleportNear(pos, 4)
		end
	end
	local prompt = H.storyHasPrompt(target)
	if prompt then
		if H.promptIn(target) then
			H.storyMarkDone()
		end
	end
	if H.storyClickDetector(target) then
		H.storyMarkDone()
	end
	if H.flags.storyDialogue then
		local now = os.clock()
		if now - (st.lastDialogue or 0) > 0.7 then
			st.lastDialogue = now
			local clicked = H.storyClickDialogue()
			if clicked > 0 then
				H.storyMarkDone()
			elseif now - (st.lastRemote or 0) > 2 then
				H.storyFireExact({ "dialogue", "dialog", "storydialogue", "continuedialogue" })
			end
		end
	end
	H.setStatus("storyStatus", "Falando com " .. tostring(target.Name))
end

function H.storyDoFight(obj)
	local st = H.story
	local target = st.combatTarget
	if target then
		local hum = target:FindFirstChildOfClass("Humanoid")
		if not target.Parent or not hum or hum.Health <= 0 then
			if hum and hum.Health <= 0 then
				st.combatKills = (st.combatKills or 0) + 1
				H.storyMarkDone()
			end
			target = nil
			st.combatTarget = nil
		end
	end
	if not target then
		target = H.storyFindEnemy(obj)
		st.combatTarget = target
		st.combatStarted = target and os.clock() or st.combatStarted
	end
	if not target then
		H.setStatus("storyStatus", "Procurando inimigos...")
		if st.combatStarted and os.clock() - st.combatStarted > 6 then
			H.storyMarkDone()
		end
		return
	end
	local pos = H.storyPos(target)
	local char, root, hum = H.getChar()
	if not pos or not root then
		return
	end
	st.combatStarted = st.combatStarted or os.clock()
	if H.flags.storyTravel and H.dist(root.Position, pos) > 18 then
		H.storyTeleportNear(pos, 5)
	end
	pcall(function()
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(pos.X, root.Position.Y, pos.Z))
	end)
	local now = os.clock()
	if now - (st.equippedAt or 0) > 1.5 then
		st.equippedAt = now
		local tool = H.equipWeapon("Espada") or H.equipWeapon("Arma") or H.equipWeapon("Fruta") or H.equipWeapon("Estilo de Luta")
		if not tool then
			H.equipTool()
		end
	end
	if H.flags.storyCombat then
		H.activateTool()
		H.storySkill()
	end
	if hum and hum.MoveTo and H.dist(root.Position, pos) > 8 then
		pcall(function()
			hum:MoveTo(pos)
		end)
	end
	H.setStatus("storyStatus", "Lutando contra " .. tostring(target.Name))
end

function H.storyDoCollect(obj)
	local st = H.story
	local target = st.objTarget
	if target and not target.Parent then
		target = nil
		st.objTarget = nil
	end
	if not target then
		target = H.storyFindObject(obj)
		st.objTarget = target
		st.objAt = target and os.clock() or nil
	end
	if not target then
		H.setStatus("storyStatus", "Procurando objetivo...")
		return
	end
	local pos = H.storyPos(target)
	if pos then
		H.storySaveAnchor(pos)
		local _, root = H.getChar()
		if root and H.flags.storyTravel and H.dist(root.Position, pos) > 8 then
			H.storyTeleportNear(pos, 3)
		end
		if root and H.flags.storyTravel and os.clock() - (st.lastTouch or 0) > 1.2 then
			st.lastTouch = os.clock()
			pcall(function()
				root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
			end)
		end
	end
	local prompt = H.storyHasPrompt(target)
	if prompt and H.promptIn(target) then
		H.storyMarkDone()
	end
	if H.storyClickDetector(target) then
		H.storyMarkDone()
	end
	H.setStatus("storyStatus", "Coletando: " .. tostring(target.Name))
end

function H.storyDoInteract(obj)
	H.storyDoCollect(obj)
end

function H.storyDoListen(obj)
	local target = H.storyFindEnemy(obj)
	if not target then
		target = H.storyFindNpc({ "Bandit", "Bandits" })
	end
	local pos = target and H.storyPos(target) or nil
	local _, root = H.getChar()
	if pos and root and H.flags.storyTravel and H.dist(root.Position, pos) > 25 then
		H.storyTeleportNear(pos, 18)
	end
	if pos and root and H.dist(root.Position, pos) <= 30 then
		H.storyMarkDone()
	end
	H.setStatus("storyStatus", "Ouvindo a conversa...")
end

function H.storyDoSail(obj)
	local boat = H.storyFindBoat()
	local _, root = H.getChar()
	if boat then
		local pos = H.storyPos(boat)
		if pos and root and H.flags.storyTravel and H.dist(root.Position, pos) > 12 then
			H.storyTeleportNear(pos, 4)
		end
		if H.storyHasPrompt(boat) and H.promptIn(boat) then
			H.storyMarkDone()
		end
		if H.storyClickDetector(boat) then
			H.storyMarkDone()
		end
		H.setStatus("storyStatus", "Barco: " .. tostring(boat.Name))
	else
		local seller = H.storyFindNpc({ "Boat Seller", "Shipwright", "Ferry" })
		if seller then
			local pos = H.storyPos(seller)
			if pos and root and H.flags.storyTravel and H.dist(root.Position, pos) > 10 then
				H.storyTeleportNear(pos, 4)
			end
			if H.storyHasPrompt(seller) and H.promptIn(seller) then
				H.storyMarkDone()
			end
			if H.storyClickDetector(seller) then
				H.storyMarkDone()
			end
			H.setStatus("storyStatus", "Falando com o vendedor de barco...")
		else
			H.setStatus("storyStatus", "Procurando barco...")
		end
	end
	if H.story.tracker and H.story.tracker.step >= 2 then
		H.storyMarkDone()
	end
end

function H.storyDoTravel(obj)
	local st = H.story
	local marker = H.storyFindMarker()
	local targetPos = marker and H.storyPos(marker) or nil
	local ch = H.storyRoute[st.routeIndex]
	if not targetPos and ch then
		targetPos = st.anchors[H.storyAnchorKey(ch)]
	end
	if targetPos then
		H.storySaveAnchor(targetPos)
		local _, root = H.getChar()
		if root and H.flags.storyTravel and H.dist(root.Position, targetPos) > 12 then
			H.storyTeleportNear(targetPos, 6)
		elseif root and H.dist(root.Position, targetPos) <= 16 then
			H.storyMarkDone()
		end
		if marker then
			H.promptIn(marker)
			H.storyClickDetector(marker)
		end
		H.setStatus("storyStatus", "Indo para o objetivo...")
	else
		H.setStatus("storyStatus", "Procurando marcador da história...")
	end
	H.storyFireNamed({ "storytravel", "storyobjective", "questtravel" })
end

function H.storyDoWait(obj)
	H.storyMarkDone()
	H.setStatus("storyStatus", "Aguardando sequência da história...")
end

function H.storyFallbackAdvance()
	local st = H.story
	local ch = H.storyRoute[st.routeIndex]
	if not ch then
		return
	end
	if st.stepIndex < #ch.steps then
		st.stepIndex = st.stepIndex + 1
		st.objective = ch.steps[st.stepIndex]
	else
		H.storyNextChapter(true)
		return
	end
	st.total = #ch.steps
	st.actionDoneAt = nil
	st.fallbackAt = nil
	st.npcTarget = nil
	st.combatTarget = nil
	st.objTarget = nil
	st.combatStarted = nil
	st.combatKills = nil
	H.storyOnStepChanged()
end

function H.storyOnStepChanged()
	local st = H.story
	local ch = H.storyRoute[st.routeIndex]
	if not ch then
		return
	end
	st.stepIndex = tonumber(st.stepIndex) or 1
	st.total = math.max(tonumber(st.total) or #ch.steps, #ch.steps)
	st.stepIndex = math.max(1, math.min(st.stepIndex, st.total))
	st.objective = st.objective or ch.steps[st.stepIndex] or ch.steps[#ch.steps]
	st.act = H.storyClassify(st.objective)
	st.lastAction = 0
	st.actionDoneAt = nil
	st.fallbackAt = nil
	st.npcTarget = nil
	st.npcAt = nil
	st.combatTarget = nil
	st.combatStarted = nil
	st.combatKills = nil
	st.objTarget = nil
	st.objAt = nil
	st.enemyCache = nil
	st.npcCache = nil
	st.objCache = nil
	st.boatCache = nil
	st.markerCache = nil
	st.equippedAt = 0
	st.actionStarted = os.clock()
	local now = os.clock()
	if now - (st.lastNotify or 0) > 2 then
		st.lastNotify = now
		H.notify("História " .. ch.title .. " • " .. st.stepIndex .. "/" .. st.total .. ": " .. tostring(st.objective), H.accent)
	end
	H.storyUpdateStatus()
end

function H.storyComplete()
	local st = H.story
	if st.done then
		return
	end
	st.done = true
	H.flags.autoStory = false
	H.storySyncSwitch()
	H.setStatus("storyStatus", "Rota concluída!")
	H.notify("Story Mode concluído: Solmar 1-4, Ilha Proibida 1-5 e Circus Town 1.", H.colors.green)
end

function H.storySkip()
	local st = H.story
	local ch = H.storyRoute[st.routeIndex]
	if not ch then
		return
	end
	local lockIsland, lockChapter, lockStep = ch.island, ch.chapter, st.stepIndex
	if st.tracker and st.tracker.island == ch.island and st.tracker.chapter == ch.chapter then
		lockStep = st.tracker.step
	end
	st.skipLock = { island = lockIsland, chapter = lockChapter, step = lockStep, expires = os.clock() + 20 }
	st.chapterLock = nil
	st.ignoreTrackerUntil = os.clock() + 20
	st.actionDoneAt = nil
	st.fallbackAt = nil
	if st.stepIndex < #ch.steps then
		st.stepIndex = st.stepIndex + 1
		st.objective = ch.steps[st.stepIndex]
		st.total = #ch.steps
		H.storyOnStepChanged()
		H.notify("Etapa pulada: " .. tostring(st.objective), H.colors.yellow)
	else
		H.storyNextChapter()
	end
end

function H.storyNextChapter(quiet)
	local st = H.story
	local old = H.storyRoute[st.routeIndex]
	if st.routeIndex < #H.storyRoute then
		st.routeIndex = st.routeIndex + 1
	else
		H.storyComplete()
		return
	end
	if old then
		st.chapterLock = { island = old.island, chapter = old.chapter, expires = os.clock() + 30 }
	end
	st.skipLock = nil
	local ch = H.storyRoute[st.routeIndex]
	st.stepIndex = 1
	st.total = #ch.steps
	st.objective = ch.steps[1]
	st.ignoreTrackerUntil = os.clock() + 15
	H.storyOnStepChanged()
	if not quiet then
		H.notify("Capítulo: " .. ch.title, H.accent)
	end
end

function H.storyReset()
	local st = H.story
	st.done = false
	st.routeIndex = H.storyRangeStart()
	local ch = H.storyRoute[st.routeIndex]
	st.stepIndex = 1
	st.total = ch and #ch.steps or 1
	st.objective = ch and ch.steps[1] or nil
	st.ignoreTrackerUntil = os.clock() + 10
	st.tracker = nil
	st.trackerObj = nil
	st.anchors = {}
	st.skipLock = nil
	st.chapterLock = nil
	H.storyOnStepChanged()
	H.storySyncSwitch()
	H.notify("Rota reiniciada em " .. (ch and ch.title or "--"), H.accent)
end

function H.storyUpdateStatus()
	local st = H.story
	local ch = H.storyRoute[st.routeIndex]
	local obj = st.objective or (ch and ch.steps[st.stepIndex]) or "--"
	local label = H.storyActLabel[st.act] or "Aguardando"
	if not H.flags.autoStory then
		H.setStatus("storyStatus", "Desligado")
	elseif st.done then
		H.setStatus("storyStatus", "Rota concluída!")
	elseif ch and not H.storyInRange(ch) then
		H.setStatus("storyStatus", "Fora da rota escolhida")
	else
		H.setStatus("storyStatus", label .. (st.tracker and " • tracker OK" or " • sem tracker"))
	end
	H.setStatus("storyIsland", ch and (ch.title .. " • " .. ch.island) or "--")
	H.setStatus("storyStep", string.format("%d/%d • %s", st.stepIndex or 0, st.total or (ch and #ch.steps or 0), tostring(obj)))
	H.setStatus("mapStatus", "Selecionada: " .. tostring(H.selectedMapIsland or H.values.mapIsland or "--"))
end

function H.doStory()
	local st = H.story
	if not st then
		return false
	end
	if not H.flags.autoStory then
		st.active = false
		return false
	end
	local _, root = H.getChar()
	if not root then
		H.setStatus("storyStatus", "Sem personagem")
		return true
	end
	st.active = true
	local now = os.clock()
	local tr = H.storyUpdateTracker()
	if tr then
		if st.skipLock then
			if now > (st.skipLock.expires or 0) then
				st.skipLock = nil
			elseif st.skipLock.island == tr.island and st.skipLock.chapter == tr.chapter and st.skipLock.step == tr.step then
				tr = nil
			else
				st.skipLock = nil
			end
		end
	end
	if tr and st.chapterLock then
		if now > (st.chapterLock.expires or 0) then
			st.chapterLock = nil
		elseif st.chapterLock.island == tr.island and st.chapterLock.chapter == tr.chapter then
			tr = nil
		else
			st.chapterLock = nil
		end
	end
	if tr then
		local ci = H.storyFindChapter(tr.island, tr.chapter)
		if ci then
			if now > (st.ignoreTrackerUntil or 0) then
				local sameStep = (st.routeIndex == ci) and (st.stepIndex == tr.step)
				local keyChanged = H.storyObjectiveKey(st.objective) ~= H.storyObjectiveKey(tr.objective)
				st.routeIndex = ci
				st.stepIndex = tr.step
				st.total = tr.total
				st.objective = tr.objective
				if not sameStep then
					H.storyOnStepChanged()
				elseif keyChanged then
					st.act = H.storyClassify(tr.objective)
					st.npcTarget = nil
					st.combatTarget = nil
					st.objTarget = nil
					st.actionStarted = now
					H.storyUpdateStatus()
				end
			end
		elseif H.storyBeyondRoute(tr.island, tr.chapter) then
			H.storyComplete()
			return true
		else
			H.setStatus("storyStatus", "Capítulo fora da rota: " .. tostring(tr.island) .. " " .. tostring(tr.chapter))
			return true
		end
	end
	local ch = H.storyRoute[st.routeIndex]
	if not ch then
		H.storyComplete()
		return true
	end
	if not H.storyInRange(ch) then
		H.setStatus("storyStatus", "Fora da rota escolhida")
		H.storyUpdateStatus()
		return true
	end
	if not st.objective then
		st.objective = ch.steps[st.stepIndex] or ""
		st.total = #ch.steps
	end
	if st.done then
		H.setStatus("storyStatus", "Rota concluída")
		return true
	end
	local act = H.storyClassify(st.objective)
	st.act = act
	st.actionStarted = st.actionStarted or now
	if not tr and not st.actionDoneAt then
		local limit = 0
		if act == "fight" then
			limit = 60
		elseif act ~= "wait" then
			limit = 20
		end
		if limit > 0 and now - st.actionStarted > limit then
			H.storyMarkDone()
		end
	end
	if now - (st.lastAction or 0) >= H.storyInterval() then
		st.lastAction = now
		if act == "talk" then
			H.storyDoTalk(st.objective)
		elseif act == "fight" then
			H.storyDoFight(st.objective)
		elseif act == "collect" then
			H.storyDoCollect(st.objective)
		elseif act == "listen" then
			H.storyDoListen(st.objective)
		elseif act == "sail" then
			H.storyDoSail(st.objective)
		elseif act == "travel" then
			H.storyDoTravel(st.objective)
		elseif act == "wait" then
			H.storyDoWait(st.objective)
		else
			H.storyDoInteract(st.objective)
		end
	end
	if not tr and st.actionDoneAt and now - st.actionDoneAt > 8 then
		if not st.fallbackAt or now - st.fallbackAt > 3 then
			st.fallbackAt = now
			H.storyFallbackAdvance()
		end
	end
	if st.routeIndex == #H.storyRoute and st.stepIndex >= (st.total or 1) and not tr and now - (st.lastSeenAt or now) > 30 then
		H.storyComplete()
	end
	H.storyUpdateStatus()
	return true
end

function H.selectMapIsland(name, doTeleport)
	name = tostring(name or "")
	if name == "" or name == "--" then
		return
	end
	H.selectedMapIsland = name
	H.values.mapIsland = name
	H.setStatus("mapStatus", "Selecionada: " .. name)
	if doTeleport and H.flags.mapTapTp then
		H.mapTeleport(name)
	end
	if H.currentTab == "mapa" and H.renderTab then
		H.renderTab("mapa")
	end
end

function H.mapTeleport(name)
	name = tostring(name or H.selectedMapIsland or H.values.mapIsland or "")
	if name == "" or name == "--" then
		H.notify("Escolha uma ilha.", H.colors.red)
		return
	end
	H.selectedMapIsland = name
	H.values.mapIsland = name
	H.setStatus("mapStatus", "Teleportando: " .. name)
	local aliases = H.mapAliases[name] or { name }
	for _, alias in ipairs(aliases) do
		local model = H.findModelByName(alias)
		local pos = H.storyPos(model)
		if pos then
			H.teleportTo(pos)
			H.notify("Teleportado para " .. name, H.colors.green)
			return
		end
	end
	H.fire("teleport", name)
	H.notify("Ilha não encontrada no mapa. Pedido enviado.", H.colors.yellow)
end

function H.storyInit()
	local st = H.story
	st.routeIndex = H.storyRangeStart()
	local ch = H.storyRoute[st.routeIndex]
	st.stepIndex = 1
	st.total = ch and #ch.steps or 1
	st.objective = ch and ch.steps[1] or nil
	st.act = st.objective and H.storyClassify(st.objective) or "idle"
	st.actionStarted = os.clock()
	st.done = false
	st.skipLock = nil
	st.chapterLock = nil
	st.actionDoneAt = nil
	st.fallbackAt = nil
	st.npcTarget = nil
	st.npcAt = nil
	st.combatTarget = nil
	st.combatStarted = nil
	st.objTarget = nil
	st.objAt = nil
	st.missingSince = nil
	if type(H.values.mapIsland) == "string" and H.values.mapIsland ~= "" then
		H.selectedMapIsland = H.values.mapIsland
	end
end

H.storyInit()

