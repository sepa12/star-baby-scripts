-- STAR BABY | Keyboard Wars (script propio, sin probar en juego)
-- Juego: encierra areas para crecer tu territorio, corta a otros jugadores,
-- junta letras y completa palabras para desbloquear teclas y sonidos.
-- Remoto verificado en payload publico legible: ReplicatedStorage.Remotes.WordEvent
--   FireServer("claim", 1|2)  y  FireServer("letter", "a".."z")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if getgenv().STARBABY_KW_CLEAN then pcall(getgenv().STARBABY_KW_CLEAN) end
local conns = {}
local state = { auto = false, antiAfk = false, velocidad = 2, enviadas = 0, ganar = false, cazar = false, esp = false, bombas = false, espia = false, espiaLog = {} }
getgenv().STARBABY_KW_CLEAN = function()
	state.auto = false
	state.antiAfk = false
	state.ganar = false
	state.cazar = false
	state.esp = false
	state.bombas = false
	state.espia = false
	for _, c in pairs(conns) do pcall(function() c:Disconnect() end) end
	table.clear(conns)
end

local remotes = ReplicatedStorage:FindFirstChild("Remotes")
local wordEvent = remotes and remotes:FindFirstChild("WordEvent")

local guiParent = playerGui
pcall(function() if gethui then guiParent = gethui() end end)
local old = guiParent:FindFirstChild("STARBABY_KW")
if old then old:Destroy() end

local BLUE = Color3.fromRGB(0, 170, 255)
local DARK = Color3.fromRGB(10, 14, 24)
local PANEL = Color3.fromRGB(16, 24, 42)
local WHITE = Color3.fromRGB(255, 255, 255)
local GRAY = Color3.fromRGB(170, 185, 205)

local function new(class, parent, props)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(parent, r)
	new("UICorner", parent, { CornerRadius = UDim.new(0, r or 10) })
end

local gui = new("ScreenGui", guiParent, { Name = "STARBABY_KW", ResetOnSpawn = false, DisplayOrder = 999 })
local win = new("Frame", gui, {
	Size = UDim2.new(0, 340, 0, 430), Position = UDim2.new(0.5, -170, 0.5, -215),
	BackgroundColor3 = DARK, BorderSizePixel = 0, Active = true,
})
corner(win, 14)
new("UIStroke", win, { Color = BLUE, Thickness = 2 })

local title = new("Frame", win, { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = PANEL, BorderSizePixel = 0 })
corner(title, 14)
new("Frame", title, { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = PANEL, BorderSizePixel = 0 })
new("ImageLabel", title, {
	Size = UDim2.new(0, 34, 0, 34), Position = UDim2.new(0, 8, 0.5, -17),
	BackgroundTransparency = 1, Image = "rbxassetid://133893797792932",
})
new("TextLabel", title, {
	Size = UDim2.new(1, -130, 1, 0), Position = UDim2.new(0, 48, 0, 0), BackgroundTransparency = 1,
	Text = "STAR BABY\nKeyboard Wars", TextColor3 = WHITE, TextSize = 14,
	Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
})
local minBtn = new("TextButton", title, {
	Size = UDim2.new(0, 34, 0, 30), Position = UDim2.new(1, -80, 0.5, -15),
	BackgroundColor3 = DARK, Text = "—", TextColor3 = WHITE, TextSize = 16, Font = Enum.Font.GothamBold, BorderSizePixel = 0,
})
corner(minBtn, 8)
local closeBtn = new("TextButton", title, {
	Size = UDim2.new(0, 34, 0, 30), Position = UDim2.new(1, -42, 0.5, -15),
	BackgroundColor3 = Color3.fromRGB(180, 40, 40), Text = "X", TextColor3 = WHITE, TextSize = 14, Font = Enum.Font.GothamBold, BorderSizePixel = 0,
})
corner(closeBtn, 8)

