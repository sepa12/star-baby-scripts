-- STAR BABY diagnostico Build Your WaterPark: lista remotes, botones y estructura.
-- Copia el reporte al portapapeles para pegarlo en el chat.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local out = {}
local function add(s) table.insert(out, s) end
add("PlaceId: " .. tostring(game.PlaceId))
add("== REMOTES ==")
for _, svc in ipairs({"ReplicatedStorage", "ReplicatedFirst"}) do
    local ok, root = pcall(function() return game:GetService(svc) end)
    if ok and root then
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                add(d.ClassName .. " " .. d:GetFullName())
            end
        end
    end
end
add("== BOTONES GUI ==")
local gui = player:FindFirstChildOfClass("PlayerGui")
if gui then
    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("TextButton") or d:IsA("ImageButton") then
            local t = ""
            pcall(function() t = d.Text or "" end)
            add(d.ClassName .. " " .. d:GetFullName() .. " texto=[" .. tostring(t) .. "] visible=" .. tostring(d.Visible))
        end
    end
end
add("== LEADERSTATS ==")
local ls = player:FindFirstChild("leaderstats")
if ls then
    for _, d in ipairs(ls:GetDescendants()) do
        local v = ""
        pcall(function() v = tostring(d.Value) end)
        add(d.ClassName .. " " .. d.Name .. " = " .. v)
    end
else add("sin leaderstats") end
add("== WORKSPACE TOP ==")
for _, d in ipairs(workspace:GetChildren()) do
    add(d.ClassName .. " " .. d.Name .. " hijos=" .. tostring(#d:GetChildren()))
end
add("== PROMPTS ==")
local n = 0
for _, d in ipairs(workspace:GetDescendants()) do
    if d:IsA("ProximityPrompt") then
        n = n + 1
        if n <= 30 then add("Prompt " .. d:GetFullName() .. " accion=[" .. tostring(d.ActionText) .. "] objeto=[" .. tostring(d.ObjectText) .. "]") end
    end
end
add("prompts total: " .. tostring(n))
local report = table.concat(out, "\n")
print(report)
local copied = false
pcall(function() setclipboard(report); copied = true end)
-- Aviso en pantalla
local sg = Instance.new("ScreenGui"); sg.Name = "StarBabyDiag"; sg.Parent = gui
local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(0, 340, 0, 60); lbl.Position = UDim2.new(0.5, -170, 0, 80)
lbl.BackgroundColor3 = Color3.fromRGB(16, 28, 52); lbl.TextColor3 = Color3.fromRGB(255,255,255)
lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 14
lbl.Text = copied and "Reporte copiado. Pegalo en el chat." or "Reporte en consola (F9)."
lbl.Parent = sg
local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = lbl
task.delay(6, function() sg:Destroy() end)
