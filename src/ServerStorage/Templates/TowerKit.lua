--!strict
-- Gray-box builders for the Research Tower buttons (docs/TOWER_SPEC.md, Phase 3b).
-- Floors 2-3, stairs, roof and the new decor. Shapes and sizes are final-ish; materials and detail are
-- placeholders until the Phase 3c art pass. Positions come from PlotLayout; nothing here touches money.

local ServerStorage = game:GetService("ServerStorage")
local Shared = game:GetService("ReplicatedStorage").Shared
local Layout = require(Shared.PlotLayout)
local Theme = require(Shared.ThemeConfig)
local PlotBuilder = require(ServerStorage.Templates.PlotBuilder)
local BuildingKit = require(ServerStorage.Templates.BuildingKit)
local LabKit = require(ServerStorage.Templates.Art.LabKit)
local Creatures = require(ServerStorage.Templates.Art.Creatures)

local part = PlotBuilder.part
local at = PlotBuilder.at
local Y = Layout.y
local HX, HZ = Layout.size.X / 2, Layout.size.Z / 2
local INK = Color3.fromHex("#0E1524")
local WALL = Color3.fromHex("#D9E8F8")
local SLAB = Color3.fromHex("#E6EEF8")
local GLASS = { Color = Color3.fromHex("#9FE3F5"), Material = Enum.Material.Glass, Transparency = 0.5 }

local TowerKit = {}

local function model(plot, name: string): Model
	local existing = plot.purchasedFolder:FindFirstChild(name)
	if existing then
		existing:Destroy()
	end
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = plot.purchasedFolder
	return m
end

-- Axis-aligned box from (x1, z1) to (x2, z2), bottom at y0, height h. Thickness t pads thin sides.
local function box(plot, parent: Instance, x1: number, z1: number, x2: number, z2: number, y0: number, h: number, t: number?, props: { [string]: any }?): BasePart
	local th = t or 1
	local p = part({
		Size = Vector3.new(math.max(math.abs(x2 - x1), th), h, math.max(math.abs(z2 - z1), th)),
		CFrame = at(plot.cframe, (x1 + x2) / 2, y0 + h / 2, (z1 + z2) / 2),
	})
	for k, v in props or {} do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function solid(props: { [string]: any }): { [string]: any }
	props.CanCollide = true
	return props
end

local function ball(plot, parent: Instance, x: number, y: number, z: number, d: number, color: Color3, props: { [string]: any }?): BasePart
	local p = part({ Shape = Enum.PartType.Ball, Size = Vector3.new(d, d, d), CFrame = at(plot.cframe, x, y, z), Color = color, CanCollide = false })
	for k, v in props or {} do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function cylinder(plot, parent: Instance, x: number, y: number, z: number, h: number, d: number, color: Color3, props: { [string]: any }?): BasePart
	local p = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, d, d), CFrame = at(plot.cframe, x, y + h / 2, z) * CFrame.Angles(0, 0, math.rad(90)), Color = color, CanCollide = false })
	for k, v in props or {} do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function lamp(p: BasePart, range: number)
	local light = Instance.new("PointLight")
	light.Range = range
	light.Brightness = 0.7
	light.Color = Color3.fromHex("#FFF3D6")
	light.Parent = p
end

-- Railing run along one axis: posts every ~6 studs plus a top and a mid bar.
local function railing(plot, parent: Instance, x1: number, z1: number, x2: number, z2: number, y0: number)
	box(plot, parent, x1, z1, x2, z2, y0 + 3, 0.35, 0.35, solid({ Color = Theme.navy }))
	box(plot, parent, x1, z1, x2, z2, y0 + 0.3, 2.6, 0.12, { Name = "RailGlass", Color = Color3.fromHex("#BFEFFF"), Material = Enum.Material.Glass, Transparency = 0.6 })
	local len = math.max(math.abs(x2 - x1), math.abs(z2 - z1))
	local n = math.max(1, math.floor(len / 6))
	for i = 0, n do
		local f = i / n
		local x, z = x1 + (x2 - x1) * f, z1 + (z2 - z1) * f
		box(plot, parent, x, z, x, z, y0, 3, 0.4, solid({ Color = Theme.navy }))
	end
end

