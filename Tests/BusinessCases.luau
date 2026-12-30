--!strict

local Bakery = require("../ScriptSync/BakeryServer/Bakery")
local Catalog = require("../ScriptSync/BakeryServer/Catalog")
local Content = require("../ScriptSync/BakeryServer/Content")

-- Small fixed fixtures keep accounting and timing expectations independent of play tuning.
local function fixture(config: Catalog.Configuration)
	local start = table.clone(config.Start)
	start.Balance = 0
	start.Stock = { ["item.flour"] = 60 }
	start.Opening = table.clone(start.Opening)
	start.Opening.Seconds = 10
	return Catalog.Resolve(start)
end
local standard = fixture(Catalog.Resolve(Content.Standard))
local seasonal = fixture(Catalog.Resolve(Content.Standard, Content.Seasonal))
local flour, sugar = Content.Items.Flour.Id, Content.Items.Sugar.Id
local bun = Content.Recipes.Bun.Id
local offers = Content.Offers
type Shop = typeof(Bakery.New(standard))

local function equal(actual: unknown, expected: unknown, label: string)
	assert(actual == expected, `{label}: expected {expected}, got {actual}`)
end

local function cook(shop: Shop, id: string, recipe: Catalog.Recipe)
	assert(shop.Gather(id, recipe.Id))
	assert(shop.Prepare(id))
	assert(shop.Begin(id))
	assert(shop.AdvanceTo(shop.View().Time + recipe.Seconds))
end

local function gatherAndReturn()
	local start = table.clone(Content.Standard)
	start.Stock = { [flour] = 120, [sugar] = 10 }
	start.Balance = 5
	local shop = Bakery.New(Catalog.Resolve(start))
	assert(shop.Gather("a", start.Growth.Id))
	equal(shop.View().Stock[flour], 60, "flour after gathering")
	equal(shop.View().Stock[sugar], 0, "sugar after gathering")
	assert(shop.Buy("pack", offers.Flour.Id))
	equal(shop.View().Stock[flour], 180, "purchase while carrying")
	assert(shop.ReturnIngredients("a"))
	equal(shop.View().Stock[flour], 240, "returned flour plus purchase")
	equal(shop.View().Stock[sugar], 10, "returned sugar")
	equal(shop.ReturnIngredients("a"), false, "duplicate return")
	equal(shop.Prepare("a"), false, "cannot mix returned ingredients")
end

local function consumeOnce()
	local shop = Bakery.New(standard)
	assert(shop.Gather("a", bun))
	equal(shop.View().Stock[flour], 0, "removed when gathered")
	assert(shop.Prepare("a"))
	equal(shop.Prepare("a"), false, "replayed preparation")
	equal(shop.ReturnIngredients("a"), false, "cannot return dough")
	equal(shop.View().Stock[flour], 0, "preparation leaves pantry untouched")
end

local function rejection()
	local shop = Bakery.New(standard)
	equal(shop.Gather("sweet", standard.Start.Growth.Id), false, "missing sugar")
	equal(shop.View().Stock[flour], 60, "missing sugar leaves flour intact")
	equal(shop.Buy("order", offers.Sugar.Id), false, "unfunded order")
	equal(shop.View().Stock[sugar] or 0, 0, "unpaid stock")
	equal(shop.View().Balance, 0, "no overdraft")
	assert(shop.Gather("sweet", bun), "failed gather left hands or batch ID occupied")
end

local function station()
	local start = table.clone(standard.Start)
	start.Stock = { [flour] = 120 }
	local shop = Bakery.New(Catalog.Resolve(start))
	for _, id in { "a", "b" } do
		assert(shop.Gather(id, bun))
		assert(shop.Prepare(id))
	end
	assert(shop.Begin("a"))
	equal(shop.Begin("b"), false, "busy oven")
	assert(shop.AdvanceTo(9))
	equal(shop.Sell("early", "a", 1), false, "no premature sale")
	equal(shop.View().Goods["item.bun"], 0, "goods before due")
	assert(shop.AdvanceTo(10))
	equal(shop.View().Goods["item.bun"], 3, "output at due time")
	equal(shop.View().Occupied, nil, "release on completion")
	assert(shop.Begin("b"))
	equal(shop.View().Due, 20, "second batch clock")
