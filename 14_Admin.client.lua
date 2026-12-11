-- REAL LIFE | Admin command center with local spectate and responsive layout
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local RunService=game:GetService("RunService")
local flying=false
local flyConnection
local flyVelocity
local function setFly(enabled)
    flying=enabled
    if flyConnection then flyConnection:Disconnect(); flyConnection=nil end
    if flyVelocity then flyVelocity:Destroy(); flyVelocity=nil end
    local character=player.Character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or not enabled then return end
    flyVelocity=Instance.new("BodyVelocity"); flyVelocity.Name="RealLifeAdminFly"; flyVelocity.MaxForce=Vector3.new(1e6,1e6,1e6); flyVelocity.Velocity=Vector3.zero; flyVelocity.Parent=root
    flyConnection=RunService.RenderStepped:Connect(function()
        if not root.Parent or not humanoid.Parent then setFly(false); return end
        local move=humanoid.MoveDirection
        local vertical=0
        if UIS:IsKeyDown(Enum.KeyCode.Space) or humanoid.Jump or player:GetAttribute("AdminFlyUp")==true then vertical=1 end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or player:GetAttribute("AdminFlyDown")==true then vertical=-1 end
        local velocity=Vector3.new(move.X,0,move.Z)+Vector3.new(0,vertical,0)
        flyVelocity.Velocity=velocity.Magnitude>0 and velocity.Unit*55 or Vector3.zero
    end)
end
player:GetAttributeChangedSignal("AdminFlyEnabled"):Connect(function() setFly(player:GetAttribute("AdminFlyEnabled")==true) end)
player.CharacterAdded:Connect(function() if player:GetAttribute("AdminFlyEnabled")==true then task.wait(0.6); setFly(true) end end)
local ok,state=pcall(function() return remotes.GetAdminState:InvokeServer() end)
if not ok or not state or not state.IsAdmin then return end
local gui=Instance.new("ScreenGui"); gui.Name="RealLifeAdmin"; gui.ResetOnSpawn=false; gui.DisplayOrder=30; gui.Parent=player:WaitForChild("PlayerGui")
local function round(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 10); c.Parent=o end
local toggle=Instance.new("TextButton"); toggle.Position=UDim2.fromOffset(12,90); toggle.Size=UDim2.fromOffset(66,42); toggle.Text="ADMIN"; toggle.Font=Enum.Font.GothamBold; toggle.TextSize=11; toggle.TextColor3=Color3.new(1,1,1); toggle.BackgroundColor3=Color3.fromRGB(142,55,61); toggle.Parent=gui; round(toggle,10)
local panel=Instance.new("Frame"); panel.Position=UDim2.fromOffset(12,140); panel.Size=UDim2.new(0.9,0,0.72,0); panel.BackgroundColor3=Color3.fromRGB(14,20,30); panel.Visible=false; panel.Parent=gui; round(panel,16)
local size=Instance.new("UISizeConstraint"); size.MaxSize=Vector2.new(410,610); size.MinSize=Vector2.new(280,390); size.Parent=panel
local heading=Instance.new("TextLabel"); heading.Position=UDim2.fromOffset(14,8); heading.Size=UDim2.new(1,-58,0,30); heading.BackgroundTransparency=1; heading.Text="REAL LIFE  /  ADMIN CENTER"; heading.TextColor3=Color3.new(1,1,1); heading.TextXAlignment=Enum.TextXAlignment.Left; heading.Font=Enum.Font.GothamBold; heading.TextSize=13; heading.Parent=panel
local close=Instance.new("TextButton"); close.Position=UDim2.new(1,-42,0,7); close.Size=UDim2.fromOffset(30,30); close.Text="×"; close.Font=Enum.Font.GothamBold; close.TextSize=20; close.TextColor3=Color3.new(1,1,1); close.BackgroundColor3=Color3.fromRGB(48,58,74); close.Parent=panel; round(close,8)
local target=Instance.new("TextBox"); target.Position=UDim2.fromOffset(12,46); target.Size=UDim2.new(1,-24,0,34); target.PlaceholderText="Spielername (leer = du)"; target.Text=""; target.ClearTextOnFocus=false; target.Font=Enum.Font.Gotham; target.TextSize=12; target.TextColor3=Color3.new(1,1,1); target.BackgroundColor3=Color3.fromRGB(32,43,59); target.Parent=panel; round(target,8)
local value=Instance.new("TextBox"); value.Position=UDim2.fromOffset(12,86); value.Size=UDim2.new(1,-24,0,34); value.PlaceholderText="Betrag, Item, Fahrzeug, Wetter oder Nachricht"; value.Text=""; value.ClearTextOnFocus=false; value.Font=Enum.Font.Gotham; value.TextSize=11; value.TextColor3=Color3.new(1,1,1); value.BackgroundColor3=Color3.fromRGB(32,43,59); value.Parent=panel; round(value,8)
local status=Instance.new("TextLabel"); status.Position=UDim2.fromOffset(12,126); status.Size=UDim2.new(1,-24,0,24); status.BackgroundTransparency=1; status.Text="Admin verbunden • Owner: "..tostring(state.Owner or "Admin"); status.TextColor3=Color3.fromRGB(145,190,165); status.TextXAlignment=Enum.TextXAlignment.Left; status.Font=Enum.Font.Gotham; status.TextSize=10; status.Parent=panel
local scroll=Instance.new("ScrollingFrame"); scroll.Position=UDim2.fromOffset(10,154); scroll.Size=UDim2.new(1,-20,1,-164); scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0; scroll.ScrollBarThickness=4; scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.CanvasSize=UDim2.new(); scroll.Parent=panel
local grid=Instance.new("UIGridLayout"); grid.CellSize=UDim2.new(0.5,-5,0,38); grid.CellPadding=UDim2.fromOffset(7,7); grid.SortOrder=Enum.SortOrder.LayoutOrder; grid.Parent=scroll
local function command(label,action,usesValue)
    local b=Instance.new("TextButton"); b.Text=label; b.TextWrapped=true; b.Font=Enum.Font.GothamSemibold; b.TextSize=11; b.TextColor3=Color3.new(1,1,1); b.BackgroundColor3=Color3.fromRGB(39,57,78); b.Parent=scroll; round(b,8)
    b.MouseButton1Click:Connect(function()
        local raw=value.Text
        local payload=usesValue and (tonumber(raw) or raw) or raw
        remotes.AdminAction:FireServer(action,target.Text,payload)
        status.Text="Befehl gesendet: "..label
    end)
