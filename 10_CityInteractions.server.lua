-- REAL LIFE | Efficient ATM, shop and basic door interactions
local RS=game:GetService("ReplicatedStorage")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local configured=setmetatable({},{__mode="k"})
local function addPrompt(part,action,text)
    local prompt=Instance.new("ProximityPrompt")
    prompt.Name="RealLifePrompt"; prompt.ActionText=action; prompt.ObjectText=text
    prompt.HoldDuration=0.4; prompt.MaxActivationDistance=10; prompt.RequiresLineOfSight=false
    prompt.Parent=part
    return prompt
end
local function configurePart(obj)
    if not obj:IsA("BasePart") or configured[obj] then return end
    local name=string.lower(obj.Name)
    local prompt
    if string.find(name,"atm",1,true) or string.find(name,"geldautomat",1,true) then
        prompt=addPrompt(obj,"Benutzen","Geldautomat")
        prompt.Triggered:Connect(function(player)
            remotes.PhoneAction:FireClient(player,{OpenTab="Bank"})
        end)
    elseif string.find(name,"shop",1,true) or string.find(name,"kasse",1,true) or string.find(name,"laden",1,true) then
        local shopName=obj:GetAttribute("ShopName") or "Supermarkt"
        prompt=addPrompt(obj,"Shop öffnen",shopName)
        prompt.Triggered:Connect(function(player)
            remotes.PhoneAction:FireClient(player,{OpenTab="Shop",ShopName=tostring(shopName)})
        end)
    elseif string.find(name,"door",1,true) or string.find(name,"tür",1,true) or string.find(name,"garage",1,true) then
        prompt=addPrompt(obj,"Tür öffnen","Gebäude")
        local open=false
        prompt.Triggered:Connect(function()
            if not obj.Parent then return end
            open=not open
            obj.CanCollide=not open
            obj.Transparency=open and 0.35 or 0
            prompt.ActionText=open and "Schließen" or "Öffnen"
        end)
    end
    if prompt then configured[obj]=true end
end
for _,obj in ipairs(workspace:GetDescendants()) do configurePart(obj) end
workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("BasePart") then task.defer(configurePart,obj) end
end)
