--!strict
local Players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local message = require(replicatedStorage:WaitForChild("BakeryShared"):WaitForChild("Startup"))
local Catalog = require(script.Parent.Catalog)
local Content = require(script.Parent.Content)
local Shop = require(script.Parent.Shop)
local World = require(script.Parent.World)
local testing = Content.Testing and game:GetService("RunService"):IsStudio()
local config = if testing
	then Catalog.Resolve(Content.Playtest)
	else Catalog.Resolve(Content.Standard, if Content.ActiveSeason then Content.Seasonal else nil)
local world = World.Bind(Shop.MachineFor(config), config.Start.Offers)
local shop = Shop.New(config, world.CaseNames)
local remote = Instance.new("RemoteEvent")
remote.Name = "BakeryAction"
remote.Parent = replicatedStorage
local owner: Player? = nil
local started, last = 0, 0
local visiting = false
local function refresh()
	local state = shop.View()
	world.Update(state, owner)
	if owner then
		remote:FireClient(owner, state)
	end
end
local function join(player: Player)
	if owner then
		return
	end
	owner = player
	shop = Shop.New(config, world.CaseNames)
	started = os.clock()
	local function spawnCharacter(character: Model)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if root and player == owner then
			character:PivotTo(CFrame.new(world.Points.Pantry + Vector3.new(0, 1, 2)))
		end
	end
	player.CharacterAdded:Connect(spawnCharacter)
	if player.Character then
		task.spawn(spawnCharacter, player.Character)
	end
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end
Players.PlayerRemoving:Connect(function(player)
	if player == owner then
		owner = nil
	end
end)
remote.OnServerEvent:Connect(function(player: Player, action: unknown, revision: unknown, payload: unknown)
	if
		player ~= owner
		or type(action) ~= "string"
		or #action > 48
		or type(revision) ~= "number"
		or os.clock() - last < (if action == "Prep" and payload ~= nil then 0.05 else 0.15)
	then
		return
	end
	local character = player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not human or human.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end
	last = os.clock()
	local point = world.Points[action]
	local anchor = world.Interactions[action]
	local behind = if anchor then anchor.WorldCFrame:PointToObjectSpace(root.Position).Z < 4 else root.Position.Z < 0
	local nearby = point ~= nil and (point - root.Position).Magnitude <= 5.5 and behind
	local ok, reason = shop.Act(action, revision, nearby, payload)
	if not ok then
		remote:FireClient(player, shop.View(), reason)
	else
		refresh()
	end
end)
print(message("Server"))
while task.wait(0.35) do
	if not owner then
		continue
	end
	shop.Advance(os.clock() - started)
	if not visiting then
		local ticket = shop.Arrive()
		if ticket then
			visiting = true
			local session = shop
			task.spawn(function()
				local ok, err = pcall(world.Visit, function(reached: boolean, speak: (string) -> ())
					session.AtCounter(ticket, reached, speak)
					refresh()
					while owner and session == shop and session.Waiting() do
						task.wait(0.15)
					end
				end)
				if not ok then
					session.AtCounter(ticket, false)
					warn(err)
				end
				visiting = false
			end)
		end
	end
	refresh()
end
