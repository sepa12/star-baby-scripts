-- STAR BABY MUSICA | Plantilla principal STAR BABY SCRIPTS
-- Solo tu escuchas la musica (Sound local en PlayerGui).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("StarBabyMusica") then guiParent.StarBabyMusica:Destroy() end
if guiParent:FindFirstChild("StarBabyMusicSound") then guiParent.StarBabyMusicSound:Destroy() end

local sound = Instance.new("Sound")
sound.Name = "StarBabyMusicSound"
sound.Volume = 0.5
sound.Looped = true
sound.Parent = guiParent

-- Belica / alucin: corridos tumbados publicos verificados 2026-12-17.
local songs = {
    {name = "Peso Pluma Corridos", id = "72538646855770"},
    {name = "SALMO 5 Corrido Tumbado", id = "139420302652345"},
    {name = "A Mi No Me Da Miedo Belico", id = "73497890080763"},
    {name = "EL F150 Y EL PLOMO", id = "71677306230556"},
    {name = "MANADA DE UNO Belico", id = "127053107000790"},
    {name = "50 Por Los Radios", id = "114876298302622"},
    {name = "Nadie Creia En Mi Tumbado", id = "108797659765707"},
    {name = "Doble Vida Tumbado", id = "107557865132607"},
    {name = "Desde Abajo y Sin Miedo", id = "138684633911210"},
    {name = "Corrido Del 18", id = "87709332877745"},
    {name = "El Corrido De Los Perez", id = "106825867703341"},
    {name = "Trofeo en la vitrina", id = "109603300337880"},
    {name = "Maleante", id = "126337801814401"},
    {name = "Maleante Bendecido", id = "105941434636776"},
    {name = "PACAS Y VERDES", id = "122963950880930"},
    {name = "Olimpo", id = "89046302107348"},
    {name = "Gigachad Phonk", id = "134366188285514"},
    {name = "Metamorphosis Phonk", id = "15689451063"},
    {name = "Brazilian Phonk Fiesta", id = "125498129824026"},
}
local favorites = {}

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyMusica"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = obj
    return c
end
local function stroke(obj, transparency)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(255, 255, 255)
    s.Thickness = 1
    s.Transparency = transparency or 0.7
    s.Parent = obj
    return s
end
local function label(parent, text, pos, size, fontSize, color, bold)
    local l = Instance.new("TextLabel")
    l.TextStrokeTransparency = 1
    l.BackgroundTransparency = 1
    l.BorderSizePixel = 0
    l.Text = text
    l.Position = pos
    l.Size = size
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextSize = fontSize or 13
    l.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Parent = parent
    return l
end
local function button(parent, text, pos, size, bg, transparency)
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1
    b.Text = text
    b.Position = pos
    b.Size = size
    b.BackgroundColor3 = bg or Color3.fromRGB(18, 18, 20)
    b.BackgroundTransparency = transparency or 0.25
    b.BorderSizePixel = 0
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b, 8)
    stroke(b, 0.75)
    return b
end
local function card(parent, pos, size)
    local f = Instance.new("Frame")
    f.Position = pos
    f.Size = size
    f.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
    f.BackgroundTransparency = 0.35
    f.BorderSizePixel = 0
    f.ClipsDescendants = true
    f.Parent = parent
    corner(f, 10)
    stroke(f, 0.7)
    return f
end

-- Ventana principal ancha, igual que el hub (88% x 84%, max 820x460).
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 820, 0, 460)
main.Position = UDim2.new(0.5, -410, 0.5, -230)
main.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Active = true
main.Draggable = true
main.Parent = gui
corner(main, 18)
stroke(main, 0.6)

-- Fondo: foto de Brandon + velo oscuro, solo en el area de contenido.
do
    local bg = Instance.new("ImageLabel")
    bg.Name = "BackgroundPhoto"
    bg.Size = UDim2.new(0.78, 14, 1, 0)
    bg.Position = UDim2.new(0.22, -14, 0, 0)
    bg.BackgroundTransparency = 1
    bg.BorderSizePixel = 0
    bg.Image = "rbxassetid://112005693878234"
    bg.ScaleType = Enum.ScaleType.Crop
    bg.ZIndex = 0
    bg.ClipsDescendants = true
    bg.Parent = main
    corner(bg, 18)
    local veil = Instance.new("Frame")
    veil.Name = "BackgroundVeil"
    veil.Size = UDim2.new(0.78, 14, 1, 0)
    veil.Position = UDim2.new(0.22, -14, 0, 0)
    veil.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    veil.BackgroundTransparency = 0.25
    veil.BorderSizePixel = 0
    veil.ZIndex = 0
    veil.ClipsDescendants = true
    veil.Parent = main
    corner(veil, 18)
