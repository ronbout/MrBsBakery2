--!strict
local tween = game:GetService("TweenService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local guiService = game:GetService("GuiService")
local input = game:GetService("UserInputService")
local storage = game:GetService("ReplicatedStorage")
local message = require(storage:WaitForChild("BakeryShared"):WaitForChild("Startup"))
local remote = storage:WaitForChild("BakeryAction")
assert(remote:IsA("RemoteEvent"), "Missing bakery actions")
local live = workspace:WaitForChild("BakeryLive")
local Preparation = require(script.Parent.Preparation)
local Pantry = require(script.Parent.Pantry)
local Oven = require(script.Parent.Oven)
local bindKitchenCamera = require(script.Parent.KitchenCamera)
type Choice = { Id: string, Text: string, Status: string, Reason: string? }

type View = {
	Gather: { Pantry.Ingredient }?,
	CarryingIngredients: boolean,
	Stock: { { Id: string, Name: string, Quantity: number, Unit: string } },
	Market: { { Id: string, Text: string, Price: number } },
	Cases: { { Name: string, Goods: { string }, Summary: string } },
	Selected: string,
	Capacity: number,
	Revision: number,
	Status: string,
	Balance: number,
	Machine: string,
	Held: string,
	Board: string,
	Work: Preparation.Work?,
	Oven: string,
	BakeProgress: number,
	Rack: { string },
	Remaining: number,
	Notice: string,
	NoticeId: number,
	Verbs: { [string]: string },
	Recipes: { Choice },
}
local state: View? = nil
local cream = Color3.fromRGB(255, 247, 225)
local cocoa = Color3.fromRGB(74, 40, 37)
local green = Color3.fromRGB(22, 101, 85)
local berry = Color3.fromRGB(168, 55, 74)
local screen = Instance.new("ScreenGui")
screen.Name = "Bakehouse"
screen.ResetOnSpawn = false
screen.Parent = player:WaitForChild("PlayerGui")

local function style(obj: GuiObject, parent: Instance, x: number, y: number, w: number, h: number, color: Color3)
	obj.Position = UDim2.fromOffset(x, y)
	obj.Size = UDim2.fromOffset(w, h)
	obj.BackgroundColor3 = color
	obj.BorderSizePixel = 0
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 12)
	round.Parent = obj
	obj.Parent = parent
end
local function label(parent: Instance, x: number, y: number, w: number, h: number, size: number): TextLabel
	local l = Instance.new("TextLabel")
	style(l, parent, x, y, w, h, cream)
	l.BackgroundTransparency = 1
	l.Text = ""
	l.TextColor3 = cocoa
	l.TextSize = size
	l.TextWrapped = true
	l.Font = Enum.Font.GothamBold
	return l
end
local function button(
	parent: Instance,
	text: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3
): TextButton
	local b = Instance.new("TextButton")
	style(b, parent, x, y, w, h, color)
	b.Name = text
	b.Text = text
	b.TextColor3 = cream
	b.TextSize = 15
	b.TextWrapped = true
	b.Font = Enum.Font.GothamBold
	return b
end
local function panel(name: string, width: number, height: number): Frame
	local f = Instance.new("Frame")
	style(f, screen, 0, 0, width, height, cream)
	f.Name = name
	f.AnchorPoint = Vector2.new(0.5, 0)
	local stroke = Instance.new("UIStroke")
	stroke.Color = cocoa
	stroke.Transparency = 0.75
	stroke.Thickness = 2
	stroke.Parent = f
	return f
end

local top = panel("Office", 430, 50)
top.Position = UDim2.new(0.5, 0, 0, 4)
local cash = label(top, 2, 2, 90, 46, 14)
local sign = button(screen, "BakerySign", 10, 6, 108, 46, berry)
sign.Visible = false
local border = Instance.new("UIStroke")
border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
border.Color = cream
border.Thickness = 2
border.Parent = sign
for _, side in { -1, 1 } do
	local wire = Instance.new("Frame")
	style(wire, sign, 17 + 6 * side, 13, 15, 2, cream)
	wire.Rotation = side * 32
