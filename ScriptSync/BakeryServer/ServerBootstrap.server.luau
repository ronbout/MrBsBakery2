--!strict

local replicatedStorage = game:GetService("ReplicatedStorage")
local message = require(replicatedStorage:WaitForChild("BakeryShared"):WaitForChild("Startup"))

local Catalog = require(script.Parent.Catalog)
local Content = require(script.Parent.Content)
local configuration = Catalog.Resolve(Content.Standard, if Content.ActiveSeason then Content.Seasonal else nil)
local start = configuration.Start

print(message("Server"))
print(`[Bakery] Opening recipe {start.Opening.Id} with {start.Equipment.Id}`)
