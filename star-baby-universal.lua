-- ============================================================================
--  STAR BABY UNIVERSAL  (v4)
--  Un solo script para los juegos con script verificado: detecta en
--  que juego estas (cada juego tiene su PlaceId) y te muestra sus
--  scripts. SIN KEY.
--
--  COMO SE USA (Delta):
--    1. Entra a un juego de Roblox.
--    2. Pega este script en Delta y dale a Execute.
--    3. Se abre la ventana STAR BABY: dice "Buscando scripts..." y
--       luego aparecen los scripts de ese juego. Toca Ejecutar en el
--       que quieras y se abre solo, sin pedir key.
--    4. Si el juego NO tiene script verificado, la ventana dice
--       "No se encontraron scripts para este juego." — no inventa nada.
--
--  POR QUE YA NO SALEN SENA Y SPEED HUB X EN TODOS LOS JUEGOS (v4):
--    En la v3 salian en cualquier juego, hasta en uno de 0 jugadores,
--    y eso estaba mal: el loader solo revisaba que los hubs existieran,
--    no que tuvieran script para ESE juego. Los hubs son ofuscados y
--    no se puede leer desde afuera que juegos tienen (se intento: los
--    IDs no aparecen en su codigo). Por eso ahora los hubs solo salen
--    en los juegos VERIFICADOS de la lista de abajo. Sena salio del
--    loader por ahora: solo esta verificado en Steal an Egg y en
--    Throw An Egg (Brandon lo probo en juego), y esos dos ya tienen
--    su propio script aqui. Sena sigue en el hub (Scripts y Juegos).
--    Para agregar un juego: dime el juego y lo agrego con su PlaceId
--    verificado, no inventado.
--
--  LA BUSQUEDA ES REAL (no es un temporizador):
--    * El nombre del juego es real: se lee con MarketplaceService
--      (el nombre oficial del juego en Roblox), no inventado.
--    * Cada script se DESCARGA de verdad y se revisa que sea Lua
--      valido (se compila sin correrlo). Solo aparecen las filas de
--      los scripts que SI respondieron. Si un script esta caido, su
--      fila no sale. La pantalla de "Buscando scripts..." dura lo
--      que tardan las revisiones de verdad, ni mas ni menos.
--    * Cuando tocas Ejecutar, corre la copia que ya se descargo
--      (no se descarga dos veces).
--
--  QUE MUESTRA EN CADA JUEGO (todo verificado):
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
--    * Cualquier otro juego -> "No se encontraron scripts para
--      este juego." (nadie puede inventar un script para un juego
--      sin script).
--
--  PLANTILLA STAR BABY: fondo negro, estrellas titilando, letras
--  blancas planas en negrita, solo blanco y negro, sin colores.
-- ============================================================================

if _G.StarBabyUniversal and _G.StarBabyUniversal.Unload then
	pcall(_G.StarBabyUniversal.Unload)
end

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local lp = Players.LocalPlayer

if not game:IsLoaded() then game.Loaded:Wait() end

local PLACE_STEAL_AN_EGG = 107778070777162
local PLACE_THROW_AN_EGG = 128516664027669

local URL_CHILLI = "https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua"
local URL_THROW_AN_EGG = "https://raw.githubusercontent.com/sepa12/star-baby-scripts/main/throw-an-egg-into-space.lua"
local URL_SPEEDHUBX = "https://raw.githubusercontent.com/AhmadV99/Speed-Hub-X/main/Speed%20Hub%20X.lua"

-- Juegos con Speed Hub X verificado (PlaceId verificado, uno por uno).
-- Solo en estos juegos sale la fila de Speed Hub X.
local SPEEDHUBX_GAMES = {
	[2753915549] = true,      -- Blox Fruits
	[126884695634066] = true, -- Grow a Garden
	[109983668079237] = true, -- Steal a Brainrot
	[79546208627805] = true,  -- 99 Nights in the Forest (lobby)
	[126509999114328] = true, -- 99 Nights in the Forest (partida)
}

-- Que juego es y que scripts hay para el
local placeId = game.PlaceId
local gameName = "Este juego"
local entries = {}
if placeId == PLACE_STEAL_AN_EGG then
	gameName = "Steal an Egg"
	entries = {
		{ name = "Chilli Hub", desc = "Auto Farm, Auto Steal y mas.", url = URL_CHILLI },
	}
elseif placeId == PLACE_THROW_AN_EGG then
	gameName = "Throw An Egg Into Space"
	entries = {
		{ name = "STAR BABY - Throw An Egg", desc = "Auto Toss, Auto Curl, Auto Equip Best y mas.", url = URL_THROW_AN_EGG },
	}
elseif SPEEDHUBX_GAMES[placeId] then
	entries = {
		{ name = "Speed Hub X", desc = "Hub universal para este juego.", url = URL_SPEEDHUBX },
	}
end

local alive = true

-- ============================================================================
--  Ventana STAR BABY
-- ============================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "STAR BABY UNIVERSAL"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = lp:WaitForChild("PlayerGui")

local WIN_W, WIN_H = 500, 320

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
label(main, "Detecta tu juego y muestra sus scripts", 11, GRAY, Enum.Font.Gotham, 12, 36, 476, 16)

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

local footer = label(main, "★ STAR BABY - Sin key", 11, DIM, Enum.Font.Gotham, 12, 292, 476, 16)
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
local function makeRow(entry, y)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(0, 476, 0, 72)
	row.Position = UDim2.new(0, 12, 0, y)
	row.BackgroundColor3 = CARD_BG
	row.BorderSizePixel = 0
	row.Parent = main
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

	label(row, entry.name, 14, WHITE, Enum.Font.GothamBold, 12, 8, 340, 20)
	label(row, entry.desc, 11, GRAY, Enum.Font.Gotham, 12, 32, 350, 22)

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(0, 76, 0, 16)
	badge.Position = UDim2.new(0, 388, 0, 8)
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
	btn.Position = UDim2.new(0, 376, 0, 28)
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

	return row
end

-- ============================================================================
--  BUSQUEDA REAL
--  1) Nombre real del juego (MarketplaceService).
--  2) Cada script se descarga y se compila (sin correrlo): solo salen
--     las filas de los que SI respondieron con Lua valido.
--  3) Si el juego no esta en la lista verificada, no hay nada que
--     revisar: la ventana dice que no se encontraron scripts.
--  La pantalla de "Buscando scripts..." dura lo que tardan las
--  revisiones de verdad, ni mas ni menos.
-- ============================================================================
local searching = true
local finished = false
local pending = #entries
local found = 0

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

-- Si el juego no tiene nada verificado, no hay nada que revisar
if #entries == 0 then
	finishSearch()
end

-- Revisar cada script en paralelo: descarga + compilacion real
for i, entry in ipairs(entries) do
	local y = 92 + (i - 1) * 80
	task.spawn(function()
		local ok, body = pcall(function()
			return game:HttpGet(entry.url, true)
		end)
		if alive and ok and type(body) == "string" and #body > 100 and loadstring(body) then
			entry.body = body
			found = found + 1
			makeRow(entry, y)
		end
		pending = pending - 1
		if pending <= 0 then
			finishSearch()
		end
	end)
end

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

print("[STAR BABY UNIVERSAL] Buscando scripts de verdad para el juego " .. tostring(placeId) .. "...")
