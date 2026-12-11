-- Real Life | Vehicle menu and basic driving seat support
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local gui=Instance.new("ScreenGui"); gui.Name="RealLifeVehiclesUI"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local open=Instance.new("TextButton"); open.Size=UDim2.fromOffset(58,48); open.Position=UDim2.new(1,-74,1,-150); open.Text="AUTO"; open.Font=Enum.Font.GothamBold; open.TextSize=13; open.BackgroundColor3=Color3.fromRGB(45,65,90); open.TextColor3=Color3.new(1,1,1); open.Parent=gui
local panel=Instance.new("Frame"); panel.Size=UDim2.fromOffset(230,250); panel.Position=UDim2.new(1,-250,1,-410); panel.BackgroundColor3=Color3.fromRGB(19,25,35); panel.Visible=false; panel.Parent=gui
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,12)
local function add(text,y,action,model)
    local b=Instance.new("TextButton"); b.Size=UDim2.new(1,-20,0,38); b.Position=UDim2.fromOffset(10,y); b.Text=text; b.Font=Enum.Font.GothamSemibold; b.TextSize=13
    b.BackgroundColor3=Color3.fromRGB(43,55,72); b.TextColor3=Color3.new(1,1,1); b.Parent=panel
    b.MouseButton1Click:Connect(function() remotes.VehicleAction:FireServer(action,model) end)
end
local header=Instance.new("TextLabel"); header.Size=UDim2.new(1,0,0,36); header.BackgroundTransparency=1; header.Text="FAHRZEUGE"; header.TextColor3=Color3.new(1,1,1); header.Font=Enum.Font.GothamBold; header.Parent=panel
add("Kleinwagen kaufen",40,"Buy","Kleinwagen")
add("SUV kaufen",82,"Buy","SUV")
add("Sportwagen kaufen",124,"Buy","Sportwagen")
add("Kleinwagen ausparken",166,"Spawn","Kleinwagen")
add("Fahrzeug entfernen",208,"Despawn","Kleinwagen")
open.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)
