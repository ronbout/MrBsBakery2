--!strict
local Shop = require("../ScriptSync/BakeryServer/Shop")
local Catalog = require("../ScriptSync/BakeryServer/Catalog")
local Content = require("../ScriptSync/BakeryServer/Content")
local config = Catalog.Resolve(Content.Standard)
local bakeTime = config.Start.Opening.Seconds
type Session = typeof(Shop.New(config, { "Case 1" }))
local function act(s: Session, ...: string)
	for _, action in { ... } do
		local ok, reason = s.Act(action, s.View().Revision, true)
		assert(ok, action .. ": " .. reason)
	end
end

local function step(s: Session, input: unknown)
	local ok, reason = s.Act("Prep", s.View().Revision, true, input)
	assert(ok, "Prep: " .. reason)
end
local function finish(s: Session)
	for _ = 1, 3 do
		step(s, "Stir")
	end
	for i = 1, 3 do
		step(s, { Piece = i })
		step(s, { Piece = i, Slot = i })
	end
end
local function prepare(s: Session)
	local work = assert(s.View().Work, "Missing ingredients")
	for _, ingredient in work.Ingredients do
		step(s, ingredient.Item.Id)
	end
	finish(s)
end
local function stocked(): Session
	local s = Shop.New(config, { "Case 1" })
	act(s, "recipe.bun", "Pantry")
	prepare(s)
	act(s, "Prep", "Oven")
	s.Advance(bakeTime)
	act(s, "Oven", "Case 1")
	return s
end

local function commands()
	local s = Shop.New(config, { "Case 1" })
	assert(not s.Act("Pantry", 0, false), "Remote pantry access")
	assert(not s.Act("offer.flour", 0, true), "Bypassed checkout")
	assert(not s.Act("offer.fake", 0, true), "Forged offer")
	act(s, "recipe.bun", "Pantry")
	assert(not s.Act("Prep", 0, true), "Stale command")
	assert(not s.Act("Case 1", s.View().Revision, true), "Skipped preparation")
	assert(
		s.View().Held == "Bun • Ingredients" and s.View().Balance == config.Start.Balance,
		"Rejection changed state"
	)
end

local function stockedForSwitch(flour: number): Session
	local start = table.clone(Content.Standard)
	start.Stock = { ["item.flour"] = flour, ["item.sugar"] = 10 }
	local s = Shop.New(Catalog.Resolve(start), { "Case 1" })
	act(s, "recipe.bun")
	return s
end

local function eligibility()
	local s = Shop.New(config, { "Case 1" })
	local choices = s.View().Recipes
	assert(choices[1].Status == "Ready" and choices[2].Status == "Missing", "Wrong pantry status")
	local ok, why = s.Act("recipe.sweet_bun", 0, false)
	assert(not ok and why == "Not enough sugar", "Accepted missing sugar")
	assert(choices[3].Status == "Locked" and choices[4].Status == "Locked", "Missing fryer takes precedence")
	local accepted, reason = s.Act("recipe.ring", 0, false)
	assert(not accepted and reason == "Requires a fryer", "Accepted missing fryer")
	assert(s.View().Selected == "" and s.View().Revision == 0, "Rejected choice changed selection")
end
local function unlock()
	local start = table.clone(Content.Standard)
	start.Growth = table.clone(start.Growth)
	start.Growth.LockReason = "Complete the baking challenge"
	start.Stock = { ["item.flour"] = 60, ["item.sugar"] = 10 }
	local s = Shop.New(Catalog.Resolve(start), { "Case 1" })
	assert(s.View().Recipes[2].Status == "Locked", "Ignored recipe lock")
	local ok, why = s.Act(start.Growth.Id, 0, false)
	assert(not ok and why == start.Growth.LockReason, "Ignored unlock condition")
