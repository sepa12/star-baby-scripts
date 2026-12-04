-- ============================================================================
--  STAR BABY UNIVERSAL  (v6)
--  Detecta en que juego estas (PlaceId) y busca sus scripts EN VIVO.
--  SIN KEY: solo se muestran scripts sin key.
--
--  COMO SE USA (Delta):
--    1. Entra a un juego de Roblox.
--    2. Pega este script en Delta y dale a Execute.
--    3. Se abre la ventana STAR BABY: dice "Buscando scripts..." y
--       luego aparecen los scripts de ese juego. Toca Ejecutar en el
--       que quieras y se abre solo, sin pedir key.
--    4. Si el juego NO tiene script, la ventana dice "No se
--       encontraron scripts para este juego." — no inventa nada.
--
--  BUSQUEDA EN TIEMPO REAL (v5):
--    * El juego se detecta al momento por su PlaceId (eso ya lo hacia).
--    * Los scripts se buscan EN VIVO en ScriptBlox, una pagina publica
--      de scripts: el loader le pregunta por el PlaceId exacto del
--      juego y la pagina devuelve sus scripts reales en ese momento.
--      Si el juego no tiene scripts, devuelve lista vacia y la
--      ventana lo dice. Nada de lista fija para "todos los juegos".
--    * FILTRO: solo salen scripts SIN KEY (keyless) y NO parchados,
--      primero los verificados y luego por los mas usados. Maximo 5
--      en vivo, para que la lista no sea un desorden.
--    * Cada script en vivo se DESCARGA de verdad y se revisa que sea
--      Lua valido (se compila sin correrlo) antes de mostrar su fila.
--      Cuando tocas Ejecutar, corre la copia ya descargada.
--    * ARRIBA van los scripts VERIFICADOS de STAR BABY (los que
--      Brandon probo o verifico uno por uno) y ABAJO los en vivo.
--    * HONESTO: los scripts en vivo son de la comunidad. ScriptBlox
--      los marca como verificados en su pagina, pero eso NO es lo
--      mismo que probarlos en el juego: un script puede ser Lua
--      valido y sin key y aun asi no servir en la version actual del
--      juego. Solo se sabe probandolo adentro. Si uno no sirve,
--      Brandon lo quita de la lista o se reporta.
--
--  VERIFICADOS (todo verificado uno por uno):
--    * Steal an Egg (107778070777162) -> Chilli Hub (directo, sin key).
--      El hub completo con sus 8 scripts sigue existiendo aparte
--      (ese si pide key); aqui se muestra el Chilli directo para
--      que no pida nada.
--    * Throw An Egg Into Space (128516664027669) -> script STAR BABY
--      v10 (sin key).
--    * Blox Fruits (2753915549), Grow a Garden (126884695634066),
--      Steal a Brainrot (109983668079237), 99 Nights in the Forest
--      (lobby 79546208627805 y partida 126509999114328) -> Speed Hub X
--      (hub universal, sin key en la mayoria de los juegos — en
--      algunos puede pedir key dentro del hub).
--
--  PLANTILLA STAR BABY: fondo negro, estrellas titilando, letras
--  blancas planas en negrita, solo blanco y negro, sin colores.
-- ============================================================================

if _G.StarBabyUniversal and _G.StarBabyUniversal.Unload then
	pcall(_G.StarBabyUniversal.Unload)
end

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local lp = Players.LocalPlayer

if not game:IsLoaded() then game.Loaded:Wait() end

local PLACE_STEAL_AN_EGG = 107778070777162
local PLACE_THROW_AN_EGG = 128516664027669

local URL_CHILLI = "https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua"
local URL_THROW_AN_EGG = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/throw-an-egg-into-space.lua"
local URL_SPEEDHUBX = "https://raw.githubusercontent.com/AhmadV99/Speed-Hub-X/main/Speed%20Hub%20X.lua"
local URL_SCRIPTBLOX = "https://scriptblox.com/api/script/fetch?placeId="
local URL_SCRIPTBLOX_RAW = "https://scriptblox.com/raw/"

