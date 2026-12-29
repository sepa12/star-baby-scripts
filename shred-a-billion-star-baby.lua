
-- STAR BABY | Destruye un billon / Shred A Billion
-- Plantilla principal de Brandon, igual que Feed Your Head:
-- 乂 DELTA X negro/violeta, sidebar 19%, foto de fondo,
-- animaciones, toggles deslizantes, stats reales.
-- PlaceId 125332227026284 | universe 10773168221 | Blue Chip
-- studios. SIN KEY. Sin probar en juego todavia.
-- Mecanica real: aspirar billetes en la boveda, triturarlos
-- por monedas, mejorar la aspiradora, llave dorada/boveda de
-- oro y monstruos de noche. Sin remotes inventados: herramienta
-- real, prompts reales y botones GUI reales. Nunca pisa
-- portales (el juego te manda a otros servidores en grupo).

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local runEnv = nil
pcall(function() runEnv = getgenv and getgenv() or nil end)
if type(runEnv) ~= "table" then runEnv = _G end
runEnv.StarBabyShredBillionRun = (runEnv.StarBabyShredBillionRun or 0) + 1
local myRun = runEnv.StarBabyShredBillionRun
local function isCurrentRun()
    return runEnv.StarBabyShredBillionRun == myRun
end
for _, child in ipairs(playerGui:GetChildren()) do
    if child.Name == "StarBabyShredBillion" then child:Destroy() end
end
local oldEsp = Workspace:FindFirstChild("StarBabyShredEsp")
if oldEsp then oldEsp:Destroy() end

local state = {
    autoVac = false,
    autoShred = false,
    autoUpgrade = false,
    espMoney = false,
    espKey = false,
    antiAfk = true,
    speedOn = false,
    jumpOn = false,
    speed = 100,
    jump = 75,
    uiScale = 1,
    notify = true,
    autoFarm = false,
    autoRebirth = false,
    espDist = true,
    goal = 1000000000,
    accent = "violeta",
    recordCoins = 0,
    fastSell = false,
}

local statusCallback = nil
local toastCallback = nil
local function setStatus(text)
    if statusCallback then statusCallback(text) end
end
local function notify(text)
    if state.notify and toastCallback then toastCallback(text) end
end

local ACCENTS = {
    violeta = Color3.fromRGB(139, 92, 246),
    azul = Color3.fromRGB(59, 130, 246),
    verde = Color3.fromRGB(34, 197, 94),
}
local function accentColor()
    return ACCENTS[state.accent] or ACCENTS.violeta
end
-- Historial / destruido / hitos de la sesion (datos reales).
local session = { destroyed = 0, destroyedCount = 0, history = {},
    lastBag = nil, lastCoins = nil, milestone = 0, affordable = {},
    collected = 0, goldCollected = nil, lastGold = nil,
    sellBusy = false, sellStarted = nil, lastSellSecs = nil,
    lastSellAmount = nil, lastSellAt = nil, bestSell = 0,
    fastestSell = nil, robberyBest = nil, robberyBestAt = nil,
    eventSeen = {} }
local function addHistory(text)
    table.insert(session.history, 1, text)
    while #session.history > 6 do table.remove(session.history) end
end
local function characterParts()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return nil, nil, nil end
    return char, hum, root
end
local function partPos(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") or inst:IsA("Tool") then
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok and cf then return cf.Position end
        local p = inst:FindFirstChildWhichIsA("BasePart", true)
        if p then return p.Position end
    end
    return nil
end
local function goTo(pos, yOff)
    local _, _, root = characterParts()
    if not root or not pos then return false end
    pcall(function()
        root.CFrame = CFrame.new(pos + Vector3.new(0, yOff or 4, 0))
        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    end)
    return true
end
local function low(s) return string.lower(tostring(s or "")) end
local function nameHas(inst, words)
    local n = low(inst.Name)
    for _, w in ipairs(words) do
        if string.find(n, w, 1, true) then return true end
    end
    return false
end
local function isPortal(inst)
    local cur = inst
    while cur and cur ~= Workspace do
        local n = low(cur.Name)
        for _, w in ipairs({"teleport","portal","lobby","server",
            "reserved","place","winpad","winner"}) do
            if string.find(n, w, 1, true) then return true end
        end
        cur = cur.Parent
    end
    return false
end
local function isPad(inst)
    local cur = inst
    while cur and cur ~= Workspace do
        local n = low(cur.Name)
        for _, w in ipairs({"x2","upgrade","mejora","pack","paquete",
            "gamepass","shop","tienda","boost","pad"}) do
            if string.find(n, w, 1, true) then return true end
        end
        cur = cur.Parent
    end
    return false
end
local function scanParts(words, maxDist)
    local out = {}
    local _, _, root = characterParts()
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if (inst:IsA("BasePart") or inst:IsA("Model"))
            and nameHas(inst, words) and not isPortal(inst)
            and not isPad(inst) then
            local p = partPos(inst)
            if p then
                local d = root and (p - root.Position).Magnitude or 0
                if not maxDist or d <= maxDist then
                    out[#out + 1] = {inst = inst, pos = p, dist = d, name = inst.Name}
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
        else
            prompt:InputHoldBegin()
            task.wait(prompt.HoldDuration or 0.2)
            prompt:InputHoldEnd()
        end
    end)
end
local function nearestPrompt(words, maxDist)
    local best, bestD = nil, maxDist or 40
    local _, _, root = characterParts()
    if not root then return nil end
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ProximityPrompt") and not isPortal(inst)
            and not isPad(inst) then
            local txt = low(inst.ActionText) .. " " .. low(inst.ObjectText)
                .. " " .. low(inst.Parent and inst.Parent.Name)
            for _, w in ipairs(words) do
                if string.find(txt, w, 1, true) then
                    local p = partPos(inst.Parent)
                    if p then
                        local d = (p - root.Position).Magnitude
                        if d < bestD then best, bestD = inst, d end
                    end
                end
            end
        end
    end
    return best
end

-- ---------- stats reales ----------
local sessionStart = os.clock()
local sessionBase = {}
local function fmtStat(v)
    if v == nil then return "--" end
    if type(v) == "number" then
        local a = math.abs(v)
        if a >= 1e15 then return string.format("%.2fQa", v / 1e15) end
        if a >= 1e12 then return string.format("%.2fT", v / 1e12) end
        if a >= 1e9 then return string.format("%.2fB", v / 1e9) end
        if a >= 1e6 then return string.format("%.2fM", v / 1e6) end
        if a >= 1e3 then return string.format("%.1fK", v / 1e3) end
        return tostring(math.floor(v * 100 + 0.5) / 100)
    end
    return tostring(v)
end
local function parseNum(s)
    if not s then return nil end
    s = string.gsub(tostring(s), ",", "")
    local n, suf = string.match(s, "([%d%.]+)%s*([KMBTQa]*)")
    if not n then return nil end
    local mult = {[""]=1, K=1e3, M=1e6, B=1e9, T=1e12, Qa=1e15}
    return tonumber(n) * (mult[suf] or 1)
end
-- Bolsa del HUD real: "$1,175 / $2,500" + "33%". Etiqueta cacheada
-- para revisar cada 0.1s sin escanear toda la GUI, y NUNCA la de
-- nuestro menu (esa se actualiza cada 1s y hacia tardar el sell).
local bagLabel, bagPctLabel = nil, nil
local function guiBag()
    if bagLabel and bagLabel.Parent then
        local t = tostring(bagLabel.Text or "")
        local a, b = string.match(t,
            "%$([%d%.,]+[KMBT]*)%s*/%s*%$([%d%.,]+[KMBT]*)")
        if a and b then
            local cur, maxv = parseNum(a), parseNum(b)
            local pct = nil
            if bagPctLabel and bagPctLabel.Parent then
                local p = string.match(
                    tostring(bagPctLabel.Text or ""), "^(%d+)%%$")
                if p then pct = tonumber(p) end
            end
            if cur and maxv and maxv > 0 and not pct then
                pct = math.floor(cur / maxv * 100 + 0.5)
            end
            return cur, maxv, pct
        end
    end
    bagLabel, bagPctLabel = nil, nil
    local cur, maxv, pct = nil, nil, nil
    for _, inst in ipairs(playerGui:GetDescendants()) do
        if inst:IsA("TextLabel") or inst:IsA("TextButton") then
            local own = false
            local up = inst
            while up do
                if up.Name == "StarBabyShredBillion" then own = true end
                up = up.Parent
            end
            if not own then
                local t = tostring(inst.Text or "")
                local a, b = string.match(t,
                    "%$([%d%.,]+[KMBT]*)%s*/%s*%$([%d%.,]+[KMBT]*)")
                if a and b then
                    cur, maxv = parseNum(a), parseNum(b)
                    bagLabel = inst
                end
                local p = string.match(t, "^(%d+)%%$")
                if p then
                    pct = tonumber(p)
                    bagPctLabel = inst
                end
            end
        end
    end
    if cur and maxv and maxv > 0 and not pct then
        pct = math.floor(cur / maxv * 100 + 0.5)
    end
    return cur, maxv, pct
end
-- Monedas del HUD real abajo a la izquierda (ej. "160" junto
-- al icono de moneda), fuera de nuestro menu y de la bolsa.
local function guiCoins()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize
    local best, bestScore = nil, nil
    for _, inst in ipairs(playerGui:GetDescendants()) do
        if (inst:IsA("TextLabel") or inst:IsA("TextButton"))
            and inst.Visible then
            local own = false
            local cur = inst
            while cur do
                if cur.Name == "StarBabyShredBillion" then own = true end
                cur = cur.Parent
            end
            if not own then
                local t = tostring(inst.Text or "")
                local clean = string.gsub(t, "[%s,]", "")
                local num = string.match(clean, "^%$?([%d%.]+[KMBTQa]*)$")
                if num then
                    local v = parseNum(num)
                    local pos = inst.AbsolutePosition
                    if v and pos and vp and vp.Y > 0 then
                        local score = nil
                        if pos.Y > vp.Y * 0.55 and pos.X < vp.X * 0.45 then
                            score = pos.X + (vp.Y - pos.Y)
                        end
                        if score and (not bestScore or score < bestScore) then
                            best, bestScore = v, score
                        end
                    end
                end
            end
        end
    end
    return best
end
local function leaderStat(words)
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        for _, v in ipairs(ls:GetChildren()) do
            if v:IsA("ValueBase") and nameHas(v, words)
                and type(v.Value) == "number" then
                return v.Value
            end
        end
    end
    for _, folderName in ipairs({"Data", "Stats", "PlayerData"}) do
        local f = LocalPlayer:FindFirstChild(folderName)
        if f then
            for _, v in ipairs(f:GetDescendants()) do
                if v:IsA("ValueBase") and nameHas(v, words)
                    and type(v.Value) == "number" then
                    return v.Value
                end
            end
        end
    end
    return nil
end
local function moneyCount()
    return #scanParts({"money","cash","bill","dollar","billete","dinero","bundle","fajo"})
end
local function realStats()
    local out = {}
    out.coins = guiCoins()
        or leaderStat({"coin", "moneda", "cash", "dinero", "money", "oro", "gold"})
    out.shredded = leaderStat({"shred", "tritur", "destroy", "destruid"})
    out.bag, out.bagMax, out.bagPct = guiBag()
    out.money = moneyCount()
    local mins = math.max((os.clock() - sessionStart) / 60, 0.01)
    out.sessionMins = mins
    -- Progreso real hacia el billon: destruido en sesion + bolsa.
    out.progress = (session.destroyed or 0) + (out.bag or 0)
    if sessionBase.progress == nil then
        sessionBase.progress = out.progress
    end
    out.income = math.max(out.progress - sessionBase.progress, 0) / mins
    if type(out.coins) == "number" and sessionBase.coins == nil then
        sessionBase.coins = out.coins
    end
    return out
end
local function deltaText(stats, key)
    if type(stats[key]) ~= "number" or type(sessionBase[key]) ~= "number" then
        return "--"
    end
    return "+" .. fmtStat(stats[key] - sessionBase[key])
end
local fpsValue = 0
do
    local frames, fpsClock = 0, os.clock()
    RunService.RenderStepped:Connect(function()
        frames = frames + 1
        local now = os.clock()
        if now - fpsClock >= 1 then
            fpsValue = math.floor(frames / (now - fpsClock) + 0.5)
            frames, fpsClock = 0, now
        end
    end)
end
local function pingMs()
    local ok, ping = pcall(function() return LocalPlayer:GetNetworkPing() end)
    if ok and type(ping) == "number" then return math.floor(ping * 1000 + 0.5) end
    local ok2, item = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]
    end)
    if ok2 and item then
        local ok3, v = pcall(function() return item:GetValue() end)
        if ok3 and type(v) == "number" then return math.floor(v + 0.5) end
    end
    return nil
