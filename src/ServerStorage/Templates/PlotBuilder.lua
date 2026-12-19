--!strict
-- Builds the plot template procedurally from PlotLayout, using the approved art kit (Templates.Art).
-- No scripts are placed inside models.

local Shared = game:GetService("ReplicatedStorage").Shared
local Layout = require(Shared.PlotLayout)
local Theme = require(Shared.ThemeConfig)
local Upgrades = require(Shared.UpgradeDefinitions)
local Machines = require(Shared.MachineDefinitions)
local Config = require(Shared.GameConfig)
local LabKit = require(script.Parent.Art.LabKit)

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

	-- entrance ramp from the campus ground up to the floor (tall edge toward the plot)
	local ramp = Instance.new("WedgePart")
	ramp.Name = "EntranceRamp"
	ramp.Anchored = true
	ramp.Size = Vector3.new(14, Layout.size.Y + 0.1, 3)
	ramp.CFrame = cf * CFrame.new(0, -0.05, Layout.size.Z / 2 + 2.5) * CFrame.Angles(0, math.pi, 0)
	ramp.Color = Theme.navy
	ramp.Material = Enum.Material.SmoothPlastic
	ramp.Parent = static

	-- conveyor kit (inactive until P01; slats are animated by the client)
	local len = Layout.conveyorZ.to - Layout.conveyorZ.from
	local kit, belt, chevrons = LabKit.conveyor(PlotBuilder.at(cf, Layout.conveyorX, 0, (Layout.conveyorZ.from + Layout.conveyorZ.to) / 2), len, Layout.conveyorWidth)
	kit.Parent = static

	-- collector
	LabKit.collector(PlotBuilder.at(cf, Layout.collector.X, 0, Layout.collector.Y + 1)).Parent = static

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
		chevrons = chevrons,
		claimPad = claimPad,
		cashPad = cashPad,
		cashLabel = cashLabel,
		signLabel = signLabel,
		pads = pads,
		padLabels = padLabels,
		owner = nil :: Player?,
	}
end

function PlotBuilder.buildMachine(plot, machineId: string): Model
	local def = Machines.byId[machineId]
	local pos = Layout.machines[machineId]
	local m = LabKit.machine(PlotBuilder.at(plot.cframe, pos.X, 0, pos.Y), def.speciesId, def.mark)
	m.Name = machineId
	m:SetAttribute("MachineId", machineId)
	m:SetAttribute("SpeciesId", def.speciesId)
	m.Parent = plot.purchasedFolder
	return m
end

function PlotBuilder.setConveyorActive(plot, active: boolean)
	plot.conveyor:SetAttribute("Active", active)
	for _, c in plot.chevrons do
		c.Color = if active then Theme.cyan else Color3.fromHex("#6B7A94")
		c.Material = if active then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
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
