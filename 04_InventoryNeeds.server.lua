-- Real Life | Inventory, consumables and needs
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local remotes = RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local catalog = {
    burger={Hunger=25}, water={Thirst=35}, energy_drink={Energy=35,Thirst=10},
    medikit={Health=45}, salad_bowl={Hunger=20,Energy=10}
}
local function inventory(player)
    local data = player:FindFirstChild("RealLifeInventory")
    if not data then
        data = Instance.new("Folder"); data.Name = "RealLifeInventory"; data.Parent = player
    end
    return data
end
local function count(player, item)
    local v = inventory(player):FindFirstChild(item)
    return v and v.Value or 0
end
local function change(player, item, delta)
    if not catalog[item] and item ~= "city_keycard" then return false end
    local folder = inventory(player)
    local v = folder:FindFirstChild(item)
    if not v then v = Instance.new("IntValue"); v.Name=item; v.Parent=folder end
    v.Value = math.clamp(v.Value + delta, 0, 999)
    return true
end
local function sync(player)
    local items = {}
    for _, v in ipairs(inventory(player):GetChildren()) do items[v.Name] = v.Value end
    remotes.InventoryUpdated:FireClient(player, items)
end
remotes.GetInventory.OnServerInvoke = function(player)
    local items = {}
    for _, v in ipairs(inventory(player):GetChildren()) do items[v.Name] = v.Value end
    return items
end
remotes.InventoryAction.OnServerEvent:Connect(function(player, action, item)
    if type(item) ~= "string" or #item > 40 then return end
    if action == "Use" then
        local effects = catalog[item]
        if not effects or count(player,item) < 1 then return end
        change(player,item,-1)
        for key, amount in pairs(effects) do
            if key == "Health" then
                local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.Health = math.min(hum.MaxHealth, hum.Health + amount) end
            else
                player:SetAttribute(key, math.clamp((player:GetAttribute(key) or 100)+amount,0,100))
            end
        end
        sync(player)
    end
end)
Players.PlayerAdded:Connect(function(player)
    task.wait(2)
    local profile = game:GetService("ServerStorage"):WaitForChild("RealLife")
    local fn = profile.Functions.GetPlayerProfile
    -- Data is also represented in the folder for reliable client replication.
    local folder = inventory(player)
    local loaded = fn:Invoke(player)
    if type(loaded) == "table" and type(loaded.Inventory) == "table" then
        for item, amount in pairs(loaded.Inventory) do
            if type(item)=="string" and type(amount)=="number" and amount>0 then change(player,item,math.floor(amount)) end
        end
    end
    sync(player)
end)
task.spawn(function()
    while true do
        task.wait(60)
        for _, player in ipairs(Players:GetPlayers()) do
            for _, key in ipairs({"Hunger","Thirst","Energy"}) do
                local loss = key=="Energy" and 1 or 2
                player:SetAttribute(key, math.max(0,(player:GetAttribute(key) or 100)-loss))
            end
        end
    end
end)
