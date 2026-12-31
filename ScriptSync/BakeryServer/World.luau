--!strict
local storage = game:GetService("ServerStorage")
local Catalog = require(script.Parent.Catalog)
local function bind(machine: string, offers: { Catalog.Offer })
	local shop = workspace:FindFirstChild("SprinkleBakery")
	assert(shop, "Missing SprinkleBakery")
	local installed = shop:FindFirstChild("InstalledEquipment")
	local asset = if machine == "Oven" then "BakeOven" else machine
	assert(installed, "Missing InstalledEquipment")
	local appliance = installed:FindFirstChild(asset)
	assert(appliance and appliance:IsA("Model"), "Missing installed " .. machine)
	for _, model in installed:GetChildren() do
		assert(model == appliance or model.Name ~= asset, "Duplicate installed " .. asset)
	end
	for _, child in appliance:GetDescendants() do
		assert(not child:IsA("LuaSourceContainer"), "Unexpected script in " .. asset)
	end
	-- Promote the existing preview in Play only. Never spawn a second oven.
	appliance:SetAttribute("EditorPreview", nil)
	local center, size = appliance:GetBoundingBox()
	assert(size.X > 1 and size.Z > 1, "Invalid " .. machine .. " dimensions")
	local register = shop:FindFirstChild("Register", true)
	assert(register and register:IsA("Attachment"), "Missing register service point")
	local templates = storage:FindFirstChild("CustomerTemplates")
	local template = templates and templates:FindFirstChild("BakeryCustomer")
	assert(template and template:IsA("Model") and template:FindFirstChildOfClass("Humanoid"), "Missing customer rig")
	local folder = Instance.new("Folder")
	folder.Name = "BakeryLive"
	folder.Parent = workspace
	local kitchen = shop:FindFirstChild("Kitchen", true)
	assert(kitchen, "Missing Kitchen")
	local board = kitchen:FindFirstChild("PrepBoard")
	assert(board and board:IsA("BasePart"), "Missing PrepBoard")
	local pantry = assert(kitchen:FindFirstChild("Pantry"))
	local fridge = assert(kitchen:FindFirstChild("Mint icebox"))
	local extras = storage:FindFirstChild("TestPantry")
	local shelves: { [string]: { Bag: Model, Plaque: Model, Stock: Instance, Trim: Instance } } = {}
	local shelfOwner: Player? = nil
	local slots: { [Instance]: number } = {}
	for _, offer in offers do
		local item = offer.Item
		local cold = item.Storage == "Refrigerator"
		local station = if cold then fridge else pantry
		local shelf = station:FindFirstChild(if cold then "Chilled shelf" else "Maple shelf 2")
		local bag = pantry:FindFirstChild(item.Name, true) or (extras and extras:FindFirstChild(item.Name))
		local plaque = pantry:FindFirstChild(item.Name .. " plaque", true)
			or (extras and extras:FindFirstChild(item.Name .. " plaque"))
		assert(
			shelf and shelf:IsA("BasePart") and bag and bag:IsA("Model") and plaque and plaque:IsA("Model"),
			"Missing shelf props for " .. item.Name
		)
		local slot = (slots[station] or 0) + 1
		slots[station] = slot
		local at = shelf.CFrame * CFrame.new((slot - 1.5) * 2.04, 0, 0)
		-- Leave space for two items on the shallow glass shelf.
		if cold and bag:GetExtentsSize().Z > 0.9 then
			bag:ScaleTo(bag:GetScale() * 0.9 / bag:GetExtentsSize().Z)
		end
		bag:PivotTo(at * CFrame.new(0, 0.16, if cold then 1.28 else 1.18) * bag:GetPivot().Rotation)
		plaque:PivotTo(at * CFrame.new(0, 0, 1.94))
		shelves[item.Id] = {
			Bag = bag,
			Plaque = plaque,
			Stock = assert(station:FindFirstChild("Ingredients")),
			Trim = assert(station:FindFirstChild("Shelf trim")),
		}
		bag.Parent, plaque.Parent = nil, nil
	end
	local function anchorAt(model: Instance, name: string): CFrame
		local point = model:FindFirstChild(name, true)
		assert(point and point:IsA("Attachment"), "Missing kitchen attachment " .. name)
		return point.WorldCFrame
	end
	local ovenTray = anchorAt(appliance, "Tray")
	local points: { [string]: Vector3 } = {
		Pantry = anchorAt(kitchen, "PantryPoint").Position,
		Prep = (board.CFrame * CFrame.new(0, 0, 3.3)).Position,
		[machine] = Vector3.new(ovenTray.X, 3, center.Z + size.Z / 2 + 2),
		Register = register.WorldPosition,
	}
	local benches: { CFrame } = {}
	for i = 1, 3 do
		local name = "Bench " .. i
		local surface = anchorAt(kitchen, name)
		benches[i] = surface
		points[name] = (surface * CFrame.new(0, 0, 3)).Position
	end
	local cases = assert(shop:FindFirstChild("Stations")):FindFirstChild("DisplayCases")
	assert(cases, "Missing DisplayCases")
	local caseNames: { string } = {}
	local surfaces: { [string]: Attachment } = {}
	local interactions: { [string]: Attachment } = {}
	for _, model in cases:GetChildren() do
		if not model:IsA("Model") then
			continue
		end
		local base = model:FindFirstChild("DisplayBase")
		assert(base and base:IsA("BasePart"), model.Name .. " needs a DisplayBase")
		local anchor = base:FindFirstChild("Interaction")
		local surface = base:FindFirstChild("Merchandise")
		assert(
			anchor and anchor:IsA("Attachment") and surface and surface:IsA("Attachment"),
			"Missing display attachments on " .. model.Name
		)
		assert(not points[model.Name], "Duplicate station " .. model.Name)
		table.insert(caseNames, model.Name)
		interactions[model.Name] = anchor
		surfaces[model.Name] = surface
		points[model.Name] = anchor.WorldPosition
	end
	table.sort(caseNames)
	assert(#caseNames > 0, "No display cases")
	local signs: { TextLabel } = {}
	for _, v in shop:GetDescendants() do
		if v:IsA("TextLabel") and v.Text == "OPEN" then
			table.insert(signs, v)
		end
	end
	local function part(name: string, pos: Vector3, size3: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Size = size3
		p.Position = pos
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = folder
		return p
	end
	for name, pos in points do
		local marker = part(name, pos, Vector3.one, Color3.new())
		local anchor = interactions[name]
		if anchor then
			marker.CFrame = anchor.WorldCFrame
			marker:SetAttribute("DisplayCase", true)
		end
		marker.Transparency = 1
	end

	for _, surface in benches do
		part(
			"Tray mat",
			surface.Position + Vector3.new(0, 0.025, 0),
			Vector3.new(3.75, 0.05, 2.1),
			Color3.fromRGB(71, 136, 125)
		)
	end
	local food = Instance.new("Folder")
	food.Name = "Trays"
	food.Parent = folder
	local cream = Color3.fromRGB(255, 224, 163)
	local function roundPart(p: Part)
		-- A sphere mesh follows all three dimensions, including flattened rolls and glaze.
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	local function tray(info: string, at: CFrame, root: BasePart?, target: Model?)
		if info == "" then
			return
		end
		local function piece(name: string, offset: Vector3, size3: Vector3, color: Color3, round: boolean?)
			local p = part(name, Vector3.zero, size3, color)
			p.CFrame = at * CFrame.new(offset)
			if round then
				roundPart(p)
			end
			p.Parent = target or food
			if root then
				p:SetAttribute("Carried", true)
				p.Massless = true
				p.Anchored = false
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = root
				weld.Part1 = p
				weld.Parent = p
			end
		end
		piece("Sheet", Vector3.zero, Vector3.new(3.5, 0.15, 1.65), Color3.fromRGB(64, 71, 82))
		piece("Parchment", Vector3.new(0, 0.09, 0), Vector3.new(3.3, 0.04, 1.5), Color3.fromRGB(242, 224, 195))
		for i = -1, 1 do
			local pos = Vector3.new(i * 1.06, 0.39, 0)
			local baked = info:find("Ready")
			piece(
				"Roll",
				pos,
				Vector3.new(0.99, 0.72, 1.05),
				if baked then Color3.fromRGB(197, 103, 32) else cream,
				true
			)
			piece(
				"Crown",
				pos + Vector3.new(0, 0.22, 0),
				Vector3.new(0.76, 0.36, 0.82),
				if info:find("Sweet")
					then Color3.fromRGB(255, 166, 170)
					elseif baked then Color3.fromRGB(246, 157, 58)
					else cream,
				true
			)
		end
	end
	-- Use the same pan and rolls for the local close-up and the player's hands.
	local pan = Instance.new("Model")
	pan.Name = "OvenTray"
	tray("Ready", ovenTray, nil, pan)
	pan.WorldPivot = ovenTray
	pan.Parent = game:GetService("ReplicatedStorage")
	for _, surface in surfaces do
		local liner = part("Case liner", Vector3.zero, Vector3.new(5.1, 0.03, 2.32), Color3.fromRGB(239, 208, 154))
		liner.CFrame = surface.WorldCFrame * CFrame.new(0, 0.015, 0)
		liner.Parent = surface:FindFirstAncestorOfClass("Model")
	end
	local grips: { Instance } = {}
	local previous = ""
	local carrier: BasePart? = nil
	local function update(
		state: {
			Stock: { { Id: string, Name: string, Quantity: number, Unit: string } },
			Status: string,
			Held: string,
			CarryingIngredients: boolean,
			Board: string,
			Oven: string,
			Rack: { string },
			Cases: { { Name: string, Goods: { string }, Summary: string } },
		},
		owner: Player?
	)
		for _, item in state.Stock do
			local shelf = shelves[item.Id]
			if shelf then
				local stocked = item.Quantity > 0
				shelf.Bag.Parent = if stocked then shelf.Stock else nil
				if stocked or shelfOwner ~= owner then
					shelf.Plaque.Parent = if stocked then shelf.Trim else nil
				end
			end
		end
		shelfOwner = owner
		for _, label in signs do
			label.Text = string.upper(state.Status)
		end
		local char = owner and owner.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local torso = if root and root:IsA("BasePart") then root else nil
		local key = table.concat({ state.Held, state.Board, state.Oven, table.concat(state.Rack, ",") }, "/")
		for _, case in state.Cases do
			key ..= "/" .. table.concat(case.Goods, ",")
		end
		if previous == key and carrier == torso then
			return
		end
		previous, carrier = key, torso
		food:ClearAllChildren()
		for _, case in state.Cases do
			local surface = surfaces[case.Name]
			local model = assert(surface:FindFirstAncestorOfClass("Model"))
			for _, label in model:GetDescendants() do
				if label:IsA("TextLabel") then
					label.Text = if #case.Goods == 0 then "" else case.Summary
				end
			end
			local products = model:FindFirstChild("Products") or Instance.new("Folder")
			products.Name = "Products"
			products.Parent = model
			products:ClearAllChildren()
			for i, name in case.Goods do
				local at = surface.WorldCFrame
					* CFrame.new((i - 1) % 4 * 1.1 - 1.65, 0.31, math.floor((i - 1) / 4) * 0.62 - 0.62)
				local product = Instance.new("Model")
				product.Name = name
				product.Parent = products
				local bun = part("Base", at.Position, Vector3.new(0.92, 0.56, 0.6), Color3.fromRGB(203, 114, 44))
				bun.CFrame = at
				roundPart(bun)
				bun.Parent = product
				local crown = part(
					"Top",
					at.Position,
					Vector3.new(0.78, 0.33, 0.55),
					if name:find("Sweet") then Color3.fromRGB(255, 169, 180) else Color3.fromRGB(246, 164, 72)
				)
				crown.CFrame = at * CFrame.new(0, 0.16, 0)
				roundPart(crown)
				crown.Parent = product
			end
		end
		if state.Board:find("Prepared") then
			tray(state.Board, board.CFrame * CFrame.new(0, 0.11, 0))
		end
		for _, grip in grips do
			grip:Destroy()
		end
		table.clear(grips)
		if torso and char and state.Held ~= "" then
			if not state.CarryingIngredients then
				tray(state.Held, torso.CFrame * CFrame.new(0, 0.12, -1.65), torso)
			end
			local width = if state.CarryingIngredients then 1.14 else 1.2
			for _, side in { "Left", "Right" } do
				local arm = char:FindFirstChild(side .. "UpperArm")
				local hand = char:FindFirstChild(side .. "Hand")
				local human = char:FindFirstChildOfClass("Humanoid")
				if arm and hand and human then
					local grip = Instance.new("Attachment")
					grip.Position = Vector3.new(if side == "Left" then -width else width, -0.08, -1.54)
					grip.Parent = torso
					local ik = Instance.new("IKControl")
					ik.Type = Enum.IKControlType.Position
					ik.ChainRoot = arm
					ik.EndEffector = hand
					ik.Target = grip
					ik.Parent = human
					table.insert(grips, ik)
					table.insert(grips, grip)
				end
			end
		end
		for i, info in state.Rack do
			tray(info, benches[i] * CFrame.new(0, 0.13, 0))
		end
	end
	local function visit(atCounter: (boolean, (string) -> ()) -> ())
		local rig = template:Clone()
		local human = rig:FindFirstChildOfClass("Humanoid")
		local root = rig:FindFirstChild("HumanoidRootPart")
		assert(human and root and root:IsA("BasePart"), "Invalid customer")
		human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		human.WalkSpeed = 8
		local street = Vector3.new(11, 3, 26)
		local door = Vector3.new(11, 3, 9)
		rig:PivotTo(CFrame.new(street))
		rig.Parent = folder
		root:SetNetworkOwner(nil)
		local walk = rig:FindFirstChild("WalkAnim", true)
		local animator = human:FindFirstChildOfClass("Animator")
		local track = if animator and walk and walk:IsA("Animation") then animator:LoadAnimation(walk) else nil
		if track then
			track.Looped = true
			track:Play()
		end
		local function go(point: Vector3): boolean
			human:MoveTo(point)
			return human.MoveToFinished:Wait() and (root.Position - point).Magnitude < 4
		end
		local reached = go(door) and go(Vector3.new(2, 3, 5))
		if track then
			track:Stop()
		end
		local bubble = Instance.new("BillboardGui")
		bubble.Name = "Order"
		bubble.Size = UDim2.fromOffset(214, 64)
		bubble.StudsOffsetWorldSpace = Vector3.new(0, 2.25, 0)
		bubble.AlwaysOnTop = true
		atCounter(reached, function(request: string)
			local paper = Color3.fromRGB(255, 247, 225)
			local tail = Instance.new("Frame")
			tail.Size = UDim2.fromOffset(14, 14)
			tail.Position = UDim2.new(0.5, -7, 1, -17)
			tail.Rotation = 45
			tail.BorderSizePixel = 0
			tail.BackgroundColor3 = paper
			tail.Parent = bubble
			local text = Instance.new("TextLabel")
			text.Size = UDim2.new(1, 0, 1, -10)
			text.BackgroundColor3 = paper
			text.TextColor3 = Color3.fromRGB(76, 42, 33)
			text.Font = Enum.Font.GothamMedium
			text.TextSize = 16
			text.TextWrapped = true
			text.Text = request
			local corner = Instance.new("UICorner")
			corner.Parent = text
			text.Parent = bubble
			bubble.Parent = rig:FindFirstChild("Head")
			task.wait(0.65)
		end)
		bubble:Destroy()
		task.wait(0.8)
		if track then
			track:Play()
		end
		go(door)
		go(street)
		rig:Destroy()
	end
	return {
		CaseNames = caseNames,
		Interactions = interactions,
		Points = points,
		Update = update,
		Visit = visit,
		Folder = folder,
	}
end
return { Bind = bind }
