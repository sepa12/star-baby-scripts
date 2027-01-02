-- STAR BABY | Pull an Animal / Jala un animal
-- Plantilla principal STAR BABY (la del hub: sidebar 19%, foto de fondo, tarjetas B/N). PlaceId 74881901433804 | GameId/universe 10774891466
-- SIN KEY. Sin probar en juego: la prueba de Brandon manda.
-- Mecanica real: en Wild le echas el lazo a un animal, lo jalas
-- cruzando la linea roja hasta tu parcela huyendo del guardian,
-- lo colocas en tu parcela y entrenas en la banca para Strength.
-- Sin remotes inventados: prompts, herramientas, botones GUI y
-- objetos reales del mapa (animales/guardian/linea roja/parcela/
-- banca/zonas se detectan en vivo por nombre, atributos y textos;
-- lo que no se detecte sale como --). No da dinero ni Strength
-- gratis: solo automatiza lo que el juego ya permite hacer.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = nil
pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local runEnv = nil
pcall(function() runEnv = getgenv and getgenv() or nil end)
if type(runEnv) ~= "table" then runEnv = _G end
runEnv.StarBabyPullAnimalRun = (runEnv.StarBabyPullAnimalRun or 0) + 1
local myRun = runEnv.StarBabyPullAnimalRun
local function alive() return runEnv.StarBabyPullAnimalRun == myRun end
for _, c in ipairs(playerGui:GetChildren()) do if c.Name == "StarBabyPullAnimal" then c:Destroy() end end

local EXPECTED_GAME_ID = 10774891466
local EXPECTED_PLACE_ID = 74881901433804
local function inGame()
    return game.GameId == EXPECTED_GAME_ID or game.PlaceId == EXPECTED_PLACE_ID
end
local function serverKind()
    if game.PlaceId == EXPECTED_PLACE_ID then return "Principal" end
    if game.GameId == EXPECTED_GAME_ID then return "Sub-lugar" end
    return "Otro juego"
end

local function clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end
local state = { speed = 50, jump = 75, zone = "Auto", targetMode = "Cercano" }
local statusText = "Listo"
local statusLabel = nil
local function setStatus(t)
    statusText = t
    if statusLabel then pcall(function() statusLabel.Text = t end) end
end
-- Config guardada (velocidad/salto/zona/objetivo, simple y segura)
pcall(function()
    if readfile and isfile and isfile("StarBabyPullAnimal/config.txt") then
        local s = readfile("StarBabyPullAnimal/config.txt")
        local sp = tonumber(string.match(s, "speed=(%d+)"))
        local jp = tonumber(string.match(s, "jump=(%d+)"))
        local zn = string.match(s, "zone=([^\n]+)")
        local tm = string.match(s, "target=([^\n]+)")
        if sp then state.speed = clamp(sp, 16, 300) end
        if jp then state.jump = clamp(jp, 50, 300) end
        if zn and zn ~= "" then state.zone = zn end
        if tm == "Cercano" or tm == "Mejor" then state.targetMode = tm end
    end
end)
local function saveConfig()
    pcall(function()
        if makefolder and isfolder and not isfolder("StarBabyPullAnimal") then makefolder("StarBabyPullAnimal") end
        if writefile then
            writefile("StarBabyPullAnimal/config.txt",
                "speed=" .. state.speed .. "\njump=" .. state.jump
                .. "\nzone=" .. state.zone .. "\ntarget=" .. state.targetMode)
        end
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
local function hasWord(text, words)
    local t = low(text)
    for _, w in ipairs(words) do if string.find(t, w, 1, true) then return true end end
    return false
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
local function rootPart(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst end
    local p = inst:FindFirstChild("HumanoidRootPart", true)
    if p and p:IsA("BasePart") then return p end
    return inst:FindFirstChildWhichIsA("BasePart", true)
end
local function distTo(pos)
    local r = hrp()
    if not r or not pos then return math.huge end
    return (pos - r.Position).Magnitude
end
local function goTo(pos, yOff)
    local r, c, h = hrp(), char(), hum()
    if not r or not c or not pos then return false end
    local target = pos + Vector3.new(0, yOff or 4, 0)
    for attempt = 1, 3 do
        pcall(function()
            if h then h.Sit = false end
            r.Anchored = false
            r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            r.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            c:PivotTo(CFrame.new(target + Vector3.new(0, (attempt - 1) * 2, 0)))
            r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end)
        task.wait(0.12)
        local now = hrp()
        if now and (now.Position - target).Magnitude <= 8 then return true end
    end
    local now = hrp()
    return now ~= nil and (now.Position - target).Magnitude <= 14
end
-- Caminar de verdad (jalando el animal el teleport puede soltar
-- el lazo): MoveTo reintentando, salto si se atora.
local function walkTo(pos, timeout, stopDist, shouldContinue)
    local h, r = hum(), hrp()
    if not h or not r or not pos then return false end
    stopDist = stopDist or 6
    local deadline = os.clock() + (timeout or 30)
    local lastPos, lastProgress = r.Position, os.clock()
    while alive() and os.clock() < deadline do
        if shouldContinue and not shouldContinue() then return false end
        h, r = hum(), hrp()
        if not h or not r then return false end
        local flat = Vector3.new(pos.X - r.Position.X, 0, pos.Z - r.Position.Z)
        if flat.Magnitude <= stopDist then return true end
        pcall(function() h.Sit = false; h:MoveTo(pos) end)
        task.wait(0.4)
        local now = hrp()
        if now then
            if (now.Position - lastPos).Magnitude > 2 then
                lastPos, lastProgress = now.Position, os.clock()
            elseif os.clock() - lastProgress > 2.5 then
                pcall(function() h.Jump = true end)
                lastProgress = os.clock()
            end
        end
    end
    return distTo(pos) <= stopDist + 6
end
local function nameHas(inst, words) return hasWord(inst.Name, words) end
-- Nunca tocar portales de servidor: esos te sacan del servidor
local function isPortal(inst)
    local cur = inst
    while cur and cur ~= Workspace do
        if hasWord(cur.Name, {"teleport", "portal", "lobby", "reserved", "party pad"}) then
            return true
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
            local txt = low(inst.ActionText) .. " " .. low(inst.ObjectText)
                .. " " .. low(inst.Parent and inst.Parent.Name)
            if hasWord(txt, words) then
                local p = partPos(inst.Parent)
                if p then
                    local d = (p - r.Position).Magnitude
                    if d < bestD then best, bestD = inst, d end
                end
            end
        end
    end
    return best
end
local function isOwnGui(inst)
    local cur = inst
    while cur and cur ~= playerGui do
        if cur.Name == "StarBabyPullAnimal" then return true end
        cur = cur.Parent
    end
    return false
end
local function guiTexts()
    -- Nunca leer nuestra propia ventana (daria stats falsos).
    local out = {}
    pcall(function()
        for _, inst in ipairs(playerGui:GetDescendants()) do
            local shown = inst:IsA("GuiObject") and inst.Visible
            if shown then
                local anc = inst.Parent
                while anc and anc ~= playerGui do
                    if anc:IsA("GuiObject") and not anc.Visible then shown = false break end
                    anc = anc.Parent
                end
            end
            if (inst:IsA("TextLabel") or inst:IsA("TextButton")) and shown
                and not isOwnGui(inst) then
                table.insert(out, {inst = inst, text = tostring(inst.Text or "")})
            end
        end
    end)
    return out
end
local SUFFIX_MULT = {k = 1e3, m = 1e6, b = 1e9, t = 1e12, q = 1e15}
local function parseSuffixNumber(s)
    if not s then return nil end
    local num, suf = string.match(tostring(s), "([%d%.,]+)%s*([KkMmBbTtQq]?)")
    if not num then return nil end
    local v = tonumber((string.gsub(num, ",", "")))
    if not v then return nil end
    return v * (SUFFIX_MULT[low(suf)] or 1)
end
local function parseMoney(s)
    s = tostring(s or "")
    local num, suf = string.match(s, "%$%s*([%d%.,]+)%s*([KkMmBbTtQq]?)")
    if num then
        local v = tonumber((string.gsub(num, ",", "")))
        if v then return v * (SUFFIX_MULT[low(suf)] or 1) end
    end
    return nil
end
local function leaderstat(words)
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if not ls then return nil end
    for _, v in ipairs(ls:GetChildren()) do
        if hasWord(v.Name, words) then
            local ok, val = pcall(function() return v.Value end)
            if ok and type(val) == "number" then return val end
        end
    end
    return nil
end
local function cashValue()
    local v = leaderstat({"cash", "money", "dinero"})
    if v then return v end
    for _, t in ipairs(guiTexts()) do
        local txt = string.gsub(t.text, "%s", "")
        if string.match(txt, "^%$[%d%.,]+[KkMmBbTtQq]?$") then
            return parseMoney(txt)
        end
    end
    return nil
end
local function strengthValue()
    local v = leaderstat({"strength", "fuerza", "power", "poder"})
    if v then return v end
    for _, t in ipairs(guiTexts()) do
        local lt = low(t.text)
        if string.find(lt, "strength", 1, true) or string.find(lt, "fuerza", 1, true) then
            local num = string.match(lt, "[:%s]([%d%.,]+%s*[kmbtq]?)%s*$")
                or string.match(lt, "([%d%.,]+%s*[kmbtq]?)")
            local parsed = parseSuffixNumber(num)
            if parsed then return parsed end
        end
    end
    return nil
end
local function fmtNum(v)
    if not v then return "--" end
    if v >= 1e12 then return string.format("%.2fT", v / 1e12) end
    if v >= 1e9 then return string.format("%.2fB", v / 1e9) end
    if v >= 1e6 then return string.format("%.2fM", v / 1e6) end
    if v >= 1e3 then return string.format("%.1fK", v / 1e3) end
    return tostring(math.floor(v))
end
local function pressButton(btn)
    if not btn then return false end
    local ok = false
    pcall(function()
        if firesignal then
            firesignal(btn.MouseButton1Down); task.wait(0.05)
            firesignal(btn.MouseButton1Up)
            firesignal(btn.MouseButton1Click)
            pcall(function() firesignal(btn.Activated) end)
            ok = true
        end
        if VirtualInputManager and btn.AbsoluteSize.X > 0 then
            local c = btn.AbsolutePosition + btn.AbsoluteSize / 2
            VirtualInputManager:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 1)
            task.wait(0.05)
            VirtualInputManager:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 1)
            ok = true
        end
    end)
    return ok
