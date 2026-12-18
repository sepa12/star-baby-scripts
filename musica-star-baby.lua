-- STAR BABY MUSICA | Universal | Solo tu escuchas la musica
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("StarBabyMusica") then guiParent.StarBabyMusica:Destroy() end

local sound = Instance.new("Sound")
sound.Name = "StarBabyMusicSound"
sound.Volume = 0.5
sound.Looped = true
sound.Parent = guiParent

-- Belica / alucin: corridos tumbados publicos verificados 2026-12-17 (allthings.how)
-- Ojo: Peso Pluma/Natanael/Fuerza Regida originales no estan en catalogo publico Roblox;
-- estos son corridos belicos estilo alucin que si cargan en juego.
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
    {name = "Gigachad Phonk", id = "134366188285514"},
    {name = "Metamorphosis Phonk", id = "15689451063"},
    {name = "Brazilian Phonk Fiesta", id = "125498129824026"},
}

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyMusica"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = obj
end
local function label(parent, text, pos, size, fontSize, color)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text
    l.Position = pos
    l.Size = size
    l.Font = Enum.Font.GothamBold
    l.TextSize = fontSize or 14
    l.TextColor3 = color or Color3.fromRGB(255,255,255)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end
local function button(parent, text, pos, size, bg)
    local b = Instance.new("TextButton")
    b.Text = text
    b.Position = pos
    b.Size = size
    b.BackgroundColor3 = bg or Color3.fromRGB(0,120,255)
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b, 8)
    return b
end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 340, 0, 430)
frame.Position = UDim2.new(0.5, -170, 0.5, -215)
frame.BackgroundColor3 = Color3.fromRGB(10,15,35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
corner(frame, 14)
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0,170,255)
stroke.Thickness = 2
stroke.Parent = frame

label(frame, "STAR BABY MUSICA", UDim2.new(0,14,0,8), UDim2.new(0,240,0,28), 20, Color3.fromRGB(0,200,255))
local status = label(frame, "Elige una cancion o pega un ID", UDim2.new(0,14,0,38), UDim2.new(0,312,0,22), 13, Color3.fromRGB(190,220,255))

local input = Instance.new("TextBox")
input.PlaceholderText = "Pega el ID de la cancion aqui"
input.Text = ""
input.Position = UDim2.new(0,14,0,64)
input.Size = UDim2.new(0,312,0,36)
input.BackgroundColor3 = Color3.fromRGB(25,35,65)
input.TextColor3 = Color3.fromRGB(255,255,255)
input.PlaceholderColor3 = Color3.fromRGB(150,170,200)
input.Font = Enum.Font.Gotham
input.TextSize = 14
input.ClearTextOnFocus = false
input.Parent = frame
corner(input, 8)

local currentId = ""
local function playId(id, name)
    id = tostring(id):gsub("%D", "")
    if id == "" then status.Text = "Pega un ID primero"; return end
    currentId = id
    input.Text = id
    sound.SoundId = "rbxassetid://" .. id
    sound:Play()
    status.Text = "Sonando: " .. (name or id)
end

local playBtn = button(frame, "▶ REPRODUCIR", UDim2.new(0,14,0,108), UDim2.new(0,150,0,38), Color3.fromRGB(0,170,80))
playBtn.MouseButton1Click:Connect(function() playId(input.Text) end)
local stopBtn = button(frame, "■ PARAR", UDim2.new(0,176,0,108), UDim2.new(0,150,0,38), Color3.fromRGB(200,40,60))
stopBtn.MouseButton1Click:Connect(function() sound:Stop(); status.Text = "Musica parada" end)

local volLabel = label(frame, "Volumen: 50%", UDim2.new(0,14,0,154), UDim2.new(0,130,0,24), 14)
local volDown = button(frame, "-", UDim2.new(0,150,0,150), UDim2.new(0,44,0,32), Color3.fromRGB(40,60,110))
local volUp = button(frame, "+", UDim2.new(0,202,0,150), UDim2.new(0,44,0,32), Color3.fromRGB(40,60,110))
local loopBtn = button(frame, "Loop: SI", UDim2.new(0,254,0,150), UDim2.new(0,72,0,32), Color3.fromRGB(40,60,110))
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

label(frame, "Belica / Alucin + Phonk:", UDim2.new(0,14,0,190), UDim2.new(0,240,0,22), 14, Color3.fromRGB(0,200,255))
local list = Instance.new("ScrollingFrame")
list.Position = UDim2.new(0,14,0,216)
list.Size = UDim2.new(0,312,0,196)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.Parent = frame
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,6)
layout.Parent = list

local function addSongButton(name, id)
    local b = button(list, "♪ " .. name, UDim2.new(0,0,0,0), UDim2.new(0,300,0,34), Color3.fromRGB(25,45,90))
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.MouseButton1Click:Connect(function() playId(id, name) end)
    list.CanvasSize = UDim2.new(0,0,0,(#list:GetChildren()-1)*40)
end
for _, s in ipairs(songs) do addSongButton(s.name, s.id) end

local closeBtn = button(frame, "X", UDim2.new(1,-40,0,8), UDim2.new(0,30,0,30), Color3.fromRGB(200,40,60))
closeBtn.MouseButton1Click:Connect(function() sound:Stop(); sound:Destroy(); gui:Destroy() end)
local minBtn = button(frame, "-", UDim2.new(1,-76,0,8), UDim2.new(0,30,0,30), Color3.fromRGB(40,60,110))

local floatBtn = button(gui, "♪", UDim2.new(0,16,0.5,-28), UDim2.new(0,56,0,56), Color3.fromRGB(0,120,255))
floatBtn.TextSize = 28
floatBtn.Visible = false
corner(floatBtn, 28)
minBtn.MouseButton1Click:Connect(function() frame.Visible = false; floatBtn.Visible = true end)
floatBtn.MouseButton1Click:Connect(function() frame.Visible = true; floatBtn.Visible = false end)

-- Agregar favorito: doble toque en REPRODUCIR con ID nuevo lo guarda en la lista
local lastClick = 0
playBtn.MouseButton1Click:Connect(function()
    local now = tick()
    if now - lastClick < 0.5 and currentId ~= "" then
        addSongButton("Favorita " .. currentId, currentId)
        status.Text = "Agregada a favoritos"
    end
    lastClick = now
end)
