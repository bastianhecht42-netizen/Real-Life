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


-- Runtime integrity checks and shared configuration for connected systems.
local config = getOrCreate(shared, "Folder", "Configuration")
getOrCreate(config, "NumberValue", "AutosaveSeconds").Value = 10
getOrCreate(config, "IntValue", "MaximumAccountBalance").Value = 2000000000
getOrCreate(config, "IntValue", "MaximumInventoryStack").Value = 999
getOrCreate(config, "NumberValue", "InteractionDistance").Value = 10
local healthFunction = getOrCreate(serverFunctions, "BindableFunction", "GetSystemHealth")
healthFunction.OnInvoke = function()
    local report = {Ready = shared.SystemsReady.Value, Remotes = 0, ServerEvents = 0, ServerFunctions = 0}
    for _, object in ipairs(remotes:GetChildren()) do
        if object:IsA("RemoteEvent") or object:IsA("RemoteFunction") then report.Remotes += 1 end
    end
    for _, object in ipairs(serverEvents:GetChildren()) do
        if object:IsA("BindableEvent") then report.ServerEvents += 1 end
    end
    for _, object in ipairs(serverFunctions:GetChildren()) do
        if object:IsA("BindableFunction") then report.ServerFunctions += 1 end
    end
    return report
end
for _, remote in ipairs(remotes:GetChildren()) do
    if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then
        remote:SetAttribute("RealLifeManaged", true)
    end
end



-- Runtime integrity checks and shared configuration for connected systems.
local config = getOrCreate(shared, "Folder", "Configuration")
getOrCreate(config, "NumberValue", "AutosaveSeconds").Value = 10
getOrCreate(config, "IntValue", "MaximumAccountBalance").Value = 2000000000
getOrCreate(config, "IntValue", "MaximumInventoryStack").Value = 999
getOrCreate(config, "NumberValue", "InteractionDistance").Value = 10
local healthFunction = getOrCreate(serverFunctions, "BindableFunction", "GetSystemHealth")
healthFunction.OnInvoke = function()
    local report = {Ready = shared.SystemsReady.Value, Remotes = 0, ServerEvents = 0, ServerFunctions = 0}
    for _, object in ipairs(remotes:GetChildren()) do
        if object:IsA("RemoteEvent") or object:IsA("RemoteFunction") then report.Remotes += 1 end
    end
    for _, object in ipairs(serverEvents:GetChildren()) do
        if object:IsA("BindableEvent") then report.ServerEvents += 1 end
    end
    for _, object in ipairs(serverFunctions:GetChildren()) do
        if object:IsA("BindableFunction") then report.ServerFunctions += 1 end
    end
    return report
end
for _, remote in ipairs(remotes:GetChildren()) do
    if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then remote:SetAttribute("RealLifeManaged", true) end
end

