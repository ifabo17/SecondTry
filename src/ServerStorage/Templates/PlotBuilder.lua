--!strict
-- Builds the gray-box plot template procedurally from PlotLayout (Phase 1 placeholder geometry).
-- No scripts are placed inside models. Phase 3 swaps these builders for the approved art kit.

local Shared = game:GetService("ReplicatedStorage").Shared
local Layout = require(Shared.PlotLayout)
local Theme = require(Shared.ThemeConfig)
local Upgrades = require(Shared.UpgradeDefinitions)
local Machines = require(Shared.MachineDefinitions)
local Creatures = require(Shared.CreatureDefinitions)
local Config = require(Shared.GameConfig)

local PlotBuilder = {}

local function part(props: { [string]: any }): BasePart
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in props do
		(p :: any)[k] = v
	end
	return p
end

-- Local plot coordinates -> world. y is height above the floor top.
function PlotBuilder.at(cf: CFrame, x: number, y: number, z: number): CFrame
	return cf * CFrame.new(x, Layout.size.Y / 2 + y, z)
end

local function billboard(adornee: BasePart, lines: number, offsetY: number): (BillboardGui, TextLabel)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(8, 1.4 * lines)
	gui.StudsOffsetWorldSpace = Vector3.new(0, offsetY, 0)
	gui.MaxDistance = 80
	gui.LightInfluence = 0
	gui.Adornee = adornee
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Theme.navy
	label.BackgroundTransparency = 0.15
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Font = Theme.font
	label.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.2, 0)
	corner.Parent = label
	gui.Parent = adornee
	return gui, label
end

