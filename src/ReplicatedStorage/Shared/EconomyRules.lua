--!strict
-- Pure, side-effect-free economy rules shared by server services and offline tests.

local Upgrades = require(script.Parent.UpgradeDefinitions)
local Machines = require(script.Parent.MachineDefinitions)

export type PurchaseSet = { [string]: boolean }

local EconomyRules = {}

-- Highest owned multiplier wins: Amplifier II replaces I, never stacks (spec §4).
function EconomyRules.multiplier(purchases: PurchaseSet): number
	local m = 1
	for id in purchases do
		local u = Upgrades.byId[id]
		if u and u.effect == "multiplier" and u.value and u.value > m then
			m = u.value
		end
	end
	return m
end

function EconomyRules.payout(machineId: string, purchases: PurchaseSet): number
	local def = Machines.byId[machineId]
	assert(def, "unknown machine " .. machineId)
	local value = def.basePayout * EconomyRules.multiplier(purchases)
	assert(value == math.floor(value), "non-integer payout")
	return value
end

function EconomyRules.activeMachines(purchases: PurchaseSet): { string }
	local out = {}
	for _, m in Machines.list do
		if purchases[m.upgradeId] then
			table.insert(out, m.id)
		end
	end
	return out
end

function EconomyRules.incomePerSecond(purchases: PurchaseSet): number
	local total = 0
	for _, id in EconomyRules.activeMachines(purchases) do
		total += EconomyRules.payout(id, purchases) / Machines.byId[id].cycleSeconds
	end
	return total
end

function EconomyRules.prereqsMet(purchases: PurchaseSet, upgradeId: string): boolean
	local u = Upgrades.byId[upgradeId]
	if not u then
		return false
	end
	for _, p in u.prereqs do
		if not purchases[p] then
			return false
		end
	end
	return true
end

-- Upgrades whose pads should be visible: not owned, prereqs met, enabled this phase.
function EconomyRules.available(purchases: PurchaseSet, enabled: { [string]: boolean }): { string }
	local out = {}
	for _, u in Upgrades.list do
		if enabled[u.id] and not purchases[u.id] and EconomyRules.prereqsMet(purchases, u.id) then
			table.insert(out, u.id)
		end
	end
	return out
end

function EconomyRules.purchasedCount(purchases: PurchaseSet): number
	local n = 0
	for id, owned in purchases do
		if owned and Upgrades.byId[id] then
			n += 1
		end
	end
	return n
end

function EconomyRules.isComplete(purchases: PurchaseSet): boolean
	return EconomyRules.purchasedCount(purchases) == Upgrades.count
end

return EconomyRules
