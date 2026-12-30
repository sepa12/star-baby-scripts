-- STAR BABY | Come tiramisu / Eat Tiramisu!
-- Plantilla principal STAR BABY (la del hub: sidebar 19%, foto de fondo, tarjetas B/N). PlaceId 123977685808949 | GameId/universe 10782331009
-- SIN KEY. Sin probar en juego: la prueba de Brandon manda.
-- Solo y equipos: al hacer equipo el juego te manda a otro servidor
-- (reserved/sub-lugar); por eso la deteccion es por GameId, no solo
-- PlaceId, y todo se busca en vivo en el servidor donde estes
-- (tiramisu/caminadora mas cercanos a ti, sin posiciones fijas).
-- Mecanica real: comer el tiramisu gigante bocado a bocado (manos y
-- Manos/Cuchara/Pala/Taladro/Garra/Aspiradora; boton COMER del juego;
-- estomago en kg (ej. 1.60 kg / 4.50 kg, LLENO) -> caminadora
-- Paseo 750g/s desbloqueada (las demas bloqueadas) -> volver con hambre.
-- Mejoras de mordida/estomago/velocidad, clases, sabores, recompensa
-- diaria. Sin remotes inventados: prompts, herramientas, botones GUI
-- y objetos reales del mapa; lo que no se detecte sale como --.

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
    local r, c, h = hrp(), char(), hum()
    if not r or not c or not pos then return false end
    local target = pos + Vector3.new(0, yOff or 4, 0)
    -- PivotTo mueve todo el personaje (no solo el HRP): desde spawn
    -- o sentado en una caminadora el CFrame solo a veces rebota.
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
local function isOwnGui(inst)
    local cur = inst
    while cur and cur ~= playerGui do
        if cur.Name == "StarBabyTiramisu" then return true end
        cur = cur.Parent
    end
    return false
end
local function guiTexts()
    -- OJO: nunca leer nuestra propia ventana (eso daba Dinero $0 y
    -- Estomago 100% falsos, video de Brandon 2026-12-30).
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
local function hudScore(inst)
    -- El HUD real va abajo a la izquierda ($322, diamantes, estomago)
    local ok, pos = pcall(function() return inst.AbsolutePosition end)
    if not ok or not pos then return 0 end
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1000, 1000)
    local score = 0
    if pos.X < vp.X * 0.35 then score = score + 2 end
    if pos.Y > vp.Y * 0.55 then score = score + 2 end
    return score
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
                or string.find(n, "dinero", 1, true) then
                local ok, val = pcall(function() return v.Value end)
                if ok and type(val) == "number" then return val end
            end
        end
    end
    -- HUD abajo-izquierda: "$322" exacto (no precios de tienda)
    local best, bestScore = nil, -1
    for _, t in ipairs(guiTexts()) do
        local txt = string.gsub(t.text, "%s", "")
        if string.match(txt, "^%$[%d%.,]+[KkMmBbTtQq]?$") then
            local score = hudScore(t.inst)
            if score > bestScore then best, bestScore = parseMoney(txt), score end
        end
    end
    return best
end
local function diamondsValue()
    -- Numero suelto junto al diamante, abajo-izquierda (ej. 205)
    local best, bestScore = nil, -1
    for _, t in ipairs(guiTexts()) do
        local txt = string.gsub(t.text, "%s", "")
        if string.match(txt, "^%d+$") and hudScore(t.inst) >= 4 then
            local v = tonumber(txt)
            if v and (hudScore(t.inst) > bestScore or (hudScore(t.inst) == bestScore and (not best or v > best))) then best, bestScore = v, hudScore(t.inst) end
        end
    end
    return best
