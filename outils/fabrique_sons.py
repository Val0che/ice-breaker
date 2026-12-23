"""Fabrique tous les sons du jeu par calcul (aucun enregistrement extérieur).
Lancer : python3 outils/fabrique_sons.py   (demande numpy et scipy)"""
import os, wave
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve

SR = 44100
H = np.random.default_rng(7)
DEST = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sons")

def temps(d): return np.arange(int(SR * d)) / SR
def bruit(d): return H.uniform(-1, 1, int(SR * d))
def filtre(x, f, genre): return sosfilt(butter(2, f, genre, fs=SR, output="sos"), x)
def pose(base, son, t, v=1.0):
    i = int(t * SR); n = min(len(son), len(base) - i)
    if n > 0: base[i:i + n] += son[:n] * v

def verre(f, d, partiels=7):
    """Résonance de glace : des notes qui ne tombent pas « juste » et meurent vite."""
    t = temps(d); s = np.zeros_like(t)
    for k in range(partiels):
        r = [1, 1.59, 2.14, 2.83, 3.67, 4.51, 5.9][k] * H.uniform(.985, 1.015)
        if f * r > 16000: break
        s += np.sin(2 * np.pi * f * r * t + H.uniform(0, 6)) * np.exp(-t * (7 + 9 * k) / d * .6) / (1 + k * .55)
    return s * np.minimum(1, t / .0006)

def coup_sourd(f0, f1, d):
    t = temps(d); f = f1 + (f0 - f1) * np.exp(-t * 28)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 5.5 / d)

def craquements(d, n, etale=.5):
    """Grappe de petits claquements secs : la glace qui se fend."""
    s = np.zeros(int(SR * (d + .06)))
    for _ in range(n):
        t0 = min(H.exponential(d * etale), d)
        c = bruit(.03) * np.exp(-temps(.03) * H.uniform(180, 700))
        c = filtre(c, H.uniform(1200, 5200), "highpass")
        pose(s, c, t0, H.uniform(.25, 1) * np.exp(-t0 / d))
    return s

_t = temps(1.1)
_rev = filtre(bruit(1.1) * np.exp(-_t * 6.5), [350, 6500], "bandpass")
_rev[:int(.012 * SR)] = 0
_rev /= np.sqrt((_rev ** 2).sum())
def espace(x, v=.16, queue=.7):
    """Petite réverbération de vallée gelée."""
    x = np.concatenate([x, np.zeros(int(queue * SR))])
    return x + fftconvolve(x, _rev)[:len(x)] * v

