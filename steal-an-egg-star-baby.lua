-- STAR BABY HUB - Steal an Egg v7 (plantilla principal)
-- Hecho por STAR BABY. Sin llave.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local startTime = os.time()
local state = {}
local harvestCount = 0

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabySAEHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 460, 0, 340)
frame.Position = UDim2.new(0.5, -230, 0.5, -170)
frame.BackgroundColor3 = Color3.fromRGB(8, 18, 38)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
local fc = Instance.new("UICorner") fc.CornerRadius = UDim.new(0, 14) fc.Parent = frame
local fs = Instance.new("UIStroke") fs.Color = Color3.fromRGB(0, 170, 255) fs.Thickness = 1 fs.Transparency = 0.4 fs.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 30) title.Position = UDim2.new(0, 14, 0, 8)
title.BackgroundTransparency = 1 title.Font = Enum.Font.GothamBlack title.TextSize = 17
title.TextColor3 = Color3.fromRGB(255,255,255) title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "★ STAR BABY SCRIPTS  |  STEAL AN EGG" title.Parent = frame

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 34, 0, 26) minBtn.Position = UDim2.new(1, -46, 0, 10)
minBtn.BackgroundColor3 = Color3.fromRGB(255,255,255) minBtn.BorderSizePixel = 0
minBtn.Font = Enum.Font.GothamBlack minBtn.TextSize = 14 minBtn.TextColor3 = Color3.fromRGB(0,0,0)
minBtn.Text = "—" minBtn.Parent = frame
local mc = Instance.new("UICorner") mc.CornerRadius = UDim.new(0, 8) mc.Parent = minBtn

local tabBar = Instance.new("ScrollingFrame")
tabBar.Size = UDim2.new(0, 118, 1, -52) tabBar.Position = UDim2.new(0, 10, 0, 44)
tabBar.BackgroundTransparency = 1 tabBar.BorderSizePixel = 0 tabBar.ScrollBarThickness = 3
tabBar.CanvasSize = UDim2.new(0, 0, 0, 240) tabBar.Parent = frame

local page = Instance.new("ScrollingFrame")
page.Size = UDim2.new(1, -146, 1, -52) page.Position = UDim2.new(0, 136, 0, 44)
page.BackgroundColor3 = Color3.fromRGB(10, 26, 54) page.BorderSizePixel = 0 page.ScrollBarThickness = 3
page.CanvasSize = UDim2.new(0, 0, 0, 600) page.Parent = frame
local pc = Instance.new("UICorner") pc.CornerRadius = UDim.new(0, 10) pc.Parent = page

local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	tabBar.Visible = not minimized
	page.Visible = not minimized
	frame.Size = minimized and UDim2.new(0, 460, 0, 46) or UDim2.new(0, 460, 0, 340)
end)

local function statValue(names)
	local ls = player:FindFirstChild("leaderstats")
	for _, n in ipairs(names) do
		local v = ls and ls:FindFirstChild(n)
		if v then return tostring(v.Value) end
		local a = player:GetAttribute(n)
		if a ~= nil then return tostring(a) end
	end
	return "—"
end

local function clearPage()
	for _, c in ipairs(page:GetChildren()) do
		if not c:IsA("UICorner") then c:Destroy() end
	end
end

local y = 0
local function label(text, size, bold)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -20, 0, size and size + 10 or 24)
	l.Position = UDim2.new(0, 10, 0, y)
	l.BackgroundTransparency = 1
	l.Font = bold and Enum.Font.GothamBlack or Enum.Font.Gotham
	l.TextSize = size or 13
	l.TextColor3 = Color3.fromRGB(255,255,255)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Text = text
	l.Parent = page
	y = y + (size and size + 14 or 28)
	return l
end

local function toggle(text, key)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 36)
	btn.Position = UDim2.new(0, 10, 0, y)
	btn.BackgroundColor3 = state[key] and Color3.fromRGB(0, 140, 255) or Color3.fromRGB(14, 34, 70)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	btn.Text = text .. (state[key] and ": ON" or ": OFF")
	btn.Parent = page
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 9) c.Parent = btn
	btn.MouseButton1Click:Connect(function()
		state[key] = not state[key]
		btn.Text = text .. (state[key] and ": ON" or ": OFF")
		btn.BackgroundColor3 = state[key] and Color3.fromRGB(0, 140, 255) or Color3.fromRGB(14, 34, 70)
		btn.TextColor3 = Color3.fromRGB(255,255,255)
	end)
	y = y + 44
end

