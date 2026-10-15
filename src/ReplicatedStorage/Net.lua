-- Net: Net.Event("Name") / Net.Func("Name"). Server creates, client waits.
local RunService = game:GetService("RunService")
local Net = {}

local function get(name, className)
	if RunService:IsServer() then
		local r = script:FindFirstChild(name)
		if not r then
			r = Instance.new(className)
			r.Name = name
			r.Parent = script
		end
		return r
	end
	return script:WaitForChild(name)
end

function Net.Event(name) return get(name, "RemoteEvent") end
function Net.Func(name)  return get(name, "RemoteFunction") end

return Net
