# Real Life – Roblox Roleplay

Dieses Repository enthält eine integrierte Basis aus 14 eigenständigen Luau-Scripts: 10 Server-Scripts und 4 Client-Scripts. Es werden keine ModuleScripts benötigt.

## Installation in Roblox Studio

1. Lege 01_Setup.server.lua bis 10_CityInteractions.server.lua als normale Script-Objekte in ServerScriptService.
2. Lege 11_HUD.client.lua bis 14_Admin.client.lua als LocalScript-Objekte in StarterPlayer > StarterPlayerScripts.
3. Aktiviere in den Spieleinstellungen unter Security den API-Zugriff für Studio-Tests, damit DataStore-Aufrufe funktionieren.
4. Veröffentliche das Spiel und teste zuerst in einem privaten Testserver.
5. Lege Fahrzeugmodelle optional in ServerStorage > Fahrzeuge. Die Modellnamen müssen zum Fahrzeugkatalog passen (Kleinwagen, SUV, Sportwagen, Limousine).

## Enthaltene Systeme

| Nr. | Script | Aufgabe |
|---|---|---|
| 01 | Setup | Remotes, Ordner und Integrationsschnittstellen |
| 02 | PlayerData | Profil, Leaderstats, 10-Sekunden-Autosave |
| 03 | Economy | Bargeld, Bank, Einzahlen, Abheben, Überweisen |
| 04 | InventoryNeeds | Verbrauchsitems und Bedürfnisse |
| 05 | Jobs | Berufsauswahl und Gehaltszahlungen |
| 06 | Housing | Immobilienkauf und -verkauf |
| 07 | Vehicles | Fahrzeugkauf, Ausparken und Entfernen |
| 08 | WeatherCity | Wetterzustände und Tageszeit |
| 09 | Admin | servergeprüfte Owner-Aktionen, Items/Fahrzeuge vergeben, Teleport, Moderation, Wetter und Audit-Ausgabe |
| 10 | CityInteractions | einfache ProximityPrompt-Interaktionen |
| 11 | HUD | Geld- und Bedürfnisanzeige |
| 12 | Smartphone | Bank-, Job- und Immobilien-Kurzmenü |
| 13 | Vehicle UI | Fahrzeugmenü |
| 14 | Admin UI | Admin-Dashboard und Flugsteuerung |

## Admin-Owner

Der Admin-Owner ist auf den exakten Roblox-Benutzernamen `ballerbasti2311` eingestellt. Roblox löst diesen Namen zur Laufzeit in eine UserId auf. Wenn die Auflösung fehlschlägt, werden keine Owner-Rechte vergeben. Prüfe beim ersten Test im Server-Output die ausgegebene UserId und bestätige, dass sie zu deinem Account gehört.

## Entwicklungsstand und offene Großfunktionen

Die nächste Entwicklungsstufe ist in `ROADMAP.md` festgehalten. Insbesondere sind vollständige Missionen, sichtbare Wettereffekte, Immobilien-Zugriffsrechte, kaufbare Shop-Waren, mobile Fahrphysik, Admin-Spielerbeobachtung, persistente Admin-Protokolle/Diagnosen und eine vollständige Großstadtkarte noch nicht vollständig umgesetzt.

## Wichtige Hinweise

- DataStore-Speicherung muss in einem veröffentlichten Erlebnis mit aktivierten API-Services getestet werden.
- Die Scripts erzeugen keine vollständige Großstadtkarte und ersetzen keine vorhandenen Gebäude-, Straßen- oder Fahrzeugmodelle. Immobilien und Fahrzeuge benötigen passende Inhalte in der Spielwelt.
- Dies ist eine funktionsorientierte Grundversion. Vor einem öffentlichen Release müssen alle Systeme im Roblox-Client und auf einem Server gemeinsam getestet werden; insbesondere Fahrzeugmodelle, mobile Bedienung, Berechtigungen und Datenspeicherung.
- Letzte Codepflege: Banktransaktionen mit Betrags-/Spamprüfung und direkter Kontosynchronisierung; Fahrzeugkäufe mit Besitzprüfung; Autosave gegen parallele Speicheraufrufe abgesichert; Admin-Aktionen serverseitig validiert und protokolliert; Flugsteuerung auch für ausgewählte Zielspieler aktiviert; Stadt-Interaktionen so geändert, dass neue Teile keinen vollständigen Workspace-Rescan auslösen.
- Durch die GitHub-Commits wurde keine Luau-Laufzeitprüfung in Roblox Studio ausgeführt. Die Änderungen müssen in einem veröffentlichten privaten Testserver geprüft werden.
