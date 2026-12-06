-- ProfileService (ModuleScript)
-- Persistent player profiles. Place in ServerScriptService/Services.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local ProfileService = {}
local store = DataStoreService:GetDataStore("FamilyRoleplay_PlayerData_v1")
local profiles = {}
local loading = {}
local loadSucceeded = {}
local DEFAULT = {
    Cash = 500, Bank = 2500, Job = "Unemployed", JobXP = 0,
    HouseId = "", FamilyId = "", Vehicles = {}, Inventory = {},
    Injury = { Active = false, Severity = 0, Treated = true },
    Role = "Player", LastSpawn = "Main",
}

local function clone(value)
    local result = {}
    for k, v in pairs(value) do result[k] = type(v) == "table" and clone(v) or v end
    return result
end

function ProfileService.Get(player)
    return profiles[player.UserId]
end

function ProfileService.WaitFor(player, timeout)
    local started = os.clock()
    while player.Parent and not profiles[player.UserId] and os.clock() - started < (timeout or 15) do
        task.wait(0.1)
    end
    return profiles[player.UserId]
end

function ProfileService.Load(player)
    if loading[player.UserId] then return ProfileService.WaitFor(player, 20) end
    loading[player.UserId] = true
    local key = "Player_" .. player.UserId
    local data
    local ok, err = pcall(function() data = store:GetAsync(key) end)
    if not ok then
        warn("[ProfileService] Load failed for", player.UserId, err)
        loading[player.UserId] = nil
        return nil -- Never overwrite existing data after a failed read.
    end
    loadSucceeded[player.UserId] = true
    if type(data) ~= "table" then data = clone(DEFAULT) end
    for k, v in pairs(DEFAULT) do if data[k] == nil then data[k] = clone(v) end end
    profiles[player.UserId] = data
    loading[player.UserId] = nil
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    local cash = Instance.new("IntValue")
    cash.Name = "Cash"
    cash.Value = math.max(0, math.floor(tonumber(data.Cash) or 0))
    cash.Parent = leaderstats
    cash.Changed:Connect(function(value) data.Cash = math.max(0, math.floor(value)) end)
    return data
end

function ProfileService.Save(player)
    local data = profiles[player.UserId]
    if not data or not loadSucceeded[player.UserId] then return false end
    local snapshot = clone(data)
    local ok, err = pcall(function()
        store:UpdateAsync("Player_" .. player.UserId, function() return snapshot end)
    end)
    if not ok then warn("[ProfileService] Save failed for", player.UserId, err) end
    return ok
end

function ProfileService.Init()
    Players.PlayerAdded:Connect(function(player) ProfileService.Load(player) end)
    Players.PlayerRemoving:Connect(function(player)
        ProfileService.Save(player)
        profiles[player.UserId] = nil
        loadSucceeded[player.UserId] = nil
    end)
    for _, player in ipairs(Players:GetPlayers()) do task.spawn(ProfileService.Load, player) end
    task.spawn(function()
        while true do
            task.wait(90)
            for _, player in ipairs(Players:GetPlayers()) do ProfileService.Save(player) end
        end
    end)
    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do ProfileService.Save(player) end
    end)
end

return ProfileService
