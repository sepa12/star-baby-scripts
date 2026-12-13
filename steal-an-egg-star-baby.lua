-- STAR BABY HUB - Steal an Egg v1
-- Hecho por STAR BABY. Sin llave.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local state = {}

local gui = Instance.new("ScreenGui")
gui.Name = "StarBabySAEHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 430)
frame.Position = UDim2.new(0, 16, 0.5, -215)
frame.BackgroundColor3 = Color3.fromRGB(8, 18, 38)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
local fc = Instance.new("UICorner") fc.CornerRadius = UDim.new(0, 14) fc.Parent = frame
local fs = Instance.new("UIStroke") fs.Color = Color3.fromRGB(0,170,255) fs.Thickness = 1 fs.Transparency = 0.3 fs.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 30) title.Position = UDim2.new(0, 12, 0, 8)
title.BackgroundTransparency = 1 title.Font = Enum.Font.GothamBlack title.TextSize = 16
title.TextColor3 = Color3.fromRGB(255,255,255) title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "★ STAR BABY HUB" title.Parent = frame
local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -20, 0, 18) sub.Position = UDim2.new(0, 12, 0, 36)
sub.BackgroundTransparency = 1 sub.Font = Enum.Font.Gotham sub.TextSize = 12
sub.TextColor3 = Color3.fromRGB(150,200,255) sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Text = "Steal an Egg · Sin llave" sub.Parent = frame

local function toggle(text, y, key)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 36) btn.Position = UDim2.new(0, 12, 0, y)
	btn.BackgroundColor3 = Color3.fromRGB(14,34,70) btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	btn.Text = text .. ": OFF" btn.Parent = frame
	local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 9) c.Parent = btn
	btn.MouseButton1Click:Connect(function()
		state[key] = not state[key]
		btn.Text = text .. (state[key] and ": ON" or ": OFF")
		btn.BackgroundColor3 = state[key] and Color3.fromRGB(0,140,255) or Color3.fromRGB(14,34,70)
	end)
end

toggle("Robo automático", 62, "steal")
toggle("Teletransporte a huevos", 106, "tpEgg")
toggle("Farmeo automático", 150, "farm")
toggle("ESP huevos", 194, "espEgg")
toggle("ESP jugadores", 238, "espPlayer")
toggle("Velocidad x2", 282, "speed")
toggle("Salto alto", 326, "jump")
toggle("Auto reclamar", 370, "claim")

local function root()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

-- Prompts cercanos: robar / recoger / reclamar (sin invitaciones)
task.spawn(function()
	while gui.Parent do
		if state.steal or state.farm or state.claim then
			local r = root()
			if r then
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("ProximityPrompt") and obj.Enabled then
						local t = string.lower((obj.ActionText or "") .. " " .. (obj.ObjectText or ""))
						if not (string.find(t, "invite") or string.find(t, "friend")) then
							local part = obj.Parent
							if part and part:IsA("BasePart") and (part.Position - r.Position).Magnitude <= 18 then
								pcall(function() fireproximityprompt(obj) end)
							end
						end
					end
				end
			end
		end
		task.wait(0.4)
	end
end)

-- Teletransporte a huevos
task.spawn(function()
	while gui.Parent do
		if state.tpEgg then
			local r = root()
			if r then
				local best, bestDist = nil, 2000
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "egg") then
						local d = (obj.Position - r.Position).Magnitude
						if d < bestDist and d > 6 then best, bestDist = obj, d end
					end
				end
				if best then r.CFrame = CFrame.new(best.Position + Vector3.new(0, 4, 0)) end
			end
		end
		task.wait(1.5)
	end
end)

-- ESP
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

-- Velocidad y salto
task.spawn(function()
	while gui.Parent do
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = state.speed and 32 or 16
			hum.JumpPower = state.jump and 90 or 50
		end
		task.wait(0.5)
	end
end)

-- Anti-AFK
local vu = game:GetService("VirtualUser")
player.Idled:Connect(function()
	vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
	task.wait(1)
	vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)

print("STAR BABY HUB Steal an Egg v1 cargado")
