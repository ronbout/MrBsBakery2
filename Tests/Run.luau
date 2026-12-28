--!strict

local message = require("../ScriptSync/BakeryShared/Startup")

type Case = { Name: string, Context: "Server" | "Client", Expected: string }
local cases: { Case } = {
	{ Name = "ENG-03/server-message", Context = "Server", Expected = "[Bakery] Server bootstrap started" },
	{ Name = "ENG-03/client-message", Context = "Client", Expected = "[Bakery] Client bootstrap started" },
}

local selector: string? = ...
local count = 0
for _, case in cases do
	if selector == nil or selector == case.Name then
		local actual = message(case.Context)
		assert(
			actual == case.Expected,
			`{case.Name} message({case.Context}) expected '{case.Expected}', got '{actual}'`
		)
		print("PASS", case.Name)
		count += 1
	end
end
assert(count > 0, `Unknown test: {selector}`)
