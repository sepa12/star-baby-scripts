-- STAR BABY | Build Your WaterPark
-- Script propio, sin key. NO publicado: Brandon lo prueba primero.
-- Investigado 2026-12-16: el dinero es PASIVO (los invitados llegan,
-- se suben, comen y pagan solos); no hay pads de cobrar conocidos.
-- AUTO BUILD real (2026-12-16): remote verificado con espia de Brandon:
-- PlaceItem(item, gridX, gridZ, 0, 0, 0); TrussLadder con 5 argumentos.
-- Cuadricula inferida: centros de plot X -3400..3400, celda 10 studs,
-- worldX = centro - 605 + gridX*10, worldZ = -395 - gridZ*10.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer

local S = {
    speed = 16, jump = 50, fly = false, flySpeed = 50,
    espPlayers = false, espGuests = false,
    antiAfk = true, autoRewards = false, building = false, stopBuild = false,
    noclip = false, fullbright = false, fpsBoost = false, saved = {},
    highlights = {}, tab = "Inicio",
}

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyWaterPark"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(p, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 10); c.Parent = p; return c
end
local function stroke(p, col, tr)
    local s = Instance.new("UIStroke"); s.Color = col or Color3.fromRGB(60, 140, 255)
    s.Thickness = 1; s.Transparency = tr or 0.5; s.Parent = p; return s
end
local function label(parent, text, size, pos, font, ts, col, align)
    local l = Instance.new("TextLabel")
    l.TextStrokeTransparency = 1; l.Size = size; l.Position = pos
    l.BackgroundTransparency = 1; l.Font = font or Enum.Font.Gotham
    l.TextSize = ts or 16; l.TextColor3 = col or Color3.fromRGB(255, 255, 255)
    l.TextXAlignment = align or Enum.TextXAlignment.Left; l.Text = text; l.Parent = parent
    return l
end
local function button(parent, text, size, pos, bg)
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1; b.Size = size; b.Position = pos
    b.BackgroundColor3 = bg or Color3.fromRGB(18, 32, 64); b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold; b.TextSize = 16
    b.TextColor3 = Color3.fromRGB(220, 235, 255); b.Text = text; b.Parent = parent
    corner(b, 8); stroke(b)
    return b
end

local main = Instance.new("Frame")
local function fitMain()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(760, 520)
    main.Size = UDim2.new(0, math.min(760, math.max(320, vp.X - 16)),
        0, math.min(520, math.max(280, vp.Y - 16)))
end
fitMain()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitMain)
end
main.AnchorPoint = Vector2.new(0.5, 0.5); main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.BackgroundColor3 = Color3.fromRGB(10, 14, 26); main.BorderSizePixel = 0
main.Active = true; main.Draggable = true; main.Parent = gui
corner(main, 14); stroke(main, Color3.fromRGB(60, 140, 255), 0.3)

-- Barra lateral
do
    local side = Instance.new("Frame")
    side.Size = UDim2.new(0, 170, 1, 0); side.BackgroundColor3 = Color3.fromRGB(8, 18, 40)
    side.BorderSizePixel = 0; side.Parent = main; corner(side, 14)
    label(side, "★", UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 12), Enum.Font.GothamBold, 30,
        Color3.fromRGB(120, 180, 255), Enum.TextXAlignment.Center)
    label(side, "STAR BABY", UDim2.new(1, 0, 0, 26), UDim2.new(0, 0, 0, 50), Enum.Font.GothamBold, 20,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center)
    label(side, "WATERPARK", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 78), Enum.Font.GothamBold, 14,
        Color3.fromRGB(90, 160, 255), Enum.TextXAlignment.Center)
    label(side, "STAR BABY", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 1, -52), Enum.Font.GothamBold, 15,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center)
    label(side, "Sin key", UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 1, -28), Enum.Font.Gotham, 16,
        Color3.fromRGB(150, 180, 230), Enum.TextXAlignment.Center)
end

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -182, 1, -12); content.Position = UDim2.new(0, 176, 0, 6)
content.BackgroundTransparency = 1; content.Parent = main

local header = label(content, "INICIO", UDim2.new(0, 280, 0, 38), UDim2.new(0, 10, 0, 4),
    Enum.Font.GothamBold, 30, Color3.fromRGB(255, 255, 255))
local sub = label(content, "Build Your WaterPark", UDim2.new(0, 320, 0, 20), UDim2.new(0, 10, 0, 44),
    Enum.Font.Gotham, 15, Color3.fromRGB(170, 190, 225))

