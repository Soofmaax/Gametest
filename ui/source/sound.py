"""Generate original sound effects and radio-filtered speech at 22.05 kHz."""
import json
from pathlib import Path
import subprocess
from tts import synth
import numpy as np
from scipy import signal

S = 22050
rng = np.random.default_rng(42)
out = Path(__file__).resolve().parents[1] / 'audio'
out.mkdir(exist_ok=True)


def save(name, y):
    y = y / max(0.001, np.max(np.abs(y))) * 0.88
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-f', 's16le', '-ar', str(S),
                    '-i', '-', '-c:a', 'libvorbis', '-q:a', '5', '-y',
                    str(out / (name + '.ogg'))], check=True,
                   input=(y * 32767).astype('<i2').tobytes())


def noise(t, low, high):
    return band(rng.standard_normal(len(t)), low, high)


def band(src, low, high):
    return signal.sosfilt(signal.butter(3, [low, high], btype='bandpass', fs=S, output='sos'), src)


def time(s):
    return np.arange(round(S*s)) / S


def tone(t, *hz):
    return sum(np.sin(t*2*np.pi*f) for f in hz) / len(hz)


def hit(t, subtone, decay, low, high):
    return (np.exp(-t*decay)*(.4*tone(t, subtone) + noise(t, low, high))
            * (1-np.exp(-3000*t)))


def effects():
    t = time(9)
    rain = noise(t, 400, 4400) + 2.4*noise(t, 90, 370)
    dt = time(.045)
    for i in rng.integers(0, len(t)-len(dt), 340):
        rain[i:i+len(dt)] += hit(dt, rng.uniform(910, 2700), 120, 330, 4800)*2.1
    save("rain", rain)
    t = time(.75)
    save("step", hit(t, 82, 29, 90, 430) + .62*hit(t, 125, 22, 700, 5300))
    save("thud", hit(t, 51, 10, 52, 420) + hit(t, 150, 21, 1000, 1300))
    save("click", hit(time(.08), 500, 94, 210, 2350))
    save("metal", hit(t, 583, 13, 420, 1080) + hit(t, 1370, 8, 820, 4000))
    save("buzz", (tone(t, 60, 120, 360) + noise(t, 165, 3100)*.4)
         * np.clip(tone(t, 13, 5, 1)*2, 0, 1)*np.exp(-t*3))
    save("door", hit(t, 88, 8, 50, 500) + np.sin(t*2*np.pi*(642-140*t))*np.sin(t*85)**2
         * np.sin(t*4.2)**4 * (.5+noise(t, 500, 2000)*.3))
    save("glass", sum(hit(np.maximum(t-start, 0), rng.uniform(1300, 4900),
                      rng.uniform(16, 33), 1700, 6300) for start in rng.uniform(0, .28, 17)))
    # Electromechanical double gong with irregular strikes. Three short bursts.
    t = time(1.8)
    bell = np.zeros_like(t)
    for i in range(3):
        for j in range(6):
            at = np.maximum(0, t-i*.48-j*.049)
            bell += tone(at, 1285+(j % 2)*114, 3020, 3099, 4825)*np.exp(-at*14)
    save("phone", bell)


def dry():
    # Froissement d'air et stridulations espacées, sans pluie.
    t = time(12)
    leaves = noise(t, 150, 1280)*(.63+.25*np.sin(t*np.pi/3)) + noise(t, 66, 227)
    for start in rng.uniform(.14, 11., 7):
        dt = time(.45)
        i = int(start*S)
        bugs = noise(dt, 3620, 3850)*(.5+.5*np.sin(dt*215))*np.hanning(len(dt))
        leaves[i:i+len(dt)] += bugs
    save("dry", leaves)


def street():
    # Deux foyers de conversation. Les voix indistinctes ne portent aucun indice.
    t = time(14)
    room = noise(t, 180, 680)*.025
    phrases = ("Je vais chercher de l’eau.", "On a des piles ?", "Là, près de la marche.",
               "Pousse un peu ta chaise.", "Merci, ça va aller.", "Tu veux une lampe ?")
    for start in rng.uniform(.03, 10.8, 24):
        sample = synth(rng.choice(phrases), int(rng.integers(30, 78)), int(rng.integers(139, 192)))
        i = int(start*S)
        room[i:i+len(sample)] += sample
    save("voices", band(room + .4*np.roll(room, 2000), 180, 850))

    # Radio à piles entre deux fréquences, brève remise sous tension d'un relais.
    t = time(7)
    static = noise(t, 380, 3300)
    save("static", static*(.18 + .82*np.cos(2*np.pi*t/7)**20))
    t = time(2.2)
    rotor = np.sin(2*np.pi*(106*t + 2.8*np.exp(-t*17)))
    relay = hit(t, 674, 55, 190, 2450) + hit(np.maximum(t-.18, 0), 120, 27, 105, 2200)
    save("relay", relay + (rotor*.31 + .12*noise(t,100,940))*np.sin(t*np.pi/2.2)**2)
    # Trois appuis précipités sur la structure métallique.
    t = time(1.05)
    hurry = np.zeros_like(t)
    for start in (0., .18, .41):
        at = np.maximum(0, t-start)
        hurry += hit(at, 94, 19, 110, 800) + .4*hit(at, 908, 12, 400, 3100)
    save("hurry", hurry)


def radio(key, text):
    pitch, pace = {"neighbor": (71, 154), "reply": (30, 146),
                   "bulletin": (55, 174)}.get(key, (37, 163))
    raw = synth(text.replace('Main.', 'Méïnne.').replace('Street', 'Strite').replace(
        'Runners', 'Ronneurs').replace('New York', 'Niou York'), pitch, pace)
    if key in ("neighbor", "reply"):
        y = np.tanh(band(raw, 110, 5600)*4.)
        y += .1*np.roll(y, 840)
    else:
        y = np.tanh(band(raw, 270, 3200)*7.)
        y = y + .09*np.roll(y, 1410)
        y += .055*noise(y, 400, 3300)
        y = np.concatenate((.37*noise(time(.07), 700, 3900), y, .2*noise(time(.06), 900, 3300)))
    limit = {"final": 10, "module": 4.15}.get(key, 6)
    if len(y) > S*limit:
        raise ValueError(f"{key} exceeds cue by {len(y)/S-limit:.2f} s")
    print(key, round(len(y)/S, 2), text)
    save("voice_"+key, y)


if __name__ == '__main__':
    effects()
    lines = (out.parent/'source/lines.json').read_text()
    speakers = {"neighbor": "VOISINE", "reply": "VOISIN", "bulletin": "RADIO À PILES"}
    (out.parent/'lines.gd').write_text('extends RefCounted\n\n# Généré par source/sound.py\nconst TEXT := '
                                       + lines + 'const SPEAKER := '
                                       + json.dumps(speakers, ensure_ascii=False) + '\n')
    # Conserver la séquence de synthèse des sons déjà distribués.
    original, tutorial = {}, {}
    for key, text in json.loads(lines).items():
        group = tutorial if key.startswith("learn") or key in ("countdown", "handoff") else original
        group[key] = text
    for key, text in original.items():
        radio(key, text)
    street()
    dry()
    for key, text in tutorial.items():
        radio(key, text)
