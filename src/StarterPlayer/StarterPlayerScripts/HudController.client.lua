--!strict
-- Simulator-style HUD (CEO feedback 2026-12-19): chunky outlined numbers, bevelled gradient bars,
-- drawn icons, short punchy objective, popping toasts. Renders server state only (spec §9).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Upgrades = require(Shared:WaitForChild("UpgradeDefinitions"))
local Tutorial = require(script.Parent:WaitForChild("TutorialController"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local player = Players.LocalPlayer

local INK = Color3.fromHex("#0E1524")
local BIG = Enum.Font.LuckiestGuy
local SMALL = Enum.Font.FredokaOne

local function formatCash(n: number): string
	if n >= 1e12 then
		return ("$%.2fT"):format(n / 1e12)
	elseif n >= 1e9 then
		return ("$%.2fB"):format(n / 1e9)
	elseif n >= 1_000_000 then
		return ("$%.2fM"):format(n / 1_000_000)
	elseif n >= 100_000 then
		return ("$%.1fK"):format(n / 1000)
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

local function stroke(inst: Instance, thickness: number?)
	make("UIStroke", { Color = INK, Thickness = thickness or 3, ApplyStrokeMode = if inst:IsA("TextLabel") then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border }, inst)
end

local function text(parent: Instance, props: { [string]: any }): TextLabel
	local t = make("TextLabel", { BackgroundTransparency = 1, TextScaled = true, Font = BIG, TextColor3 = Color3.new(1, 1, 1) }, parent)
	for k, v in props do
		if k ~= "Stroke" then -- "Stroke" is our outline width, not a TextLabel property
			(t :: any)[k] = v
		end
	end
	stroke(t, props.Stroke or 3)
	return t
end

-- Bevelled bar: drop shadow, dark outline, vertical gradient, light top highlight.
local function bar(parent: Instance, pos: UDim2, size: UDim2, top: Color3, bottom: Color3): Frame
	make("Frame", { Position = pos + UDim2.fromOffset(0, 5), Size = size, BackgroundColor3 = INK, BackgroundTransparency = 0.55, BorderSizePixel = 0 }, parent)
	local shadowCorner = parent:FindFirstChildOfClass("Frame")
	if shadowCorner then
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, shadowCorner)
	end
	local f = make("Frame", { Position = pos, Size = size, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, parent)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(top, bottom) }, f)
	stroke(f, 3)
	local shine = make("Frame", { Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(1, -20, 0.28, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.6, BorderSizePixel = 0 }, f)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, shine)
	return f
end

-- Drawn icons (no image assets needed).
local function cashIcon(parent: Instance, pos: UDim2, size: number)
	local holder = make("Frame", { Position = pos, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = 3 }, parent)
	for i = 2, 0, -1 do
		local bill = make("Frame", {
			Position = UDim2.fromScale(0.05 + i * 0.06, 0.22 + i * 0.08), Size = UDim2.fromScale(0.85, 0.5),
			Rotation = -12 + i * 6, BackgroundColor3 = Color3.fromHex(if i == 0 then "#4CD964" else "#2FA84F"), ZIndex = 3 + (2 - i),
		}, holder)
		make("UICorner", { CornerRadius = UDim.new(0.2, 0) }, bill)
		stroke(bill, 2.5)
		if i == 0 then
			text(bill, { Size = UDim2.fromScale(1, 1), Text = "$", ZIndex = 6, Stroke = 2 })
		end
	end
end

local function coinIcon(parent: Instance, pos: UDim2, size: number)
	local c = make("Frame", { Position = pos, Size = UDim2.fromOffset(size, size), BackgroundColor3 = Color3.fromHex("#FFD24A"), ZIndex = 3 }, parent)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, c)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#FFE680"), Color3.fromHex("#F5A623")) }, c)
	stroke(c, 2.5)
	text(c, { Size = UDim2.fromScale(1, 1), Text = "$", ZIndex = 4, Stroke = 2 })
end

local gui = make("ScreenGui", { Name = "TycoonHUD", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))

