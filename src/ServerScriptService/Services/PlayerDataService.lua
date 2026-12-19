--!strict
-- Owns player profiles and persistence (spec §10 "Lifecycle and persistence").
-- * DataStore in live servers; an isolated in-memory mock in Studio / unpublished places, so tests
--   never touch production data. Failure injection for tests: ServerStorage attribute
--   "MockDataFail" = "load" or "save".
-- * Session lock (jobId + timestamp) stored with the profile; a server only saves while it holds it.
-- * A failed load never creates a writable default profile: the player gets a retry/rejoin state.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local DataStoreService = game:GetService("DataStoreService")
local ServerStorage = game:GetService("ServerStorage")
local Shared = game:GetService("ReplicatedStorage").Shared
local Upgrades = require(Shared.UpgradeDefinitions)
local Config = require(Shared.GameConfig)
local SaveMigration = require(Shared.SaveMigration)

export type Profile = {
	schemaVersion: number,
	cash: number,
	pendingCash: number,
	purchases: { [string]: boolean },
	tutorialComplete: boolean,
	legacy: boolean?, -- migrated from the 15-button alpha: SaveMigration.GRANDFATHERED buttons may skip prereqs
}

local PlayerDataService = {}
local S: any
local profiles: { [Player]: Profile } = {}
local loadFailed: { [Player]: boolean } = {}
local unloading: { [number]: boolean } = {} -- userId -> final save still in flight (same-server rejoin guard)
local JOB_ID = if game.JobId ~= "" then game.JobId else "studio-" .. tostring(math.random(1, 1e9))

---------------------------------------------------------------------------------------------------
-- Store adapter: same UpdateAsync contract for the real DataStore and the Studio mock.
---------------------------------------------------------------------------------------------------
local useMock = RunService:IsStudio() or game.PlaceId == 0
local mockData: { [string]: any } = {}

local function deepCopy(v: any): any
	if typeof(v) ~= "table" then
		return v
	end
	local t = {}
	for k, x in v do
		t[k] = deepCopy(x)
	end
	return t
end

local store = if useMock then nil else DataStoreService:GetDataStore(Config.DATASTORE_NAME)

local function update(key: string, op: string, transform: (any) -> any): any
	if useMock then
		if ServerStorage:GetAttribute("MockDataFail") == op then
			error("mock " .. op .. " failure")
		end
		local result = transform(deepCopy(mockData[key]))
		if result ~= nil then
			mockData[key] = deepCopy(result)
		end
		return deepCopy(mockData[key])
	end
	return (store :: GlobalDataStore):UpdateAsync(key, transform)
end

local function keyFor(userId: number): string
	return "u_" .. tostring(userId)
end

---------------------------------------------------------------------------------------------------
-- Validation
---------------------------------------------------------------------------------------------------
local function default(): Profile
	return { schemaVersion = Config.SCHEMA_VERSION, cash = 0, pendingCash = 0, purchases = {}, tutorialComplete = false }
end

-- Clamp numbers, drop unknown IDs and any purchase whose prerequisites are missing.
-- Older schemas are migrated first (SaveMigration), so their IDs are not dropped as unknown.
local function sanitize(p: any): Profile
	local clean = default()
	if typeof(p) ~= "table" then
		return clean
	end
	p = SaveMigration.migrate(p)
	clean.legacy = if p.legacy == true or p.migratedFrom ~= nil then true else nil
	local function amount(v: any): number
		return if typeof(v) == "number" and v >= 0 and v == v then math.min(math.floor(v), Config.MAX_BALANCE) else 0
	end
	clean.cash = amount(p.cash)
	clean.pendingCash = amount(p.pendingCash)
	clean.tutorialComplete = p.tutorialComplete == true
	local stored = if typeof(p.purchases) == "table" then p.purchases else {}
	for _, u in Upgrades.list do -- definition order, so prerequisites are checked first
		if stored[u.id] == true then
			local ok = true
			for _, req in if clean.legacy and SaveMigration.GRANDFATHERED[u.id] then {} else u.prereqs do
				if not clean.purchases[req] then
					ok = false
				end
			end
			if ok then
				clean.purchases[u.id] = true
			else
				warn(("[PlayerData] dropped %s: prerequisites missing"):format(u.id))
			end
		end
	end
	return clean
end

