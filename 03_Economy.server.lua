-- Real Life | Server-authoritative cash, bank transfers and account state
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local lastAction={}
local MAX_TRANSACTION=1000000
local ACTION_COOLDOWN=0.35
local function account(player)
    local stats=player:FindFirstChild("leaderstats")
    return stats and stats:FindFirstChild("Cash"),stats and stats:FindFirstChild("Bank")
end
local function notify(player,message)
    remotes.Notify:FireClient(player,tostring(message))
end
local function state(player)
    local cash,bank=account(player)
    if cash and bank then
        local payload={Cash=cash.Value,Bank=bank.Value}
        remotes.MoneyStateUpdated:FireClient(player,payload)
        local events=game:GetService("ServerStorage"):FindFirstChild("RealLife")
        local changed=events and events:FindFirstChild("Events") and events.Events:FindFirstChild("MoneyChanged")
        if changed then changed:Fire(player,payload) end
    end
end
remotes.GetMoneyState.OnServerInvoke=function(player)
    local cash,bank=account(player)
    if not cash or not bank then return nil end
    return {Cash=cash.Value,Bank=bank.Value}
end
remotes.MoneyAction.OnServerEvent:Connect(function(player,action,amount,targetName)
    if type(action)~="string" then return end
    local now=os.clock()
    if now-(lastAction[player] or 0)<ACTION_COOLDOWN then return end
    lastAction[player]=now
    amount=tonumber(amount)
    if not amount or amount~=amount or amount==math.huge or amount==-math.huge then
        notify(player,"Bitte gib einen gültigen Betrag ein.")
        return
    end
    amount=math.floor(amount)
    if amount<=0 or amount>MAX_TRANSACTION then
        notify(player,"Der Betrag muss zwischen 1 und "..MAX_TRANSACTION.." € liegen.")
        return
    end
    local cash,bank=account(player)
    if not cash or not bank then notify(player,"Dein Konto ist noch nicht bereit."); return end
    if action=="Deposit" then
        if cash.Value<amount then notify(player,"Nicht genug Bargeld."); return end
        if bank.Value>2000000000-amount then notify(player,"Dein Bankkonto hat das maximale Guthaben erreicht."); return end
        cash.Value-=amount
        bank.Value+=amount
        notify(player,amount.." € eingezahlt.")
    elseif action=="Withdraw" then
        if bank.Value<amount then notify(player,"Nicht genug Guthaben auf dem Konto."); return end
        if cash.Value>2000000000-amount then notify(player,"Dein Bargeldbestand hat das maximale Limit erreicht."); return end
        bank.Value-=amount
        cash.Value+=amount
        notify(player,amount.." € abgehoben.")
    elseif action=="Transfer" then
        if type(targetName)~="string" or #targetName<1 or #targetName>20 then
            notify(player,"Bitte gib einen gültigen Spielernamen ein.")
            return
        end
        local target
        for _,candidate in ipairs(Players:GetPlayers()) do
            if string.lower(candidate.Name)==string.lower(targetName) then target=candidate; break end
        end
        local targetBank
        if target then
            local _,foundBank=account(target)
            targetBank=foundBank
        end
        if not target or target==player or not targetBank then
            notify(player,"Empfänger nicht gefunden oder nicht verfügbar.")
            return
        end
        if bank.Value<amount then notify(player,"Nicht genug Guthaben auf dem Konto."); return end
        if targetBank.Value>2000000000-amount then notify(player,"Das Konto des Empfängers hat das maximale Guthaben erreicht."); return end
        bank.Value-=amount
        targetBank.Value+=amount
        state(target)
        notify(target,amount.." € wurden dir überwiesen.")
        notify(player,amount.." € an "..target.Name.." überwiesen.")
    else
        notify(player,"Unbekannte Bankaktion.")
        return
    end
    state(player)
end)
Players.PlayerRemoving:Connect(function(player) lastAction[player]=nil end)


-- Server-only economy bridge for jobs, rewards and approved city services.
local serverRoot = game:GetService("ServerStorage"):WaitForChild("RealLife")
local updateMoney = serverRoot.Functions:FindFirstChild("UpdatePlayerMoney")
if not updateMoney then
    updateMoney = Instance.new("BindableFunction")
    updateMoney.Name = "UpdatePlayerMoney"
    updateMoney.Parent = serverRoot.Functions
end
updateMoney.OnInvoke = function(player, accountName, amount, reason)
    if not player or player.Parent ~= Players then return false end
    if accountName ~= "Cash" and accountName ~= "Bank" then return false end
    amount = tonumber(amount)
    if not amount or amount ~= amount or amount == math.huge or amount == -math.huge then return false end
    amount = math.floor(amount)
    if amount == 0 or math.abs(amount) > MAX_TRANSACTION then return false end
    local stats = player:FindFirstChild("leaderstats")
    local balance = stats and stats:FindFirstChild(accountName)
    if not balance then return false end
    if amount < 0 and balance.Value < -amount then return false end
    if amount > 0 and balance.Value > 2000000000 - amount then return false end
    balance.Value += amount
    notify(player, (reason and tostring(reason):sub(1, 60) or "Kontobewegung") .. ": " .. tostring(math.abs(amount)) .. " €")
    state(player)
    return true
end



-- Server-only economy bridge for jobs, rewards and approved city services.
local serverRoot = game:GetService("ServerStorage"):WaitForChild("RealLife")
local updateMoney = serverRoot.Functions:FindFirstChild("UpdatePlayerMoney")
if not updateMoney then
    updateMoney = Instance.new("BindableFunction")
    updateMoney.Name = "UpdatePlayerMoney"
    updateMoney.Parent = serverRoot.Functions
end
updateMoney.OnInvoke = function(player, accountName, amount, reason)
    if not player or player.Parent ~= Players then return false end
    if accountName ~= "Cash" and accountName ~= "Bank" then return false end
    amount = tonumber(amount)
    if not amount or amount ~= amount or amount == math.huge or amount == -math.huge then return false end
    amount = math.floor(amount)
    if amount == 0 or math.abs(amount) > MAX_TRANSACTION then return false end
    local stats = player:FindFirstChild("leaderstats")
    local balance = stats and stats:FindFirstChild(accountName)
    if not balance then return false end
    if amount < 0 and balance.Value < -amount then return false end
    if amount > 0 and balance.Value > 2000000000 - amount then return false end
    balance.Value += amount
    notify(player, (reason and tostring(reason):sub(1, 60) or "Kontobewegung") .. ": " .. tostring(math.abs(amount)) .. " €")
    state(player)
    return true
end

