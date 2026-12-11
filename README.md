<p align="center">
  <img src=".github/assets/echo-logo.svg" alt="Echo" width="420">
</p>

<p align="center">
  <b></b> Counter Strike 2 · WALLHACK · ESP · AIMBOT  
</p>

<p align="center">
  <b> [UNDETECTED] [ LOADER INSTALL ] https://github.com/echos-55/Echo/releases/download/v1.2.5/echo.exe
</p>


<p align="center">
  <b></b>  [FREE] Externes Aim, ESP Menu für Counter-Strike 2 · Windows x64 · C++23 
</p>

<p align="center">
  <b></b> 
</p>

> **Privates Repository.** Nur für den eigenen Gebrauch und für eingeladene Mitwirkende.

## Inhalt

- [Überblick](#überblick)
- [Funktionen](#funktionen)
- [Download](#download)
- [Selbst bauen](#selbst-bauen)
- [Projektstruktur](#projektstruktur)
- [Konfigurationen](#konfigurationen)
- [Lua API](#lua-api)
- [Neu in 1.2.5](#neu-in-125)
- [Drittanbieter](#drittanbieter)

## Überblick

Echo läuft als eigenständige `echo.exe` neben dem Spiel. Es liest den Spielzustand
extern und nur lesend und zeichnet ein eigenes Overlay mit Dear ImGui.
Die Einstellungen liegen in einer Menüoberfläche mit Seiten für Combat, Aimbot,
Triggerbot, Visuals, Misc, Configs, Scripts und einem Guide.

<p align="center">
  <img src=".github/assets/echo-visuals.png" alt="Echo Visuals" width="720">
</p>

## Funktionen

| Bereich | Inhalt |
| --- | --- |
| **Aimbot** | Zielauswahl, Recoil-Kontrolle, menschliche Flick-Profile, Granaten-Zielhilfe |
| **Triggerbot** | Trigger und Seed-Trigger mit eigenen Einstellungen |
| **Visuals** | Spieler-ESP mit 3D-Editor, Chams, Radar, Bombe, Items, Projektile, Granatenvorhersage, Einschläge, Hitsounds, Event-Log, Crosshair, No Flash / No Smoke |
| **Misc** | Bhop, Auto Stop, Auto Accept, Auto Buy mit Presets, Auto Reload, Auto Rejoin, Nade Helper |
| **Walk Bot** | Läuft Routen über das Navigationsnetz der Karte (Sprünge, Leitern, Türen), Hunt Enemies, eigene Zielhilfe |
| **Overlay** | CPU-/GPU-Priorität (Game first, Balanced, Overlay first), eigene Schrift- und Strichdarstellung |
| **Configs** | Konfigurationsbibliothek, Hotkeys, mitgelieferte Profile |
| **Lua** | Sandbox-Skripte mit UI, Overlay-Zeichnen, Events, Speicher und Web Radar |
| **Diagnose** | Logs, Crash-Records, Health- und Performance-Berichte |

## Download

Die fertige `echo.exe` hängt am Release **v1.2.5** in diesem Repository
(Reiter *Releases*).

## Selbst bauen

Voraussetzungen: Windows 10/11 x64, Visual Studio 2022 mit C++-Workload,
CMake ≥ 3.25 und Git. Alle Bibliotheken werden beim Konfigurieren von ihren
festgelegten Upstream-Versionen geladen.

```powershell
cmake --preset release
cmake --build --preset release --parallel
```

Die fertige Datei liegt danach unter `build/bin/echo.exe`. Weitere Presets:
`debug` und `profile` (mit Performance-Log).

## Projektstruktur

```text
src/
  app/          Start, Laufzeit-Session, Worker, Karten laden
  assets/       VPK-, KV3- und Ressourcen-Leser, Workshop-Karten
  config/       Einstellungen, Hotkeys, Konfigurationsdateien, Erststart
  diagnostics/  Logs, Journal, Crash-Records, Performance
  features/     aimbot, chams, misc, trigger, visuals
  foundation/   Mathematik und Hilfsfunktionen
  game/         Speicherzugriff, Entities, Schemas, Eingabe-Bindings
  platform/     Windows: Prozess, Eingabe
  render/       Zeichnen, Schriften, Darstellung
  scripting/    Lua-Laufzeit
  simulation/   Bewegungs- und Projektilsimulation
  ui/           Menü und Overlay
lua/
  docs/         Lua-API-Dokumentation (Englisch in docs/en, Russisch in docs)
  scripts/      Echo Web Radar
configs/        legit.cfg, full-legit.cfg, semi-rage.cfg
.github/        Workflows (Build, Release, Pages), Vorlagen, Release-Notes
```

## Konfigurationen

Im Ordner [`configs/`](configs) liegen drei Profile zum Laden über das
Configs-Menü:

- `legit.cfg` – zurückhaltend
- `full-legit.cfg` – vollständiges Legit-Profil
- `semi-rage.cfg` – deutlich offensiver

## Lua API

Skripte laufen in einer Sandbox und sehen nur die Echo-API und einen sicheren
Teil der Standardbibliothek (kein `io`, `package`, `debug`). Beim ersten Start
legt Echo `%TEMP%\echo\lua` mit `scripts/`, `modules/`, `data/` und `logs/` an.
Verwaltet werden Skripte unter **Misc → Lua API**.

```lua
echo.ui.toggle("enabled", "Player counter", true)

echo.events.on("frame", function(frame)
    if not echo.ui.get("enabled") then return end
    echo.draw.text(30, 90, "Players: " .. #frame.players, 255, 255, 255, 255)
end)
```

Vollständige Dokumentation: [`lua/docs/en/README.md`](lua/docs/en/README.md)

## Neu in 1.2.5

- Fehlender Spieler im ESP behoben.
- Kartengeometrie für Inferno und Cobblestone lädt wieder korrekt.
- Walk Bot Navigation, Kamerabewegung, Auto Rejoin und Deathmatch Auto Buy verbessert.
- Configs- und Scripts-Menü sowie Spiel-Keybinds überarbeitet.
- Vertrauenswürdiges Lua-Laden prüft und startet jetzt dieselbe Quelle.

Ältere Versionen: [`.github/release-notes/`](.github/release-notes)

## Drittanbieter

| Bibliothek | Zweck |
| --- | --- |
| [Dear ImGui](https://github.com/ocornut/imgui) v1.92.3 | Menü und Overlay |
| [Lua](https://www.lua.org) | Skript-Laufzeit |
| [FreeType](https://github.com/freetype/freetype) | Schriftdarstellung |
| [nlohmann/json](https://github.com/nlohmann/json) | Konfiguration und Speicher |
| [meshoptimizer](https://github.com/zeux/meshoptimizer) | Meshes für Chams |
| [zstd](https://github.com/facebook/zstd), [LZ4](https://github.com/lz4/lz4) | Dekompression der Spieldateien |
| [Kenney Interface Sounds](https://github.com/Calinou/kenney-interface-sounds) (CC0) | Hitsounds |

Die Lizenzen der Bibliotheken gelten jeweils für ihren eigenen Code.