-- Boton flotante (logo) + X cierra todo, — minimiza
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 72, 0, 72); floatBtn.Position = UDim2.new(0, 10, 0, 60)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 12); floatBtn.BorderSizePixel = 0
floatBtn.Text = ""; floatBtn.Visible = false; floatBtn.Active = true; floatBtn.Draggable = true
floatBtn.Parent = gui; corner(floatBtn, 12); stroke(floatBtn, Color3.fromRGB(255, 255, 255), 0.3)
do
    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(0, 62, 0, 62); img.AnchorPoint = Vector2.new(0.5, 0.5)
    img.Position = UDim2.new(0.5, 0, 0.5, 0); img.BackgroundTransparency = 1
    img.BorderSizePixel = 0; img.Image = "rbxassetid://133893797792932"
    img.ScaleType = Enum.ScaleType.Fit; img.Parent = floatBtn
end
do
    local minBtn = button(content, "—", UDim2.new(0, 38, 0, 38), UDim2.new(1, -88, 0, 8),
        Color3.fromRGB(50, 50, 50))
    local closeBtn = button(content, "X", UDim2.new(0, 38, 0, 38), UDim2.new(1, -44, 0, 8),
        Color3.fromRGB(255, 255, 255))
    closeBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
    minBtn.MouseButton1Click:Connect(function() main.Visible = false; floatBtn.Visible = true end)
    closeBtn.MouseButton1Click:Connect(function()
        if S.fullbright then applyFullbright(false) end
        if S.fpsBoost then applyFps(false) end
        gui:Destroy()
    end)
    floatBtn.MouseButton1Click:Connect(function() main.Visible = true; floatBtn.Visible = false end)
end

local pages = {}
local function page(name)
    local p = Instance.new("ScrollingFrame")
    p.Size = UDim2.new(1, -20, 1, -84); p.Position = UDim2.new(0, 10, 0, 74)
    p.BackgroundTransparency = 1; p.BorderSizePixel = 0; p.ScrollBarThickness = 4
    p.CanvasSize = UDim2.new(0, 0, 0, 0); p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Visible = false; p.Parent = content
    local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0, 10); lay.Parent = p
    pages[name] = p
    return p
end
local function row(parent, h)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, h or 58); f.BackgroundColor3 = Color3.fromRGB(16, 28, 52)
    f.BorderSizePixel = 0; f.Parent = parent; corner(f, 10); stroke(f)
    return f
end
local function toggle(parent, text, key, onChange)
    local f = row(parent, 58)
    label(f, text, UDim2.new(1, -112, 1, 0), UDim2.new(0, 14, 0, 0), Enum.Font.GothamBold, 16)
    local b = button(f, S[key] and "ON" or "OFF", UDim2.new(0, 80, 0, 42), UDim2.new(1, -92, 0, 8),
        S[key] and Color3.fromRGB(60, 140, 255) or Color3.fromRGB(45, 45, 55))
    b.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        b.Text = S[key] and "ON" or "OFF"
        b.BackgroundColor3 = S[key] and Color3.fromRGB(60, 140, 255) or Color3.fromRGB(45, 45, 55)
        if onChange then onChange(S[key]) end
    end)
    return b
end
local function stepper(parent, text, key, step, minv, maxv, onChange)
    local f = row(parent, 58)
    label(f, text, UDim2.new(0, 190, 1, 0), UDim2.new(0, 14, 0, 0), Enum.Font.GothamBold, 16)
    local val = label(f, tostring(S[key]), UDim2.new(0, 60, 1, 0), UDim2.new(1, -196, 0, 0),
        Enum.Font.GothamBold, 17, Color3.fromRGB(140, 195, 255), Enum.TextXAlignment.Center)
    local minus = button(f, "-", UDim2.new(0, 52, 0, 42), UDim2.new(1, -128, 0, 8))
    local plus = button(f, "+", UDim2.new(0, 52, 0, 42), UDim2.new(1, -64, 0, 8),
        Color3.fromRGB(60, 140, 255))
    local function set(d)
        S[key] = math.clamp(S[key] + d, minv, maxv); val.Text = tostring(S[key])
        if onChange then onChange(S[key]) end
    end
    minus.MouseButton1Click:Connect(function() set(-step) end)
    plus.MouseButton1Click:Connect(function() set(step) end)
end

local function hum()
    local c = player.Character
    return c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
end
local function applyMove()
    local h = hum(); if not h then return end
    h.WalkSpeed = S.speed; h.JumpPower = S.jump; h.UseJumpPower = true
end
player.CharacterAdded:Connect(function() task.wait(0.5); applyMove() end)

