-- Real Life | Basic property ownership and access control
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local remotes = RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local properties = workspace:FindFirstChild("RealLifeProperties") or Instance.new("Folder")
properties.Name="RealLifeProperties"; properties.Parent=workspace
local catalog = {
    ["Kleines Haus"]={price=45000}, ["Einfamilienhaus"]={price=95000},
    ["Villa"]={price=250000}, ["Apartment"]={price=65000}
}
local owned = {}
local function bankOf(p)
    local s=p:FindFirstChild("leaderstats"); return s and s:FindFirstChild("Bank")
end
local function send(p)
    remotes.HousingStateUpdated:FireClient(p,{Owned=owned[p] or {},Catalog=catalog})
end
remotes.GetHousingState.OnServerInvoke=function(p) return {Owned=owned[p] or {},Catalog=catalog} end
remotes.HousingAction.OnServerEvent:Connect(function(p,action,property)
    if type(property)~="string" or not catalog[property] then return end
    owned[p]=owned[p] or {}
    if action=="Buy" then
        local bank=bankOf(p); local price=catalog[property].price
        if owned[p][property] then return end
        if not bank or bank.Value<price then remotes.Notify:FireClient(p,"Nicht genug Geld auf dem Konto."); return end
        bank.Value-=price; owned[p][property]=true
        p:SetAttribute("OwnedHousesJSON",game:GetService("HttpService"):JSONEncode(owned[p]))
        remotes.MoneyStateUpdated:FireClient(p,{Cash=p.leaderstats.Cash.Value,Bank=bank.Value})
        remotes.Notify:FireClient(p,property.." gekauft.")
    elseif action=="Sell" and owned[p][property] then
        local bank=bankOf(p); if not bank then return end
        bank.Value+=math.floor(catalog[property].price*0.9); owned[p][property]=nil
        p:SetAttribute("OwnedHousesJSON",game:GetService("HttpService"):JSONEncode(owned[p]))
        remotes.MoneyStateUpdated:FireClient(p,{Cash=p.leaderstats.Cash.Value,Bank=bank.Value})
    end
    send(p)
end)
Players.PlayerAdded:Connect(function(p)
    owned[p]={}
    task.delay(3,function()
        local ok,profile=pcall(function()
            return game:GetService("ServerStorage").RealLife.Functions.GetPlayerProfile:Invoke(p)
        end)
        if ok and type(profile)=="table" and type(profile.OwnedHouses)=="table" then owned[p]=profile.OwnedHouses end
        p:SetAttribute("OwnedHousesJSON",game:GetService("HttpService"):JSONEncode(owned[p]))
        send(p)
    end)
end)
Players.PlayerRemoving:Connect(function(p) owned[p]=nil end)


-- Property permission query for door scripts; admins do not receive an ownership bypass.
local ServerStorage = game:GetService("ServerStorage")
local serverRoot = ServerStorage:WaitForChild("RealLife")
local accessQuery = serverRoot.Functions:FindFirstChild("CanAccessProperty")
if not accessQuery then
    accessQuery = Instance.new("BindableFunction")
    accessQuery.Name = "CanAccessProperty"
    accessQuery.Parent = serverRoot.Functions
end
accessQuery.OnInvoke = function(player, propertyName)
    if not player or player.Parent ~= Players or type(propertyName) ~= "string" then return false end
    if not catalog[propertyName] then return false end
    return owned[player] ~= nil and owned[player][propertyName] == true
end
local function publishPropertyState(player)
    if player and player.Parent == Players then
        player:SetAttribute("OwnedPropertyCount", owned[player] and #((function()
            local names = {}
            for name, value in pairs(owned[player]) do if value == true then table.insert(names, name) end end
            return names
        end)()) or 0)
        send(player)
    end
end
for _, player in ipairs(Players:GetPlayers()) do
    task.defer(publishPropertyState, player)
end



-- Property permission query for door scripts; admins do not receive an ownership bypass.
local ServerStorage = game:GetService("ServerStorage")
local serverRoot = ServerStorage:WaitForChild("RealLife")
local accessQuery = serverRoot.Functions:FindFirstChild("CanAccessProperty")
if not accessQuery then
    accessQuery = Instance.new("BindableFunction")
    accessQuery.Name = "CanAccessProperty"
    accessQuery.Parent = serverRoot.Functions
end
accessQuery.OnInvoke = function(player, propertyName)
    if not player or player.Parent ~= Players or type(propertyName) ~= "string" then return false end
    if not catalog[propertyName] then return false end
    return owned[player] ~= nil and owned[player][propertyName] == true
end
local function updateOwnedCount(player)
    local total = 0
    for _, isOwned in pairs(owned[player] or {}) do
        if isOwned == true then total += 1 end
    end
    player:SetAttribute("OwnedPropertyCount", total)
end
for _, player in ipairs(Players:GetPlayers()) do
    task.defer(function()
        if player.Parent == Players then
            updateOwnedCount(player)
            send(player)
        end
    end)
end

