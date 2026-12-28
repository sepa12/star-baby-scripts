-- STAR BABY | Feed Your Head / Alimenta tu cabeza
-- Plantilla principal STAR BABY (sidebar 19% + foto de fondo + tarjetas B/N).
-- PlaceId 115613318691380 | universe 10781810773 | xFrozen Admins
-- SIN KEY. Sin probar en juego: la prueba de Brandon manda.
--
-- Mecanicas reales del juego (descripcion oficial): entrenar para
-- ganar velocidad, atrapar la comida que vuela por el mapa para
-- alimentar tu cabeza, la cabeza genera Cash y sigue ganando
-- offline. Hay caminadoras, slots de cabeza, mejoras y rebirth.
-- No hay script publico ni remotes publicos verificados de este
-- juego, asi que NO se inventan remotes: todo trabaja con objetos
-- reales que ya estan en el mapa del jugador:
--   Auto comida: busca en TODO el servidor objetos reales con
--     ProximityPrompt "Pick Up" y peso en kg en el texto
--     (ej. "92.4B kg"), elige el de MAYOR kg de todo el
--     servidor, SIN limite del kg de tu cabeza, de distancia
--     ni de zona, va/teletransporta hasta ahi por UNO, activa
--     el prompt (fireproximityprompt / mantener), se regresa
--     a la base/plot propia (a la cabeza, como estaba) y
--     repite. El estado avisa nombre y kg del elegido. Si no
--     detecta base, vuelve a la posicion donde arranco.
--   Auto entrenar: busca la caminadora real mas cercana, se
--     para encima y camina hacia adelante para entrenar.
--   Auto reclamar: dispara ProximityPrompts reales de
--     reclamar/recoger que ya existan cerca.
--   Mejoras/Rebirth: solo pulsa botones reales de la GUI del
--     juego con ese texto (firesignal), arranca APAGADO porque
--     gasta Cash / reinicia progreso.
--   ESP comida, Anti-AFK, velocidad/salto del cliente.
-- Si no encuentra comida/caminadora, lo dice en el estado.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Si el script se ejecuta otra vez, la corrida anterior se
-- apaga sola (sus loops revisan el token) y su GUI se borra:
-- sin eso quedaban dos menus/tarjetas encimados peleando.
local runEnv = nil
pcall(function() runEnv = getgenv and getgenv() or nil end)
if type(runEnv) ~= "table" then runEnv = _G end
runEnv.StarBabyFeedYourHeadRun = (runEnv.StarBabyFeedYourHeadRun or 0) + 1
local myRun = runEnv.StarBabyFeedYourHeadRun
local function isCurrentRun()
    return runEnv.StarBabyFeedYourHeadRun == myRun
end
for _, child in ipairs(playerGui:GetChildren()) do
    if child.Name == "StarBabyFeedYourHead" then child:Destroy() end
end
local oldEsp = Workspace:FindFirstChild("StarBabyFoodEsp")
if oldEsp then oldEsp:Destroy() end

local state = {
    autoFood = true,
    autoTrain = false,
    autoClaim = true,
    autoUpgrade = false,
    foodEsp = false,
    antiAfk = true,
    speedOn = false,
    jumpOn = false,
    speed = 100,
    jump = 75,
    uiScale = 1,
    notify = true,
}

local statusCallback = nil
local toastCallback = nil
local function setStatus(text)
    if statusCallback then statusCallback(text) end
end

local function characterParts()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return nil, nil, nil end
    return char, hum, root
end

