-- Real Life | Player data, leaderstats and 10-second autosave
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("RealLife_PlayerData_v1")
local profiles = {}
local DEFAULT = {
    Cash = 2500, Bank = 5000, Hunger = 100, Thirst = 100, Energy = 100,
    Inventory = {}, Job = "Arbeitslos", OwnedHouses = {}, OwnedVehicles = {},
    PlayTime = 0
}
local function copyTable(source)
    local result = {}
    for k, v in pairs(source) do
        result[k] = type(v) == "table" and copyTable(v) or v
    end
    return result
end
local function apply(player, data)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    for _, key in ipairs({"Cash", "Bank"}) do
        local value = Instance.new("IntValue")
        value.Name = key
        value.Value = math.max(0, math.floor(tonumber(data[key]) or DEFAULT[key]))
        value.Parent = stats
    end
    for _, key in ipairs({"Hunger", "Thirst", "Energy"}) do
        player:SetAttribute(key, math.clamp(tonumber(data[key]) or 100, 0, 100))
    end
    player:SetAttribute("Job", tostring(data.Job or "Arbeitslos"))
    player:SetAttribute("PlayTime", tonumber(data.PlayTime) or 0)
    profiles[player] = data
    for _, key in ipairs({"Inventory", "OwnedHouses", "OwnedVehicles"}) do
        if type(data[key]) ~= "table" then data[key] = {} end
    end
    for model, yes in pairs(data.OwnedVehicles) do
        if yes == true then player:SetAttribute("OwnedVehicle_" .. model, true) end
    end
    local server = game:GetService("ServerStorage"):WaitForChild("RealLife")
    server.Events.PlayerLoaded:Fire(player)
    player:SetAttribute("RealLifeLoaded", true)
end
local function snapshot(player)
    local data = profiles[player]
    if not data then return nil end
    local stats = player:FindFirstChild("leaderstats")
    if stats then
        for _, key in ipairs({"Cash", "Bank"}) do
            local v = stats:FindFirstChild(key)
            if v then data[key] = v.Value end
        end
    end
    for _, key in ipairs({"Hunger", "Thirst", "Energy", "Job", "PlayTime"}) do
        local v = player:GetAttribute(key)
        if v ~= nil then data[key] = v end
    end
    local inventory = player:FindFirstChild("RealLifeInventory")
    if inventory then
        data.Inventory = {}
        for _, item in ipairs(inventory:GetChildren()) do
            if item:IsA("IntValue") and item.Value > 0 then data.Inventory[item.Name] = item.Value end
        end
    end
    local okH, houses = pcall(function() return game:GetService("HttpService"):JSONDecode(player:GetAttribute("OwnedHousesJSON") or "{}") end)
    if okH and type(houses) == "table" then data.OwnedHouses = houses end
    data.OwnedVehicles = {}
    for attr, value in pairs(player:GetAttributes()) do
        if string.sub(attr, 1, 13) == "OwnedVehicle_" and value == true then
            data.OwnedVehicles[string.sub(attr, 14)] = true
        end
    end
    return copyTable(data)
end
local server = game:GetService("ServerStorage"):WaitForChild("RealLife")
server.Functions.GetPlayerProfile.OnInvoke = function(player)
    return profiles[player] and snapshot(player) or nil
end
local function save(player)
    local data = snapshot(player)
    if not data then return end
    local key = "u_" .. player.UserId
    local ok, err = pcall(function()
        store:UpdateAsync(key, function() return data end)
    end)
    if not ok then warn("[Real Life] Save failed for " .. player.Name .. ": " .. tostring(err)) end
end
Players.PlayerAdded:Connect(function(player)
    local data = copyTable(DEFAULT)
    local ok, loaded = pcall(function() return store:GetAsync("u_" .. player.UserId) end)
    if ok and type(loaded) == "table" then
        for k, v in pairs(loaded) do data[k] = v end
    elseif not ok then
        warn("[Real Life] Data load failed for " .. player.Name .. "; defaults used")
    end
    apply(player, data)
end)
Players.PlayerRemoving:Connect(function(player) save(player); profiles[player] = nil end)
task.spawn(function()
    while true do
        task.wait(10)
        for _, player in ipairs(Players:GetPlayers()) do
            if profiles[player] then
                player:SetAttribute("PlayTime", (player:GetAttribute("PlayTime") or 0) + 10)
                save(player)
            end
        end
    end
end)
game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do task.spawn(save, player) end
    task.wait(3)
end)
