--!strict
-- Plot-local anchors in studs (spec §5). Origin = floor centre, +Z = entrance.
-- Claim pad and cash pad overlap on X/Z; they are never shown at the same time (see DECISIONS D4).

local machineZ = { D1 = -22, D2 = -14, D3 = -6, D4 = 2, D5 = 10, D6 = 18 }

local pads: { [string]: Vector2 } = {
	P01 = Vector2.new(-30, -22), P02 = Vector2.new(-30, -14), P03 = Vector2.new(-30, -6),
	P04 = Vector2.new(-30, 2), P05 = Vector2.new(-30, 10), P06 = Vector2.new(-30, 18),
	P07 = Vector2.new(6, 22), P08 = Vector2.new(13, 22),
	P09 = Vector2.new(20, 28), P10 = Vector2.new(14, -18), P11 = Vector2.new(31, -26),
	P12 = Vector2.new(14, -5), P13 = Vector2.new(31, 19), P14 = Vector2.new(14, 8), P15 = Vector2.new(22, 19),
}

local machines: { [string]: Vector2 } = {}
for id, z in machineZ do
	machines[id] = Vector2.new(-19, z)
end

return table.freeze({
	size = Vector3.new(78, 1, 64),
	conveyorX = -8,
	conveyorZ = { from = -24, to = 24 },
	conveyorWidth = 4,
	machines = table.freeze(machines),
	machineSize = Vector3.new(7, 7, 6),
	pads = table.freeze(pads),
	padSize = Vector3.new(4, 0.4, 4),
	collector = Vector2.new(-8, 25),
	cashPad = Vector2.new(-1, 27),
	cashPadSize = Vector3.new(5, 0.4, 5),
	claimPad = Vector2.new(0, 30),
	claimPadSize = Vector3.new(6, 0.4, 4),
	entrance = Vector2.new(0, 32),
	ownerSign = Vector2.new(-14, 31),
	chambers = table.freeze({ toastobot = Vector2.new(23, -18), melongator = Vector2.new(23, -5), fridgeshark = Vector2.new(23, 8) }),
	chamberSize = Vector3.new(8, 9, 8),
	amplifierZ = 20, -- scanner gate straddling the belt (decision D8)
	desk = Vector2.new(27, 25),
})