end
-- Boton GUI visible del juego por palabras; nunca Robux.
local function findGuiButton(words, excludeWords)
    for _, t in ipairs(guiTexts()) do
        local lt = low(t.text)
        if hasWord(lt, words) and not string.find(lt, "robux", 1, true)
            and not string.find(t.text, "R$", 1, true)
            and not (excludeWords and hasWord(lt, excludeWords)) then
            local cur = t.inst
            while cur and cur ~= playerGui do
                if cur:IsA("GuiButton") then return cur, t.text end
                cur = cur.Parent
            end
            if t.inst:IsA("GuiButton") then return t.inst, t.text end
        end
    end
    return nil
end
local function attrOf(inst, names)
    if not inst then return nil end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if ok and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            if hasWord(k, names) then return v end
        end
    end
    for _, child in ipairs(inst:GetChildren()) do
        if hasWord(child.Name, names)
            and (child:IsA("StringValue") or child:IsA("NumberValue")
                or child:IsA("IntValue") or child:IsA("BoolValue")) then
            local ok2, val = pcall(function() return child.Value end)
            if ok2 then return val end
        end
    end
    return nil
end
local fleeSpeed = nil
local function applyMove()
    local h = hum(); if not h then return end
    if fleeSpeed then
        pcall(function() h.WalkSpeed = fleeSpeed end)
    elseif state.speedOn then
        pcall(function() h.WalkSpeed = state.speed end)
    end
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

-- ===== Deteccion Pull an Animal (objetos reales del mapa) =====
local GUARDIAN_WORDS = {"guardian", "guardián", "guard", "keeper", "boss",
    "monster", "monstruo", "hunter", "cazador", "warden", "protector"}
local ANIMAL_WORDS = {"animal", "pet", "mascota", "dog", "perro", "cat", "gato",
    "horse", "caballo", "cow", "vaca", "pig", "cerdo", "chicken", "pollo",
    "duck", "pato", "sheep", "oveja", "goat", "cabra", "rabbit", "conejo",
    "bear", "oso", "wolf", "lobo", "fox", "zorro", "deer", "ciervo",
    "elephant", "elefante", "lion", "leon", "león", "tiger", "tigre",
    "giraffe", "jirafa", "zebra", "cebra", "monkey", "mono", "panda",
    "koala", "hippo", "rhino", "crocodile", "cocodrilo", "snake",
    "serpiente", "frog", "rana", "turtle", "tortuga", "penguin",
    "pinguino", "pingüino", "owl", "buho", "búho", "eagle", "aguila",
    "águila", "shark", "tiburon", "tiburón", "whale", "ballena",
    "dragon", "dragón", "unicorn", "unicornio", "dinosaur", "dino",
    "mammoth", "mamut", "gorilla", "gorila", "kangaroo", "canguro",
    "camel", "camello", "donkey", "burro", "buffalo", "bufalo", "búfalo",
    "moose", "alce", "raccoon", "mapache", "squirrel", "ardilla",
    "hedgehog", "erizo", "mouse", "raton", "ratón", "bat", "murcielago",
    "murciélago", "bee", "abeja", "butterfly", "mariposa", "fish", "pez",
    "crab", "cangrejo", "octopus", "pulpo", "snail", "caracol", "llama",
    "alpaca", "yak", "bison", "bisonte", "flamingo", "flamenco",
    "ostrich", "avestruz", "peacock", "pavo real", "sloth", "perezoso",
    "otter", "nutria", "beaver", "castor", "skunk", "zorrillo",
    "porcupine", "puercoespin", "puercoespín", "armadillo", "anteater",
    "oso hormiguero", "platypus", "ornitorrinco", "axolotl", "ajolote",
    "capybara", "capibara", "fennec", "arctic", "ártico", "polar",
    "golden", "dorado", "rainbow", "arcoiris", "arcoíris", "galaxy",
    "galaxia", "shadow", "sombra", "crystal", "cristal", "lava", "ice",
    "hielo", "electric", "electrico", "eléctrico"}