def ecrit(nom, x, crete=.89, stereo=False):
    """N'écrase pas un son déjà fait. Pour le refaire, supprimer son fichier d'abord."""
    if os.path.exists(os.path.join(DEST, nom + ".wav")): return
    x = np.tanh(x / np.abs(x).max() * 1.35); x = x / np.abs(x).max() * crete
    if not stereo:
        n = int(.01 * SR); x[-n:] *= np.linspace(1, 0, n)
    with wave.open(os.path.join(DEST, nom + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())

# Coups : claquement de l'acier + corps grave + résonance de la glace + craquements
for i in range(4):
    s = np.zeros(int(.42 * SR))
    pose(s, filtre(bruit(.012) * np.exp(-temps(.012) * 380), 1800, "highpass"), 0, 1.5)
    pose(s, coup_sourd(260, 95, .16), 0, 1.25)
    pose(s, filtre(bruit(.07) * np.exp(-temps(.07) * 60), [300, 1500], "bandpass"), 0, 1.3)
    pose(s, verre(H.uniform(880, 1080), .2), .001, .3)
    pose(s, craquements(.16, 16), .008, .8)
    ecrit(f"coup_{i + 1}", espace(s))

# Coup critique : plus grave, plus long, avec un tintement clair
s = np.zeros(int(.7 * SR))
pose(s, filtre(bruit(.02) * np.exp(-temps(.02) * 260), 1500, "highpass"), 0, 1.6)
pose(s, coup_sourd(330, 62, .34), 0, 1.7)
pose(s, verre(1320, .55), .002, .4); pose(s, verre(1980, .5), .03, .25)
pose(s, craquements(.32, 46), .01, 1.0)
ecrit("critique", espace(s, .22))

# Un morceau se détache
for i in range(3):
    s = np.zeros(int(.5 * SR))
    pose(s, craquements(.2, 34, .35), 0, 1.3)
    pose(s, coup_sourd(170, 80, .14), .02, .8)
    for k in range(5): pose(s, verre(H.uniform(1500, 3400), H.uniform(.08, .2)), H.uniform(.01, .16), .2)
    ecrit(f"morceau_{i + 1}", espace(s))

# Le bloc éclate
for i in range(2):
    s = np.zeros(int(1.5 * SR))
    pose(s, filtre(bruit(.03) * np.exp(-temps(.03) * 130), 900, "highpass"), 0, 1.7)
    pose(s, coup_sourd(210, 40, .6), 0, 2.3)
    pose(s, filtre(bruit(.35) * np.exp(-temps(.35) * 13), [160, 1800], "bandpass"), 0, 1.7)
    pose(s, craquements(.55, 150, .3), 0, 1.3)
    for k in range(34):
        t0 = min(H.exponential(.2), 1.2)
        pose(s, verre(H.uniform(1300, 5200), H.uniform(.08, .32), 5), t0, .3 * np.exp(-t0 * 1.6))
    ecrit(f"casse_{i + 1}", espace(s, .26, .9), .95)

# Pièces : tintement doré, accordé pour que le jeu puisse monter la gamme
def piece(f, d=.5):
    t = temps(d)
    s = sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * k) for r, a, k in
            [(1, 1, 9), (2.0, .35, 13), (2.76, .5, 17), (5.4, .28, 30), (8.93, .12, 48)])
    return s * np.minimum(1, t / .0008)
s = np.zeros(int(.6 * SR)); pose(s, piece(1046.5), 0, .55); pose(s, piece(1568), .055, 1)
ecrit("piece", espace(s, .1, .3), .7)
for i in range(3):
    s = np.zeros(int(.3 * SR)); pose(s, piece(H.uniform(2100, 2900), .22), 0, 1); pose(s, piece(H.uniform(3000, 3900), .15), .012, .5)
    ecrit(f"tinte_{i + 1}", s, .55)

# Le piolet fend l'air
t = temps(.16); s = filtre(bruit(.16), [500, 2600], "bandpass") * np.sin(np.pi * t / .16) ** 3
ecrit("souffle", s, .5)

# Un nouveau bloc tombe dans la neige
s = np.zeros(int(.8 * SR))
pose(s, coup_sourd(120, 38, .5), 0, 2.2)
pose(s, filtre(bruit(.3) * np.exp(-temps(.3) * 14), 750, "lowpass"), 0, 2)
pose(s, craquements(.2, 20), .02, .35); pose(s, verre(620, .3), .004, .22)
ecrit("arrivee", espace(s, .2))

# Vent : boucle sans couture de 9 s
n = 9 * SR; spec = np.fft.rfft(H.normal(size=n)); f = np.fft.rfftfreq(n, 1 / SR)
def bande(c, l): return np.fft.irfft(spec * np.exp(-((np.log(np.maximum(f, 1)) - np.log(c)) / l) ** 2), n)
x = np.arange(n) / n * 2 * np.pi
v = lambda *p: .55 + .45 * np.sin(p[0] * x + p[1]) * np.sin(p[2] * x + p[3])
def norme(a): return a / a.std()
s = norme(bande(170, .7)) + norme(bande(420, .28)) * v(2, 0, 3, 1) * .7 + norme(bande(900, .16)) * v(3, 2, 1, 4) * .22
ecrit("vent", s, .5, stereo=True)

# Manche : fin ou record battu, nouveau record, plus d'énergie
def carillon(notes, ecart, d=.9):
    s = np.zeros(int((ecart * len(notes) + d) * SR))
    for k, f in enumerate(notes): pose(s, piece(f, d), k * ecart, .8); pose(s, piece(f / 2, d), k * ecart, .4)
    return s
