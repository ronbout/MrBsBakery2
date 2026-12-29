--!strict

local Bakery = require("../ScriptSync/BakeryServer/Bakery")
local Catalog = require("../ScriptSync/BakeryServer/Catalog")
local Content = require("../ScriptSync/BakeryServer/Content")

local mode = ...
assert(mode == nil or mode == "fryer", "Use no argument for oven or -a fryer")
local config = Catalog.Resolve(Content.Standard, if mode == "fryer" then Content.Seasonal else nil)
local start = config.Start
local shop = Bakery.New(config)
local items, offers = Content.Items, Content.Offers

local function show(event: string)
	local v = shop.View()
	print(
		string.format(
			"%3ds  %-23s %4dg/%3dg  %3dg  %5d  %5d  %5d  %s",
			v.Time,
			event,
			v.Stock[items.Flour.Id] or 0,
			shop.Available(items.Flour.Id),
			v.Stock[items.Sugar.Id] or 0,
			v.Goods[start.Opening.Product.Id] or 0,
			v.Goods[start.Growth.Product.Id] or 0,
			v.Balance,
			v.Occupied or "free"
		)
	)
end

local function produce(id: string, recipe: Catalog.Recipe)
	print("\n" .. recipe.Id)
	assert(shop.Reserve(id, recipe.Id))
	show("Reserved")
	assert(shop.Prepare(id))
	show("Prepared")
	assert(shop.Begin(id))
	show("Cooking")
	local due = assert(shop.View().Due, "missing due time")
	assert(shop.AdvanceTo(due - 1))
	show("One second left")
	assert(shop.AdvanceTo(due))
	show("Finished")
end

print(`{start.Equipment.Id} | {start.Opening.Product.Name} batches | flour = on hand/free`)
print("Time  Action                     Flour   Sugar  Plain  Sweet  Coins  Station")
show("Opening")
produce("first", start.Opening)
assert(shop.Sell("sale-1", "first", 2))
show("Sold two")
assert(shop.Buy("restock", offers.Flour.Id))
show("Bought flour")
assert(shop.Buy("expand", offers.Sugar.Id))
show("Bought sugar")
local v = shop.View()
print(`Receipts {v.Revenue} - purchases {v.Spent} = {v.Balance - start.Balance} coins gained`)
produce("repeat", start.Opening)
produce("sweet", start.Growth)

-- A separate depleted bakery uses the same commands and ordinary sale terms.
local depleted = table.clone(start)
depleted.Balance = 0
depleted.Stock = {}
local recovery = Bakery.New(Catalog.Resolve(depleted), true)
print("\nRecovery | empty pantry, zero coins, appliance stored")
for i = 1, 2 do
	local id = "snack-" .. i
	assert(recovery.Buy("dates-" .. i, offers.Dates.Id))
	assert(recovery.Reserve(id, depleted.Recovery.Id))
	assert(recovery.Prepare(id))
	assert(recovery.Begin(id))
	assert(recovery.AdvanceTo(assert(recovery.View().HandDue, "missing hand due time")))
	assert(recovery.Sell("sale-" .. i, id, 1))
	print(`Hand-prepared and sold a date bite: {recovery.View().Balance} coins`)
end
assert(recovery.Buy("flour", offers.Flour.Id))
print(`Bought {recovery.Available(items.Flour.Id)}g flour, {recovery.View().Balance} coin left`)
