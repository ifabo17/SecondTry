--!strict
-- Palette from spec §6.

local function hex(h: string): Color3
	return Color3.fromHex(h)
end

return table.freeze({
	hex = hex,
	navy = hex("#1A2942"),
	white = hex("#E8F1FF"),
	metalBlue = hex("#5289BC"),
	cyan = hex("#41E6F1"),
	amber = hex("#FFD35B"),
	green = hex("#72E68D"),
	purple = hex("#AA78F5"),
	coral = hex("#FF8579"),
	text = hex("#172337"),
	font = Enum.Font.FredokaOne, -- chunky rounded type from the approved HUD mockup
})