local RARITY_RANK = {
    common = 1, comun = 1, ["común"] = 1, uncommon = 2, pococomun = 2,
    rare = 3, raro = 3, rara = 3, epic = 4, epico = 4, ["épico"] = 4,
    legendary = 5, legendario = 5, legendaria = 5, mythic = 6,
    mitico = 6, ["mítico"] = 6, secret = 7, secreto = 7, secreta = 7,
    divine = 8, divino = 8, divina = 8, godly = 9, celestial = 9,
}
local function rarityInfo(inst)
    local raw = attrOf(inst, {"rarity", "rareza", "tier"})
    if type(raw) == "string" and raw ~= "" then
        return raw, RARITY_RANK[low(raw)] or 0
    end
    if type(raw) == "number" then return "Tier " .. tostring(raw), raw end
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("TextLabel") then
            local lt = string.gsub(low(d.Text), "%s", "")
            if RARITY_RANK[lt] then return tostring(d.Text), RARITY_RANK[lt] end
        end
    end
    local ln = low(inst.Name)
    for word, rank in pairs(RARITY_RANK) do
        if string.find(ln, word, 1, true) then return word, rank end
    end
    return nil, 0
end
local function valueOf(inst)
    local v = attrOf(inst, {"value", "price", "precio", "cost", "costo",
        "income", "ingreso", "money", "cash", "worth", "sell"})
    if type(v) == "number" then return v end
    if type(v) == "string" then return parseSuffixNumber(v) end
    return nil
end
local function isPlayerCharacter(model)
    local ok, plr = pcall(function() return Players:GetPlayerFromCharacter(model) end)
    return ok and plr ~= nil
end
local function isGuardianModel(model)
    if isPlayerCharacter(model) then return false end
    if hasWord(model.Name, GUARDIAN_WORDS) then return true end
    local a = attrOf(model, {"guardian", "isguardian", "guard"})
    if a == true then return true end
    local cur = model.Parent
    while cur and cur ~= Workspace do
        if hasWord(cur.Name, GUARDIAN_WORDS) then return true end
        cur = cur.Parent
    end
    return false
end
local cache = {}
local function cached(key, ttl, fn)
    local now = os.clock()
    local e = cache[key]
    if e and now - e.at < ttl then return e.value end
    local v = fn()
    cache[key] = {at = now, value = v}
    return v
end
local function findGuardian()
    return cached("guardian", 1, function()
        local best, bestD = nil, math.huge
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if inst:IsA("Model") and isGuardianModel(inst) and not isPortal(inst) then
                local p = partPos(inst)
                if p then
                    local d = distTo(p)
                    if d < bestD then
                        best, bestD = {inst = inst, pos = p, dist = d, name = inst.Name}, d
                    end
                end
            end
        end
        return best
    end)
end
local function findRedLine()
    return cached("redline", 5, function()
        local best, bestScore = nil, -1
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if inst:IsA("BasePart") and not isPortal(inst) and inst.Transparency < 0.9 then
                local c = inst.Color
                local isRed = c.R > 0.65 and c.G < 0.35 and c.B < 0.35
                local named = hasWord(inst.Name,
                    {"line", "linea", "línea", "red", "roja", "border",
                     "boundary", "frontera", "limite", "límite", "barrier", "barrera"})
                local longSide = math.max(inst.Size.X, inst.Size.Z)
                local thinSide = math.min(inst.Size.X, inst.Size.Z)
                local lineShape = longSide >= 30 and thinSide <= 8 and inst.Size.Y <= 12
                if isRed and (named or lineShape) then
                    local score = longSide
                    if named then score = score * 3 end
                    if lineShape then score = score * 2 end
                    score = score / (1 + distTo(inst.Position) * 0.01)
                    if score > bestScore then
                        best, bestScore = {inst = inst, pos = inst.Position,
                            dist = distTo(inst.Position), name = inst.Name}, score
                    end
                end
            end
        end
        return best
    end)
end
local function lineSide(pos)
    -- Lado de la linea roja (signo): sirve para saber si ya cruzaste.
    local line = findRedLine()
    if not line or not pos then return nil end
    local part = line.inst
    local normal
    if part.Size.X >= part.Size.Z then normal = part.CFrame.LookVector
    else normal = part.CFrame.RightVector end
    normal = Vector3.new(normal.X, 0, normal.Z)
    if normal.Magnitude < 0.01 then return nil end
    local rel = Vector3.new(pos.X - line.pos.X, 0, pos.Z - line.pos.Z)
    return rel:Dot(normal.Unit)
end
local function findZones()
    return cached("zones", 5, function()
        local byName = {}
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if (inst:IsA("Model") or inst:IsA("BasePart")) and not isPortal(inst)
                and hasWord(inst.Name, {"wild", "forest", "bosque", "zone",
                    "zona", "area", "área", "jungle", "selva", "desert",
                    "desierto", "snow", "nieve", "volcano", "volcan", "volcán",
                    "ocean", "oceano", "océano", "savanna", "sabana",
                    "swamp", "pantano", "cave", "cueva", "meadow", "pradera"}) then
                local p = partPos(inst)
                if p then
                    local name = inst.Name
                    local size = 0
                    if inst:IsA("BasePart") then size = inst.Size.X * inst.Size.Z end
                    local old = byName[low(name)]
                    if not old or size > old.size then
                        byName[low(name)] = {inst = inst, pos = p, name = name,
                            dist = distTo(p), size = size}
                    end
                end
            end
        end
        local out = {}
        for _, z in pairs(byName) do table.insert(out, z) end
        table.sort(out, function(a, b) return a.dist < b.dist end)
        return out
    end)
end
local function zoneOptions()
    local opts = {"Auto"}
    for _, z in ipairs(findZones()) do table.insert(opts, z.name) end
    if #opts == 1 then table.insert(opts, "Wild") end
    return opts
end
local function findWild()
    local zones = findZones()
    for _, z in ipairs(zones) do
        if hasWord(z.name, {"wild"}) then return z end
    end
    return zones[1]
