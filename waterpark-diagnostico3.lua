local Players = game:GetService("Players")
local player = Players.LocalPlayer
local out = {}
local function add(s) table.insert(out, s) end
local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
add("jugador pos: " .. tostring(hrp and hrp.Position))
local plots = workspace:FindFirstChild("Plots")
if plots then
    for _, plot in ipairs(plots:GetChildren()) do
        local builds = plot:FindFirstChild("Builds")
        if builds and #builds:GetChildren() > 0 then
            add("== " .. plot.Name .. " ==")
            local counts = {}
            for _, b in ipairs(builds:GetChildren()) do
                counts[b.Name] = (counts[b.Name] or 0) + 1
                if b.Name == "PoolTile" or b.Name == "KiddiePool" or b.Name == "TallGrass" or b.Name == "TrussLadder" then
                    local pos = ""
                    pcall(function() pos = tostring(b:GetPivot().Position) end)
                    add(b.Name .. " pos=" .. pos)
                end
            end
            for name, n in pairs(counts) do add("count " .. name .. " = " .. tostring(n)) end
        end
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
