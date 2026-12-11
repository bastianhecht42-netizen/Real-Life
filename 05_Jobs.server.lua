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
remotes.GetJobState.OnServerInvoke = function(player)
    return {Job=player:GetAttribute("Job") or "Arbeitslos", Available=jobs}
end
remotes.JobAction.OnServerEvent:Connect(function(player, action, jobName)
    if action ~= "Select" or type(jobName)~="string" or not jobs[jobName] then return end
    player:SetAttribute("Job",jobName)
    active[player] = os.clock()
    remotes.JobStateUpdated:FireClient(player,{Job=jobName})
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
                    remotes.MoneyStateUpdated:FireClient(player,{Cash=stats.Cash.Value,Bank=bank.Value})
                    remotes.Notify:FireClient(player,"Gehalt erhalten: "..job.salary.." €")
                end
            end
        end
    end
end)
