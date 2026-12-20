--!strict
-- Tiny geometry kit for procedural toy-like art. All parts anchored; detail parts don't collide.
-- Positions are relative to a base CFrame passed by the caller.

local Theme = require(game:GetService("ReplicatedStorage").Shared.ThemeConfig)

local Parts = {}

export type Opts = { [string]: any }

local function apply(p: BasePart, color: Color3 | string, opts: Opts?)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	p.Color = if typeof(color) == "string" then Theme.hex(color) else color
	for k, v in opts or {} do
		(p :: any)[k] = v
	end
end

function Parts.block(parent: Instance, name: string, cf: CFrame, size: Vector3, color: Color3 | string, opts: Opts?): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	apply(p, color, opts)
	p.Parent = parent
	return p
end

-- Ellipsoid fitted to `size` (SpecialMesh sphere).
function Parts.ellipsoid(parent: Instance, name: string, cf: CFrame, size: Vector3, color: Color3 | string, opts: Opts?): BasePart
	local p = Parts.block(parent, name, cf, size, color, opts)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

function Parts.ball(parent: Instance, name: string, cf: CFrame, d: number, color: Color3 | string, opts: Opts?): BasePart
	local p = Parts.block(parent, name, cf, Vector3.new(d, d, d), color, opts)
	p.Shape = Enum.PartType.Ball
	return p
end

-- Cylinder whose axis runs along local `axis` ("X", "Y" or "Z").
function Parts.cylinder(parent: Instance, name: string, cf: CFrame, length: number, d: number, color: Color3 | string, axis: string?, opts: Opts?): BasePart
	local rot = if axis == "Y" then CFrame.Angles(0, 0, math.rad(90)) elseif axis == "Z" then CFrame.Angles(0, math.rad(90), 0) else CFrame.new()
	local p = Parts.block(parent, name, cf * rot, Vector3.new(length, d, d), color, opts)
	p.Shape = Enum.PartType.Cylinder
	return p
end

function Parts.wedge(parent: Instance, name: string, cf: CFrame, size: Vector3, color: Color3 | string, opts: Opts?): BasePart
	local p = Instance.new("WedgePart")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	apply(p, color, opts)
	p.Parent = parent
	return p
end

-- Rounded-looking box: core block plus cylinders on its four vertical edges and a top/bottom rim.
function Parts.roundedBox(parent: Instance, name: string, cf: CFrame, size: Vector3, r: number, color: Color3 | string, opts: Opts?): BasePart
	local core = Parts.block(parent, name, cf, Vector3.new(size.X - 2 * r, size.Y, size.Z), color, opts)
	Parts.block(parent, name .. "_W", cf, Vector3.new(size.X, size.Y, size.Z - 2 * r), color, opts)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Parts.cylinder(parent, name .. "_E", cf * CFrame.new(sx * (size.X / 2 - r), 0, sz * (size.Z / 2 - r)), size.Y, 2 * r, color, "Y", opts)
		end
	end
	return core
end

return Parts
