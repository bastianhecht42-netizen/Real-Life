-- Real Life | Persistent player profiles and guarded 10-second autosave
local Players=game:GetService("Players")
local DataStoreService=game:GetService("DataStoreService")
local HttpService=game:GetService("HttpService")
local store=DataStoreService:GetDataStore("RealLife_PlayerData_v1")
local profiles={}
local saving={}
local DEFAULT={
    Cash=2500,Bank=5000,Hunger=100,Thirst=100,Energy=100,
    Inventory={},Job="Arbeitslos",OwnedHouses={},OwnedVehicles={},PlayTime=0
}
local function copyTable(source)
    local result={}
    for k,v in pairs(source) do result[k]=type(v)=="table" and copyTable(v) or v end
    return result
end
local function apply(player,data)
    local stats=Instance.new("Folder")
    stats.Name="leaderstats"
    stats.Parent=player
    for _,key in ipairs({"Cash","Bank"}) do
        local value=Instance.new("IntValue")
        value.Name=key
        value.Value=math.clamp(math.floor(tonumber(data[key]) or DEFAULT[key]),0,2000000000)
        value.Parent=stats
    end
    for _,key in ipairs({"Hunger","Thirst","Energy"}) do
        player:SetAttribute(key,math.clamp(tonumber(data[key]) or 100,0,100))
    end
    player:SetAttribute("Job",type(data.Job)=="string" and data.Job or "Arbeitslos")
    player:SetAttribute("PlayTime",math.max(0,math.floor(tonumber(data.PlayTime) or 0)))
    for _,key in ipairs({"Inventory","OwnedHouses","OwnedVehicles"}) do
        if type(data[key])~="table" then data[key]={} end
    end
    profiles[player]=data
    for model,yes in pairs(data.OwnedVehicles) do
        if type(model)=="string" and yes==true then player:SetAttribute("OwnedVehicle_"..model,true) end
    end
    player:SetAttribute("OwnedHousesJSON",HttpService:JSONEncode(data.OwnedHouses))
    local server=game:GetService("ServerStorage"):WaitForChild("RealLife")
    server.Events.PlayerLoaded:Fire(player)
    player:SetAttribute("RealLifeLoaded",true)
end
local function snapshot(player)
    local data=profiles[player]
    if not data then return nil end
    local result=copyTable(data)
    local stats=player:FindFirstChild("leaderstats")
    if stats then
        for _,key in ipairs({"Cash","Bank"}) do
            local value=stats:FindFirstChild(key)
            if value then result[key]=math.max(0,math.floor(value.Value)) end
        end
    end
    for _,key in ipairs({"Hunger","Thirst","Energy","Job","PlayTime"}) do
        local value=player:GetAttribute(key)
        if value~=nil then result[key]=value end
    end
    local inventory=player:FindFirstChild("RealLifeInventory")
    if inventory then
        result.Inventory={}
        for _,item in ipairs(inventory:GetChildren()) do
            if item:IsA("IntValue") and item.Value>0 then result.Inventory[item.Name]=math.clamp(math.floor(item.Value),0,999) end
        end
    end
    local encoded=player:GetAttribute("OwnedHousesJSON")
    if type(encoded)=="string" then
        local ok,houses=pcall(HttpService.JSONDecode,HttpService,encoded)
        if ok and type(houses)=="table" then result.OwnedHouses=houses end
    end
    result.OwnedVehicles={}
    for attr,value in pairs(player:GetAttributes()) do
        if string.sub(attr,1,13)=="OwnedVehicle_" and value==true then
            result.OwnedVehicles[string.sub(attr,14)]=true
        end
    end
    return result
end
local server=game:GetService("ServerStorage"):WaitForChild("RealLife")
server.Functions.GetPlayerProfile.OnInvoke=function(player)
    return profiles[player] and snapshot(player) or nil
end
local function save(player)
    if saving[player] then
        local deadline=os.clock()+8
        repeat task.wait(0.1) until not saving[player] or os.clock()>deadline
        if saving[player] then return false end
    end
    local data=snapshot(player)
    if not data then return false end
    saving[player]=true
    local ok,err=pcall(function()
        store:UpdateAsync("u_"..player.UserId,function()
            return data
        end)
    end)
    saving[player]=nil
    if not ok then
        warn("[Real Life] Save failed for "..player.Name..": "..tostring(err))
        return false
    end
    return true
end
Players.PlayerAdded:Connect(function(player)
    player:SetAttribute("RealLifeLoaded",false)
    local data=copyTable(DEFAULT)
    local ok,loaded=pcall(function() return store:GetAsync("u_"..player.UserId) end)
    if ok and type(loaded)=="table" then
        for k,v in pairs(loaded) do data[k]=v end
    elseif not ok then
        warn("[Real Life] Data load failed for "..player.Name.."; defaults used for this session")
    end
    if player.Parent==Players then apply(player,data) end
end)
Players.PlayerRemoving:Connect(function(player)
    save(player)
    profiles[player]=nil
    saving[player]=nil
end)
task.spawn(function()
    while true do
        task.wait(10)
        for _,player in ipairs(Players:GetPlayers()) do
            if profiles[player] then
                player:SetAttribute("PlayTime",(player:GetAttribute("PlayTime") or 0)+10)
                save(player)
            end
        end
    end
end)
game:BindToClose(function()
    local pending=0
    for _,player in ipairs(Players:GetPlayers()) do
        pending+=1
        task.spawn(function()
            save(player)
            pending-=1
        end)
    end
    local deadline=os.clock()+25
    while pending>0 and os.clock()<deadline do task.wait(0.1) end
    if pending>0 then warn("[Real Life] Shutdown save timed out with "..pending.." player(s) pending.") end
end)
