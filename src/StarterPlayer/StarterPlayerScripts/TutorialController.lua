--!strict
-- Chooses the single contextual objective line from replicated state (spec §3, §9). Never blocks play.

local Upgrades = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UpgradeDefinitions"))

local TutorialController = {}

function TutorialController.objective(state: any, _lastFeedback: string?): string
	if state and state.loadFailed then
		return "Couldn't load your lab. Please rejoin."
	end
	if not state or not state.loaded then
		return "Loading your lab..."
	end
	if not state.plotName then
		return "Claim an available lab"
	end
	local owned: { [string]: boolean } = {}
	for _, id in state.purchased do
		owned[id] = true
	end
	if not owned.P01 then
		return "Start your first machine"
	end
	if state.purchasedCount >= state.total then
		return "Laboratory Complete!"
	end
	local cheapest = math.huge
	for _, id in state.available do
		cheapest = math.min(cheapest, Upgrades.byId[id].cost)
	end
	if state.cash >= cheapest then
		return if owned.P02 then "Upgrade your lab" else "Buy another machine"
	end
	if state.pending > 0 and state.cash + state.pending >= cheapest then
		return "Collect your cash"
	end
	return "Keep earning cash"
end

return TutorialController
