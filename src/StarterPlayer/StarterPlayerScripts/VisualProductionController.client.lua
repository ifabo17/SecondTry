--!strict
-- Cosmetic only (spec §4, §8): capsules travel machine -> belt -> collector, animated belt slats,
-- collector pulse, floating "+$N", and a short build-in effect when an upgrade is bought.
-- Never affects money. Pooled, capped, no collision/touch/query.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("PlotLayout"))
local Machines = require(Shared.MachineDefinitions)
local Creatures = require(Shared.CreatureDefinitions)
local Upgrades = require(Shared.UpgradeDefinitions)
local Theme = require(Shared.ThemeConfig)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local MAX_CAPSULES = 24
local BELT_SPEED = 12 -- studs per second, shared by capsules and slats
local SLAT_SPACING = 3
local OUTPUT_X = 4.8 -- machine chute tip, relative to machine centre (see LabKit.machine)

local plotName: string? = nil
local container = Instance.new("Folder")
container.Name = "LocalVisuals"
container.Parent = workspace

local function floorCFrame(): CFrame?
	local plots = workspace:FindFirstChild("ActivePlots")
	local plot = plotName and plots and plots:FindFirstChild(plotName)
	local floor = plot and (plot :: Model).PrimaryPart
	return floor and floor.CFrame
end

local function at(cf: CFrame, x: number, y: number, z: number): Vector3
	return (cf * CFrame.new(x, Layout.size.Y / 2 + y, z)).Position
end

local function cosmetic(p: BasePart)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
end

---------------------------------------------------------------------------------------------------
-- Capsules: translucent shell + glowing core, one reusable pair per capsule.
---------------------------------------------------------------------------------------------------
type Capsule = { shell: BasePart, core: BasePart }
local pool: { Capsule } = {}
local active = 0

local function newCapsule(): Capsule
	local shell = Instance.new("Part")
	shell.Shape = Enum.PartType.Ball
	shell.Size = Vector3.new(1.3, 1.3, 1.3)
	shell.Material = Enum.Material.Glass
	shell.Transparency = 0.45
	cosmetic(shell)
	local core = Instance.new("Part")
	core.Shape = Enum.PartType.Ball
	core.Size = Vector3.new(0.7, 0.7, 0.7)
	core.Material = Enum.Material.Neon
	cosmetic(core)
	return { shell = shell, core = core }
end

local function moveCapsule(c: Capsule, to: Vector3, seconds: number, style: Enum.EasingStyle): Tween
	local info = TweenInfo.new(seconds, style)
	TweenService:Create(c.core, info, { Position = to }):Play()
	local t = TweenService:Create(c.shell, info, { Position = to })
	t:Play()
	return t
end

local function hasPurchased(name: string): boolean
	local plots = workspace:FindFirstChild("ActivePlots")
	local plot = plotName and plots and plots:FindFirstChild(plotName)
	local purchased = plot and plot:FindFirstChild("Purchased")
	return purchased ~= nil and purchased:FindFirstChild(name) ~= nil
end

-- Route: chute -> own floor's belt -> belt end. Upper floors then drop through their tube onto the belt
-- below (floor 3 tube comes with the slab, floor 2 tube is the Drop Tube button) and continue down.
local function route(cf: CFrame, floor: number, z: number): { { pos: Vector3, speed: number? } }
	local points = {}
	local f, entryZ = floor, z
	while true do
		local y = Layout.y(f)
		local belt = Layout.belts[f]
		table.insert(points, { pos = at(cf, Layout.conveyorX, y + 1.7, entryZ) })
		table.insert(points, { pos = at(cf, Layout.conveyorX, y + 1.7, belt.to), speed = BELT_SPEED })
		local tubeZ = belt.to + 2
		local hasTube = if f == 3 then true elseif f == 2 then hasPurchased("DropTube") else false
		if f == 1 or not hasTube then
			break
		end
		table.insert(points, { pos = at(cf, Layout.conveyorX, y + 1.7, tubeZ), speed = BELT_SPEED })
		f -= 1
		entryZ = tubeZ
		table.insert(points, { pos = at(cf, Layout.conveyorX, Layout.y(f) + 1.7, entryZ), speed = 28 })
	end
	return points
