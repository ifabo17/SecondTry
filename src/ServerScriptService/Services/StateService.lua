--!strict
-- Replicates each owner's state to their client (coalesced, one push per frame at most).

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local Rules = require(Shared.EconomyRules)
local Upgrades = require(Shared.UpgradeDefinitions)
local Config = require(Shared.GameConfig)

local StateService = {}
local S: any
local R: any
local dirty: { [Player]: boolean } = {}
local lastRequest: { [Player]: number } = {}

function StateService.snapshot(player: Player)
	local profile = S.PlayerData.get(player)
	if not profile then
		return { loaded = false, loadFailed = S.PlayerData.didLoadFail(player) }
	end
	local purchased = {}
	for _, u in Upgrades.list do
		if profile.purchases[u.id] then
			table.insert(purchased, u.id)
		end
	end
	local plot = S.Plot.getPlotOf(player)
	return {
		loaded = true,
		cash = profile.cash,
		pending = profile.pendingCash,
		purchased = purchased,
		purchasedCount = #purchased,
		total = Upgrades.count,
		available = Rules.available(profile.purchases, Config.ENABLED_UPGRADES),
		tutorialComplete = profile.tutorialComplete,
		plotName = if plot then plot.model.Name else nil,
	}
end

function StateService.markDirty(player: Player)
	if dirty[player] then
		return
	end
	dirty[player] = true
	task.defer(function()
		dirty[player] = nil
		if player.Parent then
			R.StateChanged:FireClient(player, StateService.snapshot(player))
		end
	end)
end

function StateService.feedback(player: Player, payload: { [string]: any })
	if player.Parent then
		R.Feedback:FireClient(player, payload)
	end
end

function StateService.init(services, remotes)
	S, R = services, remotes
	R.RequestState.OnServerInvoke = function(player: Player)
		local now = os.clock()
		if lastRequest[player] and now - lastRequest[player] < Config.STATE_REQUEST_COOLDOWN then
			return nil
		end
		lastRequest[player] = now
		return StateService.snapshot(player)
	end
	Players.PlayerRemoving:Connect(function(p)
		lastRequest[p] = nil
		dirty[p] = nil
	end)
end

return StateService
