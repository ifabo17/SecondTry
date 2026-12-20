--!strict
-- Lab equipment art from the approved machine/chamber concept sheet: production machines (Mk I/II
-- per species), observation chambers with specimen cards, scanner gate, collector and conveyor.
-- Every builder takes a floor-level CFrame in plot orientation and returns a Model (unparented).

local Shared = game:GetService("ReplicatedStorage").Shared
local Theme = require(Shared.ThemeConfig)
local Creatures = require(Shared.CreatureDefinitions)
local Parts = require(script.Parent.Parts)
local CreatureArt = require(script.Parent.Creatures)

local LabKit = {}

local NAVY = "#1A2942"
local SPECIES = {
	toastobot = { body = "#E3A94B", accent = "#C9873A", glow = "#FFD35B" },
	melongator = { body = "#5DBB5A", accent = "#FF8B9E", glow = "#B3F06D" },
	fridgeshark = { body = "#DDEEF8", accent = "#A8D8F0", glow = "#41E6F1" },
	bulbowl = { body = "#F3D36B", accent = "#8C6A4F", glow = "#FFF3B0" },
	fanguin = { body = "#7FA8FF", accent = "#2B3A55", glow = "#E8F1FF" },
	slothpiano = { body = "#B08A6A", accent = "#1B1B22", glow = "#F3E3C8" },
}

local function solid(p: BasePart): BasePart
	p.CanCollide = true
	p.CanQuery = true
	return p
end

-- Production machine. Output chute and window face +X (toward the belt and main aisle).
function LabKit.machine(cf: CFrame, speciesId: string, mark: number): Model
	local s = SPECIES[speciesId]
	local m = Instance.new("Model")
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	local base = solid(Parts.roundedBox(m, "Base", at(0, 0.5, 0), Vector3.new(7, 1, 6), 0.5, NAVY))
	m.PrimaryPart = base
	solid(Parts.block(m, "Body", at(0, 3.5, 0), Vector3.new(5.6, 5, 4.8), s.body))
	Parts.block(m, "TopPlate", at(0, 6.05, 0), Vector3.new(5.4, 0.15, 4.6), s.accent)
	-- thick navy rails on every edge
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Parts.cylinder(m, "Rail", at(sx * 2.8, 3.5, sz * 2.4), 5.3, 0.7, NAVY, "Y")
		end
		for _, y in { 1.05, 6.0 } do
			Parts.cylinder(m, "Rail", at(0, y, sx * 2.4), 5.6, 0.7, NAVY, "X")
			Parts.cylinder(m, "Rail", at(sx * 2.8, y, 0), 4.8, 0.7, NAVY, "Z")
		end
	end
	-- -X face: dark inset panel with bolts
	Parts.block(m, "Panel", at(-2.84, 3.4, 0), Vector3.new(0.12, 2.6, 2.6), "#24324D")
	for _, dy in { -1.1, 1.1 } do
		for _, dz in { -1.1, 1.1 } do
			Parts.ball(m, "Bolt", at(-2.92, 3.4 + dy, dz), 0.22, "#5289BC")
		end
	end
	-- +X face: glowing inspection window, status bar(s), output chute
	Parts.block(m, "WindowFrame", at(2.84, 4.4, 0), Vector3.new(0.12, 1.8, 2.8), s.accent)
	Parts.block(m, "Window", at(2.9, 4.4, 0), Vector3.new(0.1, 1.3, 2.3), s.glow, { Material = Enum.Material.Neon, Transparency = 0.15 })
	Parts.block(m, "Chute", at(3.7, 2.5, 0) * CFrame.Angles(0, 0, math.rad(-12)), Vector3.new(2.0, 0.45, 1.5), s.accent)
	Parts.block(m, "ChuteLipL", at(3.7, 2.8, -0.7) * CFrame.Angles(0, 0, math.rad(-12)), Vector3.new(2.0, 0.4, 0.12), s.accent)
	Parts.block(m, "ChuteLipR", at(3.7, 2.8, 0.7) * CFrame.Angles(0, 0, math.rad(-12)), Vector3.new(2.0, 0.4, 0.12), s.accent)
	if mark >= 2 then
		Parts.block(m, "StatusBar2", at(2.9, 3.2, 0), Vector3.new(0.1, 0.3, 2.3), Theme.cyan, { Material = Enum.Material.Neon })
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				for _, y in { 1.05, 6.0 } do
					Parts.ball(m, "ArmorCap", at(sx * 2.8, y, sz * 2.4), 1.05, Theme.cyan)
				end
			end
		end
	end
	m:SetAttribute("OutputX", 4.8)
	return m
end

