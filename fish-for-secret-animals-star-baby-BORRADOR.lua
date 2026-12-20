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
-- Diagnostico de Brandon (2026-12-19) confirmo remotes/GUIs:
-- Claim, Hatch, NestHatch, SellAll, AdminBanner, AutoAbuseNotify,
-- Advent, Xmas, XmasSleigh y pantallas Daily/Offline/Gifts/Eggs.
-- Como sus argumentos no estan verificados, reclamar/hatch se
-- hace solo con botones reales visibles del juego. Vender NUNCA
-- automatico ni a ciegas: solo manual con doble confirmacion y
-- despues de FillPen. Admin/XmasSleigh no se llaman a ciegas.
-- Mejoras automatico ON (como pidio Brandon en Huss: no pulsar
-- cada vez). Auto pescar arranca OFF porque teleporta y hace
-- perfect cast: para la barra arriba en lo verde (+21).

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
    autoClaim = true,
    autoHatch = false,
    adminAlert = true,
    autoEventClaim = true,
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


-- ---------- helpers seguros con botones reales ----------
local function isShown(inst)
    local cur = inst
    while cur and cur ~= playerGui do
        if cur:IsA("ScreenGui") and not cur.Enabled then return false end
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        cur = cur.Parent
    end
    return cur == playerGui
end