end

-- Config guardada (writefile del executor si existe)
local CONFIG_FILE = "delta-x-shred-a-billion.json"
local function saveConfig(extra)
    if not writefile then return false end
    local data = {}
    for k, v in pairs(state) do data[k] = v end
    if extra then for k, v in pairs(extra) do data[k] = v end end
    return pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(data))
    end)
end
local function loadConfig()
    if not (readfile and isfile and isfile(CONFIG_FILE)) then return nil end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if not ok or type(data) ~= "table" then return nil end
    for k, v in pairs(data) do
        if state[k] ~= nil and type(v) == type(state[k]) then state[k] = v end
    end
    return data
end
local loadedConfig = loadConfig()

-- ---------- ESP ----------
local espFolder = nil
local function clearEsp()
    if espFolder then espFolder:Destroy() espFolder = nil end
end
local function addEsp(inst, labelText)
    if not espFolder then
        espFolder = Instance.new("Folder")
        espFolder.Name = "StarBabyShredEsp"
        espFolder.Parent = Workspace
    end
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.FillColor = accentColor()
        hl.FillTransparency = 0.85
        hl.OutlineColor = Color3.fromRGB(196, 181, 253)
        hl.OutlineTransparency = 0.35
        pcall(function() hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
        hl.Adornee = inst
        hl.Parent = espFolder
        local anchor = inst:IsA("BasePart") and inst
            or inst:FindFirstChildWhichIsA("BasePart", true)
        if anchor then
            local bill = Instance.new("BillboardGui")
            bill.Size = UDim2.new(0, 90, 0, 22)
            bill.StudsOffset = Vector3.new(0, 2.5, 0)
            bill.AlwaysOnTop = true
            pcall(function() bill.MaxDistance = 80 end)
            bill.Adornee = anchor
            bill.Parent = espFolder
            local txt = Instance.new("TextLabel")
            txt.Size = UDim2.new(1, 0, 1, 0)
            txt.BackgroundTransparency = 0.75
            txt.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            txt.Font = Enum.Font.GothamBold
            txt.TextSize = 11
            txt.TextColor3 = Color3.fromRGB(255, 255, 255)
            txt.TextStrokeTransparency = 0.4
            txt.Text = string.sub(labelText, 1, 18)
            txt.Parent = bill
        end
    end)
