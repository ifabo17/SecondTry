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
	local m = LabKit.chamber(at(plot.cframe, pos.X, Layout.y(pos.Y), pos.Z), speciesId)
	m.Name = name
	m:SetAttribute("SpeciesId", speciesId)
	m.Parent = plot.purchasedFolder
end

-- Chunky 5x7 block letters, built from parts (no flat text) so the sign reads as a built object.
local GLYPHS: { [string]: { string } } = {
	B = { "11110", "10001", "10001", "11110", "10001", "10001", "11110" },
	R = { "11110", "10001", "10001", "11110", "10100", "10010", "10001" },
	A = { "01110", "10001", "10001", "11111", "10001", "10001", "10001" },
	I = { "11111", "00100", "00100", "00100", "00100", "00100", "11111" },
	N = { "10001", "11001", "10101", "10011", "10001", "10001", "10001" },
	O = { "01110", "10001", "10001", "10001", "10001", "10001", "01110" },
	T = { "11111", "00100", "00100", "00100", "00100", "00100", "00100" },
	L = { "10000", "10000", "10000", "10000", "10000", "10000", "11111" },
}

-- Raised letters facing +Z: a bright face block plus a dark offset slab behind it (cartoon outline).
-- Horizontal runs are merged into one part, so a word costs about 6 parts per letter.
function BuildingKit.blockWord(parent: Instance, cf: CFrame, word: string, voxel: number, face: Color3, ink: Color3)
	local letterW = 5 * voxel
	local total = #word * letterW + (#word - 1) * voxel
	local x0 = -total / 2
	for i = 1, #word do
		local glyph = GLYPHS[word:sub(i, i)]
		if glyph then
			local lx = x0 + (i - 1) * (letterW + voxel)
			for row, bits in glyph do
				local y = (4 - row) * voxel -- row 4 is the middle line
				local col = 1
				while col <= 5 do
					if bits:sub(col, col) == "1" then
						local run = col
						while run < 5 and bits:sub(run + 1, run + 1) == "1" do
							run += 1
						end
						local w = (run - col + 1) * voxel
						local cx = lx + (col - 1) * voxel + w / 2
						part({ Name = "Letter", Size = Vector3.new(w, voxel, voxel * 0.9), CFrame = cf * CFrame.new(cx, y, voxel * 0.45), Color = face, CanCollide = false }).Parent = parent
						part({ Name = "LetterInk", Size = Vector3.new(w + voxel * 0.5, voxel * 1.5, voxel * 0.5), CFrame = cf * CFrame.new(cx + voxel * 0.12, y - voxel * 0.12, -voxel * 0.1), Color = ink, CanCollide = false }).Parent = parent
						col = run + 1
					else
						col += 1
					end
				end
			end
		end
	end
	return total
end

-- Entrance arch over the path: two striped posts, a riveted board ringed with marquee bulbs, block
-- letters and a little Tostolino-style toast antenna on top. Built from parts only.
function BuildingKit.EntranceSign(plot)
	local m = model(plot, "EntranceSign")
	local z = Layout.size.Z / 2 + 5
	local ink = Color3.fromHex("#0E1524")
	for _, x in { -11.5, 11.5 } do
		box(plot, m, x, z, x, z, -1.2, 17.4, 1.6, { Color = Theme.navy, CanCollide = true })
		for y = 0.5, 15, 3 do -- hazard stripes
			box(plot, m, x, z, x, z, y, 1.4, 1.75, { Color = Theme.amber })
		end
		part({ Shape = Enum.PartType.Ball, Size = Vector3.new(2.4, 2.4, 2.4), CFrame = at(plot.cframe, x, 16.8, z), Color = Theme.coral }).Parent = m
	end
	local bcf = at(plot.cframe, 0, 12, z) -- board centre, facing +Z
	part({ Name = "BoardBack", Size = Vector3.new(22.4, 9.4, 0.8), CFrame = bcf * CFrame.new(0, 0, -0.5), Color = ink }).Parent = m
	part({ Name = "Board", Size = Vector3.new(21.6, 8.6, 0.6), CFrame = bcf * CFrame.new(0, 0, -0.2), Color = Color3.fromHex("#2B4C8C") }).Parent = m
	-- marquee bulbs around the board, alternating warm white and amber
	local i = 0
	local function bulb(x: number, y: number)
		i += 1
		part({ Name = "Bulb", Shape = Enum.PartType.Ball, Size = Vector3.new(0.55, 0.55, 0.55), CFrame = bcf * CFrame.new(x, y, 0.2), Color = if i % 2 == 0 then Theme.amber else Color3.fromHex("#FFF3D6"), Material = Enum.Material.Neon, CanCollide = false }).Parent = m
	end
	for x = -10.2, 10.21, 1.2 do
		bulb(x, 3.9)
		bulb(x, -3.9)
	end
	for y = -2.75, 2.76, 1.1 do
		bulb(-10.4, y)
		bulb(10.4, y)
	end
	BuildingKit.blockWord(m, bcf * CFrame.new(0, 1.6, 0.1), "BRAINROT", 0.38, Theme.amber, ink)
	BuildingKit.blockWord(m, bcf * CFrame.new(0, -1.9, 0.1), "LAB", 0.38, Color3.new(1, 1, 1), ink)
	-- toast with antenna on the board's top edge
	part({ Name = "Toast", Size = Vector3.new(2.6, 2.2, 0.9), CFrame = bcf * CFrame.new(0, 5.3, -0.3), Color = Color3.fromHex("#E3A94B") }).Parent = m
	part({ Name = "ToastCrust", Size = Vector3.new(2.9, 0.5, 1.0), CFrame = bcf * CFrame.new(0, 6.5, -0.3), Color = Color3.fromHex("#A96435") }).Parent = m
	part({ Name = "Antenna", Size = Vector3.new(0.2, 1.4, 0.2), CFrame = bcf * CFrame.new(0.6, 7.4, -0.3), Color = ink }).Parent = m
	part({ Name = "AntennaTip", Shape = Enum.PartType.Ball, Size = Vector3.new(0.6, 0.6, 0.6), CFrame = bcf * CFrame.new(0.6, 8.2, -0.3), Color = Theme.coral, Material = Enum.Material.Neon }).Parent = m
	for _, dx in { -0.55, 0.55 } do
		part({ Name = "Eye", Shape = Enum.PartType.Ball, Size = Vector3.new(0.5, 0.5, 0.5), CFrame = bcf * CFrame.new(dx, 5.4, 0.2), Color = ink }).Parent = m
	end