end
local function findPlot()
    return cached("plot", 5, function()
        local myName, myDisplay = low(LocalPlayer.Name), low(LocalPlayer.DisplayName)
        local fallback = nil
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if (inst:IsA("Model") or inst:IsA("Folder")) and not isPortal(inst) then
                local isPlot = hasWord(inst.Name, {"plot", "parcela", "base",
                    "pen", "corral", "ranch", "rancho", "home", "casa"})
                if isPlot then
                    local owner = attrOf(inst, {"owner", "dueno", "dueño", "player"})
                    if owner ~= nil and (low(owner) == myName
                        or tonumber(owner) == LocalPlayer.UserId) then
                        local p = partPos(inst)
                        if p then return {inst = inst, pos = p, dist = distTo(p),
                            name = inst.Name, mine = true} end
                    end
                    for _, child in ipairs(inst:GetChildren()) do
                        if child:IsA("ObjectValue") and hasWord(child.Name, {"owner", "dueno", "dueño"})
                            and child.Value == LocalPlayer then
                            local p = partPos(inst)
                            if p then return {inst = inst, pos = p, dist = distTo(p),
                                name = inst.Name, mine = true} end
                        end
                    end
                    if string.find(low(inst.Name), myName, 1, true)
                        or hasWord(inst.Name, {"my plot", "mi parcela", "your plot", "tu parcela"}) then
                        local p = partPos(inst)
                        if p then return {inst = inst, pos = p, dist = distTo(p),
                            name = inst.Name, mine = true} end
                    end
                    for _, d in ipairs(inst:GetDescendants()) do
                        if d:IsA("TextLabel") then
                            local lt = low(d.Text)
                            if lt == myName or lt == myDisplay
                                or string.find(lt, myName, 1, true) then
                                local p = partPos(inst)
                                if p then return {inst = inst, pos = p,
                                    dist = distTo(p), name = inst.Name, mine = true} end
                            end
                        end
                    end
                    if not fallback then
                        local p = partPos(inst)
                        if p then fallback = {inst = inst, pos = p,
                            dist = distTo(p), name = inst.Name, mine = false} end
                    end
                end
            end
        end
        return nil
    end)
end
local function findBench()
    return cached("bench", 5, function()
        local prompt = nearestPrompt({"train", "entrenar", "workout",
            "bench", "banca", "lift", "levantar"}, math.huge)
        if prompt and prompt.Parent then
            local model = prompt.Parent:FindFirstAncestorOfClass("Model")
            local p = partPos(model or prompt.Parent)
            if p then return {inst = model or prompt.Parent, pos = p,
                dist = distTo(p), name = (model or prompt.Parent).Name, prompt = prompt} end
        end
        return scanNearest({"bench", "banca", "train", "gym", "weights",
            "pesas", "workout", "entrenar", "dumbbell", "mancuerna"},
            {"shop", "tienda", "icon"})
    end)
end
local function ancestorZoneName(inst)
    local cur = inst and inst.Parent
    while cur and cur ~= Workspace do
        if hasWord(cur.Name, {"wild", "forest", "bosque", "zone", "zona",
            "jungle", "selva", "desert", "desierto", "snow", "nieve",
            "volcano", "volcan", "volcán", "savanna", "sabana"}) then
            return cur.Name
        end
        cur = cur.Parent
    end
    return nil
end
local function collectAnimals()
    return cached("animals", 2, function()
        local plot = findPlot()
        local found, set = {}, {}
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if inst:IsA("Model") and not isPortal(inst)
                and not isPlayerCharacter(inst) and not isGuardianModel(inst) then
                local hasHum = inst:FindFirstChildOfClass("Humanoid") ~= nil
                local named = hasWord(inst.Name, ANIMAL_WORDS)
                local tagged = attrOf(inst, {"rarity", "rareza", "animal",
                    "isanimal", "pet", "species", "especie"}) ~= nil
                if (hasHum and (named or tagged)) or (named and tagged)
                    or (hasHum and ancestorZoneName(inst) ~= nil) then
                    local p = partPos(inst)
                    if p then
                        local rarity, rank = rarityInfo(inst)
                        local inPlot = false
                        if plot and (p - plot.pos).Magnitude < 70 then inPlot = true end
                        local cur = inst.Parent
                        while cur and cur ~= Workspace do
                            if hasWord(cur.Name, {"plot", "parcela", "pen", "corral"}) then
                                inPlot = true
                            end
                            cur = cur.Parent
                        end
                        local entry = {inst = inst, pos = p, dist = distTo(p),
                            name = inst.Name, rarity = rarity, rank = rank,
                            value = valueOf(inst), inPlot = inPlot,
                            zone = ancestorZoneName(inst)}
                        table.insert(found, entry)
                        set[inst] = entry
                    end
                end
            end
        end
        -- Quitar modelos anidados dentro de otro animal ya contado
        local out = {}
        for _, e in ipairs(found) do
            local nested, cur = false, e.inst.Parent
            while cur and cur ~= Workspace do
                if set[cur] then nested = true break end
                cur = cur.Parent
            end
            if not nested then table.insert(out, e) end
        end
        table.sort(out, function(a, b) return a.dist < b.dist end)
        return out
    end)
end
local lastTarget = nil
local function pickTarget()
    local animals = collectAnimals()
    local best, bestScore = nil, -math.huge
    for _, a in ipairs(animals) do
        if not a.inPlot then
            local zoneOk = true
            if state.zone ~= "Auto" then
                zoneOk = a.zone ~= nil and low(a.zone) == low(state.zone)
                if not zoneOk then
                    for _, z in ipairs(findZones()) do
                        if low(z.name) == low(state.zone)
                            and (a.pos - z.pos).Magnitude < 180 then
                            zoneOk = true
                        end
                    end
                end
            end
            if zoneOk then
                local score
                if state.targetMode == "Mejor" then
                    local v = a.value or 0
                    local vScore = v > 0 and math.log10(v + 1) * 100 or 0
                    score = a.rank * 1000 + vScore - a.dist * 0.5
                else
                    score = -a.dist
                end
                if score > bestScore then best, bestScore = a, score end
            end
        end
    end
    if best then lastTarget = best end
    return best
end
local function currentZoneName()
    local plot = findPlot()
    local r = hrp()
    if plot and r and (r.Position - plot.pos).Magnitude < 70 then return "Parcela" end
    local best, bestD = nil, 160
    for _, z in ipairs(findZones()) do
        local d = distTo(z.pos)
        if d < bestD then best, bestD = z, d end
    end
    if best then return best.name end
    local line = findRedLine()
    if line and plot and r then
        local mySide, plotSide = lineSide(r.Position), lineSide(plot.pos)
        if mySide and plotSide and ((mySide > 0) ~= (plotSide > 0)) then
            return "Wild"
        end
    end
    return nil
