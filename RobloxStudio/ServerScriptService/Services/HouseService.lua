-- HouseService (ModuleScript)
-- Requires Workspace/RoleplayHouses with house Models. Each model needs a unique Attribute HouseId.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Profiles = require(ServerScriptService.Services.ProfileService)
local Houses = {}
local remote

local function setupRemote()
    local folder = ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name = "FamilyRoleplayRemotes"; folder.Parent = ReplicatedStorage
    remote = folder:FindFirstChild("HouseAction") or Instance.new("RemoteFunction")
    remote.Name = "HouseAction"; remote.Parent = folder
end

local function findHouse(id)
    local folder = workspace:FindFirstChild("RoleplayHouses")
    if not folder then return nil end
    for _, model in ipairs(folder:GetChildren()) do
        if model:GetAttribute("HouseId") == id then return model end
    end
end

function Houses.Init()
    setupRemote()
    remote.OnServerInvoke = function(player, action, houseId, targetUserId)
        local data = Profiles.WaitFor(player)
        local house = findHouse(tostring(houseId))
        if not data or not house then return {ok=false, error="Haus nicht gefunden"} end
        local ownerId = house:GetAttribute("OwnerUserId") or 0
        if action == "Buy" then
            local price = math.max(0, tonumber(house:GetAttribute("Price")) or 0)
            if ownerId ~= 0 or data.Cash < price or (data.HouseId ~= "") then return {ok=false, error="Haus nicht verfügbar"} end
            data.Cash -= price; data.HouseId = tostring(houseId)
            house:SetAttribute("OwnerUserId", player.UserId)
            return {ok=true, message="Haus gekauft"}
        elseif action == "Release" and ownerId == player.UserId then
            house:SetAttribute("OwnerUserId", 0); data.HouseId = ""
            house:SetAttribute("GuestUserIds", {})
            return {ok=true}
        elseif action == "GrantAccess" and ownerId == player.UserId then
            local target = tonumber(targetUserId)
            local guest = target and Players:GetPlayerByUserId(target)
            if not guest then return {ok=false, error="Spieler muss online sein"} end
            local guests = house:GetAttribute("GuestUserIds") or {}
            for _, id in ipairs(guests) do if id == target then return {ok=true} end end
            table.insert(guests, target); house:SetAttribute("GuestUserIds", guests)
            return {ok=true}
        end
        return {ok=false, error="Keine Berechtigung"}
    end
end
return Houses
