-- STAR BABY SCRIPTS | Hub v9 (SIN PROBAR)
-- Para Delta Executor en iPhone.
-- CAMBIO v9 (INICIO = INFORMACION DEL USUARIO):
--  * NUEVO: la vista Inicio ya NO muestra la lista de scripts. Ahora
--    muestra un panel "INFORMACION DEL USUARIO" con: avatar de Roblox,
--    nombre de usuario, Display Name, ID, fecha de primera vez que uso
--    el hub, scripts ejecutados y favoritos guardados.
--  * Los datos se guardan en un archivo (StarBabyHub/userdata.json) con
--    writefile/readfile, asi se mantienen al volver a abrir el hub.
--    Si el executor no deja guardar archivos, los datos solo viven
--    mientras el hub esta abierto (se avisa en el codigo con pcall).
--  * El contador de ejecutados sube cada vez que se ejecuta un script.
--  * Los favoritos se guardan en el mismo archivo y su cantidad es real.
--  * La vista SCRIPTS sigue siendo la biblioteca de todos los scripts.
--  * No se elimino ni se modifico ninguna funcion actual.
-- CAMBIO v8 (link de la pagina en el hub):
--  * NUEVO: en la vista Info ahora sale el link de la pagina del hub
--    (https://sepa12.github.io/star-baby-scripts/) con un boton
--    "Copiar link de la pagina" que lo copia al portapapeles.
-- CAMBIO v7 (mas scripts de Steal an Egg, puros SIN KEY):
--  * NUEVOS: Monarch Hub, FoxName Hub, BigFroot, CloutHub.
--    - Monarch Hub: Auto Steal Eggs, Auto Farm, Auto Place. SIN KEY.
--    - FoxName Hub: Auto Steal, God Mode, Auto Upgrade Base, Fuse. SIN KEY.
--    - BigFroot: Auto Steal Eggs, Auto Hatch, Anti-Ban. SIN KEY.
--    - CloutHub: Egg Sniper, Auto Steal, God Mode, Auto Claim. SIN KEY.
--    Los 4 verificados (HTTP 200, nov 2026); la prueba final es en el
--    juego, porque un script puede dejar de jalar despues de un update.
--  * Se mantienen: Chilli Hub y Sena Hub (SIN KEY).
--  * ETIQUETA DE KEY: cada script muestra una etiqueta en su fila:
--    "SIN KEY" (blanca, no pide key) o "KEY" (gris, si pide key).
--  * Los scripts externos (con "url") se abren con Ejecutar (corre su
--    loadstring y abre su propio menu). No se apagan con Detener porque
--    ya abrieron su hub.
--  * Estilo del video del logo (v5): estrellas ✦, botones con borde
--    blanco, textos claros. Ventana 560x300, horizontal.
--  * Todo en blanco y negro (estilo STAR BABY, sin colores).
-- NO PROBADO en el juego todavia.
-- ADVERTENCIA: usar scripts te puede banear la cuenta. Usalo bajo tu propio riesgo.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

-- Link de la pagina del hub (se muestra en la vista Info)
local PAGE_URL = "https://sepa12.github.io/star-baby-scripts/"

-- UI parent: gethui / CoreGui (PlayerGui no mostro la UI en Delta)
local parent
pcall(function() parent = gethui() end)
if not parent then
    pcall(function() parent = game:GetService("CoreGui") end)
end
if not parent then
    parent = player:WaitForChild("PlayerGui")
end

-- ============================================================
-- AGREGA TUS SCRIPTS AQUI
-- Formato: {name = "Nombre", desc = "Descripcion corta.", icon = "»",
--           key = "SIN KEY" o "KEY", url = "https://..."}
--  * Si pones "url", el boton Ejecutar corre ese loadstring (abre el
--    hub externo). Si NO pones "url", pon su funcion en scriptFuncs
--    ["Nombre"] = function(on) ... end (on = true prende, on = false apaga)
--  * "key" es la etiqueta que se ve en la fila: "SIN KEY" (no pide key)
--    o "KEY" (si pide key). Si no la pones, no sale etiqueta.
-- ============================================================
local scriptsList = {
    {name = "Chilli Hub", desc = "Auto Steal, Instant Steal, ESP, Fly y mas.", icon = "»", key = "SIN KEY", url = "https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua"},
    {name = "Sena Hub", desc = "Auto Steal, Botting Mode, Rift, Auto Hatch y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/senarblx/sena/refs/heads/main/loader"},
    {name = "Monarch Hub", desc = "Auto Steal Eggs, Auto Farm, Auto Place.", icon = "»", key = "SIN KEY", url = "https://raw.githubusercontent.com/nobuxy/monarch.win/refs/heads/main/Monarch.lua"},
    {name = "FoxName Hub", desc = "Auto Steal, God Mode, Auto Upgrade Base, Fuse.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/caomod2077/Script/refs/heads/main/Fn-stealanegg.lua"},
    {name = "BigFroot", desc = "Auto Steal Eggs, Auto Hatch, Anti-Ban.", icon = "»", key = "SIN KEY", url = "https://raw.githubusercontent.com/hanniii1/Loader/refs/heads/main/BFLoader.lua"},
    {name = "CloutHub", desc = "Egg Sniper, Auto Steal, God Mode, Auto Claim.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ClouthubOnTop/Loader/main/main.lua"},
    -- EJEMPLO (borralo y pon los tuyos):
    -- {name = "Mi Script", desc = "Descripcion de mi script.", icon = "★", key = "SIN KEY"},
}

-- Funciones de los scripts (una por nombre en scriptsList, solo si NO
-- tienen "url" arriba)
local scriptFuncs = {}
-- EJEMPLO:
-- scriptFuncs["Mi Script"] = function(on)
--     if on then print("Mi Script prendido") else print("Mi Script apagado") end
-- end

-- Estado de cada script (true = prendido)
local running = {}
-- Favoritos (por nombre)
local favorites = {}
-- Vista actual: "Inicio", "Scripts", "Favoritos", "Ajustes", "Info"
local currentView = "Inicio"
-- Texto de busqueda
local searchText = ""

-- ============ DATOS DEL USUARIO (se guardan en archivo) ============
-- Se guarda: primera vez que uso el hub, scripts ejecutados y favoritos.
-- El archivo vive en el executor (Delta): StarBabyHub/userdata.json
-- Todo va en pcall: si el executor no deja guardar archivos, el hub
-- sigue jalando, solo que los datos no se guardan al cerrar.
local HttpService = game:GetService("HttpService")
local DATA_FOLDER = "StarBabyHub"
local DATA_FILE = DATA_FOLDER .. "/userdata.json"
local userData = { firstUse = os.time(), executed = 0 }

local function favoritesArray()
    local t = {}
    for name, v in pairs(favorites) do
        if v then table.insert(t, name) end
    end
    return t
end

local function favoritesCount()
    local n = 0
    for _, v in pairs(favorites) do
        if v then n = n + 1 end
    end
    return n
end

local function saveUserData()
    pcall(function()
        if makefolder and isfolder and not isfolder(DATA_FOLDER) then
            makefolder(DATA_FOLDER)
        end
        local data = {
            userId = player.UserId,
            firstUse = userData.firstUse,
            executed = userData.executed,
            favorites = favoritesArray(),
        }
        writefile(DATA_FILE, HttpService:JSONEncode(data))
    end)
end

local function loadUserData()
    local ok, content = pcall(function() return readfile(DATA_FILE) end)
    if ok and content and content ~= "" then
        local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
        if ok2 and type(data) == "table" and data.userId == player.UserId then
            userData.firstUse = data.firstUse or os.time()
            userData.executed = data.executed or 0
            if type(data.favorites) == "table" then
                for _, name in ipairs(data.favorites) do
                    favorites[name] = true
                end
            end
            return
        end
    end
    -- Usuario nuevo (o no hay archivo): la primera vez es ahora
    userData.firstUse = os.time()
    userData.executed = 0
    saveUserData()
end

loadUserData()

-- ============ UI ============
local gui = Instance.new("ScreenGui")
gui.Name = "STARBABY_ScriptsHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

-- ---------- ESTRELLAS QUE SE MUEVEN (adentro de la ventana) ----------
-- Crea estrellas que titilan y flotan ADENTRO de un marco (barra lateral o
-- area de contenido). Llamar ANTES de poner los botones/texto para que las
-- estrellas queden detras de ellos.
local starChars = {"✦", "✦", "★", "✦"}
local function makeStars(parentFrame, count)
    for i = 1, count do
        local s = Instance.new("TextLabel")
        local size = math.random(7, 14)
        s.Size = UDim2.new(0, size, 0, size)
        s.Position = UDim2.new(math.random(), 0, math.random(), 0)
        s.BackgroundTransparency = 1
        s.Font = Enum.Font.GothamBold
        s.TextSize = size
        s.TextColor3 = Color3.fromRGB(255, 255, 255)
        s.Text = starChars[math.random(1, #starChars)]
        s.TextTransparency = math.random() * 0.4
        s.Parent = parentFrame
        -- Titila (parpadea) y flota despacio dentro del marco
        task.spawn(function()
            while s.Parent do
                local t = TweenService:Create(s, TweenInfo.new(math.random(8, 20) / 10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextTransparency = 0.9})
                t:Play()
                task.wait(math.random(1, 4))
                local drift = TweenService:Create(s, TweenInfo.new(math.random(4, 9), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Position = UDim2.new(math.random(), 0, math.random(), 0)})
                drift:Play()
                task.wait(math.random(4, 9))
            end
        end)
    end
end

-- ---------- Ventana principal (ancha, como la foto) ----------
-- Mas chica que v2 (560x300) para que quepa completa en horizontal
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 560, 0, 300)
main.Position = UDim2.new(0.5, -280, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(255, 255, 255)
mainStroke.Thickness = 3
mainStroke.Transparency = 0.15
mainStroke.Parent = main

-- ---------- Barra lateral (izquierda, como la foto) ----------
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 130, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
sidebar.BorderSizePixel = 0
sidebar.ClipsDescendants = true
sidebar.Parent = main

local sideCorner = Instance.new("UICorner")
sideCorner.CornerRadius = UDim.new(0, 14)
sideCorner.Parent = sidebar

-- Estrellas que se mueven en el fondo de la barra lateral
makeStars(sidebar, 15)

-- Logo: estrella + STAR BABY SCRIPTS
local logoStar = Instance.new("TextLabel")
logoStar.Size = UDim2.new(1, 0, 0, 28)
logoStar.Position = UDim2.new(0, 0, 0, 8)
logoStar.BackgroundTransparency = 1
logoStar.Font = Enum.Font.GothamBold
logoStar.TextSize = 22
logoStar.TextColor3 = Color3.fromRGB(255, 255, 255)
logoStar.Text = "★"
logoStar.Parent = sidebar

local logoStarTween = TweenService:Create(logoStar, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextTransparency = 0.6})
logoStarTween:Play()

local logoName = Instance.new("TextLabel")
logoName.Size = UDim2.new(1, 0, 0, 18)
logoName.Position = UDim2.new(0, 0, 0, 36)
logoName.BackgroundTransparency = 1
logoName.Font = Enum.Font.GothamBold
logoName.TextSize = 14
logoName.TextColor3 = Color3.fromRGB(255, 255, 255)
logoName.Text = "STAR BABY"
logoName.Parent = sidebar

local logoSub = Instance.new("TextLabel")
logoSub.Size = UDim2.new(1, 0, 0, 14)
logoSub.Position = UDim2.new(0, 0, 0, 54)
logoSub.BackgroundTransparency = 1
logoSub.Font = Enum.Font.GothamBold
logoSub.TextSize = 12
logoSub.TextColor3 = Color3.fromRGB(200, 200, 200)
logoSub.Text = "SCRIPTS"
logoSub.Parent = sidebar

-- Botones de navegacion (barra lateral)
local navNames = {"Inicio", "Scripts", "Favoritos", "Ajustes", "Info"}
local navBtns = {}
local navY = 76
for _, n in ipairs(navNames) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 28)
    b.Position = UDim2.new(0, 8, 0, navY)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = n
    b.Parent = sidebar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(255, 255, 255)
    bs.Thickness = 1
    bs.Transparency = 0.6
    bs.Parent = b
    navBtns[n] = b
    navY = navY + 34
end

-- Parte baja de la barra lateral: comunidad
local commStar = Instance.new("TextLabel")
commStar.Size = UDim2.new(1, 0, 0, 16)
commStar.Position = UDim2.new(0, 0, 1, -52)
commStar.BackgroundTransparency = 1
commStar.Font = Enum.Font.GothamBold
commStar.TextSize = 14
commStar.TextColor3 = Color3.fromRGB(255, 255, 255)
commStar.Text = "★"
commStar.Parent = sidebar

local commName = Instance.new("TextLabel")
commName.Size = UDim2.new(1, 0, 0, 14)
commName.Position = UDim2.new(0, 0, 1, -36)
commName.BackgroundTransparency = 1
commName.Font = Enum.Font.GothamBold
commName.TextSize = 11
commName.TextColor3 = Color3.fromRGB(255, 255, 255)
commName.Text = "STAR BABY"
commName.Parent = sidebar

local commSub = Instance.new("TextLabel")
commSub.Size = UDim2.new(1, 0, 0, 14)
commSub.Position = UDim2.new(0, 0, 1, -20)
commSub.BackgroundTransparency = 1
commSub.Font = Enum.Font.Gotham
commSub.TextSize = 9
commSub.TextColor3 = Color3.fromRGB(190, 190, 190)
commSub.Text = "Unete a nuestro servidor"
commSub.Parent = sidebar

-- ---------- Area de contenido (derecha) ----------
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -130, 1, 0)
content.Position = UDim2.new(0, 130, 0, 0)
content.BackgroundTransparency = 1
content.ClipsDescendants = true
content.Parent = main