end

-- Pixeles enteros segun pantalla (igual que el hub, texto nitido).
do
    local function snapMain(center)
        local cam = workspace and workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        local w = math.floor(math.min(vp.X * 0.88, 820) + 0.5)
        local h = math.floor(math.min(vp.Y * 0.84, 460) + 0.5)
        main.Size = UDim2.new(0, w, 0, h)
        local p = main.Position
        local x = center and math.floor((vp.X - w) / 2 + 0.5) or math.floor(p.X.Scale * vp.X + p.X.Offset + 0.5)
        local y = center and math.floor((vp.Y - h) / 2 + 0.5) or math.floor(p.Y.Scale * vp.Y + p.Y.Offset + 0.5)
        x = math.max(0, math.min(x, math.max(0, vp.X - w)))
        y = math.max(0, math.min(y, math.max(0, vp.Y - h)))
        main.Position = UDim2.new(0, x, 0, y)
    end
    snapMain(true)
    local cam = workspace and workspace.CurrentCamera
    if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(snapMain) end
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            snapMain()
        end
    end)
end

-- Barra lateral solida, sin iconos en la navegacion.
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0.22, 0, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
sidebar.BorderSizePixel = 0
sidebar.ClipsDescendants = true
sidebar.Parent = main
corner(sidebar, 18)
do
    local fill = Instance.new("Frame")
    fill.Name = "SidebarRightFill"
    fill.Size = UDim2.new(0, 14, 1, 0)
    fill.Position = UDim2.new(1, -14, 0, 0)
    fill.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
    fill.BorderSizePixel = 0
    fill.ZIndex = 0
    fill.Parent = sidebar
end

local logoThumb = Instance.new("ImageLabel")
logoThumb.Name = "LogoPhoto"
logoThumb.Size = UDim2.new(0, 34, 0, 34)
logoThumb.Position = UDim2.new(0, 18, 0, 14)
logoThumb.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
logoThumb.BorderSizePixel = 0
logoThumb.Image = "rbxassetid://112005693878234"
logoThumb.ScaleType = Enum.ScaleType.Crop
logoThumb.Parent = sidebar
corner(logoThumb, 8)
label(sidebar, "STAR BABY", UDim2.new(0, 60, 0, 14), UDim2.new(1, -66, 0, 18), 15, nil, true)
label(sidebar, "SCRIPTS", UDim2.new(0, 60, 0, 32), UDim2.new(1, -66, 0, 14), 11, Color3.fromRGB(190, 190, 190), true)
label(sidebar, "Musica", UDim2.new(0, 60, 0, 46), UDim2.new(1, -66, 0, 14), 11, Color3.fromRGB(170, 170, 170))

do
    local div = Instance.new("Frame")
    div.Size = UDim2.new(1, -36, 0, 1)
    div.Position = UDim2.new(0, 18, 0, 64)
    div.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    div.BackgroundTransparency = 0.88
    div.BorderSizePixel = 0
    div.Parent = sidebar
    label(sidebar, "MAIN", UDim2.new(0, 20, 0, 74), UDim2.new(1, -36, 0, 14), 10, Color3.fromRGB(120, 120, 125), true)
end

