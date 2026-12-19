--!strict
-- Six production machines (spec §4, §10). Payout is per completed cycle, before multiplier.

export type Machine = { id: string, speciesId: string, upgradeId: string, mark: number, cycleSeconds: number, basePayout: number }

local list: { Machine } = {
	{ id = "D1", speciesId = "toastobot", upgradeId = "P01", mark = 1, cycleSeconds = 2, basePayout = 4 },
	{ id = "D2", speciesId = "toastobot", upgradeId = "P02", mark = 2, cycleSeconds = 2, basePayout = 8 },
	{ id = "D3", speciesId = "melongator", upgradeId = "P03", mark = 1, cycleSeconds = 2, basePayout = 12 },
	{ id = "D4", speciesId = "melongator", upgradeId = "P04", mark = 2, cycleSeconds = 2, basePayout = 20 },
	{ id = "D5", speciesId = "fridgeshark", upgradeId = "P05", mark = 1, cycleSeconds = 2, basePayout = 32 },
	{ id = "D6", speciesId = "fridgeshark", upgradeId = "P06", mark = 2, cycleSeconds = 2, basePayout = 56 },
}

local byId: { [string]: Machine } = {}
for _, m in list do
	byId[m.id] = table.freeze(m)
end

return table.freeze({ list = table.freeze(list), byId = table.freeze(byId) })
