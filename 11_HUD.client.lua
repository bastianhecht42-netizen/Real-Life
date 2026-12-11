-- Real Life | HUD, needs and money display
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local gui=Instance.new("ScreenGui"); gui.Name="RealLifeHUD"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local function label(parent,name,pos,size,text)
    local l=Instance.new("TextLabel"); l.Name=name; l.Position=pos; l.Size=size; l.BackgroundTransparency=0.15
    l.BackgroundColor3=Color3.fromRGB(20,25,34); l.TextColor3=Color3.new(1,1,1); l.Font=Enum.Font.GothamSemibold
    l.TextSize=14; l.Text=text; l.Parent=parent; Instance.new("UICorner",l).CornerRadius=UDim.new(0,9); return l
end
local money=label(gui,"Money",UDim2.fromOffset(14,14),UDim2.fromOffset(190,54),"Bargeld: 0 €\nKonto: 0 €")
local needs=label(gui,"Needs",UDim2.new(1,-194,0,14),UDim2.fromOffset(180,82),"Hunger: 100%\nDurst: 100%\nEnergie: 100%")
local notice=label(gui,"Notice",UDim2.new(0.5,-150,0,18),UDim2.fromOffset(300,42),""); notice.Visible=false
local function updateMoney(data) if type(data)=="table" then money.Text=("Bargeld: %d €\nKonto: %d €"):format(data.Cash or 0,data.Bank or 0) end end
local function updateNeeds()
    needs.Text=("Hunger: %d%%\nDurst: %d%%\nEnergie: %d%%"):format(player:GetAttribute("Hunger") or 100,player:GetAttribute("Thirst") or 100,player:GetAttribute("Energy") or 100)
end
for _,key in ipairs({"Hunger","Thirst","Energy"}) do player:GetAttributeChangedSignal(key):Connect(updateNeeds) end
remotes.MoneyStateUpdated.OnClientEvent:Connect(updateMoney)
remotes.Notify.OnClientEvent:Connect(function(message)
    notice.Text=tostring(message); notice.Visible=true
    task.delay(4,function() notice.Visible=false end)
end)
task.spawn(function()
    while true do
        local ok,data=pcall(function() return remotes.GetMoneyState:InvokeServer() end)
        if ok then updateMoney(data) end
        updateNeeds(); task.wait(5)
    end
end)
