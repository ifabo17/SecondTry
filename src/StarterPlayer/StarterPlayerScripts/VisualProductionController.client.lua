--!strict
-- Cosmetic only: capsules travel machine -> belt -> collector, plus a floating "+$N" above the
-- collector. Never affects money (spec §4, §8). Pooled and capped.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("PlotLayout"))
local Machines = require(Shared.MachineDefinitions)
local Creatures = require(Shared.CreatureDefinitions)
local Theme = require(Shared.ThemeConfig)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local MAX_CAPSULES = 24
local SPEED = 12 -- studs per second along the belt

local player = Players.LocalPlayer
local plotName: string? = nil
local pool: { BasePart } = {}
local active = 0
local container = Instance.new("Folder")
container.Name = "LocalCapsules"
container.Parent = workspace

local function getCapsule(): BasePart
	local p = table.remove(pool)
	if p then
		return p
	end
	local c = Instance.new("Part")
	c.Shape = Enum.PartType.Ball
	c.Size = Vector3.new(1.2, 1.2, 1.2)
	c.Anchored = true
	c.CanCollide, c.CanTouch, c.CanQuery, c.CastShadow = false, false, false, false
	c.Material = Enum.Material.SmoothPlastic -- gray-box; Phase 3 adds the translucent shell + core
	c.Transparency = 0
	return c
end

local function release(c: BasePart)
	c.Parent = nil
	active -= 1
	table.insert(pool, c)
end

local function floorCFrame(): CFrame?
	local plots = workspace:FindFirstChild("ActivePlots")
	local plot = plotName and plots and plots:FindFirstChild(plotName)
	local floor = plot and (plot :: Model).PrimaryPart
	return floor and floor.CFrame
end

local function at(cf: CFrame, x: number, y: number, z: number): Vector3
	return (cf * CFrame.new(x, Layout.size.Y / 2 + y, z)).Position
end

local function spawnCapsule(machineId: string)
	local cf = floorCFrame()
	local def = Machines.byId[machineId]
	local pos = Layout.machines[machineId]
	if not cf or not def or not pos or active >= MAX_CAPSULES then
		return
	end
	local c = getCapsule()
	c.Color = Theme.hex(Creatures[def.speciesId].capsuleShell)
	local start = at(cf, pos.X + Layout.machineSize.X / 2 + 2, 2.2, pos.Y)
	local onBelt = at(cf, Layout.conveyorX, 1.6, pos.Y)
	local finish = at(cf, Layout.conveyorX, 1.6, Layout.conveyorZ.to)
	c.Position = start
	c.Parent = container
	active += 1
	local t1 = TweenService:Create(c, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { Position = onBelt })
	t1.Completed:Once(function()
		local t2 = TweenService:Create(c, TweenInfo.new((finish - onBelt).Magnitude / SPEED, Enum.EasingStyle.Linear), { Position = finish })
		t2.Completed:Once(function()
			release(c)
		end)
		t2:Play()
	end)
	t1:Play()
end

local function floatText(text: string)
	local cf = floorCFrame()
	if not cf then
		return
	end
	local anchor = Instance.new("Part")
	anchor.Anchored, anchor.CanCollide, anchor.CanTouch, anchor.CanQuery = true, false, false, false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Position = at(cf, Layout.collector.X, 6, Layout.collector.Y + 1)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(4, 1.5)
	gui.LightInfluence = 0
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Theme.amber
	label.TextStrokeTransparency = 0.3
	label.TextScaled = true
	label.Font = Theme.font
	label.Parent = gui
	anchor.Parent = container
	TweenService:Create(anchor, TweenInfo.new(1.2), { Position = anchor.Position + Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(1.2), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(1.3, function()
		anchor:Destroy()
	end)
end

Remotes:WaitForChild("StateChanged").OnClientEvent:Connect(function(s)
	if typeof(s) == "table" then
		plotName = s.plotName
	end
end)

Remotes:WaitForChild("Feedback").OnClientEvent:Connect(function(f)
	if typeof(f) ~= "table" or f.kind ~= "produced" then
		return
	end
	-- Server has already credited pending cash; these visuals arrive slightly after, by design.
	for _, item in f.items do
		spawnCapsule(item.machineId)
	end
	floatText("+$" .. tostring(f.total))
end)