-- Left side money stack (vertically centred-high; clear of mobile thumbstick and Roblox top bar).
local money = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.32, 0), Size = UDim2.fromOffset(250, 120), BackgroundTransparency = 1 }, gui)
local cashBar = bar(money, UDim2.fromOffset(34, 6), UDim2.fromOffset(212, 52), Color3.fromHex("#FFFFFF"), Color3.fromHex("#D7E3F2"))
local cashText = text(cashBar, { Position = UDim2.fromOffset(40, 4), Size = UDim2.new(1, -52, 1, -8), Text = "$0", TextColor3 = Color3.fromHex("#5BFF6B"), TextXAlignment = Enum.TextXAlignment.Left })
cashIcon(money, UDim2.fromOffset(0, -6), 72)
local pendingBar = bar(money, UDim2.fromOffset(46, 70), UDim2.fromOffset(186, 38), Color3.fromHex("#FFF6D6"), Color3.fromHex("#F7D97A"))
local pendingText = text(pendingBar, { Position = UDim2.fromOffset(34, 4), Size = UDim2.new(1, -44, 1, -8), Text = "+$0 ready", TextColor3 = Color3.fromHex("#FFD24A"), TextXAlignment = Enum.TextXAlignment.Left })
coinIcon(money, UDim2.fromOffset(30, 66), 44)

-- Top-centre lab progress + objective.
local progress = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(300, 74), BackgroundTransparency = 1 }, gui)
local track = bar(progress, UDim2.fromOffset(0, 0), UDim2.fromOffset(300, 34), Color3.fromHex("#3A4766"), Color3.fromHex("#232D45"))
local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2 }, track)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
make("UIGradient", { Color = ColorSequence.new(Color3.fromHex("#5BFF6B"), Color3.fromHex("#FFD24A")) }, fill)
local labText = text(track, { Size = UDim2.fromScale(1, 1), Text = "LAB 0/" .. Upgrades.count, ZIndex = 3 })
local objective = text(progress, { Position = UDim2.fromOffset(-40, 40), Size = UDim2.fromOffset(380, 30), Text = "", Font = SMALL, TextColor3 = Color3.fromHex("#FFF6D6") })

-- Popping toast, upper middle.
local toast = text(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.24), Size = UDim2.fromOffset(460, 48), Text = "", TextTransparency = 1 })
local toastStroke = toast:FindFirstChildOfClass("UIStroke") :: UIStroke

local state: any = nil
local lastFeedbackKind: string? = nil
local toastToken = 0

local function showToast(msg: string, color: Color3)
	toastToken += 1
	local my = toastToken
	toast.Text = msg
	toast.TextColor3 = color
	toast.TextTransparency = 0
	toastStroke.Transparency = 0
	toast.Size = UDim2.fromOffset(300, 30)
	TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(460, 48) }):Play()
	task.delay(1.6, function()
		if my == toastToken then
			TweenService:Create(toast, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			TweenService:Create(toastStroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
		end
	end)
end

local function bump(label: TextLabel)
	local base = label.Size
	label.Size = base + UDim2.fromOffset(8, 4)
	TweenService:Create(label, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Size = base }):Play()
end

local lastCash = 0
local function render()
	-- The objective is advisory: if it ever errors, the money display must still update.
	local ok, line = pcall(Tutorial.objective, state, lastFeedbackKind)
	objective.Text = "➜ " .. (if ok then line else "Keep earning cash")
	if not ok then
		warn("[HUD] objective failed: " .. tostring(line))
	end
	if not state or not state.loaded then
		return
	end
	cashText.Text = formatCash(state.cash)
	if state.cash ~= lastCash then
		lastCash = state.cash
		bump(cashText)
	end
	pendingText.Text = "+" .. formatCash(state.pending) .. " ready"
	labText.Text = ("LAB %d/%d"):format(state.purchasedCount, state.total)
	TweenService:Create(fill, TweenInfo.new(0.3), { Size = UDim2.fromScale(state.purchasedCount / state.total, 1) }):Play()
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
		showToast("+" .. formatCash(f.amount) .. "!", Color3.fromHex("#5BFF6B"))
	elseif f.kind == "noCash" then
		showToast("Nothing to collect yet", Color3.new(1, 1, 1))
	elseif f.kind == "insufficient" then
		showToast(("Need %s more!"):format(formatCash(f.needed)), Color3.fromHex("#FF5A4E"))
	elseif f.kind == "purchased" then
		local def = Upgrades.byId[f.upgradeId]
		showToast((if def then def.name else "Upgrade") .. "!", Color3.fromHex("#FFD24A"))
	elseif f.kind == "claimed" then
		showToast("Lab claimed!", Color3.fromHex("#5BFF6B"))
	elseif f.kind == "complete" then
		showToast("LABORATORY COMPLETE!", Color3.fromHex("#C9A2FF"))
	end
	render()
end)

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