-- Straight stair: 14 solid steps (1 rise, 2 run) between two storeys, plus side stringers.
local function stairs(plot, parent: Instance, spec: { x: number, floor: number, zBottom: number, zTop: number })
	local base = Y(spec.floor)
	local dir = if spec.zTop < spec.zBottom then -1 else 1
	local w = Layout.stairWidth
	local steps = Layout.floorHeight
	for k = 1, steps do
		local z1 = spec.zBottom + dir * 2 * (k - 1)
		local z2 = spec.zBottom + dir * 2 * k
		box(plot, parent, spec.x - w / 2, z1, spec.x + w / 2, z2, base, k, nil, solid({ Name = "Step", Color = if k % 2 == 0 then SLAB else Color3.fromHex("#C9D6E8") }))
		box(plot, parent, spec.x - w / 2, z1 + dir * 1.8, spec.x + w / 2, z1 + dir * 2, base + k - 0.1, 0.12, 0.2, { Color = Theme.amber }) -- step nosing
	end
	for _, sx in { -1, 1 } do -- handrails following the slope
		local x = spec.x + sx * (w / 2 + 0.2)
		local len = math.sqrt((2 * steps) ^ 2 + steps ^ 2)
		local midZ = (spec.zBottom + spec.zTop) / 2
		local rail = part({ Name = "Handrail", Size = Vector3.new(0.35, 0.35, len), Color = Theme.navy, CanCollide = false })
		rail.CFrame = at(plot.cframe, x, base + steps / 2 + 3, midZ) * CFrame.Angles(-dir * math.atan2(steps, 2 * steps), 0, 0)
		rail.Parent = parent
	end
end

-- Slab for storey `floor` (1 thick, top at Y(floor)), leaving the hole over the lane rising into it.
-- skipBehind: the stair's own landing already fills the strip behind the hole. frontSkip: studs in front
-- of the hole already covered by a landing.
local function slab(plot, parent: Instance, floor: number, skipBehind: boolean, frontSkip: number)
	local y0 = Y(floor) - 1
	local h = Layout.holes[floor]
	local x1, x2, z1, z2 = h[1], h[2], h[3], h[4]
	local floorLook = ({
		[2] = { Color = Color3.fromHex("#D6F1E6"), Material = Enum.Material.SmoothPlastic }, -- Specimen Wing: mint lab floor
		[3] = { Color = Color3.fromHex("#C8A27A"), Material = Enum.Material.WoodPlanks }, -- Executive Lab: warm wood
	})[floor] or { Color = SLAB, Material = Enum.Material.SmoothPlastic }
	local props = solid({ Name = "Slab", Color = floorLook.Color, Material = floorLook.Material })
	box(plot, parent, -HX, -HZ, x1, HZ, y0, 1, nil, props) -- left of hole, full depth
	box(plot, parent, x2, -HZ, HX, HZ, y0, 1, nil, props) -- right of hole
	box(plot, parent, x1, z2 + frontSkip, x2, HZ, y0, 1, nil, props) -- in front of hole
	if not skipBehind then
		box(plot, parent, x1, -HZ, x2, z1, y0, 1, nil, props) -- behind hole
	end
	box(plot, parent, -HX, HZ, HX, HZ + 0.6, y0 - 0.3, 1.3, nil, { Color = Theme.navy }) -- front fascia
	for _, sx in { -1, 1 } do -- corner columns down to the storey below
		for _, sz in { -1, 1 } do
			box(plot, parent, sx * (HX - 1.6), sz * (HZ - 1.6), sx * (HX - 1.6), sz * (HZ - 1.6), Y(floor - 1), Layout.floorHeight - 1, 1.6, solid({ Color = Theme.navy }))
		end
	end
end

local function belt(plot, parent: Instance, floor: number)
	local b = Layout.belts[floor]
	local len = b.to - b.from
	local kit, beltPart, chevrons = LabKit.conveyor(at(plot.cframe, Layout.conveyorX, Y(floor), (b.from + b.to) / 2), len, Layout.conveyorWidth)
	kit.Name = "ConveyorKit" .. floor
	beltPart.Name = "Conveyor" .. floor
	for _, c in chevrons do
		c.Color = Theme.cyan
		c.Material = Enum.Material.Neon
	end
	kit.Parent = parent
end

-- Low walls with a navy cap along a list of segments.
local function walls(plot, parent: Instance, floor: number, segments: { { number } }, h: number, color: Color3)
	for _, s in segments do
		box(plot, parent, s[1], s[2], s[3], s[4], Y(floor), h, 1, solid({ Color = color }))
		box(plot, parent, s[1], s[2], s[3], s[4], Y(floor) + h, 0.4, 1.3, { Color = Theme.navy })
	end
end

---------------------------------------------------------------------------------------------------
-- Floor 1 extras
---------------------------------------------------------------------------------------------------
function TowerKit.FloorTiles(plot)
	local m = model(plot, "FloorTiles")
	for i, x in { -4, 0.5, 5, 9.5, 14, 18.5 } do -- wide two-tone stripes down the main aisle
		box(plot, m, x, -30, x + 4.5, 30, 0, 0.06, nil, { Color = if i % 2 == 0 then Color3.fromHex("#CFE0F2") else Color3.fromHex("#F5F9FF"), CanQuery = false })
	end
end