end
-- Estomago REAL del video: "0 g / 4.50 kg", "1.60 kg / 4.50 kg", "LLENO"
local function stomachInfo()
    -- OJO (video 2026-12-30): con la panza en 0 g salia un "LLENO"
    -- falso de otra GUI y el ciclo se quedaba esperando en spawn.
    -- El dato kg real del HUD manda SIEMPRE; "LLENO" solo cuenta si
    -- no hay dato kg y es el texto exacto abajo a la izquierda.
    local best, fullLabel = nil, false
    for _, t in ipairs(guiTexts()) do
        local txt = t.text
        local clean = string.gsub(low(txt), "[%s!¡]", "")
        if (clean == "lleno" or clean == "full") and hudScore(t.inst) >= 4 then
            fullLabel = true
        end
        local a, ua, b, ub = string.match(low(txt),
            "([%d%.,]+)%s*(kg|g)%s*/%s*([%d%.,]+)%s*(kg|g)")
        if a and b then
            local cur = tonumber((string.gsub(a, ",", ".")))
            local cap = tonumber((string.gsub(b, ",", ".")))
            if cur and cap and cap > 0 then
                if ua == "g" then cur = cur / 1000 end
                if ub == "g" then cap = cap / 1000 end
                local info = {cur = cur, cap = cap,
                    pct = math.clamp(cur / cap * 100, 0, 100),
                    full = cur >= cap * 0.99, text = txt,
                    score = hudScore(t.inst)}
                if not best or info.score > best.score then best = info end
            end
        end
    end
    if best then return best end
    if fullLabel then return {cur = nil, cap = nil, pct = 100, full = true, text = "LLENO"} end
    return nil
end
local function stomachPct()
    local info = stomachInfo()
    return info and info.pct or nil
end
local function stomachText()
    local info = stomachInfo()
    if not info then return "--" end
    if info.full and not info.cur then return "LLENO" end
    return string.format("%.2f kg / %.2f kg", info.cur, info.cap)
        .. (info.full and " LLENO" or "")
end
local TOOL_RANK = {vacuum = 5, aspiradora = 5, claw = 4, garra = 4, drill = 3, taladro = 3, shovel = 2, pala = 2, spoon = 1, cuchara = 1, manos = 0, hands = 0}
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
local lastEatSpot = nil
local EAT_WORDS = {"tiramisu", "tiramis", "cake", "pastel", "postre", "dessert",
    "edible", "comestible", "comida", "food", "classic", "clasico", "clásico",
    "flavor", "sabor", "chapter", "capitulo", "capítulo", "giant", "gigante",
    "bite", "mordida", "cream", "crema", "cocoa", "chocolate"}
local EAT_BAD = {"shop", "tienda", "icon", "sign", "letrero", "treadmill",
    "caminadora", "paseo", "stroll", "spawn", "upgrade", "mejora", "class",
    "clase", "daily", "diaria", "mission", "mision", "misión", "button", "boton", "botón"}
local function hasWord(text, words)
    local t = low(text)
    for _, w in ipairs(words) do if string.find(t, w, 1, true) then return true end end
    return false
end
local function isCharacterPart(inst)
    local cur = inst
    while cur and cur ~= Workspace do
        if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") then return true end
        cur = cur.Parent
    end
    return false
end
local function largestFlatPart(root)
    if not root then return nil end
    if root:IsA("BasePart") then return root end
    local best, bestArea = nil, -1
    for _, part in ipairs(root:GetDescendants()) do
        if part:IsA("BasePart") and not isPortal(part) and not isCharacterPart(part) then
            local area = part.Size.X * part.Size.Z
            if area > bestArea and part.Size.Y <= 30 and part.Transparency < 0.9 then
                best, bestArea = part, area
            end
        end
    end
    return best
end
local function eatResult(inst, how)
    local part = largestFlatPart(inst)
    local pos = part and part.Position or partPos(inst)
    if not pos then return nil end
    local r = hrp()
    local d = r and (pos - r.Position).Magnitude or 0
    local out = {inst = part or inst, pos = pos, dist = d,
        name = (inst and inst.Name or "tiramisu") .. " (" .. how .. ")"}
    lastEatSpot = out
    return out