local function guiText(inst)
    local parts = {}
    if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
        if inst.Text and inst.Text ~= "" then parts[#parts + 1] = inst.Text end
    end
    return table.concat(parts, " ")
end

local function buttonHaystack(btn)
    local parts = { btn.Name or "" }
    local t = guiText(btn)
    if t ~= "" then parts[#parts + 1] = t end
    for _, desc in ipairs(btn:GetDescendants()) do
        local dt = guiText(desc)
        if dt ~= "" then parts[#parts + 1] = dt end
        parts[#parts + 1] = desc.Name or ""
    end
    return table.concat(parts, " "):lower()
end

local BAD_BUTTON_WORDS = { "robux", "buy", "comprar", "sell", "vender",
    "close", "cerrar", "insta", "instant", "skip", "saltar",
    "trade", "gift to", "regalar", "delete", "borrar" }

local function clickGuiButtons(guiNames, words, maxClicks)
    local clicked = 0
    for _, guiName in ipairs(guiNames) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if desc:IsA("GuiButton") and isShown(desc) then
                    local hay = buttonHaystack(desc)
                    local bad = false
                    for _, w in ipairs(BAD_BUTTON_WORDS) do
                        if hay:find(w, 1, true) then bad = true break end
                    end
                    if not bad then
                        for _, w in ipairs(words) do
                            if hay:find(w, 1, true) then
                                if fireButton(desc) then
                                    clicked = clicked + 1
                                    if clicked >= (maxClicks or 3) then
                                        return clicked
                                    end
                                    task.wait(0.25)
                                end
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    return clicked
end

local CLAIM_GUIS = { "DailyGui", "OfflineGui", "GroupRewardsGui",
    "GiftsGui", "PetIndexGui", "LeaveRewardGui" }
local CLAIM_WORDS = { "claim", "collect", "reclamar", "recoger" }

local function claimRewardsOnce()
    return clickGuiButtons(CLAIM_GUIS, CLAIM_WORDS, 4)
end

local HATCH_GUIS = { "HatchGui", "NestHatchGui", "EggsGui", "EggGui" }
local HATCH_WORDS = { "hatch", "eclosionar", "open egg", "abrir huevo" }

local function hatchOnce()
    return clickGuiButtons(HATCH_GUIS, HATCH_WORDS, 2)
end

local EVENT_GUIS = { "AdventGui", "XmasGui", "XmasWorldGui",
    "SnowBossGui", "PirateRaidGui", "FrozenGui",
    "GhostSeaGui", "ClashDrops" }
local EVENT_CLAIM_WORDS = { "claim", "collect", "reclamar", "recoger",
    "open", "abrir" }

local function claimEventOnce()
    -- PresentShopGui queda fuera: es tienda y no se toca.
    return clickGuiButtons(EVENT_GUIS, EVENT_CLAIM_WORDS, 3)
end

local function visibleGuiSummary(guiNames, fallback)
    local seen = {}
    local parts = {}
    for _, guiName in ipairs(guiNames) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if (desc:IsA("TextLabel") or desc:IsA("TextButton"))
                    and isShown(desc) then
                    local t = tostring(desc.Text or ""):gsub("%s+", " ")
                    if #t >= 3 and #t <= 90 and not seen[t] then
                        seen[t] = true
                        parts[#parts + 1] = t
                        if #parts >= 3 then
                            return table.concat(parts, " | ")
                        end
                    end
                end
            end
        end
    end
    return fallback
end

local function openGui(guiNames)
    for _, guiName in ipairs(guiNames) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj and guiObj:IsA("ScreenGui") then
            guiObj.Enabled = true
            return guiName
        end
    end
    return nil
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
    lines[#lines + 1] = "Botones visibles utiles:"
    local useful = { "DailyGui", "OfflineGui", "GiftsGui", "EggsGui",
        "HatchGui", "NestHatchGui", "SellGui", "SellListGui",
        "AdminBannerGui", "AutoAbuseNotify", "AdventGui", "XmasGui",
        "XmasWorldGui" }
    for _, guiName in ipairs(useful) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if desc:IsA("GuiButton") and isShown(desc) then
                    lines[#lines + 1] = "  " .. guiName .. " / "
                        .. desc.Name .. " / " .. guiText(desc)
                end
            end
        end
    end
    lines[#lines + 1] = "Objetos de cast (barra/marcador):"
    for _, guiName in ipairs({ "CastGui", "CastScreenOver",
        "CastScreenUnder" }) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            local shown = 0
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if desc:IsA("GuiObject") and isShown(desc) and shown < 40 then
                    local ok, pos, size = pcall(function()
                        return desc.AbsolutePosition, desc.AbsoluteSize
                    end)
                    if ok and pos and size and size.X > 2 and size.Y > 2 then
                        shown = shown + 1
                        local c = desc.BackgroundColor3
                        lines[#lines + 1] = string.format(
                            "  %s / %s %s pos=%d,%d size=%dx%d color=%.2f,%.2f,%.2f",
                            guiName, desc.ClassName, desc.Name,
                            pos.X, pos.Y, size.X, size.Y,
                            c and c.R or 0, c and c.G or 0, c and c.B or 0)
                    end
                end
            end
        end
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
local navNames = { "Inicio", "Pesca", "Animales", "Mejoras", "Admin", "Eventos", "Jugador" }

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


-- ---------- perfect cast: parar la barra arriba en lo verde ----------
-- La barra de TAP TO CAST es vertical: verde arriba (+21) y rojo
-- abajo, con un marcador blanco que se mueve. Se busca en las
-- pantallas reales de cast (CastGui/CastScreenOver/CastScreenUnder
-- del diagnostico) por tamano/posicion/color, sin inventar remotes.
local CAST_GUIS = { "CastGui", "CastScreenOver", "CastScreenUnder" }

local function castObjects()
    local out = {}
    for _, guiName in ipairs(CAST_GUIS) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if desc:IsA("GuiObject") and isShown(desc) then
                    local ok, pos, size = pcall(function()
                        return desc.AbsolutePosition, desc.AbsoluteSize
                    end)
                    if ok and pos and size and size.X > 2 and size.Y > 2 then
                        out[#out + 1] = { inst = desc, pos = pos, size = size }
                    end
                end
            end
        end
    end
    return out
end

-- Devuelve bar, marker, greenTop, greenBottom (en pixeles) o nil.
local function findCastBar()
    local objs = castObjects()
    local bar = nil
    for _, o in ipairs(objs) do
        if o.size.Y >= 160 and o.size.X >= 18 and o.size.X <= 140
            and o.size.Y > o.size.X * 2.5 then
            if not bar or o.size.Y > bar.size.Y then bar = o end
        end
    end
    if not bar then return nil end
    local barLeft, barRight = bar.pos.X, bar.pos.X + bar.size.X
    local barTop, barBottom = bar.pos.Y, bar.pos.Y + bar.size.Y
    -- Zona verde: segmento verdoso pegado arriba de la barra.
    local greenTop, greenBottom = barTop, barTop + bar.size.Y * 0.20
    local bestGreen = nil
    for _, o in ipairs(objs) do
        local c = o.inst.BackgroundColor3
        local overlapX = o.pos.X < barRight and (o.pos.X + o.size.X) > barLeft
        if overlapX and c and c.G > c.R + 0.15 and c.G > c.B + 0.05
            and o.size.Y >= 18 and o.pos.Y <= barTop + bar.size.Y * 0.12
            and (o.pos.Y + o.size.Y) < barBottom then
            if not bestGreen or o.pos.Y < bestGreen.pos.Y then
                bestGreen = o
            end
        end
    end
    if bestGreen then
        greenTop = math.max(barTop, bestGreen.pos.Y)
        greenBottom = math.min(barBottom, bestGreen.pos.Y + bestGreen.size.Y)
    end
    -- Marcador: franja ancha y bajita que cruza la barra.
    local marker, markerScore = nil, -1
    for _, o in ipairs(objs) do
        local centerY = o.pos.Y + o.size.Y * 0.5
        local overlapX = o.pos.X < barRight and (o.pos.X + o.size.X) > barLeft
        if o.inst ~= bar.inst and overlapX
            and o.size.X >= bar.size.X * 0.65
            and o.size.Y >= 3 and o.size.Y <= 42
            and centerY >= barTop - 6 and centerY <= barBottom + 6 then
            local score = o.size.X
            local name = o.inst.Name:lower()
            local c = o.inst.BackgroundColor3
            if name:find("marker", 1, true) or name:find("needle", 1, true)
                or name:find("cursor", 1, true) or name:find("line", 1, true)
                or name:find("indicator", 1, true)
                or name:find("arrow", 1, true) then
                score = score + 1000
            end
            if c and c.R > 0.85 and c.G > 0.85 and c.B > 0.85 then
                score = score + 500
            end
            if score > markerScore then marker, markerScore = o, score end
        end
    end
    if not marker then return nil end
    return bar, marker, greenTop, greenBottom
end

-- Espera a que el marcador entre a lo verde de arriba y toca una
-- sola vez. Devuelve true si toco en perfecto.
local function waitPerfectCast()
    local deadline = os.clock() + 8
    local prevCenter = nil
    while state.autoFish and gui.Parent and os.clock() < deadline do
        local bar, marker, greenTop, greenBottom = findCastBar()
        if not bar then
            -- La barra ya se fue (captura o se acabo el cast).
            return prevCenter ~= nil
        end
        local center = marker.pos.Y + marker.size.Y * 0.5
        -- Tocar apenas entra a lo verde; si viene subiendo rapido,
        -- adelantar medio frame para no pasarse de la zona.
        local trigger = greenBottom
        if prevCenter and prevCenter > center then
            trigger = greenBottom + (prevCenter - center) * 0.5
        end
        if center <= trigger and center >= greenTop - bar.size.Y * 0.06 then
            clickCenter()
            setStatus("Perfect cast bro, en lo verde")
            -- Esperar a que la barra desaparezca: un solo toque.
            local goneDeadline = os.clock() + 3
            while os.clock() < goneDeadline do
                if not findCastBar() then break end
                task.wait(0.1)
            end
            return true
        end
        prevCenter = center
        task.wait()
    end
    return false
end

-- ---------- Pesca ----------
toggleCard(pages.Pesca, "Auto pescar perfecto",
    "Pesca solo y para la barra arriba en lo verde para agarrar el mejor (+21).",
    "autoFish", function()
        teleportTo(FISH_POS)
        task.wait(1)
        while state.autoFish and gui.Parent do
            if skipCatchScreens() then
                task.wait(0.4)
            elseif findCastBar() then
                waitPerfectCast()
                task.wait(0.4)
            else
                clickCenter()
                task.wait(0.35)
                if findCastBar() then
                    waitPerfectCast()
                end
                task.wait(0.4)
            end
        end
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



toggleCard(pages.Animales, "Reclamar recompensas automatico",
    "Reclama diaria, offline, grupo, regalos e index solo si el boton real esta visible.",
    "autoClaim", function()
        while state.autoClaim and gui.Parent do
            pcall(claimRewardsOnce)
            task.wait(10)
        end
    end)

action(pages.Animales, "Reclamar recompensas ahora",
    "Busca botones Claim visibles. No compra ni vende nada.",
    "RECLAMAR", function()
        local n = claimRewardsOnce()
        if n > 0 then return "Reclame " .. n .. " recompensa(s)" end
        return "No hay recompensas visibles ahorita"
    end)

toggleCard(pages.Animales, "Hatch huevos automatico",
    "Solo aprieta Hatch visible en huevos/nido. No usa Insta ni Robux. Arranca OFF.",
    "autoHatch", function()
        while state.autoHatch and gui.Parent do
            pcall(hatchOnce)
            task.wait(5)
        end
    end)

action(pages.Animales, "Abrir huevos / nido",
    "Abre la pantalla de huevos para revisar antes de hatch.",
    "ABRIR", function()
        local opened = openGui({ "EggsGui", "EggGui", "NestHatchGui", "HatchGui" })
        if opened then return "Abri " .. opened end
        return "No encontre la pantalla de huevos"
    end)

action(pages.Animales, "Abrir venta segura",
    "Abre la venta del juego para que revises tu. No vende solo.",
    "ABRIR", function()
        local opened = openGui({ "SellListGui", "SellGui" })
        if opened then return "Revisa bien antes de vender bro" end
        return "No encontre la pantalla de venta"
    end)

local sellArmedUntil = 0
action(pages.Animales, "Vender extras (doble toque)",
    "Primero equipa tus mejores. Toca una vez para confirmar y otra para vender extras.",
    "VENDER", function()
        local now = os.clock()
        if now > sellArmedUntil then
            callRemote("FillPen")
            sellArmedUntil = now + 6
            return "Seguro bro? Toca VENDER otra vez en 6 segundos"
        end
        sellArmedUntil = 0
        callRemote("FillPen")
        task.wait(0.3)
        if callRemote("SellAll") then
            return "Extras vendidos, mejores equipados antes"
        end
        return "No se pudo vender, revisa la pantalla de venta"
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


-- ---------- Admin ----------
local adminDesc = cardDescription(card(pages.Admin, "Admin ahora", "..."))
task.spawn(function()
    local lastText = ""
    while gui.Parent do
        local text = visibleGuiSummary(
            { "AdminBannerGui", "AutoAbuseNotify" },
            "Ningun admin visible ahorita")
        if adminDesc then adminDesc.Text = text end
        if state.adminAlert and text ~= lastText
            and text ~= "Ningun admin visible ahorita" then
            setStatus("Admin: " .. text)
            pcall(function()
                game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = "STAR BABY",
                    Text = text,
                    Duration = 5,
                })
            end)
        end
        lastText = text
        task.wait(2)
    end
end)

toggleCard(pages.Admin, "Avisarme cuando haya admin",
    "Te avisa si aparece el letrero de admin/auto abuse del juego.",
    "adminAlert", nil)

action(pages.Admin, "Reclamar recompensa de admin",
    "Solo aprieta Claim visible en el letrero de admin. No llama el remote Admin.",
    "RECLAMAR", function()
        local n = clickGuiButtons(
            { "AdminBannerGui", "AutoAbuseNotify" }, CLAIM_WORDS, 2)
        if n > 0 then return "Reclame la recompensa de admin" end
        return "No hay recompensa de admin visible"
    end)

action(pages.Admin, "Ver letrero de admin",
    "Abre el aviso de admin si el juego ya lo tiene cargado.",
    "VER", function()
        local opened = openGui({ "AdminBannerGui", "AutoAbuseNotify" })
        if opened then return "Abri " .. opened end
        return "No hay letrero de admin ahorita"
    end)

-- ---------- Eventos ----------
local eventDesc = cardDescription(card(pages.Eventos, "Evento ahora", "..."))
task.spawn(function()
    while gui.Parent do
        if eventDesc then
            eventDesc.Text = visibleGuiSummary(EVENT_GUIS,
                "Ningun evento visible ahorita")
        end
        task.wait(3)
    end
end)

toggleCard(pages.Eventos, "Reclamar evento automatico",
    "Advent/Navidad y eventos: solo Claim/Open visible, nunca comprar con Robux.",
    "autoEventClaim", function()
        while state.autoEventClaim and gui.Parent do
            pcall(claimEventOnce)
            task.wait(10)
        end
    end)

action(pages.Eventos, "Reclamar evento ahora",
    "Busca Claim/Open visible del evento. No compra regalos.",
    "RECLAMAR", function()
        local n = claimEventOnce()
        if n > 0 then return "Reclame " .. n .. " del evento" end
        return "No hay nada del evento para reclamar"
    end)

action(pages.Eventos, "Abrir evento / Navidad",
    "Abre Advent o Navidad si el juego ya lo tiene cargado.",
    "ABRIR", function()
        local opened = openGui({ "AdventGui", "XmasGui", "XmasWorldGui" })
        if opened then return "Abri " .. opened end
        return "No encontre pantalla de evento"
    end)

action(pages.Eventos, "Trineo de Navidad",
    "Abre Navidad para revisar el trineo. No lo llama a ciegas para no gastar nada.",
    "ABRIR", function()
        local opened = openGui({ "XmasGui", "XmasWorldGui" })
        if opened then return "Revisa el trineo ahi bro" end
        return "No esta cargado el evento de Navidad"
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