-- Fullbright / FPS boost reversibles (guardan el valor original)
function applyFullbright(on)
    if on then
        if S.saved.brightness == nil then
            S.saved.brightness = Lighting.Brightness
            S.saved.clock = Lighting.ClockTime
            S.saved.ambient = Lighting.Ambient
            S.saved.fogEnd = Lighting.FogEnd
        end
        Lighting.Brightness = 2; Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(180, 180, 180); Lighting.FogEnd = 100000
    elseif S.saved.brightness ~= nil then
        Lighting.Brightness = S.saved.brightness; Lighting.ClockTime = S.saved.clock
        Lighting.Ambient = S.saved.ambient; Lighting.FogEnd = S.saved.fogEnd
    end
end
function applyFps(on)
    if on then
        if S.saved.shadows == nil then S.saved.shadows = Lighting.GlobalShadows end
        Lighting.GlobalShadows = false
        pcall(function()
            local rs = settings():GetService("UserGameSettings")
            if S.saved.quality == nil then S.saved.quality = rs.SavedQualityLevel end
            rs.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
        end)
    else
        if S.saved.shadows ~= nil then Lighting.GlobalShadows = S.saved.shadows end
        pcall(function()
            if S.saved.quality ~= nil then
                settings():GetService("UserGameSettings").SavedQualityLevel = S.saved.quality
            end
        end)
    end
end


