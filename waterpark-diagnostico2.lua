local Players = game:GetService("Players")
local player = Players.LocalPlayer
local out = {}
local function add(s) table.insert(out, s) end
local char = player.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
add("jugador pos: " .. tostring(hrp and hrp.Position))
local plots = workspace:FindFirstChild("Plots")
if plots then
    for _, plot in ipairs(plots:GetChildren()) do
        add("== " .. plot.Name .. " ==")
        for _, d in ipairs(plot:GetDescendants()) do
            local owner = d:GetAttribute("Owner") or d:GetAttribute("OwnerId") or d:GetAttribute("UserId")
            if owner then add("attr owner " .. d:GetFullName() .. " = " .. tostring(owner)) end
        end
        local builds = plot:FindFirstChild("Builds")
        if builds then
            local n = 0
            for _, b in ipairs(builds:GetChildren()) do
                n = n + 1
                if n <= 25 then
                    local pos = ""
                    pcall(function() pos = tostring(b:GetPivot().Position) end)
                    add("build " .. b.ClassName .. " " .. b.Name .. " pos=" .. pos)
                end
            end
            add("builds total: " .. tostring(#builds:GetChildren()))
        end
        local ok, cf, size = pcall(function() return plot:GetBoundingBox() end)
        if ok then add("bounds centro=" .. tostring(cf.Position) .. " size=" .. tostring(size)) end
    end
end
local report = table.concat(out, "\n")
print(report)
pcall(function() setclipboard(report) end)
local gui = player:FindFirstChildOfClass("PlayerGui")
local sg = Instance.new("ScreenGui"); sg.Parent = gui
local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(0, 340, 0, 60); lbl.Position = UDim2.new(0.5, -170, 0, 80)
lbl.BackgroundColor3 = Color3.fromRGB(16, 28, 52); lbl.TextColor3 = Color3.fromRGB(255,255,255)
lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 14; lbl.Text = "Reporte copiado. Pegalo en el chat."
lbl.Parent = sg
local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = lbl
task.delay(6, function() sg:Destroy() end)
