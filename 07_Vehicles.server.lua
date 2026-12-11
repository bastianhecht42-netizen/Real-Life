-- Real Life | Vehicle ownership, spawning and despawning
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local garage=workspace:FindFirstChild("RealLifeVehicles") or Instance.new("Folder")
garage.Name="RealLifeVehicles"; garage.Parent=workspace
local catalog={Kleinwagen=18000,Sportwagen=85000,SUV=52000,Limousine=43000}
local spawned={}
local function owned(p,model) return model=="Kleinwagen" or model=="Sportwagen" or model=="SUV" or model=="Limousine" end
remotes.GetVehicleState.OnServerInvoke=function(p) return {Catalog=catalog,Spawned=spawned[p]~=nil} end
remotes.VehicleAction.OnServerEvent:Connect(function(p,action,model)
    if type(model)~="string" or not catalog[model] then return end
    if action=="Buy" then
        local bank=p:FindFirstChild("leaderstats") and p.leaderstats:FindFirstChild("Bank")
        if not bank or bank.Value<catalog[model] then remotes.Notify:FireClient(p,"Nicht genug Geld."); return end
        bank.Value-=catalog[model]
        p:SetAttribute("OwnedVehicle_"..model,true)
        remotes.MoneyStateUpdated:FireClient(p,{Cash=p.leaderstats.Cash.Value,Bank=bank.Value})
        remotes.Notify:FireClient(p,model.." gekauft.")
    elseif action=="Spawn" then
        if not p:GetAttribute("OwnedVehicle_"..model) then remotes.Notify:FireClient(p,"Dieses Fahrzeug gehört dir nicht."); return end
        if spawned[p] then spawned[p]:Destroy(); spawned[p]=nil end
        local folder=ServerStorage:FindFirstChild("Fahrzeuge")
        local template=folder and folder:FindFirstChild(model)
        if not template then remotes.Notify:FireClient(p,"Fahrzeugmodell "..model.." fehlt in ServerStorage/Fahrzeuge."); return end
        local clone=template:Clone()
        clone.Name=p.Name.."_"..model
        clone.Parent=garage
        local root=clone:IsA("Model") and (clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart",true))
        if root and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            if clone:IsA("Model") and not clone.PrimaryPart then clone.PrimaryPart=root end
            clone:PivotTo(p.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,-18))
            spawned[p]=clone
        else clone:Destroy(); remotes.Notify:FireClient(p,"Fahrzeugmodell hat keinen gültigen Fahrzeugkörper.") end
    elseif action=="Despawn" and spawned[p] then spawned[p]:Destroy(); spawned[p]=nil end
end)
Players.PlayerRemoving:Connect(function(p) if spawned[p] then spawned[p]:Destroy() end; spawned[p]=nil end)
