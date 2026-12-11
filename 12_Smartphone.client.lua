-- REAL LIFE | Smartphone dashboard with Bank, Jobs, Immobilien and Inventar
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local gui=Instance.new("ScreenGui"); gui.Name="RealLifePhone"; gui.ResetOnSpawn=false; gui.DisplayOrder=20; gui.Parent=player:WaitForChild("PlayerGui")
local function round(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 10); c.Parent=o end
local function label(parent,text,pos,size,fontSize,color,bold)
    local t=Instance.new("TextLabel"); t.Position=pos; t.Size=size; t.BackgroundTransparency=1; t.Text=text; t.TextColor3=color or Color3.fromRGB(240,245,252); t.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium; t.TextSize=fontSize or 13; t.TextXAlignment=Enum.TextXAlignment.Left; t.TextYAlignment=Enum.TextYAlignment.Center; t.Parent=parent; return t
end
local function button(parent,text,pos,size,callback,muted)
    local b=Instance.new("TextButton"); b.Position=pos; b.Size=size; b.Text=text; b.TextWrapped=true; b.Font=Enum.Font.GothamSemibold; b.TextSize=12; b.TextColor3=Color3.fromRGB(245,248,255); b.BackgroundColor3=muted and Color3.fromRGB(38,48,64) or Color3.fromRGB(39,91,133); b.AutoButtonColor=true; b.Parent=parent; round(b,9); b.MouseButton1Click:Connect(callback); return b
end
local toggle=Instance.new("TextButton"); toggle.Name="PhoneToggle"; toggle.AnchorPoint=Vector2.new(1,1); toggle.Position=UDim2.new(1,-14,1,-18); toggle.Size=UDim2.fromOffset(58,58); toggle.Text="PHONE"; toggle.TextSize=11; toggle.Font=Enum.Font.GothamBold; toggle.TextColor3=Color3.new(1,1,1); toggle.BackgroundColor3=Color3.fromRGB(35,105,165); toggle.Parent=gui; round(toggle,18)
local panel=Instance.new("Frame"); panel.Name="PhonePanel"; panel.AnchorPoint=Vector2.new(1,1); panel.Position=UDim2.new(1,-12,1,-88); panel.Size=UDim2.new(0.9,0,0.72,0); panel.BackgroundColor3=Color3.fromRGB(14,20,30); panel.Visible=false; panel.Parent=gui; round(panel,18)
local constraint=Instance.new("UISizeConstraint"); constraint.MaxSize=Vector2.new(430,610); constraint.MinSize=Vector2.new(280,360); constraint.Parent=panel
local header=Instance.new("Frame"); header.Size=UDim2.new(1,0,0,58); header.BackgroundColor3=Color3.fromRGB(24,38,56); header.BorderSizePixel=0; header.Parent=panel; round(header,18)
label(header,"REAL LIFE  /  SMARTPHONE",UDim2.fromOffset(16,7),UDim2.new(1,-65,0,19),13,nil,true)
label(header,"Deine Stadt. Dein Alltag.",UDim2.fromOffset(16,29),UDim2.new(1,-65,0,17),10,Color3.fromRGB(160,183,210),false)
local close=button(header,"×",UDim2.new(1,-44,0,10),UDim2.fromOffset(32,32),function() panel.Visible=false end,true)
local tabs=Instance.new("Frame"); tabs.Position=UDim2.fromOffset(10,66); tabs.Size=UDim2.new(1,-20,0,38); tabs.BackgroundTransparency=1; tabs.Parent=panel
local content=Instance.new("ScrollingFrame"); content.Position=UDim2.fromOffset(10,112); content.Size=UDim2.new(1,-20,1,-122); content.BackgroundTransparency=1; content.BorderSizePixel=0; content.ScrollBarThickness=4; content.AutomaticCanvasSize=Enum.AutomaticSize.Y; content.CanvasSize=UDim2.new(); content.Parent=panel
local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,8); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=content
local activeTab="Bank"
local activeShopName="Supermarkt"
local function clearContent()
    for _,child in ipairs(content:GetChildren()) do if child:IsA("GuiObject") and child~=layout then child:Destroy() end end
end
local function row(textValue,description,order)
    local box=Instance.new("Frame"); box.Size=UDim2.new(1,-4,0,58); box.BackgroundColor3=Color3.fromRGB(25,34,48); box.LayoutOrder=order or 1; box.Parent=content; round(box,10)
    label(box,textValue,UDim2.fromOffset(11,5),UDim2.new(1,-22,0,20),12,nil,true)
    label(box,description,UDim2.fromOffset(11,27),UDim2.new(1,-22,0,22),10,Color3.fromRGB(160,177,198),false)
    return box
