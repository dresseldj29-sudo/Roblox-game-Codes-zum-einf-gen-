-- Family Roleplay – Server Bootstrap
-- Ort in Roblox Studio: ServerScriptService/Bootstrap.server.lua
-- Nur fertig implementierte und geprüfte Services aktivieren.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local servicesFolder = ServerScriptService:FindFirstChild("Services")

if not servicesFolder then
    warn("[FamilyRoleplay] Services-Ordner fehlt; keine Systeme gestartet.")
    return
end

local featureToModule = {
    Houses = "HouseService",
    Families = "FamilyService",
    Jobs = "JobService",
    Money = "EconomyService",
    Vehicles = "VehicleService",
    MedicalRoleplay = "MedicalService",
}

for featureName, moduleName in pairs(featureToModule) do
    if Config.Features[featureName] then
        local moduleScript = servicesFolder:FindFirstChild(moduleName)
        if not moduleScript or not moduleScript:IsA("ModuleScript") then
            warn(("[FamilyRoleplay] %s aktiviert, aber %s fehlt."):format(featureName, moduleName))
            continue
        end

        local ok, service = pcall(require, moduleScript)
        if not ok then
            warn(("[FamilyRoleplay] %s konnte nicht geladen werden: %s"):format(moduleName, tostring(service)))
            continue
        end

        if type(service) == "table" and type(service.Init) == "function" then
            local initialized, err = pcall(service.Init)
            if not initialized then
                warn(("[FamilyRoleplay] %s Init fehlgeschlagen: %s"):format(moduleName, tostring(err)))
            else
                print(("[FamilyRoleplay] %s gestartet."):format(moduleName))
            end
        else
            warn(("[FamilyRoleplay] %s benötigt eine Init()-Funktion."):format(moduleName))
        end
    end
end
