--!strict

local message = require("../ScriptSync/BakeryShared/Startup")
local catalogCases = require("./CatalogCases")
local businessCases = require("./BusinessCases")
local shopCases = require("./ShopCases")

type Case = { Name: string, Run: () -> () }
local cases: { Case } = {}
local function startup(name: string, context: "Server" | "Client", expected: string)
	local case: Case = {
		Name = name,
		Run = function()
			local actual = message(context)
			assert(actual == expected, `message({context}) expected '{expected}', got '{actual}'`)
		end,
	}
	table.insert(cases, case)
end
startup("ENG-03/server-message", "Server", "[Bakery] Server bootstrap started")
startup("ENG-03/client-message", "Client", "[Bakery] Client bootstrap started")
for _, group in { catalogCases, businessCases, shopCases } do
	for _, case in group do
		table.insert(cases, case)
	end
end

local selector: string? = ...
local count = 0
local failures: { string } = {}
local seen: { [string]: boolean } = {}
for _, case in cases do
	assert(not seen[case.Name], `Duplicate case: {case.Name}`)
	seen[case.Name] = true
	if selector == nil or selector == case.Name then
		count += 1
		local ok, reason = pcall(case.Run)
		if ok then
			print("PASS", case.Name)
		else
			table.insert(failures, `FAIL {case.Name}: {reason}`)
		end
	end
end
assert(count > 0, `Unknown test: {selector}`)
print(`{count} cases, {#failures} failed`)
if #failures > 0 then
	error(table.concat(failures, "\n"), 0)
end