end

local function spawnCapsule(machineId: string)
	local cf = floorCFrame()
	local def = Machines.byId[machineId]
	local pos = Layout.machines[machineId]
	if not cf or not def or not pos or active >= MAX_CAPSULES then
		return
	end
	local c = table.remove(pool) or newCapsule()
	local species = Creatures[def.speciesId]
	c.shell.Color = Theme.hex(species.capsuleShell)
	c.core.Color = Theme.hex(species.capsuleCore)
	local start = at(cf, pos.X + OUTPUT_X, Layout.y(pos.Y) + 2.2, pos.Z)
	c.shell.Position, c.core.Position = start, start
	c.shell.Parent, c.core.Parent = container, container
	active += 1
	local points = route(cf, pos.Y, pos.Z)
	local i = 0
	local function nextLeg()
		i += 1
		local p = points[i]
		if not p then
			c.shell.Parent, c.core.Parent = nil, nil
			active -= 1
			table.insert(pool, c)
			return
		end
		local from = c.shell.Position
		local seconds = if p.speed then math.max((p.pos - from).Magnitude / p.speed, 0.05) else 0.35
		local style = if p.speed then Enum.EasingStyle.Linear else Enum.EasingStyle.Quad
		moveCapsule(c, p.pos, seconds, style).Completed:Once(nextLeg)
	end
	nextLeg()
end

