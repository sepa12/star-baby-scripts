-- STAR BABY | Fish for Secret Animals (BORRADOR)
-- Plantilla principal STAR BABY (sidebar 19% + foto de fondo + tarjetas B/N).
-- NO anunciar ni meter al hub hasta que Brandon lo pruebe y le guste.
-- PlaceId 107192230357786 | universe 10774303559 | Chill Shark
--
-- Investigacion otros scripts (2026-12-19): Soraness, ReefHub,
-- Lenzue, Dendrite, COMBO_WICK anuncian Auto Fish/Perfect Cast,
-- Auto Train + x2, Equip Best Pen, Auto Sell, Auto Buy Rod/Bait,
-- Auto Upgrade Pen/Bar, Auto Hatch Eggs, Claim rewards, Anti-AFK.
-- SOLO lo verificado en script publico legible (ValueHat, el que
-- estaba antes en el hub; solo referencia de nombres/argumentos,
-- implementacion propia):
--   ReplicatedStorage.Remotes.FillPen()        = equipar mejores
--   ReplicatedStorage.Remotes.BuyTier("Pen")   = mejorar corral
--   ReplicatedStorage.Remotes.BuyTier("Bar")   = mejorar barra
--   PlayerGui.TrainingGui.Double               = boton x2 train
--   Posicion de pesca (-121, 87, 39) + click   = pescar el mejor
-- Lo demas (vender, huevos, carnada, cana, reclamar) NO se llama
-- a ciegas: argumentos sin verificar podrian vender/perder
-- animales. Queda Diagnostico para copiar remotes/GUIs reales y
-- ajustar con la prueba de Brandon.
-- Mejoras automatico ON (como pidio Brandon en Huss: no pulsar
-- cada vez). Auto pescar arranca OFF porque teleporta.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local state = {
    autoFish = false,
    autoEquip = true,
    autoUpgrade = true,
    autoX2 = true,
    antiAfk = false,
    speedOn = false,
    jumpOn = false,
    speed = 32,
    jump = 75,
}
local statusCallback = nil
local function setStatusEarly(text)
    if statusCallback then statusCallback(text) end
end

local FISH_POS = Vector3.new(-121, 87, 39)
local spawnCFrame = nil

local function characterParts()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return nil, nil, nil end
    return char, hum, root
end

local function remote(name)
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    return folder and folder:FindFirstChild(name) or nil
end

local function callRemote(name, ...)
    local r = remote(name)
    if not r then return false end
    local args = { ... }
    return pcall(function()
        if r:IsA("RemoteFunction") then
            r:InvokeServer(table.unpack(args))
        else
            r:FireServer(table.unpack(args))
        end
    end)
end

local function leaderText(names)
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    if stats then
        for _, name in ipairs(names) do
            local v = stats:FindFirstChild(name)
            if v then return tostring(v.Value) end
        end
        local parts = {}
        for _, child in ipairs(stats:GetChildren()) do
            parts[#parts + 1] = child.Name .. " " .. tostring(child.Value)
        end
        if #parts > 0 then return table.concat(parts, "  |  ") end
    end
    return "..."
end

local function teleportTo(pos)
    local _, _, root = characterParts()
    if not root then return false end
    if not spawnCFrame then spawnCFrame = root.CFrame end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = CFrame.new(pos)
    return true
end

local function clickCenter()
    local cam = Workspace.CurrentCamera
    local x, y = 500, 300
    if cam and cam.ViewportSize.X > 0 then
        x = cam.ViewportSize.X * 0.5
        y = cam.ViewportSize.Y * 0.5
    end
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
    end)
    task.wait(0.03)
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
end

local function fireButton(btn)
    if not btn or not btn:IsA("GuiButton") then return false end
    local done = false
    if type(firesignal) == "function" then
        done = pcall(firesignal, btn.MouseButton1Click) or done
        done = pcall(firesignal, btn.Activated) or done
    end
    if not done and type(getconnections) == "function" then
        local ok, conns = pcall(getconnections, btn.MouseButton1Click)
        if ok and type(conns) == "table" then
            for _, conn in ipairs(conns) do
                if conn.Fire and pcall(function() conn:Fire() end) then
                    done = true
                end
            end
        end
    end
    return done
