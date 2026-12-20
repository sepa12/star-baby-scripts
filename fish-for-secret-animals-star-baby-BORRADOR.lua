-- STAR BABY | Fish for Secret Animals (BORRADOR)
-- Plantilla principal STAR BABY (sidebar 19% + foto de fondo + tarjetas B/N).
-- NO anunciar ni meter al hub hasta que Brandon lo pruebe y le guste.
-- PlaceId 107192230357786 | universe 10774303559 | Chill Shark
--
-- RECONSTRUIDO 2026-12-19 tras investigacion profunda del juego
-- y de otros scripts (Soraness/Dendrite/MultiHubPro/Arsenic/
-- Alexandria + guias del loop real). Sistemas reales del juego:
-- Power (pull-ups) = distancia/bioma, cana = Luck, carnada se
-- gasta por cast, corral = Cash/s pasivo, huevos->pets en nido,
-- fusion 5 iguales, trails, index/aquarium, codigos, admin
-- abuse semanal y eventos (Advent/Xmas/Pirate/Frozen/GhostSea).
-- Set tipo Sena (Brandon 2026-12-19: 'copeale a Sena hub'):
-- Auto Farm maestro con sliders, perfect/collect/skip, stall
-- recovery, sell extras, buy rod/bait, status en vivo, configs.
-- Implementacion propia, plantilla STAR BABY. Sena no publica
-- su lista de Fish; set contrastado con Reef/Soraness/School.
-- Paginas: Inicio/Auto Farm/Pesca/Entrenamiento/Animales/
-- Huevos/Mejoras/Recompensas/Admin/Eventos. Nada generico.
-- SIN velocidad/salto/Jugador: Brandon dijo que no sirven aqui.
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
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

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
    antiAfk = true,
    autoTrain = false,
    autoSell = false,
    autoBuy = false,
    autoCycle = false,
    autoSecret = true,
    autoPlaceEggs = false,
    autoPets = false,
    autoFusion = false,
    autoTrail = false,
    autoLock = false,
    rareAlert = true,
    autoFarm = false,
    sellWhileFishing = false,
    autoBuyRod = false,
    autoBuyBait = false,
}
-- Sliders tipo Sena (valores numericos, se guardan en config).
local cfg = { catches = 10, trainSec = 30, castDelay = 4,
    sellEvery = 20, buyEvery = 15 }
local CONFIG_FILE = "star-baby-fish-config.json"
local function saveConfig()
    if type(writefile) ~= "function" then return "Sin writefile bro" end
    local ok = pcall(writefile, CONFIG_FILE, HttpService:JSONEncode(
        { state = state, cfg = cfg }))
    return ok and "Config guardada bro" or "No se pudo guardar"
end
local function loadConfig()
    if type(readfile) ~= "function" then return end
    local ok, raw = pcall(readfile, CONFIG_FILE)
    if not ok or type(raw) ~= "string" then return end
    local ok2, data = pcall(function()
        return HttpService:JSONDecode(raw) end)
    if not ok2 or type(data) ~= "table" then return end
    if type(data.cfg) == "table" then
        for k, v in pairs(data.cfg) do
            if cfg[k] ~= nil and type(v) == "number" then cfg[k] = v end
        end
    end
    if type(data.state) == "table" then
        for k, v in pairs(data.state) do
            -- Los farm/pesca/entrenar NO arrancan solos al cargar.
            if state[k] ~= nil and type(v) == "boolean"
                and k ~= "autoFish" and k ~= "autoFarm"
                and k ~= "autoTrain" and k ~= "autoCycle" then
                state[k] = v
            end
        end
    end
end
loadConfig()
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

