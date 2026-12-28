--!strict

local Catalog = require("../ScriptSync/BakeryServer/Catalog")
local Content = require("../ScriptSync/BakeryServer/Content")

local function oven()
	local start = Catalog.Resolve(Content.Standard).Start
	assert(start.Equipment.Id == "equipment.oven", "expected oven")
	assert(start.Opening.Id == "recipe.bun", "expected bun")
	assert(Catalog.Supports(start.Equipment, start.Opening), "oven must bake buns")
	assert(Catalog.Supports(start.Equipment, start.Growth), "oven must bake sweet buns")
end

local function fryer()
	local start = Catalog.Resolve(Content.Standard, Content.Seasonal).Start
	assert(start.Equipment.Id == "equipment.fryer", "expected fryer only")
	assert(start.Opening.Id == "recipe.ring", "expected ring")
	assert(Catalog.Supports(start.Equipment, start.Opening), "fryer must cook rings")
	assert(Catalog.Supports(start.Equipment, start.Growth), "fryer must cook sweet rings")
end

local function incompatible()
	assert(not Catalog.Supports(Content.Equipment.Fryer, Content.Recipes.Bun), "fryer cannot bake buns")
end

local function overrides()
	local ring = Content.Recipes.Ring.Id
	local config = Catalog.Resolve(Content.Standard, Content.Seasonal, { Featured = {}, Demand = { [ring] = 1.5 } })
	assert(#config.Featured == 0, "explicit empty list must clear seasonal features")
	assert(config.Demand[ring] == 3, "expected double seasonal demand multiplied by 1.5")
end

local function grantOnce()
	local bakery: Catalog.Initialization = { Status = "New" }
	local grant = assert(Catalog.InitialGrant(Catalog.Resolve(Content.Standard), bakery), "missing initial grant")
	local seasonal = Catalog.Resolve(Content.Standard, Content.Seasonal)
	assert(Catalog.InitialGrant(seasonal, bakery) == nil, "season change reissued starting equipment")
	assert(grant.Equipment.Id == "equipment.oven", "season change replaced installed oven")
end

return {
	{ Name = "CAT-03/oven", Run = oven },
	{ Name = "CAT-03/fryer-only", Run = fryer },
	{ Name = "CAT-03/incompatible", Run = incompatible },
	{ Name = "CAT-04/overrides", Run = overrides },
	{ Name = "CAT-04/grant-once", Run = grantOnce },
}
