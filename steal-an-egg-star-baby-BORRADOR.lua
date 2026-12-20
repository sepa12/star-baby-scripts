-- STAR BABY | Steal an Egg (BORRADOR - sin anunciar)
-- Plantilla principal STAR BABY: 820x460 max, 88% x 84%, sidebar 19%,
-- foto de fondo, tarjetas blanco/negro, botones dentro del panel.
-- Investigacion 2026-12-20 (Sena Hub / Chilli Hub, solo lista de
-- funciones publica; implementacion propia, nada copiado):
--   Sena: Auto Steal con filtro rareza/especie/mutacion/valor,
--   Auto Place/Hatch, Auto Sell/Favorite/Fuse por reglas, Rift/Boss,
--   Auto Treadmill, Auto Upgrade Base, ESP, Botting Mode, config.
--   Chilli: Auto/Instant Steal, 12 zonas, filtro rareza/valor,
--   Anti Trap/Ragdoll, ESP, Auto Place/Hatch/Equip/Sell/Fuse,
--   Auto Treadmill, Auto Upgrade, Auto Claim, Anti-AFK.
-- Solo se implementa lo que se puede hacer con mecanismos reales
-- del cliente sin diagnostico nuevo: huevos cargados en ESTE
-- servidor (nombre/rareza/valor del BillboardGui/atributos),
-- ProximityPrompt real del huevo, caminar (no teleport por
-- defecto), botones visibles reales de la GUI del juego para
-- colocar/eclosionar/equipar/reclamar, ESP y anti-AFK.
-- NO incluido todavia (sin argumentos verificados, no se inventa):
-- vender/fusionar/favorito por remote, Rift/Boss, predictor,
-- webhook, server hop. Vender/fusionar quedan fuera hasta tener
-- diagnostico; el boton Diagnostico copia remotes/GUIs/huevos.
-- Sin probar en juego: la prueba de Brandon manda.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local state = {
    autoSteal = false,
    eggEsp = false,
    playerEsp = false,
    autoPlace = false,
    autoHatch = false,
    autoEquip = true,
    autoClaim = true,
    autoTreadmill = false,
    antiRagdoll = true,
    antiAfk = true,
    adminAlert = true,
    speedOn = false,
    jumpOn = false,
    infiniteJump = false,
    minValue = 0,
    speed = 32,
    jump = 75,
    stealing = false,
    sessionSteals = 0,
    sessionStart = os.time(),
}
local statusCallback = nil
local function setStatus(text)
    if statusCallback then statusCallback(text) end
end

-- ---------- helpers ----------
local function characterParts()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return nil, nil, nil end
    if type(hum.Health) == "number" and hum.Health <= 0 then return nil, nil, nil end
    return char, hum, root
end

local startCFrame = nil
do
    local _, _, root = characterParts()
    if root then startCFrame = root.CFrame end
end

local function leaderText(names)
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    for _, name in ipairs(names) do
        local v = ls and ls:FindFirstChild(name)
        if v then return tostring(v.Value) end
        local a = LocalPlayer:GetAttribute(name)
        if a ~= nil then return tostring(a) end
    end
    return "..."
end

local function cleanText(s)
    s = tostring(s or "")
    s = s:gsub("<[^>]->", " "):gsub("%s+", " ")
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function parseValue(text)
    if type(text) == "number" then return text end
    local n, suffix = tostring(text or ""):match("([%d%.]+)%s*([KMBTkmbt]?)")
    n = tonumber(n)
    if not n then return 0 end
    local mult = { K = 1e3, M = 1e6, B = 1e9, T = 1e12 }
    return n * (mult[string.upper(suffix or "")] or 1)
end

local function formatValue(n)
    n = tonumber(n) or 0
    if n >= 1e12 then return string.format("%.1fT", n / 1e12) end
    if n >= 1e9 then return string.format("%.1fB", n / 1e9) end
    if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
    if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
    return tostring(math.floor(n))
end

local RARITY_RANK = {
    common = 1, uncommon = 2, rare = 3, ["super rare"] = 4,
    epic = 5, legendary = 6, mythic = 7, exotic = 8, limited = 9,
    godly = 10, divine = 11, celestial = 12, secret = 13, cosmic = 14,
}

