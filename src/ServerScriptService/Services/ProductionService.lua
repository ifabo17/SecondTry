--!strict
-- One server scheduler for all owners' machines, driven by os.clock (spec §4). Credits pending cash
-- when a cycle completes; visuals are told afterwards and never decide payouts.

local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.GameConfig)
local Machines = require(Shared.MachineDefinitions)
local Rules = require(Shared.EconomyRules)

local ProductionService = {}
local S: any
local schedules: { [Player]: { [string]: number } } = {} -- machineId -> next completion time

-- Adds newly unlocked machines; existing timers are kept so repeated calls never double-schedule.
function ProductionService.refresh(player: Player)
	local profile = S.PlayerData.get(player)
	if not profile then
		return
	end
	local sched = schedules[player] or {}
	schedules[player] = sched
	local now = os.clock()
	for _, id in Rules.activeMachines(profile.purchases) do
		if not sched[id] then
			sched[id] = now + Machines.byId[id].cycleSeconds
		end
	end
end

function ProductionService.stop(player: Player)
	schedules[player] = nil
end

local function step()
	local now = os.clock()
	for player, sched in schedules do
		local profile = S.PlayerData.get(player)
		if not profile then
			schedules[player] = nil
			continue
		end
		local total = 0
		local produced = {}
		for id, nextAt in sched do
			local cycle = Machines.byId[id].cycleSeconds
			local n = 0
			while now >= nextAt and n < Config.MAX_CATCHUP_CYCLES do
				nextAt += cycle
				n += 1
			end
			if now >= nextAt then -- hitch longer than the cap: skip ahead, no burst payout
				nextAt = now + cycle
			end
			sched[id] = nextAt
			if n > 0 then
				local amount = Rules.payout(id, profile.purchases) * n
				total += amount
				table.insert(produced, { machineId = id, amount = amount })
			end
		end
		if total > 0 then
			S.Economy.addPending(player, total)
			S.State.feedback(player, { kind = "produced", items = produced, total = total })
		end
	end
end

function ProductionService.init(services, _remotes)
	S = services
	task.spawn(function()
		while true do
			task.wait(Config.PRODUCTION_TICK)
			local ok, err = pcall(step)
			if not ok then
				warn("[Production] " .. tostring(err))
			end
		end
	end)
end

return ProductionService
