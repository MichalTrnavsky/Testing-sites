# Rabuloo

2D vzdelávacia hra pre deti do 6 rokov pre iOS. Dieťa hrou sprevádza Sova.
Engine: **Godot 4.5** (zadarmo, open source).

| Menu | Výber hry | Album nálepiek |
|---|---|---|
| ![](docs/screenshots/01_menu.png) | ![](docs/screenshots/02_vyber_hry.png) | ![](docs/screenshots/07_album.png) |

| Bludisko | Puzzle | Písmenká |
|---|---|---|
| ![](docs/screenshots/10_bludisko_3.png) | ![](docs/screenshots/10_puzzle_3.png) | ![](docs/screenshots/10_pismenka_3.png) |

| Tiene | Triedenie | Pexeso |
|---|---|---|
| ![](docs/screenshots/10_tiene_3.png) | ![](docs/screenshots/10_triedenie_3.png) | ![](docs/screenshots/10_pexeso_3.png) |

Všetky plastelínové predmety: [docs/screenshots/08_predmety.png](docs/screenshots/08_predmety.png)

**Ukážkové video (42 s, so zvukom):** [docs/ukazka.mp4](docs/ukazka.mp4)

## Obsah hry

**15 hier × 5 úrovní = 75 úrovní.** Obtiažnosť v každej hre stúpa. Obsah úrovne (farby, predmety,
počty, poradie, bludisko, obrázok v puzzle) sa pri každom hraní náhodne obmieňa.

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
| Bludisko | vedie lienku ku kvietku (bludisko 3×2 až 7×5, vždy nové) | priestorová orientácia |
| Puzzle | skladá obrázok zvieratka z 2 až 9 dielikov | skladanie, tvary |
| Písmenká | rovnaké písmenko, veľké a malé, písmenko podľa hlasu, prvé písmenko slova | abeceda |
| Balóniky | praská balóniky zadanej farby (zrýchľuje sa) | farby, jemná motorika |
| Omaľovánky | vyfarbí kvet, rybku, lienku, auto, motýľa | tvorivosť |
| Zvieratká | vyfarbí mačku, medveďa, prasiatko, žabku, zajka | tvorivosť |

**Jazyky (10):** angličtina, španielčina, francúzština, nemčina, taliančina, portugalčina (brazílska),
poľština, čeština, slovenčina a maďarčina. Pri prvom spustení sa
vyberie jazyk zariadenia (inak angličtina) a zmeniť sa dá tlačidlom so skratkou jazyka v hlavnom menu.
Preložené sú všetky texty, repliky Sovy aj hra Písmenká (každý jazyk má vlastnú sadu písmen a slov).
Texty sú v `lang/<kód>.gd`; nový jazyk = nový súbor + riadok v `autoload/lang.gd`.
Preklady som robil sám, **pred vydaním ich treba dať skontrolovať rodeným hovorcom** (najmä poľštinu, maďarčinu a portugalčinu).
Jazyky s inými písmami (ruština, čínština, japončina, kórejčina, arabčina) zatiaľ nie sú: písmo Baloo 2 ich nemá.

![](docs/screenshots/19_jazyky.png)

| Nemčina | Angličtina | Maďarčina |
|---|---|---|
| ![](docs/screenshots/21_vyber_de.png) | ![](docs/screenshots/21_vyber_en.png) | ![](docs/screenshots/20_menu_hu.png) |

**Album nálepiek:** každá dokončená úroveň dá novú plastelínovú nálepku (75 nálepiek). Po dohraní
sa nálepka zatočí na obrazovke a Sova pochváli. Album je v hlavnom menu aj vo výbere hier.

**Hudba a zvuky:** pokojná marimbová melódia v slučke a efekty (ťuknutie, zdvihnutie, „plop“ pri
správnom položení, pochvala, jemný zvuk pri chybe, prasknutie balónika, otočenie kartičky, fanfára,
trblietky pri nálepke). Všetko je vygenerované vlastným syntetizátorom (`tools/make_audio.py`),
takže nie sú potrebné cudzie licencie. Hudba sa dá vypnúť tlačidlom s notou v menu a počas
nahovorenej repliky Sovy sa stíši.

**Predmety:** 27 plastelínových predmetov: ovocie a jedlo (jablko, hruška, čerešne, mrkva, hríb,
jahoda, zmrzlina), zvieratká (rybka, lienka, motýľ, slimák, mačka, medveď, prasiatko, žaba, kačka,
zajac), hračky (lopta, balónik, auto, raketa, loďka) a príroda (slniečko, strom, kvet, obláčik, dom).

**Zadarmo / platené:** v každej hre sú prvé 2 úrovne zadarmo (30 úrovní), ostatných 45 odomkne
jednorazový nákup. Mení sa to konštantou `FREE_PER_CATEGORY` v `levels/level_catalog.gd`.

**Animácie:**
- **Sova:** dýcha, žmurká, rozhliada sa, očami sleduje prst dieťaťa, pri reči hýbe zobákom,
  pri správnej odpovedi sa teší (poskok, mávanie krídlami), pri chybe sa zamyslí (nakloní hlavu),
  na konci úrovne oslavuje (poskoky, piruetka) a na privítanie zamáva.
