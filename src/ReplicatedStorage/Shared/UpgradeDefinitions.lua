--!strict
-- Single source of truth for the 60 Research Tower buttons (docs/TOWER_SPEC.md, approved 2026-12-19).
-- effect: "machine" (target = machine ID), "multiplier" (value, tier), "decor" (target = TowerKit/BuildingKit
--         builder name), "chamber" (target = species ID). floor = where the button stands (1-3, 4 = roof).

export type Upgrade = {
	id: string,
	order: number,
	floor: number,
	name: string,
	padLabel: string,
	cost: number,
	prereqs: { string },
	effect: string,
	target: string?,
	value: number?,
	tier: number?,
}

local list: { Upgrade } = {}
local function u(id: string, floor: number, padLabel: string, cost: number, prereqs: { string }, effect: string, target: string?, value: number?, tier: number?)
	table.insert(list, { id = id, order = #list + 1, floor = floor, name = padLabel, padLabel = padLabel, cost = cost, prereqs = prereqs, effect = effect, target = target, value = value, tier = tier })
end

-- Floor 1: Production Floor
u("T01", 1, "Start Production", 0, {}, "machine", "D1")
u("T02", 1, "Entrance Sign", 15, { "T01" }, "decor", "EntranceSign")
u("T03", 1, "Tostolino Mk. II", 30, { "T01" }, "machine", "D2")
u("T04", 1, "Lab Floor Tiles", 40, { "T03" }, "decor", "FloorTiles")
u("T05", 1, "Tostolino Chamber", 70, { "T03" }, "chamber", "toastobot")
u("T06", 1, "Front Walls", 100, { "T02", "T03" }, "decor", "FrontWalls")
u("T07", 1, "Angurino Mk. I", 150, { "T03" }, "machine", "D3")
u("T08", 1, "Potted Plants", 120, { "T06" }, "decor", "Plants")
u("T09", 1, "Value Amplifier I", 350, { "T07" }, "multiplier", nil, 1.25, 1)
u("T10", 1, "Angurino Chamber", 300, { "T07" }, "chamber", "melongator")
u("T11", 1, "Side Walls & Windows", 400, { "T06" }, "decor", "SideWalls")
u("T12", 1, "Angurino Mk. II", 650, { "T07" }, "machine", "D4")
u("T13", 1, "Lab Benches", 500, { "T11" }, "decor", "Benches")
u("T14", 1, "Ceiling Lights & Pipes", 900, { "T12", "T11" }, "decor", "LightingPipes")
u("T15", 1, "Squalino Mk. I", 2000, { "T12" }, "machine", "D5")
u("T16", 1, "Squalino Chamber", 1500, { "T15" }, "chamber", "fridgeshark")
u("T17", 1, "Water Cooler & Lockers", 1200, { "T14" }, "decor", "CoolerLockers")
u("T18", 1, "Squalino Mk. II", 5000, { "T15" }, "machine", "D6")
u("T19", 1, "Reception Desk", 2500, { "T17" }, "decor", "ReceptionDesk")
u("T20", 1, "Hedges & Path Lights", 3000, { "T06" }, "decor", "Hedges")
-- Floor 2: Specimen Wing
u("T21", 1, "Staircase to Floor 2", 4500, { "T18" }, "decor", "Stairs2")
u("T22", 2, "Floor 2", 4880, { "T21" }, "decor", "Slab2")
u("T23", 2, "Floor 2 Railings", 3000, { "T22" }, "decor", "Railings2")
u("T24", 2, "Lampadino Mk. I", 6750, { "T22" }, "machine", "D7")
u("T25", 2, "Specimen Hall Walls", 5250, { "T22" }, "decor", "HallWalls")
u("T26", 2, "Drop Tube", 3750, { "T24" }, "decor", "DropTube")
u("T27", 2, "Lampadino Chamber", 6000, { "T24" }, "chamber", "bulbowl")
u("T28", 2, "Value Amplifier II", 12000, { "T24", "T09" }, "multiplier", nil, 1.5, 2)
u("T29", 2, "Lampadino Mk. II", 13500, { "T24" }, "machine", "D8")
u("T30", 2, "Big Windows", 7500, { "T25" }, "decor", "BigWindows")
u("T31", 2, "Lounge Sofa & Rug", 6750, { "T25" }, "decor", "Lounge")
u("T32", 2, "Ventolino Mk. I", 22500, { "T29" }, "machine", "D9")
u("T33", 2, "Ventolino Chamber", 15000, { "T32" }, "chamber", "fanguin")
u("T34", 2, "Snack Vending Machine", 11250, { "T31" }, "decor", "Vending")
u("T35", 2, "Hall Lighting", 13500, { "T30" }, "decor", "HallLighting")
u("T36", 2, "Ventolino Mk. II", 37500, { "T32" }, "machine", "D10")
u("T37", 2, "Arcade Cabinet", 18750, { "T34" }, "decor", "Arcade")
u("T38", 2, "Specimen Posters", 16500, { "T35" }, "decor", "Posters")
u("T39", 2, "Balcony", 22500, { "T23", "T30" }, "decor", "Balcony")
u("T40", 2, "Aquarium Wall", 26250, { "T38" }, "decor", "Aquarium")
-- Floor 3: Executive Lab & Roof
u("T41", 2, "Staircase to Floor 3", 43200, { "T36" }, "decor", "Stairs3")
u("T42", 3, "Floor 3", 46800, { "T41" }, "decor", "Slab3")
u("T43", 3, "Executive Walls", 32400, { "T42" }, "decor", "ExecWalls")
u("T44", 3, "Bradipiano Mk. I", 64800, { "T42" }, "machine", "D11")
u("T45", 3, "Glass Roof Frame", 36000, { "T43" }, "decor", "RoofFrame")
u("T46", 3, "Bradipiano Chamber", 50400, { "T44" }, "chamber", "slothpiano")
u("T47", 3, "Director's Desk", 43200, { "T43" }, "decor", "DirectorDesk")
u("T48", 3, "Value Amplifier III", 108000, { "T44", "T28" }, "multiplier", nil, 2, 3)
u("T49", 3, "Bradipiano Mk. II", 115200, { "T44" }, "machine", "D12")
u("T50", 3, "Bookshelves & Globe", 39600, { "T47" }, "decor", "Bookshelves")
u("T51", 3, "Trophy Case", 50400, { "T47" }, "decor", "TrophyCase")
u("T52", 3, "Lounge Chairs", 46800, { "T45" }, "decor", "LoungeChairs")
u("T53", 3, "Rooftop Access", 64800, { "T49" }, "decor", "RoofAccess")
u("T54", 4, "Rooftop Garden", 57600, { "T53" }, "decor", "RoofGarden")
u("T55", 4, "Satellite Dish", 72000, { "T53" }, "decor", "Satellite")
u("T56", 4, "Observatory Telescope", 86400, { "T53" }, "decor", "Telescope")
u("T57", 4, "Landing Pad", 100800, { "T53" }, "decor", "LandingPad")
u("T58", 4, "Giant Neon Lab Sign", 129600, { "T53", "T47" }, "decor", "NeonSign")
u("T59", 4, "Rooftop Fountain", 79200, { "T20", "T54" }, "decor", "Fountain")
u("T60", 4, "Golden Brainrot Statue", 180000, { "T58", "T46", "T33", "T27", "T16", "T10", "T05" }, "decor", "GoldenStatue")

local byId: { [string]: Upgrade } = {}
for _, x in list do
	byId[x.id] = table.freeze(x)
end

return table.freeze({
	list = table.freeze(list),
	byId = table.freeze(byId),
	count = #list,
	CAPSTONE = "T60",
})