end

local function withHand(config: Catalog.Configuration)
	local start = table.clone(config.Start)
	start.Stock = { [flour] = 180, [sugar] = 20 }
	start.Growth = table.clone(standard.Start.Growth)
	start.OtherRecipes = {}
	start.Growth.Capability = "capability.hand"
	start.Growth.Seconds = 5
	return Bakery.New(Catalog.Resolve(start))
end
local function prepareHand(shop: Shop, id: string)
	assert(shop.Gather(id, standard.Start.Growth.Id))
	assert(shop.Prepare(id))
end

local function handFinishesFirst()
	local shop = withHand(standard)
	assert(shop.Gather("oven", bun))
	assert(shop.Prepare("oven"))
	assert(shop.Begin("oven"))
	prepareHand(shop, "first")
	assert(shop.Begin("first"))
	prepareHand(shop, "second")
	equal(shop.Begin("second"), false, "hands already busy")
	assert(shop.AdvanceTo(5))
	local v = shop.View()
	equal(v.Goods["item.sweet_bun"], 3, "first hand batch finished")
	equal(v.Goods["item.bun"], 0, "buns still cooking")
	equal(v.Occupied, "oven", "hand completion kept oven occupied")
	equal(v.Due, 10, "oven deadline unchanged")
	assert(shop.Begin("second"))
	assert(shop.AdvanceTo(10))
	assert(shop.Sell("hand batch", "second", 1))
	assert(shop.Sell("buns", "oven", 3))
end

local function applianceFinishesFirst()
	local shop = withHand(seasonal)
	assert(shop.Gather("fryer", seasonal.Start.Opening.Id))
	assert(shop.Prepare("fryer"))
	assert(shop.Begin("fryer"))
	assert(shop.AdvanceTo(8))
	prepareHand(shop, "hand")
	assert(shop.Begin("hand"))
	assert(shop.AdvanceTo(10))
	local v = shop.View()
	equal(v.Goods["item.ring"], 3, "rings finished")
	equal(v.Occupied, nil, "fryer released")
	equal(v.HandOccupied, "hand", "hand work still active")
	equal(v.HandDue, 13, "hand deadline unchanged")
	equal(shop.Sell("early", "hand", 1), false, "no premature hand batch")
	assert(shop.AdvanceTo(13))
	assert(shop.Sell("hand batch", "hand", 1))
end

local function handStartsFirst()
	local shop = withHand(standard)
	prepareHand(shop, "hand")
	assert(shop.Begin("hand"))
	equal(shop.View().Occupied, nil, "hand work leaves oven free")
	assert(shop.Gather("oven", bun))
	assert(shop.Prepare("oven"))
	assert(shop.Begin("oven"))
	assert(shop.AdvanceTo(15))
	equal(shop.View().HandOccupied, nil, "hands released")
	equal(shop.View().Occupied, nil, "oven released")
	assert(shop.Sell("hand batch", "hand", 1))
	assert(shop.Sell("buns", "oven", 3))
end

local function completionOnce()
	local shop = Bakery.New(standard)
	cook(shop, "a", standard.Start.Opening)
	assert(shop.Sell("all", "a", 3))
	equal(shop.Begin("a"), false, "cannot reprocess sold batch")
	equal(shop.Gather("a", bun), false, "cannot reuse completed ID")
	assert(shop.AdvanceTo(10))
	assert(shop.AdvanceTo(20))
	equal(shop.View().Goods["item.bun"], 0, "no replay output after sellout")
end

local function saleOnce()
	local shop = Bakery.New(standard)
	cook(shop, "a", standard.Start.Opening)
	assert(shop.Sell("sale", "a", 1))
	equal(shop.Sell("sale", "a", 1), false, "duplicate receipt with stock remaining")
	equal(shop.Sell("other", "a", 3), false, "oversell")
	equal(shop.Sell("other", "a", -1), false, "negative sale")
	local v = shop.View()
	equal(v.Goods["item.bun"], 2, "remaining buns")
	equal(v.Balance, 5, "one payment")
	equal(v.Revenue, 5, "one receipt")
