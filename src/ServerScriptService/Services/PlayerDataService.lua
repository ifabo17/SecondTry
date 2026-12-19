--!strict
-- Owns player profiles (spec §10). Phase 1: in-memory only, cached per UserId so a rejoin to the
-- same server restores progress (decision D2). Phase 2 replaces load/save with DataStore.

local Players = game:GetService("Players")
local Upgrades = require(game:GetService("ReplicatedStorage").Shared.UpgradeDefinitions)
local Config = require(game:GetService("ReplicatedStorage").Shared.GameConfig)

export type Profile = {
	schemaVersion: number,
	cash: number,
	pendingCash: number,
	purchases: { [string]: boolean },
	tutorialComplete: boolean,
}

local PlayerDataService = {}
local S: any
local profiles: { [Player]: Profile } = {}
local sessionCache: { [number]: Profile } = {}

local function default(): Profile
	return { schemaVersion = 1, cash = 0, pendingCash = 0, purchases = {}, tutorialComplete = false }
end

-- Drop unknown IDs and bad numbers instead of trusting stored data.
local function sanitize(p: Profile): Profile
	local clean = default()
	local function amount(v: any): number
		return if typeof(v) == "number" and v >= 0 and v == v then math.min(math.floor(v), Config.MAX_BALANCE) else 0
	end
	clean.cash = amount(p.cash)
	clean.pendingCash = amount(p.pendingCash)
	clean.tutorialComplete = p.tutorialComplete == true
	for id, v in p.purchases or {} do
		if v == true and Upgrades.byId[id] then
			clean.purchases[id] = true
		end
	end
	return clean
end

function PlayerDataService.init(services, _remotes)
	S = services
	Players.PlayerAdded:Connect(PlayerDataService.load)
	for _, p in Players:GetPlayers() do
		task.spawn(PlayerDataService.load, p)
	end
end

function PlayerDataService.load(player: Player)
	local cached = sessionCache[player.UserId]
	profiles[player] = if cached then sanitize(cached) else default()
	S.State.markDirty(player)
end

function PlayerDataService.get(player: Player): Profile?
	return profiles[player]
end

-- Called by PlotService after the plot is released so the final balances are kept.
function PlayerDataService.unload(player: Player)
	local p = profiles[player]
	if p then
		sessionCache[player.UserId] = sanitize(p)
	end
	profiles[player] = nil
end

return PlayerDataService
