-- Real Life | Job selection and server-authoritative payouts
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local remotes = RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local jobs = {
    ["Arbeitslos"]={salary=0}, ["Polizei"]={salary=180},
    ["Rettungsdienst"]={salary=190}, ["Mechaniker"]={salary=150},
    ["Taxifahrer"]={salary=120}, ["Lieferdienst"]={salary=130},
    ["Busfahrer"]={salary=140}, ["Müllabfuhr"]={salary=145}
}
local active = {}
local lastSelection = {}
remotes.GetJobState.OnServerInvoke = function(player)
    return {Job=player:GetAttribute("Job") or "Arbeitslos", Available=jobs}
end
remotes.JobAction.OnServerEvent:Connect(function(player, action, jobName)
    if action ~= "Select" or type(jobName)~="string" or not jobs[jobName] then return end
    local now = os.clock()
    if now - (lastSelection[player] or 0) < 2 then return end
    lastSelection[player] = now
    player:SetAttribute("Job",jobName)
    player:SetAttribute("JobSalary",jobs[jobName].salary)
    active[player] = now
    if jobChanged and jobChanged:IsA("BindableEvent") then jobChanged:Fire(player, jobName) end
    remotes.JobStateUpdated:FireClient(player,{Job=jobName,Salary=jobs[jobName].salary,Experience=player:GetAttribute("JobExperience") or 0})
    remotes.Notify:FireClient(player,"Beruf gewählt: "..jobName)
end)
task.spawn(function()
    while true do
        task.wait(300)
        for _, player in ipairs(Players:GetPlayers()) do
            local job = jobs[player:GetAttribute("Job") or "Arbeitslos"]
            if job and job.salary > 0 then
                local stats = player:FindFirstChild("leaderstats")
                local bank = stats and stats:FindFirstChild("Bank")
                if bank then
                    bank.Value = math.min(2000000000,bank.Value + job.salary)
                    player:SetAttribute("JobExperience",math.clamp((player:GetAttribute("JobExperience") or 0)+1,0,1000000))
                    remotes.MoneyStateUpdated:FireClient(player,{Cash=stats.Cash.Value,Bank=bank.Value})
                    remotes.Notify:FireClient(player,"Gehalt erhalten: "..job.salary.." €")
                end
            end
        end
    end
end)


-- Career progression and server-side job integration for future mission rewards.
local ServerStorage = game:GetService("ServerStorage")
local serverRoot = ServerStorage:WaitForChild("RealLife")
local jobChanged = serverRoot.Events:FindFirstChild("JobChanged")
local lastSelection = {}
local function publishJob(player, jobName)
    player:SetAttribute("Job", jobName)
    player:SetAttribute("JobSalary", jobs[jobName].salary)
    if jobChanged and jobChanged:IsA("BindableEvent") then jobChanged:Fire(player, jobName) end
    remotes.JobStateUpdated:FireClient(player, {
        Job = jobName, Salary = jobs[jobName].salary,
        Experience = math.max(0, math.floor(player:GetAttribute("JobExperience") or 0))
    })
end
remotes.JobAction.OnServerEvent:Connect(function(player, action, jobName)
    if action ~= "Select" or type(jobName) ~= "string" or not jobs[jobName] then return end
    local now = os.clock()
    if now - (lastSelection[player] or 0) < 2 then return end
    lastSelection[player] = now
    publishJob(player, jobName)
end)
Players.PlayerRemoving:Connect(function(player)
    active[player] = nil
    lastSelection[player] = nil
end)
local function addJobExperience(player, amount)
    if not player or player.Parent ~= Players then return end
    amount = math.clamp(math.floor(tonumber(amount) or 0), 0, 1000)
    player:SetAttribute("JobExperience", math.clamp((player:GetAttribute("JobExperience") or 0) + amount, 0, 1000000))
end
local experienceEvent = serverRoot.Events:FindFirstChild("JobExperience")
if not experienceEvent then
    experienceEvent = Instance.new("BindableEvent")
    experienceEvent.Name = "JobExperience"
    experienceEvent.Parent = serverRoot.Events
end
experienceEvent.Event:Connect(addJobExperience)



-- Career progression and server-side job integration for future mission rewards.
local ServerStorage = game:GetService("ServerStorage")
local serverRoot = ServerStorage:WaitForChild("RealLife")
local jobChanged = serverRoot.Events:FindFirstChild("JobChanged")
if not jobChanged then
    jobChanged = Instance.new("BindableEvent")
    jobChanged.Name = "JobChanged"
    jobChanged.Parent = serverRoot.Events
end
local lastSelection = {}
local function addJobExperience(player, amount)
    if not player or player.Parent ~= Players then return end
    amount = math.clamp(math.floor(tonumber(amount) or 0), 0, 1000)
    if amount == 0 then return end
    player:SetAttribute("JobExperience", math.clamp((player:GetAttribute("JobExperience") or 0) + amount, 0, 1000000))
    remotes.JobStateUpdated:FireClient(player, {
        Job = player:GetAttribute("Job") or "Arbeitslos",
        Experience = player:GetAttribute("JobExperience")
    })
end
local experienceEvent = serverRoot.Events:FindFirstChild("JobExperience")
if not experienceEvent then
    experienceEvent = Instance.new("BindableEvent")
    experienceEvent.Name = "JobExperience"
    experienceEvent.Parent = serverRoot.Events
end
experienceEvent.Event:Connect(addJobExperience)

