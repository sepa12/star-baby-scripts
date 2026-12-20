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
-- automatica y los autos de Admin. Queda manual, salvo
-- Mejoras (orden Brandon 2026-12-19 9:23 PM: equipar/mejorar
-- automatico, no pulsar cada vez; 9:26 PM: tambien Bonus x2
-- y Rebirth): toggles ON/OFF que arrancan en ON, auto-equipar
-- lo mejor, auto-mejorar cancha/corral cuando alcance el
-- Cash, auto Bonus x2 y auto Rebirth cuando el juego deje.
-- Inicio restaurado (correccion Brandon 2026-12-19 9:30 PM):
-- foto del juego, stats y admin/evento. Solo se quitaron las
-- tarjetas Apagar todo, Regresar a la base y Diagnostico.
-- lista de huevos con ROBAR (una vez: va, gana la pelea con
-- BattleTap fuerte, agarra el animal y se para; Brandon lo
-- lleva a su base el mismo),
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
-- Huevos: lista SOLO de los huevos que Brandon SI puede robar
-- con su Speed y Huss actuales (orden 2026-12-19: 'que detecte
-- los animals que puede, que no muestre todos'); los que ocupan
-- mas Speed/Huss del que tiene se esconden, con el requisito
-- real que exponga el huevo/zona y sin numeros inventados. Si
-- el juego no expone el requisito de un huevo, se muestra con
-- 'requisito no se ve' (no se puede probar que no le alcance).
-- Correccion Brandon 2026-12-19 noche: cada huevo con precio/
-- valor y foto, ROBAR rapido (sin espera fija de 17s: escucha
-- BattleEnd y revisa si el huevo ya se gano), Huss Huss solo
-- durante el robo (BattleTap cada frame + Train/Bounce + X2),
-- entrega en la base verificada con el remote Delivered y
-- reintentos, y fuera los botones de bot que quedaban (selector
-- de zona, ir a un huevo, ESP y toggles ON/OFF).
-- Correccion Brandon 2026-12-19 video: la lista salia "1x Luck"
-- con foto arcoiris (textura atlas) y sin precio, y ROBAR
-- teleportaba pero la pelea no empezaba. Ahora: nombre/rareza/
-- Huss del BillboardGui real del huevo (ej. Ancient Egg/Common/
-- 81 Huss), foto del animal si el modelo expone imagen de
-- mascota y si no ViewportFrame del modelo real (nunca textura
-- atlas), y ROBAR se para junto al ProximityPrompt real, lo
-- mantiene presionado (InputHoldBegin/HoldDuration/InputHoldEnd)
-- y reintenta hasta que BattleStart confirme la pelea.
-- Correccion Brandon 2026-12-19 noche: ya agarrado el animal
-- (foto RUN!/Guard is coming, animal cargado) NO se iba a la
-- base o tardaba: el regreso era en pasos de 18 studs con
-- espera de 0.12s por paso + escaneo de la base al final +
-- 4 intentos de entrega de 2s. Ahora la base se busca ANTES
-- de robar, el hold del Take se suelta en cuanto ya lo trae
-- cargando y al agarrarlo teleporta DIRECTO a la base en el
-- mismo momento, sin pasos lentos.
-- Correccion Brandon 2026-12-19 video noche: loop agarrar/
-- soltar, el Take reaparecia y el personaje se caia. Causa:
-- tras el hold se disparaba fireproximityprompt de inmediato
-- si isCarrying aun no detectaba (el animal va soldado, no es
-- Tool ni hijo del personaje) y eso SOLTABA el animal; y el
-- pin por Heartbeat dejaba el personaje en el aire (prompt
-- +1.5) y al soltarlo se caia. Ahora: UN solo disparo de
-- Take por intento con espera de gracia sin re-disparar,
-- cargando se detecta por boton DROP visible / animal soldado
-- al personaje / CarryBeat reciente (no fijo) / Take que
-- desaparece tras el disparo, altura del personaje sin
-- cambiar (nada de flotar), y al agarrarlo se suelta el pin
-- y teleporta a la base de una, sin volver a tocar el Take.
-- Correccion Brandon 2026-12-19 9:07 PM: 'ya voy hacer yo
-- lo de llevarlo a la base'. ROBAR ahora SOLO va al huevo,
-- gana la pelea, espera y agarra el animal con el Take, y
-- AHI SE PARA: sin caminar rapido, sin teleport a la base,
-- sin entrega automatica. Brandon lo lleva el mismo.
-- Admin/Eventos separados (orden Brandon 2026-12-19 9:34 PM:
-- 'en admin pon cosas que ayuden para los admin y pon otro
-- de eventos, ahi pones cosas que ayuden a los eventos'):
-- Admin = estado en vivo con el texto real de la GUI del
-- admin (timer/instrucciones si el juego los muestra), aviso
-- cuando empieza, Pedir balon (Hot Ball), marcar huevos, ir
-- al huevo mas cercano (Capture The Egg) y anti-AFK. Eventos
-- = estado en vivo + cuantos objetos hay, ir al candy/regalo
-- mas cercano, marcar objetos (toggle), reclamar todo,
-- auto-reclamar (toggle, arranca OFF) y codigo HUSS. Todo con
-- GUIs/remotes/objetos reales ya verificados arriba, nada
-- inventado: si no hay admin/evento u objetos, lo dice.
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
    eggEsp = false,
    adminAlert = true,
    autoClaim = false,
    autoSleigh = false,
    speedOn = false,
    jumpOn = false,
    autoEquip = true,
    autoUpgrade = true,
    autoBonus = true,
    autoRebirth = true,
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
                        desc:InputHoldBegin()
                        task.wait(math.min(
                            math.max(desc.HoldDuration, 0.2), 3) + 0.15)
                        desc:InputHoldEnd()
                    end)
                end
            end
        end
    end
    return count
end

-- Prompts de entrega cerca del jugador al llegar a la base/corral.
-- Solo busca en Map (Lobby/SafeStrip), no en todo el Workspace.
local function triggerBasePrompts(radius, shouldStop)
    local _, _, root = characterParts()
    local map = Workspace:FindFirstChild("Map")
    if not root or not map then return 0 end
    -- Solo los prompts mas cercanos (max 3): antes mantenia
    -- TODOS los de la zona uno por uno y eso tardaba segundos.
    local near = {}
    for _, desc in ipairs(map:GetDescendants()) do
        if desc:IsA("ProximityPrompt") and desc.Enabled then
            local parent = desc.Parent
            local pos = nil
            if parent and parent:IsA("BasePart") then
                pos = parent.Position
            elseif parent and parent:IsA("Attachment") then
                pos = parent.WorldPosition
            end
            if pos then
                local d = (pos - root.Position).Magnitude
                if d <= radius then
                    near[#near + 1] = { prompt = desc, dist = d }
                end
            end
        end
    end
    table.sort(near, function(a, b) return a.dist < b.dist end)
    local count = 0
    for i = 1, math.min(#near, 3) do
        if shouldStop and shouldStop() then break end
        local desc = near[i].prompt
        count = count + 1
        pcall(function()
            desc:InputHoldBegin()
            local t0 = os.clock()
            local need = math.min(
                math.max(desc.HoldDuration, 0.2), 3) + 0.05
            while os.clock() - t0 < need do
                if shouldStop and shouldStop() then break end
                task.wait()
            end
            desc:InputHoldEnd()
        end)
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
    local billboardHuss = nil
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
                local v = (tonumber(num) or 0) * (mult[suffix] or 1)
                -- El letrero real manda (ej. "12.3K Huss"): los
                -- atributos Power/Appeal escondian casi todos los
                -- huevos aunque el letrero si le alcanzaba.
                billboardHuss = math.max(billboardHuss or 0, v)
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
    if billboardHuss then hussReq = billboardHuss end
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

-- Datos reales del letrero (BillboardGui) del huevo. En el video
-- de Brandon el letrero dice "Ancient Egg / Common / 81 Huss",
-- pero la lista agarraba "1x Luck" (otro label del modelo).
local RARITIES = {
    common = true, uncommon = true, rare = true, epic = true,
    legendary = true, mythic = true, secret = true, divine = true,
    celestial = true, godly = true, exotic = true, limited = true,
    ["ultra rare"] = true, ["super rare"] = true,
}
local function cleanLabelText(text)
    text = tostring(text or ""):gsub("<[^>]+>", "")
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    return text
end
local function eggBillboardInfo(model)
    local info = { name = nil, rarity = nil, valueText = nil }
    local fallback = nil
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
            local text = cleanLabelText(desc.Text)
            local low = text:lower()
            if text ~= "" then
                if RARITIES[low] then
                    info.rarity = text
                elseif low:find("luck") or low:find("huss")
                    or low:find("speed") or low:find("recommended") then
                    -- requisito/bonus, no es el nombre
                elseif text:find("%$") or low:find("/s")
                    or low:find("per sec") or low:find("/sec") then
                    info.valueText = info.valueText or text
                elseif low:find("egg") then
                    if not info.name or #text < #info.name then
                        info.name = text
                    end
                elseif text:match("[%a]") and not text:match("^%d") then
                    if not fallback or #text > #fallback then
                        fallback = text
                    end
                end
            end
        end
    end
    if not info.name then
        local modelName = tostring(model.Name)
        if modelName:lower():find("egg")
            and not modelName:lower():find("luck") then
            info.name = modelName
        else
            info.name = fallback or "Huevo"
        end
    end
    return info
end
local function eggDisplayName(model)
    return eggBillboardInfo(model).name
end

-- Precio/valor real que el huevo exponga (atributos/valores/
-- letreros tipo "$1.2K", "50/s"). Si no expone nada, nil y la
-- tarjeta muestra la rareza del letrero, sin inventar precio.
local function eggValue(model)
    local best = nil
    local mult = { K = 1e3, M = 1e6, B = 1e9, T = 1e12 }
    local function consider(key, value)
        local k = tostring(key):lower()
        if not (k:find("price") or k:find("value") or k:find("cash")
            or k:find("income") or k:find("earn") or k:find("money")
            or k:find("worth") or k:find("sell")) then
            return
        end
        if type(value) == "number" and value > 0 then
            best = math.max(best or 0, value)
        elseif type(value) == "string" then
            local num, suffix = value:match("([%d%.]+)([KMBT]?)")
            if num then
                best = math.max(best or 0,
                    (tonumber(num) or 0) * (mult[suffix] or 1))
            end
        end
    end
    local ok, attrs = pcall(function() return model:GetAttributes() end)
    if ok and attrs then
        for k, v in pairs(attrs) do consider(k, v) end
    end
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("NumberValue") or desc:IsA("IntValue")
            or desc:IsA("StringValue") then
            consider(desc.Name, desc.Value)
        elseif desc:IsA("TextLabel") then
            local num, suffix = desc.Text:match(
                "%$%s*([%d%.]+)([KMBT]?)")
            if not num then
                num, suffix = desc.Text:match(
                    "([%d%.]+)([KMBT]?)%s*/%s*s")
            end
            if num then
                consider("cash", (tonumber(num) or 0) * (mult[suffix] or 1))
            end
        end
    end
    return best
end

-- Foto del animal que va a salir: SOLO imagen de mascota que el
-- modelo exponga (ImageLabel nombrado pet/animal/icon/thumb).
-- Nunca Texture/MeshPart: eso era la textura atlas arcoiris del
-- video. Si no hay imagen, la tarjeta usa ViewportFrame del
-- modelo real del huevo (con el animal que traiga adentro).
local function eggImage(model)
    for _, desc in ipairs(model:GetDescendants()) do
        if (desc:IsA("ImageLabel") or desc:IsA("ImageButton"))
            and desc.Image ~= "" then
            local n = desc.Name:lower()
            local parentName = desc.Parent
                and desc.Parent.Name:lower() or ""
            if n:find("pet") or n:find("animal") or n:find("icon")
                or n:find("thumb") or n:find("image")
                or parentName:find("pet") or parentName:find("animal") then
                return desc.Image
            end
        end
    end
    return nil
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

-- Base/corral propio: SafeStrip del Lobby, o un objeto del mapa
-- marcado como del jugador (Owner/UserId) tipo Base/Pen/Plot.
local function ownBaseCFrame(fallback)
    local cf = safeStripCFrame(nil)
    if cf then return cf end
    local map = Workspace:FindFirstChild("Map")
    local roots = {}
    if map then roots[#roots + 1] = map end
    roots[#roots + 1] = Workspace
    for _, rootObj in ipairs(roots) do
        for _, desc in ipairs(rootObj:GetDescendants()) do
            local name = desc.Name:lower()
            if name:find("base") or name:find("pen")
                or name:find("plot") or name:find("corral") then
                local owner = nil
                pcall(function()
                    owner = desc:GetAttribute("Owner")
                        or desc:GetAttribute("UserId")
                        or desc:GetAttribute("Player")
                end)
                if owner == LocalPlayer.Name
                    or owner == LocalPlayer.UserId then
                    local bcf = objectCFrame(desc)
                    if bcf then return bcf * CFrame.new(0, 4, 0) end
                end
            end
        end
    end
    return fallback
end

-- Huss Huss solo: BattleTap fuerte + Train/Bounce + bonus X2.
-- Se llama cada frame durante el robo (antes cada 0.05s y sin
-- Train/Bounce, por eso Brandon no veia el huss huss).
local function hussHussOnce()
    fireBattleTapStrong()
    callRemote("Train")
    callRemote("Bounce")
end

-- Prompts reales del huevo, con su posicion en el mundo.
local function promptWorldPosition(prompt)
    local parent = prompt.Parent
    if parent and parent:IsA("BasePart") then
        return parent.Position
    elseif parent and parent:IsA("Attachment") then
        return parent.WorldPosition
    elseif parent and parent:IsA("Model") then
        local cf = objectCFrame(parent)
        if cf then return cf.Position end
    end
    return nil
end
local function eggPrompts(model)
    local out = {}
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("ProximityPrompt") and desc.Enabled then
            out[#out + 1] = desc
        end
    end
    return out
end
-- Despues de ganar, el ANIMAL es otro modelo aparte del huevo
-- (foto de Brandon: "[5.7KKG] Rhino / Take", "Pick me up!").
-- El prompt que hay que mantener es ese "Take" del animal,
-- no el prompt del huevo. Se busca en todo Workspace el
-- prompt Take/Pick mas cercano al jugador/huevo.
local function findTakePrompt(nearPos)
    local best, bestDist = nil, 30
    for _, desc in ipairs(Workspace:GetDescendants()) do
        if desc:IsA("ProximityPrompt") and desc.Enabled then
            local txt = (tostring(desc.ActionText or "") .. " "
                .. tostring(desc.ObjectText or "") .. " "
                .. desc.Name):lower()
            if txt:find("take") or txt:find("pick") then
                local pos = promptWorldPosition(desc)
                if pos and nearPos then
                    local d = (pos - nearPos).Magnitude
                    if d < bestDist then
                        best, bestDist = desc, d
                    end
                end
            end
        end
    end
    return best
end
-- Mantener presionado el prompt como un dedo en el celular:
-- InputHoldBegin, esperar HoldDuration completo, InputHoldEnd.
-- fireproximityprompt solo, sin hold, no empezaba la pelea.
local function holdPrompt(prompt, shouldStop)
    pcall(function()
        prompt:InputHoldBegin()
        local t0 = os.clock()
        local need = math.min(
            math.max(prompt.HoldDuration, 0.2), 3) + 0.05
        while os.clock() - t0 < need do
            -- Si ya lo trae cargando, soltar de una: no esperar
            -- el resto del hold con el guardia encima.
            if shouldStop and shouldStop() then break end
            task.wait()
        end
        prompt:InputHoldEnd()
    end)
end

-- ROBAR un huevo especifico de la lista (boton ROBAR por huevo):
-- se para junto al prompt real, lo mantiene presionado y
-- reintenta hasta que BattleStart confirme, gana la pelea con
-- BattleTap, espera y agarra el animal con el Take, y AHI SE
-- PARA. Brandon lo lleva a su base el mismo (2026-12-19).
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
        local conns = {}
        local holdConn = nil
        -- Soltar al personaje DE UNA: el pin por Heartbeat lo
        -- dejaba congelado tras agarrar el animal y no podia
        -- correr (se lo robaron, video 2026-12-19). Se llama al
        -- disparar el Take, al agarrarlo y en la limpieza.
        local function releaseCharacter()
            if holdConn then
                pcall(function() holdConn:Disconnect() end)
                holdConn = nil
            end
            local char, hum, root = characterParts()
            if char then
                for _, d in ipairs(char:GetDescendants()) do
                    if d:IsA("BasePart") and d.Anchored then
                        d.Anchored = false
                    end
                end
            end
            if root then root.Anchored = false end
            if hum then
                hum.PlatformStand = false
                hum.Sit = false
                hum.AutoRotate = true
                if state.speedOn then
                    hum.WalkSpeed = state.speed
                elseif hum.WalkSpeed < 16 then
                    hum.WalkSpeed = 16
                end
                if state.jumpOn then
                    hum.UseJumpPower = true
                    hum.JumpPower = state.jump
                elseif hum.JumpPower < 50 then
                    hum.JumpPower = 50
                end
                pcall(function()
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end)
            end
        end
        local ok, err = pcall(function()
            local _, _, root = characterParts()
            local cf = objectCFrame(model)
            if not root or not cf then
                setCycleStatus("No pude ir por ese huevo")
                return
            end
            local eggName = eggDisplayName(model)
            local prompts = eggPrompts(model)
            local promptPos = prompts[1]
                and promptWorldPosition(prompts[1]) or cf.Position
            -- Pararse a 2 studs del prompt (dentro de su distancia
            -- de activacion), mirando al huevo. Antes era el pivot
            -- del modelo +4 y el prompt quedaba fuera de rango.
            local away = promptPos - cf.Position
            away = Vector3.new(away.X, 0, away.Z)
            if away.Magnitude < 0.5 then away = Vector3.new(0, 0, 1) end
            -- Misma altura a la que ya estaba parado: prompt+1.5
            -- lo dejaba flotando y al soltar el pin se caia.
            local standY = root.Position.Y
            local destPos = promptPos + away.Unit * 2
                + Vector3.new(0, standY - promptPos.Y, 0)
            local dest = CFrame.lookAt(destPos,
                Vector3.new(cf.Position.X, destPos.Y, cf.Position.Z))
            local battleStarted, battleEnded = false, false
            local function listen(name, fn)
                local r = remote(name)
                if r and r:IsA("RemoteEvent") then
                    conns[#conns + 1] = r.OnClientEvent:Connect(fn)
                end
            end
            listen("BattleStart", function() battleStarted = true end)
            listen("BattleEnd", function() battleEnded = true end)
            setCycleStatus("Robando " .. eggName
                .. " (Zone" .. zoneN .. ")...")
            teleport(dest)
            local hold = RunService.Heartbeat:Connect(function()
                local _, _, r = characterParts()
                if r then
                    r.CFrame = dest
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.AssemblyAngularVelocity = Vector3.zero
                end
            end)
            conns[#conns + 1] = hold
            holdConn = hold
            task.wait(0.35)
            -- Empezar la pelea: mantener el prompt y reintentar
            -- hasta que BattleStart confirme (max ~10s).
            local startWait = os.clock()
            while not battleStarted and model.Parent
                and os.clock() - startWait < 10 do
                for _, prompt in ipairs(eggPrompts(model)) do
                    holdPrompt(prompt)
                    if battleStarted then break end
                end
                local t = os.clock()
                while not battleStarted
                    and os.clock() - t < 1.2 do
                    task.wait(0.05)
                end
                if not battleStarted
                    and type(fireproximityprompt) == "function" then
                    for _, prompt in ipairs(eggPrompts(model)) do
                        pcall(fireproximityprompt, prompt)
                    end
                    local t2 = os.clock()
                    while not battleStarted
                        and os.clock() - t2 < 1.2 do
                        task.wait(0.05)
                    end
                end
            end
            if not battleStarted and model.Parent then
                releaseCharacter()
                setCycleStatus("No empezo la pelea de " .. eggName
                    .. ", toca ROBAR otra vez")
                return
            end
            setCycleStatus("Huss Huss! Ganando " .. eggName .. "...")
            if trainBonusOnce then trainBonusOnce() end
            -- Foto de herramientas antes de agarrarlo, para saber
            -- si el animal/huevo ya quedo en las manos/mochila.
            local toolsBefore = {}
            local function snapshotTools()
                local char = LocalPlayer.Character
                local pack = LocalPlayer:FindFirstChild("Backpack")
                for _, rootObj in ipairs({ char, pack }) do
                    if rootObj then
                        for _, child in ipairs(rootObj:GetChildren()) do
                            if child:IsA("Tool") then
                                toolsBefore[child] = true
                            end
                        end
                    end
                end
            end
            snapshotTools()
            local carryBeatAt = -10
            listen("CarryBeat", function()
                carryBeatAt = os.clock()
            end)
            local takeAnimal = nil
            local takeFired = false
            local grabbedOverride = false
            local function dropButtonVisible()
                local gui = playerGui:FindFirstChild("Drop")
                if not gui then return false end
                for _, d in ipairs(gui:GetDescendants()) do
                    if d:IsA("GuiObject") and d.Visible then
                        local t = ""
                        pcall(function() t = tostring(d.Text or "") end)
                        if t:upper():find("DROP") then return true end
                    end
                end
                return false
            end
            local dropBefore = dropButtonVisible()
            local function isCarrying()
                -- SOLO despues de disparar el Take: CarryBeat y
                -- otros beats suenan DURANTE la pelea, y eso hacia
                -- creer que ya cargaba al ganar (HUSSED!) y lo
                -- mandaba a la safezone sin el animal.
                if grabbedOverride then return true end
                if not takeFired then return false end
                local char = LocalPlayer.Character
                if char and model.Parent
                    and model:IsDescendantOf(char) then
                    return true
                end
                if not dropBefore and dropButtonVisible() then
                    return true
                end
                -- Animal soldado al personaje (va encima, foto
                -- RUN!/DROP): no es Tool ni hijo del personaje,
                -- por eso antes no se detectaba y el segundo
                -- disparo del Take lo soltaba.
                if takeAnimal and takeAnimal.Parent and char then
                    for _, d in ipairs(takeAnimal:GetDescendants()) do
                        if d:IsA("WeldConstraint") or d:IsA("Weld")
                            or d:IsA("Motor6D") then
                            local a, b = d.Part0, d.Part1
                            if (a and a:IsDescendantOf(char))
                                or (b and b:IsDescendantOf(char)) then
                                return true
                            end
                        end
                    end
                end
                local pack = LocalPlayer:FindFirstChild("Backpack")
                for _, rootObj in ipairs({ char, pack }) do
                    if rootObj then
                        for _, child in ipairs(rootObj:GetChildren()) do
                            if child:IsA("Tool")
                                and not toolsBefore[child] then
                                return true
                            end
                        end
                    end
                end
                return false
            end
            local start = os.clock()
            while os.clock() - start < 25 do
                fireBattleTapStrong()
                if battleEnded then break end
                task.wait()
            end
            -- ESPERAR Y AGARRAR el animal/huevo: NO irse a la
            -- base hasta agarrarlo. Se queda junto a el,
            -- mantiene el prompt, reclama la batalla y revisa
            -- si ya lo trae cargando (hasta 30s).
            setCycleStatus("Esperando agarrar " .. eggName .. "...")
            local grabStart = os.clock()
            local lastClaim = 0
            local attempt = 0
            while not isCarrying()
                and os.clock() - grabStart < 30 do
                attempt = attempt + 1
                local _, _, rootG = characterParts()
                local nearPos = rootG and rootG.Position
                    or dest.Position
                local takePrompt = findTakePrompt(nearPos)
                if takePrompt then
                    takeAnimal = takePrompt:FindFirstAncestorOfClass("Model")
                    local pPos = promptWorldPosition(takePrompt)
                    if pPos and rootG then
                        local away2 = nearPos - pPos
                        away2 = Vector3.new(away2.X, 0, away2.Z)
                        if away2.Magnitude < 0.5 then
                            away2 = Vector3.new(0, 0, 1)
                        end
                        local dp = pPos + away2.Unit * 2
                        dp = Vector3.new(dp.X, rootG.Position.Y, dp.Z)
                        dest = CFrame.lookAt(dp, Vector3.new(
                            pPos.X, dp.Y, pPos.Z))
                        teleport(dest)
                        task.wait()
                    end
                    setCycleStatus("Agarrando el animal (Take)...")
                    -- UN solo disparo por intento. El Take es
                    -- agarrar/soltar: dispararlo otra vez de
                    -- inmediato SOLTABA el animal (loop del
                    -- video). Alterna hold / fire solo entre
                    -- intentos, con gracia para detectar carga.
                    takeFired = true
                    -- Soltar el pin YA: si se queda puesto hasta
                    -- detectar la carga, Brandon no puede correr
                    -- con el animal y se lo roban.
                    releaseCharacter()
                    if attempt % 2 == 1
                        or type(fireproximityprompt) ~= "function" then
                        holdPrompt(takePrompt, isCarrying)
                    else
                        pcall(fireproximityprompt, takePrompt)
                    end
                    local grace = os.clock()
                    while os.clock() - grace < 1.6 do
                        if isCarrying() then break end
                        -- Take desaparecio/deshabilitado tras el
                        -- disparo = ya lo agarro (no re-disparar).
                        if not takePrompt.Parent
                            or not takePrompt.Enabled then
                            break
                        end
                        task.wait()
                    end
                    if not isCarrying()
                        and (not takePrompt.Parent
                            or not takePrompt.Enabled) then
                        -- Confirmar un momento mas (DROP/soldado)
                        local t5 = os.clock()
                        while os.clock() - t5 < 0.8
                            and not isCarrying() do
                            task.wait()
                        end
                        if not isCarrying() then
                            -- Prompt se fue y no carga: dar por
                            -- agarrado solo si el animal ya no
                            -- esta en el suelo junto a el.
                            local acf2 = takeAnimal
                                and objectCFrame(takeAnimal)
                            local _, _, r2 = characterParts()
                            if acf2 and r2 and acf2.Position.Y
                                > r2.Position.Y - 1 then
                                grabbedOverride = true
                            end
                        end
                    end
                elseif model.Parent
                    and os.clock() - grabStart > 6 then
                    -- Solo respaldo tras esperar a que salga el
                    -- animal: disparar el prompt del huevo recien
                    -- ganada la pelea reiniciaba/estorba el agarre.
                    local mcf = objectCFrame(model)
                    local promptsNow = eggPrompts(model)
                    local pPos = promptsNow[1]
                        and promptWorldPosition(promptsNow[1])
                        or (mcf and mcf.Position)
                    if pPos and mcf and rootG then
                        local away2 = pPos - mcf.Position
                        away2 = Vector3.new(away2.X, 0, away2.Z)
                        if away2.Magnitude < 0.5 then
                            away2 = Vector3.new(0, 0, 1)
                        end
                        local dp = pPos + away2.Unit * 2
                        dp = Vector3.new(dp.X, rootG.Position.Y, dp.Z)
                        dest = CFrame.lookAt(dp, Vector3.new(
                            mcf.Position.X, dp.Y, mcf.Position.Z))
                        teleport(dest)
                        task.wait()
                    end
                    if promptsNow[1] then
                        takeFired = true
                        releaseCharacter()
                        holdPrompt(promptsNow[1], isCarrying)
                    end
                    local grace2 = os.clock()
                    while os.clock() - grace2 < 1.2
                        and not isCarrying() do
                        task.wait()
                    end
                else
                    task.wait(0.2)
                end
                if not isCarrying() and os.clock() - lastClaim > 1 then
                    lastClaim = os.clock()
                    callRemote("BattleClaim")
                end
                if not isCarrying() then fireBattleTapStrong() end
                -- Enfriamiento entre intentos: nunca re-disparar
                -- el Take pegado (eso lo soltaba).
                if not isCarrying() then task.wait(0.6) end
            end
            -- El huevo desaparece al salir el animal, eso NO
            -- significa que ya lo trae: solo cuenta cargando.
            local grabbed = isCarrying()
            if not grabbed then
                releaseCharacter()
                setCycleStatus("No se dejo agarrar " .. eggName
                    .. ", toca ROBAR otra vez")
                return
            end
            releaseCharacter()
            -- Brandon lo lleva el mismo: aqui se para el script.
            -- Sin caminar, sin teleport, sin tocar el Take otra
            -- vez (eso lo soltaba) y sin cambiar su WalkSpeed.
            setCycleStatus("Ya lo agarraste bro, llevalo tu "
                .. "a tu base con " .. eggName)
            return
        end)
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        releaseCharacter()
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


-- ---------- evento tren / trineo (regalos) ----------
-- Brandon (2026-12-19 9:43 PM): un tren lo llevo a otro mapa
-- donde hay que agarrar regalos y llevarlos a un trineo.
-- Deteccion generica por nombre real del objeto/prompt, sin
-- inventar remotes: regalo = gift/present/regalo, trineo =
-- sleigh/sled/trineo. Se usa el ProximityPrompt real de cada
-- uno (agarrar en el regalo, entregar en el trineo).
local GIFT_WORDS = { "gift", "present", "regalo" }
local SLEIGH_WORDS = { "sleigh", "sled", "trineo" }
local function nameHasWord(obj, words)
    local name = string.lower(obj.Name)
    for _, word in ipairs(words) do
        if string.find(name, word, 1, true) then return true end
    end
    return false
end

local function giftObjects()
    local out = {}
    for _, item in ipairs(eventObjects()) do
        if nameHasWord(item.obj, GIFT_WORDS) then
            out[#out + 1] = item
        end
    end
    return out
end

local function sleighObjects()
    local out, seen = {}, {}
    for _, desc in ipairs(Workspace:GetDescendants()) do
        if (desc:IsA("Model") or desc:IsA("BasePart"))
            and nameHasWord(desc, SLEIGH_WORDS) then
            local top = desc
            while top.Parent and top.Parent ~= Workspace
                and not top.Parent:IsA("Folder") do
                top = top.Parent
            end
            local cf = objectCFrame(top)
            local inCharacter = false
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr.Character and top:IsDescendantOf(plr.Character) then
                    inCharacter = true
                    break
                end
            end
            if cf and not seen[top] and not inCharacter then
                seen[top] = true
                out[#out + 1] = { obj = top, cf = cf }
            end
        end
    end
    return out
end

local function nearestOf(items)
    local _, _, root = characterParts()
    local best, bestDist = nil, math.huge
    for _, item in ipairs(items) do
        local dist = root
            and (item.cf.Position - root.Position).Magnitude or 0
        if dist < bestDist then best, bestDist = item, dist end
    end
    return best, bestDist
end

-- Prompt real dentro del objeto: primero el que diga la
-- palabra buscada (take/pick/grab o deliver/drop/place),
-- si no, el primer prompt encendido que tenga.
local function promptInObject(obj, words)
    local fallback = nil
    for _, desc in ipairs(obj:GetDescendants()) do
        if desc:IsA("ProximityPrompt") and desc.Enabled then
            if not fallback then fallback = desc end
            local txt = string.lower(tostring(desc.ActionText or "")
                .. " " .. tostring(desc.ObjectText or "")
                .. " " .. desc.Name)
            for _, word in ipairs(words) do
                if string.find(txt, word, 1, true) then
                    return desc
                end
            end
        end
    end
    if obj:IsA("BasePart") then
        local own = obj:FindFirstChildWhichIsA("ProximityPrompt")
        if own and own.Enabled then return own end
    end
    return fallback
end

-- Ya trae un regalo encima? (modelo/tool en su personaje o
-- en la mochila con nombre de regalo)
local function carryingGift()
    local char = LocalPlayer.Character
    local roots = {}
    if char then roots[#roots + 1] = char end
    local pack = LocalPlayer:FindFirstChild("Backpack")
    if pack then roots[#roots + 1] = pack end
    for _, rootObj in ipairs(roots) do
        for _, desc in ipairs(rootObj:GetDescendants()) do
            if (desc:IsA("Model") or desc:IsA("Tool")
                or desc:IsA("BasePart"))
                and nameHasWord(desc, GIFT_WORDS) then
                return true
            end
        end
    end
    return false
end

-- Ir al objeto y mantener su prompt. Un solo disparo por
-- intento: si tras el hold sigue igual (regalo en el suelo /
-- todavia cargando), fireproximityprompt una vez como
-- respaldo. Nunca re-disparar pegado (soltaria el regalo).
local function goAndHold(item, words, doneFn)
    if not item then return false end
    if not teleport(item.cf * CFrame.new(0, 3, 4)) then
        return false
    end
    task.wait(0.2)
    local prompt = promptInObject(item.obj, words)
    if not prompt then return false end
    holdPrompt(prompt, doneFn)
    local grace = os.clock()
    while os.clock() - grace < 1 and not doneFn() do
        task.wait()
    end
    if not doneFn() and prompt.Parent and prompt.Enabled
        and type(fireproximityprompt) == "function" then
        pcall(fireproximityprompt, prompt)
        local grace2 = os.clock()
        while os.clock() - grace2 < 1 and not doneFn() do
            task.wait()
        end
    end
    return doneFn()
end

local function grabNearestGift()
    local gifts = giftObjects()
    if #gifts == 0 then
        return false, "No se ven regalos del tren ahorita"
    end
    local item = nearestOf(gifts)
    local ok = goAndHold(item,
        { "take", "pick", "grab", "collect", "gift", "regalo" },
        function()
            return carryingGift()
                or not item.obj.Parent
        end)
    if ok then
        return true, "Regalo agarrado, llevalo al trineo"
    end
    return false, "No se dejo agarrar el regalo, pica otra vez"
end

local function deliverToSleigh()
    local sleighs = sleighObjects()
    if #sleighs == 0 then
        return false, "No se ve el trineo ahorita"
    end
    local item = nearestOf(sleighs)
    local ok = goAndHold(item,
        { "deliver", "drop", "place", "deposit", "gift",
            "sleigh", "entregar" },
        function() return not carryingGift() end)
    if ok then
        return true, "Regalo entregado en el trineo"
    end
    return false, "En el trineo, entrega el regalo ahi"
end

-- Un ciclo completo: si no trae regalo agarra el mas
-- cercano, si ya trae lo entrega en el trineo.
local function sleighCycleOnce()
    if carryingGift() then
        return deliverToSleigh()
    end
    local ok, msg = grabNearestGift()
    if ok and carryingGift() then
        return deliverToSleigh()
    end
    return ok, msg
end

local function clearEventEsp()
    local marked = eventObjects()
    for _, item in ipairs(sleighObjects()) do
        marked[#marked + 1] = item
    end
    for _, item in ipairs(marked) do
        local hl = item.obj:FindFirstChild("StarBabyEventEsp")
        if hl then hl:Destroy() end
    end
end

local function loopEventEsp()
    while state.eventEsp do
        local marked = eventObjects()
        for _, item in ipairs(sleighObjects()) do
            marked[#marked + 1] = item
        end
        for _, item in ipairs(marked) do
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

-- Marcar huevos de todas las zonas (ayuda en admin tipo
-- Capture The Egg / Krampus para ver donde estan).
local function clearEggEsp()
    for n = 1, 12 do
        for _, model in ipairs(eggModels(n)) do
            local hl = model:FindFirstChild("StarBabyEggEsp")
            if hl then hl:Destroy() end
        end
    end
end

local function loopEggEsp()
    while state.eggEsp do
        for n = 1, 12 do
            for _, model in ipairs(eggModels(n)) do
                if not model:FindFirstChild("StarBabyEggEsp") then
                    local hl = Instance.new("Highlight")
                    hl.Name = "StarBabyEggEsp"
                    hl.FillColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.6
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.OutlineTransparency = 0
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = model
                end
            end
        end
        task.wait(1)
    end
    clearEggEsp()
end

-- Huevo mas cercano de cualquier zona (modelos reales de
-- Workspace.Game.Eggs.Zone1..12).
local function nearestEgg()
    local _, _, root = characterParts()
    if not root then return nil end
    local best, bestDist, bestZone = nil, math.huge, nil
    for n = 1, 12 do
        for _, model in ipairs(eggModels(n)) do
            local cf = objectCFrame(model)
            if cf then
                local dist = (cf.Position - root.Position).Magnitude
                if dist < bestDist then
                    best, bestDist, bestZone = model, dist, n
                end
            end
        end
    end
    if not best then return nil end
    return { model = best, cf = objectCFrame(best),
        dist = bestDist, zone = bestZone }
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
local function activeEventInfo()
    for _, pair in ipairs(EVENT_GUIS) do
        local g = playerGui:FindFirstChild(pair[1])
        if g and g:IsA("GuiObject") and g.Visible then
            return pair[2], g
        end
        if g and g:IsA("ScreenGui") and g.Enabled then
            for _, child in ipairs(g:GetChildren()) do
                if child:IsA("GuiObject") and child.Visible then
                    return pair[2], g
                end
            end
        end
    end
    return nil, nil
end

local function activeEventName()
    local name = activeEventInfo()
    return name
end

-- Texto real que la GUI del admin/evento este mostrando
-- (timer, instrucciones, puntos): solo labels visibles,
-- sin inventar nada. Si no muestra texto, devuelve nil.
local function activeEventText()
    local _, g = activeEventInfo()
    if not g then return nil end
    local parts, seen = {}, {}
    for _, desc in ipairs(g:GetDescendants()) do
        if (desc:IsA("TextLabel") or desc:IsA("TextButton"))
            and desc.Visible then
            local text = cleanLabelText(desc.Text)
            if text ~= "" and #text <= 60 and not seen[text] then
                seen[text] = true
                parts[#parts + 1] = text
                if #parts >= 4 then break end
            end
        end
    end
    if #parts == 0 then return nil end
    return table.concat(parts, " | ")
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
            local parts = { "  Zone" .. n .. " " .. m.Name,
                "valor=" .. tostring(eggValue(m)),
                "foto=" .. tostring(eggImage(m)) }
            local okA, attrs = pcall(function() return m:GetAttributes() end)
            if okA and attrs then
                for k, v in pairs(attrs) do
                    parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
                end
            end
            for _, desc in ipairs(m:GetDescendants()) do
                if desc:IsA("TextLabel") and desc.Text ~= "" then
                    parts[#parts + 1] = "texto[" .. desc.Name .. "]:"
                        .. desc.Text
                elseif desc:IsA("ProximityPrompt") then
                    parts[#parts + 1] = "prompt hold="
                        .. tostring(desc.HoldDuration) .. " dist="
                        .. tostring(desc.MaxActivationDistance)
                        .. " accion=" .. tostring(desc.ActionText)
                        .. " objeto=" .. tostring(desc.ObjectText)
                elseif desc:IsA("ImageLabel") and desc.Image ~= "" then
                    parts[#parts + 1] = "imagen[" .. desc.Name .. "]="
                        .. desc.Image
                elseif desc:IsA("NumberValue") or desc:IsA("IntValue")
                    or desc:IsA("StringValue") then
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
-- 6 paginas: abre en Inicio. Menu con scroll.
local navNames = { "Inicio", "Huevos", "Admin", "Eventos", "Mejoras", "Jugador" }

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
    clearEggEsp()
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
-- Brandon (2026-12-19 9:30 PM): Inicio se queda con la foto
-- del juego, sus stats y el admin/evento. Solo fuera las
-- tarjetas Apagar todo, Regresar a la base y Diagnostico.
local gameCard = card(pages.Inicio, "Huss For Eggs",
    "Roba huevos, gana el Huss Huss, agarra el animal y llevalo tu a tu base.", 84)
local gamePhoto = mk("ImageLabel", gameCard, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0, 60, 0, 60),
    BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxthumb://type=GameIcon&id=10777966915&w=150&h=150",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(gamePhoto, 10)

local function cardDescription(frame)
    for _, child in ipairs(frame:GetChildren()) do
        if child:IsA("TextLabel") and child.Position.Y.Offset == 28 then
            return child
        end
    end
    return nil
end

local homeStatsDesc = cardDescription(card(pages.Inicio, "Tus stats", "..."))
local homeAdminDesc = cardDescription(card(pages.Inicio,
    "Admin/evento ahora", "Revisando..."))
task.spawn(function()
    while gui.Parent do
        if homeStatsDesc then
            homeStatsDesc.Text = "Speed " .. leaderText("Speed")
                .. "  |  Huss " .. leaderText("Huss")
                .. "  |  Cash " .. leaderText("Cash")
        end
        if homeAdminDesc then
            local eventName = activeEventName()
            homeAdminDesc.Text = eventName
                and ("Activo: " .. eventName)
                or "Ninguno activo ahorita."
        end
        task.wait(1)
    end
end)

-- ---------- Huevos (solo la lista, sin botones de bot) ----------
-- ---------- Solo los huevos que SI puede robar, con ROBAR ----------
-- Brandon (2026-12-19): primero pidio todos en rojo si faltaba
-- Speed, y luego corrigio: "que detecte los animals que puede,
-- que no muestre todos". Ahora la lista esconde los huevos cuyo
-- requisito real de Speed o de Huss (el que exponga el huevo o
-- su zona) sea mayor que su Speed/Huss actual. Si el juego no
-- expone el requisito, no se inventa: se muestra con
-- "requisito no se ve" y boton blanco normal.
-- Sin tarjeta de actualizar: la lista se actualiza sola cada
-- 30 segundos. En su lugar, una fila chica con sus stats.
cardOrder = cardOrder + 1
-- Brandon (2026-12-19): velocidad/salto NO aqui, quedan en
-- Jugador. En Huevos solo la fila chica de stats.
local eggStatsRow = mk("Frame", pages.Huevos, {
    LayoutOrder = cardOrder,
    Size = UDim2.new(1, -8, 0, 30),
    BackgroundColor3 = Color3.fromRGB(16, 16, 19),
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(eggStatsRow, 10)
local eggStatsLine = label(eggStatsRow, "...", 12, true)
eggStatsLine.Position = UDim2.new(0, 12, 0, 5)
eggStatsLine.Size = UDim2.new(1, -24, 0, 20)
task.spawn(function()
    while gui.Parent do
        eggStatsLine.Text = "Speed " .. leaderText("Speed")
            .. "  |  Huss " .. leaderText("Huss")
            .. "  |  Cash " .. leaderText("Cash")
        task.wait(1)
    end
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
            local info = eggBillboardInfo(model)
            entries[#entries + 1] = {
                model = model, zone = n,
                name = info.name, rarity = info.rarity,
                valueText = info.valueText,
                hussReq = hussReq, speedReq = speedReq,
                value = eggValue(model), image = eggImage(model),
            }
        end
    end
    -- Brandon (2026-12-19): "los de la zona 1 abajo y los de
    -- la zona mejor arriba". Orden principal: zona mayor a
    -- menor (la mejor zona arriba, Zona 1 hasta abajo).
    -- Dentro de cada zona: mayor valor, mayor rareza y mayor
    -- requisito de Huss. Sin valor expuesto no se inventa.
    local rarityRank = {
        common = 1, uncommon = 2, rare = 3, ["super rare"] = 4,
        ["ultra rare"] = 5, epic = 6, legendary = 7, mythic = 8,
        exotic = 9, limited = 10, godly = 11, divine = 12,
        celestial = 13, secret = 14,
    }
    local function rankOf(entry)
        return rarityRank[tostring(entry.rarity or ""):lower()] or 0
    end
    table.sort(entries, function(a, b)
        if a.zone ~= b.zone then return a.zone > b.zone end
        local va, vb = a.value or 0, b.value or 0
        if va ~= vb then return va > vb end
        local ra, rb = rankOf(a), rankOf(b)
        if ra ~= rb then return ra > rb end
        local ha, hb = a.hussReq or 0, b.hussReq or 0
        if ha ~= hb then return ha > hb end
        return tostring(a.name or "") < tostring(b.name or "")
    end)
    -- Brandon: TODOS los huevos/animales, sin filtro. Aunque
    -- ocupe mas Huss del que tiene, se muestra (con su requisito).
    local totalEggs = #entries
    local ids = {}
    for _, entry in ipairs(entries) do
        ids[#ids + 1] = tostring(entry.model) .. ":"
            .. entry.name .. ":" .. tostring(entry.hussReq)
            .. ":" .. tostring(entry.value)
            .. ":" .. tostring(entry.rarity)
    end
    local signature = table.concat(ids, ",")
        .. "|" .. math.floor(myHuss)
    if not force and signature == eggListSignature then return end
    eggListSignature = signature
    for _, child in ipairs(eggList:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
    if #entries == 0 then
        local emptyText = "No se ven huevos ahorita."
        local empty = label(eggList, emptyText, 12, false,
            Color3.fromRGB(185, 185, 185))
        empty.LayoutOrder = 1
        empty.Size = UDim2.new(1, 0, 0, 36)
        empty.TextWrapped = true
        empty.TextTruncate = Enum.TextTruncate.None
        return
    end
    for i, entry in ipairs(entries) do
        -- Todos se muestran, sin filtro.
        local frame = mk("Frame", eggList, {
            LayoutOrder = i,
            Size = UDim2.new(1, 0, 0, 74),
            BackgroundColor3 = Color3.fromRGB(16, 16, 19),
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        })
        corner(frame, 12)
        if entry.image then
            local img = mk("ImageLabel", frame, {
                Position = UDim2.new(0, 10, 0, 10),
                Size = UDim2.new(0, 54, 0, 54),
                BackgroundColor3 = Color3.fromRGB(32, 32, 36),
                Image = entry.image,
                ScaleType = Enum.ScaleType.Fit,
                BorderSizePixel = 0,
            })
            corner(img, 10)
        else
            -- Sin foto de mascota expuesta: el modelo real del
            -- huevo en 3D (se ve el animal que trae adentro).
            local vp = mk("ViewportFrame", frame, {
                Position = UDim2.new(0, 10, 0, 10),
                Size = UDim2.new(0, 54, 0, 54),
                BackgroundColor3 = Color3.fromRGB(32, 32, 36),
                BorderSizePixel = 0,
                Ambient = Color3.fromRGB(200, 200, 200),
                LightColor = Color3.fromRGB(255, 255, 255),
                LightDirection = Vector3.new(-1, -1, -1),
            })
            corner(vp, 10)
            pcall(function()
                local world = Instance.new("WorldModel")
                world.Parent = vp
                local clone = entry.model:Clone()
                for _, d in ipairs(clone:GetDescendants()) do
                    local dn = d.Name:lower()
                    if d:IsA("BillboardGui") or d:IsA("SurfaceGui")
                        or d:IsA("ProximityPrompt") or d:IsA("Script")
                        or d:IsA("LocalScript") or d:IsA("Highlight")
                        or d:IsA("ParticleEmitter") or d:IsA("Trail")
                        or d:IsA("Beam") or d:IsA("PointLight")
                        or dn:find("clover") or dn:find("leaf")
                        or dn:find("leaves") or dn:find("nest")
                        or dn:find("grass") or dn:find("vine")
                        or dn:find("decor") or dn:find("flower")
                        or dn:find("plant") or dn:find("bush") then
                        d:Destroy()
                    elseif d:IsA("BasePart") then
                        d.Anchored = true
                        d.CanCollide = false
                    end
                end
                clone.Parent = world
                local cfBox, sizeBox = clone:GetBoundingBox()
                local cam = Instance.new("Camera")
                cam.FieldOfView = 40
                local dist = math.max(sizeBox.X, sizeBox.Y, sizeBox.Z)
                    * 1.15 + 1
                cam.CFrame = CFrame.lookAt(
                    cfBox.Position + Vector3.new(dist * 0.7,
                        dist * 0.5, dist * 0.7),
                    cfBox.Position)
                cam.Parent = vp
                vp.CurrentCamera = cam
            end)
        end
        local h = label(frame, entry.name, 14, true)
        h.Position = UDim2.new(0, 74, 0, 6)
        h.Size = UDim2.new(1, -174, 0, 20)
        local priceText = entry.valueText
            or (entry.value and ("Valor: $" .. formatReq(entry.value)))
            or entry.rarity or "Huevo"
        if entry.rarity and (entry.valueText or entry.value) then
            priceText = entry.rarity .. "  |  " .. priceText
        end
        local price = label(frame, priceText, 12, true,
            Color3.fromRGB(255, 255, 255))
        price.Position = UDim2.new(0, 74, 0, 26)
        price.Size = UDim2.new(1, -174, 0, 18)
        local reqText = "#" .. i .. "  |  Zone" .. entry.zone
        if entry.hussReq then
            reqText = reqText .. "  |  " .. formatReq(entry.hussReq) .. " Huss"
        end
        if not entry.hussReq then
            reqText = reqText .. "  |  requisito no se ve"
        end
        local d = label(frame, reqText, 11, false,
            Color3.fromRGB(185, 185, 185))
        d.Position = UDim2.new(0, 74, 0, 44)
        d.Size = UDim2.new(1, -174, 0, 26)
        d.TextWrapped = true
        d.TextTruncate = Enum.TextTruncate.None
        d.TextYAlignment = Enum.TextYAlignment.Top
        local btn = mk("TextButton", frame, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.new(0, 84, 0, 34),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold,
            Text = "ROBAR",
            TextSize = 12,
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderSizePixel = 0,
        })
        corner(btn, 9)
        local model, zoneN = entry.model, entry.zone
        btn.MouseButton1Click:Connect(function()
            stealSpecificEgg(model, zoneN)
        end)
    end
end
task.spawn(function()
    while gui.Parent do
        task.wait(30)
        -- Cada 30 segundos se reconstruye la lista: huevos que
        -- ya no estan en el servidor se quitan y entran los nuevos.
        if pages.Huevos.Visible then refreshEggList(true) end
    end
end)

-- ---------- Admin (ayuda para el admin) ----------
-- Toggle ON/OFF generico para Admin/Eventos (como Mejoras).
local function pageToggle(page, heading, desc, key, loopFn)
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
    btn = action(page, heading, desc,
        state[key] and "ON" or "OFF", function()
            state[key] = not state[key]
            paint()
            if state[key] then startLoop(key, loopFn) end
            return heading .. (state[key] and " activado" or " apagado")
        end)
    paint()
    if state[key] then startLoop(key, loopFn) end
end

-- Estado en vivo: nombre del admin + texto real de su GUI
-- (timer/instrucciones si el juego los muestra).
local adminLiveDesc = cardDescription(card(pages.Admin,
    "Admin ahora", "Revisando..."))
task.spawn(function()
    while gui.Parent do
        if adminLiveDesc and pages.Admin.Visible then
            local name = activeEventName()
            if name then
                local text = activeEventText()
                adminLiveDesc.Text = "Activo: " .. name
                    .. (text and ("\n" .. text) or "")
            else
                adminLiveDesc.Text = "Ningun admin activo ahorita."
            end
        end
        task.wait(1)
    end
end)

-- Aviso cuando empieza un admin/evento (arranca en ON).
pageToggle(pages.Admin, "Avisarme cuando empiece",
    "Te avisa en pantalla en cuanto empiece un admin o evento.",
    "adminAlert", function()
        local prev = nil
        while gui.Parent and state.adminAlert do
            local name = activeEventName()
            if name and name ~= prev then
                setStatus("Empezo: " .. name)
                pcall(function()
                    game:GetService("StarterGui"):SetCore(
                        "SendNotification", {
                            Title = "STAR BABY",
                            Text = "Empezo: " .. name,
                            Duration = 6,
                        })
                end)
            end
            prev = name
            task.wait(1)
        end
    end)

action(pages.Admin, "Pedir balon",
    "Pide el balon cuando este el evento Hot Ball.", "PEDIR",
    function()
        if activeEventName() ~= "Hot Ball" then
            return "Hot Ball no esta activo ahorita"
        end
        if callRemote("RequestBall") then return "Balon pedido" end
        return "No encontre el balon del evento"
    end)

-- Marcar huevos: para verlos en Capture The Egg / Krampus.
pageToggle(pages.Admin, "Marcar huevos",
    "Marca en blanco los huevos de todas las zonas.",
    "eggEsp", loopEggEsp)

action(pages.Admin, "Ir al huevo mas cercano",
    "Teleport al huevo mas cercano de cualquier zona.", "IR",
    function()
        local item = nearestEgg()
        if not item then return "No se ven huevos ahorita" end
        if teleport(item.cf * CFrame.new(0, 3, 3)) then
            return "Huevo de la Zona " .. item.zone
                .. " (a " .. math.floor(item.dist) .. " pasos)"
        end
        return "No pude ir al huevo"
    end)

-- Anti-AFK para esperar el admin sin que te saque el juego.
pageToggle(pages.Admin, "Anti-AFK",
    "Que no te saque el juego mientras esperas el admin.",
    "antiAfk", function()
        while gui.Parent and state.antiAfk do
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end)
            task.wait(60)
        end
    end)

-- ---------- Eventos (ayuda para los eventos) ----------
local eventLiveDesc = cardDescription(card(pages.Eventos,
    "Evento ahora", "Revisando..."))
task.spawn(function()
    while gui.Parent do
        if eventLiveDesc and pages.Eventos.Visible then
            local name = activeEventName()
            local count = #eventObjects()
            local gifts = #giftObjects()
            local sleigh = #sleighObjects() > 0
            eventLiveDesc.Text = (name
                and ("Activo: " .. name)
                or "Ningun evento activo ahorita.")
                .. "\nObjetos del evento en el mapa: " .. count
                .. "\nTren: " .. gifts .. " regalos, trineo "
                .. (sleigh and "si se ve" or "no se ve")
        end
        task.wait(3)
    end
end)

action(pages.Eventos, "Ir al candy/regalo mas cercano",
    "Teleport al objeto del evento mas cercano. Pica otra vez para el siguiente.", "IR",
    function()
        local items = eventObjects()
        if #items == 0 then
            return "No hay objetos del evento en el mapa"
        end
        local item = nearestEventObject()
        if item and teleport(item.cf * CFrame.new(0, 3, 3)) then
            return "En " .. item.obj.Name
                .. " (quedan " .. #items .. " en el mapa)"
        end
        return "No pude ir al objeto del evento"
    end)

pageToggle(pages.Eventos, "Marcar objetos del evento",
    "Marca en blanco candy canes y regalos del mapa.",
    "eventEsp", loopEventEsp)

action(pages.Eventos, "Tren: agarrar regalo",
    "Va al regalo mas cercano del mapa del tren y lo agarra.", "AGARRAR",
    function()
        local _, msg = grabNearestGift()
        return msg
    end)

action(pages.Eventos, "Tren: entregar al trineo",
    "Va al trineo y entrega el regalo que traes.", "ENTREGAR",
    function()
        local _, msg = deliverToSleigh()
        return msg
    end)

-- Automatico del tren: arranca en OFF para no teleportarlo
-- en el mapa normal; Brandon lo enciende en el mapa del tren.
pageToggle(pages.Eventos, "Tren automatico (regalos)",
    "Solo agarra regalos y los entrega al trineo, uno tras otro.",
    "autoSleigh", function()
        while gui.Parent and state.autoSleigh do
            local ok, msg = sleighCycleOnce()
            setCycleStatus(msg)
            task.wait(ok and 0.5 or 3)
        end
    end)

action(pages.Eventos, "Reclamar todo ahora",
    "Diaria, index, offline, regalo y animal gratis de una vez.", "RECLAMAR",
    function()
        claimAllOnce()
        return "Reclamos enviados"
    end)

-- Auto-reclamar: arranca en OFF, Brandon lo enciende si quiere.
pageToggle(pages.Eventos, "Reclamar automatico",
    "Solo reclama diaria, index, offline, regalo y animal cada 30 segundos.",
    "autoClaim", function()
        while gui.Parent and state.autoClaim do
            claimAllOnce()
            task.wait(30)
        end
    end)

action(pages.Eventos, "Canjear codigo HUSS",
    "Codigo del juego: 100k de Cash si todavia no lo canjeas.", "CANJEAR",
    function()
        if callRemote("RedeemCode", "HUSS") then
            return "Codigo HUSS enviado"
        end
        return "No encontre donde canjear el codigo"
    end)

-- ---------- Mejoras (automatico, toggles ON/OFF) ----------
-- Brandon (2026-12-19 9:23 PM): "tiene que ser como automatico,
-- no cada vez pulsar equipar o mejorar". Arrancan en ON solos;
-- el boton solo es para apagar/encender cuando el quiera.
local function toggleCard(heading, desc, key, loopFn)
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
    btn = action(pages.Mejoras, heading, desc,
        state[key] and "ON" or "OFF", function()
            state[key] = not state[key]
            paint()
            if state[key] then startLoop(key, loopFn) end
            return heading .. (state[key] and " activado" or " apagado")
        end)
    paint()
    if state[key] then startLoop(key, loopFn) end
end

-- Auto-equipar: EquipBest cada 5 segundos, sin pulsar nada.
toggleCard("Equipar lo mejor automatico",
    "Solo pone tus mejores mascotas. Toca para apagar/encender.",
    "autoEquip", function()
        while gui.Parent and state.autoEquip do
            callRemote("EquipBest")
            task.wait(5)
        end
    end)

-- Auto-mejorar: intenta cancha y corral solo; el servidor solo
-- compra si alcanza el Cash. Si una compra baja el Cash, sigue
-- seguido (todavia alcanza); si no compro nada, espera mas y
-- reintenta cuando entre Cash nuevo, sin spamear el remote.
toggleCard("Mejorar cancha y corral automatico",
    "Solo compra las mejoras cuando te alcanza el Cash. Toca para apagar/encender.",
    "autoUpgrade", function()
        local waitTime = 2
        while gui.Parent and state.autoUpgrade do
            local before = leaderNumber("Cash")
            if before > 0 then
                callRemote("SignBuy", "Court")
                task.wait(0.3)
                if not state.autoUpgrade then break end
                callRemote("SignBuy", "Pen")
                task.wait(0.7)
                if leaderNumber("Cash") < before then
                    waitTime = 1
                else
                    waitTime = math.min(waitTime * 2, 15)
                end
            else
                waitTime = 5
            end
            local waited = 0
            while gui.Parent and state.autoUpgrade
                and waited < waitTime do
                task.wait(0.5)
                waited = waited + 0.5
                -- Entro Cash nuevo: reintenta de una vez.
                if waited >= 2 and leaderNumber("Cash") > before then
                    break
                end
            end
        end
    end)
-- Auto Bonus x2: activa el boton X2 solo en cuanto aparece
-- en la cancha, sin pulsar ACTIVAR cada vez.
toggleCard("Bonus x2 de la cancha automatico",
    "Solo activa el X2 cuando aparece. Toca para apagar/encender.",
    "autoBonus", function()
        while gui.Parent and state.autoBonus do
            if trainBonusOnce then trainBonusOnce() end
            task.wait(3)
        end
    end)

-- Auto Rebirth: lo pide solo cada 15 segundos; el servidor
-- solo lo hace si ya cumples el requisito. Ojo: reinicia tu
-- progreso. No lo pide mientras robas un huevo.
toggleCard("Rebirth automatico",
    "Solo hace rebirth cuando el juego deja. Reinicia tu progreso. Toca para apagar/encender.",
    "autoRebirth", function()
        while gui.Parent and state.autoRebirth do
            if not stealingOne then
                callRemote("Rebirth")
            end
            task.wait(15)
        end
    end)

-- ---------- Jugador (velocidad y salto, tarjetas grandes) ----------
-- Brandon (2026-12-19): esto va en Jugador, no en Huevos.
action(pages.Jugador, "Aplicar velocidad",
    "Corre mas rapido con el valor de abajo. El juego puede regresarla.",
    "APLICAR", function()
        state.speedOn = true
        applyMovement()
        return "Velocidad " .. state.speed .. " aplicada"
    end)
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
            if state[onKey] then applyMovement() end
        end)
    end
    stepBtn("-", -88, -step)
    stepBtn("+", -48, step)
end
stepperCard("Valor de velocidad", "Normal del juego: 16.",
    "speed", "speedOn", 16, 200, 4)
action(pages.Jugador, "Aplicar salto",
    "Salta mas alto con el valor de abajo (normal: 50).",
    "APLICAR", function()
        state.jumpOn = true
        applyMovement()
        return "Salto " .. state.jump .. " aplicado"
    end)
stepperCard("Valor de salto", "Normal del juego: 50.",
    "jump", "jumpOn", 50, 300, 10)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    applyMovement()
end)

showPage("Inicio")
print("[STAR BABY] Huss For Eggs borrador cargado (sin anunciar)")