local function objectCFrame(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("BasePart") then return obj.CFrame end
    if obj:IsA("Model") or obj:IsA("Tool") then
        local part = obj:FindFirstChild("Handle")
            or (obj:IsA("Model") and obj.PrimaryPart)
            or obj:FindFirstChild("HumanoidRootPart")
            or obj:FindFirstChildWhichIsA("BasePart", true)
        if part then return part.CFrame end
        local ok, pivot = pcall(function() return obj:GetPivot() end)
        if ok then return pivot end
    end
    return nil
end

local function isOwnCharacter(obj)
    local char = LocalPlayer.Character
    return char and obj:IsDescendantOf(char)
end

local FOOD_WORDS = {
    "burger", "hamburg", "food", "comida", "snack", "pizza",
    "taco", "donut", "doughnut", "dona", "cake", "pastel", "apple", "manzana",
    "fries", "papas", "hotdog", "hot dog", "sandwich", "cookie", "galleta",
    "candy", "dulce", "sushi", "ramen", "chicken", "pollo",
    "steak", "cheese", "queso", "banana", "platano", "melon",
    "orange", "naranja", "strawberry", "fresa", "icecream", "ice cream",
    "helado", "popcorn", "palomitas", "burrito", "nachos",
    "fruit", "fruta", "pear", "pera", "grape", "uva", "lemon", "limon",
    "lime", "peach", "durazno", "mango", "pineapple", "pina", "pina",
    "watermelon", "sandia", "cherry", "cereza", "blueberry", "arandano",
    "raspberry", "frambuesa", "kiwi", "coconut", "coco", "avocado", "aguacate",
    "carrot", "zanahoria", "corn", "maiz", "tomato", "tomate", "egg", "huevo",
    "bread", "pan", "milk", "leche", "juice", "jugo", "soda", "refresco",
    "chocolate", "lollipop", "paleta", "cupcake", "muffin", "pie", "pay",
    "meat", "carne", "fish", "pescado", "shrimp", "camaron", "bacon", "tocino",
    "sausage", "salchicha", "waffle", "pancake", "hotcake", "cereal",
    "collectible", "collectable", "pickup", "drop", "item", "meal",
    "eat", "edible", "feed", "aliment", "catch", "atrapa",
}
local lastFoodDebug = "sin escanear"
local lastBestDebug = ""
-- Objetos que la serpiente quito / demasiado pesados: no
-- volver por ellos por unos minutos (por objeto y por
-- nombre+kg, por si respawnea como instancia nueva).
local foodBlacklistUntil = {}
local function foodKey(item)
    return string.lower(item.obj.Name) .. "|"
        .. tostring(math.floor((item.kg or 0) + 0.5))
end
local function blacklistFood(item, seconds)
    local untilTime = os.clock() + (seconds or 180)
    foodBlacklistUntil[item.obj] = untilTime
    foodBlacklistUntil[foodKey(item)] = untilTime
end
local function isBlacklisted(item)
    local now = os.clock()
    local a = foodBlacklistUntil[item.obj]
    local b = foodBlacklistUntil[foodKey(item)]
    return (a and now < a) or (b and now < b) or false
end
local function isFoodName(name)
    local n = string.lower(name)
    for _, w in ipairs(FOOD_WORDS) do
        if string.find(n, w, 1, true) then return true end
    end
    return false
end

local RARITY_WORDS = {
    { "secret", 900 }, { "secreto", 900 }, { "mythic", 800 },
    { "mitico", 800 }, { "legendary", 700 }, { "legendario", 700 },
    { "epic", 550 }, { "epico", 550 }, { "rare", 400 },
    { "raro", 400 }, { "uncommon", 220 }, { "poco comun", 220 },
    { "common", 80 }, { "comun", 80 }, { "golden", 500 },
    { "dorado", 500 }, { "rainbow", 650 }, { "arcoiris", 650 },
    { "diamond", 750 }, { "diamante", 750 }, { "void", 850 },
    { "galaxy", 800 }, { "galaxia", 800 }, { "huge", 300 },
    { "giant", 300 }, { "gigante", 300 }, { "big", 160 },
    { "grande", 160 }, { "small", 20 }, { "chico", 20 },
}
local VALUE_WORDS = {
    "value", "valor", "price", "precio", "cash", "money",
    "dinero", "multiplier", "multiplicador", "worth", "points",
    "puntos", "income", "ganancia", "size", "tamano", "level",
    "nivel", "tier",
}

-- Sufijos del juego: K/M/B/T y los grandes Qa/Qi/Sx/Sp
-- (etapas Galaxy 10Qa, Spirit Blossom 585.9Qa, Balrog 14.8Sx).
local SUFFIX_MULT = { k = 1e3, m = 1e6, b = 1e9, t = 1e12,
    qa = 1e15, qi = 1e18, sx = 1e21, sp = 1e24 }
local function parseNumber(text)
    if type(text) == "number" then return text end
    if type(text) ~= "string" then return nil end
    local clean = string.gsub(string.lower(text), ",", "")
    local num, suffix = string.match(clean, "([%d%.]+)%s*([a-z]*)")
    num = tonumber(num)
    if not num then return nil end
    return num * (SUFFIX_MULT[suffix] or 1)
end

-- Peso visible tipo "92.4B kg", "297.5B kg", "1,250 kg", "5K kg".
local function parseKg(text)
    if type(text) ~= "string" then return nil end
    local clean = string.gsub(string.lower(text), ",", "")
    local best = nil
    for num, suffix in string.gmatch(clean, "([%d%.]+)%s*([a-z]*)%s*kg") do
        local value = tonumber(num)
        if value then
            value = value * (SUFFIX_MULT[suffix] or 1)
            if not best or value > best then best = value end
        end
    end
    return best
end

local function formatKg(kg)
    if not kg or kg <= 0 then return "" end
    local units = { { 1e21, "Sx" }, { 1e18, "Qi" }, { 1e15, "Qa" },
        { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
    for _, u in ipairs(units) do
        if kg >= u[1] then
            return string.format("%.1f%s kg", kg / u[1], u[2])
        end
    end
    return tostring(math.floor(kg)) .. " kg"
end

local function inOwnGui(obj)
    local cur = obj
    while cur and cur ~= playerGui do
        if cur.Name == "StarBabyFeedYourHead" then return true end
        cur = cur.Parent
    end
    return false
end
-- HUD real del juego: a la izquierda Cash $, Speed (numero
-- solo, ej. 169) y cabeza en kg (ej. 758 kg). OJO: en pantalla
-- hay OTROS kg mas grandes (62.5K kg arriba, el objeto 14.3K kg
-- del prompt Pick Up); agarrar el maximo hacia creer que la
-- cabeza pesaba muchisimo y Auto comida iba por objetos que
-- la serpiente quitaba ("too slow to escape Snake").
-- Se prefiere el kg que vive junto al Cash $ del HUD y, si
-- hay duda, el MENOR: limite seguro, nunca de mas.
local function guiHud()
    local kgCandidates, cash = {}, nil
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible
            and not inOwnGui(obj) then
            local text = tostring(obj.Text or "")
            local low = string.lower(text)
            local k = parseKg(text)
            if k and not string.find(low, "pick up", 1, true)
                and not string.find(low, "open backpack", 1, true) then
                kgCandidates[#kgCandidates + 1] = { kg = k, obj = obj }
            end
            if string.find(text, "$", 1, true)
                and not string.find(low, "only", 1, true)
                and not string.find(low, "shop", 1, true)
                and not string.find(low, "pack", 1, true) then
                local n = parseNumber(text)
                if n and (not cash or n > cash) then cash = n end
            end
        end
    end
    local function hudScore(obj)
        -- El HUD real vive a la IZQUIERDA (Cash 1.3M$ / 169 /
        -- 758 kg); el kg de arriba y el del prompt no cuentan.
        local score = 0
        local okPos, absPos = pcall(function() return obj.AbsolutePosition end)
        local cam = Workspace.CurrentCamera
        if okPos and absPos and cam then
            if absPos.X < cam.ViewportSize.X * 0.35 then score = score + 20 end
            if absPos.Y > cam.ViewportSize.Y * 0.35 then score = score + 5 end
        end
        -- + si un ancestro chico (el marco del HUD) tambien
        -- trae el Cash $; el prompt/zona no lo trae.
        local cur, depth = obj.Parent, 0
        while cur and cur ~= playerGui and depth < 3 do
            local desc = cur:GetDescendants()
            if #desc <= 60 then
                for _, d in ipairs(desc) do
                    if (d:IsA("TextLabel") or d:IsA("TextButton"))
                        and string.find(tostring(d.Text or ""), "$", 1, true) then
                        return score + 10 - depth
                    end
                end
            end
            cur, depth = cur.Parent, depth + 1
        end
        return score
    end
    local bestKg, bestScore, bestObj = nil, -1, nil
    for _, c in ipairs(kgCandidates) do
        local score = hudScore(c.obj)
        if score > bestScore
            or (score == bestScore and (not bestKg or c.kg < bestKg)) then
            bestKg, bestScore, bestObj = c.kg, score, c.obj
        end
    end
    -- Speed del HUD: numero solo junto a Cash/cabeza (169).
    -- No "5K Speed" (recomendada de zona) ni "x2 SPEED" (tienda).
    local speed = nil
    if bestObj then
        local cur, depth = bestObj.Parent, 0
        while cur and cur ~= playerGui and depth < 3 and not speed do
            local desc = cur:GetDescendants()
            if #desc <= 60 then
                for _, d in ipairs(desc) do
                    if (d:IsA("TextLabel") or d:IsA("TextButton"))
                        and d.Visible and not inOwnGui(d) then
                        local t = string.gsub(tostring(d.Text or ""), "^%s+", "")
                        t = string.gsub(t, "%s+$", "")
                        if string.match(t, "^[%d%,%.]+%a?%a?$") then
                            local n = parseNumber(t)
                            if n and n > 0 and (not speed or n > speed) then
                                speed = n
                            end
                        end
                    end
                end
            end
            cur, depth = cur.Parent, depth + 1
        end
    end
    return bestKg, cash, speed
end

-- Aviso real del juego cuando el objeto es demasiado pesado
-- para tu velocidad: "You were too slow to escape Snake!
-- It took its object back."
local function snakeWarningVisible()
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible
            and not inOwnGui(obj) then
            local t = string.lower(tostring(obj.Text or ""))
            if string.find(t, "too slow", 1, true)
                or string.find(t, "demasiado lento", 1, true)
                or (string.find(t, "snake", 1, true)
                    and string.find(t, "took", 1, true))
                or (string.find(t, "serpiente", 1, true)
                    and string.find(t, "quito", 1, true)) then
                return true
            end
        end
    end
    return false
end

local function hasValueWord(text)
    local n = string.lower(text or "")
    for _, w in ipairs(VALUE_WORDS) do
        if string.find(n, w, 1, true) then return true end
    end
    return false
end

local function foodScore(obj)
    local score, bestValue, rarity = 0, 0, ""
    local texts = { obj.Name }
    local okAttrs, attrs = pcall(function() return obj:GetAttributes() end)
    if okAttrs and type(attrs) == "table" then
        for key, value in pairs(attrs) do
            texts[#texts + 1] = tostring(key) .. " " .. tostring(value)
            if hasValueWord(key) then
                local num = parseNumber(value)
                if num and num > bestValue then bestValue = num end
            end
        end
    end
    for _, child in ipairs(obj:GetDescendants()) do
        texts[#texts + 1] = child.Name
        if child:IsA("ValueBase") and hasValueWord(child.Name) then
            local num = parseNumber(child.Value)
            if num and num > bestValue then bestValue = num end
        elseif child:IsA("TextLabel") or child:IsA("TextButton") then
            texts[#texts + 1] = child.Text or ""
            local num = parseNumber(child.Text)
            if num and num > bestValue then bestValue = num end
        end
    end
    local joined = string.lower(table.concat(texts, " "))
    for _, pair in ipairs(RARITY_WORDS) do
        if string.find(joined, pair[1], 1, true) and pair[2] > score then
            score, rarity = pair[2], pair[1]
        end
    end
    local volume = 0
    if obj:IsA("BasePart") then
        volume = obj.Size.X * obj.Size.Y * obj.Size.Z
    elseif obj:IsA("Model") then
        local ok, _, size = pcall(function() return obj:GetBoundingBox() end)
        if ok and size then volume = size.X * size.Y * size.Z end
    end
    score = score + math.log(bestValue + 1) * 120
        + math.log(volume + 1) * 18
    return score, bestValue, rarity, volume
end

local EXCLUDE_WORDS = {
    "base", "plot", "treadmill", "caminadora", "shop", "tienda",
    "upgrade", "mejora", "rebirth", "headslot", "head slot",
    "spawn", "island", "isla", "wall", "pared", "floor", "piso",
    "ground", "suelo", "terrain", "tree", "arbol", "decoration",
    "decoracion", "building", "edificio", "lobby", "stand", "podium",
    "slot", "machine", "maquina", "button", "boton", "door", "puerta",
}
local function hasWord(text, words)
    local n = string.lower(text or "")
    for _, w in ipairs(words) do
        if string.find(n, w, 1, true) then return true end
    end
    return false
end
local function isExcludedName(name)
    return hasWord(name, EXCLUDE_WORDS)
end
local function inPlayerCharacter(obj)
    local cur = obj
    while cur and cur ~= Workspace do
        if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") then
            return true
        end
        cur = cur.Parent
    end
    return false
end
local function ancestorSignal(obj)
    local food, excluded = false, false
    local cur = obj.Parent
    while cur and cur ~= Workspace do
        if isFoodName(cur.Name) then food = true end
        if isExcludedName(cur.Name) then excluded = true end
        cur = cur.Parent
    end
    return food, excluded
end
local function objectTexts(obj)
    local texts = { obj.Name }
    local okAttrs, attrs = pcall(function() return obj:GetAttributes() end)
    if okAttrs and type(attrs) == "table" then
        for key, value in pairs(attrs) do
            texts[#texts + 1] = tostring(key) .. " " .. tostring(value)
        end
    end
    for _, child in ipairs(obj:GetDescendants()) do
        texts[#texts + 1] = child.Name
        if child:IsA("TextLabel") or child:IsA("TextButton") then
            texts[#texts + 1] = child.Text or ""
        elseif child:IsA("ProximityPrompt") then
            texts[#texts + 1] = (child.ActionText or "") .. " "
                .. (child.ObjectText or "")
        elseif child:IsA("ValueBase") then
            texts[#texts + 1] = child.Name .. " " .. tostring(child.Value)
        end
        local okA, a = pcall(function() return child:GetAttributes() end)
        if okA and type(a) == "table" then
            for key, value in pairs(a) do
                texts[#texts + 1] = tostring(key) .. " " .. tostring(value)
            end
        end
    end
    return string.lower(table.concat(texts, " "))
end
local function isMoving(obj)
    local parts = {}
    if obj:IsA("BasePart") then parts = { obj }
    else
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") then parts[#parts + 1] = d end
            if d:IsA("LinearVelocity") or d:IsA("BodyVelocity")
                or d:IsA("BodyPosition") or d:IsA("AlignPosition") then
                return true
            end
        end
    end
    for _, part in ipairs(parts) do
        local ok, vel = pcall(function()
            return part.AssemblyLinearVelocity
        end)
        if ok and vel and vel.Magnitude > 2 then return true end
        if not part.Anchored and part.CanCollide == false then
            return true
        end
    end
    return false
end
local function reasonableSize(obj)
    local size
    if obj:IsA("BasePart") then size = obj.Size
    elseif obj:IsA("Model") or obj:IsA("Tool") then
        local ok, _, s = pcall(function() return obj:GetBoundingBox() end)
        if ok then size = s end
    end
    if not size then return true end
    return size.X <= 70 and size.Y <= 70 and size.Z <= 70
        and size.X * size.Y * size.Z <= 120000
end

local PICKUP_WORDS = {
    "pick up", "pickup", "recoger", "agarrar", "levantar", "take",
}
local function isPickupPrompt(prompt)
    local text = string.lower((prompt.ActionText or "") .. " "
        .. (prompt.Name or ""))
    return hasWord(text, PICKUP_WORDS)
end

-- kg del prompt: primero su propio texto (ObjectText trae
-- "Clothes Rack (92.4B kg)"), luego etiquetas del objeto.
local function promptKg(prompt)
    local kg = parseKg((prompt.ObjectText or "") .. " "
        .. (prompt.ActionText or "") .. " " .. prompt.Name)
    if kg then return kg end
    local cur = prompt.Parent
    for _ = 1, 4 do
        if not cur or cur == Workspace then break end
        kg = parseKg(cur.Name)
        if kg then return kg end
        local okAttrs, attrs = pcall(function() return cur:GetAttributes() end)
        if okAttrs and type(attrs) == "table" then
            for key, value in pairs(attrs) do
                kg = parseKg(tostring(key) .. " " .. tostring(value))
                if kg then return kg end
            end
        end
        -- Etiquetas solo si este nivel es UN objeto (un solo
        -- prompt Pick Up), no una zona con muchos objetos.
        local prompts = 0
        for _, d in ipairs(cur:GetDescendants()) do
            if d:IsA("ProximityPrompt") and isPickupPrompt(d) then
                prompts = prompts + 1
            end
        end
        if prompts <= 1 then
            for _, d in ipairs(cur:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    kg = parseKg(d.Text or "")
                    if kg then return kg end
                elseif d:IsA("ValueBase") then
                    kg = parseKg(d.Name .. " " .. tostring(d.Value))
                    if kg then return kg end
                end
            end
        end
        if cur:IsA("Model") then break end
        cur = cur.Parent
    end
    return nil
end

-- Objeto dueno del prompt: primer Model arriba que no sea zona.
local ZONE_WORDS = { "zone", "zona", "area", "map", "mapa", "ocean",
    "spirit", "blossom", "island", "isla", "world", "mundo" }
local function pickupRoot(prompt)
    local cur = prompt.Parent
    local fallback = cur
    for _ = 1, 5 do
        if not cur or cur == Workspace then break end
        if cur:IsA("Model") and not hasWord(cur.Name, ZONE_WORDS)
            and reasonableSize(cur) then
            return cur
        end
        cur = cur.Parent
    end
    return fallback
end

local function findFood()
    local candidates, scanned = {}, 0
    -- Primero lo seguro: prompts Pick Up con kg en el texto.
    -- Los objetos no son comida por nombre (Clothes Rack,
    -- Big Sun Lounger...), el peso en kg es la senal real.
    for _, prompt in ipairs(Workspace:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") and prompt.Enabled
            and isPickupPrompt(prompt) and not inPlayerCharacter(prompt) then
            scanned = scanned + 1
            local kg = promptKg(prompt)
            local rootObj = pickupRoot(prompt)
            if kg and kg > 0 and rootObj and not isOwnCharacter(rootObj) then
                local cf = prompt.Parent and objectCFrame(prompt.Parent)
                    or objectCFrame(rootObj)
                if cf then
                    candidates[#candidates + 1] = {
                        obj = rootObj, cf = cf, signal = 1000,
                        prompt = prompt, kg = kg,
                    }
                end
            end
        end
    end
    local pickupObjs = {}
    for _, item in ipairs(candidates) do pickupObjs[item.obj] = true end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("Tool") then
            scanned = scanned + 1
            local inPickup = pickupObjs[obj]
            if not inPickup then
                for rootObj in pairs(pickupObjs) do
                    if obj:IsDescendantOf(rootObj)
                        or rootObj:IsDescendantOf(obj) then
                        inPickup = true
                        break
                    end
                end
            end
            if not inPickup and not isOwnCharacter(obj)
                and not inPlayerCharacter(obj)
                and not isExcludedName(obj.Name) and reasonableSize(obj) then
                local cf = objectCFrame(obj)
                if cf then
                    local ancFood, ancExcluded = ancestorSignal(obj)
                    local texts = objectTexts(obj)
                    local signal = 0
                    if isFoodName(obj.Name) then signal = signal + 60 end
                    if ancFood then signal = signal + 55 end
                    if hasWord(texts, FOOD_WORDS) then signal = signal + 35 end
                    if hasWord(texts, { "rarity", "rareza", "secret",
                        "mythic", "legendary", "epic", "rare" }) then
                        signal = signal + 25
                    end
                    if string.find(texts, "$", 1, true)
                        or hasValueWord(texts) then
                        signal = signal + 25
                    end
                    if hasWord(texts, { "collect", "catch", "eat",
                        "feed", "recoger", "atrapa", "comer" }) then
                        signal = signal + 30
                    end
                    if obj:IsA("Tool") then signal = signal + 20 end
                    if isMoving(obj) then signal = signal + 35 end
                    -- Generico movil con precio/rareza/prompt tambien
                    -- cuenta: la comida que vuela puede llamarse Model.
                    if signal >= 55 and not ancExcluded then
                        candidates[#candidates + 1] = {
                            obj = obj, cf = cf, signal = signal,
                        }
                    end
                end
            end
        end
    end
    -- Quedarse con el candidato mas alto de cada rama para no
    -- contar cada pieza de la misma comida por separado.
    local out = {}
    for _, item in ipairs(candidates) do
        local nested = false
        for _, other in ipairs(candidates) do
            if other ~= item and item.obj:IsDescendantOf(other.obj) then
                nested = true
                break
            end
        end
        if not nested then
            local score, value, rarity = foodScore(item.obj)
            item.score = score + item.signal
                + (item.kg and math.log(item.kg + 1) / math.log(10) * 1000 or 0)
            item.value, item.rarity = value, rarity
            out[#out + 1] = item
        end
    end
    lastFoodDebug = tostring(#out) .. " candidatos / "
        .. tostring(scanned) .. " escaneados"
    return out
end

local function nearest(list, root)
    local best, bestDist = nil, math.huge
    for _, item in ipairs(list) do
        local d = (item.cf.Position - root.Position).Magnitude
        if d < bestDist then best, bestDist = item, d end
    end
    return best, bestDist
end

-- La mas chida: manda valor/precio visible, luego rareza y
-- tamano; la distancia solo desempata para no cruzar todo el
-- mapa por una comida casi igual.
local function fmtSpeed(v)
    if v >= 1000 then return string.format("%.1fK Speed", v / 1000) end
    return tostring(math.floor(v)) .. " Speed"
end
-- Nombre real de zona/etapa desde un texto del juego, sin
-- inventar: se rechazan textos de velocidad/kg/tienda.
local function cleanZoneName(text)
    local t = tostring(text or "")
    t = string.gsub(t, "^%s+", "")
    t = string.gsub(t, "%s+$", "")
    if #t < 2 or #t > 40 then return nil end
    local low = string.lower(t)
    for _, bad in ipairs({ "recommend", "recomend", "speed", "kg",
        "pick up", "pickup", "open", "backpack", "upgrade",
        "claim", "shop", "tienda", "$", "x2", "auto" }) do
        if string.find(low, bad, 1, true) then return nil end
    end
    if not string.find(t, "%a") then return nil end
    if string.find(t, "%d") then return nil end
    return t
end
local GENERIC_ZONE = { workspace = true, model = true, folder = true,
    objects = true, object = true, items = true, item = true,
    food = true, foods = true, pickups = true, props = true,
    spawns = true, spawn = true, drops = true, parts = true,
    map = true, mapa = true, zones = true, zonas = true,
    stages = true, etapas = true, areas = true, worlds = true }
local function ancestorZoneName(obj)
    local cur, top = obj and obj.Parent, nil
    for _ = 1, 8 do
        if not cur or cur == Workspace then break end
        local name = cleanZoneName(cur.Name)
        if name and not GENERIC_ZONE[string.lower(name)] then
            top = name
            if hasWord(name, ZONE_WORDS) then return name end
        end
        cur = cur.Parent
    end
    return top
end

-- Letreros reales de zona: "Desert / Recommended 5K Speed".
local zoneSignsCache, zoneSignsAt = nil, 0
local function zoneSigns()
    if zoneSignsCache and os.clock() - zoneSignsAt < 5 then
        return zoneSignsCache
    end
    local signs = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            local t = string.lower(tostring(obj.Text or ""))
            if string.find(t, "recommend", 1, true)
                or string.find(t, "recomend", 1, true) then
                local num = string.match(t, "([%d%.]+%s*[kmbt]?)%s*speed")
                    or string.match(t, "speed%D*([%d%.]+%s*[kmbt]?)")
                local value = num and parseNumber(num) or nil
                if value and value > 0 then
                    local cur, pos = obj.Parent, nil
                    for _ = 1, 6 do
                        if not cur or cur == Workspace then break end
                        local cf = objectCFrame(cur)
                        if cf then pos = cf.Position break end
                        cur = cur.Parent
                    end
                    -- Nombre de la zona: otra linea del mismo
                    -- letrero, etiqueta hermana/cercana o el
                    -- ancestro real del letrero. Nada inventado.
                    local zname = nil
                    for line in string.gmatch(tostring(obj.Text or ""),
                        "[^\n]+") do
                        zname = cleanZoneName(line)
                        if zname then break end
                    end
                    if not zname then
                        local anc = obj.Parent
                        for _ = 1, 4 do
                            if not anc or anc == Workspace then break end
                            for _, d in ipairs(anc:GetDescendants()) do
                                if d ~= obj and (d:IsA("TextLabel")
                                    or d:IsA("TextButton")) then
                                    zname = cleanZoneName(d.Text)
                                    if zname then break end
                                end
                            end
                            if zname then break end
                            anc = anc.Parent
                        end
                    end
                    if not zname then zname = ancestorZoneName(obj) end
                    signs[#signs + 1] = { speed = value, pos = pos,
                        name = zname }
                end
            end
        end
    end
    zoneSignsCache, zoneSignsAt = signs, os.clock()
    return signs
end
local function recommendedSpeedScan(item)
    -- Primero ancestros del objeto (su zona), luego el letrero
    -- de zona mas cercano al objeto.
    local cur = item.obj.Parent
    for _ = 1, 6 do
        if not cur or cur == Workspace then break end
        local desc = cur:GetDescendants()
        if #desc <= 2000 then
            for _, d in ipairs(desc) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    local t = string.lower(tostring(d.Text or ""))
                    if string.find(t, "recommend", 1, true)
                        or string.find(t, "recomend", 1, true) then
                        local num = string.match(t,
                            "([%d%.]+%s*[kmbt]?)%s*speed")
                        local value = num and parseNumber(num) or nil
                        if value and value > 0 then return value end
                    end
                end
            end
        end
        cur = cur.Parent
    end
    local bestDist, bestSpeed = math.huge, nil
    for _, sign in ipairs(zoneSigns()) do
        if sign.pos then
            local d = (sign.pos - item.cf.Position).Magnitude
            if d < bestDist then bestDist, bestSpeed = d, sign.speed end
        end
    end
    if bestDist <= 300 then return bestSpeed end
    return nil
end

local recommendedCache = {}
local function recommendedSpeedFor(item)
    local cached = recommendedCache[item.obj]
    if cached and os.clock() - cached.at < 5 then return cached.value end
    local value = recommendedSpeedScan(item)
    recommendedCache[item.obj] = { at = os.clock(), value = value }
    return value
end
-- Velocidad real del jugador: HUD (169) antes que WalkSpeed;
-- nunca la recomendada de zona ni la de tienda.
local realSpeedStat = nil
local function playerSpeed()
    local _, _, hudSpeed = guiHud()
    if hudSpeed and hudSpeed > 0 then return hudSpeed end
    if realSpeedStat then
        local v = realSpeedStat()
        if v and v > 0 then return v end
    end
    local _, hum = characterParts()
    return hum and hum.WalkSpeed or 16
end

-- Zonas reales del juego, en orden del mapa (video de
-- Brandon). Solo estos nombres; nunca el folder tecnico
-- "ZoneObjects" que salia antes.
local ZONE_NAMES = { "Forest", "Desert", "Winter", "Jurassic",
    "Ocean", "Volcano", "Galaxy", "Spirit Blossom", "Balrog Cave" }
-- Speed recomendada de cada etapa (letreros del juego):
-- Forest 8, Desert 5K, Winter 1M, Jurassic 100M, Ocean
-- 750B, Volcano 100T, Galaxy 10Qa, Spirit Blossom 585.9Qa,
-- Balrog Cave 14.8Sx.
local ZONE_MIN_SPEED = { 8, 5e3, 1e6, 100e6, 750e9, 100e12,
    10e15, 585.9e15, 14.8e21 }
-- Etapa automatica: la mas alta que alcance tu Speed real.
local function zoneForSpeed(speed)
    local chosen = ZONE_NAMES[1]
    if type(speed) == "number" then
        for i, minSpeed in ipairs(ZONE_MIN_SPEED) do
            if speed >= minSpeed then chosen = ZONE_NAMES[i] end
        end
    end
    return chosen
end
local autoZoneCache = nil
local function currentAutoZone()
    if autoZoneCache and os.clock() - autoZoneCache.at < 1 then
        return autoZoneCache.zone, autoZoneCache.speed
    end
    local speed = playerSpeed()
    local zone = zoneForSpeed(speed)
    autoZoneCache = { at = os.clock(), zone = zone, speed = speed }
    return zone, speed
end
-- Todos los nombres juntos, la etapa actual entre [ ].
local function zoneNamesText(chosenZone)
    local parts = {}
    for _, zname in ipairs(ZONE_NAMES) do
        parts[#parts + 1] = zname == chosenZone
            and ("[" .. zname .. "]") or zname
    end
    return table.concat(parts, " • ")
end
local function fixedZoneFromText(text)
    local low = string.lower(tostring(text or ""))
    if string.find(low, "zoneobjects", 1, true) then return nil end
    for _, name in ipairs(ZONE_NAMES) do
        if string.find(low, string.lower(name), 1, true) then
            return name
        end
    end
    -- Nombres cortos sueltos en letreros/ancestros.
    if string.find(low, "balrog", 1, true) then return "Balrog Cave" end
    if string.find(low, "spirit", 1, true)
        or string.find(low, "blossom", 1, true) then
        return "Spirit Blossom"
    end
    return nil
end
-- Letreros de zona agrupados y ordenados sobre el eje
-- principal del mapa: el letrero i-esimo es la zona i-esima
-- de ZONE_NAMES aunque su texto no traiga el nombre.
local zoneClustersCache, zoneClustersAt = nil, 0
local function zoneClusters()
    if zoneClustersCache and os.clock() - zoneClustersAt < 5 then
        return zoneClustersCache
    end
    local pts = {}
    for _, sign in ipairs(zoneSigns()) do
        if sign.pos then
            pts[#pts + 1] = { pos = sign.pos,
                name = fixedZoneFromText(sign.name) }
        end
    end
    local clusters = {}
    if #pts > 0 then
        local minX, maxX, minZ, maxZ = math.huge, -math.huge,
            math.huge, -math.huge
        for _, pt in ipairs(pts) do
            minX = math.min(minX, pt.pos.X); maxX = math.max(maxX, pt.pos.X)
            minZ = math.min(minZ, pt.pos.Z); maxZ = math.max(maxZ, pt.pos.Z)
        end
        local axis = (maxX - minX) >= (maxZ - minZ) and "X" or "Z"
        table.sort(pts, function(a, b) return a.pos[axis] < b.pos[axis] end)
        for _, pt in ipairs(pts) do
            local last = clusters[#clusters]
            if last and math.abs(pt.pos[axis] - last.axisPos) <= 60 then
                last.n = last.n + 1
                last.pos = last.pos + (pt.pos - last.pos) / last.n
                last.axisPos = last.pos[axis]
                if pt.name then last.name = pt.name end
            else
                clusters[#clusters + 1] = { pos = pt.pos, n = 1,
                    axisPos = pt.pos[axis], name = pt.name }
            end
        end
        -- Sin nombre en el letrero: manda su lugar en el eje.
        for i, c in ipairs(clusters) do
            if not c.name then
                local idx = #clusters == 1 and 1
                    or math.floor((i - 1) * (#ZONE_NAMES - 1)
                        / (#clusters - 1) + 0.5) + 1
                c.name = ZONE_NAMES[math.max(1,
                    math.min(#ZONE_NAMES, idx))]
            end
        end
    end
    zoneClustersCache, zoneClustersAt = clusters, os.clock()
    return clusters
end
-- Zona de un objeto: nombre fijo en sus ancestros/letrero;
-- si no, el letrero de zona mas cercano sobre el mapa.
local function itemZone(item)
    if item.zone ~= nil then return item.zone end
    local cur = item.obj and item.obj.Parent
    for _ = 1, 10 do
        if not cur or cur == Workspace then break end
        local name = fixedZoneFromText(cur.Name)
        if name then item.zone = name return name end
        cur = cur.Parent
    end
    local bestDist, bestName = math.huge, nil
    for _, c in ipairs(zoneClusters()) do
        local d = (c.pos - item.cf.Position).Magnitude
        if d < bestDist then bestDist, bestName = d, c.name end
    end
    item.zone = bestName or false
    return item.zone
end

-- Manda el mayor kg de TU etapa: la etapa sale sola de tu
-- Speed real (la mas alta que alcances) y ahi agarra el
-- objeto Pick Up de MAYOR kg, sin limite del kg de tu
-- cabeza ni de distancia. En empate
-- de kg gana el mas cercano. Solo si ninguno trae kg se usa
-- el mejor por score como respaldo. Si la serpiente quita
-- el elegido, entra la blacklist de 3 minutos y el siguiente
-- ciclo va por el siguiente mayor kg disponible.
local function bestFood(list, root, skip, homeCf)
    local bestKgItem, bestPlain = nil, nil
    local nKg, nBlack, nZone = 0, 0, 0
    local chosenZone, mySpeed = currentAutoZone()
    for _, item in ipairs(list) do
        if itemZone(item) ~= chosenZone then
            nZone = nZone + 1
        elseif (skip and skip[item.obj]) or isBlacklisted(item) then
            nBlack = nBlack + 1
        elseif item.kg and item.kg > 0 then
            nKg = nKg + 1
            local dist = (item.cf.Position - root.Position).Magnitude
            if not bestKgItem or item.kg > bestKgItem.kg
                or (item.kg == bestKgItem.kg
                    and dist < bestKgItem.dist) then
                item.dist = dist
                bestKgItem = item
            end
        else
            local dist = (item.cf.Position - root.Position).Magnitude
            local rank = (item.score or 0) - dist * 0.01
            if not bestPlain or rank > bestPlain.rank then
                item.rank = rank
                bestPlain = item
            end
        end
    end
    lastBestDebug = "zona " .. chosenZone .. ": " .. nKg
        .. " con kg, fuera de zona " .. nZone
        .. ", espera " .. nBlack
        .. (bestKgItem and (", mayor " .. bestKgItem.obj.Name
            .. " (" .. formatKg(bestKgItem.kg) .. ")") or "")
    if bestKgItem then return bestKgItem, "mayor", chosenZone, mySpeed end
    if bestPlain then return bestPlain, "ok", chosenZone, mySpeed end
    return nil, nil, chosenZone, mySpeed
end

local BASE_WORDS = {
    "base", "plot", "home", "casa", "spawn", "headslot",
    "head slot", "slot", "stand", "podium", "island", "isla",
}
local function isBaseName(name)
    local n = string.lower(name)
    for _, w in ipairs(BASE_WORDS) do
        if string.find(n, w, 1, true) then return true end
    end
    return false
end

local function ownerScore(obj)
    local score = 0
    local function check(key, value)
        local k = string.lower(tostring(key))
        local v = tostring(value)
        if string.find(k, "owner", 1, true)
            or string.find(k, "player", 1, true)
            or string.find(k, "userid", 1, true)
            or string.find(k, "dueno", 1, true) then
            if v == tostring(LocalPlayer.UserId)
                or string.lower(v) == string.lower(LocalPlayer.Name)
                or string.lower(v) == string.lower(LocalPlayer.DisplayName) then
                score = score + 1000
            else
                score = score - 500
            end
        end
    end
    local okAttrs, attrs = pcall(function() return obj:GetAttributes() end)
    if okAttrs and type(attrs) == "table" then
        for key, value in pairs(attrs) do check(key, value) end
    end
    for _, child in ipairs(obj:GetDescendants()) do
        if child:IsA("ValueBase") then check(child.Name, child.Value) end
        if child:IsA("TextLabel") or child:IsA("TextButton") then
            local t = string.lower(child.Text or "")
            if t == string.lower(LocalPlayer.Name)
                or t == string.lower(LocalPlayer.DisplayName) then
                score = score + 1000
            end
        end
    end
    if string.lower(obj.Name) == string.lower(LocalPlayer.Name) then
        score = score + 1000
    end
    return score
end

local function findOwnBase(root)
    local best, bestRank = nil, -math.huge
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if (obj:IsA("Model") or obj:IsA("BasePart"))
            and isBaseName(obj.Name) and not isOwnCharacter(obj)
            and not isFoodName(obj.Name) then
            local cf = objectCFrame(obj)
            if cf then
                local dist = (cf.Position - root.Position).Magnitude
                local rank = ownerScore(obj) - dist * 0.05
                if string.find(string.lower(obj.Name), "base", 1, true)
                    or string.find(string.lower(obj.Name), "plot", 1, true) then
                    rank = rank + 100
                end
                if rank > bestRank then
                    best, bestRank = { obj = obj, cf = cf }, rank
                end
            end
        end
    end
    if best then
        local dist = (best.cf.Position - root.Position).Magnitude
        if bestRank >= 500 or dist <= 250 then return best end
    end
    return nil
end

local function touchObject(obj, root)
    local part = obj:IsA("BasePart") and obj
        or obj:FindFirstChildWhichIsA("BasePart", true)
    if part and firetouchinterest then
        pcall(function() firetouchinterest(root, part, 0) end)
        task.wait(0.05)
        pcall(function() firetouchinterest(root, part, 1) end)
        return true
    end
    return false
end

-- Agarrar de verdad: disparar el prompt Pick Up; si el objeto
-- sigue ahi, mantenerlo como lo haria el jugador.
local function isCarrying(item)
    if not item.obj.Parent then return true end
    if isOwnCharacter(item.obj) then return true end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack and item.obj:IsDescendantOf(backpack) then return true end
    if item.prompt and (not item.prompt.Parent or not item.prompt.Enabled) then
        return true
    end
    return false
end
local lastPickupTooSlow = false
local function activatePickup(item)
    lastPickupTooSlow = false
    local prompt = item.prompt
    if not prompt or not prompt.Parent then return false end
    for _ = 1, 3 do
        if snakeWarningVisible() then
            lastPickupTooSlow = true
            return false
        end
        if isCarrying(item) then return true end
        if fireproximityprompt then
            pcall(function() fireproximityprompt(prompt) end)
            task.wait(0.08)
            if isCarrying(item) then return true end
        end
        pcall(function()
            prompt:InputHoldBegin()
            local hold = math.max(prompt.HoldDuration or 0, 0.4)
            local waited = 0
            while waited < hold + 0.15 and not isCarrying(item)
                and not snakeWarningVisible() do
                task.wait(0.03)
                waited = waited + 0.03
            end
            prompt:InputHoldEnd()
        end)
        task.wait(0.05)
        if snakeWarningVisible() then
            lastPickupTooSlow = true
            return false
        end
        if isCarrying(item) then return true end
    end
    return isCarrying(item)
end

-- Soltar lo cargado si el juego dice que es demasiado
-- pesado: Tool equipada se suelta al mapa; un modelo
-- soldado no se destruye, regresar a base lo resuelve.
local function dropCarried(item)
    local _, hum = characterParts()
    if item and item.obj and item.obj:IsA("Tool")
        and isOwnCharacter(item.obj) then
        pcall(function() item.obj.Parent = Workspace end)
        return true
    end
    if hum then
        local char = LocalPlayer.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then
            pcall(function() hum:UnequipTools() end)
            pcall(function() tool.Parent = Workspace end)
            return true
        end
    end
    return false
end

local function findTreadmills()
    local out = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        local n = string.lower(obj.Name)
        if (obj:IsA("Model") or obj:IsA("BasePart"))
            and (string.find(n, "treadmill", 1, true)
                or string.find(n, "caminadora", 1, true))
            and not isOwnCharacter(obj) then
            local cf = objectCFrame(obj)
            if cf then
                out[#out + 1] = { obj = obj, cf = cf, owner = ownerScore(obj) }
            end
        end
    end
    return out
end

local function bestTreadmill(root, homeCf)
    local anchor = homeCf and homeCf.Position or root.Position
    local best, bestRank = nil, -math.huge
    for _, item in ipairs(findTreadmills()) do
        local dist = (item.cf.Position - anchor).Magnitude
        if dist <= 300 then
            local rank = (item.owner or 0) - dist
            if rank > bestRank then best, bestRank = item, rank end
        end
    end
    return best
end

local CLAIM_WORDS = { "claim", "collect", "reclamar", "recoger",
    "cash", "reward", "recompensa", "gift", "regalo", "ready",
    "listo", "bonus", "free", "gratis" }
local function claimPrompts()
    local count = 0
    local char, hum, root = characterParts()
    if not root then return 0 end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled
            and not inPlayerCharacter(obj) then
            local text = string.lower(obj.Name .. " " .. (obj.ActionText or "")
                .. " " .. (obj.ObjectText or "")
                .. " " .. (obj.Parent and obj.Parent.Name or ""))
            if isPickupPrompt(obj) and promptKg(obj) then
                -- objeto de Auto comida, no reclamar
            elseif hasWord(text, CLAIM_WORDS) then
                local cf = obj.Parent and objectCFrame(obj.Parent)
                local maxD = math.max(obj.MaxActivationDistance or 10, 10) + 15
                if cf and (cf.Position - root.Position).Magnitude <= math.min(maxD, 45) then
                    local fired = false
                    if fireproximityprompt then
                        fired = pcall(function() fireproximityprompt(obj) end)
                    end
                    if not fired then
                        fired = pcall(function()
                            obj:InputHoldBegin()
                            task.wait((obj.HoldDuration or 0) + 0.02)
                            obj:InputHoldEnd()
                        end)
                    end
                    if fired then count = count + 1 end
                end
            end
        end
    end
    if firesignal then
        for _, obj in ipairs(playerGui:GetDescendants()) do
            if obj:IsA("TextButton") and obj.Visible and not inOwnGui(obj) then
                local t = string.lower(obj.Text or "")
                if (string.find(t, "claim", 1, true)
                    or string.find(t, "reclamar", 1, true)
                    or string.find(t, "ready!", 1, true))
                    and not string.find(t, "shop", 1, true) then
                    if pcall(function() firesignal(obj.MouseButton1Click) end) then
                        count = count + 1
                    end
                end
            end
        end
    end
    return count
end

local function clickGuiButtons(words)
    local clicked = 0
    if not firesignal then return 0 end
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextButton") and obj.Visible then
            local t = string.lower(obj.Text or "")
            for _, w in ipairs(words) do
                if string.find(t, w, 1, true) then
                    pcall(function() firesignal(obj.MouseButton1Click) end)
                    clicked = clicked + 1
                    break
                end
            end
        end
    end
    return clicked
end

local function statValue(names)
    return fmtStat(findRealStat(names[1]))
end


-- ---------- stats reales / trackers (sin inventar) ----------
local sessionStart = os.clock()
local sessionBase = {}
local fpsValue = 0
local frames, fpsClock = 0, os.clock()
RunService.RenderStepped:Connect(function()
    frames = frames + 1
    local now = os.clock()
    if now - fpsClock >= 1 then
        fpsValue = math.floor(frames / (now - fpsClock) + 0.5)
        frames, fpsClock = 0, now
    end
end)
local function notify(text)
    setStatus(text)
    if state.notify then
        if toastCallback then
            toastCallback(text)
        else
            pcall(function()
                StarterGui:SetCore("SendNotification", {
                    Title = "乂 DELTA X", Text = text, Duration = 3,
                })
            end)
        end
    end
end
local STAT_DEFS = {
    cash = { "cash", "dinero", "money", "coins", "monedas" },
    speed = { "speed", "velocidad", "walkspeed" },
    food = { "food", "comida", "foodcollected", "collected" },
    head = { "headgrowth", "head growth", "crecimientocabeza", "headsize", "head size", "cabeza" },
    slots = { "headslots", "head slots", "espacioscabeza", "slots" },
    income = { "income", "ganancias", "cashperminute", "perminute", "porminuto" },
    luck = { "luck", "suerte" },
}
local function normText(t)
    return string.gsub(string.lower(tostring(t or "")), "[%s_%-]", "")
end
local function valueFromObject(obj, words)
    local n = normText(obj.Name)
    for _, w in ipairs(words) do
        if string.find(n, normText(w), 1, true) then
            if obj:IsA("ValueBase") then return obj.Value end
            local ok, v = pcall(function() return obj.Value end)
            if ok and v ~= nil then return v end
        end
    end
    return nil
end
local function findRealStat(key)
    local words = STAT_DEFS[key]
    if not words then return nil end
    -- leaderstats y carpetas de datos del jugador
    for _, rootObj in ipairs({ LocalPlayer:FindFirstChild("leaderstats"),
        LocalPlayer:FindFirstChild("Data"), LocalPlayer:FindFirstChild("Stats"),
        LocalPlayer:FindFirstChild("PlayerData") }) do
        if rootObj then
            for _, child in ipairs(rootObj:GetDescendants()) do
                local v = valueFromObject(child, words)
                if v ~= nil then return v end
            end
        end
    end
    -- atributos del jugador
    local ok, attrs = pcall(function() return LocalPlayer:GetAttributes() end)
    if ok and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            local nk = normText(k)
            for _, w in ipairs(words) do
                if string.find(nk, normText(w), 1, true) then return v end
            end
        end
    end
    if key == "speed" then
        local _, _, hudSpeed = guiHud()
        if hudSpeed then return hudSpeed end
    end
    -- GUI del juego: etiqueta que nombra el stat con numero.
    -- Nunca tienda/zona: "5K Speed" recomendada, "x2 SPEED
    -- ONLY 9", packs y avisos de serpiente no son tus stats.
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if (obj:IsA("TextLabel") or obj:IsA("TextButton"))
            and obj.Visible and not inOwnGui(obj) then
            local text = tostring(obj.Text or "")
            local lowText = string.lower(text)
            if string.find(lowText, "recommend", 1, true)
                or string.find(lowText, "recomend", 1, true)
                or string.find(lowText, "only", 1, true)
                or string.find(lowText, "shop", 1, true)
                or string.find(lowText, "pack", 1, true)
                or string.find(lowText, "too slow", 1, true)
                or string.find(lowText, "pick up", 1, true) then
                text = ""
            end
            local nt = normText(text)
            for _, w in ipairs(words) do
                if string.find(nt, normText(w), 1, true) then
                    local num = parseNumber(string.match(text, "[:=]%s*(.+)$") or text)
                    if num then return num end
                end
            end
        end
    end
    if key == "speed" then
        local _, hum = characterParts()
        if hum then return hum.WalkSpeed end
    end
    return nil
end
realSpeedStat = function()
    local v = findRealStat("speed")
    if type(v) == "string" then v = parseNumber(v) end
    if type(v) == "number" and v > 0 then return v end
    return nil
end
local function fmtStat(v)
    if v == nil then return "--" end
    if type(v) == "number" then
        local a = math.abs(v)
        if a >= 1e21 then return string.format("%.2fSx", v / 1e21) end
        if a >= 1e18 then return string.format("%.2fQi", v / 1e18) end
        if a >= 1e15 then return string.format("%.2fQa", v / 1e15) end
        if a >= 1e12 then return string.format("%.2fT", v / 1e12) end
        if a >= 1e9 then return string.format("%.2fB", v / 1e9) end
        if a >= 1e6 then return string.format("%.2fM", v / 1e6) end
        if a >= 1e3 then return string.format("%.1fK", v / 1e3) end
        return tostring(math.floor(v * 100 + 0.5) / 100)
    end
    return tostring(v)
end
local function realStats()
    local out = {}
    for key in pairs(STAT_DEFS) do out[key] = findRealStat(key) end
    local hudKg, hudCash = guiHud()
    -- El HUD izquierdo manda: 758 kg. Antes un stat en 0
    -- (Food/Head de leaderstats) tapaba ese kg y la tarjeta
    -- decia Food 0 kg | Head Growth 0 kg con el HUD en 758.
    if hudKg and hudKg > 0 then
        out.food = hudKg
        out.head = hudKg
    end
    if (out.cash == nil or out.cash == 0) and hudCash then
        out.cash = hudCash
    end
    local mins = math.max((os.clock() - sessionStart) / 60, 0.01)
    if type(out.cash) == "number" then
        if sessionBase.cash == nil then sessionBase.cash = out.cash end
        if out.income == nil then
            out.income = math.max(out.cash - sessionBase.cash, 0) / mins
        end
    end
    for _, key in ipairs({ "food", "head", "speed" }) do
        if type(out[key]) == "number" and out[key] > 0
            and sessionBase[key] == nil then
            sessionBase[key] = out[key]
        end
    end
    out.sessionMins = mins
    return out
end
local function deltaText(stats, key)
    if type(stats[key]) ~= "number" or type(sessionBase[key]) ~= "number" then
        return "--"
    end
    return "+" .. fmtStat(stats[key] - sessionBase[key])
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
local CONFIG_FILE = "delta-x-feed-your-head.json"
local function saveConfig(extra)
    if not writefile then return false end
    local data = {}
    for k, v in pairs(state) do data[k] = v end
    if extra then for k, v in pairs(extra) do data[k] = v end end
    local ok = pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(data))
    end)
    return ok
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

-- ---------- ESP comida ----------
local espFolder = nil
local function clearEsp()
    if espFolder then espFolder:Destroy() espFolder = nil end
end
local function refreshEsp()
    clearEsp()
    if not state.foodEsp then return end
    local _, _, root = characterParts()
    if not root then return end
    local headKg = guiHud()
    -- Solo cercanos a la vista y a tu kg (kg <= tu cabeza),
    -- maximo 8, el mejor primero. Nada de cajas negras
    -- enormes tapando la pantalla en celular. (Auto comida
    -- si busca en todo el mapa; el ESP es solo visual.)
    local shown = {}
    for _, item in ipairs(findFood()) do
        local dist = (item.cf.Position - root.Position).Magnitude
        if dist <= 350 and not isBlacklisted(item)
            and (not item.kg or not headKg or item.kg <= headKg) then
            shown[#shown + 1] = { item = item, dist = dist }
        end
    end
    table.sort(shown, function(a, b)
        local ka, kb = a.item.kg or 0, b.item.kg or 0
        if ka ~= kb then return ka > kb end
        return a.dist < b.dist
    end)
    espFolder = Instance.new("Folder")
    espFolder.Name = "StarBabyFoodEsp"
    espFolder.Parent = Workspace
    for i = 1, math.min(#shown, 8) do
        local item = shown[i].item
        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(168, 85, 247)
        hl.FillTransparency = 0.85
        hl.OutlineColor = Color3.fromRGB(196, 181, 253)
        hl.OutlineTransparency = 0.35
        pcall(function() hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
        hl.Adornee = item.obj
        hl.Parent = espFolder
        local part = item.obj:IsA("BasePart") and item.obj
            or item.obj:FindFirstChildWhichIsA("BasePart", true)
        if part then
            local bill = Instance.new("BillboardGui")
            bill.Name = "FoodEspText"
            bill.Size = UDim2.new(0, 90, 0, 22)
            bill.StudsOffset = Vector3.new(0, 2.5, 0)
            bill.AlwaysOnTop = true
            pcall(function() bill.MaxDistance = 120 end)
            bill.Adornee = part
            bill.Parent = espFolder
            local txt = Instance.new("TextLabel")
            txt.Size = UDim2.new(1, 0, 1, 0)
            txt.BackgroundTransparency = 0.75
            txt.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            txt.Font = Enum.Font.GothamBold
            txt.TextSize = 11
            txt.TextColor3 = Color3.fromRGB(255, 255, 255)
            txt.TextStrokeTransparency = 0.4
            txt.Text = item.kg and formatKg(item.kg)
                or string.sub(item.obj.Name, 1, 18)
            txt.Parent = bill
        end
    end
end

-- Teletransporte seguro: llegar sin velocidad acumulada
-- para no salir volando ni caer al vacio al llegar lejos.
local function teleportRoot(root, cf)
    if not root or not cf then return end
    root.CFrame = cf
    pcall(function() root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
    pcall(function() root.AssemblyAngularVelocity = Vector3.new(0, 0, 0) end)
end

-- ---------- loops automaticos ----------
local autoFoodStart = nil
local lastSnakeReturn = 0
task.spawn(function()
    while isCurrentRun() do
        task.wait(0.05)
        if not state.autoFood then
            autoFoodStart = nil
        else
            local char, hum, root = characterParts()
            if root then
                if not autoFoodStart then
                    local base0 = findOwnBase(root)
                    autoFoodStart = base0 and (base0.cf * CFrame.new(0, 4, 0))
                        or root.CFrame
                end
                -- La serpiente ya te quito uno: a la base y no
                -- insistir mientras el aviso siga en pantalla.
                if snakeWarningVisible()
                    and os.clock() - lastSnakeReturn > 3 then
                    lastSnakeReturn = os.clock()
                    dropCarried(nil)
                    teleportRoot(root, autoFoodStart)
                    setStatus("Auto comida: demasiado pesado, "
                        .. "de regreso a tu base")
                    task.wait(0.3)
                else
                    local best, _, autoZone = bestFood(findFood(), root,
                        nil, autoFoodStart)
                    if best then
                        local detail = best.obj.Name
                        if best.kg and best.kg > 0 then
                            detail = detail .. " (" .. formatKg(best.kg) .. ")"
                        elseif best.value and best.value > 0 then
                            detail = detail .. " ($" .. tostring(best.value) .. ")"
                        elseif best.rarity ~= "" then
                            detail = detail .. " (" .. best.rarity .. ")"
                        end
                        setStatus("Auto comida: etapa " .. autoZone
                            .. ", lo mas bueno, " .. detail)
                        teleportRoot(root, best.cf * CFrame.new(0, 2, 0))
                        task.wait(0.05)
                        if best.prompt then
                            activatePickup(best)
                        else
                            touchObject(best.obj, root)
                            task.wait(0.1)
                        end
                        -- Solo se suelta si el juego/serpiente lo
                        -- quita; el mayor kg del servidor se
                        -- intenta cargar igual hasta la base.
                        if lastPickupTooSlow or snakeWarningVisible() then
                            -- Demasiado pesado: soltar, blacklist
                            -- 3 minutos y de regreso a la base.
                            blacklistFood(best, 180)
                            dropCarried(best)
                            lastSnakeReturn = os.clock()
                            local _, _, root2 = characterParts()
                            if root2 and autoFoodStart then
                                teleportRoot(root2, autoFoodStart)
                            end
                            setStatus("Auto comida: " .. detail
                                .. " demasiado pesado, lo dejo 3 min "
                                .. "y de regreso a tu base")
                        else
                            -- Si sigue ahi y no la traemos cargando,
                            -- se salta unos segundos para no atorarse.
                            if best.obj.Parent
                                and not isOwnCharacter(best.obj) then
                                blacklistFood(best, 4)
                            end
                            local _, _, root2 = characterParts()
                            if root2 and autoFoodStart then
                                teleportRoot(root2, autoFoodStart)
                                setStatus("Auto comida: etapa " .. autoZone
                                    .. ", de regreso a tu base con "
                                    .. detail)
                            end
                        end
                        task.wait(0.1)
                    else
                        setStatus("Auto comida: etapa " .. autoZone
                            .. ", no hay objetos Pick Up ("
                            .. lastBestDebug .. ")")
                        task.wait(0.25)
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while isCurrentRun() do
        task.wait(0.5)
        if state.autoTrain and not state.autoFood then
            local char, hum, root = characterParts()
            if root and hum then
                local base0 = findOwnBase(root)
                local best = bestTreadmill(root, base0 and base0.cf or root.CFrame)
                if best then
                    root.CFrame = best.cf * CFrame.new(0, 4, 0)
                    hum:Move(Vector3.new(0, 0, -1), true)
                    setStatus("Auto entrenar: " .. best.obj.Name)
                else
                    setStatus("Auto entrenar: no hay caminadora cerca de tu base")
                end
            end
        end
        if state.autoClaim then claimPrompts() end
        if state.autoUpgrade then
            clickGuiButtons({ "upgrade", "mejorar" })
        end
        if state.foodEsp then refreshEsp() end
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
    local char, hum = characterParts()
    if hum then
        if state.speedOn then hum.WalkSpeed = state.speed end
        if state.jumpOn then
            hum.UseJumpPower = true
            hum.JumpPower = state.jump
        end
    end
end)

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
    Name = "StarBabyFeedYourHead",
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
local subLbl = label(sidebar, "FEED YOUR HEAD", 10, true, Color3.fromRGB(196, 181, 253))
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
local navNames = { "Inicio", "Comida", "Entrenar", "Mejoras", "Jugador", "Sistema" }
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
local title = label(content, "乂 DELTA X", 16, true, Color3.fromRGB(167, 139, 250))
title.Position = UDim2.new(0, 18, 0, 14)
title.Size = UDim2.new(1, -90, 0, 22)
local status = label(content, "FEED YOUR HEAD", 11, false,
    Color3.fromRGB(200, 200, 200))
status.Position = UDim2.new(0, 18, 0, 36)
status.Size = UDim2.new(1, -90, 0, 14)
shine(title, 2.4)
do
    -- 12) Estado Auto comida con puntitos moviendose.
    local baseText = "FEED YOUR HEAD"
    local dots = 0
    statusCallback = function(text)
        baseText = text
        status.Text = text
    end
    task.spawn(function()
        while gui.Parent do
            task.wait(0.45)
            if state.autoFood
                and string.sub(baseText, 1, 11) == "Auto comida" then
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
    title.Text = name == "Inicio" and "乂 DELTA X" or name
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
        Position = UDim2.new(0, 6, 0, 22 + (i - 1) * 40),
        Size = UDim2.new(1, -16, 0, 36),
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
            and Color3.fromRGB(109, 40, 217)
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
            BackgroundColor3 = on and Color3.fromRGB(109, 40, 217)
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
        BackgroundColor3 = Color3.fromRGB(139, 92, 246),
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

renderers.Inicio = function(inicio)
live.stats = card(inicio, "PLAYER STATS", "Cash -- | Speed -- | Food --")
live.incomeFill = addIncomeBar(live.stats)
live.tracker = card(inicio, "TRACKERS", "Food -- | Cash -- | Head -- | Training -- | Income -- | Session -- | Luck --")
card(inicio, "Alimenta tu cabeza",
    "Auto comida va solo a la etapa que alcance tu velocidad. Entrena en Entrenar.")
end

renderers.Comida = function(comida)
-- Etapa AUTOMATICA por tu velocidad: la mas alta que
-- alcance tu Speed real. Una sola tarjeta con todos los
-- nombres juntos, la tuya entre [ ], sin boton manual.
local autoZone, mySpeed = currentAutoZone()
local zoneCard = card(comida,
    "Etapa por tu velocidad: " .. autoZone
        .. " (Speed " .. fmtStat(mySpeed) .. ")",
    zoneNamesText(autoZone))
zoneCard.Size = UDim2.new(1, 0, 0, 92)
for _, child in ipairs(zoneCard:GetChildren()) do
    if child:IsA("TextLabel") and child.TextSize == 11 then
        child.Size = UDim2.new(1, -28, 0, 52)
        child.TextYAlignment = Enum.TextYAlignment.Top
    end
end
live.zoneCard = zoneCard
toggle(comida, "Auto comida",
    "Va solo a la etapa de tu velocidad, agarra el de mayor kg y vuelve a tu base.",
    "autoFood", function(on)
        if on then
            local zone, speed = currentAutoZone()
            setStatus("Auto comida: etapa " .. zone
                .. " (Speed " .. fmtStat(speed) .. ")")
        end
    end)
toggle(comida, "Marcar comida (ESP)", "Marca solo la cercana a tu kg, chiquita.", "foodEsp",
    function(on) if on then refreshEsp() else clearEsp() end end)
end

renderers.Entrenar = function(entrenar)
toggle(entrenar, "Auto entrenar",
    "Se para en la caminadora y camina solo. Apaga Auto comida primero.", "autoTrain")
end

renderers.Mejoras = function(mejoras)
toggle(mejoras, "Auto reclamar", "Reclama Cash/recompensas cercanas solo.", "autoClaim")
toggle(mejoras, "Auto mejorar (gasta Cash)",
    "Pulsa los botones Upgrade/Mejorar de la GUI del juego.", "autoUpgrade")
end

renderers.Jugador = function(jugador)
toggle(jugador, "Velocidad", tostring(state.speed) .. ". El juego puede regresarla.", "speedOn")
button(jugador, "Velocidad +25", "Ahora: " .. tostring(state.speed) .. " (max 500).", function()
    state.speed = math.min(state.speed + 25, 500)
    state.speedOn = true
    saveConfig({ uiX = main.Position.X.Offset, uiY = main.Position.Y.Offset })
    setStatus("Velocidad: " .. tostring(state.speed))
    showPage("Jugador")
end, "+25")
button(jugador, "Velocidad -25", "Ahora: " .. tostring(state.speed) .. " (min 16).", function()
    state.speed = math.max(state.speed - 25, 16)
    saveConfig({ uiX = main.Position.X.Offset, uiY = main.Position.Y.Offset })
    setStatus("Velocidad: " .. tostring(state.speed))
    showPage("Jugador")
end, "-25")
toggle(jugador, "Salto", "75.", "jumpOn")
toggle(jugador, "Anti-AFK", "Para que no te saque por estar quieto.", "antiAfk")
end

renderers.Sistema = function(sistema)
live.sys = card(sistema, "FPS / Ping / Server", "FPS -- | Ping -- | Server --")
toggle(sistema, "Notificaciones", "Avisos de DELTA X.", "notify")
end

if loadedConfig and type(loadedConfig.uiX) == "number" and type(loadedConfig.uiY) == "number" then
    main.Position = UDim2.new(0, loadedConfig.uiX, 0, loadedConfig.uiY)
end
if state.uiScale ~= 1 then
    main.Size = UDim2.new(0, math.floor(main.AbsoluteSize.X * state.uiScale),
        0, math.floor(main.AbsoluteSize.Y * state.uiScale))
end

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
        -- 8) Barra Income: se llena segun el income real.
        if live.incomeFill and live.incomeFill.Parent then
            local inc = st.income or 0
            local pct = inc > 0 and (inc / (inc + 1000)) or 0
            pct = math.max(0, math.min(pct, 1))
            tween(live.incomeFill, 0.35, { Size = UDim2.new(pct, 0, 1, 0) })
        end
        -- 9) Numeros de stats subiendo animados hasta el valor real.
        local from = {}
        for _, k in ipairs({ "cash", "speed", "food", "head", "slots", "income", "luck" }) do
            from[k] = shown[k]
            if from[k] == nil then from[k] = st[k] end
        end
        for step = 1, 7 do
            if gen ~= animGen or not gui.Parent then break end
            local t = step / 7
            local cur = { sessionMins = st.sessionMins }
            for _, k in ipairs({ "cash", "speed", "food", "head", "slots", "income", "luck" }) do
                if st[k] == nil or from[k] == nil then
                    cur[k] = st[k]
                else
                    cur[k] = from[k] + (st[k] - from[k]) * t
                end
                shown[k] = cur[k]
            end
            setSub(live.stats, "Cash " .. fmtStat(cur.cash) .. " | Speed " .. fmtStat(cur.speed)
                .. " | Food " .. fmtStat(cur.food) .. " kg | Head " .. fmtStat(cur.head)
                .. " kg | Slots " .. fmtStat(cur.slots) .. " | Income/min " .. fmtStat(cur.income))
            setSub(live.tracker, "Food " .. deltaText(cur, "food") .. " | Cash " .. deltaText(cur, "cash")
                .. " | Head " .. deltaText(cur, "head") .. " | Training " .. deltaText(cur, "speed")
                .. " | Income/min " .. fmtStat(cur.income)
                .. " | Session " .. string.format("%.1f min", cur.sessionMins)
                .. " | Luck " .. fmtStat(cur.luck))
            if step < 7 then task.wait(0.04) end
        end
        if live.zoneCard and live.zoneCard.Parent then
            local zone, speed = currentAutoZone()
            for _, child in ipairs(live.zoneCard:GetChildren()) do
                if child:IsA("TextLabel") and child.TextSize == 14 then
                    child.Text = "Etapa por tu velocidad: " .. zone
                        .. " (Speed " .. fmtStat(speed) .. ")"
                elseif child:IsA("TextLabel") and child.TextSize == 11 then
                    child.Text = zoneNamesText(zone)
                end
            end
        end
        setSub(live.sys, "FPS " .. tostring(fpsValue)
            .. " | Ping " .. (pingMs() and (tostring(pingMs()) .. " ms") or "--")
            .. " | Players " .. tostring(#Players:GetPlayers())
            .. " | PlaceId " .. tostring(game.PlaceId))
    end
end)
showPage("Inicio")
print("乂 DELTA X | FEED YOUR HEAD cargado (SIN KEY, sin probar).")
