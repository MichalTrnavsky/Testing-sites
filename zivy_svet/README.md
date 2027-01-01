# Živý svet – ukážka „Two Exiles“

Simulovaný svet, z ktorého dejín vzniká animované video (1920×1080, 30 sn./s, 2:38).
Udalosti v príbehu vznikli v simulácii. Ručne napísané sú len titulky, tempo a kamera (`episode.py`).

| Súbor | Čo robí |
|---|---|
| `world.py` | mapa, pobrežie, miesta pre mestá, cesty |
| `history.py` | 100 rokov dejín po mesiacoch; `python3 history.py 1 16000` hľadá najdramatickejšie dejiny |
| `show.py` | výpis udalostí: `python3 show.py 1 9611` |
| `episode.py` | titulky, kamera, tempo |
| `render.py` | obraz |
| `sound.py` | vypočítaná hudba a zvuky, bez cudzích nahrávok |
| `test_fakty.py` | overí, že titulky zodpovedajú simulácii |

## Výroba
```
pip install -r requirements.txt      # a ffmpeg
python3 test_fakty.py
python3 render.py video obraz.mp4
python3 sound.py zvuk.wav
ffmpeg -i obraz.mp4 -i zvuk.wav -c:v copy -c:a aac -b:a 192k -movflags +faststart ukazka.mp4
```
Písma Cinzel a EB Garamond: licencie v `fonts/`.
