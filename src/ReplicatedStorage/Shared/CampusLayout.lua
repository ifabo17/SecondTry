--!strict
-- Six-plot campus (spec §5 campus + §11 Phase 4). A promenade runs along world X through the origin;
-- three plots sit on each side facing it (2 x 3). Plot fronts are FRONT_OFFSET studs from the centre line,
-- which leaves room for each plot's entrance arch (local z +37) and path lights (local z +42..+48).

local PLOT_DEPTH_HALF = 32
local FRONT_OFFSET = 30 -- promenade half-width plus the plot's own forecourt
local SPACING_X = 86 -- 78-stud plot + 8-stud gap
local CENTRE_Z = FRONT_OFFSET + PLOT_DEPTH_HALF

local anchors: { CFrame } = {}
for i, x in { -SPACING_X, 0, SPACING_X } do
	-- South row faces +Z (north); north row is rotated 180 degrees to face -Z. Same template either way.
	anchors[i] = CFrame.new(x, 0.5, -CENTRE_Z)
	anchors[i + 3] = CFrame.new(x, 0.5, CENTRE_Z) * CFrame.Angles(0, math.pi, 0)
end

return table.freeze({
	anchors = table.freeze(anchors),
	promenadeWidth = 24,
	promenadeLength = 2 * SPACING_X + 100,
	groundSize = Vector3.new(2 * SPACING_X + 160, 1, 2 * (CENTRE_Z + PLOT_DEPTH_HALF) + 60),
	spawn = Vector3.new(0, -0.4, 0),
	forecourtFrom = PLOT_DEPTH_HALF + 3, -- plot-local z where the forecourt paving starts (after the ramp)
	forecourtTo = CENTRE_Z - 12, -- plot-local z where it meets the promenade
})
