-- REAL LIFE | Responsive vehicle garage menu
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local gui=Instance.new("ScreenGui"); gui.Name="RealLifeVehiclesUI"; gui.ResetOnSpawn=false; gui.DisplayOrder=15; gui.Parent=player:WaitForChild("PlayerGui")
local function round(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 10); c.Parent=o end
local open=Instance.new("TextButton"); open.AnchorPoint=Vector2.new(1,1); open.Position=UDim2.new(1,-14,1,-88); open.Size=UDim2.fromOffset(58,52); open.Text="AUTO"; open.Font=Enum.Font.GothamBold; open.TextSize=12; open.BackgroundColor3=Color3.fromRGB(40,85,125); open.TextColor3=Color3.new(1,1,1); open.Parent=gui; round(open,14)
local panel=Instance.new("Frame"); panel.AnchorPoint=Vector2.new(1,1); panel.Position=UDim2.new(1,-12,1,-150); panel.Size=UDim2.new(0.86,0,0,370); panel.BackgroundColor3=Color3.fromRGB(15,21,31); panel.Visible=false; panel.Parent=gui; round(panel,16)
local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(360,390); limit.MinSize=Vector2.new(270,330); limit.Parent=panel
local title=Instance.new("TextLabel"); title.Position=UDim2.fromOffset(14,8); title.Size=UDim2.new(1,-60,0,30); title.BackgroundTransparency=1; title.Text="GARAGE  /  FAHRZEUGE"; title.TextXAlignment=Enum.TextXAlignment.Left; title.TextColor3=Color3.new(1,1,1); title.Font=Enum.Font.GothamBold; title.TextSize=14; title.Parent=panel
local close=Instance.new("TextButton"); close.Position=UDim2.new(1,-42,0,7); close.Size=UDim2.fromOffset(30,30); close.Text="×"; close.Font=Enum.Font.GothamBold; close.TextSize=20; close.TextColor3=Color3.new(1,1,1); close.BackgroundColor3=Color3.fromRGB(48,58,74); close.Parent=panel; round(close,9)
local desc=Instance.new("TextLabel"); desc.Position=UDim2.fromOffset(14,38); desc.Size=UDim2.new(1,-28,0,18); desc.BackgroundTransparency=1; desc.Text="Kaufe ein Fahrzeug oder parke es in der Stadt aus."; desc.TextWrapped=true; desc.TextXAlignment=Enum.TextXAlignment.Left; desc.TextColor3=Color3.fromRGB(160,177,198); desc.Font=Enum.Font.Gotham; desc.TextSize=10; desc.Parent=panel
local list=Instance.new("ScrollingFrame"); list.Position=UDim2.fromOffset(10,74); list.Size=UDim2.new(1,-20,1,-126); list.BackgroundTransparency=1; list.BorderSizePixel=0; list.ScrollBarThickness=4; list.AutomaticCanvasSize=Enum.AutomaticSize.Y; list.CanvasSize=UDim2.new(); list.Parent=panel
local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,7); layout.Parent=list
local function addVehicle(name,price)
    local row=Instance.new("Frame"); row.Size=UDim2.new(1,-4,0,64); row.BackgroundColor3=Color3.fromRGB(26,36,51); row.Parent=list; round(row,10)
    local label=Instance.new("TextLabel"); label.Position=UDim2.fromOffset(10,5); label.Size=UDim2.new(1,-125,0,22); label.BackgroundTransparency=1; label.Text=name; label.TextColor3=Color3.new(1,1,1); label.TextXAlignment=Enum.TextXAlignment.Left; label.Font=Enum.Font.GothamBold; label.TextSize=12; label.Parent=row
    local sub=Instance.new("TextLabel"); sub.Position=UDim2.fromOffset(10,29); sub.Size=UDim2.new(1,-125,0,20); sub.BackgroundTransparency=1; sub.Text=price.." €"; sub.TextColor3=Color3.fromRGB(160,177,198); sub.TextXAlignment=Enum.TextXAlignment.Left; sub.Font=Enum.Font.Gotham; sub.TextSize=10; sub.Parent=row
    local buy=Instance.new("TextButton"); buy.Position=UDim2.new(1,-108,0,7); buy.Size=UDim2.fromOffset(98,23); buy.Text="KAUFEN"; buy.Font=Enum.Font.GothamBold; buy.TextSize=10; buy.TextColor3=Color3.new(1,1,1); buy.BackgroundColor3=Color3.fromRGB(38,105,151); buy.Parent=row; round(buy,7)
    buy.MouseButton1Click:Connect(function() remotes.VehicleAction:FireServer("Buy",name) end)
    local spawn=Instance.new("TextButton"); spawn.Position=UDim2.new(1,-108,0,34); spawn.Size=UDim2.fromOffset(98,23); spawn.Text="AUSPARKEN"; spawn.Font=Enum.Font.GothamBold; spawn.TextSize=10; spawn.TextColor3=Color3.new(1,1,1); spawn.BackgroundColor3=Color3.fromRGB(54,75,99); spawn.Parent=row; round(spawn,7)
    spawn.MouseButton1Click:Connect(function() remotes.VehicleAction:FireServer("Spawn",name) end)
end
addVehicle("Kleinwagen",18000); addVehicle("SUV",52000); addVehicle("Sportwagen",85000); addVehicle("Limousine",43000)
local despawn=Instance.new("TextButton"); despawn.AnchorPoint=Vector2.new(0.5,1); despawn.Position=UDim2.new(0.5,0,1,-9); despawn.Size=UDim2.new(1,-20,0,38); despawn.Text="FAHRZEUG EINPARKEN"; despawn.Font=Enum.Font.GothamBold; despawn.TextSize=11; despawn.TextColor3=Color3.new(1,1,1); despawn.BackgroundColor3=Color3.fromRGB(120,58,58); despawn.Parent=panel; round(despawn,9)
despawn.MouseButton1Click:Connect(function() remotes.VehicleAction:FireServer("Despawn","Kleinwagen") end)
open.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)
close.MouseButton1Click:Connect(function() panel.Visible=false end)


-- Server state feedback prevents the garage from implying that a purchase always succeeded.
local vehicleStatus = Instance.new("TextLabel")
vehicleStatus.Name = "VehicleStatus"
vehicleStatus.Position = UDim2.fromOffset(14, 57)
vehicleStatus.Size = UDim2.new(1, -28, 0, 17)
vehicleStatus.BackgroundTransparency = 1
vehicleStatus.Text = "Fahrzeugdaten werden geladen ..."
vehicleStatus.TextColor3 = Color3.fromRGB(155, 178, 205)
vehicleStatus.Font = Enum.Font.Gotham
vehicleStatus.TextSize = 10
vehicleStatus.TextXAlignment = Enum.TextXAlignment.Left
vehicleStatus.Parent = panel
remotes.VehicleStateUpdated.OnClientEvent:Connect(function(data)
    if type(data) ~= "table" then return end
    vehicleStatus.Text = data.Spawned and "Ein Fahrzeug ist aktuell ausgeparkt." or "Kein Fahrzeug ausgeparkt."
end)