-- ===== Inicio =====
do
    local p = page("Inicio")
    local f = row(p, 98)
    label(f, "★ BUILD YOUR WATERPARK", UDim2.new(1, -20, 0, 20), UDim2.new(0, 12, 0, 8),
        Enum.Font.GothamBold, 15, Color3.fromRGB(140, 195, 255))
    local money = label(f, "Dinero: —", UDim2.new(1, -20, 0, 18), UDim2.new(0, 12, 0, 32),
        Enum.Font.GothamBold, 14)
    label(f, "El dinero llega solo con los invitados: deja el Anti-AFK y construye bien.", UDim2.new(1, -20, 0, 16),
        UDim2.new(0, 12, 0, 52), Enum.Font.Gotham, 14, Color3.fromRGB(170, 190, 225))
    task.spawn(function()
        while gui.Parent do
            local ls = player:FindFirstChild("leaderstats")
            local txt = "Dinero: —"
            if ls then
                local parts = {}
                for _, v in ipairs(ls:GetChildren()) do
                    if v:IsA("IntValue") or v:IsA("NumberValue") then
                        parts[#parts + 1] = v.Name .. ": " .. tostring(v.Value)
                    end
                end
                if #parts > 0 then txt = table.concat(parts, "  |  ") end
            end
            money.Text = txt
            task.wait(2)
        end
    end)
    local f2 = row(p, 58)
    label(f2, "Código del juego: RELEASE", UDim2.new(1, -132, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 16)
    local cp = button(f2, "Copiar", UDim2.new(0, 104, 0, 42), UDim2.new(1, -114, 0, 8),
        Color3.fromRGB(60, 140, 255))
    cp.MouseButton1Click:Connect(function()
        if setclipboard then setclipboard("RELEASE") end
        cp.Text = "Copiado"
    end)
    local go = row(p, 58)
    label(go, "Ir al spawn", UDim2.new(1, -132, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamBold, 16)
    local gb = button(go, "Ir", UDim2.new(0, 104, 0, 42), UDim2.new(1, -114, 0, 8))
    gb.MouseButton1Click:Connect(function()
        local _, root = hum()
        local sp = workspace:FindFirstChildOfClass("SpawnLocation")
        if root and sp then root.CFrame = sp.CFrame + Vector3.new(0, 4, 0) end
    end)
    local guia = row(p, 270)
    local gl = label(guia, "★ QUE HACER\n\n1. Prende Anti-AFK y Auto recompensas en Auto.\n2. Canjea el codigo RELEASE.\n3. Junta dinero dejando el juego abierto: los invitados pagan solos.\n4. Parate en un lugar vacio y usa Parque barato primero.\n5. Cuando tengas mas dinero usa Parque automatico.\n6. Pon restaurante a la salida de la piscina para ganar mas.\n7. No hagas tobogan gigante al principio: la ambulancia te quita dinero.",
        UDim2.new(1, -24, 1, -12), UDim2.new(0, 12, 0, 8), Enum.Font.Gotham, 15,
        Color3.fromRGB(220, 235, 255))
    gl.TextWrapped = true; gl.TextYAlignment = Enum.TextYAlignment.Top
end

-- ===== Auto: Anti-AFK + AUTO BUILD real =====
do
    local p = page("Auto")
    local top = row(p, 76)
    label(top, "★ El dinero es pasivo: los invitados pagan solos. Deja el Anti-AFK prendido y construye con los botones de abajo.",
        UDim2.new(1, -20, 1, 0), UDim2.new(0, 12, 0, 4), Enum.Font.GothamBold, 14,
        Color3.fromRGB(140, 195, 255)).TextWrapped = true
    toggle(p, "Anti-AFK (ganar sin tocar nada)", "antiAfk")

    -- Cuadricula inferida del espia: centros X de plots y celda 10.
    local CENTERS = { -3400, -1700, 0, 1700, 3400 }
    local function gridHere()
        local _, root = hum()
        if not root then return nil end
        local pos = root.Position
        local center, best = CENTERS[1], math.huge
        for _, c in ipairs(CENTERS) do
            local d = math.abs(pos.X - c)
            if d < best then best = d; center = c end
        end
        local gx = math.floor((pos.X - center + 605) / 10 + 0.5)
        local gz = math.floor((-395 - pos.Z) / 10 + 0.5)
        return gx, gz, center
    end

    local infoRow = row(p, 76)
    local coord = label(infoRow, "Tu cuadricula: —", UDim2.new(1, -20, 0, 18),
        UDim2.new(0, 12, 0, 6), Enum.Font.GothamBold, 16, Color3.fromRGB(140, 195, 255))
    local status = label(infoRow, "Parate donde quieres construir y toca un boton. Gasta dinero del juego.",
        UDim2.new(1, -20, 0, 28), UDim2.new(0, 12, 0, 26), Enum.Font.Gotham, 14,
        Color3.fromRGB(255, 220, 150))
    status.TextWrapped = true
    task.spawn(function()
        while gui.Parent do
            local gx, gz = gridHere()
            if gx then coord.Text = "Tu cuadricula: X " .. gx .. "  Z " .. gz end
            task.wait(0.5)
        end
    end)

    local remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
    local function place(item, gx, gz)
        local ok = pcall(function()
            if item == "TrussLadder" then
                remotes.PlaceItem:InvokeServer(item, gx, gz, 0, 0)
            else
                remotes.PlaceItem:InvokeServer(item, gx, gz, 0, 0, 0)
            end
        end)
        return ok
    end
    local function build(nombre, items)
        if S.building then status.Text = "Ya esta construyendo, espera o toca Parar."; return end
        S.building = true; S.stopBuild = false
        task.spawn(function()
            local done, total = 0, #items
            local sinDinero = false
            for _, it in ipairs(items) do
                if S.stopBuild then break end
                local ls = player:FindFirstChild("leaderstats")
                local money = ls and ls:FindFirstChild("Money")
                if money and money.Value < 30 then sinDinero = true; break end
                place(it[1], it[2], it[3])
                done = done + 1
                status.Text = nombre .. ": " .. done .. "/" .. total .. " (gasta dinero del juego)"
                task.wait(0.15)
            end
            status.Text = sinDinero and ("Se acabo el dinero, junta mas y sigue. (" .. done .. "/" .. total .. ")")
                or (S.stopBuild and (nombre .. " parado en " .. done .. "/" .. total .. ".")
                or (nombre .. " listo: " .. done .. "/" .. total .. ". Si no se ve, revisa tu dinero."))
            S.building = false
        end)
    end
    local function rect(item, w, h)
        local gx, gz = gridHere(); if not gx then return {} end
        local items = {}
        for dx = 0, w - 1 do
            for dz = 0, h - 1 do
                items[#items + 1] = { item, gx + dx, gz + dz }
            end
        end
        return items
    end
    local function line(item, n)
        local gx, gz = gridHere(); if not gx then return {} end
        local items = {}
        for dx = 0, n - 1 do items[#items + 1] = { item, gx + dx, gz } end
        return items
    end
    -- ===== DISENOS: tarjetas con foto (vista de arriba) y dinero aprox =====
    -- Cada diseno: piezas {item, offsetX, offsetZ, ancho, alto} desde tu cuadricula.
    local DESIGNS = {
        { name = "★ Parque barato", desc = "Parque completo y barato para empezar.",
          parts = { {"PoolTile",0,0,4,3}, {"KiddiePool",5,0,2,2}, {"TilePath",0,-1,5,1},
                    {"TallGrass",0,3,3,1}, {"TrussLadder",4,0,1,2} } },
        { name = "★ Parque chico", desc = "Piscina, ninos, camino, pasto y escaleras.",
          parts = { {"PoolTile",0,0,5,4}, {"KiddiePool",6,0,3,3}, {"TilePath",0,-1,8,1},
                    {"TallGrass",0,4,5,2}, {"TrussLadder",5,0,1,4} } },
        { name = "★ Parque mediano", desc = "Mas grande, para cuando ya ganas bien.",
          parts = { {"PoolTile",0,0,8,5}, {"KiddiePool",10,0,3,3}, {"TilePath",0,-1,10,1},
                    {"TallGrass",0,5,8,2}, {"TrussLadder",8,0,1,5} } },
        { name = "★ Parque automatico", desc = "Todo junto, cuando tengas dinero. Parate en lugar vacio.",
          parts = { {"PoolTile",0,0,10,5}, {"KiddiePool",12,0,3,3}, {"TilePath",0,-1,12,1},
                    {"TallGrass",0,6,10,2}, {"TrussLadder",10,0,1,5} } },
        { name = "★ Parque grande", desc = "Piscina grande y zona de ninos amplia.",
          parts = { {"PoolTile",0,0,12,6}, {"KiddiePool",14,0,4,4}, {"TilePath",0,-1,14,1},
                    {"TallGrass",0,6,12,2}, {"TrussLadder",12,0,1,6} } },
        { name = "★ Parque familiar", desc = "Zona de ninos enorme para familias.",
          parts = { {"PoolTile",0,0,8,5}, {"KiddiePool",10,0,6,5}, {"TilePath",0,-1,14,1},
                    {"TallGrass",0,5,10,2}, {"TrussLadder",8,0,1,5} } },
        { name = "★ Parque con jardin", desc = "Mucho pasto bonito alrededor del parque.",
          parts = { {"PoolTile",0,0,8,5}, {"KiddiePool",10,0,3,3}, {"TilePath",0,-1,12,1},
                    {"TallGrass",0,5,12,4}, {"TrussLadder",8,0,1,5} } },
        { name = "★ Parque de lujo", desc = "El mas grande de todos, para cuando tengas mucho dinero.",
          parts = { {"PoolTile",0,0,15,8}, {"KiddiePool",17,0,6,5}, {"TilePath",0,-1,18,1},
                    {"TallGrass",0,8,15,3}, {"TrussLadder",15,0,1,8} } },
    }
    local PREVIEW_COLORS = {
        PoolTile = Color3.fromRGB(40, 130, 255),
        KiddiePool = Color3.fromRGB(130, 210, 255),
        TilePath = Color3.fromRGB(160, 160, 170),
        TallGrass = Color3.fromRGB(60, 190, 90),
        TrussLadder = Color3.fromRGB(255, 210, 60),
    }
    local function designItems(design)
        local gx, gz = gridHere(); if not gx then return {} end
        local items = {}
        for _, part in ipairs(design.parts) do
            for dx = 0, part[4] - 1 do
                for dz = 0, part[5] - 1 do
                    items[#items + 1] = { part[1], gx + part[2] + dx, gz + part[3] + dz }
                end
            end
        end
        return items
    end
    local function designPieces(design)
        local n = 0
        for _, part in ipairs(design.parts) do n = n + part[4] * part[5] end
        return n
    end
    -- Foto del diseno: cuadritos de colores vistos desde arriba.
    local function preview(parent, design)
        local box = Instance.new("Frame")
        box.Size = UDim2.new(0, 210, 0, 140); box.Position = UDim2.new(0, 10, 0, 10)
        box.BackgroundColor3 = Color3.fromRGB(8, 18, 40); box.BorderSizePixel = 0
        box.Parent = parent; corner(box, 8); stroke(box)
        local minX, minZ, maxX, maxZ = math.huge, math.huge, -math.huge, -math.huge
        for _, part in ipairs(design.parts) do
            minX = math.min(minX, part[2]); minZ = math.min(minZ, part[3])
            maxX = math.max(maxX, part[2] + part[4] - 1)
            maxZ = math.max(maxZ, part[3] + part[5] - 1)
        end
        local cols, rows = maxX - minX + 1, maxZ - minZ + 1
        local cell = math.min(198 / cols, 128 / rows)
        local ox = (210 - cell * cols) / 2
        local oz = (140 - cell * rows) / 2
        for _, part in ipairs(design.parts) do
            for dx = 0, part[4] - 1 do
                for dz = 0, part[5] - 1 do
                    local c = Instance.new("Frame")
                    c.Size = UDim2.new(0, math.max(cell - 1, 1), 0, math.max(cell - 1, 1))
                    c.Position = UDim2.new(0, ox + (part[2] + dx - minX) * cell,
                        0, oz + (part[3] + dz - minZ) * cell)
                    c.BackgroundColor3 = PREVIEW_COLORS[part[1]]
                    c.BorderSizePixel = 0; c.Parent = box
                end
            end
        end
    end
    local leyenda = row(p, 66)
    local ll = label(leyenda, "★ DISENOS: la foto es como va a quedar visto desde arriba.\nAzul piscina, celeste ninos, gris camino, verde pasto, amarillo escaleras.",
        UDim2.new(1, -20, 1, 0), UDim2.new(0, 12, 0, 2), Enum.Font.GothamBold, 14,
        Color3.fromRGB(140, 195, 255))
    ll.TextWrapped = true
    for _, design in ipairs(DESIGNS) do
        local pieces = designPieces(design)
        local f = row(p, 160)
        preview(f, design)
        label(f, design.name, UDim2.new(1, -240, 0, 28), UDim2.new(0, 232, 0, 10),
            Enum.Font.GothamBold, 19, Color3.fromRGB(255, 255, 255))
        local dl = label(f, design.desc, UDim2.new(1, -240, 0, 48), UDim2.new(0, 232, 0, 42),
            Enum.Font.Gotham, 14, Color3.fromRGB(170, 190, 225))
        dl.TextWrapped = true; dl.TextYAlignment = Enum.TextYAlignment.Top
        label(f, pieces .. " piezas  |  Dinero aprox: $" .. (pieces * 25),
            UDim2.new(1, -380, 0, 24), UDim2.new(0, 232, 0, 118),
            Enum.Font.GothamBold, 15, Color3.fromRGB(255, 220, 150))
        local b = button(f, "Construir", UDim2.new(0, 128, 0, 50), UDim2.new(1, -140, 0, 98),
            Color3.fromRGB(60, 140, 255))
        b.MouseButton1Click:Connect(function()
            build(design.name, designItems(design))
        end)
    end

    local stopRow = row(p, 58)
    label(stopRow, "Parar construccion", UDim2.new(1, -132, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 16)
    local stopBtn = button(stopRow, "Parar", UDim2.new(0, 112, 0, 42), UDim2.new(1, -122, 0, 8),
        Color3.fromRGB(150, 60, 60))
    stopBtn.MouseButton1Click:Connect(function() S.stopBuild = true end)

    -- BORRAR TODO: remote verificado BuildAction("deleteMany", {instancias}).
    do
        local f = row(p, 92)
        local l = label(f, "BORRAR TODO MI PARQUE\nBorra todas tus piezas. No se puede deshacer.",
            UDim2.new(1, -120, 1, 0), UDim2.new(0, 12, 0, 4), Enum.Font.GothamBold, 15,
            Color3.fromRGB(255, 150, 150))
        l.TextWrapped = true; l.TextYAlignment = Enum.TextYAlignment.Center
        local b = button(f, "Borrar todo", UDim2.new(0, 96, 0, 44), UDim2.new(1, -106, 0, 13),
            Color3.fromRGB(180, 50, 50))
        b.TextSize = 17
        local armedAt = 0
        b.MouseButton1Click:Connect(function()
            if S.building then status.Text = "Espera, esta trabajando. Toca Parar primero."; return end
            if os.clock() - armedAt > 5 then
                armedAt = os.clock()
                b.Text = "Seguro?"
                status.Text = "Seguro? Toca otra vez para borrar TODO tu parque. No se puede deshacer."
                task.delay(5, function()
                    if os.clock() - armedAt > 5 then b.Text = "Borrar todo" end
                end)
                return
            end
            armedAt = 0
            b.Text = "Borrar todo"
            local _, _, center = gridHere()
            if not center then status.Text = "No se encontro tu parque."; return end
            local plotName
            for i, c in ipairs(CENTERS) do
                if c == center then plotName = "Plot" .. i end
            end
            local plots = workspace:FindFirstChild("Plots")
            local plot = plots and plotName and plots:FindFirstChild(plotName)
            local builds = plot and plot:FindFirstChild("Builds")
            if not builds then status.Text = "No se encontro tu parque, parate adentro de el."; return end
            local items = builds:GetChildren()
            if #items == 0 then status.Text = "Tu parque ya esta vacio."; return end
            S.building = true; S.stopBuild = false
            task.spawn(function()
                local done, total = 0, #items
                for i = 1, total, 20 do
                    if S.stopBuild then break end
                    local chunk = {}
                    for j = i, math.min(i + 19, total) do
                        chunk[#chunk + 1] = items[j]
                    end
                    pcall(function()
                        remotes.BuildAction:InvokeServer("deleteMany", chunk)
                    end)
                    done = done + #chunk
                    status.Text = "Borrando tu parque: " .. done .. "/" .. total
                    task.wait(0.3)
                end
                status.Text = S.stopBuild
                    and ("Borrado parado en " .. done .. "/" .. total .. ".")
                    or ("Parque borrado: " .. done .. "/" .. total .. " piezas.")
                S.building = false
            end)
        end)
    end

    local codeRow = row(p, 58)
    label(codeRow, "Canjear codigo RELEASE", UDim2.new(1, -132, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 16)
    local codeBtn = button(codeRow, "Canjear", UDim2.new(0, 112, 0, 42), UDim2.new(1, -122, 0, 8),
        Color3.fromRGB(60, 140, 255))
    codeBtn.MouseButton1Click:Connect(function()
        status.Text = "Canjeando RELEASE..."
        task.spawn(function()
            local ok, res = pcall(function()
                return remotes.RedeemCode:InvokeServer("RELEASE")
            end)
            status.Text = ok and ("Codigo: " .. tostring(res))
                or "Codigo: no se pudo, quiza ya lo canjeaste."
        end)
    end)

    -- Auto recompensas: remote verificado Rewards("play", n).
    toggle(p, "Auto recompensas (por tiempo jugado)", "autoRewards", function(on)
        if not on then status.Text = "Auto recompensas apagado."; return end
        status.Text = "Auto recompensas prendido: reclama cuando esten listas."
        task.spawn(function()
            while S.autoRewards and gui.Parent do
                for n = 1, 12 do
                    if not S.autoRewards then break end
                    pcall(function() remotes.Rewards:InvokeServer("play", n) end)
                    task.wait(0.3)
                end
                if S.autoRewards then
                    status.Text = "Recompensas revisadas, otra vez en 45 segundos."
                end
                task.wait(45)
            end
        end)
    end)

end

-- ===== Jugador =====
do
    local p = page("Jugador")
    stepper(p, "Velocidad", "speed", 5, 16, 100, applyMove)
    stepper(p, "Salto", "jump", 10, 50, 200, applyMove)
    toggle(p, "Volar", "fly")
    stepper(p, "Velocidad de vuelo", "flySpeed", 10, 20, 150)
    toggle(p, "ESP jugadores", "espPlayers")
    toggle(p, "ESP invitados / NPC", "espGuests")
    toggle(p, "Atravesar paredes (noclip)", "noclip")
    toggle(p, "Fullbright (sin sombras oscuras)", "fullbright", function(on) applyFullbright(on) end)
    toggle(p, "FPS boost (menos graficos)", "fpsBoost", function(on) applyFps(on) end)
    local sf = row(p, 58)
    label(sf, "Ir al spawn", UDim2.new(1, -132, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamBold, 16)
    local sb = button(sf, "Ir", UDim2.new(0, 104, 0, 42), UDim2.new(1, -114, 0, 8))
    sb.MouseButton1Click:Connect(function()
        local _, root = hum()
        local sp = workspace:FindFirstChildOfClass("SpawnLocation")
        if root and sp then root.CFrame = sp.CFrame + Vector3.new(0, 4, 0) end
    end)
    local f = row(p, 58)
    label(f, "Ir al jugador más cercano", UDim2.new(1, -132, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 16)
    local b = button(f, "Ir", UDim2.new(0, 104, 0, 42), UDim2.new(1, -114, 0, 8))
    b.MouseButton1Click:Connect(function()
        local _, root = hum(); if not root then return end
        local best, bd = nil, math.huge
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= player and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") then
                local d = (pl.Character.HumanoidRootPart.Position - root.Position).Magnitude
                if d < bd then bd = d; best = pl.Character.HumanoidRootPart end
            end
        end
        if best then root.CFrame = best.CFrame + Vector3.new(0, 3, 4) end
    end)
end

-- ===== Info =====
do
    local p = page("Info")
    local f = row(p, 520)
    local l = label(f, "★ ORDEN PARA CONSTRUIR\n\n1. Tobogán corto y seguro primero.\n2. Piscina en la salida del tobogán.\n3. Restaurante en la salida: ahí gastan los invitados.\n4. Tobogán intermedio más grande.\n5. Lazy river.\n6. Turbo.\n7. GIANT hasta el final.\n\n★ Si el tobogán es muy loco viene la ambulancia y pierdes dinero: pruébalo tú primero.\n\nCódigo: RELEASE (boton en Auto). El dinero llega solo con los invitados, deja el Anti-AFK prendido.\n\n★ AUTO BUILD: parate donde quieres la piscina y toca el boton en Auto. Construye desde tu cuadricula y gasta dinero del juego. Prueba primero con la Piscina 5x5 para ver que quede donde quieres.\n\n★ PARQUE AUTOMATICO construye todo junto: parate en un lugar vacio.\n\n★ AUTO RECOMPENSAS reclama solo las recompensas por tiempo jugado cuando esten listas.",
        UDim2.new(1, -24, 1, -12), UDim2.new(0, 12, 0, 8), Enum.Font.Gotham, 15,
        Color3.fromRGB(220, 235, 255))
    l.TextWrapped = true; l.TextYAlignment = Enum.TextYAlignment.Top
end

-- Navegacion
do
    local names = { "Inicio", "Auto", "Jugador", "Info" }
    local btns = {}
    for i, n in ipairs(names) do
        local b = button(main, n, UDim2.new(0, 150, 0, 52), UDim2.new(0, 10, 0, 112 + (i - 1) * 62))
        btns[n] = b
        b.MouseButton1Click:Connect(function()
            S.tab = n
            header.Text = string.upper(n)
            for k, pg in pairs(pages) do pg.Visible = (k == n) end
            for k, bb in pairs(btns) do
                bb.BackgroundColor3 = (k == n) and Color3.fromRGB(60, 140, 255)
                    or Color3.fromRGB(18, 32, 64)
                bb.Text = (k == n and "★ " or "") .. k
            end
        end)
    end
    pages.Inicio.Visible = true
    btns.Inicio.BackgroundColor3 = Color3.fromRGB(60, 140, 255)
    btns.Inicio.Text = "★ Inicio"
end

-- Vuelo (movil: sigue la camara, sube con salto)
task.spawn(function()
    local bv, bg
    while gui.Parent do
        local h, root = hum()
        if S.fly and h and root then
            if not bv or bv.Parent ~= root then
                if bv then bv:Destroy() end
                if bg then bg:Destroy() end
                bv = Instance.new("BodyVelocity"); bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                bv.Parent = root
                bg = Instance.new("BodyGyro"); bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
                bg.P = 1e4; bg.Parent = root
            end
            local cam = workspace.CurrentCamera
            local dir = Vector3.zero
            if h.MoveDirection.Magnitude > 0 then dir = h.MoveDirection end
            if UIS:IsKeyDown(Enum.KeyCode.Space) or h.Jump then dir = dir + Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
            bv.Velocity = dir * S.flySpeed
            bg.CFrame = cam.CFrame
            h.PlatformStand = true
        else
            if bv then bv:Destroy(); bv = nil end
            if bg then bg:Destroy(); bg = nil end
            if h then h.PlatformStand = false end
        end
        RunService.RenderStepped:Wait()
    end
end)

-- ESP con Highlight
local function setEsp(model, on, color)
    if not model then return end
    local old = S.highlights[model]
    if on and not old then
        local hl = Instance.new("Highlight")
        hl.FillColor = color; hl.FillTransparency = 0.6
        hl.OutlineColor = Color3.fromRGB(255, 255, 255); hl.OutlineTransparency = 0.2
        hl.Parent = model; S.highlights[model] = hl
    elseif not on and old then
        old:Destroy(); S.highlights[model] = nil
    end
end
task.spawn(function()
    while gui.Parent do
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= player and pl.Character then
                setEsp(pl.Character, S.espPlayers, Color3.fromRGB(60, 140, 255))
            end
        end
        if S.espGuests then
            for _, m in ipairs(workspace:GetDescendants()) do
                if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")
                    and not Players:GetPlayerFromCharacter(m)
                    and m ~= player.Character then
                    setEsp(m, true, Color3.fromRGB(255, 255, 255))
                end
            end
        else
            for m, hl in pairs(S.highlights) do
                if not Players:GetPlayerFromCharacter(m) then
                    hl:Destroy(); S.highlights[m] = nil
                end
            end
        end
        task.wait(2)
    end
end)

-- Noclip
RunService.Stepped:Connect(function()
    if S.noclip and player.Character then
        for _, part in ipairs(player.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

-- Anti-AFK
task.spawn(function()
    local vu = game:GetService("VirtualUser")
    player.Idled:Connect(function()
        if S.antiAfk then
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end
    end)
end)

applyMove()
print("STAR BABY WaterPark cargado.")