local navNames = {"Inicio", "Canciones", "Favoritos", "Info"}
local navBtns = {}
local panels = {}
local headerTitle, headerSub, status
local setView
local navY = 86
for _, n in ipairs(navNames) do
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1
    b.Size = UDim2.new(1, -32, 0, 23)
    b.Position = UDim2.new(0, 16, 0, navY)
    b.BackgroundColor3 = Color3.fromRGB(38, 38, 42)
    b.BackgroundTransparency = 1
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = n
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = sidebar
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.Parent = b
    corner(b, 8)
    stroke(b, 0.85)
    local accent = Instance.new("Frame")
    accent.Name = "Accent"
    accent.Size = UDim2.new(0, 3, 0, 18)
    accent.Position = UDim2.new(0, 2, 0.5, -9)
    accent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    accent.BorderSizePixel = 0
    accent.Visible = false
    accent.Parent = b
    navBtns[n] = b
    b.MouseButton1Click:Connect(function() setView(n) end)
    navY = navY + 25
end

label(sidebar, player.Name, UDim2.new(0, 20, 1, -36), UDim2.new(1, -24, 0, 14), 11, nil, true)
local fpsLabel = label(sidebar, "Free", UDim2.new(0, 20, 1, -20), UDim2.new(1, -24, 0, 14), 9, Color3.fromRGB(150, 190, 255))
do
    local frames = 0
    RunService.Heartbeat:Connect(function() frames = frames + 1 end)
    task.spawn(function()
        while fpsLabel.Parent do
            frames = 0
            task.wait(1)
            fpsLabel.Text = "Free - " .. tostring(frames) .. " FPS"
        end
    end)
end

-- Area de contenido.
local content = Instance.new("Frame")
content.Size = UDim2.new(0.78, 0, 1, 0)
content.Position = UDim2.new(0.22, 0, 0, 0)
content.BackgroundTransparency = 1
content.ClipsDescendants = true
content.Parent = main

headerTitle = label(content, "INICIO", UDim2.new(0, 18, 0, 14), UDim2.new(1, -380, 0, 22), 16, nil, true)
headerSub = label(content, "Musica belica / alucin", UDim2.new(0, 18, 0, 36), UDim2.new(1, -380, 0, 14), 12, Color3.fromRGB(195, 195, 195))

-- Pill morada ES + buscador, como arriba en el hub.
local langPill = button(content, "ES", UDim2.new(1, -330, 0, 10), UDim2.new(0, 64, 0, 30), Color3.fromRGB(168, 85, 247), 0)
langPill.TextSize = 12
local searchFrame = Instance.new("Frame")
searchFrame.Size = UDim2.new(0, 150, 0, 30)
searchFrame.Position = UDim2.new(1, -258, 0, 10)
searchFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
searchFrame.BackgroundTransparency = 0.25
searchFrame.BorderSizePixel = 0
searchFrame.Parent = content
corner(searchFrame, 13)
stroke(searchFrame, 0.4)
local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -24, 1, 0)
searchBox.Position = UDim2.new(0, 12, 0, 0)
searchBox.BackgroundTransparency = 1
searchBox.BorderSizePixel = 0
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.TextStrokeTransparency = 1
searchBox.PlaceholderText = "Cantante o cancion + Enter"
searchBox.PlaceholderColor3 = Color3.fromRGB(160, 160, 160)
searchBox.Text = ""
searchBox.ClearTextOnFocus = false
searchBox.Parent = searchFrame

local minBtn = button(content, "—", UDim2.new(1, -64, 0, 10), UDim2.new(0, 24, 0, 24), Color3.fromRGB(25, 25, 28), 1)
local closeBtn = button(content, "X", UDim2.new(1, -36, 0, 10), UDim2.new(0, 24, 0, 24), Color3.fromRGB(25, 25, 28), 1)
do
    local div = Instance.new("Frame")
    div.Size = UDim2.new(1, -36, 0, 1)
    div.Position = UDim2.new(0, 18, 0, 50)
    div.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    div.BackgroundTransparency = 0.88
    div.BorderSizePixel = 0
    div.Parent = content
end
status = label(content, "Elige una cancion o pega un ID", UDim2.new(0, 18, 0, 54), UDim2.new(1, -36, 0, 18), 12, Color3.fromRGB(220, 220, 220), true)