end
local function basket()
	local s = stockedForSwitch(120)
	local plain = assert(s.View().Gather, "Missing bun ingredients")
	assert(#plain == 1 and plain[1].Item.Id == "item.flour" and plain[1].Grams == 60, "Wrong plain bun pick")
	act(s, "recipe.sweet_bun")
	local picks = assert(s.View().Gather, "Missing sweet bun ingredients")
	assert(#picks == 2 and picks[2].Item.Id == "item.sugar" and picks[2].Grams == 10, "Missing sugar pick")
	local before = s.View()
	assert(before.Stock[1].Quantity == 120 and before.Stock[2].Quantity == 10, "Preview removed stock")
	act(s, "Pantry")
	assert(not s.Act("Pantry", before.Revision, true), "Accepted a repeated basket")
	local full = s.View()
	assert(
		not full.Gather and full.Stock[1].Quantity == 60 and full.Stock[2].Quantity == 0,
		"Incorrect basket transfer"
	)
	act(s, "Pantry")
	assert(s.View().Gather and s.View().Stock[2].Quantity == 10, "Return did not restore gathering")
end
local function emptyPantry()
	local s = stockedForSwitch(60)
	act(s, "Pantry")
	assert(s.View().Selected == "" and s.View().Recipes[1].Status == "Missing", "Depleted recipe still selected")
	act(s, "Pantry")
	assert(s.View().Recipes[1].Status == "Ready", "Return did not refresh choices")
end
local function interruption()
	local s = stockedForSwitch(120)
	act(s, "Pantry", "recipe.sweet_bun")
	local flour = s.View().Stock[1]
	assert(flour.Quantity == 60 and flour.Unit == "g", "Pantry changed on recipe switch")
	act(s, "Pantry")
	assert(s.View().Stock[1].Quantity == 120, "Return failed")
	act(s, "recipe.bun", "Pantry")
	step(s, "item.flour")
	act(s, "recipe.sweet_bun")
	finish(s)
	assert(s.View().Board == "Bun • Prepared" and s.View().Stock[1].Quantity == 60, "Changed existing dough")
end
local function loadOven(s: Session)
	act(s, "Pantry")
	prepare(s)
	act(s, "Prep", "Oven")
end
local function overlap()
	local s = stockedForSwitch(180)
	loadOven(s)
	act(s, "Pantry")
	prepare(s)
	act(s, "recipe.sweet_bun")
	assert(s.View().Board == "Bun • Prepared" and s.View().Remaining > 0, "Lost overlapping work")
	s.Advance(bakeTime)
	act(s, "Oven", "Bench 2", "Prep", "Oven")
	assert(
		s.View().Rack[2] == "Bun • Ready" and s.View().Remaining == math.ceil(bakeTime),
		"Could not reload while storing first batch"
	)
	act(s, "Bench 2", "Case 1")
	assert(s.View().Cases[1].Summary == "Bun ×3", "Selection contaminated case")
end
local function occupied()
	local s = Shop.New(config, { "Case 1" })
	act(s, "recipe.bun")
	loadOven(s)
	act(s, "Pantry")
	prepare(s)
	act(s, "Prep")
	assert(not s.Act("Oven", s.View().Revision, true), "Double load")
	assert(s.View().Held == "Bun • Prepared", "Lost waiting tray")
	s.Advance(bakeTime)
	assert(not s.View().Notice:find("collect") and not s.View().Verbs.Oven, "Collection suggested with full hands")
	assert(not s.Act("Oven", s.View().Revision, true), "Overwrote held tray")
	act(s, "Prep", "Oven", "Case 1", "Prep", "Oven")
	assert(#s.View().Cases[1].Goods == 3 and s.View().Remaining == math.ceil(bakeTime), "Could not recover both trays")
end
local function baking()
	local s = Shop.New(config, { "Case 1" })
	act(s, "recipe.bun")
	loadOven(s)
	assert(s.View().BakeProgress == 0, "Dough should start raw")
	s.Advance(bakeTime / 2)
	assert(s.View().BakeProgress == 0.5, "Bake progress must follow simulated production time")
	assert(not s.Act("Oven", s.View().Revision, true), "Collected halfway through baking")
	s.Advance(bakeTime)
	assert(s.View().BakeProgress == 1, "Finished tray lost its baked appearance")
	act(s, "Oven")
	assert(s.View().BakeProgress == 0 and s.View().Held == "Bun • Ready", "Tray did not transfer to hands")
end
local function capacity()
	local start = table.clone(Content.Standard)
	start.Stock = { ["item.flour"] = 300 }
	local s = Shop.New(Catalog.Resolve(start), { "Case 1" })
	act(s, "recipe.bun")
	for i = 1, 5 do
		loadOven(s)
		s.Advance(i * bakeTime)
		act(s, "Oven")
		if i < 5 then
			act(s, "Case 1")
		end
	end
	assert(not s.Act("Case 1", s.View().Revision, true), "Overflow")
	assert(#s.View().Cases[1].Goods == 12 and s.View().Held == "Bun • Ready", "Hidden or discarded goods")
	assert(not s.View().Verbs["Case 1"], "Offered an action on a full case")
	act(s, "Bench 1", "Sign")
	for i = 1, 3 do
		assert(s.AtCounter(assert(s.Arrive()), true))
		act(s, "Register", "Bench 1")
		assert(s.View().Verbs["Case 1"] == (if i == 3 then "Stock display" else nil), "Wrong tray fit")
		act(s, "Bench 1")
	end
	act(s, "Bench 1", "Case 1")
	assert(#s.View().Cases[1].Goods == 12, "Restock failed")
end
local function fullBench()
	local s = stockedForSwitch(480)
	for i = 1, 8 do
		loadOven(s)
		s.Advance(i * bakeTime)
		if i < 8 then
			act(s, "Oven", if i <= 4 then "Case 1" else "Bench " .. (i - 4))
		end
	end
	assert(not s.View().Verbs.Oven and not s.Act("Oven", s.View().Revision, true), "Stranded with a finished tray")
	act(s, "Sign")
	for _ = 1, 3 do
		assert(s.AtCounter(assert(s.Arrive()), true))
		act(s, "Register")
	end
	assert(s.View().Verbs.Oven == "Collect tray", "Collection did not resume")
	act(s, "Oven", "Case 1")
end
local function affordability()
	local start = table.clone(Content.Standard)
	start.Balance = 3
	local s = Shop.New(Catalog.Resolve(start), { "Case 1" })
	assert(not s.Act("offer.sugar", 0, true), "Bypassed checkout")
	assert(not s.Act("Checkout", 0, false, { ["offer.sugar"] = 1, ["offer.flour"] = 1 }), "Overspent")
	assert(s.View().Balance == 3 and s.View().Stock[2].Quantity == 0, "Partial purchase")
	assert(s.Act("Checkout", 0, false, { ["offer.sugar"] = 1 }))
	assert(s.View().Balance == 0 and s.View().Stock[2].Quantity == 20, "Exact balance checkout failed")
end
local function cart()
	local start = table.clone(Content.Standard)
	start.Balance = 16
	local s = Shop.New(Catalog.Resolve(start), { "Case 1" })
	for _, invalid in
		{ {}, { ["offer.flour"] = 1, ["offer.fake"] = 1 }, { ["offer.sugar"] = -1 }, { ["offer.flour"] = 0.5 } }
	do
		assert(not s.Act("Checkout", 0, false, invalid), "Accepted malformed cart")
	end
	local packs = { ["offer.flour"] = 2, ["offer.sugar"] = 1 }
	assert(s.Act("Checkout", 0, false, packs))
	assert(not s.Act("Checkout", 0, false, packs), "Repeated checkout")
	local v = s.View()
	assert(v.Balance == 3 and v.Stock[1].Quantity == 360 and v.Stock[2].Quantity == 20, "Incorrect multi-pack checkout")
end
local function freeHands()
	local s = stocked()
	act(s, "Pantry")
	assert(not s.View().Verbs.Sign and not s.Act("Sign", s.View().Revision, true), "Opened with full hands")
	act(s, "Pantry", "Sign")
	assert(s.AtCounter(assert(s.Arrive()), true))
	act(s, "Pantry")
	prepare(s)
	act(s, "Prep")
	assert(not s.View().Verbs.Register and not s.Act("Register", s.View().Revision, true), "Served carrying a tray")
	act(s, "Bench 1", "Register")
	assert(
		s.View().Balance == config.Start.Balance + 5 and s.View().Verbs.Sign == "Close bakery",
		"Service did not resume"
	)
end
local function closing()
	local s = stocked()
	assert(not s.Arrive(), "Closed arrival")
	assert(not s.View().Verbs["Case 1"], "Browsing a case should not require an action")
	assert(s.Act("Sign", s.View().Revision, false), "HUD sign required proximity")
	local ticket = assert(s.Arrive())
	assert(not s.Act("Sign", s.View().Revision, false), "Closed while a customer was entering")
	assert(not s.View().Verbs.Sign and not s.View().Verbs.Register, "Premature counter action")
	assert(s.AtCounter(ticket, true))
	s.Advance(120)
	assert(#s.View().Cases[1].Goods == 3 and s.View().Balance == config.Start.Balance, "Unattended sale")
	assert(not s.View().Verbs.Sign and s.View().Verbs.Register, "Wrong action at register")
	assert(not s.Act("Sign", s.View().Revision, false), "Closed on a waiting customer")
	assert(not s.Act("Register", s.View().Revision, false), "Remote payment")
	act(s, "Register")
	assert(#s.View().Cases[1].Goods == 2 and s.View().Balance == config.Start.Balance + 5, "Incorrect sale")
	assert(not s.Act("Register", s.View().Revision, true), "Duplicate payment")
	assert(s.Act("Sign", s.View().Revision, false), "HUD could not close after service")
	loadOven(s)
	s.Advance(10000)
	assert(s.View().Status == "Closed" and s.View().Oven == "Bun • Ready", "Store status affected cooking")
end
local function blocked()
	local s = stocked()
	act(s, "Sign")
	local first = assert(s.Arrive())
	assert(not s.AtCounter(first, false), "Blocked customer reached register")
	local second = assert(s.Arrive())
	assert(not s.AtCounter(first, true), "Stale customer stole current visit")
	assert(#s.View().Cases[1].Goods == 3 and s.View().Balance == config.Start.Balance, "Goods lost on failed visit")
	assert(s.AtCounter(second, true), "Next customer failed")
	act(s, "Register")
end

local function expansion()
	local s = stocked()
	act(s, "Sign")
	for _ = 1, 2 do
		assert(s.AtCounter(assert(s.Arrive()), true))
		act(s, "Register")
	end
	local revision = s.View().Revision
	local packs = { ["offer.flour"] = 1, ["offer.sugar"] = 1 }
	assert(s.Act("Checkout", revision, false, packs))
	assert(not s.Act("Checkout", revision, false, packs), "Duplicate charge")
	act(s, "recipe.sweet_bun")
	loadOven(s)
	s.Advance(bakeTime + config.Start.Growth.Seconds)
	act(s, "Oven", "Case 1")
	assert(
		s.View().Balance == config.Start.Balance + 2 and s.View().Cases[1].Summary == "Bun ×1 / Sweet bun ×3",
		"Wrong inventory or balance"
	)
end
local function prompts()
	local s = Shop.New(config, { "Case 1" })
	assert(s.View().Selected == "" and s.View().Verbs.Pantry == "", "Pantry offered a default recipe")
	assert(not s.Act("Pantry", 0, true), "Gathered before choosing a recipe")
	act(s, "recipe.bun")
	assert(s.View().Verbs.Pantry == "Select Ingredients for 3 Buns", "Missing gathering prompt after selection")
	assert(not s.View().Verbs.Oven and not s.View().Verbs.Prep, "Empty stations offered unusable actions")
	act(s, "Pantry")
	assert(
		s.View().Verbs.Prep == "Start prep" and s.View().Verbs.Pantry == "Return ingredients",
		"Missing alternative actions"
	)
	prepare(s)
	act(s, "Prep", "Oven")
	assert(not s.View().Verbs.Oven, "Baking should show progress without a button")
	s.Advance(bakeTime)
	assert(s.View().Verbs.Oven == "Collect tray", "Finished oven did not offer collection")
	act(s, "Oven")
	assert(
		s.View().Verbs["Case 1"] == "Stock display" and not s.View().Verbs.Sign,
		"Wrong counter actions while carrying food"
	)
	act(s, "Case 1")
	loadOven(s)
	assert(s.View().Verbs.Pantry == "", "Prompted for an impossible recipe")
	act(s, "Sign")
	assert(s.AtCounter(assert(s.Arrive()), true))
	act(s, "Register")
	assert(s.Act("Checkout", s.View().Revision, false, { ["offer.flour"] = 1 }))
	assert(s.View().Verbs.Pantry == "", "Restocking prompted without a selection")
end
local function orderFromCases()
	local start = table.clone(Content.Standard)
	start.Stock = { ["item.flour"] = 180, ["item.sugar"] = 10 }
	local s = Shop.New(Catalog.Resolve(start), { "Case 1", "Case 2", "Case 3" })
	act(s, "recipe.bun")
	for i = 1, 3 do
		if i == 3 then
			act(s, "recipe.sweet_bun")
		end
		loadOven(s)
		s.Advance(if i == 3 then 2 * bakeTime + config.Start.Growth.Seconds else i * bakeTime)
		act(s, "Oven", "Case " .. i)
	end
	act(s, "Sign")
	for _ = 1, 3 do
		local spoken = ""
		assert(s.AtCounter(assert(s.Arrive()), true, function(request)
			spoken = request
			assert(
				not s.View().Verbs.Register and not s.Act("Register", s.View().Revision, true),
				"Served before order"
			)
		end, function(count)
			assert(count == 2, "Expected two distinct choices across three cases")
			return 2
		end))
		assert(
			spoken == "Could I have a sweet bun, please?" and s.View().Verbs.Register == "Serve sweet bun",
			"Order mismatch"
		)
		act(s, "Register")
	end
	local cases = s.View().Cases
	assert(#cases[1].Goods == 3 and #cases[2].Goods == 3 and #cases[3].Goods == 0, "Sold the wrong tray")
	assert(s.AtCounter(assert(s.Arrive()), true))
	assert(s.View().Verbs.Register == "Serve bun", "Requested sold-out product")
end
local function sweetPrep()
	local s = stockedForSwitch(120)
	act(s, "recipe.sweet_bun", "Pantry")
	assert(s.View().CarryingIngredients, "Missing basket after gathering")
	assert(not s.Act("Prep", s.View().Revision, false, "item.sugar"), "Remote pour")
	step(s, "item.sugar")
	assert(not s.View().CarryingIngredients, "Basket remained after pouring")
	assert(not s.Act("Prep", s.View().Revision, true, "item.sugar"), "Duplicate sugar")
	assert(not s.Act("Prep", s.View().Revision, true, "Stir"), "Mixed without flour")
	assert(not s.Act("Prep", s.View().Revision, true), "Picked up incomplete bowl")
	act(s, "recipe.bun", "Pantry", "Pantry")
	local w = assert(s.View().Work, "Interrupted batch disappeared")
	assert(
		w.Poured["item.sugar"] and w.Product == "Sweet bun" and s.View().Verbs.Prep == "Resume prep",
		"Lost interrupted batch"
	)
	step(s, "item.flour")
	finish(s)
	assert(
		s.View().Board == "Sweet bun • Prepared"
			and s.View().Stock[1].Quantity == 60
			and s.View().Stock[2].Quantity == 0,
		"Wrong prepared batch or double consumption"
	)
end
local function shape()
	local s = stockedForSwitch(60)
	act(s, "Pantry")
	step(s, "item.flour")
	for _ = 1, 3 do
		step(s, "Stir")
	end
	assert(not s.Act("Prep", s.View().Revision, true, { Piece = 1, Slot = 3 }), "Placed unshaped dough")
	step(s, { Piece = 1 })
	step(s, { Piece = 1, Slot = 3 })
	step(s, { Piece = 2 })
	assert(not s.Act("Prep", s.View().Revision, true, { Piece = 2, Slot = 3 }), "Overwrote bun")
	assert(not s.Act("Prep", s.View().Revision, true), "Took partial tray")
	step(s, { Piece = 2, Slot = 2 })
	step(s, { Piece = 3 })
	step(s, { Piece = 3, Slot = 1 })
	act(s, "Prep")
	assert(s.View().Held == "Bun • Prepared", "Wrong finished tray")
end
local function threeCases()
	local start = table.clone(Content.Standard)
	start.Stock = { ["item.flour"] = 720 }
	local s = Shop.New(Catalog.Resolve(start), { "Case 1", "Case 2", "Case 3" })
	act(s, "recipe.bun")
	for i = 1, 12 do
		loadOven(s)
		s.Advance(i * bakeTime)

		act(s, "Oven")
		local name = if i <= 4 then "Case 2" elseif i <= 8 then "Case 3" else "Case 1"
		if i == 5 then
			assert(
				not s.View().Verbs["Case 2"] and s.View().Verbs[name] == "Stock display",
				"Capacity leaked between cases"
			)
			assert(not s.Act("Case 2", s.View().Revision, true), "Overfilled second case")
		end
		act(s, name)
	end
	for _, case in s.View().Cases do
		assert(#case.Goods == 12, "Wrong capacity for " .. case.Name)
	end
	act(s, "Sign")
	for i = 1, 25 do
		assert(s.AtCounter(assert(s.Arrive()), true))
		act(s, "Register")
		if i == 1 then
			local cases = s.View().Cases
			assert(
				#cases[2].Goods == 11 and #cases[1].Goods == 12 and #cases[3].Goods == 12,
				"Sale moved other cases' goods"
			)
		end
	end
	local cases = s.View().Cases
	assert(#cases[2].Goods == 0 and #cases[3].Goods == 0 and #cases[1].Goods == 11, "Wrong sales order")
end
local function gatheringLocations()
	local s = Shop.New(Catalog.Resolve(Content.Playtest), { "Case 1" })
	for _, choice in s.View().Recipes do
		act(s, choice.Id)
		local picks = assert(s.View().Gather, "Missing ingredients for " .. choice.Id)
		local before = s.View().Stock
		for _, pick in picks do
			local chilled = pick.Item.Id == "item.eggs" or pick.Item.Id == "item.milk"
			assert(
				pick.Item.Storage == (if chilled then "Refrigerator" else "Pantry"),
				"Wrong shelf for " .. pick.Item.Name
			)
		end
		act(s, "Pantry", "Pantry")
		for i, item in s.View().Stock do
			assert(item.Quantity == before[i].Quantity, "Incorrect return for " .. item.Name)
		end
	end
end
local function playtestStart()
	local s = Shop.New(Catalog.Resolve(Content.Playtest), { "Case 1" })
	local v = s.View()
	assert(v.Balance == 50 and #v.Stock == 4, "Incomplete test grant")
	for _, choice in v.Recipes do
		assert(choice.Status == "Ready", choice.Id .. " unavailable in testing")
	end
	act(s, "recipe.brioche_bun", "Pantry")
	local stock = s.View().Stock
	for i, grams in { 60, 10, 15, 15 } do
		assert(stock[i].Quantity == v.Stock[i].Quantity - grams, "Wrong deduction for " .. stock[i].Name)
	end
	prepare(s)
	act(s, "Prep", "Oven")
	s.Advance(bakeTime)
	act(s, "Oven", "Case 1")
	assert(#s.View().Cases[1].Goods == 3, "Brioche did not reach display")
end
local function normalStart()
	local s = Shop.New(config, { "Case 1" })
	local v = s.View()
	assert(
		v.Balance == 0 and #v.Stock == 2 and v.Stock[1].Quantity == 120 and v.Stock[2].Quantity == 0,
		"Test stock leaked"
	)
	assert(v.Recipes[2].Status == "Missing" and not s.Act("recipe.brioche_bun", 0, true), "Test recipe leaked")
end
return {
	{ Name = "Start/playtest", Run = playtestStart },
	{ Name = "Pantry/storage-and-returns", Run = gatheringLocations },
	{ Name = "Start/standard", Run = normalStart },
	{ Name = "Oven/progress", Run = baking },
	{ Name = "Prep/sweet-interruption", Run = sweetPrep },
	{ Name = "Prep/individual-buns", Run = shape },
	{ Name = "NPC-01/customer-order", Run = orderFromCases },
	{ Name = "UX-01/three-cases", Run = threeCases },
	{ Name = "UX-01/full-bench", Run = fullBench },
	{ Name = "UX-06/affordability", Run = affordability },
	{ Name = "UX-06/cart", Run = cart },
	{ Name = "NPC-01/free-hands", Run = freeHands },
	{ Name = "UX-01/station-prompts", Run = prompts },
	{ Name = "Recipes/eligibility", Run = eligibility },
	{ Name = "Recipes/locked", Run = unlock },
	{ Name = "Recipes/gather-return", Run = emptyPantry },
	{ Name = "Pantry/basket", Run = basket },
	{ Name = "UX-05/command-rejection", Run = commands },
	{ Name = "UX-01/resume-and-return", Run = interruption },
	{ Name = "UX-01/independent-oven", Run = overlap },
	{ Name = "UX-01/occupied-oven", Run = occupied },
	{ Name = "UX-01/full-case", Run = capacity },
	{ Name = "NPC-01/closing-sale", Run = closing },
	{ Name = "NPC-01/blocked-visit", Run = blocked },
	{ Name = "UX-06/reinvest", Run = expansion },
}