-- Juegos con Speed Hub X verificado (PlaceId verificado, uno por uno).
local SPEEDHUBX_GAMES = {
	[2753915549] = true,      -- Blox Fruits
	[126884695634066] = true, -- Grow a Garden
	[109983668079237] = true, -- Steal a Brainrot
	[79546208627805] = true,  -- 99 Nights in the Forest (lobby)
	[126509999114328] = true, -- 99 Nights in the Forest (partida)
}

-- Scripts verificados de STAR BABY para este juego (van arriba)
local placeId = game.PlaceId
local gameName = "Este juego"
local verifiedEntries = {}
if placeId == PLACE_STEAL_AN_EGG then
	gameName = "Steal an Egg"
	verifiedEntries = {
		{ name = "Chilli Hub", desc = "Auto Farm, Auto Steal y mas.", url = URL_CHILLI },
	}
elseif placeId == PLACE_THROW_AN_EGG then
	gameName = "Throw An Egg Into Space"
	verifiedEntries = {
		{ name = "STAR BABY - Throw An Egg", desc = "Auto Toss, Auto Curl, Auto Equip Best y mas.", url = URL_THROW_AN_EGG },
	}
elseif SPEEDHUBX_GAMES[placeId] then
	verifiedEntries = {
		{ name = "Speed Hub X", desc = "Hub universal para este juego.", url = URL_SPEEDHUBX },
	}
end

--    * Cada descarga se REINTENTA hasta 3 veces (v6): si el internet
--      de Delta falla un momento, la ventana no queda vacia por eso.
local alive = true
local MAX_LIVE = 5

-- Descarga con reintentos: devuelve el texto o nil si no se pudo
local function fetchBody(url)
	for _ = 1, 3 do
		local ok, body = pcall(function()
			return game:HttpGet(url, true)
		end)
		if ok and type(body) == "string" and #body > 0 then
			return body
		end
		task.wait(0.5)
	end
	return nil
end

-- ============================================================================
--  Ventana STAR BABY
-- ============================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "STAR BABY UNIVERSAL"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = lp:WaitForChild("PlayerGui")

local WIN_W, WIN_H = 500, 380

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, WIN_W, 0, WIN_H)
main.BackgroundColor3 = Color3.new(0, 0, 0)
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.new(1, 1, 1)
mainStroke.Thickness = 2

-- Centrado en pixeles enteros (si cae en medio pixel el texto se ve borroso)
local cam = workspace.CurrentCamera
local function snapMain()
	if not cam then return end
	local vp = cam.ViewportSize
	local p = main.Position
	local x = math.floor(p.X.Scale * vp.X + p.X.Offset + 0.5)
	local y = math.floor(p.Y.Scale * vp.Y + p.Y.Offset + 0.5)
	main.Position = UDim2.new(0, x, 0, y)
end
do
	local vp = cam and cam.ViewportSize
	if vp then
		main.Position = UDim2.new(0, math.floor((vp.X - WIN_W) / 2 + 0.5), 0, math.floor((vp.Y - WIN_H) / 2 + 0.5))
	else
		main.Position = UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2)
	end
end
if cam then
	cam:GetPropertyChangedSignal("ViewportSize"):Connect(snapMain)
end

local WHITE = Color3.new(1, 1, 1)
local GRAY = Color3.new(0.75, 0.75, 0.75)
local DIM = Color3.new(0.55, 0.55, 0.55)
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

