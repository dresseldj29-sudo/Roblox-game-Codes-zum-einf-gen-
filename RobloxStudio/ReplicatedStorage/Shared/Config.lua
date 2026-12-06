-- Family Roleplay – zentrale Feature-Konfiguration
-- Ort in Roblox Studio: ReplicatedStorage/Shared/Config (ModuleScript)

local Config = {}

Config.GameName = "Family Roleplay"
Config.DataStoreName = "FamilyRoleplay_PlayerData_v1"

Config.Features = {
    Navigation = false,
    Jobs = false,
    JobApplications = false,
    JobCareerProgression = false,
    Houses = false,
    HouseBuilding = false,
    HousePermissions = false,
    Families = false,
    BabyRoleplay = false,
    AvatarCustomization = false,
    MarketplacePasses = false,
    Vehicles = false,
    Dealership = false,
    PlaceableItems = false,
    Money = false,
    Bank = false,
    SpawnSelection = false,
    PrivateServers = false,
    AdminTools = false,
    MedicalRoleplay = false,
    InjuryPersistence = false,
    DoctorRoleplay = false,
    RescueService = false,
    Weapons = false,
    WebsiteServerControls = false,
}

Config.Gamepasses = {
    Premium = 0, -- durch echte Pass-ID ersetzen
    ExtraHouse = 0,
    VehicleSlot = 0,
}

Config.Roles = {
    Owner = 100,
    Admin = 80,
    Moderator = 60,
    Supporter = 40,
    Player = 0,
}

return Config
