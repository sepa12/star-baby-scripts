-- STAR BABY | Escala la Torre de Creepypastas / Climb the Creepypasta Tower
-- Plantilla DELTA X (negro/violeta). PlaceId 93587364463265 | universe 10773611097
-- SIN KEY. Sin probar en juego: la prueba de Brandon manda.
-- Mecanica real: torre obby por pisos con saltos, trampas y
-- creepypastas como amenazas; el progreso es la altura/pisos.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local runEnv = nil
pcall(function() runEnv = getgenv and getgenv() or nil end)
if type(runEnv) ~= "table" then runEnv = _G end
runEnv.StarBabyCreepyTowerRun = (runEnv.StarBabyCreepyTowerRun or 0) + 1
local myRun = runEnv.StarBabyCreepyTowerRun
local function alive() return runEnv.StarBabyCreepyTowerRun == myRun end
for _, c in ipairs(playerGui:GetChildren()) do if c.Name == "StarBabyCreepyTower" then c:Destroy() end end
local oldEsp = Workspace:FindFirstChild("StarBabyCreepyEsp")
if oldEsp then oldEsp:Destroy() end

local state = { speed = 50, jump = 75 }
local statusText = "Listo"
local statusLabel = nil
local function setStatus(t)
    statusText = t
    if statusLabel then pcall(function() statusLabel.Text = t end) end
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
local function low(s) return string.lower(tostring(s or "")) end
local function nameHas(inst, words)
    local n = low(inst.Name)
    for _, w in ipairs(words) do if string.find(n, w, 1, true) then return true end end
    return false
end
local function isPortal(inst)
    local cur = inst
    while cur and cur ~= Workspace do
        local n = string.lower(cur.Name)
        for _, w in ipairs({"teleport","portal","lobby","server","reserved","place","winpad","winner"}) do
            if string.find(n, w, 1, true) then return true end
        end
        cur = cur.Parent
    end
    return false
end
local function scanParts(words, maxDist)
    local out, r = {}, hrp()
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if (inst:IsA("BasePart") or inst:IsA("Model")) and nameHas(inst, words) and not isPortal(inst) then
            local p = partPos(inst)
            if p then
                local d = r and (p - r.Position).Magnitude or 0
                if not maxDist or d <= maxDist then
                    table.insert(out, {inst = inst, pos = p, dist = d, name = inst.Name})
                end
            end
        end
    end
    return out
end
local function firePrompt(prompt)
    if not prompt then return end
    pcall(function()
        if fireproximityprompt then fireproximityprompt(prompt)
        else prompt:InputHoldBegin(); task.wait(prompt.HoldDuration or 0.2); prompt:InputHoldEnd() end
    end)
end
local function nearestPrompt(words, maxDist)
    local best, bestD, r = nil, maxDist or 40, hrp()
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
local espFolder = Instance.new("Folder")
espFolder.Name = "StarBabyCreepyEsp"
pcall(function() espFolder.Parent = Workspace end)
local function clearEsp()
    for _, c in ipairs(espFolder:GetChildren()) do pcall(function() c:Destroy() end) end
end
local function addEsp(inst, label)
    pcall(function()
        local h = Instance.new("Highlight")
        h.FillColor = Color3.fromRGB(150, 80, 255)
        h.FillTransparency = 0.75
        h.OutlineColor = Color3.fromRGB(255, 255, 255)
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Adornee = inst
        h.Parent = espFolder
        local anchor = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart", true)
        if anchor then
            local bb = Instance.new("BillboardGui")
            bb.Size = UDim2.new(0, 110, 0, 24)
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.AlwaysOnTop = true
            bb.MaxDistance = 250
            bb.Adornee = anchor
            bb.Parent = espFolder
            local tl = Instance.new("TextLabel")
            tl.Size = UDim2.new(1, 0, 1, 0)
            tl.BackgroundTransparency = 0.45
            tl.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
            tl.TextColor3 = Color3.fromRGB(255, 255, 255)
            tl.TextSize = 12
            tl.Font = Enum.Font.GothamBold
            tl.Text = label
            tl.Parent = bb
        end
    end)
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

-- ===== UI plantilla DELTA X (negro/violeta, sidebar, tarjetas) =====
local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyCreepyTower"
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
subtitle.BackgroundTransparency = 1; subtitle.Text = "CLIMB THE CREEPYPASTA TOWER"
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
    runEnv.StarBabyCreepyTowerRun = runEnv.StarBabyCreepyTowerRun + 1
    clearEsp(); gui:Destroy()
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
local pageOrder = {"Inicio", "Torre", "Jugador", "Sistema"}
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

