local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = player:FindFirstChildOfClass("PlayerGui")
local shop = gui and gui:FindFirstChild("ShopGui")
local out = {}
local function dumpItems(tag)
  local panel = shop and shop:FindFirstChild("Panel")
  local items = panel and panel:FindFirstChild("Items")
  table.insert(out, "== "..tag.." ==")
  if items then
    for _, it in ipairs(items:GetChildren()) do
      local name, price, lock = "", "", ""
      local n = it:FindFirstChild("ItemName"); if n then name = n.Text end
      local p = it:FindFirstChild("Price"); local a = p and p:FindFirstChild("Amount"); if a then price = a.Text end
      local l = it:FindFirstChild("Lock"); local lt = l and l:FindFirstChild("Text"); if lt then lock = string.gsub(lt.Text, "\n", " ") end
      table.insert(out, it.Name.." | "..name.." | "..price.." | "..lock)
    end
  end
end
task.spawn(function()
  local panel = shop and shop:FindFirstChild("Panel")
  local tabs = panel and panel:FindFirstChild("Tabs")
  if tabs then
    for _, tab in ipairs(tabs:GetChildren()) do
      local btn = tab:IsA("GuiButton") and tab or tab:FindFirstChildWhichIsA("GuiButton", true)
      if btn and firesignal then
        pcall(function() firesignal(btn.MouseButton1Click) end)
        task.wait(0.6)
        dumpItems(tab.Name)
      end
    end
  end
  local report = table.concat(out, "\n")
  print(report)
  pcall(function() setclipboard(report) end)
  local sg = Instance.new("ScreenGui"); sg.Parent = gui
  local lbl = Instance.new("TextLabel")
  lbl.Size=UDim2.new(0,340,0,60); lbl.Position=UDim2.new(0.5,-170,0,80)
  lbl.BackgroundColor3=Color3.fromRGB(16,28,52); lbl.TextColor3=Color3.fromRGB(255,255,255)
  lbl.Font=Enum.Font.GothamBold; lbl.TextSize=14; lbl.Text="Tienda completa copiada. Pegala en el chat."
  lbl.Parent=sg
  local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,10); c.Parent=lbl
  task.delay(6,function() sg:Destroy() end)
end)
