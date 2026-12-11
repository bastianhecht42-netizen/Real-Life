-- Real Life | Weather, time of day and city atmosphere
local Lighting=game:GetService("Lighting")
local RS=game:GetService("ReplicatedStorage")
local remotes=RS:WaitForChild("RealLife"):WaitForChild("Remotes")
local allowed={Sonne=true,Bewölkt=true,Regen=true,Nebel=true,Schnee=true,Gewitter=true,Nacht=true}
local current="Sonne"
local function apply(weather)
    current=weather
    Lighting.Brightness=weather=="Nacht" and 1 or 2
    Lighting.ClockTime=weather=="Nacht" and 0.5 or 14
    Lighting.FogEnd=(weather=="Nebel" and 120 or weather=="Regen" and 700 or 1800)
    Lighting.FogStart=weather=="Nebel" and 5 or 0
    Lighting:SetAttribute("RealLifeWeather",weather)
    remotes.WeatherUpdated:FireAllClients({Weather=weather,ClockTime=Lighting.ClockTime})
end
remotes.GetWeatherState.OnServerInvoke=function() return {Weather=current,Options={"Sonne","Bewölkt","Regen","Nebel","Schnee","Gewitter","Nacht"}} end
-- Owner/admin script can request weather through this server-only BindableEvent.
local server=game:GetService("ServerStorage"):WaitForChild("RealLife")
local event=server.Events:FindFirstChild("SetWeather")
if not event then event=Instance.new("BindableEvent"); event.Name="SetWeather"; event.Parent=server.Events end
event.Event:Connect(function(weather) if allowed[weather] then apply(weather) end end)
apply(current)
