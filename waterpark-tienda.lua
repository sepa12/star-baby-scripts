local Players = game:GetService("Players")
local player = Players.LocalPlayer
local out, seen = {}, {}
local function add(s) if s and s ~= "" and not seen[s] then seen[s]=true; table.insert(out,s) end end
local gui = player:FindFirstChildOfClass("PlayerGui")
if gui then
  for _, d in ipairs(gui:GetDescendants()) do
    if d:IsA("TextLabel") or d:IsA("TextButton") then
      local t = tostring(d.Text or "")
      if #t > 1 and #t < 60 then add(d:GetFullName().." = "..t) end
    end
  end
end
local rs = game:GetService("ReplicatedStorage")
for _, d in ipairs(rs:GetDescendants()) do
  if d:IsA("ModuleScript") or d:IsA("Folder") then add("RS "..d.ClassName.." "..d:GetFullName()) end
end
local report = table.concat(out, "\n")
if #report > 30000 then report = string.sub(report,1,30000) end
print(report)
pcall(function() setclipboard(report) end)
local sg = Instance.new("ScreenGui"); sg.Parent = gui
local lbl = Instance.new("TextLabel")
lbl.Size=UDim2.new(0,340,0,60); lbl.Position=UDim2.new(0.5,-170,0,80)
lbl.BackgroundColor3=Color3.fromRGB(16,28,52); lbl.TextColor3=Color3.fromRGB(255,255,255)
lbl.Font=Enum.Font.GothamBold; lbl.TextSize=14; lbl.Text="Tienda copiada. Pegala en el chat."
lbl.Parent=sg
local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,10); c.Parent=lbl
task.delay(6,function() sg:Destroy() end)
