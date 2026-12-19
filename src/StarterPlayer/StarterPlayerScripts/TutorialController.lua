--!strict
-- Chooses the single contextual objective line from replicated state (spec §3, §9). Never blocks play.

local TutorialController = {}

function TutorialController.objective(state: any, lastFeedback: string?): string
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
	if state.pending > 0 and (not owned.P02 or lastFeedback == "insufficient") then
		return "Collect your cash"
	end
	if not owned.P02 then
		return "Buy another machine"
	end
	if #state.available == 0 then
		return if state.pending > 0 then "Collect your cash" else "Keep earning cash"
	end
	return "Upgrade your lab"
end

return TutorialController