end

-- Front wall with the entrance gap (x -22..26).
function BuildingKit.FrontWalls(plot)
	local m = model(plot, "FrontWalls")
	local h, hx, hz = 4, Layout.size.X / 2 - 0.5, Layout.size.Z / 2 - 0.5
	for _, sg in { { -hx, hz, -22, hz }, { 26, hz, hx, hz } } do
		box(plot, m, sg[1], sg[2], sg[3], sg[4], 0, h, 1, { Color = Color3.fromHex("#D9E8F8"), CanCollide = true })
		box(plot, m, sg[1], sg[2], sg[3], sg[4], h, 0.4, 1.3, { Color = Theme.navy })
	end
end

-- Low side and back walls (camera-friendly) with two framed back windows.
function BuildingKit.SideWalls(plot)
	local m = model(plot, "SideWalls")
	local h, hx, hz = 4, Layout.size.X / 2 - 0.5, Layout.size.Z / 2 - 0.5
	local wall = { Color = Color3.fromHex("#D9E8F8"), CanCollide = true }
	local cap = { Color = Theme.navy }
	local segments = { { -hx, -hz, -23, -hz }, { -17, -hz, 17, -hz }, { 23, -hz, hx, -hz }, { -hx, -hz, -hx, hz }, { hx, -hz, hx, hz } }
	for _, sg in segments do
		box(plot, m, sg[1], sg[2], sg[3], sg[4], 0, h, 1, wall)
		box(plot, m, sg[1], sg[2], sg[3], sg[4], h, 0.4, 1.3, cap)
	end
	for _, wx in { -20, 20 } do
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

local function desk(plot, name: string, d: Vector2, y: number)
	local m = model(plot, name)
	box(plot, m, d.X - 4, d.Y - 1.5, d.X + 4, d.Y + 1.5, y, 3, 1, { Color = Theme.white, Name = "Console", CanCollide = true })
	box(plot, m, d.X - 4.2, d.Y - 1.7, d.X + 4.2, d.Y + 1.7, y + 3, 0.3, 1, { Color = Theme.navy })
	local screen = part({ Name = "Screen", Size = Vector3.new(5, 2.6, 0.3), CFrame = at(plot.cframe, d.X, y + 4.8, d.Y + 0.8) * CFrame.Angles(math.rad(-10), 0, 0), Color = Theme.cyan, Material = Enum.Material.Neon })
	screen.Parent = m
	for i, color in { Theme.green, Theme.purple, Theme.amber } do
		part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, 0.6, 0.6), CFrame = at(plot.cframe, d.X - 3.4 + i * 0.9, y + 3.9, d.Y - 0.8) * CFrame.Angles(0, 0, math.rad(90)), Color = color, Material = Enum.Material.Glass, Transparency = 0.3 }).Parent = m
	end
	return m
end

function BuildingKit.ReceptionDesk(plot)
	desk(plot, "ReceptionDesk", Layout.desk, 0)
end

function BuildingKit.DirectorDesk(plot)
	desk(plot, "DirectorDesk", Layout.directorDesk, Layout.y(3))
end

-- Completion sign above the reception desk; `celebrate` adds a sparkle burst (only on the final purchase).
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