end

local function triggerX2()
    local gui = playerGui:FindFirstChild("TrainingGui")
    local dbl = gui and gui:FindFirstChild("Double")
    if not dbl then return end
    if dbl:IsA("GuiButton") then
        if dbl.Visible then fireButton(dbl) end
        return
    end
    for _, desc in ipairs(dbl:GetDescendants()) do
        if desc:IsA("GuiButton") and desc.Visible then
            fireButton(desc)
            return
        end
    end
end

-- Saltar pantallas de captura: botones visibles tipo
-- Continue/Claim/Collect/Close sin texto de vender/comprar.
local function skipCatchScreens()
    local words = { "continue", "continuar", "collect", "reclamar",
        "claim", "close", "cerrar", "ok" }
    local bad = { "sell", "vender", "buy", "comprar", "robux" }
    for _, desc in ipairs(playerGui:GetDescendants()) do
        if desc:IsA("GuiButton") and desc.Visible then
            local text = tostring(desc.Text or ""):lower()
            local skip = false
            for _, w in ipairs(bad) do
                if text:find(w, 1, true) then skip = true break end
            end
            if not skip then
                for _, w in ipairs(words) do
                    if text == w or text:find(w, 1, true) then
                        fireButton(desc)
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function diagnostic()
    local lines = { "STAR BABY Fish diagnostico" }
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    lines[#lines + 1] = "Remotes:"
    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            lines[#lines + 1] = "  " .. child.ClassName .. " " .. child.Name
        end
    end
    lines[#lines + 1] = "PlayerGui:"
    for _, child in ipairs(playerGui:GetChildren()) do
        lines[#lines + 1] = "  " .. child.ClassName .. " " .. child.Name
    end
    lines[#lines + 1] = "leaderstats: " .. leaderText({})
    local text = table.concat(lines, "\n")
    print(text)
    if type(setclipboard) == "function" then
        pcall(setclipboard, text)
        return "Diagnostico copiado, pegamelo en el chat"
    end
    return "Diagnostico en la consola (F9)"
end

-- ---------- plantilla principal STAR BABY ----------
local old = playerGui:FindFirstChild("StarBabyFish")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyFish"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function mk(className, parent, props)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do inst[k] = v end
    inst.Parent = parent
    return inst
end

local function corner(parent, radius)
    return mk("UICorner", parent, { CornerRadius = UDim.new(0, radius or 12) })
end

local function label(parent, text, size, bold, color)
    return mk("TextLabel", parent, {
        BackgroundTransparency = 1,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        Text = text,
        TextSize = size or 13,
        TextColor3 = color or Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ClipsDescendants = true,
    })
end

-- MISMO tamano exacto que el scrip principal: 820x460 maximo,
-- 88% x 84% de la pantalla, centrado en pixeles enteros.
local main = mk("Frame", gui, {
    Name = "Main",
    Position = UDim2.new(0.5, -410, 0.5, -230),
    Size = UDim2.new(0, 820, 0, 460),
    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
    BorderSizePixel = 0,
    Active = true,
    ClipsDescendants = true,
    ZIndex = 10,
})
corner(main, 18)
mk("UIStroke", main, {
    Color = Color3.fromRGB(255, 255, 255),
    Thickness = 1,
    Transparency = 0.6,
})

local bg = mk("ImageLabel", main, {
    Name = "BackgroundPhoto",
    Position = UDim2.new(0.19, -14, 0, 0),
    Size = UDim2.new(0.81, 14, 1, 0),
    BackgroundTransparency = 1,
    Image = "rbxassetid://112005693878234",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
    ZIndex = 0,
    ClipsDescendants = true,
})
corner(bg, 18)
local veil = mk("Frame", main, {
    Name = "BackgroundVeil",
    Position = UDim2.new(0.19, -14, 0, 0),
    Size = UDim2.new(0.81, 14, 1, 0),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    ZIndex = 0,
    ClipsDescendants = true,
})
corner(veil, 18)

-- Igual que el principal: ajusta al viewport, centra al abrir,
-- conserva donde lo dejo al arrastrar y nunca sale de pantalla.
do
    local function snapMain(center)
        if not workspace then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        local w = math.floor(math.min(vp.X * 0.88, 820) + 0.5)
        local h = math.floor(math.min(vp.Y * 0.84, 460) + 0.5)
        main.Size = UDim2.new(0, w, 0, h)
        local pos = main.Position
        local x = center and math.floor((vp.X - w) / 2 + 0.5)
            or math.floor(pos.X.Scale * vp.X + pos.X.Offset + 0.5)
        local y = center and math.floor((vp.Y - h) / 2 + 0.5)
            or math.floor(pos.Y.Scale * vp.Y + pos.Y.Offset + 0.5)
        x = math.max(0, math.min(x, math.max(0, vp.X - w)))
        y = math.max(0, math.min(y, math.max(0, vp.Y - h)))
        main.Position = UDim2.new(0, x, 0, y)
    end
    snapMain(true)
    local cam = workspace and workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            snapMain()
        end)
    end
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            snapMain()
        end
    end)
end

local sidebar = mk("Frame", main, {
    Size = UDim2.new(0.19, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(sidebar, 18)
mk("Frame", sidebar, {
    Position = UDim2.new(1, -14, 0, 0),
    Size = UDim2.new(0, 14, 1, 0),
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BorderSizePixel = 0,
})

-- Encabezado igual al principal: foto 28x28 + STAR BABY / SCRIPTS
-- + nombre del juego debajo.
local thumb = mk("ImageLabel", sidebar, {
    Name = "LogoPhoto",
    Position = UDim2.new(0, 10, 0, 14),
    Size = UDim2.new(0, 28, 0, 28),
    BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxassetid://112005693878234",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(thumb, 8)
local nameLbl = label(sidebar, "STAR BABY", 13, true)
nameLbl.Position = UDim2.new(0, 44, 0, 14)
nameLbl.Size = UDim2.new(1, -46, 0, 18)
local subLbl = label(sidebar, "SCRIPTS", 11, true, Color3.fromRGB(190, 190, 190))
subLbl.Position = UDim2.new(0, 44, 0, 32)
subLbl.Size = UDim2.new(1, -46, 0, 14)
local gameLbl = label(sidebar, "Fish for Secret Animals", 11, false, Color3.fromRGB(170, 170, 170))
gameLbl.Position = UDim2.new(0, 44, 0, 46)
gameLbl.Size = UDim2.new(1, -50, 0, 14)
mk("Frame", sidebar, {
    Position = UDim2.new(0, 10, 0, 64),
    Size = UDim2.new(1, -20, 0, 1),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
})

local pages = {}
local navButtons = {}
-- 6 paginas: abre en Inicio. Menu con scroll.
local navNames = { "Inicio", "Pesca", "Animales", "Mejoras", "Jugador" }

-- Navegacion igual al principal: ScrollingFrame desde y=68,
-- botones 36px adentro del sidebar, nunca se salen del panel.
local nav = mk("ScrollingFrame", sidebar, {
    Name = "NavScroll",
    Position = UDim2.new(0, 0, 0, 68),
    Size = UDim2.new(1, 0, 1, -112),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
    ScrollBarImageTransparency = 0.35,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ClipsDescendants = true,
})
local sectionLbl = label(nav, "MAIN", 10, true, Color3.fromRGB(120, 120, 125))
sectionLbl.Position = UDim2.new(0, 12, 0, 4)
sectionLbl.Size = UDim2.new(1, -22, 0, 14)
local commName = label(sidebar, LocalPlayer.Name, 11, true)
commName.Position = UDim2.new(0, 12, 1, -36)
commName.Size = UDim2.new(1, -24, 0, 14)
local commSub = label(sidebar, "Free", 9, true, Color3.fromRGB(150, 190, 255))
commSub.Position = UDim2.new(0, 12, 1, -20)
commSub.Size = UDim2.new(1, -24, 0, 14)

local content = mk("Frame", main, {
    Position = UDim2.new(0.19, 0, 0, 0),
    Size = UDim2.new(0.81, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})

local title = label(content, "Fish for Secret Animals", 16, true)
title.Position = UDim2.new(0, 18, 0, 14)
title.Size = UDim2.new(1, -90, 0, 22)
local status = label(content, "STAR BABY", 11, false,
    Color3.fromRGB(200, 200, 200))
status.Position = UDim2.new(0, 18, 0, 36)
status.Size = UDim2.new(1, -90, 0, 14)

local function setStatus(text) status.Text = text end
statusCallback = setStatus

local minBtn = mk("TextButton", content, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -64, 0, 10),
    Size = UDim2.new(0, 24, 0, 24),
    BackgroundColor3 = Color3.fromRGB(25, 25, 28),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "-",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    BorderSizePixel = 0,
})
corner(minBtn, 8)
local closeBtn = mk("TextButton", content, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -36, 0, 10),
    Size = UDim2.new(0, 24, 0, 24),
    BackgroundColor3 = Color3.fromRGB(25, 25, 28),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "X",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    BorderSizePixel = 0,
})
corner(closeBtn, 8)

local floatBtn = mk("ImageButton", gui, {
    Position = UDim2.new(0, 10, 0, 60),
    Size = UDim2.new(0, 56, 0, 56),
    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
    Image = "rbxassetid://133893797792932",
    ScaleType = Enum.ScaleType.Crop,
    Visible = false,
    BorderSizePixel = 0,
})
corner(floatBtn, 12)
minBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    floatBtn.Visible = true
end)
floatBtn.MouseButton1Click:Connect(function()
    main.Visible = true
    floatBtn.Visible = false
end)
closeBtn.MouseButton1Click:Connect(function()
    for key in pairs(state) do
        if type(state[key]) == "boolean" then state[key] = false end
    end
    gui:Destroy()
end)

-- arrastrar por la barra superior
local dragging, dragStart, frameStart = false, nil, nil
main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        local relY = input.Position.Y - main.AbsolutePosition.Y
        if relY >= 0 and relY <= 52 then
            dragging = true
            dragStart = input.Position
            frameStart = main.Position
        end
    end
end)
main.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        local cam = workspace and workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(9999, 9999)
        local x = frameStart.X.Scale * vp.X + frameStart.X.Offset + delta.X
        local y = frameStart.Y.Scale * vp.Y + frameStart.Y.Offset + delta.Y
        x = math.max(0, math.min(x, math.max(0, vp.X - main.AbsoluteSize.X)))
        y = math.max(0, math.min(y, math.max(0, vp.Y - main.AbsoluteSize.Y)))
        main.Position = UDim2.new(0, math.floor(x + 0.5), 0, math.floor(y + 0.5))
    end
end)

local function makePage(name)
    local page = mk("ScrollingFrame", content, {
        Name = name,
        Position = UDim2.new(0, 18, 0, 80),
        Size = UDim2.new(1, -36, 1, -124),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 5,
        ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
        ScrollBarImageTransparency = 0.35,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ClipsDescendants = true,
    })
    mk("UIListLayout", page, {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    mk("UIPadding", page, { PaddingBottom = UDim.new(0, 10) })
    pages[name] = page
    return page
end

local function showPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
    for pageName, btn in pairs(navButtons) do
        btn.BackgroundColor3 = Color3.fromRGB(38, 38, 42)
        btn.BackgroundTransparency = pageName == name and 0 or 1
    end
    title.Text = name == "Inicio" and "Fish for Secret Animals" or name

end

for i, name in ipairs(navNames) do
    local btn = mk("TextButton", nav, {
        LayoutOrder = i,
        Position = UDim2.new(0, 6, 0, 22 + (i - 1) * 40),
        Size = UDim2.new(1, -16, 0, 36),
        BackgroundColor3 = Color3.fromRGB(38, 38, 42),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = name,
        TextSize = 14,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    corner(btn, 8)
    mk("UIPadding", btn, { PaddingLeft = UDim.new(0, 8) })
    mk("UIStroke", btn, {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 1,
        Transparency = 0.85,
    })
    navButtons[name] = btn
    btn.MouseButton1Click:Connect(function() showPage(name) end)
    makePage(name)
end
nav.CanvasSize = UDim2.new(0, 0, 0, 22 + #navNames * 40 + 4)

-- Tarjeta: ancho escala 1 menos el hueco de la barra de scroll,
-- texto con ancho reservado para el boton (nada se corta).
local cardOrder = 0
local function card(page, heading, desc, height)
    cardOrder = cardOrder + 1
    local frame = mk("Frame", page, {
        LayoutOrder = cardOrder,
        Size = UDim2.new(1, -8, 0, height or 72),
        BackgroundColor3 = Color3.fromRGB(16, 16, 19),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    corner(frame, 12)
    local h = label(frame, heading, 14, true)
    h.Position = UDim2.new(0, 12, 0, 7)
    h.Size = UDim2.new(1, -100, 0, 20)
    local d = label(frame, desc, 11, false, Color3.fromRGB(185, 185, 185))
    d.Position = UDim2.new(0, 12, 0, 28)
    d.Size = UDim2.new(1, -100, 0, 38)
    d.TextWrapped = true
    d.TextTruncate = Enum.TextTruncate.None
    d.TextYAlignment = Enum.TextYAlignment.Top
    return frame
end

local function action(page, heading, desc, buttonText, fn)
    local frame = card(page, heading, desc)
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 76, 0, 32),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        Text = buttonText,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(0, 0, 0),
        TextTruncate = Enum.TextTruncate.AtEnd,
        BorderSizePixel = 0,
    })
    corner(btn, 9)
    btn.MouseButton1Click:Connect(function()
        local result = fn()
        if type(result) == "string" then setStatus(result) end
    end)
    return btn
end

-- ---------- Inicio ----------
local gameCard = card(pages.Inicio, "Fish for Secret Animals",
    "Pesca animales secretos, equipa los mejores y mejora tu corral.", 84)
local gamePhoto = mk("ImageLabel", gameCard, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0, 60, 0, 60),
    BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxthumb://type=GameIcon&id=10774303559&w=150&h=150",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(gamePhoto, 10)

local function cardDescription(frame)
    for _, child in ipairs(frame:GetChildren()) do
        if child:IsA("TextLabel") and child.Position.Y.Offset == 28 then
            return child
        end
    end
    return nil
end

local homeStatsDesc = cardDescription(card(pages.Inicio, "Tus stats", "..."))
task.spawn(function()
    while gui.Parent do
        if homeStatsDesc then
            homeStatsDesc.Text = leaderText({ "Cash", "Coins", "Money" })
        end
        task.wait(1)
    end
end)

action(pages.Inicio, "Diagnostico",
    "Copia remotes y pantallas reales para ajustar el script.",
    "COPIAR", diagnostic)

-- ---------- toggles ----------
local function toggleCard(page, heading, desc, key, loopFn)
    local frame = card(page, heading, desc)
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 76, 0, 32),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        Text = state[key] and "ON" or "OFF",
        TextSize = 11,
        TextColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
    })
    corner(btn, 9)
    local function paint()
        btn.Text = state[key] and "ON" or "OFF"
        btn.BackgroundColor3 = state[key]
            and Color3.fromRGB(255, 255, 255)
            or Color3.fromRGB(45, 45, 50)
        btn.TextColor3 = state[key]
            and Color3.fromRGB(0, 0, 0)
            or Color3.fromRGB(255, 255, 255)
    end
    paint()
    btn.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        paint()
        setStatus(heading .. ": " .. (state[key] and "ON" or "OFF"))
        if state[key] and loopFn then task.spawn(loopFn) end
    end)
    if state[key] and loopFn then task.spawn(loopFn) end
    return btn
end

-- ---------- Pesca ----------
toggleCard(pages.Pesca, "Auto pescar",
    "Te lleva al lugar de pesca y pesca solo, saltando la pantalla de captura.",
    "autoFish", function()
        teleportTo(FISH_POS)
        task.wait(1)
        while state.autoFish and gui.Parent do
            if not skipCatchScreens() then clickCenter() end
            task.wait(0.6)
        end
    end)

action(pages.Pesca, "Ir a pescar",
    "Teleport al lugar donde salen los mejores animales.",
    "IR", function()
        if teleportTo(FISH_POS) then return "Ya estas en el lugar de pesca" end
        return "No se pudo, espera a cargar"
    end)

action(pages.Pesca, "Regresar a mi base",
    "Vuelve a donde estabas cuando ejecutaste el script.",
    "IR", function()
        local _, _, root = characterParts()
        if root and spawnCFrame then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = spawnCFrame
            return "De regreso en tu base"
        end
        return "Primero ve a pescar bro"
    end)

-- ---------- Animales ----------
toggleCard(pages.Animales, "Equipar los mejores automatico",
    "Llena tu corral con tus animales mas fuertes, solo.",
    "autoEquip", function()
        while state.autoEquip and gui.Parent do
            callRemote("FillPen")
            task.wait(3)
        end
    end)

action(pages.Animales, "Equipar los mejores ahora",
    "Llena tu corral con los mejores una vez.",
    "EQUIPAR", function()
        if callRemote("FillPen") then return "Mejores equipados" end
        return "No se encontro el boton del juego"
    end)

-- ---------- Mejoras ----------
toggleCard(pages.Mejoras, "Mejorar corral y barra automatico",
    "Compra la siguiente mejora cuando te alcanza, solo.",
    "autoUpgrade", function()
        while state.autoUpgrade and gui.Parent do
            callRemote("BuyTier", "Pen")
            task.wait(0.4)
            callRemote("BuyTier", "Bar")
            task.wait(4)
        end
    end)

toggleCard(pages.Mejoras, "x2 Entrenamiento automatico",
    "Mantiene activo el doble entrenamiento, solo.",
    "autoX2", function()
        while state.autoX2 and gui.Parent do
            pcall(triggerX2)
            task.wait(2)
        end
    end)

-- ---------- Jugador ----------
local function applyMovement()
    local _, hum = characterParts()
    if not hum then return end
    hum.WalkSpeed = state.speedOn and state.speed or 16
    hum.JumpPower = state.jumpOn and state.jump or 50
end

local function stepperCard(heading, desc, key, onKey, minV, maxV, step)
    local frame = card(pages.Jugador, heading, desc)
    local valueLbl = label(frame, tostring(state[key]), 14, true)
    valueLbl.AnchorPoint = Vector2.new(1, 0.5)
    valueLbl.Position = UDim2.new(1, -10, 0.5, 0)
    valueLbl.Size = UDim2.new(0, 40, 0, 20)
    valueLbl.TextXAlignment = Enum.TextXAlignment.Center
    local function smallBtn(text, xOff, fn)
        local b = mk("TextButton", frame, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, xOff, 0.5, 0),
            Size = UDim2.new(0, 32, 0, 32),
            BackgroundColor3 = Color3.fromRGB(45, 45, 50),
            Font = Enum.Font.GothamBold,
            Text = text,
            TextSize = 14,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
        })
        corner(b, 9)
        b.MouseButton1Click:Connect(fn)
    end
    smallBtn("+", -52, function()
        state[key] = math.min(maxV, state[key] + step)
        valueLbl.Text = tostring(state[key])
        if state[onKey] then applyMovement() end
    end)
    smallBtn("-", -90, function()
        state[key] = math.max(minV, state[key] - step)
        valueLbl.Text = tostring(state[key])
        if state[onKey] then applyMovement() end
    end)
end

toggleCard(pages.Jugador, "Aplicar velocidad",
    "Corre mas rapido con el valor de abajo. El juego puede regresarla.",
    "speedOn", function()
        while state.speedOn and gui.Parent do
            applyMovement()
            task.wait(1)
        end
        applyMovement()
    end)
stepperCard("Valor de velocidad", "Normal del juego: 16.",
    "speed", "speedOn", 16, 200, 4)
toggleCard(pages.Jugador, "Aplicar salto",
    "Salta mas alto con el valor de abajo (normal: 50).",
    "jumpOn", function()
        while state.jumpOn and gui.Parent do
            applyMovement()
            task.wait(1)
        end
        applyMovement()
    end)
stepperCard("Valor de salto", "Normal del juego: 50.",
    "jump", "jumpOn", 50, 300, 10)

toggleCard(pages.Jugador, "Anti-AFK",
    "Que no te saque el juego mientras pescas solo.",
    "antiAfk", function()
        while state.antiAfk and gui.Parent do
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end)
            task.wait(60)
        end
    end)

showPage("Inicio")
setStatus("Borrador - sin anunciar")
print("[STAR BABY] Fish for Secret Animals cargado (borrador)")