end
local function ownedAnimalsCount()
    local v = leaderstat({"animals", "animales", "pets", "mascotas"})
    if v then return v end
    local plot = findPlot()
    if not plot then return nil end
    local n = 0
    for _, a in ipairs(collectAnimals()) do
        if a.inPlot then n = n + 1 end
    end
    return n
end
local function statLine()
    local guardian = findGuardian()
    local target = lastTarget
    local cash, owned = cashValue(), ownedAnimalsCount()
    return "Cash: " .. (cash and ("$" .. fmtNum(cash)) or "--")
        .. " | Strength: " .. fmtNum(strengthValue())
        .. "\nAnimales: " .. (owned and tostring(owned) or "--")
        .. " | Zona: " .. (currentZoneName() or "--")
        .. "\nGuardian: " .. (guardian and (math.floor(guardian.dist) .. " studs") or "--")
        .. " | Objetivo: " .. (target and target.name or "--")
        .. "\nEstado: " .. statusText
end

-- ===== Acciones reales: lazo, jalar, banca, mejoras, colocar =====
local LAZO_WORDS = {"lasso", "lazo", "rope", "cuerda", "catch", "capture",
    "capturar", "atrapar", "agarrar", "grab", "tie", "atar"}
local function equipToolByWords(words)
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local h = hum()
    if not bp or not h then return nil end
    for _, inst in ipairs(bp:GetChildren()) do
        if inst:IsA("Tool") and hasWord(inst.Name, words) then
            pcall(function() h:EquipTool(inst) end)
            return inst
        end
    end
    local c = char()
    if c then
        for _, inst in ipairs(c:GetChildren()) do
            if inst:IsA("Tool") and hasWord(inst.Name, words) then return inst end
        end
    end
    return nil
end
local function tryLazo(animal)
    -- 1) Prompt real en el animal o cerca de el
    if animal and animal.inst then
        for _, d in ipairs(animal.inst:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                firePrompt(d)
                return "prompt del animal"
            end
        end
    end
    local prompt = nearestPrompt(LAZO_WORDS, 30)
    if prompt then firePrompt(prompt); return "prompt lazo" end
    -- 2) Boton real del juego (lazo/atrapar)
    local btn = findGuiButton(LAZO_WORDS, {"shop", "tienda", "buy", "comprar"})
    if btn and pressButton(btn) then return "boton del juego" end
    -- 3) Herramienta lazo equipada y activada
    local tool = equipToolByWords(LAZO_WORDS)
    if tool then
        pcall(function() tool:Activate() end)
        return "herramienta " .. tool.Name
    end
    -- 4) ClickDetector real del animal
    if animal and animal.inst then
        for _, d in ipairs(animal.inst:GetDescendants()) do
            if d:IsA("ClickDetector") then
                pcall(function()
                    if fireclickdetector then fireclickdetector(d) end
                end)
                return "click del animal"
            end
        end
    end
    return nil
end
local function isLassoed(animal)
    if not animal or not animal.inst then return false end
    local a = attrOf(animal.inst, {"caught", "lassoed", "captured",
        "atrapado", "owner", "dueno", "dueño"})
    if a == true or low(a) == low(LocalPlayer.Name)
        or tonumber(a) == LocalPlayer.UserId then
        return true
    end
    local c = char()
    if c then
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("RopeConstraint") or d:IsA("Beam") or d:IsA("RodConstraint") then
                return true
            end
        end
    end
    for _, d in ipairs(animal.inst:GetDescendants()) do
        if d:IsA("RopeConstraint") or d:IsA("Beam") then return true end
    end
    return false
end
local function goPlot()
    local plot = findPlot()
    if plot then return goTo(plot.pos, 4), plot end
    local btn = findGuiButton({"plot", "parcela", "base", "home", "casa"},
        {"shop", "tienda", "buy", "comprar", "upgrade", "mejorar"})
    if btn and pressButton(btn) then
        task.wait(0.6)
        return true, nil
    end
    return false, nil
end
local function pullToPlot(animal, shouldContinue)
    local plot = findPlot()
    if not plot then
        setStatus("Jalar: no detecto tu parcela")
        return false
    end
    local r = hrp()
    local startSide = r and lineSide(r.Position) or nil
    local crossed = false
    local deadline = os.clock() + 90
    while alive() and os.clock() < deadline do
        if shouldContinue and not shouldContinue() then fleeSpeed = nil return false end
        r = hrp()
        if not r then fleeSpeed = nil return false end
        if (Vector3.new(r.Position.X, plot.pos.Y, r.Position.Z) - plot.pos).Magnitude <= 12 then
            fleeSpeed = nil
            setStatus("En tu parcela con " .. (animal and animal.name or "el animal"))
            return true
        end
        local guardian = findGuardian()
        if guardian and guardian.dist < 60 then
            fleeSpeed = math.max(state.speedOn and state.speed or 16, 36)
            setStatus("Huyendo del guardian (" .. math.floor(guardian.dist)
                .. " studs) hacia tu parcela")
        else
            fleeSpeed = nil
            setStatus("Jalando " .. (animal and animal.name or "animal")
                .. " a tu parcela")
        end
        if not crossed and startSide then
            local side = lineSide(r.Position)
            if side and ((side > 0) ~= (startSide > 0)) then
                crossed = true
                setStatus("Cruzaste la linea roja con "
                    .. (animal and animal.name or "el animal"))
            end
        end
        walkTo(plot.pos, 6, 10, shouldContinue)
    end
    fleeSpeed = nil
    return false
end
local tryPlaceBest
local gens = {}
local function nextGen(key)
    gens[key] = (gens[key] or 0) + 1
    return gens[key]
