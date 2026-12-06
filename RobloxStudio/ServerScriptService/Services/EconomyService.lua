-- EconomyService (ModuleScript) – server-authoritative cash and bank actions.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Profiles = require(ServerScriptService.Services.ProfileService)
local Economy = {}
local remote

local function getRemote()
    local folder = ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name = "FamilyRoleplayRemotes"; folder.Parent = ReplicatedStorage
    remote = folder:FindFirstChild("EconomyAction") or Instance.new("RemoteFunction")
    remote.Name = "EconomyAction"; remote.Parent = folder
end

local function sync(player, data)
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    if cash then cash.Value = data.Cash end
end

function Economy.AddCash(player, amount, reason)
    local data = Profiles.Get(player)
    amount = math.floor(tonumber(amount) or 0)
    if not data or amount <= 0 or amount > 100000 then return false end
    data.Cash = math.max(0, data.Cash + amount); sync(player, data)
    return true
end

function Economy.Init()
    getRemote()
    remote.OnServerInvoke = function(player, action, amount)
        local data = Profiles.WaitFor(player)
        amount = math.floor(tonumber(amount) or 0)
        if not data or amount < 1 or amount > 100000 then return {ok=false, error="Ungültiger Betrag"} end
        if action == "Deposit" and data.Cash >= amount then
            data.Cash -= amount; data.Bank += amount
        elseif action == "Withdraw" and data.Bank >= amount then
            data.Bank -= amount; data.Cash += amount
        else
            return {ok=false, error="Nicht genügend Guthaben oder Aktion ungültig"}
        end
        sync(player, data)
        return {ok=true, cash=data.Cash, bank=data.Bank}
    end
end
return Economy
