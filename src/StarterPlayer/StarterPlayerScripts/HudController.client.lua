--!strict
-- Compact HUD: Cash, Ready to collect, Lab n/15 with progress bar, objective line, toast feedback.
-- Renders server state only (spec §9).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ThemeConfig"))
local Upgrades = require(ReplicatedStorage.Shared.UpgradeDefinitions)
local Tutorial = require(script.Parent:WaitForChild("TutorialController"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local player = Players.LocalPlayer

local function formatCash(n: number): string
	if n >= 1_000_000 then
		return ("$%.1fM"):format(n / 1_000_000)
	elseif n >= 100_000 then
		return ("$%.0fK"):format(n / 1000)
	end
	local s = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return "$" .. s
end

local function make(className: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(className)
	for k, v in props do
		(inst :: any)[k] = v
	end
	inst.Parent = parent
	return inst
end

local gui = make("ScreenGui", { Name = "TycoonHUD", ResetOnSpawn = false, IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))

-- Top-left card, below Roblox's top bar; leaves bottom area free for mobile thumbstick/jump.
local card = make("Frame", { Position = UDim2.new(0, 12, 0, 12), Size = UDim2.fromOffset(250, 128), BackgroundColor3 = Theme.navy, BackgroundTransparency = 0.15 }, gui)
make("UICorner", { CornerRadius = UDim.new(0, 14) }, card)
make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.1 }, card)
make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 8) }, card)
make("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = "CASH", TextColor3 = Theme.white, Font = Theme.font, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left }, card)
local cashLabel = make("TextLabel", { Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "$0", TextColor3 = Theme.amber, Font = Theme.font, TextSize = 36, TextXAlignment = Enum.TextXAlignment.Left }, card)
local coin = make("Frame", { Position = UDim2.fromOffset(0, 55), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Theme.amber }, card)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, coin)
make("UIStroke", { Color = Color3.fromHex("#C98A1A"), Thickness = 2 }, coin)
local pendingLabel = make("TextLabel", { Position = UDim2.fromOffset(22, 54), Size = UDim2.new(1, -22, 0, 18), BackgroundTransparency = 1, Text = "Ready to collect: $0", TextColor3 = Theme.green, Font = Theme.font, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left }, card)
local labLabel = make("TextLabel", { Position = UDim2.fromOffset(0, 78), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = "Lab 0/15", TextColor3 = Theme.white, Font = Theme.font, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left }, card)
local barBack = make("Frame", { Position = UDim2.fromOffset(0, 100), Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = Theme.text, BorderSizePixel = 0 }, card)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, barBack)
local barFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.cyan, BorderSizePixel = 0 }, barBack)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, barFill)

-- Objective pill, top-centre.
local objective = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(340, 40), BackgroundColor3 = Theme.navy, BackgroundTransparency = 0.15, Text = "", TextColor3 = Theme.white, Font = Theme.font, TextSize = 20 }, gui)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, objective)
make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, objective)

-- Toast feedback, upper-middle so it never covers touch controls.
local toast = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 60), Size = UDim2.fromOffset(320, 36), BackgroundColor3 = Theme.navy, BackgroundTransparency = 1, TextTransparency = 1, Text = "", TextColor3 = Theme.white, Font = Theme.font, TextSize = 18 }, gui)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, toast)

local state: any = nil
local lastFeedbackKind: string? = nil
local toastToken = 0

local function showToast(text: string, color: Color3)
	toastToken += 1
	local my = toastToken
	toast.Text = text
	toast.BackgroundColor3 = color
	toast.BackgroundTransparency = 0.1
	toast.TextTransparency = 0
	task.delay(1.8, function()
		if my == toastToken then
			TweenService:Create(toast, TweenInfo.new(0.3), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
		end
	end)
end

local function render()
	if not state or not state.loaded then
		objective.Text = Tutorial.objective(state, lastFeedbackKind)
		return
	end
	cashLabel.Text = formatCash(state.cash)
	pendingLabel.Text = "Ready to collect: " .. formatCash(state.pending)
	labLabel.Text = ("Lab %d/%d"):format(state.purchasedCount, state.total)
	barFill.Size = UDim2.fromScale(state.purchasedCount / state.total, 1)
	objective.Text = Tutorial.objective(state, lastFeedbackKind)
end

Remotes:WaitForChild("StateChanged").OnClientEvent:Connect(function(s)
	state = s
	render()
end)

Remotes:WaitForChild("Feedback").OnClientEvent:Connect(function(f)
	if typeof(f) ~= "table" then
		return
	end
	lastFeedbackKind = f.kind
	if f.kind == "collected" then
		showToast("+" .. formatCash(f.amount) .. " collected!", Theme.metalBlue)
	elseif f.kind == "noCash" then
		showToast("No cash ready", Theme.navy)
	elseif f.kind == "insufficient" then
		showToast(("Need %s more"):format(formatCash(f.needed)), Theme.coral)
	elseif f.kind == "purchased" then
		local def = Upgrades.byId[f.upgradeId]
		showToast("Unlocked: " .. (if def then def.name else "upgrade"), Theme.metalBlue)
	elseif f.kind == "claimed" then
		showToast("Lab claimed!", Theme.metalBlue)
	elseif f.kind == "complete" then
		showToast("Laboratory Complete!", Theme.purple)
	end
	render()
end)

-- Initial state (bounded retries; StateChanged covers later updates).
task.spawn(function()
	for _ = 1, 5 do
		local ok, s = pcall(function()
			return (Remotes:WaitForChild("RequestState") :: RemoteFunction):InvokeServer()
		end)
		if ok and s then
			state = s
			render()
			return
		end
		task.wait(1)
	end
end)
render()
