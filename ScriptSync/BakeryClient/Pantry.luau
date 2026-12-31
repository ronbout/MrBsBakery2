--!strict
local actions = game:GetService("ContextActionService")
local gui = game:GetService("GuiService")
local player = game:GetService("Players").LocalPlayer
local run = game:GetService("RunService")
local storage = game:GetService("ReplicatedStorage")
local tween = game:GetService("TweenService")
local input = game:GetService("UserInputService")

export type Ingredient = { Item: { Id: string, Name: string, Storage: string? }, Grams: number }

local function new(hud: ScreenGui, menu: Frame, gather: () -> ())
	local kitchen = workspace:WaitForChild("SprinkleBakery"):WaitForChild("Stations"):WaitForChild("Kitchen")
	local active = false
	local setDoor: ((number) -> ())? = nil
	local inspecting = false
	local function bindFridge(fridge: Instance)
		if fridge.Name ~= "Mint icebox" then
			return
		end
		local door = fridge:FindFirstChild("Fresh food door")
		local lamp = fridge:FindFirstChild("Dairy light", true)
		local light = lamp and lamp:FindFirstChildWhichIsA("SurfaceLight")
		if not door or not door:IsA("Model") or not lamp or not lamp:IsA("BasePart") or not light then
			return
		end
		local hinge = door:GetPivot()
		local center = hinge * Vector3.new(-2.8, -2.5, 0)
		local progress = 0
		local function swing(t: number)
			progress = t
			door:PivotTo(hinge * CFrame.Angles(0, math.rad(91) * t, 0))
			light.Enabled = t > 0.06
			lamp.Material = if light.Enabled then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
		setDoor = swing
		local click = Instance.new("ClickDetector")
		click.Parent = door
		click.MouseClick:Connect(function()
			inspecting = not inspecting
		end)
		local clickable = false
		local motion = run.Heartbeat:Connect(function(dt)
			local character = player.Character
			local nearby = character ~= nil and (character:GetPivot().Position - center).Magnitude < 7
			-- Gate the pointer hit itself. Hover and activation use the same door geometry.
			local eligible = nearby and hud.Enabled and not menu.Visible and not active
			if eligible ~= clickable then
				clickable = eligible
				for _, part in door:GetDescendants() do
					if part:IsA("BasePart") then
						part.CanQuery = eligible
					end
				end
			end
			if active or (not inspecting and progress == 0) then
				return
			end
			if not nearby or not hud.Enabled then
				inspecting = false
			end
			local nextAngle = math.clamp(progress + (if inspecting then dt else -dt) / 0.52, 0, 1)
			if nextAngle ~= progress then
				swing(nextAngle)
			end
		end)
		fridge.AncestryChanged:Connect(function()
			if fridge.Parent ~= kitchen then
				motion:Disconnect()
				click:Destroy()
				setDoor = nil
				inspecting = false
			end
		end)
	end
	kitchen.ChildAdded:Connect(bindFridge)
	for _, item in kitchen:GetChildren() do
		bindFridge(item)
	end
	local carried: Model? = nil
	local function clear()
		if carried then
			carried:Destroy()
			carried = nil
		end
	end
	local function open(recipe: { Ingredient }, quantities: { [string]: number })
		local camera = workspace.CurrentCamera
		local shelf = kitchen:FindFirstChild("Pantry")
		local fridge = kitchen:FindFirstChild("Mint icebox")
		local plank = shelf and shelf:FindFirstChild("Maple shelf 2")
		local template = storage:FindFirstChild("GatheringBasket")
		local character = player.Character
		if
			active
			or not camera
			or not character
			or not shelf
			or not plank
			or not plank:IsA("BasePart")
			or not template
			or not template:IsA("Model")
		then
			return
		end
		local dry: { number } = {}
		local cold: { number } = {}
		local bags: { Model } = {}
		for i, ingredient in recipe do
			local refrigerated = ingredient.Item.Storage == "Refrigerator"
			local station = if refrigerated then fridge else shelf
			local stock = station and station:FindFirstChild("Ingredients")
			local bag = stock and stock:FindFirstChild(ingredient.Item.Name)
			if not bag or not bag:IsA("Model") then
				return
			end
			bags[i] = bag
			table.insert(if refrigerated then cold else dry, i)
		end
		local swing = setDoor
		inspecting = false
		if swing then
			swing(0)
		end
		active = true
		local saved, fov, touch = camera.CFrame, camera.FieldOfView, gui.TouchControlsEnabled
		local replacements: { [number]: Model } = {}
		for i, bag in bags do
			local ingredient = recipe[i]
			if quantities[ingredient.Item.Id] > ingredient.Grams then
				local refrigerated = ingredient.Item.Storage == "Refrigerator"
				local station = if refrigerated then fridge else shelf
				local rack = if refrigerated and fridge then fridge:FindFirstChild("Chilled shelf") else plank
				if rack and rack:IsA("BasePart") then
					local nextItem = bag:Clone()
					nextItem.Name = bag.Name .. " behind"
					nextItem:PivotTo(bag:GetPivot() + rack.CFrame.LookVector * (if refrigerated then 0.98 else 1.22))
					nextItem.Parent = station
					replacements[i] = nextItem
				end
			end
		end
		local base = plank.CFrame
		local basket = template:Clone()
		local seat = base * CFrame.new(0, -0.98, 2.74)
		basket:PivotTo(seat)
		local board = assert(basket:FindFirstChild("Pullout board"))
		if #dry > 0 then
			basket.Parent = workspace
		end
		local layer = Instance.new("ScreenGui")
		layer.Name = "Gathering"
		layer.DisplayOrder = 6
		layer.ResetOnSpawn = false
		layer.Parent = hud.Parent
		local back = Instance.new("TextButton")
		back.Name = "Back"
		back.Text = "Back"
		back.Font = Enum.Font.GothamBold
		back.TextSize = 16
		back.BackgroundColor3 = Color3.fromRGB(150, 42, 61)
		back.TextColor3 = Color3.fromRGB(255, 247, 225)
		back.Size = UDim2.fromOffset(80, 44)
		back.Position = UDim2.new(1, -92, 0, 6)
		back.Parent = layer
		Instance.new("UICorner", back).CornerRadius = UDim.new(0, 14)

		local restore: { () -> () } = {}
		local closing = false
		local function animate(duration: number, frame: (number) -> ())
			local start = os.clock()
			repeat
				run.RenderStepped:Wait()
				if closing then
					return
				end
				local t = math.min(1, (os.clock() - start) / duration)
				frame(t * t * (3 - 2 * t))
			until t >= 1
		end
		local function close()
			if closing then
				return
			end
			closing = true
			for _, nextItem in replacements do
				nextItem:Destroy()
			end
			for _, undo in restore do
				undo()
			end
			layer:Destroy()
			if carried ~= basket then
				basket:Destroy()
			end
			actions:UnbindAction("GatherMovement")
			gui.TouchControlsEnabled = touch
			camera.CFrame, camera.FieldOfView = saved, fov
			camera.CameraType = Enum.CameraType.Custom
			hud.Enabled = true
			active = false
		end

		local leave = player.CharacterRemoving:Connect(close)
		local removed = shelf.AncestryChanged:Connect(close)
		table.insert(restore, function()
			leave:Disconnect()
			removed:Disconnect()
		end)
		back.Activated:Connect(close)
		actions:BindActionAtPriority(
			"GatherMovement",
			function(_, state, key)
				if
					state == Enum.UserInputState.Begin
					and (key.KeyCode == Enum.KeyCode.ButtonB or key.KeyCode == Enum.KeyCode.Backspace)
				then
					close()
				end
				return Enum.ContextActionResult.Sink
			end,
			false,
			3000,
			Enum.KeyCode.W,
			Enum.KeyCode.A,
			Enum.KeyCode.S,
			Enum.KeyCode.D,
			Enum.KeyCode.Space,
			Enum.KeyCode.Thumbstick1,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.Backspace
		)
		gui.TouchControlsEnabled = false
		hud.Enabled = false
		camera.CameraType = Enum.CameraType.Scriptable
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") or part:IsA("Decal") then
				local old = part.LocalTransparencyModifier
				part.LocalTransparencyModifier = 1
				table.insert(restore, function()
					part.LocalTransparencyModifier = old
				end)
			end
		end
		local function selectFrom(station: Instance, indices: { number })
			local remaining = #indices
			for order, i in indices do
				local bag = bags[i]
				local origin, scale = bag:GetPivot(), bag:GetScale()
				local plate = station:FindFirstChild(bag.Name .. " plaque", true)
				local label = plate and plate:FindFirstChildWhichIsA("TextLabel", true)
				local highlight = Instance.new("Highlight")
				highlight.FillColor = Color3.fromRGB(255, 212, 107)
				highlight.FillTransparency = 0.94
				highlight.OutlineColor = Color3.fromRGB(255, 220, 89)
				highlight.OutlineTransparency = 0
				highlight.DepthMode = Enum.HighlightDepthMode.Occluded
				highlight.Parent = bag
				local button = Instance.new("TextButton")
				button.Name = bag.Name
				button.Text = ""
				button.BackgroundTransparency = 1
				button.AnchorPoint = Vector2.new(0.5, 0.5)
				button.Parent = layer
				local pulse = TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
				tween
					:Create(highlight, pulse, { FillTransparency = 0.68, OutlineColor = Color3.fromRGB(255, 255, 218) })
					:Play()
				local ring = Instance.new("Frame")
				ring.AnchorPoint = Vector2.new(0.5, 0.5)
				ring.Position = UDim2.fromScale(0.5, 0.67)
				ring.BackgroundTransparency = 1
				ring.Size = UDim2.fromOffset(18, 18)
				ring.Parent = button
				Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
				local stroke = Instance.new("UIStroke")
				stroke.Parent = ring
				stroke.Color = Color3.fromRGB(255, 244, 169)
				stroke.Thickness = 3
				tween:Create(ring, pulse, { Size = UDim2.fromOffset(34, 34) }):Play()
				tween:Create(stroke, pulse, { Transparency = 0.63 }):Play()
				local function layout()
					local center = camera:WorldToScreenPoint(origin.Position + Vector3.yAxis * 0.76)
					local foot = camera:WorldToScreenPoint(origin.Position - Vector3.yAxis * 0.41)
					local height = math.max(60, 2 * (foot.Y - center.Y))
					button.Size = UDim2.fromOffset(math.max(52, height * 0.71), height)
					button.Position = UDim2.fromOffset(center.X, center.Y)
				end
				layout()
				local resize = camera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
				if label then
					label.Text = `{bag.Name}  {recipe[i].Grams} g`
				end
				table.insert(restore, function()
					resize:Disconnect()
					highlight:Destroy()
					if label then
						label.Text = bag.Name
					end
				end)
				if order == 1 and input.GamepadEnabled then
					gui.SelectedObject = button
				end
				button.Activated:Connect(function()
					if closing or not button.Visible then
						return
					end
					button.Visible = false
					highlight:Destroy()
					local full = #bags > 2
					local slot = if full then (if i % 2 == 1 then -0.5 else 0.5) else i - (#bags + 1) * 0.5
					local target = seat
						* CFrame.new(slot * 0.94, 0.11, if not full then 0 elseif i <= 2 then -0.24 else 0.24)
						* CFrame.Angles(0, math.pi - slot * 0.25, -slot * 0.22)
					local picked = bag:Clone()
					picked.Parent = basket
					for _, mesh in bag:GetDescendants() do
						if mesh:IsA("BasePart") then
							mesh.LocalTransparencyModifier = 1
							table.insert(restore, function()
								mesh.LocalTransparencyModifier = 0
							end)
						end
					end
					local nextItem = replacements[i]
					local rear = nextItem and nextItem:GetPivot()
					animate(0.72, function(s)
						local arc = math.sin(math.pi * s)
						picked:ScaleTo(scale * (1 - (if full then 0.49 else 0.46) * s))
						picked:PivotTo(
							origin:Lerp(target, s) * CFrame.Angles(-0.23 * arc, 0, 0.14 * arc)
								+ Vector3.yAxis * (0.63 * arc)
						)
						if nextItem and rear and s > 0.62 then
							local slide = (s - 0.62) / 0.38
							nextItem:PivotTo(rear:Lerp(origin, slide * slide * (3 - 2 * slide)))
						end
					end)
					if closing then
						return
					end
					if label then
						label.Text = "✓  " .. bag.Name
					end
					remaining -= 1
				end)
			end
			while not closing and remaining > 0 do
				run.RenderStepped:Wait()
			end
		end
		if #dry > 0 then
			local look =
				CFrame.lookAt((base * CFrame.new(0, 1.82, 7.04)).Position, (base * CFrame.new(0, 0.02, 1.64)).Position)
			animate(0.37, function(t)
				camera.CFrame = saved:Lerp(look, t)
				camera.FieldOfView = fov + (45 - fov) * t
			end)
			if closing then
				return
			end
			selectFrom(shelf, dry)
			if closing then
				return
			end
		end
		if #cold > 0 then
			local chilled = fridge and fridge:FindFirstChild("Chilled shelf")
			if not fridge or not chilled or not chilled:IsA("BasePart") or not swing then
				close()
				return
			end
			local lost = fridge.AncestryChanged:Connect(close)
			table.insert(restore, function()
				lost:Disconnect()
				if fridge.Parent then
					swing(0)
				end
			end)
			local at = chilled.CFrame
			local startView = camera.CFrame
			local startFov = camera.FieldOfView
			local view = CFrame.lookAt(
				(at * CFrame.new(-1.12, 2.26, 8.96)).Position,
				(at * CFrame.new(0.33, 0.02, 2.15)).Position
			)
			local from = seat
			seat = at * CFrame.new(-0.21, -1.12, 4.21)
			board:Destroy()
			if #dry == 0 then
				from = seat * CFrame.new(0, -2, 1)
			end
			basket.Parent = workspace
			animate(1.52, function(t)
				camera.CFrame = startView:Lerp(view, t) + Vector3.zAxis * (1.12 * math.sin(math.pi * t))
				camera.FieldOfView = startFov + (45 - startFov) * t
				local opening = math.clamp((t - 0.33) / 0.57, 0, 1)
				swing(opening * opening * (3 - 2 * opening))
				local u = t * t
				basket:PivotTo(from:Lerp(seat, u) + Vector3.new(0, 0.57, 1.04) * math.sin(math.pi * u))
			end)
			if closing then
				return
			end
			selectFrom(fridge, cold)
			if closing then
				return
			end
			task.wait(0.52)
			animate(0.68, function(t)
				basket:PivotTo(seat * CFrame.new(0, -2.6 * math.min(1, t * 2), t))
				swing(1 - math.max(0, (t - 0.22) / 0.78))
			end)
		else
			task.wait(0.52)
			if not closing then
				board:Destroy()
			end
		end
		if closing then
			return
		end
		clear()
		basket.Parent = nil
		carried = basket
		close()
		gather()
	end
	return {
		Open = open,
		Clear = clear,
		Carry = function(root: CFrame?)
			local basket = carried
			if not basket then
				return
			end
			if root then
				basket:PivotTo(root * CFrame.new(0, -0.69, -1.54) * CFrame.Angles(0, math.pi, 0))
				basket.Parent = workspace
			else
				basket.Parent = nil
			end
		end,
		Active = function(): boolean
			return active
		end,
	}
end
return { new = new }