ecrit("carillon", espace(carillon([784, 988, 1175], .07, .6), .2), .7)
ecrit("gagne", espace(carillon([523, 659, 784, 1047, 1319], .1, 1.2), .25), .75)
t = temps(1.4); s = np.zeros_like(t)
for f, v in [(220, 1), (261.6, .7), (329.6, .5)]:
    s += v * np.sin(2 * np.pi * np.cumsum(f * (1 - .16 * t / 1.4)) / SR) * np.exp(-t * 2.6) * np.minimum(1, t / .02)
pose(s, filtre(bruit(1.2), [300, 900], "bandpass") * np.sin(np.pi * temps(1.2) / 1.2) ** 2, .1, .9)
ecrit("froid", espace(s, .3), .6)

# Feu de bois : un souffle grave et des craquements, en boucle de 7 s
n = 7 * SR; spec = np.fft.rfft(H.normal(size=n)); f = np.fft.rfftfreq(n, 1 / SR)
x = np.arange(n) / n * 2 * np.pi
onde = lambda a, b, c: .6 + .4 * np.sin(a * x + b) * np.sin(c * x)
s = norme(bande(130, .6)) * .5 * onde(5, 0, 7) + norme(bande(500, .5)) * .16 * onde(9, 2, 4)
for _ in range(75):
    d = H.uniform(.004, .03); c = bruit(d) * np.exp(-temps(d) * 5 / d)
    c = filtre(c, H.uniform(700, 3500), "highpass") * H.uniform(.4, 1) ** 3 * 7
    i = H.integers(0, n - len(c)); s[i:i + len(c)] += c
ecrit("feu", s, .6, stereo=True)

# Maillet en caoutchouc : un choc mat, court et discret. Pas de note qui dure, car on l'entend des centaines de fois
for i in range(4):
    s = np.zeros(int(.16 * SR))
    pose(s, coup_sourd(H.uniform(135, 155), 68, .09), 0, 1.0)
    pose(s, filtre(bruit(.05) * np.exp(-temps(.05) * 110), [180, 850], "bandpass"), 0, 1.3)
    pose(s, craquements(.05, 5), .004, .12)
    ecrit(f"maillet_{i + 1}", espace(s, .05, .12), .55)

# Marteau : claquement sec, acier qui tinte, et la glace qui se fend franchement
for i in range(4):
    s = np.zeros(int(.6 * SR))
    pose(s, filtre(bruit(.008) * np.exp(-temps(.008) * 500), 2200, "highpass"), 0, 2.2)
    pose(s, coup_sourd(230, 58, .24), 0, 1.7)
    pose(s, filtre(bruit(.05) * np.exp(-temps(.05) * 90), [400, 2200], "bandpass"), 0, 1.5)
    t = temps(.4); f = H.uniform(2050, 2250)
    acier = sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * k) for r, a, k in [(1, 1, 16), (1.47, .6, 22), (2.32, .45, 34)])
    pose(s, acier * np.minimum(1, t / .0004), 0, .22)
    pose(s, craquements(.26, 38), .012, 1.15)
    ecrit(f"marteau_{i + 1}", espace(s, .18))

H = np.random.default_rng(21)
# Masse : un choc très grave et lourd, puis la glace qui cède
for i in range(4):
    s = np.zeros(int(.7 * SR))
    pose(s, filtre(bruit(.012) * np.exp(-temps(.012) * 300), 1200, "highpass"), 0, .9)
    pose(s, coup_sourd(H.uniform(165, 185), 36, .42), 0, 2.4)
    pose(s, filtre(bruit(.12) * np.exp(-temps(.12) * 38), [120, 1100], "bandpass"), 0, 1.7)
    pose(s, craquements(.3, 44), .03, .75)
    ecrit(f"masse_{i + 1}", espace(s, .16, .5), .9)

# Marteau-piqueur : un petit « tac » mat et très court, huit fois par seconde. Discret, car il ne s'arrête jamais
for i in range(4):
    s = np.zeros(int(.09 * SR))
    pose(s, coup_sourd(H.uniform(118, 128), 70, .07), 0, 1.0)
    pose(s, filtre(bruit(.035) * np.exp(-temps(.035) * 150), [300, 1500], "bandpass"), 0, 1.0)
    pose(s, craquements(.03, 4), .003, .16)
    ecrit(f"piqueur_{i + 1}", espace(s, .04, .06), .42)
print("Sons écrits.")