function TowerKit.Plants(plot)
	local m = model(plot, "Plants")
	for _, p in { { -36, 30 }, { -27, 30 }, { 29, 30 }, { 36, 30 }, { 30, -10 }, { 30, 2 } } do
		cylinder(plot, m, p[1], 0, p[2], 1.6, 1.8, Theme.coral, { CanCollide = true })
		-- leafy cluster in mixed greens instead of one ball
		local leafy = { Material = Enum.Material.Grass }
		ball(plot, m, p[1], 2.6, p[2], 2.4, Color3.fromHex("#3E9E4A"), leafy)
		ball(plot, m, p[1] + 0.7, 3.4, p[2] - 0.3, 1.6, Color3.fromHex("#5FC266"), leafy)
		ball(plot, m, p[1] - 0.6, 3.2, p[2] + 0.4, 1.5, Color3.fromHex("#4FB45A"), leafy)
		ball(plot, m, p[1] + 0.1, 4.1, p[2] + 0.1, 1.2, Color3.fromHex("#6BBF4E"), leafy)
	end
end

function TowerKit.Benches(plot)
	local m = model(plot, "Benches")
	box(plot, m, -4, -30.5, 17, -28.7, 0, 3, nil, solid({ Color = Theme.white }))
	box(plot, m, -4.2, -30.7, 17.2, -28.5, 3, 0.3, nil, { Color = Theme.navy })
	for i, x in { -2, 1, 4, 7, 10, 13, 16 } do
		local color = ({ Theme.green, Theme.purple, Theme.amber, Theme.cyan })[i % 4 + 1]
		cylinder(plot, m, x, 3.3, -29.6, 1.2, 0.8, color, { Material = Enum.Material.Glass, Transparency = 0.3 })
	end
end

function TowerKit.CoolerLockers(plot)
	local m = model(plot, "CoolerLockers")
	for i = 0, 3 do
		box(plot, m, -38, 20 + i * 2, -36, 22 + i * 2, 0, 6, nil, solid({ Color = if i % 2 == 0 then Theme.metalBlue else Color3.fromHex("#6FA0D0") }))
	end
	box(plot, m, -36.5, -30, -34.5, -28, 0, 3, nil, solid({ Color = Theme.white }))
	cylinder(plot, m, -35.5, 3, -29, 1.8, 1.4, Color3.fromHex("#7FD8FF"), { Material = Enum.Material.Glass, Transparency = 0.25 })
end

function TowerKit.Hedges(plot)
	local m = model(plot, "Hedges")
	for _, seg in { { -38, -9 }, { 9, 38 } } do
		box(plot, m, seg[1], HZ + 1, seg[2], HZ + 2.6, -1.1, 2.6, nil, solid({ Color = Color3.fromHex("#3FA857"), Material = Enum.Material.Grass }))
	end
	for _, x in { -7.5, 7.5 } do
		for _, z in { 42, 48 } do
			box(plot, m, x, z, x, z, -1.1, 4, 0.4, { Color = Theme.navy })
			ball(plot, m, x, 3.2, z, 1, Color3.fromHex("#FFF3D6"), { Material = Enum.Material.Neon })
		end
	end
end

---------------------------------------------------------------------------------------------------
-- Floor 2: Specimen Wing
---------------------------------------------------------------------------------------------------
function TowerKit.Stairs2(plot)
	local m = model(plot, "Stairs2")
	stairs(plot, m, Layout.stairs.Stairs2)
	box(plot, m, 32, -HZ, 38, -24, Y(2) - 1, 1, nil, solid({ Name = "Landing", Color = SLAB }))
	box(plot, m, 32.5, -24.5, 32.5, -24.5, 0, Y(2) - 1, 1, solid({ Color = Theme.navy })) -- landing support
end

function TowerKit.Slab2(plot)
	local m = model(plot, "Slab2")
	slab(plot, m, 2, true, 0)
	belt(plot, m, 2)
end

function TowerKit.Railings2(plot)
	local m = model(plot, "Railings2")
	local y = Y(2)
	railing(plot, m, -HX + 0.5, HZ - 0.5, 14, HZ - 0.5, y) -- front, gap for the balcony at x 14..30
	railing(plot, m, 30, HZ - 0.5, HX - 0.5, HZ - 0.5, y)
	railing(plot, m, HX - 0.5, 4, HX - 0.5, HZ - 0.5, y) -- right edge in front of the stairwell
	railing(plot, m, 32, 4.4, 38, 4.4, y) -- stairwell front
	railing(plot, m, 31.6, -24, 31.6, 4.4, y) -- stairwell side
end

function TowerKit.HallWalls(plot)
	local m = model(plot, "HallWalls")
	walls(plot, m, 2, { { -HX + 0.5, -HZ + 0.5, 24, -HZ + 0.5 }, { -HX + 0.5, -HZ + 0.5, -HX + 0.5, HZ - 0.5 } }, 3, WALL)
