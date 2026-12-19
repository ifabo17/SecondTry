--!strict
-- Sound effects (Phase 3c, ForgeGUI-generated, CEO approved 2026-12-19). IDs are Roblox Audio asset IDs
-- returned by the ForgeGUI publisher; see docs/ASSET_REGISTRY.md. An empty id means "not available yet".

return table.freeze({
	collect = table.freeze({ id = "106385649067809", volume = 0.6 }),
	purchase = table.freeze({ id = "78603066806331", volume = 0.6 }),
	capsule = table.freeze({ id = "97027975456039", volume = 0.15 }),
	denied = table.freeze({ id = "131171395835759", volume = 0.5 }),
	complete = table.freeze({ id = "116435902879483", volume = 0.8 }),
	chirp = table.freeze({ id = "72500929570298", volume = 0.5 }),
	CAPSULE_MIN_GAP = 0.25, -- seconds between capsule pops, so 12 machines never spam
})
