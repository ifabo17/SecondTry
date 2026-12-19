--!strict
-- The three original display creatures (spec §7 + decision D12), built from simple shapes so they
-- stay light on mobile. Pivot at floor centre, facing local -Z. No scripts inside. Parts that the
-- client animates carry an "Anim" attribute (antenna, toast, armL, armR, lids, tail, finL, finR).

local Parts = require(script.Parent.Parts)

local Creatures = {}

local function rootModel(id: string, cf: CFrame): (Model, BasePart)
	local m = Instance.new("Model")
	m.Name = "Creature_" .. id
	local root = Parts.block(m, "Root", cf * CFrame.new(0, 0.1, 0), Vector3.new(1, 0.2, 1), "#FFFFFF", { Transparency = 1 })
	m.PrimaryPart = root
	m:SetAttribute("CreatureId", id)
	return m, root
end

local function tag(p: BasePart, anim: string): BasePart
	p:SetAttribute("Anim", anim)
	return p
end

local function eye(m: Instance, cf: CFrame, d: number, white: string, pupil: string)
	Parts.ball(m, "Eye", cf, d, white)
	Parts.ball(m, "Pupil", cf * CFrame.new(0, -0.02, -d * 0.36), d * 0.45, pupil)
end

-- Tostolino Bip Bop: toast robot, spring legs, oven-mitt hands, antenna, toast popping out.
function Creatures.toastobot(cf: CFrame): Model
	local m, _ = rootModel("toastobot", cf)
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	-- legs + feet
	for _, sx in { -1, 1 } do
		Parts.cylinder(m, "LegRod", at(sx * 0.45, 0.6, 0), 0.7, 0.12, "#7895AC", "Y")
		for _, y in { 0.42, 0.58, 0.74 } do
			Parts.cylinder(m, "Spring", at(sx * 0.45, y, 0), 0.07, 0.36, "#A8BCCB", "Y")
		end
		Parts.ellipsoid(m, "Foot", at(sx * 0.45, 0.18, -0.05), Vector3.new(0.6, 0.36, 0.78), "#A9BCCB")
		Parts.block(m, "Toe", at(sx * 0.45, 0.09, -0.38), Vector3.new(0.5, 0.14, 0.18), "#FF8A3D")
	end
	-- loaf body with crust edge and cream face
	Parts.block(m, "Crust", at(0, 2.05, 0.15), Vector3.new(2.0, 2.4, 1.0), "#A96435")
	Parts.block(m, "Bread", at(0, 2.0, 0), Vector3.new(1.8, 2.2, 1.2), "#E9B66C")
	Parts.ellipsoid(m, "LoafTop", at(0, 3.15, 0.05), Vector3.new(2.0, 0.5, 1.1), "#A96435")
	Parts.block(m, "Face", at(0, 2.0, -0.6), Vector3.new(1.45, 1.55, 0.06), "#FFF0C9")
	eye(m, at(-0.38, 2.32, -0.68), 0.62, "#FFFDF5", "#273C56")
	eye(m, at(0.38, 2.32, -0.68), 0.62, "#FFFDF5", "#273C56")
	Parts.cylinder(m, "Mouth", at(0, 1.72, -0.64), 0.38, 0.09, "#6B3A1E", "X")
	-- toaster slots + popping slice
	for _, sx in { -1, 1 } do
		Parts.block(m, "Slot", at(sx * 0.42, 3.36, 0.05), Vector3.new(0.26, 0.08, 0.85), "#5C3317")
	end
	tag(Parts.block(m, "SliceCrust", at(-0.42, 3.55, 0.05), Vector3.new(0.16, 0.7, 0.8), "#A96435"), "toast")
	tag(Parts.block(m, "Slice", at(-0.42, 3.53, 0.05), Vector3.new(0.18, 0.6, 0.66), "#E9B66C"), "toast")
	-- antenna
	for i, y in { 3.45, 3.6, 3.75 } do
		tag(Parts.cylinder(m, "AntennaSpring" .. i, at(0.55, y, 0.3), 0.06, 0.26, "#A8BCCB", "Y"), "antenna")
	end
	tag(Parts.cylinder(m, "AntennaRod", at(0.55, 3.62, 0.3), 0.5, 0.06, "#7895AC", "Y"), "antenna")
	tag(Parts.ball(m, "AntennaBulb", at(0.55, 3.98, 0.3), 0.34, "#FFD35B", { Material = Enum.Material.Neon }), "antenna")
	-- arms with oven-mitt hands
	for _, sx in { -1, 1 } do
		local side = if sx < 0 then "armL" else "armR"
		tag(Parts.cylinder(m, "Arm", at(sx * 1.12, 2.0, 0), 0.4, 0.16, "#7895AC", "X"), side)
		tag(Parts.cylinder(m, "ArmSpring", at(sx * 1.18, 2.0, 0), 0.08, 0.3, "#A8BCCB", "X"), side)
		tag(Parts.ellipsoid(m, "Mitt", at(sx * 1.42, 1.72, 0), Vector3.new(0.55, 0.7, 0.5), "#A9BCCB"), side)
	end
	m.Parent = nil
	return m
