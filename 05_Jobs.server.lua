-- Real Life | Job selection, career progression and server-authoritative payouts
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local remotes = RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local serverRoot = ServerStorage:WaitForChild("RealLife")
local jobs = {
    ["Arbeitslos"] = {salary = 0},
    ["Polizei"] = {salary = 180},
    ["Rettungsdienst"] = {salary = 190},
    ["Mechaniker"] = {salary = 150},
    ["Taxifahrer"] = {salary = 120},
    ["Lieferdienst"] = {salary = 130},
    ["Busfahrer"] = {salary = 140},
    ["Müllabfuhr"] = {salary = 145}
}
local active = {}
local lastSelection = {}
local jobChanged = serverRoot.Events:FindFirstChild("JobChanged")
if not jobChanged then
    jobChanged = Instance.new("BindableEvent")
    jobChanged.Name = "JobChanged"
    jobChanged.Parent = serverRoot.Events
end
local experienceEvent = serverRoot.Events:FindFirstChild("JobExperience")
if not experienceEvent then
    experienceEvent = Instance.new("BindableEvent")
    experienceEvent.Name = "JobExperience"
    experienceEvent.Parent = serverRoot.Events
end
local function getCurrentJob(player)
    local name = player:GetAttribute("Job") or "Arbeitslos"
    if not jobs[name] then name = "Arbeitslos" end
    return name, jobs[name]
end
local function sendJobState(player)
    local name, definition = getCurrentJob(player)
    remotes.JobStateUpdated:FireClient(player, {
        Job = name,
        Salary = definition.salary,
        Experience = math.max(0, math.floor(player:GetAttribute("JobExperience") or 0))
    })
end
local function addExperience(player, amount)
    if not player or player.Parent ~= Players then return end
    amount = tonumber(amount)
    if not amount or amount ~= amount or amount == math.huge then return end
    amount = math.clamp(math.floor(amount), 0, 1000)
    if amount == 0 then return end
    local current = math.max(0, math.floor(player:GetAttribute("JobExperience") or 0))
    player:SetAttribute("JobExperience", math.clamp(current + amount, 0, 1000000))
    sendJobState(player)
end
experienceEvent.Event:Connect(addExperience)
remotes.GetJobState.OnServerInvoke = function(player)
    local name, definition = getCurrentJob(player)
    return {
        Job = name,
        Salary = definition.salary,
        Experience = math.max(0, math.floor(player:GetAttribute("JobExperience") or 0)),
        Available = jobs
    }
end
remotes.JobAction.OnServerEvent:Connect(function(player, action, jobName)
    if action ~= "Select" or type(jobName) ~= "string" or #jobName > 32 then return end
    if not jobs[jobName] then
        remotes.Notify:FireClient(player, "Diesen Beruf gibt es nicht.")
        return
    end
    local now = os.clock()
    if now - (lastSelection[player] or 0) < 2 then return end
    lastSelection[player] = now
    player:SetAttribute("Job", jobName)
    player:SetAttribute("JobSalary", jobs[jobName].salary)
    active[player] = now
    jobChanged:Fire(player, jobName)
    sendJobState(player)
    remotes.Notify:FireClient(player, "Beruf gewählt: " .. jobName)
end)
task.spawn(function()
    while true do
        task.wait(300)
        for _, player in ipairs(Players:GetPlayers()) do
            local jobName, definition = getCurrentJob(player)
            local bank = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Bank")
            local cash = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Cash")
            if definition.salary > 0 and bank and cash then
                local payout = math.min(definition.salary, 2000000000 - bank.Value)
                if payout > 0 then
                    bank.Value += payout
                    addExperience(player, 1)
                    remotes.MoneyStateUpdated:FireClient(player, {Cash = cash.Value, Bank = bank.Value})
                    remotes.Notify:FireClient(player, "Gehalt erhalten: " .. payout .. " € (" .. jobName .. ")")
                    local moneyChanged = serverRoot.Events:FindFirstChild("MoneyChanged")
                    if moneyChanged and moneyChanged:IsA("BindableEvent") then
                        moneyChanged:Fire(player, {Cash = cash.Value, Bank = bank.Value})
                    end
                else
                    remotes.Notify:FireClient(player, "Dein Bankkonto hat das maximale Guthaben erreicht.")
                end
            end
        end
    end
end)
Players.PlayerRemoving:Connect(function(player)
    active[player] = nil
    lastSelection[player] = nil
end)