local function harvestText(model)
    local parts = { model.Name }
    for _, obj in ipairs(model:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            if obj.Text and obj.Text ~= "" then table.insert(parts, obj.Text) end
        elseif obj:IsA("StringValue") then
            table.insert(parts, obj.Value)
        end
    end
    for name, value in pairs(model:GetAttributes()) do
        table.insert(parts, name .. " " .. tostring(value))
    end
    return cleanText(table.concat(parts, " | "))
end

local function eggPrompt(model)
    local best = nil
    for _, obj in ipairs(model:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            local t = string.lower((obj.ActionText or "") .. " " .. (obj.ObjectText or ""))
            if t:find("steal") or t:find("grab") or t:find("pick") or t:find("take")
                or t:find("robar") or t:find("agarrar") then
                return obj
            end
            if not t:find("invite") and not t:find("friend") and not t:find("shop") then
                best = best or obj
            end
        end
    end
    return best
end

local function modelPart(model)
    if model.PrimaryPart then return model.PrimaryPart end
    return model:FindFirstChildWhichIsA("BasePart", true)
end

-- Huevos reales cargados en este servidor: modelo con prompt de
-- robo y texto de huevo/mascota. No ve otros servidores ni
-- spawns que todavia no aparecen.
local function scanEggs()
    local _, _, root = characterParts()
    local eggs, seen = {}, {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            local model = obj:FindFirstAncestorOfClass("Model")
            if model and not seen[model] and not model:IsDescendantOf(LocalPlayer.Character or Workspace) then
                local prompt = eggPrompt(model)
                if prompt then
                    local text = harvestText(model)
                    local lower = string.lower(text)
                    local part = modelPart(model)
                    if part and (lower:find("egg") or lower:find("huevo") or prompt == obj) then
                        seen[model] = true
                        local value = 0
                        for _, key in ipairs({ "Value", "Income", "CashPerSecond", "Price", "Worth" }) do
                            local a = model:GetAttribute(key)
                            if a ~= nil then value = math.max(value, parseValue(a)) end
                        end
                        if value == 0 then
                            local money = text:match("%$([%d%.]+%s*[KMBTkmbt]?)")
                            if money then value = parseValue(money) end
                        end
                        local rarity, rank = "", 0
                        for name, r in pairs(RARITY_RANK) do
                            if lower:find(name, 1, true) and r > rank then
                                rarity, rank = name, r
                            end
                        end
                        local display = cleanText(model.Name:gsub("Egg$", ""):gsub("egg$", ""))
                        if display == "" or display:lower() == "egg" then
                            display = cleanText(text:match("^([^|]+)") or "Huevo")
                        end
                        table.insert(eggs, {
                            model = model, part = part, prompt = prompt,
                            name = display, text = text, value = value,
                            rarity = rarity, rank = rank,
                            dist = root and math.floor((part.Position - root.Position).Magnitude) or 0,
                        })
                    end
                end
            end
        end
    end
    table.sort(eggs, function(a, b)
        if a.value ~= b.value then return a.value > b.value end
        if a.rank ~= b.rank then return a.rank > b.rank end
        return a.dist < b.dist
    end)
    return eggs
end

local function releaseCharacter()
    local char, hum = characterParts()
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then part.Anchored = false end
    end
    if hum then
        hum.PlatformStand = false
        hum.Sit = false
        hum.AutoRotate = true
        if not state.speedOn and hum.WalkSpeed < 16 then hum.WalkSpeed = 16 end
        if not state.jumpOn and hum.JumpPower < 50 then hum.JumpPower = 50 end
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end
end

local function walkTo(position, timeout, shouldStop)
    local _, hum, root = characterParts()
    if not hum or not root then return false end
    local deadline = os.clock() + (timeout or 20)
    local path = nil
    pcall(function()
        path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
        path:ComputeAsync(root.Position, position)
    end)
    if path and path.Status == Enum.PathStatus.Success then
        for _, waypoint in ipairs(path:GetWaypoints()) do
            if shouldStop and shouldStop() then return false end
            if os.clock() > deadline then return false end
            hum:MoveTo(waypoint.Position)
            if waypoint.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
            local reached = hum.MoveToFinished:Wait(4)
            if not reached and (root.Position - position).Magnitude > 8 then
                hum:MoveTo(position)
            end
        end
    else
        hum:MoveTo(position)
    end
    while os.clock() < deadline do
        if shouldStop and shouldStop() then return false end
        if (root.Position - position).Magnitude <= 7 then return true end
        task.wait(0.15)
    end
    return (root.Position - position).Magnitude <= 10
end

local function holdPrompt(prompt)
    if not prompt or not prompt.Parent then return false end
    local hold = math.max(0.1, prompt.HoldDuration or 0)
    local ok = pcall(function()
        prompt:InputHoldBegin()
        task.wait(hold + 0.15)
        prompt:InputHoldEnd()
    end)
    if not ok and fireproximityprompt then
        pcall(function() fireproximityprompt(prompt) end)
    end
    return true
end

local function isCarrying()
    local char = LocalPlayer.Character
    if not char then return false end
    for _, obj in ipairs(char:GetChildren()) do
        if obj:IsA("Tool") and string.lower(obj.Name):find("egg") then return true end
    end
    for name, value in pairs(LocalPlayer:GetAttributes()) do
        if string.lower(name):find("carry") and value then return true end
    end
    for _, gui in ipairs(playerGui:GetDescendants()) do
        if (gui:IsA("TextButton") or gui:IsA("TextLabel")) and gui.Visible
            and string.upper(cleanText(gui.Text)) == "DROP" then
            return true
        end
    end
    return false
end

-- ROBAR uno: camina al huevo, mantiene su prompt real y camina
-- de regreso a donde se ejecuto el script (tu base si lo
-- ejecutas ahi). Al terminar siempre suelta el personaje.
local function stealEgg(egg)
    if state.stealing then return "Ya estoy robando bro" end
    if not egg or not egg.model.Parent then return "Ese huevo ya no esta bro" end
    state.stealing = true
    local ok, result = pcall(function()
        local _, _, root = characterParts()
        if not root then return "Sin personaje bro" end
        setStatus("Yendo por " .. egg.name .. "...")
        local near = egg.part.Position + Vector3.new(0, 2, 0)
        if not walkTo(near, 35) then return "No pude llegar al huevo bro" end
        local prompt = eggPrompt(egg.model) or egg.prompt
        holdPrompt(prompt)
        task.wait(0.6)
        if not isCarrying() then
            holdPrompt(prompt)
            task.wait(0.6)
        end
        setStatus("Regresando a tu base con " .. egg.name .. "...")
        if startCFrame then walkTo(startCFrame.Position, 40) end
        state.sessionSteals = state.sessionSteals + 1
        return "Listo bro, huevo en tu base: " .. egg.name
    end)
    state.stealing = false
    releaseCharacter()
    if not ok then return "Fallo el robo bro, revisa el diagnostico" end
    return result
end

-- Botones visibles reales de la GUI del juego (sin remotes a
-- ciegas). Nunca toca Robux/comprar/vender/borrar.
local BLOCKED = { "robux", "buy", "comprar", "sell", "vender", "delete", "borrar", "trade", "invite", "close" }
local function clickVisibleButtons(words, guiNames)
    local clicked = 0
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextButton") and obj.Visible and obj.AbsoluteSize.X > 10 then
            local inGui = true
            if guiNames then
                inGui = false
                local top = obj:FindFirstAncestorOfClass("ScreenGui")
                if top then
                    for _, name in ipairs(guiNames) do
                        if string.lower(top.Name):find(name, 1, true) then inGui = true end
                    end
                end
            end
            if inGui then
                local text = string.lower(cleanText(obj.Text))
                local blocked = false
                for _, word in ipairs(BLOCKED) do
                    if text:find(word, 1, true) then blocked = true end
                end
                if not blocked then
                    for _, word in ipairs(words) do
                        if text:find(word, 1, true) then
                            local done = false
                            if firesignal then
                                done = pcall(function() firesignal(obj.MouseButton1Click) end)
                            end
                            if not done then
                                pcall(function() obj:Activate() end)
                            end
                            clicked = clicked + 1
                            break
                        end
                    end
                end
            end
        end
    end
    return clicked
end

local espFolder = nil
local function clearEsp()
    if espFolder then espFolder:Destroy() espFolder = nil end
end
local function refreshEsp()
    clearEsp()
    if not state.eggEsp and not state.playerEsp then return end
    espFolder = Instance.new("Folder")
    espFolder.Name = "StarBabyEsp"
    local parent = nil
    pcall(function() parent = gethui and gethui() or nil end)
    espFolder.Parent = parent or playerGui
    if state.eggEsp then
        for _, egg in ipairs(scanEggs()) do
            local hl = Instance.new("Highlight")
            hl.FillColor = Color3.fromRGB(255, 255, 255)
            hl.FillTransparency = 0.65
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.Adornee = egg.model
            hl.Parent = espFolder
        end
    end
    if state.playerEsp then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.8
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.Adornee = plr.Character
                hl.Parent = espFolder
            end
        end
    end
end

local function activeAdminText()
    for _, obj in ipairs(playerGui:GetDescendants()) do
        local top = obj:FindFirstAncestorOfClass("ScreenGui")
        if top and top.Enabled then
            local name = string.lower(top.Name)
            if name:find("admin") or name:find("event") or name:find("abuse") then
                if obj:IsA("TextLabel") and obj.Visible and cleanText(obj.Text) ~= "" then
                    return top.Name .. ": " .. cleanText(obj.Text)
                end
            end
        end
    end
    return "Ninguno activo ahorita"
end

local function diagnostic()
    local lines = { "STAR BABY Steal an Egg diagnostico" }
    table.insert(lines, "leaderstats: Speed " .. leaderText({ "Speed", "Velocidad" })
        .. " | Cash " .. leaderText({ "Cash", "Money", "Dinero" }))
    table.insert(lines, "Remotes:")
    local count = 0
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction")) and count < 80 then
            count = count + 1
            table.insert(lines, "  " .. obj.ClassName .. " " .. obj:GetFullName())
        end
    end
    table.insert(lines, "PlayerGui:")
    for _, obj in ipairs(playerGui:GetChildren()) do
        table.insert(lines, "  " .. obj.ClassName .. " " .. obj.Name)
    end
    table.insert(lines, "Huevos (primeros 5):")
    local eggs = scanEggs()
    for i = 1, math.min(5, #eggs) do
        local e = eggs[i]
        table.insert(lines, "  " .. e.name .. " | $" .. formatValue(e.value)
            .. "/s | " .. e.rarity .. " | prompt: "
            .. tostring(e.prompt.ActionText) .. " / " .. tostring(e.prompt.ObjectText)
            .. " | hold " .. tostring(e.prompt.HoldDuration)
            .. " | texto: " .. e.text:sub(1, 180))
    end
    local text = table.concat(lines, "\n")
    if setclipboard then pcall(function() setclipboard(text) end) end
    return "Diagnostico copiado bro, pegamelo"
end

local function startLoop(key, fn, interval)
    task.spawn(function()
        while state[key] do
            local ok = pcall(fn)
            if not ok then task.wait(2) end
            task.wait(interval or 3)
        end
    end)
end
local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyStealEgg"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
do local ok, parent = pcall(function() return gethui and gethui() or nil end)
    gui.Parent = (ok and parent) or playerGui end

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
local gameLbl = label(sidebar, "Steal an Egg", 11, false, Color3.fromRGB(170, 170, 170))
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
-- 7 paginas: abre en Inicio. Menu con scroll.
local navNames = { "Inicio", "Huevos", "Auto Farm", "Base", "Admin", "Eventos", "Jugador" }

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

local title = label(content, "Steal an Egg", 16, true)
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
    clearEsp()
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

local refreshEggList = nil
local function showPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
    for pageName, btn in pairs(navButtons) do
        btn.BackgroundColor3 = Color3.fromRGB(38, 38, 42)
        btn.BackgroundTransparency = pageName == name and 0 or 1
    end
    title.Text = name == "Inicio" and "Steal an Egg" or name
    if name == "Huevos" and refreshEggList then refreshEggList() end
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


-- ---------- controles ----------
local function toggleCard(page, heading, desc, key, loopFn, interval)
    local frame = card(page, heading, desc)
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 76, 0, 32),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BorderSizePixel = 0,
    })
    corner(btn, 9)
    local function paint()
        btn.Text = state[key] and "ON" or "OFF"
        btn.BackgroundColor3 = state[key] and Color3.fromRGB(255, 255, 255)
            or Color3.fromRGB(38, 38, 42)
        btn.TextColor3 = state[key] and Color3.fromRGB(0, 0, 0)
            or Color3.fromRGB(255, 255, 255)
    end
    paint()
    btn.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        paint()
        setStatus(heading .. ": " .. (state[key] and "ON" or "OFF"))
        if state[key] and loopFn then startLoop(key, loopFn, interval) end
    end)
    if state[key] and loopFn then startLoop(key, loopFn, interval) end
    return btn
