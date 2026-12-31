--!strict
local players = game:GetService("Players")
local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local tween = game:GetService("TweenService")
local actions = game:GetService("ContextActionService")
local gui = game:GetService("GuiService")
local player = players.LocalPlayer

export type Work = {
	Product: string,
	Stage: string,
	Ingredients: { { Item: { Name: string, Id: string }, Grams: number } },
	Poured: { [string]: boolean },
	Turns: number,
	Pieces: { number },
}

local mint = Color3.fromRGB(28, 139, 128)
local ivory = Color3.fromRGB(255, 246, 219)
local dough = Color3.fromRGB(255, 224, 166)
local cocoa = Color3.fromRGB(75, 39, 32)
local berry = Color3.fromRGB(169, 53, 73)
local wood = Color3.fromRGB(171, 86, 36)
local metal = Color3.fromRGB(65, 81, 93)
local vec = Vector3.new
local cf = CFrame.new

local function group(parent: Instance, name: string): Model
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

local function part(parent: Model, name: string, at: CFrame, size: Vector3, color: Color3, shape: string?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = color
	if shape == "disc" then
		p.Shape = Enum.PartType.Cylinder
		p.Size = vec(size.Y, size.X, size.Z)
		p.CFrame = at * CFrame.Angles(0, 0, math.pi / 2)
	else
		p.Size = size
		p.CFrame = at
		if shape == "round" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		end
	end
	p.Parent = parent
	return p
end

local function new(hud: ScreenGui, send: (unknown) -> ())
	local kitchen = workspace:WaitForChild("SprinkleBakery"):WaitForChild("Stations"):WaitForChild("Kitchen")
	local surface = CFrame.identity
	local scene = Instance.new("Model")
	scene.Name = "Preparation"
	local camera = assert(workspace.CurrentCamera, "Missing preparation camera")
	local overlay = Instance.new("ScreenGui")
	overlay.Name = "Preparation"
	overlay.DisplayOrder = 5
	overlay.ResetOnSpawn = false
	overlay.Enabled = false
	overlay.Parent = hud.Parent
	local function tag(text: string, width: number, height: number, color: Color3)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(width, height)
		b.AnchorPoint = Vector2.new(0.5, 0)
		b.BackgroundColor3 = color
		b.TextColor3 = ivory
		b.Font = Enum.Font.GothamBold
		b.TextSize = 15
		b.TextWrapped = true
		b.AutoButtonColor = false
		b.Selectable = false
		b.Text = text
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = b
		b.Parent = overlay
		return b
	end
	local back = tag("Back", 76, 44, berry)
	back.Name = "Back"
	back.Position = UDim2.fromOffset(46, 6)
	back.Modal = true
	local hint = tag("", 290, 44, cocoa)
	hint.Name = "Hint"
	hint.Interactable = false
	local labels: { TextButton } = {}
	local work: Work? = nil
	local oldFrame, oldFov = camera.CFrame, camera.FieldOfView
	local pointer: InputObject? = nil
	local target: Vector2? = nil
	local selected = 0
	local turning = false
	local direction = 0
	local touchControls = gui.TouchControlsEnabled
	local pendingDrop: Vector2? = nil
	local spin = 0
	local busy = false
	local cups: { [string]: Model } = {}
	local buns: { [number]: Model } = {}
	local spoon: Model? = nil
	local contents: Part? = nil
	local bowl = surface * cf(0.54, 0, 0)
	local function cupAt(i: number, n: number): CFrame
		if n > 2 then
			local side = if i <= 2 then -1 else 1
			return surface * cf(0.24 + side * 1.62, 0, if i % 2 == 1 then -0.52 else 0.52)
		end
		return surface * cf(-1.06, 0, (i - (n + 1) / 2) * 1.04)
	end
	local function spot(i: number, n: number, onTray: boolean): CFrame
		return surface * cf(if onTray then 1.02 else -0.88, if onTray then 0.29 else 0.18, (i - (n + 1) / 2) * 0.69)
	end
	local function project(at: CFrame): Vector2
		local p = camera:WorldToScreenPoint(at.Position)
		return Vector2.new(p.X, p.Y)
	end
	local function layout()
		local size = camera.ViewportSize
		local aspect = size.X / math.max(size.Y, 1)
		local h = math.max(3.86, 4.75 / aspect)
		local focus = surface * cf(0, 0, if size.Y < 480 then -0.44 else -0.13)
		local dist = h / (2 * math.tan(math.rad(camera.FieldOfView / 2)))
		camera.CFrame = CFrame.lookAt(focus.Position, focus.Position + surface.LookVector)
			* CFrame.Angles(math.rad(-71), 0, 0)
			* cf(0, 0, dist)
		camera.Focus = focus
		hint.Size = UDim2.fromOffset(math.min(320, overlay.AbsoluteSize.X - 100), 44)
		hint.Position = UDim2.new(0.5, if overlay.AbsoluteSize.X < 490 then 42 else 0, 0, 6)
	end
	local function vessel(m: Model, at: CFrame, d: number, color: Color3)
		part(m, "Ceramic", at * cf(0, d * 0.12, 0), vec(d, d * 0.25, d), color, "round")
		part(m, "Lip", at * cf(0, d * 0.23, 0), vec(d, 0.075, d), color, "disc")
		part(m, "Rim", at * cf(0, d * 0.25, 0), vec(d * 0.96, 0.07, d * 0.96), ivory, "disc")
		part(m, "Inside", at * cf(0, d * 0.26, 0), vec(d * 0.87, 0.06, d * 0.87), color:Lerp(ivory, 0.55), "disc")
	end
	local function render()
		scene:ClearAllChildren()
		for _, l in labels do
			l:Destroy()
		end
		table.clear(labels)
		table.clear(cups)
		table.clear(buns)
		spoon = nil
		contents = nil
		local w = work
		if not scene.Parent or not w or (not overlay.Enabled and w.Stage == "Ingredients") then
			return
		end
		if w.Stage ~= "Dough" then
			local m = group(scene, "Mixing bowl")
			vessel(m, bowl, 1.93, mint)
			for i, ingredient in w.Ingredients do
				local id = ingredient.Item.Id
				local at = cupAt(i, #w.Ingredients)
				local color = if id == "item.sugar"
					then berry
					elseif id == "item.eggs" then Color3.fromRGB(159, 86, 28)
					elseif id == "item.milk" then Color3.fromRGB(42, 102, 161)
					else mint
				if not w.Poured[id] then
					local cup = group(scene, ingredient.Item.Name)
					cups[id] = cup
					vessel(cup, at, 0.78, color)
					part(cup, "Measure", at * cf(0, 0.25, 0), vec(0.65, 0.19, 0.65), ivory, "round")
					part(
						cup,
						"Handle",
						at * cf(if i > 2 then 0.46 else -0.46, 0.17, 0),
						vec(0.36, 0.1, 0.15),
						color,
						"round"
					)
					local l = tag(`{ingredient.Item.Name} · {ingredient.Grams} g`, 108, 26, color)
					l.TextSize = 13
					l.Interactable = false
					labels[i] = l
				elseif w.Stage == "Adding" then
					part(m, ingredient.Item.Name, bowl * cf(0, 0.55, 0), vec(1.2, 0.22, 1.2), ivory, "round")
				end
			end
			if w.Stage == "Mixing" then
				local t = w.Turns / 3
				contents = part(
					m,
					"Mixture",
					bowl * cf(0, 0.56, 0),
					vec(1.6 - 0.35 * t, 0.19 + 0.4 * t, 1.6 - 0.35 * t),
					ivory:Lerp(dough, t),
					"round"
				)
				local utensil = group(scene, "Wooden spoon")
				part(utensil, "Scoop", bowl * cf(0, 0.72, 0), vec(0.36, 0.14, 0.49), wood, "round")
				part(
					utensil,
					"Handle",
					bowl * cf(0, 0.86, -0.58) * CFrame.Angles(0.24, 0, 0),
					vec(0.105, 0.1, 1.06),
					wood,
					"round"
				)
				utensil.WorldPivot = bowl * cf(0, 0.72, 0)
				spoon = utensil
			end
			hint.Text = if w.Stage == "Mixing"
				then "Stir in circles or hold the spoon"
				else "Tap each cup to pour into the bowl"
			return
		end
		local tray = group(scene, "Baking tray")
		local dust = group(scene, "Floured board")
		for j = 1, 42 do
			local x, z = math.sin(j * 15.4) * 0.78, math.cos(j * 4.1) * 1.02
			local d = 0.024 + (j % 6) * 0.013
			part(dust, "Flour", surface * cf(-0.9 + x, 0.007, z), vec(d, 0.013, d * 0.8), ivory, "round")
		end
		local center = surface * cf(1.02, 0, 0)
		part(tray, "Sheet", center * cf(0, 0.045, 0), vec(1.45, 0.09, 2.28), metal)
		part(tray, "Parchment", center * cf(0, 0.096, 0), vec(1.31, 0.025, 2.14), ivory)
		for i, slot in w.Pieces do
			local dest = spot(i, #w.Pieces, true)
			if not table.find(w.Pieces, i) then
				part(
					tray,
					"Guide",
					dest * cf(0, -0.177, 0),
					vec(0.58, 0.012, 0.58),
					Color3.fromRGB(222, 195, 152),
					"disc"
				)
			end
			local m = group(if slot > 0 then tray else scene, w.Product .. " " .. i)
			buns[i] = m
			local at = spot(if slot > 0 then slot else i, #w.Pieces, slot > 0)
			if slot == 0 then
				for j = -1, 1 do
					part(m, "Dough", at * cf(j * 0.18, -0.04, j * 0.04), vec(0.46, 0.29, 0.47), dough, "round")
				end
			else
				local roll = part(m, "Bun", at, vec(0.61, 0.39, 0.61), dough, "round")
				if slot < 0 then
					roll.Size = vec(0.73, 0.21, 0.7)
					tween
						:Create(roll, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Size = vec(0.61, 0.39, 0.61) })
						:Play()
				end
				if w.Product == "Sweet bun" then
					for j = 1, 13 do
						local radius = 0.055 * math.sqrt(j)
						part(
							m,
							"Sugar",
							at
								* cf(radius * math.cos(j * 2.4), 0.2 - radius * radius, radius * math.sin(j * 2.4))
								* CFrame.Angles(0, j, 0),
							vec(0.03, 0.027, 0.038),
							ivory
						)
					end
				end
			end
			m.WorldPivot = at
		end
		hint.Text = if selected > 0
			then "Place the bun on a tray spot"
			else "Tap to round the dough, then drag or tap a tray spot"
	end
	local function close()
		if not overlay.Enabled then
			return
		end
		overlay.Enabled = false
		hud.Enabled = true
		gui.TouchControlsEnabled = touchControls
		actions:UnbindAction("PrepMovement")
		camera.CameraType = Enum.CameraType.Custom
		camera.FieldOfView = oldFov
		camera.CFrame = oldFrame
		pointer = nil
		target = nil
		turning = false
		selected = 0
		pendingDrop = nil
		spin = 0
		busy = false
		render()
	end
	back.Activated:Connect(close)
	local function open()
		if not scene.Parent or not work or overlay.Enabled then
			return
		end
		oldFrame, oldFov = camera.CFrame, camera.FieldOfView
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = 38
		hud.Enabled = false
		touchControls = gui.TouchControlsEnabled
		gui.TouchControlsEnabled = false
		overlay.Enabled = true
		actions:BindActionAtPriority(
			"PrepMovement",
			function()
				return Enum.ContextActionResult.Sink
			end,
			false,
			3000,
			Enum.KeyCode.W,
			Enum.KeyCode.A,
			Enum.KeyCode.S,
			Enum.KeyCode.D,
			Enum.KeyCode.Space,
			Enum.KeyCode.Thumbstick1
		)
		layout()
		render()
	end
	local function pour(cup: Model, id: string)
		busy = true
		local start = cup:GetPivot()
		local to = bowl * cf(-0.5, 1.12, 0) * CFrame.Angles(0, 0, -1.25)
		local t = 0
		while t < 0.82 and cup.Parent and overlay.Enabled do
			t += run.RenderStepped:Wait()
			if not cup.Parent then
				return
			end
			cup:PivotTo(start:Lerp(to, math.sin(math.min(t / 0.38, 1) * math.pi / 2)))
			if t > 0.29 and t < 0.65 then
				local grain = part(
					cup,
					"Pour",
					bowl * cf(-0.23 + math.random() * 0.2, 1.01, math.random() * 0.24 - 0.12),
					vec(0.1, 0.14, 0.11),
					ivory,
					"round"
				)
				tween
					:Create(grain, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						Position = (bowl * cf(math.random() * 0.54 - 0.27, 0.57, math.random() * 0.5 - 0.25)).Position,
					})
					:Play()
			end
		end
		if overlay.Enabled and cup.Parent then
			send(id)
		end
	end
	local function nearest(p: Vector2, w: Work, tray: boolean): number
		local best = 0
		local distance = math.max(31, (project(surface) - project(surface * cf(0.65, 0, 0))).Magnitude)
		for i, slot in w.Pieces do
			if (tray and not table.find(w.Pieces, i)) or (not tray and slot <= 0) then
				local d = (project(spot(i, #w.Pieces, tray)) - p).Magnitude
				if d < distance then
					best, distance = i, d
				end
			end
		end
		return best
	end
	local function place(w: Work, p: Vector2)
		local slot = nearest(p, w, true)
		if selected == 0 or slot == 0 then
			return
		end
		if w.Pieces[selected] == 0 then
			pendingDrop = p
			return
		end
		busy = true
		local i = selected
		selected = 0
		local m = buns[i]
		local start = m:GetPivot()
		local finish = spot(slot, #w.Pieces, true)
		local t = 0
		while t < 1 do
			t = math.min(1, t + run.RenderStepped:Wait() * 4)
			if not m.Parent then
				return
			end
			m:PivotTo(start:Lerp(finish, t) + vec(0, 0.2 * math.sin(t * math.pi), 0))
		end
		send({ Piece = i, Slot = slot })
	end
	local function point(key: InputObject): Vector2
		return Vector2.new(key.Position.X, key.Position.Y)
	end
	input.InputBegan:Connect(function(key)
		local w = work
		if not overlay.Enabled or not w then
			return
		end
		if key.KeyCode == Enum.KeyCode.Backspace or key.KeyCode == Enum.KeyCode.ButtonB then
			close()
			return
		end
		if
			pointer
			or busy
			or (key.UserInputType ~= Enum.UserInputType.Touch and key.UserInputType ~= Enum.UserInputType.MouseButton1)
		then
			return
		end
		local p = point(key)
		if p.Y < 52 and p.X < 90 then
			return
		end
		if w.Stage == "Mixing" then
			if
				(p - project(bowl * cf(0, 0.6, 0))).Magnitude
				< (project(bowl * cf(1.55, 0, 0)) - project(bowl)).Magnitude
			then
				pointer = key
				turning = true
				target = p
			end
		elseif w.Stage == "Dough" then
			local i = nearest(p, w, false)
			if i == 0 then
				place(w, p)
				return
			end
			pointer = key
			selected = i
			target = p
			if w.Pieces[i] == 0 then
				busy = true
				send({ Piece = i })
			end
		else
			for i, ingredient in w.Ingredients do
				local cup = cups[ingredient.Item.Id]
				local at = cupAt(i, #w.Ingredients)
				if
					cup
					and (p - project(at * cf(0, 0.2, 0))).Magnitude
						< math.max(36, (project(at * cf(0.56, 0, 0)) - project(at)).Magnitude)
				then
					pour(cup, ingredient.Item.Id)
					return
				end
			end
		end
	end)
	input.InputChanged:Connect(function(key)
		if pointer and (key == pointer or key.UserInputType == Enum.UserInputType.MouseMovement) then
			target = point(key)
		end
	end)
	input.InputEnded:Connect(function(key)
		if key ~= pointer then
			return
		end
		pointer = nil
		turning = false
		target = nil
		local w = work
		if w and selected > 0 then
			place(w, point(key))
		end
	end)
	run.RenderStepped:Connect(function(dt)
		local w = work
		if not overlay.Enabled or not w then
			return
		end
		layout()
		for i, l in labels do
			local p = project(cupAt(i, #w.Ingredients) * cf(0, 0.1, 0.34))
			l.Position = UDim2.fromOffset(p.X, p.Y)
		end
		if spoon and contents then
			if turning and not busy then
				local center = project(bowl * cf(0, 0.6, 0))
				local delta = if target then target - center else Vector2.zero
				target = nil
				local change = 0
				if delta.Magnitude > 16 then
					local angle = math.atan2(delta.Y, delta.X)
					change = math.atan2(math.sin(angle - direction), math.cos(angle - direction))
				end
				local travel = if math.abs(change) > 0.04 then math.clamp(change, -dt * 14, dt * 14) else dt * 6
				direction += travel
				spin = math.min(1, spin + math.abs(travel) / (math.pi * 2))
				if spin == 1 then
					busy = true
					send("Stir")
				end
			end
			local angle = direction
			local progress = (w.Turns + spin) / 3
			local size = 1.6 - 0.42 * progress
			-- Pull the mound around the bowl as the spoon gathers the flour.
			contents.CFrame = bowl * CFrame.Angles(0, -angle, 0) * cf(0.13 * progress, 0.56, 0)
			contents.Size = vec(size, 0.19 + 0.42 * progress, size * (1 - 0.17 * progress))
			contents.Color = ivory:Lerp(dough, progress)
			spoon:PivotTo(
				bowl
					* cf(0, 0.72 + 0.17 * progress, 0)
					* CFrame.Angles(0, -angle, 0)
					* cf(0.39, 0, 0)
					* CFrame.Angles(0, -0.53, 0)
			)
		elseif w.Stage == "Dough" and selected > 0 and buns[selected] then
			local at = spot(selected, #w.Pieces, false) * cf(0, 0.16, 0)
			if target then
				local ray = camera:ScreenPointToRay(target.X, target.Y)
				at = cf(ray.Origin + ray.Direction * ((at.Y - ray.Origin.Y) / ray.Direction.Y))
			end
			buns[selected]:PivotTo(at)
		end
	end)
	player.CharacterRemoving:Connect(close)
	-- The board can stream in after startup or return while a batch is on it.
	local function attach(board: Instance?)
		if board and board.Name == "PrepBoard" and board:IsA("BasePart") then
			surface = board.CFrame * cf(0, board.Size.Y / 2, 0)
			bowl = surface * cf(0.54, 0, 0)
			scene.Parent = board
			render()
		end
	end
	kitchen.ChildAdded:Connect(attach)
	kitchen.ChildRemoved:Connect(function(child)
		if scene.Parent == child then
			scene.Parent = nil
			close()
		end
	end)
	attach(kitchen:FindFirstChild("PrepBoard"))
	local function update(nextWork: Work?)
		work = nextWork
		busy = false
		spin = 0
		if not work and overlay.Enabled then
			close()
		else
			render()
			if nextWork and pendingDrop and selected > 0 and nextWork.Pieces[selected] == -1 then
				local p = pendingDrop
				pendingDrop = nil
				task.spawn(place, nextWork, p)
			end
		end
	end
	return {
		Ready = function(): boolean
			return scene.Parent ~= nil
		end,
		Open = open,
		Update = update,
		Active = function(): boolean
			return overlay.Enabled
		end,
	}
end
return { new = new }
