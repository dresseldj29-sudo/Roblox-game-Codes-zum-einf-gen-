-- SpawnService (ModuleScript) – validates named spawn locations.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Profiles = require(ServerScriptService.Services.ProfileService)
local SpawnService = {}

function SpawnService.Init()
    local folder=ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name="FamilyRoleplayRemotes"; folder.Parent=ReplicatedStorage
    local r=folder:FindFirstChild("SpawnAction") or Instance.new("RemoteFunction")
    r.Name="SpawnAction"; r.Parent=folder
    r.OnServerInvoke=function(player,spawnName)
        local data=Profiles.WaitFor(player)
        local spawns=workspace:FindFirstChild("RoleplaySpawns")
        local point=spawns and spawns:FindFirstChild(tostring(spawnName))
        if not data or not point or not point:IsA("BasePart") then return {ok=false,error="Spawnpunkt nicht verfügbar"} end
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not root then return {ok=false,error="Charakter nicht bereit"} end
        root.CFrame=point.CFrame+Vector3.new(0,3,0)
        data.LastSpawn=tostring(spawnName)
        return {ok=true}
    end
end
return SpawnService