-- Estrellas que se mueven en el fondo del area de contenido
makeStars(content, 28)

-- Botones minimizar / cerrar (arriba a la derecha)
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -56, 0, 6)
minBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
minBtn.BorderSizePixel = 0
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Text = "—"
minBtn.Parent = content

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minBtn

local minStroke = Instance.new("UIStroke")
minStroke.Color = Color3.fromRGB(255, 255, 255)
minStroke.Thickness = 1
minStroke.Transparency = 0.6
minStroke.Parent = minBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Text = "X"
closeBtn.Parent = content

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

-- Boton flotante para reabrir
local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatBtn"
floatBtn.Size = UDim2.new(0, 80, 0, 32)
floatBtn.Position = UDim2.new(0, 10, 0.5, -16)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
floatBtn.BorderSizePixel = 0
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 12
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.Text = "★ STAR BABY"
floatBtn.Visible = false
floatBtn.Active = true
floatBtn.Draggable = true
floatBtn.Parent = gui

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(0, 12)
floatCorner.Parent = floatBtn

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(255, 255, 255)
floatStroke.Thickness = 2
floatStroke.Transparency = 0.3
floatStroke.Parent = floatBtn

local function hideHub()
    main.Visible = false
    floatBtn.Visible = true
end

local function showHub()
    main.Visible = true
    floatBtn.Visible = false