-- Observation chamber with the creature on a pedestal and a readable specimen card facing -X.
function LabKit.chamber(cf: CFrame, speciesId: string): Model
	local def = Creatures[speciesId]
	local m = Instance.new("Model")
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	local base = solid(Parts.roundedBox(m, "Base", at(0, 0.5, 0), Vector3.new(8, 1, 8), 1, NAVY))
	m.PrimaryPart = base
	Parts.cylinder(m, "Pedestal", at(0, 1.3, 0), 0.6, 3, Theme.white, "Y")
	local glass = Parts.roundedBox(m, "Glass", at(0, 4.85, 0), Vector3.new(7.4, 7.7, 7.4), 1, "#CFEFFF", {
		Material = Enum.Material.Glass, Transparency = 0.72, CastShadow = false,
	})
	solid(glass)
	-- click the tank to hear the creature (sound is played client-side by SoundController)
	local click = Instance.new("ClickDetector")
	click.Name = "CreatureVoice"
	click.MaxActivationDistance = 32
	click:SetAttribute("SpeciesId", speciesId)
	click.Parent = glass
	Parts.roundedBox(m, "Rim", at(0, 8.8, 0), Vector3.new(7.8, 0.35, 7.8), 1, Theme.cyan, { Material = Enum.Material.Neon })
	Parts.roundedBox(m, "Cap", at(0, 9.2, 0), Vector3.new(7.8, 0.45, 7.8), 1, NAVY)
	for _, dz in { -1.1, 1.1 } do
		Parts.block(m, "DoorSeam", at(-3.72, 4.85, dz), Vector3.new(0.06, 7.2, 0.08), NAVY)
	end
	local creature = CreatureArt.build(speciesId, at(0, 1.6, 0) * CFrame.Angles(0, math.pi / 2, 0))
	creature:ScaleTo(1.3) -- creatures read too small at gameplay distance (Phase 3 review)
	creature.Parent = m
	-- specimen card on a low stand in front of the chamber
	local card = Parts.block(m, "Card", at(-4.6, 1.4, 0) * CFrame.Angles(0, 0, math.rad(-15)), Vector3.new(0.2, 1.7, 4.2), NAVY)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Left
	sg.PixelsPerStud = 60
	sg.LightInfluence = 0
	local name = Instance.new("TextLabel")
	name.Size = UDim2.fromScale(1, 1)
	name.BackgroundTransparency = 1
	name.Text = def.name
	name.TextColor3 = Theme.amber
	name.TextScaled = true
	name.Font = Enum.Font.FredokaOne
	name.Parent = sg
	sg.Parent = card
	return m
end

-- Scanner gate straddling the belt. Level 1 cyan, level 2 purple with extra rings, level 3 gold.
function LabKit.amplifier(cf: CFrame, level: number): Model
	local m = Instance.new("Model")
	local body = if level >= 3 then "#F2C230" elseif level >= 2 then Theme.purple else "#3FB8C8"
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	for _, sx in { -1, 1 } do
		solid(Parts.roundedBox(m, "Post", at(sx * 2.7, 2.7, 0), Vector3.new(1.2, 5.4, 1.8), 0.4, body))
		Parts.block(m, "Foot", at(sx * 2.7, 0.2, 0), Vector3.new(1.6, 0.4, 2.2), NAVY)
	end
	local top = Parts.roundedBox(m, "Top", at(0, 5.8, 0), Vector3.new(6.6, 1.3, 1.8), 0.4, body)
	m.PrimaryPart = top
	Parts.block(m, "Beam", at(0, 4.95, 0), Vector3.new(4.2, 0.14, 0.3), Theme.cyan, { Material = Enum.Material.Neon })
	for _, sz in { -1, 1 } do
		Parts.cylinder(m, "Ring", at(0, 5.8, sz * 0.92), 0.1, 1.0, NAVY, "Z")
		Parts.cylinder(m, "RingGlow", at(0, 5.8, sz * 0.97), 0.08, 0.6, if level >= 2 then Theme.cyan else Theme.white, "Z", { Material = Enum.Material.Neon })
	end
	if level >= 2 then
		for _, sx in { -1, 1 } do
			Parts.cylinder(m, "SideRing", at(sx * 2.7, 3.6, -0.92), 0.1, 0.7, Theme.cyan, "Z", { Material = Enum.Material.Neon })
		end
	end
	m:SetAttribute("Level", level)
	return m
end

-- Collector at the end of the belt; "Core" pulses on production (client side).
function LabKit.collector(cf: CFrame): Model
	local m = Instance.new("Model")
	m.Name = "Collector"
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	local frame = solid(Parts.roundedBox(m, "Frame", at(0, 2.6, 0.4), Vector3.new(6, 5.2, 4), 0.6, NAVY))
	m.PrimaryPart = frame
	Parts.roundedBox(m, "Chamber", at(0, 3.0, -1.0), Vector3.new(4.2, 3.4, 1.6), 0.5, "#9FF3F8", { Material = Enum.Material.Glass, Transparency = 0.45 })
	Parts.block(m, "Core", at(0, 2.9, -1.0), Vector3.new(3, 2.2, 0.8), Theme.cyan, { Material = Enum.Material.Neon, Transparency = 0.25 })
	Parts.block(m, "Intake", at(0, 1.3, -1.9), Vector3.new(3.6, 0.9, 1.4), "#24324D")
	Parts.block(m, "IntakeGlow", at(0, 1.78, -2.55), Vector3.new(3.2, 0.12, 0.1), Theme.cyan, { Material = Enum.Material.Neon })
	return m
end

-- Belt with side rails and direction chevrons. Returns the model, belt part and chevron parts.
function LabKit.conveyor(cf: CFrame, length: number, width: number): (Model, BasePart, { BasePart })
	local m = Instance.new("Model")
	m.Name = "ConveyorKit"
	local belt = Parts.block(m, "Conveyor", cf * CFrame.new(0, 0.5, 0), Vector3.new(width, 1, length), "#2B3A55")
	solid(belt)
	for _, sx in { -1, 1 } do
		Parts.cylinder(m, "Rail", cf * CFrame.new(sx * (width / 2 + 0.2), 1.1, 0), length, 0.45, NAVY, "Z")
	end
	local chevrons = {}
	for z = -length / 2 + 4, length / 2 - 4, 8 do
		for _, sx in { -1, 1 } do
			local c = Parts.wedge(m, "Chevron", cf * CFrame.new(sx * (width / 2 + 0.2), 1.45, z) * CFrame.Angles(0, math.pi, 0), Vector3.new(0.3, 0.3, 0.8), "#6B7A94")
			table.insert(chevrons, c)
		end
	end
	return m, belt, chevrons
end

return LabKit
