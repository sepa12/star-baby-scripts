-- STAR BABY | Fish for Secret Animals (BORRADOR)
-- Hecho de nuevo limpio 2026-12-19 (orden de Brandon: "borra
-- todo el scrip y haslo de nuevo, ya pusiste cosas repetidas").
-- Cada funcion aparece UNA sola vez. 6 paginas:
-- Inicio / Auto Farm / Animales / Mejoras / Admin / Eventos.
-- Plantilla principal STAR BABY: sidebar 19%, foto de fondo,
-- 820x460 max, tarjetas B/N. Sin velocidad/salto (no sirven
-- aqui, Brandon lo dijo). NO anunciar ni meter al hub hasta
-- que Brandon lo pruebe y le guste.
-- PlaceId 107192230357786 | universe 10774303559 | Chill Shark
--
-- Solo lo verificado (script publico que estaba en el hub +
-- diagnostico real de Brandon 2026-12-19):
--   FillPen()            equipar mejores animales
--   BuyTier("Pen"/"Bar") mejorar corral / barra
--   StartTraining/StopTraining/DoubleRep + TrainingGui.Double
--   SellAll()            vender extras (solo tras FillPen)
--   RedeemCode(codigo)   codigos
--   Posicion de pesca (-121, 87, 39), barra TAP TO CAST
-- Reclamar/hatch/comprar: solo botones reales visibles del
-- juego, nunca Robux ni remotes a ciegas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Un solo estado: cada toggle existe una vez.
local state = {
    autoFarm = false,     -- Auto Farm (pesca + entrena)
    sellExtras = false,   -- vender extras dentro del farm
    antiAfk = true,
    autoEquip = true,     -- Animales
    autoHatch = false,    -- Animales
    autoUpgrade = true,   -- Mejoras
    autoX2 = true,        -- Mejoras
    autoBuyRod = false,   -- Mejoras
    autoBuyBait = false,  -- Mejoras
    adminAlert = true,    -- Admin
    autoClaim = true,     -- Eventos (recompensas + eventos)
}
local cfg = { catches = 10, trainSec = 30, sellEvery = 20 }
local FISH_POS = Vector3.new(-121, 87, 39)
local sessionPerfect, sessionCatches = 0, 0
local farmStatus = "Auto Farm apagado"
local statusCallback = nil
local function setStatus(text)
    if statusCallback then statusCallback(text) end
end

-- ---------- helpers de juego ----------
local function characterParts()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return nil, nil, nil end
    return char, hum, root
end

local function callRemote(name, ...)
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    local r = folder and folder:FindFirstChild(name)
    if not r then return false end
    local args = { ... }
    return pcall(function()
        if r:IsA("RemoteFunction") then
            r:InvokeServer(table.unpack(args))
        else
            r:FireServer(table.unpack(args))
        end
    end)
end

local function invokeRemote(name, ...)
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    local r = folder and folder:FindFirstChild(name)
    if not r then return false, nil end
    local args = { ... }
    local ok, res = pcall(function()
        if r:IsA("RemoteFunction") then
            return r:InvokeServer(table.unpack(args))
        end
        r:FireServer(table.unpack(args))
        return true
    end)
    return ok, res
end

-- Aprende el argumento EXACTO que el juego manda al dar
-- perfecto (CastBegin/CastEnd/Cast/ClaimCatch/PlayerCast),
-- para repetirlo sin tocar la barra. Solo observa.
local learnedCast = {}
local sendingRemote = false
pcall(function()
    if type(hookmetamethod) ~= "function"
        or type(getnamecallmethod) ~= "function" then return end
    local watched = { CastBegin = true, CastEnd = true,
        Cast = true, ClaimCatch = true, PlayerCast = true }
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall",
        function(self, ...)
            local method = getnamecallmethod()
            if not sendingRemote and watched[self.Name]
                and (method == "InvokeServer"
                    or method == "FireServer") then
                learnedCast[self.Name] = { ... }
            end
            return oldNamecall(self, ...)
        end)
end)

local function leaderText()
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    if stats then
        local parts = {}
        for _, child in ipairs(stats:GetChildren()) do
            parts[#parts + 1] = child.Name .. " " .. tostring(child.Value)
        end
        if #parts > 0 then return table.concat(parts, "  |  ") end
    end
    return "..."
end

local function teleportTo(pos)
    local _, _, root = characterParts()
    if not root then return false end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = CFrame.new(pos)
    return true
end

-- Tap de verdad: en iPhone el juego escucha TOUCH; un click de
-- mouse puede no contar. Se mandan todos los metodos a la vez
-- en zona vacia (no encima de la barra ni de botones).
local function tapScreen()
    local cam = Workspace.CurrentCamera
    local x, y = 300, 300
    if cam and cam.ViewportSize.X > 0 then
        x = cam.ViewportSize.X * 0.3
        y = cam.ViewportSize.Y * 0.5
    end
    pcall(function() VirtualInputManager:SendTouchEvent(0, 0, x, y) end)
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
    end)
    if type(mouse1press) == "function" then pcall(mouse1press) end
    task.wait(0.04)
    pcall(function() VirtualInputManager:SendTouchEvent(0, 2, x, y) end)
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
    if type(mouse1release) == "function" then
        pcall(mouse1release)
    elseif type(mouse1click) == "function" then
        pcall(mouse1click)
    end
    pcall(function() VirtualUser:ClickButton1(Vector2.new(x, y), cam) end)