end
local plaque = Instance.new("Frame")
style(plaque, sign, 12, 17, 25, 16, cream)
local status = label(sign, 40, 0, 64, 46, 14)
status.TextColor3 = cream
sign.Text = ""
local recipes = button(top, "Recipes", 94, 4, 82, 42, green)
local inventory = button(top, "Stock", 180, 4, 70, 42, green)
local work = button(top, "Kitchen", 254, 4, 85, 42, green)
local market = button(top, "Market", 343, 4, 82, 42, cocoa)
local note = panel("Message", 338, 68)
note.AnchorPoint = Vector2.zero
note.Visible = false
note.BackgroundColor3 = cocoa
local category = label(note, 14, 4, 276, 19, 12)
category.TextColor3 = Color3.fromRGB(255, 210, 133)
category.TextXAlignment = Enum.TextXAlignment.Left
local body = label(note, 14, 22, 272, 41, 14)
body.TextXAlignment = Enum.TextXAlignment.Left
body.TextColor3 = cream
local dismiss = button(note, "×", 289, 12, 43, 44, berry)
local tip = true
local expires = 0
local function announce(title: string, text: string, duration: number)
	category.Text = title
	body.Text = text
	expires = os.clock() + duration
	note.AnchorPoint = Vector2.new(0.15, 0)
	note.BackgroundColor3 = green
	tween
		:Create(
			note,
			TweenInfo.new(0.28, Enum.EasingStyle.Quad),
			{ AnchorPoint = Vector2.zero, BackgroundColor3 = cocoa }
		)
		:Play()
end
dismiss.Activated:Connect(function()
	tip = false
	expires = 0
	note.Visible = false
end)
local menu = panel("Choices", 362, 272)
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.Position = UDim2.fromScale(0.5, 0.5)
menu.Visible = false
local heading = label(menu, 6, 5, 240, 40, 18)
local close = button(menu, "Back", 282, 5, 74, 42, berry)
local options: { TextButton } = {}
for i = 1, 4 do
	options[i] = button(menu, "Option" .. i, 8, 51 + (i - 1) * 63, 346, 56, green)
end
local footer = label(menu, 9, 247, 344, 31, 14)
local recipeMessage = ""
local lines: { TextLabel } = {}
local function addLine(i: number)
	local l = label(menu, 10, 51 + (i - 1) * 27, 342, 26, 14)
	l.TextXAlignment = Enum.TextXAlignment.Left
	if i % 2 == 1 then
		l.BackgroundColor3 = Color3.fromRGB(248, 227, 196)
		l.BackgroundTransparency = 0.12
	end
	table.insert(lines, l)
end
local quantities: { TextLabel } = {}
local page = ""
local function resize()
	local size = screen.AbsoluteSize
	local signY = if size.X < 686 then 62 else 6
	sign.Position = UDim2.fromOffset(10, signY)
	note.Position = if size.Y < 450
		then UDim2.new(0.5, -math.min(169, size.X / 2 - 8), 1, -78)
		else UDim2.fromOffset(10, signY + 56)
	for _, panelGui in { top, menu, note } do
		local scale = panelGui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		scale.Parent = panelGui
		scale.Scale = math.min(1, (size.X - 16) / panelGui.Size.X.Offset, (size.Y - 12) / panelGui.Size.Y.Offset)
	end
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local function send(action: string)
	local v = state
	if v then
		remote:FireServer(action, v.Revision)
	end
end
sign.Activated:Connect(function()
	if state and state.Verbs.Sign then
		send("Sign")
	end
end)
local cart: { [string]: number } = {}
local basket = Instance.new("Frame")
basket.Name = "Cart"
basket.BackgroundTransparency = 1
basket.Size = UDim2.fromScale(1, 1)
basket.Visible = false
basket.Parent = menu
local total = label(basket, 10, 0, 166, 46, 15)
total.TextXAlignment = Enum.TextXAlignment.Left
local checkout = button(basket, "Checkout", 184, 0, 168, 46, green)
local controls: { { Minus: TextButton, Count: TextLabel, Plus: TextButton } } = {}
local function enable(b: TextButton, active: boolean)
	b.Interactable = active
	b.Selectable = active
	b.BackgroundColor3 = if active then green else Color3.fromRGB(237, 219, 193)
	b.TextColor3 = if active then cream else cocoa
end
local function cartTotal(v: View): number
	local cost = 0
	for _, offer in v.Market do
		cost += (cart[offer.Id] or 0) * offer.Price
	end
	return cost
