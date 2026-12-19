--!strict
-- Gray-box builders for non-machine purchases (spec §5, §8): amplifier gate, observation chambers,
-- entrance sign, walls, lighting/pipes, director's desk and the completion sign. Placeholder
-- geometry only; Phase 3 replaces the looks while keeping these entry points and anchors.

local ServerStorage = game:GetService("ServerStorage")
local Shared = game:GetService("ReplicatedStorage").Shared
local Layout = require(Shared.PlotLayout)
local Theme = require(Shared.ThemeConfig)
local Creatures = require(Shared.CreatureDefinitions)
local PlotBuilder = require(ServerStorage.Templates.PlotBuilder)

local part = PlotBuilder.part
local at = PlotBuilder.at

local BuildingKit = {}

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

-- Box between two local X/Z points (axis-aligned), height h starting at floor + y0.
local function box(plot, parent: Instance, x1: number, z1: number, x2: number, z2: number, y0: number, h: number, t: number, props: { [string]: any }?)
	local sx = math.max(math.abs(x2 - x1), t)
	local sz = math.max(math.abs(z2 - z1), t)
	local p = part({ Size = Vector3.new(sx, h, sz), CFrame = at(plot.cframe, (x1 + x2) / 2, y0 + h / 2, (z1 + z2) / 2) })
	for k, v in props or {} do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

-- Level 1 = Amplifier I (cyan scanner), level 2 = Amplifier II (purple, second ring).
function BuildingKit.amplifier(plot, level: number)
	local m = model(plot, "Amplifier")
	local x, z = Layout.conveyorX, Layout.amplifierZ
	for _, dx in { -3, 3 } do
		box(plot, m, x + dx, z, x + dx, z, 0, 6, 1.2, { Color = Theme.navy })
	end
	box(plot, m, x - 3.6, z, x + 3.6, z, 6, 1, 1.4, { Color = Theme.navy })
	box(plot, m, x - 2.4, z, x + 2.4, z, 5.4, 0.4, 0.6, { Color = if level >= 2 then Theme.purple else Theme.cyan, Material = Enum.Material.Neon })
	if level >= 2 then
		box(plot, m, x - 3.6, z - 1.2, x + 3.6, z - 1.2, 6, 0.6, 0.6, { Color = Theme.cyan, Material = Enum.Material.Neon })
		box(plot, m, x - 3.6, z + 1.2, x + 3.6, z + 1.2, 6, 0.6, 0.6, { Color = Theme.cyan, Material = Enum.Material.Neon })
	end
	m:SetAttribute("Level", level)
end

function BuildingKit.chamber(plot, speciesId: string)
	local species = Creatures[speciesId]
	local pos = Layout.chambers[speciesId]
	local size = Layout.chamberSize
	local m = model(plot, "Chamber_" .. speciesId)
	local base = box(plot, m, pos.X - size.X / 2, pos.Y - size.Z / 2, pos.X + size.X / 2, pos.Y + size.Z / 2, 0, 1, 1, { Color = Theme.navy, Name = "Base" })
	box(plot, m, pos.X - size.X / 2, pos.Y - size.Z / 2, pos.X + size.X / 2, pos.Y + size.Z / 2, 1, size.Y - 1, 1, {
		Name = "Shell", Color = Theme.white, Material = Enum.Material.Glass, Transparency = 0.75, CastShadow = false,
	})
	box(plot, m, pos.X - size.X / 2, pos.Y - size.Z / 2, pos.X + size.X / 2, pos.Y + size.Z / 2, size.Y, 0.4, 1, { Name = "Rim", Color = Theme.cyan, Material = Enum.Material.Neon })
	-- Placeholder creature: species-coloured body with two eyes facing the aisle (-X).
	local body = part({ Name = "CreaturePlaceholder", Size = Vector3.new(2, 3, 2), CFrame = at(plot.cframe, pos.X, 2.5, pos.Y), Color = Theme.hex(species.capsuleShell), CanCollide = false })
	body.Parent = m
	for _, dz in { -0.5, 0.5 } do
		part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.6, 0.6, 0.6), CFrame = body.CFrame * CFrame.new(-1, 0.8, dz), Color = Color3.new(1, 1, 1), CanCollide = false }).Parent = m
	end
	local _, label = PlotBuilder.billboard(base, 2, size.Y + 1.5)
	label.Text = species.name .. "\n" .. species.card
	m:SetAttribute("SpeciesId", speciesId)
end

function BuildingKit.EntranceSign(plot)
	local m = model(plot, "EntranceSign")
	local z = Layout.entrance.Y - 1
	for _, x in { -6, 6 } do
		box(plot, m, x, z, x, z, 0, 9, 1.4, { Color = Theme.white })
	end
	local beam = box(plot, m, -6.7, z, 6.7, z, 9, 2.6, 1.4, { Color = Theme.navy })
	box(plot, m, -6.7, z + 0.75, 6.7, z + 0.75, 8.8, 0.3, 0.2, { Color = Theme.cyan, Material = Enum.Material.Neon })
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Back -- +Z, facing the campus
	sg.PixelsPerStud = 30
	sg.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = "BRAINROT LAB"
	t.TextColor3 = Theme.amber
	t.TextScaled = true
	t.Font = Theme.font
	t.Parent = sg
	sg.Parent = beam