-- Boton flotante con logo STAR BABY al minimizar; X cierra todo.
local floatBtn = Instance.new("TextButton")
floatBtn.TextStrokeTransparency = 1
floatBtn.Name = "FloatBtn"
floatBtn.Size = UDim2.new(0, 56, 0, 56)
floatBtn.Position = UDim2.new(0, 10, 0, 60)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
floatBtn.BorderSizePixel = 0
floatBtn.Text = ""
floatBtn.Visible = false
floatBtn.Active = true
floatBtn.Draggable = true
floatBtn.Parent = gui
local floatLogo = Instance.new("ImageLabel")
floatLogo.Size = UDim2.new(0, 48, 0, 48)
floatLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
floatLogo.AnchorPoint = Vector2.new(0.5, 0.5)
floatLogo.BackgroundTransparency = 1
floatLogo.BorderSizePixel = 0
floatLogo.Image = "rbxassetid://133893797792932"
floatLogo.ScaleType = Enum.ScaleType.Fit
floatLogo.Parent = floatBtn
corner(floatBtn, 12)
stroke(floatBtn, 0.3)
minBtn.MouseButton1Click:Connect(function() main.Visible = false; floatBtn.Visible = true end)
floatBtn.MouseButton1Click:Connect(function() main.Visible = true; floatBtn.Visible = false end)
closeBtn.MouseButton1Click:Connect(function()
    sound:Stop()
    sound:Destroy()
    gui:Destroy()
end)

local function makePanel(name)
    local p = Instance.new("Frame")
    p.Name = name
    p.Size = UDim2.new(1, -36, 1, -92)
    p.Position = UDim2.new(0, 18, 0, 80)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ClipsDescendants = true
    p.Visible = false
    p.Parent = content
    panels[name] = p
    return p
end
local homePanel = makePanel("Inicio")
local songsPanel = makePanel("Canciones")
local favPanel = makePanel("Favoritos")
local infoPanel = makePanel("Info")

local viewText = {
    Inicio = {"INICIO", "Musica belica / alucin"},
    Canciones = {"CANCIONES", "Belica / Alucin + Phonk"},
    Favoritos = {"FAVORITOS", "Tus canciones guardadas"},
    Info = {"INFO", "STAR BABY MUSICA"},
}
setView = function(name)
    for n, p in pairs(panels) do p.Visible = (n == name) end
    for n, b in pairs(navBtns) do
        local selected = (n == name)
        b.BackgroundTransparency = selected and 0 or 1
        local accent = b:FindFirstChild("Accent")
        if accent then accent.Visible = selected end
    end
    headerTitle.Text = viewText[name][1]
    headerSub.Text = viewText[name][2]
end

-- Inicio: tarjeta grande de reproduccion + controles.
local nowCard = card(homePanel, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 112))
local nowThumb = Instance.new("ImageLabel")
nowThumb.Size = UDim2.new(0, 58, 0, 58)
nowThumb.Position = UDim2.new(0, 14, 0, 14)
nowThumb.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
nowThumb.BorderSizePixel = 0
nowThumb.Image = "rbxassetid://112005693878234"
nowThumb.ScaleType = Enum.ScaleType.Crop
nowThumb.Parent = nowCard
corner(nowThumb, 10)
label(nowCard, "AHORA SUENA", UDim2.new(0, 86, 0, 14), UDim2.new(1, -100, 0, 16), 11, Color3.fromRGB(190, 190, 190), true)
local nowName = label(nowCard, "Nada todavia", UDim2.new(0, 86, 0, 32), UDim2.new(1, -100, 0, 24), 17, nil, true)
local nowSub = label(nowCard, "Solo tu escuchas la musica", UDim2.new(0, 86, 0, 58), UDim2.new(1, -100, 0, 18), 12, Color3.fromRGB(195, 195, 195))

local input = Instance.new("TextBox")
input.PlaceholderText = "Pega el ID de la cancion aqui"
input.Text = ""
input.Position = UDim2.new(0, 14, 1, -38)
input.Size = UDim2.new(1, -28, 0, 28)
input.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
input.BackgroundTransparency = 0.25
input.TextColor3 = Color3.fromRGB(255, 255, 255)
input.PlaceholderColor3 = Color3.fromRGB(160, 160, 160)
input.Font = Enum.Font.Gotham
input.TextSize = 13
input.TextXAlignment = Enum.TextXAlignment.Left
input.TextStrokeTransparency = 1
input.ClearTextOnFocus = false
input.Parent = nowCard
corner(input, 8)
stroke(input, 0.6)
do
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.Parent = input
end

