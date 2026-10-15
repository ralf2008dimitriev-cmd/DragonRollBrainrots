-- Errors: no server errors and no relayed client script errors so far (Studio's DataStore refusal and
-- Roblox core-script warnings are expected noise in Studio playtests).
local bad = {}
for _, l in ipairs(game:GetService("LogService"):GetLogHistory()) do
	local m = l.message
	local serverError = l.messageType == Enum.MessageType.MessageError and not m:find("StudioAccessToApisNotAllowed")
	local clientError = m:find("^%[client ") and not m:find("CorePackages") and (m:find(":%d+:") or m:find("[Ee]rror"))
	if serverError or clientError then table.insert(bad, m:sub(1, 160)) end
end
return #bad == 0 and "PASS no errors" or ("FAIL %d errors, first: %s"):format(#bad, bad[1])