local function formatCash(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return "$" .. out:gsub("^,", "")
end
PlotBuilder.formatCash = formatCash
PlotBuilder.part = part
PlotBuilder.billboard = billboard

local function makePad(cf: CFrame, size: Vector3, color: Color3, text: string, parent: Instance, name: string): (BasePart, TextLabel)
	local pad = part({ Name = name, Size = size, CFrame = cf, Color = color, Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CanTouch = false })
	local _, label = billboard(pad, 2, 3)
	label.Text = text
	pad.Parent = parent
	return pad, label
end

function PlotBuilder.build(name: string, cf: CFrame, parent: Instance)
	local model = Instance.new("Model")
	model.Name = name
	local static = Instance.new("Folder")
	static.Name = "Static"
	static.Parent = model
	local purchased = Instance.new("Folder")
	purchased.Name = "Purchased"
	purchased.Parent = model
	local padFolder = Instance.new("Folder")
	padFolder.Name = "Pads"
	padFolder.Parent = model

	local floor = part({ Name = "Floor", Size = Layout.size, CFrame = cf, Color = Theme.white })
	floor.Parent = static
	model.PrimaryPart = floor
	-- navy border strip
	part({ Name = "Border", Size = Vector3.new(Layout.size.X + 2, Layout.size.Y - 0.1, Layout.size.Z + 2), CFrame = cf * CFrame.new(0, -0.1, 0), Color = Theme.navy }).Parent = static

	-- conveyor frame (inactive until P01)
	local len = Layout.conveyorZ.to - Layout.conveyorZ.from
	local belt = part({
		Name = "Conveyor",
		Size = Vector3.new(Layout.conveyorWidth, 1, len),
		CFrame = PlotBuilder.at(cf, Layout.conveyorX, 0.5, (Layout.conveyorZ.from + Layout.conveyorZ.to) / 2),
		Color = Color3.fromRGB(90, 96, 110),
	})
	belt.Parent = static

	-- collector
	local collector = part({ Name = "Collector", Size = Vector3.new(6, 5, 4), CFrame = PlotBuilder.at(cf, Layout.collector.X, 2.5, Layout.collector.Y + 1), Color = Theme.navy })
	collector.Parent = static
	part({ Name = "CollectorCore", Size = Vector3.new(3, 3, 0.4), CFrame = collector.CFrame * CFrame.new(0, 0.5, -2.1), Color = Theme.cyan, Material = Enum.Material.Neon, Transparency = 0.3 }).Parent = static

	-- owner sign
	local sign = part({ Name = "OwnerSign", Size = Vector3.new(14, 4, 0.6), CFrame = PlotBuilder.at(cf, Layout.ownerSign.X, 4, Layout.ownerSign.Y) * CFrame.Angles(0, math.pi, 0), Color = Theme.navy })
	sign.Parent = static
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.LightInfluence = 0
	sg.PixelsPerStud = 40
	local signLabel = Instance.new("TextLabel")
	signLabel.Size = UDim2.fromScale(1, 1)
	signLabel.BackgroundTransparency = 1
	signLabel.TextColor3 = Color3.new(1, 1, 1)
	signLabel.TextScaled = true
	signLabel.Font = Theme.font
	signLabel.Text = "Available Lab"
	signLabel.Parent = sg
	sg.Parent = sign

	local claimPad, claimLabel = makePad(PlotBuilder.at(cf, Layout.claimPad.X, 0.2, Layout.claimPad.Y), Layout.claimPadSize, Theme.amber, "CLAIM LAB", padFolder, "ClaimPad")
	claimLabel.TextColor3 = Theme.amber
	local cashPad, cashLabel = makePad(PlotBuilder.at(cf, Layout.cashPad.X, 0.2, Layout.cashPad.Y), Layout.cashPadSize, Theme.green, "COLLECT CASH", padFolder, "CashPad")
	cashPad.Parent = nil -- shown only once owned

	local pads: { [string]: BasePart } = {}
	local padLabels: { [string]: TextLabel } = {}
	for _, u in Upgrades.list do
		local pos = Layout.pads[u.id]
		if Config.ENABLED_UPGRADES[u.id] and pos then
			local priceText = if u.cost == 0 then "FREE" else formatCash(u.cost)
			local pad, label = makePad(PlotBuilder.at(cf, pos.X, 0.2, pos.Y), Layout.padSize, Theme.green, u.padLabel .. "\n" .. priceText, padFolder, "Pad_" .. u.id)
			pad.Parent = nil -- revealed by PlotService.refreshPads
			pads[u.id] = pad
			padLabels[u.id] = label
		end
	end

	model.Parent = parent
	return {
		name = name,
		model = model,
		cframe = cf,
		purchasedFolder = purchased,
		padFolder = padFolder,
		conveyor = belt,
		claimPad = claimPad,
		cashPad = cashPad,
		cashLabel = cashLabel,
		signLabel = signLabel,
		pads = pads,
		padLabels = padLabels,
		owner = nil :: Player?,
	}
end

-- Gray-box machine: species-coloured block, glowing window, cyan trim for Mk. II.
function PlotBuilder.buildMachine(plot, machineId: string): Model
	local def = Machines.byId[machineId]
	local species = Creatures[def.speciesId]
	local pos = Layout.machines[machineId]
	local m = Instance.new("Model")
	m.Name = machineId
	local size = Layout.machineSize
	local body = part({ Name = "Body", Size = size, CFrame = PlotBuilder.at(plot.cframe, pos.X, size.Y / 2, pos.Y), Color = Theme.hex(species.capsuleShell) })
	body.Parent = m
	m.PrimaryPart = body
	part({ Name = "Window", Size = Vector3.new(0.3, 2.5, 3), CFrame = body.CFrame * CFrame.new(size.X / 2 + 0.1, 0.8, 0), Color = Theme.hex(species.capsuleCore), Material = Enum.Material.Neon }).Parent = m
	-- output chute toward the belt (+X side)
	part({ Name = "Output", Size = Vector3.new(4, 1, 1.6), CFrame = PlotBuilder.at(plot.cframe, pos.X + size.X / 2 + 2, 2.2, pos.Y), Color = Theme.metalBlue }).Parent = m
	if def.mark == 2 then
		part({ Name = "Mk2Trim", Size = Vector3.new(size.X + 0.4, 0.6, size.Z + 0.4), CFrame = body.CFrame * CFrame.new(0, size.Y / 2, 0), Color = Theme.cyan, Material = Enum.Material.Neon }).Parent = m
	end
	m:SetAttribute("MachineId", machineId)
	m:SetAttribute("SpeciesId", def.speciesId)
	m.Parent = plot.purchasedFolder
	return m
end

function PlotBuilder.setConveyorActive(plot, active: boolean)
	plot.conveyor.Color = if active then Theme.metalBlue else Color3.fromRGB(90, 96, 110)
end

-- Restore the unclaimed template without rebuilding static geometry.
function PlotBuilder.reset(plot)
	plot.purchasedFolder:ClearAllChildren()
	for _, pad in plot.pads do
		pad.Parent = nil
	end
	plot.cashPad.Parent = nil
	plot.cashLabel.Text = "COLLECT CASH"
	plot.cashPad.Transparency = 0.5
	plot.claimPad.Parent = plot.padFolder
	plot.signLabel.Text = "Available Lab"
	PlotBuilder.setConveyorActive(plot, false)
end

return PlotBuilder
