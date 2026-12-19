-- Offline arithmetic tests for EconomyRules (run via tests/run.sh). Spec §4, §12.
local Upgrades, Machines, Rules = __mods.UpgradeDefinitions(), __mods.MachineDefinitions(), __mods.EconomyRules()
local passed, failed = 0, 0
local function check(name, cond)
	if cond then passed += 1 else failed += 1; print("FAIL " .. name) end
end
local function set(ids) local s = {} for _, id in ids do s[id] = true end return s end

check("15 upgrades", Upgrades.count == 15)
local expect = { P01=0,P02=30,P03=150,P04=650,P05=2000,P06=6500,P07=350,P08=16000,P09=20,P10=70,P11=200,P12=350,P13=900,P14=1500,P15=2400 }
for id, cost in expect do check("cost " .. id, Upgrades.byId[id].cost == cost) end
check("P15 prereqs", #Upgrades.byId.P15.prereqs == 7)
check("P08 prereqs", Rules.prereqsMet(set{"P06"}, "P08") == false and Rules.prereqsMet(set{"P06","P07"}, "P08"))
check("P02 locked before P01", not Rules.prereqsMet({}, "P02"))
check("P01 open on new plot", Rules.prereqsMet({}, "P01"))
for _, m in Machines.list do check("base div by 4 " .. m.id, m.basePayout % 4 == 0) end

local all = {} for _, u in Upgrades.list do all[u.id] = true end
local machinesOnly = set{"P01","P02","P03","P04","P05","P06"}
check("base income 66/s", Rules.incomePerSecond(machinesOnly) == 66)
check("amp I 82.5/s", Rules.incomePerSecond(set{"P01","P02","P03","P04","P05","P06","P07"}) == 82.5)
check("amp II replaces, 99/s", Rules.incomePerSecond(all) == 99)
check("multiplier 1.5 not 1.875", Rules.multiplier(all) == 1.5)
for _, m in Machines.list do
	local p1 = Rules.payout(m.id, set{"P07"}); local p2 = Rules.payout(m.id, set{"P07","P08"})
	check("integer payouts " .. m.id, p1 == math.floor(p1) and p2 == math.floor(p2))
end
check("P01 payout $4", Rules.payout("D1", set{"P01"}) == 4)
check("decor adds no income", Rules.incomePerSecond(set{"P01","P09","P10","P11"}) == 2)
local noP15 = table.clone(all); noP15.P15 = nil
check("complete with all 15", Rules.isComplete(all))
check("not complete without P15", not Rules.isComplete(noP15))
check("P15 alone not complete", not Rules.isComplete(set{"P15"}))
check("unknown ids ignored in count", Rules.purchasedCount(set{"P01","X99"}) == 1)

local enabled = { P01 = true, P02 = true }
local av = Rules.available({}, enabled)
check("new plot shows only P01", #av == 1 and av[1] == "P01")
av = Rules.available(set{"P01"}, enabled)
check("after P01 shows P02", #av == 1 and av[1] == "P02")

-- Soft-lock check: from any reachable state, something is buyable until complete (greedy walk all orders).
local allEnabled = {} for _, u in Upgrades.list do allEnabled[u.id] = true end
local state, steps = {}, 0
while not Rules.isComplete(state) and steps < 20 do
	local a = Rules.available(state, allEnabled)
	check("no soft-lock at step " .. steps, #a > 0)
	if #a == 0 then break end
	state[a[#a]] = true -- take the last (decor-first-ish) branch
	steps += 1
end
check("greedy path completes", Rules.isComplete(state))

-- Phase 1 timing: first paid machine after P01 (cost 30 at $2/s).
check("P02 affordable after 8 cycles (16s)", 8 * Rules.payout("D1", set{"P01"}) >= 30)

-- Simulated full-run time (instant collect, buy cheapest available when affordable), income-only view.
local s, cash, t = {}, 0, 0
while not Rules.isComplete(s) and t < 3600 do
	local a = Rules.available(s, allEnabled)
	table.sort(a, function(x, y) return Upgrades.byId[x].cost < Upgrades.byId[y].cost end)
	local bought = false
	for _, id in a do
		if Upgrades.byId[id].cost <= cash then cash -= Upgrades.byId[id].cost; s[id] = true; bought = true; break end
	end
	if not bought then t += 1; cash += Rules.incomePerSecond(s) end
end
print(("SIM: all 15 purchases after %d s of income (no walking time)"):format(t))

-- Same greedy run with a walking/collecting overhead of 6 s per purchase (estimate, not measured).
local s2, cash2, t2 = {}, 0, 0
while not Rules.isComplete(s2) and t2 < 3600 do
	local a = Rules.available(s2, allEnabled)
	table.sort(a, function(x, y) return Upgrades.byId[x].cost < Upgrades.byId[y].cost end)
	local id = a[1]
	while cash2 < Upgrades.byId[id].cost do t2 += 1; cash2 += Rules.incomePerSecond(s2) end
	for _ = 1, 6 do t2 += 1; cash2 += Rules.incomePerSecond(s2) end
	cash2 -= Upgrades.byId[id].cost; s2[id] = true
end
print(("SIM: with 6 s walk per purchase, complete at %d s (%.1f min)"):format(t2, t2 / 60))
print(("RESULT: %d passed, %d failed"):format(passed, failed))
