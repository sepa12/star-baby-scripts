-- STAR BABY SCRIPTS - Potato Empire
-- Hecho por STAR BABY. Sin llave.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "StarBabyPotato"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 230, 0, 386)
frame.Position = UDim2.new(0, 16, 0.5, -193)
frame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Thickness = 1
stroke.Transparency = 0.4
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 30)
title.Position = UDim2.new(0, 8, 0, 8)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Text = "★ STAR BABY"
title.Parent = frame

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -16, 0, 18)
sub.Position = UDim2.new(0, 8, 0, 36)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.GothamBold
sub.TextSize = 11
sub.TextColor3 = Color3.fromRGB(190, 190, 190)
sub.Text = "Potato Empire"
sub.Parent = frame

local state = { harvest = false, sell = false, speed = false, tool = false, walk = false, gift = false, jump = false }

local function makeToggle(text, y, key)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 38)
	btn.Position = UDim2.new(0, 12, 0, y)
	btn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = text .. ": OFF"
	btn.Parent = frame
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 9)
	c.Parent = btn
	btn.MouseButton1Click:Connect(function()
		state[key] = not state[key]
		btn.Text = text .. (state[key] and ": ON" or ": OFF")
		btn.BackgroundColor3 = state[key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(28, 28, 28)
		btn.TextColor3 = state[key] and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
	end)
end

makeToggle("Auto cosechar", 64, "harvest")
makeToggle("Auto herramienta", 110, "tool")
makeToggle("Caminar a cultivos", 156, "walk")
makeToggle("Auto vender", 202, "sell")
makeToggle("Auto regalos", 248, "gift")
makeToggle("Velocidad x2", 294, "speed")

local note = Instance.new("TextLabel")
note.Size = UDim2.new(1, -24, 0, 34)
note.Position = UDim2.new(0, 12, 0, 342)
note.BackgroundTransparency = 1
note.Font = Enum.Font.Gotham
note.TextSize = 10
note.TextWrapped = true
note.TextColor3 = Color3.fromRGB(160, 160, 160)
note.Text = "Párate en tu granja y activa Auto cosechar."
note.Parent = frame

local function root()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

-- Auto cosechar: activa prompts y click detectors cercanos (plantar/regar/cosechar)
task.spawn(function()
	while gui.Parent do
		if state.harvest then
			local r = root()
			if r then
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("ProximityPrompt") and obj.Enabled then
						local part = obj.Parent
						if part and part:IsA("BasePart") and (part.Position - r.Position).Magnitude <= 18 then
							pcall(function() fireproximityprompt(obj) end)
						end
					elseif obj:IsA("ClickDetector") then
						local part = obj.Parent
						if part and part:IsA("BasePart") and (part.Position - r.Position).Magnitude <= 18 then
							pcall(function() fireclickdetector(obj) end)
						end
					end
				end
			end
		end
		task.wait(0.4)
	end
end)

-- Auto vender: busca la zona de venta por nombre y se para ahí
task.spawn(function()
	while gui.Parent do
		if state.sell then
			local r = root()
			if r then
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("ProximityPrompt") and obj.Enabled then
						local t = string.lower((obj.ActionText or "") .. " " .. (obj.ObjectText or ""))
						if string.find(t, "sell") or string.find(t, "vender") then
							local part = obj.Parent
							if part and part:IsA("BasePart") then
								r.CFrame = part.CFrame + Vector3.new(0, 3, 6)
								task.wait(0.6)
								pcall(function() fireproximityprompt(obj) end)
								task.wait(1.2)
							end
							break
						end
					elseif obj:IsA("BasePart") then
						local n = string.lower(obj.Name)
						if string.find(n, "sell") or string.find(n, "vender") then
							r.CFrame = obj.CFrame + Vector3.new(0, 4, 0)
							task.wait(1.2)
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
		if hum then
			hum.WalkSpeed = state.speed and 32 or 16
		end
		task.wait(0.5)
	end
end)


-- Auto herramienta: equipa la herramienta de la mochila y la usa sin parar (boton USE)
task.spawn(function()
	while gui.Parent do
		if state.tool then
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

-- Caminar a cultivos: busca papas/cultivos cercanos y camina hacia ellos
task.spawn(function()
	while gui.Parent do
		if state.walk then
			local r = root()
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if r and hum then
				local best, bestDist = nil, 400
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("BasePart") then
						local n = string.lower(obj.Name)
						if string.find(n, "potato") or string.find(n, "crop") or string.find(n, "plant") or string.find(n, "papa") then
							local d = (obj.Position - r.Position).Magnitude
							if d < bestDist and d > 4 then best, bestDist = obj, d end
						end
					end
				end
				if best then hum:MoveTo(best.Position) end
			end
		end
		task.wait(1)
	end
end)

-- Auto regalos: activa prompts de regalo/recompensa en todo el mapa
task.spawn(function()
	while gui.Parent do
		if state.gift then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") and obj.Enabled then
					local t = string.lower((obj.ActionText or "") .. " " .. (obj.ObjectText or ""))
					if string.find(t, "gift") or string.find(t, "claim") or string.find(t, "regalo") or string.find(t, "reclamar") then
						pcall(function() fireproximityprompt(obj) end)
					end
				end
			end
		end
		task.wait(2)
	end
end)

-- Anti-AFK
local vu = game:GetService("VirtualUser")
player.Idled:Connect(function()
	vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
	task.wait(1)
	vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)

print("STAR BABY SCRIPTS - Potato Empire cargado")