end
local function findTiramisu()
    -- Foto Brandon 2026-12-30: panza 1.21 kg y salia "no detecto el
    -- tiramisu": la superficie no siempre es roja grande (color,
    -- tamano o streaming cambian solo/equipos). Por eso ya NO se
    -- depende de un solo filtro: prompt COMER -> textos del mapa ->
    -- nombres ES/EN -> superficie comestible -> cerca del spawn ->
    -- centro del mapa -> ultimo punto bueno. Nunca devuelve nil si
    -- hay mapa, para que el auto se mueva y toque COMER.
    local r = hrp()
    if not r then return lastEatSpot end

    -- 1) Prompt COMER/EAT en cualquier distancia: es el objeto real.
    local prompt = nearestPrompt({"eat", "bite", "comer", "morder", "dig",
        "scoop", "tiramisu", "tiramis"}, math.huge)
    if prompt and prompt.Parent then
        local model = prompt.Parent:FindFirstAncestorOfClass("Model")
        local out = eatResult(model or prompt.Parent, "prompt COMER")
        if out then return out end
    end

    -- 2) Textos del mapa (SurfaceGui/Billboard): tiramisu, clasico,
    -- capitulo 5, sabor... y su modelo, usando su parte plana mayor.
    local bestText, bestTextScore = nil, -1
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if (inst:IsA("TextLabel") or inst:IsA("TextButton")) and not isPortal(inst) then
            local txt = tostring(inst.Text or "")
            if hasWord(txt, EAT_WORDS) and not hasWord(txt, EAT_BAD) then
                local model = inst:FindFirstAncestorOfClass("Model")
                local part = largestFlatPart(model or inst.Parent)
                if part then
                    local area = part.Size.X * part.Size.Z
                    local d = (part.Position - r.Position).Magnitude
                    local score = math.min(area, 800) / (1 + d * 0.05)
                    if hasWord(txt, {"tiramisu", "tiramis"}) then score = score * 4 end
                    if score > bestTextScore then bestText, bestTextScore = model or part, score end
                end
            end
        end
    end
    if bestText then
        local out = eatResult(bestText, "texto del mapa")
        if out then return out end
    end

    -- 3) Nombres ES/EN amplios en modelos/partes (no solo tiramisu).
    local bestName, bestNameScore = nil, -1
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if (inst:IsA("Model") or inst:IsA("BasePart")) and not isPortal(inst)
            and not isCharacterPart(inst) and hasWord(inst.Name, EAT_WORDS)
            and not hasWord(inst.Name, EAT_BAD) then
            local part = largestFlatPart(inst)
            if part then
                local area = part.Size.X * part.Size.Z
                local d = (part.Position - r.Position).Magnitude
                local score = (10 + math.min(area, 800)) / (1 + d * 0.05)
                if hasWord(inst.Name, {"tiramisu", "tiramis"}) then score = score * 5 end
                if score > bestNameScore then bestName, bestNameScore = inst, score end
            end
        end
    end
    if bestName then
        local out = eatResult(bestName, "nombre ES/EN")
        if out then return out end
    end

    -- 4) Superficie comestible: plana y grande, colores de postre
    -- (rojo, rosa, cafe/chocolate, crema), sin exigir rojo puro ni
    -- area > 80. Penaliza suelo generico enorme y zonas conocidas.
    local spawns = {}
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("SpawnLocation") then table.insert(spawns, inst.Position) end
    end
    local bestSurf, bestSurfScore = nil, -1
    local bestNearSpawn, bestNearScore = nil, -1
    local centerSum, centerW = Vector3.new(0, 0, 0), 0
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("BasePart") and not isPortal(inst) and not isCharacterPart(inst)
            and inst.Transparency < 0.9 then
            local area = inst.Size.X * inst.Size.Z
            local c = inst.Color
            local d = (inst.Position - r.Position).Magnitude
            if area >= 40 and inst.Size.Y <= 8 then
                centerSum = centerSum + inst.Position * math.min(area, 400)
                centerW = centerW + math.min(area, 400)
            end
            local dessert = (c.R > 0.30 and c.R >= c.G and c.R >= c.B)
                or (c.R > 0.65 and c.G > 0.45 and c.B > 0.35) -- crema
                or (c.R > 0.45 and c.B > c.G) -- rosa
            if dessert and area >= 25 and inst.Size.Y <= 24
                and not hasWord(inst.Name, EAT_BAD) then
                local score = math.min(area, 800) / (1 + d * 0.03)
                if c.R > 0.55 and c.G < 0.40 then score = score * 2 end
                if area > 6000 then score = score * 0.25 end -- suelo
                if score > bestSurfScore then bestSurf, bestSurfScore = inst, score end
            end
            -- 5) Cerca del spawn: el tiramisu suele estar a la vista
            -- del spawn; parte plana grande a menos de 300 studs.
            if area >= 60 and inst.Size.Y <= 24 and not inst:IsA("SpawnLocation")
                and not hasWord(inst.Name, EAT_BAD) then
                for _, sp in ipairs(spawns) do
                    local ds = (inst.Position - sp).Magnitude
                    if ds > 8 and ds < 300 then
                        local score = math.min(area, 800) / (1 + ds * 0.05)
                        if dessert then score = score * 2 end
                        if score > bestNearScore then
                            bestNearSpawn, bestNearScore = inst, score
                        end
                    end
                end
            end
        end
    end
    if bestSurf then
        local out = eatResult(bestSurf, "superficie comestible")
        if out then return out end
    end
    if bestNearSpawn then
        local out = eatResult(bestNearSpawn, "cerca del spawn")
        if out then return out end
    end

    -- 6) Ultimo punto bueno de esta sesion (ya comiste ahi).
    if lastEatSpot and lastEatSpot.pos then return lastEatSpot end

    -- 7) Fallback centro del mapa: ahi va y toca COMER; si el boton
    -- COMER esta visible donde estas, quedarse tambien come.
    if centerW > 0 then
        local center = centerSum / centerW
        local out = {inst = nil, pos = center,
            dist = (center - r.Position).Magnitude, name = "centro del mapa"}
        lastEatSpot = out
        return out
    end
    return {inst = nil, pos = r.Position, dist = 0, name = "donde estas"}
