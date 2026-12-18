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
local state = { auto = false, antiAfk = false, velocidad = 2, enviadas = 0 }
getgenv().STARBABY_KW_CLEAN = function()
	state.auto = false
	state.antiAfk = false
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
	if ok then state.enviadas += 1 end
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
		status.Text = "Auto palabras activo | envios: " .. state.enviadas .. " | velocidad x" .. state.velocidad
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

label("Como se juega: encierra areas para crecer tu territorio, corta la linea de otros y junta letras para completar palabras.")
label("Script propio STAR BABY, sin probar todavia. Si algo no jala, toca COPIAR DIAGNOSTICO y manda el reporte.")

print("STAR BABY Keyboard Wars cargado")
