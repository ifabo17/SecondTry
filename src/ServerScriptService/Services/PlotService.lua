--!strict
-- Plot ownership, template application and server-side pad detection (spec §3, §5, §10).
-- Pads are detected by scanning owners' HumanoidRootPart positions; clients never request purchases.

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.GameConfig)
local Upgrades = require(Shared.UpgradeDefinitions)
local Rules = require(Shared.EconomyRules)
local Layout = require(Shared.PlotLayout)
local Theme = require(Shared.ThemeConfig)
local PlotBuilder = require(ServerStorage.Templates.PlotBuilder)
local BuildingKit = require(ServerStorage.Templates.BuildingKit)
local TowerKit = require(ServerStorage.Templates.TowerKit)

local PlotService = {}
local S: any
local plots = {}
local plotOf: { [Player]: any } = {}
local occupancy: { [Player]: { [BasePart]: boolean } } = {}

function PlotService.getPlotOf(player: Player)
	return plotOf[player]
end

function PlotService.entranceCFrame(plot): CFrame
	return PlotBuilder.at(plot.cframe, Layout.entrance.X, 3, Layout.entrance.Y + 4) * CFrame.Angles(0, 0, 0)
end

-- Name of the model an upgrade builds in plot.purchasedFolder (the client build-in effect uses the same rule).
local function modelNameFor(def): string?
	if def.effect == "machine" or def.effect == "decor" then
		return def.target
	elseif def.effect == "chamber" then
		return "Chamber_" .. def.target
	elseif def.effect == "multiplier" then
		return "Amplifier"
	end
	return nil
end

function PlotService.applyUpgrade(plot, upgradeId: string, animate: boolean)
	PlotService.buildUpgrade(plot, upgradeId, animate)
	local def = Upgrades.byId[upgradeId]
	local name = def and modelNameFor(def)
	local m = name and plot.purchasedFolder:FindFirstChild(name)
	if m then
		local n = 0
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				n += 1
			end
		end
		m:SetAttribute("PartCount", n)
	end
end

function PlotService.buildUpgrade(plot, upgradeId: string, _animate: boolean)
	local def = Upgrades.byId[upgradeId]
	if not def then
		return
	end
	if def.effect == "machine" and def.target then
		if not plot.purchasedFolder:FindFirstChild(def.target) then
			PlotBuilder.buildMachine(plot, def.target)
		end
		PlotBuilder.setConveyorActive(plot, true)
	elseif def.effect == "multiplier" and def.value then
		local level = def.tier or 1
		local existing = plot.purchasedFolder:FindFirstChild("Amplifier")
		if not existing or (existing:GetAttribute("Level") or 0) < level then
			BuildingKit.amplifier(plot, level)
		end
	elseif def.effect == "chamber" and def.target then
		BuildingKit.chamber(plot, def.target)
	elseif def.effect == "decor" and def.target then
		local builder = (BuildingKit :: any)[def.target] or (TowerKit :: any)[def.target]
		if builder then
			builder(plot)
		else
			warn("[Plot] no builder for " .. def.target)
		end
	end
end

