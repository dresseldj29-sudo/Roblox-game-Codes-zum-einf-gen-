# Family Roleplay – Discord-System

## Status / Architektur
Der Bot liegt in `DiscordBot/` und verwendet discord.js v14 sowie eine persistente JSON-Datei. Roblox-Abfragen nutzen ausschließlich öffentliche Roblox-Web-APIs. Es werden keine Roblox-Cookies oder Passwörter benötigt.

## Installation
1. Node.js 22 installieren.
2. In `DiscordBot/` `npm install` ausführen.
3. `.env.example` nach `.env` kopieren und Werte eintragen.
4. Im Discord Developer Portal einen Bot erstellen, Server Members Intent aktivieren und Bot mit den Rechten Manage Roles, Manage Channels, View Channels, Send Messages, Embed Links, Read Message History, Add Reactions, Moderate Members, Kick Members und Ban Members einladen.
5. Bot-Rolle in der Serverrollenliste oberhalb der Rollen platzieren, die der Bot verwalten soll.
6. `npm start` starten. Slash-Commands werden für den in GUILD_ID angegebenen Server registriert.
7. In Discord `/setup-server` als Serveradministrator ausführen. Es werden nur fehlende Rollen und Kanäle erstellt; vorhandene werden nicht umbenannt oder mit neuen Berechtigungen überschrieben.

## Umgebungsvariablen
- DISCORD_TOKEN: Bot-Token aus dem Developer Portal
- CLIENT_ID: Application ID
- GUILD_ID: Discord Server-ID
- OWNER_USER_IDS: optionale Liste eigener User-IDs (derzeit nicht für Rechteprüfung verwendet)
- LOG_CHANNEL_ID: optionale ID des Bot-Logkanals
- WELCOME_CHANNEL_ID: optionale ID des Willkommenskanals
- VERIFIED_ROLE_NAME: Name der Verifizierungsrolle
- ROBLOX_UNIVERSE_ID: Universe-ID des veröffentlichten Roblox-Erlebnisses
- ROBLOX_GROUP_ID: optionale Roblox-Gruppen-ID
- DATA_DIR: persistenter Speicherordner; Railway Volume z. B. /data
- PORT: HTTP-Port für Healthcheck
- PUBLIC_BASE_URL: öffentliche Website-/API-Adresse

## Roblox-Spiel mit Discord verbinden\n1. Das Roblox-Erlebnis muss bereits erstellt und veröffentlicht sein.\n2. Kopiere die Universe-ID aus dem Roblox Creator Dashboard (nicht die Place-ID).\n3. Führe im Discord-Server als Administrator `/game erstellen` aus, trage die Universe-ID ein und wähle optional den Kanal.\n4. Der Bot erstellt dort eine Statuskarte und aktualisiert Name, öffentliche Spielerzahl, Besuche und Favoriten ungefähr jede Minute. Mit `/game status` kannst du den aktuellen Status abrufen. Die Verbindung wird dauerhaft im DATA_DIR gespeichert.\n5. Das ist eine Live-Statusanzeige, kein automatisches Veröffentlichen von Roblox-Studio-Code. Zum Veröffentlichen von Spieländerungen ist zusätzlich eine abgesicherte Roblox-Open-Cloud-Pipeline mit Creator-Berechtigung nötig.\n\n## Railway
Repository verbinden, Root Directory auf `DiscordBot` setzen, Start Command `npm start`. Ein Railway Volume unter `/data` mounten und `DATA_DIR=/data` setzen. Im GitHub-Repository Secret `RAILWAY_DEPLOY_HOOK` mit dem Railway Deploy Hook hinterlegen. CI testet vor dem Deploy. Railway behält das vorherige Deployment für manuelles Rollback; automatische Rollback-Policy muss im Railway-Projekt aktiviert und mit Healthcheck geprüft werden.

## Sicherheitsgrenzen
- Niemals .env, Bot-Token, Roblox-Cookie oder API-Schlüssel committen.
- Roblox-Spielstatus benötigt die Universe-ID. Private Spielerdaten werden nicht ausgelesen.
- Discord-OAuth/Roblox-Konto-Verknüpfung benötigt zusätzlich OAuth-Callback, HTTPS-Domain und Datenbank; noch nicht aktiv.
- Auto-Veröffentlichung von Roblox-Spielupdates braucht einen vertrauenswürdigen Release-Webhook/Publisher. Ein gewöhnlicher Roblox-Studio-Push löst nicht automatisch einen GitHub-Workflow aus.
- Ein Discord-Bot kann keinen Server in einem Benutzerkonto eigenständig neu erstellen. /setup-server richtet einen bereits erstellten Server ein.
