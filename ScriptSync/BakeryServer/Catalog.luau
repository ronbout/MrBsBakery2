--!strict

export type Item = { Id: string, Name: string, Unit: "Gram" | "Count", Storage: ("Pantry" | "Refrigerator")? }
export type Offer = { Id: string, Item: Item, Grams: number, Price: number }
export type Capability = "capability.bake" | "capability.fry" | "capability.hand"
export type Equipment = { Id: string, Capability: Capability, Minimum: number, Maximum: number, CapacityGrams: number }
export type Recipe = {
	Id: string,
	LockReason: string?,
	Capability: Capability,
	Celsius: number,
	Ingredients: { { Item: Item, Grams: number } },
	Product: Item,
	Yield: number,
	SalePrice: number,
	Seconds: number,
}
export type Start = {
	Equipment: Equipment,
	Opening: Recipe,
	Growth: Recipe,
	OtherRecipes: { Recipe },
	Offers: { Offer },
	Stock: { [string]: number },
	Balance: number,
	MinimumSurplus: number,
}
export type Override = { Start: Start?, Featured: { Recipe }?, Demand: { [string]: number }? }
export type Configuration = { Start: Start, Featured: { Recipe }, Demand: { [string]: number } }

local function supports(equipment: Equipment, recipe: Recipe): boolean
	local grams = 0
	for _, ingredient in recipe.Ingredients do
		grams += ingredient.Grams
	end
	return equipment.Capability == recipe.Capability
		and recipe.Celsius >= equipment.Minimum
		and recipe.Celsius <= equipment.Maximum
		and grams <= equipment.CapacityGrams
end

local function resolve(base: Start, season: Override?, edition: Override?): Configuration
	local start = base
	local featured = { base.Opening }
	local demand: { [string]: number } = {}
	local empty: Override = {}
	for _, layer in { season or empty, edition or empty } do
		start = layer.Start or start
		featured = layer.Featured or featured
		for id, factor in layer.Demand or {} do
			demand[id] = (demand[id] or 1) * factor
		end
	end
	return { Start = start, Featured = featured, Demand = demand }
end

export type Initialization = { Status: "New" | "Existing" }
local function initialGrant(config: Configuration, bakery: Initialization): Start?
	if bakery.Status ~= "New" then
		return nil
	end
	local grant = table.clone(config.Start)
	grant.Stock = table.clone(grant.Stock)
	bakery.Status = "Existing"
	return grant
end

return table.freeze({ Resolve = resolve, Supports = supports, InitialGrant = initialGrant })
