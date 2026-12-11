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


-- Atmosphere, cloud cover and exposure tuning complement the synchronized weather state.
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
    atmosphere = Instance.new("Atmosphere")
    atmosphere.Name = "RealLifeAtmosphere"
    atmosphere.Parent = Lighting
end
local colorGrade = Lighting:FindFirstChild("RealLifeColorGrade")
if not colorGrade then
    colorGrade = Instance.new("ColorCorrectionEffect")
    colorGrade.Name = "RealLifeColorGrade"
    colorGrade.Parent = Lighting
end
local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
if not clouds then
    clouds = Instance.new("Clouds")
    clouds.Parent = workspace.Terrain
end
local function updateAtmosphere(weather)
    atmosphere.Density = weather == "Nebel" and 0.55 or weather == "Bewölkt" and 0.32 or weather == "Gewitter" and 0.4 or 0.18
    atmosphere.Haze = weather == "Nebel" and 3 or weather == "Gewitter" and 2 or 0.5
    clouds.Cover = weather == "Sonne" and 0.15 or weather == "Nacht" and 0.35 or 0.72
    clouds.Density = weather == "Sonne" and 0.2 or 0.65
    colorGrade.Brightness = weather == "Gewitter" and -0.12 or weather == "Nebel" and -0.04 or 0
    colorGrade.Contrast = weather == "Gewitter" and 0.18 or 0.05
    Lighting:SetAttribute("RealLifeWeatherUpdatedAt", os.time())
end
event.Event:Connect(function(weather)
    if allowed[weather] then updateAtmosphere(weather) end
end)
updateAtmosphere(current)

