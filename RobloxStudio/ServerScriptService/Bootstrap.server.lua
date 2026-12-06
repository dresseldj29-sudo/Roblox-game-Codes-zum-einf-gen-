-- Family Roleplay – Server Bootstrap
-- Copy to ServerScriptService/Bootstrap.server.lua.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local services = ServerScriptService:WaitForChild("Services")

local function start(name)
    local module = services:FindFirstChild(name)
    if not module then warn("[FamilyRoleplay] Missing service:", name); return end
    local ok, service = pcall(require, module)
    if not ok then warn("[FamilyRoleplay] Require failed:", name, service); return end
    if type(service) ~= "table" or type(service.Init) ~= "function" then
        warn("[FamilyRoleplay] Service has no Init():", name); return
    end
    local started, err = pcall(service.Init)
    if not started then warn("[FamilyRoleplay] Init failed:", name, err)
    else print("[FamilyRoleplay] Started:", name) end
end

-- Profiles must be initialized before any service reads player data.
start("ProfileService")
local featureToModule = {
    Money="EconomyService", Houses="HouseService", Families="FamilyService",
    Jobs="JobService", Vehicles="VehicleService", MedicalRoleplay="MedicalService",
    MarketplacePasses="GamepassService", SpawnSelection="SpawnService",
    AdminTools="AdminService", PlaceableItems="PlaceableItemService",
}
for feature, moduleName in pairs(featureToModule) do
    if Config.Features[feature] == true then start(moduleName) end
end