end
local function refreshEsp()
    clearEsp()
    if state.espMoney then
        local list = scanParts({"money","cash","bill","dollar","billete","dinero","bundle","fajo"})
        table.sort(list, function(a, b) return a.dist < b.dist end)
        for i = 1, math.min(#list, 8) do
            local lbl = list[i].name
            if state.espDist then
                lbl = lbl .. " " .. tostring(math.floor(list[i].dist)) .. "m"
            end
            addEsp(list[i].inst, lbl)
        end
    end
    if state.espKey then
        local keys = scanParts({"key","llave","golden","dorada"})
        table.sort(keys, function(a, b) return a.dist < b.dist end)
        for i = 1, math.min(#keys, 3) do
            addEsp(keys[i].inst, keys[i].name)
        end
        local shownM = 0
        for _, m in ipairs(Workspace:GetDescendants()) do
            if shownM < 5 and m:IsA("Model")
                and m:FindFirstChildOfClass("Humanoid")
                and not Players:GetPlayerFromCharacter(m) then
                shownM = shownM + 1
                addEsp(m, m.Name)
            end
        end
    end
end

-- ---------- logica Shred A Billion ----------
local function equipVac()
    local char, hum = characterParts()
    if not char then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and nameHas(t, {"vac", "aspir"}) then return t end
    end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and nameHas(t, {"vac", "aspir"}) then
                if hum then pcall(function() hum:EquipTool(t) end) end
                return t
            end
        end
    end
    return nil
end
local function moneyObjects()
    local list = scanParts({"money","cash","bill","dollar","billete","dinero","bundle","fajo"})
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end
-- Diagnostico y deteccion ESTRICTA de la trituradora real.
-- Solo vale: prompt shred/deposit, prompt sell/vender dentro de una zona
-- shred/deposit/sell, o modelo shredder/trituradora/deposit/sell zone.
-- Nada de irse a pads, mejoras ni a cualquier objeto con "shred" suelto.
local function ancestorText(inst)
    local parts, cur, n = {}, inst, 0
    while cur and cur ~= Workspace and n < 6 do
        parts[#parts + 1] = low(cur.Name)
        cur, n = cur.Parent, n + 1
    end
    return table.concat(parts, " / ")
end
local function promptText(pr)
    local a = tostring(pr.ActionText or "")
    local o = tostring(pr.ObjectText or "")
    if a ~= "" and o ~= "" then return a .. " - " .. o end
    if a ~= "" then return a end
    if o ~= "" then return o end
    return "(sin texto)"
end
local function nearbyPrompts(limit)
    local out = {}
    local _, _, root = characterParts()
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ProximityPrompt") and not isPortal(inst) then
            local pos = partPos(inst.Parent)
            if pos then
                out[#out + 1] = {
                    prompt = inst, pos = pos,
                    dist = root and (pos - root.Position).Magnitude or 0,
                    text = promptText(inst),
                    parent = inst.Parent and inst.Parent.Name or "?",
                }
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    local trimmed = {}
    for i = 1, math.min(limit or 6, #out) do trimmed[i] = out[i] end
    return trimmed
end
local function nearbyPromptsText()
    local near = nearbyPrompts(5)
    if #near == 0 then return "ningun prompt cerca" end
    local parts = {}
    for _, q in ipairs(near) do
        parts[#parts + 1] = q.text .. " (" .. q.parent .. ", "
            .. tostring(math.floor(q.dist)) .. "m)"
    end
    return table.concat(parts, " | ")
end
local shredCache, shredCacheAt = nil, 0
local function findShredder()
    -- Cache larga: la maquina no se mueve y re-escanear todo el mapa
    -- cada 2s hacia tardar el sell entre venta y venta.
    if shredCache and os.clock() - shredCacheAt < 20
        and shredCache.inst and shredCache.inst.Parent then
        local _, _, root = characterParts()
        if root then
            shredCache.dist = (shredCache.pos - root.Position).Magnitude
        end
        return shredCache
    end
    local _, _, root = characterParts()
    local best = nil
    local function consider(inst, pos, prompt, score)
        if not inst or not pos or isPortal(inst) or isPad(inst) then return end
        local d = root and (pos - root.Position).Magnitude or 0
        if not best or score > best.score
            or (score == best.score and d < best.dist) then
            best = { inst = inst, pos = pos, dist = d, name = inst.Name,
                prompt = prompt, score = score,
                promptText = prompt and promptText(prompt) or "(sin prompt)" }
        end
    end
    -- 1) Prompts reales de triturar/depositar (lo mas confiable).
    for _, q in ipairs(nearbyPrompts(200)) do
        local txt = low(q.text)
        local anc = ancestorText(q.prompt.Parent)
        if string.find(txt, "shred", 1, true)
            or string.find(txt, "tritur", 1, true)
            or string.find(txt, "deposit", 1, true) then
            consider(q.prompt.Parent, q.pos, q.prompt, 100)
        elseif (string.find(txt, "sell", 1, true)
            or string.find(txt, "vender", 1, true))
            and (string.find(anc, "shred", 1, true)
                or string.find(anc, "tritur", 1, true)
                or string.find(anc, "deposit", 1, true)
                or string.find(anc, "sell", 1, true)) then
            consider(q.prompt.Parent, q.pos, q.prompt, 90)
        end
    end
    -- 2) Modelo/zona trituradora real, con su prompt cercano si existe.
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if (inst:IsA("Model") or inst:IsA("BasePart"))
            and not isPortal(inst) and not isPad(inst) then
            local n = low(inst.Name)
            local isZone = string.find(n, "shredder", 1, true)
                or string.find(n, "trituradora", 1, true)
                or string.find(n, "depositzone", 1, true)
                or string.find(n, "deposit zone", 1, true)
                or string.find(n, "sellzone", 1, true)
                or string.find(n, "sell zone", 1, true)
            if isZone then
                local pos = partPos(inst)
                local prompt = nil
                if pos then
                    for _, q in ipairs(nearbyPrompts(200)) do
                        local txt = low(q.text)
                        if (q.pos - pos).Magnitude <= 20
                            and (string.find(txt, "shred", 1, true)
                                or string.find(txt, "tritur", 1, true)
                                or string.find(txt, "deposit", 1, true)
                                or string.find(txt, "sell", 1, true)
                                or string.find(txt, "vender", 1, true)) then
                            prompt = q.prompt
                            break
                        end
                    end
                end
                consider(inst, pos, prompt, prompt and 80 or 60)
            end
        end
    end
    shredCache, shredCacheAt = best, os.clock()
    return best
end
local function shredder() return findShredder() end
local function shredDiagText()
    local s = findShredder()
    if s then
        return "Trituradora: " .. s.name .. " | "
            .. tostring(math.floor(s.dist)) .. "m | Prompt: "
            .. s.promptText
    end
    return "Trituradora: NO detectada | Prompts cerca: "
        .. nearbyPromptsText()
end
-- Radio horizontal aprox de la maquina, para NUNCA pararse adentro.
local function shredderRadius(s)
    local inst = s and s.inst
    local size = nil
    if inst then
        if inst:IsA("Model") then
            local ok, _, sz = pcall(function() return inst:GetBoundingBox() end)
            if ok then size = sz end
        elseif inst:IsA("BasePart") then
            local model = inst:FindFirstAncestorOfClass("Model")
            if model and model ~= Workspace then
                local ok, _, sz = pcall(function() return model:GetBoundingBox() end)
                if ok and sz and sz.X < 60 and sz.Z < 60 then size = sz end
            end
            if not size then size = inst.Size end
        end
    end
    if not size then return 6 end
    local r = 0.5 * math.sqrt(size.X * size.X + size.Z * size.Z)
    return math.max(3, math.min(r, 16))
end
-- Entrada frontal real: letrero "CAMINA A DESTRUIR" / "WALK TO SHRED"
-- (se vende caminando a esa entrada, no con prompt ni adentro).
local function shredderEntrancePos(s)
    if s.entrancePos ~= nil then return s.entrancePos or nil end
    local best, bestD = nil, 45
    for _, inst in ipairs(Workspace:GetDescendants()) do
        local pos = nil
        if inst:IsA("TextLabel") or inst:IsA("TextButton") then
            local t = low(inst.Text)
            if string.find(t, "camina a destruir", 1, true)
                or string.find(t, "camina para destruir", 1, true)
                or string.find(t, "walk to shred", 1, true)
                or string.find(t, "walk to destroy", 1, true)
                or string.find(t, "walk here to shred", 1, true) then
                local part = inst:FindFirstAncestorWhichIsA("BasePart")
                pos = part and part.Position or nil
            end
        elseif inst:IsA("BasePart") then
            local n = low(inst.Name)
            if string.find(n, "entrance", 1, true)
                or string.find(n, "entrada", 1, true) then
                local anc = ancestorText(inst)
                if string.find(anc, "shred", 1, true)
                    or string.find(anc, "tritur", 1, true) then
                    pos = inst.Position
                end
            end
        end
        if pos then
            local d = (pos - s.pos).Magnitude
            if d < bestD then best, bestD = pos, d end
        end
    end
    s.entrancePos = best or false
    return best
end
-- Punto en la ENTRADA FRONTAL, borde fuera de la maquina 2-3 studs:
-- ni 11 lejos (no vende) ni adentro (se buguea).
local function shredderOutsidePos(s, extra)
    extra = extra or 2.5
    local _, _, root = characterParts()
    local y = root and root.Position.Y or (s.pos.Y + 3)
    local entrance = shredderEntrancePos(s)
    if entrance then
        local dir = Vector3.new(entrance.X - s.pos.X, 0,
            entrance.Z - s.pos.Z)
        if dir.Magnitude < 0.5 then
            dir = root and Vector3.new(root.Position.X - entrance.X, 0,
                root.Position.Z - entrance.Z) or Vector3.new(1, 0, 0)
        end
        if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
        local pos = entrance + dir.Unit * extra
        return Vector3.new(pos.X, y, pos.Z)
    end
    local dir = root and (root.Position - s.pos) or Vector3.new(1, 0, 0)
    dir = Vector3.new(dir.X, 0, dir.Z)
    if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
    local pos = s.pos + dir.Unit * (shredderRadius(s) + extra)
    return Vector3.new(pos.X, y, pos.Z)
end
-- Pararse en la entrada frontal, 2-3 studs fuera del borde, nunca adentro.
local function goShredder(s, extra)
    s = s or findShredder()
    if not s then return false end
    local _, _, root = characterParts()
    goTo(shredderOutsidePos(s, extra or 2.5), 0)
    if root then
        pcall(function()
            root.CFrame = CFrame.lookAt(root.Position,
                Vector3.new(s.pos.X, root.Position.Y, s.pos.Z))
            root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end)
    end
    return true
end
local function shredPrompt(s)
    s = s or findShredder()
    return s and s.prompt or nil
end
-- Depositar/vender caminando a la ENTRADA FRONTAL ("CAMINA A DESTRUIR"):
-- UNA sola posicion estable en el borde, 2.5 studs fuera, quieto hasta
-- que la bolsa baje (sin goTo repetidos ni pasos cortos: eso hacia que
-- se moviera para atras y para adelante). Bolsa revisada cada 0.1s y
-- regresa en cuanto baja, sin esperas extra. Si en 3s no baja, regresa
-- a la posicion anterior con cooldown corto de 1s antes de reintentar.
-- Nunca adentro de la maquina.
local depositWaitUntil = 0
local bagFullPct
-- FAST SELL (prioridad maxima): ruta directa a la entrada cacheada,
-- revision de bolsa cada 0.05s, regresa EN CUANTO baja, sin esperas
-- extra y sin repetir: si ya hay una venta en curso o la trituradora
-- no esta disponible, no vuelve a intentar hasta que este libre.
-- Solo vende si hay dinero en la bolsa (auto: solo llena, como pidio
-- Brandon; manual FAST SELL: con cualquier cantidad > 0).
local function sellAvailable()
    if session.sellBusy then return false, "venta en curso" end
    if os.clock() < depositWaitUntil then
        return false, "esperando " .. string.format("%.1f",
            depositWaitUntil - os.clock()) .. "s"
    end
    local bag = guiBag()
    if not bag or bag <= 0 then return false, "bolsa vacia" end
    if not findShredder() then return false, "sin trituradora" end
    return true, "lista"
end
local function depositAtShredder(label)
    label = label or "FAST SELL"
    local okAvail, why = sellAvailable()
    if not okAvail then
        setStatus(label .. ": no disponible (" .. why .. "), no repito")
        return false
    end
    local s = findShredder()
    session.sellBusy = true
    session.sellStarted = os.clock()
    local _, _, root0 = characterParts()
    local prevCFrame = root0 and root0.CFrame or nil
    local function backToPrev()
        local _, _, root = characterParts()
        if root and prevCFrame then
            pcall(function()
                root.CFrame = prevCFrame
                root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            end)
        end
    end
    local before = guiBag()
    setStatus(label .. ": vendiendo $" .. fmtStat(before) .. " en "
        .. s.name .. "...")
    -- UNA sola posicion estable en la entrada frontal (cacheada),
    -- un solo goTo, quieto: nada de jitter ni meterse a la maquina.
    local standPos = shredderOutsidePos(s, 2.5)
    goTo(standPos, 0)
    local _, _, root = characterParts()
    if root then
        pcall(function()
            root.CFrame = CFrame.lookAt(standPos,
                Vector3.new(s.pos.X, standPos.Y, s.pos.Z))
            root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        end)
    end
    if s.prompt then firePrompt(s.prompt) end
    -- Revision cada 0.05s, primero revisa y regresa en cuanto baja.
    local waited = 0
    while waited < 2 do
        local now = guiBag()
        if now and before and (now < before or now == 0) then
            local secs = os.clock() - session.sellStarted
            local amount = before - now
            session.lastSellSecs, session.lastSellAmount = secs, amount
            session.lastSellAt = os.date("%I:%M:%S %p")
            if amount > session.bestSell then session.bestSell = amount end
            if not session.fastestSell or secs < session.fastestSell then
                session.fastestSell = secs
            end
            setStatus(label .. ": TERMINADO $" .. fmtStat(amount)
                .. " en " .. string.format("%.2f", secs) .. "s | bolsa $"
                .. fmtStat(now))
            notify("Venta terminada: $" .. fmtStat(amount) .. " en "
                .. string.format("%.2f", secs) .. "s")
            addHistory("FAST SELL $" .. fmtStat(amount) .. " ("
                .. string.format("%.2f", secs) .. "s)")
            session.sellBusy = false
            backToPrev()
            return true
        end
        task.wait(0.05)
        waited = waited + 0.05
    end
    -- No bajo en 2s: no repetir de inmediato, cooldown corto 0.5s.
    depositWaitUntil = os.clock() + 0.5
    session.sellBusy = false
    setStatus(label .. ": no bajo la bolsa en " .. s.name
        .. ", espero 0.5s sin repetir. Prompt: " .. s.promptText)
    backToPrev()
    return false
end
local function fastSellLoop()
    while isCurrentRun() and state.fastSell do
        local pct, full = bagFullPct()
        if full then
            depositAtShredder("FAST SELL")
            task.wait(0.05)
        else
            setStatus("FAST SELL: listo, esperando bolsa llena "
                .. tostring(pct or 0) .. "% (te dejo caminar)")
            task.wait(0.05)
        end
    end
end
-- Auto Collect RAPIDO: un solo escaneo por barrido, billetes cercanos
-- encadenados (vecino mas cercano, sin regresar lejos), aspiradora
-- equipada una vez, ciclo 0.05s entre billete y billete, sin esperas.
-- Antes escaneaba todo el mapa + prompts y esperaba 0.35s POR billete.
local function collectPrompts()
    local out = {}
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("ProximityPrompt") and not isPortal(inst)
            and not isPad(inst) then
            local txt = low(inst.ActionText) .. " " .. low(inst.ObjectText)
                .. " " .. low(inst.Parent and inst.Parent.Name)
            for _, w in ipairs({"collect","recoger","take","agarrar",
                "vacuum","aspirar"}) do
                if string.find(txt, w, 1, true) then
                    local p = partPos(inst.Parent)
                    if p then out[#out + 1] = {prompt = inst, pos = p} end
                    break
                end
            end
        end
    end
    return out
end
local function autoVacLoop()
    while isCurrentRun() and state.autoVac do
        local bagCur, bagMax, bagPct = guiBag()
        if (bagPct and bagPct >= 95)
            or (bagCur and bagMax and bagMax > 0 and bagCur >= bagMax) then
            depositAtShredder("Auto Collect")
            task.wait(0.05)
        else
            local tool = equipVac()
            -- Un escaneo; deduplicar mismo billete (modelo + partes
            -- hijas salian varias veces en la misma posicion).
            local seen, money = {}, {}
            for _, m in ipairs(moneyObjects()) do
                local key = math.floor(m.pos.X / 3) .. ":"
                    .. math.floor(m.pos.Y / 3) .. ":"
                    .. math.floor(m.pos.Z / 3)
                if not seen[key] then
                    seen[key] = true
                    money[#money + 1] = m
                end
            end
            if #money == 0 then
                setStatus("Auto aspirar: no detecto billetes en este servidor")
                task.wait(0.4)
            else
                local prompts = collectPrompts()
                setStatus("Auto aspirar: barrido de " .. #money
                    .. " billetes cercanos")
                -- Barrido: vecino mas cercano desde donde estoy, solo
                -- saltos cortos (<=70); si el siguiente queda lejos,
                -- se corta y el ciclo re-escanea desde ahi.
                local swept = 0
                while isCurrentRun() and state.autoVac
                    and #money > 0 and swept < 40 do
                    local _, _, root = characterParts()
                    if not root then break end
                    local bestI, bestD = nil, nil
                    for i, m in ipairs(money) do
                        local d = (m.pos - root.Position).Magnitude
                        if not bestD or d < bestD then
                            bestI, bestD = i, d
                        end
                    end
                    if swept > 0 and bestD and bestD > 70 then break end
                    local m = table.remove(money, bestI)
                    goTo(m.pos, 4)
                    if tool then
                        pcall(function() tool:Activate() end)
                    end
                    for _, q in ipairs(prompts) do
                        if (q.pos - m.pos).Magnitude <= 25 then
                            firePrompt(q.prompt)
                        end
                    end
                    swept = swept + 1
                    -- Bolsa llena a mitad de barrido: vender ya.
                    if swept % 8 == 0 then
                        local c, mx, pc = guiBag()
                        if (pc and pc >= 95) or (c and mx and mx > 0
                            and c >= mx) then
                            break
                        end
                    end
                    task.wait(0.05)
                end
            end
        end
    end
end
bagFullPct = function()
    local cur, maxv, pct = guiBag()
    if not pct and cur and maxv and maxv > 0 then
        pct = math.floor(cur / maxv * 100)
    end
    return pct, (pct ~= nil and pct >= 95)
        or (cur ~= nil and maxv ~= nil and maxv > 0 and cur >= maxv)
end
local function autoShredLoop()
    while isCurrentRun() and state.autoShred do
        local pct, full = bagFullPct()
        if full then
            depositAtShredder("Auto Destroy / Sell")
            task.wait(0.1)
        else
            -- Solo vende con la bolsa llena: sin moverse, solo espera.
            -- Bolsa revisada cada 0.1s para vender en cuanto se llene.
            setStatus("Auto Destroy / Sell: esperando bolsa llena "
                .. tostring(pct or 0) .. "%")
            task.wait(0.1)
        end
    end
end
local function autoUpgradeLoop()
    while isCurrentRun() and state.autoUpgrade do
        local clicked = 0
        for _, inst in ipairs(playerGui:GetDescendants()) do
            if inst:IsA("TextButton") and inst.Visible then
                local t = low(inst.Text)
                if string.find(t, "upgrade", 1, true)
                    or string.find(t, "mejorar", 1, true)
                    or string.find(t, "buy", 1, true)
                    or string.find(t, "comprar", 1, true) then
                    pcall(function()
                        if firesignal then firesignal(inst.MouseButton1Click) end
                    end)
                    clicked = clicked + 1
                end
            end
        end
        setStatus(clicked > 0
            and ("Auto mejorar: pulse " .. clicked .. " boton(es) reales")
            or "Auto mejorar: abre la tienda, no veo botones")
        task.wait(1.5)
    end
end

-- Mejoras reales visibles en la GUI del juego (nombre + precio).
local function guiUpgrades()
    local out, seen = {}, {}
    for _, inst in ipairs(playerGui:GetDescendants()) do
        if inst:IsA("TextButton") and inst.Visible then
            local t = tostring(inst.Text or "")
            local lt = low(t)
            if string.find(lt, "upgrade", 1, true)
                or string.find(lt, "mejorar", 1, true)
                or string.find(lt, "buy", 1, true)
                or string.find(lt, "comprar", 1, true) then
                local price = parseNum(string.match(t, "%$?([%d%.,]+[KMBT]*)"))
                local key = t
                if not seen[key] then
                    seen[key] = true
                    out[#out + 1] = { text = t, price = price, btn = inst }
                end
            end
        end
    end
    return out
end
local function rebirthButton()
    for _, inst in ipairs(playerGui:GetDescendants()) do
        if inst:IsA("TextButton") and inst.Visible then
            local lt = low(inst.Text)
            if string.find(lt, "rebirth", 1, true)
                or string.find(lt, "renacer", 1, true)
                or string.find(lt, "renacimiento", 1, true) then
                return inst
            end
        end
    end
    return nil
end
local function autoRebirthLoop()
    while isCurrentRun() and state.autoRebirth do
        local btn = rebirthButton()
        if btn then
            pcall(function()
                if firesignal then firesignal(btn.MouseButton1Click) end
            end)
            setStatus("Auto Rebirth: pulse el boton real")
            addHistory("Rebirth intentado")
            task.wait(3)
        else
            setStatus("Auto Rebirth: no hay boton de renacer visible")
            task.wait(2)
        end
    end
end
-- Auto Farm: solo vende con la bolsa llena; si no, espera sin mover
-- al jugador (nada de teletransportarlo, que camine el solo).
local function autoFarmLoop()
    while isCurrentRun() and state.autoFarm do
        local pct, full = bagFullPct()
        if full then
            depositAtShredder("Auto Farm")
            task.wait(0.1)
        else
            setStatus("Auto Farm: esperando bolsa llena "
                .. tostring(pct or 0) .. "%")
            task.wait(0.1)
        end
    end
end
local function stopAutomation()
    state.autoVac, state.autoShred, state.fastSell = false, false, false
    state.autoUpgrade, state.autoFarm, state.autoRebirth = false, false, false
    saveConfig()
    setStatus("Automatizacion detenida")
    notify("Automatizacion detenida")
end

task.spawn(function()
    while isCurrentRun() do
        task.wait(0.5)
        if state.espMoney or state.espKey then refreshEsp() end
    end
end)
task.spawn(function()
    while isCurrentRun() do
        task.wait(60)
        if state.antiAfk then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end)
        end
    end
end)
RunService.Heartbeat:Connect(function()
    if not isCurrentRun() then return end
    local _, hum = characterParts()
    if hum then
        if state.speedOn then hum.WalkSpeed = state.speed end
        if state.jumpOn then
            hum.UseJumpPower = true
            hum.JumpPower = state.jump
        end
    end
end)


-- ---------- Eventos / Aspiradoras / Estadisticas (solo datos reales) ----------
-- Se lee la GUI real del juego (nunca la nuestra) y objetos reales del
-- mapa. Si el juego no muestra algo, sale --, no se inventa.
local detectCache = { at = 0, events = nil, vac = nil }
local function ownGui(inst)
    local cur = inst
    while cur do
        if cur.Name == "StarBabyShredBillion" then return true end
        cur = cur.Parent
    end
    return false
end
local function guiTexts()
    local out = {}
    for _, inst in ipairs(playerGui:GetDescendants()) do
        if (inst:IsA("TextLabel") or inst:IsA("TextButton"))
            and inst.Visible and not ownGui(inst) then
            local t = tostring(inst.Text or "")
            if t ~= "" then out[#out + 1] = t end
        end
    end
    return out
end
local function findText(texts, words)
    for _, t in ipairs(texts) do
        local lt = low(t)
        for _, w in ipairs(words) do
            if string.find(lt, w, 1, true) then return t end
        end
    end
    return nil
end
local function nearestNamed(words, maxDist)
    local list = scanParts(words, maxDist)
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list[1]
end
local function detectEvents()
    if detectCache.events and os.clock() - detectCache.at < 1 then
        return detectCache.events
    end
    local texts = guiTexts()
    local ev = {}
    ev.night = findText(texts, {"night warning", "night is coming",
        "la noche", "noche viene", "warning: night", "night in"})
    ev.monster = findText(texts, {"monster", "monstruo", "creature",
        "it is coming", "viene por ti"})
    if not ev.monster then
        for _, m in ipairs(Workspace:GetDescendants()) do
            if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")
                and not Players:GetPlayerFromCharacter(m)
                and nameHas(m, {"monster", "monstruo", "creature"}) then
                local pos = partPos(m)
                local _, _, root = characterParts()
                local d = (pos and root)
                    and math.floor((pos - root.Position).Magnitude) or nil
                ev.monster = m.Name .. (d and (" " .. d .. "m") or "")
                break
            end
        end
    end
    local keyObj = nearestNamed({"golden key", "gold key", "llave dorada",
        "llave de oro"})
    ev.goldenKey = findText(texts, {"golden key", "llave dorada"})
        or (keyObj and (keyObj.name .. " "
            .. tostring(math.floor(keyObj.dist)) .. "m") or nil)
    local vaultObj = nearestNamed({"gold vault", "boveda de oro",
        "golden vault", "vault de oro"})
    ev.goldVault = findText(texts, {"gold vault", "boveda de oro"})
        or (vaultObj and (vaultObj.name .. " "
            .. tostring(math.floor(vaultObj.dist)) .. "m") or nil)
    ev.goldCart = findText(texts, {"gold cart", "carrito de oro",
        "cart progress", "carro de oro"})
    if not ev.goldCart then
        local cart = nearestNamed({"gold cart", "carrito", "minecart"})
        if cart then
            ev.goldCart = cart.name .. " "
                .. tostring(math.floor(cart.dist)) .. "m"
        end
    end
    ev.escape = findText(texts, {"escape in", "escapa en", "escape:",
        "time to escape", "tiempo para escapar", "leave in"})
    -- Best Robbery Time (sesion): mejor momento real observado, cuando
    -- hubo llave/boveda detectada y mayor ganancia/min de la sesion.
    local st = realStats()
    if (ev.goldenKey or ev.goldVault) and st.income
        and (not session.robberyBest or st.income > session.robberyBest) then
        session.robberyBest = st.income
        session.robberyBestAt = os.date("%I:%M:%S %p")
    end
    ev.bestRobbery = session.robberyBest
        and (fmtStat(session.robberyBest) .. "/min a las "
            .. tostring(session.robberyBestAt)) or nil
    for k, v in pairs(ev) do
        if v and not session.eventSeen[k] then
            session.eventSeen[k] = true
            notify("Evento detectado: " .. string.sub(tostring(v), 1, 40))
        elseif not v then
            session.eventSeen[k] = nil
        end
    end
    detectCache.events, detectCache.at = ev, os.clock()
    return ev
end
local function vacuumInfo()
    if detectCache.vac and os.clock() - detectCache.at < 1 then
        return detectCache.vac
    end
    local info = { tools = {} }
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local function scanTools(container, where)
        if not container then return end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and nameHas(t, {"vac", "aspir"}) then
                info.tools[#info.tools + 1] = t.Name .. " (" .. where .. ")"
                local lt = low(t.Name)
                if string.find(lt, "mega", 1, true) then info.mega = t.Name end
                if string.find(lt, "black hole", 1, true)
                    or string.find(lt, "agujero negro", 1, true) then
                    info.blackHole = t.Name
                end
            end
        end
    end
    scanTools(char, "equipada")
    scanTools(bp, "mochila")
    local _, bagMax = guiBag()
    info.capacity = bagMax
    -- Upgrades/precios reales de la GUI: Mega Vac, Black Hole, aspiradora.
    info.upgrades = {}
    for _, u in ipairs(guiUpgrades()) do
        local lt = low(u.text)
        if string.find(lt, "vac", 1, true)
            or string.find(lt, "aspir", 1, true)
            or string.find(lt, "mega", 1, true)
            or string.find(lt, "black hole", 1, true)
            or string.find(lt, "agujero", 1, true)
            or string.find(lt, "capacity", 1, true)
            or string.find(lt, "capacidad", 1, true)
            or string.find(lt, "bag", 1, true)
            or string.find(lt, "bolsa", 1, true) then
            info.upgrades[#info.upgrades + 1] = u
            if string.find(lt, "mega", 1, true) and not info.mega then
                info.mega = u.text
            end
            if (string.find(lt, "black hole", 1, true)
                or string.find(lt, "agujero", 1, true))
                and not info.blackHole then
                info.blackHole = u.text
            end
        end
    end
    detectCache.vac = info
    return info
end

-- ---------- plantilla principal STAR BABY ----------
local function mk(className, parent, props)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function corner(parent, radius)
    return mk("UICorner", parent, { CornerRadius = UDim.new(0, radius) })
end
local function label(parent, text, size, bold, color)
    return mk("TextLabel", parent, {
        BackgroundTransparency = 1,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        Text = text,
        TextSize = size,
        TextColor3 = color or Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
    })
end

-- Animaciones ligeras (movil): pocos tweens, sin loops pesados.
local function tween(obj, time, props, repeatCount, reverses)
    local info = TweenInfo.new(time, Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out, repeatCount or 0, reverses or false)
    local tw = TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end
local function pressAnim(btn)
    local scale = mk("UIScale", btn, { Scale = 1 })
    btn.MouseButton1Down:Connect(function()
        tween(scale, 0.06, { Scale = 1.08 })
    end)
    btn.MouseButton1Up:Connect(function()
        tween(scale, 0.08, { Scale = 1 })
    end)
    btn.MouseLeave:Connect(function()
        tween(scale, 0.08, { Scale = 1 })
    end)
    return scale
end
local function shine(obj, seconds)
    local grad = mk("UIGradient", obj, {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(139, 92, 246)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(139, 92, 246)),
        }),
        Offset = Vector2.new(-1, 0),
    })
    tween(grad, seconds or 2.4, { Offset = Vector2.new(1, 0) }, -1, false)
    return grad
end

local gui = mk("ScreenGui", playerGui, {
    Name = "StarBabyShredBillion",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local main = mk("Frame", gui, {
    Name = "Main",
    AnchorPoint = Vector2.new(0, 0),
    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
    BorderSizePixel = 0,
    Active = true,
    ClipsDescendants = true,
    ZIndex = 10,
})
corner(main, 18)
do
    -- 1) Borde violeta moviendose: degradado girando + pulso suave.
    local border = mk("UIStroke", main, {
        Name = "AnimBorder",
        Color = Color3.fromRGB(167, 139, 250),
        Thickness = 1.5,
        Transparency = 0.25,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    local grad = mk("UIGradient", border, {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(76, 29, 149)),
            ColorSequenceKeypoint.new(0.35, Color3.fromRGB(196, 181, 253)),
            ColorSequenceKeypoint.new(0.65, Color3.fromRGB(139, 92, 246)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(76, 29, 149)),
        }),
        Rotation = 0,
    })
    tween(grad, 3.5, { Rotation = 360 }, -1, false)
    tween(border, 1.4, { Transparency = 0.05, Thickness = 2.2 }, -1, true)
end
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
    Position = UDim2.new(0.19, -14, 0, 0),
    Size = UDim2.new(0.81, 14, 1, 0),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.05,
    BorderSizePixel = 0,
    ZIndex = 0,
    ClipsDescendants = true,
})
corner(veil, 18)
do
    -- 6) Particulas/estrellas atras: 16 puntitos, detras del
    -- contenido, suben despacio. No tapan ni reciben toques.
    for i = 1, 16 do
        local size = 2 + (i % 3)
        local star = mk("Frame", main, {
            Name = "AnimStar",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(math.random(4, 96) / 100, 0,
                math.random(6, 96) / 100, 0),
            Size = UDim2.new(0, size, 0, size),
            BackgroundColor3 = i % 3 == 0
                and Color3.fromRGB(255, 255, 255)
                or Color3.fromRGB(167, 139, 250),
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            Active = false,
            ZIndex = 1,
        })
        corner(star, size)
        local dur = 5 + (i % 5)
        tween(star, dur, {
            Position = UDim2.new(star.Position.X.Scale, 0, -0.04, 0),
        }, -1, false)
        tween(star, 1 + (i % 4) * 0.35,
            { BackgroundTransparency = 0.15 }, -1, true)
    end
end

do
    local function snapMain(center)
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        if type(vp) ~= "userdata" or type(vp.X) ~= "number" then
            main.Size = UDim2.new(0, 820, 0, 460)
            return
        end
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
    local cam = Workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            snapMain()
        end)
    end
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
local thumb = mk("ImageLabel", sidebar, {
    Position = UDim2.new(0, 10, 0, 14),
    Size = UDim2.new(0, 28, 0, 28),
    BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxassetid://112005693878234",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(thumb, 8)
-- 2) Logo flotando despacio.
tween(thumb, 1.6, { Position = UDim2.new(0, 10, 0, 18) }, -1, true)
local nameLbl = label(sidebar, "乂 DELTA X", 13, true, Color3.fromRGB(167, 139, 250))
nameLbl.Position = UDim2.new(0, 44, 0, 14)
nameLbl.Size = UDim2.new(1, -46, 0, 18)
shine(nameLbl, 3)
local subLbl = label(sidebar, "SHRED A BILLION", 10, true, Color3.fromRGB(196, 181, 253))
subLbl.Position = UDim2.new(0, 44, 0, 32)
subLbl.Size = UDim2.new(1, -46, 0, 14)
local gameLbl = label(sidebar, "STAR BABY", 11, false, Color3.fromRGB(170, 170, 170))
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
local navNames = { "Dinero", "Auto", "Eventos", "Aspiradoras", "Estadisticas", "Mejoras", "Destruccion", "Jugador", "Visual", "Servidor", "Config" }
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
mk("UIListLayout", nav, {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
mk("UIPadding", nav, {
    PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 10),
    PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8),
})
local sectionLbl = label(nav, "MAIN", 10, true, Color3.fromRGB(120, 120, 125))
sectionLbl.LayoutOrder = 0
sectionLbl.Size = UDim2.new(1, 0, 0, 14)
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
local title = label(content, "乂 DELTA X", 16, true, Color3.fromRGB(167, 139, 250))
title.Position = UDim2.new(0, 18, 0, 14)
title.Size = UDim2.new(1, -90, 0, 22)
local status = label(content, "SHRED A BILLION", 11, false,
    Color3.fromRGB(200, 200, 200))
status.Position = UDim2.new(0, 18, 0, 36)
status.Size = UDim2.new(1, -90, 0, 14)
shine(title, 2.4)
do
    -- 12) Estado Auto comida con puntitos moviendose.
    local baseText = "SHRED A BILLION"
    local dots = 0
    statusCallback = function(text)
        baseText = text
        status.Text = text
    end
    task.spawn(function()
        while gui.Parent do
            task.wait(0.45)
            if state.autoVac
                and string.sub(baseText, 1, 12) == "Auto aspirar" then
                dots = dots % 3 + 1
                status.Text = baseText .. string.rep(".", dots)
            elseif status.Text ~= baseText then
                status.Text = baseText
            end
        end
    end)
end
do
    -- 10) Notificacion que entra de lado (dentro del menu).
    local toast = mk("Frame", main, {
        Name = "AnimToast",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 230, 0, 56),
        Size = UDim2.new(0, 218, 0, 36),
        BackgroundColor3 = Color3.fromRGB(24, 16, 40),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Visible = false,
        Active = false,
        ZIndex = 40,
    })
    corner(toast, 10)
    mk("UIStroke", toast, {
        Color = Color3.fromRGB(167, 139, 250),
        Thickness = 1,
        Transparency = 0.25,
    })
    local toastText = label(toast, "", 11, true,
        Color3.fromRGB(237, 233, 255))
    toastText.Position = UDim2.new(0, 10, 0, 4)
    toastText.Size = UDim2.new(1, -20, 1, -8)
    toastText.TextWrapped = true
    toastText.ZIndex = 41
    local toastGen = 0
    toastCallback = function(text)
        toastGen = toastGen + 1
        local gen = toastGen
        toastText.Text = text
        toast.Visible = true
        toast.Position = UDim2.new(1, 230, 0, 56)
        tween(toast, 0.18, { Position = UDim2.new(1, -12, 0, 56) })
        task.delay(2, function()
            if gen ~= toastGen or not toast.Parent then return end
            tween(toast, 0.15, { Position = UDim2.new(1, 230, 0, 56) })
            task.delay(0.16, function()
                if gen == toastGen and toast.Parent then
                    toast.Visible = false
                end
            end)
        end)
    end
