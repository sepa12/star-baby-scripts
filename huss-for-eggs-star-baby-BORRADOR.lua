-- STAR BABY | Huss For Eggs (BORRADOR, SIN ANUNCIAR)
-- Plantilla principal STAR BABY (sidebar 19% + foto de fondo + tarjetas B/N).
-- NO anunciar ni meter al hub hasta que Brandon lo pruebe y le guste.
-- PlaceId 116567001489742 | universe 10777966915 | Natrix Games
--
-- SOLO opciones reales/verificadas (2026-12-19, correccion de Brandon:
-- 'pon cosas que ayuden tampoco no inventes cosas que no se puedan'):
--   Del script publico legible que ya esta en el hub (solo referencia
--   de nombres/argumentos, implementacion propia):
--     BattleTap(math.huge)          = ganar la pelea del huevo
--     Workspace.Game.Eggs.Zone1..12 = huevos con ProximityPrompt
--     Workspace.Map.Lobby.SafeStrip = regreso a la zona segura
--     EquipBest()                   = equipar mejores mascotas
--     SignBuy("Court")/("Pen")      = mejorar cancha y corral
--     Rebirth()                     = rebirth (reinicia progreso)
--     PlayerGui.HussCourtX2.Root.X2 = boton bonus x2 de la cancha
--   Del diagnostico real de Brandon: leaderstats Cash/Speed/Huss.
--   Genericos del cliente: ESP (Highlight), WalkSpeed/JumpPower,
--   Anti-AFK. El juego puede regresar la velocidad.
-- SIN BOTS (orden Brandon 2026-12-19: 'quitabas todos los
-- botes, solamente dejas lo del eventos, lo del admin etc'):
-- fuera AUTO FARM, Auto Robar, Auto Huss, Auto Ganar, zona
-- automatica y los autos de Admin/Mejoras. Queda manual:
-- lista de huevos con ROBAR (una vez: va, gana la pelea con
-- BattleTap fuerte, lo lleva al corral y equipa lo mejor),
-- eventos/admin, mejoras y jugador basico. PlaceEgg/OpenEgg/
-- PlacePet NO se llaman:
-- existen en el diagnostico pero sus argumentos no estan
-- verificados y llamarlos a ciegas podria perder mascotas.
-- QUITADO por inventado/no comprobado: mejor huevo por Appeal,
-- bate automatico, comprar Speed +5/+10, teleports por nombre
-- y FPS Boost.
-- EVENTOS (orden Brandon 2026-12-19: 'pon algo como para los
-- eventos, mira otros videos'): otros scripts del juego
-- (Voidex/Arsenic) anuncian Auto Xmas Candy Canes y Auto Claim
-- (Daily/Index/Offline/Free Gift/Free Animal). Implementacion
-- propia y segura (manual): busca objetos reales Candy/Cane/
-- Present en Workspace, va al mas cercano, y reclama con los
-- remotes sin argumentos del diagnostico de Brandon
-- (OfflineClaim/DailyClaim/FreeGiftClaim/IndexClaimAll/
-- ClaimFreeAnimal). Codigo HUSS verificado en guias de codigos
-- del juego (100k Cash) via RedeemCode("HUSS").
-- ADMIN (orden Brandon 2026-12-19: 'tambien los de admin, todo,
-- acomodalo como tu quieras'): pagina Admin con detector en vivo
-- del evento (GUIs reales de su diagnostico: HussAdminLive,
-- PartyGameHud, AdminKrampusHud, RedLightGreenLightUI,
-- CaptureTheEggUI, HotBallUI), Pedir balon (RequestBall) y
-- todo lo de eventos, manual.
-- Huevos: lista de TODOS los huevos con ROBAR (rojo si falta
-- Speed/Huss, con el requisito real que exponga el huevo/zona;
-- sin numeros inventados).
-- Sin probar en juego todavia: la prueba de Brandon manda.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local state = {
    zone = 1,
    esp = false,
    eventEsp = false,
    speedOn = false,
    jumpOn = false,
    antiAfk = false,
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
    local map = Workspace:FindFirstChild("Map")
    local lobby = map and map:FindFirstChild("Lobby")
    local strip = (lobby and lobby:FindFirstChild("SafeStrip"))
        or Workspace:FindFirstChild("SafeStrip", true)
    local cf = strip and objectCFrame(strip)
    if cf then return cf * CFrame.new(0, 4, 0) end
    return fallback
end

local function teleport(cf)
    local _, hum, root = characterParts()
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

-- Prompts de entrega cerca del jugador al llegar a la base/corral.
-- Solo busca en Map (Lobby/SafeStrip), no en todo el Workspace.
local function triggerBasePrompts(radius)
    local _, _, root = characterParts()
    local map = Workspace:FindFirstChild("Map")
    if not root or not map then return 0 end
    local count = 0
    for _, desc in ipairs(map:GetDescendants()) do
        if desc:IsA("ProximityPrompt") and desc.Enabled then
            local parent = desc.Parent
            local pos = nil
            if parent and parent:IsA("BasePart") then
                pos = parent.Position
            elseif parent and parent:IsA("Attachment") then
                pos = parent.WorldPosition
            end
            if pos and (pos - root.Position).Magnitude <= radius then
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

local function leaderText(name)
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    local v = stats and stats:FindFirstChild(name)
    if not v then return "0" end
    return tostring(v.Value)
end


-- Numero real de leaderstats (puede venir como "716.1K" o numero).
local function leaderNumber(name)
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    local v = stats and stats:FindFirstChild(name)
    if not v then return 0 end
    if type(v.Value) == "number" then return v.Value end
    local text = tostring(v.Value):gsub("[%$%,]", "")
    local num, suffix = text:match("^([%d%.]+)([KMBT]?)$")
    if not num then return tonumber(text) or 0 end
    local mult = { K = 1e3, M = 1e6, B = 1e9, T = 1e12 }
    return (tonumber(num) or 0) * (mult[suffix] or 1)
end

-- Requisitos reales que el huevo exponga (atributos/valores/texto
-- tipo "82.7M Huss"). Si el juego no expone nada, devuelve nil y
-- manda el aprendizaje por entrega/fallo, sin inventar numeros.
local function eggRequirements(model)
    local hussReq, speedReq = nil, nil
    local function consider(key, value)
        if type(value) ~= "number" then return end
        local k = tostring(key):lower()
        if k:find("huss") or k:find("appeal") or k:find("power") then
            hussReq = math.max(hussReq or 0, value)
        elseif k:find("speed") then
            speedReq = math.max(speedReq or 0, value)
        end
    end
    local ok, attrs = pcall(function() return model:GetAttributes() end)
    if ok and attrs then
        for k, v in pairs(attrs) do consider(k, v) end
    end
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("NumberValue") or desc:IsA("IntValue") then
            consider(desc.Name, desc.Value)
        elseif desc:IsA("TextLabel") then
            local mult = { K = 1e3, M = 1e6, B = 1e9, T = 1e12 }
            local num, suffix = desc.Text:match(
                "([%d%.]+)([KMBT]?)%s*[Hh]uss")
            if num then
                consider("huss", (tonumber(num) or 0) * (mult[suffix] or 1))
            end
            local snum, ssuffix = desc.Text:match(
                "([%d%.]+)([KMBT]?)%s*[Ss]peed")
            if not snum then
                snum, ssuffix = desc.Text:match(
                    "[Ss]peed[^%d]*([%d%.]+)([KMBT]?)")
            end
            if snum then
                consider("speed", (tonumber(snum) or 0) * (mult[ssuffix] or 1))
            end
        end
    end
    return hussReq, speedReq
end

-- Speed que pide la zona si el folder lo expone en atributos/valores.
local function zoneSpeedRequirement(n)
    local folder = zoneFolder(n)
    if not folder then return nil end
    local req = nil
    local ok, attrs = pcall(function() return folder:GetAttributes() end)
    if ok and attrs then
        for k, v in pairs(attrs) do
            if type(v) == "number" and tostring(k):lower():find("speed") then
                req = math.max(req or 0, v)
            end
        end
    end
    for _, child in ipairs(folder:GetChildren()) do
        if (child:IsA("NumberValue") or child:IsA("IntValue"))
            and child.Name:lower():find("speed") then
            req = math.max(req or 0, child.Value)
        end
    end
    return req
end

local function formatReq(value)
    if not value then return "?" end
    local units = { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
    for _, u in ipairs(units) do
        if value >= u[1] then
            local text = string.format("%.1f", value / u[1])
            text = text:gsub("%.0$", "")
            return text .. u[2]
        end
    end
    return tostring(math.floor(value))
end

-- Nombre visible del huevo: el del modelo, o el texto de su letrero.
local function eggDisplayName(model)
    local name = tostring(model.Name)
    if name ~= "Model" and name ~= "Egg" and name ~= "Part" then
        return name
    end
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("TextLabel") and desc.Text ~= ""
            and not desc.Text:match("[%d%.]+[KMBT]?%s*[Hh]uss")
            and not desc.Text:match("[Ss]peed") then
            return desc.Text
        end
    end
    return "Huevo"
end

-- ---------- loops (solo lo verificado) ----------
local statusCallback = nil
local function setCycleStatus(text)
    if statusCallback then pcall(statusCallback, text) end
end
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

-- BattleTap fuerte: golpe maximo para ganarle el huevo al guardia o
-- al jugador que dispute el mismo huevo (Brandon: 'que les gane yo
-- los huevos'). Argumento verificado en el script legible del hub.
local trainBonusOnce -- definido abajo, boton Bonus x2 en Mejoras
local function fireBattleTapStrong()
    return callRemote("BattleTap", math.huge)
end

-- ROBAR un huevo especifico de la lista (boton ROBAR por huevo):
-- va, gana la pelea, lo lleva al corral y equipa lo mejor, una vez.
local stealingOne = false
local function stealSpecificEgg(model, zoneN)
    if stealingOne then
        setCycleStatus("Ya estoy robando un huevo, espera")
        return
    end
    if not model or not model.Parent then
        setCycleStatus("Ese huevo ya no esta, actualiza la lista")
        return
    end
    stealingOne = true
    task.spawn(function()
        local ok, err = pcall(function()
            local _, _, root = characterParts()
            local cf = objectCFrame(model)
            if not root or not cf then
                setCycleStatus("No pude ir por ese huevo")
                return
            end
            local fallback = root.CFrame
            local dest = cf * CFrame.new(0, 3, 4)
            setCycleStatus("Robando " .. eggDisplayName(model)
                .. " (Zone" .. zoneN .. ")...")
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
            triggerPromptsNear(model, 5)
            setCycleStatus("Ganando la pelea por "
                .. eggDisplayName(model) .. "...")
            local start = os.clock()
            while os.clock() - start < 17 do
                fireBattleTapStrong()
                task.wait(0.05)
            end
            triggerPromptsNear(model, 5)
            task.wait(0.4)
            hold:Disconnect()
            setCycleStatus("Llevandolo al corral...")
            teleport(safeStripCFrame(fallback))
            task.wait(1)
            triggerBasePrompts(12)
            task.wait(0.8)
            callRemote("EquipBest")
            setCycleStatus("Huevo entregado en el corral")
        end)
        stealingOne = false
        if not ok then warn("[STAR BABY Huss] " .. tostring(err)) end
    end)
end

trainBonusOnce = function()
    local gui = playerGui:FindFirstChild("HussCourtX2")
    if not gui then return end
    local rootFrame = gui:FindFirstChild("Root")
    if rootFrame and rootFrame:IsA("GuiObject") and not rootFrame.Visible then
        return
    end
    local target = (rootFrame and rootFrame:FindFirstChild("X2"))
        or gui:FindFirstChild("X2", true)
    if not target then return end
    local btn = target:IsA("GuiButton") and target
        or target:FindFirstChildWhichIsA("GuiButton", true)
    if btn and btn.Visible and btn.Active then
        pcall(function()
            if type(firesignal) == "function" then
                firesignal(btn.MouseButton1Click)
                firesignal(btn.Activated)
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

-- ---------- eventos (solo objetos/remotes reales) ----------
local EVENT_WORDS = { "candy", "cane", "present", "gift" }
local function isEventObject(obj)
    local name = string.lower(obj.Name)
    for _, word in ipairs(EVENT_WORDS) do
        if string.find(name, word, 1, true) then return true end
    end
    return false
end

-- Objetos del evento que de verdad esten en el mapa (modelos o
-- partes sueltas, fuera de las zonas de huevos y de personajes).
local function eventObjects()
    local out, seen = {}, {}
    for _, desc in ipairs(Workspace:GetDescendants()) do
        if (desc:IsA("Model") or desc:IsA("BasePart"))
            and isEventObject(desc) then
            local top = desc
            while top.Parent and top.Parent ~= Workspace
                and not top.Parent:IsA("Folder") do
                top = top.Parent
            end
            local cf = objectCFrame(top)
            local gameFolder = Workspace:FindFirstChild("Game")
            local inEggs = gameFolder and top:IsDescendantOf(gameFolder)
            local inCharacter = false
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr.Character and top:IsDescendantOf(plr.Character) then
                    inCharacter = true
                    break
                end
            end
            if cf and not seen[top] and not inEggs and not inCharacter then
                seen[top] = true
                out[#out + 1] = { obj = top, cf = cf }
            end
        end
    end
    return out
end

local function nearestEventObject()
    local _, _, root = characterParts()
    local best, bestDist = nil, math.huge
    for _, item in ipairs(eventObjects()) do
        local dist = root and (item.cf.Position - root.Position).Magnitude or 0
        if dist < bestDist then best, bestDist = item, dist end
    end
    return best
end

local function clearEventEsp()
    for _, item in ipairs(eventObjects()) do
        local hl = item.obj:FindFirstChild("StarBabyEventEsp")
        if hl then hl:Destroy() end
    end
end

local function loopEventEsp()
    while state.eventEsp do
        for _, item in ipairs(eventObjects()) do
            if not item.obj:FindFirstChild("StarBabyEventEsp") then
                local hl = Instance.new("Highlight")
                hl.Name = "StarBabyEventEsp"
                hl.FillColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.6
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = item.obj
            end
        end
        task.wait(1)
    end
    clearEventEsp()
end

-- Reclamos sin argumentos: nombres reales del diagnostico de
-- Brandon, los mismos que anuncian los otros scripts.
local function claimAllOnce()
    callRemote("OfflineClaim")
    callRemote("DailyClaim")
    callRemote("FreeGiftClaim")
    callRemote("IndexClaimAll")
    callRemote("ClaimFreeAnimal")
end

-- ---------- admin / eventos en vivo ----------
-- Detector: lee las GUIs reales del juego (diagnostico de Brandon).
-- Si una esta visible, ese admin/evento esta activo ahorita.
local EVENT_GUIS = {
    { "HussAdminLive", "Admin Abuse en vivo" },
    { "PartyGameHud", "Party Game" },
    { "AdminKrampusHud", "Krampus (Admin)" },
    { "RedLightGreenLightUI", "Red Light Green Light" },
    { "CaptureTheEggUI", "Capture The Egg" },
    { "HotBallUI", "Hot Ball" },
}
local function activeEventName()
    for _, pair in ipairs(EVENT_GUIS) do
        local g = playerGui:FindFirstChild(pair[1])
        if g and g:IsA("GuiObject") and g.Visible then
            return pair[2]
        end
        if g and g:IsA("ScreenGui") and g.Enabled then
            for _, child in ipairs(g:GetChildren()) do
                if child:IsA("GuiObject") and child.Visible then
                    return pair[2]
                end
            end
        end
    end
    return nil
end

local function diagnostic()
    local lines = { "STAR BABY Huss diagnostico", "PlaceId " .. tostring(game.PlaceId) }
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    lines[#lines + 1] = "Remotes:"
    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            lines[#lines + 1] = "  " .. child.Name .. " (" .. child.ClassName .. ")"
        end
    end
    lines[#lines + 1] = "Zonas de huevos:"
    for n = 1, 12 do
        lines[#lines + 1] = "  Zone" .. n .. ": " .. #eggModels(n) .. " modelos"
    end
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    lines[#lines + 1] = "Ejemplo huevo por zona (atributos/texto):"
    for n = 1, 12 do
        local models = eggModels(n)
        if #models > 0 then
            local m = models[1]
            local parts = { "  Zone" .. n .. " " .. m.Name }
            local okA, attrs = pcall(function() return m:GetAttributes() end)
            if okA and attrs then
                for k, v in pairs(attrs) do
                    parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
                end
            end
            for _, desc in ipairs(m:GetDescendants()) do
                if desc:IsA("TextLabel") and desc.Text ~= "" then
                    parts[#parts + 1] = "texto:" .. desc.Text
                elseif desc:IsA("NumberValue") or desc:IsA("IntValue") then
                    parts[#parts + 1] = desc.Name .. "=" .. tostring(desc.Value)
                end
            end
            lines[#lines + 1] = table.concat(parts, " | ")
        end
    end
    lines[#lines + 1] = "leaderstats:"
    if stats then
        for _, child in ipairs(stats:GetChildren()) do
            lines[#lines + 1] = "  " .. child.Name .. " = " .. tostring(child.Value)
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
local gameLbl = label(sidebar, "Huss For Eggs", 11, false, Color3.fromRGB(170, 170, 170))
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
-- 5 paginas; el menu tiene scroll y nunca se sale del panel.
local navNames = { "Inicio", "Huevos", "Admin", "Mejoras", "Jugador" }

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

local title = label(content, "Huss For Eggs", 16, true)
title.Position = UDim2.new(0, 18, 0, 14)
title.Size = UDim2.new(1, -90, 0, 22)
local status = label(content, "Borrador - sin anunciar", 11, false,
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
    clearEventEsp()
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
    title.Text = name == "Inicio" and "Huss For Eggs" or name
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

local toggleButtons = {}
local function paintToggle(btn, on)
    btn.Text = on and "ON" or "OFF"
    btn.BackgroundColor3 = on
        and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(35, 35, 40)
    btn.TextColor3 = on
        and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
end

local function toggle(page, heading, desc, key, onEnable)
    local frame = card(page, heading, desc)
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 64, 0, 32),
        BackgroundColor3 = Color3.fromRGB(35, 35, 40),
        Font = Enum.Font.GothamBold,
        Text = "OFF",
        TextSize = 12,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    })
    corner(btn, 9)
    toggleButtons[key] = btn
    btn.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        paintToggle(btn, state[key])
        setStatus(heading .. (state[key] and " activado" or " desactivado"))
        if onEnable then onEnable() end
    end)
    return btn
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
cardOrder = cardOrder + 1
local gamePhoto = mk("Frame", pages.Inicio, {
    LayoutOrder = cardOrder,
    Size = UDim2.new(1, -8, 0, 92),
    BackgroundColor3 = Color3.fromRGB(16, 16, 19),
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(gamePhoto, 12)
local photo = mk("ImageLabel", gamePhoto, {
    Position = UDim2.new(0, 10, 0, 10),
    Size = UDim2.new(0, 72, 0, 72),
    BackgroundTransparency = 1,
    Image = "rbxthumb://type=GameIcon&id=10777966915&w=150&h=150",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(photo, 10)
local gName = label(gamePhoto, "Huss For Eggs", 16, true)
gName.Position = UDim2.new(0, 94, 0, 12)
gName.Size = UDim2.new(1, -106, 0, 22)
local gDesc = label(gamePhoto,
    "Roba huevos, gana la pelea y regresa a tu base.",
    12, false, Color3.fromRGB(200, 200, 200))
gDesc.Position = UDim2.new(0, 94, 0, 38)
gDesc.Size = UDim2.new(1, -106, 0, 40)
gDesc.TextWrapped = true
gDesc.TextTruncate = Enum.TextTruncate.None
gDesc.TextYAlignment = Enum.TextYAlignment.Top

local statsCard = card(pages.Inicio, "Tus stats", "", 66)
local statsValue = label(statsCard, "...", 13, true)
statsValue.Position = UDim2.new(0, 12, 0, 32)
statsValue.Size = UDim2.new(1, -24, 0, 20)
task.spawn(function()
    while gui.Parent do
        statsValue.Text = "Cash " .. leaderText("Cash")
            .. "  |  Speed " .. leaderText("Speed")
            .. "  |  Huss " .. leaderText("Huss")
        task.wait(1)
    end
end)

local eventCard = card(pages.Inicio, "Admin / evento ahora", "", 66)
local eventValue = label(eventCard, "Revisando...", 13, true)
eventValue.Position = UDim2.new(0, 12, 0, 32)
eventValue.Size = UDim2.new(1, -24, 0, 20)
task.spawn(function()
    while gui.Parent do
        local name = activeEventName()
        eventValue.Text = name and ("Activo: " .. name)
            or "Ninguno activo ahorita"
        task.wait(1)
    end
end)

action(pages.Inicio, "Apagar todo", "Apaga ESP, velocidad, salto y Anti-AFK.", "APAGAR",
    function()
        for key, btn in pairs(toggleButtons) do
            state[key] = false
            paintToggle(btn, false)
        end
        clearEsp()
        clearEventEsp()
        return "Todo apagado"
    end)
action(pages.Inicio, "Regresar a la base", "Teleport a la zona segura.", "IR",
    function()
        local _, _, root = characterParts()
        if root and teleport(safeStripCFrame(root.CFrame)) then
            return "De regreso en la zona segura"
        end
        return "No encontre la zona segura"
    end)
action(pages.Inicio, "Diagnostico", "Copia datos reales para ajustar el script.",
    "COPIAR", diagnostic)

-- ---------- Huevos ----------
local zoneCard = card(pages.Huevos, "Zona para robar",
    "Elige la zona o roba directo de la lista de abajo.", 118)
local zoneValue = label(zoneCard, "Zone1", 14, true)
zoneValue.AnchorPoint = Vector2.new(1, 0)
zoneValue.Position = UDim2.new(1, -10, 0, 7)
zoneValue.Size = UDim2.new(0, 64, 0, 20)
zoneValue.TextXAlignment = Enum.TextXAlignment.Right
-- Botones de zona en escala: 6 por fila siempre caben a lo ancho.
local zoneGrid = mk("Frame", zoneCard, {
    Position = UDim2.new(0, 10, 0, 44),
    Size = UDim2.new(1, -20, 0, 64),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
})
local zoneBtns = {}
for n = 1, 12 do
    local col = (n - 1) % 6
    local row = math.floor((n - 1) / 6)
    local btn = mk("TextButton", zoneGrid, {
        Position = UDim2.new(col / 6, 3, 0, row * 34),
        Size = UDim2.new(1 / 6, -6, 0, 28),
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
        setStatus("Zone" .. n .. ": " .. #eggModels(n) .. " huevos")
    end)
end

action(pages.Huevos, "Ir a un huevo de la zona",
    "Teleport a un huevo de la zona elegida.", "IR",
    function()
        local models = eggModels(state.zone)
        if #models == 0 then return "No hay huevos en Zone" .. state.zone end
        local cf = objectCFrame(models[math.random(1, #models)])
        if cf and teleport(cf * CFrame.new(0, 3, 4)) then
            return "En Zone" .. state.zone
        end
        return "No pude ir a Zone" .. state.zone
    end)
toggle(pages.Huevos, "ESP de huevos",
    "Marca en blanco los huevos de todas las zonas.",
    "esp", function() startLoop("esp", loopEsp) end)

-- ---------- Todos los huevos, uno por uno con ROBAR ----------
-- Brandon (2026-12-19): "en huevos pon todos los huevos y un
-- boton de robar, si no tienes tanta Speed para robarlos que le
-- aparezca en rojo que ocupa esta velocidad". Rojo = te falta
-- Speed/Huss real que el huevo o su zona exponen; si el juego no
-- expone el requisito, no se inventa: boton blanco normal.
action(pages.Huevos, "Todos los huevos",
    "Cada huevo con su boton ROBAR. En rojo el que ocupa mas Speed.",
    "ACTUALIZAR", function()
        if refreshEggList then refreshEggList(true) end
        return "Lista de huevos actualizada"
    end)
cardOrder = cardOrder + 1
local eggList = mk("Frame", pages.Huevos, {
    LayoutOrder = cardOrder,
    Size = UDim2.new(1, -8, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
})
mk("UIListLayout", eggList, {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
local eggListSignature = ""
refreshEggList = function(force)
    local mySpeed = leaderNumber("Speed")
    local myHuss = leaderNumber("Huss")
    local entries = {}
    for n = 1, 12 do
        local zoneSpeed = zoneSpeedRequirement(n)
        for _, model in ipairs(eggModels(n)) do
            local hussReq, speedReq = eggRequirements(model)
            speedReq = speedReq or zoneSpeed
            entries[#entries + 1] = {
                model = model, zone = n,
                name = eggDisplayName(model),
                hussReq = hussReq, speedReq = speedReq,
            }
        end
    end
    table.sort(entries, function(a, b)
        if a.zone ~= b.zone then return a.zone < b.zone end
        local ra = a.speedReq or a.hussReq or 0
        local rb = b.speedReq or b.hussReq or 0
        if ra ~= rb then return ra < rb end
        return a.name < b.name
    end)
    local signature = #entries .. "|" .. math.floor(mySpeed)
        .. "|" .. math.floor(myHuss)
    if not force and signature == eggListSignature then return end
    eggListSignature = signature
    for _, child in ipairs(eggList:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
    if #entries == 0 then
        local empty = label(eggList, "No se ven huevos ahorita.", 12, false,
            Color3.fromRGB(185, 185, 185))
        empty.LayoutOrder = 1
        empty.Size = UDim2.new(1, 0, 0, 24)
        return
    end
    for i, entry in ipairs(entries) do
        local faltaSpeed = entry.speedReq and entry.speedReq > mySpeed
        local faltaHuss = entry.hussReq
            and entry.hussReq > math.max(myHuss * 10, 1000)
        local rojo = faltaSpeed or faltaHuss
        local frame = mk("Frame", eggList, {
            LayoutOrder = i,
            Size = UDim2.new(1, 0, 0, 62),
            BackgroundColor3 = rojo and Color3.fromRGB(70, 14, 14)
                or Color3.fromRGB(16, 16, 19),
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        })
        corner(frame, 12)
        if rojo then
            mk("UIStroke", frame, {
                Color = Color3.fromRGB(255, 60, 60),
                Thickness = 1, Transparency = 0.25,
            })
        end
        local h = label(frame, entry.name, 14, true)
        h.Position = UDim2.new(0, 12, 0, 6)
        h.Size = UDim2.new(1, -112, 0, 20)
        local reqText = "Zone" .. entry.zone
        if entry.speedReq then
            reqText = reqText .. "  |  Ocupa " .. formatReq(entry.speedReq)
                .. " Speed (tienes " .. formatReq(mySpeed) .. ")"
        end
        if entry.hussReq then
            reqText = reqText .. "  |  " .. formatReq(entry.hussReq) .. " Huss"
        end
        if not entry.speedReq and not entry.hussReq then
            reqText = reqText .. "  |  requisito no se ve"
        end
        local d = label(frame, reqText, 11, rojo,
            rojo and Color3.fromRGB(255, 110, 110)
                or Color3.fromRGB(185, 185, 185))
        d.Position = UDim2.new(0, 12, 0, 28)
        d.Size = UDim2.new(1, -112, 0, 28)
        d.TextWrapped = true
        d.TextTruncate = Enum.TextTruncate.None
        d.TextYAlignment = Enum.TextYAlignment.Top
        local btn = mk("TextButton", frame, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.new(0, 84, 0, 34),
            BackgroundColor3 = rojo and Color3.fromRGB(200, 30, 30)
                or Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold,
            Text = "ROBAR",
            TextSize = 12,
            TextColor3 = rojo and Color3.fromRGB(255, 255, 255)
                or Color3.fromRGB(0, 0, 0),
            BorderSizePixel = 0,
        })
        corner(btn, 9)
        local model, zoneN = entry.model, entry.zone
        btn.MouseButton1Click:Connect(function()
            if faltaSpeed then
                setStatus("Ocupa " .. formatReq(entry.speedReq)
                    .. " Speed y tienes " .. formatReq(mySpeed))
            elseif faltaHuss then
                setStatus("Ocupa " .. formatReq(entry.hussReq)
                    .. " Huss, entrena mas")
            else
                stealSpecificEgg(model, zoneN)
            end
        end)
    end
end
task.spawn(function()
    while gui.Parent do
        if pages.Huevos.Visible then refreshEggList() end
        task.wait(5)
    end
end)

-- ---------- Admin / Eventos ----------
action(pages.Admin, "Que admin/evento hay",
    "Revisa en vivo si hay un admin o evento activo.", "VER",
    function()
        local name = activeEventName()
        return name and ("Activo: " .. name) or "Ninguno activo ahorita"
    end)
action(pages.Admin, "Pedir balon",
    "Pide el balon del evento Hot Ball.", "PEDIR",
    function()
        if callRemote("RequestBall") then return "Balon pedido" end
        return "No encontre el balon del evento"
    end)
action(pages.Admin, "Ir al candy/regalo mas cercano",
    "Teleport al objeto del evento mas cercano.", "IR",
    function()
        local item = nearestEventObject()
        if not item then return "No hay objetos del evento en el mapa" end
        if teleport(item.cf * CFrame.new(0, 3, 3)) then
            return "En " .. item.obj.Name
        end
        return "No pude ir al objeto del evento"
    end)
toggle(pages.Admin, "ESP del evento",
    "Marca en blanco candy canes y regalos del mapa.",
    "eventEsp", function() startLoop("eventEsp", loopEventEsp) end)
action(pages.Admin, "Reclamar todo ahora",
    "Diaria, index, offline, regalo y animal gratis de una vez.", "RECLAMAR",
    function()
        claimAllOnce()
        return "Reclamos enviados"
    end)
action(pages.Admin, "Canjear codigo HUSS",
    "Codigo del juego: 100k de Cash si todavia no lo canjeas.", "CANJEAR",
    function()
        if callRemote("RedeemCode", "HUSS") then
            return "Codigo HUSS enviado"
        end
        return "No encontre donde canjear el codigo"
    end)

-- ---------- Mejoras (manual, sin bots) ----------
action(pages.Mejoras, "Equipar lo mejor",
    "Pone tus mejores mascotas de una vez.", "EQUIPAR",
    function()
        if callRemote("EquipBest") then return "Mejores mascotas equipadas" end
        return "No pude equipar lo mejor"
    end)
action(pages.Mejoras, "Mejorar cancha y corral",
    "Compra una mejora de cancha y una de corral.", "MEJORAR",
    function()
        callRemote("SignBuy", "Court")
        callRemote("SignBuy", "Pen")
        return "Mejoras enviadas (si tienes Cash)"
    end)
action(pages.Mejoras, "Bonus x2 de la cancha",
    "Activa el boton X2 si esta en la cancha.", "ACTIVAR",
    function()
        if trainBonusOnce then trainBonusOnce() end
        return "Bonus x2 intentado"
    end)
action(pages.Mejoras, "Rebirth",
    "Ojo: reinicia tu progreso. Solo si ya quieres rebirth.", "REBIRTH",
    function()
        if callRemote("Rebirth") then return "Rebirth enviado" end
        return "No pude hacer rebirth"
    end)

-- ---------- Jugador ----------
local function slider(page, heading, desc, key, minValue, maxValue, step, onKey)
    local frame = card(page, heading, desc)
    for _, child in ipairs(frame:GetChildren()) do
        if child:IsA("TextLabel") then
            child.Size = UDim2.new(1, -136, 0, child.Size.Y.Offset)
        end
    end
    local value = label(frame, tostring(state[key]), 14, true)
    value.AnchorPoint = Vector2.new(1, 0.5)
    value.Position = UDim2.new(1, -10, 0.5, 0)
    value.Size = UDim2.new(0, 40, 0, 24)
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
    stepBtn("-", -88, -step)
    stepBtn("+", -52, step)
end

toggle(pages.Jugador, "Velocidad",
    "Corre mas rapido. El juego puede regresarla.",
    "speedOn", applyMovement)
slider(pages.Jugador, "Valor de velocidad", "Normal del juego: 16.",
    "speed", 16, 200, 4, "speedOn")
toggle(pages.Jugador, "Salto", "Salta mas alto (normal: 50).",
    "jumpOn", applyMovement)
slider(pages.Jugador, "Valor de salto", "Sube o baja el salto.",
    "jump", 50, 300, 10, "jumpOn")
toggle(pages.Jugador, "Anti-AFK", "No te saca por estar quieto.",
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
print("[STAR BABY] Huss For Eggs borrador cargado (sin anunciar)")