end
local function input(parent,placeholder,pos,size)
    local t=Instance.new("TextBox"); t.Position=pos; t.Size=size; t.PlaceholderText=placeholder; t.Text=""; t.ClearTextOnFocus=false; t.Font=Enum.Font.GothamMedium; t.TextSize=12; t.TextColor3=Color3.new(1,1,1); t.PlaceholderColor3=Color3.fromRGB(150,160,175); t.BackgroundColor3=Color3.fromRGB(35,45,61); t.Parent=parent; round(t,8); return t
end
local function showBank()
    clearContent()
    local state={Cash=0,Bank=0}; pcall(function() state=remotes.GetMoneyState:InvokeServer() or state end)
    row("Kontostand","Bargeld: "..tostring(state.Cash or 0).." €  •  Bank: "..tostring(state.Bank or 0).." €",1)
    local amount=input(content,"Betrag in Euro",UDim2.fromOffset(0,0),UDim2.new(1,-4,0,40)); amount.LayoutOrder=2
    local deposit=row("Einzahlen","Bargeld auf dein Bankkonto einzahlen",3)
    button(deposit,"EINZAHLEN",UDim2.new(1,-112,0,11),UDim2.fromOffset(100,36),function() remotes.MoneyAction:FireServer("Deposit",tonumber(amount.Text)) end)
    local withdraw=row("Abheben","Geld vom Bankkonto abheben",4)
    button(withdraw,"ABHEBEN",UDim2.new(1,-112,0,11),UDim2.fromOffset(100,36),function() remotes.MoneyAction:FireServer("Withdraw",tonumber(amount.Text)) end)
    local recipient=input(content,"Roblox-Spielername",UDim2.fromOffset(0,0),UDim2.new(1,-4,0,40)); recipient.LayoutOrder=5
    local transfer=row("Überweisung","Sende Geld an einen Spieler",6)
    button(transfer,"SENDEN",UDim2.new(1,-112,0,11),UDim2.fromOffset(100,36),function() remotes.MoneyAction:FireServer("Transfer",tonumber(amount.Text),recipient.Text) end)
end
local function showJobs()
    clearContent()
    local ok,data=pcall(function() return remotes.GetJobState:InvokeServer() end)
    if not ok or type(data)~="table" or type(data.Available)~="table" then row("Berufe nicht verfügbar","Bitte versuche es später erneut."); return end
    row("Dein Beruf",tostring(data.Job or "Arbeitslos"),1)
    local names={}; for name in pairs(data.Available) do table.insert(names,name) end; table.sort(names)
    for i,name in ipairs(names) do
        local info=data.Available[name]
        local item=row(name,(tostring(info.salary or 0).." € Grundgehalt je 5 Minuten"),i+1)
        button(item,"WÄHLEN",UDim2.new(1,-102,0,11),UDim2.fromOffset(90,36),function() remotes.JobAction:FireServer("Select",name) end)
    end
end
local function showHomes()
    clearContent()
    local ok,data=pcall(function() return remotes.GetHousingState:InvokeServer() end)
    if not ok or type(data)~="table" or type(data.Catalog)~="table" then row("Immobilien nicht verfügbar","Daten konnten nicht geladen werden."); return end
    local names={}; for name in pairs(data.Catalog) do table.insert(names,name) end; table.sort(names)
    row("Immobilienmarkt","Kaufe oder verkaufe eine Immobilie. Prüfe den Preis vor dem Kauf.",1)
    for i,name in ipairs(names) do
        local info=data.Catalog[name]; local owned=data.Owned and data.Owned[name]==true
        local item=row(name,tostring(info.price or 0).." €  •  "..(owned and "In deinem Besitz" or "Noch verfügbar"),i+1)
        button(item,owned and "VERKAUFEN" or "KAUFEN",UDim2.new(1,-108,0,11),UDim2.fromOffset(96,36),function()
            remotes.HousingAction:FireServer(owned and "Sell" or "Buy",name)
            task.delay(0.25,showHomes)
        end,owned)
    end
