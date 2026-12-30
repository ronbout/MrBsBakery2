--!strict

local Catalog = require("./Catalog")

local items: {
	Flour: Catalog.Item,
	Sugar: Catalog.Item,
	Bun: Catalog.Item,
	Ring: Catalog.Item,
	SweetBun: Catalog.Item,
	SweetRing: Catalog.Item,
} =
	{
		Flour = { Id = "item.flour", Name = "Flour", Unit = "Gram" },
		Sugar = { Id = "item.sugar", Name = "Sugar", Unit = "Gram" },
		Bun = { Id = "item.bun", Name = "Bun", Unit = "Count" },
		Ring = { Id = "item.ring", Name = "Ring", Unit = "Count" },
		SweetBun = { Id = "item.sweet_bun", Name = "Sweet bun", Unit = "Count" },
		SweetRing = { Id = "item.sweet_ring", Name = "Sweet ring", Unit = "Count" },
	}

local bake: Catalog.Capability = "capability.bake"
local fry: Catalog.Capability = "capability.fry"
local equipment: { Oven: Catalog.Equipment, Fryer: Catalog.Equipment } = {
	Oven = { Id = "equipment.oven", Capability = bake, Minimum = 150, Maximum = 220, CapacityGrams = 100 },
	Fryer = { Id = "equipment.fryer", Capability = fry, Minimum = 160, Maximum = 190, CapacityGrams = 80 },
}

local offers: { Flour: Catalog.Offer, Sugar: Catalog.Offer } = {
	Flour = { Id = "offer.flour", Item = items.Flour, Grams = 120, Price = 5 },
	Sugar = { Id = "offer.sugar", Item = items.Sugar, Grams = 20, Price = 3 },
}

local flour = { Item = items.Flour, Grams = 60 }
local sugar = { Item = items.Sugar, Grams = 10 }
local function pastry(
	id: string,
	product: Catalog.Item,
	capability: Catalog.Capability,
	celsius: number,
	sweet: boolean
): Catalog.Recipe
	return {
		Id = id,
		Product = product,
		Capability = capability,
		Celsius = celsius,
		Ingredients = if sweet then { flour, sugar } else { flour },
		Yield = 3,
		SalePrice = 5,
		Seconds = if capability == bake then 9.5 else 4, -- Includes loading before the eight-second bake.
	}
end

local recipes = {
	Bun = pastry("recipe.bun", items.Bun, bake, 180, false),
	SweetBun = pastry("recipe.sweet_bun", items.SweetBun, bake, 180, true),
	Ring = pastry("recipe.ring", items.Ring, fry, 175, false),
	SweetRing = pastry("recipe.sweet_ring", items.SweetRing, fry, 175, true),
}

local function start(appliance: Catalog.Equipment, opening: Catalog.Recipe, growth: Catalog.Recipe): Catalog.Start
	return {
		Equipment = appliance,
		Opening = opening,
		Growth = growth,
		OtherRecipes = if appliance == equipment.Oven
			then { recipes.Ring, recipes.SweetRing }
			else { recipes.Bun, recipes.SweetBun },
		Offers = { offers.Flour, offers.Sugar },
		Stock = { [items.Flour.Id] = 120 },
		Balance = 50, -- just for testing
		-- Balance = 0,
		MinimumSurplus = 2,
	}
end

local standard = start(equipment.Oven, recipes.Bun, recipes.SweetBun)
local seasonal: Catalog.Override = {
	Start = start(equipment.Fryer, recipes.Ring, recipes.SweetRing),
	Featured = { recipes.Ring },
	Demand = { [recipes.Ring.Id] = 2 },
}

return table.freeze({
	Items = items,
	Equipment = equipment,
	Recipes = recipes,
	Offers = offers,
	Standard = standard,
	Seasonal = seasonal,
	ActiveSeason = false,
})
