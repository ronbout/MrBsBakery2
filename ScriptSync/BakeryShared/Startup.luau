--!strict

local function message(context: "Server" | "Client"): string
	return "[Bakery] " .. context .. " bootstrap started"
end

return message
