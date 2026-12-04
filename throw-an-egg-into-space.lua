-- ============================================================================
--  STAR BABY  |  Throw An Egg Into Space  (v10)
--  Script ORIGINAL de STAR BABY para el juego Throw An Egg Into Space.
--  NO es Sena Hub ni Cookies Hub: codigo nuevo, hecho para Brandon.
--
--  COMO SE USA (Delta):
--    1. Entra al juego Throw An Egg Into Space.
--    2. Pega este script en Delta y dale a Execute.
--    3. Prende los botones que quieras. La ventana se arrastra desde la
--       barra de arriba.
--
--  ESTADO: LA GRANJA FUNCIONA EN JUEGO (Brandon la probo 2026-12-03).
--  La v10 es la v9 con toda la interfaz en español (la granja y el espía no se tocaron). La v9 fue la v8 con el ESPÍA integrado como una seccion mas:
--  escucha las llamadas que el juego manda al servidor (Remotes.Act)
--  con un gancho __namecall y las anota en una lista en pantalla y
--  en el archivo StarBabySpy.txt. Con esa lista Muse pone los nombres
--  reales de las acciones PRONTO en la siguiente version y empiezan
--  a servir de verdad. Todo en blanco y negro, sin fotos, sin marca
--  Sena, sin morado, sin verde. La granja NO se toco. El HUB no se toco.
--
--  COMO SE USA EL ESPÍA:
--    1. Abre la seccion Espía (abajo de Economía).
--    2. Toca en el menu del juego: Vender una mascota, Mejorar la
--       barra, Comprar un espacio del corral, Comprar un trail,
--       Reclamar el diario y el cofre gratis.
--    3. Mandame una captura de la lista del Espía.
--  Las llamadas normales del juego (bench, hatch, equipBest,
--  collectAll) tambien van a aparecer - eso es normal, no las borres.
--
--  LO QUE HACE (funciona de verdad):
--    * Tiro Automático: tira el huevo con el medidor en PERFECTO siempre.
--    * Curl Automático: se sube a la barra de curl y la fuerza sube sola.
--    * Boost Automático: revienta la burbuja x2 de fuerza cuando sale.
--    * Equipar Mejores: equipa tus mejores mascotas.
--    * Eclosión Automática: abre los huevos del nido cuando ya estan listos.
--    * Recoger Dinero Auto: recoge el dinero del corral.
--    * Anti AFK: no te saca por estar quieto.
--
--  "PRONTO" (no hacen nada todavia, a proposito):
--    Zona Objetivo, Saltar Revelación, Recoger Regalos Auto,
--    todo Venta Automática (filtros, Vender Menos De, Coincidencias),
--    Reservar Dinero, Mejorar Barra de Curl Auto, Comprar Espacio de
--    Corral Auto, Trail, Comprar / Usar, Comprar Mejor Trail Auto,
--    Reclamo Automático. No se inventaron: los nombres de las acciones
--    del servidor para vender, mejorar la barra, comprar espacio en
--    el corral, comprar trails y reclamar recompensas NO aparecen en
--    ninguna fuente publica (el Cookies Hub de referencia no menciona
--    sell/upgrade/claim/buy/trail ni una sola vez, y el loader de
--    Sena es ofuscado e ilegible). Se agregan cuando se confirmen
--    esos nombres dentro del juego, con el Delta remote spy mientras
--    se tocan los botones de Vender / Mejorar / Comprar / Reclamar
--    en el menu del juego.
-- ============================================================================

if _G.StarBabyThrowEgg and _G.StarBabyThrowEgg.Unload then
	pcall(_G.StarBabyThrowEgg.Unload)
end

-- Solo funciona en Throw An Egg Into Space
if game.PlaceId ~= 128516664027669 then
	warn("[STAR BABY] Este script es solo para Throw An Egg Into Space.")
	return
end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

if not game:IsLoaded() then game.Loaded:Wait() end

-- El juego guarda su logica de tiro en TossClient y casi todo pasa por
-- un solo control remoto: ReplicatedStorage.Remotes.Act
local tossClient = lp:WaitForChild("PlayerScripts"):WaitForChild("TossClient", 20)
local remotes = RS:WaitForChild("Remotes", 20)
local Act = remotes and remotes:FindFirstChild("Act")
if not (tossClient and Act) then
	warn("[STAR BABY] No es Throw An Egg Into Space (falta TossClient o Remotes.Act).")
	return
end

local State, Toss, Config
pcall(function() State = require(tossClient:WaitForChild("State", 10)) end)
pcall(function() Toss = require(tossClient:WaitForChild("Toss", 10)) end)
pcall(function() Config = require(RS.Shared.Config) end)
if not (State and Toss) then
	warn("[STAR BABY] No se pudo cargar State / Toss del juego.")
	return
end

local alive = true
local S = {
	AutoToss = false,   -- tirar huevos
	AutoPerfect = true, -- todos los tiros en PERFECTO
	AutoCurl = false,   -- subirse a la barra de curl
	AutoBoost = true,   -- reventar la burbuja x2
	AutoEquip = false,  -- equipar mejores mascotas
	AutoHatch = false,  -- abrir huevos listos del nido
	AutoCollect = false,-- recoger dinero del corral
	AntiAFK = true,
	Spy = true,         -- anotar las llamadas del juego (sección Espía)
	CurlSeconds = 30,   -- segundos en la barra entre tiros (ajuste)
}
local THROW_COUNT = 3  -- huevos que tira antes de volver a la barra

-- ============================================================================
--  Ayudas
-- ============================================================================
local function fire(...) pcall(Act.FireServer, Act, ...) end
local function myRoot()
	local c = lp.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function myHum()
	local c = lp.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h and h.Health > 0 then return h end
end
local function data() return State.data end
local function cash() local d = data() return d and d.Cash or 0 end
local function strength()
	return tonumber(lp:GetAttribute("Strength")) or (data() and data().Strength) or 0
end
local function tosses() local d = data() return d and d.Tosses or 0 end
local function myPlot()
	local plots = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Plots")
	return plots and plots:FindFirstChild("Plot" .. tostring(lp:GetAttribute("Plot")))
