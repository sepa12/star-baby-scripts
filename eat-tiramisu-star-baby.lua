-- STAR BABY | Come tiramisu / Eat Tiramisu!
-- Plantilla DELTA X (negro/violeta). PlaceId 123977685808949 | GameId/universe 10782331009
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
            or string.find(lt, "class", 1, true) or string.find(lt, "clase", 1, true)) and #t.text < 60 then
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

-- ===== UI plantilla DELTA X (negro/violeta, sidebar, tarjetas) =====
local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyTiramisu"
gui.ResetOnSpawn = false
gui.Parent = playerGui
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 640, 0, 400)
main.Position = UDim2.new(0.5, -320, 0.5, -200)
main.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 14); corner.Parent = main
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(150, 80, 255); stroke.Thickness = 2; stroke.Parent = main
task.spawn(function()
    local t = 0
    while alive() do
        t = t + 0.05
        pcall(function() stroke.Transparency = 0.25 + 0.25 * math.sin(t * 3) end)
        task.wait(0.05)
    end
end)
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0.24, 0, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(6, 6, 10)
sidebar.BorderSizePixel = 0
sidebar.Parent = main
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 34); title.Position = UDim2.new(0, 6, 0, 12)
title.BackgroundTransparency = 1; title.Text = "乂 DELTA X"
title.TextColor3 = Color3.fromRGB(255, 255, 255); title.TextSize = 22
title.Font = Enum.Font.GothamBlack; title.Parent = sidebar
local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -12, 0, 30); subtitle.Position = UDim2.new(0, 6, 0, 48)
subtitle.BackgroundTransparency = 1; subtitle.Text = "EAT TIRAMISU!"
subtitle.TextColor3 = Color3.fromRGB(180, 130, 255); subtitle.TextSize = 12
subtitle.Font = Enum.Font.GothamBold; subtitle.TextWrapped = true; subtitle.Parent = sidebar
local pageFrame = Instance.new("ScrollingFrame")
pageFrame.Size = UDim2.new(0.76, -16, 1, -70)
pageFrame.Position = UDim2.new(0.24, 8, 0, 58)
pageFrame.BackgroundTransparency = 1; pageFrame.BorderSizePixel = 0
pageFrame.ScrollBarThickness = 3
pageFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
pageFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
pageFrame.Parent = main
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8); layout.Parent = pageFrame
local headLabel = Instance.new("TextLabel")
headLabel.Size = UDim2.new(0.76, -16, 0, 30)
headLabel.Position = UDim2.new(0.24, 8, 0, 14)
headLabel.BackgroundTransparency = 1; headLabel.Text = "Inicio"
headLabel.TextColor3 = Color3.fromRGB(255, 255, 255); headLabel.TextSize = 20
headLabel.Font = Enum.Font.GothamBlack; headLabel.TextXAlignment = Enum.TextXAlignment.Left
headLabel.Parent = main
statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.76, -16, 0, 22)
statusLabel.Position = UDim2.new(0.24, 8, 1, -28)
statusLabel.BackgroundTransparency = 1; statusLabel.Text = statusText
statusLabel.TextColor3 = Color3.fromRGB(190, 160, 255); statusLabel.TextSize = 12
statusLabel.Font = Enum.Font.GothamBold; statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
statusLabel.Parent = main
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 34, 0, 30); closeBtn.Position = UDim2.new(1, -42, 0, 8)
closeBtn.BackgroundTransparency = 1; closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255); closeBtn.TextSize = 18
closeBtn.Font = Enum.Font.GothamBlack; closeBtn.Parent = main
closeBtn.MouseButton1Click:Connect(function()
    runEnv.StarBabyTiramisuRun = runEnv.StarBabyTiramisuRun + 1
    gui:Destroy()
end)
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 34, 0, 30); minBtn.Position = UDim2.new(1, -78, 0, 8)
minBtn.BackgroundTransparency = 1; minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255); minBtn.TextSize = 20
minBtn.Font = Enum.Font.GothamBlack; minBtn.Parent = main
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 52, 0, 52); floatBtn.Position = UDim2.new(0, 16, 0.5, -26)
floatBtn.BackgroundColor3 = Color3.fromRGB(20, 14, 34); floatBtn.Text = "乂"
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255); floatBtn.TextSize = 24
floatBtn.Font = Enum.Font.GothamBlack; floatBtn.Visible = false; floatBtn.Parent = gui
local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = floatBtn
minBtn.MouseButton1Click:Connect(function() main.Visible = false; floatBtn.Visible = true end)
floatBtn.MouseButton1Click:Connect(function() main.Visible = true; floatBtn.Visible = false end)