end
local function autoCycleLoop(gen)
    while alive() and gens.autoCycle == gen and state.autoCycle do
        local plot = findPlot()
        if not plot then
            setStatus("Auto ciclo: no detecto tu parcela, buscando...")
            task.wait(2)
        else
            local target = pickTarget()
            if not target then
                local wild = findWild()
                setStatus("Auto ciclo: sin animales detectados"
                    .. (state.zone ~= "Auto" and (" en " .. state.zone) or "")
                    .. ", yendo a Wild")
                if wild and distTo(wild.pos) > 25 then goTo(wild.pos, 4) end
                cache.animals = nil
                task.wait(2)
            else
                setStatus("Auto ciclo: objetivo " .. target.name
                    .. (target.rarity and (" (" .. target.rarity .. ")") or "")
                    .. " a " .. math.floor(target.dist) .. " studs")
                -- Llegar al animal por el lado de tu parcela
                local r = hrp()
                local dir = Vector3.new(plot.pos.X - target.pos.X, 0,
                    plot.pos.Z - target.pos.Z)
                if dir.Magnitude < 1 then dir = Vector3.new(0, 0, 1) end
                local spot = target.pos + dir.Unit * 9
                if distTo(target.pos) > 18 then
                    goTo(Vector3.new(spot.X, target.pos.Y, spot.Z), 3)
                end
                local lazoOk = false
                for attempt = 1, 4 do
                    if not state.autoCycle or gens.autoCycle ~= gen then break end
                    cache.animals = nil
                    local fresh = pickTarget() or target
                    if distTo(fresh.pos) > 16 then
                        walkTo(fresh.pos, 8, 8, function()
                            return state.autoCycle and gens.autoCycle == gen
                        end)
                    end
                    local how = tryLazo(fresh)
                    setStatus(how and ("Auto ciclo: lazo con " .. how .. " a " .. fresh.name)
                        or "Auto ciclo: no detecto prompt/boton/herramienta de lazo")
                    task.wait(0.8)
                    if isLassoed(fresh) or how then lazoOk = true target = fresh break end
                end
                if lazoOk and state.autoCycle and gens.autoCycle == gen then
                    pullToPlot(target, function()
                        return state.autoCycle and gens.autoCycle == gen
                    end)
                    task.wait(1)
                    if state.autoPlace then tryPlaceBest() end
                end
                cache.animals = nil
                task.wait(0.6)
            end
        end
    end
    fleeSpeed = nil
end
local function autoLazoLoop(gen)
    while alive() and gens.autoLazo == gen and state.autoLazo do
        local target = pickTarget()
        if not target then
            setStatus("Auto lazo: no detecto animales fuera de parcelas")
            task.wait(2)
        else
            if target.dist > 16 then
                setStatus("Auto lazo: yendo a " .. target.name)
                if target.dist > 120 then goTo(target.pos, 3)
                else walkTo(target.pos, 20, 8, function()
                    return state.autoLazo and gens.autoLazo == gen
                end) end
            end
            local how = tryLazo(target)
            setStatus(how and ("Auto lazo: " .. how .. " en " .. target.name)
                or "Auto lazo: sin prompt/boton/herramienta de lazo detectado")
            task.wait(1.2)
            cache.animals = nil
        end
    end
end
local function autoPullLoop(gen)
    while alive() and gens.autoPull == gen and state.autoPull do
        local guardian = findGuardian()
        local nearest = nil
        for _, a in ipairs(collectAnimals()) do
            if not a.inPlot and a.dist < 35 then nearest = a break end
        end
        if (guardian and guardian.dist < 70) or nearest then
            if nearest then lastTarget = nearest end
            pullToPlot(nearest, function()
                return state.autoPull and gens.autoPull == gen
            end)
            task.wait(1)
        else
            setStatus("Auto jalar: guardian "
                .. (guardian and (math.floor(guardian.dist) .. " studs") or "--")
                .. ", sin animal jalando cerca")
            task.wait(1)
        end
    end
    fleeSpeed = nil
end
local function trainOnce()
    local bench = findBench()
    if bench and bench.prompt then
        firePrompt(bench.prompt)
        return "prompt de banca"
    end
    local prompt = nearestPrompt({"train", "entrenar", "workout", "lift",
        "levantar", "bench", "banca"}, 30)
    if prompt then firePrompt(prompt); return "prompt entrenar" end
    local btn = findGuiButton({"train", "entrenar", "workout", "lift",
        "levantar"}, {"shop", "tienda", "buy", "comprar", "auto"})
    if btn and pressButton(btn) then return "boton entrenar" end
    local tool = equipToolByWords({"weight", "pesa", "dumbbell", "mancuerna"})
    if tool then pcall(function() tool:Activate() end) return "herramienta " .. tool.Name end
    return nil
end
local function autoTrainLoop(gen)
    local lastStrength = strengthValue()
    while alive() and gens.autoTrain == gen and state.autoTrain do
        local bench = findBench()
        if not bench then
            setStatus("Auto entrenar: no detecto la banca")
            task.wait(2)
        else
            if distTo(bench.pos) > 12 then
                setStatus("Auto entrenar: yendo a la banca")
                goTo(bench.pos, 3)
                task.wait(0.4)
                local seat = nil
                if bench.inst then
                    for _, d in ipairs(bench.inst:GetDescendants()) do
                        if d:IsA("Seat") or d:IsA("VehicleSeat") then seat = d break end
                    end
                end
                local h = hum()
                if seat and h then pcall(function() seat:Sit(h) end) end
            end
            local how = trainOnce()
            local now = strengthValue()
            if now and lastStrength and now > lastStrength then
                setStatus("Auto entrenar: Strength " .. fmtNum(lastStrength)
                    .. " -> " .. fmtNum(now))
            else
                setStatus(how and ("Auto entrenar: " .. how
                    .. " | Strength " .. fmtNum(now))
                    or "Auto entrenar: en la banca, sin prompt/boton detectado")
            end
            if now then lastStrength = now end
            task.wait(0.8)
        end
    end
end
local function tryUpgradePlot()
    local cash = cashValue()
    if not cash then
        setStatus("Auto mejorar parcela: no detecto tu Cash")
        return 0
    end
    local bought = 0
    for _, t in ipairs(guiTexts()) do
        if t.inst:IsA("TextButton") then
            local lt = low(t.text)
            local isUpgrade = hasWord(lt, {"upgrade", "mejorar", "mejora"})
                and hasWord(lt, {"plot", "parcela", "base", "pen", "corral",
                    "slot", "espacio", "expand", "expandir"})
            local price = parseMoney(t.text)
            if isUpgrade and price and price > 0 and price <= cash
                and not string.find(lt, "robux", 1, true)
                and not string.find(t.text, "R$", 1, true) then
                if pressButton(t.inst) then
                    bought = bought + 1
                    cash = cash - price
                    task.wait(0.5)
                end
            end
        end
    end
    if bought == 0 then
        -- Prompt real de mejora en tu parcela con precio alcanzable
        local plot = findPlot()
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if inst:IsA("ProximityPrompt") and not isPortal(inst) then
                local txt = low(inst.ActionText) .. " " .. low(inst.ObjectText)
                if hasWord(txt, {"upgrade", "mejorar", "mejora", "expand", "expandir"}) then
                    local price = parseMoney(inst.ActionText)
                        or parseMoney(inst.ObjectText)
                    local p = partPos(inst.Parent)
                    if price and price > 0 and price <= cash and p
                        and (not plot or (p - plot.pos).Magnitude < 120) then
                        if distTo(p) > 12 then goTo(p, 3) end
                        firePrompt(inst)
                        bought = bought + 1
                        break
                    end
                end
            end
        end
    end
    setStatus(bought > 0 and ("Auto mejorar parcela: mejore " .. bought .. " vez/veces")
        or "Auto mejorar parcela: sin boton/prompt con precio alcanzable")
    return bought
