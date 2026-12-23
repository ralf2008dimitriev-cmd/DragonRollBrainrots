-- Coins: every brainrot on a base pops what it earned now and then, a gold "+$<income x EVERY>" rising and fading just
-- over its name label, so a base looks like it pays (visual only; Plots gives each brainrot its Income attribute). Only
-- near the player, and nothing with Animations off in Settings. One reused BillboardGui per brainrot, one Heartbeat loop.
-- Studio only: build/checks/coins.luau asks through DevCoins how many popped in the last 5 s.
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Util = require(RS:WaitForChild("Util"))
local UI = require(script.Parent:WaitForChild("UIKit"))
local plots = workspace:WaitForChild("Plots")

-- every Income is a multiple of $0.50, so income x 2 always shows exactly (Util.Money floors)
local EVERY, LIFE, REACH = 2, 1.2, 120
local TEXT_H, GAP, RISE = 30, 4, 40 -- pixels, like the name label: the pop starts GAP above it and rises RISE
local pops = {} -- [brainrot model] = { gui, label, stroke, root, top, next, started }
local recent = {} -- when pops started, for the Studio probe
local player = game:GetService("Players").LocalPlayer

-- near the player's character (the camera only as a fallback: it stops following while the screen is locked)
local function viewer()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return root and root.Position or workspace.CurrentCamera.CFrame.Position
end

local function popFor(m)
	local p = pops[m]
	if p and p.gui.Parent then return p end
	-- the name label (BrainrotVisuals.Billboard) is sized in pixels, so the pop is too: a gui centred on the label, the
	-- text right above it, so it clears the label at any distance and stays low under the deck above when close
	local name, root = m:FindFirstChild("Label"), m.PrimaryPart
	if not (name and name.Adornee and root) then return nil end -- not streamed in yet
	local nameH = name.Size.Y.Offset
	local h = nameH + 2 * (GAP + TEXT_H + RISE)
	local gui = Instance.new("BillboardGui")
	gui.Name = "CoinPop"; gui.Size = UDim2.fromOffset(200, h); gui.LightInfluence = 0; gui.Enabled = false
	gui.Adornee = name.Adornee; gui.StudsOffsetWorldSpace = name.StudsOffsetWorldSpace
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1; label.Size = UDim2.new(1, 0, 0, TEXT_H); label.TextScaled = true
	label.Font = Enum.Font.LuckiestGuy; label.TextColor3 = Color3.fromRGB(255, 210, 63); label.Parent = gui
	local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(59, 42, 0); stroke.Thickness = 2; stroke.Parent = label
	gui.Parent = root
	p = { gui = gui, label = label, stroke = stroke, root = root, top = (h - nameH) / 2 - GAP - TEXT_H,
		next = os.clock() + math.random() * EVERY, started = 0 }
	pops[m] = p
	return p
end

-- k runs 0..1 over a pop's life: it rises and fades in, then fades out
local function place(p, k)
	p.label.Position = UDim2.fromOffset(0, p.top - RISE * k)
	local fade = k < 0.15 and 1 - k / 0.15 or (k - 0.15) / 0.85
	p.label.TextTransparency = fade; p.stroke.Transparency = fade
end

RunService.Heartbeat:Connect(function() -- physics rate, so it runs even when the window isn't drawing
	local now, on = os.clock(), UI.Settings.Animations
	local from = viewer()
	for m, p in pairs(pops) do
		if not (m.Parent and p.gui.Parent) then
			p.gui:Destroy(); pops[m] = nil
		end
	end
	for _, plot in ipairs(plots:GetChildren()) do
		local folder = plot:FindFirstChild("Brainrots")
		for _, m in ipairs(folder and folder:GetChildren() or {}) do
			local income = m:GetAttribute("Income")
			local p = income and income > 0 and popFor(m)
			if p and p.started > 0 then
				local k = (now - p.started) / LIFE
				if k >= 1 or not on then
					p.gui.Enabled = false; p.started = 0
				else
					place(p, k)
				end
			elseif p and now >= p.next then
				p.next = now + EVERY
				if on and (p.root.Position - from).Magnitude < REACH then
					p.label.Text = "+" .. Util.Money(income * EVERY)
					place(p, 0) -- set before it shows, so its first frame isn't the last pop's (or a fresh gui's) state
					p.started = now; p.gui.Enabled = true
					table.insert(recent, now)
					while recent[1] and now - recent[1] > 5 do table.remove(recent, 1) end
				end
			end
		end
	end
end)

if RunService:IsStudio() then
	task.spawn(function()
		local probe = RS:WaitForChild("Net"):WaitForChild("DevCoins", 10)
		if not probe then return end
		probe.OnClientInvoke = function(ask)
			local now, n = os.clock(), 0
			for _, t in ipairs(recent) do if now - t <= 5 then n += 1 end end
			if ask ~= "why" then return n end
			local seen, tracked, nearest = 0, 0, math.huge
			for _, plot in ipairs(plots:GetChildren()) do
				for _, m in ipairs(plot:FindFirstChild("Brainrots") and plot.Brainrots:GetChildren() or {}) do
					if (m:GetAttribute("Income") or 0) > 0 then seen += 1 end
				end
			end
			for _, p in pairs(pops) do
				tracked += 1
				nearest = math.min(nearest, (p.root.Position - viewer()).Magnitude)
			end
			return ("pops %d, brainrots with income %d, tracked %d, nearest %.0f, animations %s"):format(n, seen, tracked, nearest, tostring(UI.Settings.Animations))
		end
	end)
end
