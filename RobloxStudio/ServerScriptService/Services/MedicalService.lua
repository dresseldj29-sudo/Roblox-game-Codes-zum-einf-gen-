-- MedicalService (ModuleScript) – fictional, age-appropriate injury roleplay.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Profiles = require(ServerScriptService.Services.ProfileService)
local Medical = {}

function Medical.SetInjury(player, severity)
    local data=Profiles.Get(player)
    severity=math.clamp(math.floor(tonumber(severity) or 0),0,3)
    if not data then return false end
    data.Injury={Active=severity>0,Severity=severity,Treated=severity==0}
    player:SetAttribute("Injured",severity>0)
    player:SetAttribute("InjurySeverity",severity)
    return true
end

function Medical.Init()
    local folder=ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name="FamilyRoleplayRemotes"; folder.Parent=ReplicatedStorage
    local r=folder:FindFirstChild("MedicalAction") or Instance.new("RemoteFunction")
    r.Name="MedicalAction"; r.Parent=folder
    r.OnServerInvoke=function(player,action,targetName)
        local data=Profiles.WaitFor(player)
        if not data then return {ok=false} end
        if action=="Status" then return {ok=true,injury=data.Injury} end
        if action=="Treat" then
            local target=game:GetService("Players"):FindFirstChild(tostring(targetName or player.Name))
            if not target then return {ok=false,error="Person nicht gefunden"} end
            local targetData=Profiles.WaitFor(target)
            if not targetData or not targetData.Injury.Active then return {ok=false,error="Keine Behandlung nötig"} end
            -- Only designated medical-role players may treat other users.
            if target ~= player and data.Job ~= "Arzt" and data.Job ~= "Rettungsdienst" then
                return {ok=false,error="Nur medizinisches Personal darf andere behandeln"}
            end
            targetData.Injury={Active=false,Severity=0,Treated=true}
            target:SetAttribute("Injured",false); target:SetAttribute("InjurySeverity",0)
            return {ok=true,message="Behandlung abgeschlossen"}
        end
        return {ok=false,error="Aktion ungültig"}
    end
end
return Medical
