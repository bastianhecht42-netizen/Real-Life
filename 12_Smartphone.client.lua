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
local jobWindow
button("Berufe anzeigen / wählen",282,function()
    local ok,data=pcall(function() return remotes.GetJobState:InvokeServer() end)
    if not ok or not data or type(data.Available)~="table" then return end
    if jobWindow then jobWindow:Destroy() end
    jobWindow=Instance.new("Frame")
    jobWindow.Name="JobSelection"
    jobWindow.Size=UDim2.fromOffset(250,320)
    jobWindow.Position=UDim2.new(0.5,-125,0.5,-160)
    jobWindow.BackgroundColor3=Color3.fromRGB(18,23,32)
    jobWindow.Parent=gui
    Instance.new("UICorner",jobWindow).CornerRadius=UDim.new(0,14)
    local heading=Instance.new("TextLabel")
    heading.Size=UDim2.new(1,-48,0,42)
    heading.Position=UDim2.fromOffset(12,0)
    heading.BackgroundTransparency=1
    heading.Text="BERUF AUSWÄHLEN"
    heading.TextColor3=Color3.new(1,1,1)
    heading.Font=Enum.Font.GothamBold
    heading.TextSize=14
    heading.Parent=jobWindow
    local close=Instance.new("TextButton")
    close.Size=UDim2.fromOffset(32,32)
    close.Position=UDim2.new(1,-38,0,5)
    close.Text="×"
    close.TextSize=22
    close.BackgroundColor3=Color3.fromRGB(55,65,80)
    close.TextColor3=Color3.new(1,1,1)
    close.Parent=jobWindow
    close.MouseButton1Click:Connect(function() jobWindow:Destroy(); jobWindow=nil end)
    local list=Instance.new("ScrollingFrame")
    list.Size=UDim2.new(1,-20,1,-58)
    list.Position=UDim2.fromOffset(10,48)
    list.BackgroundTransparency=1
    list.BorderSizePixel=0
    list.ScrollBarThickness=5
    list.CanvasSize=UDim2.new()
    list.AutomaticCanvasSize=Enum.AutomaticSize.Y
    list.Parent=jobWindow
    local layout=Instance.new("UIListLayout")
    layout.Padding=UDim.new(0,6)
    layout.SortOrder=Enum.SortOrder.LayoutOrder
    layout.Parent=list
    local names={}
    for name in pairs(data.Available) do table.insert(names,name) end
    table.sort(names)
    for index,name in ipairs(names) do
        local jobButton=Instance.new("TextButton")
        jobButton.Name="Job_"..name
        jobButton.Size=UDim2.new(1,-8,0,38)
        jobButton.LayoutOrder=index
        jobButton.Text=name.."  •  "..tostring(data.Available[name].salary or 0).." € / 5 Min."
        jobButton.Font=Enum.Font.GothamSemibold
        jobButton.TextSize=12
        jobButton.BackgroundColor3=Color3.fromRGB(39,49,65)
        jobButton.TextColor3=Color3.new(1,1,1)
        jobButton.Parent=list
        Instance.new("UICorner",jobButton).CornerRadius=UDim.new(0,8)
        jobButton.MouseButton1Click:Connect(function()
            remotes.JobAction:FireServer("Select",name)
            jobWindow:Destroy()
            jobWindow=nil
        end)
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
