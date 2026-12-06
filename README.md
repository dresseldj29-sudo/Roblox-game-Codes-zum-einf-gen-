# Family Roleplay – Roblox Studio Codebase

## Enthaltene Module

- `ProfileService.lua` – Laden/Speichern von Spielerprofilen und Cash-Leaderstat
- `EconomyService.lua` – Bank einzahlen/abheben und serverseitiges Guthaben
- `HouseService.lua` – Haus kaufen, freigeben und Gastzugang
- `FamilyService.lua` – Familie erstellen, einladen, beitreten und verlassen
- `JobService.lua` – Jobliste, Bewerbung/Jobwahl, XP und Schichtlohn
- `VehicleService.lua` – Autohaus-Katalog und Fahrzeugkauf
- `MedicalService.lua` – fiktiver Verletzungsstatus und Behandlung
- `GamepassService.lua` – Roblox MarketplaceService Besitzprüfung
- `SpawnService.lua` – Spawnpunkt-Wechsel
- `AdminService.lua` – Admin-Aktionen über UserId-Allowlist
- `PlaceableItemService.lua` – einfache Möbelplatzierung im eigenen Grundstück
- `Bootstrap.server.lua` – initialisiert Profil- und aktivierte Module
- `RoleplayClient.client.lua` – einfaches Starter-HUD für erste Remote-Aktionen

## Einbau in Roblox Studio

1. Erstelle in `ReplicatedStorage` einen Ordner `Shared` und darin ein ModuleScript `Config`. Kopiere `RobloxStudio/ReplicatedStorage/Shared/Config.lua` hinein.
2. Erstelle in `ServerScriptService` einen Ordner `Services`. Kopiere alle Module aus `RobloxStudio/ServerScriptService/Services/` als ModuleScripts hinein.
3. Kopiere `Bootstrap.server.lua` als Script direkt in `ServerScriptService`.
4. Kopiere `RoleplayClient.client.lua` als LocalScript nach `StarterPlayer/StarterPlayerScripts`.
5. Lege in Workspace einen Ordner `RoleplayHouses` an. Jedes Haus ist ein Model mit Attributen `HouseId` (Text) und `Price` (Number); setze ein PrimaryPart. Lege für Spawnpunkte einen Ordner `RoleplaySpawns` mit BaseParts an.
6. Aktiviere in Config nur Module, deren Weltobjekte eingerichtet und getestet sind.
7. Für DataStore-Tests: veröffentliche das Erlebnis und aktiviere unter Game Settings > Security den Studio-API-Zugriff. Teste zuerst in einer separaten Testversion.

## Vor dem Livebetrieb zwingend konfigurieren

- Ersetze die Gamepass-IDs in Config durch echte IDs aus dem Roblox Creator Dashboard.
- Trage vertrauenswürdige Roblox UserIds in AdminService ein.
- Baue Job-Terminals, Hausgrundstücke, Händler und medizinische Stationen in die Karte ein.
- Richte Team-/Jobberechtigungen und serverseitige Interaktionsprüfungen ein.
- Teste DataStore-Ausfälle, Respawns, Mehrspielerzugriffe und Exploit-Versuche.

## Wichtige Einschränkungen / ehrlicher Status

Dies ist ein modularer Startstand, kein fertig veröffentlichtes Spiel. Hausbesitz, Familienmitgliedschaften und platzierte Möbel sind in dieser ersten Fassung noch nicht vollständig serverübergreifend persistent. Job-Schichtbelohnungen benötigen vor Veröffentlichung eine Terminal-/Zeit-/Cooldown-Prüfung. Das Avatar-Marketplace-Menü, die Baby-Rollenspiel-Interaktionen, Navigation, Privatserver- und Website-Serversteuerung sind noch nicht als vollständige Systeme umgesetzt. Die Config lässt alle Funktionen standardmäßig aus.

Die Website kann statisch über GitHub Pages laufen. Sie kann Roblox-Server nicht ohne abgesicherte Backend-Schnittstelle herunterfahren oder verwalten. Roblox-konforme Regeln gelten für alle Items und Rollenspielmechaniken.