end

-- Angurino Snappalino: sleepy watermelon baby croc.
function Creatures.melongator(cf: CFrame): Model
	local m, _ = rootModel("melongator", cf)
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	local bodyC, bodyS = Vector3.new(0, 1.15, 0.3), Vector3.new(1.8, 1.7, 2.4)
	Parts.ellipsoid(m, "Body", at(bodyC.X, bodyC.Y, bodyC.Z), bodyS, "#75CC65")
	for _, dz in { -0.75, -0.28, 0.2, 0.68 } do -- dark rind bands around the girth
		local k = math.sqrt(1 - (dz / (bodyS.Z / 2)) ^ 2)
		Parts.ellipsoid(m, "Stripe", at(0, bodyC.Y, bodyC.Z + dz), Vector3.new(bodyS.X * k + 0.05, bodyS.Y * k + 0.05, 0.22), "#319953")
	end
	-- feet
	for _, sx in { -1, 1 } do
		for _, z in { -0.45, 0.95 } do
			Parts.ellipsoid(m, "Foot", at(sx * 0.62, 0.2, z), Vector3.new(0.45, 0.4, 0.55), "#319953")
			Parts.ellipsoid(m, "Pad", at(sx * 0.62, 0.05, z - 0.12), Vector3.new(0.32, 0.1, 0.3), "#FF8B9E")
		end
	end
	-- head, snout, eyes with sleepy lids, grin, cheek
	Parts.ellipsoid(m, "Head", at(0, 1.25, -1.0), Vector3.new(1.15, 0.95, 1.05), "#8FD14F")
	Parts.ellipsoid(m, "Snout", at(0, 1.05, -1.6), Vector3.new(0.95, 0.5, 0.95), "#B3F06D")
	for _, sx in { -1, 1 } do
		Parts.ball(m, "Nostril", at(sx * 0.16, 1.3, -1.95), 0.1, "#173A34")
		eye(m, at(sx * 0.3, 1.66, -1.18), 0.46, "#FFFFFF", "#173A34")
		tag(Parts.ellipsoid(m, "Lid", at(sx * 0.3, 1.78, -1.2), Vector3.new(0.5, 0.28, 0.5), "#8FD14F"), "lids")
		Parts.ellipsoid(m, "Cheek", at(sx * 0.56, 1.12, -1.15), Vector3.new(0.06, 0.26, 0.32), "#FF8B9E")
	end
	Parts.cylinder(m, "Grin", at(0, 0.9, -1.72), 0.7, 0.07, "#173A34", "X")
	-- tail and curled stem
	tag(Parts.ellipsoid(m, "Tail", at(0, 0.75, 1.65), Vector3.new(0.4, 0.32, 0.9), "#319953"), "tail")
	Parts.cylinder(m, "Stem", at(0, 2.12, 0.55), 0.35, 0.12, "#4E8A2E", "Y")
	Parts.cylinder(m, "StemCurl", at(0.12, 2.3, 0.55), 0.3, 0.1, "#4E8A2E", "X")
	Parts.ball(m, "StemTip", at(0.28, 2.38, 0.55), 0.14, "#4E8A2E")
	m.Parent = nil
	return m
end