local currentId = ""
local currentName = ""
local function playId(id, name)
    id = tostring(id):gsub("%D", "")
    if id == "" then status.Text = "Pega un ID primero"; return end
    currentId = id
    currentName = name or ("ID " .. id)
    input.Text = id
    sound.SoundId = "rbxassetid://" .. id
    sound:Play()
    nowName.Text = currentName
    nowSub.Text = "Sonando | Solo tu la escuchas"
    status.Text = "Sonando: " .. currentName
end

local controls = card(homePanel, UDim2.new(0, 0, 0, 122), UDim2.new(1, 0, 0, 96))
local playBtn = button(controls, "REPRODUCIR", UDim2.new(0, 14, 0, 12), UDim2.new(0.5, -20, 0, 34), Color3.fromRGB(255, 255, 255), 0)
playBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
local stopBtn = button(controls, "PARAR", UDim2.new(0.5, 6, 0, 12), UDim2.new(0.5, -20, 0, 34))
stopBtn.MouseButton1Click:Connect(function()
    sound:Stop()
    nowSub.Text = "Musica parada"
    status.Text = "Musica parada"
end)
local volLabel = label(controls, "Volumen: 50%", UDim2.new(0, 14, 0, 58), UDim2.new(0, 130, 0, 24), 13, nil, true)
local volDown = button(controls, "-", UDim2.new(0, 150, 0, 54), UDim2.new(0, 44, 0, 32))
local volUp = button(controls, "+", UDim2.new(0, 202, 0, 54), UDim2.new(0, 44, 0, 32))
local loopBtn = button(controls, "Loop: SI", UDim2.new(0, 254, 0, 54), UDim2.new(0, 82, 0, 32))
local favBtn = button(controls, "FAVORITO", UDim2.new(0, 344, 0, 54), UDim2.new(0, 96, 0, 32))
local function setVol(v)
    sound.Volume = math.clamp(v, 0, 1)
    volLabel.Text = "Volumen: " .. math.floor(sound.Volume * 100) .. "%"
end
volDown.MouseButton1Click:Connect(function() setVol(sound.Volume - 0.1) end)
volUp.MouseButton1Click:Connect(function() setVol(sound.Volume + 0.1) end)
loopBtn.MouseButton1Click:Connect(function()
    sound.Looped = not sound.Looped
    loopBtn.Text = sound.Looped and "Loop: SI" or "Loop: NO"
end)

-- Listas de tarjetas oscuras translucidas, como Juegos/Scripts.
local function makeList(panel)
    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, 0, 1, 0)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 5
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = panel
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.Parent = list
    local pad = Instance.new("UIPadding")
    pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent = list
    return list
end
local songList = makeList(songsPanel)
local favList = makeList(favPanel)
local favEmpty = label(favList, "Todavia no tienes favoritos. Toca FAVORITO en Inicio.", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 40), 13, Color3.fromRGB(220, 220, 220), true)
favEmpty.TextXAlignment = Enum.TextXAlignment.Center

local songCards = {}
local function addSongCard(list, name, id, track, subtitle)
    local row = card(list, UDim2.new(0, 0, 0, 0), UDim2.new(1, -8, 0, 52))
    local thumb = Instance.new("ImageLabel")
    thumb.Size = UDim2.new(0, 38, 0, 38)
    thumb.Position = UDim2.new(0, 8, 0, 7)
    thumb.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
    thumb.BorderSizePixel = 0
    thumb.Image = "rbxassetid://112005693878234"
    thumb.ScaleType = Enum.ScaleType.Crop
    thumb.Parent = row
    corner(thumb, 8)
    label(row, name, UDim2.new(0, 56, 0, 7), UDim2.new(1, -190, 0, 20), 14, nil, true)
    label(row, subtitle or "Belica / Alucin | Sin key", UDim2.new(0, 56, 0, 28), UDim2.new(1, -190, 0, 16), 11, Color3.fromRGB(195, 195, 195))
    local run = button(row, "REPRODUCIR", UDim2.new(1, -122, 0, 12), UDim2.new(0, 110, 0, 28), Color3.fromRGB(255, 255, 255), 0)
    run.TextColor3 = Color3.fromRGB(0, 0, 0)
    run.TextSize = 11
    run.MouseButton1Click:Connect(function() playId(id, name) end)
    if track then table.insert(songCards, {row = row, name = string.lower(name)}) end
    return row