end

function TowerKit.DropTube(plot)
	local m = model(plot, "DropTube")
	local b = Layout.belts[2]
	cylinder(plot, m, Layout.conveyorX, 3.2, b.to + 2, Y(2) - 1.5, 2.6, Color3.fromHex("#BFEFFF"), { Name = "Tube", Material = Enum.Material.Glass, Transparency = 0.55 })
	cylinder(plot, m, Layout.conveyorX, Y(2) + 1.2, b.to + 2, 0.6, 3.4, Theme.navy, { Name = "Funnel" })
	cylinder(plot, m, Layout.conveyorX, 2.8, b.to + 2, 0.4, 3.2, Theme.navy)
end

function TowerKit.BigWindows(plot)
	local m = model(plot, "BigWindows")
	local y = Y(2) + 3.4
	local x = -HX + 0.5
	box(plot, m, x, -HZ + 1, x, HZ - 1, y, 7, 0.3, solid(table.clone(GLASS)))
	for z = -HZ + 1, HZ - 1, 8 do
		box(plot, m, x, z, x, z, y, 7, 1.1, { Color = Theme.navy })
	end
	box(plot, m, x, -HZ + 1, x, HZ - 1, y + 7, 0.5, 1.2, { Color = Theme.navy })
end

function TowerKit.Lounge(plot)
	local m = model(plot, "Lounge")
	local y = Y(2)
	box(plot, m, -33, 25, -15, 31, y, 0.08, nil, { Color = Theme.purple, CanQuery = false }) -- rug
	box(plot, m, -30, 28.5, -20, 30.5, y, 1.6, nil, solid({ Color = Theme.coral })) -- sofa seat
	box(plot, m, -30, 30.3, -20, 31.2, y, 3.4, nil, solid({ Color = Color3.fromHex("#E56E63") })) -- back
	for _, x in { -30.5, -19.5 } do
		box(plot, m, x - 0.5, 28.5, x + 0.5, 31.2, y, 2.4, nil, solid({ Color = Color3.fromHex("#E56E63") }))
	end
end

function TowerKit.Vending(plot)
	local m = model(plot, "Vending")
	local y = Y(2)
	box(plot, m, -38, 9, -35, 13, y, 7, nil, solid({ Color = Theme.coral }))
	box(plot, m, -35.1, 9.5, -35.1, 12.5, y + 2.5, 4, 0.2, { Color = Color3.fromHex("#BFEFFF"), Material = Enum.Material.Glass, Transparency = 0.3 })
	for r = 0, 2 do
		for c = 0, 2 do
			ball(plot, m, -35.6, y + 3.2 + r * 1.2, 10 + c, 0.6, ({ Theme.amber, Theme.green, Theme.purple })[c + 1])
		end
	end
end

function TowerKit.HallLighting(plot)
	local m = model(plot, "HallLighting")
	for _, p in { { -20, -10 }, { 0, -10 }, { -20, 14 }, { 0, 14 }, { 14, 4 } } do
		box(plot, m, p[1], p[2], p[1], p[2], Y(3) - 4, 3, 0.2, { Color = Theme.navy })
		local panel = box(plot, m, p[1] - 3, p[2] - 1.5, p[1] + 3, p[2] + 1.5, Y(3) - 4.3, 0.3, nil, { Color = Color3.fromHex("#FFF3D6"), Material = Enum.Material.Neon })
		lamp(panel, 18)
	end
end

function TowerKit.Arcade(plot)
	local m = model(plot, "Arcade")
	local y = Y(2)
	box(plot, m, -38, 16, -35, 19, y, 7, nil, solid({ Color = Theme.purple }))
	box(plot, m, -35.05, 16.4, -35.05, 18.6, y + 4, 2.2, 0.2, { Color = Theme.cyan, Material = Enum.Material.Neon })
	box(plot, m, -35, 16, -33.6, 19, y + 2.8, 0.4, nil, { Color = INK })
	ball(plot, m, -34.2, y + 3.5, 17, 0.5, Theme.coral)
end