- **Prechody medzi obrazovkami:** kruhová clona so zvlneným plastelínovým okrajom (`autoload/transition.gd`).
- **Živé menu:** plávajúce oblaky, kývajúce sa kvietky, občas preletí motýľ, písmená nadpisu sa vlnia,
  tlačidlo Hrať pulzuje, dlaždice hier pri otvorení vyskočia.
- **Odmeny:** hviezdičky vyletia pri každej správnej odpovedi, konfety na konci, otáčajúce sa lúče za novou nálepkou.
- **Nápoveda:** keď dieťa 9 sekúnd nič nerobí, správna vec sa zatrasie a Sova povie „Pozri sa sem!“.

## Čo ďalej kostra obsahuje

- **Sova** (`scripts/owl.gd`) sprevádza celou hrou: zadáva úlohy, chváli, povzbudí pri chybe.
  Repliky sú v `lang/<kód>.gd` (cca 120 replík v každom jazyku).
- **Jednorazový nákup** (`autoload/store.gd`) a tlačidlo „Obnoviť nákupy“, ktoré Apple vyžaduje.
- **Rodičovská brána** (`scripts/parental_gate.gd`): príklad na násobenie pred obchodom (požiadavka Apple pre detské aplikácie).
- **Ukladanie postupu** (`autoload/game_state.gd`) a nastavení zvuku (`autoload/sfx.gd`).
- **Plastelínový vzhľad** (`shaders/clay.gdshader`): nepravidelné okraje, vypuklý povrch, hrbolčeky,
  odtlačky prstov a mäkké tiene. Všetko sa kreslí v reálnom čase, bez obrázkov.
- **Písmo** Baloo 2 (licencia SIL OFL, `fonts/`).

## Spustenie

1. Stiahni Godot 4.5 z https://godotengine.org a otvor priečinok `rabuloo/` (súbor `project.godot`).
2. Spusti klávesom F5. Myš sa správa ako dotyk.
3. Mimo iOS je nákup **simulovaný** (v debug režime vždy uspeje), takže sa dá testovať aj v editore.

Automatický test (prejde menu, simulovaný nákup, vyrieši všetkých 75 úrovní, skontroluje album a všetkých 10 jazykov):
```
godot --headless --path . res://tools/smoke_test.tscn
godot --headless --path . res://tools/smoke_test.tscn -- "" puzzle   # len jedna hra
```

## Ďalšie kroky

### Grafika
Farby a tvary sa menia v `levels/level_catalog.gd`, vzhľad Sovy v `scripts/owl.gd`.
Ak budeš chcieť zložitejšie postavičky (zvieratká, ovocie), dajú sa nahradiť fotkami alebo rendermi
skutočných plastelínových modelov (`Sprite2D`). Kreslené tvary pritom môžu zostať pre tlačidlá a jamky.

### Hlas Sovy (ElevenLabs)
Repliky sú v `lang/<kód>.gd` (texty s kľúčmi `ui_`, `cat_`, `obj_` sú na obrazovke a nenahrávajú sa).
Vygeneruješ ich na svojom počítači:
```
export ELEVENLABS_API_KEY=tvoj_kluc
python3 tools/generate_voice.py --list-voices          # vyber hlas
export ELEVENLABS_VOICE_ID=id_hlasu
python3 tools/generate_voice.py --lang sk              # audio/voice/sk/<kľúč>.mp3
python3 tools/generate_voice.py --lang all             # všetkých 10 jazykov
```
Hra nahrávky načíta automaticky podľa zvoleného jazyka (`.mp3`, `.ogg` aj `.wav`). Bez nahrávky sa zobrazí len bublina.

### iOS export a nákupy
- Export pre iOS vyžaduje **Mac s Xcode** a **Apple Developer Program** (platí sa ročný poplatok; aktuálnu sumu over u Apple).
- V App Store Connect vytvor produkt typu **Non-Consumable** a jeho ID zapíš do `FULL_GAME_ID` v `autoload/store.gd`.
- Pridaj plugin **InAppStore** z repozitára `godotengine/godot-ios-plugins` a pri exporte ho zapni.
  Kód v `store.gd` je napísaný podľa API tohto pluginu, ale na zariadení ešte **nebol otestovaný**.
- Pri zaradení do kategórie **Kids** si prečítaj pravidlá Apple App Review Guidelines (časti 1.3 a 5.1.4):
  žiadne reklamy ani analytika tretích strán a rodičovská brána pred nákupmi a odkazmi mimo aplikácie.

## Štruktúra

```
autoload/   Lang (jazyky), GameState (postup, odomknutie), Store (nákupy), Sfx (hudba a zvuky),
            Transition (prechody medzi obrazovkami)
lang/       texty a repliky v 10 jazykoch
levels/     LevelCatalog – hry a ich úrovne
scenes/     main_menu, level_select (výber hry a úrovne), level (spúšťa minihru), album (nálepky)
scripts/    Owl, ClayShape, ClayObjects (predmety), Lines, Palette, UI, ParentalGate, ShopPanel
scripts/minigames/  jednotlivé minihry (spoločný základ minigame.gd)
shaders/    plastelínový shader tvarov a pozadia
fonts/      písmo Baloo 2 (OFL)
tools/      smoke_test – automatický test, generate_voice.py – dabing cez ElevenLabs,
            make_audio.py – generovanie hudby a zvukov
audio/      voice/ – hlas Sovy, sfx/ – zvukové efekty, music/ – hudba
```