end
local TREAD_NAMES = {paseo = 750, stroll = 750}
local function findTreadmill()
    -- Carteles reales: "Paseo 750g/s" desbloqueada, las demas bloqueadas.
    -- Se lee el texto del mapa; se evita la que diga bloqueada/locked
    -- o traiga precio, y entre desbloqueadas se usa la de mayor g/s.
    local r = hrp(); if not r then return nil end
    local byModel = {}
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("TextLabel") or inst:IsA("TextButton") then
            local txt = tostring(inst.Text or "")
            local lt = low(txt)
            local rate = tonumber(string.match(lt, "(%d+)%s*g%s*/%s*s"))
            local model = inst:FindFirstAncestorOfClass("Model")
            if model and (rate or string.find(lt, "paseo", 1, true)
                or string.find(lt, "caminadora", 1, true) or string.find(lt, "treadmill", 1, true)) then
                local e = byModel[model] or {model = model, rate = 0, locked = false, texts = ""}
                if rate then e.rate = math.max(e.rate, rate) end
                if string.find(lt, "bloquead", 1, true) or string.find(lt, "locked", 1, true)
                    or string.find(lt, "desbloquear", 1, true) or string.match(txt, "%$%s*%d") then
                    e.locked = true
                end
                e.texts = e.texts .. " " .. lt
                byModel[model] = e
            end
        end
    end
    local best, bestRate, bestD = nil, -1, math.huge
    for _, e in pairs(byModel) do
        if not e.locked then
            -- Pararse en la banda (parte plana grande del modelo),
            -- no en el pivote/letrero del modelo.
            local p, belt = nil, nil
            for _, part in ipairs(e.model:GetDescendants()) do
                if part:IsA("BasePart") and part.Size.Y <= 3
                    and part.Size.X * part.Size.Z >= 12 then
                    if not belt or part.Size.X * part.Size.Z > belt.Size.X * belt.Size.Z then
                        belt = part
                    end
                end
            end
            if belt then p = belt.Position + Vector3.new(0, belt.Size.Y / 2, 0)
            else p = partPos(e.model) end
            if p then
                local d = (p - r.Position).Magnitude
                local rate = e.rate
                if rate == 0 and string.find(e.texts, "paseo", 1, true) then rate = 750 end
                if rate > bestRate or (rate == bestRate and d < bestD) then
                    best, bestRate, bestD = {inst = e.model, pos = p, dist = d,
                        name = "Paseo " .. tostring(rate) .. "g/s"}, rate, d
                end
            end
        end
    end
    if best then return best end
    -- Respaldo por nombre, nunca una bloqueada conocida por nombre
    return scanNearest({"paseo", "treadmill", "caminadora"}, {"locked", "bloquead"})
