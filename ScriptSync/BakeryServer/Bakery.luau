--!strict

local Catalog = require("./Catalog")

type Amounts = { [string]: number }
type Batch = { Recipe: Catalog.Recipe, Cost: number, Remaining: number, Prepared: boolean }
type Slot = { BatchId: string, Due: number }

-- One instance per bakery. Only server code supplies configuration and simulated time.
local function new(config: Catalog.Configuration, stored: boolean?)
	local start = assert(Catalog.InitialGrant(config, { Status = "New" }), "Expected a new temporary bakery")
	local equipment = if stored then nil else start.Equipment
	local stock = start.Stock
	local costs: Amounts = {}
	local balance, revenue, spent, soldCost = start.Balance, 0, 0, 0
	local now = 0
	local slots: { [string]: Slot } = {}
	local batches: { [string]: Batch } = {}
	local heldId: string? = nil
	local heldCosts: Amounts = {}
	local receipts: { [string]: boolean } = {}
	local recipes: { [string]: Catalog.Recipe } = {}
	local menu = { start.Opening, start.Growth, table.unpack(start.OtherRecipes) }
	for _, recipe in menu do
		recipes[recipe.Id] = recipe
	end

	local function plan(recipeId: string): (Amounts?, string, "Ready" | "Missing" | "Locked")
		local recipe = recipes[recipeId]
		if not recipe then
			return nil, "Unknown recipe", "Locked"
		end
		if recipe.LockReason then
			return nil, recipe.LockReason, "Locked"
		end
		if recipe.Capability ~= "capability.hand" and (not equipment or not Catalog.Supports(equipment, recipe)) then
			return nil,
				if recipe.Capability == "capability.fry" then "Requires a fryer" else "Requires an oven",
				"Locked"
		end
		local needs: Amounts = {}
		for _, ingredient in recipe.Ingredients do
			local id = ingredient.Item.Id
			needs[id] = (needs[id] or 0) + ingredient.Grams
			if needs[id] > (stock[id] or 0) then
				return nil, "Not enough " .. string.lower(ingredient.Item.Name), "Missing"
			end
		end
		return needs, "", "Ready"
	end

	-- Keep rounding residue with the remaining units until the last one leaves.
	local function portion(cost: number, amount: number, total: number): number
		return math.floor(cost * amount / total)
	end

	local function gather(batchId: string, recipeId: string): (boolean, string)
		if heldId or batchId == "" or batches[batchId] then
			return false, "Hands full or invalid batch ID"
		end
		local needs, reason = plan(recipeId)
		if not needs then
			return false, reason
		end
		local total = 0
		for item, grams in needs do
			local cost = portion(costs[item] or 0, grams, stock[item])
			stock[item] -= grams
			costs[item] = (costs[item] or 0) - cost
			heldCosts[item] = cost
			total += cost
		end
		batches[batchId] = { Recipe = recipes[recipeId], Cost = total, Remaining = 0, Prepared = false }
		heldId = batchId
		return true, ""
	end

	local function returnIngredients(batchId: string): (boolean, string)
		if heldId ~= batchId then
			return false, "No ingredients in hand"
		end
		local batch = batches[batchId]
		for _, input in batch.Recipe.Ingredients do
			stock[input.Item.Id] += input.Grams
		end
		for item, cost in heldCosts do
			costs[item] += cost
		end
		batch.Cost = 0
		table.clear(heldCosts)
		heldId = nil
		return true, ""
	end

	local function prepare(batchId: string): (boolean, string)
		if heldId ~= batchId then
			return false, "No ingredients in hand"
		end
		batches[batchId].Prepared = true
		table.clear(heldCosts)
		heldId = nil
		return true, ""
	end

	local function begin(batchId: string): (boolean, string)
		local batch = batches[batchId]
		if not batch or not batch.Prepared then
			return false, "Batch is not prepared"
		end
		local resource = if batch.Recipe.Capability == "capability.hand" then "Hand" else "Appliance"
		if slots[resource] then
			return false, "Station busy"
		end
		batch.Prepared = false
		slots[resource] = { BatchId = batchId, Due = now + batch.Recipe.Seconds }
		return true, ""
	end

	local function advanceTo(seconds: number): (boolean, string)
		if not (seconds >= now and seconds < math.huge) then
			return false, "Invalid time"
		end
		now = seconds
		for resource, running in slots do
			if now >= running.Due then
				local batch = batches[running.BatchId]
				batch.Remaining = batch.Recipe.Yield
				slots[resource] = nil
			end
		end
		return true, ""
	end

	local function sell(receipt: string, batchId: string, count: number): (boolean, string)
		if receipt == "" or receipts[receipt] then
			return false, "Invalid or reused receipt"
		end
		local batch = batches[batchId]
		if not batch or count % 1 ~= 0 or count <= 0 or count > batch.Remaining then
			return false, "Invalid sale quantity"
		end
		local income = count * batch.Recipe.SalePrice
		local cost = portion(batch.Cost, count, batch.Remaining)
		batch.Remaining -= count
		batch.Cost -= cost
		soldCost += cost
		balance += income
		revenue += income
		receipts[receipt] = true
		return true, ""
	end

	local function checkout(receipt: string, cart: unknown): (boolean, string)
		if receipt == "" or receipts[receipt] then
			return false, "Invalid or reused receipt"
		end
		if type(cart) ~= "table" or not next(cart) then
			return false, "Empty cart"
		end
		local packs: Amounts = {}
		local lines = 0
		for id, quantity in cart do
			if type(id) ~= "string" or type(quantity) ~= "number" or quantity <= 0 or quantity % 1 ~= 0 then
				return false, "Invalid cart"
			end
			packs[id] = quantity
			lines += 1
		end
		local total = 0
		for _, offer in start.Offers do
			if packs[offer.Id] then
				total += offer.Price * packs[offer.Id]
				lines -= 1
			end
		end
		if lines ~= 0 then
			return false, "Unknown offer"
		end
		if total > balance then
			return false, "Insufficient funds"
		end
		for _, offer in start.Offers do
			local quantity = packs[offer.Id]
			if quantity then
				local item = offer.Item.Id
				stock[item] = (stock[item] or 0) + offer.Grams * quantity
				costs[item] = (costs[item] or 0) + offer.Price * quantity
			end
		end
		balance -= total
		spent += total
		receipts[receipt] = true
		return true, ""
	end

	-- Both introductory specialties have a plain flour-only opening batch.
	local flour = start.Opening.Ingredients[1]
	local function needsEmergencyFlour(): boolean
		if not equipment or (stock[flour.Item.Id] or 0) >= flour.Grams or heldId or next(slots) then
			return false
		end
		for _, offer in start.Offers do
			if offer.Item.Id == flour.Item.Id and balance >= offer.Price then
				return false
			end
		end
		for _, batch in batches do
			if batch.Prepared or batch.Remaining > 0 then
				return false
			end
		end
		return true
	end
	local function useEmergencyFlour(): boolean
		if not needsEmergencyFlour() then
			return false
		end
		stock[flour.Item.Id] = flour.Grams
		return true
	end
	local function view()
		local appliance: Slot? = slots.Appliance
		local hand: Slot? = slots.Hand
		local goods: Amounts = {}
		for _, batch in batches do
			local product = batch.Recipe.Product.Id
			goods[product] = (goods[product] or 0) + batch.Remaining
		end
		return {
			Time = now,
			Occupied = if appliance then appliance.BatchId else nil,
			Due = if appliance then appliance.Due else nil,
			HandOccupied = if hand then hand.BatchId else nil,
			HandDue = if hand then hand.Due else nil,
			Equipment = if equipment then equipment.Id else nil,
			Stock = table.clone(stock),
			Goods = goods,
			Balance = balance,
			Revenue = revenue,
			Spent = spent,
			SoldCost = soldCost,
		}
	end

	return {
		View = view,
		NeedsEmergencyFlour = needsEmergencyFlour,
		UseEmergencyFlour = useEmergencyFlour,
		Remaining = function(batchId: string): number
			local batch = batches[batchId]
			return if batch then batch.Remaining else 0
		end,
		Plan = plan,
		Recipes = menu,
		Gather = gather,
		ReturnIngredients = returnIngredients,
		Prepare = prepare,
		Begin = begin,
		AdvanceTo = advanceTo,
		Sell = sell,
		Checkout = checkout,
		Buy = function(receipt: string, offerId: string): (boolean, string)
			return checkout(receipt, { [offerId] = 1 })
		end,
	}
end

return table.freeze({ New = new })
