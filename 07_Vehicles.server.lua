-- Real Life | Vehicle ownership, spawning and despawning
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local garage=workspace:FindFirstChild("RealLifeVehicles") or Instance.new("Folder")
garage.Name="RealLifeVehicles"; garage.Parent=workspace
local catalog={Kleinwagen=18000,Sportwagen=85000,SUV=52000,Limousine=43000}
local spawned={}
local publishVehicle
local function isValidModel(model) return type(model)=="string" and catalog[model]~=nil end
local function getBank(player)
    local stats=player:FindFirstChild("leaderstats")
    return stats and stats:FindFirstChild("Bank")
end
local function sendState(player)
    local owned={}
    for model in pairs(catalog) do owned[model]=player:GetAttribute("OwnedVehicle_"..model)==true end
    remotes.VehicleStateUpdated:FireClient(player,{Catalog=catalog,Owned=owned,Spawned=spawned[player]~=nil})
end
remotes.GetVehicleState.OnServerInvoke=function(player)
    local owned={}
    for model in pairs(catalog) do owned[model]=player:GetAttribute("OwnedVehicle_"..model)==true end
    return {Catalog=catalog,Owned=owned,Spawned=spawned[player]~=nil}
end
remotes.VehicleAction.OnServerEvent:Connect(function(player,action,model)
    if not isValidModel(model) or type(action)~="string" then return end
    if action=="Buy" then
        local bank=getBank(player)
        if player:GetAttribute("OwnedVehicle_"..model)==true then
            remotes.Notify:FireClient(player,"Du besitzt dieses Fahrzeug bereits.")
            return
        end
        if not bank or bank.Value<catalog[model] then
            remotes.Notify:FireClient(player,"Nicht genug Geld auf dem Konto.")
            return
        end
        bank.Value-=catalog[model]
        player:SetAttribute("OwnedVehicle_"..model,true)
        local stats=player:FindFirstChild("leaderstats")
        remotes.MoneyStateUpdated:FireClient(player,{Cash=stats and stats.Cash.Value or 0,Bank=bank.Value})
        remotes.Notify:FireClient(player,model.." gekauft.")
        sendState(player)
    elseif action=="Spawn" then
        if player:GetAttribute("OwnedVehicle_"..model)~=true then
            remotes.Notify:FireClient(player,"Dieses Fahrzeug gehört dir nicht.")
            return
        end
        if spawned[player] then
            spawned[player]:Destroy()
            spawned[player]=nil
        end
        local folder=ServerStorage:FindFirstChild("Fahrzeuge")
        local template=folder and folder:FindFirstChild(model)
        if not template or not (template:IsA("Model") or template:IsA("BasePart")) then
            remotes.Notify:FireClient(player,"Fahrzeugmodell "..model.." fehlt oder ist ungültig in ServerStorage/Fahrzeuge.")
            sendState(player)
            return
        end
        local character=player.Character
        local characterRoot=character and character:FindFirstChild("HumanoidRootPart")
        if not characterRoot then return end
        local clone=template:Clone()
        clone.Name=player.Name.."_"..model
        clone.Parent=garage
        local root
        if clone:IsA("Model") then
            root=clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart",true)
            if root and not clone.PrimaryPart then clone.PrimaryPart=root end
        else
            root=clone
        end
        if not root then
            clone:Destroy()
            remotes.Notify:FireClient(player,"Das Fahrzeugmodell enthält kein BasePart.")
            return
        end
        clone:PivotTo(characterRoot.CFrame*CFrame.new(0,0,-18))
        if root:IsA("BasePart") then pcall(function() root:SetNetworkOwner(player) end) end
        clone:SetAttribute("VehicleOwnerUserId",player.UserId)
        clone:SetAttribute("VehicleModel",model)
        spawned[player]=clone
        publishVehicle(player,model,"Spawn")
        sendState(player)
    elseif action=="Despawn" then
        if spawned[player] then spawned[player]:Destroy(); spawned[player]=nil end
        publishVehicle(player,model,"Despawn")
        sendState(player)
    end
end)
Players.PlayerRemoving:Connect(function(player)
    if spawned[player] then spawned[player]:Destroy() end
    spawned[player]=nil
end)


-- Vehicle lifecycle safeguards and integration notifications.
local serverRoot = ServerStorage:WaitForChild("RealLife")
local vehicleChanged = serverRoot.Events:FindFirstChild("VehicleChanged")
publishVehicle = function(player, modelName, action)
    if vehicleChanged and vehicleChanged:IsA("BindableEvent") then
        vehicleChanged:Fire(player, modelName, action)
    end
    player:SetAttribute("VehicleSpawned", spawned[player] ~= nil)
end
local function removeVehicle(player)
    local vehicle = spawned[player]
    if vehicle then
        spawned[player] = nil
        vehicle:Destroy()
        publishVehicle(player, "", "Despawn")
    end
end
Players.PlayerAdded:Connect(function(player)
    player.CharacterRemoving:Connect(function()
        removeVehicle(player)
    end)
end)
for _, player in ipairs(Players:GetPlayers()) do
    player.CharacterRemoving:Connect(function() removeVehicle(player) end)
end

