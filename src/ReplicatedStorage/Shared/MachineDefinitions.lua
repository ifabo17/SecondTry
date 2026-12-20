--!strict
-- Twelve production machines, Mk I and Mk II per species (docs/TOWER_SPEC.md). Payout per completed
-- cycle, before multiplier. All divisible by 4 so every amplifier tier pays whole numbers.

export type Machine = { id: string, speciesId: string, upgradeId: string, mark: number, cycleSeconds: number, basePayout: number }

local list: { Machine } = {}
local function m(id: string, speciesId: string, upgradeId: string, mark: number, basePayout: number)
	table.insert(list, { id = id, speciesId = speciesId, upgradeId = upgradeId, mark = mark, cycleSeconds = 2, basePayout = basePayout })
end
m("D1", "toastobot", "T01", 1, 4)
m("D2", "toastobot", "T03", 2, 8)
m("D3", "melongator", "T07", 1, 12)
m("D4", "melongator", "T12", 2, 20)
m("D5", "fridgeshark", "T15", 1, 32)
m("D6", "fridgeshark", "T18", 2, 56)
m("D7", "bulbowl", "T24", 1, 88)
m("D8", "bulbowl", "T29", 2, 136)
m("D9", "fanguin", "T32", 1, 208)
m("D10", "fanguin", "T36", 2, 320)
m("D11", "slothpiano", "T44", 1, 480)
m("D12", "slothpiano", "T49", 2, 720)

local byId: { [string]: Machine } = {}
for _, x in list do
	byId[x.id] = table.freeze(x)
end

return table.freeze({ list = table.freeze(list), byId = table.freeze(byId) })