end
local function findEatButton()
    -- Boton COMER del juego (circulo con mano, abajo a la derecha)
    for _, t in ipairs(guiTexts()) do
        local txt = string.gsub(low(t.text), "%s", "")
        if txt == "comer" or txt == "eat" then
            local cur = t.inst
            while cur and cur ~= playerGui do
                if cur:IsA("GuiButton") then return cur end
                cur = cur.Parent
            end
            if t.inst:IsA("GuiButton") then return t.inst end
        end
    end
    for _, inst in ipairs(playerGui:GetDescendants()) do
        if inst:IsA("GuiButton") and not isOwnGui(inst) then
            local n = low(inst.Name)
            if n == "comer" or n == "eat" or string.find(n, "eatbutton", 1, true) then
                return inst
            end
        end
    end
    return nil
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
local function eatOnce()
    equipBest()
    -- Primero el boton COMER real del juego
    if pressButton(findEatButton()) then return true end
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
    local inst = t.inst
    if inst and inst:IsA("BasePart") then
        -- Pararse ENCIMA del tiramisu rojo, cerca del borde donde estas
        local halfX = math.max(0, inst.Size.X / 2 - 4)
        local halfZ = math.max(0, inst.Size.Z / 2 - 4)
        local topY = t.pos.Y + inst.Size.Y / 2
        local onTop = math.abs(r.Position.X - t.pos.X) <= halfX
            and math.abs(r.Position.Z - t.pos.Z) <= halfZ
            and r.Position.Y >= topY - 2 and r.Position.Y <= topY + 8
        if not onTop then
            -- Al centro del tiramisu, sin importar donde estes
            -- (spawn incluido): ahi el boton COMER si responde.
            return goTo(Vector3.new(t.pos.X, topY, t.pos.Z), 3)
        end
    elseif not inst then
        -- Fallback centro del mapa: ir ahi (salvo que ya estes cerca
        -- y el COMER responda donde estas, ej. panza ya con kg).
        if t.dist > 25 then return goTo(t.pos, 4) end
        return true
    elseif t.dist > 10 then
        local dir = (r.Position - t.pos)
        dir = Vector3.new(dir.X, 0, dir.Z)
        if dir.Magnitude < 1 then dir = Vector3.new(0, 0, 1) end
        local spot = t.pos + dir.Unit * 10
        goTo(Vector3.new(spot.X, r.Position.Y, spot.Z), 2)
    end
    return true
end
local onTreadmill = false
local function goTreadmill()
    local t = findTreadmill()
    if not t then return false end
    -- Una sola colocacion: repetir teleport/salto te baja
    -- ("Saltar para detenerse" en el video)
    local r = hrp()
    local flat = r and (Vector3.new(r.Position.X, t.pos.Y, r.Position.Z) - t.pos).Magnitude or 999
    if not onTreadmill or flat > 7 then
        if not goTo(t.pos, 3) then onTreadmill = false return false end
        onTreadmill = true
        task.wait(0.4)
    end
    return true
