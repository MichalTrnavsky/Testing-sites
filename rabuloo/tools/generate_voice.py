#!/usr/bin/env python3
"""Vygeneruje hlas Sovy cez ElevenLabs API z replík v lang/<jazyk>.gd do audio/voice/<jazyk>/<key>.mp3.

Použitie (na svojom počítači, Python 3, bez ďalších knižníc):
    export ELEVENLABS_API_KEY=...            # kľúč z elevenlabs.io → Profile → API Keys
    python3 tools/generate_voice.py --list-voices
    export ELEVENLABS_VOICE_ID=...           # vybraný hlas
    python3 tools/generate_voice.py --lang sk          # vygeneruje chýbajúce slovenské nahrávky
    python3 tools/generate_voice.py --lang all         # všetky jazyky (sk, cs, en, de, pl, hu)
    python3 tools/generate_voice.py --force  # pregeneruje všetky
    python3 tools/generate_voice.py --only welcome praise_1
"""
import argparse
import json
import re
import os
import sys
import urllib.error
import urllib.request
from pathlib import Path

API = "https://api.elevenlabs.io/v1"
ROOT = Path(__file__).resolve().parent.parent
LANGS = ["sk", "cs", "en", "de", "pl", "hu"]


def request(path, key, body=None):
    req = urllib.request.Request(
        API + path,
        data=json.dumps(body).encode() if body is not None else None,
        headers={"xi-api-key": key, "Content-Type": "application/json"},
        method="POST" if body is not None else "GET",
    )
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--list-voices", action="store_true", help="vypíše dostupné hlasy")
    ap.add_argument("--force", action="store_true", help="prepíše existujúce nahrávky")
    ap.add_argument("--only", nargs="*", help="len vybrané kľúče")
    ap.add_argument("--model", default="eleven_multilingual_v2")
    ap.add_argument("--lang", default="sk", help="kód jazyka alebo 'all'")
    args = ap.parse_args()

    key = os.environ.get("ELEVENLABS_API_KEY")
    if not key:
        sys.exit("Chýba ELEVENLABS_API_KEY.")

    if args.list_voices:
        voices = json.loads(request("/voices", key))["voices"]
        for v in voices:
            labels = ", ".join(f"{k}={val}" for k, val in (v.get("labels") or {}).items())
            print(f"{v['voice_id']}  {v['name']}  {labels}")
        return

    voice = os.environ.get("ELEVENLABS_VOICE_ID")
    if not voice:
        sys.exit("Chýba ELEVENLABS_VOICE_ID (zisti ho cez --list-voices).")

    for lang in (LANGS if args.lang == "all" else [args.lang]):
        generate(lang, key, voice, args)


def generate(lang, key, voice, args):
    out = ROOT / "audio" / "voice" / lang
    out.mkdir(parents=True, exist_ok=True)
    src = (ROOT / "lang" / f"{lang}.gd").read_text(encoding="utf-8")
    rows = re.findall(r'^\s*"(\w+)":\s*"([^"]*)",', src, re.M)
    # ui_, cat_, obj_ sú texty na obrazovke, nie repliky
    rows = [(k, t) for k, t in rows if not k.startswith(("ui_", "cat_", "obj_"))]
    for k, text in rows:
        if args.only and k not in args.only:
            continue
        target = out / f"{k}.mp3"
        if target.exists() and not args.force:
            print(f"preskakujem {lang}/{k} (existuje)")
            continue
        body = {
            "text": text,
            "model_id": args.model,
            "language_code": lang,
            # vyššia stabilita = pokojnejší, zrozumiteľnejší hlas pre malé deti
            "voice_settings": {"stability": 0.6, "similarity_boost": 0.8, "style": 0.3},
        }
        try:
            audio = request(f"/text-to-speech/{voice}?output_format=mp3_44100_128", key, body)
        except urllib.error.HTTPError as e:
            detail = e.read().decode(errors="replace")
            if e.code == 400 and "language_code" in detail:
                body.pop("language_code")  # niektoré modely parameter nepodporujú
                audio = request(f"/text-to-speech/{voice}?output_format=mp3_44100_128", key, body)
            else:
                sys.exit(f"Chyba pri '{k}': HTTP {e.code} {detail}")
        target.write_bytes(audio)
        print(f"OK {lang}/{k} -> {target.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
