-- STAR BABY | Build Your WaterPark
-- Script propio, sin key. NO publicado: Brandon lo prueba primero.
-- Investigado 2026-12-16: el dinero es PASIVO (los invitados llegan,
-- se suben, comen y pagan solos); no hay pads de cobrar conocidos.
-- Por eso lo fuerte es Anti-AFK + guia de construccion. Los prompts
-- automaticos quedan como EXPERIMENTAL por si el juego usa prompts.
-- Sin remotes inventados.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer

local S = {
    speed = 16, jump = 50, fly = false, flySpeed = 50,
    espPlayers = false, espGuests = false,
    autoCollect = false, autoBuy = false, antiAfk = true,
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
    l.TextSize = ts or 13; l.TextColor3 = col or Color3.fromRGB(255, 255, 255)
    l.TextXAlignment = align or Enum.TextXAlignment.Left; l.Text = text; l.Parent = parent
    return l
end
local function button(parent, text, size, pos, bg)
    local b = Instance.new("TextButton")
    b.TextStrokeTransparency = 1; b.Size = size; b.Position = pos
    b.BackgroundColor3 = bg or Color3.fromRGB(18, 32, 64); b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold; b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(220, 235, 255); b.Text = text; b.Parent = parent
    corner(b, 8); stroke(b)
    return b
end

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 520, 0, 340)
main.AnchorPoint = Vector2.new(0.5, 0.5); main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.BackgroundColor3 = Color3.fromRGB(10, 14, 26); main.BorderSizePixel = 0
main.Active = true; main.Draggable = true; main.Parent = gui
corner(main, 14); stroke(main, Color3.fromRGB(60, 140, 255), 0.3)

-- Barra lateral
do
    local side = Instance.new("Frame")
    side.Size = UDim2.new(0, 130, 1, 0); side.BackgroundColor3 = Color3.fromRGB(8, 18, 40)
    side.BorderSizePixel = 0; side.Parent = main; corner(side, 14)
    label(side, "★", UDim2.new(1, 0, 0, 26), UDim2.new(0, 0, 0, 10), Enum.Font.GothamBold, 22,
        Color3.fromRGB(120, 180, 255), Enum.TextXAlignment.Center)
    label(side, "STAR BABY", UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 38), Enum.Font.GothamBold, 15,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center)
    label(side, "WATERPARK", UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 58), Enum.Font.GothamBold, 11,
        Color3.fromRGB(90, 160, 255), Enum.TextXAlignment.Center)
    label(side, "STAR BABY", UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 1, -40), Enum.Font.GothamBold, 12,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center)
    label(side, "Sin key", UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 1, -22), Enum.Font.Gotham, 10,
        Color3.fromRGB(150, 180, 230), Enum.TextXAlignment.Center)
end

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -140, 1, -10); content.Position = UDim2.new(0, 135, 0, 5)
content.BackgroundTransparency = 1; content.Parent = main

local header = label(content, "INICIO", UDim2.new(0, 200, 0, 28), UDim2.new(0, 8, 0, 4),
    Enum.Font.GothamBold, 22, Color3.fromRGB(255, 255, 255))
local sub = label(content, "Build Your WaterPark", UDim2.new(0, 240, 0, 16), UDim2.new(0, 8, 0, 34),
    Enum.Font.Gotham, 12, Color3.fromRGB(170, 190, 225))

-- Boton flotante (logo) + X cierra todo, — minimiza
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 56, 0, 56); floatBtn.Position = UDim2.new(0, 10, 0, 60)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 12); floatBtn.BorderSizePixel = 0
floatBtn.Text = ""; floatBtn.Visible = false; floatBtn.Active = true; floatBtn.Draggable = true
floatBtn.Parent = gui; corner(floatBtn, 12); stroke(floatBtn, Color3.fromRGB(255, 255, 255), 0.3)
do
    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(0, 48, 0, 48); img.AnchorPoint = Vector2.new(0.5, 0.5)
    img.Position = UDim2.new(0.5, 0, 0.5, 0); img.BackgroundTransparency = 1
    img.BorderSizePixel = 0; img.Image = "rbxassetid://133893797792932"
    img.ScaleType = Enum.ScaleType.Fit; img.Parent = floatBtn