-- Specimen display boards: a framed panel with the species name and a small 3D model of the creature.
function TowerKit.Posters(plot)
	local m = model(plot, "Posters")
	local Creature = require(Shared.CreatureDefinitions)
	for i, x in { -32, -24, -16 } do
		local species = ({ "bulbowl", "fanguin", "toastobot" })[i]
		local color = ({ Theme.amber, Theme.cyan, Theme.coral })[i]
		box(plot, m, x - 3.2, -HZ + 1.0, x + 3.2, -HZ + 1.0, Y(2) + 3.8, 6.4, 0.2, { Color = Theme.navy })
		local board = box(plot, m, x - 3, -HZ + 1.15, x + 3, -HZ + 1.15, Y(2) + 4, 6, 0.15, { Color = color })
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Back -- +Z, facing into the hall
		sg.PixelsPerStud = 40
		sg.LightInfluence = 0
		PlotBuilder.outlined(sg, Creature[species].name, Color3.new(1, 1, 1), UDim2.fromScale(0.05, 0.02), UDim2.fromScale(0.9, 0.17)) -- name across the top, clear of the shelf and model
		sg.Parent = board
		local mini = Creatures.build(species, at(plot.cframe, x, Y(2) + 5.2, -HZ + 2.2) * CFrame.Angles(0, math.pi, 0))
		mini:SetAttribute("CreatureId", nil) -- display model, not animated
		mini:ScaleTo(0.9)
		mini.Parent = m
		box(plot, m, x - 1.6, -HZ + 1.2, x + 1.6, -HZ + 3.0, Y(2) + 4.8, 0.3, nil, { Color = Theme.white }) -- shelf
	end
end

function TowerKit.Balcony(plot)
	local m = model(plot, "Balcony")
	local y = Y(2)
	box(plot, m, 14, HZ, 30, HZ + 4.5, y - 1, 1, nil, solid({ Name = "Deck", Color = SLAB }))
	railing(plot, m, 14, HZ + 4.2, 30, HZ + 4.2, y)
	railing(plot, m, 14.3, HZ, 14.3, HZ + 4.2, y)
	railing(plot, m, 29.7, HZ, 29.7, HZ + 4.2, y)
	for _, x in { 18, 26 } do
		cylinder(plot, m, x, y, HZ + 2, 1.4, 1.6, Theme.coral)
		ball(plot, m, x, y + 2.3, HZ + 2, 2.2, Theme.green)
	end
end

function TowerKit.Aquarium(plot)
	local m = model(plot, "Aquarium")
	local y = Y(2)
	box(plot, m, -6, -HZ + 0.6, 16, -HZ + 1.6, y, 1, nil, solid({ Color = Theme.navy }))
	box(plot, m, -6, -HZ + 0.6, 16, -HZ + 1.6, y + 1, 6, nil, solid({ Color = Color3.fromHex("#3FB8E8"), Material = Enum.Material.Glass, Transparency = 0.35 }))
	box(plot, m, -6, -HZ + 0.6, 16, -HZ + 1.6, y + 7, 0.5, nil, { Color = Theme.navy })
	for i, p in { { -2, 3 }, { 4, 5 }, { 9, 2.5 }, { 13, 4.5 } } do
		ball(plot, m, p[1], y + p[2], -HZ + 1.1, 0.7, ({ Theme.amber, Theme.coral, Theme.green, Theme.purple })[i])
	end
end

---------------------------------------------------------------------------------------------------
-- Floor 3: Executive Lab
---------------------------------------------------------------------------------------------------
function TowerKit.Stairs3(plot)
	local m = model(plot, "Stairs3")
	local spec = Layout.stairs.Stairs3
	stairs(plot, m, spec)
	box(plot, m, spec.x - 3, spec.zTop, spec.x + 3, spec.zTop + 6, Y(3) - 1, 1, nil, solid({ Name = "Landing", Color = SLAB }))
end

function TowerKit.Slab3(plot)
	local m = model(plot, "Slab3")
	slab(plot, m, 3, false, 6)
	belt(plot, m, 3)
	-- short drop tube from the floor 3 belt down onto the floor 2 belt
	local b = Layout.belts[3]
	cylinder(plot, m, Layout.conveyorX, Y(2) + 3.2, b.to + 2, Layout.floorHeight - 1.5, 2.6, Color3.fromHex("#BFEFFF"), { Name = "Tube", Material = Enum.Material.Glass, Transparency = 0.55 })
end

-- Rug and swivel chair for the Director's Desk (built with the Executive Walls so the office reads as a room).
local function office(plot, m: Instance)
	local d = Layout.directorDesk
	local y = Y(3)
	box(plot, m, d.X - 7, d.Y - 6, d.X + 7, d.Y + 5, y, 0.06, nil, { Color = Color3.fromHex("#7A2E3A"), CanQuery = false })
	box(plot, m, d.X - 6.4, d.Y - 5.4, d.X + 6.4, d.Y + 4.4, y + 0.02, 0.06, nil, { Color = Color3.fromHex("#B8434F"), CanQuery = false })
	cylinder(plot, m, d.X, y, d.Y - 3.2, 1.6, 0.4, INK)
	box(plot, m, d.X - 1.2, d.Y - 4.4, d.X + 1.2, d.Y - 2.2, y + 1.6, 0.5, nil, solid({ Color = INK }))
	box(plot, m, d.X - 1.2, d.Y - 4.6, d.X + 1.2, d.Y - 4.2, y + 2.1, 2.6, nil, solid({ Color = INK }))
