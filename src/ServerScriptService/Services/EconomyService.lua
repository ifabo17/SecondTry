--!strict
-- The only code that changes cash and pending cash (spec §4).

local Config = require(game:GetService("ReplicatedStorage").Shared.GameConfig)

local EconomyService = {}
local S: any
local lastCollect: { [Player]: number } = {}

local function isAmount(n: any): boolean
	return typeof(n) == "number" and n >= 0 and n == math.floor(n) and n <= Config.MAX_BALANCE
end

function EconomyService.init(services, _remotes)
	S = services
	game:GetService("Players").PlayerRemoving:Connect(function(p)
		lastCollect[p] = nil
	end)
end

function EconomyService.addPending(player: Player, amount: number)
	local profile = S.PlayerData.get(player)
	if not profile or not isAmount(amount) or amount == 0 then
		return
	end
	local newValue = profile.pendingCash + amount
	if newValue > Config.MAX_BALANCE then
		warn(("[Economy] pending cap reached for %d"):format(player.UserId))
		newValue = Config.MAX_BALANCE
	end
	profile.pendingCash = newValue
	S.State.markDirty(player)
end

-- Moves exactly `pending` to the wallet once. Zero pending awards nothing.
function EconomyService.collect(player: Player)
	local profile = S.PlayerData.get(player)
	if not profile then
		return
	end
	local now = os.clock()
	if lastCollect[player] and now - lastCollect[player] < Config.COLLECT_DEBOUNCE then
		return
	end
	lastCollect[player] = now
	local amount = profile.pendingCash
	if amount <= 0 then
		S.State.feedback(player, { kind = "noCash" })
		return
	end
	local room = Config.MAX_BALANCE - profile.cash
	local moved = math.min(amount, room)
	profile.cash += moved
	profile.pendingCash -= moved
	S.State.feedback(player, { kind = "collected", amount = moved })
	S.State.markDirty(player)
end

-- Atomic check-and-deduct. No yields inside, so it cannot interleave with another request.
function EconomyService.trySpend(player: Player, cost: number): (boolean, number)
	local profile = S.PlayerData.get(player)
	if not profile or not isAmount(cost) then
		return false, 0
	end
	if profile.cash < cost then
		return false, cost - profile.cash
	end
	profile.cash -= cost
	S.State.markDirty(player)
	return true, 0
end

return EconomyService