end
local function benching() return lp:GetAttribute("Benching") == true end
local function bagFull()
	local d = data()
	if not d then return false end
	if Config and Config.bagFull then
		local ok, full = pcall(Config.bagFull, d)
		if ok then return full end
	end
	return false
end
local function short(n)
	n = tonumber(n) or 0
	local units = { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
	for _, u in ipairs(units) do
		if math.abs(n) >= u[1] then return ("%.2f%s"):format(n / u[1], u[2]) end
	end
	return tostring(math.floor(n))
end
local function every(seconds, fn)
	task.spawn(function()
		while alive do
			local ok, err = pcall(fn)
			if not ok then warn("[STAR BABY] " .. tostring(err)) end
			task.wait(seconds)
		end
	end)
end

-- ============================================================================
--  Granja: curl y tiros (se alternan cuando ambos estan prendidos)
-- ============================================================================
local farm = { phase = "curl", phaseStart = os.clock(), phaseTosses = tosses(), note = "-" }
local perfectTosses = 0  -- tiros en PERFECTO en esta sesion (se ven en Inicio)
local lastBench = 0

local function goToBench()
	local plot, root = myPlot(), myRoot()
	local base = plot and plot:FindFirstChild("Curl") and plot.Curl:FindFirstChild("Base")
	if not (base and root) then return false end
	if (root.Position - base.Position).Magnitude > 8 then
		root.CFrame = CFrame.new(base.Position + Vector3.new(0, 4, 0))
		task.wait(0.6)
	end
	return true
end

local function wantPhase()
	if S.AutoCurl and S.AutoToss then
		local now = os.clock()
		if farm.phase == "curl" and now - farm.phaseStart >= S.CurlSeconds then
			farm.phase, farm.phaseStart, farm.phaseTosses = "toss", now, tosses()
		elseif farm.phase == "toss" and tosses() - farm.phaseTosses >= THROW_COUNT and not State.run then
			farm.phase, farm.phaseStart = "curl", now
		end
		return farm.phase
	end
	if S.AutoCurl then return "curl" end
	if S.AutoToss then return "toss" end
end

every(0.5, function()
	-- El mismo interruptor de PERFECTO que usa el juego: el medidor se
	-- para arriba siempre, con el tiempo normal de un buen tiro.
	State.autoPerfect = alive and S.AutoPerfect or false
	local phase = wantPhase()
	if not phase or not myHum() then return end
	local now = os.clock()
	if phase == "curl" then
		if benching() then farm.note = "En la barra (fuerza subiendo)" return end
		if now - lastBench < 3 then return end
		lastBench = now
		if goToBench() then fire("bench", true) farm.note = "Subiendo a la barra" end
	else
		if benching() then
			if now - lastBench >= 3 then lastBench = now fire("bench", false) end
			farm.note = "Bajando de la barra para tirar"
			return
		end
		if bagFull() then
			farm.note = "Bolsa llena: equipa o vende mascotas"
			if S.AutoEquip then fire("equipBest") end
			return
		end
		if Toss.canStart() and Toss.begin(true) then
			farm.note = "Tirando (PERFECTO)"
			perfectTosses = perfectTosses + 1
		end
	end
end)

-- Burbuja x2: sale mientras estas en la barra, se revienta sola
local lastBubble = 0
every(0.3, function()
	if not S.AutoBoost then return end
	local id = lp:GetAttribute("CurlBubble") or 0
	if id == 0 or id == lastBubble or not benching() then return end
	lastBubble = id
	task.wait(0.4 + math.random() * 0.8)
	if alive and benching() and lp:GetAttribute("CurlBubble") == id then
		fire("curlBoost", id)
	end
end)

-- ============================================================================
--  Mascotas y dinero
-- ============================================================================
local hatched, equips, hatchAt = 0, 0, {}
every(2, function()
	if not S.AutoHatch then return end
	local plot = myPlot()
	local slots = plot and plot:FindFirstChild("Slots")
	local now = Workspace:GetServerTimeNow()
	for _, slot in ipairs(slots and slots:GetChildren() or {}) do
		local n = tonumber(slot.Name:match("%d+"))
		local ready = slot:GetAttribute("ReadyAt")
		if n and slot:GetAttribute("State") == "egg" and ready and now >= ready
			and os.clock() - (hatchAt[n] or 0) > 5 then
			hatchAt[n] = os.clock()
			fire("hatch", n)
			hatched = hatched + 1
			task.wait(0.3)
		end
	end
end)

local lastEquip = 0
every(1, function()
	if not S.AutoEquip or os.clock() - lastEquip < 30 then return end
	lastEquip = os.clock()
	fire("equipBest")
	equips = equips + 1
end)

every(10, function()
	if S.AutoCollect then fire("collectAll") end
end)

-- ============================================================================
--  Anti AFK: el juego te marca ausente a los 60 s sin tocar nada
-- ============================================================================
every(50, function()
	if not S.AntiAFK then return end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end)

-- ============================================================================
--  Ventana STAR BABY — estilo SENA HUB (grupos + tarjetas + buscador),
--  solo blanco y negro, sin fotos, sin enlaces, sin marca Sena.
--  La granja NO se toco: esta seccion es solo la interfaz.
-- ============================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "STAR BABY"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = lp:WaitForChild("PlayerGui")

local WIN_W, WIN_H, SIDE_W = 500, 320, 120
local CONTENT_W = WIN_W - SIDE_W -- 380

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, WIN_W, 0, WIN_H)
main.Position = UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2)
main.BackgroundColor3 = Color3.new(0, 0, 0)
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.new(1, 1, 1)
mainStroke.Thickness = 2

-- Ayudas de interfaz
local WHITE = Color3.new(1, 1, 1)
local GRAY = Color3.new(0.75, 0.75, 0.75)
local DIM = Color3.new(0.55, 0.55, 0.55)
local ROW_BG = Color3.new(0.15, 0.15, 0.15)
local CARD_BG = Color3.new(0.12, 0.12, 0.12)

