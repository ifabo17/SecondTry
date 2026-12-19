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
	-- Phase gate: which upgrades have pads/models built this phase. Phase 1 = P01, P02 (spec §11).
	ENABLED_UPGRADES = table.freeze({ P01 = true, P02 = true }),
})
