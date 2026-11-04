-- Main: starts every server system. Game logic lives in the modules under ServerScriptService.Game.
local Players = game:GetService("Players")
local G = script.Parent:WaitForChild("Game")
local Data = require(G.Data)
local Plots = require(G.Plots)
local Economy = require(G.Economy)
local Mutations = require(G.Mutations)
local Rolling = require(G.Rolling)
local Obstacles = require(G.Obstacles)

Data.Loaded.Event:Connect(function(player)
	if Plots.Assign(player) then
		Plots.Refresh(player)
		-- first spawn happened before the plot existed; move the player home
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then root.CFrame = Plots.Get(player).Spawn.CFrame + Vector3.new(0, 4, 0) end
	end
end)
Players.PlayerRemoving:Connect(Plots.Release)

-- flying (Fly.client.lua) is for the place's owner, and for whoever tests in Studio; everyone else walks the gates
local function grantFly(player)
	local owner = game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
	if owner or game:GetService("RunService"):IsStudio() then player:SetAttribute("CanFly", true) end
end
Players.PlayerAdded:Connect(grantFly)
for _, p in ipairs(Players:GetPlayers()) do grantFly(p) end

Data.Start()
Economy.Start()
Mutations.Start()
Rolling.Start()
Obstacles.Start()

-- Studio-only test hook (ServerStorage.DevHook) so playtests can be driven from the command bar. Never exists live.
if game:GetService("RunService"):IsStudio() then
	local Config = require(game:GetService("ReplicatedStorage").Config)
	local devFly = require(game:GetService("ReplicatedStorage").Net).Event("DevFly")
	local hook = Instance.new("BindableFunction")
	hook.Name = "DevHook"
	hook.OnInvoke = function(cmd, player, ...)
		local data = Data.Get(player)
		if cmd == "give" then
			local money, speed = ...
			data.Money += money or 0; data.Speed += speed or 0
			Data.Sync(player)
		elseif cmd == "pickup" or cmd == "roll" then Rolling.Pickup(player, ...)
		elseif cmd == "grab" then Rolling.Grab(player, ...)
		elseif cmd == "endroll" then Rolling.End(player)
		elseif cmd == "jump" then Rolling.Jump(player)
		elseif cmd == "fly" then devFly:FireClient(player, ...) -- (on, climbing): Fly.client.lua without a keyboard
		elseif cmd == "buytreadmill" then return Economy.BuyTreadmill(player, ...)
		elseif cmd == "buyfloor" then return Economy.BuyFloor(player)
		elseif cmd == "sell" then return Economy.Sell(player, ...)
		elseif cmd == "spin" then return Mutations.Spin(player, ...)
		elseif cmd == "choose" then return Mutations.Choose(player, ...)
		elseif cmd == "setfloors" then
			data.Floors = ...; data.Slots = data.Floors * Config.Floors.SlotsPerFloor
			Plots.Refresh(player); Data.Sync(player)
		elseif cmd == "signupgrade" then Economy.UpgradeFromSign(player, workspace.Plots:FindFirstChild((...)))
		elseif cmd == "reconcile" then return Data.Reconcile(...)
		elseif cmd == "addbrainrot" then
			table.insert(data.Brainrots, { Id = Data.NewId(data), Name = (...) })
			Plots.Refresh(player); Data.Sync(player)
		elseif cmd == "state" then
			local s = Rolling.State(player)
			return s and { hp = s.hp, active = s.active, pos = s.ball and s.ball.Position, vel = s.ball and s.ball.AssemblyLinearVelocity }, data
		end
		return data
	end
	hook.Parent = game:GetService("ServerStorage")
	-- client warnings/errors show up in the server log during Studio tests
	require(game:GetService("ReplicatedStorage").Net).Event("DevLog").OnServerEvent:Connect(function(player, msg)
		warn("[client " .. player.Name .. "] " .. tostring(msg))
	end)
	require(game:GetService("ReplicatedStorage").Net).Func("DevSound") -- build/checks/music.luau asks a client what it plays
	require(game:GetService("ReplicatedStorage").Net).Func("DevCam") -- build/checks/rollcam.luau asks what the roll camera does
	require(game:GetService("ReplicatedStorage").Net).Func("DevCoins") -- build/checks/coins.luau asks how many coins popped
end