local function label(parent, text, size, color, font, x, y, w, h)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(0, w, 0, h)
	l.Position = UDim2.new(0, x, 0, y)
	l.BackgroundTransparency = 1
	l.Font = font or Enum.Font.Gotham
	l.TextSize = size
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.TextColor3 = color
	l.Text = text
	l.Parent = parent
	return l
end

local function card(parent, x, y, w, h, r)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(0, w, 0, h)
	f.Position = UDim2.new(0, x, 0, y)
	f.BackgroundColor3 = CARD_BG
	f.BorderSizePixel = 0
	f.Parent = parent
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, r or 10)
	return f
end

-- Estrellas titilando de fondo (como el hub): "★" blancas en posiciones
-- al azar dentro de la region. Se crean ANTES que los botones/texto
-- para que queden DETRAS de ellos. El parpadeo usa every() y se apaga
-- solo cuando se descarga el script (alive = false).
local stars = {}
local function makeStars(parentFrame, count)
	for i = 1, count do
		local size = math.random(6, 11)
		local s = Instance.new("TextLabel")
		s.Size = UDim2.new(0, size, 0, size)
		s.Position = UDim2.new(math.random(), 0, math.random(), 0)
		s.BackgroundTransparency = 1
		s.Font = Enum.Font.GothamBold
		s.TextSize = size
		s.TextColor3 = WHITE
		s.Text = "★"
		s.TextTransparency = 0.5 + math.random() * 0.3
		s.Active = false
		s.Parent = parentFrame
		stars[#stars + 1] = s
	end
end

-- Funciones de interfaz que se asignan mas abajo (las usan los
-- constructores de tarjetas antes de existir como codigo)
local refreshAll, applyFilter, showSection
local currentSection = "Inicio"
local groups = {}
local navBtns, navBadges = {}, {}
local sections = {}
local sectionKeys = {
	Inicio = {},
	Tiros = { "AutoToss", "AutoCurl", "AutoBoost" },
	Mascotas = { "AutoEquip", "AutoHatch" },
	["Economía"] = { "AutoCollect" },
	["Espía"] = {},
}
local orderCount = { Tiros = 0, Mascotas = 0, ["Economía"] = 0 }

-- Barra lateral
local side = Instance.new("Frame")
side.Name = "Sidebar"
side.Size = UDim2.new(0, SIDE_W, 0, WIN_H)
side.Position = UDim2.new(0, 0, 0, 0)
side.BackgroundColor3 = Color3.new(0.07, 0.07, 0.07)
side.BorderSizePixel = 0
side.ClipsDescendants = true
side.Parent = main
-- Esquinas redondas propias (como el hub): sin esto el lado izquierdo
-- de la ventana se ve cuadrado y el derecho redondo, porque el
-- ClipsDescendants de la ventana no recorta las esquinas de los hijos.
local sideCorner = Instance.new("UICorner")
sideCorner.CornerRadius = UDim.new(0, 12)
sideCorner.Parent = side
makeStars(side, 10)

-- Logo: estrella grande + STAR BABY + nombre del juego
local logoStar = label(side, "★", 22, WHITE, Enum.Font.GothamBold, 0, 8, 120, 28)
logoStar.TextXAlignment = Enum.TextXAlignment.Center
local sideTitle = label(side, "STAR BABY", 14, WHITE, Enum.Font.GothamBold, 0, 36, 120, 18)
sideTitle.TextXAlignment = Enum.TextXAlignment.Center
local sideSub = label(side, "Throw An Egg Into Space", 10, GRAY, Enum.Font.Gotham, 0, 54, 120, 24)
sideSub.TextXAlignment = Enum.TextXAlignment.Center
sideSub.TextWrapped = true
sideSub.TextYAlignment = Enum.TextYAlignment.Top

label(side, "PRINCIPAL", 10, GRAY, Enum.Font.GothamBold, 12, 92, 100, 16)

-- Divisor + chip de usuario al fondo de la barra lateral
local div = Instance.new("Frame")
div.Size = UDim2.new(0, 96, 0, 1)
div.Position = UDim2.new(0, 12, 0, 280)
div.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
div.BorderSizePixel = 0
div.Parent = side
local chipFallback = label(side, "★", 16, DIM, Enum.Font.GothamBold, 10, 286, 28, 28)
chipFallback.TextXAlignment = Enum.TextXAlignment.Center
chipFallback.TextYAlignment = Enum.TextYAlignment.Center
local chipAvatar = Instance.new("ImageLabel")
chipAvatar.Size = UDim2.new(0, 28, 0, 28)
chipAvatar.Position = UDim2.new(0, 10, 0, 286)
chipAvatar.BackgroundTransparency = 1
chipAvatar.Parent = side
Instance.new("UICorner", chipAvatar).CornerRadius = UDim.new(0, 8)
task.spawn(function()
	local ok, thumb = pcall(Players.GetUserThumbnailAsync, Players, lp.UserId,
		Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	if ok and thumb then chipAvatar.Image = thumb end
end)
local chipName = label(side, lp.Name, 11, WHITE, Enum.Font.GothamBold, 44, 286, 70, 14)
chipName.TextTruncate = Enum.TextTruncate.AtEnd
local chipSub = label(side, "★ 60 FPS", 9, GRAY, Enum.Font.Gotham, 44, 300, 70, 12)
chipSub.TextTruncate = Enum.TextTruncate.AtEnd

-- Area de contenido
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(0, CONTENT_W, 0, WIN_H)
content.Position = UDim2.new(0, SIDE_W, 0, 0)
content.BackgroundTransparency = 1
content.Parent = main
makeStars(content, 20)

-- Titilan: cada 0.25 s cambian unas cuantas estrellas al azar
every(0.25, function()
	for _ = 1, 3 do
		local s = stars[math.random(#stars)]
		if s and s.Parent then
			s.TextTransparency = 0.3 + math.random() * 0.6
		end
	end
end)

-- Barra superior: titulo + pastilla de activos + buscador + X
local sectionTitle = label(content, "Inicio", 16, WHITE, Enum.Font.GothamBold, 10, 8, 150, 24)

local onPill = Instance.new("TextLabel")
onPill.Name = "OnPill"
onPill.Size = UDim2.new(0, 80, 0, 24)
onPill.Position = UDim2.new(0, 166, 0, 8)
onPill.BackgroundColor3 = WHITE
onPill.Font = Enum.Font.GothamBold
onPill.TextSize = 12
onPill.TextColor3 = Color3.new(0, 0, 0)
onPill.Text = "● 0 ACTIVOS"
onPill.Parent = content
Instance.new("UICorner", onPill).CornerRadius = UDim.new(0, 8)

local searchBox = Instance.new("TextBox")
searchBox.Name = "Search"
searchBox.Size = UDim2.new(0, 84, 0, 24)
searchBox.Position = UDim2.new(0, 252, 0, 8)
searchBox.BackgroundColor3 = ROW_BG
searchBox.BorderSizePixel = 0
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.TextColor3 = WHITE
searchBox.PlaceholderText = "  Buscar"
searchBox.PlaceholderColor3 = DIM
searchBox.Text = ""
searchBox.ClearTextOnFocus = false
searchBox.Parent = content
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 8)
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	applyFilter()
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(0, 346, 0, 8)
closeBtn.BackgroundColor3 = WHITE
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.new(0, 0, 0)
closeBtn.Text = "X"
closeBtn.Parent = content
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 52, 0, 44)
miniBtn.Position = UDim2.new(0, 12, 0, 100)
miniBtn.BackgroundColor3 = Color3.new(0, 0, 0)
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextSize = 20
miniBtn.TextColor3 = WHITE
miniBtn.Text = "★"
miniBtn.Visible = false
miniBtn.Parent = gui
Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 10)
local miniStroke = Instance.new("UIStroke", miniBtn)
miniStroke.Color = WHITE
miniStroke.Thickness = 2

-- Contador de funciones prendidas
local TOGGLE_KEYS = { "AutoToss", "AutoCurl", "AutoBoost", "AutoEquip", "AutoHatch", "AutoCollect" }
local function countOn()
	local n = 0
	for _, k in ipairs(TOGGLE_KEYS) do
		if S[k] then n = n + 1 end
	end
	return n
end
local function refreshOnPill()
	onPill.Text = "● " .. tostring(countOn()) .. " ACTIVOS"
end

-- Secciones: Inicio es un Frame normal (igual que en la v6); Tiros, Mascotas
-- y Economía son ScrollingFrames con grupos y tarjetas
local function newSection(name)
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = UDim2.new(0, CONTENT_W, 0, WIN_H - 40)
	f.Position = UDim2.new(0, 0, 0, 40)
	f.BackgroundTransparency = 1
	f.Visible = false
	f.Parent = content
	sections[name] = f
	return f
end
local function newScrollSection(name)
	local f = Instance.new("ScrollingFrame")
	f.Name = name
	f.Size = UDim2.new(0, CONTENT_W, 0, WIN_H - 40)
	f.Position = UDim2.new(0, 0, 0, 40)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ScrollingDirection = Enum.ScrollingDirection.Y
	f.ScrollBarThickness = 4
	f.ScrollBarImageColor3 = Color3.new(0.5, 0.5, 0.5)
	f.AutomaticCanvasSize = Enum.AutomaticSize.Y
	f.CanvasSize = UDim2.new(0, 0, 0, 0)
	f.Visible = false
	f.Parent = content
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 16)
	pad.PaddingRight = UDim.new(0, 16)
	pad.PaddingTop = UDim.new(0, 0)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = f
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = f
	sections[name] = f
	return f
