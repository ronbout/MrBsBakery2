--!strict
local run = game:GetService("RunService")

local function bind(): ()
	local bakery = workspace:WaitForChild("SprinkleBakery")
	local kitchen = bakery:WaitForChild("Stations"):WaitForChild("Kitchen")
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { bakery:WaitForChild("InstalledEquipment") }
	local function include(item: Instance)
		if item.Name == "Mint icebox" then
			-- Keep the original fixed obstruction even when the clickable door swings out.
			params:AddToFilter(assert(item:FindFirstChild("Cabinet")))
		elseif item.Name == "Pantry" then
			params:AddToFilter(item)
		end
	end
	kitchen.ChildAdded:Connect(include)
	for _, item in kitchen:GetChildren() do
		include(item)
	end

	-- Start on the aisle side of the appliance fronts, even if the avatar
	-- is pressing against a door handle. Span the gaps between shelves.
	local probe = Vector3.new(1.6, 3.2, 2.6)
	local aisle = Vector3.zAxis * 4
	local distance: number? = nil
	run:BindToRenderStep("KitchenZoom", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local camera = workspace.CurrentCamera
		if not camera or camera.CameraType ~= Enum.CameraType.Custom then
			distance = nil
			return
		end
		local focus = camera.Focus.Position
		local offset = camera.CFrame.Position - focus
		local preferred = offset.Magnitude
		if preferred < 0.51 then
			distance = nil
			return
		end

		local path = offset - aisle
		local start = CFrame.new(focus + aisle)
		-- Start easing before a sideways orbit crosses the appliance fronts.
		local lead = path - Vector3.zAxis * math.min(2.5, preferred * 0.2)
		local hit = workspace:Blockcast(start, probe, lead, params)
		if not hit and not distance then
			return
		end
		local limit = if hit and lead.Magnitude > 0.01 then preferred * hit.Distance / lead.Magnitude else preferred
		local current = distance or preferred
		local zoom = current + (limit - current) * (1 - math.exp(-12 * dt))
		-- A fast turn must still stop before the near plane reaches a shelf.
		if zoom > limit and path.Magnitude > 0.01 then
			local stop = workspace:Blockcast(start, Vector3.new(1, 3, 1.8), path, params)
			zoom = math.min(zoom, if stop then preferred * stop.Distance / path.Magnitude else preferred)
		end
		if not hit and preferred - zoom < 0.01 then
			distance = nil
			return
		end
		distance = zoom
		local eye = focus + aisle + path * (zoom / preferred)
		-- Look over the avatar at tight clearances without changing aim.
		local lift = math.clamp((3.8 - (eye - focus).Magnitude) / 2.6, 0, 1) * 1.95
		camera.CFrame = camera.CFrame.Rotation + eye + Vector3.yAxis * lift
	end)
end
return bind