-- Estrellas titilando de fondo (como el hub): "★" blancas al azar.
-- Se crean ANTES que los botones/texto para que queden DETRAS.
local stars = {}
for i = 1, 30 do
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
	s.Parent = main
	stars[#stars + 1] = s
end

local function every(seconds, fn)
	task.spawn(function()
		while alive do
			task.wait(seconds)
			if alive then pcall(fn) end
		end
	end)
end
every(0.25, function()
	for _, s in ipairs(stars) do
		s.TextTransparency = 0.3 + math.random() * 0.6
	end
end)

-- Titulo y X
local titleLabel = label(main, "★ STAR BABY UNIVERSAL", 16, WHITE, Enum.Font.GothamBold, 12, 10, 400, 24)
label(main, "Detecta tu juego y busca sus scripts en vivo", 11, GRAY, Enum.Font.Gotham, 12, 36, 476, 16)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(0, 464, 0, 8)
closeBtn.BackgroundColor3 = WHITE
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.TextColor3 = Color3.new(0, 0, 0)
closeBtn.Text = "X"
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

-- Estado: primero "Buscando scripts..." y luego la lista
local statusLabel = label(main, "Buscando scripts.", 13, WHITE, Enum.Font.GothamBold, 12, 62, 476, 20)

-- Lista con scroll (las filas van apareciendo segun se verifican)
local list = Instance.new("ScrollingFrame")
list.Name = "List"
list.Size = UDim2.new(0, 476, 0, 240)
list.Position = UDim2.new(0, 12, 0, 88)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollingDirection = Enum.ScrollingDirection.Y
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = Color3.new(0.7, 0.7, 0.7)
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.Parent = main

local footer = label(main, "★ STAR BABY - Sin key", 11, DIM, Enum.Font.Gotham, 12, 348, 476, 16)
footer.TextXAlignment = Enum.TextXAlignment.Center

-- Cerrar y descargar
local function unload()
	alive = false
	if gui then gui:Destroy() end
	_G.StarBabyUniversal = nil
end
_G.StarBabyUniversal = { Unload = unload }

closeBtn.MouseButton1Click:Connect(unload)

-- Filas de scripts: se crean SOLO cuando el script se verifico de verdad
local maxSlot = -1
local function makeRow(entry, slot)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(0, 464, 0, 72)
	row.Position = UDim2.new(0, 0, 0, slot * 80)
	row.BackgroundColor3 = CARD_BG
	row.BorderSizePixel = 0
	row.Parent = list
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

	label(row, entry.name, 14, WHITE, Enum.Font.GothamBold, 12, 8, 340, 20)
	label(row, entry.desc, 11, GRAY, Enum.Font.Gotham, 12, 32, 340, 22)

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(0, 76, 0, 16)
	badge.Position = UDim2.new(0, 376, 0, 8)
	badge.BackgroundColor3 = Color3.new(0.25, 0.25, 0.25)
	badge.BorderSizePixel = 0
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 10
	badge.TextColor3 = WHITE
	badge.Text = "SIN KEY"
	badge.Parent = row
	Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 8)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 88, 0, 36)
	btn.Position = UDim2.new(0, 364, 0, 28)
	btn.BackgroundColor3 = WHITE
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.new(0, 0, 0)
	btn.Text = "Ejecutar"
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	-- Ejecutar corre la copia que ya se descargo en la busqueda
	btn.MouseButton1Click:Connect(function()
		btn.Text = "Cargando..."
		local ok, err = pcall(function()
			loadstring(entry.body)()
		end)
		if ok then
			unload()
		else
			statusLabel.Text = "No se pudo cargar. Intentalo de nuevo."
			btn.Text = "Ejecutar"
			warn("[STAR BABY UNIVERSAL] No se pudo cargar el script: " .. tostring(err))
		end
	end)

	if slot > maxSlot then
		maxSlot = slot
		list.CanvasSize = UDim2.new(0, 0, 0, (maxSlot + 1) * 80 - 8)
	end
	return row
end

-- Ayudas para los resultados en vivo
local function compactNum(n)
	n = tonumber(n) or 0
	if n >= 1000000 then
		return string.format("%.1fM", n / 1000000)
	elseif n >= 1000 then
		return string.format("%dK", math.floor(n / 1000))
	else
		return tostring(n)
	end
end

local function shortTitle(t)
	t = tostring(t or "")
	if #t > 38 then
		t = t:sub(1, 35) .. "..."
	end
	return t
end

-- ============================================================================
--  BUSQUEDA EN TIEMPO REAL
--  1) Nombre real del juego (MarketplaceService).
--  2) Scripts verificados de STAR BABY: se descargan y se compilan
--     (sin correrlos); solo salen las filas de los que SI respondieron.
--  3) Scripts en vivo de ScriptBlox: se pregunta por el PlaceId exacto,
--     se filtran solo SIN KEY y NO parchados, primero los verificados
--     y luego por los mas usados (maximo 5); cada uno se descarga y se
--     compila antes de mostrar su fila.
--  La pantalla de "Buscando scripts..." dura lo que tardan las
--  revisiones de verdad, ni mas ni menos.
-- ============================================================================
local searching = true
local finished = false
local found = 0
-- Pendientes: 1 por cada verificado + 1 por la busqueda en vivo
local pending = #verifiedEntries + 1

