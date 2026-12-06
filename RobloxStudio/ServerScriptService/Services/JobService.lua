-- JobService (ModuleScript) – job selection, XP and guarded shift rewards.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Profiles = require(ServerScriptService.Services.ProfileService)
local Jobs = {}
local JOBS = {
    ["Kassierer"]={MinLevel=0, Pay=80}, ["Mechaniker"]={MinLevel=2, Pay=120},
    ["Arzt"]={MinLevel=4, Pay=160}, ["Rettungsdienst"]={MinLevel=3, Pay=140},
}
local lastShift = {}
local function getLevel(xp) return math.floor(math.sqrt(math.max(0,xp)/100)) end
local function nearJobTerminal(player)
    local folder=workspace:FindFirstChild("JobTerminals")
    local character=player.Character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    if not folder or not root then return false end
    for _,terminal in ipairs(folder:GetChildren()) do
        if terminal:IsA("BasePart") and (terminal.Position-root.Position).Magnitude<=12 then return true end
    end
    return false
end

function Jobs.Init()
    local folder=ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name="FamilyRoleplayRemotes"; folder.Parent=ReplicatedStorage
    local r=folder:FindFirstChild("JobAction") or Instance.new("RemoteFunction")
    r.Name="JobAction"; r.Parent=folder
    r.OnServerInvoke=function(player, action, jobName)
        local data=Profiles.WaitFor(player)
        if not data then return {ok=false,error="Profil wird geladen"} end
        if action=="List" then return {ok=true,jobs=JOBS,xp=data.JobXP,level=getLevel(data.JobXP),current=data.Job} end
        if action=="Apply" then
            local job=JOBS[tostring(jobName)]
            if not job then return {ok=false,error="Job existiert nicht"} end
            if getLevel(data.JobXP)<job.MinLevel then return {ok=false,error="Noch nicht freigeschaltet"} end
            data.Job=tostring(jobName)
            return {ok=true,job=data.Job}
        end
        if action=="CompleteShift" then
            local now=os.clock()
            if lastShift[player.UserId] and now-lastShift[player.UserId]<300 then
                return {ok=false,error="Bitte warte vor der nächsten Schichtbelohnung"}
            end
            if not nearJobTerminal(player) then return {ok=false,error="Du musst an einem Job-Terminal stehen"} end
            local job=JOBS[data.Job]
            if not job then return {ok=false,error="Kein aktiver Job"} end
            lastShift[player.UserId]=now
            data.JobXP+=25; data.Cash+=job.Pay
            local stats=player:FindFirstChild("leaderstats"); local cash=stats and stats:FindFirstChild("Cash")
            if cash then cash.Value=data.Cash end
            return {ok=true,paid=job.Pay,xp=data.JobXP,level=getLevel(data.JobXP)}
        end
        return {ok=false,error="Aktion ungültig"}
    end
end
return Jobs