end
local function showShop()
    clearContent()
    row(activeShopName,"Waren kaufen • Bezahlung über dein Bankkonto",1)
    local goods={{id="burger",name="Burger",price=35,desc="+25 Hunger"},{id="water",name="Wasser",price=15,desc="+35 Durst"},{id="energy_drink",name="Energy Drink",price=45,desc="+35 Energie, +10 Durst"},{id="medikit",name="Medikit",price=120,desc="+45 Gesundheit"},{id="salad_bowl",name="Salatschüssel",price=55,desc="+20 Hunger, +10 Energie"}}
    for i,product in ipairs(goods) do
        local item=row(product.name,product.desc.."  •  "..product.price.." €",i+1)
        button(item,"KAUFEN",UDim2.new(1,-102,0,11),UDim2.fromOffset(90,36),function()
            remotes.InventoryAction:FireServer("Buy",product.id)
        end)
    end
end
local function showInventory()
    clearContent()
    local ok,data=pcall(function() return remotes.GetInventory:InvokeServer() end)
    if not ok or type(data)~="table" then row("Inventar nicht verfügbar","Bitte versuche es später erneut."); return end
    local names={}; for name,count in pairs(data) do if tonumber(count) and count>0 then table.insert(names,name) end end; table.sort(names)
    if #names==0 then row("Dein Inventar ist leer","Kaufe Waren in Geschäften oder erhalte Items."); return end
    for i,name in ipairs(names) do
        local item=row(name,"Anzahl: "..tostring(data[name]),i)
        button(item,"BENUTZEN",UDim2.new(1,-108,0,11),UDim2.fromOffset(96,36),function() remotes.InventoryAction:FireServer("Use",name); task.delay(0.2,showInventory) end)
    end
end
local renderers={Bank=showBank,Berufe=showJobs,Immobilien=showHomes,Inventar=showInventory,Shop=showShop}
local function render(tab)
    activeTab=tab
    for _,child in ipairs(tabs:GetChildren()) do if child:IsA("TextButton") then child.BackgroundColor3=child.Name==tab and Color3.fromRGB(42,112,166) or Color3.fromRGB(34,45,61) end end
    renderers[tab]()
end
for i,name in ipairs({"Bank","Berufe","Immobilien","Inventar","Shop"}) do
    local b=button(tabs,name,UDim2.new((i-1)*0.2,1,0,0),UDim2.new(0.2,-3,1,0),function() render(name) end,true)
    b.Name=name
end
toggle.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible; if panel.Visible then render(activeTab) end end)
remotes.HousingStateUpdated.OnClientEvent:Connect(function() if panel.Visible and activeTab=="Immobilien" then showHomes() end end)
remotes.InventoryUpdated.OnClientEvent:Connect(function()
    if panel.Visible and activeTab=="Inventar" then showInventory()
    elseif panel.Visible and activeTab=="Shop" then showShop() end
end)
remotes.PhoneAction.OnClientEvent:Connect(function(payload)
    if type(payload)~="table" then return end
    if payload.OpenTab=="Shop" or payload.OpenTab=="Bank" then
        activeShopName=type(payload.ShopName)=="string" and payload.ShopName or "Supermarkt"
        panel.Visible=true
        render(payload.OpenTab)
    end
end)


-- Keep open phone panels synchronized and show compact feedback after server actions.
local phoneToast = Instance.new("TextLabel")
phoneToast.Name = "PhoneToast"
phoneToast.AnchorPoint = Vector2.new(0.5, 1)
phoneToast.Position = UDim2.new(0.5, 0, 1, -8)
phoneToast.Size = UDim2.new(1, -24, 0, 30)
phoneToast.BackgroundColor3 = Color3.fromRGB(34, 76, 105)
phoneToast.TextColor3 = Color3.new(1, 1, 1)
phoneToast.Font = Enum.Font.GothamSemibold
phoneToast.TextSize = 11
phoneToast.TextWrapped = true
phoneToast.Visible = false
phoneToast.ZIndex = 5
phoneToast.Parent = panel
round(phoneToast, 8)
local toastSequence = 0
remotes.Notify.OnClientEvent:Connect(function(message)
    if not panel.Visible or type(message) ~= "string" then return end
    toastSequence += 1
    local currentSequence = toastSequence
    phoneToast.Text = message:sub(1, 100)
    phoneToast.Visible = true
    task.delay(2.5, function()
        if currentSequence == toastSequence then phoneToast.Visible = false end
    end)
end)
remotes.MoneyStateUpdated.OnClientEvent:Connect(function()
    if panel.Visible and activeTab == "Bank" then task.defer(showBank) end
end)