end

local function stepperCard(page, heading, desc, key, minV, maxV, step, formatFn)
    local frame = card(page, heading, desc)
    local value = label(frame, "", 13, true)
    value.AnchorPoint = Vector2.new(1, 0.5)
    value.Position = UDim2.new(1, -10, 0.5, 0)
    value.Size = UDim2.new(0, 52, 0, 20)
    value.TextXAlignment = Enum.TextXAlignment.Right
    local function paint()
        value.Text = formatFn and formatFn(state[key]) or tostring(state[key])
    end
    local function stepBtn(text, offset, delta)
        local btn = mk("TextButton", frame, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, offset, 0.5, 0),
            Size = UDim2.new(0, 30, 0, 30),
            BackgroundColor3 = Color3.fromRGB(38, 38, 42),
            Font = Enum.Font.GothamBold,
            Text = text,
            TextSize = 14,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
        })
        corner(btn, 8)
        btn.MouseButton1Click:Connect(function()
            state[key] = math.max(minV, math.min(maxV, state[key] + delta))
            paint()
            setStatus(heading .. ": " .. value.Text)
        end)
    end
    stepBtn("-", -104, -step)
    stepBtn("+", -68, step)
    paint()
end

local function cardDescription(frame)
    for _, obj in ipairs(frame:GetChildren()) do
        if obj:IsA("TextLabel") and obj.Position.Y.Offset == 28 then return obj end
    end
    return nil
