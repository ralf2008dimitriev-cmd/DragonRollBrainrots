-- Floors: old saves migrate to floors, a floor costs its price, floors stop at 3, and only the plot's owner can build from its sign.
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
if not p:GetAttribute("Plot") then return "WAIT player loading" end

-- saves from before floors keep at least the spots they bought
for _, c in ipairs({ { 13, 2 }, { 10, 1 }, { 30, 3 }, { nil, 1 } }) do
	local d = hook:Invoke("reconcile", p, { Slots = c[1] })
	if d.Floors ~= c[2] or d.Slots ~= c[2] * 10 then
		return ("FAIL migrate %s slots: floors %s slots %s"):format(tostring(c[1]), tostring(d.Floors), tostring(d.Slots))
	end
end

local function money() return hook:Invoke("give", p, 0).Money end
hook:Invoke("setfloors", p, 1) -- other checks in the same playtest may have built floors
hook:Invoke("give", p, -money())
local ok, msg = hook:Invoke("buyfloor", p)
if ok ~= false or msg ~= "Not enough money" then return "FAIL broke buy: " .. tostring(ok) .. " " .. tostring(msg) end

-- someone else's upgrade sign: nobody pays, nothing is built
local other
for _, plot in ipairs(workspace.Plots:GetChildren()) do
	if plot.Name ~= p:GetAttribute("Plot") then other = plot; break end
end
hook:Invoke("give", p, 600000)
hook:Invoke("signupgrade", p, other.Name)
local d = hook:Invoke("give", p, 0)
if d.Floors ~= 1 or math.abs(d.Money - 600000) > 100 then return ("FAIL other plot's sign: floors %s money %s"):format(tostring(d.Floors), d.Money) end

ok, msg = hook:Invoke("buyfloor", p)
local after = hook:Invoke("give", p, 0)
if not ok then return "FAIL buy floor 2: " .. tostring(msg) end
if after.Floors ~= 2 or after.Slots ~= 20 then return ("FAIL floor 2: floors %s slots %s"):format(tostring(after.Floors), tostring(after.Slots)) end
if math.abs(d.Money - after.Money - 500000) > 100 then return "FAIL floor 2 cost " .. (d.Money - after.Money) end

-- your own sign builds the next floor
hook:Invoke("give", p, 30000000)
hook:Invoke("signupgrade", p, p:GetAttribute("Plot"))
if hook:Invoke("give", p, 0).Floors ~= 3 then return "FAIL own sign did not build floor 3" end
ok, msg = hook:Invoke("buyfloor", p)
if ok ~= false or msg ~= "Max floors reached" then return "FAIL max: " .. tostring(ok) .. " " .. tostring(msg) end
return "PASS floors migrate, cost, cap at 3 and follow plot ownership"
