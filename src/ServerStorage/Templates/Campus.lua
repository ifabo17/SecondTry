--!strict
-- Shared outdoor campus: ground, promenade, spawn plaza with planters and trees, a forecourt path to each
-- plot and a low distant skyline. Built once at server start; purely decorative.

local Shared = game:GetService("ReplicatedStorage").Shared
local CampusLayout = require(Shared.CampusLayout)
local Theme = require(Shared.ThemeConfig)

local Campus = {}

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, collide: boolean?)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = collide ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Deterministic per-position random, so every server builds the same trees.
local function rng(pos: Vector3): Random
	return Random.new(math.floor(pos.X * 73 + pos.Z * 151))
end

local LEAF = { "#3E9E4A", "#4FB45A", "#5FC266", "#358C42", "#6BBF4E" }
local function leaf(r: Random): Color3
	return Color3.fromHex(LEAF[r:NextInteger(1, #LEAF)])
end

local function blob(parent: Instance, name: string, d: number, at: Vector3, color: Color3)
	local b = part(parent, name, Vector3.new(d, d * 0.85, d), CFrame.new(at), color, Enum.Material.Grass, false)
	b.Shape = Enum.PartType.Ball
	b.CastShadow = true
	return b
end

-- Broadleaf: tapered trunk, two limbs angled up into a full crown of overlapping leaf clusters.
local function broadleaf(parent: Instance, pos: Vector3, h: number, r: Random)
	local bark = Color3.fromHex("#7A4E33")
	part(parent, "Roots", Vector3.new(2, 0.6, 2), CFrame.new(pos + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), bark, Enum.Material.Wood)
	part(parent, "Trunk", Vector3.new(1.3, h * 0.6, 1.3), CFrame.new(pos + Vector3.new(0, h * 0.3, 0)), bark, Enum.Material.Wood)
	part(parent, "Trunk", Vector3.new(0.95, h * 0.45, 0.95), CFrame.new(pos + Vector3.new(0, h * 0.75, 0)), bark, Enum.Material.Wood)
	local tilt = math.rad(35)
	for i = 1, 2 do
		local yaw = r:NextNumber(0, 6.28) + i * math.pi
		local dir = Vector3.new(math.cos(yaw), 0, math.sin(yaw))
		local len = h * 0.45
		local base = pos + Vector3.new(0, h * 0.5, 0)
		local centre = base + dir * math.sin(tilt) * len / 2 + Vector3.new(0, math.cos(tilt) * len / 2, 0)
		-- local +X faces dir after the yaw; rolling about Z by -tilt leans the limb's top outwards
		part(parent, "Branch", Vector3.new(0.55, len, 0.55), CFrame.new(centre) * CFrame.Angles(0, -yaw, 0) * CFrame.Angles(0, 0, -tilt), bark, Enum.Material.Wood)
	end
	local top = pos + Vector3.new(0, h * 1.05, 0)
	local base = leaf(r)
	blob(parent, "Crown", h * 0.85, top, base)
	-- lower ring (darker) hides the limb ends, upper ring rounds the silhouette
	for i = 1, 5 do
		local yaw = i * (2 * math.pi / 5) + r:NextNumber(-0.3, 0.3)
		local off = Vector3.new(math.cos(yaw) * h * 0.42, -h * 0.12, math.sin(yaw) * h * 0.42)
		blob(parent, "Crown", h * r:NextNumber(0.5, 0.62), top + off, base:Lerp(Color3.new(0, 0, 0), 0.12))
	end
	for i = 1, 3 do
		local yaw = i * (2 * math.pi / 3) + r:NextNumber(-0.4, 0.4)
		local off = Vector3.new(math.cos(yaw) * h * 0.22, h * 0.28, math.sin(yaw) * h * 0.22)
		blob(parent, "Crown", h * r:NextNumber(0.45, 0.55), top + off, base:Lerp(Color3.new(1, 1, 0.6), 0.1))
	end
end

-- Pine: trunk plus five round tiers that shrink upwards into a point (stylised conifer).
local function pine(parent: Instance, pos: Vector3, h: number, r: Random)
	part(parent, "Trunk", Vector3.new(0.9, h * 0.35, 0.9), CFrame.new(pos + Vector3.new(0, h * 0.175, 0)), Color3.fromHex("#6B4430"), Enum.Material.Wood)
	local green = Color3.fromHex(r:NextNumber() < 0.5 and "#2F7D45" or "#3A8F4F")
	for i = 0, 4 do
		local w = h * (0.8 - i * 0.15)
		local tier = part(parent, "Needles", Vector3.new(h * 0.2, w, w),
			CFrame.new(pos + Vector3.new(0, h * (0.3 + i * 0.15), 0)) * CFrame.Angles(0, 0, math.rad(90)),
			green:Lerp(Color3.new(1, 1, 1), i * 0.04), Enum.Material.Grass, false)
		tier.Shape = Enum.PartType.Cylinder
	end
	local tip = part(parent, "Needles", Vector3.new(h * 0.12, h * 0.12, h * 0.12), CFrame.new(pos + Vector3.new(0, h * 1.05, 0)), green:Lerp(Color3.new(1, 1, 1), 0.2), Enum.Material.Grass, false)
	tip.Shape = Enum.PartType.Ball
end

local function tree(parent: Instance, pos: Vector3, h: number)
	local r = rng(pos)
	if r:NextNumber() < 0.35 then
		pine(parent, pos, h * 1.25, r)
	else
		broadleaf(parent, pos, h, r)
	end
end

-- Bush: a cluster of 4 leaf lumps in mixed greens, with a few flowers.
local function bush(parent: Instance, pos: Vector3, size: number)
	local r = rng(pos)
	blob(parent, "Bush", size * 1.1, pos + Vector3.new(0, size * 0.1, 0), leaf(r))
	for i = 1, 3 do
		local yaw = i * 2.1 + r:NextNumber(-0.4, 0.4)
		blob(parent, "Bush", size * r:NextNumber(0.6, 0.8), pos + Vector3.new(math.cos(yaw) * size * 0.45, -size * 0.1, math.sin(yaw) * size * 0.45), leaf(r))
	end
	local flower = Color3.fromHex(({ "#FF7AA8", "#FFD84A", "#FFFFFF" })[r:NextInteger(1, 3)])
	for _ = 1, 3 do
		local yaw = r:NextNumber(0, 6.28)
		local f = part(parent, "Flower", Vector3.new(0.35, 0.35, 0.35), CFrame.new(pos + Vector3.new(math.cos(yaw) * size * 0.5, size * 0.3, math.sin(yaw) * size * 0.5)), flower, Enum.Material.SmoothPlastic, false)
		f.Shape = Enum.PartType.Ball
	end
end

local function planter(parent: Instance, pos: Vector3, w: number, d: number)
	part(parent, "Planter", Vector3.new(w, 1.6, d), CFrame.new(pos + Vector3.new(0, 0.8, 0)), Theme.white)
	part(parent, "Soil", Vector3.new(w - 0.8, 0.2, d - 0.8), CFrame.new(pos + Vector3.new(0, 1.65, 0)), Color3.fromHex("#5A3E2B"), Enum.Material.Ground, false)
	for i = -1, 1 do
		bush(parent, pos + Vector3.new(i * (w / 3), 2.6, 0), 2.2)
	end
end

function Campus.build(): Folder
	local existing = workspace:FindFirstChild("Campus")
	if existing then
		return existing :: Folder
	end
	local f = Instance.new("Folder")
	f.Name = "Campus"
	local L = CampusLayout
	part(f, "Ground", L.groundSize, CFrame.new(0, -0.6, 0), Color3.fromRGB(120, 190, 110), Enum.Material.Grass)
	part(f, "Promenade", Vector3.new(L.promenadeLength, 0.2, L.promenadeWidth), CFrame.new(0, -0.05, 0), Color3.fromHex("#C9CED8"), Enum.Material.Pavement)
	for _, sz in { -1, 1 } do -- kerbs
		part(f, "Kerb", Vector3.new(L.promenadeLength, 0.4, 0.8), CFrame.new(0, 0, sz * (L.promenadeWidth / 2 + 0.4)), Theme.navy)
	end
	-- spawn plaza
	part(f, "Plaza", Vector3.new(30, 0.25, 30), CFrame.new(0, -0.02, 0), Color3.fromHex("#E6EEF8"), Enum.Material.Pavement)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = CFrame.new(L.spawn)
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = Theme.cyan
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Parent = f
	for _, x in { -11, 11 } do
		planter(f, Vector3.new(x, 0, -9), 7, 3)
		planter(f, Vector3.new(x, 0, 9), 7, 3)
	end
	-- forecourt from each plot's ramp to the promenade, plus trees between plots
	local planted: { [string]: boolean } = {} -- neighbouring plots share the tree between them
	for _, a in L.anchors do
		local from, to = L.forecourtFrom, L.forecourtTo
		local mid = a * CFrame.new(0, -0.55, (from + to) / 2)
		part(f, "Forecourt", Vector3.new(14, 0.2, to - from), mid, Color3.fromHex("#C9CED8"), Enum.Material.Pavement)
		for _, sx in { -1, 1 } do
			local tp = (a * CFrame.new(sx * 43, -1.1, 34)).Position
			local key = ("%d,%d"):format(math.round(tp.X), math.round(tp.Z))
			if not planted[key] then
				planted[key] = true
				tree(f, tp, 7)
			end
		end
	end
	-- trees along the promenade ends
	for _, x in { -L.promenadeLength / 2 + 6, L.promenadeLength / 2 - 6 } do
		for _, z in { -8, 8 } do
			tree(f, Vector3.new(x, -0.1, z), 8)
		end
	end
	-- low distant skyline (simple blocks, far beyond the campus edge)
	local rng = Random.new(7)
	local r = math.max(L.groundSize.X, L.groundSize.Z) / 2 + 120
	for i = 0, 23 do
		local ang = i / 24 * 2 * math.pi
		local h = rng:NextInteger(30, 90)
		local w = rng:NextInteger(18, 36)
		part(f, "Skyline", Vector3.new(w, h, w), CFrame.new(math.cos(ang) * r, h / 2 - 1, math.sin(ang) * r), Color3.fromHex("#9FB4CF"), Enum.Material.SmoothPlastic, false)
	end
	f.Parent = workspace
	return f
end

return Campus
