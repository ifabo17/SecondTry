--!strict
-- Daylight lighting for the campus (spec §6: soft light, restrained bloom, no heavy glow).

local Lighting = game:GetService("Lighting")

local Environment = {}

function Environment.apply()
	Lighting.ClockTime = 14
	Lighting.Brightness = 2.2
	Lighting.Ambient = Color3.fromRGB(70, 78, 96)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 160, 180)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.3
	Lighting.GlobalShadows = true
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.25
	bloom.Size = 18
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
	cc.Saturation = 0.08
	cc.Contrast = 0.05
	cc.Parent = Lighting
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmo.Density = 0.25
	atmo.Haze = 0.6
	atmo.Color = Color3.fromRGB(200, 220, 240)
	atmo.Parent = Lighting
end

return Environment
