-- Real Life | Interaction prompts, ATM, shops and doors
local RS=game:GetService("ReplicatedStorage")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local function addPrompt(part,action,text)
    if not part:IsA("BasePart") or part:FindFirstChild("RealLifePrompt") then return end
    local prompt=Instance.new("ProximityPrompt")
    prompt.Name="RealLifePrompt"; prompt.ActionText=action; prompt.ObjectText=text
    prompt.HoldDuration=0.4; prompt.MaxActivationDistance=10; prompt.Parent=part
    return prompt
end
local function setup()
    for _,obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n=string.lower(obj.Name)
            if string.find(n,"atm") or string.find(n,"geldautomat") then
                local p=addPrompt(obj,"Benutzen","Geldautomat")
                if p then p.Triggered:Connect(function(player) remotes.Notify:FireClient(player,"Nutze dein Bank-Menü, um Geld abzuheben oder einzuzahlen.") end) end
            elseif string.find(n,"shop") or string.find(n,"kasse") then
                local p=addPrompt(obj,"Shop öffnen","Geschäft")
                if p then p.Triggered:Connect(function(player) remotes.Notify:FireClient(player,"Öffne dein Smartphone und wähle den Shop.") end) end
            elseif string.find(n,"door") or string.find(n,"tür") then
                local p=addPrompt(obj,"Tür öffnen","Tür")
                if p then
                    local open=false
                    p.Triggered:Connect(function(player)
                        open=not open
                        obj.CanCollide=not open
                        obj.Transparency=open and 0.35 or 0
                        p.ActionText=open and "Tür schließen" or "Tür öffnen"
                    end)
                end
            end
        end
    end
end
task.delay(2,setup)
workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("BasePart") then task.defer(setup) end
end)
