-- Fingerprint: one line per folder, "<name>=<parts>:<sum>". Run before and after a rebuild; equal lines mean
-- no part in that folder moved or changed size.
local function r(x) return math.floor(x * 100 + 0.5) / 100 end
local function fp(root)
	if not root then return "missing" end
	local n, sum = 0, 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			local p, s = d.Position, d.Size
			n += 1
			sum += r(p.X) * 1.3 + r(p.Y) * 3.7 + r(p.Z) * 0.7 + r(s.X) * 11.1 + r(s.Y) * 13.3 + r(s.Z) * 17.7
		end
	end
	return ("%d:%.2f"):format(n, sum)
end
local map = workspace:FindFirstChild("Map")
local out = {}
for _, name in ipairs({ "Mountain", "Track", "Hub", "Decor" }) do
	out[#out + 1] = "Map/" .. name .. "=" .. fp(map and map:FindFirstChild(name))
end
out[#out + 1] = "Plots=" .. fp(workspace:FindFirstChild("Plots"))
return table.concat(out, "\n")