end
local autoGen = 0
local function autoEatLoop(gen)
    gen = gen or autoGen
    onTreadmill = false
    local started, lastCur, lastProgress = os.clock(), nil, os.clock()
    while alive() and gen == autoGen and (state.autoEat or state.autoCycle) do
        local info = stomachInfo()
        if state.autoCycle and info and info.full then break end
        if info and info.cur then
            if lastCur == nil or info.cur > lastCur + 0.001 then
                lastCur, lastProgress = info.cur, os.clock()
            end
        end
        -- Al prender va DIRECTO al tiramisu y toca COMER, estes
        -- donde estes (spawn incluido), sin esperar nada.
        if goEatSpot() then
            eatOnce()
            setStatus("Auto comer COMER: estomago " .. stomachText())
        else
            setStatus("Auto comer: buscando tiramisu, tocando COMER")
        end
        if os.clock() - lastProgress > 15 then
            -- Sin avance: recolocarse al centro y reintentar COMER
            onTreadmill = false
            local t = findTiramisu()
            if t then goTo(t.pos, 5) end
            eatOnce()
            lastProgress = os.clock()
        end
        if state.autoCycle and os.clock() - started > 180 then break end
        task.wait(0.35)
    end
end
local function autoTreadLoop(gen)
    gen = gen or autoGen
    local started = os.clock()
    while alive() and gen == autoGen and (state.autoTread or state.autoCycle) do
        local info = stomachInfo()
        if state.autoCycle and info and not info.full
            and ((info.cur or 99) <= 0.01 or (info.pct or 99) <= 2) then break end
        if goTreadmill() then
            setStatus("Auto caminadora Paseo: estomago " .. stomachText())
        else
            setStatus("Auto caminadora: no detecto caminadoras en este servidor")
        end
        -- Nunca quedarse trabado: si el dato no baja, re-evaluar
        if state.autoCycle and os.clock() - started > 120 then
            onTreadmill = false
            break
        end
        task.wait(0.8)
    end
end
local function autoCycleLoop(gen)
    gen = gen or autoGen
    while alive() and gen == autoGen and state.autoCycle do
        local info = stomachInfo()
        if info and info.full then
            setStatus("Auto ciclo: LLENO, a Paseo 750g/s")
            autoTreadLoop(gen)
        else
            -- Sin dato o con hambre: a comer primero, siempre
            setStatus("Auto ciclo: al tiramisu, tocando COMER")
            autoEatLoop(gen)
        end
        task.wait(0.4)
    end
end
local function clickGuiButton(btn)
    return pressButton(btn)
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
    local cash, diamonds = cashValue(), diamondsValue()
    local tool = equippedTool()
    return "Dinero: " .. (cash and ("$" .. math.floor(cash)) or "--")
        .. " | Diamantes: " .. (diamonds and tostring(diamonds) or "--")
        .. "\nEstomago: " .. stomachText()
        .. " | Herramienta: " .. (tool and tool.Name or "Manos")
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
    autoGen = autoGen + 1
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
        autoGen = autoGen + 1
        if on then autoCycleLoop(autoGen) end
    end)
pageToggle(pages.Auto, "Auto comer",
    "Busca el tiramisu (prompt/nombre/superficie) y toca COMER solo.", "autoEat", function(on)
        autoGen = autoGen + 1
        if on then autoEatLoop(autoGen) end
    end)
pageToggle(pages.Auto, "Auto caminadora",
    "Usa Paseo 750g/s desbloqueada; evita las bloqueadas.", "autoTread", function(on)
        autoGen = autoGen + 1
        if on then autoTreadLoop(autoGen) end
    end)
pageToggle(pages.Auto, "Auto mejor herramienta",
    "Equipa Aspiradora, Garra, Taladro, Pala o Cuchara; si no, Manos.", "autoTool", function(on)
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
action(pages.Teleports, "Ir al tiramisu", "Te pone en el tiramisu detectado.", "IR", function()
    if goEatSpot() then return "En el tiramisu" end
    return "No detecto el tiramisu"
end)
action(pages.Teleports, "Ir a caminadoras", "Te pone en Paseo 750g/s desbloqueada.", "IR", function()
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
