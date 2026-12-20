-- STAR BABY | +1 Drink Water for Treasure (PlaceId 111355853384866)
-- Propio de STAR BABY, SIN KEY. Sin probar en juego todavia.
-- Solo usa botones/prompt reales visibles del juego; no manda
-- remotes a ciegas ni gasta Robux.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local state = {
    autoDrink = true, autoTreasure = false, treasureEsp = false,
    autoUpgrade = true, autoEquip = true, autoClaim = true,
    autoRebirth = false, antiAfk = true, alive = true,
}
local statusCallback = nil
local function setStatus(t) if statusCallback then statusCallback(t) end end
local function lower(s) return string.lower(tostring(s or "")) end
local function has(s, words)
    s = lower(s)
    for _, w in ipairs(words) do if string.find(s, w, 1, true) then return true end end
    return false
end
local function guiText(inst)
    local t = tostring(inst.Name or "")
    local ok, v = pcall(function() return inst.Text end)
    if ok and v then t = t .. " " .. tostring(v) end
    return t
end
local function visible(inst)
    local cur = inst
    while cur and cur ~= playerGui do
        local ok, v = pcall(function() return cur.Visible end)
        if ok and v == false then return false end
        cur = cur.Parent
    end
    return true
end
local function clickButton(btn)
    if not btn or not visible(btn) then return false end
    local done = false
    if type(firesignal) == "function" then
        pcall(function() firesignal(btn.MouseButton1Click); done = true end)
        pcall(function() firesignal(btn.Activated); done = true end)
    end
    if not done then pcall(function() btn:Activate(); done = true end) end
    return done
end
local function findButtons(words, avoid)
    local out = {}
    for _, inst in ipairs(playerGui:GetDescendants()) do
        if (inst:IsA("TextButton") or inst:IsA("ImageButton")) and visible(inst) then
            local t = guiText(inst)
            if has(t, words) and not has(t, avoid or {}) then table.insert(out, inst) end
        end
    end
    return out
end
local function clickWords(words, avoid)
    local n = 0
    for _, b in ipairs(findButtons(words, avoid)) do if clickButton(b) then n = n + 1 end end
    return n
end
local function statsText()
    local parts = {}
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        for _, v in ipairs(ls:GetChildren()) do
            local ok, val = pcall(function() return v.Value end)
            if ok then table.insert(parts, tostring(v.Name) .. ": " .. tostring(val)) end
        end
    end
    if #parts == 0 then return "Stats: revisando..." end
    return table.concat(parts, " | ")
end

-- Auto beber: boton real de beber/tap/train si existe; si no,
-- tap de pantalla en zona baja central (donde el juego bebe).
local function drinkOnce()
    local n = clickWords({ "drink", "beber", "sip", "tap to", "auto train", "train" },
        { "shop", "tienda", "robux", "buy", "comprar", "close", "cerrar" })
    if n > 0 then return true end
    local cam = workspace and workspace.CurrentCamera
    if cam then
        local vp = cam.ViewportSize
        local x, y = math.floor(vp.X * 0.5), math.floor(vp.Y * 0.72)
        pcall(function() VIM:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
        task.wait(0.05)
        pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end)
        return true
    end
    return false
end

local function treasureTargets()
    local out = {}
    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("ProximityPrompt") and inst.Enabled then
            local t = tostring(inst.Name) .. " " .. tostring(inst.ActionText or "")
                .. " " .. tostring(inst.ObjectText or "")
            local parentName = inst.Parent and inst.Parent.Name or ""
            if has(t .. " " .. parentName,
                { "treasure", "tesoro", "chest", "cofre", "collect", "reclamar", "claim", "open", "abrir" }) then
                table.insert(out, inst)
            end
        end
    end
    return out
end
local function rootPart()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid")
end
local function goTreasure()
    local root, hum = rootPart()
    if not root or not hum then return "Sin personaje bro" end
    local best, bestDist = nil, 1e9
    for _, p in ipairs(treasureTargets()) do
        local part = p.Parent
        if part and part:IsA("BasePart") then
            local d = (part.Position - root.Position).Magnitude
            if d < bestDist then best, bestDist = p, d end
        end
    end
    if not best then return "No veo tesoros cargados en este servidor" end
    local part = best.Parent
    hum:MoveTo(part.Position)
    local t0 = os.clock()
    while os.clock() - t0 < 12 and state.alive do
        if (part.Position - root.Position).Magnitude <= math.max(best.MaxActivationDistance or 10, 8) then break end
        task.wait(0.25)
    end
    if type(fireproximityprompt) == "function" then
        pcall(fireproximityprompt, best)
    else
        pcall(function() best:InputHoldBegin() end)
        task.wait(math.max(best.HoldDuration or 0, 0.1))
        pcall(function() best:InputHoldEnd() end)
    end
    return "Tesoro reclamado bro"