---------------------------------------------------------------------------------------------------
-- Belt slats (only while the owner's conveyor is active) and collector pulse.
---------------------------------------------------------------------------------------------------
local slats: { BasePart } = {}
local slatOffset = 0

local function ensureSlats(count: number)
	while #slats < count do
		local s = Instance.new("Part")
		s.Size = Vector3.new(Layout.conveyorWidth - 0.4, 0.08, 0.35)
		s.Color = Color3.fromHex("#4A5D80")
		s.Material = Enum.Material.SmoothPlastic
		cosmetic(s)
		table.insert(slats, s)
	end
end

RunService.RenderStepped:Connect(function(dt)
	local cf = floorCFrame()
	local plots = workspace:FindFirstChild("ActivePlots")
	local plot = plotName and plots and plots:FindFirstChild(plotName)
	local belt = plot and plot:FindFirstChild("Static") and (plot :: any).Static:FindFirstChild("Conveyor", true)
	local running = cf ~= nil and belt ~= nil and (belt :: Instance):GetAttribute("Active") == true
	local len = Layout.conveyorZ.to - Layout.conveyorZ.from
	local count = math.floor(len / SLAT_SPACING)
	ensureSlats(count)
	if not running then
		for _, s in slats do
			s.Parent = nil
		end
		return
	end
	slatOffset = (slatOffset + dt * BELT_SPEED) % SLAT_SPACING
	local parts, cframes = {}, {}
	for i = 1, count do
		local z = Layout.conveyorZ.from + (i - 1) * SLAT_SPACING + slatOffset
		local s = slats[i]
		s.Parent = container
		table.insert(parts, s)
		table.insert(cframes, (cf :: CFrame) * CFrame.new(Layout.conveyorX, Layout.size.Y / 2 + 1.04, z))
	end
	workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end)

local function pulseCollector()
	local plots = workspace:FindFirstChild("ActivePlots")
	local plot = plotName and plots and plots:FindFirstChild(plotName)
	local collector = plot and plot:FindFirstChild("Collector", true)
	local core = collector and collector:FindFirstChild("Core") :: BasePart?
	if core then
		core.Transparency = 0
		TweenService:Create(core, TweenInfo.new(0.5), { Transparency = 0.25 }):Play()
	end
end

local function floatText(text: string)
	local cf = floorCFrame()
	if not cf then
		return
	end
	local anchor = Instance.new("Part")
	cosmetic(anchor)
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Position = at(cf, Layout.collector.X, 6.5, Layout.collector.Y + 1)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(4, 1.5)
	gui.LightInfluence = 0
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Theme.amber
	label.TextStrokeTransparency = 0.2
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.Parent = gui
	anchor.Parent = container
	TweenService:Create(anchor, TweenInfo.new(1.2), { Position = anchor.Position + Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(1.2), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(1.3, function()
		anchor:Destroy()
	end)
end

---------------------------------------------------------------------------------------------------
-- Build-in: the purchased model rises 2 studs into place over 0.4 s, plus one sparkle burst.
---------------------------------------------------------------------------------------------------
local function modelNameFor(upgradeId: string): string?
	local def = Upgrades.byId[upgradeId]
	if not def then
		return nil
	end
	if def.effect == "machine" or def.effect == "decor" then
		return def.target
	elseif def.effect == "chamber" then
		return "Chamber_" .. (def.target :: string)
	elseif def.effect == "multiplier" then
		return "Amplifier"
	end
	return nil
end

local function buildIn(upgradeId: string)
	local plots = workspace:FindFirstChild("ActivePlots")
	local plot = plotName and plots and plots:FindFirstChild(plotName)
	local purchased = plot and plot:FindFirstChild("Purchased")
	local name = modelNameFor(upgradeId)
	if not purchased or not name then
		return
	end
	local model = purchased:WaitForChild(name, 3) :: Model?
	if not model then
		return
	end
	-- Big models replicate in pieces. Only slide once every part has arrived (server sets PartCount);
	-- moving a half-loaded model left late parts offset by the slide (roof sign bug, Phase 3c).
	local expected = model:GetAttribute("PartCount") :: number?
	local function loaded(): number
		local n = 0
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				n += 1
			end
		end
		return n
	end
	local waited = 0
	while expected and loaded() < expected and waited < 2 do
		waited += task.wait(0.1)
	end
	if not expected or loaded() < expected then
		return -- skip the slide rather than risk misplacing parts
	end
	local target = model:GetPivot()
	local value = Instance.new("NumberValue")
	value.Value = -2
	local conn = value.Changed:Connect(function(v)
		if model.Parent then
			model:PivotTo(target * CFrame.new(0, v, 0))
		end
	end)
	model:PivotTo(target * CFrame.new(0, -2, 0))
	local tween = TweenService:Create(value, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Value = 0 })
	tween.Completed:Once(function()
		conn:Disconnect()
		value:Destroy()
		if model.Parent then
			model:PivotTo(target)
		end
	end)
	tween:Play()
	local spark = Instance.new("Part")
	cosmetic(spark)
	spark.Transparency = 1
	spark.Size = Vector3.new(1, 1, 1)
	spark.Position = target.Position + Vector3.new(0, 3, 0)
	local fx = Instance.new("ParticleEmitter")
	fx.Rate = 0
	fx.Color = ColorSequence.new(Theme.amber, Theme.cyan)
	fx.Lifetime = NumberRange.new(0.5, 0.8)
	fx.Speed = NumberRange.new(6, 10)
	fx.SpreadAngle = Vector2.new(180, 180)
	fx.Size = NumberSequence.new(0.35, 0)
	fx.Parent = spark
	spark.Parent = container
	fx:Emit(24)
	task.delay(1, function()
		spark:Destroy()
	end)
end

Remotes:WaitForChild("StateChanged").OnClientEvent:Connect(function(s)
	if typeof(s) == "table" then
		plotName = s.plotName
	end
end)

Remotes:WaitForChild("Feedback").OnClientEvent:Connect(function(f)
	if typeof(f) ~= "table" then
		return
	end
	if f.kind == "produced" then
		-- Server has already credited pending cash; these visuals follow, by design.
		for _, item in f.items do
			spawnCapsule(item.machineId)
		end
		task.delay(1.5, pulseCollector)
		floatText("+$" .. tostring(f.total))
	elseif f.kind == "purchased" then
		task.spawn(buildIn, f.upgradeId)
	end
end)
