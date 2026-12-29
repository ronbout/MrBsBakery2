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
			"%3ds  %-23s %4dg  %3dg  %5d  %5d  %5d  %s",
			v.Time,
			event,
			v.Stock[items.Flour.Id] or 0,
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
	assert(shop.Gather(id, recipe.Id))
	show("Gathered")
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

print(`{start.Equipment.Id} | {start.Opening.Product.Name} batches`)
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
local recovery = Bakery.New(Catalog.Resolve(depleted))
assert(recovery.UseEmergencyFlour())
assert(recovery.Gather("rain", start.Opening.Id))
assert(recovery.Prepare("rain"))
assert(recovery.Begin("rain"))
assert(recovery.AdvanceTo(start.Opening.Seconds))
assert(recovery.Sell("sale", "rain", 1))
assert(recovery.Buy("flour", offers.Flour.Id))
print(`Rainy-day flour funded a new pack: {recovery.View().Stock[items.Flour.Id]}g`)
