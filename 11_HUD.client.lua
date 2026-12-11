-- REAL LIFE | Modern responsive HUD
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local gui=Instance.new("ScreenGui")
gui.Name="RealLifeHUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.DisplayOrder=5; gui.Parent=player:WaitForChild("PlayerGui")
local function corner(object,r)
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 12); c.Parent=object
end
local function stroke(object,color,transparency)
    local s=Instance.new("UIStroke"); s.Color=color or Color3.fromRGB(75,95,120); s.Transparency=transparency or 0.45; s.Thickness=1; s.Parent=object
end
local function card(name,pos,size)
    local f=Instance.new("Frame"); f.Name=name; f.Position=pos; f.Size=size; f.BackgroundColor3=Color3.fromRGB(17,23,34); f.BackgroundTransparency=0.08; f.BorderSizePixel=0; f.Parent=gui; corner(f,13); stroke(f); return f
end
local function text(parent,name,position,size,value,fontSize,bold)
    local t=Instance.new("TextLabel"); t.Name=name; t.Position=position; t.Size=size; t.BackgroundTransparency=1; t.Text=value; t.TextColor3=Color3.fromRGB(240,245,252); t.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium; t.TextSize=fontSize or 13; t.TextXAlignment=Enum.TextXAlignment.Left; t.TextYAlignment=Enum.TextYAlignment.Center; t.Parent=parent; return t
end
local moneyCard=card("AccountCard",UDim2.fromOffset(12,12),UDim2.fromOffset(190,66))
text(moneyCard,"Brand",UDim2.fromOffset(12,5),UDim2.new(1,-24,0,17),"REAL LIFE  /  KONTO",10,true).TextColor3=Color3.fromRGB(145,170,205)
local cashLabel=text(moneyCard,"Cash",UDim2.fromOffset(12,23),UDim2.new(1,-24,0,18),"Bargeld  0 €",13,true)
local bankLabel=text(moneyCard,"Bank",UDim2.fromOffset(12,43),UDim2.new(1,-24,0,17),"Bank  0 €",12,false)
local needsCard=card("NeedsCard",UDim2.new(1,-164,0,12),UDim2.fromOffset(152,104))
text(needsCard,"NeedsTitle",UDim2.fromOffset(11,5),UDim2.new(1,-22,0,17),"STATUS",10,true).TextColor3=Color3.fromRGB(145,170,205)
local bars={}
local function makeBar(key,labelText,y)
    text(needsCard,key.."Text",UDim2.fromOffset(11,y),UDim2.new(1,-22,0,15),labelText.." 100%",10,false)
    local bg=Instance.new("Frame"); bg.Position=UDim2.fromOffset(11,y+16); bg.Size=UDim2.new(1,-22,0,5); bg.BackgroundColor3=Color3.fromRGB(48,57,72); bg.BorderSizePixel=0; bg.Parent=needsCard; corner(bg,4)
    local fill=Instance.new("Frame"); fill.Size=UDim2.fromScale(1,1); fill.BackgroundColor3=Color3.fromRGB(85,190,145); fill.BorderSizePixel=0; fill.Parent=bg; corner(fill,4)
    bars[key]={label=needsCard:FindFirstChild(key.."Text"),fill=fill}
end
makeBar("Hunger","Hunger",25); makeBar("Thirst","Durst",49); makeBar("Energy","Energie",73)
local jobCard=card("JobCard",UDim2.new(0,12,1,-48),UDim2.fromOffset(190,36))
local jobText=text(jobCard,"Job",UDim2.fromOffset(11,0),UDim2.new(1,-22,1,0),"BERUF  Arbeitslos",11,true)
local notice=Instance.new("TextLabel"); notice.Name="Notification"; notice.AnchorPoint=Vector2.new(0.5,0); notice.Position=UDim2.new(0.5,0,0,14); notice.Size=UDim2.new(0.8,0,0,42); notice.BackgroundColor3=Color3.fromRGB(25,42,61); notice.BackgroundTransparency=0.05; notice.TextColor3=Color3.new(1,1,1); notice.Font=Enum.Font.GothamSemibold; notice.TextSize=13; notice.TextWrapped=true; notice.Visible=false; notice.Parent=gui; corner(notice,12); stroke(notice,Color3.fromRGB(95,135,180),0.25)
local noticeToken=0
local function showNotice(message)
    noticeToken+=1; local token=noticeToken
    notice.Text=tostring(message); notice.Visible=true
    task.delay(3.5,function() if token==noticeToken then notice.Visible=false end end)
end
local function updateMoney(data)
    if type(data)~="table" then return end
    cashLabel.Text=("Bargeld  %s €"):format(tostring(data.Cash or 0))
    bankLabel.Text=("Bank  %s €"):format(tostring(data.Bank or 0))
end
local function updateNeeds()
    for key,entry in pairs(bars) do
        local value=math.clamp(tonumber(player:GetAttribute(key)) or 100,0,100)
        entry.label.Text=({Hunger="Hunger",Thirst="Durst",Energy="Energie"})[key].." "..math.floor(value).."%"
        entry.fill.Size=UDim2.fromScale(value/100,1)
        entry.fill.BackgroundColor3=value<20 and Color3.fromRGB(220,85,80) or value<45 and Color3.fromRGB(230,175,75) or Color3.fromRGB(85,190,145)
    end
end
for _,key in ipairs({"Hunger","Thirst","Energy"}) do player:GetAttributeChangedSignal(key):Connect(updateNeeds) end
player:GetAttributeChangedSignal("Job"):Connect(function() jobText.Text="BERUF  "..tostring(player:GetAttribute("Job") or "Arbeitslos") end)
remotes.MoneyStateUpdated.OnClientEvent:Connect(updateMoney)
remotes.Notify.OnClientEvent:Connect(showNotice)
task.spawn(function()
    while gui.Parent do
        local ok,data=pcall(function() return remotes.GetMoneyState:InvokeServer() end)
        if ok then updateMoney(data) end
        updateNeeds(); jobText.Text="BERUF  "..tostring(player:GetAttribute("Job") or "Arbeitslos")
        task.wait(8)
    end
end)


-- Player identity and connection status remain visible without covering the mobile view.
local identity = Instance.new("TextLabel")
identity.Name = "PlayerIdentity"
identity.AnchorPoint = Vector2.new(0, 1)
identity.Position = UDim2.new(0, 12, 1, -88)
identity.Size = UDim2.fromOffset(190, 18)
identity.BackgroundTransparency = 1
identity.Text = "ID  " .. tostring(player.UserId)
identity.TextColor3 = Color3.fromRGB(155, 174, 198)
identity.Font = Enum.Font.Gotham
identity.TextSize = 10
identity.TextXAlignment = Enum.TextXAlignment.Left
identity.Parent = gui
local function refreshIdentity()
    identity.Text = "ID  " .. tostring(player.UserId) .. "  •  " .. (player:GetAttribute("RealLifeLoaded") and "ONLINE" or "LÄDT")
end
player:GetAttributeChangedSignal("RealLifeLoaded"):Connect(refreshIdentity)
refreshIdentity()

