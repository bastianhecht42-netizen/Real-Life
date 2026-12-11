-- Real Life | Admin dashboard. Server validates every command.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
-- Fly controller runs for every player so an admin can enable it on a target.
local RunService=game:GetService("RunService")
local flying=false
local flyConnection=nil
local function setFly(enabled)
    flying=enabled
    if flyConnection then flyConnection:Disconnect(); flyConnection=nil end
    local character=player.Character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then return end
    if enabled then
        local velocity=Instance.new("BodyVelocity")
        velocity.Name="RealLifeAdminFly"
        velocity.MaxForce=Vector3.new(1000000,1000000,1000000)
        velocity.Velocity=Vector3.zero
        velocity.Parent=root
        flyConnection=RunService.RenderStepped:Connect(function()
            if not root.Parent or not humanoid.Parent then
                setFly(false)
                return
            end
            local camera=workspace.CurrentCamera
            local move=humanoid.MoveDirection
            local vertical=0
            if UIS:IsKeyDown(Enum.KeyCode.Space) or humanoid.Jump then vertical=1 end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vertical=-1 end
            local direction=Vector3.new(move.X,0,move.Z)
            if camera and direction.Magnitude>0 then
                direction=(camera.CFrame.RightVector*move:Dot(camera.CFrame.RightVector)+camera.CFrame.LookVector*move:Dot(camera.CFrame.LookVector))
            end
            velocity.Velocity=direction+Vector3.new(0,vertical,0)
            if velocity.Velocity.Magnitude>0 then velocity.Velocity=velocity.Velocity.Unit*55 end
        end)
    end
end
player:GetAttributeChangedSignal("AdminFlyEnabled"):Connect(function()
    setFly(player:GetAttribute("AdminFlyEnabled")==true)
end)
player.CharacterAdded:Connect(function()
    if player:GetAttribute("AdminFlyEnabled")==true then task.wait(0.5); setFly(true) end
end)
if player:GetAttribute("AdminFlyEnabled")==true then setFly(true) end
local ok,state=pcall(function() return remotes.GetAdminState:InvokeServer() end)
if not ok or not state or not state.IsAdmin then return end
local gui=Instance.new("ScreenGui"); gui.Name="RealLifeAdmin"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local open=Instance.new("TextButton"); open.Size=UDim2.fromOffset(62,42); open.Position=UDim2.fromOffset(14,90); open.Text="ADMIN"; open.Font=Enum.Font.GothamBold; open.TextSize=12; open.BackgroundColor3=Color3.fromRGB(145,55,55); open.TextColor3=Color3.new(1,1,1); open.Parent=gui
local panel=Instance.new("Frame"); panel.Size=UDim2.fromOffset(310,390); panel.Position=UDim2.new(0,14,0,140); panel.BackgroundColor3=Color3.fromRGB(19,23,32); panel.Visible=false; panel.Parent=gui
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,12)
local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,0,0,42); title.BackgroundTransparency=1; title.Text="REAL LIFE • ADMIN"; title.Font=Enum.Font.GothamBold; title.TextColor3=Color3.new(1,1,1); title.Parent=panel
local function field(y,placeholder)
    local t=Instance.new("TextBox"); t.Size=UDim2.new(1,-20,0,34); t.Position=UDim2.fromOffset(10,y); t.PlaceholderText=placeholder; t.Text=""; t.ClearTextOnFocus=false
    t.BackgroundColor3=Color3.fromRGB(35,43,57); t.TextColor3=Color3.new(1,1,1); t.Parent=panel; return t
end
local target=field(46,"Spielername (leer = du)")
local amount=field(86,"Betrag / Nachricht / Wetter")
local function button(text,y,action,value)
    local b=Instance.new("TextButton"); b.Size=UDim2.new(0.47,0,0,36); b.Position=UDim2.new((y%2==0) and 0.03 or 0.5,0,0,126+math.floor(y/2)*42)
    b.Text=text; b.Font=Enum.Font.GothamSemibold; b.TextSize=12; b.BackgroundColor3=Color3.fromRGB(48,61,80); b.TextColor3=Color3.new(1,1,1); b.Parent=panel
    b.MouseButton1Click:Connect(function() remotes.AdminAction:FireServer(action,target.Text,value or tonumber(amount.Text) or amount.Text) end)
end
button("Geld geben",0,"GiveMoney")
button("Heilen",1,"Heal")
button("Wiederbeleben",2,"Revive")
button("Einfrieren",3,"Freeze")
button("Fliegen an/aus",4,"Fly")
button("Unsichtbar",5,"Invisible")
button("Kicken",6,"Kick")
button("Wetter setzen",7,"Weather")
button("Servernachricht",8,"Announce")
button("Item geben",9,"GiveItem")
button("Fahrzeug geben",10,"GiveVehicle")
button("Zu Spieler teleport.",11,"Teleport")
open.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)
remotes.AdminResult.OnClientEvent:Connect(function(result) if result.Success then print("[Real Life Admin] "..result.Action.." -> "..result.Target) end end)
