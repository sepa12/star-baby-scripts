-- STAR BABY SCRIPTS | Hub v10 (SIN PROBAR)
-- Para Delta Executor en iPhone.
-- CAMBIO v10 (RENOVACION VISUAL COMPLETA, con capturas de referencia):
--  * PIE DE PAGINA: las 4 etiquetas del pie ya no se enciman. Posiciones
--    fijas con anchos medidos, fuente 11, "¡Disfruta tu experiencia!" se
--    acorta a "¡Disfruta!" y cada texto lleva TextTruncate por seguridad.
--  * ENCABEZADOS: cada vista tiene su propio titulo y subtitulo:
--    Inicio = INICIO / Informacion del usuario; Scripts = SCRIPTS /
--    Scripts disponibles; Favoritos = FAVORITOS / Mis favoritos;
--    Ajustes = AJUSTES / Configuracion del hub; Info = INFO /
--    Acerca de STAR BABY. Se elimino la fila "» Scripts Disponibles"
--    que salia en todas las pestanas (era redundante con el encabezado).
--  * INICIO: tarjeta redisenada. Avatar + nombre + Display Name + ID +
--    fecha "Desde:" en el bloque de identidad. Las estadisticas ahora
--    son 2 cajas visuales (EJECUTADOS y FAVORITOS) con numero grande.
--  * SCRIPTS: iconos uniformes "★" en todas las filas (antes "»" y "★"
--    se veian al azar). El buscador ahora alinea el texto a la izquierda.
--    Al ejecutar un script externo, el boton pasa a "Abierto" para que
--    se vea que ya se ejecuto. Los locales siguen con Ejecutar/Detener.
--  * FAVORITOS: mensaje elegante cuando no hay favoritos, y mensajes
--    distintos para "sin scripts" y "sin resultados de busqueda".
--  * AJUSTES: ahora es un panel de configuracion real con 3 apartados
--    (COMO USAR, AGREGAR SCRIPTS, MIS DATOS) y un boton que SI funciona:
--    "Restablecer mis datos" (borra el archivo y reinicia contadores y
--    favoritos). No se agregaron opciones sin funcionamiento.
--  * INFO: filas ordenadas (Version / Estado / Scripts), enlace de la
--    pagina en su propia linea y boton Copiar. No hay boton "Abrir"
--    porque Roblox/Delta no deja abrir el navegador desde el juego.
--  * DISENO: se quitaron las estrellas de 4 puntas (no existen en la
--    se veian como cuadritos □). Solo queda "★", que si se ve, y hay
--    menos estrellas decorativas (6 en la barra, 10 en el contenido)
--    para un fondo mas limpio. El boton de cerrar ya no es rojo:
--    ahora es blanco con X negra (negro, gris y blanco solamente).
--    El boton flotante ahora esta arriba a la izquierda (antes al
--    centro), para que no tape el centro de la pantalla.
--  * No se elimino ni se modifico ninguna funcion actual. Los 6 scripts,
--    sus URLs, el guardado de datos y el loadstring siguen iguales.
-- CAMBIO v9 (INICIO = INFORMACION DEL USUARIO): panel con avatar,
-- nombre, Display Name, ID, fecha de primera vez, ejecutados y
-- favoritos, guardados en StarBabyHub/userdata.json.
-- CAMBIO v8 (link de la pagina en el hub): vista Info con PAGE_URL y
-- boton "Copiar link de la pagina".
-- NO PROBADO en el juego todavia.
-- ADVERTENCIA: usar scripts te puede banear la cuenta. Usalo bajo tu propio riesgo.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer

-- UI parent: gethui / CoreGui (PlayerGui no mostro la UI en Delta)
local parent
pcall(function() parent = gethui() end)
if not parent then
    pcall(function() parent = game:GetService("CoreGui") end)
end
if not parent then
    parent = player:WaitForChild("PlayerGui")
end

-- Link de la pagina del hub (se muestra en la vista Info)
local PAGE_URL = "https://sepa12.github.io/star-baby-scripts/"

