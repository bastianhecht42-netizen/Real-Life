-- Real Life | Owner controls. Every action is validated on the server.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local DataStoreService=game:GetService("DataStoreService")
local auditStore=DataStoreService:GetDataStore("RealLife_AdminAudit_v1")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local OWNER_USERNAME="ballerbasti2311"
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
    local entry={Actor=actor.Name,ActorUserId=actor.UserId,Action=action,Target=target and target.Name or "-",TargetUserId=target and target.UserId or 0,Detail=tostring(detail or ""):sub(1,160),Time=os.time()}
    if event then event:Fire(entry) end
    print(("[Real Life Admin] %s -> %s (%s) %s"):format(actor.Name,action,entry.Target,entry.Detail))
    task.spawn(function()
        local ok,err=pcall(function()
            auditStore:UpdateAsync("recent",function(old)
                if type(old)~="table" then old={} end
                table.insert(old,1,entry)
                while #old>150 do table.remove(old) end
                return old
            end)
        end)
        if not ok then warn("[Real Life Admin] Persistent audit save failed: "..tostring(err)) end
    end)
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
    local resultMessage="Aktion nicht möglich."
    if action=="Diagnostics" then
        local descendants=workspace:GetDescendants()
        local parts,models=0,0
        for _,object in ipairs(descendants) do
            if object:IsA("BasePart") then parts+=1 elseif object:IsA("Model") then models+=1 end
        end
        local loaded=0
        for _,candidate in ipairs(Players:GetPlayers()) do if candidate:GetAttribute("RealLifeLoaded")==true then loaded+=1 end end
        local remoteCount=0
        for _,object in ipairs(remotes:GetChildren()) do if object:IsA("RemoteEvent") or object:IsA("RemoteFunction") then remoteCount+=1 end end
        resultMessage=("Diagnose: %d Spieler (%d geladen), %d Workspace-Objekte, %d Teile, %d Modelle, %d Remotes."):format(#Players:GetPlayers(),loaded,#descendants,parts,models,remoteCount)
        success=true
    elseif action=="GiveMoney" then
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
    if success then
        audit(player,action,target,value)
        if action~="Diagnostics" then resultMessage="Ausgeführt." end
    end
    remotes.AdminResult:FireClient(player,{Success=success,Action=action,Target=target.Name,Message=resultMessage})
end)


-- Read-only audit retrieval for the authenticated admin; no client-supplied datastore keys.
local getAudit = ServerStorage.RealLife.Functions:FindFirstChild("GetAdminAudit")
if not getAudit then
    getAudit = Instance.new("BindableFunction")
    getAudit.Name = "GetAdminAudit"
    getAudit.Parent = ServerStorage.RealLife.Functions
end
getAudit.OnInvoke = function(requester, limit)
    if not requester or not isAdmin(requester) then return nil end
    limit = math.clamp(math.floor(tonumber(limit) or 25), 1, 100)
    local ok, entries = pcall(function() return auditStore:GetAsync("recent") end)
    if not ok or type(entries) ~= "table" then return {} end
    local result = {}
    for index = 1, math.min(limit, #entries) do
        local entry = entries[index]
        if type(entry) == "table" then
            table.insert(result, {
                Actor = tostring(entry.Actor or "Unbekannt"),
                Action = tostring(entry.Action or "Unbekannt"),
                Target = tostring(entry.Target or "-"),
                Detail = tostring(entry.Detail or ""):sub(1, 160),
                Time = tonumber(entry.Time) or 0
            })
        end
    end
    return result
end

