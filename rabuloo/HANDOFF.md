# Rabuloo – odovzdanie práce (pre reláciu na iMacu)

Tento súbor zhŕňa, čo vzniklo v cloudovej relácii, aby na ňu mohla nadviazať relácia na iMacu.
Podrobnosti o hre sú v [README.md](README.md).

## Stav
- Godot 4.5 projekt v priečinku `rabuloo/` (vetva `claude/admiring-johnson-t84yd8` v repozitári `michaltrnavsky/testing-sites`).
- 15 minihier × 5 úrovní = 75 úrovní, album nálepiek, hudba a zvuky, animácie, 10 jazykov.
- Prvé 2 úrovne každej hry sú zadarmo, zvyšok odomkne jednorazový nákup (In-App Purchase).
- Grafika je celá generovaná v kóde (plastelínový shader), žiadne obrázky.
- Automatický test: `godot --headless --path rabuloo res://tools/smoke_test.tscn` → musí skončiť `SMOKE TEST: OK`.
- Ukážkové video: `rabuloo/docs/ukazka.mp4`.

## Čo treba urobiť na iMacu (v cloude sa to nedalo)
1. **Nájsť starý projekt Rabuloo** na disku alebo externom disku (napr. `mdfind -name Rabuloo`,
   `find /Volumes -iname "*rabuloo*" 2>/dev/null`) a porovnať, čo sa dá prevziať (grafika, nápady, texty, nahrávky).
2. **Spustiť hru v Godote 4.5** (https://godotengine.org) – otvoriť `rabuloo/project.godot`, F5.
   Skontrolovať výkon a vzhľad na skutočnej grafickej karte.
3. **iOS export:** Xcode, Apple Developer Program, export šablóny Godot 4.5, export do iOS simulátora a na iPad.
4. **Nákupy:** pridať plugin InAppStore (`godotengine/godot-ios-plugins`), v App Store Connect vytvoriť
   Non-Consumable produkt a jeho ID zapísať do `FULL_GAME_ID` v `rabuloo/autoload/store.gd`. Kód nákupov
   nebol na zariadení testovaný.
5. **Dabing:** `python3 rabuloo/tools/generate_voice.py --lang all` (ElevenLabs kľúč a hlas – viď README).
6. **Kontrola prekladov** rodenými hovorcami (najmä pl, hu, pt).

## Dôležité poznámky
- Texty a repliky: `rabuloo/lang/<kód>.gd`. Nová replika sa musí pridať do všetkých 10 jazykov.
- Úrovne: `rabuloo/levels/level_catalog.gd`, minihry: `rabuloo/scripts/minigames/`.
- Zvuky sa generujú skriptom `rabuloo/tools/make_audio.py` (numpy + ffmpeg).
- Pri zmenách vždy spustiť automatický test; s parametrom sa dá obmedziť na jednu hru:
  `godot --headless --path rabuloo res://tools/smoke_test.tscn -- "" puzzle`