-- ============================================================
-- SCRIPTS (todos de Steal an Egg, todos SIN KEY)
-- Formato: {name = "Nombre", desc = "Descripcion corta.", icon = "★",
--           key = "SIN KEY" o "KEY", url = "https://..."}
--  * Si pones "url", el boton Ejecutar corre ese loadstring (abre el
--    hub externo). Si NO pones "url", pon su funcion en scriptFuncs
--    ["Nombre"] = function(on) ... end (on = true prende, on = false apaga)
--  * "key" es la etiqueta que se ve en la fila: "SIN KEY" (no pide key)
--    o "KEY" (si pide key). Si no la pones, no sale etiqueta.
-- ============================================================
local scriptsList = {
    {name = "Chilli Hub", desc = "Auto Steal, Instant Steal, ESP, Fly y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua"},
    {name = "Sena Hub", desc = "Auto Steal, Botting Mode, Rift, Auto Hatch y mas.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/senarblx/sena/refs/heads/main/loader"},
    {name = "Monarch Hub", desc = "Auto Steal Eggs, Auto Farm, Auto Place.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/nobuxy/monarch.win/refs/heads/main/Monarch.lua"},
    {name = "FoxName Hub", desc = "Auto Steal, God Mode, Auto Upgrade Base, Fuse.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/caomod2077/Script/refs/heads/main/Fn-stealanegg.lua"},
    {name = "BigFroot", desc = "Auto Steal Eggs, Auto Hatch, Anti-Ban.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/hanniii1/Loader/refs/heads/main/BFLoader.lua"},
    {name = "CloutHub", desc = "Egg Sniper, Auto Steal, God Mode, Auto Claim.", icon = "★", key = "SIN KEY", url = "https://raw.githubusercontent.com/ClouthubOnTop/Loader/main/main.lua"},
}