-- Squalino Ghiacciolo: fridge shark with sunglasses pushed up and a popsicle.
function Creatures.fridgeshark(cf: CFrame): Model
	local m, _ = rootModel("fridgeshark", cf)
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	for _, sx in { -1, 1 } do
		Parts.ellipsoid(m, "Foot", at(sx * 0.45, 0.2, -0.05), Vector3.new(0.6, 0.4, 0.75), "#74C8F2")
	end
	Parts.roundedBox(m, "Body", at(0, 1.7, 0), Vector3.new(1.8, 2.7, 1.4), 0.25, "#ECF6FF")
	for _, sx in { -1, 1 } do
		Parts.block(m, "SidePanel", at(sx * 0.91, 1.7, 0.05), Vector3.new(0.05, 2.3, 1.0), "#A8C1D4")
	end
	Parts.block(m, "DoorSeam", at(0, 1.95, -0.71), Vector3.new(1.6, 0.05, 0.03), "#A8C1D4")
	-- face on the upper door
	Parts.ellipsoid(m, "Snout", at(0, 2.82, -0.6), Vector3.new(1.1, 0.45, 0.55), "#74C8F2")
	eye(m, at(-0.4, 2.42, -0.72), 0.55, "#FFFFFF", "#22476C")
	eye(m, at(0.4, 2.42, -0.72), 0.55, "#FFFFFF", "#22476C")
	Parts.cylinder(m, "Smile", at(0, 2.08, -0.72), 0.5, 0.07, "#22476C", "X")
	-- sunglasses pushed up on the head
	for _, sx in { -1, 1 } do
		Parts.block(m, "Shade", at(sx * 0.3, 3.12, -0.42) * CFrame.Angles(math.rad(-25), 0, 0), Vector3.new(0.48, 0.22, 0.08), "#1E2530")
	end
	Parts.block(m, "ShadeBridge", at(0, 3.14, -0.42), Vector3.new(0.16, 0.06, 0.06), "#1E2530")
	-- lower door details
	Parts.cylinder(m, "Handle", at(0.72, 1.3, -0.76), 0.8, 0.12, "#74C8F2", "Y")
	Parts.cylinder(m, "Snowflake", at(0, 1.25, -0.72), 0.05, 0.42, "#41E6F1", "Z", { Material = Enum.Material.Neon })
	Parts.ball(m, "StatusLight", at(-0.6, 0.95, -0.72), 0.16, "#41E6F1", { Material = Enum.Material.Neon })
	-- fins, dorsal fin, tail
	tag(Parts.ellipsoid(m, "FinL", at(-1.0, 1.9, 0), Vector3.new(0.16, 0.65, 0.9), "#74C8F2"), "finL")
	tag(Parts.ellipsoid(m, "FinR", at(1.0, 1.9, -0.1), Vector3.new(0.16, 0.65, 0.9), "#74C8F2"), "finR")
	tag(Parts.block(m, "PopsicleStick", at(1.18, 1.55, -0.45), Vector3.new(0.07, 0.45, 0.07), "#E9C79B"), "finR")
	tag(Parts.ellipsoid(m, "Popsicle", at(1.18, 1.98, -0.45), Vector3.new(0.34, 0.6, 0.2), "#41E6F1"), "finR")
	Parts.wedge(m, "Dorsal", at(0, 3.35, 0.3), Vector3.new(0.2, 0.75, 0.8), "#74C8F2")
	tag(Parts.wedge(m, "Tail", at(0, 0.95, 0.95) * CFrame.Angles(0, math.pi, 0), Vector3.new(0.2, 0.6, 0.55), "#74C8F2"), "tail")
	-- frost puffs, emitted occasionally by the client animator
	local frost = Instance.new("ParticleEmitter")
	frost.Name = "Frost"
	frost.Rate = 0
	frost.Lifetime = NumberRange.new(0.6, 1)
	frost.Speed = NumberRange.new(0.5, 1.2)
	frost.Size = NumberSequence.new(0.25, 0)
	frost.Transparency = NumberSequence.new(0.3, 1)
	frost.Color = ColorSequence.new(Color3.fromHex("#ECF6FF"))
	frost.Parent = m:FindFirstChild("Snout")
	m.Parent = nil
	return m
end

-- Phase 3b placeholders for the three tower species (final art in Phase 3c). Same rig conventions:
-- facing -Z, tagged parts animate (wingL, wingR, bulb, fan, head, key).

-- Lampadino Gufetto: lightbulb owl. Glass bulb head with a glowing filament, screw-cap neck, wings.
function Creatures.bulbowl(cf: CFrame): Model
	local m, _ = rootModel("bulbowl", cf)
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	Parts.ellipsoid(m, "Body", at(0, 1.0, 0), Vector3.new(1.7, 1.8, 1.5), "#8C6A4F")
	Parts.ellipsoid(m, "Belly", at(0, 0.95, -0.45), Vector3.new(1.1, 1.3, 0.7), "#E9D3B0")
	for _, sx in { -1, 1 } do
		Parts.ellipsoid(m, "Foot", at(sx * 0.4, 0.12, -0.3), Vector3.new(0.5, 0.2, 0.6), "#FF8A3D")
		tag(Parts.ellipsoid(m, "Wing", at(sx * 0.9, 1.1, 0.1), Vector3.new(0.4, 1.2, 1.0), "#6E513B"), if sx < 0 then "wingL" else "wingR")
	end
	for i, y in { 1.95, 2.1, 2.25 } do
		Parts.cylinder(m, "Cap" .. i, at(0, y, 0), 0.14, 1.0 - i * 0.04, "#A8BCCB", "Y")
	end
	tag(Parts.ball(m, "Bulb", at(0, 3.0, 0), 1.6, "#FFF3B0", { Material = Enum.Material.Glass, Transparency = 0.35 }), "bulb")
	tag(Parts.cylinder(m, "Filament", at(0, 2.95, 0), 0.7, 0.12, "#FFD35B", "X", { Material = Enum.Material.Neon }), "bulb")
	eye(m, at(-0.36, 3.05, -0.66), 0.5, "#FFFDF5", "#273C56")
	eye(m, at(0.36, 3.05, -0.66), 0.5, "#FFFDF5", "#273C56")
	Parts.wedge(m, "Beak", at(0, 2.7, -0.8) * CFrame.Angles(math.rad(180), 0, 0), Vector3.new(0.25, 0.3, 0.3), "#FF8A3D")
	m.Parent = nil
	return m