local function formatDuration(seconds: number): string
	return ("Completed in %d:%02d"):format(seconds // 60, seconds % 60)
end

-- Owner sign + completion sign. `celebrate` only on the purchase that completes the lab, so the
-- celebration happens exactly once; a returning completed player just sees the finished state.
function PlotService.updateCompletion(plot, celebrate: boolean)
	local owner = plot.owner
	local profile = owner and S.PlayerData.get(owner)
	if not owner or not profile then
		return
	end
	local complete = Rules.isComplete(profile.purchases)
	plot.signLabel.Text = owner.DisplayName .. "'s Research Lab" .. (if complete then ("  %d/%d"):format(Upgrades.count, Upgrades.count) else "")
	if complete then
		-- Time is shown only when the whole lab was built in this session from an empty profile.
		local timeText = if plot.startedFresh then formatDuration(math.floor(os.clock() - plot.claimedAt)) else nil
		if celebrate or not plot.purchasedFolder:FindFirstChild("CompletionSign") then
			BuildingKit.completion(plot, timeText, celebrate)
		end
	end
end

function PlotService.refreshPads(plot)
	local owner = plot.owner
	local profile = owner and S.PlayerData.get(owner)
	local visible: { [string]: boolean } = {}
	if profile then
		for _, id in Rules.available(profile.purchases, Config.ENABLED_UPGRADES) do
			visible[id] = true
		end
	end
	for id, pad in plot.pads do
		pad.Parent = if visible[id] then plot.padFolder else nil
	end
end

-- Pad colour/labels that depend on the owner's balances (affordable vs not, pending amount).
local function updatePadVisuals(plot)
	local profile = plot.owner and S.PlayerData.get(plot.owner)
	if not profile then
		return
	end
	for id, pad in plot.pads do
		if pad.Parent then
			local affordable = profile.cash >= Upgrades.byId[id].cost
			local color = if affordable then Theme.green else Theme.coral
			if pad.Color ~= color then
				pad.Color = color
				plot.padLabels[id].TextColor3 = if affordable then Color3.fromHex("#5BFF6B") else Color3.fromHex("#FF5A4E")
			end
		end
	end
	local text = PlotBuilder.formatCash(profile.pendingCash)
	if plot.cashLabel.Text ~= text then
		plot.cashLabel.Text = text
		plot.cashPad.Transparency = if profile.pendingCash > 0 then 0 else 0.5
	end
end

function PlotService.claim(player: Player, plot): boolean
	local profile = S.PlayerData.get(player)
	if not profile or plot.owner or plotOf[player] then
		return false
	end
	plot.owner = player
	plotOf[player] = plot
	plot.claimPad.Parent = nil
	plot.cashPad.Parent = plot.padFolder
	plot.signLabel.Text = player.DisplayName .. "'s Research Lab"
	plot.claimedAt = os.clock()
	plot.startedFresh = next(profile.purchases) == nil
	for _, u in Upgrades.list do -- rebuild saved progress
		if profile.purchases[u.id] then
			PlotService.applyUpgrade(plot, u.id, false)
		end
	end
	PlotService.refreshPads(plot)
	PlotService.updateCompletion(plot, false)
	S.Production.refresh(player)
	S.State.feedback(player, { kind = "claimed", plotName = plot.name })
	S.State.markDirty(player)
	return true
end

function PlotService.release(player: Player)
	local plot = plotOf[player]
	S.Production.stop(player)
	if plot then
		plot.owner = nil
		plotOf[player] = nil
		PlotBuilder.reset(plot)
	end
end

local function inside(pad: BasePart, pos: Vector3): boolean
	local rel = pad.CFrame:PointToObjectSpace(pos)
	return math.abs(rel.X) <= pad.Size.X / 2 + 0.5 and math.abs(rel.Z) <= pad.Size.Z / 2 + 0.5 and rel.Y > -1 and rel.Y < 7
end

-- Fires on entering a pad only (edge-triggered), so standing still never repeats an action.
local function onEnter(player: Player, plot, pad: BasePart)
	if pad == plot.claimPad then
		PlotService.claim(player, plot)
	elseif plot.owner ~= player then
		return -- visitors cannot collect or buy on someone else's plot
	elseif pad == plot.cashPad then
		S.Economy.collect(player)
	else
		for id, p in plot.pads do
			if p == pad then
				S.Purchase.tryPurchase(player, plot, id)
				return
			end
		end
	end
end

local function scan()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health <= 0 then
			root = nil
		end
		local occ = occupancy[player] or {}
		occupancy[player] = occ
		local now: { [BasePart]: boolean } = {}
		if root then
			for _, plot in plots do
				for _, pad in plot.padFolder:GetChildren() do
					if pad:IsA("BasePart") and inside(pad, root.Position) then
						now[pad] = true
						if not occ[pad] then
							onEnter(player, plot, pad)
							if pad == plot.claimPad and plot.owner == player then
								-- Pads revealed by the claim (cash pad overlaps the claim pad) count as
								-- already occupied, so claiming never triggers a $0 collect.
								for _, other in plot.padFolder:GetChildren() do
									if other:IsA("BasePart") and inside(other, root.Position) then
										now[other] = true
									end
								end
							end
						end
					end
				end
			end
		end
		occupancy[player] = now
	end
	for _, plot in plots do
		updatePadVisuals(plot)
	end
end

local function setupCampus(): { BasePart }
	local anchorsFolder = workspace:FindFirstChild("PlotAnchors")
	if not anchorsFolder then
		-- Phase 1: one plot at the origin, plus a minimal ground and spawn in front of it.
		anchorsFolder = Instance.new("Folder")
		anchorsFolder.Name = "PlotAnchors"
		local a = Instance.new("Part")
		a.Name = "Anchor1"
		a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch, a.Transparency = true, false, false, false, 1
		a.Size = Vector3.new(1, 1, 1)
		a.CFrame = CFrame.new(0, 0.5, 0)
		a.Parent = anchorsFolder
		anchorsFolder.Parent = workspace
	end
	require(ServerStorage.Templates.Art.Environment).apply()
	if not workspace:FindFirstChild("Campus") then
		local campus = Instance.new("Folder")
		campus.Name = "Campus"
		local ground = Instance.new("Part")
		ground.Name = "Ground"
		ground.Anchored = true
		ground.Size = Vector3.new(300, 1, 300)
		ground.CFrame = CFrame.new(0, -0.6, 30)
		ground.Color = Color3.fromRGB(120, 190, 110)
		ground.Material = Enum.Material.Grass
		ground.Parent = campus
		local spawn = Instance.new("SpawnLocation")
		spawn.Anchored = true
		spawn.Size = Vector3.new(8, 1, 8)
		spawn.CFrame = CFrame.new(0, -0.4, 52)
		spawn.Neutral = true
		spawn.Duration = 0
		spawn.Parent = campus
		local path = Instance.new("Part") -- paving from spawn to the lab entrance
		path.Name = "Path"
		path.Anchored = true
		path.Size = Vector3.new(12, 0.2, 18)
		path.CFrame = CFrame.new(0, -0.05, 41)
		path.Color = Color3.fromHex("#C9CED8")
		path.Material = Enum.Material.Pavement
		path.Parent = campus
		campus.Parent = workspace
	end
	local anchors = {}
	for _, a in anchorsFolder:GetChildren() do
		if a:IsA("BasePart") then
			table.insert(anchors, a)
		end
	end
	table.sort(anchors, function(x, y)
		return x.Name < y.Name
	end)
	return anchors
end

function PlotService.init(services, _remotes)
	S = services
	local active = workspace:FindFirstChild("ActivePlots") or Instance.new("Folder")
	active.Name = "ActivePlots"
	active.Parent = workspace
	for i, anchor in setupCampus() do
		table.insert(plots, PlotBuilder.build("Plot" .. i, anchor.CFrame, active))
	end

	local function onCharacter(player: Player, character: Model)
		local plot = plotOf[player]
		if plot then
			task.defer(function()
				character:WaitForChild("HumanoidRootPart", 5)
				if plotOf[player] == plot and character.Parent then
					character:PivotTo(PlotService.entranceCFrame(plot))
				end
			end)
		end
	end
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function(c)
			onCharacter(player, c)
		end)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in Players:GetPlayers() do
		onPlayer(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		local ok, err = pcall(PlotService.release, player)
		if not ok then
			warn("[Plot] release failed: " .. tostring(err))
		end
		occupancy[player] = nil
		S.PlayerData.unload(player) -- always keep balances, even if release failed
	end)

	task.spawn(function()
		while true do
			task.wait(Config.PAD_SCAN_INTERVAL)
			local ok, err = pcall(scan)
			if not ok then
				warn("[Plot] " .. tostring(err))
			end
		end
	end)
end

return PlotService
