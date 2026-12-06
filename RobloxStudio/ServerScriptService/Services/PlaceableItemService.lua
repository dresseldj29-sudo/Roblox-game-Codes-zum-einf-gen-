-- PlaceableItemService (ModuleScript) – server-side furniture placement.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Profiles = require(ServerScriptService.Services.ProfileService)
local Placeables = {}
local CATALOG = {Chair={Price=100,Size=Vector3.new(4,4,4)}, Table={Price=250,Size=Vector3.new(6,4,6)}, Lamp={Price=75,Size=Vector3.new(3,5,3)}}

function Placeables.Init()
    local folder=ReplicatedStorage:FindFirstChild("FamilyRoleplayRemotes") or Instance.new("Folder")
    folder.Name="FamilyRoleplayRemotes"; folder.Parent=ReplicatedStorage
    local r=folder:FindFirstChild("PlaceItem") or Instance.new("RemoteFunction")
    r.Name="PlaceItem"; r.Parent=folder
    r.OnServerInvoke=function(player,itemName,position)
        local data=Profiles.WaitFor(player)
        local item=CATALOG[tostring(itemName)]
        if not data or not item or typeof(position)~="Vector3" or data.Cash<item.Price then return {ok=false,error="Item oder Position ungültig"} end
        local houses=workspace:FindFirstChild("RoleplayHouses")
        local house
        if houses then for _,m in ipairs(houses:GetChildren()) do if m:GetAttribute("OwnerUserId")==player.UserId then house=m break end end end
        if not house then return {ok=false,error="Du brauchst ein eigenes Haus"} end
        local base=house.PrimaryPart
        if not base or (position-base.Position).Magnitude>100 then return {ok=false,error="Position liegt außerhalb deines Grundstücks"} end
        local part=Instance.new("Part")
        part.Name=itemName; part.Size=item.Size; part.Anchored=true; part.Position=position
        part:SetAttribute("PlacedBy",player.UserId); part.Parent=house
        data.Cash-=item.Price
        local stats=player:FindFirstChild("leaderstats"); local cash=stats and stats:FindFirstChild("Cash")
        if cash then cash.Value=data.Cash end
        return {ok=true}
    end
end
return Placeables