---------------------------------------------------------------------------------------------------
-- Load / save
---------------------------------------------------------------------------------------------------
local function tryLoad(userId: number): (boolean, Profile?, string?)
	local lockedByOther = false
	local ok, result = pcall(update, keyFor(userId), "load", function(old)
		local record = old or { profile = default() }
		local lock = record.lock
		if lock and lock.jobId ~= JOB_ID and os.time() - (lock.time or 0) < Config.SESSION_LOCK_TIMEOUT then
			lockedByOther = true
			return nil -- leave the record untouched
		end
		record.lock = { jobId = JOB_ID, time = os.time() }
		return record
	end)
	if not ok then
		return false, nil, tostring(result)
	end
	if lockedByOther then
		return false, nil, "locked"
	end
	return true, sanitize(result and result.profile), nil
end

function PlayerDataService.load(player: Player)
	loadFailed[player] = nil
	local waited = 0
	while unloading[player.UserId] and waited < 30 do -- let a just-left session finish its final save first
		waited += task.wait(0.25)
	end
	for attempt = 1, Config.LOAD_ATTEMPTS do
		local ok, profile, err = tryLoad(player.UserId)
		if not player.Parent then
			return -- left while loading; the lock times out on its own
		end
		if ok and profile then
			profiles[player] = profile
			S.State.markDirty(player)
			return
		end
		warn(("[PlayerData] load attempt %d failed for %d: %s"):format(attempt, player.UserId, tostring(err)))
		task.wait(if err == "locked" then 3 * attempt else attempt)
	end
	loadFailed[player] = true
	S.State.markDirty(player)
end

-- Writes the profile only while this server still holds the session lock.
local function save(player: Player, profile: Profile, releaseLock: boolean): boolean
	local snapshot = sanitize(profile)
	for attempt = 1, Config.SAVE_ATTEMPTS do
		local stale = false
		local ok, err = pcall(update, keyFor(player.UserId), "save", function(old)
			local record = old or {}
			local ours = record.lock ~= nil and record.lock.jobId == JOB_ID
			-- Release saves may write an unlocked record; ordinary saves need our lock and a live session,
			-- so a late autosave can never re-lock a record after the player left.
			if (record.lock and not ours) or (not releaseLock and (not ours or profiles[player] ~= profile)) then
				stale = true
				return nil
			end
			record.profile = snapshot
			record.lock = if releaseLock then nil else { jobId = JOB_ID, time = os.time() }
			return record
		end)
		if ok and not stale then
			return true
		end
		if stale then
			warn(("[PlayerData] save skipped for %d: session lock held by another server"):format(player.UserId))
			return false
		end
		warn(("[PlayerData] save attempt %d failed for %d: %s"):format(attempt, player.UserId, tostring(err)))
		task.wait(attempt)
	end
	return false
end

function PlayerDataService.get(player: Player): Profile?
	return profiles[player]
end

function PlayerDataService.didLoadFail(player: Player): boolean
	return loadFailed[player] == true
end

-- Called by PlotService after the plot is released. Saves and releases the lock.
function PlayerDataService.unload(player: Player)
	local p = profiles[player]
	profiles[player] = nil
	loadFailed[player] = nil
	if p then
		unloading[player.UserId] = true
		save(player, p, true)
		unloading[player.UserId] = nil
	end
end

function PlayerDataService.init(services, _remotes)
	S = services
	if useMock then
		print("[PlayerData] using isolated in-memory mock store (Studio/unpublished)")
	end
	Players.PlayerAdded:Connect(PlayerDataService.load)
	for _, p in Players:GetPlayers() do
		task.spawn(PlayerDataService.load, p)
	end
	-- Autosave each profile once per interval (budget-friendly; never per capsule or pad touch).
	task.spawn(function()
		while true do
			task.wait(Config.AUTOSAVE_INTERVAL)
			for player, profile in profiles do -- every save also refreshes the session lock
				task.spawn(save, player, profile, false)
			end
		end
	end)
	game:BindToClose(function()
		local pending = 0
		for player, profile in profiles do
			pending += 1
			task.spawn(function()
				save(player, profile, true)
				pending -= 1
			end)
		end
		local started = os.clock()
		while pending > 0 and os.clock() - started < 25 do
			task.wait(0.2)
		end
	end)
end

return PlayerDataService
