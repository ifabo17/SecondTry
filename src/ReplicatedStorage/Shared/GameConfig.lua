--!strict
-- Gameplay tuning and safety constants (spec §4). No prices or payouts here.

return table.freeze({
	MAX_BALANCE = 1_000_000_000,
	PAD_VALIDATION_RADIUS = 7, -- studs, horizontal, from pad centre (spec §4 rule 5)
	PAD_VALIDATION_HEIGHT = 8, -- studs, vertical: must be on the same storey as the pad
	PAD_SCAN_INTERVAL = 0.15, -- seconds between server pad-occupancy scans
	PRODUCTION_TICK = 0.1, -- seconds between scheduler passes
	MAX_CATCHUP_CYCLES = 10, -- per machine per pass, guards against long server hitches
	COLLECT_DEBOUNCE = 0.5,
	PURCHASE_DEBOUNCE = 0.4,
	STATE_REQUEST_COOLDOWN = 0.5,
	TUTORIAL_END_UPGRADE = "T03",
	-- Phase gate: which upgrades have pads/models built. Phase 3b enables the full 60-button tower.
	ENABLED_UPGRADES = (function()
		local t = {}
		for i = 1, 60 do
			t[("T%02d"):format(i)] = true
		end
		return table.freeze(t)
	end)(),
	-- Persistence (spec §10). Schema 2 = tower IDs (T01-T60); schema 1 saves are migrated on load.
	DATASTORE_NAME = "BLT_Profiles_v1",
	SCHEMA_VERSION = 2,
	AUTOSAVE_INTERVAL = 60,
	SESSION_LOCK_TIMEOUT = 300, -- seconds after which another server's lock is considered stale
	LOAD_ATTEMPTS = 4,
	SAVE_ATTEMPTS = 3,
})
