# Family Roleplay – Roblox Studio Scripts

Geordnete Sammlung für das Family-Roleplay-Projekt.

## Roblox-Studio-Struktur

- `RobloxStudio/ReplicatedStorage/Shared/Config.lua` – zentrale Feature-Schalter
- `RobloxStudio/ServerScriptService/Bootstrap.server.lua` – sicherer Startpunkt für Server-Services
- `ServerScriptService/Services/` – Daten, Geld, Häuser, Familien, Jobs, Fahrzeuge und Gesundheit
- `StarterPlayer/StarterPlayerScripts/` – lokale Bedienoberflächen und Eingaben
- `StarterGui/` – HUD, Handy, Jobmenü, Hausmenü und Karte

## Funktionsumfang

Häuser bauen und Hausrechte · Gamepasses · Avatar-Anpassung mit Roblox-Avatar-/Marketplace-Funktionen · Baby-/Familien-Rollenspiel · Jobs und Karriereaufstieg · Bewerbungen · Familien · Privatserver · Spawnpunkte · platzierbare Items · Autos und Autohaus · Geld und Bank · Rollen und Admin · fiktive Verletzungen, Arzt und Rettungsdienst · Navigation · Website-Anbindung.

## Sicherheitsregeln

- Geld, Besitz, Hausrechte, Käufe und Jobfortschritt ausschließlich serverseitig prüfen.
- Der Client darf niemals selbst Geld, Rang, Eigentümer oder Gamepass-Besitz festlegen.
- Gamepass-Besitz mit Roblox MarketplaceService serverseitig validieren.
- Persistente Daten mit DataStoreService und Fehlerbehandlung speichern.
- Keine Passwörter, API-Schlüssel oder geheimen Tokens committen.
- Waffen und Verletzungen nur als fiktive, Roblox-konforme Spielmechaniken.

## Status

Die statische Website liegt im separaten Repository `dresseldj29-sudo/Wensite-GAme` und ist für GitHub Pages vorgesehen. Die Roblox-Spielsysteme sind noch nicht vollständig implementiert. Die Konfiguration schaltet Module standardmäßig aus, bis die jeweiligen Services und Oberflächen fertiggestellt und getestet sind.