-- Funciones de los scripts (una por nombre en scriptsList, solo si NO
-- tienen "url" arriba)
local scriptFuncs = {}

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
-- Solo "★" (la estrella de 4 puntas no existe en la fuente y se veia
-- Pocas y discretas, para un fondo limpio. Llamar ANTES de poner los
-- botones/texto para que las estrellas queden detras de ellos.
local function makeStars(parentFrame, count)
    for i = 1, count do
        local size = math.random(6, 11)
        local s = Instance.new("TextLabel")
        s.Size = UDim2.new(0, size, 0, size)
        s.Position = UDim2.new(math.random(), 0, math.random(), 0)
        s.BackgroundTransparency = 1
        s.Font = Enum.Font.GothamBold
        s.TextSize = size
        s.TextColor3 = Color3.fromRGB(255, 255, 255)
        s.Text = "★"
        s.TextTransparency = 0.3 + math.random() * 0.3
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

-- Estrellas que se mueven en el fondo de la barra lateral (pocas)
makeStars(sidebar, 6)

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

-- Estrellas que se mueven en el fondo del area de contenido (pocas)
makeStars(content, 10)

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

-- Cerrar: blanco con X negra (negro, gris y blanco solamente, sin rojo)
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
closeBtn.Text = "X"
closeBtn.Parent = content

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

-- Boton flotante para reabrir (arriba a la izquierda, no tapa el centro)
local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatBtn"
floatBtn.Size = UDim2.new(0, 80, 0, 32)
floatBtn.Position = UDim2.new(0, 10, 0, 60)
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

-- Encabezado (titulo y subtitulo cambian en cada vista)
local headerTitle = Instance.new("TextLabel")
headerTitle.Size = UDim2.new(1, -70, 0, 26)
headerTitle.Position = UDim2.new(0, 14, 0, 6)
headerTitle.BackgroundTransparency = 1
headerTitle.Font = Enum.Font.GothamBold
headerTitle.TextSize = 20
headerTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.Text = "INICIO"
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
headerSub.Text = "Información del usuario"
headerSub.Parent = content

-- Buscador (solo se ve en Scripts y Favoritos)
local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(0, 140, 0, 26)
searchBox.Position = UDim2.new(1, -154, 0, 52)
searchBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
searchBox.BorderSizePixel = 0
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBox.TextXAlignment = Enum.TextXAlignment.Left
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
listScroll.Size = UDim2.new(1, -28, 0, 170)
listScroll.Position = UDim2.new(0, 14, 0, 82)
listScroll.BackgroundTransparency = 1
listScroll.BorderSizePixel = 0
listScroll.ScrollBarThickness = 5
listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
listScroll.Parent = content

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.Parent = listScroll

-- Mensaje cuando la lista esta vacia (el texto cambia segun la vista)
local emptyLabel = Instance.new("TextLabel")
emptyLabel.Size = UDim2.new(1, 0, 0, 60)
emptyLabel.BackgroundTransparency = 1
emptyLabel.Font = Enum.Font.Gotham
emptyLabel.TextSize = 12
emptyLabel.TextColor3 = Color3.fromRGB(210, 210, 210)
emptyLabel.Text = "Sin scripts todavia."
emptyLabel.Visible = false
emptyLabel.Parent = listScroll

-- Panel de INICIO: INFORMACION DEL USUARIO (se muestra en vez de la lista)
local homePanel = Instance.new("Frame")
homePanel.Size = UDim2.new(1, -28, 0, 170)
homePanel.Position = UDim2.new(0, 14, 0, 82)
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
homeTitle.Position = UDim2.new(0, 12, 0, 10)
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
homeAvatar.Position = UDim2.new(0, 12, 0, 34)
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

-- Bloque de identidad: usuario, Display Name, ID y fecha
local homeUserName = Instance.new("TextLabel")
homeUserName.Size = UDim2.new(1, -100, 0, 18)
homeUserName.Position = UDim2.new(0, 88, 0, 34)
homeUserName.BackgroundTransparency = 1
homeUserName.Font = Enum.Font.GothamBold
homeUserName.TextSize = 15
homeUserName.TextColor3 = Color3.fromRGB(255, 255, 255)
homeUserName.TextXAlignment = Enum.TextXAlignment.Left
homeUserName.Text = "@" .. player.Name
homeUserName.Parent = homePanel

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

local homeSince = Instance.new("TextLabel")
homeSince.Size = UDim2.new(1, -100, 0, 16)
homeSince.Position = UDim2.new(0, 88, 0, 84)
homeSince.BackgroundTransparency = 1
homeSince.Font = Enum.Font.Gotham
homeSince.TextSize = 12
homeSince.TextColor3 = Color3.fromRGB(170, 170, 170)
homeSince.TextXAlignment = Enum.TextXAlignment.Left
homeSince.Text = "Desde: —"
homeSince.Parent = homePanel

-- Linea divisoria
local homeDivider = Instance.new("Frame")
homeDivider.Size = UDim2.new(1, -24, 0, 1)
homeDivider.Position = UDim2.new(0, 12, 0, 108)
homeDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
homeDivider.BackgroundTransparency = 0.75
homeDivider.BorderSizePixel = 0
homeDivider.Parent = homePanel

-- Estadisticas como 2 cajas visuales (numero grande + etiqueta)
local function makeStatBox(x, captionText)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 182, 0, 44)
    box.Position = UDim2.new(0, x, 0, 118)
    box.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    box.BorderSizePixel = 0
    box.Parent = homePanel
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 10)
    bc.Parent = box
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(255, 255, 255)
    bs.Thickness = 1
    bs.Transparency = 0.6
    bs.Parent = box
    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(1, 0, 0, 20)
    v.Position = UDim2.new(0, 0, 0, 4)
    v.BackgroundTransparency = 1
    v.Font = Enum.Font.GothamBold
    v.TextSize = 18
    v.TextColor3 = Color3.fromRGB(255, 255, 255)
    v.TextXAlignment = Enum.TextXAlignment.Center
    v.Text = "0"
    v.Parent = box
    local c = Instance.new("TextLabel")
    c.Size = UDim2.new(1, 0, 0, 12)
    c.Position = UDim2.new(0, 0, 0, 26)
    c.BackgroundTransparency = 1
    c.Font = Enum.Font.Gotham
    c.TextSize = 9
    c.TextColor3 = Color3.fromRGB(170, 170, 170)
    c.TextXAlignment = Enum.TextXAlignment.Center
    c.Text = captionText
    c.Parent = box
    return v
end

local homeExecuted = makeStatBox(12, "EJECUTADOS")
local homeFavs = makeStatBox(208, "FAVORITOS")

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
    homeSince.Text = "Desde: " .. os.date("%d/%m/%Y", userData.firstUse)
    homeExecuted.Text = tostring(userData.executed)
    homeFavs.Text = tostring(favoritesCount())
end

-- Se llama cada vez que se ejecuta un script
local function onScriptExecuted()
    userData.executed = userData.executed + 1
    saveUserData()
    updateHome()
end

-- Panel de AJUSTES: panel de configuracion real (con scroll si hace falta)
local settingsPanel = Instance.new("ScrollingFrame")
settingsPanel.Size = UDim2.new(1, -28, 0, 170)
settingsPanel.Position = UDim2.new(0, 14, 0, 82)
settingsPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
settingsPanel.BorderSizePixel = 0
settingsPanel.ScrollBarThickness = 5
settingsPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsPanel.Visible = false
settingsPanel.Parent = content

