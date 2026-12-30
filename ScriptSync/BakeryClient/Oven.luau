--!strict
local actions = game:GetService("ContextActionService")
local gui = game:GetService("GuiService")
local player = game:GetService("Players").LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local function ease(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function new(hud: ScreenGui, overlay: ScreenGui, away: TextButton)
	local oven = workspace:WaitForChild("SprinkleBakery"):WaitForChild("InstalledEquipment"):WaitForChild("BakeOven")
	local chamber = oven:WaitForChild("Baking chamber")
	local door = chamber:WaitForChild("HingedDoor")
	local lamp = chamber:WaitForChild("Chamber lamp"):WaitForChild("Heat")
	local pilot = chamber:WaitForChild("Controls"):WaitForChild("Pilot")
	local pan = storage:WaitForChild("OvenTray"):Clone()
	assert(
		door:IsA("Model") and pan:IsA("Model") and lamp:IsA("PointLight") and pilot:IsA("BasePart"),
		"Invalid baking chamber"
	)
	local hinge, rack = door:GetPivot(), pan:GetPivot()
	local rolls = {}
	for _, p in pan:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Roll" or p.Name == "Crown") then
			table.insert(
				rolls,
				{ Part = p, Size = p.Size, Color = p.Color, Offset = rack:PointToObjectSpace(p.Position) }
			)
		end
	end
	local camera = assert(workspace.CurrentCamera, "Missing oven camera")
	local trays = workspace:WaitForChild("BakeryLive"):WaitForChild("Trays")
	local saved, fov, touch = camera.CFrame, camera.FieldOfView, gui.TouchControlsEnabled
	local watching, moving, loaded, sweet = false, false, false, false
	local started, progress, target = 0, 0, 0
	local hidden: { [BasePart]: number } = {}
	local function hide(p: BasePart)
		if not hidden[p] then
			hidden[p] = p.LocalTransparencyModifier
		end
		p.LocalTransparencyModifier = 1
	end

	local function close()
		if not overlay.Enabled then
			return
		end
		overlay.Enabled, hud.Enabled = false, true
		watching = false
		actions:UnbindAction("OvenMovement")
		gui.TouchControlsEnabled = touch
		camera.CFrame, camera.FieldOfView = saved, fov
		camera.CameraType = Enum.CameraType.Custom
		for part, original in hidden do
			part.LocalTransparencyModifier = original
		end
		table.clear(hidden)
	end

	local function open(watch: boolean)
		if overlay.Enabled then
			return
		end
		watching = watch
		away.Visible = watch
		saved, fov, touch = camera.CFrame, camera.FieldOfView, gui.TouchControlsEnabled
		camera.CameraType = Enum.CameraType.Scriptable
		hud.Enabled, overlay.Enabled = false, true
		gui.TouchControlsEnabled = false
		actions:BindActionAtPriority(
			"OvenMovement",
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
	end
	local function stepAway()
		if watching then
			close()
		end
	end
	away.Activated:Connect(stepAway)
	player.CharacterRemoving:Connect(close)

	local function update(contents: string, fraction: number)
		target = fraction
		if loaded ~= (contents ~= "") then
			loaded = not loaded
			if loaded then
				sweet = contents:find("Sweet") ~= nil
				progress = 0
				pan.Parent = chamber
			else
				progress = 1
			end
			moving, started = true, os.clock()
			open(false)
		elseif watching and fraction >= 1 then
			close()
		end
	end

	local function bake(at: CFrame)
		local rise = ease((progress - 0.12) / 0.58)
		local brown = ease((progress - 0.15) / 0.85)
		local scale = Vector3.new(0.88 + 0.12 * rise, 0.5 + 0.5 * rise, 0.88 + 0.12 * rise)
		for _, item in rolls do
			local roll = item.Part
			local finish = if sweet and roll.Name == "Crown" then Color3.fromRGB(255, 166, 170) else item.Color
			roll.Size = item.Size * scale
			roll.CFrame = at * CFrame.new(item.Offset.X, 0.11 + (item.Offset.Y - 0.11) * scale.Y, 0)
			roll.Color = Color3.fromRGB(255, 224, 163):Lerp(finish, brown)
		end
	end

	game:GetService("RunService").RenderStepped:Connect(function(dt)
		if not moving and not loaded then
			return
		end
		local changed = loaded and progress < target
		if changed then
			progress = math.min(target, progress + dt * 0.17)
		end
		if overlay.Enabled then
			local size = camera.ViewportSize
			camera.FieldOfView = math.max(37, math.deg(2 * math.atan(0.64 * size.Y / size.X)))
			camera.CFrame = CFrame.lookAt(
				(rack * CFrame.new(0.52, 1.86, 8.2)).Position,
				(rack * CFrame.new(0.29, 0.36, 0)).Position
			)
			local character = player.Character
			if character then
				for _, p in character:GetDescendants() do
					if p:IsA("BasePart") then
						hide(p)
					end
				end
			end
			for _, p in trays:GetChildren() do
				if p:IsA("BasePart") and p:GetAttribute("Carried") then
					hide(p)
				end
			end
		end
		lamp.Brightness = if loaded then 1.2 else 0.28
		pilot.Material = if loaded then Enum.Material.Neon else Enum.Material.Metal
		pilot.Color = if loaded and target >= 1 then Color3.fromRGB(132, 255, 149) else Color3.fromRGB(255, 144, 40)
		if moving then
			local t = (os.clock() - started) / (if loaded then 1.4 else 1.2)
			local angle = ease(t / 0.25) - ease((t - 0.74) / 0.26)
			door:PivotTo(hinge * CFrame.Angles(math.rad(87) * angle, 0, 0))
			local slide = ease((t - 0.25) / 0.49)
			local out = if loaded then 1 - slide else slide
			-- Keep the pan level until its back edge has cleared the open door.
			local at = rack * CFrame.new(0, -1.95 * ease((out - 0.84) / 0.16), 6.6 * out)
			pan:PivotTo(at)
			bake(at)
			if t >= 1 then
				moving = false
				if not loaded then
					pan.Parent = nil
				end
				close()
			end
		elseif changed then
			bake(rack)
		end
	end)
	return {
		Update = update,
		Watch = function()
			open(true)
		end,
		StepAway = stepAway,
		Active = function()
			return overlay.Enabled
		end,
	}
end
return { new = new }