end
local function drawCart(v: View)
	local cost = cartTotal(v)
	local left = v.Balance - cost
	for i, offer in v.Market do
		local row = controls[i]
		if not row then
			local y = 54 + (i - 1) * 56
			local item = label(basket, 14, y, 184, 46, 15)
			item.TextXAlignment = Enum.TextXAlignment.Left
			item.Text = offer.Text
			local minus = button(basket, "−", 203, y, 46, 46, green)
			local plus = button(basket, "+", 306, y, 46, 46, green)
			minus.Name = "Remove " .. offer.Id
			plus.Name = "Add " .. offer.Id
			minus.TextSize = 22
			plus.TextSize = 22
			row = { Minus = minus, Count = label(basket, 249, y, 57, 46, 17), Plus = plus }
			controls[i] = row
			local id = offer.Id
			minus.Activated:Connect(function()
				local count = cart[id] or 0
				cart[id] = if count > 1 then count - 1 else nil
			end)
			plus.Activated:Connect(function()
				local current = state
				if page == "Market" and current and cartTotal(current) + offer.Price <= current.Balance then
					cart[id] = (cart[id] or 0) + 1
				end
			end)
		end
		local count = cart[offer.Id] or 0
		row.Count.Text = tostring(count)
		enable(row.Minus, count > 0)
		enable(row.Plus, offer.Price <= left)
	end
	local y = 56 + #v.Market * 56
	total.Position = UDim2.fromOffset(14, y)
	total.Text = `Total  {cost} coins`
	checkout.Position = UDim2.fromOffset(184, y)
	enable(checkout, cost > 0 and left >= 0)