end
for _, s in ipairs(songs) do addSongCard(songList, s.name, s.id, true) end

local function addFavorite()
    if currentId == "" then
        status.Text = "Primero reproduce una cancion"
        return
    end
    for _, f in ipairs(favorites) do
        if f.id == currentId then status.Text = "Ya esta en favoritos"; return end
    end
    local name = currentName ~= "" and currentName or ("Favorita " .. currentId)
    table.insert(favorites, {name = name, id = currentId})
    favEmpty.Visible = false
    addSongCard(favList, name, currentId, false)
    status.Text = "Agregada a favoritos"
end
favBtn.MouseButton1Click:Connect(addFavorite)

-- Doble toque en REPRODUCIR tambien guarda favorito (como antes).
local lastClick = 0
playBtn.MouseButton1Click:Connect(function()
    playId(input.Text)
    local now = tick()
    if now - lastClick < 0.5 and currentId ~= "" then addFavorite() end
    lastClick = now
end)

-- Buscador: filtra la lista local y con Enter busca por cantante/cancion en Roblox.
local resultRows = {}
local searching = false
local function urlEncode(text)
    return (string.gsub(text, "([^%w%-_%.~])", function(c) return string.format("%%%02X", string.byte(c)) end))
end
local function onlineSearch(query)
    if searching or query == "" then return end
    searching = true
    setView("Canciones")
    status.Text = "Buscando: " .. query .. " ..."
    for _, row in ipairs(resultRows) do row:Destroy() end
    resultRows = {}
    task.spawn(function()
        local ok, ids = pcall(function()
            local url = "https://catalog.roblox.com/v1/search/items?category=Audio&limit=12&keyword=" .. urlEncode(query)
            local data = HttpService:JSONDecode(game:HttpGet(url))
            local out = {}
            for _, item in ipairs(data.data or {}) do
                if item.id then table.insert(out, tostring(item.id)) end
            end
            return out
        end)
        if not ok or not ids or #ids == 0 then
            status.Text = "No encontre resultados, prueba otro nombre"
            searching = false
            return
        end
        local found = 0
        for _, id in ipairs(ids) do
            local name, creator = "Cancion " .. id, "Roblox"
            pcall(function()
                local d = HttpService:JSONDecode(game:HttpGet("https://economy.roblox.com/v2/assets/" .. id .. "/details"))
                if d.Name then name = d.Name end
                if d.Creator and d.Creator.Name then creator = d.Creator.Name end
            end)
            local row = addSongCard(songList, name, id, false, creator .. " | Resultado de busqueda")
            row.LayoutOrder = -100 + found
            table.insert(resultRows, row)
            found = found + 1
        end
        for _, item in ipairs(songCards) do item.row.Visible = false end
        status.Text = found .. " resultados para: " .. query
        searching = false
    end)
end
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(searchBox.Text)
    if q ~= "" then setView("Canciones") end
    for _, item in ipairs(songCards) do
        item.row.Visible = (q == "" or string.find(item.name, q, 1, true) ~= nil)
    end
    if q == "" then
        for _, row in ipairs(resultRows) do row:Destroy() end
        resultRows = {}
    end
end)
searchBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then onlineSearch(searchBox.Text) end
end)

-- Info.
local infoCard = card(infoPanel, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 150))
label(infoCard, "STAR BABY MUSICA", UDim2.new(0, 14, 0, 12), UDim2.new(1, -28, 0, 22), 16, nil, true)
local infoText = label(infoCard, "Musica belica y alucin dentro de Roblox. Solo tu escuchas la musica. Pega cualquier ID en Inicio o elige una cancion de la lista. Toca FAVORITO para guardarla.", UDim2.new(0, 14, 0, 42), UDim2.new(1, -28, 0, 70), 13, Color3.fromRGB(220, 220, 220))
infoText.TextWrapped = true
infoText.TextYAlignment = Enum.TextYAlignment.Top
infoText.TextTruncate = Enum.TextTruncate.None

setView("Inicio")
