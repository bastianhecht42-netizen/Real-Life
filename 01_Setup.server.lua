-- Real Life | 01_Setup.server.lua
-- Place in ServerScriptService. Standalone bootstrap; no ModuleScripts required.
-- Creates the shared folders/remotes used by the other Real Life scripts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")

local function getOrCreate(parent, className, name)
    local object = parent:FindFirstChild(name)
    if object and object.ClassName ~= className then
        warn(("[Real Life] Replacing %s because its class was %s, expected %s")
            :format(object:GetFullName(), object.ClassName, className))
        object:Destroy()
        object = nil
    end
    if not object then
        object = Instance.new(className)
        object.Name = name
        object.Parent = parent
    end
    return object
end

local root = getOrCreate(ReplicatedStorage, "Folder", "RealLife")
local remotes = getOrCreate(root, "Folder", "Remotes")
local shared = getOrCreate(root, "Folder", "Shared")
local serverRoot = getOrCreate(ServerStorage, "Folder", "RealLife")
local serverEvents = getOrCreate(serverRoot, "Folder", "Events")
local serverFunctions = getOrCreate(serverRoot, "Folder", "Functions")

local remoteEvents = {
    "Notify", "MoneyAction", "MoneyStateUpdated", "InventoryAction",
    "InventoryUpdated", "JobAction", "JobStateUpdated", "HousingAction",
    "HousingStateUpdated", "VehicleAction", "VehicleStateUpdated",
    "NeedsUpdated", "WeatherUpdated", "AdminAction", "AdminResult",
    "PhoneAction", "PhoneNotification", "Interaction"
}

local remoteFunctions = {
    "GetPlayerState", "GetMoneyState", "GetInventory", "GetJobState",
    "GetHousingState", "GetVehicleState", "GetWeatherState", "GetAdminState"
}

for _, name in ipairs(remoteEvents) do
    getOrCreate(remotes, "RemoteEvent", name)
end

for _, name in ipairs(remoteFunctions) do
    getOrCreate(remotes, "RemoteFunction", name)
end

getOrCreate(shared, "StringValue", "GameVersion").Value = "1.0.0"
getOrCreate(shared, "BoolValue", "SystemsReady").Value = true

-- Bindable events/functions are server-only integration points.
for _, name in ipairs({
    "PlayerLoaded", "MoneyChanged", "InventoryChanged", "JobChanged",
    "HousingChanged", "VehicleChanged", "AdminAudit"
}) do
    getOrCreate(serverEvents, "BindableEvent", name)
end

for _, name in ipairs({
    "GetPlayerProfile", "UpdatePlayerMoney", "GivePlayerItem",
    "AddAdminLog", "GetOwnedVehicles"
}) do
    getOrCreate(serverFunctions, "BindableFunction", name)
end

Players.PlayerAdded:Connect(function(player)
    player:SetAttribute("RealLifeLoaded", false)
    player:SetAttribute("RealLifeVersion", "1.0.0")
end)

print("[Real Life] Bootstrap ready. Remotes and server integration points created.")