end

closeBtn.MouseButton1Click:Connect(hideHub)
minBtn.MouseButton1Click:Connect(hideHub)
floatBtn.MouseButton1Click:Connect(showHub)

-- Encabezado grande (como la foto)
local headerTitle = Instance.new("TextLabel")
headerTitle.Size = UDim2.new(1, -70, 0, 26)
headerTitle.Position = UDim2.new(0, 14, 0, 6)
headerTitle.BackgroundTransparency = 1
headerTitle.Font = Enum.Font.GothamBold
headerTitle.TextSize = 20
headerTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.Text = "STAR BABY SCRIPTS"
headerTitle.Parent = content

-- Brillo que se mueve en el encabezado
local headerShine = Instance.new("UIGradient")
headerShine.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 150, 150)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
})
headerShine.Offset = Vector2.new(-1, 0)
headerShine.Parent = headerTitle

local headerShineTween = TweenService:Create(headerShine, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true), {Offset = Vector2.new(1, 0)})
headerShineTween:Play()

local headerSub = Instance.new("TextLabel")
headerSub.Size = UDim2.new(1, -20, 0, 14)
headerSub.Position = UDim2.new(0, 14, 0, 32)
headerSub.BackgroundTransparency = 1
headerSub.Font = Enum.Font.Gotham
headerSub.TextSize = 12
headerSub.TextColor3 = Color3.fromRGB(195, 195, 195)
headerSub.TextXAlignment = Enum.TextXAlignment.Left
headerSub.Text = "Los mejores scripts en un solo lugar ★"
headerSub.Parent = content