end
tryPlaceBest = function()
    local cash = cashValue()
    local btn, btnText = findGuiButton(
        {"place best", "colocar mejor", "equip best", "equipar mejor",
         "place", "colocar", "equip", "equipar", "deploy", "poner"},
        {"shop", "tienda", "buy", "comprar", "sell", "vender"})
    if btn then
        local price = parseMoney(btnText or "")
        if price and cash and price > cash then
            setStatus("Auto colocar: el boton cuesta mas que tu Cash")
            return false
        end
        if pressButton(btn) then
            setStatus("Auto colocar/equipar: boton real tocado (" .. tostring(btnText) .. ")")
            return true
        end
    end
    -- Equipar la mejor herramienta/animal que traigas (sin lazo)
    local bp, h = LocalPlayer:FindFirstChild("Backpack"), hum()
    local best, bestScore = nil, -1
    if bp then
        for _, inst in ipairs(bp:GetChildren()) do
            if inst:IsA("Tool") and not hasWord(inst.Name, LAZO_WORDS) then
                local _, rank = rarityInfo(inst)
                local v = valueOf(inst) or 0
                local score = rank * 1000 + (v > 0 and math.log10(v + 1) * 100 or 0)
                if score > bestScore then best, bestScore = inst, score end
            end
        end
    end
    if best and h then
        pcall(function() h:EquipTool(best) end)
        setStatus("Auto equipar: " .. best.Name)
        return true
    end
    setStatus("Auto colocar/equipar: sin boton real ni herramienta detectada")
    return false
end

-- ===== ESP animales / guardian / linea roja =====
local espEntries = {}
local function clearEsp()
    for _, e in ipairs(espEntries) do
        pcall(function() if e.gui then e.gui:Destroy() end end)
        pcall(function() if e.highlight then e.highlight:Destroy() end end)
    end
    espEntries = {}
end
local function makeEsp(inst, text, color)
    local part = rootPart(inst)
    if not part then return nil end
    local gui = Instance.new("BillboardGui")
    gui.Name = "StarBabyPullESP"
    gui.Adornee = part
    gui.Size = UDim2.new(0, 180, 0, 40)
    gui.StudsOffset = Vector3.new(0, 4, 0)
    gui.AlwaysOnTop = true
    gui.Parent = playerGui
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0.3
    lbl.Text = text
    lbl.Parent = gui
    local hl = Instance.new("Highlight")
    hl.Name = "StarBabyPullESP"
    hl.Adornee = inst
    hl.FillColor = color
    hl.FillTransparency = 0.75
    hl.OutlineColor = color
    hl.OutlineTransparency = 0.2
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = playerGui
    return {inst = inst, gui = gui, label = lbl, highlight = hl}
end
local function espText(e)
    local p = partPos(e.inst)
    local d = p and math.floor(distTo(p)) or 0
    if e.kind == "guardian" then
        return "GUARDIAN\n" .. d .. " studs"
    elseif e.kind == "line" then
        return "LINEA ROJA\n" .. d .. " studs"
    end
    return e.name .. (e.rarity and (" [" .. e.rarity .. "]") or "")
        .. "\n" .. d .. " studs"
end
local function rebuildEsp()
    clearEsp()
    if state.espAnimals then
        local animals = collectAnimals()
        local shown = 0
        for _, a in ipairs(animals) do
            if shown >= 60 then break end
            local e = makeEsp(a.inst, "", Color3.fromRGB(255, 255, 255))
            if e then
                e.kind, e.name, e.rarity = "animal", a.name, a.rarity
                e.label.Text = espText(e)
                table.insert(espEntries, e)
                shown = shown + 1
            end
        end
    end
    if state.espGuardian then
        local guardian = findGuardian()
        if guardian then
            local e = makeEsp(guardian.inst, "", Color3.fromRGB(255, 60, 60))
            if e then
                e.kind = "guardian"
                e.label.Text = espText(e)
                table.insert(espEntries, e)
            end
        end
        local line = findRedLine()
        if line then
            local e = makeEsp(line.inst, "", Color3.fromRGB(255, 60, 60))
            if e then
                e.kind = "line"
                e.label.Text = espText(e)
                table.insert(espEntries, e)
            end
        end
    end
end
local function espLoop(gen)
    local rebuildAt = 0
    while alive() and gens.esp == gen and (state.espAnimals or state.espGuardian) do
        if os.clock() >= rebuildAt then
            rebuildEsp()
            rebuildAt = os.clock() + 5
        else
            for _, e in ipairs(espEntries) do
                pcall(function() e.label.Text = espText(e) end)
            end
        end
        task.wait(1)
    end
    if not state.espAnimals and not state.espGuardian then clearEsp() end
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
    for key in pairs(gens) do gens[key] = gens[key] + 1 end
    state.autoCycle, state.autoLazo, state.autoPull = false, false, false
    state.autoTrain, state.autoUpgrade, state.autoPlace = false, false, false
    state.espAnimals, state.espGuardian = false, false
    fleeSpeed = nil
    clearEsp()
    setStatus("STOP: todo apagado")
end


-- ===== UI plantilla principal STAR BABY (la del hub / Huss) =====
-- Sidebar 19% solida + foto de fondo + velo + tarjetas B/N.
-- Plantilla principal de Brandon (2026-12-30:
-- "siempre mis scrips con mi plantilla de mi scrip principal").
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyPullAnimal"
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
local gameLbl = label(sidebar, "Pull an Animal", 11, false, Color3.fromRGB(170, 170, 170))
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
local navNames = { "Inicio", "Auto", "ESP", "Teleports", "Jugador", "Sistema" }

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

local title = label(content, "Pull an Animal", 16, true)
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
    runEnv.StarBabyPullAnimalRun = runEnv.StarBabyPullAnimalRun + 1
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
    title.Text = name == "Inicio" and "Pull an Animal" or name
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
local gameCard = card(pages.Inicio, "Pull an Animal",
    "Echale el lazo en Wild, jalalo cruzando la linea roja a tu parcela y entrena en la banca.", 84)
local gamePhoto = mk("ImageLabel", gameCard, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0, 60, 0, 60),
    BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxthumb://type=GameIcon&id=10774891466&w=150&h=150",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(gamePhoto, 10)
local _, statsDesc = card(pages.Inicio, "Tus stats", "...", 84)
statsDesc.Size = UDim2.new(1, -24, 0, 60)
task.spawn(function()
    while alive() and statsDesc.Parent do
        pcall(function() statsDesc.Text = statLine() end)
        task.wait(1)
    end
end)
if not inGame() then
    card(pages.Inicio, "Ojo",
        "No detecto Pull an Animal en este servidor (GameId distinto). Las funciones buscan objetos reales y no inventan nada.")
else
    card(pages.Inicio, "Auto ciclo",
        "Prendelo en Auto: Wild, lazo al animal, jalar cruzando la linea roja, parcela y repetir.")
