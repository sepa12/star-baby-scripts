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
    antiAfk = true, autoRewards = false, avisos = true, building = false, stopBuild = false,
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
    l.TextSize = ts or 18; l.TextColor3 = col or Color3.fromRGB(255, 255, 255)
    l.TextXAlignment = align or Enum.TextXAlignment.Left; l.Text = text; l.Parent = parent
    return l
end
local function button(parent, text, size, pos, bg)
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1; b.Size = size; b.Position = pos
    b.BackgroundColor3 = bg or Color3.fromRGB(18, 32, 64); b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold; b.TextSize = 19
    b.TextColor3 = Color3.fromRGB(220, 235, 255); b.Text = text; b.Parent = parent
    corner(b, 8); stroke(b)
    return b
end

local main = Instance.new("Frame")
-- Ventana mediana por escala: mas grande que la original, sin tapar todo.
main.Size = UDim2.new(0.78, 0, 0.82, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5); main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.BackgroundColor3 = Color3.fromRGB(10, 14, 26); main.BorderSizePixel = 0
main.Active = true; main.Draggable = true; main.Parent = gui
corner(main, 14); stroke(main, Color3.fromRGB(60, 140, 255), 0.3)

-- Barra lateral
do
    local side = Instance.new("Frame")
    side.Size = UDim2.new(0, 180, 1, 0); side.BackgroundColor3 = Color3.fromRGB(8, 18, 40)
    side.BorderSizePixel = 0; side.Parent = main; corner(side, 14)
    label(side, "★", UDim2.new(1, 0, 0, 42), UDim2.new(0, 0, 0, 14), Enum.Font.GothamBold, 38,
        Color3.fromRGB(120, 180, 255), Enum.TextXAlignment.Center)
    label(side, "STAR BABY", UDim2.new(1, 0, 0, 32), UDim2.new(0, 0, 0, 60), Enum.Font.GothamBold, 25,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center)
    label(side, "WATERPARK", UDim2.new(1, 0, 0, 24), UDim2.new(0, 0, 0, 94), Enum.Font.GothamBold, 17,
        Color3.fromRGB(90, 160, 255), Enum.TextXAlignment.Center)
    label(side, "STAR BABY", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 1, -52), Enum.Font.GothamBold, 15,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center)
    label(side, "Sin key", UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 1, -28), Enum.Font.Gotham, 16,
        Color3.fromRGB(150, 180, 230), Enum.TextXAlignment.Center)
end

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -192, 1, -12); content.Position = UDim2.new(0, 186, 0, 6)
content.BackgroundTransparency = 1; content.Parent = main

local header = label(content, "INICIO", UDim2.new(0, 340, 0, 46), UDim2.new(0, 12, 0, 4),
    Enum.Font.GothamBold, 28, Color3.fromRGB(255, 255, 255))
local sub = label(content, "Build Your WaterPark", UDim2.new(0, 380, 0, 24), UDim2.new(0, 12, 0, 52),
    Enum.Font.Gotham, 18, Color3.fromRGB(170, 190, 225))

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
    local minBtn = button(content, "—", UDim2.new(0, 44, 0, 44), UDim2.new(1, -100, 0, 8),
        Color3.fromRGB(50, 50, 50))
    local closeBtn = button(content, "X", UDim2.new(0, 44, 0, 44), UDim2.new(1, -50, 0, 8),
        Color3.fromRGB(255, 255, 255))
    closeBtn.TextColor3 = Color3.fromRGB(0, 0, 0); closeBtn.TextSize = 20; minBtn.TextSize = 20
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
    p.Size = UDim2.new(1, -20, 1, -94); p.Position = UDim2.new(0, 10, 0, 84)
    p.BackgroundTransparency = 1; p.BorderSizePixel = 0; p.ScrollBarThickness = 8
    p.CanvasSize = UDim2.new(0, 0, 0, 0); p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Visible = false; p.Parent = content
    local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0, 12); lay.Parent = p
    pages[name] = p
    return p
end
local function row(parent, h)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, h or 68); f.BackgroundColor3 = Color3.fromRGB(16, 28, 52)
    f.BorderSizePixel = 0; f.Parent = parent; corner(f, 10); stroke(f)
    return f