-- Fila: Scripts Disponibles + buscador
local secIcon = Instance.new("TextLabel")
secIcon.Size = UDim2.new(0, 24, 0, 24)
secIcon.Position = UDim2.new(0, 14, 0, 50)
secIcon.BackgroundTransparency = 1
secIcon.Font = Enum.Font.GothamBold
secIcon.TextSize = 16
secIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
secIcon.Text = "»"
secIcon.Parent = content

local secTitle = Instance.new("TextLabel")
secTitle.Size = UDim2.new(0, 170, 0, 20)
secTitle.Position = UDim2.new(0, 38, 0, 52)
secTitle.BackgroundTransparency = 1
secTitle.Font = Enum.Font.GothamBold
secTitle.TextSize = 14
secTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
secTitle.TextXAlignment = Enum.TextXAlignment.Left
secTitle.Text = "Scripts Disponibles"
secTitle.Parent = content

local secSub = Instance.new("TextLabel")
secSub.Size = UDim2.new(0, 220, 0, 14)
secSub.Position = UDim2.new(0, 38, 0, 70)
secSub.BackgroundTransparency = 1
secSub.Font = Enum.Font.Gotham
secSub.TextSize = 10
secSub.TextColor3 = Color3.fromRGB(190, 190, 190)
secSub.TextXAlignment = Enum.TextXAlignment.Left
secSub.Text = "Selecciona un script para ejecutarlo"
secSub.Parent = content

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(0, 140, 0, 26)
searchBox.Position = UDim2.new(1, -154, 0, 52)
searchBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
searchBox.BorderSizePixel = 0
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBox.PlaceholderText = "Buscar scripts..."
searchBox.PlaceholderColor3 = Color3.fromRGB(140, 140, 140)
searchBox.Text = ""
searchBox.ClearTextOnFocus = false
searchBox.Parent = content

local searchCorner = Instance.new("UICorner")
searchCorner.CornerRadius = UDim.new(0, 8)
searchCorner.Parent = searchBox

local searchStroke = Instance.new("UIStroke")
searchStroke.Color = Color3.fromRGB(255, 255, 255)
searchStroke.Thickness = 1
searchStroke.Transparency = 0.4
searchStroke.Parent = searchBox

-- Lista de scripts (scroll)
local listScroll = Instance.new("ScrollingFrame")
listScroll.Size = UDim2.new(1, -28, 0, 162)
listScroll.Position = UDim2.new(0, 14, 0, 86)
listScroll.BackgroundTransparency = 1
listScroll.BorderSizePixel = 0
listScroll.ScrollBarThickness = 5
listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
listScroll.Parent = content

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.Parent = listScroll

