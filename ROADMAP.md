# REAL LIFE – Entwicklungs-Roadmap

Diese Liste beschreibt die nächsten großen Entwicklungsarbeiten. Die Einträge sind **offen** und dürfen erst nach Implementierung und Roblox-Tests als abgeschlossen markiert werden.

## 1. Vollständiges Missionssystem
- Missionen je Beruf mit Startpunkt, Zielpunkt und eindeutiger Missions-ID.
- Start/Abbruch über Smartphone oder passende Welt-Interaktion.
- GPS-Wegpunkte, Kartenmarkierungen und Distanzanzeige.
- Serverseitiger Fortschritt mit Aufgaben-Schritten, Abgabe/Abschluss und Belohnung.
- Fahrzeug-/Werkzeugbereitstellung, wenn die Mission es benötigt.
- Schutz vor doppelten Belohnungen, Exploits und gleichzeitig unzulässigen Missionen.
- Speicherung von Statistiken und abgeschlossenen Aufträgen.

## 2. Sichtbares dynamisches Wettersystem
- Sichtbarer Regen mit Partikeln, Bodeneffekt und passendem Sound.
- Schnee mit sichtbarem Schneefall und liegenbleibender Schneedecke.
- Schnee taut bei Wetterwechsel langsam und nachvollziehbar.
- Gewitter mit Blitzlicht, Donnerverzögerung und Regen.
- Nebel, Wolken, Wind und Übergänge ohne harte Sprünge.
- Wetterzustand serverseitig synchronisieren und Performance auf Mobilgeräten beachten.

## 3. Immobilien und Zugriffsrechte
- Jede Immobilie erhält eine eindeutige Property-ID und einen Besitzer.
- Türen und Garagen prüfen serverseitig Besitz oder erteilte Zugriffsrechte.
- Besitzer können Schlüssel/Zugriff an ausgewählte Spieler vergeben und entziehen.
- Fremde Spieler und Admins erhalten nicht automatisch Zutritt.
- Kauf, Verkauf, Schlüssel und Rechte dauerhaft speichern.
- Türen und Garagen mit echter Animation/Bewegung statt nur Transparenz-Umschaltung.

## 4. Vollständige Shops
- Basis-Shop mit Burger, Wasser, Energy Drink, Medikit und Salatschüssel ist im Smartphone verfügbar; Kauf wird serverseitig geprüft und vom Bankkonto abgezogen.
- Shop- und ATM-ProximityPrompts können das passende Smartphone-Menü öffnen.
- Noch offen: Standortabhängige Warenkataloge mit Preisen und Bestand.
- Kaufmenü mit Menge, Gesamtpreis und Bestätigung.
- Serverseitige Preis-, Geld-, Mengen- und Inventarprüfung.
- Artikel werden korrekt ins persistente Inventar übertragen.
- Verschiedene Ladenarten (Supermarkt, Kleidung, Tankstelle, Autohaus, Möbel).
- Kassen-/Shop-Interaktionen, Kaufbelege und verständliche Fehlermeldungen.

## 5. Fahrzeuge und mobile Fahrphysik
- Tatsächliche Fahrzeugsteuerung und Fahrphysik statt bloßem Spawnen.
- Mobile Gas-, Brems-, Lenk- und Rückwärtssteuerung.
- Sitz-/Fahrzeugbesitzprüfung und sichere Ein-/Ausstiegslogik.
- Geschwindigkeit, Drehmoment, Bremsen, Federung und Traktion je Fahrzeugtyp.
- Licht, Blinker, Hupe und optional Tank-/Schadenssystem.
- Netzwerkbesitz, Respawn und Entfernen ohne verwaiste Fahrzeuge testen.

## 6. Admin: Spieler beobachten
- Lokale Kamera-Beobachtung eines ausgewählten Spielers ist im Admin-Center vorhanden.
- Noch offen: Spielerliste mit Name, UserId und Status.
- Spieler auswählen und Kamera auf dessen Charakter umschalten.
- Beobachtung sicher beenden und zur eigenen Kamera zurückkehren.
- Respawn/Verlassen des beobachteten Spielers abfangen.
- Nur serverseitig autorisierten Admins zugänglich machen.

## 7. Dauerhafte Admin-Protokolle und Diagnosen
- Admin-Aktionen werden mit Actor, Ziel, Aktion, Details und Zeitstempel im DataStore gespeichert (bis zu 150 aktuelle Einträge).
- Eine Basis-Diagnose zählt Spieler, geladene Profile, Workspace-Objekte, Parts, Models und Remotes.
- Noch offen: Admin-Dashboard mit Filter/Suche und lesbarer Ereignisliste; umfassendere Systemprüfungen.
- Persistente Speicherung mit begrenzter Aufbewahrung und Fehlerbehandlung.
- Admin-Dashboard mit Filter/Suche und lesbarer Ereignisliste.
- Diagnoseübersicht für Remotes, DataStore, Geld, Inventar, Jobs, Immobilien, Fahrzeuge und Wetter.
- Fehlerzustände und Warnungen sichtbar machen; keine sensiblen Daten protokollieren.
- Schreibzugriffe begrenzen und DataStore-Limits berücksichtigen.

## 8. Vollständige Großstadtkarte
- Stadtplanung mit Hauptstraßen, Nebenstraßen, Kurven, Kreuzungen und Autobahn.
- Gehwege, Bordsteine, Ampeln, Schilder, Beleuchtung und Straßenmarkierungen.
- Wohngebiete mit Apartments, Einfamilienhäusern und Villen.
- Innenstadt, Geschäfte, Arbeitsplätze, Rathaus, Polizei, Krankenhaus und Feuerwehr.
- Parks, Plätze, Grünflächen, Bäume, Haltestellen und Schienen/ÖPNV.
- Begehbare und funktionale Gebäude mit Türen, Fenstern und Garagen.
- Spawnpunkte, GPS-Ziele und Interaktionspunkte mit allen Spielsystemen verbinden.
- Performancebudget für iPhone/Low-End-Geräte, Streaming und modulare Bauabschnitte beachten.

## Empfohlene Reihenfolge
1. Daten-/Remote-Schnittstellen und Berechtigungen stabilisieren.
2. Missionen und Jobs vollständig verbinden.
3. Shops und Inventar/Economy verbinden.
4. Immobilien-Zugriffe und Tür-/Garagenlogik absichern.
5. Wettereffekte implementieren.
6. Fahrzeugphysik und mobile Steuerung entwickeln.
7. Admin-Beobachtung, Logs und Diagnose vervollständigen.
8. Großstadtkarte in Bauabschnitten erstellen und mit den Systemen verbinden.

## Qualitätsregeln
- Keine ModuleScripts; die bestehende Aufteilung in 10 Server- und 4 Client-Scripts beibehalten, solange sie stabil bleibt.
- Server entscheidet über Geld, Besitz, Berechtigungen, Missionserfolg und Admin-Aktionen.
- Mobile Bedienung und Performance von Anfang an berücksichtigen.
- Bestehende Remotes und gespeicherte Profildaten nicht unkoordiniert brechen.
- Jede Funktion einzeln in einem privaten Roblox-Testserver testen, bevor sie als fertig gilt.