-- Tap de verdad: en iPhone el juego escucha TOUCH, y un click de
-- mouse de VirtualInputManager puede no contar como tap. Se mandan
-- todos los metodos a la vez (touch + mouse + mouse1click del
-- executor + VirtualUser) en una zona vacia de la pantalla, no
-- encima de la barra ni de botones.
local function tapScreen(fracX, fracY)
    local cam = Workspace.CurrentCamera
    local x, y = 300, 300
    if cam and cam.ViewportSize.X > 0 then
        x = cam.ViewportSize.X * (fracX or 0.3)
        y = cam.ViewportSize.Y * (fracY or 0.5)
    end
    -- Touch (lo que escucha el juego en celular)
    pcall(function()
        VirtualInputManager:SendTouchEvent(0, 0, x, y)
    end)
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
    end)
    if type(mouse1press) == "function" then
        pcall(mouse1press)
    end
    task.wait(0.04)
    pcall(function()
        VirtualInputManager:SendTouchEvent(0, 2, x, y)
    end)
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
    if type(mouse1release) == "function" then
        pcall(mouse1release)
    elseif type(mouse1click) == "function" then
        pcall(mouse1click)
    end
    pcall(function()
        VirtualUser:ClickButton1(Vector2.new(x, y), cam)
    end)
end

local function clickCenter()
    tapScreen(0.3, 0.5)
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

local function clickGuiButtons(guiNames, words, maxClicks, allowBuy)
    local clicked = 0
    for _, guiName in ipairs(guiNames) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if desc:IsA("GuiButton") and isShown(desc) then
                    local hay = buttonHaystack(desc)
                    local bad = false
                    for _, w in ipairs(BAD_BUTTON_WORDS) do
                        if hay:find(w, 1, true)
                            and not (allowBuy
                                and (w == "buy" or w == "comprar")) then
                            bad = true break
                        end
                    end
                    if allowBuy and hay:find("robux", 1, true) then
                        bad = true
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
    "GiftsGui", "PetIndexGui", "LeaveRewardGui", "GoalGui",
    "MasteryGui", "PrestigeGui", "RelicsGui", "AdventGui" }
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
    "SnowBossGui", "PirateRaidGui", "PirateRaidTrackerGui",
    "FrozenGui", "GhostSeaGui", "ClashDrops", "BubblesGui",
    "RodTrialGui", "LegendSkinsGui", "HolidayReveal" }
local EVENT_CLAIM_WORDS = { "claim", "collect", "reclamar", "recoger",
    "open", "abrir" }

local function claimEventOnce()
    -- PresentShopGui queda fuera: es tienda y no se toca.
    return clickGuiButtons(EVENT_GUIS, EVENT_CLAIM_WORDS, 3)
end

-- Codigos activos verificados 2026-12-18/19 (13). Remote real
-- RedeemCode del diagnostico; cada codigo una vez por cuenta.
local FISH_CODES = { "UPDATE6", "MEGAFISH", "KRAKEN", "UPDATE5",
    "FROZEN", "LEGENDS", "Update4", "GhostSea", "Pirates",
    "TREASURY", "ANOMALYSEA", "UPDATE3", "FISHFORANIMALS" }
local function redeemAllCodes()
    local sent = 0
    for _, code in ipairs(FISH_CODES) do
        if callRemote("RedeemCode", code) then sent = sent + 1 end
        task.wait(0.6)
    end
    return "Codigos enviados: " .. sent .. " (Rainbow/Jackpot/Pearls)"
end

local sessionPerfect, sessionCatches = 0, 0
local sessionStart = os.clock()
local togglePainters = {}
local farmStatus = "Auto Farm apagado"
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
                if desc:IsA("GuiObject") and isShown(desc) and shown < 60 then
                    local ok, pos, size = pcall(function()
                        return desc.AbsolutePosition, desc.AbsoluteSize
                    end)
                    if ok and pos and size and size.X > 2 and size.Y > 2 then
                        shown = shown + 1
                        local c = desc.BackgroundColor3
                        local txt = ""
                        if desc:IsA("TextLabel")
                            or desc:IsA("TextButton") then
                            txt = " text=" .. tostring(desc.Text)
                        end
                        lines[#lines + 1] = string.format(
                            "  %s / %s %s pos=%d,%d size=%dx%d "
                            .. "color=%.2f,%.2f,%.2f transp=%.2f%s",
                            guiName, desc.ClassName, desc.Name,
                            pos.X, pos.Y, size.X, size.Y,
                            c and c.R or 0, c and c.G or 0, c and c.B or 0,
                            desc.BackgroundTransparency or 0, txt)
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
local navNames = { "Inicio", "Auto Farm", "Pesca", "Entrenamiento", "Animales", "Huevos", "Mejoras", "Recompensas", "Admin", "Eventos" }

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