-- Mensaje cuando no hay scripts
local emptyLabel = Instance.new("TextLabel")
emptyLabel.Size = UDim2.new(1, 0, 0, 60)
emptyLabel.BackgroundTransparency = 1
emptyLabel.Font = Enum.Font.Gotham
emptyLabel.TextSize = 12
emptyLabel.TextColor3 = Color3.fromRGB(210, 210, 210)
emptyLabel.Text = "Sin scripts todavia.\nPasame el script + nombre y lo agrego."
emptyLabel.Parent = listScroll

-- Panel de Ajustes / Info (se muestra en vez de la lista)
local infoPanel = Instance.new("Frame")
infoPanel.Size = UDim2.new(1, -28, 0, 162)
infoPanel.Position = UDim2.new(0, 14, 0, 86)
infoPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
infoPanel.BorderSizePixel = 0
infoPanel.Visible = false
infoPanel.Parent = content

local infoCorner = Instance.new("UICorner")
infoCorner.CornerRadius = UDim.new(0, 10)
infoCorner.Parent = infoPanel

local infoStroke = Instance.new("UIStroke")
infoStroke.Color = Color3.fromRGB(255, 255, 255)
infoStroke.Thickness = 1
infoStroke.Transparency = 0.7
infoStroke.Parent = infoPanel

local infoText = Instance.new("TextLabel")
infoText.Size = UDim2.new(1, -16, 1, -16)
infoText.Position = UDim2.new(0, 8, 0, 8)
infoText.BackgroundTransparency = 1
infoText.Font = Enum.Font.Gotham
infoText.TextSize = 12
infoText.TextColor3 = Color3.fromRGB(220, 220, 220)
infoText.TextXAlignment = Enum.TextXAlignment.Left
infoText.TextYAlignment = Enum.TextYAlignment.Top
infoText.TextWrapped = true
infoText.Parent = infoPanel

-- Boton para copiar el link de la pagina (solo se muestra en Info)
local copyPageBtn = Instance.new("TextButton")
copyPageBtn.Size = UDim2.new(1, -16, 0, 32)
copyPageBtn.Position = UDim2.new(0, 8, 1, -40)
copyPageBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
copyPageBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
copyPageBtn.Font = Enum.Font.GothamBold
copyPageBtn.TextSize = 13
copyPageBtn.Text = "Copiar link de la pagina"
copyPageBtn.Visible = false
copyPageBtn.Parent = infoPanel

local copyPageCorner = Instance.new("UICorner")
copyPageCorner.CornerRadius = UDim.new(0, 8)
copyPageCorner.Parent = copyPageBtn

copyPageBtn.MouseButton1Click:Connect(function()
    local ok = false
    pcall(function()
        if setclipboard then
            setclipboard(PAGE_URL)
            ok = true
        end
    end)
    if ok then
        copyPageBtn.Text = "¡Copiado! ✓"
    else
        copyPageBtn.Text = "No se pudo copiar"
    end
    task.delay(1.5, function()
        copyPageBtn.Text = "Copiar link de la pagina"
    end)
end)

-- Panel de INICIO: INFORMACION DEL USUARIO (se muestra en vez de la lista)
local homePanel = Instance.new("Frame")
homePanel.Size = UDim2.new(1, -28, 0, 162)
homePanel.Position = UDim2.new(0, 14, 0, 86)
homePanel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
homePanel.BorderSizePixel = 0
homePanel.Visible = false
homePanel.Parent = content

local homeCorner = Instance.new("UICorner")
homeCorner.CornerRadius = UDim.new(0, 10)
homeCorner.Parent = homePanel

local homeStroke = Instance.new("UIStroke")
homeStroke.Color = Color3.fromRGB(255, 255, 255)
homeStroke.Thickness = 1
homeStroke.Transparency = 0.7
homeStroke.Parent = homePanel

local homeTitle = Instance.new("TextLabel")
homeTitle.Size = UDim2.new(1, -24, 0, 16)
homeTitle.Position = UDim2.new(0, 12, 0, 8)
homeTitle.BackgroundTransparency = 1
homeTitle.Font = Enum.Font.GothamBold
homeTitle.TextSize = 13
homeTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
homeTitle.TextXAlignment = Enum.TextXAlignment.Left
homeTitle.Text = "★  INFORMACIÓN DEL USUARIO"
homeTitle.Parent = homePanel

-- Avatar de Roblox (se carga solo, no bloquea la UI)
local homeAvatar = Instance.new("ImageLabel")
homeAvatar.Size = UDim2.new(0, 64, 0, 64)
homeAvatar.Position = UDim2.new(0, 12, 0, 32)
homeAvatar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
homeAvatar.BorderSizePixel = 0
homeAvatar.Image = ""
homeAvatar.Parent = homePanel

local homeAvatarCorner = Instance.new("UICorner")
homeAvatarCorner.CornerRadius = UDim.new(0, 12)
homeAvatarCorner.Parent = homeAvatar

local homeAvatarStroke = Instance.new("UIStroke")
homeAvatarStroke.Color = Color3.fromRGB(255, 255, 255)
homeAvatarStroke.Thickness = 1
homeAvatarStroke.Transparency = 0.5
homeAvatarStroke.Parent = homeAvatar