-- Logica Escala la Torre de Creepypastas: torre obby por pisos,
-- saltos/trampas y creepypastas como amenazas. Sin remotes
-- inventados: checkpoints/plataformas reales del mapa.
local function checkpoints()
    local list = scanParts({"checkpoint", "stage", "floor", "piso"})
    table.sort(list, function(a, b) return a.pos.Y < b.pos.Y end)
    -- quitar duplicados muy juntos
    local out = {}
    for _, it in ipairs(list) do
        local last = out[#out]
        if not last or (it.pos - last.pos).Magnitude > 6 then table.insert(out, it) end
    end
    return out
end
local safePos, maxY = nil, -math.huge
task.spawn(function()
    while alive() do
        local r, h = hrp(), hum()
        if r and h then
            local grounded = false
            pcall(function() grounded = h.FloorMaterial ~= Enum.Material.Air end)
            if grounded and r.Position.Y >= maxY - 2 then
                maxY = math.max(maxY, r.Position.Y)
                safePos = r.Position
            end
            if state.antiFall and safePos and r.Position.Y < maxY - 30 then
                goTo(safePos, 4)
                setStatus("Anti-caida: te regrese a tu punto alto")
                task.wait(0.6)
            end
        end
        task.wait(0.15)
    end
end)
local function autoClimbLoop()
    while alive() and state.autoClimb do
        local r = hrp()
        if not r then task.wait(0.5)
        else
            local cps = checkpoints()
            local nxt = nil
            for _, it in ipairs(cps) do
                if it.pos.Y > r.Position.Y + 3 then nxt = it; break end
            end
            if nxt then
                setStatus("Auto subir: " .. nxt.name .. " (Y " .. math.floor(nxt.pos.Y) .. ")")
                goTo(nxt.pos, 5)
                task.wait(0.45)
            elseif #cps > 0 then
                setStatus("Auto subir: ya estas en lo mas alto que detecto")
                task.wait(1.5)
            else
                setStatus("Auto subir: no detecto checkpoints en este servidor")
                task.wait(1.5)
            end
        end
    end
end
local function espLoop(kind)
    while alive() and state[kind] do
        clearEsp()
        if kind == "espCp" then
            for _, it in ipairs(checkpoints()) do addEsp(it.inst, it.name) end
        else
            for _, m in ipairs(Workspace:GetDescendants()) do
                if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")
                    and not Players:GetPlayerFromCharacter(m) then
                    addEsp(m, m.Name)
                end
            end
        end
        task.wait(2)
    end
    if not state.espCp and not state.espCreepy then clearEsp() end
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

pages["Inicio"] = function()
    local _, l = card("Altura: --", 64)
    task.spawn(function()
        while alive() and l.Parent do
            local r = hrp()
            local cps = checkpoints()
            pcall(function()
                l.Text = "Altura Y: " .. (r and math.floor(r.Position.Y) or "--")
                    .. "\nCheckpoints detectados: " .. #cps
                    .. "\nEstado: " .. statusText
            end)
            task.wait(1)
        end
    end)
    card("Primero prende Auto subir en Torre. Anti-caida te regresa si te caes.", 58)
end
pages["Torre"] = function()
    toggle("autoClimb", "Auto subir", "Va checkpoint por checkpoint hasta arriba", function(on)
        if on then autoClimbLoop() end
    end)
    toggle("antiFall", "Anti-caida", "Si te caes, te regresa a tu punto mas alto")
    toggle("espCp", "ESP checkpoints", "Marca checkpoints/pisos reales del mapa", function(on)
        if on then espLoop("espCp") end
    end)
    toggle("espCreepy", "ESP creepypastas", "Marca monstruos/NPC del mapa", function(on)
        if on then espLoop("espCreepy") end
    end)
    toggle("fullbright", "Fullbright", "Quita la oscuridad de la torre", function(on) setFullbright(on) end)
    actionBtn("Ir al checkpoint mas alto", function()
        local cps = checkpoints()
        if #cps > 0 then goTo(cps[#cps].pos, 5); setStatus("En el checkpoint mas alto detectado")
        else setStatus("No detecto checkpoints") end
    end)
end

pages["Jugador"] = function()
    toggle("speedOn", "Velocidad", "Velocidad del cliente: " .. state.speed)
    actionBtn("Velocidad +25", function() state.speed = math.min(300, state.speed + 25); state.speedOn = true; render("Jugador") end)
    actionBtn("Velocidad -25", function() state.speed = math.max(16, state.speed - 25); render("Jugador") end)
    toggle("jumpOn", "Salto", "Salto del cliente: " .. state.jump)
    actionBtn("Salto +25", function() state.jump = math.min(300, state.jump + 25); state.jumpOn = true; render("Jugador") end)
    toggle("antiAfk", "Anti-AFK", "Que no te saque por estar quieto")
end
pages["Sistema"] = function()
    card("Escala la Torre de Creepypastas\nScript propio STAR BABY, SIN KEY.\nSin probar en juego todavia.", 76)
    actionBtn("Cerrar script", function()
        runEnv.StarBabyCreepyTowerRun = runEnv.StarBabyCreepyTowerRun + 1; clearEsp(); gui:Destroy()
    end)
end
render("Inicio")
print("乂 DELTA X | CLIMB THE CREEPYPASTA TOWER cargado")
