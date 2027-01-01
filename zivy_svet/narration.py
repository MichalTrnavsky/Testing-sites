"""Nahovorí príbeh a podľa dĺžky viet vypočíta časovanie videa. Výstup: timeline.json + narration.wav. Použitie: narration.py OUT.wav [PRIEČINOK]
S priečinkom použije hotové nahrávky viet 01.mp3, 02.mp3… (napr. ElevenLabs), bez neho hlas Kokoro. narration.py --text OUT.json vypíše vety."""
import numpy as np, json, sys, os, subprocess
VOICE, SPEED, DROP = {'bm_lewis': .65, 'am_onyx': .35}, .78, .94
# (sekcia hudby, pauza pred, [(veta, pauza po)], pôvodný čas obrazu od, do)
S = [
 ('hook', 1.0, [('Two rulers fled to the same island.', .7)], .9, 4.6), ('hook', 0, [('Each had lost a throne... to the other.', 1.1)], 5.0, 9.0),
 ('title', 5.6, [], 10, 16.9),
 ('growth', .3, [('In the beginning, there were six peoples.', .35), ('And each had but a single city.', .6)], 17.5, 21.4), ('growth', 0, [('No one wrote their story.', .3), ('We set the world in motion, and only watched.', .7)], 21.6, 27.0), ('growth', 0, [('For seventy years, no one drew a sword.', 1.0)], 27.3, 33.0),
 ('oath', 0, [('In the fortieth year, Varni and Dravos swore an oath of friendship.', .6)], 34.2, 38.4), ('oath', 0, [('It held for twenty-two years.', .9)], 38.8, 43.2),
 ('drought', .5, [('Then the rain stopped.', 1.1)], 46.3, 49.6), ('drought', 0, [('The fields turned to dust.', .5), ('And the hungry men of Varni marched on their old friends.', .7)], 50.2, 55.0),
 ('march', .5, [('Both sides sent out their armies at once.', .6), ('Somewhere on the road, they passed each other by.', .4), ('And marched on.', 1.0)], 56.0, 66.8),
 ('siege', .2, [('So when Varni reached Dravengard, there was no army left to defend it.', .8)], 69.4, 74.6), ('siege', 0, [('The city burned.', .45), ('Queen Dagny died within its walls.', .7)], 75.5, 78.4), ('siege', 0, [('But her heir, Johanna, slipped away into the smoke.', .8)], 78.5, 81.2),
 ('siege2', 0, [('And far to the south, no one was guarding Varnholt either.', 1.2)], 82.0, 86.4), ('siege2', .3, [('King Cedric fell with his city.', .5), ('His heir, Kael, ran for his life.', 1.3)], 88.1, 91.8),
 ('sea', 1.3, [('Johanna had been running for almost two years.', .8)], 93.4, 98.4), ('sea', 0, [('At last she reached an island, and founded a village there.', .5), ('Wenwick.', 1.1)], 99.2, 105.6), ('sea', 0, [('Then... another sail appeared on the horizon.', 1.3)], 106.4, 110.4),
 ('meeting', .2, [('It was Kael.', 1.5)], 111.0, 113.4), ('meeting', 0, [('What they said to each other, the world did not record.', 1.8)], 114.0, 118.2),
 ('battle', .8, [('On the mainland, the last army of Dravos was destroyed.', 1.0)], 120.4, 126.6), ('peace', 0, [('Four months later, the war was over.', 1.0)], 127.4, 130.6),
 ('peace', .2, [('Kael died at twenty-eight.', .45), ('Johanna, two years after him.', 1.0)], 131.6, 136.0), ('alliance', .2, [('And in the eighty-eighth year, two children wore the crowns.', .5), ('Bram, and Helga.', .5), ('They swore the old oath once again.', .9)], 136.6, 142.2),
 ('alliance', .2, [('But Varni still rules from Dravengard.', .4), ('The city it took.', 1.0)], 143.4, 148.4),
 ('end', .5, [('So tell me.', .5), ('Should they give it back?', 1.0)], 149.4, 151.9), ('end', 0, [('Your answer will shape the next hundred years.', 1.0)], 152.1, 155.0), ('end', 4.2, [], 155.1, 158)]


def load(f, SR):
    x = np.frombuffer(subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', f, '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, np.float32); a = np.abs(x); i = np.where(a > .012 * a.max())[0]
    return x[max(0, i[0] - 900):i[-1] + 3500]


if __name__ == '__main__':
    L = [q for _, _, l, _, _ in S for q, _ in l]
    if sys.argv[1] == '--text':
        json.dump(dict(voice='Bill', voice_id='pqHfZKP75CvOlQylNhV4', model_id='eleven_multilingual_v2', output_format='mp3_44100_128', voice_settings=dict(stability=.45, similarity_boost=.8, style=.35, use_speaker_boost=True), znakov_spolu=sum(map(len, L)), navod='Kazdu polozku nahovor ako samostatny subor <id>.mp3. Do previous_text a next_text daj susedne vety, aby bol prednes plynuly.', vyslovnost=dict(Kale='KAYL (v titulkoch Kael; zapis Kale je zamerny, hlasy inak citali Kyle)', Cedric='SED-rik', Dagny='DAG-nee', Dravos='DRAH-voss', Varni='VAR-nee', Wenwick='WEN-wick', Johanna='joh-HAN-ah, anglicke J'), useky=[dict(id=f'{i + 1:02d}', text=q.replace('Kael', 'Kale')) for i, q in enumerate(L)]), open(sys.argv[2], 'w'), indent=1, ensure_ascii=False); print(len(L), 'viet,', sum(map(len, L)), 'znakov'); sys.exit()
    from voice import say, master, SR
    get = (lambda q: load(f'{sys.argv[2]}/{len(clips) + 1:02d}.mp3', SR)) if len(sys.argv) > 2 else lambda q: say(q, VOICE, SPEED, DROP)
    t = 0; sub, anc, sec, clips = [], [[0, 0]], [], []
    for name, pre, lines, a, b in S:
        if name == 'title' or (name == 'sea' and sec[-1][0] != 'sea'): anc.append([round(t, 3), 10 if name == 'title' else 92.5])  # strih presne tu
        if not sec or sec[-1][0] != name: sec.append([name, round(t, 3), 0])
        t += pre if lines else 0; t0 = t
        for txt, post in lines: x = master(get(txt)); clips.append((t, x)); d = len(x) / SR; sub.append([round(t, 3), round(t + d, 3), txt.replace('...', '…')]); t += d + post
        if not lines: t += pre
        end = t - (lines[-1][1] if lines else 0); anc += [[round(t0, 3), a], [round(end, 3), b]]; sec[-1][2] = round(t, 3)
    for p, q in zip(anc, anc[1:]): assert q[0] >= p[0] - .01 and q[1] >= p[1], (p, q)
    json.dump(dict(length=round(t, 3), subs=sub, anchors=anc, sections=sec), open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'timeline.json'), 'w'), indent=1, ensure_ascii=False)
    o = np.zeros(int((t + 1) * SR), np.float32)
    for a, x in clips: i = int(a * SR); o[i:i + len(x)] += x
    import wave; w = wave.open(sys.argv[1], 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(o * 1.0, -1, 1) * 32767).astype('<i2').tobytes()); w.close(); print('dĺžka', t); print(sec)