end

-- Ventolino Pinguino: desk-fan penguin. Round body, caged fan for a face, stubby flippers.
function Creatures.fanguin(cf: CFrame): Model
	local m, _ = rootModel("fanguin", cf)
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	Parts.ellipsoid(m, "Body", at(0, 1.3, 0), Vector3.new(1.9, 2.4, 1.7), "#2B3A55")
	Parts.ellipsoid(m, "Belly", at(0, 1.2, -0.5), Vector3.new(1.3, 1.8, 0.8), "#F2F6FF")
	for _, sx in { -1, 1 } do
		Parts.ellipsoid(m, "Foot", at(sx * 0.45, 0.12, -0.35), Vector3.new(0.6, 0.2, 0.7), "#FFB347")
		tag(Parts.ellipsoid(m, "Flipper", at(sx * 1.0, 1.3, 0), Vector3.new(0.25, 1.1, 0.6), "#2B3A55"), if sx < 0 then "wingL" else "wingR")
	end
	Parts.cylinder(m, "Cage", at(0, 2.75, -0.55), 0.25, 1.6, "#A8BCCB", "Z", { Transparency = 0.2 })
	tag(Parts.cylinder(m, "Hub", at(0, 2.75, -0.72), 0.2, 0.4, "#FF5A4E", "Z"), "fan")
	for i = 0, 2 do
		local rot = CFrame.Angles(0, 0, i * 2 * math.pi / 3)
		tag(Parts.block(m, "Blade", at(0, 2.75, -0.7) * rot * CFrame.new(0, 0.42, 0), Vector3.new(0.3, 0.7, 0.05), "#7FA8FF"), "fan")
	end
	for _, sx in { -1, 1 } do
		eye(m, at(sx * 0.55, 3.35, -0.5), 0.36, "#FFFDF5", "#273C56")
	end
	Parts.wedge(m, "Beak", at(0, 2.2, -0.9) * CFrame.Angles(math.rad(180), 0, 0), Vector3.new(0.35, 0.25, 0.35), "#FFB347")
	m.Parent = nil
	return m
end

-- Bradipiano Lentissimo: sleepy sloth fused with a grand piano. Piano-lid body, keys, droopy head.
function Creatures.slothpiano(cf: CFrame): Model
	local m, _ = rootModel("slothpiano", cf)
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Parts.cylinder(m, "Leg", at(sx * 0.9, 0.45, sz * 0.7), 0.9, 0.25, "#1B1B22", "Y")
		end
	end
	Parts.block(m, "Case", at(0, 1.25, 0.1), Vector3.new(2.4, 0.8, 2.0), "#1B1B22")
	Parts.wedge(m, "Lid", at(0, 1.9, 0.35) * CFrame.Angles(0, math.rad(180), 0), Vector3.new(2.3, 0.5, 1.5), "#2A2A33")
	Parts.block(m, "Keybed", at(0, 1.38, -1.0), Vector3.new(2.2, 0.15, 0.45), "#F5F1E6")
	for i = 0, 4 do
		local k = Parts.block(m, "Key", at(-0.8 + i * 0.4, 1.5, -1.05), Vector3.new(0.12, 0.08, 0.28), "#1B1B22")
		if i == 2 then
			tag(k, "key")
		end
	end
	tag(Parts.ellipsoid(m, "Head", at(0, 2.35, -0.55), Vector3.new(1.3, 1.1, 1.1), "#B08A6A"), "head")
	tag(Parts.ellipsoid(m, "Mask", at(0, 2.3, -1.0), Vector3.new(1.0, 0.65, 0.3), "#F3E3C8"), "head")
	for _, sx in { -1, 1 } do
		tag(Parts.ellipsoid(m, "EyePatch", at(sx * 0.27, 2.35, -1.1), Vector3.new(0.34, 0.2, 0.1), "#5A4030"), "head")
		tag(Parts.cylinder(m, "Arm", at(sx * 0.75, 1.75, -0.95), 0.9, 0.22, "#B08A6A", "X"), "head")
	end
	tag(Parts.ball(m, "Nose", at(0, 2.2, -1.18), 0.18, "#3A2A20"), "head")
	m.Parent = nil
	return m
end

function Creatures.build(speciesId: string, cf: CFrame): Model
	local builder = (Creatures :: any)[speciesId]
	assert(builder, "unknown species " .. speciesId)
	return builder(cf)
end

return Creatures
