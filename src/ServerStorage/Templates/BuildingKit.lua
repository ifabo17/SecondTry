--!strict
-- Builders for non-machine purchases (spec §5, §8): amplifier gate, observation chambers,
-- entrance sign, walls, lighting/pipes, director's desk and the completion sign.

local ServerStorage = game:GetService("ServerStorage")
local Shared = game:GetService("ReplicatedStorage").Shared
local Layout = require(Shared.PlotLayout)
local Theme = require(Shared.ThemeConfig)
local PlotBuilder = require(ServerStorage.Templates.PlotBuilder)
local LabKit = require(ServerStorage.Templates.Art.LabKit)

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

-- Level 1 = Amplifier I (cyan gate), level 2 = Amplifier II (purple, extra rings).
function BuildingKit.amplifier(plot, level: number)
	local old = plot.purchasedFolder:FindFirstChild("Amplifier")
	if old then
		old:Destroy()
	end
	local m = LabKit.amplifier(at(plot.cframe, Layout.conveyorX, 0, Layout.amplifierZ), level)
	m.Name = "Amplifier"
	m.Parent = plot.purchasedFolder
end

function BuildingKit.chamber(plot, speciesId: string)
	local name = "Chamber_" .. speciesId
	local old = plot.purchasedFolder:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local pos = Layout.chambers[speciesId]
	local m = LabKit.chamber(at(plot.cframe, pos.X, 0, pos.Y), speciesId)
	m.Name = name
	m:SetAttribute("SpeciesId", speciesId)
	m.Parent = plot.purchasedFolder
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
	local wall = { Color = Color3.fromHex("#D9E8F8"), CanCollide = true }
	local cap = { Color = Theme.navy }
	local segments = {
		{ -hx, -hz, -23, -hz }, { -17, -hz, 17, -hz }, { 23, -hz, hx, -hz },
		{ -hx, -hz, -hx, 20 }, { hx, -hz, hx, 20 }, { -hx, hz, -22, hz }, { 26, hz, hx, hz },
	}
	for _, sg in segments do
		box(plot, m, sg[1], sg[2], sg[3], sg[4], 0, h, 1, wall)
		box(plot, m, sg[1], sg[2], sg[3], sg[4], h, 0.4, 1.3, cap)
	end
	for _, wx in { -20, 20 } do -- framed windows in the back wall
		box(plot, m, wx - 3, -hz, wx + 3, -hz, 0, 1.2, 1, wall)
		box(plot, m, wx - 3, -hz, wx + 3, -hz, 1.2, h - 1.2, 0.3, { Color = Color3.fromHex("#9FE3F5"), Material = Enum.Material.Glass, Transparency = 0.45, CanCollide = true })
		box(plot, m, wx - 3, -hz, wx + 3, -hz, h, 0.4, 1.3, cap)
		for _, fx in { wx - 3, wx + 3 } do
			box(plot, m, fx, -hz, fx, -hz, 0, h, 1.2, cap)
		end
	end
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
		box(plot, m, -11.3, z - 1.8, -4.7, z + 1.8, 10.6, 0.5, 0.5, { Color = Theme.navy })
		local lamp = box(plot, m, -11, z - 1.5, -5, z + 1.5, 10.35, 0.25, 0.25, { Color = Color3.fromHex("#FFF3D6"), Material = Enum.Material.Neon, Transparency = 0.35 })
		local light = Instance.new("PointLight")
		light.Range = 14
		light.Brightness = 0.6
		light.Color = Color3.fromHex("#FFF3D6")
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