end
command("Geld geben","GiveMoney",true); command("Item geben","GiveItem",true)
command("Fahrzeug geben","GiveVehicle",true); command("Heilen","Heal",false)
command("Wiederbeleben","Revive",false); command("Einfrieren","Freeze",false)
command("Fliegen an / aus","Fly",false); command("Unsichtbar","Invisible",false)
command("Spieler kicken","Kick",false); command("Zu Spieler teleportieren","Teleport",false)
command("Wetter setzen","Weather",true); command("Servernachricht","Announce",true); command("Diagnose starten","Diagnostics",false)
local function setSpectate(targetPlayer)
    local camera=workspace.CurrentCamera
    if not camera then return end
    if targetPlayer then
        local character=targetPlayer.Character
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then camera.CameraSubject=humanoid; status.Text="Beobachte: "..targetPlayer.Name; return end
        status.Text="Spieler hat aktuell keinen Charakter."
    else
        local character=player.Character
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then camera.CameraSubject=humanoid; status.Text="Beobachtung beendet." end
    end
end
local spectate=Instance.new("TextButton"); spectate.Text="SPIELER BEOBACHTEN"; spectate.Font=Enum.Font.GothamBold; spectate.TextSize=10; spectate.TextColor3=Color3.new(1,1,1); spectate.BackgroundColor3=Color3.fromRGB(54,91,118); spectate.Parent=scroll; round(spectate,8)
spectate.MouseButton1Click:Connect(function()
    local name=string.lower(target.Text)
    for _,candidate in ipairs(Players:GetPlayers()) do
        if candidate~=player and (string.lower(candidate.Name)==name or string.lower(candidate.DisplayName)==name) then setSpectate(candidate); return end
    end
    status.Text="Spielername nicht gefunden."
end)
local stop=Instance.new("TextButton"); stop.Text="BEOBACHTUNG BEENDEN"; stop.Font=Enum.Font.GothamBold; stop.TextSize=10; stop.TextColor3=Color3.new(1,1,1); stop.BackgroundColor3=Color3.fromRGB(75,67,67); stop.Parent=scroll; round(stop,8)
stop.MouseButton1Click:Connect(function() setSpectate(nil) end)
local function playerLeft(leaver)
    local camera=workspace.CurrentCamera
    if camera and camera.CameraSubject and leaver.Character and camera.CameraSubject:IsDescendantOf(leaver.Character) then setSpectate(nil) end
end
Players.PlayerRemoving:Connect(playerLeft)
remotes.AdminResult.OnClientEvent:Connect(function(result)
    if type(result)=="table" then status.Text=tostring(result.Message or (result.Success and "Aktion erfolgreich." or "Aktion fehlgeschlagen.")) end
end)
toggle.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)
close.MouseButton1Click:Connect(function() panel.Visible=false end)


-- Touch-friendly vertical flight controls for phones and tablets.
local function createFlightButton(textValue, position, attribute)
    local button = Instance.new("TextButton")
    button.Name = "Flight" .. attribute
    button.Position = position
    button.Size = UDim2.fromOffset(48, 42)
    button.Text = textValue
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 16
    button.BackgroundColor3 = Color3.fromRGB(38, 65, 91)
    button.Visible = false
    button.Parent = gui
    round(button, 10)
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            player:SetAttribute("AdminFly" .. attribute, true)
        end
    end)
    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            player:SetAttribute("AdminFly" .. attribute, false)
        end
    end)
    return button
end
local flyUpButton = createFlightButton("▲", UDim2.new(1, -62, 0.48, -46), "Up")
local flyDownButton = createFlightButton("▼", UDim2.new(1, -62, 0.48, 4), "Down")
local function refreshFlightButtons()
    flyUpButton.Visible = flying
    flyDownButton.Visible = flying
end
player:GetAttributeChangedSignal("AdminFlyEnabled"):Connect(refreshFlightButtons)
refreshFlightButtons()