end

local espFolder = nil
local function clearEsp() if espFolder then espFolder:Destroy(); espFolder = nil end end
local function refreshEsp()
    clearEsp()
    if not state.treasureEsp then return end
    espFolder = Instance.new("Folder")
    espFolder.Name = "StarBabyDrinkEsp"
    espFolder.Parent = playerGui
    for _, p in ipairs(treasureTargets()) do
        local part = p.Parent
        if part and part:IsA("BasePart") then
            local bb = Instance.new("BillboardGui")
            bb.Size = UDim2.new(0, 120, 0, 28)
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.AlwaysOnTop = true
            bb.Adornee = part
            bb.Parent = espFolder
            local tl = Instance.new("TextLabel")
            tl.Size = UDim2.new(1, 0, 1, 0)
            tl.BackgroundTransparency = 0.35
            tl.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            tl.Text = "TESORO"
            tl.TextColor3 = Color3.fromRGB(255, 255, 255)
            tl.Font = Enum.Font.GothamBold
            tl.TextSize = 13
            tl.Parent = bb
        end
    end
end

local CODES = { "RELEASE", "HORSE1", "MONEY" }
local function redeemCodes()
    local boxes = {}
    for _, inst in ipairs(playerGui:GetDescendants()) do
        if inst:IsA("TextBox") and visible(inst) then table.insert(boxes, inst) end
    end
    if #boxes == 0 then
        clickWords({ "code", "codigo", "codes" }, { "close", "cerrar" })
        task.wait(0.6)
        for _, inst in ipairs(playerGui:GetDescendants()) do
            if inst:IsA("TextBox") and visible(inst) then table.insert(boxes, inst) end
        end
    end
    if #boxes == 0 then
        if type(setclipboard) == "function" then pcall(setclipboard, table.concat(CODES, ", ")) end
        return "Abre Codes bro, te copie: " .. table.concat(CODES, ", ")
    end
    for _, code in ipairs(CODES) do
        boxes[1].Text = code
        task.wait(0.2)
        clickWords({ "redeem", "canjear", "claim code", "submit" }, { "close", "cerrar" })
        task.wait(0.8)
    end
    return "Codigos canjeados bro"
end

local function diagnostic()
    local lines = { "STAR BABY Drink Water diagnostico", "PlaceId " .. tostring(game.PlaceId), statsText(), "-- GUIs --" }
    for _, g in ipairs(playerGui:GetChildren()) do table.insert(lines, g.ClassName .. " " .. g.Name) end
    table.insert(lines, "-- Botones visibles --")
    local n = 0
    for _, inst in ipairs(playerGui:GetDescendants()) do
        if (inst:IsA("TextButton") or inst:IsA("ImageButton")) and visible(inst) and n < 80 then
            n = n + 1; table.insert(lines, guiText(inst))
        end
    end
    table.insert(lines, "-- Prompts tesoro: " .. tostring(#treasureTargets()) .. " --")
    local text = table.concat(lines, "\n")
    print(text)
    if type(setclipboard) == "function" then pcall(setclipboard, text); return "Diagnostico copiado bro" end
    return "Diagnostico en consola F9"
end

-- loops automaticos
task.spawn(function()
    while state.alive do
        if state.autoDrink then pcall(drinkOnce) end
        task.wait(0.35)
    end
end)
task.spawn(function()
    while state.alive do
        if state.autoUpgrade then
            clickWords({ "upgrade straw", "mejorar pajita", "next straw", "buy straw" },
                { "robux", "close", "cerrar", "shop", "tienda" })
        end
        if state.autoEquip then
            clickWords({ "equip best", "equipar mejor", "equip all" }, { "robux", "close", "cerrar" })
        end
        if state.autoClaim then
            clickWords({ "claim", "reclamar", "collect reward", "free reward" },
                { "robux", "close", "cerrar", "code", "codigo" })
        end
        if state.autoRebirth then
            clickWords({ "rebirth" }, { "robux", "close", "cerrar", "cancel" })
        end
        task.wait(5)
    end
end)
task.spawn(function()
    while state.alive do
        if state.autoTreasure then pcall(goTreasure) end
        if state.treasureEsp then pcall(refreshEsp) end
        task.wait(4)
    end
end)
task.spawn(function()
    while state.alive do
        if state.antiAfk then
            local _, hum = rootPart()
            if hum then pcall(function() hum.Jump = true end) end
        end
        task.wait(240)
    end
end)

-- ---------- plantilla principal STAR BABY ----------
local old = playerGui:FindFirstChild("StarBabyDrink")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyDrink"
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
        Text = text, TextSize = size or 13,
        TextColor3 = color or Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 3,
        TextTruncate = Enum.TextTruncate.AtEnd, ClipsDescendants = true,
    })
