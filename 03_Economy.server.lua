-- Real Life | Cash, bank transfers and account state
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local remotes = RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local function account(player)
    local stats = player:FindFirstChild("leaderstats")
    return stats and stats:FindFirstChild("Cash"), stats and stats:FindFirstChild("Bank")
end
local function notify(player, message)
    remotes.Notify:FireClient(player, tostring(message))
end
local function state(player)
    local cash, bank = account(player)
    if cash and bank then remotes.MoneyStateUpdated:FireClient(player, {Cash=cash.Value, Bank=bank.Value}) end
end
remotes.GetMoneyState.OnServerInvoke = function(player)
    local cash, bank = account(player)
    if not cash or not bank then return nil end
    return {Cash=cash.Value, Bank=bank.Value}
end
remotes.MoneyAction.OnServerEvent:Connect(function(player, action, amount, targetName)
    if type(action) ~= "string" then return end
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 or amount > 1000000 then return end
    local cash, bank = account(player)
    if not cash or not bank then return end
    if action == "Deposit" and cash.Value >= amount then
        cash.Value -= amount; bank.Value += amount
    elseif action == "Withdraw" and bank.Value >= amount then
        bank.Value -= amount; cash.Value += amount
    elseif action == "Transfer" and type(targetName) == "string" then
        local target
        for _, p in ipairs(Players:GetPlayers()) do
            if string.lower(p.Name) == string.lower(targetName) then target = p; break end
        end
        local _, targetBank = target and account(target)
        if target and target ~= player and bank.Value >= amount and targetBank then
            bank.Value -= amount; targetBank.Value += amount
            state(target); notify(target, amount .. " € wurden überwiesen.")
        else notify(player, "Überweisung nicht möglich.") end
    else notify(player, "Aktion nicht möglich.") end
    state(player)
end)
