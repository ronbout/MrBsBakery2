--!strict

local Catalog = require("./Catalog")
local Bakery = require("./Bakery")

type Tray = { Id: string, Recipe: Catalog.Recipe, Stage: string }
local capacity = 12
local function machineFor(config: Catalog.Configuration): string
	return if config.Start.Equipment.Capability == "capability.fry" then "Fryer" else "Oven"
end
local function new(config: Catalog.Configuration, caseNames: { string })
	local bakery = Bakery.New(config)
	local start = config.Start
	local recipes = bakery.Recipes
	local selected: Catalog.Recipe? = nil
	local held: Tray? = nil
	local board: Tray? = nil
	local poured: { [string]: boolean } = {}
	local turns = 0
	-- Each portion is unshaped (0), rounded (-1) or in its numbered tray spot.
	local pieces: { number } = {}
	local oven: Tray? = nil
	local rack: { [string]: Tray } = {}
	local places = { "Bench 1", "Bench 2", "Bench 3" }
	local display: { { Case: string, Tray: Tray } } = {}
	local revision, visit = 0, 0
	local opened = false
	local customer = false
	local order: number? = nil
	local notice = ""
	local noticeId = 0
	local untilTime = 0
	local machine = machineFor(config)

	local function notify(text: string)
		noticeId += 1
		notice = text
		untilTime = bakery.View().Time + 3
	end

	local function tickTo(seconds: number)
		bakery.AdvanceTo(seconds)
		local tray = oven
		if tray and tray.Stage == "Cooking" and bakery.Remaining(tray.Id) > 0 then
			tray.Stage = "Ready"
			notify(`Your {string.lower(tray.Recipe.Product.Name)}s are done cooking!`)
		end
	end
	local function displayed(caseName: string): { string }
		local goods: { string } = {}
		for _, entry in display do
			if entry.Case ~= caseName then
				continue
			end
			local tray = entry.Tray
			for _ = 1, bakery.Remaining(tray.Id) do
				table.insert(goods, tray.Recipe.Product.Name)
			end
		end
		return goods
	end
	local function fitsCase(tray: Tray, caseName: string): boolean
		return #displayed(caseName) + bakery.Remaining(tray.Id) <= capacity
	end

	local function canUnload(tray: Tray): boolean
		for _, place in places do
			if not rack[place] then
				return true
			end
		end
		for _, name in caseNames do
			if fitsCase(tray, name) then
				return true
			end
		end
		return false
	end

	local function prepare(input: unknown): boolean
		local batch = board or held
		if not batch or (board and held) or batch.Stage == "Prepared" then
			return false
		end
		if batch.Stage == "Ingredients" or batch.Stage == "Adding" then
			local found = false
			for _, ingredient in batch.Recipe.Ingredients do
				if input == ingredient.Item.Id and not poured[ingredient.Item.Id] then
					found = true
				end
			end
			if not found or type(input) ~= "string" then
				return false
			end
			if not board then
				if not bakery.Prepare(batch.Id) then
					return false
				end
				board, held = batch, nil
				turns = 0
				pieces = table.create(batch.Recipe.Yield, 0)
			end
			poured[input] = true
			batch.Stage = "Mixing"
			for _, ingredient in batch.Recipe.Ingredients do
				if not poured[ingredient.Item.Id] then
					batch.Stage = "Adding"
				end
			end
		elseif batch.Stage == "Mixing" and input == "Stir" then
			turns += 1
			if turns == 3 then
				batch.Stage = "Dough"
			end
		elseif batch.Stage == "Dough" and type(input) == "table" then
			-- The remote supplied a table. Both fields are still untrusted.
			local fields = input :: { [string]: unknown }
			local i, slot = fields.Piece, fields.Slot
			if type(i) ~= "number" or not pieces[i] then
				return false
			end
			if pieces[i] == 0 and slot == nil then
				pieces[i] = -1
			elseif pieces[i] == -1 and type(slot) == "number" and pieces[slot] and not table.find(pieces, slot) then
				pieces[i] = slot
				if not table.find(pieces, 0) and not table.find(pieces, -1) then
					batch.Stage = "Prepared"
					table.clear(poured)
				end
			else
				return false
			end
		else
			return false
		end
		return true
	end

	local function act(action: string, version: number, near: boolean, payload: unknown?): (boolean, string)
		if version ~= revision then
			return false, "That changed. Try again."
		end
		local id = tostring(revision + 1)
		for _, recipe in recipes do
			if action == recipe.Id then
				local needs, reason = bakery.Plan(action)
				if not needs then
					return false, reason
				end
				selected = recipe
				revision += 1
				notify(`Next batch: {recipe.Yield} {string.lower(recipe.Product.Name)}s`)
				return true, ""
			end
		end
		if action == "Checkout" then
			local ok, reason = bakery.Checkout("buy" .. id, payload)
			if ok then
				notify("Ingredients delivered")
				revision += 1
			end
			return ok, reason
		end
		if action ~= "Sign" and not near then
			return false, "Move closer"
		end
		local hand, prep, heat = held, board, oven
		if hand and (action == "Sign" or action == "Register") then
			return false, "Hands full"
		end
		if action == "Sign" then
			if customer then
				return false, "Serve the customer first"
			end
			opened = not opened
			notify(if opened then "Open for business" else "Closed to customers")
		elseif action == "Register" then
			local index = order
			if not index then
				return false, "No customer at the register"
			end
			local tray = display[index].Tray
			local ok, reason = bakery.Sell("sale" .. visit, tray.Id, 1)
			if not ok then
				return false, reason
			end
			if bakery.Remaining(tray.Id) == 0 then
				table.remove(display, index)
			end
			customer, order = false, nil
			notify(`Sold {tray.Recipe.Product.Name}  +{tray.Recipe.SalePrice} coins`)
		elseif table.find(caseNames, action) then
			if not hand or hand.Stage ~= "Ready" then
				return false, "Bring a baked tray to stock the case"
			end
			local count = bakery.Remaining(hand.Id)
			if not fitsCase(hand, action) then
				return false, "Tray kept • needs " .. count .. " spaces"
			end
			table.insert(display, { Case = action, Tray = hand })
			held = nil
			notify(`Stocked {count} × {hand.Recipe.Product.Name} • {hand.Recipe.SalePrice} coins each`)
		elseif action == "Pantry" then
			if hand then
				if hand.Stage ~= "Ingredients" then
					return false, "Set down your tray first"
				end
				assert(bakery.ReturnIngredients(hand.Id))
				selected = selected or hand.Recipe
				held = nil
			elseif bakery.UseEmergencyFlour() then
				notify("You saved some flour for a rainy day.")
			else
				local recipe = selected
				if not recipe then
					return false, "Choose a recipe"
				end
				local ok, reason = bakery.Gather(id, recipe.Id)
				if not ok then
					return false, reason
				end
				notice = ""
				held = { Id = id, Recipe = recipe, Stage = "Ingredients" }
				if not bakery.Plan(recipe.Id) then
					selected = nil
				end
			end
		elseif action == "Prep" then
			if payload ~= nil then
				if not prepare(payload) then
					return false, "Check the prep board"
				end
			elseif prep and not hand and prep.Stage == "Prepared" then
				held, board = prep, nil
			elseif not prep and hand and hand.Stage == "Prepared" then
				board, held = hand, nil
			else
				return false, "Bring ingredients from the pantry"
			end
		elseif action == machine then
			if heat then
				if heat.Stage ~= "Ready" then
					return false, machine .. " in use"
				end
				if hand then
					return false, "Set down what you're carrying first"
				end
				if not canUnload(heat) then
					return false, "No room for the tray"
				end
				held, oven = heat, nil
				notice = ""
			elseif hand and hand.Stage == "Prepared" then
				local ok, reason = bakery.Begin(hand.Id)
				if not ok then
					return false, reason
				end
				hand.Stage = "Cooking"
				oven, held = hand, nil
			else
				return false, "Bring a shaped tray from Prep"
			end
		elseif table.find(places, action) then
			if hand then
				if hand.Stage == "Ingredients" then
					return false, "Return ingredients to the pantry"
				end
				if rack[action] then
					return false, "This spot already holds a tray"
				end
				rack[action], held = hand, nil
			elseif rack[action] then
				held, rack[action] = rack[action], nil
			else
				return false, "Set a tray down here"
			end
		else
			return false, "Unavailable"
		end
		revision += 1
		return true, ""
	end
	local function arrive(): number?
		if not opened or customer or not display[1] then
			return nil
		end
		customer = true
		visit += 1
		return visit
	end
	local function atCounter(
		ticket: number,
		reached: boolean,
		speak: ((string) -> ())?,
		pick: ((number) -> number)?
	): boolean
		if not customer or order or ticket ~= visit then
			return false
		end
		if not reached then
			customer = false
			return false
		end
		-- Give each product one chance, using its oldest displayed tray.
		local choices: { number } = {}
		local seen: { [string]: boolean } = {}
		for index, entry in display do
			local id = entry.Tray.Recipe.Product.Id
			if not seen[id] then
				seen[id] = true
				table.insert(choices, index)
			end
		end
		local index = choices[if pick then pick(#choices) else math.random(#choices)]
		if speak then
			speak(`Could I have a {string.lower(display[index].Tray.Recipe.Product.Name)}, please?`)
		end
		order = index
		notify("A customer is waiting at the register.")
		return true
	end

	local function view()
		local v = bakery.View()
		local hand, prep, heat = held, board, oven
		local seconds = math.max(0, (v.Due or v.Time) - v.Time)
		local reserve = bakery.NeedsEmergencyFlour()
		local gather = if selected and not hand and not reserve then selected.Ingredients else nil

		local verbs: { [string]: string } = {

			Pantry = if reserve
				then "Use rainy-day flour"
				elseif hand then (if hand.Stage == "Ingredients" then "Return ingredients" else "")
				elseif selected then `Select Ingredients for {selected.Yield} {selected.Product.Name}{if selected.Yield
						== 1
					then ""
					else "s"}`
				else "",
		}
		if not hand and not customer then
			verbs.Sign = if opened then "Close bakery" else "Open bakery"
		elseif not hand and order then
			verbs.Register = "Serve " .. string.lower(display[order].Tray.Recipe.Product.Name)
		end
		if prep and not hand then
			verbs.Prep = if prep.Stage == "Prepared" then "Pick up tray" else "Resume prep"
		elseif hand and not prep then
			if hand.Stage == "Prepared" then
				verbs.Prep = "Set down tray"
			elseif hand.Stage == "Ingredients" then
				verbs.Prep = "Start prep"
			end
		end
		local work = nil
		local batch = prep or hand
		if batch and ((prep and prep.Stage ~= "Prepared") or (not prep and batch.Stage == "Ingredients")) then
			work = {
				Product = batch.Recipe.Product.Name,
				Stage = batch.Stage,
				Ingredients = batch.Recipe.Ingredients,
				Poured = table.clone(poured),
				Turns = if prep then turns else 0,
				Pieces = if prep then table.clone(pieces) else {},
			}
		end
		if heat then
			if heat.Stage == "Ready" and not hand and canUnload(heat) then
				verbs[machine] = "Collect tray"
			end
		elseif hand and hand.Stage == "Prepared" then
			verbs[machine] = "Load tray"
		end
		local function describe(t: Tray?): string
			return if t then t.Recipe.Product.Name .. " • " .. t.Stage else ""
		end
		local resting: { string } = {}
		for i, name in places do
			local tray = rack[name]
			resting[i] = describe(tray)
			if tray and not hand then
				verbs[name] = "Pick up tray"
			elseif not tray and hand and hand.Stage ~= "Ingredients" then
				verbs[name] = "Set down tray"
			end
		end
		local choices: { { Id: string, Text: string, Status: string, Reason: string } } = {}
		for _, r in recipes do
			local _, reason, availability = bakery.Plan(r.Id)
			local needs: { string } = {}
			for _, input in r.Ingredients do
				table.insert(needs, `{input.Grams}g {input.Item.Name}`)
			end
			local badge = if availability == "Locked"
				then "  •  Locked"
				elseif availability == "Missing" then "  •  Missing ingredients"
				else "  •  Ready"
			table.insert(choices, {
				Id = r.Id,
				Text = `{r.Product.Name} ×{r.Yield}{badge}\n{table.concat(needs, " + ")}`,
				Status = availability,
				Reason = reason,
			})
		end
		local stock: { { Id: string, Name: string, Quantity: number, Unit: string } } = {}
		local market: { { Id: string, Text: string, Price: number } } = {}
		for _, offer in start.Offers do
			local item = offer.Item
			table.insert(stock, {
				Id = item.Id,
				Name = item.Name,
				Quantity = v.Stock[item.Id] or 0,
				Unit = if item.Unit == "Gram" then "g" else "",
			})
			table.insert(market, {
				Id = offer.Id,
				Price = offer.Price,
				Text = `{item.Name}\n{offer.Price} coins per {offer.Grams} g`,
			})
		end
		local cases = {}
		for _, name in caseNames do
			local goods = displayed(name)
			if hand and hand.Stage == "Ready" and fitsCase(hand, name) then
				verbs[name] = "Stock display"
			end
			local counts: { string } = {}
			for _, r in recipes do
				local count = 0
				for _, product in goods do
					if product == r.Product.Name then
						count += 1
					end
				end
				if count > 0 then
					table.insert(counts, r.Product.Name .. " ×" .. count)
				end
			end
			table.insert(cases, { Name = name, Goods = goods, Summary = table.concat(counts, " / ") })
		end
		return {
			Stock = stock,
			Gather = gather,
			CarryingIngredients = hand ~= nil and hand.Stage == "Ingredients",
			Market = market,
			Cases = cases,
			Capacity = capacity,
			Selected = if selected then selected.Product.Name else "",
			Revision = revision,
			Status = if opened then "Open" else "Closed",
			Balance = v.Balance,

			Machine = machine,
			Verbs = verbs,
			Recipes = choices,
			Held = describe(hand),
			Board = describe(prep),
			Work = work,
			Oven = describe(heat),
			Rack = resting,
			Remaining = math.ceil(seconds),
			BakeProgress = if heat then 1 - seconds / heat.Recipe.Seconds else 0,
			NoticeId = noticeId,
			Notice = if v.Time < untilTime then notice else "",
		}
	end
	return {
		Act = act,
		Advance = tickTo,
		Arrive = arrive,
		AtCounter = atCounter,
		Waiting = function(): boolean
			return order ~= nil
		end,
		View = view,
	}
end
return table.freeze({ New = new, MachineFor = machineFor })