end
local main = mk("Frame", gui, {
    Name = "Main", Position = UDim2.new(0.5, -410, 0.5, -230),
    Size = UDim2.new(0, 820, 0, 460),
    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
    BorderSizePixel = 0, Active = true, ClipsDescendants = true, ZIndex = 10,
})
corner(main, 18)
mk("UIStroke", main, { Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.6 })
local bg = mk("ImageLabel", main, {
    Position = UDim2.new(0.19, -14, 0, 0), Size = UDim2.new(0.81, 14, 1, 0),
    BackgroundTransparency = 1, Image = "rbxassetid://112005693878234",
    ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0, ZIndex = 0, ClipsDescendants = true,
})
corner(bg, 18)
local veil = mk("Frame", main, {
    Position = UDim2.new(0.19, -14, 0, 0), Size = UDim2.new(0.81, 14, 1, 0),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.25,
    BorderSizePixel = 0, ZIndex = 0, ClipsDescendants = true,
})
corner(veil, 18)
do
    local function snapMain(center)
        local cam = workspace and workspace.CurrentCamera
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
    if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() snapMain() end) end
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then snapMain() end
    end)
end
local sidebar = mk("Frame", main, {
    Size = UDim2.new(0.19, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2,
})
corner(sidebar, 18)
mk("Frame", sidebar, {
    Position = UDim2.new(1, -14, 0, 0), Size = UDim2.new(0, 14, 1, 0),
    BackgroundColor3 = Color3.fromRGB(10, 10, 12), BorderSizePixel = 0,
})
local thumb = mk("ImageLabel", sidebar, {
    Position = UDim2.new(0, 10, 0, 14), Size = UDim2.new(0, 28, 0, 28),
    BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxassetid://112005693878234", ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0,
})
corner(thumb, 8)
local nameLbl = label(sidebar, "STAR BABY", 13, true)
nameLbl.Position = UDim2.new(0, 44, 0, 14); nameLbl.Size = UDim2.new(1, -46, 0, 18)
local subLbl = label(sidebar, "SCRIPTS", 11, true, Color3.fromRGB(190, 190, 190))
subLbl.Position = UDim2.new(0, 44, 0, 32); subLbl.Size = UDim2.new(1, -46, 0, 14)
local gameLbl = label(sidebar, "Drink Water", 11, false, Color3.fromRGB(170, 170, 170))
gameLbl.Position = UDim2.new(0, 44, 0, 46); gameLbl.Size = UDim2.new(1, -50, 0, 14)
mk("Frame", sidebar, {
    Position = UDim2.new(0, 10, 0, 64), Size = UDim2.new(1, -20, 0, 1),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.88, BorderSizePixel = 0,
})
local pages, navButtons = {}, {}
local navNames = { "Inicio", "Beber", "Tesoros", "Mejoras", "Eventos" }
local nav = mk("ScrollingFrame", sidebar, {
    Position = UDim2.new(0, 0, 0, 68), Size = UDim2.new(1, 0, 1, -112),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255), ScrollBarImageTransparency = 0.35,
    ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, ClipsDescendants = true,
})
local sectionLbl = label(nav, "MAIN", 10, true, Color3.fromRGB(120, 120, 125))
sectionLbl.Position = UDim2.new(0, 12, 0, 4); sectionLbl.Size = UDim2.new(1, -22, 0, 14)
local commName = label(sidebar, LocalPlayer.Name, 11, true)
commName.Position = UDim2.new(0, 12, 1, -36); commName.Size = UDim2.new(1, -24, 0, 14)
local commSub = label(sidebar, "Free", 9, true, Color3.fromRGB(150, 190, 255))
commSub.Position = UDim2.new(0, 12, 1, -20); commSub.Size = UDim2.new(1, -24, 0, 14)
local content = mk("Frame", main, {
    Position = UDim2.new(0.19, 0, 0, 0), Size = UDim2.new(0.81, 0, 1, 0),
    BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 3,
})
local title = label(content, "+1 Drink Water for Treasure", 16, true)
title.Position = UDim2.new(0, 18, 0, 14); title.Size = UDim2.new(1, -90, 0, 22)
local status = label(content, "STAR BABY", 11, false, Color3.fromRGB(200, 200, 200))
status.Position = UDim2.new(0, 18, 0, 36); status.Size = UDim2.new(1, -90, 0, 14)
statusCallback = function(t) status.Text = t end
local minBtn = mk("TextButton", content, {
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -64, 0, 10),
    Size = UDim2.new(0, 24, 0, 24), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold, Text = "-", TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 10,
})
corner(minBtn, 8)
local closeBtn = mk("TextButton", content, {
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -36, 0, 10),
    Size = UDim2.new(0, 24, 0, 24), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold, Text = "X", TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 10,
})
corner(closeBtn, 8)
local floatBtn = mk("ImageButton", gui, {
    Position = UDim2.new(0, 10, 0, 60), Size = UDim2.new(0, 56, 0, 56),
    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
    Image = "rbxassetid://133893797792932", ScaleType = Enum.ScaleType.Crop,
    Visible = false, BorderSizePixel = 0,
})
corner(floatBtn, 12)
minBtn.MouseButton1Click:Connect(function() main.Visible = false; floatBtn.Visible = true end)
floatBtn.MouseButton1Click:Connect(function() main.Visible = true; floatBtn.Visible = false end)
closeBtn.MouseButton1Click:Connect(function()
    state.alive = false
    for k in pairs(state) do if type(state[k]) == "boolean" then state[k] = false end end
    clearEsp(); gui:Destroy()
end)
local dragging, dragStart, frameStart = false, nil, nil
main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        local relY = input.Position.Y - main.AbsolutePosition.Y
        if relY >= 0 and relY <= 52 then
            dragging = true; dragStart = input.Position; frameStart = main.Position
        end
    end
