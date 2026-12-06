-- JobService (ModuleScript) – job applications, assignment and XP progression.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Profiles = require(ServerScriptService.Services.ProfileService)
local Jobs = {}
local JOBS = {
    ["Kassierer"]={MinLevel=0, Pay=80}, ["Mechaniker"]={MinLevel=2, Pay=120},
    ["Arzt"]={MinLevel=4, Pay=160}, ["Rettungsdienst"]={MinLevel=3, Pay=140},
}
local function getLevel(xp) return math.floor(math.sqrt(math.max(0,xp)/100)) end

function Jobs.Init()
    local folder = ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name="FamilyRoleplayRemotes"; folder.Parent=ReplicatedStorage
    local r=folder:FindFirstChild("JobAction") or Instance.new("RemoteFunction")
    r.Name="JobAction"; r.Parent=folder
    r.OnServerInvoke=function(player, action, jobName)
        local data=Profiles.WaitFor(player)
        if not data then return {ok=false} end
        if action=="List" then return {ok=true, jobs=JOBS, xp=data.JobXP, level=getLevel(data.JobXP), current=data.Job} end
        if action=="Apply" then
            local job=JOBS[tostring(jobName)]
            if not job then return {ok=false,error="Job existiert nicht"} end
            if getLevel(data.JobXP)<job.MinLevel then return {ok=false,error="Noch nicht freigeschaltet"} end
            data.Job=tostring(jobName)
            return {ok=true,job=data.Job}
        end
        if action=="CompleteShift" then
            local job=JOBS[data.Job]
            if not job then return {ok=false,error="Kein aktiver Job"} end
            -- Shift completion must be called by a validated in-world job terminal in production.
            data.JobXP += 25
            data.Cash += job.Pay
            local stats=player:FindFirstChild("leaderstats")
            local cash=stats and stats:FindFirstChild("Cash")
            if cash then cash.Value=data.Cash end
            return {ok=true,paid=job.Pay,xp=data.JobXP,level=getLevel(data.JobXP)}
        end
        return {ok=false,error="Aktion ungültig"}
    end
end
return Jobs
