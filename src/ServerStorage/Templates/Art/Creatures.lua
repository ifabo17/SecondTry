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

-- Angurino Snappalino: sleepy watermelon turtle (D13). Half-melon shell with a red flesh rim and seeds,
-- stubby legs, a snappy grin. Tags kept from the croc rig: lids, tail.
function Creatures.melongator(cf: CFrame): Model
	local m, _ = rootModel("melongator", cf)
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	-- legs first so the shell overlaps them
	for _, sx in { -1, 1 } do
		for _, z in { -0.75, 0.75 } do
			Parts.cylinder(m, "Leg", at(sx * 0.82, 0.32, z), 0.55, 0.5, "#8FD14F", "Y")
			Parts.ellipsoid(m, "Foot", at(sx * 0.86, 0.1, z - 0.08), Vector3.new(0.55, 0.22, 0.62), "#7BC043")
			Parts.ellipsoid(m, "Pad", at(sx * 0.86, 0.02, z - 0.18), Vector3.new(0.3, 0.06, 0.26), "#FF8B9E")
		end
	end
	-- shell: flesh rim, white rind line, green dome with dark stripes
	Parts.ellipsoid(m, "Flesh", at(0, 0.82, 0.05), Vector3.new(2.45, 0.4, 2.85), "#FF5A6E")
	for i = 0, 9 do
		local a = i / 10 * 2 * math.pi
		Parts.ellipsoid(m, "Seed", at(math.cos(a) * 1.13, 0.86, 0.05 + math.sin(a) * 1.33), Vector3.new(0.12, 0.08, 0.2), "#1E1E24")
	end
	Parts.ellipsoid(m, "Rind", at(0, 1.0, 0.05), Vector3.new(2.3, 0.25, 2.7), "#F4F7E8")
	local domeC, domeS = Vector3.new(0, 1.15, 0.05), Vector3.new(2.2, 1.6, 2.6)
	Parts.ellipsoid(m, "Shell", at(domeC.X, domeC.Y, domeC.Z), domeS, "#4FB34F")
	for _, dx in { -0.75, -0.25, 0.25, 0.75 } do -- stripes running front to back over the dome
		local k = math.sqrt(1 - (dx / (domeS.X / 2)) ^ 2)
		Parts.ellipsoid(m, "Stripe", at(dx, domeC.Y, domeC.Z), Vector3.new(0.2, domeS.Y * k + 0.04, domeS.Z * k + 0.04), "#2C8A45")
	end
	-- head on a short neck, poking out the front
	Parts.ellipsoid(m, "Neck", at(0, 0.85, -1.25), Vector3.new(0.6, 0.55, 0.7), "#8FD14F")
	Parts.ellipsoid(m, "Head", at(0, 1.05, -1.65), Vector3.new(1.0, 0.85, 0.95), "#8FD14F")
	Parts.ellipsoid(m, "Snout", at(0, 0.92, -2.05), Vector3.new(0.8, 0.45, 0.55), "#B3F06D")
	for _, sx in { -1, 1 } do
		Parts.ball(m, "Nostril", at(sx * 0.13, 1.08, -2.3), 0.08, "#173A34")
		eye(m, at(sx * 0.26, 1.35, -1.95), 0.4, "#FFFFFF", "#173A34")
		tag(Parts.ellipsoid(m, "Lid", at(sx * 0.26, 1.46, -1.97), Vector3.new(0.44, 0.24, 0.44), "#8FD14F"), "lids")
		Parts.ellipsoid(m, "Cheek", at(sx * 0.46, 0.98, -1.85), Vector3.new(0.06, 0.22, 0.28), "#FF8B9E")
	end
	Parts.cylinder(m, "Grin", at(0, 0.8, -2.24), 0.55, 0.07, "#173A34", "X")
	Parts.block(m, "Tooth", at(0.12, 0.74, -2.27), Vector3.new(0.1, 0.1, 0.04), "#FFFFFF")
	-- tail and the melon stem on top
	tag(Parts.ellipsoid(m, "Tail", at(0, 0.6, 1.5), Vector3.new(0.3, 0.25, 0.55), "#8FD14F"), "tail")
	Parts.cylinder(m, "Stem", at(0, 2.05, 0.05), 0.35, 0.12, "#4E8A2E", "Y")
	Parts.cylinder(m, "StemCurl", at(0.12, 2.22, 0.05), 0.3, 0.1, "#4E8A2E", "X")
	Parts.ellipsoid(m, "Leaf", at(-0.3, 2.15, 0.05) * CFrame.Angles(0, 0, math.rad(25)), Vector3.new(0.5, 0.08, 0.3), "#5FBF3F")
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
	tag(Parts.ball(m, "Bulb", at(0, 3.0, 0), 1.6, "#FFF6C8", { Material = Enum.Material.SmoothPlastic, Transparency = 0 }), "bulb") -- must be opaque: any transparency vanishes behind chamber Glass
	tag(Parts.ball(m, "BulbShine", at(-0.35, 3.4, -0.55), 0.35, "#FFFFFF", { Material = Enum.Material.Neon }), "bulb")
	tag(Parts.cylinder(m, "Filament", at(0, 3.0, -0.78), 0.6, 0.12, "#FFB020", "X", { Material = Enum.Material.Neon }), "bulb") -- on the bulb's front so it shows on the opaque bulb
	for _, dx in { -0.2, 0.2 } do
		tag(Parts.cylinder(m, "FilamentLeg", at(dx, 2.75, -0.74), 0.4, 0.07, "#FFB020", "Y", { Material = Enum.Material.Neon }), "bulb")
	end
	eye(m, at(-0.36, 3.05, -0.66), 0.5, "#FFFDF5", "#273C56")
	eye(m, at(0.36, 3.05, -0.66), 0.5, "#FFFDF5", "#273C56")
	Parts.wedge(m, "Beak", at(0, 2.7, -0.8) * CFrame.Angles(math.rad(180), 0, 0), Vector3.new(0.25, 0.3, 0.3), "#FF8A3D")
	for _, sx in { -1, 1 } do -- owl ear tufts on the bulb
		Parts.wedge(m, "Tuft", at(sx * 0.45, 3.85, 0) * CFrame.Angles(0, 0, sx * math.rad(-20)), Vector3.new(0.12, 0.5, 0.35), "#6E513B")
	end
	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromHex("#FFE27A")
	glow.Range = 8
	glow.Brightness = 1.2
	glow.Parent = m:FindFirstChild("Filament")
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
	-- head: a fan housing on the body, with the caged fan as its face
	Parts.ellipsoid(m, "Head", at(0, 2.75, 0), Vector3.new(1.7, 1.5, 1.4), "#2B3A55")
	Parts.cylinder(m, "CageRim", at(0, 2.75, -0.62), 0.18, 1.55, "#C9D6E8", "Z")
	Parts.cylinder(m, "CageBack", at(0, 2.75, -0.55), 0.08, 1.4, "#1A2942", "Z")
	for _, a in { 0, 45, 90, 135 } do -- cage wires across the face
		Parts.block(m, "Wire", at(0, 2.75, -0.74) * CFrame.Angles(0, 0, math.rad(a)), Vector3.new(1.45, 0.05, 0.04), "#C9D6E8")
	end
	tag(Parts.cylinder(m, "Hub", at(0, 2.75, -0.68), 0.18, 0.36, "#FF5A4E", "Z"), "fan")
	for i = 0, 2 do
		local rot = CFrame.Angles(0, 0, i * 2 * math.pi / 3)
		tag(Parts.block(m, "Blade", at(0, 2.75, -0.66) * rot * CFrame.new(0, 0.38, 0), Vector3.new(0.36, 0.64, 0.06), "#4F86FF"), "fan")
	end
	for _, sx in { -1, 1 } do -- eyes perched on top of the housing
		eye(m, at(sx * 0.42, 3.42, -0.42), 0.38, "#FFFDF5", "#273C56")
	end
	Parts.wedge(m, "Beak", at(0, 1.95, -0.85) * CFrame.Angles(math.rad(180), 0, 0), Vector3.new(0.35, 0.25, 0.35), "#FFB347")
	for i, color in { "#5BFF6B", "#FFD35B", "#FF5A4E" } do -- speed buttons on the belly
		Parts.cylinder(m, "SpeedButton", at(-0.3 + (i - 1) * 0.3, 0.9, -0.88), 0.1, 0.18, color, "Z")
	end
	Parts.cylinder(m, "Cord", at(0, 0.25, 1.1), 0.9, 0.1, "#1B1B22", "Z")
	Parts.block(m, "Plug", at(0, 0.25, 1.6), Vector3.new(0.3, 0.2, 0.25), "#E8F1FF")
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
	tag(Parts.ellipsoid(m, "Head", at(0, 2.0, -0.95), Vector3.new(1.3, 1.0, 1.1), "#B08A6A"), "head") -- slumped over the keys
	tag(Parts.ellipsoid(m, "Mask", at(0, 1.95, -1.42), Vector3.new(1.0, 0.6, 0.3), "#F3E3C8"), "head")
	for _, sx in { -1, 1 } do
		tag(Parts.ellipsoid(m, "EyePatch", at(sx * 0.27, 2.0, -1.52), Vector3.new(0.34, 0.2, 0.1), "#5A4030"), "head")
		tag(Parts.cylinder(m, "Arm", at(sx * 0.72, 1.62, -1.15), 0.9, 0.22, "#B08A6A", "X"), "head")
	end
	tag(Parts.ball(m, "Nose", at(0, 1.85, -1.58), 0.18, "#3A2A20"), "head")
	for _, sx in { -1, 1 } do
		tag(Parts.cylinder(m, "SleepyEye", at(sx * 0.27, 2.01, -1.58), 0.2, 0.05, "#1B1B22", "X"), "head")
		for c = -1, 1 do
			Parts.block(m, "Claw", at(sx * 0.75 + c * 0.08, 1.55, -1.3), Vector3.new(0.05, 0.05, 0.22), "#F3E3C8")
		end
	end
	m.Parent = nil
	return m
end

function Creatures.build(speciesId: string, cf: CFrame): Model
	local builder = (Creatures :: any)[speciesId]
	assert(builder, "unknown species " .. speciesId)
	return builder(cf)
end

return Creatures
