-- Real Life | Owner/admin controls. Username is resolved to UserId at runtime.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local OWNER_USERNAME="balleebasti2311"
local OWNER_USER_ID=nil
local admins={}
local function isAdmin(p)
    return (OWNER_USER_ID and p.UserId==OWNER_USER_ID) or admins[p.UserId]==true
end
task.spawn(function()
    local ok,id=pcall(function() return Players:GetUserIdFromNameAsync(OWNER_USERNAME) end)
    if ok then OWNER_USER_ID=id else warn("[Real Life] Owner username could not be resolved. Verify spelling: "..OWNER_USERNAME) end
end)
local function targetByName(name)
    if type(name)~="string" then return nil end
    for _,p in ipairs(Players:GetPlayers()) do
        if string.lower(p.Name)==string.lower(name) or string.lower(p.DisplayName)==string.lower(name) then return p end
    end
end
remotes.GetAdminState.OnServerInvoke=function(p)
    return {IsAdmin=isAdmin(p),Owner=isAdmin(p) and OWNER_USERNAME or nil}
end
remotes.AdminAction.OnServerEvent:Connect(function(p,action,targetName,value)
    if not isAdmin(p) then warn("[Real Life] Unauthorized admin request from "..p.Name); return end
    local target=targetByName(targetName) or p
    if action=="GiveMoney" then
        local amount=math.clamp(math.floor(tonumber(value) or 0),0,10000000)
        if amount>0 and target:FindFirstChild("leaderstats") then
            target.leaderstats.Bank.Value+=amount
            remotes.MoneyStateUpdated:FireClient(target,{Cash=target.leaderstats.Cash.Value,Bank=target.leaderstats.Bank.Value})
        end
    elseif action=="Heal" then
        local h=target.Character and target.Character:FindFirstChildOfClass("Humanoid"); if h then h.Health=h.MaxHealth end
    elseif action=="Revive" then
        if not target.Character or not target.Character:FindFirstChildOfClass("Humanoid") or target.Character.Humanoid.Health<=0 then target:LoadCharacter() end
    elseif action=="Kick" then
        if target~=p then target:Kick("Du wurdest vom Team entfernt.") end
    elseif action=="Freeze" then
        local root=target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if root then root.Anchored=not root.Anchored end
    elseif action=="Fly" then
        target:SetAttribute("AdminFlyEnabled",not target:GetAttribute("AdminFlyEnabled"))
    elseif action=="Invisible" then
        local char=target.Character
        if char then
            local hidden=not target:GetAttribute("AdminInvisible")
            target:SetAttribute("AdminInvisible",hidden)
            for _,part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.Name~="HumanoidRootPart" then part.Transparency=hidden and 1 or 0 end
            end
        end
    elseif action=="Weather" then
        local event=game:GetService("ServerStorage").RealLife.Events:FindFirstChild("SetWeather")
        if event then event:Fire(tostring(value)) end
    elseif action=="Announce" then
        for _,plr in ipairs(Players:GetPlayers()) do remotes.Notify:FireClient(plr,tostring(value):sub(1,180)) end
    end
    remotes.AdminResult:FireClient(p,{Success=true,Action=action,Target=target.Name})
end)