end

-- Low partial walls (camera-friendly), two back windows, front entrance opening x -22..26.
function BuildingKit.Walls(plot)
	local m = model(plot, "Walls")
	local h, hx, hz = 4, Layout.size.X / 2 - 0.5, Layout.size.Z / 2 - 0.5
	local wall = { Color = Theme.white }
	local glass = { Color = Theme.cyan, Material = Enum.Material.Glass, Transparency = 0.5 }
	box(plot, m, -hx, -hz, -23, -hz, 0, h, 1, wall)
	box(plot, m, -23, -hz, -17, -hz, 0, h, 1, glass)
	box(plot, m, -17, -hz, 17, -hz, 0, h, 1, wall)
	box(plot, m, 17, -hz, 23, -hz, 0, h, 1, glass)
	box(plot, m, 23, -hz, hx, -hz, 0, h, 1, wall)
	box(plot, m, -hx, -hz, -hx, 20, 0, h, 1, wall)
	box(plot, m, hx, -hz, hx, 20, 0, h, 1, wall)
	box(plot, m, -hx, hz, -22, hz, 0, h, 1, wall)
	box(plot, m, 26, hz, hx, hz, 0, h, 1, wall)
	-- navy cap trim
	box(plot, m, -hx, -hz, hx, -hz, h, 0.4, 1.2, { Color = Theme.navy })
end

function BuildingKit.LightingPipes(plot)
	local m = model(plot, "LightingPipes")
	local hz = Layout.size.Z / 2 - 1.5
	-- two pipes along the back wall
	for i, color in { Theme.metalBlue, Theme.purple } do
		local p = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(Layout.size.X - 4, 0.8, 0.8), CFrame = at(plot.cframe, 0, 4.6 + i * 1.1, -hz), Color = color })
		p.Parent = m
	end
	-- lamp posts between pads and machines, arms reaching over the belt
	for _, z in { -18, -2, 14 } do
		box(plot, m, -25.5, z, -25.5, z, 0, 11, 0.8, { Color = Theme.navy })
		box(plot, m, -25.5, z, -8, z, 11, 0.6, 0.6, { Color = Theme.navy })
		local lamp = box(plot, m, -11, z - 1.5, -5, z + 1.5, 10.2, 0.5, 0.5, { Color = Theme.white, Material = Enum.Material.Neon })
		local light = Instance.new("PointLight")
		light.Range = 18
		light.Brightness = 1.2
		light.Color = Theme.white
		light.Parent = lamp
	end
	-- cable duct beside the belt
	box(plot, m, -11, Layout.conveyorZ.from, -11, Layout.amplifierZ - 2, 0, 0.6, 1, { Color = Theme.metalBlue })
end

function BuildingKit.DirectorDesk(plot)
	local m = model(plot, "DirectorDesk")
	local d = Layout.desk
	box(plot, m, d.X - 4, d.Y - 1.5, d.X + 4, d.Y + 1.5, 0, 3, 1, { Color = Theme.white, Name = "Console" })
	box(plot, m, d.X - 4.2, d.Y - 1.7, d.X + 4.2, d.Y + 1.7, 3, 0.3, 1, { Color = Theme.navy })
	local screen = part({ Name = "Screen", Size = Vector3.new(5, 2.6, 0.3), CFrame = at(plot.cframe, d.X, 4.8, d.Y + 0.8) * CFrame.Angles(math.rad(-10), 0, 0), Color = Theme.cyan, Material = Enum.Material.Neon })
	screen.Parent = m
	for i, color in { Theme.green, Theme.purple, Theme.amber } do
		part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, 0.6, 0.6), CFrame = at(plot.cframe, d.X - 3.4 + i * 0.9, 3.9, d.Y - 0.8) * CFrame.Angles(0, 0, math.rad(90)), Color = color, Material = Enum.Material.Glass, Transparency = 0.3 }).Parent = m
	end
end

-- Completion sign above the desk; `celebrate` adds a short sparkle burst (only on the 15th purchase).
function BuildingKit.completion(plot, timeText: string?, celebrate: boolean)
	local m = model(plot, "CompletionSign")
	local d = Layout.desk
	local board = box(plot, m, d.X - 5, d.Y, d.X + 5, d.Y, 7.5, 3, 0.4, { Color = Theme.navy, CanCollide = false })
	local _, label = PlotBuilder.billboard(board, 2, 2.5)
	label.Text = "Laboratory Complete!" .. (if timeText then "\n" .. timeText else "")
	label.TextColor3 = Theme.amber
	if celebrate then
		local fx = Instance.new("ParticleEmitter")
		fx.Color = ColorSequence.new(Theme.amber, Theme.cyan)
		fx.Rate = 0
		fx.Lifetime = NumberRange.new(0.8, 1.4)
		fx.Speed = NumberRange.new(8, 14)
		fx.SpreadAngle = Vector2.new(60, 60)
		fx.Parent = board
		fx:Emit(60)
		task.delay(2, function()
			fx:Destroy()
		end)
	end
end

return BuildingKit