local function button(text, fn)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 36)
	btn.Position = UDim2.new(0, 10, 0, y)
	btn.BackgroundColor3 = Color3.fromRGB(255,255,255)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(0,0,0)
	btn.Text = text
	btn.Parent = page
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 9) c.Parent = btn
	btn.MouseButton1Click:Connect(fn)
	y = y + 44
end

local function root()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local pages = {}
pages["SERVIDOR"] = function()
	label("Jugador: " .. player.DisplayName .. " (@" .. player.Name .. ")", 14, true)
	label("Velocidad: " .. statValue({"Speed","Velocidad"}))
	label("Dinero: " .. statValue({"Cash","Money","Dinero","Coins"}))
	label("Renacimientos: " .. statValue({"Rebirths","Rebirth"}))
	label("Tiempo de sesión: " .. math.floor((os.time()-startTime)/60) .. " min")
	local act = {}
	for k, v in pairs(state) do if v then table.insert(act, k) end end
	label("Funciones activas: " .. (#act > 0 and table.concat(act, ", ") or "ninguna"))
	label("Evento: Trading + Krampus Castle, sábado 19 dic")
end
pages["HUEVOS"] = function()
	label("Robo de huevos", 15, true)
	toggle("Robo automático", "steal")
	toggle("Teletransporte a huevos", "tpEgg")
	button("Buscar huevos cercanos", function() showPage("HUEVOS") end)
	toggle("Traer todos los huevos", "bringAll")
	local r = root()
	local found = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Model") and string.find(string.lower(obj.Name), "egg") then
			local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
			if part then
				local dist = r and math.floor((part.Position - r.Position).Magnitude) or 0
				local value = obj:GetAttribute("Value") or obj:GetAttribute("Income") or obj:GetAttribute("Price") or "—"
				table.insert(found, {name = obj.Name, part = part, dist = dist, value = tostring(value)})
			end
		end
	end
	table.sort(found, function(a,b) return a.dist < b.dist end)
	if #found == 0 then label("No se encontraron huevos cerca. Acércate y busca de nuevo.") end
	for i = 1, math.min(#found, 12) do
		local egg = found[i]
		local col = (i - 1) % 3
		local row = math.floor((i - 1) / 3)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(0.32, -8, 0, 150)
		card.Position = UDim2.new(col * 0.335, 6, 0, y + row * 160)
		card.BackgroundColor3 = Color3.fromRGB(14,34,70)
		card.BorderSizePixel = 0
		card.Parent = page
		local cc = Instance.new("UICorner") cc.CornerRadius = UDim.new(0, 12) cc.Parent = card
		local rank = Instance.new("TextLabel")
		rank.Size = UDim2.new(0, 34, 0, 20) rank.Position = UDim2.new(0, 6, 0, 6)
		rank.BackgroundColor3 = Color3.fromRGB(0,0,0) rank.Font = Enum.Font.GothamBlack
		rank.TextSize = 12 rank.TextColor3 = Color3.fromRGB(255,255,255)
		rank.Text = "#" .. i rank.Parent = card
		local icon = Instance.new("TextLabel")
		icon.Size = UDim2.new(1, 0, 0, 52) icon.Position = UDim2.new(0, 0, 0, 24)
		icon.BackgroundTransparency = 1 icon.Font = Enum.Font.GothamBlack
		icon.TextSize = 40 icon.TextColor3 = Color3.fromRGB(255,255,255)
		icon.Text = "🥚" icon.Parent = card
		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(1, -8, 0, 20) nm.Position = UDim2.new(0, 4, 0, 78)
		nm.BackgroundTransparency = 1 nm.Font = Enum.Font.GothamBold
		nm.TextSize = 13 nm.TextColor3 = Color3.fromRGB(255,255,255)
		nm.TextTruncate = Enum.TextTruncate.AtEnd
		nm.Text = egg.name nm.Parent = card
		local val = Instance.new("TextLabel")
		val.Size = UDim2.new(1, -8, 0, 18) val.Position = UDim2.new(0, 4, 0, 98)
		val.BackgroundTransparency = 1 val.Font = Enum.Font.GothamBold
		val.TextSize = 12 val.TextColor3 = Color3.fromRGB(80,255,140)
		val.Text = "$" .. egg.value .. "/s · " .. egg.dist .. "m" val.Parent = card
		local stealBtn = Instance.new("TextButton")
		stealBtn.Size = UDim2.new(1, -16, 0, 26) stealBtn.Position = UDim2.new(0, 8, 0, 118)
		stealBtn.BackgroundColor3 = Color3.fromRGB(0,200,90) stealBtn.BorderSizePixel = 0
		stealBtn.Font = Enum.Font.GothamBlack stealBtn.TextSize = 13
		stealBtn.TextColor3 = Color3.fromRGB(255,255,255)
		stealBtn.Text = "STEAL" stealBtn.Parent = card
		local sc = Instance.new("UICorner") sc.CornerRadius = UDim.new(0, 8) sc.Parent = stealBtn
		stealBtn.MouseButton1Click:Connect(function()
			local rr = root()
			if rr and egg.part and egg.part.Parent then
				local hum2 = player.Character and player.Character:FindFirstChildOfClass("Humanoid") if hum2 then hum2:MoveTo(egg.part.Position) end task.wait(2)
				task.wait(0.5)
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("ProximityPrompt") and obj.Enabled then
						local part = obj.Parent
						if part and part:IsA("BasePart") and (part.Position - rr.Position).Magnitude <= 18 then
							local t = string.lower((obj.ActionText or "") .. " " .. (obj.ObjectText or ""))
							if not (string.find(t, "invite") or string.find(t, "friend")) then
								pcall(function() fireproximityprompt(obj) end)
							end
						end
					end
				end
			end
		end)
	end
	y = y + math.ceil(math.min(#found, 12) / 3) * 160 + 10
end
pages["FARMEO"] = function()
	label("Farmeo", 15, true)
	toggle("Farmeo automático", "farm")
	toggle("Caminadora automática", "treadmill")
	toggle("Auto vender", "sell")
	toggle("Auto reclamar", "claim")
	toggle("Auto regalos", "gift")
end
pages["VENTANAS"] = function()
	label("ESP", 15, true)
	toggle("ESP huevos", "espEgg")
	toggle("ESP jugadores", "espPlayer")
end
pages["EVENTOS"] = function()
	label("Christmas World", 15, true)
	toggle("Robo huevo de Navidad", "xmas")
	toggle("Farmeo monstruos Navidad", "xmasFarm")
	toggle("Auto reclamar calendario", "advent")
	toggle("Auto reclamar Frosted Sovereign", "frosted")
	label("Christmas Egg: 1,500 Cursed Bells")
end
pages["MASCOTAS"] = function()
	label("Mina de Flint", 15, true)
	toggle("Auto minar", "mine")
	toggle("Auto vender a Flint", "flint")
	label("Párate en la mina y activa Auto minar.")
end
pages["AJUSTES"] = function()
	label("Ajustes", 15, true)
	toggle("Velocidad x2", "speed")
	toggle("Salto alto", "jump")
	button("Copiar información", function()
		pcall(function() setclipboard("STAR BABY HUB Steal an Egg | " .. player.Name) end)
	end)
	button("Reiniciar configuración", function()
		for k in pairs(state) do state[k] = false end
	end)
	label("Versión: STAR BABY HUB v7")
end

local tabNames = {"HUEVOS","MASCOTAS","EVENTOS","FARMEO","VENTANAS","SERVIDOR"}
local tabBtns = {}
function showPage(name)
	clearPage()
	y = 10
	pages[name]()
	page.CanvasSize = UDim2.new(0, 0, 0, y + 20)
	for n, b in pairs(tabBtns) do
		b.BackgroundColor3 = (n == name) and Color3.fromRGB(0, 140, 255) or Color3.fromRGB(14, 34, 70)
		b.TextColor3 = Color3.fromRGB(255,255,255)
	end
end
for i, name in ipairs(tabNames) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -6, 0, 38)
	b.Position = UDim2.new(0, 3, 0, (i-1) * 44)
	b.BackgroundColor3 = Color3.fromRGB(14, 34, 70)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold b.TextSize = 12
	b.TextColor3 = Color3.fromRGB(255,255,255)
	b.Text = name
	b.Parent = tabBar
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 9) c.Parent = b
	tabBtns[name] = b
	b.MouseButton1Click:Connect(function() showPage(name) end)
end
showPage("HUEVOS")

-- Prompts cercanos: cosechar / plantar / regar / recoger
task.spawn(function()
	while gui.Parent do
		if state.steal or state.farm or state.claim or state.xmasFarm or state.advent or state.frosted or state.mine or state.flint then
			local r = root()
			if r then
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("ProximityPrompt") and obj.Enabled then
						local t = string.lower((obj.ActionText or "") .. " " .. (obj.ObjectText or ""))
						if string.find(t, "invite") or string.find(t, "friend") or string.find(t, "invitar") then
							-- ignorar invitaciones
						else
						local part = obj.Parent
						if part and part:IsA("BasePart") and (part.Position - r.Position).Magnitude <= 20 then
							pcall(function() fireproximityprompt(obj) end)
							harvestCount = harvestCount + 1
						end
						end
					elseif obj:IsA("ClickDetector") then
						local part = obj.Parent
						if part and part:IsA("BasePart") and (part.Position - r.Position).Magnitude <= 20 then
							pcall(function() fireclickdetector(obj) end)
						end
					end
				end
			end
		end
		task.wait(0.4)
	end
end)

-- Auto herramienta (USE)
task.spawn(function()
	while gui.Parent do
		if state.steal then
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				local tool = char:FindFirstChildOfClass("Tool")
				if not tool then
					for _, item in ipairs(player.Backpack:GetChildren()) do
						if item:IsA("Tool") then hum:EquipTool(item) break end
					end
					tool = char:FindFirstChildOfClass("Tool")
				end
				if tool then pcall(function() tool:Activate() end) end
			end
		end
		task.wait(0.25)
	end
end)

-- Caminar a cultivos
task.spawn(function()
	while gui.Parent do
		if state.tpEgg or state.xmas or state.bringAll then
			local r = root()
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if r and hum then
				local best, bestDist = nil, 500
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("BasePart") then
						local n = string.lower(obj.Name)
						if string.find(n, "egg") then
							local d = (obj.Position - r.Position).Magnitude
							if d < bestDist and d > 4 then best, bestDist = obj, d end
						end
					end
				end
				if best then local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid") if hum then hum:MoveTo(best.Position) end end
			end
		end
		task.wait(1)
	end
end)


-- Auto farm completo: recorre los cultivos teletransportandose y usando la herramienta
task.spawn(function()
	while gui.Parent do
		if state.treadmill then
			local r = root()
			if r then
				local spots = {}
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("BasePart") then
						local n = string.lower(obj.Name)
						if string.find(n, "treadmill") or string.find(n, "caminadora") then
							table.insert(spots, obj)
						end
					end
				end
				table.sort(spots, function(a,b) return (a.Position-r.Position).Magnitude < (b.Position-r.Position).Magnitude end)
				for i = 1, math.min(#spots, 40) do
					if not state.treadmill then break end
					local part = spots[i]
					if part and part.Parent then
						r.CFrame = CFrame.new(part.Position + Vector3.new(0, 4, 0))
						task.wait(0.35)
					end
				end
			end
		end
		task.wait(0.5)
	end
end)

-- Auto vender / ir a tienda / regalos
task.spawn(function()
	while gui.Parent do
		if state.sell or state.shop or state.gift then
			local r = root()
			if r then
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("ProximityPrompt") and obj.Enabled then
						local t = string.lower((obj.ActionText or "") .. " " .. (obj.ObjectText or ""))
						local want = (state.sell and (string.find(t, "sell") or string.find(t, "vender")))
							or (state.gift and (string.find(t, "gift") or string.find(t, "claim") or string.find(t, "regalo")))
						if want then
							local part = obj.Parent
							if part and part:IsA("BasePart") then
								r.CFrame = part.CFrame + Vector3.new(0, 3, 6)
								task.wait(0.6)
								pcall(function() fireproximityprompt(obj) end)
								task.wait(1.2)
							end
							break
						end
					end
				end
			end
		end
		task.wait(2)
	end
end)

-- Velocidad
task.spawn(function()
	while gui.Parent do
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = state.speed and 32 or 16
			hum.JumpPower = state.jump and 90 or 50 end
		task.wait(0.5)
	end
end)


-- ESP huevos y jugadores
local highlights = {}
task.spawn(function()
	while gui.Parent do
		for _, h in ipairs(highlights) do if h and h.Parent then h:Destroy() end end
		highlights = {}
		if state.espEgg then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "egg") then
					local h = Instance.new("Highlight")
					h.FillColor = Color3.fromRGB(0,170,255) h.FillTransparency = 0.5
					h.OutlineColor = Color3.fromRGB(255,255,255)
					h.Adornee = obj h.Parent = obj
					table.insert(highlights, h)
				end
			end
		end
		if state.espPlayer then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and p.Character then
					local h = Instance.new("Highlight")
					h.FillColor = Color3.fromRGB(255,255,255) h.FillTransparency = 0.6
					h.OutlineColor = Color3.fromRGB(0,170,255)
					h.Adornee = p.Character h.Parent = p.Character
					table.insert(highlights, h)
				end
			end
		end
		task.wait(3)
	end
end)

-- Anti-AFK
local vu = game:GetService("VirtualUser")
player.Idled:Connect(function()
	vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
	task.wait(1)
	vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)

print("STAR BABY HUB Steal an Egg v7 cargado")