end)
main.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)
UIS.InputChanged:Connect(function(input)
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
        Name = name, Position = UDim2.new(0, 18, 0, 80),
        Size = UDim2.new(1, -36, 1, -124), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 5,
        ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255), ScrollBarImageTransparency = 0.35,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false, ClipsDescendants = true, ZIndex = 2,
    })
    mk("UIListLayout", page, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
    mk("UIPadding", page, { PaddingBottom = UDim.new(0, 10) })
    pages[name] = page
    return page
end
local function showPage(name)
    for pageName, page in pairs(pages) do page.Visible = pageName == name end
    for pageName, btn in pairs(navButtons) do
        btn.BackgroundColor3 = Color3.fromRGB(38, 38, 42)
        btn.BackgroundTransparency = pageName == name and 0 or 1
    end
    title.Text = name == "Inicio" and "+1 Drink Water for Treasure" or name
end
for i, name in ipairs(navNames) do
    local btn = mk("TextButton", nav, {
        LayoutOrder = i, Position = UDim2.new(0, 6, 0, 22 + (i - 1) * 40),
        Size = UDim2.new(1, -16, 0, 36), BackgroundColor3 = Color3.fromRGB(38, 38, 42),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = name, TextSize = 14,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 5,
    })
    corner(btn, 8)
    mk("UIPadding", btn, { PaddingLeft = UDim.new(0, 8) })
    mk("UIStroke", btn, { Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.85 })
    navButtons[name] = btn
    btn.MouseButton1Click:Connect(function() showPage(name) end)
    makePage(name)
end
nav.CanvasSize = UDim2.new(0, 0, 0, 22 + #navNames * 40 + 4)
local cardOrder = 0
local function card(page, heading, desc, height)
    cardOrder = cardOrder + 1
    local frame = mk("Frame", page, {
        LayoutOrder = cardOrder, Size = UDim2.new(1, -8, 0, height or 72),
        BackgroundColor3 = Color3.fromRGB(16, 16, 19), BackgroundTransparency = 0.12,
        BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2,
    })
    corner(frame, 12)
    local h = label(frame, heading, 14, true)
    h.Position = UDim2.new(0, 12, 0, 7); h.Size = UDim2.new(1, -100, 0, 20)
    local d = label(frame, desc, 11, false, Color3.fromRGB(185, 185, 185))
    d.Position = UDim2.new(0, 12, 0, 28); d.Size = UDim2.new(1, -100, 0, 38)
    d.TextWrapped = true; d.TextTruncate = Enum.TextTruncate.None
    d.TextYAlignment = Enum.TextYAlignment.Top
    return frame, d
end
local function action(page, heading, desc, buttonText, fn)
    local frame = card(page, heading, desc)
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 76, 0, 32), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold, Text = buttonText, TextSize = 11,
        TextColor3 = Color3.fromRGB(0, 0, 0), TextTruncate = Enum.TextTruncate.AtEnd, BorderSizePixel = 0, ZIndex = 5,
    })
    corner(btn, 9)
    btn.MouseButton1Click:Connect(function()
        task.spawn(function()
            local ok, result = pcall(fn)
            if ok and type(result) == "string" then setStatus(result) end
        end)
    end)
    return btn
