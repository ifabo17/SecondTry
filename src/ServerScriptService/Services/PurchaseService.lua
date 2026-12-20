--!strict
-- Validates and applies purchases (spec §4, seven rules). Called only from server pad detection.

local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.GameConfig)
local Upgrades = require(Shared.UpgradeDefinitions)
local Rules = require(Shared.EconomyRules)

local PurchaseService = {}
local S: any
local inFlight: { [Player]: boolean } = {}
local lastAttempt: { [Player]: { [string]: number } } = {}

function PurchaseService.init(services, _remotes)
	S = services
	game:GetService("Players").PlayerRemoving:Connect(function(p)
		inFlight[p] = nil
		lastAttempt[p] = nil
	end)
end

local function horizontalDistance(a: Vector3, b: Vector3): number
	return Vector2.new(a.X - b.X, a.Z - b.Z).Magnitude
end

function PurchaseService.tryPurchase(player: Player, plot: any, upgradeId: string): boolean
	-- 1. loaded profile and owns this plot
	local profile = S.PlayerData.get(player)
	if not profile or not plot or plot.owner ~= player then
		return false
	end
	-- 2. upgrade exists, is enabled this phase and has a pad on this plot
	local def = Upgrades.byId[upgradeId]
	local pad = plot.pads[upgradeId]
	if not def or not Config.ENABLED_UPGRADES[upgradeId] or not pad then
		warn(("[Purchase] invalid upgrade %s from %d"):format(tostring(upgradeId), player.UserId))
		return false
	end
	-- 3. not already purchased
	if profile.purchases[upgradeId] then
		return false
	end
	-- 4. prerequisites
	if not Rules.prereqsMet(profile.purchases, upgradeId) then
		return false
	end
	-- 5. server-observed distance
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 or horizontalDistance(root.Position, pad.Position) > Config.PAD_VALIDATION_RADIUS or math.abs(root.Position.Y - pad.Position.Y) > Config.PAD_VALIDATION_HEIGHT then
		return false
	end
	-- 7. duplicate / race guard (checked before money so spam never reaches the wallet)
	local now = os.clock()
	local attempts = lastAttempt[player] or {}
	lastAttempt[player] = attempts
	if inFlight[player] or (attempts[upgradeId] and now - attempts[upgradeId] < Config.PURCHASE_DEBOUNCE) then
		return false
	end
	attempts[upgradeId] = now
	inFlight[player] = true
	-- 6. funds, deducted atomically with marking the purchase (no yield between)
	local ok, needed = S.Economy.trySpend(player, def.cost)
	if not ok then
		inFlight[player] = nil
		S.State.feedback(player, { kind = "insufficient", upgradeId = upgradeId, needed = needed, cost = def.cost })
		return false
	end
	profile.purchases[upgradeId] = true
	if upgradeId == Config.TUTORIAL_END_UPGRADE then
		profile.tutorialComplete = true
	end
	inFlight[player] = nil

	-- Apply effects after the state is committed.
	-- A visual failure must not leave a paid upgrade unscheduled; visuals rebuild on next claim.
	local applied, err = pcall(function()
		S.Plot.applyUpgrade(plot, upgradeId, true)
		S.Plot.refreshPads(plot)
	end)
	if not applied then
		warn(("[Purchase] apply %s failed: %s"):format(upgradeId, tostring(err)))
	end
	S.Production.refresh(player)
	S.State.feedback(player, { kind = "purchased", upgradeId = upgradeId, name = def.name })
	if Rules.isComplete(profile.purchases) then
		pcall(S.Plot.updateCompletion, plot, true)
		S.State.feedback(player, { kind = "complete" })
	end
	S.State.markDirty(player)
	return true
end

return PurchaseService
