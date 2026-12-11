-- Real Life | Owner controls. Every action is validated on the server.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local OWNER_USERNAME="balleebasti2311"
local OWNER_USER_ID=nil
local ownerLookupDone=false
local admins={}
local validItems={burger=true,water=true,energy_drink=true,medikit=true,salad_bowl=true,city_keycard=true}
local validVehicles={Kleinwagen=true,Sportwagen=true,SUV=true,Limousine=true}
local function isAdmin(player)
    return (OWNER_USER_ID~=nil and player.UserId==OWNER_USER_ID) or admins[player.UserId]==true
end
task.spawn(function()
    local ok,id=pcall(function() return Players:GetUserIdFromNameAsync(OWNER_USERNAME) end)
    if ok and type(id)=="number" then
        OWNER_USER_ID=id
        print("[Real Life] Owner verified by Roblox username lookup: "..OWNER_USERNAME.." ("..id..")")
    else
        warn("[Real Life] Owner lookup failed; no Owner rights granted. Check username spelling: "..OWNER_USERNAME)
    end
    ownerLookupDone=true
end)
local function targetByName(name)
    if type(name)~="string" or name=="" then return nil end
    for _,player in ipairs(Players:GetPlayers()) do
        if string.lower(player.Name)==string.lower(name) then return player end
    end
end
local function audit(actor,action,target,detail)
    local events=ServerStorage:FindFirstChild("RealLife")
    local event=events and events:FindFirstChild("Events") and events.Events:FindFirstChild("AdminAudit")
    if event then event:Fire({Actor=actor.Name,Action=action,Target=target and target.Name or "-",Detail=tostring(detail or ""),Time=os.time()}) end
    print(("[Real Life Admin] %s -> %s (%s) %s"):format(actor.Name,action,target and target.Name or "-",tostring(detail or "")))
end
local function giveItem(target,item)
    if not validItems[item] then return false end
    local folder=target:FindFirstChild("RealLifeInventory")
    if not folder then folder=Instance.new("Folder"); folder.Name="RealLifeInventory"; folder.Parent=target end
    local value=folder:FindFirstChild(item)
    if not value then value=Instance.new("IntValue"); value.Name=item; value.Parent=folder end
    value.Value=math.clamp(value.Value+1,0,999)
    local items={}
    for _,entry in ipairs(folder:GetChildren()) do if entry:IsA("IntValue") then items[entry.Name]=entry.Value end end
    remotes.InventoryUpdated:FireClient(target,items)
    return true
end
remotes.GetAdminState.OnServerInvoke=function(player)
    local deadline=os.clock()+12
    while not ownerLookupDone and os.clock()<deadline do task.wait(0.1) end
    return {IsAdmin=isAdmin(player),Owner=isAdmin(player) and OWNER_USERNAME or nil,OwnerLookupReady=ownerLookupDone}
end
remotes.AdminAction.OnServerEvent:Connect(function(player,action,targetName,value)
    if not isAdmin(player) then
        warn("[Real Life] Unauthorized admin request from "..player.Name)
        return
    end
    if type(action)~="string" or #action>32 then return end
    local target
    if type(targetName)=="string" and targetName~="" then
        target=targetByName(targetName)
        if not target then remotes.AdminResult:FireClient(player,{Success=false,Message="Spieler nicht gefunden."}); return end
    else
        target=player
    end
    local success=false
    if action=="GiveMoney" then
        local amount=tonumber(value)
        if amount and amount==amount and amount>0 and amount<=10000000 then
            local stats=target:FindFirstChild("leaderstats")
            local bank=stats and stats:FindFirstChild("Bank")
            local cash=stats and stats:FindFirstChild("Cash")
            if bank and cash then
                bank.Value=math.min(2000000000,bank.Value+math.floor(amount))
                remotes.MoneyStateUpdated:FireClient(target,{Cash=cash.Value,Bank=bank.Value})
                success=true
            end
        end
    elseif action=="GiveItem" then
        success=giveItem(target,tostring(value))
    elseif action=="GiveVehicle" then
        local model=tostring(value)
        if validVehicles[model] then target:SetAttribute("OwnedVehicle_"..model,true); success=true end
    elseif action=="Heal" then
        local humanoid=target.Character and target.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.Health=humanoid.MaxHealth; success=true end
    elseif action=="Revive" then
        local humanoid=target.Character and target.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health<=0 then target:LoadCharacter(); success=true end
    elseif action=="Kick" then
        if target~=player then target:Kick("Du wurdest vom Team entfernt."); success=true end
    elseif action=="Freeze" then
        local root=target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if root then root.Anchored=not root.Anchored; success=true end
    elseif action=="Fly" then
        target:SetAttribute("AdminFlyEnabled",not target:GetAttribute("AdminFlyEnabled")); success=true
    elseif action=="Invisible" then
        local character=target.Character
        if character then
            local hidden=not target:GetAttribute("AdminInvisible")
            target:SetAttribute("AdminInvisible",hidden)
            for _,part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") and part.Name~="HumanoidRootPart" then part.Transparency=hidden and 1 or 0 end
            end
            success=true
        end
    elseif action=="Teleport" then
        local actorRoot=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local targetRoot=target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if actorRoot and targetRoot then targetRoot.CFrame=actorRoot.CFrame*CFrame.new(3,0,0); success=true end
    elseif action=="Weather" then
        local event=ServerStorage:FindFirstChild("RealLife") and ServerStorage.RealLife.Events:FindFirstChild("SetWeather")
        if event then event:Fire(tostring(value)); success=true end
    elseif action=="Announce" then
        local message=tostring(value or ""):sub(1,180)
        if message~="" then
            for _,recipient in ipairs(Players:GetPlayers()) do remotes.Notify:FireClient(recipient,message) end
            success=true
        end
    end
    if success then audit(player,action,target,value) end
    remotes.AdminResult:FireClient(player,{Success=success,Action=action,Target=target.Name,Message=success and "Ausgeführt." or "Aktion nicht möglich."})
end)