end

-- ---------- Inicio ----------
local gameCard = card(pages.Inicio, "Steal an Egg",
    "Borrador STAR BABY: roba el mejor huevo, regresa a tu base y automatiza tu corral. Sin anunciar.", 84)
local gamePhoto = mk("ImageLabel", gameCard, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0, 64, 0, 64),
    BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxassetid://133893797792932",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(gamePhoto, 10)
local homeStatsDesc = cardDescription(card(pages.Inicio, "Tus stats", "..."))
local homeSessionDesc = cardDescription(card(pages.Inicio, "Sesion", "..."))
action(pages.Inicio, "Diagnostico",
    "Copia remotes, pantallas y huevos reales para ajustar el script.",
    "COPIAR", diagnostic)
task.spawn(function()
    while gui.Parent do
        if homeStatsDesc then
            homeStatsDesc.Text = "Speed " .. leaderText({ "Speed", "Velocidad" })
                .. "  |  Cash " .. leaderText({ "Cash", "Money", "Dinero" })
        end
        if homeSessionDesc then
            homeSessionDesc.Text = "Robos esta sesion: " .. state.sessionSteals
                .. "  |  " .. math.floor((os.time() - state.sessionStart) / 60) .. " min"
        end
        task.wait(1)
    end
end)

-- ---------- Huevos ----------
local eggStatsDesc = cardDescription(card(pages.Huevos, "Huevos de este servidor",
    "Los mejores arriba. Solo huevos ya cargados en este servidor.", 56))
