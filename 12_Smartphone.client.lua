-- Real Life | Smartphone with bank, jobs, property and inventory shortcuts
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local gui=Instance.new("ScreenGui"); gui.Name="RealLifePhone"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local toggle=Instance.new("TextButton"); toggle.Size=UDim2.fromOffset(58,58); toggle.Position=UDim2.new(1,-74,1,-90); toggle.Text="☎"; toggle.TextSize=28; toggle.BackgroundColor3=Color3.fromRGB(35,90,150); toggle.TextColor3=Color3.new(1,1,1); toggle.Parent=gui
Instance.new("UICorner",toggle).CornerRadius=UDim.new(1,0)
local panel=Instance.new("Frame"); panel.Size=UDim2.fromOffset(280,390); panel.Position=UDim2.new(1,-300,1,-500); panel.BackgroundColor3=Color3.fromRGB(18,23,32); panel.Visible=false; panel.Parent=gui
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,18)
local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,0,0,48); title.BackgroundTransparency=1; title.Text="REAL LIFE  •  SMARTPHONE"; title.TextColor3=Color3.new(1,1,1); title.Font=Enum.Font.GothamBold; title.TextSize=15; title.Parent=panel
local function button(text,y,callback)
    local b=Instance.new("TextButton"); b.Size=UDim2.new(1,-24,0,42); b.Position=UDim2.fromOffset(12,y); b.Text=text; b.Font=Enum.Font.GothamSemibold; b.TextSize=14
    b.BackgroundColor3=Color3.fromRGB(39,49,65); b.TextColor3=Color3.new(1,1,1); b.Parent=panel; Instance.new("UICorner",b).CornerRadius=UDim.new(0,9); b.MouseButton1Click:Connect(callback); return b
end
local function input(y,placeholder)
    local t=Instance.new("TextBox"); t.Size=UDim2.new(1,-24,0,36); t.Position=UDim2.fromOffset(12,y); t.PlaceholderText=placeholder; t.Text=""; t.ClearTextOnFocus=false
    t.BackgroundColor3=Color3.fromRGB(31,39,52); t.TextColor3=Color3.new(1,1,1); t.Parent=panel; Instance.new("UICorner",t).CornerRadius=UDim.new(0,8); return t
end
local amount=input(56,"Betrag in €")
button("Geld einzahlen",98,function() remotes.MoneyAction:FireServer("Deposit",tonumber(amount.Text)) end)
button("Geld abheben",146,function() remotes.MoneyAction:FireServer("Withdraw",tonumber(amount.Text)) end)
local target=input(194,"Spielername für Überweisung")
button("Überweisen",234,function() remotes.MoneyAction:FireServer("Transfer",tonumber(amount.Text),target.Text) end)
button("Berufe anzeigen / wählen",282,function()
    local ok,data=pcall(function() return remotes.GetJobState:InvokeServer() end)
    if ok and data and data.Available then
        local names={}; for name in pairs(data.Available) do table.insert(names,name) end; table.sort(names)
        remotes.JobAction:FireServer("Select",names[2] or "Arbeitslos")
    end
end)
button("Immobilien anzeigen",330,function()
    local ok,data=pcall(function() return remotes.GetHousingState:InvokeServer() end)
    if ok and data then
        local name="Kleines Haus"
        if not data.Owned[name] then remotes.HousingAction:FireServer("Buy",name) else remotes.HousingAction:FireServer("Sell",name) end
    end
end)
toggle.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)