-- arrastrar
local dragging, dragStart, winStart = false, nil, nil
conns[#conns + 1] = title.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging, dragStart, winStart = true, i.Position, win.Position
	end
end)
conns[#conns + 1] = UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)
conns[#conns + 1] = UserInputService.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		win.Position = UDim2.new(winStart.X.Scale, winStart.X.Offset + d.X, winStart.Y.Scale, winStart.Y.Offset + d.Y)
	end
end)

local floatBtn = new("ImageButton", gui, {
	Size = UDim2.new(0, 56, 0, 56), Position = UDim2.new(0, 16, 0.5, -28),
	BackgroundColor3 = DARK, Image = "rbxassetid://133893797792932", Visible = false, BorderSizePixel = 0,
})
corner(floatBtn, 28)
new("UIStroke", floatBtn, { Color = BLUE, Thickness = 2 })
conns[#conns + 1] = minBtn.MouseButton1Click:Connect(function() win.Visible = false; floatBtn.Visible = true end)
conns[#conns + 1] = floatBtn.MouseButton1Click:Connect(function() win.Visible = true; floatBtn.Visible = false end)
conns[#conns + 1] = closeBtn.MouseButton1Click:Connect(function()
	getgenv().STARBABY_KW_CLEAN()
	gui:Destroy()
end)

local body = new("ScrollingFrame", win, {
	Size = UDim2.new(1, -20, 1, -62), Position = UDim2.new(0, 10, 0, 54),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
	CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
new("UIListLayout", body, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })

local status = new("TextLabel", body, {
	Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = PANEL, BorderSizePixel = 0,
	Text = wordEvent and "Remoto WordEvent encontrado. Listo." or "No se encontro WordEvent. Usa el diagnostico.",
	TextColor3 = WHITE, TextSize = 13, Font = Enum.Font.Gotham, TextWrapped = true,
})
corner(status, 10)

local function button(text, color)
	local b = new("TextButton", body, {
		Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = color or PANEL, BorderSizePixel = 0,
		Text = text, TextColor3 = WHITE, TextSize = 14, Font = Enum.Font.GothamBold, TextWrapped = true,
	})
	corner(b, 10)
	new("UIStroke", b, { Color = BLUE, Thickness = 1 })
	return b
end
local function label(text)
	return new("TextLabel", body, {
		Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = text,
		TextColor3 = GRAY, TextSize = 12, Font = Enum.Font.Gotham, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
end

local LETTERS = {}
for i = 97, 122 do LETTERS[#LETTERS + 1] = string.char(i) end

local function fire(...)
	if not wordEvent then status.Text = "Sin WordEvent: no se puede enviar." return false end
	local ok = pcall(function(...) wordEvent:FireServer(...) end, ...)
	if ok then state.enviadas = state.enviadas + 1 end
	return ok
end

local autoBtn = button("AUTO PALABRAS: OFF")
local function autoLoop()
	while state.auto do
		for _ = 1, state.velocidad do
			if not state.auto then break end
			task.spawn(function()
				fire("claim", 1)
				fire("claim", 2)
				for _, letter in ipairs(LETTERS) do
					if not state.auto then break end
					fire("letter", letter)
				end
			end)
		end
		if not state.ganar and not state.cazar then status.Text = "Auto palabras activo | envios: " .. state.enviadas .. " | velocidad x" .. state.velocidad end
		task.wait(0.15)
	end
end
conns[#conns + 1] = autoBtn.MouseButton1Click:Connect(function()
	state.auto = not state.auto
	autoBtn.Text = state.auto and "AUTO PALABRAS: ON" or "AUTO PALABRAS: OFF"
	autoBtn.BackgroundColor3 = state.auto and Color3.fromRGB(0, 110, 60) or PANEL
	if state.auto then task.spawn(autoLoop) else status.Text = "Auto palabras detenido. Envios: " .. state.enviadas end
end)

local speedBtn = button("VELOCIDAD: x2 (toca para cambiar)")
conns[#conns + 1] = speedBtn.MouseButton1Click:Connect(function()
	state.velocidad = state.velocidad >= 8 and 1 or state.velocidad * 2
	speedBtn.Text = "VELOCIDAD: x" .. state.velocidad .. " (toca para cambiar)"
end)
label("Empieza en x2. Si el juego te saca o no cuenta, baja la velocidad.")

local onceBtn = button("ENVIAR LETRAS A-Z UNA VEZ")
conns[#conns + 1] = onceBtn.MouseButton1Click:Connect(function()
	fire("claim", 1); fire("claim", 2)
	for _, letter in ipairs(LETTERS) do fire("letter", letter) end
	status.Text = "Letras A-Z enviadas una vez. Envios: " .. state.enviadas
end)

local claimBtn = button("RECLAMAR PALABRA (claim 1 y 2)")
conns[#conns + 1] = claimBtn.MouseButton1Click:Connect(function()
	fire("claim", 1); fire("claim", 2)
	status.Text = "Reclamo enviado."
end)

local afkBtn = button("ANTI-AFK: OFF")
conns[#conns + 1] = afkBtn.MouseButton1Click:Connect(function()
	state.antiAfk = not state.antiAfk
	afkBtn.Text = state.antiAfk and "ANTI-AFK: ON" or "ANTI-AFK: OFF"
	if state.antiAfk then
		task.spawn(function()
			while state.antiAfk do
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new())
				end)
				task.wait(60)
			end
		end)
	end
end)

local function humanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end
local speedPlayerBtn = button("VELOCIDAD JUGADOR: 16 / 32 / 50")
local speeds = { 16, 32, 50 }
local speedIdx = 1
conns[#conns + 1] = speedPlayerBtn.MouseButton1Click:Connect(function()
	speedIdx = speedIdx % #speeds + 1
	local h = humanoid()
	if h then h.WalkSpeed = speeds[speedIdx] end
	speedPlayerBtn.Text = "VELOCIDAD JUGADOR: " .. speeds[speedIdx]
end)


-- ===== AUTO GANAR / CAZAR / ESP / BOMBAS =====
local function rootPart()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end
local function nearestEnemy(maxDist)
	local root = rootPart()
	if not root then return nil, math.huge end
	local best, bestDist = nil, maxDist or math.huge
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and other.Character then
			local hrp = other.Character:FindFirstChild("HumanoidRootPart")
			local hum = other.Character:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				local d = (hrp.Position - root.Position).Magnitude
				if d < bestDist then best, bestDist = other, d end
			end
		end
	end
	return best, bestDist
end
local function moveTo(pos, timeout)
	local h, root = humanoid(), rootPart()
	if not h or not root then return false end
	h:MoveTo(pos)
	local start = os.clock()
	while os.clock() - start < (timeout or 6) do
		if not rootPart() then return false end
		local flat = Vector3.new(rootPart().Position.X - pos.X, 0, rootPart().Position.Z - pos.Z)
		if flat.Magnitude < 4 then return true end
		task.wait(0.1)
	end
	return false
end
local function setAutoPalabras(on)
	if on and not state.auto then autoBtn.MouseButton1Click:Fire() end
end


-- ESP primero: AUTO GANAR lo prende solo
local espBtn = button("ESP JUGADORES: OFF")
local espObjects = {}
local function clearEsp()
	for _, o in pairs(espObjects) do pcall(function() o:Destroy() end) end
	table.clear(espObjects)
end
local function setEsp(on)
	if state.esp == on then return end
	state.esp = on
	espBtn.Text = on and "ESP JUGADORES: ON" or "ESP JUGADORES: OFF"
	if not on then clearEsp() return end
	task.spawn(function()
		while state.esp do
			clearEsp()
			local root = rootPart()
			for _, other in ipairs(Players:GetPlayers()) do
				if other ~= player and other.Character and other.Character:FindFirstChild("HumanoidRootPart") then
					local hl = Instance.new("Highlight")
					hl.FillColor = Color3.fromRGB(255, 60, 60)
					hl.OutlineColor = WHITE
					hl.FillTransparency = 0.5
					hl.Parent = other.Character
					espObjects[#espObjects + 1] = hl
					local bb = Instance.new("BillboardGui")
					bb.Size = UDim2.new(0, 160, 0, 30)
					bb.StudsOffset = Vector3.new(0, 3.5, 0)
					bb.AlwaysOnTop = true
					bb.Adornee = other.Character.HumanoidRootPart
					bb.Parent = gui
					local dist = root and math.floor((other.Character.HumanoidRootPart.Position - root.Position).Magnitude) or 0
					local tl = Instance.new("TextLabel")
					tl.Size = UDim2.new(1, 0, 1, 0)
					tl.BackgroundTransparency = 1
					tl.Text = other.Name .. " | " .. dist
					tl.TextColor3 = WHITE
					tl.TextStrokeTransparency = 0
					tl.Font = Enum.Font.GothamBold
					tl.TextSize = 14
					tl.Parent = bb
					espObjects[#espObjects + 1] = bb
				end
			end
			task.wait(0.5)
		end
		clearEsp()
	end)
end
conns[#conns + 1] = espBtn.MouseButton1Click:Connect(function() setEsp(not state.esp) end)

-- Persecucion directa: sin rectangulos locos.
-- Lejos: corre directo al mas cercano. Cerca (<14): lo rodea en circulo
-- para cruzarse en su linea. Sin gente: cuadradito seguro de 15 y a casa.
local function huntStep(activeKey, speed)
	local enemy, dist = nearestEnemy()
	local h, root = humanoid(), rootPart()
	if not h or not root or h.Health <= 0 then task.wait(1) return end
	h.WalkSpeed = speed
	if enemy and enemy.Character and enemy.Character:FindFirstChild("HumanoidRootPart") then
		local hrp = enemy.Character.HumanoidRootPart
		if dist > 14 then
			status.Text = "Objetivo: " .. enemy.Name .. " | distancia " .. math.floor(dist) .. " | yendo directo a el"
			h:MoveTo(hrp.Position)
			task.wait(0.35)
		else
			status.Text = "Objetivo: " .. enemy.Name .. " | distancia " .. math.floor(dist) .. " | rodeandolo para cortarle la linea"
			local angle = os.clock() * 2.2
			local orbit = hrp.Position + Vector3.new(math.cos(angle) * 10, 0, math.sin(angle) * 10)
			h:MoveTo(orbit)
			task.wait(0.25)
		end
	else
		status.Text = "Sin jugadores: cuadradito seguro de 15 y regreso a casa."
		local home = root.Position
		local pts = { Vector3.new(15,0,0), Vector3.new(15,0,15), Vector3.new(0,0,15), Vector3.new(0,0,0) }
		for _, d in ipairs(pts) do
			if not state[activeKey] then break end
			local e = nearestEnemy()
			if e then break end
			moveTo(home + d, 4)
		end
		task.wait(0.3)
	end
end

local ganarBtn = button("AUTO GANAR (todo solo): OFF", Color3.fromRGB(0, 90, 50))
conns[#conns + 1] = ganarBtn.MouseButton1Click:Connect(function()
	state.ganar = not state.ganar
	ganarBtn.Text = state.ganar and "AUTO GANAR (todo solo): ON" or "AUTO GANAR (todo solo): OFF"
	if not state.ganar then status.Text = "Auto ganar detenido." return end
	setEsp(true)
	setAutoPalabras(true)
	task.spawn(function()
		while state.ganar do huntStep("ganar", 40) end
	end)
end)
label("AUTO GANAR: prende ESP solo, busca al jugador mas cercano y va directo a el. De cerca lo rodea para cortarle la linea. Sin gente, cuadradito seguro de 15.")

local irBtn = button("IR AL MAS CERCANO", Color3.fromRGB(110, 40, 40))
conns[#conns + 1] = irBtn.MouseButton1Click:Connect(function()
	setEsp(true)
	local enemy, dist = nearestEnemy()
	local h = humanoid()
	if enemy and h and enemy.Character and enemy.Character:FindFirstChild("HumanoidRootPart") then
		h.WalkSpeed = 50
		status.Text = "Yendo a " .. enemy.Name .. " | distancia " .. math.floor(dist)
		h:MoveTo(enemy.Character.HumanoidRootPart.Position)
	else
		status.Text = "No hay jugadores para ir."
	end
end)

local cazarBtn = button("CAZAR / CORTAR LINEAS: OFF", Color3.fromRGB(110, 40, 40))
conns[#conns + 1] = cazarBtn.MouseButton1Click:Connect(function()
	state.cazar = not state.cazar
	cazarBtn.Text = state.cazar and "CAZAR / CORTAR LINEAS: ON" or "CAZAR / CORTAR LINEAS: OFF"
	if not state.cazar then status.Text = "Cazar detenido." return end
	setEsp(true)
	task.spawn(function()
		while state.cazar do huntStep("cazar", 50) end
	end)
end)
label("CAZAR: mismo objetivo, el mas cercano. Lejos va directo, de cerca lo rodea. Tu linea tambien queda expuesta.")

local function findBombTool()
	local containers = { player:FindFirstChild("Backpack"), player.Character }
	for _, c in ipairs(containers) do
		if c then
			for _, item in ipairs(c:GetChildren()) do
				if item:IsA("Tool") then
					local n = string.lower(item.Name)
					if string.find(n, "bomb") or string.find(n, "bomba") or string.find(n, "tnt") or string.find(n, "explos") or string.find(n, "nuke") then
						return item
					end
				end
			end
		end
	end
	return nil
end
local bombasBtn = button("AUTO BOMBAS: OFF")
conns[#conns + 1] = bombasBtn.MouseButton1Click:Connect(function()
	state.bombas = not state.bombas
	bombasBtn.Text = state.bombas and "AUTO BOMBAS: ON" or "AUTO BOMBAS: OFF"
	if not state.bombas then return end
	task.spawn(function()
		while state.bombas do
			local tool = findBombTool()
			local h = humanoid()
			if tool and h then
				if tool.Parent ~= player.Character then pcall(function() h:EquipTool(tool) end) task.wait(0.3) end
				pcall(function() tool:Activate() end)
				status.Text = "Bomba usada: " .. tool.Name
				task.wait(1)
			else
				status.Text = "No tienes bomba en mochila. Si el juego te da una, la uso solo. Toca ESPIA y manda el reporte."
				task.wait(2)
			end
		end
	end)
end)
label("BOMBAS: si traes bomba/TNT en la mochila, la equipa y la echa sola. No se encontro remoto publico de bombas.")

-- Diagnostico / espia: copia reporte para pasarselo a Brandon/Muse
local diagBtn = button("COPIAR DIAGNOSTICO", Color3.fromRGB(60, 40, 110))
conns[#conns + 1] = diagBtn.MouseButton1Click:Connect(function()
	local lines = { "STAR BABY Keyboard Wars diagnostico", "PlaceId: " .. game.PlaceId }
	lines[#lines + 1] = "WordEvent: " .. tostring(wordEvent and wordEvent:GetFullName() or "NO ENCONTRADO")
	if remotes then
		lines[#lines + 1] = "-- Remotes --"
		for _, r in ipairs(remotes:GetChildren()) do
			lines[#lines + 1] = r.ClassName .. " " .. r.Name
		end
	end
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		lines[#lines + 1] = "-- leaderstats --"
		for _, s in ipairs(stats:GetChildren()) do
			lines[#lines + 1] = s.Name .. " = " .. tostring(s.Value)
		end
	end
	lines[#lines + 1] = "-- PlayerGui --"
	for _, g in ipairs(playerGui:GetChildren()) do lines[#lines + 1] = g.ClassName .. " " .. g.Name end
	local backpack = player:FindFirstChild("Backpack")
	lines[#lines + 1] = "-- Backpack tools --"
	if backpack then for _, i in ipairs(backpack:GetChildren()) do lines[#lines + 1] = i.ClassName .. " " .. i.Name end end
	lines[#lines + 1] = "-- Character tools --"
	if player.Character then for _, i in ipairs(player.Character:GetChildren()) do if i:IsA("Tool") then lines[#lines + 1] = i.ClassName .. " " .. i.Name end end end
	lines[#lines + 1] = "-- Workspace bomb/trail/territory --"
	for _, i in ipairs(workspace:GetDescendants()) do
		local n = string.lower(i.Name)
		if string.find(n, "bomb") or string.find(n, "tnt") or string.find(n, "trail") or string.find(n, "territor") or string.find(n, "line") then
			lines[#lines + 1] = i.ClassName .. " " .. i:GetFullName()
			if #lines > 250 then break end
		end
	end
	lines[#lines + 1] = "-- Espia log --"
	for _, l in ipairs(state.espiaLog) do lines[#lines + 1] = l end
	lines[#lines + 1] = "Envios auto: " .. state.enviadas
	local report = table.concat(lines, "\n")
	if setclipboard then
		setclipboard(report)
		status.Text = "Diagnostico copiado. Pegalo en el chat."
	else
		status.Text = "Tu executor no deja copiar. Revisa la consola."
		print(report)
	end
end)


local espiaBtn = button("ESPIA REMOTOS: OFF", Color3.fromRGB(60, 40, 110))
conns[#conns + 1] = espiaBtn.MouseButton1Click:Connect(function()
	state.espia = not state.espia
	espiaBtn.Text = state.espia and "ESPIA REMOTOS: ON (juega y echa bomba)" or "ESPIA REMOTOS: OFF"
	if state.espia and hookmetamethod and getnamecallmethod then
		pcall(function()
			local oldNamecall
			oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
				local method = getnamecallmethod()
				if state.espia and (method == "FireServer" or method == "InvokeServer") then
					local args = {}
					for _, a in ipairs({ ... }) do args[#args + 1] = tostring(a) end
					table.insert(state.espiaLog, self:GetFullName() .. ":" .. method .. "(" .. table.concat(args, ", ") .. ")")
					if #state.espiaLog > 80 then table.remove(state.espiaLog, 1) end
				end
				return oldNamecall(self, ...)
			end)
		end)
		status.Text = "Espia activo: juega normal, echa una bomba y luego COPIAR DIAGNOSTICO."
	elseif state.espia then
		status.Text = "Tu executor no deja espiar remotos. Usa COPIAR DIAGNOSTICO."
	end
end)

label("Como se juega: encierra areas para crecer tu territorio, corta la linea de otros y junta letras para completar palabras.")
label("Script propio STAR BABY, sin probar todavia. Si algo no jala, toca COPIAR DIAGNOSTICO y manda el reporte.")

print("STAR BABY Keyboard Wars cargado")