stepperCard(pages.Huevos, "Valor minimo",
    "Auto Farm solo roba huevos de este valor para arriba.",
    "minValue", 0, 100000000, 1000, function(v) return "$" .. formatValue(v) end)
toggleCard(pages.Huevos, "Marcar huevos (ESP)",
    "Marca en blanco los huevos del servidor.", "eggEsp", function()
        refreshEsp()
    end, 10)
local eggList = mk("Frame", pages.Huevos, {
    LayoutOrder = 999,
    Size = UDim2.new(1, -8, 0, 10),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutomaticSize = Enum.AutomaticSize.Y,
})
mk("UIListLayout", eggList, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })

local eggOrder = 0
refreshEggList = function()
    for _, obj in ipairs(eggList:GetChildren()) do
        if not obj:IsA("UIListLayout") then obj:Destroy() end
    end
    local eggs = scanEggs()
    if eggStatsDesc then
        eggStatsDesc.Text = #eggs .. " huevos en este servidor. Speed "
            .. leaderText({ "Speed", "Velocidad" }) .. "  |  Cash "
            .. leaderText({ "Cash", "Money", "Dinero" }) .. ". Se actualiza solo cada 30 segundos."
    end
    if #eggs == 0 then
        local frame = card(eggList, "Sin huevos ahorita",
            "No se ven huevos con prompt en este servidor. Espera el respawn o mueve de zona.")
        frame.LayoutOrder = 1
        return
    end
    for i = 1, math.min(#eggs, 24) do
        local egg = eggs[i]
        eggOrder = eggOrder + 1
        local frame = card(eggList,
            "#" .. i .. "  " .. egg.name,
            (egg.rarity ~= "" and (egg.rarity .. "  |  ") or "")
                .. "$" .. formatValue(egg.value) .. "/s  |  " .. egg.dist .. " studs", 76)
        frame.LayoutOrder = eggOrder
        local view = mk("ViewportFrame", frame, {
            Position = UDim2.new(0, 10, 0, 8),
            Size = UDim2.new(0, 60, 0, 60),
            BackgroundColor3 = Color3.fromRGB(28, 28, 32),
            BorderSizePixel = 0,
        })
        corner(view, 10)
        pcall(function()
            local clone = egg.model:Clone()
            for _, obj in ipairs(clone:GetDescendants()) do
                if obj:IsA("ProximityPrompt") or obj:IsA("BillboardGui")
                    or obj:IsA("SurfaceGui") or obj:IsA("Script")
                    or obj:IsA("LocalScript") then
                    obj:Destroy()
                elseif obj:IsA("BasePart") then
                    obj.Anchored = true
                    obj.CanCollide = false
                end
            end
            clone.Parent = view
            local part = modelPart(clone)
            if part then
                local cam = Instance.new("Camera")
                cam.CFrame = CFrame.new(part.Position + Vector3.new(4, 3, 6), part.Position)
                cam.Parent = view
                view.CurrentCamera = cam
            end
        end)
        for _, obj in ipairs(frame:GetChildren()) do
            if obj:IsA("TextLabel") then
                obj.Position = UDim2.new(0, 82, 0, obj.Position.Y.Offset)
                obj.Size = UDim2.new(1, -172, 0, obj.Size.Y.Offset)
            end
        end
        local btn = mk("TextButton", frame, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.new(0, 76, 0, 32),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold,
            Text = "ROBAR",
            TextSize = 11,
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderSizePixel = 0,
        })
        corner(btn, 9)
        btn.MouseButton1Click:Connect(function()
            task.spawn(function() setStatus(stealEgg(egg)) end)
        end)
    end
