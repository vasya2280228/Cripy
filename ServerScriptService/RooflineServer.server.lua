-- ServerScriptService/RooflineServer.server.lua
-- Tag collectible BaseParts with "RoofCoin" using CollectionService.
-- The server owns the currency award; clients cannot choose amounts.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CONFIG = {
    CoinTag = "RoofCoin",
    CollectRadius = 14,
    CollectInterval = 0.35,
    CoinsPerPickup = 1,
}

local toggleEvent = ReplicatedStorage:FindFirstChild("RooflineToggleAutoCollect")
if not toggleEvent then
    toggleEvent = Instance.new("RemoteEvent")
    toggleEvent.Name = "RooflineToggleAutoCollect"
    toggleEvent.Parent = ReplicatedStorage
end

local enabled = {}

local function setupPlayer(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        leaderstats = Instance.new("Folder")
        leaderstats.Name = "leaderstats"
        leaderstats.Parent = player
    end

    local coins = leaderstats:FindFirstChild("RoofCoins")
    if not coins then
        coins = Instance.new("IntValue")
        coins.Name = "RoofCoins"
        coins.Value = 0
        coins.Parent = leaderstats
    end

    enabled[player] = false
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
    enabled[player] = nil
end)

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

toggleEvent.OnServerEvent:Connect(function(player, state)
    if typeof(state) ~= "boolean" then return end
    enabled[player] = state
end)

task.spawn(function()
    while true do
        task.wait(CONFIG.CollectInterval)

        for player, isEnabled in pairs(enabled) do
            if isEnabled then
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                local stats = player:FindFirstChild("leaderstats")
                local coins = stats and stats:FindFirstChild("RoofCoins")

                if root and coins then
                    for _, item in ipairs(CollectionService:GetTagged(CONFIG.CoinTag)) do
                        if item:IsA("BasePart") and item:IsDescendantOf(workspace) then
                            if (item.Position - root.Position).Magnitude <= CONFIG.CollectRadius then
                                -- Remove before awarding so two players cannot collect it twice.
                                item:Destroy()
                                coins.Value += CONFIG.CoinsPerPickup
                            end
                        end
                    end
                end
            end
        end
    end
end)
