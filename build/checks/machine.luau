-- Mutation machine and selling, through the server functions their remotes call: a spin charges the brainrot's spin
-- cost and saves the mutation (taking the new one when it rolled lower), and the plot rebuilds that brainrot with its
-- mutation look; selling pays its sell value and takes it off the save and the plot.
local RS = game:GetService("ReplicatedStorage")
local p = game:GetService("Players"):GetPlayers()[1]
local hook = game:GetService("ServerStorage"):WaitForChild("DevHook")
if not (p:GetAttribute("Plot") and p.Character) then return "WAIT player loading" end
local Config, Util = require(RS.Config), require(RS.Util)
local plot = workspace.Plots:FindFirstChild(p:GetAttribute("Plot"))
local function find(data, id) for _, e in ipairs(data.Brainrots) do if e.Id == id then return e end end end
local name = Config.Brainrots[1].Name
hook:Invoke("addbrainrot", p, name)
local entry = hook:Invoke("give", p, 0).Brainrots
entry = entry[#entry]
if entry.Name ~= name then return "FAIL addbrainrot didn't add " .. name end
local cost = Config.Rarities[Util.Brainrot(name).Rarity].SpinCost
hook:Invoke("give", p, cost)
local before = hook:Invoke("give", p, 0).Money
local r = hook:Invoke("spin", p, entry.Id)
if not (r and r.ok) then return "FAIL spin: " .. tostring(r and r.msg) end
if r.needsChoice then hook:Invoke("choose", p, true) end
local after = hook:Invoke("give", p, 0)
if math.abs(before - after.Money - cost) > 0.01 then return ("FAIL the spin cost %.2f, not %.2f"):format(before - after.Money, cost) end
local spun = find(after, entry.Id)
if not spun or spun.Mutation ~= r.result then return ("FAIL rolled %s but the save has %s"):format(r.result, tostring(spun and spun.Mutation)) end
local m = plot.Brainrots:FindFirstChild(entry.Id)
if not m or m:GetAttribute("Mutation") ~= r.result then return ("FAIL the plot doesn't show %s's %s look"):format(name, r.result) end
local value = Util.Income(spun) * Config.SellValueSeconds
local ok, msg = hook:Invoke("sell", p, entry.Id)
if not ok then return "FAIL sell: " .. tostring(msg) end
local final = hook:Invoke("give", p, 0)
if math.abs(final.Money - after.Money - value) > 0.01 then return ("FAIL selling paid %.2f, not %.2f"):format(final.Money - after.Money, value) end
if find(final, entry.Id) or plot.Brainrots:FindFirstChild(entry.Id) then return "FAIL the sold brainrot is still in the save or on the plot" end
return ("PASS spun %s into %s for %s, shown on the plot; sold it for %s"):format(name, r.result, Util.Money(cost), Util.Money(value))