end
local function setPage(name: string)
	if name ~= "Market" then
		table.clear(cart)
	end
	basket.Visible = name == "Market"
	page = name
	recipeMessage = ""
	local count = if state then #state.Stock else 0
	if state then
		for i = #lines + 1, math.max(count, 3 + #state.Rack + #state.Cases) do
			addLine(i)
		end
	end
	local height = 44
	for i, option in options do
		option.Size = UDim2.fromOffset(346, height)
		option.Position = UDim2.fromOffset(8, 51 + (i - 1) * 49)
		option.Visible = name == "Recipes" and state ~= nil and state.Recipes[i] ~= nil
	end
	menu.Size = UDim2.fromOffset(
		362,
		if page == "Pantry"
			then 62 + count * 40
			elseif page == "Market" then 112 + (if state then #state.Market else 0) * 56
			elseif page == "Recipes" then 282
			else 56 + 27 * #lines
	)
	resize()
	for _, amount in quantities do
		amount.Visible = false
	end
	for i, line in lines do
		line.Position = UDim2.fromOffset(10, 51 + (i - 1) * (if page == "Pantry" then 40 else 27))
		line.Size = UDim2.fromOffset(342, if page == "Pantry" then 38 else 26)
		line.TextSize = if page == "Pantry" then 16 else 14
	end
	menu.Visible = name ~= ""
	note.Visible = not menu.Visible and os.clock() < expires
	top.Visible = not menu.Visible
	sign.Visible = not menu.Visible and state ~= nil
	guiService.SelectedObject = if input.GamepadEnabled and menu.Visible
		then (if name == "Recipes" then options[1] else close)
		else nil
end
checkout.Activated:Connect(function()
	local v = state
	if page == "Market" and v and next(cart) and cartTotal(v) <= v.Balance then
		remote:FireServer("Checkout", v.Revision, cart)
		setPage("")
	end
end)
close.Activated:Connect(function()
	setPage("")
end)
recipes.Activated:Connect(function()
	setPage("Recipes")
end)

inventory.Activated:Connect(function()
	setPage("Pantry")
end)
work.Activated:Connect(function()
	setPage("Kitchen")
end)
market.Activated:Connect(function()
	setPage("Market")
end)
for i, b in options do
	b.Activated:Connect(function()
		local v = state
		if v and page == "Recipes" then
			local choice = v.Recipes[i]
			if not choice then
				return
			end
			if choice.Status ~= "Ready" then
				recipeMessage = choice.Reason or "Locked"
				return
			end
			send(choice.Id)
		end
		setPage("")
	end)
end
local leftPantry = false
local pantry = Pantry.new(screen, menu, function()
	send("Pantry")
end)
local prep = Preparation.new(screen, function(step: unknown)
	if state then
		remote:FireServer("Prep", state.Revision, step)
	end
end)
local ovenView = Instance.new("ScreenGui")
ovenView.Name = "OvenView"
ovenView.Enabled = false
ovenView.ResetOnSpawn = false
ovenView.Parent = screen.Parent
local away = button(ovenView, "Step Away", 0, 0, 178, 44, berry)
away.AnchorPoint = Vector2.new(0.5, 1)
away.Position = UDim2.new(0.5, 0, 1, -12)
local oven = Oven.new(screen, ovenView, away)
task.spawn(bindKitchenCamera)
local function canWatch(v: View, name: string): boolean
	return name == "Oven" and v.Oven ~= "" and v.Remaining > 0
end
local function interact(name: string)
	local v = state
	if menu.Visible or oven.Active() or pantry.Active() or not v then
		return
	end
	if canWatch(v, name) then
		oven.Watch()
	elseif not v.Verbs[name] or v.Verbs[name] == "" then
		return
	elseif name == "Pantry" and v.CarryingIngredients and not leftPantry then
		return
	elseif name == "Pantry" and v.Gather then
		local stock: { [string]: number } = {}
		for _, item in v.Stock do
			stock[item.Id] = item.Quantity
		end
		pantry.Open(v.Gather, stock)
	elseif name == "Prep" and v.Work then
		prep.Open()
	else
		send(name)
	end
end

-- Keep each control on its own work surface. Only the closest action gets the shortcut.
local prompts = Instance.new("Folder")
prompts.Name = "Stations"
prompts.Parent = screen
local function station(point: BasePart)
	local name = point.Name
	local display = point:GetAttribute("DisplayCase") == true
	local front = display or name == "Register"
	local offset = if front
		then Vector3.new(0, 1.55, 3)
		elseif name == "Oven" then Vector3.new(0, 3, -3)
		else Vector3.new(0, 1.15, if name == "Prep" then 3 else -3)
	local card = Instance.new("Frame")
	style(card, prompts, 0, 0, 166, 50, green)
	card.Name = name
	card.AnchorPoint = Vector2.new(0.5, 1)
	card.Visible = false
	local contents = if display then label(prompts, 0, 0, 154, 26, 13) else nil
	if contents then
		contents.Name = name .. " contents"
		contents.AnchorPoint = Vector2.new(0.5, 1)
		contents.BackgroundColor3 = cocoa
		contents.BackgroundTransparency = 0.15
		contents.TextColor3 = cream
		contents.Visible = false
		card.Destroying:Connect(function()
			contents:Destroy()
		end)
	end
	local arrow = Instance.new("Frame")
	arrow.Size = UDim2.fromOffset(14, 14)
	arrow.Position = UDim2.fromOffset(76, 42)
	arrow.Rotation = 45
	arrow.BorderSizePixel = 0
	arrow.Parent = card
	local title = label(card, 2, 3, 162, 16, 12)
	title.TextColor3 = Color3.fromRGB(255, 225, 161)
	local action = button(card, "Interact", 0, 0, 166, 50, green)
	if name == "Pantry" then
		card.Size = UDim2.fromOffset(200, 58)
		action.Size = card.Size
		title.Size = UDim2.fromOffset(196, 16)
		arrow.Position = UDim2.fromOffset(93, 50)
	end
	action.BackgroundTransparency = 1
	action.TextSize = 14
	action.Selectable = false
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 15)
	pad.Parent = action
	action.Activated:Connect(function()
		interact(name)
	end)
	local last = ""
	local function draw(v: View, position: Vector2?, focus: boolean)
		if not position then
			card.Visible = false
			return
		end
		local verb = v.Verbs[name]
		local key = if not focus or input.TouchEnabled then "" elseif input.GamepadEnabled then "  [X]" else "  [E]"
		title.Text = string.upper(name) .. key
		action.Text = if canWatch(v, name)
			then `Watch Bake • {v.Remaining}s`
			elseif verb then verb
			elseif v.Remaining > 0 then `Baking • {v.Remaining}s`
			elseif v.Held ~= "" then "Ready • Hands full"
			else "Ready • No space"
		action.Active = verb ~= nil or canWatch(v, name)
		local color = if action.Active then green else cocoa
		arrow.BackgroundColor3 = color
		local identity = verb or (if v.Remaining > 0 then "Baking" else "Ready")
		if not card.Visible or last ~= identity then
			last = identity
			card.BackgroundColor3 = berry
			tween:Create(card, TweenInfo.new(0.38), { BackgroundColor3 = color }):Play()
		end
		card.Position = UDim2.fromOffset(position.X, position.Y - 10)
		card.Visible = true
	end
	return {
		Point = point,
		Name = name,
		Front = front,
		Display = display,
		Contents = contents,
		Offset = offset,
		Draw = draw,
		Card = card,
		ScreenPoint = nil :: Vector2?,
	}
