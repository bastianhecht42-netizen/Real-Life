-- REAL LIFE | Inventory, consumables, needs and server-authoritative shop purchases
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local catalog={
    burger={Hunger=25},water={Thirst=35},energy_drink={Energy=35,Thirst=10},
    medikit={Health=45},salad_bowl={Hunger=20,Energy=10}
}
local shopCatalog={
    burger={price=35,title="Burger"},water={price=15,title="Wasser"},
    energy_drink={price=45,title="Energy Drink"},medikit={price=120,title="Medikit"},
    salad_bowl={price=55,title="Salatschüssel"}
}
local lastAction={}
local function inventory(player)
    local folder=player:FindFirstChild("RealLifeInventory")
    if not folder then folder=Instance.new("Folder"); folder.Name="RealLifeInventory"; folder.Parent=player end
    return folder
end
local function count(player,item)
    local value=inventory(player):FindFirstChild(item)
    return value and value.Value or 0
end
local function change(player,item,delta)
    if not catalog[item] and item~="city_keycard" then return false end
    local folder=inventory(player)
    local value=folder:FindFirstChild(item)
    if not value then value=Instance.new("IntValue"); value.Name=item; value.Parent=folder end
    if delta>0 and value.Value>=999 then return false end
    value.Value=math.clamp(value.Value+delta,0,999)
    return true
end
local function sync(player)
    local items={}
    for _,value in ipairs(inventory(player):GetChildren()) do
        if value:IsA("IntValue") then items[value.Name]=value.Value end
    end
    remotes.InventoryUpdated:FireClient(player,items)
end
remotes.GetInventory.OnServerInvoke=function(player)
    local items={}
    for _,value in ipairs(inventory(player):GetChildren()) do
        if value:IsA("IntValue") then items[value.Name]=value.Value end
    end
    return items
end
remotes.InventoryAction.OnServerEvent:Connect(function(player,action,item)
    if type(action)~="string" or type(item)~="string" or #item>40 then return end
    local now=os.clock()
    if now-(lastAction[player] or 0)<0.3 then return end
    lastAction[player]=now
    if action=="Use" then
        local effects=catalog[item]
        if not effects or count(player,item)<1 then return end
        change(player,item,-1)
        for key,amount in pairs(effects) do
            if key=="Health" then
                local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then humanoid.Health=math.min(humanoid.MaxHealth,humanoid.Health+amount) end
            else
                player:SetAttribute(key,math.clamp((player:GetAttribute(key) or 100)+amount,0,100))
            end
        end
        sync(player)
        remotes.Notify:FireClient(player,shopCatalog[item].title.." verwendet.")
    elseif action=="Buy" then
        local product=shopCatalog[item]
        if not product then return end
        if count(player,item)>=999 then remotes.Notify:FireClient(player,"Du kannst davon nicht mehr tragen."); return end
        local stats=player:FindFirstChild("leaderstats")
        local bank=stats and stats:FindFirstChild("Bank")
        local cash=stats and stats:FindFirstChild("Cash")
        if not bank or not cash then remotes.Notify:FireClient(player,"Dein Konto ist noch nicht bereit."); return end
        if bank.Value<product.price then remotes.Notify:FireClient(player,"Nicht genug Geld auf dem Bankkonto."); return end
        bank.Value-=product.price
        if not change(player,item,1) then
            bank.Value+=product.price
            remotes.Notify:FireClient(player,"Kauf fehlgeschlagen. Dein Geld wurde zurückerstattet.")
            return
        end
        remotes.MoneyStateUpdated:FireClient(player,{Cash=cash.Value,Bank=bank.Value})
        remotes.Notify:FireClient(player,product.title.." gekauft.")
        sync(player)
    end
end)
local function loadInventory(player)
    task.spawn(function()
        local deadline=os.clock()+30
        while player.Parent==Players and player:GetAttribute("RealLifeLoaded")~=true and os.clock()<deadline do task.wait(0.2) end
        if player.Parent~=Players then return end
        local server=ServerStorage:WaitForChild("RealLife")
        local loaded
        local ok,result=pcall(function() return server.Functions.GetPlayerProfile:Invoke(player) end)
        if ok then loaded=result end
        if type(loaded)=="table" and type(loaded.Inventory)=="table" then
            for item,amount in pairs(loaded.Inventory) do
                if type(item)=="string" and (catalog[item] or item=="city_keycard") and type(amount)=="number" and amount>0 then
                    local folder=inventory(player)
                    local value=folder:FindFirstChild(item)
                    if not value then value=Instance.new("IntValue"); value.Name=item; value.Parent=folder end
                    value.Value=math.clamp(math.floor(amount),0,999)
                end
            end
        end
        sync(player)
    end)
end
Players.PlayerAdded:Connect(loadInventory)
for _,player in ipairs(Players:GetPlayers()) do loadInventory(player) end
Players.PlayerRemoving:Connect(function(player) lastAction[player]=nil end)
task.spawn(function()
    while true do
        task.wait(60)
        for _,player in ipairs(Players:GetPlayers()) do
            for _,key in ipairs({"Hunger","Thirst","Energy"}) do
                local loss=key=="Energy" and 1 or 2
                player:SetAttribute(key,math.max(0,(player:GetAttribute(key) or 100)-loss))
            end
        end
    end
end)


-- Server-side inventory bridge used by admin rewards, missions and city interactions.
local serverRoot = ServerStorage:WaitForChild("RealLife")
local giveItemFunction = serverRoot.Functions:FindFirstChild("GivePlayerItem")
if not giveItemFunction then
    giveItemFunction = Instance.new("BindableFunction")
    giveItemFunction.Name = "GivePlayerItem"
    giveItemFunction.Parent = serverRoot.Functions
end
giveItemFunction.OnInvoke = function(player, item, amount)
    if not player or player.Parent ~= Players or type(item) ~= "string" then return false end
    amount = math.floor(tonumber(amount) or 1)
    if amount < 1 or amount > 50 then return false end
    if not catalog[item] and item ~= "city_keycard" then return false end
    if count(player, item) + amount > 999 then return false end
    for _ = 1, amount do
        if not change(player, item, 1) then return false end
    end
    sync(player)
    return true
end
local changedEvent = serverRoot.Events:FindFirstChild("InventoryChanged")
if changedEvent and changedEvent:IsA("BindableEvent") then
    changedEvent.Event:Connect(function(player)
        if player and player.Parent == Players then sync(player) end
    end)
end



-- Server-side inventory bridge used by admin rewards, missions and city interactions.
local serverRoot = ServerStorage:WaitForChild("RealLife")
local giveItemFunction = serverRoot.Functions:FindFirstChild("GivePlayerItem")
if not giveItemFunction then
    giveItemFunction = Instance.new("BindableFunction")
    giveItemFunction.Name = "GivePlayerItem"
    giveItemFunction.Parent = serverRoot.Functions
end
giveItemFunction.OnInvoke = function(player, item, amount)
    if not player or player.Parent ~= Players or type(item) ~= "string" then return false end
    amount = math.floor(tonumber(amount) or 1)
    if amount < 1 or amount > 50 then return false end
    if not catalog[item] and item ~= "city_keycard" then return false end
    if count(player, item) + amount > 999 then return false end
    for _ = 1, amount do
        if not change(player, item, 1) then return false end
    end
    sync(player)
    return true
end
local changedEvent = serverRoot.Events:FindFirstChild("InventoryChanged")
if changedEvent and changedEvent:IsA("BindableEvent") then
    changedEvent.Event:Connect(function(player)
        if player and player.Parent == Players then sync(player) end
    end)
end