end

function TowerKit.ExecWalls(plot)
	local m = model(plot, "ExecWalls")
	walls(plot, m, 3, { { -HX + 0.5, -HZ + 0.5, 24, -HZ + 0.5 }, { -HX + 0.5, -HZ + 0.5, -HX + 0.5, HZ - 0.5 }, { -HX + 0.5, HZ - 0.5, -12, HZ - 0.5 } }, 4, Color3.fromHex("#E9DCC8"))
	for _, d in m:GetChildren() do -- wood wainscot look
		if d:IsA("BasePart") and d.Color == Color3.fromHex("#E9DCC8") then
			d.Material = Enum.Material.WoodPlanks
			d.Color = Color3.fromHex("#B5835A")
		end
	end
	office(plot, m)
end

function TowerKit.RoofFrame(plot)
	local m = model(plot, "RoofFrame")
	local y0, y1 = Y(3), Y(4) - 1
	for _, x in { -13, 13 } do
		box(plot, m, x, HZ - 0.8, x, HZ - 0.8, y0, y1 - y0, 1.2, solid({ Color = Theme.navy }))
	end
	box(plot, m, -12, HZ - 0.6, HX - 1, HZ - 0.6, y0 + 4, y1 - y0 - 4, 0.3, solid(table.clone(GLASS)))
	box(plot, m, -HX, HZ - 0.8, HX, HZ - 0.8, y1 - 0.8, 0.8, 1.4, { Color = Theme.navy })
	box(plot, m, -HX + 0.5, -HZ + 1, -HX + 0.5, HZ - 1, y0 + 4.4, y1 - y0 - 4.4, 0.3, solid(table.clone(GLASS)))
end

function TowerKit.Bookshelves(plot)
	local m = model(plot, "Bookshelves")
	local y = Y(3)
	box(plot, m, -38, 6, -36.4, 24, y, 8, nil, solid({ Color = Color3.fromHex("#8C5A3C") }))
	for r = 1, 3 do
		for i = 0, 7 do
			box(plot, m, -36.5, 6.8 + i * 2.1, -36.3, 8.4 + i * 2.1, y + r * 2.4 - 1.8, 1.8, nil, { Color = ({ Theme.coral, Theme.cyan, Theme.amber, Theme.purple, Theme.green })[(i + r) % 5 + 1] })
		end
	end
	cylinder(plot, m, -32, y, 28, 2.4, 0.3, Theme.navy)
	ball(plot, m, -32, y + 3.4, 28, 2.2, Color3.fromHex("#4FA8E8"))
end

function TowerKit.TrophyCase(plot)
	local m = model(plot, "TrophyCase")
	local y = Y(3)
	box(plot, m, 32, 27, 38, 30, y, 1.2, nil, solid({ Color = Theme.navy }))
	box(plot, m, 32, 27, 38, 30, y + 1.2, 5, nil, solid({ Color = Color3.fromHex("#CFEFFF"), Material = Enum.Material.Glass, Transparency = 0.6 }))
	for i, x in { 33.5, 35, 36.5 } do
		cylinder(plot, m, x, y + 1.2, 28.5, 1 + i * 0.4, 0.5, Color3.fromHex("#E0B23A"), { Material = Enum.Material.Metal })
		ball(plot, m, x, y + 2.4 + i * 0.4, 28.5, 1, Color3.fromHex("#FFD35B"), { Material = Enum.Material.Metal })
	end
end

function TowerKit.LoungeChairs(plot)
	local m = model(plot, "LoungeChairs")
	local y = Y(3)
	for _, x in { -3, 5 } do
		box(plot, m, x - 1.5, 6.5, x + 1.5, 9.5, y, 1.5, nil, solid({ Color = Theme.purple }))
		box(plot, m, x - 1.5, 9.5, x + 1.5, 10.3, y, 3.2, nil, solid({ Color = Color3.fromHex("#8E5FD6") }))
	end
	cylinder(plot, m, 1, y, 8, 1.6, 2.4, Theme.white, { CanCollide = true })
end

---------------------------------------------------------------------------------------------------
-- Roof
---------------------------------------------------------------------------------------------------
function TowerKit.RoofAccess(plot)
	local m = model(plot, "RoofAccess")
	stairs(plot, m, Layout.stairs.RoofAccess)
	box(plot, m, 32, -HZ, 38, -24, Y(4) - 1, 1, nil, solid({ Name = "Landing", Color = SLAB }))
	slab(plot, m, 4, true, 0)
	for _, d in m:GetChildren() do
		if d:IsA("BasePart") and d.Name == "Slab" then
			d.Color = Color3.fromHex("#B8C6D9")
		end
	end
	railing(plot, m, -HX + 0.5, HZ - 0.5, HX - 0.5, HZ - 0.5, Y(4))
	railing(plot, m, -HX + 0.5, -HZ + 0.5, HX - 0.5, -HZ + 0.5, Y(4))
	railing(plot, m, -HX + 0.5, -HZ + 0.5, -HX + 0.5, HZ - 0.5, Y(4))
	railing(plot, m, HX - 0.5, -HZ + 0.5, HX - 0.5, HZ - 0.5, Y(4))
	railing(plot, m, 31.6, -24, 31.6, 4.4, Y(4))
	railing(plot, m, 32, 4.4, 38, 4.4, Y(4))