local function card(text, h)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -6, 0, h or 54)
    f.BackgroundColor3 = Color3.fromRGB(24, 22, 34)
    f.BorderSizePixel = 0; f.Parent = pageFrame
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = f
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -16, 1, -8); l.Position = UDim2.new(0, 8, 0, 4)
    l.BackgroundTransparency = 1; l.Text = text
    l.TextColor3 = Color3.fromRGB(240, 240, 245); l.TextSize = 14
    l.Font = Enum.Font.GothamBold; l.TextWrapped = true
    l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = f
    return f, l
end
local function toggle(key, label, desc, onChange)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -6, 0, 58)
    f.BackgroundColor3 = Color3.fromRGB(24, 22, 34)
    f.BorderSizePixel = 0; f.Parent = pageFrame
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = f
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -96, 1, -8); l.Position = UDim2.new(0, 10, 0, 4)
    l.BackgroundTransparency = 1; l.Text = label .. "\n" .. desc
    l.TextColor3 = Color3.fromRGB(240, 240, 245); l.TextSize = 13
    l.Font = Enum.Font.GothamBold; l.TextWrapped = true
    l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = f
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 72, 0, 34); b.Position = UDim2.new(1, -84, 0.5, -17)
    b.BorderSizePixel = 0; b.Font = Enum.Font.GothamBlack; b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(255, 255, 255); b.Parent = f
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 17); bc.Parent = b
    local function paint()
        b.Text = state[key] and "ON" or "OFF"
        b.BackgroundColor3 = state[key] and Color3.fromRGB(130, 60, 230) or Color3.fromRGB(55, 52, 70)
    end
    paint()
    b.MouseButton1Click:Connect(function()
        state[key] = not state[key]; paint()
        if onChange then task.spawn(onChange, state[key]) end
    end)
    return b
end
local function actionBtn(label, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -6, 0, 44)
    b.BackgroundColor3 = Color3.fromRGB(40, 30, 66); b.BorderSizePixel = 0
    b.Text = label; b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 14; b.Font = Enum.Font.GothamBlack; b.Parent = pageFrame
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = b
    b.MouseButton1Click:Connect(function() task.spawn(fn) end)
    return b
end
local pages = {}
local pageOrder = {"Inicio", "Auto", "Mejoras", "Teleports", "Jugador", "Sistema"}
local function render(page)
    headLabel.Text = page
    for _, ch in ipairs(pageFrame:GetChildren()) do
        if ch ~= layout then ch:Destroy() end
    end
    if pages[page] then pages[page]() end
end
for i, name in ipairs(pageOrder) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 40); b.Position = UDim2.new(0, 8, 0, 92 + (i - 1) * 48)
    b.BackgroundColor3 = Color3.fromRGB(26, 22, 40); b.BorderSizePixel = 0
    b.Text = name; b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 14; b.Font = Enum.Font.GothamBold; b.Parent = sidebar
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = b
    b.MouseButton1Click:Connect(function() render(name) end)
end

pages["Inicio"] = function()
    local _, l = card("Cargando...", 92)
    task.spawn(function()
        while alive() and l.Parent do
            pcall(function() l.Text = statLine() end)
            task.wait(1)
        end
    end)
    if not inGame() then
        card("Ojo: no detecto Eat Tiramisu en este servidor (GameId distinto). Las funciones buscan objetos reales y no van a inventar nada.", 66)
    else
        card("Prende Auto ciclo en Auto: come hasta llenarse, quema en caminadora y regresa. Jala solo y en equipos.", 66)
    end
    actionBtn("STOP - apagar todo", function() stopAll(); render("Inicio") end)