local function finishSearch()
	if finished then return end
	finished = true
	searching = false
	if found > 0 then
		statusLabel.Text = "Scripts para " .. gameName .. ":"
	else
		statusLabel.Text = "No se encontraron scripts para este juego."
	end
end

local function doneOne()
	pending = pending - 1
	if pending <= 0 then
		finishSearch()
	end
end

-- Nombre real del juego
task.spawn(function()
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(placeId)
	end)
	if alive and ok and info and info.Name and info.Name ~= "" then
		gameName = info.Name
		-- Si la busqueda ya termino antes que el nombre, corrige el titulo
		if finished and found > 0 then
			statusLabel.Text = "Scripts para " .. gameName .. ":"
		end
	end
end)

-- Puntos animados mientras dura la busqueda de verdad
local dots = 1
every(0.4, function()
	if not searching then return end
	dots = dots % 3 + 1
	statusLabel.Text = "Buscando scripts para " .. gameName .. string.rep(".", dots)
end)

-- Revisar cada script verificado en paralelo: descarga + compilacion real
for i, entry in ipairs(verifiedEntries) do
	local slot = i - 1
	task.spawn(function()
		local body = fetchBody(entry.url)
		if alive and body and #body > 100 and loadstring(body) then
			entry.body = body
			found = found + 1
			makeRow(entry, slot)
		end
		doneOne()
	end)
end

-- Busqueda en vivo en ScriptBlox por el PlaceId exacto del juego
task.spawn(function()
	local function finishLive()
		doneOne()
	end
	local body = fetchBody(URL_SCRIPTBLOX .. tostring(placeId))
	if not (alive and body and #body > 0) then
		finishLive()
		return
	end
	local okJson, data = pcall(function()
		return HttpService:JSONDecode(body)
	end)
	if not (okJson and type(data) == "table" and type(data.result) == "table" and type(data.result.scripts) == "table") then
		finishLive()
		return
	end

	-- Filtro: solo SIN KEY y NO parchados, con titulo y slug validos
	local live = {}
	for _, s in ipairs(data.result.scripts) do
		if type(s) == "table"
			and (s.keyless == true or s.key == false)
			and s.isPatched ~= true
			and type(s.title) == "string" and s.title ~= ""
			and type(s.slug) == "string" and s.slug ~= "" then
			live[#live + 1] = s
		end
	end
	if #live == 0 then
		finishLive()
		return
	end
	-- Orden: primero verificados, luego por los mas usados
	table.sort(live, function(a, b)
		local av = a.verified == true and 1 or 0
		local bv = b.verified == true and 1 or 0
		if av ~= bv then return av > bv end
		return (tonumber(a.executes) or 0) > (tonumber(b.executes) or 0)
	end)
	-- Maximo 5 en vivo
	while #live > MAX_LIVE do
		table.remove(live)
	end

	-- Descargar y compilar cada uno en paralelo; la fila sale solo si sirve
	local livePending = #live
	local baseSlot = #verifiedEntries
	for i, s in ipairs(live) do
		local slot = baseSlot + i - 1
		task.spawn(function()
			local code = fetchBody(URL_SCRIPTBLOX_RAW .. s.slug)
			if alive and code and #code > 100 and loadstring(code) then
				local entry = {
					name = shortTitle(s.title),
					desc = "En vivo · " .. compactNum(s.views) .. " vistas",
					body = code,
				}
				found = found + 1
				makeRow(entry, slot)
			end
			livePending = livePending - 1
			if livePending <= 0 then
				finishLive()
			end
		end)
	end
end)

-- Arrastrar la ventana desde el titulo (sirve con el dedo y con el mouse)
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
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						snapMain()
					end
				end)
			end
		end)
	end
	makeDraggable(titleLabel)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

print("[STAR BABY UNIVERSAL] Buscando scripts en vivo para el juego " .. tostring(placeId) .. "... (v6)")
