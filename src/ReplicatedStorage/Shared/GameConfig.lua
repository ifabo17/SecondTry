--!strict
-- Gameplay tuning and safety constants (spec §4). No prices or payouts here.

return table.freeze({
	MAX_BALANCE = 1_000_000_000,
	PAD_VALIDATION_RADIUS = 7, -- studs, horizontal, from pad centre (spec §4 rule 5)
	PAD_SCAN_INTERVAL = 0.15, -- seconds between server pad-occupancy scans
	PRODUCTION_TICK = 0.1, -- seconds between scheduler passes
	MAX_CATCHUP_CYCLES = 10, -- per machine per pass, guards against long server hitches
	COLLECT_DEBOUNCE = 0.5,
	PURCHASE_DEBOUNCE = 0.4,
	STATE_REQUEST_COOLDOWN = 0.5,
	TUTORIAL_END_UPGRADE = "P02",
	-- Phase gate: which upgrades have pads/models built. Phase 2 enables the full 15-row tree.
	ENABLED_UPGRADES = table.freeze({
		P01 = true, P02 = true, P03 = true, P04 = true, P05 = true, P06 = true, P07 = true, P08 = true,
		P09 = true, P10 = true, P11 = true, P12 = true, P13 = true, P14 = true, P15 = true,
	}),
	-- Persistence (spec §10)
	DATASTORE_NAME = "BLT_Profiles_v1",
	AUTOSAVE_INTERVAL = 60,
	SESSION_LOCK_TIMEOUT = 300, -- seconds after which another server's lock is considered stale
	LOAD_ATTEMPTS = 4,
	SAVE_ATTEMPTS = 3,
})