end
local stations = {}
local function addStation(point: Instance)
	if point:IsA("BasePart") and point.Transparency == 1 then
		stations[point] = station(point)
	end
end
live.ChildAdded:Connect(addStation)
live.ChildRemoved:Connect(function(point)
	if not point:IsA("BasePart") then
		return
	end
	local item = stations[point]
	if item then
		item.Card:Destroy()
		stations[point] = nil
	end
end)
for _, point in live:GetChildren() do
	addStation(point)
end
local focused = ""
game:GetService("RunService").RenderStepped:Connect(function()
	local v = state
	local camera = workspace.CurrentCamera
	local char = player.Character
	focused = ""
	if not v or not camera then
		return
	end
	local pos = if char then char:GetPivot().Position else Vector3.zero
	pantry.Carry(
		if char and v.CarryingIngredients and not prep.Active() and not oven.Active() then char:GetPivot() else nil
	)
	local closest = 5
	local target: Vector2? = nil
	for _, item in stations do
		item.ScreenPoint = nil
		local verb = v.Verbs[item.Name]
		local baking = item.Name == v.Machine and v.Oven ~= ""
		local distance = (pos - item.Point.Position).Magnitude
		local inRange = if item.Display
			then item.Point.CFrame:PointToObjectSpace(pos).Z < 4
			else pos.Z < 0 and item.Front == (pos.Z > -5.8)
		local inspecting = item.Display and distance < 2.9
		if item.Name == "Pantry" and v.CarryingIngredients and not leftPantry then
			leftPantry = char ~= nil and distance >= 5
			continue
		end
		if item.Contents then
			item.Contents.Visible = false
		end
		if
			char
			and not menu.Visible
			and inRange
			and (item.Name ~= "Prep" or prep.Ready())
			and distance < 5
			and ((verb and verb ~= "") or baking or inspecting)
		then
			local xy, visible = camera:WorldToScreenPoint(item.Point.CFrame * item.Offset)
			if visible then
				local p = Vector2.new(
					math.clamp(
						xy.X,
						item.Card.Size.X.Offset / 2,
						math.max(item.Card.Size.X.Offset / 2, screen.AbsoluteSize.X - item.Card.Size.X.Offset / 2)
					),
					math.clamp(xy.Y, 126, math.max(126, screen.AbsoluteSize.Y - 8))
				)
				item.ScreenPoint = p
				if inspecting and item.Contents then
					for _, case in v.Cases do
						if case.Name == item.Name then
							item.Contents.Text = if case.Summary == "" then "Empty" else case.Summary
							item.Contents.Visible = true
							break
						end
					end
				end
				if (verb or canWatch(v, item.Name)) and distance < closest then
					closest = distance
					focused = item.Name
					target = p
				end
			end
		end
	end
	for _, item in stations do
		local p = item.ScreenPoint
		if
			p
			and target
			and item.Name ~= focused
			and math.abs(p.X - target.X) < 172
			and math.abs(p.Y - target.Y) < 64
		then
			local shift = if p.X < target.X then -172 else 172
			local x = target.X + shift
			if x >= 86 and x <= screen.AbsoluteSize.X - 86 then
				p = Vector2.new(x, p.Y)
			else
				p = Vector2.new(p.X, target.Y + (if target.Y > 182 then -64 else 64))
			end
		end
		if p and item.Contents and item.Contents.Visible then
			item.Contents.Position = UDim2.fromOffset(p.X, p.Y - (if v.Verbs[item.Name] then 64 else 10))
		end
		item.Draw(v, if item.Display and not v.Verbs[item.Name] then nil else p, item.Name == focused)
	end
end)
input.InputBegan:Connect(function(key, processed)
	if processed or prep.Active() or pantry.Active() then
		return
	end
	local k = key.KeyCode
	if oven.Active() then
		if k == Enum.KeyCode.ButtonB or k == Enum.KeyCode.E or k == Enum.KeyCode.Backspace then
			oven.StepAway()
		end
		return
	end
	if k == Enum.KeyCode.E or k == Enum.KeyCode.ButtonX then
		interact(focused)
	elseif k == Enum.KeyCode.R or k == Enum.KeyCode.ButtonY then
		setPage("Recipes")
	elseif k == Enum.KeyCode.M or k == Enum.KeyCode.ButtonR1 then
		setPage("Market")
	elseif k == Enum.KeyCode.I or k == Enum.KeyCode.ButtonL1 then
		setPage("Pantry")
	elseif k == Enum.KeyCode.K or k == Enum.KeyCode.DPadUp then
		setPage("Kitchen")
	elseif k == Enum.KeyCode.Backspace or k == Enum.KeyCode.ButtonB then
		setPage("")
	end
end)
remote.OnClientEvent:Connect(function(v: View, reason: string?)
	local previous = state
	state = v
	if not v.CarryingIngredients then
		leftPantry = false
		if previous and previous.CarryingIngredients or reason then
			pantry.Clear()
		end
	end
	oven.Update(v.Oven, v.BakeProgress)
	away.Text = `Step Away  •  {v.Remaining}s`
	if not previous or previous.Revision ~= v.Revision or reason then
		prep.Update(v.Work)
	end
	if reason then
		announce("CHECK", reason, 3)
	elseif v.Notice ~= "" and (not previous or previous.NoticeId ~= v.NoticeId) then
		announce("BAKERY", v.Notice, 3)
	elseif not previous then
		announce("FIRST BATCH", "Open Recipes and choose what you'd like to bake.", 14)
	elseif tip and previous.Held == "" and v.CarryingIngredients then
		tip = false
		announce("TIP", "Mix the ingredients at Prep.", 6)
	elseif previous.Board ~= v.Board and v.Board ~= "" then
		expires = 0
	end
end)
print(message("Client"))
while task.wait(0.08) do
	local v = state
	if not v then
		continue
	end
	cash.Text = v.Balance .. " coins"
	sign.Visible = not menu.Visible
	sign.Interactable = v.Verbs.Sign ~= nil
	sign.Selectable = sign.Interactable
	sign.BackgroundColor3 = if v.Status == "Open" then green else berry
	sign.BackgroundTransparency = if sign.Interactable then 0 else 0.35
	status.Text = v.Status
	note.Visible = not menu.Visible and os.clock() < expires
	if menu.Visible then
		if page == "Market" then
			drawCart(v)
		end
		heading.Text = if page == "Market"
			then "Market   •   " .. v.Balance .. " coins"
			elseif page == "Pantry" then "Pantry & Fridge"
			else page
		for i, b in options do
			local choice = v.Recipes[i]
			b.Visible = page == "Recipes" and choice ~= nil
			if choice then
				b.Text = choice.Text
				local blocked = choice.Status ~= "Ready"
				b.AutoButtonColor = not blocked
				b.BackgroundTransparency = if blocked then 1 else 0
				b.BackgroundColor3 = green
				b.Font = if blocked then Enum.Font.GothamMedium else Enum.Font.GothamBold
				b.TextColor3 = if blocked then Color3.fromRGB(100, 94, 90) else cream
			end
		end
		footer.Visible = page == "Recipes"
		footer.TextColor3 = if recipeMessage ~= "" then berry else cocoa
		footer.Text = if recipeMessage ~= ""
			then recipeMessage
			elseif v.Selected ~= "" then "Next batch: " .. v.Selected
			else ""
		local rows: { string } = {}
		local function row(place: string, item: string)
			table.insert(rows, "   " .. place .. "     " .. (if item == "" then "—" else item))
		end
		if page == "Pantry" then
			for i, item in v.Stock do
				rows[i] = "   " .. item.Name
				local amount = quantities[i]
				if not amount then
					amount = label(menu, 200, 51 + (i - 1) * 40, 138, 38, 16)
					amount.TextXAlignment = Enum.TextXAlignment.Right
					amount.TextColor3 = green
					quantities[i] = amount
				end
				amount.Visible = true
				amount.Text = tostring(item.Quantity) .. (if item.Unit == "" then "" else " " .. item.Unit)
			end
		elseif page == "Kitchen" then
			row("Carrying", v.Held)
			row("Prep", v.Board)
			row(v.Machine, v.Oven .. (if v.Remaining > 0 then "  " .. v.Remaining .. "s" else ""))
			for i, info in v.Rack do
				row("Bench " .. i, info)
			end
			for _, case in v.Cases do
				row(`{case.Name}  {#case.Goods}/{v.Capacity}`, if case.Summary ~= "" then case.Summary else "Empty")
			end
		end
		for i, l in lines do
			l.Visible = rows[i] ~= nil
			l.Text = rows[i] or ""
		end
	end
end