end
do
    local minBtn = button(content, "—", UDim2.new(0, 26, 0, 26), UDim2.new(1, -62, 0, 6),
        Color3.fromRGB(50, 50, 50))
    local closeBtn = button(content, "X", UDim2.new(0, 26, 0, 26), UDim2.new(1, -32, 0, 6),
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
    p.Size = UDim2.new(1, -16, 1, -62); p.Position = UDim2.new(0, 8, 0, 56)
    p.BackgroundTransparency = 1; p.BorderSizePixel = 0; p.ScrollBarThickness = 4
    p.CanvasSize = UDim2.new(0, 0, 0, 0); p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Visible = false; p.Parent = content
    local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0, 8); lay.Parent = p
    pages[name] = p
    return p
end
local function row(parent, h)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -6, 0, h or 44); f.BackgroundColor3 = Color3.fromRGB(16, 28, 52)
    f.BorderSizePixel = 0; f.Parent = parent; corner(f, 10); stroke(f)
    return f
end
local function toggle(parent, text, key, onChange)
    local f = row(parent, 44)
    label(f, text, UDim2.new(1, -90, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamBold, 13)
    local b = button(f, S[key] and "ON" or "OFF", UDim2.new(0, 62, 0, 30), UDim2.new(1, -72, 0, 7),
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
    local f = row(parent, 44)
    label(f, text, UDim2.new(0, 150, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamBold, 13)
    local val = label(f, tostring(S[key]), UDim2.new(0, 50, 1, 0), UDim2.new(1, -160, 0, 0),
        Enum.Font.GothamBold, 14, Color3.fromRGB(140, 195, 255), Enum.TextXAlignment.Center)
    local minus = button(f, "-", UDim2.new(0, 40, 0, 30), UDim2.new(1, -102, 0, 7))
    local plus = button(f, "+", UDim2.new(0, 40, 0, 30), UDim2.new(1, -52, 0, 7),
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
    local f = row(p, 74)
    label(f, "★ BUILD YOUR WATERPARK", UDim2.new(1, -20, 0, 20), UDim2.new(0, 12, 0, 8),
        Enum.Font.GothamBold, 15, Color3.fromRGB(140, 195, 255))
    local money = label(f, "Dinero: —", UDim2.new(1, -20, 0, 18), UDim2.new(0, 12, 0, 32),
        Enum.Font.GothamBold, 14)
    label(f, "El dinero llega solo con los invitados: deja el Anti-AFK y construye bien.", UDim2.new(1, -20, 0, 16),
        UDim2.new(0, 12, 0, 52), Enum.Font.Gotham, 11, Color3.fromRGB(170, 190, 225))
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
    local f2 = row(p, 44)
    label(f2, "Código del juego: RELEASE", UDim2.new(1, -110, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 13)
    local cp = button(f2, "Copiar", UDim2.new(0, 80, 0, 30), UDim2.new(1, -90, 0, 7),
        Color3.fromRGB(60, 140, 255))
    cp.MouseButton1Click:Connect(function()
        if setclipboard then setclipboard("RELEASE") end
        cp.Text = "Copiado"
    end)
    local go = row(p, 44)
    label(go, "Ir al spawn", UDim2.new(1, -110, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamBold, 13)
    local gb = button(go, "Ir", UDim2.new(0, 80, 0, 30), UDim2.new(1, -90, 0, 7))
    gb.MouseButton1Click:Connect(function()
        local _, root = hum()
        local sp = workspace:FindFirstChildOfClass("SpawnLocation")
        if root and sp then root.CFrame = sp.CFrame + Vector3.new(0, 4, 0) end
    end)
end

-- ===== Auto =====
do
    local p = page("Auto")
    local top = row(p, 58)
    label(top, "★ El dinero es pasivo: los invitados pagan solos. Deja esto prendido y tu parque gana aunque no toques nada.",
        UDim2.new(1, -20, 1, 0), UDim2.new(0, 12, 0, 4), Enum.Font.GothamBold, 11,
        Color3.fromRGB(140, 195, 255)).TextWrapped = true
    toggle(p, "Anti-AFK (ganar sin tocar nada)", "antiAfk")
    toggle(p, "EXPERIMENTAL: auto cobrar prompts", "autoCollect")
    toggle(p, "EXPERIMENTAL: auto comprar prompts", "autoBuy")
    local f = row(p, 58)
    label(f, "Lo experimental solo jala si el juego pone botones (prompts) cerca de ti. No toca invitaciones.",
        UDim2.new(1, -20, 1, 0), UDim2.new(0, 12, 0, 4), Enum.Font.Gotham, 11,
        Color3.fromRGB(170, 190, 225)).TextWrapped = true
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
    local sf = row(p, 44)
    label(sf, "Ir al spawn", UDim2.new(1, -110, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamBold, 13)
    local sb = button(sf, "Ir", UDim2.new(0, 80, 0, 30), UDim2.new(1, -90, 0, 7))
    sb.MouseButton1Click:Connect(function()
        local _, root = hum()
        local sp = workspace:FindFirstChildOfClass("SpawnLocation")
        if root and sp then root.CFrame = sp.CFrame + Vector3.new(0, 4, 0) end
    end)
    local f = row(p, 44)
    label(f, "Ir al jugador más cercano", UDim2.new(1, -110, 1, 0), UDim2.new(0, 12, 0, 0),
        Enum.Font.GothamBold, 13)
    local b = button(f, "Ir", UDim2.new(0, 80, 0, 30), UDim2.new(1, -90, 0, 7))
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
    local f = row(p, 250)
    local l = label(f, "★ ORDEN PARA CONSTRUIR\n\n1. Tobogán corto y seguro primero.\n2. Piscina en la salida del tobogán.\n3. Restaurante en la salida: ahí gastan los invitados.\n4. Tobogán intermedio más grande.\n5. Lazy river.\n6. Turbo.\n7. GIANT hasta el final.\n\n★ Si el tobogán es muy loco viene la ambulancia y pierdes dinero: pruébalo tú primero.\n\nCódigo: RELEASE. El dinero llega solo con los invitados, deja el Anti-AFK prendido.",
        UDim2.new(1, -24, 1, -12), UDim2.new(0, 12, 0, 8), Enum.Font.Gotham, 12,
        Color3.fromRGB(220, 235, 255))
    l.TextWrapped = true; l.TextYAlignment = Enum.TextYAlignment.Top
end

-- Navegacion
do
    local names = { "Inicio", "Auto", "Jugador", "Info" }
    local btns = {}
    for i, n in ipairs(names) do
        local b = button(main, n, UDim2.new(0, 112, 0, 38), UDim2.new(0, 9, 0, 84 + (i - 1) * 46))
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

-- Auto cobrar / comprar con prompts cercanos (caminando, sin teletransporte)
local BAD = { "invite", "invitar", "friend", "amigo", "join", "unirse", "group", "grupo" }
local function hasAny(t, words)
    for _, w in ipairs(words) do if string.find(t, w, 1, true) then return true end end
    return false
end
task.spawn(function()
    while gui.Parent do
        if S.autoCollect or S.autoBuy then
            local h, root = hum()
            if h and root then
                for _, pr in ipairs(workspace:GetDescendants()) do
                    if pr:IsA("ProximityPrompt") and pr.Enabled and pr.Parent
                        and pr.Parent:IsA("BasePart") then
                        local d = (pr.Parent.Position - root.Position).Magnitude
                        if d <= math.max(pr.MaxActivationDistance, 12) + 6 then
                            local t = string.lower((pr.ActionText or "") .. " " .. (pr.ObjectText or ""))
                            if not hasAny(t, BAD) then
                                local collect = hasAny(t, { "collect", "claim", "cash", "money",
                                    "cobrar", "reclamar", "dinero", "take" })
                                local buy = hasAny(t, { "buy", "build", "unlock", "comprar",
                                    "construir", "desbloquear", "purchase", "upgrade", "mejorar" })
                                if (S.autoCollect and collect) or (S.autoBuy and buy) then
                                    if d > pr.MaxActivationDistance then
                                        h:MoveTo(pr.Parent.Position)
                                        task.wait(0.6)
                                    end
                                    if fireproximityprompt then
                                        pcall(fireproximityprompt, pr)
                                    end
                                    task.wait(0.8)
                                end
                            end
                        end
                    end
                end
            end
        end
        task.wait(1)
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
