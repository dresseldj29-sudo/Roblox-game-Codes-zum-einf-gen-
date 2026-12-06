-- AdminService (ModuleScript) – server-side allowlist. Add trusted Roblox UserIds below.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ADMIN_USER_IDS = {
    -- [123456789] = true,
}
local Admin = {}
local function isAdmin(player) return ADMIN_USER_IDS[player.UserId] == true end

function Admin.Init()
    local folder=ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name="FamilyRoleplayRemotes"; folder.Parent=ReplicatedStorage
    local r=folder:FindFirstChild("AdminAction") or Instance.new("RemoteFunction")
    r.Name="AdminAction"; r.Parent=folder
    r.OnServerInvoke=function(player,action,targetName)
        if not isAdmin(player) then return {ok=false,error="Keine Berechtigung"} end
        local target=Players:FindFirstChild(tostring(targetName or ""))
        if action=="Kick" and target then target:Kick("Vom Team entfernt."); return {ok=true} end
        return {ok=false,error="Aktion oder Ziel ungültig"}
    end
end
return Admin