end

function TowerKit.RoofGarden(plot)
	local m = model(plot, "RoofGarden")
	local y = Y(4)
	box(plot, m, -36, -28, -8, -8, y, 0.4, nil, { Color = Color3.fromHex("#5BBF5E"), Material = Enum.Material.Grass })
	for _, p in { { -33, -25 }, { -26, -12 }, { -12, -24 }, { -18, -16 } } do
		cylinder(plot, m, p[1], y + 0.4, p[2], 2, 0.6, Color3.fromHex("#8C5A3C"))
		ball(plot, m, p[1], y + 3.4, p[2], 3.2, Color3.fromHex("#4FC46E"))
	end
end

function TowerKit.Satellite(plot)
	local m = model(plot, "Satellite")
	local y = Y(4)
	box(plot, m, -30, 0, -26, 4, y, 0.6, nil, solid({ Color = Theme.navy }))
	cylinder(plot, m, -28, y + 0.6, 2, 3.2, 0.8, Theme.metalBlue)
	local tilt = at(plot.cframe, -28, y + 5, 2) * CFrame.Angles(math.rad(35), math.rad(30), 0) -- dish faces up and toward the front
	local function disc(name: string, d: number, depth: number, offset: number, color: Color3)
		local p = part({ Name = name, Shape = Enum.PartType.Cylinder, Size = Vector3.new(depth, d, d), CFrame = tilt * CFrame.new(0, 0, offset) * CFrame.Angles(0, math.rad(90), 0), Color = color, CanCollide = false })
		p.Parent = m
	end
	disc("DishBack", 6.4, 0.3, -0.35, Theme.metalBlue)
	disc("Dish", 6, 0.3, -0.15, Theme.white)
	disc("DishInner", 3.6, 0.3, 0.0, Color3.fromHex("#DCE6F2"))
	local hornLocal = Vector3.new(0, 0, 3.2)
	for _, a in { 90, 210, 330 } do -- three struts from the dish rim, meeting at the feed horn
		local r = math.rad(a)
		local rim = Vector3.new(math.cos(r) * 2.6, math.sin(r) * 2.6, 0)
		local strut = part({ Name = "Strut", Size = Vector3.new(0.18, 0.18, (hornLocal - rim).Magnitude), Color = Theme.navy, CanCollide = false })
		strut.CFrame = tilt * CFrame.lookAt((rim + hornLocal) / 2, hornLocal)
		strut.Parent = m
	end
	local horn = part({ Name = "Horn", Shape = Enum.PartType.Ball, Size = Vector3.new(0.8, 0.8, 0.8), CFrame = tilt * CFrame.new(hornLocal), Color = Theme.coral, Material = Enum.Material.Neon, CanCollide = false })
	horn.Parent = m
end

function TowerKit.Telescope(plot)
	local m = model(plot, "Telescope")
	local y = Y(4)
	cylinder(plot, m, 0, y, -20, 3.2, 0.6, Theme.navy)
	local tube = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(5.5, 1.2, 1.2), CFrame = at(plot.cframe, 0.6, y + 4.4, -20.5) * CFrame.Angles(0, math.rad(90), math.rad(35)), Color = Theme.purple })
	tube.Parent = m
	ball(plot, m, 0, y + 3.4, -20, 1, Theme.amber)
end

function TowerKit.LandingPad(plot)
	local m = model(plot, "LandingPad")
	local y = Y(4)
	cylinder(plot, m, 0, y, 8, 0.1, 14, Theme.navy, { CanQuery = false })
	cylinder(plot, m, 0, y + 0.02, 8, 0.1, 12, Theme.amber, { CanQuery = false })
	cylinder(plot, m, 0, y + 0.04, 8, 0.1, 10.6, Theme.navy, { CanQuery = false })
	for _, s in { { -1.6, 0, 0.6, 5 }, { 1.6, 0, 0.6, 5 }, { 0, 0, 3.2, 0.6 } } do -- big "H"
		box(plot, m, s[1] - s[3] / 2, 8 + s[2] - s[4] / 2, s[1] + s[3] / 2, 8 + s[2] + s[4] / 2, y + 0.06, 0.06, nil, { Color = Theme.white, CanQuery = false })
	end
end

