--!strict
-- Plot-local anchors in studs (spec §5 + docs/TOWER_SPEC.md). Origin = ground-floor centre, +Z = entrance.
-- Positions are Vector3(x, floor, z): floor 1-3 are storeys, 4 is the roof deck. Use PlotLayout.y(floor)
-- for the floor-top height. Claim pad and cash pad overlap; they are never shown together (D4).
--
-- Stair lanes (6 studs wide, 14 steps of 1 x 2 studs) switch back up the right side:
--   Stairs2: x 32..38, floor 1 -> 2, rising from z 4 to z -24 (landing z -31..-24)
--   Stairs3: x 25..31, floor 2 -> 3, rising from z -24 to z 4  (landing z 4..10)
--   Roof:    x 32..38, floor 3 -> roof, same footprint as Stairs2
-- Each upper slab leaves a hole over the lane that rises into it.

local FLOOR_HEIGHT = 14

local function v(x: number, floor: number, z: number): Vector3
	return Vector3.new(x, floor, z)
end

local pads: { [string]: Vector3 } = {
	-- Floor 1: machine row (x -30), chamber row (x 14), centre aisle (x 4)
	T01 = v(-30, 1, -22), T03 = v(-30, 1, -14), T07 = v(-30, 1, -6), T12 = v(-30, 1, 2), T15 = v(-30, 1, 10), T18 = v(-30, 1, 18),
	T05 = v(14, 1, -18), T10 = v(14, 1, -5), T16 = v(14, 1, 8),
	T09 = v(6, 1, 22), T02 = v(20, 1, 28), T19 = v(13, 1, 22), T20 = v(-24, 1, 27), T17 = v(30, 1, -28),
	T04 = v(4, 1, -24), T06 = v(4, 1, -16), T08 = v(4, 1, -8), T11 = v(4, 1, 0), T13 = v(4, 1, 8), T14 = v(4, 1, 15),
	T21 = v(35, 1, 8),
	-- Floor 2
	T22 = v(35, 2, -28),
	T24 = v(-30, 2, -22), T29 = v(-30, 2, -14), T32 = v(-30, 2, -6), T36 = v(-30, 2, 2),
	T27 = v(7, 2, -18), T33 = v(7, 2, -4), T28 = v(2, 2, 12), T26 = v(-2, 2, 4),
	T23 = v(20, 2, -28), T25 = v(12, 2, -28), T40 = v(4, 2, -28), T41 = v(28, 2, -28),
	T30 = v(-24, 2, 22), T31 = v(-16, 2, 22), T34 = v(-8, 2, 22), T35 = v(0, 2, 22), T37 = v(8, 2, 22), T38 = v(16, 2, 22), T39 = v(22, 2, 14),
	-- Floor 3
	T42 = v(28, 3, 7),
	T44 = v(-30, 3, -22), T49 = v(-30, 3, -14), T46 = v(7, 3, -18), T48 = v(0, 3, -4),
	T43 = v(12, 3, -28), T45 = v(4, 3, -28), T47 = v(-4, 3, 22), T50 = v(4, 3, 22), T51 = v(12, 3, 22), T52 = v(20, 3, 22),
	T53 = v(35, 3, 8),
	-- Roof
	T54 = v(-20, 4, -20), T55 = v(-20, 4, 0), T56 = v(0, 4, -20), T57 = v(0, 4, 8), T58 = v(-20, 4, 20), T59 = v(14, 4, 20), T60 = v(14, 4, 6),
}

local machines: { [string]: Vector3 } = {
	D1 = v(-19, 1, -22), D2 = v(-19, 1, -14), D3 = v(-19, 1, -6), D4 = v(-19, 1, 2), D5 = v(-19, 1, 10), D6 = v(-19, 1, 18),
	D7 = v(-19, 2, -22), D8 = v(-19, 2, -14), D9 = v(-19, 2, -6), D10 = v(-19, 2, 2),
	D11 = v(-19, 3, -22), D12 = v(-19, 3, -14),
}

-- One belt per storey on x -8. Upper belts end in a drop tube; the ground belt ends at the collector.
local belts = table.freeze({
	[1] = table.freeze({ from = -24, to = 24 }),
	[2] = table.freeze({ from = -24, to = 6 }),
	[3] = table.freeze({ from = -24, to = -10 }),
})

return table.freeze({
	size = Vector3.new(78, 1, 64),
	floorHeight = FLOOR_HEIGHT,
	y = function(floor: number): number
		return (floor - 1) * FLOOR_HEIGHT
	end,
	conveyorX = -8,
	conveyorZ = belts[1],
	belts = belts,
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
	ownerSign = Vector2.new(-27, 33.2), -- just outside the front wall, clear of the entrance arch posts
	chambers = table.freeze({
		toastobot = v(23, 1, -18), melongator = v(23, 1, -5), fridgeshark = v(23, 1, 8),
		bulbowl = v(16, 2, -18), fanguin = v(16, 2, -4), slothpiano = v(16, 3, -18),
	}),
	chamberSize = Vector3.new(8, 9, 8),
	amplifierZ = 20, -- scanner gate straddling the ground belt (decision D8); tiers replace each other
	desk = Vector2.new(27, 25), -- reception desk, floor 1
	directorDesk = Vector2.new(18, 12), -- floor 3
	stairs = table.freeze({
		Stairs2 = table.freeze({ x = 35, floor = 1, zBottom = 4, zTop = -24 }),
		Stairs3 = table.freeze({ x = 28, floor = 2, zBottom = -24, zTop = 4 }),
		RoofAccess = table.freeze({ x = 35, floor = 3, zBottom = 4, zTop = -24 }),
	}),
	stairWidth = 6,
	-- Slab holes over the lane rising into each storey: {xMin, xMax, zMin, zMax}
	holes = table.freeze({
		[2] = table.freeze({ 32, 38, -24, 4 }),
		[3] = table.freeze({ 25, 31, -24, 4 }),
		[4] = table.freeze({ 32, 38, -24, 4 }),
	}),
})
