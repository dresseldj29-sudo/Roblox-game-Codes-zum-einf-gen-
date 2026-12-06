-- VehicleService (ModuleScript) – owned vehicle list and dealership purchase.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Profiles = require(ServerScriptService.Services.ProfileService)
local Vehicles = {}
local CATALOG = {Compact={Price=2500}, Sedan={Price=6500}, SUV={Price=11000}}

function Vehicles.Init()
    local folder=ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name="FamilyRoleplayRemotes"; folder.Parent=ReplicatedStorage
    local r=folder:FindFirstChild("VehicleAction") or Instance.new("RemoteFunction")
    r.Name="VehicleAction"; r.Parent=folder
    r.OnServerInvoke=function(player, action, modelName)
        local data=Profiles.WaitFor(player)
        if not data then return {ok=false} end
        if action=="Catalog" then return {ok=true,catalog=CATALOG,owned=data.Vehicles} end
        if action=="Buy" then
            local item=CATALOG[tostring(modelName)]
            if not item then return {ok=false,error="Fahrzeug unbekannt"} end
            for _, name in ipairs(data.Vehicles) do if name==modelName then return {ok=false,error="Bereits gekauft"} end end
            if data.Bank < item.Price then return {ok=false,error="Nicht genug Bankguthaben"} end
            data.Bank -= item.Price; table.insert(data.Vehicles,modelName)
            return {ok=true,owned=data.Vehicles,bank=data.Bank}
        end
        return {ok=false,error="Aktion ungültig"}
    end
end
return Vehicles