end
local function toggle(parent, text, key, onChange)
    local f = row(parent, 68)
    label(f, text, UDim2.new(1, -130, 1, 0), UDim2.new(0, 16, 0, 0), Enum.Font.GothamBold, 19)
    local b = button(f, S[key] and "ON" or "OFF", UDim2.new(0, 96, 0, 50), UDim2.new(1, -108, 0, 9),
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
    local f = row(parent, 68)
    label(f, text, UDim2.new(0, 230, 1, 0), UDim2.new(0, 16, 0, 0), Enum.Font.GothamBold, 19)
    local val = label(f, tostring(S[key]), UDim2.new(0, 60, 1, 0), UDim2.new(1, -196, 0, 0),
        Enum.Font.GothamBold, 20, Color3.fromRGB(140, 195, 255), Enum.TextXAlignment.Center)
    local minus = button(f, "-", UDim2.new(0, 60, 0, 50), UDim2.new(1, -144, 0, 9))
    local plus = button(f, "+", UDim2.new(0, 60, 0, 50), UDim2.new(1, -72, 0, 9),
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
    local f = row(p, 118)
    label(f, "★ BUILD YOUR WATERPARK", UDim2.new(1, -20, 0, 26), UDim2.new(0, 14, 0, 10),
        Enum.Font.GothamBold, 19, Color3.fromRGB(140, 195, 255))
    local money = label(f, "Dinero: —", UDim2.new(1, -20, 0, 24), UDim2.new(0, 14, 0, 42),
        Enum.Font.GothamBold, 18)
    label(f, "El dinero llega solo con los invitados: deja el Anti-AFK y construye bien.", UDim2.new(1, -20, 0, 16),
        UDim2.new(0, 14, 0, 74), Enum.Font.Gotham, 17, Color3.fromRGB(170, 190, 225))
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
    local f2 = row(p, 68)
    label(f2, "Código del juego: RELEASE", UDim2.new(1, -150, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 19)
    local cp = button(f2, "Copiar", UDim2.new(0, 120, 0, 50), UDim2.new(1, -130, 0, 9),
        Color3.fromRGB(60, 140, 255))
    cp.MouseButton1Click:Connect(function()
        if setclipboard then setclipboard("RELEASE") end
        cp.Text = "Copiado"
    end)
    local go = row(p, 68)
    label(go, "Ir al spawn", UDim2.new(1, -150, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamBold, 19)
    local gb = button(go, "Ir", UDim2.new(0, 120, 0, 50), UDim2.new(1, -130, 0, 9))
    gb.MouseButton1Click:Connect(function()
        local _, root = hum()
        local sp = workspace:FindFirstChildOfClass("SpawnLocation")
        if root and sp then root.CFrame = sp.CFrame + Vector3.new(0, 4, 0) end
    end)
    local guia = row(p, 330)
    local gl = label(guia, "★ QUE HACER\n\n1. Prende Anti-AFK y Auto recompensas en Auto.\n2. Canjea el codigo RELEASE.\n3. Junta dinero dejando el juego abierto: los invitados pagan solos.\n4. En Auto mira tu dinero: los parques en verde te alcanzan.\n5. Usa PARQUE SEGUN TU DINERO o el mas grande que te alcance.\n6. Pon restaurante a la salida de la piscina para ganar mas.\n7. No hagas tobogan gigante al principio: la ambulancia te quita dinero.",
        UDim2.new(1, -24, 1, -12), UDim2.new(0, 12, 0, 8), Enum.Font.Gotham, 18,
        Color3.fromRGB(220, 235, 255))
    gl.TextWrapped = true; gl.TextYAlignment = Enum.TextYAlignment.Top
end

-- ===== Auto: Anti-AFK + AUTO BUILD real =====
do
    local p = page("Auto")
    local moneyRow = row(p, 76)
    local moneyLabel = label(moneyRow, "Tu dinero: $—", UDim2.new(1, -20, 1, 0),
        UDim2.new(0, 14, 0, 0), Enum.Font.GothamBold, 30, Color3.fromRGB(120, 255, 160))
    local top = row(p, 92)
    label(top, "★ El dinero es pasivo: los invitados pagan solos. Deja el Anti-AFK prendido y construye con los botones de abajo.",
        UDim2.new(1, -20, 1, 0), UDim2.new(0, 12, 0, 4), Enum.Font.GothamBold, 17,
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

    local infoRow = row(p, 92)
    local coord = label(infoRow, "Tu cuadricula: —", UDim2.new(1, -20, 0, 24),
        UDim2.new(0, 14, 0, 8), Enum.Font.GothamBold, 19, Color3.fromRGB(140, 195, 255))
    local status = label(infoRow, "Parate donde quieres construir y toca un boton. Gasta dinero del juego.",
        UDim2.new(1, -20, 0, 44), UDim2.new(0, 14, 0, 38), Enum.Font.Gotham, 17,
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
        local ok, res = pcall(function()
            if item == "TrussLadder" then
                return remotes.PlaceItem:InvokeServer(item, gx, gz, 0, 0)
            else
                return remotes.PlaceItem:InvokeServer(item, gx, gz, 0, 0, 0)
            end
        end)
        if not ok then return false end
        return res
    end
    local function build(nombre, items, espera)
        if S.building then status.Text = "Ya esta construyendo, espera o toca Parar."; return end
        S.building = true; S.stopBuild = false
        task.spawn(function()
            local done, total, fallos = 0, #items, 0
            local sinDinero = false
            for _, it in ipairs(items) do
                if S.stopBuild then break end
                local ls = player:FindFirstChild("leaderstats")
                local money = ls and ls:FindFirstChild("Money")
                if money and money.Value < 30 then sinDinero = true; break end
                if place(it[1], it[2], it[3]) == false then fallos = fallos + 1 end
                done = done + 1
                status.Text = nombre .. ": " .. done .. "/" .. total .. " (gasta dinero del juego)"
                task.wait(espera or 0.15)
            end
            status.Text = sinDinero and ("Se acabo el dinero, junta mas y sigue. (" .. done .. "/" .. total .. ")")
                or (S.stopBuild and (nombre .. " parado en " .. done .. "/" .. total .. ".")
                or (nombre .. " listo: " .. done .. "/" .. total .. "."
                    .. (fallos > 0 and (" " .. fallos .. " piezas no se pudieron: revisa nivel del parque, dinero o lugar ocupado.") or "")))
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

    -- Generador de parques grandes: llena W x H sin traslapes.
    -- Borde jardin, anillo piscina, isla pasto, ninos, caminos en cruz, escaleras.
    local function parkParts(W, H, variant)
        variant = variant or 0
        local parts = {}
        local function add(item, x, z, w, h)
            if w > 0 and h > 0 then parts[#parts + 1] = { item, x, z, w, h } end
        end
        local border = (W >= 60 and 2 or 1) + (variant % 2)
        local ring = (W >= 60 and 4 or 2) + (variant % 3)
        local path = (W >= 60 and 2 or 1) + (math.floor(variant / 2) % 2)
        add("TallGrass", 0, 0, W, border)
        add("TallGrass", 0, H - border, W, border)
        add("TallGrass", 0, border, border, H - 2 * border)
        add("TallGrass", W - border, border, border, H - 2 * border)
        local rx, rz = border, border
        local rw, rh = W - 2 * border, H - 2 * border
        add("PoolTile", rx, rz, rw, ring)
        add("PoolTile", rx, rz + rh - ring, rw, ring)
        -- lados del anillo: piscina + fila de escaleras
        add("PoolTile", rx, rz + ring, ring - 1, rh - 2 * ring)
        add("TrussLadder", rx + ring - 1, rz + ring, 1, rh - 2 * ring)
        add("TrussLadder", rx + rw - ring, rz + ring, 1, rh - 2 * ring)
        add("PoolTile", rx + rw - ring + 1, rz + ring, ring - 1, rh - 2 * ring)
        local ix, iz = rx + ring, rz + ring
        local iw, ih = rw - 2 * ring, rh - 2 * ring
        if iw < 8 or ih < 7 then
            -- Parque chico: una sola fila adentro.
            local c1 = math.max(1, math.floor((iw - 2 * path) * 0.3))
            local c2 = math.max(1, math.floor((iw - 2 * path) * 0.4))
            local c3 = iw - 2 * path - c1 - c2
            add("KiddiePool", ix, iz, c1, ih)
            add("TilePath", ix + c1, iz, path, ih)
            add("PoolTile", ix + c1 + path, iz, c2, ih)
            add("TilePath", ix + c1 + path + c2, iz, path, ih)
            add("TallGrass", ix + c1 + path + c2 + path, iz, c3, ih)
            return parts
        end
        local c1 = math.max(1, math.floor((iw - 2 * path) * 0.28))
        local c2 = math.max(1, math.floor((iw - 2 * path) * 0.44))
        local c3 = iw - 2 * path - c1 - c2
        local r1 = math.max(1, math.floor((ih - 2 * path) * 0.30))
        local r2 = math.max(1, math.floor((ih - 2 * path) * 0.40))
        local r3 = ih - 2 * path - r1 - r2
        local cols = { { ix, c1 }, { ix + c1 + path, c2 }, { ix + c1 + path + c2 + path, c3 } }
        local rows = { { iz, r1 }, { iz + r1 + path, r2 }, { iz + r1 + path + r2 + path, r3 } }
        local baseItems = { "KiddiePool", "PoolTile", "TallGrass" }
        local items = {}
        for ri = 1, 3 do
            items[ri] = {}
            for ci = 1, 3 do
                items[ri][ci] = baseItems[((ri + ci + variant) % 3) + 1]
            end
        end
        items[2][2] = "TallGrass" -- isla de pasto en medio siempre
        for ri = 1, 3 do
            for ci = 1, 3 do
                add(items[ri][ci], cols[ci][1], rows[ri][1], cols[ci][2], rows[ri][2])
            end
        end
        add("TilePath", ix + c1, iz, path, ih)
        add("TilePath", ix + c1 + path + c2, iz, path, ih)
        for ci = 1, 3 do
            add("TilePath", cols[ci][1], iz + r1, cols[ci][2], path)
            add("TilePath", cols[ci][1], iz + r1 + path + r2, cols[ci][2], path)
        end
        return parts
    end
    local function fmtMoney(n)
        local str = tostring(math.floor(n))
        local out = str:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        return (out:gsub("^,", ""))
    end
    local function myMoney()
        local ls = player:FindFirstChild("leaderstats")
        local m = ls and ls:FindFirstChild("Money")
        return m and m.Value or 0
    end
    -- Precios reales de la tienda (datos de Brandon).
    local ITEM_PRICES = {
        PoolTile = 50, TilePath = 50, TallGrass = 50, TrussLadder = 50,
        KiddiePool = 2100, SplashPad = 1800, RoundPool = 1700, HotTub = 6000,
        SmallWavePool = 5000, SplashPool = 7000, LapPool = 18000,
        -- Precios no visibles en tienda (???): estimados aprox.
        SplashTower = 25000, LagoonPool = 40000, GiantWavePool = 75000,
        GiantSplashFort = 100000, PoolBlock = 10000,
    }
    local function designCost(design)
        local total = 0
        for _, part in ipairs(design.parts) do
            total = total + (ITEM_PRICES[part[1]] or 50) * part[4] * part[5]
        end
        return total
    end
    local DESIGNS = {
        { name = "★ PARQUE MILLONARIO 200K", money = "200,000+", cost = 200000, wait = 0.05,
          desc = "EL MAS PERRON: anillo gigante con isla, ninos, jardines y caminos en cruz. Ocupa terreno vacio enorme, tarda varios minutos construyendo, ten 200k o mas.",
          parts = { {"TallGrass",0,0,60,2}, {"TallGrass",0,38,60,2}, {"TallGrass",0,2,2,36}, {"TallGrass",58,2,2,36},
            {"PoolTile",2,2,56,4}, {"PoolTile",2,34,56,4}, {"PoolTile",2,6,4,28}, {"PoolTile",54,6,4,28},
            {"TallGrass",22,14,16,12}, {"KiddiePool",8,10,10,8}, {"KiddiePool",42,10,10,8},
            {"KiddiePool",8,24,10,6}, {"PoolTile",42,24,10,6}, {"PoolTile",22,6,16,6}, {"PoolTile",22,28,16,6},
            {"TilePath",18,6,2,28}, {"TilePath",40,6,2,28}, {"TilePath",20,12,20,2}, {"TilePath",20,26,20,2},
            {"TrussLadder",6,6,1,28}, {"TrussLadder",53,6,1,28} } },
        { name = "★ Parque en L", desc = "Piscina en forma de L con ninos en la esquina y pasto atras.",
          parts = { {"PoolTile",0,0,3,8}, {"PoolTile",3,5,6,3}, {"KiddiePool",5,0,3,3}, {"TilePath",0,-1,9,1}, {"TallGrass",0,8,6,2}, {"TrussLadder",3,0,1,3} } },
        { name = "★ Parque borde de pasto", desc = "Piscina con borde de pasto completo alrededor, como parque de verdad.",
          parts = { {"TallGrass",0,0,12,1}, {"TallGrass",0,7,12,1}, {"TallGrass",0,1,1,6}, {"TallGrass",11,1,1,6}, {"PoolTile",2,2,8,4}, {"KiddiePool",2,6,3,1}, {"TilePath",0,-1,12,1}, {"TrussLadder",10,2,1,4} } },
        { name = "★ Parque anillo", desc = "Anillo de piscina con isla de pasto en medio y ninos adentro.",
          parts = { {"PoolTile",0,0,12,2}, {"PoolTile",0,7,12,2}, {"PoolTile",0,2,2,5}, {"PoolTile",10,2,2,5}, {"TallGrass",4,3,4,3}, {"KiddiePool",2,3,2,3}, {"TilePath",0,-1,12,1}, {"TrussLadder",-1,2,1,4} } },
        { name = "★ Dos piscinas en cruz", desc = "Dos piscinas unidas por un camino en cruz.",
          parts = { {"PoolTile",0,0,6,5}, {"PoolTile",10,0,6,5}, {"TilePath",6,2,1,1}, {"TilePath",9,2,1,1}, {"TilePath",7,-2,2,9}, {"KiddiePool",0,6,4,3}, {"TallGrass",10,6,6,2}, {"TrussLadder",6,0,1,2}, {"TrussLadder",9,3,1,2} } },
        { name = "★ Parque familiar", desc = "Zona de ninos separada por camino, cada quien su zona.",
          parts = { {"PoolTile",0,0,9,6}, {"TilePath",9,0,2,9}, {"KiddiePool",11,0,6,5}, {"TilePath",0,-1,9,1}, {"TilePath",11,-1,6,1}, {"TallGrass",0,6,9,2}, {"TallGrass",11,5,6,2}, {"TrussLadder",-1,1,1,4} } },
        { name = "★ Parque triple piscina", desc = "Tres piscinas de tamanos diferentes con caminos y jardin.",
          parts = { {"PoolTile",0,0,10,6}, {"PoolTile",12,0,6,4}, {"KiddiePool",12,6,6,4}, {"TilePath",0,-1,18,1}, {"TilePath",10,0,2,10}, {"TallGrass",0,6,10,3}, {"TrussLadder",-1,1,1,5} } },
        { name = "★ Parque jardin en cruz", desc = "Jardin grande con caminos en cruz y piscinas en las esquinas.",
          parts = { {"PoolTile",0,0,7,5}, {"KiddiePool",11,0,5,4}, {"TallGrass",0,7,7,5}, {"TallGrass",11,7,5,5}, {"TilePath",7,0,4,12}, {"TilePath",0,5,7,2}, {"TilePath",11,4,5,3}, {"TrussLadder",-1,0,1,5} } },
        { name = "★ Parque de lujo", desc = "Enorme: anillo con isla, ninos, jardin y caminos. Para mucho dinero.",
          parts = { {"PoolTile",0,0,14,2}, {"PoolTile",0,9,14,2}, {"PoolTile",0,2,2,7}, {"PoolTile",12,2,2,7}, {"TallGrass",5,4,4,3}, {"KiddiePool",2,3,3,5}, {"PoolTile",9,3,3,5}, {"TilePath",0,-1,24,1}, {"TilePath",14,0,2,11}, {"KiddiePool",16,0,7,5}, {"TallGrass",16,6,7,4}, {"TrussLadder",-1,3,1,5}, {"TallGrass",0,11,14,2} } },
        { name = "★ PARQUE 500K", money = "500,000+", cost = 500000, wait = 0.04,
          desc = "MEGA: anillo gigante, isla de pasto, ninos y caminos en cruz. Ocupa terreno vacio enorme y tarda mucho construyendo. Ten 500k o mas.",
          parts = parkParts(90, 56) },
        { name = "★ PARQUE 1M", money = "1,000,000+", cost = 1000000, wait = 0.03,
          desc = "EL DE UN MILLON: parque gigante completo. Ocupa casi todo el terreno vacio y tarda muchisimo construyendo. Ten 1M o mas.",
          parts = parkParts(118, 85) },
        { name = "★ PARQUE 2M", money = "2,000,000+", cost = 2000000, wait = 0.03,
          desc = "DOS MILLONES: terreno completo, anillo mas grueso e isla enorme. Tarda muchisimo construyendo. Ten 2M o mas.",
          parts = parkParts(118, 85, 1) },
        { name = "★ PARQUE 5M", money = "5,000,000+", cost = 5000000, wait = 0.03,
          desc = "CINCO MILLONES: parque de lujo en todo el terreno, zonas de ninos y jardines gigantes. Tarda muchisimo. Ten 5M o mas.",
          parts = parkParts(116, 84, 2) },
        { name = "★ PARQUE 10M", money = "10,000,000+", cost = 10000000, wait = 0.03,
          desc = "DIEZ MILLONES: el parque de los ricos, terreno completo y caminos anchos. Tarda muchisimo construyendo. Ten 10M o mas.",
          parts = parkParts(118, 82, 3) },
        { name = "★ PARQUE 50M", money = "50,000,000+", cost = 50000000, wait = 0.03,
          desc = "CINCUENTA MILLONES: solo para millonarios de verdad, terreno completo. Tarda muchisimo construyendo. Ten 50M o mas.",
          parts = parkParts(114, 85, 4) },
        { name = "★ PARQUE 100M", money = "100,000,000+", cost = 100000000, wait = 0.03,
          desc = "CIEN MILLONES: el mas caro de todos, terreno completo de lujo. Tarda muchisimo construyendo. Ten 100M o mas.",
          parts = parkParts(118, 85, 5) },
        { name = "★ Parque Nivel 3", level = 3,
          desc = "Necesitas parque nivel 3. Piscina base + Splash Pad, Round Pool y Hot Tub.",
          parts = { {"PoolTile",0,0,12,6}, {"TilePath",0,-1,18,1}, {"TallGrass",0,6,12,2},
            {"TrussLadder",-1,1,1,4}, {"SplashPad",0,9,1,1}, {"RoundPool",6,9,1,1}, {"HotTub",12,9,1,1} } },
        { name = "★ Parque Nivel 3 Pro", level = 3,
          desc = "Necesitas parque nivel 3. Todo lo del Nivel 3 + Small Wave Pool, Splash Pool y Race Pool.",
          parts = { {"PoolTile",0,0,16,8}, {"TilePath",0,-1,24,1}, {"TallGrass",0,8,16,2},
            {"TrussLadder",-1,1,1,6}, {"SplashPad",0,11,1,1}, {"RoundPool",6,11,1,1}, {"HotTub",12,11,1,1},
            {"SmallWavePool",18,11,1,1}, {"SplashPool",0,17,1,1}, {"LapPool",8,17,1,1} } },
        { name = "★ Parque Nivel 4", level = 4,
          desc = "Necesitas parque nivel 4. Nivel 3 Pro + 2 Splash Tower. Precio de torres aprox.",
          parts = { {"PoolTile",0,0,18,9}, {"TilePath",0,-1,26,1}, {"TallGrass",0,9,18,2},
            {"TrussLadder",-1,1,1,7}, {"SplashPad",0,12,1,1}, {"RoundPool",6,12,1,1}, {"HotTub",12,12,1,1},
            {"SmallWavePool",18,12,1,1}, {"SplashPool",0,18,1,1}, {"LapPool",8,18,1,1},
            {"SplashTower",16,18,1,1}, {"SplashTower",22,18,1,1} } },
        { name = "★ Parque Nivel 5", level = 5,
          desc = "Necesitas parque nivel 5. Nivel 4 + Lagoon Pool. Precios bloqueados aprox.",
          parts = { {"PoolTile",0,0,20,10}, {"TilePath",0,-1,28,1}, {"TallGrass",0,10,20,2},
            {"TrussLadder",-1,1,1,8}, {"SplashPad",0,13,1,1}, {"RoundPool",6,13,1,1}, {"HotTub",12,13,1,1},
            {"SmallWavePool",18,13,1,1}, {"SplashPool",0,19,1,1}, {"LapPool",8,19,1,1},
            {"SplashTower",16,19,1,1}, {"SplashTower",22,19,1,1}, {"LagoonPool",10,25,1,1} } },
        { name = "★ Parque Nivel 6", level = 6,
          desc = "Necesitas parque nivel 6. Nivel 5 + Giant Wave Pool, Giant Splash Fort y 4 Pool Block. Precios bloqueados aprox.",
          parts = { {"PoolTile",0,0,22,11}, {"TilePath",0,-1,30,1}, {"TallGrass",0,11,22,2},
            {"TrussLadder",-1,1,1,9}, {"SplashPad",0,14,1,1}, {"RoundPool",6,14,1,1}, {"HotTub",12,14,1,1},
            {"SmallWavePool",18,14,1,1}, {"SplashPool",0,20,1,1}, {"LapPool",8,20,1,1},
            {"SplashTower",16,20,1,1}, {"SplashTower",22,20,1,1}, {"LagoonPool",0,26,1,1},
            {"GiantWavePool",10,26,1,1}, {"GiantSplashFort",20,26,1,1},
            {"PoolBlock",0,32,1,1}, {"PoolBlock",6,32,1,1}, {"PoolBlock",12,32,1,1}, {"PoolBlock",18,32,1,1} } },
    }
    local PREVIEW_COLORS = {
        PoolTile = Color3.fromRGB(40, 130, 255),
        KiddiePool = Color3.fromRGB(130, 210, 255),
        TilePath = Color3.fromRGB(160, 160, 170),
        TallGrass = Color3.fromRGB(60, 190, 90),
        TrussLadder = Color3.fromRGB(255, 210, 60),
        SplashPad = Color3.fromRGB(0, 220, 220), RoundPool = Color3.fromRGB(80, 160, 255),
        HotTub = Color3.fromRGB(255, 120, 80), SmallWavePool = Color3.fromRGB(30, 100, 230),
        SplashPool = Color3.fromRGB(0, 180, 255), LapPool = Color3.fromRGB(20, 80, 200),
        SplashTower = Color3.fromRGB(255, 80, 180), LagoonPool = Color3.fromRGB(0, 200, 160),
        GiantWavePool = Color3.fromRGB(0, 90, 255), GiantSplashFort = Color3.fromRGB(160, 80, 255),
        PoolBlock = Color3.fromRGB(120, 200, 255),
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
    table.sort(DESIGNS, function(a, b) return (a.cost or designCost(a)) < (b.cost or designCost(b)) end)
    -- Foto del diseno: cuadritos de colores vistos desde arriba.
    local function preview(parent, design)
        local box = Instance.new("Frame")
        box.Size = UDim2.new(0, 220, 0, 140); box.Position = UDim2.new(0, 10, 0, 10)
        box.BackgroundColor3 = Color3.fromRGB(8, 18, 40); box.BorderSizePixel = 0
        box.Parent = parent; corner(box, 8); stroke(box)
        local minX, minZ, maxX, maxZ = math.huge, math.huge, -math.huge, -math.huge
        for _, part in ipairs(design.parts) do
            minX = math.min(minX, part[2]); minZ = math.min(minZ, part[3])
            maxX = math.max(maxX, part[2] + part[4] - 1)
            maxZ = math.max(maxZ, part[3] + part[5] - 1)
        end
        local cols, rows = maxX - minX + 1, maxZ - minZ + 1
        local cell = math.min(208 / cols, 128 / rows)
        local ox = (220 - cell * cols) / 2
        local oz = (140 - cell * rows) / 2
        for _, part in ipairs(design.parts) do
            if designPieces(design) > 500 then
                local c = Instance.new("Frame")
                c.Size = UDim2.new(0, math.max(part[4] * cell - 1, 1), 0, math.max(part[5] * cell - 1, 1))
                c.Position = UDim2.new(0, ox + (part[2] - minX) * cell,
                    0, oz + (part[3] - minZ) * cell)
                c.BackgroundColor3 = PREVIEW_COLORS[part[1]] or Color3.fromRGB(200, 200, 200)
                c.BorderSizePixel = 0; c.Parent = box
            else
            for dx = 0, part[4] - 1 do
                for dz = 0, part[5] - 1 do
                    local c = Instance.new("Frame")
                    c.Size = UDim2.new(0, math.max(cell - 1, 1), 0, math.max(cell - 1, 1))
                    c.Position = UDim2.new(0, ox + (part[2] + dx - minX) * cell,
                        0, oz + (part[3] + dz - minZ) * cell)
                    c.BackgroundColor3 = PREVIEW_COLORS[part[1]] or Color3.fromRGB(200, 200, 200)
                    c.BorderSizePixel = 0; c.Parent = box
                end
            end
            end
        end
    end
    local leyenda = row(p, 80)
    local ll = label(leyenda, "★ DISENOS PARA TU DINERO: solo salen los de tu nivel para arriba.\nAzul piscina, celeste ninos, gris camino, verde pasto, amarillo escaleras.",
        UDim2.new(1, -20, 1, 0), UDim2.new(0, 12, 0, 2), Enum.Font.GothamBold, 17,
        Color3.fromRGB(140, 195, 255))
    ll.TextWrapped = true
    local cards = {}
    local function addCard(design, dynamic)
        local pieces = designPieces(design)
        local cost = design.cost or designCost(design)
        local f = row(p, 160)
        preview(f, design)
        label(f, design.name, UDim2.new(1, -252, 0, 30), UDim2.new(0, 242, 0, 10),
            Enum.Font.GothamBold, 20, Color3.fromRGB(255, 255, 255))
        local dl = label(f, design.desc, UDim2.new(1, -252, 0, 54), UDim2.new(0, 242, 0, 44),
            Enum.Font.Gotham, 17, Color3.fromRGB(170, 190, 225))
        dl.TextWrapped = true; dl.TextYAlignment = Enum.TextYAlignment.Top
        local costLabel = label(f, pieces .. " piezas  |  Dinero aprox: $" .. (design.money or fmtMoney(cost)),
            UDim2.new(1, -392, 0, 26), UDim2.new(0, 242, 0, 122),
            Enum.Font.GothamBold, 18, Color3.fromRGB(255, 220, 150))
        local b = button(f, "Construir", UDim2.new(0, 132, 0, 50), UDim2.new(1, -144, 0, 100),
            Color3.fromRGB(60, 190, 90))
        b.TextSize = 17
        local card = { design = design, button = b, frame = f, cost = cost, pieces = pieces,
            costLabel = costLabel, descLabel = dl, dynamic = dynamic }
        cards[#cards + 1] = card
        b.MouseButton1Click:Connect(function()
            local money = myMoney()
            if money < card.cost then
                status.Text = "Te falta $" .. fmtMoney(card.cost - money) .. " para " .. design.name .. ". Junta mas dinero."
                return
            end
            local d = design
            if dynamic then
                local target = math.clamp(math.floor(money / 360 * 0.9), 50, 10000)
                local W = math.max(12, math.floor(math.sqrt(target * 1.45)))
                local H = math.max(9, math.floor(target / W))
                d = { name = design.name, parts = parkParts(W, H) }
            end
            local wait = design.wait or (card.pieces > 2000 and 0.04 or 0.15)
            build(design.name, designItems(d), wait)
        end)
        return card
    end
    -- Parque segun tu dinero: se ajusta solo a lo que tienes.
    local dynCard = addCard({ name = "★ PARQUE SEGUN TU DINERO", wait = 0.04,
        desc = "Se hace del tamano de tu dinero: usa casi todo lo que tienes en un parque completo.",
        parts = parkParts(60, 40) }, true)
    for _, design in ipairs(DESIGNS) do addCard(design) end
    task.spawn(function()
        while gui.Parent do
            local money = myMoney()
            moneyLabel.Text = "Tu dinero: $" .. fmtMoney(money)
            local target = math.clamp(math.floor(money / 360 * 0.9), 50, 10000)
            local W = math.max(12, math.floor(math.sqrt(target * 1.45)))
            local H = math.max(9, math.floor(target / W))
            dynCard.pieces = W * H
            dynCard.cost = designCost({ parts = parkParts(W, H) })
            dynCard.costLabel.Text = dynCard.pieces .. " piezas  |  Dinero aprox: $" .. fmtMoney(dynCard.cost)
            dynCard.descLabel.Text = "Con tus $" .. fmtMoney(money) .. " te alcanza un parque de "
                .. dynCard.pieces .. " piezas. Se ajusta solo cuando juntas mas."
            -- Filtro por dinero: solo parques de tu nivel para arriba.
            -- Si tienes 1M no salen los de abajo; si tienes 50M, solo 50M+.
            local threshold = money * 0.8
            local anyInRange, bestAffordable = false, nil
            for _, card in ipairs(cards) do
                if not card.dynamic then
                    if card.cost >= threshold then anyInRange = true end
                    if card.cost <= money and (not bestAffordable or card.cost > bestAffordable.cost) then
                        bestAffordable = card
                    end
                end
            end
            for _, card in ipairs(cards) do
                if card.dynamic or card.cost >= threshold then
                    card.frame.Visible = true
                elseif not anyInRange and card == bestAffordable then
                    card.frame.Visible = true
                else
                    card.frame.Visible = false
                end
            end
            for _, card in ipairs(cards) do
                if money >= card.cost then
                    card.button.Text = "Construir"
                    card.button.BackgroundColor3 = Color3.fromRGB(60, 190, 90)
                else
                    card.button.Text = "Te falta $" .. fmtMoney(card.cost - money)
                    card.button.BackgroundColor3 = Color3.fromRGB(90, 90, 100)
                end
            end
            task.wait(1)
        end
    end)

    local stopRow = row(p, 68)
    label(stopRow, "Parar construccion", UDim2.new(1, -150, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 19)
    local stopBtn = button(stopRow, "Parar", UDim2.new(0, 128, 0, 50), UDim2.new(1, -138, 0, 9),
        Color3.fromRGB(150, 60, 60))
    stopBtn.MouseButton1Click:Connect(function() S.stopBuild = true end)

    -- BORRAR TODO: remote verificado BuildAction("deleteMany", {instancias}).
    do
        local f = row(p, 108)
        local l = label(f, "BORRAR TODO MI PARQUE\nBorra todas tus piezas. No se puede deshacer.",
            UDim2.new(1, -156, 1, 0), UDim2.new(0, 14, 0, 4), Enum.Font.GothamBold, 18,
            Color3.fromRGB(255, 150, 150))
        l.TextWrapped = true; l.TextYAlignment = Enum.TextYAlignment.Center
        local b = button(f, "Borrar todo", UDim2.new(0, 128, 0, 56), UDim2.new(1, -140, 0, 26),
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
                local done, total, fallos = 0, #items, 0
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

    local codeRow = row(p, 68)
    label(codeRow, "Canjear codigo RELEASE", UDim2.new(1, -150, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 19)
    local codeBtn = button(codeRow, "Canjear", UDim2.new(0, 128, 0, 50), UDim2.new(1, -138, 0, 9),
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

    -- Auto recompensas: remote verificado Rewards("play", n); tambien prueba "daily".
    toggle(p, "Auto recompensas (tiempo jugado y diario)", "autoRewards", function(on)
        if not on then status.Text = "Auto recompensas apagado."; return end
        status.Text = "Auto recompensas prendido: reclama cuando esten listas."
        task.spawn(function()
            while S.autoRewards and gui.Parent do
                for n = 1, 12 do
                    if not S.autoRewards then break end
                    pcall(function() remotes.Rewards:InvokeServer("play", n) end)
                    task.wait(0.3)
                end
                for n = 1, 7 do
                    if not S.autoRewards then break end
                    pcall(function() remotes.Rewards:InvokeServer("daily", n) end)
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


-- ===== Progreso: stats en vivo, metas y avisos =====
do
    local p = page("Progreso")
    local function fmt(n)
        local str = tostring(math.floor(n))
        local out = str:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        return (out:gsub("^,", ""))
    end
    local function stat(name)
        local ls = player:FindFirstChild("leaderstats")
        local v = ls and ls:FindFirstChild(name)
        return v and v.Value or 0
    end
    local CENTERS = { -3400, -1700, 0, 1700, 3400 }
    local function myPieces()
        local _, root = hum(); if not root then return 0 end
        local center, best = CENTERS[1], math.huge
        for _, c in ipairs(CENTERS) do
            local d = math.abs(root.Position.X - c)
            if d < best then best = d; center = c end
        end
        local idx
        for i, c in ipairs(CENTERS) do if c == center then idx = i end end
        local plots = workspace:FindFirstChild("Plots")
        local plot = plots and plots:FindFirstChild("Plot" .. idx)
        local builds = plot and plot:FindFirstChild("Builds")
        return builds and #builds:GetChildren() or 0
    end
    -- Popup de aviso (funciona aunque la ventana este minimizada)
    local popup = Instance.new("Frame")
    popup.Size = UDim2.new(0, 460, 0, 76); popup.AnchorPoint = Vector2.new(0.5, 0)
    popup.Position = UDim2.new(0.5, 0, 0, 16)
    popup.BackgroundColor3 = Color3.fromRGB(10, 30, 60); popup.BorderSizePixel = 0
    popup.Visible = false; popup.Parent = gui; corner(popup, 14)
    stroke(popup, Color3.fromRGB(120, 255, 160), 0.1)
    local popupText = label(popup, "", UDim2.new(1, -24, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 21, Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center)
    popupText.TextWrapped = true
    local popupUntil = 0
    local function avisar(text)
        if not S.avisos then return end
        popupText.Text = text; popup.Visible = true
        popupUntil = os.clock() + 5
        task.delay(5.1, function()
            if os.clock() >= popupUntil then popup.Visible = false end
        end)
    end
    local statsRow = row(p, 196)
    label(statsRow, "★ TU PROGRESO EN VIVO", UDim2.new(1, -20, 0, 30), UDim2.new(0, 14, 0, 10),
        Enum.Font.GothamBold, 21, Color3.fromRGB(140, 195, 255))
    local statsLabel = label(statsRow, "Cargando...", UDim2.new(1, -20, 0, 140),
        UDim2.new(0, 14, 0, 48), Enum.Font.GothamBold, 20)
    statsLabel.TextWrapped = true; statsLabel.TextYAlignment = Enum.TextYAlignment.Top
    local tipRow = row(p, 110)
    local tipLabel = label(tipRow, "★ QUE SIGUE", UDim2.new(1, -24, 1, -10),
        UDim2.new(0, 12, 0, 6), Enum.Font.GothamBold, 19, Color3.fromRGB(255, 220, 150))
    tipLabel.TextWrapped = true; tipLabel.TextYAlignment = Enum.TextYAlignment.Top
    local metaRow = row(p, 170)
    local metaTitle = label(metaRow, "★ META: Mejorar parque ($15,000 aprox)",
        UDim2.new(1, -20, 0, 30), UDim2.new(0, 14, 0, 10),
        Enum.Font.GothamBold, 21, Color3.fromRGB(140, 195, 255))
    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -28, 0, 34); barBg.Position = UDim2.new(0, 14, 0, 52)
    barBg.BackgroundColor3 = Color3.fromRGB(35, 45, 70); barBg.BorderSizePixel = 0
    barBg.Parent = metaRow; corner(barBg, 10); stroke(barBg)
    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0); barFill.BackgroundColor3 = Color3.fromRGB(60, 200, 100)
    barFill.BorderSizePixel = 0; barFill.Parent = barBg; corner(barFill, 10)
    local barText = label(barBg, "0%", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0),
        Enum.Font.GothamBold, 19, Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center)
    local metaInfo = label(metaRow, "", UDim2.new(1, -20, 0, 64), UDim2.new(0, 14, 0, 96),
        Enum.Font.GothamBold, 19, Color3.fromRGB(220, 235, 255))
    metaInfo.TextWrapped = true; metaInfo.TextYAlignment = Enum.TextYAlignment.Top
    local METAS = {
        { name = "Mejorar parque", cost = 15000, aprox = true },
        { name = "Hot Tub", cost = 6000 },
        { name = "Race Pool", cost = 18000 },
        { name = "Parque segun tu dinero", dynamic = true },
        { name = "Parque 200K", cost = 200000 },
        { name = "Parque 500K", cost = 500000 },
        { name = "Parque 1M", cost = 1000000 },
    }
    local meta = METAS[1]
    local metaReached = false
    local selRow = row(p, 190)
    label(selRow, "Elige tu meta:", UDim2.new(1, -20, 0, 28), UDim2.new(0, 14, 0, 8),
        Enum.Font.GothamBold, 19)
    local metaBtns = {}
    for i, m in ipairs(METAS) do
        local col = (i - 1) % 2
        local r = math.floor((i - 1) / 2)
        local b = button(selRow, m.name, UDim2.new(0.5, -22, 0, 44),
            UDim2.new(col * 0.5, 14, 0, 42 + r * 50))
        b.TextSize = 16
        metaBtns[m] = b
        b.MouseButton1Click:Connect(function()
            meta = m; metaReached = false
            for k, bb in pairs(metaBtns) do
                bb.BackgroundColor3 = (k == m) and Color3.fromRGB(60, 140, 255)
                    or Color3.fromRGB(18, 32, 64)
            end
        end)
    end
    metaBtns[meta].BackgroundColor3 = Color3.fromRGB(60, 140, 255)
    toggle(p, "Avisos cuando llegues a tu meta", "avisos")
    local MILESTONES = { 10000, 50000, 100000, 200000, 500000, 1000000 }
    local crossed = {}
    local moneyHistory = {}
    task.spawn(function()
        while gui.Parent do
            local money = stat("Money")
            local now = os.clock()
            moneyHistory[#moneyHistory + 1] = { t = now, m = money }
            while #moneyHistory > 1 and now - moneyHistory[1].t > 60 do
                table.remove(moneyHistory, 1)
            end
            local perMin = 0
            local first = moneyHistory[1]
            if first and now - first.t >= 10 then
                perMin = (money - first.m) / (now - first.t) * 60
            end
            statsLabel.Text = "Dinero: $" .. fmt(money)
                .. "\nInvitados: " .. fmt(stat("Guests"))
                .. "   |   Estrellas: " .. fmt(stat("Stars"))
                .. "\nEntrada: $" .. fmt(stat("Entry"))
                .. "   |   Piezas en tu parque: " .. fmt(myPieces())
                .. "\nGanando aprox: $" .. fmt(math.max(perMin, 0)) .. " por minuto"
            local cost = meta.dynamic
                and math.max(5000, math.floor(money * 0.9))
                or meta.cost
            metaTitle.Text = "★ META: " .. meta.name .. " ($" .. fmt(cost)
                .. (meta.aprox and " aprox" or "") .. ")"
            local pct = math.clamp(money / cost, 0, 1)
            barFill.Size = UDim2.new(pct, 0, 1, 0)
            barText.Text = math.floor(pct * 100) .. "%"
            if money >= cost then
                metaInfo.Text = "¡YA TE ALCANZA! Tienes $" .. fmt(money) .. "."
                if not metaReached then
                    metaReached = true
                    avisar("★ ¡YA TE ALCANZA PARA " .. string.upper(meta.name) .. "!")
                end
            else
                local falta = cost - money
                local eta = "junta mas invitados para ganar mas rapido"
                if perMin > 0 then
                    local mins = falta / perMin
                    eta = mins < 60 and ("en aprox " .. math.ceil(mins) .. " minutos")
                        or ("en aprox " .. string.format("%.1f", mins / 60) .. " horas")
                end
                metaInfo.Text = "Te falta $" .. fmt(falta) .. "  |  Lo logras " .. eta .. "."
            end
            for _, ms in ipairs(MILESTONES) do
                if money >= ms and not crossed[ms] then
                    crossed[ms] = true
                    if moneyHistory[1] and money - ms < 5000 then
                        avisar("★ ¡LLEGASTE A $" .. fmt(ms) .. "!")
                    end
                end
            end
            local stars = stat("Stars")
            local tip
            if money < 6000 then
                tip = "Junta $6,000 y desbloquea el Hot Tub (nivel 3 de parque)."
            elseif money < 15000 then
                tip = "Ya te alcanza el Hot Tub. Sigue juntando para mejorar el parque y desbloquear cosas nuevas."
            elseif money < 18000 then
                tip = "Ya puedes mejorar el parque. Despues junta $18,000 para la Race Pool."
            elseif money < 50000 then
                tip = "Ya te alcanza la Race Pool. Construye con PARQUE SEGUN TU DINERO en Auto y sube tus estrellas (" .. fmt(stars) .. ")."
            elseif money < 200000 then
                tip = "Vas bien: junta para el Parque 200K o construye segun tu dinero en Auto."
            else
                tip = "¡Millonario! En Auto ya te salen los parques grandes de tu nivel."
            end
            tipLabel.Text = "★ QUE SIGUE\n" .. tip
            task.wait(1)
        end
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
    local sf = row(p, 68)
    label(sf, "Ir al spawn", UDim2.new(1, -150, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamBold, 19)
    local sb = button(sf, "Ir", UDim2.new(0, 120, 0, 50), UDim2.new(1, -130, 0, 9))
    sb.MouseButton1Click:Connect(function()
        local _, root = hum()
        local sp = workspace:FindFirstChildOfClass("SpawnLocation")
        if root and sp then root.CFrame = sp.CFrame + Vector3.new(0, 4, 0) end
    end)
    local f = row(p, 68)
    label(f, "Ir al jugador más cercano", UDim2.new(1, -150, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 19)
    local b = button(f, "Ir", UDim2.new(0, 120, 0, 50), UDim2.new(1, -130, 0, 9))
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
    local l = label(f, "★ ORDEN PARA CONSTRUIR\n\n1. Tobogán corto y seguro primero.\n2. Piscina en la salida del tobogán.\n3. Restaurante en la salida: ahí gastan los invitados.\n4. Tobogán intermedio más grande.\n5. Lazy river.\n6. Turbo.\n7. GIANT hasta el final.\n\n★ Si el tobogán es muy loco viene la ambulancia y pierdes dinero: pruébalo tú primero.\n\nCódigo: RELEASE (boton en Auto). El dinero llega solo con los invitados, deja el Anti-AFK prendido.\n\n★ AUTO BUILD: parate donde quieres la piscina y toca el boton en Auto. Construye desde tu cuadricula y gasta dinero del juego. Los botones en verde te alcanzan con tu dinero; si dice Te falta, junta mas. PARQUE SEGUN TU DINERO se ajusta solo a lo que tienes.\n\n★ Los parques se construyen completos de una: parate en un lugar vacio.\n\n★ AUTO RECOMPENSAS reclama solo las recompensas por tiempo jugado cuando esten listas.",
        UDim2.new(1, -24, 1, -12), UDim2.new(0, 12, 0, 8), Enum.Font.Gotham, 18,
        Color3.fromRGB(220, 235, 255))
    l.TextWrapped = true; l.TextYAlignment = Enum.TextYAlignment.Top
end

-- Navegacion
do
    local names = { "Inicio", "Auto", "Progreso", "Jugador", "Info" }
    local btns = {}
    for i, n in ipairs(names) do
        local b = button(main, n, UDim2.new(0, 156, 0.105, 0), UDim2.new(0, 12, 0.26 + (i - 1) * 0.125, 0))
        b.TextSize = 18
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