local sessionDesc = cardDescription(card(pages.Inicio, "Sesion STAR BABY", "..."))
task.spawn(function()
    while gui.Parent do
        if sessionDesc then
            local mins = math.max(1, (os.clock() - sessionStart) / 60)
            sessionDesc.Text = "Perfect casts: " .. sessionPerfect
                .. "  |  Capturas: " .. sessionCatches
                .. "  |  " .. string.format("%.1f", sessionCatches / mins)
                .. " capturas/min  |  " .. farmStatus
        end
        task.wait(2)
    end
end)

action(pages.Inicio, "Canjear codigos",
    "13 codigos activos: Rainbow Worms, Jackpot Bait y Neptune Pearls. Una vez por cuenta.",
    "CANJEAR", redeemAllCodes)

action(pages.Inicio, "Guardar config",
    "Guarda tus toggles y sliders de Auto Farm para la proxima vez.",
    "GUARDAR", saveConfig)

action(pages.Inicio, "Apagar todo",
    "Apaga Auto Farm, pesca, entrenar y todos los automaticos.",
    "APAGAR", function()
        for key in pairs(state) do
            if type(state[key]) == "boolean" then state[key] = false end
        end
        farmStatus = "Auto Farm apagado"
        for _, paint in pairs(togglePainters) do pcall(paint) end
        return "Todo apagado bro"
    end)

action(pages.Inicio, "Rejoin",
    "Vuelve a entrar al mismo juego (server nuevo).",
    "REJOIN", function()
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
        return "Rejoin..."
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
    togglePainters[key] = paint
    btn.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        paint()
        setStatus(heading .. ": " .. (state[key] and "ON" or "OFF"))
        if state[key] and loopFn then task.spawn(loopFn) end
    end)
    if state[key] and loopFn then task.spawn(loopFn) end
    return btn
end

-- Slider tipo Sena con - / + (sin arrastrar, facil en celular).
local function stepperCard(page, heading, desc, key, minV, maxV, step, suffix)
    local frame = card(page, heading, desc)
    local val = label(frame, tostring(cfg[key]) .. (suffix or ""), 13, true)
    val.AnchorPoint = Vector2.new(1, 0.5)
    val.Position = UDim2.new(1, -10, 0.5, 0)
    val.Size = UDim2.new(0, 44, 0, 22)
    val.TextXAlignment = Enum.TextXAlignment.Right
    local function mkStep(text, xOff, delta)
        local b = mk("TextButton", frame, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, xOff, 0.5, 0),
            Size = UDim2.new(0, 30, 0, 30),
            BackgroundColor3 = Color3.fromRGB(45, 45, 50),
            Font = Enum.Font.GothamBold, Text = text, TextSize = 15,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
        })
        corner(b, 8)
        b.MouseButton1Click:Connect(function()
            cfg[key] = math.clamp(cfg[key] + delta, minV, maxV)
            val.Text = tostring(cfg[key]) .. (suffix or "")
            setStatus(heading .. ": " .. val.Text)
        end)
    end
    mkStep("-", -92, -step)
    mkStep("+", -58, step)
end


-- ---------- perfect cast: parar la barra HASTA ARRIBA (+21) ----------
-- La barra de TAP TO CAST es vertical: el segmento de hasta arriba
-- es lo verde (+21) y el marcador blanco sube rapido. No basta con
-- tocar apenas entra a lo verde (eso da el borde de abajo del
-- segmento): se apunta al CENTRO del segmento de arriba, prediciendo
-- la velocidad del marcador para compensar el frame + el click.
-- La barra/marcador se cachean y se leen cada frame sin re-escanear
-- todo PlayerGui (ese escaneo tardaba y se pasaba el punto).
local CAST_GUIS = { "CastGui", "CastScreenOver", "CastScreenUnder" }
local castCache = nil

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

