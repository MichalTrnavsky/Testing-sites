# Rabuloo

2D vzdelávacia hra pre deti do 6 rokov pre iOS. Dieťa hrou sprevádza Sova.
Engine: **Godot 4.5** (zadarmo, open source).

| Menu | Výber hry | Úrovne hry |
|---|---|---|
| ![](docs/screenshots/01_menu.png) | ![](docs/screenshots/02_vyber_hry.png) | ![](docs/screenshots/03_urovne_kategorie.png) |

| Tiene | Triedenie | Počítanie |
|---|---|---|
| ![](docs/screenshots/10_tiene_3.png) | ![](docs/screenshots/10_triedenie_3.png) | ![](docs/screenshots/10_pocitanie_3.png) |

| Pexeso | Vzory | Omaľovánky |
|---|---|---|
| ![](docs/screenshots/10_pexeso_3.png) | ![](docs/screenshots/10_vzory_3.png) | ![](docs/screenshots/10_omalovanky_3.png) |

## Obsah hry

**11 minihier × 5 úrovní = 55 úrovní.** Obtiažnosť v každej hre stúpa. Obsah úrovne (farby, predmety,
počty, poradie) sa pri každom hraní náhodne obmieňa, takže sa dá hrať opakovane.

| Hra | Čo dieťa robí | Čo sa učí |
|---|---|---|
| Farby | ťahá guľôčky do jamiek rovnakej farby (3 až 6 farieb, nakoniec farba + tvar) | farby |
| Tvary | ťahá tvary do vtlačených domčekov (kruh, štvorec, trojuholník, hviezda, srdce) | tvary |
| Tiene | priraďuje predmet k jeho tieňu (2 až 6 predmetov) | vizuálne vnímanie |
| Triedenie | triedi veci do košíkov podľa farby alebo skupiny (jedlo, zvieratká, hračky) | kategórie |
| Počítanie | spočíta predmety a ťukne na číslo (1–3 až 5–10) | čísla, počítanie |
| Pexeso | hľadá dvojice kartičiek (2 až 6 dvojíc) | pamäť |
| Veľké a malé | ťukne na najväčší/najmenší, zoraďuje podľa veľkosti | porovnávanie |
| Čo nepatrí? | nájde predmet, ktorý je iný (iný predmet alebo farba) | logika |
| Vzory | doplní, čo príde ďalej (AB, AAB, ABB, ABC) | postupnosti |
| Balóniky | praská balóniky zadanej farby (zrýchľuje sa) | farby, jemná motorika |
| Omaľovánky | vyberie farbu a vyfarbí obrázok (kvet, rybka, lienka, auto, motýľ) | tvorivosť |

**Predmety:** 16 plastelínových predmetov (jablko, hruška, čerešne, mrkva, hríb, rybka, lienka,
motýľ, slimák, lopta, balónik, auto, slniečko, strom, kvet, obláčik) v `scripts/clay_objects.gd`.

**Zadarmo / platené:** v každej hre sú prvé 2 úrovne zadarmo (22 úrovní), ostatných 33 odomkne
jednorazový nákup. Mení sa to konštantou `FREE_PER_CATEGORY` v `levels/level_catalog.gd`.

## Čo ďalej kostra obsahuje

- **Sova** (`scripts/owl.gd`) sprevádza celou hrou: zadáva úlohy, chváli, povzbudí pri chybe.
  Všetky repliky (45) sú v `scripts/lines.gd`.
- **Oslava** po dokončení úrovne: plastelínové konfety a hviezdička v menu.
- **Jednorazový nákup** (`autoload/store.gd`) a tlačidlo „Obnoviť nákupy“, ktoré Apple vyžaduje.
- **Rodičovská brána** (`scripts/parental_gate.gd`): príklad na násobenie pred obchodom (požiadavka Apple pre detské aplikácie).
- **Ukladanie postupu** (`autoload/game_state.gd`).
- **Plastelínový vzhľad** (`shaders/clay.gdshader`): nepravidelné okraje, vypuklý povrch, hrbolčeky,
  odtlačky prstov a mäkké tiene. Všetko sa kreslí v reálnom čase, bez obrázkov.
- **Písmo** Baloo 2 (licencia SIL OFL, `fonts/`).

## Spustenie

1. Stiahni Godot 4.5 z https://godotengine.org a otvor priečinok `rabuloo/` (súbor `project.godot`).
2. Spusti klávesom F5. Myš sa správa ako dotyk.
3. Mimo iOS je nákup **simulovaný** (v debug režime vždy uspeje), takže sa dá testovať aj v editore.

Automatický test (prejde menu, simulovaný nákup a automaticky vyrieši všetkých 55 úrovní):
```
godot --headless --path . res://tools/smoke_test.tscn
```

## Ďalšie kroky

### Grafika
Farby a tvary sa menia v `levels/level_catalog.gd`, vzhľad Sovy v `scripts/owl.gd`.
Ak budeš chcieť zložitejšie postavičky (zvieratká, ovocie), dajú sa nahradiť fotkami alebo rendermi
skutočných plastelínových modelov (`Sprite2D`). Kreslené tvary pritom môžu zostať pre tlačidlá a jamky.

### Hlas Sovy (ElevenLabs)
Všetky repliky sú v `scripts/lines.gd`. Vygeneruješ ich na svojom počítači:
```
export ELEVENLABS_API_KEY=tvoj_kluc
python3 tools/generate_voice.py --list-voices      # vyber hlas
export ELEVENLABS_VOICE_ID=id_hlasu
python3 tools/generate_voice.py                    # vytvorí audio/voice/<kľúč>.mp3
```
Hra nahrávky načíta automaticky (podporuje `.mp3`, `.ogg` aj `.wav`). Bez nahrávky sa zobrazí len bublina.
Nová replika sa pridáva len do `scripts/lines.gd`.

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
levels/     LevelCatalog – hry a ich úrovne
scenes/     main_menu, level_select (výber hry a úrovne), level (spúšťa minihru)
scripts/    Owl, ClayShape, ClayObjects (predmety), Lines (repliky), Palette, UI, ParentalGate, ShopPanel
scripts/minigames/  jednotlivé minihry (spoločný základ minigame.gd)
shaders/    plastelínový shader tvarov a pozadia
fonts/      písmo Baloo 2 (OFL)
tools/      smoke_test – automatický test, generate_voice.py – dabing cez ElevenLabs
audio/voice nahrávky hlasu Sovy
```