local settingsCorner = Instance.new("UICorner")
settingsCorner.CornerRadius = UDim.new(0, 10)
settingsCorner.Parent = settingsPanel

local settingsStroke = Instance.new("UIStroke")
settingsStroke.Color = Color3.fromRGB(255, 255, 255)
settingsStroke.Thickness = 1
settingsStroke.Transparency = 0.7
settingsStroke.Parent = settingsPanel

local settingsLayout = Instance.new("UIListLayout")
settingsLayout.Padding = UDim.new(0, 8)
settingsLayout.Parent = settingsPanel

local settingsPad = Instance.new("UIPadding")
settingsPad.PaddingTop = UDim.new(0, 8)
settingsPad.PaddingBottom = UDim.new(0, 8)
settingsPad.PaddingLeft = UDim.new(0, 8)
settingsPad.PaddingRight = UDim.new(0, 8)
settingsPad.Parent = settingsPanel

-- Apartado de ajustes: titulo + texto
local function makeSettingSection(title, body, height)
    local sec = Instance.new("Frame")
    sec.Size = UDim2.new(1, 0, 0, height)
    sec.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    sec.BorderSizePixel = 0
    sec.Parent = settingsPanel
    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(0, 8)
    sc.Parent = sec
    local ss = Instance.new("UIStroke")
    ss.Color = Color3.fromRGB(255, 255, 255)
    ss.Thickness = 1
    ss.Transparency = 0.6
    ss.Parent = sec
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -16, 0, 16)
    t.Position = UDim2.new(0, 8, 0, 6)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.TextColor3 = Color3.fromRGB(255, 255, 255)
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = title
    t.Parent = sec
    local b = Instance.new("TextLabel")
    b.Size = UDim2.new(1, -16, 0, height - 26)
    b.Position = UDim2.new(0, 8, 0, 22)
    b.BackgroundTransparency = 1
    b.Font = Enum.Font.Gotham
    b.TextSize = 11
    b.TextColor3 = Color3.fromRGB(200, 200, 200)
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextYAlignment = Enum.TextYAlignment.Top
    b.TextWrapped = true
    b.Text = body
    b.Parent = sec
    return sec
end

makeSettingSection("CÓMO USAR",
    "Enciende un script con Ejecutar. Los scripts con su propio menú se abren al ejecutarlos. Los demás se apagan con Detener.", 62)
makeSettingSection("AGREGAR SCRIPTS",
    "Para agregar un script, pásamelo a mí con su nombre y yo lo agrego al hub.", 48)
makeSettingSection("MIS DATOS",
    "Tus datos (primera vez, ejecutados y favoritos) se guardan en tu dispositivo.", 48)

-- Boton que SI funciona: restablecer mis datos
local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(1, 0, 0, 32)
resetBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
resetBtn.BorderSizePixel = 0
resetBtn.Font = Enum.Font.GothamBold
resetBtn.TextSize = 13
resetBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
resetBtn.Text = "Restablecer mis datos"
resetBtn.Parent = settingsPanel

local resetCorner = Instance.new("UICorner")
resetCorner.CornerRadius = UDim.new(0, 8)
resetCorner.Parent = resetBtn

-- Panel de INFO: filas ordenadas + enlace de la pagina + copiar
local infoPanel = Instance.new("Frame")
infoPanel.Size = UDim2.new(1, -28, 0, 170)
infoPanel.Position = UDim2.new(0, 14, 0, 82)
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

local infoTitle = Instance.new("TextLabel")
infoTitle.Size = UDim2.new(1, -24, 0, 16)
infoTitle.Position = UDim2.new(0, 12, 0, 10)
infoTitle.BackgroundTransparency = 1
infoTitle.Font = Enum.Font.GothamBold
infoTitle.TextSize = 13
infoTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
infoTitle.TextXAlignment = Enum.TextXAlignment.Left
infoTitle.Text = "★  STAR BABY SCRIPTS"
infoTitle.Parent = infoPanel

