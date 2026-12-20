--!strict
-- Plays UI/feedback sounds from server Feedback events (cosmetic only). One pooled Sound per effect.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Sounds = require(Shared:WaitForChild("SoundConfig"))
local Upgrades = require(Shared:WaitForChild("UpgradeDefinitions"))
local Creatures = require(Shared:WaitForChild("CreatureDefinitions"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local folder = Instance.new("Folder")
folder.Name = "LabSounds"
folder.Parent = SoundService

local cache: { [string]: Sound } = {}
local function get(key: string): Sound?
	local def = (Sounds :: any)[key]
	if typeof(def) ~= "table" or def.id == "" then
		return nil
	end
	local s = cache[key]
	if not s then
		s = Instance.new("Sound")
		s.Name = key
		s.SoundId = "rbxassetid://" .. def.id
		s.Volume = def.volume
		s.Parent = folder
		cache[key] = s
	end
	return s
end

local function play(key: string, pitch: number?)
	local s = get(key)
	if s then
		s.PlaybackSpeed = pitch or 1
		s.TimePosition = 0
		s:Play()
	end
end

-- Preload every sound so the first collect/purchase plays on time.
task.spawn(function()
	local list = {}
	for key in Sounds :: any do
		local s = get(key)
		if s then
			table.insert(list, s)
		end
	end
	game:GetService("ContentProvider"):PreloadAsync(list)
end)

local lastCapsule = 0
Remotes:WaitForChild("Feedback").OnClientEvent:Connect(function(f)
	if typeof(f) ~= "table" then
		return
	end
	if f.kind == "collected" then
		play("collect")
	elseif f.kind == "purchased" or f.kind == "claimed" then
		play("purchase")
		local def = Upgrades.byId[f.upgradeId or ""]
		if def and def.effect == "chamber" then
			-- the new creature says hello: its own voice, or the shared chirp at its pitch as a fallback
			local target = def.target or ""
			if get("voice_" .. target) then
				task.delay(0.6, play, "voice_" .. target)
			else
				local species = (Creatures :: any)[target]
				task.delay(0.6, play, "chirp", species and species.chirpPitch or 1)
			end
		end
	elseif f.kind == "insufficient" then
		play("denied")
	elseif f.kind == "complete" then
		play("complete")
	elseif f.kind == "produced" then
		local now = os.clock()
		if now - lastCapsule >= Sounds.CAPSULE_MIN_GAP then
			lastCapsule = now
			task.delay(0.3, play, "capsule")
		end
	end
end)

-- Clicking a creature's tank plays its voice (local only, cosmetic).
local function hookVoice(inst: Instance)
	if inst:IsA("ClickDetector") and inst.Name == "CreatureVoice" then
		inst.MouseClick:Connect(function(who)
			if who ~= game:GetService("Players").LocalPlayer then
				return
			end
			local target = inst:GetAttribute("SpeciesId") or ""
			if get("voice_" .. target) then
				play("voice_" .. target)
			else
				local species = (Creatures :: any)[target]
				play("chirp", species and species.chirpPitch or 1)
			end
		end)
	end
end
for _, d in workspace:GetDescendants() do
	hookVoice(d)
end
workspace.DescendantAdded:Connect(hookVoice)
