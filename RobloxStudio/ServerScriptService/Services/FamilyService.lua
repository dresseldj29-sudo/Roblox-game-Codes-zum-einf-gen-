-- FamilyService (ModuleScript) – simple family creation and invitations.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Profiles = require(ServerScriptService.Services.ProfileService)
local Families = {}
local familyStore = {}

local function remote()
    local folder = ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name = "FamilyRoleplayRemotes"; folder.Parent = ReplicatedStorage
    local r = folder:FindFirstChild("FamilyAction") or Instance.new("RemoteFunction")
    r.Name = "FamilyAction"; r.Parent = folder
    return r
end

function Families.Init()
    local r = remote()
    r.OnServerInvoke = function(player, action, familyName, targetName)
        local data = Profiles.WaitFor(player)
        if not data then return {ok=false} end
        if action == "Create" then
            if data.FamilyId ~= "" then return {ok=false, error="Du bist bereits in einer Familie"} end
            local name = tostring(familyName or ""):sub(1,24)
            if #name < 3 then return {ok=false, error="Name zu kurz"} end
            local id = tostring(player.UserId) .. "_" .. tostring(os.time())
            familyStore[id] = {Name=name, Owner=player.UserId, Members={[player.UserId]=true}}
            data.FamilyId = id
            return {ok=true, familyId=id, name=name}
        elseif action == "Invite" then
            local family = familyStore[data.FamilyId]
            local target = Players:FindFirstChild(tostring(targetName or ""))
            if not family or family.Owner ~= player.UserId or not target then return {ok=false, error="Einladung nicht möglich"} end
            local targetData = Profiles.WaitFor(target)
            if not targetData or targetData.FamilyId ~= "" then return {ok=false, error="Spieler ist bereits in einer Familie"} end
            target:SetAttribute("FamilyInvite", data.FamilyId)
            return {ok=true, message="Einladung vorbereitet"}
        elseif action == "Accept" then
            local id = player:GetAttribute("FamilyInvite")
            local family = id and familyStore[id]
            if not family or data.FamilyId ~= "" then return {ok=false, error="Keine gültige Einladung"} end
            family.Members[player.UserId] = true; data.FamilyId = id
            player:SetAttribute("FamilyInvite", nil)
            return {ok=true, name=family.Name}
        elseif action == "Leave" then
            local family = familyStore[data.FamilyId]
            if family then family.Members[player.UserId] = nil end
            data.FamilyId = ""
            return {ok=true}
        end
        return {ok=false, error="Unbekannte Aktion"}
    end
end
return Families