-- Fila de info: etiqueta a la izquierda, valor a la derecha
local function makeInfoRow(y, labelText, valueText)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0, 90, 0, 18)
    l.Position = UDim2.new(0, 12, 0, y)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Gotham
    l.TextSize = 12
    l.TextColor3 = Color3.fromRGB(170, 170, 170)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = labelText
    l.Parent = infoPanel
    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(1, -110, 0, 18)
    v.Position = UDim2.new(0, 102, 0, y)
    v.BackgroundTransparency = 1
    v.Font = Enum.Font.GothamBold
    v.TextSize = 12
    v.TextColor3 = Color3.fromRGB(255, 255, 255)
    v.TextXAlignment = Enum.TextXAlignment.Right
    v.Text = valueText
    v.Parent = infoPanel
    return v
end

makeInfoRow(32, "Versión", "v10")
makeInfoRow(52, "Estado", "Online")
local infoScriptsValue = makeInfoRow(72, "Scripts", tostring(#scriptsList))

-- Linea divisoria
local infoDivider = Instance.new("Frame")
infoDivider.Size = UDim2.new(1, -24, 0, 1)
infoDivider.Position = UDim2.new(0, 12, 0, 96)
infoDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
infoDivider.BackgroundTransparency = 0.75
infoDivider.BorderSizePixel = 0
infoDivider.Parent = infoPanel

local infoPageLabel = Instance.new("TextLabel")
infoPageLabel.Size = UDim2.new(1, -24, 0, 12)
infoPageLabel.Position = UDim2.new(0, 12, 0, 104)
infoPageLabel.BackgroundTransparency = 1
infoPageLabel.Font = Enum.Font.Gotham
infoPageLabel.TextSize = 11
infoPageLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
infoPageLabel.TextXAlignment = Enum.TextXAlignment.Left
infoPageLabel.Text = "Página"
infoPageLabel.Parent = infoPanel

local infoPageUrl = Instance.new("TextLabel")
infoPageUrl.Size = UDim2.new(1, -24, 0, 14)
infoPageUrl.Position = UDim2.new(0, 12, 0, 118)
infoPageUrl.BackgroundTransparency = 1
infoPageUrl.Font = Enum.Font.Gotham
infoPageUrl.TextSize = 11
infoPageUrl.TextColor3 = Color3.fromRGB(255, 255, 255)
infoPageUrl.TextXAlignment = Enum.TextXAlignment.Left
infoPageUrl.Text = PAGE_URL
infoPageUrl.Parent = infoPanel

-- Boton para copiar el link de la pagina
local copyPageBtn = Instance.new("TextButton")
copyPageBtn.Size = UDim2.new(1, -16, 0, 32)
copyPageBtn.Position = UDim2.new(0, 8, 1, -40)
copyPageBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
copyPageBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
copyPageBtn.Font = Enum.Font.GothamBold
copyPageBtn.TextSize = 13
copyPageBtn.Text = "Copiar link de la pagina"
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
        copyPageBtn.Text = "¡Copiado!"
    else
        copyPageBtn.Text = "No se pudo copiar"
    end
    task.delay(1.5, function()
        copyPageBtn.Text = "Copiar link de la pagina"
    end)
end)

-- Barra de estado (abajo): 4 etiquetas con anchos medidos, sin encimarse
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
statusText.Size = UDim2.new(0, 95, 1, 0)
statusText.Position = UDim2.new(0, 10, 0, 0)
statusText.BackgroundTransparency = 1
statusText.Font = Enum.Font.GothamBold
statusText.TextSize = 11
statusText.TextColor3 = Color3.fromRGB(255, 255, 255)
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.TextTruncate = Enum.TextTruncate.AtEnd
statusText.Text = "Estado: Online"
statusText.Parent = statusBar

local statusCount = Instance.new("TextLabel")
statusCount.Size = UDim2.new(0, 80, 1, 0)
statusCount.Position = UDim2.new(0, 110, 0, 0)
statusCount.BackgroundTransparency = 1
statusCount.Font = Enum.Font.GothamBold
statusCount.TextSize = 11
statusCount.TextColor3 = Color3.fromRGB(255, 255, 255)
statusCount.TextXAlignment = Enum.TextXAlignment.Left
statusCount.TextTruncate = Enum.TextTruncate.AtEnd
statusCount.Text = "Scripts: 0"
statusCount.Parent = statusBar

local statusBrand = Instance.new("TextLabel")
statusBrand.Size = UDim2.new(0, 95, 1, 0)
statusBrand.Position = UDim2.new(0, 195, 0, 0)
statusBrand.BackgroundTransparency = 1
statusBrand.Font = Enum.Font.GothamBold
statusBrand.TextSize = 11
statusBrand.TextColor3 = Color3.fromRGB(255, 255, 255)
statusBrand.TextXAlignment = Enum.TextXAlignment.Center
statusBrand.TextTruncate = Enum.TextTruncate.AtEnd
statusBrand.Text = "★ STAR BABY"
statusBrand.Parent = statusBar

local statusEnjoy = Instance.new("TextLabel")
statusEnjoy.Size = UDim2.new(0, 97, 1, 0)
statusEnjoy.Position = UDim2.new(0, 295, 0, 0)
statusEnjoy.BackgroundTransparency = 1
statusEnjoy.Font = Enum.Font.Gotham
statusEnjoy.TextSize = 11
statusEnjoy.TextColor3 = Color3.fromRGB(170, 170, 170)
statusEnjoy.TextXAlignment = Enum.TextXAlignment.Right
statusEnjoy.TextTruncate = Enum.TextTruncate.AtEnd
statusEnjoy.Text = "¡Disfruta!"
statusEnjoy.Parent = statusBar

-- Crear las filas de scripts
local rowFrames = {}
local favBtns = {}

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
    -- Mensaje elegante segun la vista, solo cuando no hay nada que mostrar
    if count == 0 then
        emptyLabel.Visible = true
        if currentView == "Favoritos" then
            emptyLabel.Text = "Aún no tienes favoritos.\nToca la estrella ☆ de un script para guardarlo aquí."
        elseif #scriptsList == 0 then
            emptyLabel.Text = "Sin scripts todavia.\nPasame el script + nombre y lo agrego."
        else
            emptyLabel.Text = "No se encontró ningún script.\nPrueba con otro nombre."
        end
    else
        emptyLabel.Visible = false
    end
    statusCount.Text = "Scripts: " .. tostring(#scriptsList)
end

-- Encabezados de cada vista (titulo + subtitulo)
local viewHeaders = {
    Inicio = {"INICIO", "Información del usuario"},
    Scripts = {"SCRIPTS", "Scripts disponibles"},
    Favoritos = {"FAVORITOS", "Mis favoritos"},
    Ajustes = {"AJUSTES", "Configuración del hub"},
    Info = {"INFO", "Acerca de STAR BABY"},
}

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
    -- Encabezado propio de cada vista
    local h = viewHeaders[view]
    if h then
        headerTitle.Text = h[1]
        headerSub.Text = h[2]
    end
    -- Mostrar solo el panel de la vista actual
    if view == "Inicio" then
        listScroll.Visible = false
        searchBox.Visible = false
        homePanel.Visible = true
        settingsPanel.Visible = false
        infoPanel.Visible = false
        updateHome()
    elseif view == "Scripts" or view == "Favoritos" then
        listScroll.Visible = true
        searchBox.Visible = true
        homePanel.Visible = false
        settingsPanel.Visible = false
        infoPanel.Visible = false
    elseif view == "Ajustes" then
        listScroll.Visible = false
        searchBox.Visible = false
        homePanel.Visible = false
        settingsPanel.Visible = true
        infoPanel.Visible = false
    elseif view == "Info" then
        listScroll.Visible = false
        searchBox.Visible = false
        homePanel.Visible = false
        settingsPanel.Visible = false
        infoPanel.Visible = true
        infoScriptsValue.Text = tostring(#scriptsList)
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
            -- porque ya abrio su hub. El boton muestra "Abierto" para
            -- que se vea que ya se ejecuto.
            local ok = pcall(function()
                loadstring(game:HttpGet(info.url))()
            end)
            if ok then
                onScriptExecuted()
                runBtn.Text = "Abierto"
                runBtn.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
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
    favBtns[info.name] = favBtn
end

-- Restablecer mis datos (Ajustes): borra el archivo y reinicia todo
resetBtn.MouseButton1Click:Connect(function()
    pcall(function() delfile(DATA_FILE) end)
    userData.firstUse = os.time()
    userData.executed = 0
    for name, _ in pairs(favorites) do
        favorites[name] = nil
    end
    for _, fb in pairs(favBtns) do
        fb.Text = "☆"
    end
    saveUserData()
    updateHome()
    refreshList()
    resetBtn.Text = "¡Datos restablecidos!"
    task.delay(1.5, function()
        resetBtn.Text = "Restablecer mis datos"
    end)
end)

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

print("STAR BABY SCRIPTS Hub v10 cargado (SIN PROBAR).")