end

local minBtn = mk("TextButton", content, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -64, 0, 10),
    Size = UDim2.new(0, 24, 0, 24),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "-",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    BorderSizePixel = 0,
})
local closeBtn = mk("TextButton", content, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -36, 0, 10),
    Size = UDim2.new(0, 24, 0, 24),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "X",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    BorderSizePixel = 0,
})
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
pressAnim(minBtn)
pressAnim(closeBtn)
do
    -- 11) Boton minimizado brillando/pulsando.
    local glow = mk("UIStroke", floatBtn, {
        Color = Color3.fromRGB(167, 139, 250),
        Thickness = 1.5,
        Transparency = 0.35,
    })
    local pulse = mk("UIScale", floatBtn, { Scale = 1 })
    tween(glow, 0.9, { Transparency = 0, Thickness = 3 }, -1, true)
    tween(pulse, 0.9, { Scale = 1.07 }, -1, true)
end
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
        local cam = Workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(9999, 9999)
        local x = frameStart.X.Scale * vp.X + frameStart.X.Offset + delta.X
        local y = frameStart.Y.Scale * vp.Y + frameStart.Y.Offset + delta.Y
        x = math.max(0, math.min(x, math.max(0, vp.X - main.AbsoluteSize.X)))
        y = math.max(0, math.min(y, math.max(0, vp.Y - main.AbsoluteSize.Y)))
        main.Position = UDim2.new(0, math.floor(x + 0.5), 0, math.floor(y + 0.5))
    end