end
local function toggle(page, heading, desc, key)
    local btn
    btn = action(page, heading, desc, state[key] and "ON" or "OFF", function()
        state[key] = not state[key]
        btn.Text = state[key] and "ON" or "OFF"
        if key == "treasureEsp" then refreshEsp() end
        return heading .. ": " .. btn.Text
    end)
    return btn
end

local gameCard = card(pages.Inicio, "+1 Drink Water for Treasure",
    "Script propio STAR BABY para este juego: auto beber, tesoros, mejoras y codigos.", 84)
local gamePhoto = mk("ImageLabel", gameCard, {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0, 60, 0, 60), BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxthumb://type=GameIcon&id=10777275525&w=150&h=150",
    ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0,
})
corner(gamePhoto, 10)
local statsCard, statsDesc = card(pages.Inicio, "Tus stats", statsText())
action(pages.Inicio, "Diagnostico", "Copia botones y prompts reales para ajustar lo que no jale.", "COPIAR", diagnostic)
action(pages.Inicio, "Opciones", "Auto beber, tesoros, mejoras y codigos: botones ON/OFF en cada pagina del menu.", "ABRIR", function()
    showPage("Beber"); return "Opciones bro: prende y apaga con ON/OFF"
end)
task.spawn(function()
    while state.alive do
        if pages.Inicio.Visible then statsDesc.Text = statsText() end
        task.wait(2)
    end
end)

toggle(pages.Beber, "Auto beber", "Bebe solo sin parar para bajar el oceano. Minimiza el panel y sigue.", "autoDrink")
action(pages.Beber, "Beber ahora", "Un trago al instante con el boton real del juego.", "BEBER", function()
    drinkOnce(); return "Bebiendo bro"
end)
toggle(pages.Beber, "Anti-AFK", "Para que no te saque por estar quieto farmeando.", "antiAfk")

toggle(pages.Tesoros, "Auto tesoros", "Camina al tesoro cargado mas cercano y lo reclama. Solo ve este servidor.", "autoTreasure")
action(pages.Tesoros, "Ir al tesoro cercano", "Camina y reclama el tesoro mas cercano una vez.", "IR", goTreasure)
toggle(pages.Tesoros, "Marcar tesoros", "Marca los tesoros cargados en este servidor.", "treasureEsp")

toggle(pages.Mejoras, "Mejorar pajita automatico", "Pulsa la mejora de pajita cuando el juego la muestra. Nunca Robux.", "autoUpgrade")
toggle(pages.Mejoras, "Equipar mejores mascotas", "Equipa las mejores cuando el juego muestra el boton.", "autoEquip")
toggle(pages.Mejoras, "Reclamar recompensas", "Reclama rewards gratis visibles. Nunca Robux.", "autoClaim")
toggle(pages.Mejoras, "Rebirth automatico", "OFF por seguridad: reinicia tu progreso cuando el juego deja.", "autoRebirth")

action(pages.Eventos, "Canjear codigos", "RELEASE, HORSE1 y MONEY en la caja de Codes del juego.", "CANJEAR", redeemCodes)
action(pages.Eventos, "Reclamar evento ahora", "Pulsa claim/rewards visibles del evento o Admin.", "RECLAMAR", function()
    local n = clickWords({ "claim", "reclamar", "collect" }, { "robux", "close", "cerrar", "code", "codigo" })
    return n > 0 and "Reclamado bro" or "No veo boton de reclamar ahorita"
end)
card(pages.Eventos, "Admin / evento", "Si sale Admin Abuse, deja Auto beber y Reclamar en ON y minimiza el panel.")

showPage("Inicio")
print("STAR BABY Drink Water cargado")