end
task.spawn(function()
    while gui.Parent do
        task.wait(30)
        if pages.Huevos.Visible then pcall(refreshEggList) end
    end
end)

-- ---------- Auto Farm ----------
toggleCard(pages["Auto Farm"], "Auto robar el mejor",
    "Roba el mejor huevo que pase tu valor minimo, regresa caminando a tu base y repite.",
    "autoSteal", function()
        if state.stealing then return end
        local eggs = scanEggs()
        for _, egg in ipairs(eggs) do
            if egg.value >= state.minValue then
                setStatus(stealEgg(egg))
                return
            end
        end
        setStatus("Sin huevos que pasen tu filtro bro")
    end, 4)
toggleCard(pages["Auto Farm"], "Auto caminadora",
    "Te lleva a la caminadora de tu base y te deja entrenando Speed.",
    "autoTreadmill", function()
        local best, bestDist = nil, math.huge
        local _, _, root = characterParts()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local name = string.lower(obj.Name .. " " .. (obj.Parent and obj.Parent.Name or ""))
                if name:find("treadmill") or name:find("caminadora") then
                    local dist = root and (obj.Position - root.Position).Magnitude or 0
                    if dist < bestDist then best, bestDist = obj, dist end
                end
            end
        end
        if best and bestDist > 6 then
            walkTo(best.Position + Vector3.new(0, 3, 0), 20,
                function() return not state.autoTreadmill end)
            setStatus("Entrenando en la caminadora bro")
        elseif not best then
            setStatus("No veo la caminadora bro, ejecuta el script en tu base")
        end
    end, 15)