end)

local order = 0
local renderers = {}
local live = {}
local pageFrame = mk("ScrollingFrame", content, {
    Name = "Page",
    Position = UDim2.new(0, 18, 0, 80),
    Size = UDim2.new(1, -36, 1, -124),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
    ScrollBarImageTransparency = 0.35,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ClipsDescendants = true,
})
mk("UIListLayout", pageFrame, {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
mk("UIPadding", pageFrame, { PaddingBottom = UDim.new(0, 10) })
local pageGen = 0
local function showPage(name)
    -- Una sola pagina a la vez: se oculta mientras se limpia
    -- y se vuelve a renderizar, para que las tarjetas de la
    -- pagina anterior no se vean encimadas con las nuevas.
    pageGen = pageGen + 1
    local gen = pageGen
    pageFrame.Visible = false
    for _, child in ipairs(pageFrame:GetChildren()) do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
    live = {}
    order = 0
    pageFrame.CanvasPosition = Vector2.new(0, 0)
    for pageName, btn in pairs(navButtons) do
        btn.BackgroundColor3 = Color3.fromRGB(76, 29, 149)
        btn.BackgroundTransparency = pageName == name and 0 or 1
    end
    title.Text = name == "Dinero" and "乂 DELTA X" or name
    if renderers[name] then renderers[name](pageFrame) end
    if gen ~= pageGen then return end
    pageFrame.Visible = true
    -- 5) Pagina entrando deslizando + tarjetas creciendo en orden.
    pageFrame.Position = UDim2.new(0, 44, 0, 80)
    tween(pageFrame, 0.14, { Position = UDim2.new(0, 18, 0, 80) })
    local idx = 0
    for _, child in ipairs(pageFrame:GetChildren()) do
        if child:IsA("Frame") then
            idx = idx + 1
            local sc = mk("UIScale", child, { Scale = 0.97 })
            task.delay(math.min(idx * 0.015, 0.1), function()
                if gen == pageGen and sc.Parent then
                    tween(sc, 0.12, { Scale = 1 })
                end
            end)
        end
    end
end

for i, name in ipairs(navNames) do
    local btn = mk("TextButton", nav, {
        LayoutOrder = i,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Color3.fromRGB(38, 38, 42),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = name,
        TextSize = 14,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    })
    corner(btn, 10)
    pressAnim(btn)
    navButtons[name] = btn
    btn.MouseButton1Click:Connect(function() showPage(name) end)
end

local function card(page, text, sub)
    order = order + 1
    local frame = mk("Frame", page, {
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, sub and 62 or 44),
        BackgroundColor3 = Color3.fromRGB(18, 18, 20),
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
    })
    corner(frame, 12)
    local t = label(frame, text, 14, true)
    t.Position = UDim2.new(0, 14, 0, 8)
    t.Size = UDim2.new(1, -28, 0, 20)
    if sub then
        local s = label(frame, sub, 11, false, Color3.fromRGB(190, 190, 190))
        s.Position = UDim2.new(0, 14, 0, 30)
        s.Size = UDim2.new(1, -28, 0, 26)
        s.TextWrapped = true
    end
    return frame
