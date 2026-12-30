-- STAR BABY | Come tiramisu / Eat Tiramisu!
-- Plantilla principal STAR BABY (la del hub: sidebar 19%, foto de fondo, tarjetas B/N). PlaceId 123977685808949 | GameId/universe 10782331009
-- SIN KEY. Sin probar en juego: la prueba de Brandon manda.
-- Solo y equipos: al hacer equipo el juego te manda a otro servidor
-- (reserved/sub-lugar); por eso la deteccion es por GameId, no solo
-- PlaceId, y todo se busca en vivo en el servidor donde estes
-- (tiramisu/caminadora mas cercanos a ti, sin posiciones fijas).
-- Mecanica real: comer el tiramisu gigante bocado a bocado (manos y
-- herramientas Spoon/Shovel/Drill/Claw/Vacuum); panza llena -> quemar
-- en caminadoras STROLL a ROCKET para ganar cash -> volver con hambre.
-- Mejoras de mordida/estomago/velocidad, clases, sabores, recompensa
-- diaria. Sin remotes inventados: prompts, herramientas, botones GUI
-- y objetos reales del mapa; lo que no se detecte sale como --.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local runEnv = nil
pcall(function() runEnv = getgenv and getgenv() or nil end)
if type(runEnv) ~= "table" then runEnv = _G end
runEnv.StarBabyTiramisuRun = (runEnv.StarBabyTiramisuRun or 0) + 1
local myRun = runEnv.StarBabyTiramisuRun
local function alive() return runEnv.StarBabyTiramisuRun == myRun end
for _, c in ipairs(playerGui:GetChildren()) do if c.Name == "StarBabyTiramisu" then c:Destroy() end end

local EXPECTED_GAME_ID = 10782331009
local EXPECTED_PLACE_ID = 123977685808949
local function inGame()
    return game.GameId == EXPECTED_GAME_ID or game.PlaceId == EXPECTED_PLACE_ID
end
local function serverKind()
    if game.PlaceId == EXPECTED_PLACE_ID then return "Principal/Solo" end
    if game.GameId == EXPECTED_GAME_ID then return "Equipo/Reserved" end
    return "Otro juego"
end

local state = { speed = 50, jump = 75 }
local statusText = "Listo"
local statusLabel = nil
local function setStatus(t)
    statusText = t
    if statusLabel then pcall(function() statusLabel.Text = t end) end
end
-- Config guardada (solo velocidad/salto, simple y segura)
pcall(function()
    if readfile and isfile and isfile("StarBabyTiramisu/config.txt") then
        local s = readfile("StarBabyTiramisu/config.txt")
        local sp = tonumber(string.match(s, "speed=(%d+)"))
        local jp = tonumber(string.match(s, "jump=(%d+)"))
        if sp then state.speed = math.clamp(sp, 16, 300) end
        if jp then state.jump = math.clamp(jp, 50, 300) end
    end
end)
local function saveConfig()
    pcall(function()
        if makefolder and isfolder and not isfolder("StarBabyTiramisu") then makefolder("StarBabyTiramisu") end
        if writefile then writefile("StarBabyTiramisu/config.txt", "speed=" .. state.speed .. "\njump=" .. state.jump) end
    end)
end
local function char() return LocalPlayer.Character end
local function hrp()
    local c = char(); if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart")
end
local function hum()
    local c = char(); if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end
