# Rabuloo

2D vzdelávacia hra pre deti do 6 rokov pre iOS. Dieťa hrou sprevádza Sova.
Engine: **Godot 4.5** (zadarmo, open source).

| Menu | Výber úrovní | Úroveň |
|---|---|---|
| ![](docs/screenshots/1_menu.png) | ![](docs/screenshots/2_vyber_urovni.png) | ![](docs/screenshots/3_uroven.png) |

| Rodičovská brána | Odomknutie hry |
|---|---|
| ![](docs/screenshots/5_rodicovska_brana.png) | ![](docs/screenshots/6_obchod.png) |

## Čo kostra obsahuje

- **Hlavné menu → výber úrovní → úroveň**, tlačidlo domov na každej obrazovke.
- **Sova** (`scripts/owl.gd`): hovorí cez bublinu a prehráva nahrávku hlasu, žmurká, pohupuje sa.
- **Mechanika ťahania** (`scenes/level.gd`): dieťa ťahá tvar na správne miesto. Ak je miesto
  zlé, tvar sa vráti späť a Sova povzbudí. Za správne miesto pochváli.
- **Úrovne ako dáta** (`levels/level_catalog.gd`): novú úroveň pridáš len doplnením záznamu.
  `"free": true` znamená zadarmo (teraz 1–3), ostatné sa odomknú nákupom (4–6).
- **Jednorazový nákup** (`autoload/store.gd`): jeden produkt odomkne všetky platené úrovne.
  Obsahuje aj tlačidlo „Obnoviť nákupy“, ktoré Apple vyžaduje.
- **Rodičovská brána** (`scripts/parental_gate.gd`): pred obchodom treba vyriešiť príklad
  na násobenie. Apple to pri detských aplikáciách vyžaduje.
- **Ukladanie postupu** (`autoload/game_state.gd`): dokončené úrovne (hviezdička) a stav nákupu.
- **Plastelínový vzhľad** (`shaders/clay.gdshader`, `scripts/clay_shape.gd`): každý tvar má nepravidelný
  okraj, vypuklý povrch, hrbolčeky, odtlačok prsta a mäkký tieň. Sova je poskladaná z plastelínových
  kúskov, tlačidlá a bubliny sú plastelínové placky a cieľové jamky sú vtlačené s vyvýšeným okrajom.
  Všetko sa kreslí v reálnom čase, nepotrebuje to žiadne obrázky.
- **Písmo** Baloo 2 (licencia SIL OFL, `fonts/`).

## Spustenie

1. Stiahni Godot 4.5 z https://godotengine.org a otvor priečinok `rabuloo/` (súbor `project.godot`).
2. Spusti klávesom F5. Myš sa správa ako dotyk.
3. Mimo iOS je nákup **simulovaný** (v debug režime vždy uspeje), takže sa dá testovať aj v editore.

Automatický test (prejde všetky obrazovky, úroveň 1 a simulovaný nákup):
```
godot --headless --path . res://tools/smoke_test.tscn
```

## Ďalšie kroky

### Grafika
Farby a tvary sa menia v `levels/level_catalog.gd`, vzhľad Sovy v `scripts/owl.gd`.
Ak budeš chcieť zložitejšie postavičky (zvieratká, ovocie), dajú sa nahradiť fotkami alebo rendermi
skutočných plastelínových modelov (`Sprite2D`). Kreslené tvary pritom môžu zostať pre tlačidlá a jamky.

### Hlas Sovy (ElevenLabs)
Všetky repliky sú v `dubbing/voice_lines.csv`. Vygeneruješ ich na svojom počítači:
```
export ELEVENLABS_API_KEY=tvoj_kluc
python3 tools/generate_voice.py --list-voices      # vyber hlas
export ELEVENLABS_VOICE_ID=id_hlasu
python3 tools/generate_voice.py                    # vytvorí audio/voice/<kľúč>.mp3
```
Hra nahrávky načíta automaticky (podporuje `.mp3`, `.ogg` aj `.wav`). Bez nahrávky sa zobrazí len bublina.
Keď pridáš novú repliku v kóde, doplň ju aj do CSV.

### iOS export a nákupy
- Export pre iOS vyžaduje **Mac s Xcode** a **Apple Developer Program** (platí sa ročný poplatok; aktuálnu sumu over u Apple).
- V App Store Connect vytvor produkt typu **Non-Consumable** a jeho ID zapíš do `FULL_GAME_ID` v `autoload/store.gd`.
- Pridaj plugin **InAppStore** z repozitára `godotengine/godot-ios-plugins` a pri exporte ho zapni.
  Kód v `store.gd` je napísaný podľa API tohto pluginu, ale na zariadení ešte **nebol otestovaný**.
- Pri zaradení do kategórie **Kids** si prečítaj pravidlá Apple App Review Guidelines (časti 1.3 a 5.1.4):
  žiadne reklamy ani analytika tretích strán a rodičovská brána pred nákupmi a odkazmi mimo aplikácie.

## Štruktúra

```
autoload/   GameState (postup, odomknutie), Store (nákupy)
levels/     LevelCatalog – definície úrovní
scenes/     main_menu, level_select, level
scripts/    Owl, ClayShape, UI, ParentalGate, ShopPanel
shaders/    plastelínový shader tvarov a pozadia
fonts/      písmo Baloo 2 (OFL)
tools/      smoke_test – automatický test, generate_voice.py – dabing cez ElevenLabs
audio/voice nahrávky hlasu Sovy
dubbing/    voice_lines.csv – texty replík na dabing
```