end

local function toggle(page, text, sub, key, onChange)
    local frame = card(page, text, sub)
    -- 4) Toggle que se desliza: pista + bolita + ON/OFF.
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.new(0, 64, 0, 30),
        BackgroundColor3 = state[key]
            and accentColor()
            or Color3.fromRGB(55, 55, 62),
        Font = Enum.Font.GothamBold,
        Text = "",
        TextSize = 11,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    corner(btn, 15)
    local knob = mk("Frame", btn, {
        Name = "Knob",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = state[key] and UDim2.new(1, -27, 0.5, 0)
            or UDim2.new(0, 3, 0.5, 0),
        Size = UDim2.new(0, 24, 0, 24),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 3,
    })
    corner(knob, 12)
    local stateLbl = label(btn, state[key] and "ON" or "OFF", 10, true)
    stateLbl.AnchorPoint = Vector2.new(0.5, 0.5)
    stateLbl.Position = state[key] and UDim2.new(0, 18, 0.5, 0)
        or UDim2.new(1, -18, 0.5, 0)
    stateLbl.Size = UDim2.new(0, 30, 0, 14)
    stateLbl.TextXAlignment = Enum.TextXAlignment.Center
    stateLbl.ZIndex = 2
    pressAnim(btn)
    btn.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        local on = state[key]
        stateLbl.Text = on and "ON" or "OFF"
        tween(knob, 0.12, {
            Position = on and UDim2.new(1, -27, 0.5, 0)
                or UDim2.new(0, 3, 0.5, 0),
        })
        tween(stateLbl, 0.12, {
            Position = on and UDim2.new(0, 18, 0.5, 0)
                or UDim2.new(1, -18, 0.5, 0),
        })
        tween(btn, 0.12, {
            BackgroundColor3 = on and accentColor()
                or Color3.fromRGB(55, 55, 62),
        })
        saveConfig({ uiX = main.Position.X.Offset, uiY = main.Position.Y.Offset })
        if onChange then onChange(state[key]) end
    end)
    return btn
end

local function button(page, text, sub, fn, btnText)
    local frame = card(page, text, sub)
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.new(0, 86, 0, 30),
        BackgroundColor3 = accentColor(),
        Font = Enum.Font.GothamBold,
        Text = btnText or "IR",
        TextSize = 13,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    })
    corner(btn, 10)
    pressAnim(btn)
    btn.MouseButton1Click:Connect(fn)
    return btn
end

-- 8) Barra de Income llenandose (debajo de las stats).
local function addIncomeBar(frame)
    frame.Size = UDim2.new(1, 0, 0, 76)
    local track = mk("Frame", frame, {
        Name = "IncomeTrack",
        Position = UDim2.new(0, 14, 1, -14),
        Size = UDim2.new(1, -28, 0, 6),
        BackgroundColor3 = Color3.fromRGB(45, 38, 70),
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        Active = false,
    })
    corner(track, 3)
    local fill = mk("Frame", track, {
        Name = "IncomeFill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(167, 139, 250),
        BorderSizePixel = 0,
        Active = false,
        ClipsDescendants = true,
    })
    corner(fill, 3)
    shine(fill, 1.8)
    return fill
end