end
pages["Auto"] = function()
    toggle("autoCycle", "Auto ciclo completo", "Come -> panza llena -> caminadora -> regresa", function(on)
        if on then autoCycleLoop() end
    end)
    toggle("autoEat", "Auto comer", "Se pone junto al tiramisu y come solo", function(on)
        if on then autoEatLoop() end
    end)
    toggle("autoTread", "Auto caminadora", "Usa la mejor caminadora detectada (ROCKET a STROLL)", function(on)
        if on then autoTreadLoop() end
    end)
    toggle("autoTool", "Auto mejor herramienta", "Equipa Vacuum/Claw/Drill/Shovel/Spoon, la mejor que tengas", function(on)
        while alive() and state.autoTool do
            local name = equipBest()
            setStatus(name and ("Herramienta equipada: " .. name) or "Sin herramienta detectada (manos)")
            task.wait(2)
        end
    end)
    actionBtn("STOP - apagar todo", function() stopAll(); render("Auto") end)
end
pages["Mejoras"] = function()
    toggle("autoUpgrade", "Auto mejoras", "Mordida/estomago/velocidad solo si boton y precio se detectan y te alcanza", function(on)
        while alive() and state.autoUpgrade do tryUpgrades(); task.wait(5) end
    end)
    toggle("autoDaily", "Auto recompensa diaria", "La reclama solo si aparece el boton", function(on)
        while alive() and state.autoDaily do tryDaily(); task.wait(10) end
    end)
    actionBtn("Mejorar ahora (una vez)", function() tryUpgrades() end)
    actionBtn("Reclamar recompensa ahora", function() tryDaily() end)
end
pages["Teleports"] = function()
    actionBtn("Ir al tiramisu", function()
        if goEatSpot() then setStatus("En el tiramisu") else setStatus("No detecto el tiramisu") end
    end)
    actionBtn("Ir a caminadoras", function()
        if goTreadmill() then setStatus("En la caminadora") else setStatus("No detecto caminadoras") end
    end)
    actionBtn("Ir a mejoras", function()
        local t = scanNearest({"upgrade", "mejora", "shop", "tienda"}, nil)
        if t then goTo(t.pos, 4); setStatus("En mejoras: " .. t.name) else setStatus("No detecto zona de mejoras") end
    end)
    actionBtn("Ir al spawn", function()
        local t = scanNearest({"spawnlocation", "spawn"}, {"portal", "teleport"})
        if t then goTo(t.pos, 4); setStatus("En el spawn") else setStatus("No detecto el spawn") end
    end)
end
pages["Jugador"] = function()
    toggle("speedOn", "Velocidad", "Velocidad del cliente: " .. state.speed)
    actionBtn("Velocidad +25", function() state.speed = math.min(300, state.speed + 25); state.speedOn = true; saveConfig(); render("Jugador") end)
    actionBtn("Velocidad -25", function() state.speed = math.max(16, state.speed - 25); saveConfig(); render("Jugador") end)
    toggle("jumpOn", "Salto", "Salto del cliente: " .. state.jump)
    actionBtn("Salto +25", function() state.jump = math.min(300, state.jump + 25); state.jumpOn = true; saveConfig(); render("Jugador") end)
    toggle("antiAfk", "Anti-AFK", "Que no te saque por estar quieto")
    toggle("fullbright", "Fullbright", "Quita la oscuridad", function(on) setFullbright(on) end)
end
pages["Sistema"] = function()
    card("Eat Tiramisu! / Come tiramisu\nScript propio STAR BABY, SIN KEY.\nSolo y equipos (deteccion por GameId).\nSin probar en juego todavia.", 92)
    actionBtn("Guardar config", function() saveConfig(); setStatus("Config guardada") end)
    actionBtn("Cerrar script", function()
        runEnv.StarBabyTiramisuRun = runEnv.StarBabyTiramisuRun + 1; gui:Destroy()
    end)
end
render("Inicio")
print("乂 DELTA X | EAT TIRAMISU cargado (" .. serverKind() .. ")")
