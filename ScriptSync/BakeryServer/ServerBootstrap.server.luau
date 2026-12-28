--!strict

local replicatedStorage = game:GetService("ReplicatedStorage")
local message = require(replicatedStorage:WaitForChild("BakeryShared"):WaitForChild("Startup"))

print(message("Server"))