end

local function cycle(config: Catalog.Configuration)
	local shop = Bakery.New(config)
	local start = config.Start
	cook(shop, "a", start.Opening)
	assert(shop.Sell("first", "a", 1))
	assert(shop.Sell("second", "a", 1))
	equal(shop.View().Revenue, 10, "two ordinary sales")
	assert(shop.Buy("restock", offers.Flour.Id))
	equal(shop.Buy("restock", offers.Flour.Id), false, "duplicate pack purchase")
	equal(shop.View().Stock[flour], 120, "one whole flour pack")
	equal(shop.Plan(start.Growth.Id), nil, "expansion still needs sugar")
	assert(shop.Plan(start.Opening.Id) ~= nil, "Opening recipe should be stocked")
	assert(shop.Buy("expand", offers.Sugar.Id))
	equal(shop.View().Spent, 8, "pack charges")
	equal(shop.View().Balance, 2, "spendable surplus")
	assert(shop.View().Balance >= start.MinimumSurplus, "below configured minimum")
	cook(shop, "repeat", start.Opening)
	cook(shop, "new", start.Growth)
	local v = shop.View()
	equal(v.Goods[start.Opening.Product.Id], 4, "one unsold plus three plain")
	equal(v.Goods[start.Growth.Product.Id], 3, "sweet batch")
	equal(v.Stock[flour], 0, "flour after both batches")
	equal(v.Stock[sugar], 10, "remaining sugar")
	assert(shop.Sell("repeat-sale", "repeat", 3))
	assert(shop.Sell("sweet-sale", "new", 3))
	equal(shop.View().SoldCost, 6, "5 flour plus half the sugar pack rounded down")
end

local function specialize()
	local shop = Bakery.New(standard)
	cook(shop, "first", standard.Start.Opening)
	assert(shop.Sell("sale", "first", 2))
	assert(shop.Buy("restock", offers.Flour.Id))
	cook(shop, "repeat", standard.Start.Opening)
	equal(shop.View().Balance, 5, "sugar purchase is optional")
	equal(shop.View().Goods["item.bun"], 4, "restocked without expanding")
end

local function recovery()
	for _, config in { standard, seasonal } do
		local start = table.clone(config.Start)
		start.Stock = {}
		local shop = Bakery.New(Catalog.Resolve(start))
		assert(shop.UseEmergencyFlour(), "depleted pantry")
		assert(not shop.UseEmergencyFlour(), "duplicate emergency flour")
		assert(shop.Gather("batch", start.Opening.Id))
		assert(not shop.UseEmergencyFlour(), "ingredients in hand")
		assert(shop.Prepare("batch"))
		assert(not shop.UseEmergencyFlour(), "prepared food")
		assert(shop.Begin("batch"))
		assert(not shop.UseEmergencyFlour(), "active appliance")
		assert(shop.AdvanceTo(10))
		assert(not shop.UseEmergencyFlour(), "unsold goods")
		assert(shop.Sell("sale", "batch", 3))
		assert(not shop.UseEmergencyFlour(), "can afford flour")
		assert(shop.Buy("restock", offers.Flour.Id))
	end
end

return {
	{ Name = "SIM-01/gather-return", Run = gatherAndReturn },
	{ Name = "SIM-01/consume-once", Run = consumeOnce },
	{ Name = "SIM-01/one-slot", Run = station },
	{ Name = "SIM-01/hand-first", Run = handStartsFirst },
	{ Name = "SIM-01/hand-finishes-first", Run = handFinishesFirst },
	{ Name = "SIM-01/appliance-finishes-first", Run = applianceFinishesFirst },
	{ Name = "SIM-01/complete-once", Run = completionOnce },
	{ Name = "SIM-01/sale-once", Run = saleOnce },
	{ Name = "SIM-02/atomic-shortage", Run = rejection },
	{ Name = "ECO-01/recovery", Run = recovery },
	{ Name = "ECO-05/specialize", Run = specialize },
	{
		Name = "ECO-05/oven",
		Run = function()
			cycle(standard)
		end,
	},
	{
		Name = "ECO-05/fryer",
		Run = function()
			cycle(seasonal)
		end,
	},
}