local function low(s) return string.lower(tostring(s or "")) end
local function partPos(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok and cf then return cf.Position end
        local p = inst:FindFirstChildWhichIsA("BasePart", true)
        if p then return p.Position end
    end
    return nil
end
local function goTo(pos, yOff)
    local r = hrp(); if not r or not pos then return false end
    pcall(function()
        r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        r.CFrame = CFrame.new(pos + Vector3.new(0, yOff or 4, 0))
    end)
    return true
end
local function nameHas(inst, words)
    local n = low(inst.Name)
    for _, w in ipairs(words) do if string.find(n, w, 1, true) then return true end end
    return false
end
-- Nunca tocar portales de equipo/servidor: esos te sacan del servidor
local function isPortal(inst)
    local cur = inst
    while cur and cur ~= Workspace do
        local n = low(cur.Name)
        for _, w in ipairs({"teleport", "portal", "lobby", "reserved", "team pad", "party"}) do
            if string.find(n, w, 1, true) then return true end
        end
        cur = cur.Parent
    end
    return false
end
local function scanNearest(words, excludeWords)
    local best, bestD, r = nil, math.huge, hrp()
    if not r then return nil end
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if (inst:IsA("BasePart") or inst:IsA("Model")) and nameHas(inst, words)
            and not (excludeWords and nameHas(inst, excludeWords)) and not isPortal(inst) then
            local p = partPos(inst)
            if p then
                local d = (p - r.Position).Magnitude
                if d < bestD then best, bestD = {inst = inst, pos = p, dist = d, name = inst.Name}, d end
            end
        end
    end
    return best
end
local function firePrompt(prompt)
    if not prompt then return end
    pcall(function()
        if fireproximityprompt then fireproximityprompt(prompt)
        else prompt:InputHoldBegin(); task.wait(prompt.HoldDuration or 0.2); prompt:InputHoldEnd() end
    end)
end
local function nearestPrompt(words, maxDist)
    local best, bestD, r = nil, maxDist or 45, hrp()
    if not r then return nil end
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ProximityPrompt") and not isPortal(inst) then
            local txt = low(inst.ActionText) .. " " .. low(inst.ObjectText) .. " " .. low(inst.Parent and inst.Parent.Name)
            for _, w in ipairs(words) do
                if string.find(txt, w, 1, true) then
                    local p = partPos(inst.Parent)
                    if p then
                        local d = (p - r.Position).Magnitude
                        if d < bestD then best, bestD = inst, d end
                    end
                end
            end
        end
    end
    return best
end
local function guiTexts()
    local out = {}
    pcall(function()
        for _, inst in ipairs(playerGui:GetDescendants()) do
            if (inst:IsA("TextLabel") or inst:IsA("TextButton")) and inst.Visible then
                table.insert(out, {inst = inst, text = tostring(inst.Text or "")})
            end
        end
    end)
    return out
end
local function parseMoney(s)
    s = tostring(s or "")
    local num, suf = string.match(s, "%$%s*([%d%.,]+)%s*([KkMmBbTtQq]?)")
    if not num then num, suf = string.match(s, "([%d%.,]+)%s*([KkMmBbTtQq])") end
    if not num then return nil end
    local v = tonumber((string.gsub(num, ",", "")))
    if not v then return nil end
    local mult = {k = 1e3, m = 1e6, b = 1e9, t = 1e12, q = 1e15}
    return v * (mult[low(suf)] or 1)
end
local function cashValue()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        for _, v in ipairs(ls:GetChildren()) do
            local n = low(v.Name)
            if string.find(n, "cash", 1, true) or string.find(n, "money", 1, true)
                or string.find(n, "dinero", 1, true) or string.find(n, "coins", 1, true) then
                local ok, val = pcall(function() return v.Value end)
                if ok and type(val) == "number" then return val end
            end
        end
    end
    for _, t in ipairs(guiTexts()) do
        local lt = low(t.text)
        if string.find(lt, "cash", 1, true) or string.find(lt, "$", 1, true) then
            local v = parseMoney(t.text)
            if v then return v end
        end
    end
    return nil
end
local function stomachPct()
    for _, t in ipairs(guiTexts()) do
        local lt = low(t.text)
        if string.find(lt, "stomach", 1, true) or string.find(lt, "estomago", 1, true)
            or string.find(lt, "panza", 1, true) or string.find(lt, "full", 1, true)
            or string.find(lt, "lleno", 1, true) or string.find(lt, "hunger", 1, true)
            or string.find(lt, "hambre", 1, true) then
            local pct = tonumber(string.match(t.text, "(%d+)%s*%%"))
            if pct then return math.clamp(pct, 0, 100) end
            local a, b = string.match(t.text, "(%d+)%s*/%s*(%d+)")
            if a and b and tonumber(b) > 0 then return math.clamp(tonumber(a) / tonumber(b) * 100, 0, 100) end
            if string.find(lt, "full", 1, true) or string.find(lt, "lleno", 1, true) then return 100 end
        end
    end
    return nil
end
local TOOL_RANK = {vacuum = 5, aspiradora = 5, claw = 4, garra = 4, drill = 3, taladro = 3, shovel = 2, pala = 2, spoon = 1, cuchara = 1}
local function toolRank(name)
    local n = low(name)
    for w, r in pairs(TOOL_RANK) do if string.find(n, w, 1, true) then return r end end
    return 0
end
local function bestTool()
    local best, bestR = nil, 0
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local function check(container)
        if not container then return end
        for _, inst in ipairs(container:GetChildren()) do
            if inst:IsA("Tool") then
                local r = toolRank(inst.Name)
                if r > bestR then best, bestR = inst, r end
            end
        end
    end
    check(bp); check(char())
    return best
end
local function equippedTool()
    local c = char(); if not c then return nil end
    return c:FindFirstChildOfClass("Tool")
end
local function equipBest()
    local tool, h = bestTool(), hum()
    if tool and h and equippedTool() ~= tool then
        pcall(function() h:EquipTool(tool) end)
        return tool.Name
    end
    local eq = equippedTool()
    return eq and eq.Name or nil
end
local function applyMove()
    local h = hum(); if not h then return end
    if state.speedOn then pcall(function() h.WalkSpeed = state.speed end) end
    if state.jumpOn then pcall(function() h.JumpPower = state.jump; h.UseJumpPower = true end) end
end
task.spawn(function()
    while alive() do
        applyMove()
        if state.antiAfk then
            pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
        end
        task.wait(state.antiAfk and 20 or 1)
    end
end)

-- ===== Logica Eat Tiramisu (deteccion real, solo y equipos) =====
local function findTiramisu()
    return scanNearest({"tiramisu", "tiramis"}, {"shop", "tienda", "icon", "sign", "letrero"})
end
local TREAD_RANK = {rocket = 5, turbo = 4, fast = 3, run = 2, jog = 1, stroll = 0}
local function findTreadmill()
    -- La mejor caminadora detectada (ROCKET > ... > STROLL); si hay
    -- varias del mismo nivel, la mas cercana (equipos: la tuya).
    local best, bestRank, bestD, r = nil, -1, math.huge, hrp()
    if not r then return nil end
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if (inst:IsA("BasePart") or inst:IsA("Model"))
            and nameHas(inst, {"treadmill", "caminadora", "stroll", "rocket"})
            and not isPortal(inst) then
            local p = partPos(inst)
            if p then
                local rank = 0
                local n = low(inst.Name)
                for w, rk in pairs(TREAD_RANK) do if string.find(n, w, 1, true) then rank = math.max(rank, rk) end end
                local d = (p - r.Position).Magnitude
                if rank > bestRank or (rank == bestRank and d < bestD) then
                    best, bestRank, bestD = {inst = inst, pos = p, dist = d, name = inst.Name}, rank, d
                end
            end
        end
    end
    return best
end
local function eatOnce()
    equipBest()
    local prompt = nearestPrompt({"eat", "bite", "comer", "morder", "dig", "scoop"}, 50)
    if prompt then firePrompt(prompt); return true end
    local tool = equippedTool()
    if tool then pcall(function() tool:Activate() end); return true end
    return false
end
local function goEatSpot()
    local t = findTiramisu()
    if not t then return false end
    local r = hrp(); if not r then return false end
    if t.dist > 14 then
        -- Pararse al borde, del lado donde ya estas (no adentro)
        local dir = (r.Position - t.pos)
        dir = Vector3.new(dir.X, 0, dir.Z)
        if dir.Magnitude < 1 then dir = Vector3.new(0, 0, 1) end
        local spot = t.pos + dir.Unit * 10
        goTo(Vector3.new(spot.X, r.Position.Y, spot.Z), 2)
    end
    return true
end
local function goTreadmill()
    local t = findTreadmill()
    if not t then return false end
    if t.dist > 6 then goTo(t.pos, 3) end
    local prompt = nearestPrompt({"treadmill", "caminadora", "burn", "quemar", "run", "correr", "use", "usar"}, 30)
    if prompt then firePrompt(prompt) end
    return true
end
local function autoEatLoop()
    while alive() and (state.autoEat or state.autoCycle) do
        if state.autoCycle and (stomachPct() or 0) >= 95 then break end
        if goEatSpot() then
            eatOnce()
            setStatus("Auto comer: panza " .. (stomachPct() and math.floor(stomachPct()) .. "%" or "--"))
        else
            setStatus("Auto comer: no detecto el tiramisu en este servidor")
        end
        task.wait(0.35)
    end
end
local function autoTreadLoop()
    while alive() and (state.autoTread or state.autoCycle) do
        if state.autoCycle and (stomachPct() or 100) <= 5 then break end
        if goTreadmill() then
            setStatus("Auto caminadora: quemando, panza " .. (stomachPct() and math.floor(stomachPct()) .. "%" or "--"))
        else
            setStatus("Auto caminadora: no detecto caminadoras en este servidor")
        end
        task.wait(0.8)
    end
end
local function autoCycleLoop()
    while alive() and state.autoCycle do
        local pct = stomachPct()
        if pct and pct >= 95 then
            setStatus("Auto ciclo: panza llena, a la caminadora")
            autoTreadLoop()
        else
            setStatus("Auto ciclo: a comer")
            autoEatLoop()
            if stomachPct() == nil then task.wait(2) end -- sin dato de panza no ciclar a ciegas
        end
        task.wait(0.4)
    end
end
local function clickGuiButton(btn)
    local ok = false
    pcall(function()
        if firesignal then firesignal(btn.MouseButton1Click); ok = true end
    end)
    return ok
end
local UPGRADE_WORDS = {"bite", "mordida", "stomach", "estomago", "speed", "velocidad", "upgrade", "mejora"}
local function tryUpgrades()
    local cash = cashValue()
    if not cash then setStatus("Auto mejoras: no detecto tu dinero"); return end
    local bought = 0
    for _, t in ipairs(guiTexts()) do
        if t.inst:IsA("TextButton") then
            local lt = low(t.text)
            local isUpgrade = false
            for _, w in ipairs(UPGRADE_WORDS) do if string.find(lt, w, 1, true) then isUpgrade = true break end end
            local price = parseMoney(t.text)
            if isUpgrade and price and price > 0 and price <= cash then
                if clickGuiButton(t.inst) then bought = bought + 1; task.wait(0.4) end
            end
        end
    end
    setStatus(bought > 0 and ("Auto mejoras: compre " .. bought .. " mejora(s) detectada(s)")
        or "Auto mejoras: ninguna mejora con precio alcanzable detectada")
end
local function tryDaily()
    for _, t in ipairs(guiTexts()) do
        if t.inst:IsA("TextButton") then
            local lt = low(t.text)
            if (string.find(lt, "daily", 1, true) or string.find(lt, "diaria", 1, true)
                or string.find(lt, "reward", 1, true) or string.find(lt, "recompensa", 1, true))
                and (string.find(lt, "claim", 1, true) or string.find(lt, "reclamar", 1, true)
                or string.find(lt, "daily", 1, true) or string.find(lt, "diaria", 1, true)) then
                if clickGuiButton(t.inst) then setStatus("Recompensa diaria: boton detectado y tocado"); return end
            end
        end
    end
    setStatus("Recompensa diaria: no detecto el boton")
end
local function statLine()
    local cash, pct = cashValue(), stomachPct()
    local tool = equippedTool()
    local className, flavor = nil, nil
    for _, t in ipairs(guiTexts()) do
        local lt = low(t.text)
        if not className and (string.find(lt, "sweet tooth", 1, true) or string.find(lt, "tiramisu king", 1, true)
            or string.find(lt, "class", 1, true) or string.find(lt, "clase", 1, true)) and #t.text < 60
            and lt ~= "classes" and lt ~= "class" and lt ~= "clases" and lt ~= "clase" then
            className = t.text
        end
        if not flavor and (string.find(lt, "classic", 1, true) or string.find(lt, "flavor", 1, true)
            or string.find(lt, "sabor", 1, true)) and #t.text < 60 then
            flavor = t.text
        end
    end
    return "Dinero: " .. (cash and ("$" .. math.floor(cash)) or "--")
        .. "\nEstomago: " .. (pct and (math.floor(pct) .. "%") or "--")
        .. " | Herramienta: " .. (tool and tool.Name or "--")
        .. "\nClase: " .. (className or "--") .. " | Sabor: " .. (flavor or "--")
        .. "\nServidor: " .. serverKind() .. " | Estado: " .. statusText
end
local oldLighting = nil
local function setFullbright(on)
    pcall(function()
        if on then
            oldLighting = {Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd}
            Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.FogEnd = 100000
        elseif oldLighting then
            Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd = oldLighting[1], oldLighting[2], oldLighting[3]
        end
    end)
end
local function stopAll()
    state.autoCycle, state.autoEat, state.autoTread = false, false, false
    state.autoTool, state.autoUpgrade, state.autoDaily = false, false, false
    setStatus("STOP: todo apagado")
end

-- ===== UI plantilla principal STAR BABY (la del hub / Huss) =====
-- Sidebar 19% solida + foto de fondo + velo + tarjetas B/N.
-- NO es la plantilla violeta anterior (Brandon 2026-12-30:
-- "siempre mis scrips con mi plantilla de mi scrip principal").
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyTiramisu"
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

-- Fondo foto de Brandon estilo Sena + velo oscuro, igual al hub:
-- la foto va solo en el area de contenido (0.81) y su borde
-- izquierdo queda 14px bajo la sidebar para esconder el redondeo.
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

-- Barra lateral solida 19% (sin raya de color, como el hub)
local sidebar = mk("Frame", main, {
    Size = UDim2.new(0.19, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(sidebar, 18)
mk("Frame", sidebar, {
    Name = "SidebarRightFill",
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
local gameLbl = label(sidebar, "Eat Tiramisu!", 11, false, Color3.fromRGB(170, 170, 170))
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
local navNames = { "Inicio", "Auto", "Mejoras", "Teleports", "Jugador", "Sistema" }

-- Navegacion igual al principal: ScrollingFrame desde y=68,
-- botones de texto 36px, seleccionado = solo fondo pill.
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

-- Usuario fijo abajo de la sidebar, como el hub (Free - FPS)
local commName = label(sidebar, LocalPlayer.Name, 11, true)
commName.Position = UDim2.new(0, 12, 1, -36)
commName.Size = UDim2.new(1, -24, 0, 14)
local commSub = label(sidebar, "Free", 9, true, Color3.fromRGB(150, 190, 255))
commSub.Position = UDim2.new(0, 12, 1, -20)
commSub.Size = UDim2.new(1, -24, 0, 14)
do
    local frames = 0
    RunService.Heartbeat:Connect(function() frames = frames + 1 end)
    task.spawn(function()
        while alive() and commSub.Parent do
            frames = 0
            task.wait(1)
            commSub.Text = "Free - " .. tostring(frames) .. " FPS"
        end
    end)
end

-- Area de contenido (derecha, sobre la foto)
local content = mk("Frame", main, {
    Position = UDim2.new(0.19, 0, 0, 0),
    Size = UDim2.new(0.81, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})

local title = label(content, "Eat Tiramisu!", 16, true)
title.Position = UDim2.new(0, 18, 0, 14)
title.Size = UDim2.new(1, -90, 0, 22)
local status = label(content, statusText, 11, false, Color3.fromRGB(200, 200, 200))
status.Position = UDim2.new(0, 18, 0, 36)
status.Size = UDim2.new(1, -90, 0, 14)
statusLabel = status
mk("Frame", content, {
    Position = UDim2.new(0, 18, 0, 50),
    Size = UDim2.new(1, -36, 0, 1),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
})

-- Minimizar / cerrar arriba a la derecha, como el hub (— / X)
local minBtn = mk("TextButton", content, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -64, 0, 10),
    Size = UDim2.new(0, 24, 0, 24),
    BackgroundColor3 = Color3.fromRGB(25, 25, 28),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "—",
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

-- Boton flotante con el logo STAR BABY para reabrir
local floatBtn = mk("ImageButton", gui, {
    Name = "FloatBtn",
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
local function closeScript()
    stopAll()
    setFullbright(false)
    runEnv.StarBabyTiramisuRun = runEnv.StarBabyTiramisuRun + 1
    gui:Destroy()
end
closeBtn.MouseButton1Click:Connect(closeScript)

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
    title.Text = name == "Inicio" and "Eat Tiramisu!" or name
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

-- Tarjeta oscura translucida sobre la foto, igual que Huss/hub:
-- titulo 14 + descripcion 11 gris, ancho reservado para el boton.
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
    return frame, d
end

-- Boton blanco con texto negro, como las tarjetas del hub/Huss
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

-- Toggle ON blanco / OFF oscuro, como Mejoras de Huss
local togglePainters = {}
local function pageToggle(page, heading, desc, key, onChange)
    local btn
    local function paint()
        btn.Text = state[key] and "ON" or "OFF"
        btn.BackgroundColor3 = state[key]
            and Color3.fromRGB(255, 255, 255)
            or Color3.fromRGB(35, 35, 40)
        btn.TextColor3 = state[key]
            and Color3.fromRGB(0, 0, 0)
            or Color3.fromRGB(255, 255, 255)
    end
    btn = action(page, heading, desc, state[key] and "ON" or "OFF", function()
        state[key] = not state[key]
        paint()
        if onChange then task.spawn(onChange, state[key]) end
        return heading .. (state[key] and " activado" or " apagado")
    end)
    paint()
    table.insert(togglePainters, paint)
    return btn
end
local function repaintToggles()
    for _, paint in ipairs(togglePainters) do pcall(paint) end
end

-- ---------- Inicio ----------
local gameCard = card(pages.Inicio, "Eat Tiramisu!",
    "Come el tiramisu, quema en caminadora y regresa. Jala solo y en equipos.", 84)
local gamePhoto = mk("ImageLabel", gameCard, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0, 60, 0, 60),
    BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxthumb://type=GameIcon&id=10782331009&w=150&h=150",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(gamePhoto, 10)
local _, statsDesc = card(pages.Inicio, "Tus stats", "...", 84)
statsDesc.Size = UDim2.new(1, -24, 0, 48)
task.spawn(function()
    while alive() and statsDesc.Parent do
        pcall(function() statsDesc.Text = statLine() end)
        task.wait(1)
    end
end)
if not inGame() then
    card(pages.Inicio, "Ojo",
        "No detecto Eat Tiramisu en este servidor (GameId distinto). Las funciones buscan objetos reales y no inventan nada.")
else
    card(pages.Inicio, "Auto ciclo",
        "Prendelo en Auto: come hasta llenarse, quema en caminadora y regresa solo.")
end
action(pages.Inicio, "STOP", "Apaga todo lo automatico.", "STOP", function()
    stopAll(); repaintToggles()
    return "STOP: todo apagado"
end)

-- ---------- Auto ----------
pageToggle(pages.Auto, "Auto ciclo completo",
    "Come, panza llena, caminadora y regresa solo.", "autoCycle", function(on)
        if on then autoCycleLoop() end
    end)
pageToggle(pages.Auto, "Auto comer",
    "Se pone junto al tiramisu y come solo.", "autoEat", function(on)
        if on then autoEatLoop() end
    end)
pageToggle(pages.Auto, "Auto caminadora",
    "Usa la mejor caminadora detectada (ROCKET a STROLL).", "autoTread", function(on)
        if on then autoTreadLoop() end
    end)
pageToggle(pages.Auto, "Auto mejor herramienta",
    "Equipa Vacuum, Claw, Drill, Shovel o Spoon, la mejor que tengas.", "autoTool", function(on)
        while alive() and state.autoTool do
            local toolName = equipBest()
            setStatus(toolName and ("Herramienta equipada: " .. toolName) or "Sin herramienta detectada (manos)")
            task.wait(2)
        end
    end)
action(pages.Auto, "STOP", "Apaga todo lo automatico.", "STOP", function()
    stopAll(); repaintToggles()
    return "STOP: todo apagado"
end)

-- ---------- Mejoras ----------
pageToggle(pages.Mejoras, "Auto mejoras",
    "Mordida, estomago y velocidad solo si el boton y el precio se detectan y te alcanza.", "autoUpgrade", function(on)
        while alive() and state.autoUpgrade do tryUpgrades(); task.wait(5) end
    end)
pageToggle(pages.Mejoras, "Auto recompensa diaria",
    "La reclama solo si aparece el boton.", "autoDaily", function(on)
        while alive() and state.autoDaily do tryDaily(); task.wait(10) end
    end)
action(pages.Mejoras, "Mejorar ahora", "Intenta comprar mejoras una vez.", "MEJORAR", function()
    task.spawn(tryUpgrades)
end)
action(pages.Mejoras, "Reclamar recompensa", "Busca el boton de recompensa diaria.", "RECLAMAR", function()
    task.spawn(tryDaily)
end)

-- ---------- Teleports ----------
action(pages.Teleports, "Ir al tiramisu", "Te pone junto al tiramisu de este servidor.", "IR", function()
    if goEatSpot() then return "En el tiramisu" end
    return "No detecto el tiramisu"
end)
action(pages.Teleports, "Ir a caminadoras", "Te pone en la mejor caminadora detectada.", "IR", function()
    if goTreadmill() then return "En la caminadora" end
    return "No detecto caminadoras"
end)
action(pages.Teleports, "Ir a mejoras", "Busca la zona de mejoras o tienda.", "IR", function()
    local t = scanNearest({"upgrade", "mejora", "shop", "tienda"}, nil)
    if t then goTo(t.pos, 4); return "En mejoras: " .. t.name end
    return "No detecto zona de mejoras"
end)
action(pages.Teleports, "Ir al spawn", "Regresa al punto de aparicion.", "IR", function()
    local t = scanNearest({"spawnlocation", "spawn"}, {"portal", "teleport"})
    if t then goTo(t.pos, 4); return "En el spawn" end
    return "No detecto el spawn"
end)

-- ---------- Jugador ----------
pageToggle(pages.Jugador, "Velocidad",
    "Corre mas rapido con el valor de abajo. El juego puede regresarla.", "speedOn")
local function stepperCard(heading, desc, key, onKey, minV, maxV, step)
    local frame = card(pages.Jugador, heading, desc)
    local value = label(frame, tostring(state[key]), 14, true)
    value.AnchorPoint = Vector2.new(1, 0.5)
    value.Position = UDim2.new(1, -10, 0.5, 0)
    value.Size = UDim2.new(0, 36, 0, 32)
    value.TextXAlignment = Enum.TextXAlignment.Center
    local function stepBtn(text, offset, delta)
        local btn = mk("TextButton", frame, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, offset, 0.5, 0),
            Size = UDim2.new(0, 36, 0, 32),
            BackgroundColor3 = Color3.fromRGB(35, 35, 40),
            Font = Enum.Font.GothamBold,
            Text = text,
            TextSize = 16,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
        })
        corner(btn, 8)
        btn.MouseButton1Click:Connect(function()
            state[key] = math.clamp(state[key] + delta, minV, maxV)
            value.Text = tostring(state[key])
            if state[onKey] then applyMove() end
            saveConfig()
        end)
    end
    stepBtn("-", -88, -step)
    stepBtn("+", -48, step)
end
stepperCard("Valor de velocidad", "Normal del juego: 16.", "speed", "speedOn", 16, 300, 25)
pageToggle(pages.Jugador, "Salto",
    "Salta mas alto con el valor de abajo (normal: 50).", "jumpOn")
stepperCard("Valor de salto", "Normal del juego: 50.", "jump", "jumpOn", 50, 300, 25)
pageToggle(pages.Jugador, "Anti-AFK", "Que no te saque por estar quieto.", "antiAfk")
pageToggle(pages.Jugador, "Fullbright", "Quita la oscuridad.", "fullbright", function(on)
    setFullbright(on)
end)

-- ---------- Sistema ----------
card(pages.Sistema, "Eat Tiramisu! / Come tiramisu",
    "Script propio STAR BABY, SIN KEY. Solo y equipos (deteccion por GameId). Sin probar en juego todavia.", 84)
action(pages.Sistema, "Guardar config", "Guarda tu velocidad y salto.", "GUARDAR", function()
    saveConfig()
    return "Config guardada"
end)
action(pages.Sistema, "Cerrar script", "Apaga todo y cierra la ventana.", "CERRAR", function()
    closeScript()
end)

showPage("Inicio")
print("[STAR BABY] Eat Tiramisu cargado (" .. serverKind() .. ")")