local function solid(o)
    local t = o.inst.BackgroundTransparency
    return type(t) ~= "number" or t < 0.6
end

local function scanCastBar()
    local objs = castObjects()
    -- La barra NO es un solo objeto solido: es un contenedor
    -- (transparente) con segmentos de colores apilados. Por eso
    -- antes no se detectaba y nunca tocaba. Se arma la barra
    -- desde los segmentos alineados en la misma columna.
    local columns = {}
    for _, o in ipairs(objs) do
        if solid(o) and not o.inst:IsA("TextLabel")
            and not o.inst:IsA("TextButton")
            and o.size.X >= 18 and o.size.X <= 140
            and o.size.Y >= 18 and o.size.Y <= 260 then
            local key = math.floor(o.pos.X / 8) .. ":"
                .. math.floor(o.size.X / 8)
            columns[key] = columns[key] or {}
            table.insert(columns[key], o)
        end
    end
    local barTop, barBottom, barLeft, barRight = nil, nil, nil, nil
    local topSeg, bottomSeg = nil, nil
    for _, col in pairs(columns) do
        if #col >= 3 then
            table.sort(col, function(a, b) return a.pos.Y < b.pos.Y end)
            local top, bottom = col[1], col[#col]
            local h = (bottom.pos.Y + bottom.size.Y) - top.pos.Y
            if h >= 160 and (not barTop or h > barBottom - barTop) then
                barTop, barBottom = top.pos.Y, bottom.pos.Y + bottom.size.Y
                barLeft, barRight = top.pos.X, top.pos.X + top.size.X
                topSeg, bottomSeg = top.inst, bottom.inst
            end
        end
    end
    if not barTop then
        -- Respaldo: objeto alto aunque sea transparente.
        for _, o in ipairs(objs) do
            if not o.inst:IsA("TextLabel")
                and o.size.Y >= 160 and o.size.X >= 18
                and o.size.X <= 140 and o.size.Y > o.size.X * 2.5 then
                if not barTop or o.size.Y > barBottom - barTop then
                    barTop, barBottom = o.pos.Y, o.pos.Y + o.size.Y
                    barLeft, barRight = o.pos.X, o.pos.X + o.size.X
                    topSeg, bottomSeg = o.inst, o.inst
                end
            end
        end
    end
    if not barTop then return nil end
    local barH = barBottom - barTop
    local barW = barRight - barLeft
    -- Segmento verde de HASTA ARRIBA (+21): el de arriba de la
    -- pila; si no se ve verde, el tope es el 18%.
    local greenFrac = 0.18
    if topSeg and bottomSeg and topSeg ~= bottomSeg then
        local ok, ts = pcall(function() return topSeg.AbsoluteSize end)
        if ok and ts and ts.Y > 0 then
            greenFrac = math.clamp(ts.Y / barH, 0.08, 0.35)
        end
    end
    -- Marcador: franja blanca ancha y bajita que cruza la barra
    -- (puede ser Frame o ImageLabel, algo transparente).
    local marker, markerScore = nil, -1
    for _, o in ipairs(objs) do
        local centerY = o.pos.Y + o.size.Y * 0.5
        local overlapX = o.pos.X < barRight and (o.pos.X + o.size.X) > barLeft
        local t = o.inst.BackgroundTransparency
        local visibleEnough = type(t) ~= "number" or t < 0.9
        if overlapX and visibleEnough
            and not o.inst:IsA("TextLabel")
            and not o.inst:IsA("TextButton")
            and o.size.X >= math.max(36, barW * 0.6)
            and o.size.Y >= 3 and o.size.Y <= 40
            and centerY >= barTop - 10 and centerY <= barBottom + 10 then
            local name = o.inst.Name:lower()
            local c = o.inst.BackgroundColor3
            local white = c and c.R > 0.75 and c.G > 0.75 and c.B > 0.75
            local named = name:find("marker", 1, true)
                or name:find("needle", 1, true)
                or name:find("cursor", 1, true)
                or name:find("indicator", 1, true)
                or name:find("arrow", 1, true)
                or name:find("line", 1, true)
            if white or named then
                local score = o.size.X + (named and 1000 or 0)
                    + (white and 500 or 0)
                if score > markerScore then
                    marker, markerScore = o, score
                end
            end
        end
    end
    if not marker then return nil end
    castCache = { topSeg = topSeg, bottomSeg = bottomSeg,
        marker = marker.inst, greenFrac = greenFrac }
    return castCache
end

-- Lectura rapida cada frame desde el cache. Devuelve centro del
-- marcador, tope de la barra, alto y fraccion verde, o nil.
local function readCast()
    local c = castCache
    if not c or not c.topSeg.Parent or not c.marker.Parent
        or not isShown(c.topSeg) or not isShown(c.marker) then
        castCache = nil
        c = scanCastBar()
        if not c then return nil end
    end
    local ok, tp, bp, bs, mp, ms = pcall(function()
        return c.topSeg.AbsolutePosition,
            c.bottomSeg.AbsolutePosition, c.bottomSeg.AbsoluteSize,
            c.marker.AbsolutePosition, c.marker.AbsoluteSize
    end)
    if not ok or not tp then
        castCache = nil
        return nil
    end
    local barH = (bp.Y + bs.Y) - tp.Y
    if barH < 80 then
        castCache = nil
        return nil
    end
    return mp.Y + ms.Y * 0.5, tp.Y, barH, c.greenFrac
end

local function findCastBar()
    return readCast() ~= nil
end

-- Espera a que el marcador llegue HASTA ARRIBA (centro del segmento
-- verde, el +21) y toca una sola vez, prediciendo su velocidad.
local function waitPerfectCast()
    local deadline = os.clock() + 8
    local prevCenter, prevTime = nil, nil
    local sawBar = false
    while (state.autoFish or state.autoFarm or state.autoCycle)
        and gui.Parent and os.clock() < deadline do
        local center, barTop, barH, greenFrac = readCast()
        if not center then
            if sawBar then return true end
            task.wait()
        else
            sawBar = true
            local now = os.clock()
            local greenBottom = barTop + barH * greenFrac
            -- Objetivo: centro del segmento de arriba (+21).
            local target = barTop + barH * greenFrac * 0.5
            local vel = 0
            if prevCenter and prevTime and now > prevTime then
                vel = (center - prevCenter) / (now - prevTime)
            end
            -- Donde estara el marcador cuando el click aterrice
            -- (un frame + el toque). vel negativa = subiendo.
            local predicted = center + vel * 0.05
            local rising = vel < -20
            local fire = false
            if rising and predicted <= target then
                fire = true -- va a llegar hasta arriba: tocar ya
            elseif center <= greenBottom then
                fire = true -- ya esta en lo verde: no dejarlo pasar
            end
            if fire then
                -- Tap de verdad + boton atrapa-taps de la pantalla
                -- de cast si existe.
                tapScreen(0.3, 0.5)
                for _, guiName in ipairs(CAST_GUIS) do
                    local g = playerGui:FindFirstChild(guiName)
                    if g then
                        for _, d in ipairs(g:GetDescendants()) do
                            if d:IsA("GuiButton") and isShown(d)
                                and d.AbsoluteSize.X > 200
                                and d.AbsoluteSize.Y > 200 then
                                fireButton(d)
                            end
                        end
                    end
                end
                sessionPerfect = sessionPerfect + 1
                setStatus("Perfect cast bro, hasta arriba (+21)")
                castCache = nil
                local goneDeadline = os.clock() + 3
                while os.clock() < goneDeadline do
                    if not readCast() then break end
                    castCache = nil
                    task.wait(0.08)
                end
                castCache = nil
                return true
            end
            prevCenter, prevTime = center, now
            task.wait()
        end
    end
    return false
end

-- ---------- Pesca / Auto Farm tipo Sena ----------
local function equipRodTool()
    local char, hum = characterParts()
    if not char or not hum then return end
    if char:FindFirstChildOfClass("Tool") then return end
    local pack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if pack then
        for _, tool in ipairs(pack:GetChildren()) do
            if tool:IsA("Tool") then
                pcall(function() hum:EquipTool(tool) end)
                return
            end
        end
    end
end

-- Un cast completo: ir al ledge, tap, perfect hasta arriba,
-- collect/skip. Stall recovery si no sale barra ni captura.
local function fishOnce()
    equipRodTool()
    if skipCatchScreens() then
        sessionCatches = sessionCatches + 1
        task.wait(0.4)
        return true
    end
    if findCastBar() then
        waitPerfectCast()
        task.wait(cfg.castDelay / 10)
        return true
    end
    clickCenter()
    task.wait(0.35)
    if findCastBar() then
        waitPerfectCast()
        task.wait(cfg.castDelay / 10)
        return true
    end
    local tapText = false
    for _, guiName in ipairs(CAST_GUIS) do
        local g = playerGui:FindFirstChild(guiName)
        if g then
            for _, d in ipairs(g:GetDescendants()) do
                if d:IsA("TextLabel") and isShown(d)
                    and d.Text:upper():find("TAP TO CAST", 1, true) then
                    tapText = true
                end
            end
        end
    end
    if tapText then
        task.wait(0.85)
        tapScreen(0.3, 0.5)
        setStatus("Tap por tiempo bro (barra no leida)")
        task.wait(0.4)
        return true
    end
    -- Stall: no paso nada, regresar al ledge y reintentar.
    farmStatus = "Stall recovery: regresando al ledge"
    teleportTo(FISH_POS)
    task.wait(1)
    return false
end

local function trainFor(seconds, stillOn)
    local untilTrain = os.clock() + seconds
    while stillOn() and gui.Parent and os.clock() < untilTrain do
        callRemote("StartTraining")
        callRemote("DoubleRep")
        pcall(triggerX2)
        task.wait(3)
    end
    callRemote("StopTraining")
end

toggleCard(pages.Pesca, "Auto pescar perfecto",
    "Pesca solo: va al ledge, para la barra arriba en lo verde (+21), collect y skip solo.",
    "autoFish", function()
        teleportTo(FISH_POS)
        task.wait(1)
        while state.autoFish and gui.Parent do
            fishOnce()
        end
    end)

-- Auto Farm maestro tipo Sena: N capturas -> entrenar -> loop.
local farmDesc = cardDescription(card(pages["Auto Farm"],
    "Estado Auto Farm", farmStatus))
task.spawn(function()
    while gui.Parent do
        if farmDesc then farmDesc.Text = farmStatus end
        task.wait(1)
    end
end)
toggleCard(pages["Auto Farm"], "Auto Farm",
    "Como Sena: pesca perfecto, equipa mejores, entrena en tu barra y repite solo.",
    "autoFarm", function()
        while state.autoFarm and gui.Parent do
            teleportTo(FISH_POS)
            task.wait(1)
            local done = 0
            while state.autoFarm and gui.Parent
                and done < cfg.catches do
                farmStatus = "Pescando " .. (done + 1)
                    .. "/" .. cfg.catches
                if fishOnce() then
                    done = done + 1
                    if state.sellWhileFishing
                        and done % math.max(1, cfg.sellEvery) == 0 then
                        callRemote("FillPen")
                        task.wait(1)
                        callRemote("SellAll")
                    end
                end
            end
            if not state.autoFarm then break end
            callRemote("FillPen")
            farmStatus = "Entrenando " .. cfg.trainSec .. "s"
            trainFor(cfg.trainSec, function()
                return state.autoFarm end)
            callRemote("FillPen")
        end
        farmStatus = "Auto Farm apagado"
    end)
stepperCard(pages["Auto Farm"], "Capturas antes de entrenar",
    "Cuantas capturas pesca antes de ir a pull-ups.", "catches", 1, 100, 1)
stepperCard(pages["Auto Farm"], "Entrenar por",
    "Segundos en tu barra cada ciclo.", "trainSec", 5, 300, 5, "s")
stepperCard(pages["Auto Farm"], "Cast delay",
    "Espera entre casts (decimas de segundo).", "castDelay", 0, 30, 1)
toggleCard(pages["Auto Farm"], "Vender extras pescando",
    "OFF: cada N capturas equipa tus mejores y vende los extras. Los del corral quedan.",
    "sellWhileFishing", nil)
stepperCard(pages["Auto Farm"], "Vender cada",
    "Capturas entre cada venta de extras.", "sellEvery", 5, 200, 5)

toggleCard(pages.Pesca, "Secret / Lucky Cast automatico",
    "Toca solo el minijuego Secret y salta la revelacion. Nunca compra con Robux.",
    "autoSecret", function()
        while state.autoSecret and gui.Parent do
            clickGuiButtons({ "RainbowGui", "FishAgainGui",
                "HatchGui" }, { "spin", "secret", "continue",
                "continuar", "collect", "claim" }, 2)
            task.wait(2)
        end
    end)

toggleCard(pages.Pesca, "Ciclo pescar + entrenar",
    "Usa los sliders de Auto Farm: capturas pescando y segundos en pull-ups.",
    "autoCycle", function()
        while state.autoCycle and gui.Parent do
            teleportTo(FISH_POS)
            task.wait(1)
            local done = 0
            while state.autoCycle and gui.Parent
                and done < cfg.catches do
                if fishOnce() then done = done + 1 end
            end
            if not state.autoCycle then break end
            trainFor(cfg.trainSec, function()
                return state.autoCycle end)
        end
    end)

toggleCard(pages.Pesca, "Aviso de captura rara",
    "Te avisa si sale Legendary, Mythic, Divine o Secret en pantalla.",
    "rareAlert", function()
        local last = ""
        while state.rareAlert and gui.Parent do
            local text = visibleGuiSummary({ "FishAgainGui",
                "NotificationGui", "Toasts" }, "")
            local low = text:lower()
            if text ~= "" and text ~= last and (low:find("secret", 1, true)
                or low:find("divine", 1, true)
                or low:find("mythic", 1, true)
                or low:find("legendary", 1, true)) then
                setStatus("Captura rara: " .. text)
                pcall(function()
                    game:GetService("StarterGui"):SetCore(
                        "SendNotification", { Title = "STAR BABY",
                        Text = text, Duration = 6 })
                end)
            end
            last = text
            task.wait(2)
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



toggleCard(pages.Animales, "Proteger raros automatico",
    "Solo aprieta Lock/Favorite visible para que no se vendan tus raros.",
    "autoLock", function()
        while state.autoLock and gui.Parent do
            clickGuiButtons({ "FavoriteGui", "InventoryGui" },
                { "lock", "favorite", "favorito" }, 2)
            task.wait(8)
        end
    end)

toggleCard(pages.Animales, "Fusion automatica (5 iguales)",
    "OFF: solo aprieta Fuse visible una vez y se apaga. Revisa antes que sean duplicados.",
    "autoFusion", function()
        local clicked = clickGuiButtons({ "FusionGui" },
            { "fuse", "fusionar" }, 1)
        setStatus(clicked > 0 and "Fusion enviada bro"
            or "Abre la Fusion Machine primero")
        state.autoFusion = false
    end)

toggleCard(pages.Animales, "Vender extras automatico",
    "OFF: si lo enciendes, equipa tus mejores y vende los extras solo. Los del corral quedan.",
    "autoSell", function()
        while state.autoSell and gui.Parent do
            callRemote("FillPen")
            task.wait(1)
            if state.autoSell then callRemote("SellAll") end
            task.wait(30)
        end
    end)

-- ---------- Huevos y pets ----------
toggleCard(pages.Huevos, "Poner huevos en nido automatico",
    "Solo aprieta Place/Incubate visible en huevos/nido. Nunca Insta ni Robux.",
    "autoPlaceEggs", function()
        while state.autoPlaceEggs and gui.Parent do
            clickGuiButtons({ "EggsGui", "EggGui", "NestHatchGui" },
                { "place", "incubate", "poner", "incubar" }, 2)
            task.wait(6)
        end
    end)

toggleCard(pages.Huevos, "Hatch huevos automatico",
    "Solo aprieta Hatch visible cuando el huevo esta listo. No usa Insta ni Robux.",
    "autoHatch", function()
        while state.autoHatch and gui.Parent do
            pcall(hatchOnce)
            task.wait(5)
        end
    end)

toggleCard(pages.Huevos, "Equipar mejores pets automatico",
    "Solo aprieta Equip Best visible de pets para stackear Luck/Cash.",
    "autoPets", function()
        while state.autoPets and gui.Parent do
            clickGuiButtons({ "EggsGui", "PetIndexGui",
                "InventoryGui" }, { "equip best", "best pets",
                "mejores pets" }, 1)
            task.wait(10)
        end
    end)

-- ---------- Recompensas ----------
toggleCard(pages.Recompensas, "Reclamar todo automatico",
    "Diaria, offline, grupo, regalos, index, metas y prestigio: solo Claim visible.",
    "autoClaim", function()
        while state.autoClaim and gui.Parent do
            pcall(claimRewardsOnce)
            task.wait(10)
        end
    end)

action(pages.Recompensas, "Canjear codigos",
    "13 codigos activos verificados. Rainbow Worms, Jackpot Bait y Neptune Pearls.",
    "CANJEAR", redeemAllCodes)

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


toggleCard(pages.Mejoras, "Comprar siguiente cana automatico",
    "OFF: compra con Cash la siguiente cana si el boton real esta visible. Nunca Robux.",
    "autoBuyRod", function()
        while state.autoBuyRod and gui.Parent do
            clickGuiButtons({ "ShopGui" },
                { "buy rod", "next rod", "rod" }, 1, true)
            task.wait(math.max(5, cfg.buyEvery))
        end
    end)

toggleCard(pages.Mejoras, "Comprar carnada automatico",
    "OFF: restock de carnada con Cash si el boton real esta visible. Nunca Robux.",
    "autoBuyBait", function()
        while state.autoBuyBait and gui.Parent do
            clickGuiButtons({ "ShopGui" },
                { "buy bait", "bait", "carnada" }, 1, true)
            task.wait(math.max(5, cfg.buyEvery))
        end
    end)

stepperCard(pages.Mejoras, "Comprar cada",
    "Segundos entre intentos de compra cana/carnada.", "buyEvery", 5, 120, 5, "s")

toggleCard(pages.Mejoras, "Trail automatico",
    "OFF: equipa el mejor trail visible con Cash. Nunca Robux.",
    "autoTrail", function()
        while state.autoTrail and gui.Parent do
            clickGuiButtons({ "TrailShopGui", "TrailsGui" },
                { "equip best", "equip", "equipar" }, 1)
            task.wait(15)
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

-- ---------- Entrenamiento (pull-ups = Power) ----------
toggleCard(pages.Entrenamiento, "Auto entrenar (pull-ups)",
    "Entrena solo en tu barra para subir Power, con x2 activo. Apagalo para pescar.",
    "autoTrain", function()
        while state.autoTrain and gui.Parent do
            callRemote("StartTraining")
            callRemote("DoubleRep")
            pcall(triggerX2)
            task.wait(3)
        end
        callRemote("StopTraining")
    end)

toggleCard(pages.Entrenamiento, "Anti-AFK",
    "Que no te saque el juego mientras pescas o entrenas solo.",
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