renderers.Dinero = function(page)
    live.stats = card(page, "DINERO EN TIEMPO REAL", "Monedas -- | Bolsa --")
    live.incomeFill = addIncomeBar(live.stats)
    live.rates = card(page, "GANANCIAS", "Por seg -- | min -- | hora --")
    live.goal = card(page, "OBJETIVO / BILLON", "Progreso --")
    live.goalFill = addIncomeBar(live.goal)
    button(page, "Cambiar objetivo", "10K, 100K, 1M, 10M, 100M, 1B.", function()
        local goals = {10000, 100000, 1000000, 10000000, 100000000, 1000000000}
        local nxt = goals[1]
        for i, g in ipairs(goals) do
            if state.goal == g then nxt = goals[i % #goals + 1] end
        end
        state.goal = nxt
        saveConfig()
        setStatus("Objetivo: " .. fmtStat(nxt))
    end, "META")
    live.history = card(page, "HISTORIAL DE LA SESION", "Todavia sin ganancias")
end

renderers.Auto = function(page)
    live.fastSell = card(page, "FAST SELL (prioridad maxima)",
        "Estado: revisando disponibilidad...")
    toggle(page, "FAST SELL automatico",
        "Vende en cuanto la bolsa se llena, sin esperas. Si no, te deja caminar.",
        "fastSell",
        function(on) if on then task.spawn(fastSellLoop) end end)
    button(page, "VENDER AHORA (FAST SELL)",
        "Vende ya lo que traigas en la bolsa, sin repetir si no esta disponible.",
        function() task.spawn(function() depositAtShredder("FAST SELL") end) end,
        "SELL")
    toggle(page, "Auto Collect (aspirar)",
        "Equipa tu aspiradora y va por los billetes.", "autoVac",
        function(on) if on then task.spawn(autoVacLoop) end end)
    toggle(page, "Auto Destroy / Sell (triturar)",
        "Solo vende con la bolsa llena; si no, espera sin moverte.", "autoShred",
        function(on) if on then task.spawn(autoShredLoop) end end)
    toggle(page, "Auto Upgrade (gasta monedas)",
        "Pulsa botones reales Upgrade/Buy de la tienda.", "autoUpgrade",
        function(on) if on then task.spawn(autoUpgradeLoop) end end)
    toggle(page, "Auto Rebirth",
        "Solo si el juego muestra boton real de renacer.", "autoRebirth",
        function(on) if on then task.spawn(autoRebirthLoop) end end)
    toggle(page, "Auto Farm",
        "Solo vende con la bolsa llena; si no, espera sin moverte.", "autoFarm",
        function(on) if on then task.spawn(autoFarmLoop) end end)
    button(page, "Detener automatizacion", "Apaga todo lo automatico.", function()
        stopAutomation()
        showPage("Auto")
    end, "STOP")
end

renderers.Eventos = function(page)
    live.events = card(page, "EVENTOS Y MECANICAS (GUI real)",
        "Night Warning -- | Monster Alert --")
    live.events2 = card(page, "ORO Y ESCAPE",
        "Golden Key -- | Gold Vault -- | Gold Cart --")
    live.events3 = card(page, "ESCAPE / BEST ROBBERY TIME",
        "Escape Timer -- | Best Robbery --")
    toggle(page, "ESP llave y monstruos",
        "Marca llave dorada y monstruos/NPC en el mapa.", "espKey",
        function(on) if on then refreshEsp() else clearEsp() end end)
end

renderers.Aspiradoras = function(page)
    live.vac = card(page, "ASPIRADORA ACTUAL",
        "Vacuum -- | Capacidad --")
    live.vacUp = card(page, "VACUUM UPGRADES / PRECIOS",
        "Abre la tienda del juego para ver precios reales")
    live.vacSpecial = card(page, "MEGA VAC / BLACK HOLE",
        "Mega Vac -- | Black Hole --")
end

renderers.Estadisticas = function(page)
    live.totals = card(page, "TOTALES",
        "Total Cash -- | Collected -- | Shredded --")
    live.totals2 = card(page, "ORO / GANANCIAS",
        "Gold Collected -- | Earnings/min --")
    live.records = card(page, "ROBBERY RECORDS (sesion)",
        "Mejor venta -- | Venta mas rapida --")
end

renderers.Mejoras = function(page)
    live.upgrades = card(page, "MEJORAS EN LA TIENDA",
        "Abre la tienda del juego para ver precios reales")
    toggle(page, "Auto Upgrade (gasta monedas)",
        "Pulsa botones reales Upgrade/Buy.", "autoUpgrade",
        function(on) if on then task.spawn(autoUpgradeLoop) end end)
end

renderers.Destruccion = function(page)
    live.destroyed = card(page, "DESTRUIDO EN LA SESION", "Cantidad -- | Veces --")
    live.shredDiag = card(page, "DIAGNOSTICO TRITURADORA", "Buscando...")
    live.objects = card(page, "OBJETOS DESTRUIBLES CERCANOS", "Buscando billetes...")
    button(page, "Ir a la trituradora", "Te lleva directo.", function()
        local sh = findShredder()
        if sh then goShredder(sh) setStatus(shredDiagText())
        else setStatus("No detecto trituradora. Prompts cerca: "
            .. nearbyPromptsText()) end
    end, "IR")
end

renderers.Jugador = function(page)
    live.player = card(page, "ESTADISTICAS", "Velocidad -- | Sesion -- | Record --")
    toggle(page, "Velocidad",
        tostring(state.speed) .. ". El juego puede regresarla.", "speedOn")
    button(page, "Velocidad +25",
        "Ahora: " .. tostring(state.speed) .. " (max 500).", function()
            state.speed = math.min(state.speed + 25, 500)
            state.speedOn = true
            saveConfig()
            showPage("Jugador")
        end, "+25")
    button(page, "Velocidad -25",
        "Ahora: " .. tostring(state.speed) .. " (min 16).", function()
            state.speed = math.max(state.speed - 25, 16)
            saveConfig()
            showPage("Jugador")
        end, "-25")
    toggle(page, "Salto", "75.", "jumpOn")
    toggle(page, "Anti-AFK", "Para que no te saque por estar quieto.", "antiAfk")
end

renderers.Visual = function(page)
    toggle(page, "ESP de dinero",
        "Nombre y distancia de billetes cercanos.", "espMoney",
        function(on) if on then refreshEsp() else clearEsp() end end)
    toggle(page, "ESP llave y monstruos",
        "Marca llave dorada y monstruos/NPC.", "espKey",
        function(on) if on then refreshEsp() else clearEsp() end end)
    toggle(page, "Mostrar distancia en ESP", "Metros junto al nombre.", "espDist",
        function() refreshEsp() end)
end

renderers.Servidor = function(page)
    live.sys = card(page, "SERVIDOR", "Jugadores -- | Ping -- | FPS --")
    button(page, "Volver a entrar (rejoin)",
        "Mismo lugar, servidor nuevo.", function()
            pcall(function()
                if game.JobId and game.JobId ~= "" then
                    TeleportService:TeleportToPlaceInstance(
                        game.PlaceId, game.JobId, LocalPlayer)
                else
                    TeleportService:Teleport(game.PlaceId, LocalPlayer)
                end
            end)
        end, "REJOIN")
end

renderers.Config = function(page)
    toggle(page, "Notificaciones", "Hitos y avisos de DELTA X.", "notify")
    button(page, "Color del menu", "Violeta, azul o verde. Ahora: " .. state.accent,
        function()
            local orderC = {"violeta", "azul", "verde"}
            for i, c in ipairs(orderC) do
                if state.accent == c then state.accent = orderC[i % 3 + 1] end
            end
            saveConfig()
            showPage("Config")
        end, "COLOR")
    button(page, "Menu mas grande", "Tamano actual x" .. tostring(state.uiScale),
        function()
            state.uiScale = math.min(state.uiScale + 0.1, 1.3)
            main.Size = UDim2.new(0, math.floor(820 * state.uiScale),
                0, math.floor(460 * state.uiScale))
            saveConfig()
            showPage("Config")
        end, "+")
    button(page, "Menu mas chico", "Tamano actual x" .. tostring(state.uiScale),
        function()
            state.uiScale = math.max(state.uiScale - 0.1, 0.7)
            main.Size = UDim2.new(0, math.floor(820 * state.uiScale),
                0, math.floor(460 * state.uiScale))
            saveConfig()
            showPage("Config")
        end, "-")
    button(page, "Centrar menu", "Lo pone en el centro.", function()
        local cam = Workspace.CurrentCamera
        if cam then
            local vp = cam.ViewportSize
            main.Position = UDim2.new(0,
                math.floor((vp.X - main.AbsoluteSize.X) / 2), 0,
                math.floor((vp.Y - main.AbsoluteSize.Y) / 2))
        end
        saveConfig({ uiX = main.Position.X.Offset, uiY = main.Position.Y.Offset })
    end, "CENTRAR")
    button(page, "Ocultar menu", "Queda el boton flotante.", function()
        main.Visible = false
        floatBtn.Visible = true
    end, "OCULTAR")
    button(page, "Restaurar configuracion", "Vuelve a los valores de fabrica.",
        function()
            stopAutomation()
            state.speed, state.jump, state.uiScale = 100, 75, 1
            state.accent, state.goal, state.notify = "violeta", 1000000000, true
            state.espMoney, state.espKey, state.espDist = false, false, true
            state.speedOn, state.jumpOn = false, false
            clearEsp()
            saveConfig()
            showPage("Config")
            notify("Configuracion restaurada")
        end, "RESET")
end

if loadedConfig and type(loadedConfig.uiX) == "number"
    and type(loadedConfig.uiY) == "number" then
    main.Position = UDim2.new(0, loadedConfig.uiX, 0, loadedConfig.uiY)
end
if state.uiScale ~= 1 then
    main.Size = UDim2.new(0, math.floor(main.AbsoluteSize.X * state.uiScale),
        0, math.floor(main.AbsoluteSize.Y * state.uiScale))
end
-- Si la config dejo algo prendido, arranca su loop.
if state.autoVac then task.spawn(autoVacLoop) end
if state.autoShred then task.spawn(autoShredLoop) end
if state.fastSell then task.spawn(fastSellLoop) end
if state.autoUpgrade then task.spawn(autoUpgradeLoop) end
if state.autoFarm then task.spawn(autoFarmLoop) end
if state.autoRebirth then task.spawn(autoRebirthLoop) end

task.spawn(function()
    local shown = {}
    local animGen = 0
    while gui.Parent and isCurrentRun() do
        task.wait(1)
        local st = realStats()
        animGen = animGen + 1
        local gen = animGen
        local function setSub(frame, text)
            if not frame or not frame.Parent then return end
            for _, child in ipairs(frame:GetChildren()) do
                if child:IsA("TextLabel") and child.TextSize == 11 then
                    child.Text = text
                end
            end
        end
        -- Barra: se llena con el % real de tu bolsa.
        if live.incomeFill and live.incomeFill.Parent then
            local pct = st.bagPct and (st.bagPct / 100) or 0
            pct = math.max(0, math.min(pct, 1))
            tween(live.incomeFill, 0.35, { Size = UDim2.new(pct, 0, 1, 0) })
        end
        -- Numeros de stats subiendo animados hasta el valor real.
        local from = {}
        for _, k in ipairs({ "coins", "bag", "income" }) do
            from[k] = shown[k]
            if from[k] == nil then from[k] = st[k] end
        end
        for step = 1, 7 do
            if gen ~= animGen or not gui.Parent then break end
            local t = step / 7
            local cur = {}
            for _, k in ipairs({ "coins", "bag", "income" }) do
                if st[k] == nil or from[k] == nil then cur[k] = st[k]
                else cur[k] = from[k] + (st[k] - from[k]) * t end
                shown[k] = cur[k]
            end
            setSub(live.stats, "Monedas " .. fmtStat(cur.coins)
                .. " | Bolsa $" .. fmtStat(cur.bag)
                .. (st.bagMax and (" / $" .. fmtStat(st.bagMax)) or "")
                .. (st.bagPct and (" (" .. tostring(st.bagPct) .. "%)") or "")
                .. " | Billetes " .. tostring(st.money))
            setSub(live.tracker, "Monedas " .. deltaText(st, "coins")
                .. " | Income/min " .. fmtStat(cur.income)
                .. " | Session " .. string.format("%.1f min", st.sessionMins))
            if step < 7 then task.wait(0.04) end
        end
        -- Seguimiento real: destruido = bolsa que baja al triturar.
        if type(st.bag) == "number" then
            if session.lastBag and st.bag < session.lastBag then
                local dropped = session.lastBag - st.bag
                session.destroyed = session.destroyed + dropped
                session.destroyedCount = session.destroyedCount + 1
                addHistory("Triturado $" .. fmtStat(dropped))
            end
            if session.lastBag and st.bag > session.lastBag then
                session.collected = session.collected
                    + (st.bag - session.lastBag)
            end
            session.lastBag = st.bag
        end
        do
            local gold = leaderStat({"gold", "oro"})
            if type(gold) == "number" then
                if session.lastGold and gold > session.lastGold then
                    session.goldCollected = (session.goldCollected or 0)
                        + (gold - session.lastGold)
                elseif session.goldCollected == nil then
                    session.goldCollected = 0
                end
                session.lastGold = gold
            end
        end
        if type(st.coins) == "number" then
            if st.coins > (state.recordCoins or 0) then
                state.recordCoins = st.coins
            end
            local marks = {1000, 10000, 100000, 1000000, 10000000,
                100000000, 1000000000}
            for _, m in ipairs(marks) do
                if st.coins >= m and session.milestone < m then
                    session.milestone = m
                    notify("Llegaste a " .. fmtStat(m) .. " monedas")
                    addHistory("Hito " .. fmtStat(m) .. " monedas")
                end
            end
            if session.lastCoins and st.coins > session.lastCoins then
                addHistory("+" .. fmtStat(st.coins - session.lastCoins)
                    .. " monedas")
            end
            session.lastCoins = st.coins
        end
        local perMin = st.income
        setSub(live.rates, "Por seg " .. fmtStat(perMin and perMin / 60)
            .. " | min " .. fmtStat(perMin)
            .. " | hora " .. fmtStat(perMin and perMin * 60)
            .. " | Destruido $" .. fmtStat(session.destroyed))
        local goalPct = (type(st.progress) == "number" and state.goal > 0)
            and math.min(st.progress / state.goal * 100, 100) or nil
        setSub(live.goal, "Objetivo " .. fmtStat(state.goal)
            .. " | Vas $" .. fmtStat(st.progress)
            .. (goalPct and (" (" .. string.format("%.1f", goalPct) .. "%)") or "")
            .. " | Falta $" .. fmtStat(type(st.progress) == "number"
                and math.max(state.goal - st.progress, 0) or nil))
        if live.goalFill and live.goalFill.Parent and goalPct then
            tween(live.goalFill, 0.35,
                { Size = UDim2.new(goalPct / 100, 0, 1, 0) })
        end
        setSub(live.history, #session.history > 0
            and table.concat(session.history, " | ")
            or "Todavia sin ganancias en la sesion")
        setSub(live.destroyed, "Destruido $" .. fmtStat(session.destroyed)
            .. " | Veces " .. tostring(session.destroyedCount)
            .. " | Bolsa $" .. fmtStat(st.bag)
            .. " | Billetes en mapa " .. tostring(st.money))
        setSub(live.shredDiag, shredDiagText())
        do
            local objs = moneyObjects()
            local parts = {}
            for i = 1, math.min(#objs, 6) do
                parts[#parts + 1] = objs[i].name .. " "
                    .. tostring(math.floor(objs[i].dist)) .. "m"
            end
            setSub(live.objects, #parts > 0 and table.concat(parts, " | ")
                or "No detecto billetes en este servidor")
        end
        do
            local ups = guiUpgrades()
            local parts = {}
            for i = 1, math.min(#ups, 6) do
                local u = ups[i]
                local falta = (u.price and type(st.coins) == "number")
                    and math.max(u.price - st.coins, 0) or nil
                parts[#parts + 1] = string.sub(u.text, 1, 28)
                    .. (falta and falta > 0 and (" falta " .. fmtStat(falta))
                        or (u.price and " alcanzable" or ""))
                if u.price and type(st.coins) == "number"
                    and st.coins >= u.price and not session.affordable[u.text] then
                    session.affordable[u.text] = true
                    notify("Ya puedes comprar una mejora")
                end
            end
            setSub(live.upgrades, #parts > 0 and table.concat(parts, " | ")
                or "Abre la tienda del juego para ver precios reales")
        end
        do
            local _, hum = characterParts()
            setSub(live.player, "Velocidad "
                .. tostring(hum and math.floor(hum.WalkSpeed) or "--")
                .. " | Sesion " .. string.format("%.1f min", st.sessionMins)
                .. " | Ganado " .. deltaText(st, "coins")
                .. " | Record " .. fmtStat(state.recordCoins))
        end
        do
            local avail, why = sellAvailable()
            setSub(live.fastSell, "FAST SELL: "
                .. (session.sellBusy and "vendiendo..."
                    or (avail and "disponible" or ("no disponible: " .. why)))
                .. " | Ultima venta "
                .. (session.lastSellAmount
                    and ("$" .. fmtStat(session.lastSellAmount) .. " en "
                        .. string.format("%.2f", session.lastSellSecs or 0)
                        .. "s a las " .. tostring(session.lastSellAt))
                    or "--"))
            local ev = detectEvents()
            setSub(live.events, "Night Warning "
                .. string.sub(tostring(ev.night or "--"), 1, 42)
                .. " | Monster Alert "
                .. string.sub(tostring(ev.monster or "--"), 1, 42))
            setSub(live.events2, "Golden Key "
                .. string.sub(tostring(ev.goldenKey or "--"), 1, 36)
                .. " | Gold Vault "
                .. string.sub(tostring(ev.goldVault or "--"), 1, 36)
                .. " | Gold Cart "
                .. string.sub(tostring(ev.goldCart or "--"), 1, 36))
            setSub(live.events3, "Escape Timer "
                .. string.sub(tostring(ev.escape or "--"), 1, 42)
                .. " | Best Robbery Time "
                .. tostring(ev.bestRobbery or "--"))
            local vac = vacuumInfo()
            setSub(live.vac, "Vacuum "
                .. (#vac.tools > 0 and table.concat(vac.tools, " | ") or "--")
                .. " | Capacidad bolsa $"
                .. fmtStat(vac.capacity))
            local vparts = {}
            for i = 1, math.min(#vac.upgrades, 6) do
                local u = vac.upgrades[i]
                local falta = (u.price and type(st.coins) == "number")
                    and math.max(u.price - st.coins, 0) or nil
                vparts[#vparts + 1] = string.sub(u.text, 1, 30)
                    .. (falta and falta > 0
                        and (" falta " .. fmtStat(falta))
                        or (u.price and " alcanzable" or ""))
            end
            setSub(live.vacUp, #vparts > 0
                and table.concat(vparts, " | ")
                or "Abre la tienda del juego para ver precios reales")
            setSub(live.vacSpecial, "Mega Vac "
                .. string.sub(tostring(vac.mega or "--"), 1, 40)
                .. " | Black Hole "
                .. string.sub(tostring(vac.blackHole or "--"), 1, 40))
            local totalCash = (type(st.coins) == "number"
                or type(st.bag) == "number")
                and ((st.coins or 0) + (st.bag or 0)) or nil
            setSub(live.totals, "Total Cash " .. fmtStat(totalCash)
                .. " | Total Collected $" .. fmtStat(session.collected)
                .. " | Total Shredded $" .. fmtStat(session.destroyed))
            setSub(live.totals2, "Total Gold Collected "
                .. fmtStat(session.goldCollected)
                .. " | Earnings/min " .. fmtStat(st.income)
                .. " | Ventas " .. tostring(session.destroyedCount))
            setSub(live.records, "Mejor venta $"
                .. fmtStat(session.bestSell > 0 and session.bestSell or nil)
                .. " | Venta mas rapida "
                .. (session.fastestSell
                    and (string.format("%.2f", session.fastestSell) .. "s")
                    or "--")
                .. " | Record monedas " .. fmtStat(state.recordCoins))
        end
        setSub(live.sys, "FPS " .. tostring(fpsValue)
            .. " | Ping " .. (pingMs() and (tostring(pingMs()) .. " ms") or "--")
            .. " | Players " .. tostring(#Players:GetPlayers())
            .. " | PlaceId " .. tostring(game.PlaceId))
    end
end)
showPage("Dinero")
notify("乂 DELTA X listo")
print("乂 DELTA X | SHRED A BILLION cargado (SIN KEY, sin probar).")
