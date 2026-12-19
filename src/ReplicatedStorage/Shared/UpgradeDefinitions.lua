--!strict
-- Single source of truth for the 15 alpha purchases (spec §4 table).
-- effect: "machine" (target = machine ID), "multiplier" (value), "decor" (target = building module key),
--         "chamber" (target = species ID).

export type Upgrade = {
	id: string,
	order: number,
	name: string,
	padLabel: string,
	cost: number,
	prereqs: { string },
	effect: string,
	target: string?,
	value: number?,
}

local list: { Upgrade } = {
	{ id = "P01", order = 1, name = "Start Production — Toastobot Mk. I", padLabel = "Start Production", cost = 0, prereqs = {}, effect = "machine", target = "D1" },
	{ id = "P02", order = 2, name = "Toastobot Mk. II", padLabel = "Toastobot Mk. II", cost = 30, prereqs = { "P01" }, effect = "machine", target = "D2" },
	{ id = "P03", order = 3, name = "Melongator Mk. I", padLabel = "Melongator Mk. I", cost = 150, prereqs = { "P02" }, effect = "machine", target = "D3" },
	{ id = "P04", order = 4, name = "Melongator Mk. II", padLabel = "Melongator Mk. II", cost = 650, prereqs = { "P03" }, effect = "machine", target = "D4" },
	{ id = "P05", order = 5, name = "Fridgeshark Mk. I", padLabel = "Fridgeshark Mk. I", cost = 2000, prereqs = { "P04" }, effect = "machine", target = "D5" },
	{ id = "P06", order = 6, name = "Fridgeshark Mk. II", padLabel = "Fridgeshark Mk. II", cost = 6500, prereqs = { "P05" }, effect = "machine", target = "D6" },
	{ id = "P07", order = 7, name = "Value Amplifier I", padLabel = "Value Amplifier I", cost = 350, prereqs = { "P03" }, effect = "multiplier", value = 1.25 },
	{ id = "P08", order = 8, name = "Value Amplifier II", padLabel = "Value Amplifier II", cost = 16000, prereqs = { "P06", "P07" }, effect = "multiplier", value = 1.5 },
	{ id = "P09", order = 9, name = "Laboratory Entrance Sign", padLabel = "Entrance Sign", cost = 20, prereqs = { "P01" }, effect = "decor", target = "EntranceSign" },
	{ id = "P10", order = 10, name = "Toastobot Observation Chamber", padLabel = "Toastobot Chamber", cost = 70, prereqs = { "P02" }, effect = "chamber", target = "toastobot" },
	{ id = "P11", order = 11, name = "Reinforced Lab Walls", padLabel = "Lab Walls", cost = 200, prereqs = { "P02", "P09" }, effect = "decor", target = "Walls" },
	{ id = "P12", order = 12, name = "Melongator Observation Chamber", padLabel = "Melongator Chamber", cost = 350, prereqs = { "P03" }, effect = "chamber", target = "melongator" },
	{ id = "P13", order = 13, name = "Research Lighting and Pipes", padLabel = "Lighting & Pipes", cost = 900, prereqs = { "P04", "P11" }, effect = "decor", target = "LightingPipes" },
	{ id = "P14", order = 14, name = "Fridgeshark Observation Chamber", padLabel = "Fridgeshark Chamber", cost = 1500, prereqs = { "P05" }, effect = "chamber", target = "fridgeshark" },
	{ id = "P15", order = 15, name = "Director's Research Desk", padLabel = "Director's Desk", cost = 2400, prereqs = { "P06", "P09", "P10", "P11", "P12", "P13", "P14" }, effect = "decor", target = "DirectorDesk" },
}

local byId: { [string]: Upgrade } = {}
for _, u in list do
	byId[u.id] = table.freeze(u)
end

return table.freeze({
	list = table.freeze(list),
	byId = table.freeze(byId),
	count = #list,
})