-- Nombre de usuario de Roblox
local homeUserName = Instance.new("TextLabel")
homeUserName.Size = UDim2.new(1, -100, 0, 20)
homeUserName.Position = UDim2.new(0, 88, 0, 32)
homeUserName.BackgroundTransparency = 1
homeUserName.Font = Enum.Font.GothamBold
homeUserName.TextSize = 15
homeUserName.TextColor3 = Color3.fromRGB(255, 255, 255)
homeUserName.TextXAlignment = Enum.TextXAlignment.Left
homeUserName.Text = "@" .. player.Name
homeUserName.Parent = homePanel

-- Display Name
local homeDisplayName = Instance.new("TextLabel")
homeDisplayName.Size = UDim2.new(1, -100, 0, 16)
homeDisplayName.Position = UDim2.new(0, 88, 0, 52)
homeDisplayName.BackgroundTransparency = 1
homeDisplayName.Font = Enum.Font.Gotham
homeDisplayName.TextSize = 12
homeDisplayName.TextColor3 = Color3.fromRGB(200, 200, 200)
homeDisplayName.TextXAlignment = Enum.TextXAlignment.Left
homeDisplayName.Text = player.DisplayName
homeDisplayName.Parent = homePanel

-- ID de usuario de Roblox
local homeUserId = Instance.new("TextLabel")
homeUserId.Size = UDim2.new(1, -100, 0, 16)
homeUserId.Position = UDim2.new(0, 88, 0, 68)
homeUserId.BackgroundTransparency = 1
homeUserId.Font = Enum.Font.Gotham
homeUserId.TextSize = 12
homeUserId.TextColor3 = Color3.fromRGB(170, 170, 170)
homeUserId.TextXAlignment = Enum.TextXAlignment.Left
homeUserId.Text = "ID: " .. tostring(player.UserId)
homeUserId.Parent = homePanel

-- Linea divisoria
local homeDivider = Instance.new("Frame")
homeDivider.Size = UDim2.new(1, -24, 0, 1)
homeDivider.Position = UDim2.new(0, 12, 0, 104)
homeDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
homeDivider.BackgroundTransparency = 0.75
homeDivider.BorderSizePixel = 0
homeDivider.Parent = homePanel

-- Estadisticas (3 columnas: valor grande + etiqueta chica)
local function makeStat(x, valueText, captionText)
    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(0, 120, 0, 18)
    v.Position = UDim2.new(0, x, 0, 112)
    v.BackgroundTransparency = 1
    v.Font = Enum.Font.GothamBold
    v.TextSize = 14
    v.TextColor3 = Color3.fromRGB(255, 255, 255)
    v.TextXAlignment = Enum.TextXAlignment.Center
    v.Text = valueText
    v.Parent = homePanel
    local c = Instance.new("TextLabel")
    c.Size = UDim2.new(0, 120, 0, 12)
    c.Position = UDim2.new(0, x, 0, 130)
    c.BackgroundTransparency = 1
    c.Font = Enum.Font.Gotham
    c.TextSize = 9
    c.TextColor3 = Color3.fromRGB(170, 170, 170)
    c.TextXAlignment = Enum.TextXAlignment.Center
    c.Text = captionText
    c.Parent = homePanel
    return v
end

local homeFirstUse = makeStat(12, "—", "PRIMERA VEZ")
local homeExecuted = makeStat(138, "0", "EJECUTADOS")
local homeFavs = makeStat(264, "0", "FAVORITOS")

-- Cargar el avatar del usuario (no bloquea la UI)
task.spawn(function()
    local ok, thumb = pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and thumb and thumb ~= "" then
        homeAvatar.Image = thumb
    end
end)

-- Actualiza los datos del usuario en Inicio
local function updateHome()
    homeFirstUse.Text = os.date("%d/%m/%Y", userData.firstUse)
    homeExecuted.Text = tostring(userData.executed)
    homeFavs.Text = tostring(favoritesCount())
end

-- Se llama cada vez que se ejecuta un script
local function onScriptExecuted()
    userData.executed = userData.executed + 1
    saveUserData()
    updateHome()
end

-- Barra de estado (abajo, como la foto)
local statusBar = Instance.new("Frame")
statusBar.Size = UDim2.new(1, -28, 0, 26)
statusBar.Position = UDim2.new(0, 14, 1, -40)
statusBar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
statusBar.BorderSizePixel = 0
statusBar.Parent = content

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 8)
statusCorner.Parent = statusBar

local statusStroke = Instance.new("UIStroke")
statusStroke.Color = Color3.fromRGB(255, 255, 255)
statusStroke.Thickness = 1
statusStroke.Transparency = 0.7
statusStroke.Parent = statusBar

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(0, 110, 1, 0)
statusText.Position = UDim2.new(0, 5, 0, 0)
statusText.BackgroundTransparency = 1
statusText.Font = Enum.Font.GothamBold
statusText.TextSize = 11
statusText.TextColor3 = Color3.fromRGB(255, 255, 255)
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.Text = "Estado: Online"
statusText.Parent = statusBar

