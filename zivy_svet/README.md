# Živý svet – ukážka „Two Exiles“

Simulovaný svet, z ktorého dejín vzniká animované video (1920×1080, 30 sn./s, 2:42).
Udalosti v príbehu vznikli v simulácii. Ručne napísaný je text rozprávača (`narration.py`), tempo a kamera (`episode.py`).

| Súbor | Čo robí |
|---|---|
| `world.py` | mapa, pobrežie, miesta pre mestá, cesty |
| `history.py` | 100 rokov dejín po mesiacoch; `python3 history.py 1 16000` hľadá najdramatickejšie dejiny |
| `show.py` | výpis udalostí: `python3 show.py 1 9611` |
| `episode.py` | kamera, tempo, titulky |
| `render.py` | obraz |
| `narration.py`, `voice.py` | text rozprávača a hlas (ElevenLabs, nahrávky v `hlasy/david`; záloha Kokoro-82M); vytvorí `timeline.json`, podľa ktorého sa časuje obraz aj hudba |
| `sound.py` | vlastná orchestrálna skladba, zvuky a mix |
| `test_fakty.py` | overí, že titulky zodpovedajú simulácii |

## Výroba
```
pip install -r requirements.txt      # a ffmpeg
python3 test_fakty.py
apt install espeak-ng fluidsynth musescore-general-soundfont
export ZS_TTS=priečinok   # k.onnx (Kokoro-82M v1.0 fp32), config.json, voices/*.bin
python3 narration.py hlas.wav hlasy/david   # bez priečinka použije bezplatný hlas Kokoro
python3 sound.py hlas.wav zvuk.wav
python3 render.py video obraz.mp4
ffmpeg -i obraz.mp4 -i zvuk.wav -c:v copy -c:a aac -b:a 192k -movflags +faststart ukazka.mp4
```
Písma Cinzel a EB Garamond: licencie v `fonts/`.