toggleCard(pages["Auto Farm"], "Anti ragdoll / anti trampa",
    "Te levanta solo si te tumban o te atrapan llevando el huevo.",
    "antiRagdoll", function()
        local _, hum = characterParts()
        if hum and (hum.PlatformStand or hum.Sit) then releaseCharacter() end
    end, 0.5)

-- ---------- Base ----------
toggleCard(pages.Base, "Equipar los mejores automatico",
    "Aprieta Equip Best de tu corral cuando aparece.", "autoEquip", function()
        clickVisibleButtons({ "equip best", "equipar mejores", "equip" })
    end, 8)
toggleCard(pages.Base, "Colocar huevos automatico",
    "Aprieta Place/Grow All visibles de tu corral.", "autoPlace", function()
        clickVisibleButtons({ "place all", "grow all", "place egg", "colocar" })
    end, 8)
toggleCard(pages.Base, "Eclosionar automatico",
    "Aprieta Hatch visible. Nunca Robux ni insta.", "autoHatch", function()
        clickVisibleButtons({ "hatch", "eclosionar" })
    end, 8)
toggleCard(pages.Base, "Reclamar automatico",
    "Reclama diaria/offline/index/regalos con botones Claim visibles.",
    "autoClaim", function()
        clickVisibleButtons({ "claim", "collect", "reclamar" })
    end, 12)
local baseNote = card(pages.Base, "Vender / fusionar",
    "Todavia no: sin diagnostico no se venden ni fusionan mascotas a ciegas. Mandame el diagnostico y lo agrego.")

-- ---------- Admin / Eventos ----------
local adminDesc = cardDescription(card(pages.Admin, "Admin ahora", "..."))
toggleCard(pages.Admin, "Avisarme cuando empiece",
    "Aviso en pantalla en cuanto salga un admin o evento.", "adminAlert", nil)
local eventDesc = cardDescription(card(pages.Eventos, "Evento ahora", "..."))
action(pages.Eventos, "Reclamar evento ahora",
    "Aprieta Claim/Collect visibles del evento.", "RECLAMAR", function()
        local n = clickVisibleButtons({ "claim", "collect", "reclamar" })
        return n > 0 and "Reclamado bro" or "Sin boton de reclamar visible bro"
    end)
task.spawn(function()
    local last = ""
    while gui.Parent do
        local text = activeAdminText()
        if adminDesc then adminDesc.Text = text end
        if eventDesc then eventDesc.Text = text end
        if state.adminAlert and text ~= last and text ~= "Ninguno activo ahorita" then
            pcall(function()
                StarterGui:SetCore("SendNotification", {
                    Title = "STAR BABY",
                    Text = text,
                    Duration = 6,
                })
            end)
            setStatus(text)
        end
        last = text
        task.wait(2)
    end
end)

-- ---------- Jugador ----------
stepperCard(pages.Jugador, "Valor de velocidad",
    "Normal del juego: 16. El juego puede regresarla.", "speed", 16, 200, 4)
toggleCard(pages.Jugador, "Aplicar velocidad",
    "Corre mas rapido para escapar del guardian.", "speedOn", function()
        local _, hum = characterParts()
        if hum then hum.WalkSpeed = state.speed end
    end, 0.5)
stepperCard(pages.Jugador, "Valor de salto",
    "Normal del juego: 50.", "jump", 50, 300, 10)
toggleCard(pages.Jugador, "Aplicar salto",
    "Salta mas alto con el valor de arriba.", "jumpOn", function()
        local _, hum = characterParts()
        if hum then hum.JumpPower = state.jump end
    end, 0.5)
toggleCard(pages.Jugador, "Salto infinito",
    "Salta otra vez en el aire.", "infiniteJump", nil)
UserInputService.JumpRequest:Connect(function()
    if state.infiniteJump then
        local _, hum = characterParts()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
toggleCard(pages.Jugador, "Marcar jugadores (ESP)",
    "Marca en blanco a los demas jugadores.", "playerEsp", function()
        refreshEsp()
    end, 10)
toggleCard(pages.Jugador, "Anti-AFK",
    "Que no te saque el juego mientras farmeas.", "antiAfk", function()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end, 60)

showPage("Inicio")
print("[STAR BABY] Steal an Egg borrador cargado")