local statusCount = Instance.new("TextLabel")
statusCount.Size = UDim2.new(0, 70, 1, 0)
statusCount.Position = UDim2.new(0, 120, 0, 0)
statusCount.BackgroundTransparency = 1
statusCount.Font = Enum.Font.GothamBold
statusCount.TextSize = 11
statusCount.TextColor3 = Color3.fromRGB(255, 255, 255)
statusCount.Text = "Scripts: 0"
statusCount.Parent = statusBar

local statusBrand = Instance.new("TextLabel")
statusBrand.Size = UDim2.new(0, 110, 1, 0)
statusBrand.Position = UDim2.new(0, 195, 0, 0)
statusBrand.BackgroundTransparency = 1
statusBrand.Font = Enum.Font.GothamBold
statusBrand.TextSize = 11
statusBrand.TextColor3 = Color3.fromRGB(255, 255, 255)
statusBrand.Text = "★ STAR BABY Scripts"
statusBrand.Parent = statusBar

local statusEnjoy = Instance.new("TextLabel")
statusEnjoy.Size = UDim2.new(0, 115, 1, 0)
statusEnjoy.Position = UDim2.new(1, -120, 0, 0)
statusEnjoy.BackgroundTransparency = 1
statusEnjoy.Font = Enum.Font.Gotham
statusEnjoy.TextSize = 11
statusEnjoy.TextColor3 = Color3.fromRGB(170, 170, 170)
statusEnjoy.TextXAlignment = Enum.TextXAlignment.Right
statusEnjoy.Text = "¡Disfruta tu experiencia!"
statusEnjoy.Parent = statusBar

-- Crear las filas de scripts
local rowFrames = {}