end
local homeSec = newSection("Inicio")
local tossSec = newScrollSection("Tiros")
local petsSec = newScrollSection("Mascotas")
local econSec = newScrollSection("Economía")
local spySec = newSection("Espía")

-- Espía: escucha las llamadas que el juego manda al servidor y las anota
-- (para descubrir los nombres reales de las acciones PRONTO). Solo anota,
-- nunca bloquea ni cambia las llamadas.
local spyHooked = false
local seen = {}    -- lineas ya anotadas (para no repetir)
local uiLines = {} -- etiquetas de la lista
local MAX_LINES = 40

-- Modulos del juego (arriba de la lista, para saber que existe)
local modsText = "Módulos: no se encontró TossClient"
pcall(function()
	local tc = lp:WaitForChild("PlayerScripts"):FindFirstChild("TossClient")
	if tc then
		local names = {}
		for _, ch in ipairs(tc:GetChildren()) do names[#names + 1] = ch.Name end
		if #names > 0 then modsText = "Módulos: " .. table.concat(names, ", ") end
	end
end)

local statusCard = card(spySec, 12, 0, 356, 30, 8)
local statusLabel = label(statusCard, "● ESPÍA ACTIVO - toca los botones del juego", 12, WHITE, Enum.Font.GothamBold, 12, 0, 332, 30)
local modsLabel = label(spySec, modsText, 11, GRAY, Enum.Font.Gotham, 12, 36, 356, 16)
modsLabel.TextTruncate = Enum.TextTruncate.AtEnd

-- Tarjeta del interruptor del Espía
local spyCard = card(spySec, 12, 56, 356, 44)
label(spyCard, "Espía", 13, WHITE, Enum.Font.GothamBold, 12, 8, 280, 18)
label(spyCard, "Anota las llamadas del juego para descubrir las PRONTO.", 11, GRAY, Enum.Font.Gotham, 12, 28, 280, 14)
local spyBtn = Instance.new("TextButton")
spyBtn.Size = UDim2.new(0, 26, 0, 26)
spyBtn.Position = UDim2.new(0, 318, 0, 9)
spyBtn.Font = Enum.Font.GothamBold
spyBtn.TextSize = 16
spyBtn.Text = ""
spyBtn.AutoButtonColor = false
spyBtn.Parent = spyCard
Instance.new("UICorner", spyBtn).CornerRadius = UDim.new(0, 8)
local spyStroke = Instance.new("UIStroke", spyBtn)
spyStroke.Color = Color3.new(0.4, 0.4, 0.4)
spyStroke.Thickness = 1
local function paintSpy()
	if S.Spy then
		spyBtn.BackgroundColor3 = WHITE
		spyStroke.Enabled = false
	else
		spyBtn.BackgroundColor3 = Color3.new(0.25, 0.25, 0.25)
		spyStroke.Enabled = true
	end
end
spyBtn.MouseButton1Click:Connect(function()
	S.Spy = not S.Spy
	paintSpy()
	if spyHooked then
		statusLabel.Text = S.Spy and "● ESPÍA ACTIVO - toca los botones del juego" or "Espía apagado"
	end
end)
paintSpy()

-- Lista de llamadas (con scroll)
local spyList = Instance.new("ScrollingFrame")
spyList.Size = UDim2.new(0, 356, 0, 120)
spyList.Position = UDim2.new(0, 12, 0, 108)
spyList.BackgroundColor3 = Color3.new(0.12, 0.12, 0.12)
spyList.BorderSizePixel = 0
spyList.ScrollingDirection = Enum.ScrollingDirection.Y
spyList.ScrollBarThickness = 4
spyList.ScrollBarImageColor3 = Color3.new(0.5, 0.5, 0.5)
spyList.AutomaticCanvasSize = Enum.AutomaticSize.Y
spyList.CanvasSize = UDim2.new(0, 0, 0, 0)
spyList.Parent = spySec
Instance.new("UICorner", spyList).CornerRadius = UDim.new(0, 8)
local spyLayout = Instance.new("UIListLayout")
spyLayout.Padding = UDim.new(0, 2)
spyLayout.SortOrder = Enum.SortOrder.LayoutOrder
spyLayout.Parent = spyList

local spyClearBtn = Instance.new("TextButton")
spyClearBtn.Size = UDim2.new(0, 356, 0, 30)
spyClearBtn.Position = UDim2.new(0, 12, 0, 236)
spyClearBtn.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
spyClearBtn.Font = Enum.Font.GothamBold
spyClearBtn.TextSize = 13
spyClearBtn.TextColor3 = WHITE
spyClearBtn.Text = "Limpiar lista"
spyClearBtn.Parent = spySec
Instance.new("UICorner", spyClearBtn).CornerRadius = UDim.new(0, 8)
spyClearBtn.MouseButton1Click:Connect(function()
	for _, l in ipairs(uiLines) do l:Destroy() end
	uiLines = {}
	seen = {}
	if writefile then pcall(writefile, "StarBabySpy.txt", "") end
end)

-- Registro: una linea por llamada distinta, en orden de aparicion
local function saveLine(line)
	if not (writefile and readfile) then return end
	pcall(function()
		local ok, cur = pcall(readfile, "StarBabySpy.txt")
		writefile("StarBabySpy.txt", (ok and cur or "") .. line .. "\n")
	end)
end

local function fmtArg(v)
	local t = type(v)
	if t == "string" then return '"' .. v .. '"'
	elseif t == "table" then return "{tabla}"
	elseif t == "nil" then return "nil"
	else return tostring(v) end
end

local function fmtLine(...)
	local parts = {}
	for i = 1, select("#", ...) do
		local s = fmtArg(select(i, ...))
		if #s > 40 then s = s:sub(1, 37) .. "..." end
		parts[#parts + 1] = s
	end
	return table.concat(parts, " ")
end

local function addLine(line)
	if seen[line] then return end
	seen[line] = true
	saveLine(line)
	if #uiLines >= MAX_LINES then return end
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(0, 280, 0, 16)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.Gotham
	l.TextSize = 11
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = WHITE
	l.Text = line
	l.Parent = spyList
	uiLines[#uiLines + 1] = l
end

-- Archivo nuevo en cada ejecucion, con los modulos primero
if writefile then pcall(writefile, "StarBabySpy.txt", modsText .. "\n") end

-- Inicio: como el Inicio del hub — tarjeta de usuario con avatar,
-- dos cajas de estadisticas y barra inferior (20-116 tarjeta, 124-178
-- stats, 184-214 barra, 220-260 Ahora; seccion 280 de alto, 20 arriba y 20 abajo)
local function statBox(x, caption)
	local f = card(homeSec, x, 124, 171, 54)
	local stroke = Instance.new("UIStroke", f)
	stroke.Color = Color3.new(0.35, 0.35, 0.35)
	stroke.Thickness = 1
	local num = Instance.new("TextLabel")
	num.Size = UDim2.new(0, 171, 0, 26)
	num.Position = UDim2.new(0, 0, 0, 6)
	num.BackgroundTransparency = 1
	num.Font = Enum.Font.GothamBold
	num.TextSize = 20
	num.TextXAlignment = Enum.TextXAlignment.Center
	num.TextColor3 = WHITE
	num.Text = "0"
	num.Parent = f
	local cap = Instance.new("TextLabel")
	cap.Size = UDim2.new(0, 171, 0, 16)
	cap.Position = UDim2.new(0, 0, 0, 32)
	cap.BackgroundTransparency = 1
	cap.Font = Enum.Font.Gotham
	cap.TextSize = 10
	cap.TextXAlignment = Enum.TextXAlignment.Center
	cap.TextColor3 = GRAY
	cap.Text = caption
	cap.Parent = f
	return num
end

-- Fecha de primer uso (persistida en el dispositivo)
local firstUse = os.date("%d/%m/%Y")
if readfile and writefile then
	local ok, saved = pcall(readfile, "StarBabyThrowEgg_firstuse.txt")
	if ok and saved and saved ~= "" then
		firstUse = saved
	else
		pcall(writefile, "StarBabyThrowEgg_firstuse.txt", firstUse)
	end
end

-- Tarjeta de usuario
local userCard = card(homeSec, 12, 20, 356, 96)
label(userCard, "★ INFORMACIÓN DEL USUARIO", 12, WHITE, Enum.Font.GothamBold, 12, 8, 300, 18)
local avatarFallback = label(userCard, "★", 24, DIM, Enum.Font.GothamBold, 12, 30, 60, 60)
avatarFallback.TextXAlignment = Enum.TextXAlignment.Center
avatarFallback.TextYAlignment = Enum.TextYAlignment.Center
local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.new(0, 60, 0, 60)
avatar.Position = UDim2.new(0, 12, 0, 30)
avatar.BackgroundTransparency = 1
avatar.Parent = userCard
Instance.new("UICorner", avatar).CornerRadius = UDim.new(0, 8)
task.spawn(function()
	local ok, thumb = pcall(Players.GetUserThumbnailAsync, Players, lp.UserId,
		Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	if ok and thumb then avatar.Image = thumb end
end)
label(userCard, "@" .. lp.Name, 14, WHITE, Enum.Font.GothamBold, 84, 30, 230, 20)
label(userCard, lp.DisplayName, 12, GRAY, Enum.Font.Gotham, 84, 48, 230, 16)
label(userCard, "ID: " .. tostring(lp.UserId), 11, GRAY, Enum.Font.Gotham, 84, 64, 230, 16)
label(userCard, "Desde: " .. firstUse, 11, GRAY, Enum.Font.Gotham, 84, 80, 230, 14)

-- Dos cajas de estadisticas
local tossesNum = statBox(12, "TIROS")
local perfectNum = statBox(197, "PERFECTOS")

-- Barra inferior
local bottomBar = card(homeSec, 12, 184, 356, 30, 8)
label(bottomBar, "Estado: En línea", 11, WHITE, Enum.Font.GothamBold, 12, 0, 110, 30)
local moneyLabel = label(bottomBar, "Dinero: $0", 11, WHITE, Enum.Font.Gotham, 118, 0, 120, 30)
moneyLabel.TextXAlignment = Enum.TextXAlignment.Center
local starLabel = label(bottomBar, "★ STAR BABY", 11, WHITE, Enum.Font.GothamBold, 248, 0, 96, 30)
starLabel.TextXAlignment = Enum.TextXAlignment.Right

-- Linea Ahora
local nowCard = card(homeSec, 12, 220, 356, 40)
label(nowCard, "Ahora", 12, WHITE, Enum.Font.GothamBold, 12, 6, 44, 28)
local nowNote = label(nowCard, "-", 12, Color3.new(0.8, 0.8, 0.8), Enum.Font.Gotham, 56, 6, 288, 28)
nowNote.TextWrapped = true
nowNote.TextYAlignment = Enum.TextYAlignment.Top

-- ============================================================================
--  Grupos y tarjetas de ajustes (estilo Sena, solo blanco y negro)
--  Tarjeta: 348x72, titulo + descripcion + control a la derecha.
--  PRONTO: titulo/descripcion grises y etiqueta PRONTO en vez del
--  control — nunca finge que algo funciona.
-- ============================================================================
local function makeCard(g, spec, secName)
	orderCount[secName] = orderCount[secName] + 1
	local f = Instance.new("Frame")
	f.Size = UDim2.new(0, 348, 0, 72)
	f.BackgroundColor3 = ROW_BG
	f.BorderSizePixel = 0
	f.LayoutOrder = orderCount[secName]
	f.Parent = sections[secName]
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
	local titleColor = spec.pronto and DIM or WHITE
	local descColor = spec.pronto and DIM or GRAY
	-- Ancho del texto segun el control: toggle 284, dropdown/input/PRONTO 210, info 328
	local textW = 284
	if spec.kind == "info" then textW = 328
	elseif spec.pronto or spec.kind == "dropdown" or spec.kind == "input" then textW = 210 end
	label(f, spec.title, 13, titleColor, Enum.Font.GothamBold, 10, 6, textW, 18)
	local desc = label(f, spec.desc, 11, descColor, Enum.Font.Gotham, 10, 26, textW, 40)
	desc.TextWrapped = true
	desc.TextYAlignment = Enum.TextYAlignment.Top
	if spec.kind == "info" then
		-- fila de informacion: sin control
	elseif spec.pronto then
		local tag = label(f, "PRONTO", 11, DIM, Enum.Font.GothamBold, 228, 21, 110, 30)
		tag.TextXAlignment = Enum.TextXAlignment.Right
		tag.TextYAlignment = Enum.TextYAlignment.Center
	elseif spec.kind == "toggle" then
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, 26, 0, 26)
		btn.Position = UDim2.new(0, 312, 0, 23)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 16
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.Parent = f
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
		local stroke = Instance.new("UIStroke", btn)
		stroke.Color = Color3.new(0.4, 0.4, 0.4)
		stroke.Thickness = 1
		-- Sin marca de texto (no se sabe si se ve en el juego): prendido = blanco, apagado = oscuro
		local function paint()
			if S[spec.key] then
				btn.BackgroundColor3 = WHITE
				stroke.Enabled = false
			else
				btn.BackgroundColor3 = Color3.new(0.25, 0.25, 0.25)
				stroke.Enabled = true
			end
		end
		btn.MouseButton1Click:Connect(function()
			S[spec.key] = not S[spec.key]
			paint()
			refreshAll()
		end)
		paint()
	elseif spec.kind == "dropdown" then
		local idx = spec.default or 1
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, 110, 0, 30)
		btn.Position = UDim2.new(0, 228, 0, 21)
		btn.BackgroundColor3 = Color3.new(0.22, 0.22, 0.22)
		btn.Font = Enum.Font.Gotham
		btn.TextSize = 12
		btn.TextColor3 = WHITE
		btn.AutoButtonColor = false
		btn.Parent = f
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
		local function paint()
			btn.Text = spec.options[idx] .. "  v"
		end
		btn.MouseButton1Click:Connect(function()
			idx = idx % #spec.options + 1
			if spec.values then S[spec.key] = spec.values[idx] end
			paint()
		end)
		paint()
	elseif spec.kind == "input" then
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0, 110, 0, 30)
		box.Position = UDim2.new(0, 228, 0, 21)
		box.BackgroundColor3 = Color3.new(0.22, 0.22, 0.22)
		box.Font = Enum.Font.Gotham
		box.TextSize = 13
		box.TextColor3 = WHITE
		box.Text = spec.defaultText or "0"
		box.ClearTextOnFocus = false
		box.Parent = f
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
		box.FocusLost:Connect(function()
			local n = tonumber(box.Text)
			if n and n >= 0 then
				box.Text = tostring(math.floor(n))
			else
				box.Text = "0"
			end
		end)
	end
	g.cards[#g.cards + 1] = { frame = f, title = spec.title }
end

local function makeGroup(secName, groupName, cards)
	local allPronto = true
	local keys = {}
	for _, c in ipairs(cards) do
		if not c.pronto then allPronto = false end
		if c.kind == "toggle" and c.key and not c.pronto then
			keys[#keys + 1] = c.key
		end
	end
	orderCount[secName] = orderCount[secName] + 1
	local header = Instance.new("TextButton")
	header.Size = UDim2.new(0, 348, 0, 30)
	header.BackgroundTransparency = 1
	header.Text = ""
	header.AutoButtonColor = false
	header.LayoutOrder = orderCount[secName]
	header.Parent = sections[secName]
	label(header, groupName, 14, WHITE, Enum.Font.GothamBold, 0, 0, 240, 30)
	local count = label(header, "", 11, GRAY, Enum.Font.Gotham, 240, 0, 70, 30)
	count.TextXAlignment = Enum.TextXAlignment.Right
	count.Visible = false
	local prontoTag = label(header, "PRONTO", 11, DIM, Enum.Font.GothamBold, 240, 0, 70, 30)
	prontoTag.TextXAlignment = Enum.TextXAlignment.Right
	prontoTag.Visible = allPronto
	local chev = label(header, "v", 14, GRAY, Enum.Font.Gotham, 314, 0, 24, 30)
	chev.TextXAlignment = Enum.TextXAlignment.Center
	local g = {
		section = secName, name = groupName, header = header,
		count = count, chev = chev, expanded = true, cards = {}, keys = keys,
	}
	groups[#groups + 1] = g
	header.MouseButton1Click:Connect(function()
		g.expanded = not g.expanded
		chev.Text = g.expanded and "v" or ">"
		applyFilter()
	end)
	for _, spec in ipairs(cards) do
		makeCard(g, spec, secName)
	end
	return g
end

-- Tiros — grupo Tiro Automático
makeGroup("Tiros", "Tiro Automático", {
	{ title = "Zona Objetivo", desc = "El más alto tira lo más lejos. Las zonas bajas son tiros más rápidos.", kind = "dropdown", pronto = true, options = { "La más alta" } },
	{ title = "Saltar Revelación", desc = "Salta la revelación cuando el juego lo permite (no en mascotas nuevas o mutadas).", kind = "toggle", pronto = true },
	{ title = "Recoger Regalos Auto", desc = "Agarra todos los regalos del cielo durante tus tiros y reclama sus recompensas.", kind = "toggle", pronto = true },
	{ title = "Tiro Automático", desc = "Tira solo con el medidor en PERFECTO siempre, sin la animación del tiro.", kind = "toggle", key = "AutoToss" },
})
-- Tiros — grupo Curl Automático
makeGroup("Tiros", "Curl Automático", {
	{ title = "Curl Entre Tiros", desc = "Con Tiro Automático y Curl Automático prendidos, cuánto tiempo en la barra entre tiros.", kind = "dropdown", key = "CurlSeconds", options = { "15 segundos", "30 segundos", "45 segundos", "60 segundos" }, values = { 15, 30, 45, 60 }, default = 2 },
	{ title = "Boost Automático", desc = "Revienta la burbuja x2 mientras estás en la barra.", kind = "toggle", key = "AutoBoost" },
	{ title = "Curl Automático", desc = "Se sube a tu barra de curl para ganar fuerza.", kind = "toggle", key = "AutoCurl" },
})
-- Mascotas — grupo Mascotas
makeGroup("Mascotas", "Mascotas", {
	{ title = "Equipar Mejores", desc = "Mantiene tus mascotas de mayor ganancia en tu corral.", kind = "toggle", key = "AutoEquip" },
	{ title = "Eclosión Automática", desc = "Abre los huevos del nido cuando ya están listos.", kind = "toggle", key = "AutoHatch" },
})
-- Mascotas — grupo Venta Automática (todo PRONTO)
makeGroup("Mascotas", "Venta Automática", {
	{ title = "Vender Rareza", desc = "Vende mascotas de estas rarezas (vacío = cualquiera).", kind = "dropdown", pronto = true, options = { "Ninguno" } },
	{ title = "Vender Mascota", desc = "Vende estas mascotas (vacío = cualquiera).", kind = "dropdown", pronto = true, options = { "Ninguno" } },
	{ title = "Conservar Mutación", desc = "Nunca vendas mascotas con estas mutaciones.", kind = "dropdown", pronto = true, options = { "Ninguno" } },
	{ title = "Conservar Tamaño", desc = "Nunca vendas mascotas de estos tamaños.", kind = "dropdown", pronto = true, options = { "Ninguno" } },
	{ title = "Vender Menos De $/s", desc = "Solo vende mascotas que ganen menos de esto por segundo (0 = apagado).", kind = "input", pronto = true },
	{ title = "Coincidencias", desc = "Elige una rareza, una mascota o un valor de Vender Menos De primero.", kind = "info", pronto = true },
	{ title = "Venta Automática", desc = "Vende las mascotas que coincidan desde tu bolsa. Las del corral y las favoritas nunca se venden.", kind = "toggle", pronto = true },
})
-- Economía — grupo Mejoras (todo PRONTO)
makeGroup("Economía", "Mejoras", {
	{ title = "Reservar Dinero", desc = "Nunca gastes por debajo de esta cantidad (0 = gastar libre).", kind = "input", pronto = true },
	{ title = "Mejorar Barra de Curl Auto", desc = "Compra la siguiente barra de curl en cuanto puedas pagarla.", kind = "toggle", pronto = true },
	{ title = "Comprar Espacio de Corral Auto", desc = "Compra +1 espacio en el corral en cuanto puedas pagarla.", kind = "toggle", pronto = true },
})
-- Economía — grupo Tienda de Trails (todo PRONTO)
makeGroup("Economía", "Tienda de Trails", {
	{ title = "Trail", desc = "Los trails multiplican la fuerza que ganas con cada curl.", kind = "dropdown", pronto = true, options = { "Ninguno" } },
	{ title = "Comprar / Usar", desc = "Compra el trail elegido si puedes pagarlo, o lo usa si ya lo tienes.", kind = "button", pronto = true },
	{ title = "Comprar Mejor Trail Auto", desc = "Compra el siguiente trail más fuerte en cuanto puedas pagarlo y usa tu mejor trail.", kind = "toggle", pronto = true },
})
-- Economía — grupo Recompensas (todo PRONTO)
makeGroup("Economía", "Recompensas", {
	{ title = "Reclamo Automático", desc = "Reclama el diario, el índice, el adviento, el dinero sin conexión y el cofre gratis cuando estén listos.", kind = "toggle", pronto = true },
})
-- Economía — grupo Recolección
makeGroup("Economía", "Recolección", {
	{ title = "Recoger Dinero Auto", desc = "Recoge el dinero del corral.", kind = "toggle", key = "AutoCollect" },
})

-- ============================================================================
--  Navegacion, buscador y contadores
-- ============================================================================
function refreshAll()
	refreshOnPill()
	for name, keys in pairs(sectionKeys) do
		local n = 0
		for _, k in ipairs(keys) do
			if S[k] then n = n + 1 end
		end
		local b = navBadges[name]
		if b then
			b.Text = tostring(n)
			b.Visible = n > 0
		end
	end
	for _, g in ipairs(groups) do
		local n = 0
		for _, k in ipairs(g.keys) do
			if S[k] then n = n + 1 end
		end
		g.count.Text = "● " .. tostring(n) .. " activos"
		g.count.Visible = n > 0
	end
end

function applyFilter()
	if currentSection == "Inicio" then return end
	local f = searchBox.Text:lower()
	for _, g in ipairs(groups) do
		if g.section == currentSection then
			local any = false
			for _, c in ipairs(g.cards) do
				local match = f == "" or c.title:lower():find(f, 1, true) ~= nil
				if match then any = true end
				c.frame.Visible = g.expanded and match
			end
			g.header.Visible = f == "" or any
		end
	end
end

function showSection(name)
	currentSection = name
	sectionTitle.Text = name
	for n, f in pairs(sections) do
		f.Visible = (n == name)
	end
	for n, b in pairs(navBtns) do
		local active = n == name
		b.BackgroundColor3 = active and WHITE or ROW_BG
		b.TextColor3 = active and Color3.new(0, 0, 0) or WHITE
		local badge = navBadges[n]
		if badge then
			badge.TextColor3 = active and Color3.new(0, 0, 0) or GRAY
		end
	end
	applyFilter()
end

local function addNav(text, y)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 96, 0, 30)
	b.Position = UDim2.new(0, 12, 0, y)
	b.BackgroundColor3 = ROW_BG
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextXAlignment = Enum.TextXAlignment.Center
	b.TextColor3 = WHITE
	b.Text = text
	b.AutoButtonColor = false
	b.Parent = side
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(0, 14, 0, 30)
	badge.Position = UDim2.new(0, 74, 0, 0)
	badge.BackgroundTransparency = 1
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 11
	badge.TextXAlignment = Enum.TextXAlignment.Right
	badge.TextYAlignment = Enum.TextYAlignment.Center
	badge.TextColor3 = GRAY
	badge.Text = "0"
	badge.Visible = false
	badge.Parent = b
	navBtns[text] = b
	navBadges[text] = badge
	b.MouseButton1Click:Connect(function()
		showSection(text)
	end)
	return b
end
addNav("Inicio", 108)
addNav("Tiros", 142)
addNav("Mascotas", 176)
addNav("Economía", 210)
addNav("Espía", 244)
showSection("Inicio")
refreshAll()
applyFilter()

-- Arrastrar la ventana desde la barra de arriba (sirve con el dedo y con el mouse)
do
	local dragging, dragStart, startPos
	local function makeDraggable(handle)
		handle.Active = true
		handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = main.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then dragging = false end
				end)
			end
		end)
	end
	makeDraggable(sideTitle)
	makeDraggable(sectionTitle)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

closeBtn.MouseButton1Click:Connect(function()
	main.Visible = false
	miniBtn.Visible = true
end)
miniBtn.MouseButton1Click:Connect(function()
	main.Visible = true
	miniBtn.Visible = false
end)

-- ESPÍA: engancha las llamadas al servidor y las anota. Solo anota,
-- nunca bloquea ni cambia las llamadas. Si se vuelve a ejecutar el
-- script, el gancho viejo deja de anotar (alive = false) y el nuevo
-- pasa sus llamadas por la cadena vieja sin problema.
if hookmetamethod and getnamecallmethod then
	local ok = pcall(function()
		local old
		old = hookmetamethod(game, "__namecall", function(self, ...)
			if alive and S.Spy then
				local m = getnamecallmethod()
				if m == "FireServer" and (not Act or self == Act) then
					local okFmt, line = pcall(fmtLine, ...)
					if okFmt then pcall(addLine, line) end
				end
			end
			return old(self, ...)
		end)
	end)
	spyHooked = ok
end

if spyHooked then
	statusLabel.Text = "● ESPÍA ACTIVO - toca los botones del juego"
else
	statusLabel.Text = "NO SE PUDO ENGANCHAR - avísame"
	warn("[STAR BABY SPY] No se pudo enganchar __namecall.")
end

-- FPS real (contador de frames, se muestra en el chip de usuario)
local frameCount = 0
local fpsConn = RunService.RenderStepped:Connect(function()
	if alive then frameCount = frameCount + 1 end
end)

-- Estado en vivo (Inicio + FPS del chip)
every(1, function()
	tossesNum.Text = tostring(tosses())
	perfectNum.Text = tostring(perfectTosses)
	moneyLabel.Text = "Dinero: $" .. short(cash())
	nowNote.Text = farm.note
	chipSub.Text = "★ " .. tostring(frameCount) .. " FPS"
	frameCount = 0
end)

-- ============================================================================
--  Apagado limpio (al volver a ejecutar, el viejo se apaga solo)
-- ============================================================================
local function unload()
	alive = false
	if fpsConn then fpsConn:Disconnect() end
	pcall(function() State.autoPerfect = false end)
	if benching() then fire("bench", false) end
	if gui then gui:Destroy() end
end
_G.StarBabyThrowEgg = { Unload = unload }
print("[STAR BABY] Script cargado. Prende los botones que quieras.")
