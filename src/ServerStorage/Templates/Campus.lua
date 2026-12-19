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

local function tree(parent: Instance, pos: Vector3, h: number)
	part(parent, "Trunk", Vector3.new(1.2, h, 1.2), CFrame.new(pos + Vector3.new(0, h / 2, 0)), Color3.fromHex("#8C5A3C"), Enum.Material.Wood)
	local crown = part(parent, "Crown", Vector3.new(h * 0.9, h * 0.9, h * 0.9), CFrame.new(pos + Vector3.new(0, h + h * 0.25, 0)), Color3.fromHex("#4FB45A"), Enum.Material.SmoothPlastic, false)
	crown.Shape = Enum.PartType.Ball
end

local function planter(parent: Instance, pos: Vector3, w: number, d: number)
	part(parent, "Planter", Vector3.new(w, 1.6, d), CFrame.new(pos + Vector3.new(0, 0.8, 0)), Theme.white)
	part(parent, "Soil", Vector3.new(w - 0.8, 0.2, d - 0.8), CFrame.new(pos + Vector3.new(0, 1.65, 0)), Color3.fromHex("#5BBF5E"), Enum.Material.Grass, false)
	for i = -1, 1 do
		local bush = part(parent, "Bush", Vector3.new(2.2, 2.2, 2.2), CFrame.new(pos + Vector3.new(i * (w / 3), 2.4, 0)), Color3.fromHex("#3FA857"), Enum.Material.SmoothPlastic, false)
		bush.Shape = Enum.PartType.Ball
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
	for _, a in L.anchors do
		local from, to = L.forecourtFrom, L.forecourtTo
		local mid = a * CFrame.new(0, -0.55, (from + to) / 2)
		part(f, "Forecourt", Vector3.new(14, 0.2, to - from), mid, Color3.fromHex("#C9CED8"), Enum.Material.Pavement)
		for _, sx in { -1, 1 } do
			tree(f, (a * CFrame.new(sx * 43, -1.1, 34)).Position, 7)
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
