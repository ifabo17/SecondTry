--!strict
-- Server entry point: creates remotes, wires services, starts schedulers. The only server Script.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function ensure(parent: Instance, className: string, name: string): Instance
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing
	end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = parent
	return inst
end

local remotesFolder = ensure(ReplicatedStorage, "Folder", "Remotes")
local remotes = {
	StateChanged = ensure(remotesFolder, "RemoteEvent", "StateChanged") :: RemoteEvent,
	Feedback = ensure(remotesFolder, "RemoteEvent", "Feedback") :: RemoteEvent,
	RequestState = ensure(remotesFolder, "RemoteFunction", "RequestState") :: RemoteFunction,
}

local Services = script.Parent:WaitForChild("Services")
local services = {
	PlayerData = require(Services.PlayerDataService),
	State = require(Services.StateService),
	Economy = require(Services.EconomyService),
	Production = require(Services.ProductionService),
	Purchase = require(Services.PurchaseService),
	Plot = require(Services.PlotService),
}

-- init order matters only for side effects; services reach each other through `services` lazily.
for _, name in { "PlayerData", "State", "Economy", "Production", "Purchase", "Plot" } do
	(services :: any)[name].init(services, remotes)
end

print("[Bootstrap] Brainrot Laboratory Tycoon server ready")