function TowerKit.NeonSign(plot)
	local m = model(plot, "NeonSign")
	local y = Y(4)
	for _, x in { -18, 18 } do
		box(plot, m, x, -HZ + 1.5, x, -HZ + 1.5, y, 8, 1, solid({ Color = Theme.navy }))
	end
	local cf = at(plot.cframe, 0, y + 12.5, -HZ + 1.5)
	part({ Name = "BoardBack", Size = Vector3.new(46, 15, 0.6), CFrame = cf * CFrame.new(0, 0, -0.8), Color = INK }).Parent = m
	part({ Name = "Board", Size = Vector3.new(45, 14, 0.6), CFrame = cf * CFrame.new(0, 0, -0.5), Color = Color3.fromHex("#2B4C8C") }).Parent = m
	-- Solid letters (neon bled the gaps shut and made them unreadable); the glow comes from bulbs.
	-- Bulbs sit in a frame clear of the letters (they used to cover the top and bottom rows).
	BuildingKit.blockWord(m, cf * CFrame.new(0, 2.6, 0), "BRAINROT", 0.8, Theme.amber, INK)
	BuildingKit.blockWord(m, cf * CFrame.new(0, -3.4, 0), "LAB", 0.6, Color3.new(1, 1, 1), INK)
	local i = 0
	local function bulb(x: number, y: number)
		i += 1
		part({ Name = "Bulb", Shape = Enum.PartType.Ball, Size = Vector3.new(0.9, 0.9, 0.9), CFrame = cf * CFrame.new(x, y, 0), Color = if i % 2 == 0 then Theme.amber else Color3.fromHex("#FFF3D6"), Material = Enum.Material.Neon, CanCollide = false }).Parent = m
	end
	for x = -21.5, 21.51, 2.15 do
		bulb(x, 6.5)
		bulb(x, -6.5)
	end
	for y = -4.3, 4.31, 2.15 do
		bulb(-21.5, y)
		bulb(21.5, y)
	end
end

function TowerKit.Fountain(plot)
	local m = model(plot, "Fountain")
	local y = Y(4)
	cylinder(plot, m, 14, y, 20, 1.2, 9, Theme.white, { CanCollide = true })
	cylinder(plot, m, 14, y + 0.3, 20, 1, 8, Color3.fromHex("#4FC8F0"), { Material = Enum.Material.Glass, Transparency = 0.3 })
	cylinder(plot, m, 14, y + 1.2, 20, 2.4, 1, Theme.white)
	ball(plot, m, 14, y + 4, 20, 1.6, Color3.fromHex("#9FE3F5"), { Material = Enum.Material.Glass, Transparency = 0.3 })
end

-- Capstone: a giant gold Tostolino on a navy plinth (the founding creature of the lab).
function TowerKit.GoldenStatue(plot)
	local m = model(plot, "GoldenStatue")
	local y = Y(4)
	local GOLD = Color3.fromHex("#B8860B") -- deep amber base; with Metal + reflectance it reads as gold, not yellow
	local SHINE = Color3.fromHex("#FFD36B")
	box(plot, m, 9.5, -8.5, 18.5, 0.5, y, 2, nil, solid({ Color = Theme.navy }))
	box(plot, m, 9.9, -8.1, 18.1, 0.1, y + 2, 0.3, nil, { Color = GOLD, Material = Enum.Material.Metal, Reflectance = 0.3 })
	local statue = Creatures.build("toastobot", at(plot.cframe, 14, y + 2.3, -4) * CFrame.Angles(0, math.pi, 0))
	statue:SetAttribute("CreatureId", nil) -- a statue: the creature animator must not pick it up
	statue.Name = "Statue"
	statue:ScaleTo(2.6)
	for _, d in statue:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local dark = d.Name == "Pupil" or d.Name == "Mouth" or d.Name == "Slot"
			local bright = d.Name == "AntennaBulb"
			d.Color = if dark then INK elseif bright then SHINE else GOLD
			d.Material = if dark then Enum.Material.SmoothPlastic elseif d.Name == "AntennaBulb" then Enum.Material.Neon else Enum.Material.Metal
			d.Reflectance = if dark then 0 else 0.15
		end
	end
	statue.Parent = m
	local glow = Instance.new("PointLight")
	glow.Color = SHINE
	glow.Range = 18
	glow.Brightness = 1.5
	glow.Parent = statue.PrimaryPart
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Color = ColorSequence.new(SHINE)
	sparkle.Rate = 4
	sparkle.Lifetime = NumberRange.new(1, 1.6)
	sparkle.Speed = NumberRange.new(1, 2)
	sparkle.SpreadAngle = Vector2.new(180, 180)
	sparkle.Size = NumberSequence.new(0.3, 0)
	sparkle.LightEmission = 1
	sparkle.Parent = statue.PrimaryPart
end

return TowerKit