end

local function fireButton(btn)
    if not btn or not btn:IsA("GuiButton") then return false end
    local done = false
    if type(firesignal) == "function" then
        done = pcall(firesignal, btn.MouseButton1Click) or done
        done = pcall(firesignal, btn.Activated) or done
    end
    if not done and type(getconnections) == "function" then
        local ok, conns = pcall(getconnections, btn.MouseButton1Click)
        if ok and type(conns) == "table" then
            for _, conn in ipairs(conns) do
                if conn.Fire and pcall(function() conn:Fire() end) then
                    done = true
                end
            end
        end
    end
    return done
end

local function isShown(inst)
    local cur = inst
    while cur and cur ~= playerGui do
        if cur:IsA("ScreenGui") and not cur.Enabled then return false end
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        cur = cur.Parent
    end
    return cur == playerGui
end

local function buttonText(btn)
    local parts = { btn.Name or "" }
    if btn.Text and btn.Text ~= "" then parts[#parts + 1] = btn.Text end
    for _, desc in ipairs(btn:GetDescendants()) do
        if (desc:IsA("TextLabel") or desc:IsA("TextButton"))
            and desc.Text and desc.Text ~= "" then
            parts[#parts + 1] = desc.Text
        end
        parts[#parts + 1] = desc.Name or ""
    end
    return table.concat(parts, " "):lower()
end

-- Unico buscador de botones: visibles, con alguna palabra de
-- `words` y ninguna de las prohibidas. Comprar solo si
-- allowBuy, y Robux siempre prohibido.
local BAD_WORDS = { "robux", "sell", "vender", "close", "cerrar",
    "insta", "instant", "trade", "delete", "borrar" }
local function clickButtons(guiNames, words, maxClicks, allowBuy)
    local clicked = 0
    for _, guiName in ipairs(guiNames) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if desc:IsA("GuiButton") and isShown(desc) then
                    local hay = buttonText(desc)
                    local bad = false
                    for _, w in ipairs(BAD_WORDS) do
                        if hay:find(w, 1, true) then bad = true break end
                    end
                    if not allowBuy and (hay:find("buy", 1, true)
                        or hay:find("comprar", 1, true)) then
                        bad = true
                    end
                    if not bad then
                        for _, w in ipairs(words) do
                            if hay:find(w, 1, true) then
                                if fireButton(desc) then
                                    clicked = clicked + 1
                                    if clicked >= (maxClicks or 3) then
                                        return clicked
                                    end
                                    task.wait(0.25)
                                end
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    return clicked
end

-- Reclamar: recompensas y eventos en UN solo lugar.
local CLAIM_GUIS = { "DailyGui", "OfflineGui", "GroupRewardsGui",
    "GiftsGui", "PetIndexGui", "LeaveRewardGui", "GoalGui",
    "MasteryGui", "PrestigeGui", "RelicsGui", "AdventGui",
    "XmasGui", "XmasWorldGui", "SnowBossGui", "PirateRaidGui",
    "FrozenGui", "GhostSeaGui", "BubblesGui", "RodTrialGui" }
local function claimOnce()
    return clickButtons(CLAIM_GUIS,
        { "claim", "collect", "reclamar", "recoger" }, 4)
end

local function hatchOnce()
    return clickButtons(
        { "HatchGui", "NestHatchGui", "EggsGui", "EggGui" },
        { "hatch", "eclosionar", "open egg", "abrir huevo" }, 2)
end

-- Comprar caña o carnada: boton Buy real de la tienda que
-- mencione el objeto, solo Cash, nunca Robux.
local function buyOnce(kindWords)
    local shop = playerGui:FindFirstChild("ShopGui")
    if not shop then return 0 end
    for _, desc in ipairs(shop:GetDescendants()) do
        if desc:IsA("GuiButton") and isShown(desc) then
            local hay = buttonText(desc)
            if not hay:find("robux", 1, true)
                and (hay:find("buy", 1, true)
                    or hay:find("comprar", 1, true)) then
                for _, w in ipairs(kindWords) do
                    if hay:find(w, 1, true) and fireButton(desc) then
                        return 1
                    end
                end
            end
        end
    end
    return 0
end

-- Codigos activos verificados 2026-12-18/19; una vez por cuenta.
local FISH_CODES = { "UPDATE6", "MEGAFISH", "KRAKEN", "UPDATE5",
    "FROZEN", "LEGENDS", "Update4", "GhostSea", "Pirates",
    "TREASURY", "ANOMALYSEA", "UPDATE3", "FISHFORANIMALS" }
local function redeemCodes()
    local sent = 0
    for _, code in ipairs(FISH_CODES) do
        if callRemote("RedeemCode", code) then sent = sent + 1 end
        task.wait(0.6)
    end
    return "Codigos enviados: " .. sent
end

local function visibleSummary(guiNames, fallback)
    local seen, parts = {}, {}
    for _, guiName in ipairs(guiNames) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if (desc:IsA("TextLabel") or desc:IsA("TextButton"))
                    and isShown(desc) then
                    local t = tostring(desc.Text or ""):gsub("%s+", " ")
                    if #t >= 3 and #t <= 90 and not seen[t] then
                        seen[t] = true
                        parts[#parts + 1] = t
                        if #parts >= 3 then
                            return table.concat(parts, " | ")
                        end
                    end
                end
            end
        end
    end
    return fallback
end

local ADMIN_GUIS = { "AdminBannerGui", "AutoAbuseNotify" }
local EVENT_GUIS = { "AdventGui", "XmasGui", "XmasWorldGui",
    "SnowBossGui", "PirateRaidGui", "FrozenGui", "GhostSeaGui" }

local function triggerX2()
    local gui = playerGui:FindFirstChild("TrainingGui")
    local dbl = gui and gui:FindFirstChild("Double")
    if not dbl then return end
    if dbl:IsA("GuiButton") then
        if dbl.Visible then fireButton(dbl) end
        return
    end
    for _, desc in ipairs(dbl:GetDescendants()) do
        if desc:IsA("GuiButton") and desc.Visible then
            fireButton(desc)
            return
        end
    end
end

local function diagnostic()
    local lines = { "STAR BABY Fish diagnostico" }
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    lines[#lines + 1] = "Remotes:"
    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            lines[#lines + 1] = "  " .. child.ClassName .. " " .. child.Name
        end
    end
    lines[#lines + 1] = "PlayerGui:"
    for _, child in ipairs(playerGui:GetChildren()) do
        lines[#lines + 1] = "  " .. child.ClassName .. " " .. child.Name
    end
    lines[#lines + 1] = "Objetos de cast (barra/marcador):"
    for _, guiName in ipairs({ "CastGui", "CastScreenOver",
        "CastScreenUnder" }) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            local shown = 0
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if desc:IsA("GuiObject") and isShown(desc)
                    and shown < 60 then
                    local ok, pos, size = pcall(function()
                        return desc.AbsolutePosition, desc.AbsoluteSize
                    end)
                    if ok and pos and size and size.X > 2 and size.Y > 2 then
                        shown = shown + 1
                        local c = desc.BackgroundColor3
                        local txt = ""
                        if desc:IsA("TextLabel")
                            or desc:IsA("TextButton") then
                            txt = " text=" .. tostring(desc.Text)
                        end
                        lines[#lines + 1] = string.format(
                            "  %s / %s %s pos=%d,%d size=%dx%d "
                            .. "color=%.2f,%.2f,%.2f transp=%.2f%s",
                            guiName, desc.ClassName, desc.Name,
                            pos.X, pos.Y, size.X, size.Y,
                            c and c.R or 0, c and c.G or 0,
                            c and c.B or 0,
                            desc.BackgroundTransparency or 0, txt)
                    end
                end
            end
        end
    end
    lines[#lines + 1] = "Cast aprendido:"
    for name, args in pairs(learnedCast) do
        local parts = {}
        for i, a in ipairs(args) do
            parts[i] = type(a) .. "=" .. tostring(a)
        end
        lines[#lines + 1] = "  " .. name .. "("
            .. table.concat(parts, ", ") .. ")"
    end
    lines[#lines + 1] = "leaderstats: " .. leaderText()
    local text = table.concat(lines, "\n")
    print(text)
    if type(setclipboard) == "function" then
        pcall(setclipboard, text)
        return "Diagnostico copiado, pegamelo en el chat"
    end
    return "Diagnostico en la consola (F9)"
end

-- ---------- pesca perfecta (barra TAP TO CAST) ----------
local CAST_GUIS = { "CastGui", "CastScreenOver", "CastScreenUnder" }
local castCache = nil

local function castObjects()
    local out = {}
    for _, guiName in ipairs(CAST_GUIS) do
        local guiObj = playerGui:FindFirstChild(guiName)
        if guiObj then
            for _, desc in ipairs(guiObj:GetDescendants()) do
                if desc:IsA("GuiObject") and isShown(desc) then
                    local ok, pos, size = pcall(function()
                        return desc.AbsolutePosition, desc.AbsoluteSize
                    end)
                    if ok and pos and size and size.X > 2 and size.Y > 2 then
                        out[#out + 1] = { inst = desc, pos = pos, size = size }
                    end
                end
            end
        end
    end
    return out
end

-- La barra es un contenedor con segmentos de colores apilados
-- (verde arriba = +21). Se arma desde los segmentos alineados.
local function scanCastBar()
    local objs = castObjects()
    local columns = {}
    for _, o in ipairs(objs) do
        local t = o.inst.BackgroundTransparency
        if (type(t) ~= "number" or t < 0.6)
            and not o.inst:IsA("TextLabel")
            and not o.inst:IsA("TextButton")
            and o.size.X >= 18 and o.size.X <= 140
            and o.size.Y >= 18 and o.size.Y <= 260 then
            local key = math.floor(o.pos.X / 8) .. ":"
                .. math.floor(o.size.X / 8)
            columns[key] = columns[key] or {}
            table.insert(columns[key], o)
        end
    end
    local barTop, barBottom, barLeft, barRight = nil, nil, nil, nil
    local topSeg, bottomSeg = nil, nil
    for _, col in pairs(columns) do
        if #col >= 3 then
            table.sort(col, function(a, b) return a.pos.Y < b.pos.Y end)
            local top, bottom = col[1], col[#col]
            local h = (bottom.pos.Y + bottom.size.Y) - top.pos.Y
            if h >= 160 and (not barTop or h > barBottom - barTop) then
                barTop, barBottom = top.pos.Y, bottom.pos.Y + bottom.size.Y
                barLeft, barRight = top.pos.X, top.pos.X + top.size.X
                topSeg, bottomSeg = top.inst, bottom.inst
            end
        end
    end
    if not barTop then
        for _, o in ipairs(objs) do
            if not o.inst:IsA("TextLabel")
                and o.size.Y >= 160 and o.size.X >= 18
                and o.size.X <= 140 and o.size.Y > o.size.X * 2.5 then
                if not barTop or o.size.Y > barBottom - barTop then
                    barTop, barBottom = o.pos.Y, o.pos.Y + o.size.Y
                    barLeft, barRight = o.pos.X, o.pos.X + o.size.X
                    topSeg, bottomSeg = o.inst, o.inst
                end
            end
        end
    end
    if not barTop then return nil end
    local barH = barBottom - barTop
    local barW = barRight - barLeft
    local greenFrac = 0.18
    if topSeg and bottomSeg and topSeg ~= bottomSeg then
        local ok, ts = pcall(function() return topSeg.AbsoluteSize end)
        if ok and ts and ts.Y > 0 then
            greenFrac = math.clamp(ts.Y / barH, 0.08, 0.35)
        end
    end
    -- Marcador: franja blanca ancha y bajita que cruza la barra.
    local marker, markerScore = nil, -1
    for _, o in ipairs(objs) do
        local centerY = o.pos.Y + o.size.Y * 0.5
        local overlapX = o.pos.X < barRight
            and (o.pos.X + o.size.X) > barLeft
        local t = o.inst.BackgroundTransparency
        if overlapX and (type(t) ~= "number" or t < 0.9)
            and not o.inst:IsA("TextLabel")
            and not o.inst:IsA("TextButton")
            and o.size.X >= math.max(36, barW * 0.6)
            and o.size.Y >= 3 and o.size.Y <= 40
            and centerY >= barTop - 10 and centerY <= barBottom + 10 then
            local name = o.inst.Name:lower()
            local c = o.inst.BackgroundColor3
            local white = c and c.R > 0.75 and c.G > 0.75 and c.B > 0.75
            local named = name:find("marker", 1, true)
                or name:find("needle", 1, true)
                or name:find("cursor", 1, true)
                or name:find("indicator", 1, true)
                or name:find("arrow", 1, true)
                or name:find("line", 1, true)
            if white or named then
                local score = o.size.X + (named and 1000 or 0)
                    + (white and 500 or 0)
                if score > markerScore then
                    marker, markerScore = o, score
                end
            end
        end
    end
    if not marker then return nil end
    castCache = { topSeg = topSeg, bottomSeg = bottomSeg,
        marker = marker.inst, greenFrac = greenFrac }
    return castCache
end

local function readCast()
    local c = castCache
    if not c or not c.topSeg.Parent or not c.marker.Parent
        or not isShown(c.topSeg) or not isShown(c.marker) then
        castCache = nil
        c = scanCastBar()
        if not c then return nil end
    end
    local ok, tp, bp, bs, mp, ms = pcall(function()
        return c.topSeg.AbsolutePosition,
            c.bottomSeg.AbsolutePosition, c.bottomSeg.AbsoluteSize,
            c.marker.AbsolutePosition, c.marker.AbsoluteSize
    end)
    if not ok or not tp then
        castCache = nil
        return nil
    end
    local barH = (bp.Y + bs.Y) - tp.Y
    if barH < 80 then
        castCache = nil
        return nil
    end
    return mp.Y + ms.Y * 0.5, tp.Y, barH, c.greenFrac
end

-- Espera a que el marcador llegue HASTA ARRIBA (centro del
-- segmento verde, el +21) y toca una sola vez.
local function waitPerfectCast()
    local deadline = os.clock() + 8
    local prevCenter, prevTime = nil, nil
    local sawBar = false
    while state.autoFarm and os.clock() < deadline do
        local center, barTop, barH, greenFrac = readCast()
        if not center then
            if sawBar then return true end
            task.wait()
        else
            sawBar = true
            local now = os.clock()
            local greenBottom = barTop + barH * greenFrac
            local target = barTop + barH * greenFrac * 0.5
            local vel = 0
            if prevCenter and prevTime and now > prevTime then
                vel = (center - prevCenter) / (now - prevTime)
            end
            local predicted = center + vel * 0.05
            local fire = (vel < -20 and predicted <= target)
                or center <= greenBottom
            if fire then
                tapScreen()
                for _, guiName in ipairs(CAST_GUIS) do
                    local g = playerGui:FindFirstChild(guiName)
                    if g then
                        for _, d in ipairs(g:GetDescendants()) do
                            if d:IsA("GuiButton") and isShown(d)
                                and d.AbsoluteSize.X > 200
                                and d.AbsoluteSize.Y > 200 then
                                fireButton(d)
                            end
                        end
                    end
                end
                sessionPerfect = sessionPerfect + 1
                setStatus("Perfect cast bro, hasta arriba (+21)")
                castCache = nil
                local gone = os.clock() + 3
                while os.clock() < gone do
                    if not readCast() then break end
                    castCache = nil
                    task.wait(0.08)
                end
                castCache = nil
                return true
            end
            prevCenter, prevTime = center, now
            task.wait()
        end
    end
    return false
end

-- Saltar pantalla de captura (Continue/Claim/Collect), nunca
-- vender/comprar.
local function skipCatchScreen()
    local words = { "continue", "continuar", "collect", "claim",
        "reclamar", "close", "cerrar", "ok" }
    for _, desc in ipairs(playerGui:GetDescendants()) do
        if desc:IsA("GuiButton") and desc.Visible then
            local text = tostring(desc.Text or ""):lower()
            local bad = text:find("sell", 1, true)
                or text:find("vender", 1, true)
                or text:find("buy", 1, true)
                or text:find("comprar", 1, true)
                or text:find("robux", 1, true)
            if not bad then
                for _, w in ipairs(words) do
                    if text:find(w, 1, true) then
                        fireButton(desc)
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function equipRod()
    local char, hum = characterParts()
    if not char or not hum then return end
    if char:FindFirstChildOfClass("Tool") then return end
    local pack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if pack then
        for _, tool in ipairs(pack:GetChildren()) do
            if tool:IsA("Tool") then
                pcall(function() hum:EquipTool(tool) end)
                return
            end
        end
    end
end

-- ---------- cast por remotes (sin tap en la barra) ----------
-- Otros scripts (Reef/Tora "Instant Cast", Arsenic/Soraness
-- "Perfect Cast") no tocan la barra: mandan el cast directo.
-- Remotes reales del diagnostico de Brandon: CastBegin (RF),
-- CastEnd (RE), Cast (RF), ClaimCatch (RF), PlayerCast (RE).
local castVariant = 0
local function sendRemote(name, ...)
    sendingRemote = true
    local ok, res = invokeRemote(name, ...)
    sendingRemote = false
    return ok, res
end

local function barGone()
    castCache = nil
    return readCast() == nil
end

-- Termina un cast ya empezado mandando perfecto (1 = arriba).
local function remoteFinish()
    if learnedCast.CastEnd then
        sendRemote("CastEnd", table.unpack(learnedCast.CastEnd))
        task.wait(0.3)
        if barGone() then return true end
    end
    if learnedCast.Cast then
        sendRemote("Cast", table.unpack(learnedCast.Cast))
        task.wait(0.3)
        if barGone() then return true end
    end
    sendRemote("CastEnd", 1)
    task.wait(0.3)
    if barGone() then return true end
    sendRemote("Cast", 1)
    task.wait(0.3)
    if barGone() then return true end
    sendRemote("Cast", 1, true)
    task.wait(0.3)
    return barGone()
end

-- Cast completo por remotes. Rota variantes hasta que una
-- jale; el status dice cual, para ajustar con su prueba.
local function remoteCast()
    castVariant = castVariant + 1
    local v = ((castVariant - 1) % 4) + 1
    if v == 1 then
        sendRemote("CastBegin")
        task.wait(0.25)
        if readCast() then
            task.wait(0.7)
            if remoteFinish() then
                sendRemote("ClaimCatch")
                return true
            end
            return false
        end
        sendRemote("Cast", 1)
    elseif v == 2 then
        sendRemote("Cast", 1, true)
    elseif v == 3 then
        sendRemote("CastBegin", 1)
        task.wait(0.9)
        sendRemote("CastEnd", 1)
    else
        sendRemote("Cast", 100, true)
    end
    task.wait(0.6)
    if readCast() then
        if remoteFinish() then
            sendRemote("ClaimCatch")
            return true
        end
        return false
    end
    local ok, res = sendRemote("ClaimCatch")
    if skipCatchScreen() then return true end
    return ok and res ~= nil and res ~= false
end

-- Un cast completo. Si no pasa nada, regresa al ledge.
local function fishOnce()
    equipRod()
    if skipCatchScreen() then
        sessionCatches = sessionCatches + 1
        task.wait(0.4)
        return true
    end
    if readCast() then
        if remoteFinish() then
            sendRemote("ClaimCatch")
            sessionPerfect = sessionPerfect + 1
            sessionCatches = sessionCatches + 1
            setStatus("Perfecto por remote bro, sin tap")
        elseif waitPerfectCast() then
            sessionCatches = sessionCatches + 1
        end
        task.wait(0.4)
        return true
    end
    if remoteCast() then
        sessionPerfect = sessionPerfect + 1
        sessionCatches = sessionCatches + 1
        setStatus("Perfecto por remote bro, sin tap")
        task.wait(0.4)
        return true
    end
    tapScreen()
    task.wait(0.35)
    if readCast() then
        if waitPerfectCast() then
            sessionCatches = sessionCatches + 1
        end
        task.wait(0.4)
        return true
    end
    for _, guiName in ipairs(CAST_GUIS) do
        local g = playerGui:FindFirstChild(guiName)
        if g then
            for _, d in ipairs(g:GetDescendants()) do
                if d:IsA("TextLabel") and isShown(d)
                    and d.Text:upper():find("TAP TO CAST", 1, true) then
                    task.wait(0.85)
                    tapScreen()
                    setStatus("Tap por tiempo bro (barra no leida)")
                    task.wait(0.4)
                    return true
                end
            end
        end
    end
    farmStatus = "Regresando al ledge..."
    teleportTo(FISH_POS)
    task.wait(1)
    return false
end

local function trainFor(seconds)
    if seconds <= 0 then return end
    local untilTrain = os.clock() + seconds
    while state.autoFarm and os.clock() < untilTrain do
        callRemote("StartTraining")
        callRemote("DoubleRep")
        pcall(triggerX2)
        task.wait(3)
    end
    callRemote("StopTraining")
end

-- ---------- plantilla principal STAR BABY ----------
local old = playerGui:FindFirstChild("StarBabyFish")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyFish"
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
    return mk("UICorner", parent,
        { CornerRadius = UDim.new(0, radius or 12) })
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

-- Mismo tamano que el scrip principal: 820x460 max, 88% x 84%.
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

do
    local function snapMain(center)
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        if type(vp.X) ~= "number" or type(vp.Y) ~= "number" then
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
local subLbl = label(sidebar, "SCRIPTS", 11, true,
    Color3.fromRGB(190, 190, 190))
subLbl.Position = UDim2.new(0, 44, 0, 32)
subLbl.Size = UDim2.new(1, -46, 0, 14)
local gameLbl = label(sidebar, "Fish for Secret Animals", 11, false,
    Color3.fromRGB(170, 170, 170))
gameLbl.Position = UDim2.new(0, 44, 0, 46)
gameLbl.Size = UDim2.new(1, -50, 0, 14)
mk("Frame", sidebar, {
    Position = UDim2.new(0, 10, 0, 64),
    Size = UDim2.new(1, -20, 0, 1),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
})

local pages, navButtons = {}, {}
local navNames = { "Inicio", "Auto Farm", "Animales", "Mejoras",
    "Admin", "Eventos" }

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
local sectionLbl = label(nav, "MAIN", 10, true,
    Color3.fromRGB(120, 120, 125))
sectionLbl.Position = UDim2.new(0, 12, 0, 4)
sectionLbl.Size = UDim2.new(1, -22, 0, 14)
local commName = label(sidebar, LocalPlayer.Name, 11, true)
commName.Position = UDim2.new(0, 12, 1, -36)
commName.Size = UDim2.new(1, -24, 0, 14)
local commSub = label(sidebar, "Free", 9, true,
    Color3.fromRGB(150, 190, 255))
commSub.Position = UDim2.new(0, 12, 1, -20)
commSub.Size = UDim2.new(1, -24, 0, 14)

local content = mk("Frame", main, {
    Position = UDim2.new(0.19, 0, 0, 0),
    Size = UDim2.new(0.81, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})

local title = label(content, "Fish for Secret Animals", 16, true)
title.Position = UDim2.new(0, 18, 0, 14)
title.Size = UDim2.new(1, -90, 0, 22)
local status = label(content, "STAR BABY", 11, false,
    Color3.fromRGB(200, 200, 200))
status.Position = UDim2.new(0, 18, 0, 36)
status.Size = UDim2.new(1, -90, 0, 14)
statusCallback = function(text) status.Text = text end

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
    for key in pairs(state) do state[key] = false end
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
        main.Position = UDim2.new(0, math.floor(x + 0.5), 0,
            math.floor(y + 0.5))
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
        btn.BackgroundTransparency = pageName == name and 0 or 1
    end
    title.Text = name == "Inicio" and "Fish for Secret Animals" or name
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
    local d = label(frame, desc, 11, false,
        Color3.fromRGB(185, 185, 185))
    d.Position = UDim2.new(0, 12, 0, 28)
    d.Size = UDim2.new(1, -100, 0, 38)
    d.TextWrapped = true
    d.TextTruncate = Enum.TextTruncate.None
    d.TextYAlignment = Enum.TextYAlignment.Top
    return frame, d
end

local function sideButton(frame, text)
    local btn = mk("TextButton", frame, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 76, 0, 32),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        Text = text,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(0, 0, 0),
        TextTruncate = Enum.TextTruncate.AtEnd,
        BorderSizePixel = 0,
    })
    corner(btn, 9)
    return btn
end

local function action(page, heading, desc, buttonText, fn)
    local frame = card(page, heading, desc)
    local btn = sideButton(frame, buttonText)
    btn.MouseButton1Click:Connect(function()
        task.spawn(function()
            local result = fn()
            if type(result) == "string" then setStatus(result) end
        end)
    end)
    return btn
end

-- Toggle ON/OFF: arranca solo si su estado inicial es ON.
local function toggle(page, heading, desc, key, loopFn)
    local frame = card(page, heading, desc)
    local btn = sideButton(frame, state[key] and "ON" or "OFF")
    local function paint()
        btn.Text = state[key] and "ON" or "OFF"
        btn.BackgroundColor3 = state[key]
            and Color3.fromRGB(255, 255, 255)
            or Color3.fromRGB(45, 45, 50)
        btn.TextColor3 = state[key]
            and Color3.fromRGB(0, 0, 0)
            or Color3.fromRGB(255, 255, 255)
    end
    paint()
    btn.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        paint()
        setStatus(heading .. ": " .. (state[key] and "ON" or "OFF"))
        if state[key] and loopFn then task.spawn(loopFn) end
    end)
    if state[key] and loopFn then task.spawn(loopFn) end
    return btn
end

local function stepper(page, heading, desc, key, minV, maxV, step, suffix)
    local frame = card(page, heading, desc)
    local value = label(frame, tostring(cfg[key]) .. (suffix or ""), 14, true)
    value.AnchorPoint = Vector2.new(1, 0.5)
    value.Position = UDim2.new(1, -10, 0.5, 0)
    value.Size = UDim2.new(0, 44, 0, 32)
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
            cfg[key] = math.clamp(cfg[key] + delta, minV, maxV)
            value.Text = tostring(cfg[key]) .. (suffix or "")
        end)
    end
    stepBtn("-", -96, -step)
    stepBtn("+", -56, step)
end

-- ---------- Inicio ----------
local gameCard = card(pages.Inicio, "Fish for Secret Animals",
    "Auto Farm pesca perfecto y entrena solo. Todo automatico, sin pulsar cada vez.", 84)
local gamePhoto = mk("ImageLabel", gameCard, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0, 60, 0, 60),
    BackgroundColor3 = Color3.fromRGB(32, 32, 36),
    Image = "rbxthumb://type=GameIcon&id=10774303559&w=150&h=150",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
})
corner(gamePhoto, 10)
local _, statsDesc = card(pages.Inicio, "Tus stats", "...")
local _, sessionDesc = card(pages.Inicio, "Sesion", "...")
action(pages.Inicio, "Diagnostico",
    "Copia remotes, pantallas y la barra de cast para ajustar el script.",
    "COPIAR", diagnostic)

-- ---------- Auto Farm (lo unico que pesca/entrena) ----------
local _, farmDesc = card(pages["Auto Farm"], "Estado", farmStatus)
toggle(pages["Auto Farm"], "Auto Farm",
    "Pesca perfecto hasta arriba (+21), equipa los mejores, entrena en tu barra y repite solo.",
    "autoFarm", function()
        while state.autoFarm and gui.Parent do
            teleportTo(FISH_POS)
            task.wait(1)
            local done = 0
            while state.autoFarm and gui.Parent
                and done < cfg.catches do
                farmStatus = "Pescando " .. (done + 1)
                    .. "/" .. cfg.catches
                if fishOnce() then
                    done = done + 1
                    if state.sellExtras
                        and done % math.max(1, cfg.sellEvery) == 0 then
                        callRemote("FillPen")
                        task.wait(1)
                        callRemote("SellAll")
                    end
                end
            end
            if not state.autoFarm then break end
            callRemote("FillPen")
            if cfg.trainSec > 0 then
                farmStatus = "Entrenando " .. cfg.trainSec .. "s"
                trainFor(cfg.trainSec)
                callRemote("FillPen")
            end
        end
        farmStatus = "Auto Farm apagado"
    end)
stepper(pages["Auto Farm"], "Capturas antes de entrenar",
    "Cuantas capturas pesca antes de ir a pull-ups.",
    "catches", 1, 100, 1)
stepper(pages["Auto Farm"], "Entrenar por",
    "Segundos en tu barra cada ciclo. En 0 solo pesca.",
    "trainSec", 0, 300, 5, "s")
toggle(pages["Auto Farm"], "Vender extras",
    "Cada N capturas equipa tus mejores y vende los extras. Los del corral quedan.",
    "sellExtras", nil)
stepper(pages["Auto Farm"], "Vender cada",
    "Capturas entre cada venta de extras.", "sellEvery", 5, 200, 5)
toggle(pages["Auto Farm"], "Anti-AFK",
    "Que no te saque el juego mientras farmeas solo.",
    "antiAfk", function()
        while state.antiAfk and gui.Parent do
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end)
            task.wait(60)
        end
    end)

-- ---------- Animales ----------
toggle(pages.Animales, "Equipar los mejores automatico",
    "Llena tu corral con tus animales mas fuertes, solo.",
    "autoEquip", function()
        while state.autoEquip and gui.Parent do
            callRemote("FillPen")
            task.wait(10)
        end
    end)
toggle(pages.Animales, "Hatch automatico",
    "Abre huevos solo cuando el boton Hatch este visible. Nunca Insta ni Robux.",
    "autoHatch", function()
        while state.autoHatch and gui.Parent do
            hatchOnce()
            task.wait(10)
        end
    end)

-- ---------- Mejoras ----------
toggle(pages.Mejoras, "Mejorar corral y barra automatico",
    "Compra la mejora en cuanto te alcance el Cash, sin pulsar.",
    "autoUpgrade", function()
        while state.autoUpgrade and gui.Parent do
            callRemote("BuyTier", "Pen")
            task.wait(1)
            callRemote("BuyTier", "Bar")
            task.wait(8)
        end
    end)
toggle(pages.Mejoras, "x2 Entrenamiento automatico",
    "Activa el x2 de pull-ups solo cuando aparezca.",
    "autoX2", function()
        while state.autoX2 and gui.Parent do
            callRemote("DoubleRep")
            pcall(triggerX2)
            task.wait(5)
        end
    end)
toggle(pages.Mejoras, "Comprar caña automatico",
    "Compra caña con Cash si la tienda esta abierta. Nunca Robux.",
    "autoBuyRod", function()
        while state.autoBuyRod and gui.Parent do
            buyOnce({ "rod", "caña", "cana" })
            task.wait(20)
        end
    end)
toggle(pages.Mejoras, "Comprar carnada automatico",
    "Compra carnada con Cash si la tienda esta abierta. Nunca Robux.",
    "autoBuyBait", function()
        while state.autoBuyBait and gui.Parent do
            buyOnce({ "bait", "carnada", "worm" })
            task.wait(20)
        end
    end)

-- ---------- Admin ----------
local _, adminDesc = card(pages.Admin, "Admin ahora", "Revisando...")
toggle(pages.Admin, "Avisarme cuando empiece",
    "Te avisa en pantalla en cuanto salga el letrero del admin.",
    "adminAlert", function()
        local last = ""
        while state.adminAlert and gui.Parent do
            local text = visibleSummary(ADMIN_GUIS, "")
            if text ~= "" and text ~= last then
                setStatus("Admin bro: " .. text)
                pcall(function()
                    StarterGui:SetCore("SendNotification", {
                        Title = "STAR BABY",
                        Text = "Admin: " .. text,
                        Duration = 6,
                    })
                end)
            end
            last = text
            task.wait(3)
        end
    end)

-- ---------- Eventos ----------
local _, eventDesc = card(pages.Eventos, "Evento ahora", "Revisando...")
toggle(pages.Eventos, "Reclamar todo automatico",
    "Reclama diaria, offline, regalos, index y eventos solo. Nunca compra nada.",
    "autoClaim", function()
        while state.autoClaim and gui.Parent do
            claimOnce()
            task.wait(15)
        end
    end)
action(pages.Eventos, "Canjear codigos",
    "Envia los 13 codigos activos. Cada uno una vez por cuenta.",
    "CANJEAR", redeemCodes)

-- Textos en vivo, un solo loop.
task.spawn(function()
    while gui.Parent do
        statsDesc.Text = leaderText()
        sessionDesc.Text = "Perfect casts " .. sessionPerfect
            .. "  |  Capturas " .. sessionCatches
        farmDesc.Text = farmStatus
        adminDesc.Text = visibleSummary(ADMIN_GUIS,
            "Ninguno activo ahorita.")
        eventDesc.Text = visibleSummary(EVENT_GUIS,
            "Ninguno activo ahorita.")
        task.wait(1)
    end
end)

showPage("Inicio")
print("[STAR BABY] Fish for Secret Animals cargado (borrador)")