local function refreshList()
    local count = 0
    for _, info in ipairs(scriptsList) do
        local row = rowFrames[info.name]
        if row then
            local show = true
            if currentView == "Favoritos" and not favorites[info.name] then
                show = false
            end
            if searchText ~= "" and not string.find(string.lower(info.name), string.lower(searchText), 1, true) then
                show = false
            end
            row.Visible = show
            if show then count = count + 1 end
        end
    end
    emptyLabel.Visible = (#scriptsList == 0)
    statusCount.Text = "Scripts: " .. tostring(#scriptsList)
end

local function setView(view)
    currentView = view
    for n, b in pairs(navBtns) do
        if n == view then
            b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            b.TextColor3 = Color3.fromRGB(0, 0, 0)
        else
            b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    if view == "Inicio" then
        listScroll.Visible = false
        searchBox.Visible = false
        secTitle.Visible = false
        secSub.Visible = false
        infoPanel.Visible = false
        copyPageBtn.Visible = false
        homePanel.Visible = true
        updateHome()
        headerTitle.Text = "INICIO"
        headerSub.Text = "Tu información en STAR BABY"
    elseif view == "Ajustes" then
        listScroll.Visible = false
        searchBox.Visible = false
        secTitle.Visible = true
        secSub.Visible = true
        infoPanel.Visible = true
        copyPageBtn.Visible = false
        homePanel.Visible = false
        infoText.Size = UDim2.new(1, -16, 1, -16)
        infoText.Text = "AJUSTES\n\n• Los scripts se prenden con Ejecutar y se apagan con Detener.\n• Para agregar un script, ponlo en la tabla scriptsList y su funcion en scriptFuncs, o pasamelo a mi y yo lo pongo.\n• Si un script no jala, avisame y lo arreglo."
        headerTitle.Text = "Ajustes"
        headerSub.Text = "Configuracion del hub"
    elseif view == "Info" then
        listScroll.Visible = false
        searchBox.Visible = false
        secTitle.Visible = true
        secSub.Visible = true
        infoPanel.Visible = true
        copyPageBtn.Visible = true
        homePanel.Visible = false
        infoText.Size = UDim2.new(1, -16, 1, -52)
        infoText.Text = "INFO\n\n★ STAR BABY SCRIPTS v9\nScripts: " .. tostring(#scriptsList) .. " — Estado: Online\n\nPagina:\n" .. PAGE_URL
        headerTitle.Text = "Info"
        headerSub.Text = "Acerca del hub"
    else
        listScroll.Visible = true
        searchBox.Visible = true
        secTitle.Visible = true
        secSub.Visible = true
        infoPanel.Visible = false
        copyPageBtn.Visible = false
        homePanel.Visible = false
        headerTitle.Text = "STAR BABY SCRIPTS"
        headerSub.Text = "Los mejores scripts en un solo lugar ★"
    end
    refreshList()
end

for _, info in ipairs(scriptsList) do
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 52)
    row.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    row.BorderSizePixel = 0
    row.Parent = listScroll

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 10)
    rowCorner.Parent = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.Color = Color3.fromRGB(255, 255, 255)
    rowStroke.Thickness = 1
    rowStroke.Transparency = 0.5
    rowStroke.Parent = row

    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 36, 0, 36)
    icon.Position = UDim2.new(0, 8, 0, 8)
    icon.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    icon.BorderSizePixel = 0
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 18
    icon.TextColor3 = Color3.fromRGB(255, 255, 255)
    icon.Text = info.icon
    icon.Parent = row

    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(0, 8)
    iconCorner.Parent = icon

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -220, 0, 18)
    nameLabel.Position = UDim2.new(0, 52, 0, 7)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 13
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Text = info.name
    nameLabel.Parent = row

    -- Etiqueta de KEY (SIN KEY = no pide key, KEY = si pide key)
    local keyBadge = Instance.new("TextLabel")
    keyBadge.Size = UDim2.new(0, 62, 0, 16)
    keyBadge.Position = UDim2.new(1, -212, 0, 8)
    keyBadge.BorderSizePixel = 0
    keyBadge.Font = Enum.Font.GothamBold
    keyBadge.TextSize = 10
    keyBadge.Text = info.key or ""
    keyBadge.Visible = info.key ~= nil
    if info.key == "SIN KEY" then
        keyBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        keyBadge.TextColor3 = Color3.fromRGB(0, 0, 0)
    else
        keyBadge.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        keyBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    keyBadge.Parent = row

    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 8)
    keyCorner.Parent = keyBadge

    local keyStroke = Instance.new("UIStroke")
    keyStroke.Color = Color3.fromRGB(255, 255, 255)
    keyStroke.Thickness = 1
    keyStroke.Transparency = 0.6
    keyStroke.Parent = keyBadge

    local descLabel = Instance.new("TextLabel")
    descLabel.Size = UDim2.new(1, -150, 0, 26)
    descLabel.Position = UDim2.new(0, 52, 0, 25)
    descLabel.BackgroundTransparency = 1
    descLabel.Font = Enum.Font.Gotham
    descLabel.TextSize = 10
    descLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
    descLabel.TextXAlignment = Enum.TextXAlignment.Left
    descLabel.TextYAlignment = Enum.TextYAlignment.Top
    descLabel.TextWrapped = true
    descLabel.Text = info.desc
    descLabel.Parent = row

    local runBtn = Instance.new("TextButton")
    runBtn.Size = UDim2.new(0, 72, 0, 26)
    runBtn.Position = UDim2.new(1, -112, 0, 13)
    runBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    runBtn.BorderSizePixel = 0
    runBtn.Font = Enum.Font.GothamBold
    runBtn.TextSize = 11
    runBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
    runBtn.Text = "▶ Ejecutar"
    runBtn.Parent = row

    local runCorner = Instance.new("UICorner")
    runCorner.CornerRadius = UDim.new(0, 8)
    runCorner.Parent = runBtn

    local favBtn = Instance.new("TextButton")
    favBtn.Size = UDim2.new(0, 26, 0, 26)
    favBtn.Position = UDim2.new(1, -34, 0, 13)
    favBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    favBtn.BorderSizePixel = 0
    favBtn.Font = Enum.Font.GothamBold
    favBtn.TextSize = 14
    favBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    favBtn.Text = favorites[info.name] and "★" or "☆"
    favBtn.Parent = row

    local favCorner = Instance.new("UICorner")
    favCorner.CornerRadius = UDim.new(0, 8)
    favCorner.Parent = favBtn

    local favStroke = Instance.new("UIStroke")
    favStroke.Color = Color3.fromRGB(255, 255, 255)
    favStroke.Thickness = 1
    favStroke.Transparency = 0.6
    favStroke.Parent = favBtn

    runBtn.MouseButton1Click:Connect(function()
        if info.url then
            -- Script externo (Chilli Hub, Sena Hub, etc.): corre su
            -- loadstring y abre su propio menu. No se apaga con Detener
            -- porque ya abrio su hub.
            local ok = pcall(function()
                loadstring(game:HttpGet(info.url))()
            end)
            if ok then
                onScriptExecuted()
            end
        else
            local on = not running[info.name]
            running[info.name] = on
            local fn = scriptFuncs[info.name]
            if fn then
                pcall(fn, on)
            end
            if on then
                onScriptExecuted()
                runBtn.Text = "■ Detener"
                runBtn.BackgroundColor3 = Color3.fromRGB(180, 180, 180)
            else
                runBtn.Text = "▶ Ejecutar"
                runBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    end)

    favBtn.MouseButton1Click:Connect(function()
        favorites[info.name] = not favorites[info.name]
        if favorites[info.name] then
            favBtn.Text = "★"
        else
            favBtn.Text = "☆"
        end
        saveUserData()
        updateHome()
        refreshList()
    end)

    rowFrames[info.name] = row
end

for n, b in pairs(navBtns) do
    b.MouseButton1Click:Connect(function()
        setView(n)
    end)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    searchText = searchBox.Text
    refreshList()
end)

setView("Inicio")

print("STAR BABY SCRIPTS Hub v9 cargado (SIN PROBAR).")
