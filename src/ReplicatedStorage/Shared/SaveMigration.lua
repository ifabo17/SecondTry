--!strict
-- Pure save-data migration (no Roblox APIs, unit-tested offline).
-- Schema 1 = 15-button alpha lab (P01-P15). Schema 2 = Research Tower (T01-T60).
-- Every alpha purchase maps to the tower button that builds the same thing, so returning players keep
-- their whole ground floor. P15 (Director's Desk) maps to the ground-floor Reception Desk (T19) because
-- the director's office moved to floor 3; P08 (Amplifier II) keeps its multiplier as T28.

local V1_TO_V2: { [string]: { string } } = {
	P01 = { "T01" }, P02 = { "T03" }, P03 = { "T07" }, P04 = { "T12" }, P05 = { "T15" }, P06 = { "T18" },
	P07 = { "T09" }, P08 = { "T28" }, P09 = { "T02" }, P10 = { "T05" }, P11 = { "T06", "T11" },
	P12 = { "T10" }, P13 = { "T14" }, P14 = { "T16" }, P15 = { "T19" },
}
-- Buttons whose prerequisites a migrated save may skip (they were bought under the old tree).
local GRANDFATHERED: { [string]: boolean } = { T28 = true, T19 = true }

local SaveMigration = {}
SaveMigration.CURRENT = 2
SaveMigration.GRANDFATHERED = GRANDFATHERED

-- Returns a new profile table at the current schema. Unknown fields are passed through untouched.
function SaveMigration.migrate(p: any): any
	if typeof(p) ~= "table" then
		return p
	end
	local version = if typeof(p.schemaVersion) == "number" then p.schemaVersion else 1
	if version >= SaveMigration.CURRENT then
		return p
	end
	local out = table.clone(p)
	local purchases = {}
	local old = if typeof(p.purchases) == "table" then p.purchases else {}
	for oldId, owned in old do
		local mapped = V1_TO_V2[oldId]
		if owned == true and mapped then
			for _, newId in mapped do
				purchases[newId] = true
			end
		end
	end
	out.purchases = purchases
	out.schemaVersion = SaveMigration.CURRENT
	out.migratedFrom = version
	return out
end

return SaveMigration
