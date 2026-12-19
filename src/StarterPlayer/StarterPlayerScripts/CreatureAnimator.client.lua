--!strict
-- One shared, distance-gated idle animator for every display creature on every plot (spec §7, §8).
-- Purely local: moves anchored display parts with BulkMoveTo; never touches gameplay state.

local RunService = game:GetService("RunService")

local MAX_DISTANCE = 90 -- studs from camera; farther creatures freeze in their rest pose
local STEP = 1 / 30

type Entry = {
	model: Model,
	species: string,
	rootCF: CFrame,
	parts: { BasePart },
	rel: { CFrame }, -- rest pose relative to rootCF
	anim: { string? },
	frost: ParticleEmitter?,
	phase: number,
	lastFrost: number,
	scale: number,
}

local entries: { [Model]: Entry } = {}

local function register(model: Model)
	if entries[model] or not model.PrimaryPart then
		return
	end
	local rootCF = model.PrimaryPart.CFrame
	local e: Entry = {
		model = model,
		species = model:GetAttribute("CreatureId") :: string,
		rootCF = rootCF,
		parts = {},
		rel = {},
		anim = {},
		frost = model:FindFirstChild("Frost", true) :: ParticleEmitter?,
		phase = math.random() * 10,
		lastFrost = 0,
		scale = model:GetScale(), -- chamber creatures are scaled up; pivots below are in unscaled studs
	}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d ~= model.PrimaryPart then
			table.insert(e.parts, d)
			table.insert(e.rel, rootCF:ToObjectSpace(d.CFrame))
			e.anim[#e.parts] = d:GetAttribute("Anim") :: string? -- indexed: table.insert(t, nil) is a no-op and would shift tags
		end
	end
	entries[model] = e
	model.AncestryChanged:Connect(function(_, parent)
		if not parent then
			entries[model] = nil
		end
	end)
end

local function consider(inst: Instance)
	if inst:IsA("Model") and inst:GetAttribute("CreatureId") then
		-- Wait for the build-in slide to finish so the rest pose is recorded in place.
		task.delay(1, function()
			if inst.Parent then
				register(inst)
			end
		end)
	end
end

local plots = workspace:WaitForChild("ActivePlots")
for _, d in plots:GetDescendants() do
	consider(d)
end
plots.DescendantAdded:Connect(consider)

-- Rotation about a local pivot point (given in unscaled studs; scaled by the current entry's scale).
local currentScale = 1
local function around(pivot: Vector3, rot: CFrame): CFrame
	local p = pivot * currentScale
	return CFrame.new(p) * rot * CFrame.new(-p)
end

local function wave(t: number, period: number): number
	return math.sin(t * 2 * math.pi / period)
end

-- Per-species pose: returns the body offset and a function giving each animated part's extra transform.
local function pose(e: Entry, t: number): (CFrame, (string, CFrame) -> CFrame)
	if e.species == "toastobot" then
		local loop = t % 3.6
		local pop = if loop > 2.8 then math.sin((loop - 2.8) / 0.8 * math.pi) else 0
		local body = CFrame.new(0, 0.07 * math.abs(wave(t, 0.9)) + 0.15 * pop, 0)
		return body, function(tag, rel)
			if tag == "antenna" then
				return around(Vector3.new(0.55, 3.4, 0.3), CFrame.Angles(0, 0, 0.25 * wave(t, 0.6))) * rel
			elseif tag == "toast" then
				return CFrame.new(0, 0.55 * pop, 0) * rel
			elseif tag == "armL" or tag == "armR" then
				local s = if tag == "armL" then -1 else 1
				return around(Vector3.new(s * 0.95, 2.0, 0), CFrame.Angles(0, 0, s * 1.1 * pop)) * rel
			end
			return rel
		end
	elseif e.species == "melongator" then
		local loop = t % 4.6
		local bounce = if loop > 3.6 then math.abs(math.sin((loop - 3.6) / 1.0 * 2 * math.pi)) * 0.35 else 0
		local blink = loop > 1.8 and loop < 2.0
		local body = CFrame.new(0, 0.03 * wave(t, 2.3) + bounce, 0)
		return body, function(tag, rel)
			if tag == "tail" then
				return around(Vector3.new(0, 0.75, 1.25), CFrame.Angles(0, 0.4 * wave(t, 1.5), 0)) * rel
			elseif tag == "lids" then
				return CFrame.new(0, if blink then -0.14 else 0, 0) * rel
			end
			return rel
		end
	elseif e.species == "bulbowl" then
		local loop = t % 3.2
		local flicker = loop > 2.6 and (math.floor(loop * 20) % 2 == 0)
		local body = CFrame.new(0, 0.05 * wave(t, 1.6), 0)
		return body, function(tag, rel)
			if tag == "wingL" or tag == "wingR" then
				local s = if tag == "wingL" then -1 else 1
				return around(Vector3.new(s * 0.75, 1.5, 0.1), CFrame.Angles(0, 0, s * 0.3 * math.abs(wave(t, 0.7)))) * rel
			elseif tag == "bulb" then
				return CFrame.new(0, if flicker then 0.06 else 0, 0) * around(Vector3.new(0, 2.2, 0), CFrame.Angles(0, 0, 0.12 * wave(t, 2.4))) * rel
			end
			return rel
		end
	elseif e.species == "fanguin" then
		local body = CFrame.Angles(0, 0, 0.1 * wave(t, 1.0)) -- waddle
		return body, function(tag, rel)
			if tag == "fan" then
				return around(Vector3.new(0, 2.75, -0.7), CFrame.Angles(0, 0, t * 9)) * rel
			elseif tag == "wingL" or tag == "wingR" then
				local s = if tag == "wingL" then -1 else 1
				return around(Vector3.new(s * 0.9, 1.8, 0), CFrame.Angles(0, 0, s * 0.25 * math.abs(wave(t, 1.0)))) * rel
			end
			return rel
		end
	elseif e.species == "slothpiano" then
		local loop = t % 6
		local press = if loop > 4.8 then math.sin((loop - 4.8) / 1.2 * math.pi) else 0
		return CFrame.new(), function(tag, rel)
			if tag == "head" then
				return around(Vector3.new(0, 1.9, -0.5), CFrame.Angles(0.15 * wave(t, 5) - 0.1, 0, 0)) * rel
			elseif tag == "key" then
				return CFrame.new(0, -0.05 * press, 0) * rel
			end
			return rel
		end
	else -- fridgeshark
		local body = CFrame.Angles(0, 0, 0.05 * wave(t, 2.4))
		return body, function(tag, rel)
			if tag == "finL" then
				return around(Vector3.new(-0.9, 1.9, 0), CFrame.Angles(0, 0, -0.35 * math.abs(wave(t, 0.8)))) * rel
			elseif tag == "finR" then
				return around(Vector3.new(0.9, 1.9, 0), CFrame.Angles(0, 0, 0.25 * wave(t, 1.6))) * rel
			elseif tag == "tail" then
				return around(Vector3.new(0, 0.95, 0.7), CFrame.Angles(0, 0.35 * wave(t, 1.2), 0)) * rel
			end
			return rel
		end
	end
end

local acc = 0
RunService.RenderStepped:Connect(function(dt)
	acc += dt
	if acc < STEP then
		return
	end
	acc = 0
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = os.clock()
	local parts, cframes = {}, {}
	for _, e in entries do
		if (e.rootCF.Position - camera.CFrame.Position).Magnitude > MAX_DISTANCE then
			continue
		end
		local t = now + e.phase
		currentScale = e.scale
		local body, partPose = pose(e, t)
		local base = e.rootCF * body
		for i, p in e.parts do
			local tag = e.anim[i]
			local rel = if tag then partPose(tag, e.rel[i]) else e.rel[i]
			table.insert(parts, p)
			table.insert(cframes, base * rel)
		end
		if e.frost and now - e.lastFrost > 5 then
			e.lastFrost = now
			e.frost:Emit(6)
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

