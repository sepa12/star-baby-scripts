-- STAR BABY | Huss For Eggs (BORRADOR LOCAL, SIN PUBLICAR)
-- Plantilla principal STAR BABY (sidebar + foto de fondo + tarjetas).
-- NO anunciar ni subir al hub hasta que Brandon lo pruebe y le guste.
-- PlaceId 116567001489742 | universe 10777966915 | Natrix Games
-- Mecanicas verificadas 2026-12-19 (descripcion oficial + script publico
-- legible de terceros ya en el hub, solo como referencia de nombres):
--   Workspace.Game.Eggs.Zone1..Zone12 (modelos con ProximityPrompt)
--   Workspace.Map.Lobby.SafeStrip (regreso seguro)
--   ReplicatedStorage.Remotes: BattleTap, EquipBest, SignBuy, Rebirth
--   PlayerGui.HussCourtX2.Root.X2 (bonus de entrenamiento)
-- Todo SIN PROBAR en juego. El boton Diagnostico copia la estructura
-- real para ajustar lo que no jale.
-- 2026-12-19 fase 2 (diagnostico real de Brandon, PlaceId
-- 116567001489742, Cash $988 / Speed 1 / Huss 436, Zone1-6 con
-- huevos y Zone7-12 vacias en su servidor): remotes confirmados
-- OfflineClaim, DailyClaim, FreeGiftClaim, IndexClaimAll,
-- ClaimFreeAnimal, BattleClaim, Train, BuySpeed. Solo se llaman
-- SIN argumentos (o BuySpeed(1) en boton manual) porque los
-- argumentos de PlaceEgg/OpenEgg/PlacePet/SellPets/Mutate/Fuse
-- NO se conocen: vender/fusionar/mutar a ciegas podria perder
-- mascotas, eso espera el Diagnostico 2.
-- 2026-12-19 (Brandon: 'mira otros scrips y casi que les copeas
-- para que agarre perron'): funciones tipo Voidex/Doran/Dendrite/
-- Arsenic (Smart Farm, mejor huevo, bate, canes, Speed +5/+10,
-- teleports, stats, FPS boost) con implementacion PROPIA, sin
-- copiar codigo de nadie. Auto vender/eclosionar/mutar/fusionar
-- siguen esperando Diagnostico 2 (argumentos desconocidos).
-- 2026-12-19 (Brandon: 'que les gane yo los huevos'): Auto Ganar
-- Huevos = BattleTap FUERTE (math.huge, cada frame) para ganarle el
-- huevo al guardia o al jugador que lo dispute; Auto Robar tambien
-- dispara BattleTap fuerte mientras agarra el huevo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local state = {
    zone = 1,
    autoHuss = false,
    autoWin = false,
    autoSteal = false,
    equipBest = false,
    upgradeAll = false,
    autoRebirth = false,
    trainBonus = false,
    esp = false,
    speedOn = false,
    jumpOn = false,
    antiAfk = false,
    autoClaim = false,
    autoTrain = false,
    autoBattleClaim = false,
    smartFarm = false,
    autoHit = false,
    autoCanes = false,
    autoBuySpeed = false,
    fpsBoost = false,
    targetMode = 1, -- 1 mejor que puedo ganar, 2 mejor appeal, 3 zona elegida
    buyAmount = 1,
    fights = 0,
    delivered = 0,
    speed = 32,
    jump = 75,
}

-- ---------- helpers de juego ----------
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
    local ok = pcall(function()
        if r:IsA("RemoteFunction") then
            r:InvokeServer(table.unpack(args))
        else
            r:FireServer(table.unpack(args))
        end
    end)
    return ok
end

local function objectCFrame(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("BasePart") then return obj.CFrame end
    if obj:IsA("Model") then
        local part = obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart")
            or obj:FindFirstChildWhichIsA("BasePart", true)
        if part then return part.CFrame end
        local ok, pivot = pcall(function() return obj:GetPivot() end)
        if ok then return pivot end
    end
    return nil
end

local function zoneFolder(n)
    local gameFolder = Workspace:FindFirstChild("Game")
    local eggs = gameFolder and gameFolder:FindFirstChild("Eggs")
    return eggs and eggs:FindFirstChild("Zone" .. tostring(n)) or nil
end

local function eggModels(n)
    local folder = zoneFolder(n)
    local out = {}
    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("Model") and objectCFrame(child) then
                out[#out + 1] = child
            end
        end
    end
    return out
end

local function safeStripCFrame(fallback)
    local strip = Workspace:FindFirstChild("SafeStrip", true)
    local cf = strip and objectCFrame(strip)
    if cf then return cf * CFrame.new(0, 4, 0) end
    return fallback
end

local function teleport(cf)
    local char, hum, root = characterParts()
    if not cf or not root then return false end
    pcall(function()
        hum.Sit = false
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end)
    return true
end

local function triggerPromptsNear(model, radius)
    local _, _, root = characterParts()
    if not root then return 0 end
    local count = 0
    local roots = {}
    if model and model.Parent then roots[#roots + 1] = model end
    local folder = zoneFolder(state.zone)
    if folder then roots[#roots + 1] = folder end
    local seen = {}
    for _, searchRoot in ipairs(roots) do
        for _, desc in ipairs(searchRoot:GetDescendants()) do
            if desc:IsA("ProximityPrompt") and desc.Enabled and not seen[desc] then
                local parent = desc.Parent
                local pos = nil
                if parent and parent:IsA("BasePart") then
                    pos = parent.Position
                elseif parent and parent:IsA("Attachment") then
                    pos = parent.WorldPosition
                end
                if pos and (pos - root.Position).Magnitude <= radius then
                    seen[desc] = true
                    count = count + 1
                    pcall(function()
                        if type(fireproximityprompt) == "function" then
                            fireproximityprompt(desc)
                        else
                            desc:InputHoldBegin()
                            task.wait(math.max(desc.HoldDuration, 0.05))
                            desc:InputHoldEnd()
                        end
                    end)
                end
            end
        end
    end
    return count
end

local function waitWhile(seconds, key)
    local start = os.clock()
    while os.clock() - start < seconds do
        if not state[key] then return false end
        task.wait(0.05)
    end
    return true
end

-- ---------- smart farm helpers (implementacion propia) ----------
-- Ideas de funciones vistas en otros scripts publicos del juego
-- (Smart Farm / mejor huevo / bate / canes / teleports / stats),
-- pero todo el codigo de aqui es propio de STAR BABY.
local function leaderNumber(name)
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    local v = stats and stats:FindFirstChild(name)
    if not v then return 0 end
    if type(v.Value) == "number" then return v.Value end
    local n = tostring(v.Value):gsub("[^%d%.%-]", "")
    return tonumber(n) or 0
end

local function eggPower(model)
    -- Busca Appeal/Power/Huss requerido en atributos y valores del
    -- modelo. Si el juego no lo expone, regresa nil y se usa la zona.
    local best = nil
    local function consider(key, value)
        local k = tostring(key):lower()
        if (k:find("appeal") or k:find("power") or k:find("huss")
            or k:find("strength") or k:find("required")) and type(value) == "number" then
            if not best or value > best then best = value end
        end
    end
    for k, v in pairs(model:GetAttributes()) do consider(k, v) end
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("ValueBase") then consider(desc.Name, desc.Value) end
        for k, v in pairs(desc:GetAttributes()) do consider(k, v) end
    end
    return best
end

local function bestEgg()
    local myHuss = leaderNumber("Huss")
    local best, bestZone, bestScore = nil, nil, -1
    local zones = {}
    if state.targetMode == 3 then
        zones = { state.zone }
    else
        for n = 1, 12 do zones[#zones + 1] = n end
    end
    for _, n in ipairs(zones) do
        for _, model in ipairs(eggModels(n)) do
            local power = eggPower(model)
            local score
            if state.targetMode == 1 and power and myHuss > 0 then
                -- el mas fuerte que SI puedo ganar; si ninguno, el mas debil
                score = power <= myHuss and (1000000 + power) or -power
            elseif power then
                score = power
            else
                score = n * 1000 -- sin datos: zona mas lejos = mejor
            end
            if score > bestScore then
                best, bestZone, bestScore = model, n, score
            end
        end
    end
    return best, bestZone
end

local function findNamedObject(words)
    for _, desc in ipairs(Workspace:GetDescendants()) do
        local name = desc.Name:lower()
        for _, w in ipairs(words) do
            if name:find(w, 1, true) and objectCFrame(desc) then
                return desc
            end
        end
    end
    return nil
end

local function teleportToNamed(words, labelText)
    local obj = findNamedObject(words)
    local cf = obj and objectCFrame(obj)
    if cf and teleport(cf * CFrame.new(0, 4, 6)) then
        return "En " .. labelText
    end
    return "No encontre " .. labelText
end

-- ---------- loops ----------
local loops = {}

local function startLoop(key, fn)
    if loops[key] then return end
    loops[key] = true
    task.spawn(function()
        local ok, err = pcall(fn)
        loops[key] = false
        if not ok then warn("[STAR BABY Huss] " .. tostring(err)) end
    end)
end

-- BattleTap FUERTE: un solo toque con valor enorme (math.huge) para
-- ganar la batalla del huevo de una, contra el guardia o contra el
-- jugador que este disputando el mismo huevo. Si el servidor rechaza
-- math.huge, se reintenta con un numero gigante normal.
local function fireBattleTapStrong()
    if callRemote("BattleTap", math.huge) then return true end
    return callRemote("BattleTap", 1e12)
end

local function loopAutoWin()
    -- Auto Ganar Huevos: BattleTap fuerte cada frame mientras este ON.
    -- Sirve parado junto al huevo disputado o corriendo con el: cada
    -- toque cuenta como golpe maximo, asi Brandon se queda el huevo.
    while state.autoWin do
        fireBattleTapStrong()
        task.wait()
    end
end

local function loopAutoHuss()
    -- Auto Huss fuerte: mismo BattleTap con math.huge cada frame
    -- (entrenamiento/batalla), ya no el toque debil de 1.
    while state.autoHuss do
        fireBattleTapStrong()
        task.wait()
    end
end

local function stealOne(model, zone, key)
    local _, _, root = characterParts()
    if not model or not root then return false end
    local cf = objectCFrame(model)
    if not cf then return false end
    local fallback = root.CFrame
    local oldZone = state.zone
    state.zone = zone or state.zone
    local dest = cf * CFrame.new(0, 3, 4)
    teleport(dest)
    local hold = RunService.Heartbeat:Connect(function()
        local _, _, r = characterParts()
        if r then
            r.CFrame = CFrame.new(dest.Position) * r.CFrame.Rotation
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
        end
    end)
    task.wait(0.2)
    fireBattleTapStrong()
    triggerPromptsNear(model, 8)
    state.fights = state.fights + 1
    local stealStart = os.clock()
    while state[key] and os.clock() - stealStart < 17 do
        fireBattleTapStrong()
        if math.floor(os.clock() - stealStart) % 3 == 0 then
            triggerPromptsNear(model, 8)
        end
        task.wait(0.05)
    end
    if state[key] then
        fireBattleTapStrong()
        triggerPromptsNear(model, 10)
        task.wait(0.4)
        callRemote("BattleClaim")
    end
    hold:Disconnect()
    teleport(safeStripCFrame(fallback))
    task.wait(0.5)
    callRemote("EquipBest")
    state.delivered = state.delivered + 1
    state.zone = oldZone
    return true
end

local function loopAutoSteal()
    while state.autoSteal do
        if state.targetMode == 3 then
            local models = eggModels(state.zone)
            if #models > 0 then
                stealOne(models[math.random(1, #models)], state.zone, "autoSteal")
            end
        else
            local model, zone = bestEgg()
            if model then stealOne(model, zone, "autoSteal") end
        end
        task.wait(0.3)
    end
end

local trainBonusOnce
local function loopSmartFarm()
    -- Ciclo completo: entrenar -> mejor huevo -> ganar -> regresar
    -- -> equipar -> reclamar -> repetir.
    while state.smartFarm do
        for _ = 1, 10 do
            if not state.smartFarm then break end
            callRemote("Train")
            callRemote("Bounce")
            trainBonusOnce()
            task.wait(0.2)
        end
        if not state.smartFarm then break end
        local model, zone = bestEgg()
        if model then
            stealOne(model, zone, "smartFarm")
        else
            task.wait(1)
        end
        callRemote("BattleClaim")
        callRemote("EquipBest")
        task.wait(0.3)
    end
end

local function loopAutoHit()
    while state.autoHit do
        local char, hum, root = characterParts()
        if char and root then
            -- equipar el bate si esta en la mochila
            local backpack = LocalPlayer:FindFirstChild("Backpack")
            if backpack then
                for _, tool in ipairs(backpack:GetChildren()) do
                    if tool:IsA("Tool") and tool.Name:lower():find("bat") then
                        pcall(function() hum:EquipTool(tool) end)
                    end
                end
            end
            local nearest, nearestDist = nil, 40
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local r = plr.Character:FindFirstChild("HumanoidRootPart")
                    local h = plr.Character:FindFirstChildOfClass("Humanoid")
                    if r and h and h.Health > 0 then
                        local d = (r.Position - root.Position).Magnitude
                        if d < nearestDist then nearest, nearestDist = r, d end
                    end
                end
            end
            if nearest then
                root.CFrame = CFrame.lookAt(root.Position,
                    Vector3.new(nearest.Position.X, root.Position.Y, nearest.Position.Z))
                if nearestDist > 8 then
                    teleport(nearest.CFrame * CFrame.new(0, 0, 5))
                end
                callRemote("Swing")
                local tool = char:FindFirstChildWhichIsA("Tool")
                if tool then pcall(function() tool:Activate() end) end
            end
        end
        task.wait(0.25)
    end
end

local function loopAutoCanes()
    while state.autoCanes do
        local found = false
        for _, desc in ipairs(Workspace:GetDescendants()) do
            if not state.autoCanes then break end
            local name = desc.Name:lower()
            if (name:find("cane") or name:find("candy"))
                and (desc:IsA("BasePart") or desc:IsA("Model")) then
                local cf = objectCFrame(desc)
                if cf then
                    found = true
                    teleport(cf * CFrame.new(0, 3, 0))
                    task.wait(0.25)
                    for _, sub in ipairs(desc:GetDescendants()) do
                        if sub:IsA("ProximityPrompt") and sub.Enabled then
                            pcall(function()
                                if type(fireproximityprompt) == "function" then
                                    fireproximityprompt(sub)
                                end
                            end)
                        end
                    end
                end
            end
        end
        if not found then task.wait(3) end
        task.wait(0.5)
    end
end

local function loopSimple(key, delay, fn)
    while state[key] do
        fn()
        if not waitWhile(delay, key) then break end
    end
end

trainBonusOnce = function()
    local gui = playerGui:FindFirstChild("HussCourtX2")
    if not gui then return end
    local target = gui:FindFirstChild("X2", true)
    if not target then return end
    local btn = target:IsA("GuiButton") and target
        or target:FindFirstChildWhichIsA("GuiButton", true)
    if btn and btn.Visible and btn.Active then
        pcall(function()
            if type(firesignal) == "function" then
                firesignal(btn.MouseButton1Click)
            end
        end)
        pcall(function() btn:Activate() end)
    end
end

local function clearEsp()
    for n = 1, 12 do
        for _, model in ipairs(eggModels(n)) do
            local hl = model:FindFirstChild("StarBabyEsp")
            if hl then hl:Destroy() end
        end
    end
end

local function loopEsp()
    while state.esp do
        for n = 1, 12 do
            for _, model in ipairs(eggModels(n)) do
                if not model:FindFirstChild("StarBabyEsp") then
                    local hl = Instance.new("Highlight")
                    hl.Name = "StarBabyEsp"
                    hl.FillColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.75
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.OutlineTransparency = 0
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = model
                end
            end
        end
        task.wait(1)
    end
    clearEsp()
end

local function applyMovement()
    local _, hum = characterParts()
    if not hum then return end
    if state.speedOn then hum.WalkSpeed = state.speed end
    if state.jumpOn then
        hum.UseJumpPower = true
        hum.JumpPower = state.jump
    end
end

local function diagnostic()
    local lines = { "STAR BABY Huss diagnostico", "PlaceId " .. tostring(game.PlaceId) }
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    lines[#lines + 1] = "Remotes:"
    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            lines[#lines + 1] = "  " .. child.Name .. " (" .. child.ClassName .. ")"
        end
    else
        lines[#lines + 1] = "  (sin carpeta Remotes)"
    end
    lines[#lines + 1] = "Zonas de huevos:"
    for n = 1, 12 do
        lines[#lines + 1] = "  Zone" .. n .. ": " .. #eggModels(n) .. " modelos"
    end
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    lines[#lines + 1] = "leaderstats:"
    if stats then
        for _, child in ipairs(stats:GetChildren()) do
            lines[#lines + 1] = "  " .. child.Name .. " = " .. tostring(child.Value)
        end
    else
        lines[#lines + 1] = "  (sin leaderstats)"
    end
    lines[#lines + 1] = "PlayerGui:"
    for _, child in ipairs(playerGui:GetChildren()) do
        lines[#lines + 1] = "  " .. child.Name .. " (" .. child.ClassName .. ")"
    end
    -- Diagnostico 2: estructura para la fase 3 (huevos/mascotas)
    lines[#lines + 1] = "Workspace.Game:"
    local gf = Workspace:FindFirstChild("Game")
    if gf then
        for _, child in ipairs(gf:GetChildren()) do
            lines[#lines + 1] = "  " .. child.Name .. " (" .. child.ClassName
                .. ", " .. #child:GetChildren() .. " hijos)"
        end
    end
    lines[#lines + 1] = "LocalPlayer:"
    for _, child in ipairs(LocalPlayer:GetChildren()) do
        lines[#lines + 1] = "  " .. child.Name .. " (" .. child.ClassName
            .. ", " .. #child:GetChildren() .. " hijos)"
    end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        lines[#lines + 1] = "Backpack:"
        for _, child in ipairs(backpack:GetChildren()) do
            lines[#lines + 1] = "  " .. child.Name .. " (" .. child.ClassName .. ")"
        end
    end
    local sample = eggModels(1)[1]
    if sample then
        lines[#lines + 1] = "Huevo Zone1 ejemplo: " .. sample.Name
        for k, v in pairs(sample:GetAttributes()) do
            lines[#lines + 1] = "  attr " .. k .. " = " .. tostring(v)
        end
        for _, desc in ipairs(sample:GetDescendants()) do
            if desc:IsA("ValueBase") then
                lines[#lines + 1] = "  " .. desc:GetFullName() .. " = " .. tostring(desc.Value)
            end
        end
    end
    local text = table.concat(lines, "\n")
    print(text)
    if type(setclipboard) == "function" then
        pcall(setclipboard, text)
        return "Diagnostico copiado, pegamelo en el chat"
    end
    return "Diagnostico en la consola (F9)"
end

-- ---------- plantilla principal STAR BABY ----------
local old = playerGui:FindFirstChild("StarBabyHuss")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyHuss"
gui.ResetOnSpawn = false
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
    })
end

local main = mk("Frame", gui, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0.88, 0, 0.84, 0),
    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
    BorderSizePixel = 0,
    Active = true,
})
corner(main, 14)
mk("UISizeConstraint", main, {
    MinSize = Vector2.new(340, 300),
    MaxSize = Vector2.new(820, 460),
})

local bg = mk("ImageLabel", main, {
    Name = "Background",
    Position = UDim2.new(0.19, 0, 0, 0),
    Size = UDim2.new(0.81, 0, 1, 0),
    BackgroundTransparency = 1,
    Image = "rbxassetid://112005693878234",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(bg, 14)
local veil = mk("Frame", main, {
    Position = UDim2.new(0.19, 0, 0, 0),
    Size = UDim2.new(0.81, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
})
corner(veil, 14)

local sidebar = mk("Frame", main, {
    Size = UDim2.new(0.19, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BorderSizePixel = 0,
})
corner(sidebar, 14)
mk("Frame", sidebar, {
    Position = UDim2.new(1, -14, 0, 0),
    Size = UDim2.new(0, 14, 1, 0),
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BorderSizePixel = 0,
})

local thumb = mk("ImageLabel", sidebar, {
    Position = UDim2.new(0, 12, 0, 12),
    Size = UDim2.new(1, -24, 0, 64),
    BackgroundTransparency = 1,
    Image = "rbxassetid://112005693878234",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(thumb, 10)
local nameLbl = label(sidebar, "STAR BABY", 15, true)
nameLbl.Position = UDim2.new(0, 12, 0, 82)
nameLbl.Size = UDim2.new(1, -24, 0, 20)
local subLbl = label(sidebar, "HUSS FOR EGGS", 10, true, Color3.fromRGB(170, 170, 170))
subLbl.Position = UDim2.new(0, 12, 0, 102)
subLbl.Size = UDim2.new(1, -24, 0, 16)

local pages = {}
local navButtons = {}
local navNames = { "Inicio", "Huss", "Robar", "Mejoras", "Extras", "Jugador" }

local content = mk("Frame", main, {
    Position = UDim2.new(0.19, 0, 0, 0),
    Size = UDim2.new(0.81, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
})

local title = label(content, "Huss For Eggs", 20, true)
title.Position = UDim2.new(0, 18, 0, 10)
title.Size = UDim2.new(1, -120, 0, 26)
local status = label(content, "Borrador sin publicar - prueba y dime que jala", 11, false,
    Color3.fromRGB(200, 200, 200))
status.Position = UDim2.new(0, 18, 0, 36)
status.Size = UDim2.new(1, -120, 0, 16)

local function setStatus(text) status.Text = text end

local minBtn = mk("TextButton", content, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -52, 0, 12),
    Size = UDim2.new(0, 36, 0, 30),
    BackgroundColor3 = Color3.fromRGB(28, 28, 32),
    Font = Enum.Font.GothamBold,
    Text = "-",
    TextSize = 16,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    BorderSizePixel = 0,
})
corner(minBtn, 8)
local closeBtn = mk("TextButton", content, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 12),
    Size = UDim2.new(0, 36, 0, 30),
    BackgroundColor3 = Color3.fromRGB(28, 28, 32),
    Font = Enum.Font.GothamBold,
    Text = "X",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    BorderSizePixel = 0,
})
corner(closeBtn, 8)

local floatBtn = mk("ImageButton", gui, {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 10, 0.5, 0),
    Size = UDim2.new(0, 52, 0, 52),
    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
    Image = "rbxassetid://133893797792932",
    ScaleType = Enum.ScaleType.Crop,
    Visible = false,
    BorderSizePixel = 0,
})
corner(floatBtn, 26)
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
        if relY >= 0 and relY <= 56 then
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
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X,
            frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
    end
end)

local function makePage(name)
    local page = mk("ScrollingFrame", content, {
        Name = name,
        Position = UDim2.new(0, 12, 0, 58),
        Size = UDim2.new(1, -24, 1, -70),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Color3.fromRGB(120, 120, 120),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    })
    mk("UIListLayout", page, {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    mk("UIPadding", page, {
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 8),
    })
    pages[name] = page
    return page
end

local function showPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
    for pageName, btn in pairs(navButtons) do
        btn.BackgroundColor3 = pageName == name
            and Color3.fromRGB(45, 45, 52) or Color3.fromRGB(10, 10, 12)
    end
    title.Text = name == "Inicio" and "Huss For Eggs" or name
end

for i, name in ipairs(navNames) do
    local btn = mk("TextButton", sidebar, {
        Position = UDim2.new(0, 10, 0, 124 + (i - 1) * 37),
        Size = UDim2.new(1, -20, 0, 32),
        BackgroundColor3 = Color3.fromRGB(10, 10, 12),
        Font = Enum.Font.GothamBold,
        Text = name,
        TextSize = 13,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
    })
    corner(btn, 9)
    mk("UIPadding", btn, { PaddingLeft = UDim.new(0, 12) })
    navButtons[name] = btn
    btn.MouseButton1Click:Connect(function() showPage(name) end)
    makePage(name)
end

local function card(page, heading, desc)
    local frame = mk("Frame", page, {
        Size = UDim2.new(1, 0, 0, 64),
        BackgroundColor3 = Color3.fromRGB(16, 16, 19),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
    })
    corner(frame, 12)
    local h = label(frame, heading, 14, true)
    h.Position = UDim2.new(0, 14, 0, 8)
    h.Size = UDim2.new(1, -110, 0, 20)
    local d = label(frame, desc, 11, false, Color3.fromRGB(185, 185, 185))
    d.Position = UDim2.new(0, 14, 0, 30)
    d.Size = UDim2.new(1, -110, 0, 26)
    d.TextWrapped = true
    d.TextYAlignment = Enum.TextYAlignment.Top
    return frame
end

local function toggle(page, heading, desc, key, onEnable)
    local frame = card(page, heading, desc)
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 74, 0, 32),
        BackgroundColor3 = Color3.fromRGB(35, 35, 40),
        Font = Enum.Font.GothamBold,
        Text = "OFF",
        TextSize = 12,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    })
    corner(btn, 9)
    btn.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        btn.Text = state[key] and "ON" or "OFF"
        btn.BackgroundColor3 = state[key]
            and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(35, 35, 40)
        btn.TextColor3 = state[key]
            and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
        setStatus(heading .. (state[key] and " activado" or " desactivado"))
        if onEnable then onEnable() end
    end)
    return btn
end

local function action(page, heading, desc, buttonText, fn)
    local frame = card(page, heading, desc)
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 86, 0, 32),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        Text = buttonText,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
    })
    corner(btn, 9)
    btn.MouseButton1Click:Connect(function()
        local result = fn()
        if type(result) == "string" then setStatus(result) end
    end)
    return btn
end

-- Inicio
local gamePhoto = mk("Frame", pages.Inicio, {
    Size = UDim2.new(1, 0, 0, 120),
    BackgroundColor3 = Color3.fromRGB(16, 16, 19),
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
})
corner(gamePhoto, 12)
local photo = mk("ImageLabel", gamePhoto, {
    Position = UDim2.new(0, 12, 0, 12),
    Size = UDim2.new(0, 96, 0, 96),
    BackgroundTransparency = 1,
    Image = "rbxthumb://type=GameIcon&id=10777966915&w=150&h=150",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(photo, 10)
local gName = label(gamePhoto, "Huss For Eggs", 17, true)
gName.Position = UDim2.new(0, 122, 0, 16)
gName.Size = UDim2.new(1, -134, 0, 24)
local gDesc = label(gamePhoto,
    "Pelea con los guardias, roba el huevo, corre a tu base y eclosiona mascotas que dan dinero.",
    12, false, Color3.fromRGB(200, 200, 200))
gDesc.Position = UDim2.new(0, 122, 0, 44)
gDesc.Size = UDim2.new(1, -134, 0, 52)
gDesc.TextWrapped = true
gDesc.TextYAlignment = Enum.TextYAlignment.Top

local statsCard = card(pages.Inicio, "Tus stats en vivo", "Cash, Speed y Huss se actualizan solos.")
local statsValue = label(statsCard, "...", 13, true)
statsValue.Position = UDim2.new(0, 14, 0, 38)
statsValue.Size = UDim2.new(1, -28, 0, 20)
task.spawn(function()
    while gui.Parent do
        statsValue.Text = "Cash $" .. tostring(leaderNumber("Cash"))
            .. "  |  Speed " .. tostring(leaderNumber("Speed"))
            .. "  |  Huss " .. tostring(leaderNumber("Huss"))
            .. "  |  Peleas " .. state.fights
            .. "  |  Entregados " .. state.delivered
        task.wait(1)
    end
end)

toggle(pages.Inicio, "SMART FARM completo",
    "Entrena, busca el mejor huevo que puedes ganar, lo gana, regresa, equipa y repite solo.",
    "smartFarm", function() startLoop("smartFarm", loopSmartFarm) end)
action(pages.Inicio, "Parar todo", "Apaga todos los autos de una vez.", "PARAR",
    function()
        for key in pairs(state) do
            if type(state[key]) == "boolean" then state[key] = false end
        end
        clearEsp()
        return "Todo apagado (reabre el script para toggles en OFF)"
    end)
action(pages.Inicio, "Diagnostico", "Copia remotes, zonas y stats reales para ajustar el script.",
    "COPIAR", diagnostic)
action(pages.Inicio, "Regresar a la base", "Teleport a la zona segura (SafeStrip).",
    "IR", function()
        local _, _, root = characterParts()
        if root and teleport(safeStripCFrame(root.CFrame)) then
            return "De regreso en la zona segura"
        end
        return "No encontre la zona segura"
    end)

-- Huss
toggle(pages.Huss, "Auto Huss fuerte",
    "BattleTap con golpe maximo cada frame, solo. Para entrenar y pelear.",
    "autoHuss", function() startLoop("autoHuss", loopAutoHuss) end)
toggle(pages.Huss, "Bonus de entrenamiento x2",
    "Activa solo el boton X2 de la cancha cuando aparezca.",
    "trainBonus", function()
        startLoop("trainBonus", function()
            loopSimple("trainBonus", 0.5, trainBonusOnce)
        end)
    end)

toggle(pages.Robar, "Auto Ganar Huevos",
    "BattleTap FUERTE solo: le ganas el huevo al guardia o al jugador que te lo dispute.",
    "autoWin", function() startLoop("autoWin", loopAutoWin) end)

action(pages.Robar, "Objetivo del huevo",
    "Mejor que puedo ganar / Mejor Appeal / Zona elegida. Toca para cambiar.",
    "CAMBIAR", function()
        state.targetMode = state.targetMode % 3 + 1
        local names = { "Mejor que puedo ganar", "Mejor Appeal", "Zona elegida" }
        return "Objetivo: " .. names[state.targetMode]
    end)
toggle(pages.Robar, "Auto Golpear con bate",
    "Busca al jugador mas cercano, se le pega y le da con el bate (Swing) solo.",
    "autoHit", function() startLoop("autoHit", loopAutoHit) end)
toggle(pages.Robar, "Auto Candy Canes",
    "Recoge solo los candy canes del evento Xmas que haya en el mapa.",
    "autoCanes", function() startLoop("autoCanes", loopAutoCanes) end)
action(pages.Robar, "Ir al mejor huevo",
    "Teleport al huevo objetivo segun tu modo, sin robar solo.", "IR",
    function()
        local model, zone = bestEgg()
        local cf = model and objectCFrame(model)
        if cf and teleport(cf * CFrame.new(0, 3, 4)) then
            return "En el mejor huevo (Zone" .. tostring(zone) .. ")"
        end
        return "No encontre huevos"
    end)

-- Robar: selector de zona
local zoneCard = card(pages.Robar, "Zona para robar", "Elige Zone1 a Zone12 (mas lejos = mejores huevos).")
zoneCard.Size = UDim2.new(1, 0, 0, 112)
local zoneValue = label(zoneCard, "Zone1", 14, true)
zoneValue.AnchorPoint = Vector2.new(1, 0)
zoneValue.Position = UDim2.new(1, -12, 0, 8)
zoneValue.Size = UDim2.new(0, 70, 0, 20)
zoneValue.TextXAlignment = Enum.TextXAlignment.Right
local zoneBtns = {}
for n = 1, 12 do
    local col = (n - 1) % 6
    local row = math.floor((n - 1) / 6)
    local btn = mk("TextButton", zoneCard, {
        Position = UDim2.new(0, 14 + col * 52, 0, 40 + row * 34),
        Size = UDim2.new(0, 46, 0, 28),
        BackgroundColor3 = n == 1 and Color3.fromRGB(255, 255, 255)
            or Color3.fromRGB(35, 35, 40),
        Font = Enum.Font.GothamBold,
        Text = tostring(n),
        TextSize = 12,
        TextColor3 = n == 1 and Color3.fromRGB(0, 0, 0)
            or Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    })
    corner(btn, 8)
    zoneBtns[n] = btn
    btn.MouseButton1Click:Connect(function()
        state.zone = n
        zoneValue.Text = "Zone" .. n
        for i, b in ipairs(zoneBtns) do
            b.BackgroundColor3 = i == n and Color3.fromRGB(255, 255, 255)
                or Color3.fromRGB(35, 35, 40)
            b.TextColor3 = i == n and Color3.fromRGB(0, 0, 0)
                or Color3.fromRGB(255, 255, 255)
        end
        setStatus("Zona elegida: Zone" .. n .. " (" .. #eggModels(n) .. " huevos)")
    end)
end

toggle(pages.Robar, "Auto Robar",
    "Teleport al huevo, BattleTap fuerte mientras lo agarra y regresa a la zona segura.",
    "autoSteal", function() startLoop("autoSteal", loopAutoSteal) end)
toggle(pages.Robar, "ESP de huevos",
    "Marca en blanco los huevos de todas las zonas, a traves de paredes.",
    "esp", function() startLoop("esp", loopEsp) end)
action(pages.Robar, "Ir a un huevo de la zona",
    "Teleport a un huevo al azar de la zona elegida, sin robar solo.",
    "IR", function()
        local models = eggModels(state.zone)
        if #models == 0 then return "No hay huevos en Zone" .. state.zone end
        local cf = objectCFrame(models[math.random(1, #models)])
        if cf and teleport(cf * CFrame.new(0, 3, 4)) then
            return "En Zone" .. state.zone
        end
        return "No pude ir a Zone" .. state.zone
    end)

-- Mejoras
toggle(pages.Mejoras, "Equipar lo mejor",
    "EquipBest solo, cada segundo pone tus mejores mascotas.",
    "equipBest", function()
        startLoop("equipBest", function()
            loopSimple("equipBest", 1, function() callRemote("EquipBest") end)
        end)
    end)
toggle(pages.Mejoras, "Mejorar todo",
    "Compra solo las mejoras de cancha (Court) y corral (Pen) con SignBuy.",
    "upgradeAll", function()
        startLoop("upgradeAll", function()
            loopSimple("upgradeAll", 0.5, function()
                callRemote("SignBuy", "Court")
                callRemote("SignBuy", "Pen")
            end)
        end)
    end)
toggle(pages.Mejoras, "Auto Rebirth",
    "Rebirth solo en cuanto el juego lo permita. Ojo: reinicia tu progreso.",
    "autoRebirth", function()
        startLoop("autoRebirth", function()
            loopSimple("autoRebirth", 1, function() callRemote("Rebirth") end)
        end)
    end)

-- Extras (fase 2, remotes del diagnostico real de Brandon)
local function claimAll()
    local done = 0
    for _, name in ipairs({ "OfflineClaim", "DailyClaim", "FreeGiftClaim",
        "IndexClaimAll", "ClaimFreeAnimal" }) do
        if callRemote(name) then done = done + 1 end
    end
    return done
end

action(pages.Extras, "Reclamar todo",
    "Offline, diaria, regalo gratis, indice y animal gratis, de una vez.",
    "RECLAMAR", function()
        claimAll()
        return "Reclame todo lo disponible"
    end)
toggle(pages.Extras, "Auto Reclamar",
    "Reclama solo cada minuto todo lo de arriba.",
    "autoClaim", function()
        startLoop("autoClaim", function()
            loopSimple("autoClaim", 60, claimAll)
        end)
    end)
toggle(pages.Extras, "Auto Entrenar",
    "Train solo en la cancha para subir Huss sin driblar a mano.",
    "autoTrain", function()
        startLoop("autoTrain", function()
            loopSimple("autoTrain", 0.2, function()
                callRemote("Train")
                callRemote("Bounce")
            end)
        end)
    end)
toggle(pages.Extras, "Auto Reclamar Batalla",
    "BattleClaim solo: reclama el huevo ganado en cuanto se pueda.",
    "autoBattleClaim", function()
        startLoop("autoBattleClaim", function()
            loopSimple("autoBattleClaim", 0.5, function()
                callRemote("BattleClaim")
            end)
        end)
    end)
action(pages.Extras, "Comprar Speed +1 / +5 / +10",
    "Toca para cambiar la cantidad entre +1, +5 y +10 (gasta Cash al comprar).",
    "CANTIDAD", function()
        state.buyAmount = state.buyAmount == 1 and 5
            or (state.buyAmount == 5 and 10 or 1)
        return "Cantidad de Speed: +" .. state.buyAmount
    end)
action(pages.Extras, "Comprar Speed ahora",
    "BuySpeed con la cantidad elegida, manual. Revisa si subio tu Speed.",
    "COMPRAR", function()
        if callRemote("BuySpeed", state.buyAmount) then
            return "BuySpeed(+" .. state.buyAmount .. ") enviado, revisa tu Speed"
        end
        return "No encontre BuySpeed"
    end)
toggle(pages.Extras, "Auto Comprar Speed",
    "Compra solo Speed con la cantidad elegida cada 2 segundos (gasta Cash).",
    "autoBuySpeed", function()
        startLoop("autoBuySpeed", function()
            loopSimple("autoBuySpeed", 2, function()
                callRemote("BuySpeed", state.buyAmount)
            end)
        end)
    end)
action(pages.Extras, "Teleport: Tienda Speed", "Busca el letrero/tienda de Speed en el mapa.",
    "IR", function() return teleportToNamed({ "speedshop", "speed shop", "buyspeed" }, "tienda Speed") end)
action(pages.Extras, "Teleport: Rebirth", "Busca el punto de Rebirth en el mapa.",
    "IR", function() return teleportToNamed({ "rebirth" }, "Rebirth") end)
action(pages.Extras, "Teleport: Mutate / Aura", "Busca Mutate o Aura en el mapa.",
    "IR", function() return teleportToNamed({ "mutate", "aura" }, "Mutate/Aura") end)
action(pages.Extras, "Teleport: Mi corral / cancha", "Busca tu Pen o tu Court en el mapa.",
    "IR", function() return teleportToNamed({ "mypen", "mycourt", "pen", "court" }, "corral/cancha") end)
action(pages.Extras, "Diagnostico 2",
    "Copia huevos/mascotas/backpack reales para auto eclosionar y vender seguro.",
    "COPIAR", diagnostic)

-- Jugador
local function slider(page, heading, desc, key, minValue, maxValue, step, onKey)
    local frame = card(page, heading, desc)
    local value = label(frame, tostring(state[key]), 14, true)
    value.AnchorPoint = Vector2.new(1, 0.5)
    value.Position = UDim2.new(1, -12, 0.5, 0)
    value.Size = UDim2.new(0, 44, 0, 24)
    value.TextXAlignment = Enum.TextXAlignment.Right
    local function stepBtn(text, xOffset, delta)
        local btn = mk("TextButton", frame, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, xOffset, 0.5, 0),
            Size = UDim2.new(0, 32, 0, 32),
            BackgroundColor3 = Color3.fromRGB(35, 35, 40),
            Font = Enum.Font.GothamBold,
            Text = text,
            TextSize = 16,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
        })
        corner(btn, 8)
        btn.MouseButton1Click:Connect(function()
            state[key] = math.clamp(state[key] + delta, minValue, maxValue)
            value.Text = tostring(state[key])
            if state[onKey] then applyMovement() end
        end)
    end
    stepBtn("-", -96, -step)
    stepBtn("+", -60, step)
end

toggle(pages.Jugador, "Velocidad", "WalkSpeed a tu gusto (el juego puede regresarla).",
    "speedOn", applyMovement)
slider(pages.Jugador, "Valor de velocidad", "Normal del juego: 16.", "speed", 16, 200, 4, "speedOn")
toggle(pages.Jugador, "Salto", "JumpPower a tu gusto (normal: 50).", "jumpOn", applyMovement)
slider(pages.Jugador, "Valor de salto", "Sube o baja el salto.", "jump", 50, 300, 10, "jumpOn")
toggle(pages.Jugador, "FPS Boost (celular)",
    "Baja sombras y calidad para que corra mas ligero en el telefono.",
    "fpsBoost", function()
        pcall(function()
            local lighting = game:GetService("Lighting")
            lighting.GlobalShadows = not state.fpsBoost
            settings().Rendering.QualityLevel = state.fpsBoost
                and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
        end)
    end)
toggle(pages.Jugador, "Anti-AFK", "No te saca por estar quieto farmeando.",
    "antiAfk", function()
        startLoop("antiAfk", function()
            while state.antiAfk do
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new(0, 0))
                end)
                waitWhile(60, "antiAfk")
            end
        end)
    end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    applyMovement()
end)

showPage("Inicio")
print("[STAR BABY] Huss For Eggs borrador cargado (sin publicar)")
