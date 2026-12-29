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
	local reservations: { [string]: Amounts } = {}
	local receipts: { [string]: boolean } = {}
	local recipes: { [string]: Catalog.Recipe } = {}
	for _, recipe in { start.Opening, start.Growth, start.Recovery } do
		recipes[recipe.Id] = recipe
	end

	local function available(item: string): number
		local free = stock[item] or 0
		for _, claim in reservations do
			free -= claim[item] or 0
		end
		return free
	end

	-- Preview and reserve use the same check. No state changes until all inputs fit.
	local function plan(recipeId: string): (Amounts?, string)
		local recipe = recipes[recipeId]
		if not recipe then
			return nil, "Unknown recipe"
		end
		if recipe.Capability ~= "capability.hand" and (not equipment or not Catalog.Supports(equipment, recipe)) then
			return nil, "No compatible equipment"
		end
		local needs: Amounts = {}
		for _, ingredient in recipe.Ingredients do
			local id = ingredient.Item.Id
			needs[id] = (needs[id] or 0) + ingredient.Grams
			if needs[id] > available(id) then
				return nil, "Short of " .. id
			end
		end
		return needs, ""
	end

	local function reserve(batchId: string, recipeId: string): (boolean, string)
		if batchId == "" or batches[batchId] then
			return false, "Invalid or reused batch ID"
		end
		local claim, reason = plan(recipeId)
		if not claim then
			return false, reason
		end
		reservations[batchId] = claim
		batches[batchId] = { Recipe = recipes[recipeId], Cost = 0, Remaining = 0, Prepared = false }
		return true, ""
	end

	local function release(batchId: string): (boolean, string)
		if not reservations[batchId] then
			return false, "No reservation"
		end
		reservations[batchId] = nil
		-- Retain the ID so a late prepare cannot affect a new reservation.
		return true, ""
	end

	-- Keep rounding residue with the remaining units until the last one leaves.
	local function portion(cost: number, amount: number, total: number): number
		return math.floor(cost * amount / total)
	end

	local function prepare(batchId: string): (boolean, string)
		local claim = reservations[batchId]
		if not claim then
			return false, "No reservation"
		end
		local batch = batches[batchId]
		for item, grams in claim do
			local cost = portion(costs[item] or 0, grams, stock[item])
			stock[item] -= grams
			costs[item] = (costs[item] or 0) - cost
			batch.Cost += cost
		end
		batch.Prepared = true
		reservations[batchId] = nil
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

	local function buy(receipt: string, offerId: string): (boolean, string)
		if receipt == "" or receipts[receipt] then
			return false, "Invalid or reused receipt"
		end
		for _, offer in start.Offers do
			if offer.Id == offerId then
				if balance < offer.Price then
					return false, "Insufficient funds"
				end
				local item = offer.Item.Id
				stock[item] = (stock[item] or 0) + offer.Grams
				costs[item] = (costs[item] or 0) + offer.Price
				balance -= offer.Price
				spent += offer.Price
				receipts[receipt] = true
				return true, ""
			end
		end
		return false, "Unknown offer"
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
		Available = available,
		Plan = plan,
		Reserve = reserve,
		Release = release,
		Prepare = prepare,
		Begin = begin,
		AdvanceTo = advanceTo,
		Sell = sell,
		Buy = buy,
	}
end

return table.freeze({ New = new })