end
action(pages.Inicio, "STOP", "Apaga todo lo automatico y el ESP.", "STOP", function()
    stopAll(); repaintToggles()
    return "STOP: todo apagado"
end)

-- ---------- Auto ----------
pageToggle(pages.Auto, "Auto ciclo completo",
    "Wild, lazo al animal elegido, jalar cruzando la linea roja a tu parcela y repetir.", "autoCycle", function(on)
        local gen = nextGen("autoCycle")
        if on then autoCycleLoop(gen) end
    end)
local _, zoneDesc = card(pages.Auto, "Zona de caza",
    "Zona: " .. state.zone .. " (Auto = la que detecte; toca CAMBIAR para elegir una zona real del mapa).")
local zoneBtn = mk("TextButton", zoneDesc.Parent, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -10, 0.5, 0),
    Size = UDim2.new(0, 76, 0, 32),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    Text = "CAMBIAR",
    TextSize = 11,
    TextColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
})
corner(zoneBtn, 9)
zoneBtn.MouseButton1Click:Connect(function()
    local opts = zoneOptions()
    local idx = 1
    for i, name in ipairs(opts) do
        if low(name) == low(state.zone) then idx = i break end
    end
    state.zone = opts[idx % #opts + 1]
    cache.animals = nil
    zoneDesc.Text = "Zona: " .. state.zone
        .. " (Auto = la que detecte; toca CAMBIAR para elegir una zona real del mapa)."
    saveConfig()
    setStatus("Zona de caza: " .. state.zone)
end)
local _, targetDesc = card(pages.Auto, "Objetivo",
    "Objetivo: " .. state.targetMode .. " (Cercano = el mas cerca; Mejor = rareza/valor primero).")
local targetBtn = mk("TextButton", targetDesc.Parent, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -10, 0.5, 0),
    Size = UDim2.new(0, 76, 0, 32),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    Text = "CAMBIAR",
    TextSize = 11,
    TextColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
})
corner(targetBtn, 9)
targetBtn.MouseButton1Click:Connect(function()
    state.targetMode = state.targetMode == "Cercano" and "Mejor" or "Cercano"
    cache.animals = nil
    targetDesc.Text = "Objetivo: " .. state.targetMode
        .. " (Cercano = el mas cerca; Mejor = rareza/valor primero)."
    saveConfig()
    setStatus("Objetivo: " .. state.targetMode)
end)
pageToggle(pages.Auto, "Auto lazo",
    "Va al animal elegido y le echa el lazo con el prompt, boton o herramienta real.", "autoLazo", function(on)
        local gen = nextGen("autoLazo")
        if on then autoLazoLoop(gen) end
    end)
pageToggle(pages.Auto, "Auto jalar / huir del guardian",
    "Jala el animal a tu parcela y huye si el guardian se acerca (distancia en tus stats).", "autoPull", function(on)
        local gen = nextGen("autoPull")
        if on then autoPullLoop(gen) end
    end)
pageToggle(pages.Auto, "Auto entrenar en banca",
    "Va a la banca y entrena con el prompt/boton real para subir Strength.", "autoTrain", function(on)
        local gen = nextGen("autoTrain")
        if on then autoTrainLoop(gen) end
    end)
pageToggle(pages.Auto, "Auto mejorar parcela",
    "Solo si el boton/prompt y el precio se detectan y te alcanza tu Cash. Nunca Robux.", "autoUpgrade", function(on)
        local gen = nextGen("autoUpgrade")
        while alive() and gens.autoUpgrade == gen and state.autoUpgrade do
            tryUpgradePlot()
            task.wait(5)
        end
    end)
pageToggle(pages.Auto, "Auto colocar / equipar mejor",
    "Toca el boton real de colocar/equipar mejor, o equipa tu mejor herramienta.", "autoPlace", function(on)
        local gen = nextGen("autoPlace")
        while alive() and gens.autoPlace == gen and state.autoPlace do
            tryPlaceBest()
            task.wait(5)
        end
    end)
action(pages.Auto, "STOP", "Apaga todo lo automatico y el ESP.", "STOP", function()
    stopAll(); repaintToggles()
    return "STOP: todo apagado"
end)

-- ---------- ESP ----------
pageToggle(pages.ESP, "ESP animales",
    "Nombre, rareza y distancia de los animales detectados.", "espAnimals", function(on)
        local gen = nextGen("esp")
        if on or state.espGuardian then espLoop(gen) else clearEsp() end
    end)
pageToggle(pages.ESP, "ESP guardian + linea roja",
    "Guardian y linea roja marcados con su distancia.", "espGuardian", function(on)
        local gen = nextGen("esp")
        if on or state.espAnimals then espLoop(gen) else clearEsp() end
    end)
card(pages.ESP, "Ojo",
    "El ESP solo marca lo que se detecta en el mapa. Si un animal no sale, es que el juego no lo muestra con nombre/atributos detectables.")

-- ---------- Teleports ----------
action(pages.Teleports, "Ir a mi parcela", "Te pone en tu parcela detectada.", "IR", function()
    local ok, plot = goPlot()
    if ok then return "En tu parcela" .. (plot and (": " .. plot.name) or "") end
    return "No detecto tu parcela ni su boton"
end)
action(pages.Teleports, "Ir a la banca", "Te pone en la banca de entrenar.", "IR", function()
    local bench = findBench()
    if bench then goTo(bench.pos, 3); return "En la banca: " .. bench.name end
    return "No detecto la banca"
end)
action(pages.Teleports, "Ir a Wild", "Te pone en la zona Wild detectada.", "IR", function()
    local wild = findWild()
    if wild then goTo(wild.pos, 4); return "En " .. wild.name end
    return "No detecto la zona Wild"
end)
local zoneTpIndex = 0
action(pages.Teleports, "Ir a zonas", "Cada toque te lleva a la siguiente zona detectada.", "IR", function()
    local zones = findZones()
    if #zones == 0 then return "No detecto zonas en el mapa" end
    zoneTpIndex = zoneTpIndex % #zones + 1
    local z = zones[zoneTpIndex]
    goTo(z.pos, 4)
    return "En zona: " .. z.name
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
            state[key] = clamp(state[key] + delta, minV, maxV)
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
card(pages.Sistema, "Pull an Animal / Jala un animal",
    "Script propio STAR BABY, SIN KEY. Deteccion real en el mapa, sin remotes inventados. Sin probar en juego todavia.", 84)
action(pages.Sistema, "Guardar config", "Guarda velocidad, salto, zona y objetivo.", "GUARDAR", function()
    saveConfig()
    return "Config guardada"
end)
action(pages.Sistema, "Cerrar script", "Apaga todo y cierra la ventana.", "CERRAR", function()
    closeScript()
end)

showPage("Inicio")
print("[STAR BABY] Pull an Animal cargado (" .. serverKind() .. ")")
