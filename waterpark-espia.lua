-- STAR BABY espia WaterPark: graba lo que TU haces (construir, mejorar, codigo)
-- para copiar el auto build igual. Boton COPIAR REPORTE arriba.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local logs = {}
local function ser(v, depth)
    depth = depth or 0
    local t = typeof(v)
    if t == "table" then
        if depth > 3 then return "{...}" end
        local parts = {}
        for k, val in pairs(v) do
            table.insert(parts, tostring(k) .. "=" .. ser(val, depth + 1))
            if #parts > 20 then table.insert(parts, "...") break end
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    elseif t == "Instance" then
        return "Instance:" .. v:GetFullName()
    elseif t == "Vector3" or t == "CFrame" or t == "Color3" then
        return t .. "(" .. tostring(v) .. ")"
    else
        return tostring(v)
    end
end
local old
old = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if (method == "InvokeServer" or method == "FireServer") and typeof(self) == "Instance" then
        local ok, full = pcall(function() return self:GetFullName() end)
        if ok and string.find(full, "Remotes", 1, true) then
            local args = {...}
            local parts = {}
            for i, a in ipairs(args) do parts[i] = ser(a) end
            table.insert(logs, method .. " " .. full .. " (" .. table.concat(parts, ", ") .. ")")
        end
    end
    return old(self, ...)
end)
local gui = player:WaitForChild("PlayerGui")
local sg = Instance.new("ScreenGui"); sg.Name = "StarBabyEspia"; sg.Parent = gui
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 200, 0, 44); btn.Position = UDim2.new(0.5, -100, 0, 70)
btn.BackgroundColor3 = Color3.fromRGB(60, 140, 255); btn.TextColor3 = Color3.fromRGB(255,255,255)
btn.Font = Enum.Font.GothamBold; btn.TextSize = 15; btn.Text = "COPIAR REPORTE (0)"
btn.Parent = sg
local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn
task.spawn(function()
    while sg.Parent do
        btn.Text = "COPIAR REPORTE (" .. tostring(#logs) .. ")"
        task.wait(0.5)
    end
end)
btn.MouseButton1Click:Connect(function()
    local report = table.concat(logs, "\n")
    if report == "" then report = "sin acciones grabadas" end
    pcall(function() setclipboard(report) end)
    btn.Text = "COPIADO"
    task.wait(1.5)
end)
