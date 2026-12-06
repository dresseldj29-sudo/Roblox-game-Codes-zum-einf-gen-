-- GamepassService (ModuleScript) – server-side entitlement checks.
local MarketplaceService = game:GetService("MarketplaceService")
local ServerScriptService = game:GetService("ServerScriptService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local Gamepasses = {}

function Gamepasses.PlayerOwns(player, passName)
    local passId = Config.Gamepasses[passName]
    if type(passId) ~= "number" or passId <= 0 then return false end
    local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, passId)
    if not ok then warn("[GamepassService] Ownership check failed:", owns); return false end
    return owns
end

function Gamepasses.Init()
    MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
        if purchased then
            print(("[GamepassService] %s purchased pass %d"):format(player.Name, passId))
        end
    end)
end
return Gamepasses
