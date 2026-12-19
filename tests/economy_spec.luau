-- Offline arithmetic tests for EconomyRules + SaveMigration (run via tests/run.sh).
-- Spec §4, §12 and docs/TOWER_SPEC.md (60-button Research Tower).
local Upgrades, Machines, Rules, Migration = __mods.UpgradeDefinitions(), __mods.MachineDefinitions(), __mods.EconomyRules(), __mods.SaveMigration()
local passed, failed = 0, 0
local function check(name, cond)
	if cond then passed += 1 else failed += 1; print("FAIL " .. name) end
end
local function set(ids) local s = {} for _, id in ids do s[id] = true end return s end

-- Table integrity
check("60 upgrades", Upgrades.count == 60)
check("12 machines", #Machines.list == 12)
for i, u in Upgrades.list do
	check("id order " .. u.id, u.id == ("T%02d"):format(i))
	for _, p in u.prereqs do
		check("prereq exists " .. u.id .. "->" .. p, Upgrades.byId[p] ~= nil and Upgrades.byId[p].order < u.order)
	end
	check("floor range " .. u.id, u.floor >= 1 and u.floor <= 4)
end
for _, m in Machines.list do
	check("base div by 4 " .. m.id, m.basePayout % 4 == 0)
	local u = Upgrades.byId[m.upgradeId]
	check("machine upgrade links " .. m.id, u ~= nil and u.effect == "machine" and u.target == m.id)
end
-- Spec price spot checks (TOWER_SPEC tables)
local expect = { T01 = 0, T02 = 15, T09 = 350, T18 = 5000, T21 = 4500, T22 = 4880, T28 = 12000, T36 = 37500, T41 = 43200, T48 = 108000, T49 = 115200, T58 = 129600, T60 = 180000 }
for id, cost in expect do check("cost " .. id, Upgrades.byId[id].cost == cost) end
check("T60 needs 7", #Upgrades.byId.T60.prereqs == 7)
check("T02 locked before T01", not Rules.prereqsMet({}, "T02"))
check("T01 open on new plot", Rules.prereqsMet({}, "T01"))
check("T28 needs T09", not Rules.prereqsMet(set{"T24"}, "T28") and Rules.prereqsMet(set{"T24","T09"}, "T28"))

-- Income
local all = {} for _, u in Upgrades.list do all[u.id] = true end
local machinesOnly = {} for _, m in Machines.list do machinesOnly[m.upgradeId] = true end
check("base income 1042/s", Rules.incomePerSecond(machinesOnly) == 1042)
check("amp III replaces, 2084/s", Rules.incomePerSecond(all) == 2084)
check("multiplier 2 not stacked", Rules.multiplier(all) == 2)
check("amp II alone 1.5", Rules.multiplier(set{"T09","T28"}) == 1.5)
for _, m in Machines.list do
	for _, s in { set{"T09"}, set{"T09","T28"}, set{"T09","T28","T48"} } do
		local p = Rules.payout(m.id, s)
		check("integer payout " .. m.id, p == math.floor(p))
	end
end
check("T01 payout $4", Rules.payout("D1", set{"T01"}) == 4)
check("decor adds no income", Rules.incomePerSecond(set{"T01","T02","T05","T06"}) == 2)
local noCap = table.clone(all); noCap.T60 = nil
check("complete with all 60", Rules.isComplete(all))
check("not complete without T60", not Rules.isComplete(noCap))
check("unknown ids ignored in count", Rules.purchasedCount(set{"T01","X99","P01"}) == 1)

local enabled = { T01 = true, T02 = true, T03 = true }
local av = Rules.available({}, enabled)
check("new plot shows only T01", #av == 1 and av[1] == "T01")

-- Soft-lock check: walk two different orders to completion.
local allEnabled = {} for _, u in Upgrades.list do allEnabled[u.id] = true end
for _, pickLast in { true, false } do
	local state, steps = {}, 0
	while not Rules.isComplete(state) and steps < 70 do
		local a = Rules.available(state, allEnabled)
		if #a == 0 then check("no soft-lock", false) break end
		state[if pickLast then a[#a] else a[1]] = true
		steps += 1
	end
	check("path completes (" .. tostring(pickLast) .. ")", Rules.isComplete(state))
end

-- Migration: schema 1 (P01-P15) -> schema 2 (T IDs)
local v1All = { schemaVersion = 1, cash = 123, purchases = {} }
for i = 1, 15 do v1All.purchases[("P%02d"):format(i)] = true end
local m2 = Migration.migrate(v1All)
check("migrated schema 2", m2.schemaVersion == 2 and m2.cash == 123)
local n = 0 for _ in m2.purchases do n += 1 end
check("15 alpha buys -> 16 tower buys", n == 16)
check("P06 -> T18 (Squalino Mk II)", m2.purchases.T18 == true)
check("P08 -> T28 amp II", m2.purchases.T28 == true and Rules.multiplier(m2.purchases) == 1.5)
check("income preserved 99/s", Rules.incomePerSecond(m2.purchases) == 99)
check("no P ids left", m2.purchases.P01 == nil)
check("v1 without version field", Migration.migrate({ purchases = { P01 = true } }).purchases.T01 == true)
check("v2 untouched", Migration.migrate({ schemaVersion = 2, purchases = { T05 = true } }).purchases.T05 == true)
check("non-table passthrough", Migration.migrate(nil) == nil)
-- every migrated purchase is valid or grandfathered
for id in m2.purchases do
	check("migrated valid " .. id, Rules.prereqsMet(m2.purchases, id) or Migration.GRANDFATHERED[id] == true)
end

-- Timing (TOWER_SPEC): greedy cheapest-first with 8 s walking per purchase.
local s, cash, t, gap, last, marks = {}, 0, 0, 0, 0, {}
while not Rules.isComplete(s) and t < 7200 do
	local a = Rules.available(s, allEnabled)
	table.sort(a, function(x, y) return Upgrades.byId[x].cost < Upgrades.byId[y].cost end)
	local id = a[1]
	while cash < Upgrades.byId[id].cost do t += 1; cash += Rules.incomePerSecond(s) end
	for _ = 1, 8 do t += 1; cash += Rules.incomePerSecond(s) end
	cash -= Upgrades.byId[id].cost; s[id] = true
	gap = math.max(gap, t - last); last = t; marks[id] = t
end
print(("SIM: 60 buttons in %.1f min (8 s walk each); floor 2 slab %.1f min, floor 3 slab %.1f min, longest gap %d s")
	:format(t / 60, marks.T22 / 60, marks.T42 / 60, gap))
check("full run 45-60 min", t >= 45 * 60 and t <= 60 * 60)
check("no wait over 3 min", gap <= 180)
print(("RESULT: %d passed, %d failed"):format(passed, failed))
