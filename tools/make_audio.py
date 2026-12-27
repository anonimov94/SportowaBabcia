"""Synthesises every sound and tune of the game into game/audio. Needs numpy.

    python tools/make_audio.py

All material is original: oscillators, noise and the note patterns below.
"""
import wave
from pathlib import Path

import numpy as np

RATE = 22050
OUT = Path(__file__).resolve().parent.parent / "game" / "audio"
rng = np.random.default_rng(73)


def t(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def noise(seconds):
    return rng.uniform(-1, 1, int(seconds * RATE))


def env(n, attack=0.004, decay=0.2, power=1.0):
    x = np.arange(n) / RATE
    return np.minimum(1, x / max(attack, 1e-4)) * np.exp(-x / decay) ** power


def lowpass(x, cutoff):
    """One-pole pair, run in the frequency domain to stay fast."""
    f = np.fft.rfftfreq(len(x), 1 / RATE)
    return np.fft.irfft(np.fft.rfft(x) / (1 + (f / cutoff) ** 2), len(x))


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def band(x, low, high):
    return highpass(lowpass(x, high), low)


def sweep(start, end, seconds, shape=1.0):
    x = np.linspace(0, 1, int(seconds * RATE)) ** shape
    return np.sin(2 * np.pi * np.cumsum(start + (end - start) * x) / RATE)


def saw(freq, seconds):
    x = t(seconds) * freq
    return 2 * (x % 1) - 1


def square(freq, seconds, duty=0.5):
    return np.where((t(seconds) * freq) % 1 < duty, 1.0, -1.0)


def mix(*parts):
    out = np.zeros(max(int(at * RATE) + len(x) for at, x in parts))
    for at, x in parts:
        i = int(at * RATE)
        out[i:i + len(x)] += x
    return out


def write(name, x, peak=0.8):
    x = np.asarray(x, dtype=float)
    fade = min(len(x) // 4, 90)
    if not name.startswith("music"):
        x[-fade:] *= np.linspace(1, 0, fade)
    x = x / max(1e-9, np.abs(x).max()) * peak
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((x * 32767).astype("<i2").tobytes())


def ring(freqs, seconds, decay):
    return sum(np.sin(2 * np.pi * f * t(seconds)) * np.exp(-t(seconds) / (decay / (1 + i * 0.6)))
               for i, f in enumerate(freqs))


# --- Effects ----------------------------------------------------------------

def whoosh(seconds, low, high):
    x = noise(seconds)
    n = len(x)
    out = np.zeros(n)
    for i, centre in enumerate(np.linspace(low, high, 6)):
        window = np.exp(-((np.linspace(0, 1, n) - (i + 0.5) / 6) / 0.13) ** 2)
        out += band(x, centre * 0.6, centre * 1.5) * window
    return out


def effects():
    write("whoosh_bag", whoosh(0.24, 350, 1100), 0.55)
    write("whoosh_cane", whoosh(0.2, 900, 3200), 0.5)
    thud = sweep(150, 48, 0.24, 0.5) * env(int(0.24 * RATE), decay=0.07)
    slap = band(noise(0.09), 500, 2600) * env(int(0.09 * RATE), decay=0.02)
    coins = ring([3100, 4170, 5230], 0.12, 0.03) * 0.12
    write("hit_bag", mix((0, thud * 1.2), (0, slap * 0.9), (0.012, coins)))
    crack = ring([620, 1130, 1710], 0.16, 0.035) + highpass(noise(0.16), 1500) * env(int(0.16 * RATE), decay=0.012)
    write("hit_cane", mix((0, crack * 0.8), (0, thud * 0.8)))
    write("block", mix((0, ring([410, 690, 1240], 0.22, 0.05)), (0, slap * 0.6)), 0.6)
    write("parry", mix((0, ring([1320, 1980, 2970, 3960], 0.7, 0.24)), (0, slap * 0.6)), 0.7)
    grunt = lowpass(saw(190, 0.2) * np.linspace(1, 0.6, int(0.2 * RATE)), 900) * env(int(0.2 * RATE), 0.01, 0.08)
    write("hurt", mix((0, thud), (0.01, grunt * 0.8), (0, slap * 0.5)))
    write("dodge", whoosh(0.3, 250, 700), 0.45)
    write("step", mix((0, lowpass(noise(0.07), 700) * env(int(0.07 * RATE), decay=0.016)),
                      (0, sweep(120, 70, 0.06) * env(int(0.06 * RATE), decay=0.02) * 0.6)), 0.6)
    write("swap", mix((0, band(noise(0.08), 900, 3000) * env(int(0.08 * RATE), decay=0.02)),
                      (0.07, ring([880, 1330], 0.12, 0.03) * 0.5)), 0.5)
    write("tired", mix((0, band(noise(0.22), 500, 1500) * np.hanning(int(0.22 * RATE))),
                       (0.26, band(noise(0.22), 350, 1100) * np.hanning(int(0.22 * RATE)))), 0.45)
    write("warn", mix((0, square(740, 0.07) * 0.5), (0.08, square(990, 0.1) * 0.5)), 0.35)
    # Bright and short, so it cuts through the fight without being loud.
    write("cue", ring([2637, 3951, 5274], 0.3, 0.09), 0.5)
    write("boss_warn", mix((0, lowpass(saw(98, 0.5), 800) * env(int(0.5 * RATE), 0.05, 0.3)),
                           (0.0, square(392, 0.12) * 0.3), (0.16, square(392, 0.12) * 0.3), (0.32, square(523, 0.2) * 0.3)), 0.7)
    write("charge", mix(*[(i * 0.13, sweep(95, 45, 0.12) * env(int(0.12 * RATE), decay=0.05)) for i in range(7)],
                        (0, lowpass(noise(0.95), 380) * np.linspace(0.2, 1, int(0.95 * RATE)) * 0.7)))
    metal = ring([176, 297, 431, 688, 1012, 1530], 1.1, 0.4)
    write("crash", mix((0, metal * 0.5), (0, sweep(130, 32, 0.5, 0.4) * env(int(0.5 * RATE), decay=0.16) * 1.6),
                       (0, noise(0.4) * env(int(0.4 * RATE), decay=0.07))), 0.95)
    write("fall", mix((0, thud * 1.2), (0.13, thud * 0.6), (0, lowpass(noise(0.2), 900) * env(int(0.2 * RATE), decay=0.05) * 0.7)))
    write("bell", mix((0, ring([2093, 4190, 5600], 0.6, 0.2)), (0.17, ring([1760, 3520, 4710], 0.8, 0.26))), 0.45)
    write("till", mix((0, slap * 0.7), (0.06, ring([1568, 3136, 4704], 0.7, 0.24)), (0.13, ring([2093, 4186], 0.7, 0.26)),
                      (0.22, highpass(noise(0.12), 2500) * env(int(0.12 * RATE), decay=0.04) * 0.4)), 0.55)
    write("shutter", mix(*[(i * 0.055, band(noise(0.05), 500, 2400) * env(int(0.05 * RATE), decay=0.014)) for i in range(17)],
                         (0.95, thud * 1.4)), 0.65)
    write("zip", band(noise(0.5), 1400, 5200) * (0.5 + 0.5 * np.sign(sweep(45, 130, 0.5))) * np.hanning(int(0.5 * RATE)), 0.45)
    creak = lowpass(saw(1, 0.7), 5000) * 0
    phase = np.cumsum(260 + 90 * np.sin(2 * np.pi * 3.1 * t(0.7)) + 160 * t(0.7)) / RATE
    creak = band((2 * (phase % 1) - 1), 400, 1900) * np.hanning(len(phase))
    write("gate", mix((0, creak * 0.6), (0.7, metal[:int(0.5 * RATE)] * 0.3), (0.7, thud)), 0.6)
    gulp = [(i * 0.24, sweep(230, 520, 0.12) * np.hanning(int(0.12 * RATE))) for i in range(3)]
    write("soup", mix(*gulp, *[(0.8 + i * 0.09, ring([523 * 2 ** (s / 12)], 0.5, 0.18)) for i, s in enumerate([0, 4, 7, 12])]), 0.6)
    brass = lambda f, s: lowpass(saw(f, s) + saw(f * 1.005, s), 2200) * env(int(s * RATE), 0.02, s * 0.7)
    write("victory", mix(*[(at, brass(262 * 2 ** (s / 12), d)) for at, s, d in
                           [(0, 0, .2), (.16, 4, .2), (.32, 7, .2), (.48, 12, .8), (.48, 7, .8), (.48, 4, .8)]]), 0.65)
    write("defeat", mix(*[(at, brass(196 * 2 ** (s / 12), d)) for at, s, d in
                          [(0, 0, .3), (.28, -1, .3), (.56, -2, .3), (.84, -5, 1.0)]]), 0.6)
    write("tick", ring([1250], 0.05, 0.012), 0.4)
    write("select", mix((0, ring([880], 0.08, 0.025)), (0.05, ring([1320], 0.12, 0.04))), 0.5)


# --- Music --------------------------------------------------------------------
# Quiet lounge jazz that stays behind the fight: electric piano, double bass,
# vibraphone and brushes. No raw saws or squares here, they tire the ear.

class Tune:
    """A loop on a grid of eighths with swing. Tails wrap around, so the seam is silent."""

    def __init__(self, bpm, bars, swing=0.0):
        self.step = 60 / bpm / 2
        self.swing = swing
        self.bars = bars
        self.length = int(round(bars * 8 * self.step * RATE))
        self.data = np.zeros(self.length)

    def add(self, bar, step, x, gain=1.0):
        late = self.swing * self.step * (step % 1 if step % 1 else step % 2)
        at = (bar * 8 + step) * self.step + late + rng.uniform(0, 0.007)
        index = (int(at * RATE) + np.arange(len(x))) % self.length
        np.add.at(self.data, index, x * gain * rng.uniform(0.88, 1.0))

    def room(self, wet=0.22, seconds=1.1):
        """A small room. The convolution is circular, so the loop stays seamless."""
        tail = lowpass(noise(seconds), 1800) * np.exp(-t(seconds) / 0.28)
        tail /= np.sqrt((tail ** 2).sum())
        padded = np.zeros(self.length)
        padded[:len(tail)] = tail
        echo = np.fft.irfft(np.fft.rfft(self.data) * np.fft.rfft(padded), self.length)
        return lowpass(self.data + wet * echo, 3800)


def hz(note):
    return 440 * 2 ** ((note - 69) / 12)


def shape(seconds, attack, decay, release=0.06):
    """Soft attack, natural decay and a release without a click."""
    x = t(seconds)
    return (0.5 - 0.5 * np.cos(np.pi * np.minimum(1, x / attack))) * np.exp(-x / decay) * np.minimum(1, (seconds - x) / release)


def piano(note, seconds, touch=0.5):
    """Electric piano: one soft FM pair with a slow tremolo."""
    x = t(seconds)
    f = hz(note)
    body = np.sin(2 * np.pi * f * x + touch * np.exp(-x / 0.35) * np.sin(2 * np.pi * f * x))
    return body * (1 + 0.1 * np.sin(2 * np.pi * 4.3 * x)) * shape(seconds, 0.012, 1.1)


def vibes(note, seconds=1.6):
    x = t(seconds)
    f = hz(note)
    bar = np.sin(2 * np.pi * f * x) + 0.12 * np.sin(2 * np.pi * 4 * f * x) * np.exp(-x / 0.08)
    return bar * (1 + 0.22 * np.sin(2 * np.pi * 5.1 * x)) * shape(seconds, 0.006, 0.7, 0.2)


def bass(note, seconds):
    x = t(seconds)
    f = hz(note) * (1 - 0.012 * np.exp(-x / 0.03))
    phase = 2 * np.pi * np.cumsum(f) / RATE
    return (np.sin(phase) + 0.4 * np.sin(2 * phase) * np.exp(-x / 0.25) + 0.15 * np.sin(3 * phase) * np.exp(-x / 0.12)) \
        * shape(seconds, 0.012, 0.65)


def brush(seconds=0.16):
    n = int(seconds * RATE)
    return band(noise(seconds), 900, 2600) * np.hanning(n) ** 1.5


def rim():
    return ring([610, 980], 0.09, 0.016)


def drum(low=52, seconds=0.3):
    return sweep(low * 1.7, low, seconds, 0.4) * shape(seconds, 0.006, 0.11)


def play(tune, chords, bass_line, comping, melody, long=1.6):
    """Bass notes are semitones over the root; chords are voiced in the middle register."""
    for bar in range(tune.bars):
        root, voicing = chords[bar % len(chords)]
        for step, interval, length in bass_line[bar % len(bass_line)]:
            tune.add(bar, step, bass(root + interval, length * tune.step), 0.3)
        for step, length in comping[bar % len(comping)]:
            for note in voicing:
                tune.add(bar, step, piano(note, length * tune.step + 0.1), 0.17)
        for step, note, touch in melody.get(bar, []):
            tune.add(bar, step, vibes(note, long), 0.36 * touch)


def day():
    """Lazy bossa nova for the shop, in F."""
    tune = Tune(116, 16)
    chords = [(41, [57, 60, 64, 67]), (41, [57, 60, 64, 67]), (43, [58, 62, 65, 69]), (36, [58, 62, 64, 69]),
              (45, [55, 60, 64, 67]), (38, [54, 60, 63, 66]), (43, [58, 62, 65, 69]), (36, [58, 61, 64, 69])]
    line = [(0, 0, 2.6), (3, 7, 1), (4, 7, 2.6), (7, 0, 1)]
    comping = [[(0, 1.5), (3, 1.2), (6, 1.6)], [(1, 1.2), (4, 1.4), (7, 1)]]
    melody = {1: [(2, 72, .8), (3, 74, .7), (5, 76, 1)], 2: [(1, 74, .9), (4, 70, .8)], 3: [(3, 69, .8), (6, 67, .7)],
              5: [(2, 66, .8), (4, 69, .8), (5, 72, 1)], 6: [(2, 70, .9)], 7: [(1, 69, .7), (4, 65, .8)],
              9: [(3, 76, .9), (5, 79, 1)], 10: [(0, 77, .8), (3, 74, .8)], 11: [(2, 72, .8), (5, 69, .7)],
              13: [(1, 72, .8), (3, 70, .7), (4, 69, .8)], 14: [(2, 65, .9), (5, 67, .8)], 15: [(2, 64, .8)]}
    play(tune, chords, [line], comping, melody)
    for bar in range(tune.bars):
        for step in range(8):
            tune.add(bar, step, brush(0.09), 0.1 if step % 2 == 0 else 0.06)
        for step in ((0, 3, 6) if bar % 2 == 0 else (2, 5)):
            tune.add(bar, step, rim(), 0.07)
        for step in (0, 4):
            tune.add(bar, step, drum(50), 0.12)
    return tune.room()


def night():
    """An empty yard: long chords, few notes, a detective's walk in E minor."""
    tune = Tune(76, 12, swing=0.3)
    chords = [(40, [55, 59, 62, 66]), (40, [55, 59, 62, 66]), (36, [55, 59, 64, 66]), (35, [57, 60, 63, 67]),
              (40, [55, 59, 62, 66]), (45, [55, 60, 64, 71]), (42, [57, 60, 64, 69]), (35, [57, 60, 63, 66])]
    lines = [[(0, 0, 2.2), (2, 7, 1.8), (4, 10, 1.8), (6, 7, 1.8)], [(0, 0, 2.2), (2, 3, 1.8), (4, 5, 1.8), (6, 7, 1.8)],
             [(0, 0, 3.6), (4, 7, 2), (6, 4, 1.8)], [(0, 0, 3.6), (4, 7, 2.6), (7, 1, 1)]]
    melody = {1: [(3, 71, .8), (4, 74, .9)], 2: [(2, 71, .8)], 3: [(5, 66, .7)], 6: [(3, 69, .8), (4, 72, .9), (7, 71, .7)],
              7: [(4, 66, .8)], 9: [(3, 78, .7), (5, 74, .8)], 11: [(2, 67, .8), (4, 66, .7)]}
    play(tune, chords, lines, [[(0, 6)], [(1, 3), (5, 2)]], melody, 2.4)
    for bar in range(tune.bars):
        for step, gain in [(0, .07), (2, .13), (3, .05), (4, .07), (6, .13), (7, .05)]:
            tune.add(bar, step, brush(0.2), gain)
    return tune.room(0.32, 1.6)


def boss():
    """Janusz: the same band, more nervous. A stubborn bass figure and hand drums."""
    tune = Tune(126, 16)
    chords = [(40, [55, 59, 62, 66]), (40, [55, 59, 61, 66]), (43, [58, 62, 65, 69]), (42, [57, 60, 64, 69]),
              (40, [55, 59, 62, 66]), (40, [55, 59, 61, 66]), (36, [55, 58, 64, 66]), (35, [57, 60, 63, 67])]
    lines = [[(0, 0, 1.4), (2, 0, .9), (3, 3, 1.4), (5, 5, .9), (6, 6, .9), (7, 5, .9)],
             [(0, 0, 1.4), (2, 0, .9), (3, 3, 1.4), (5, 7, 1.4), (7, 10, .9)]]
    melody = {3: [(4, 69, .8), (5, 70, .7), (6, 71, .9)], 7: [(2, 66, .8), (4, 63, .9)],
              11: [(0, 74, .8), (2, 73, .8), (4, 69, .9)], 13: [(3, 71, .8), (6, 67, .7)], 15: [(1, 66, .8), (4, 69, .9), (6, 72, .9)]}
    play(tune, chords, lines, [[(1, 1), (4, 1)], [(3, 1.2), (7, 1)]], melody, 1.1)
    for bar in range(tune.bars):
        for step, low, gain in [(0, 50, .26), (3, 92, .2), (4, 50, .2), (6, 92, .2), (7, 118, .16)]:
            tune.add(bar, step, drum(low), gain)
        for step in range(8):
            tune.add(bar, step, brush(0.08), 0.13 if step % 4 == 2 else 0.06)
        if bar % 4 == 3:
            for step, low in [(5, 118), (5.5, 104), (6.5, 92)]:
                tune.add(bar, step, drum(low), 0.22)
    return tune.room(0.16)


def title():
    """The series theme: slow swing in D minor, bass first."""
    tune = Tune(92, 12, swing=0.3)
    chords = [(38, [53, 57, 60, 64]), (43, [53, 57, 59, 64]), (36, [52, 55, 59, 62]), (45, [55, 58, 61, 65]),
              (38, [53, 57, 60, 64]), (43, [53, 56, 59, 64]), (40, [55, 58, 62, 67]), (45, [55, 58, 61, 65])]
    lines = [[(0, 0, 1.8), (2, 3, 1.8), (4, 7, 1.8), (6, 5, 1.4), (7, 4, .8)], [(0, 0, 1.8), (2, 4, 1.8), (4, 7, 1.8), (6, 1, 1.8)]]
    melody = {0: [(4, 69, .8), (5, 72, .8)], 1: [(0, 71, .9), (3, 67, .8)], 2: [(4, 67, .8), (5, 71, .8), (6, 74, .9)], 3: [(2, 73, .8)],
              5: [(3, 74, .8), (4, 71, .8)], 6: [(2, 70, .8)], 7: [(1, 69, .8), (4, 64, .8)], 9: [(4, 65, .8), (6, 69, .9)], 11: [(1, 67, .8), (4, 65, .7)]}
    play(tune, chords, lines, [[(1, 2.4), (5, 1.6)], [(0, 2), (3, 2.6)]], melody, 2.0)
    for bar in range(tune.bars):
        for step, gain in [(0, .08), (2, .15), (3, .06), (4, .08), (6, .15), (7, .06)]:
            tune.add(bar, step, brush(0.18), gain)
    return tune.room(0.26, 1.4)


def late_effects():
    """Later additions. They come last, so the noise in older recordings stays the same."""
    thump = [(at, band(noise(0.16), low, low * 5) * env(int(0.16 * RATE), decay=0.035))
             for at, low in [(0, 130), (0.05, 210), (0.1, 170), (0.19, 260), (0.27, 190), (0.41, 230), (0.56, 160)]]
    write("boxes", mix(*[(at, x * (1.0 - at)) for at, x in thump],
                       (0, highpass(noise(0.5), 1800) * env(int(0.5 * RATE), decay=0.12) * 0.16)), 0.75)


def disco():
    """DJ Sebix through the wall of block B: 100 beats a minute, soft kick, a stubborn bass."""
    tune = Tune(100, 16)
    chords = [(45, [57, 60, 64, 67]), (45, [57, 60, 64, 69]), (41, [57, 60, 65, 69]), (43, [55, 59, 62, 67])]
    lines = [[(0, 0, .8), (1, 12, .6), (2, 0, .8), (3, 12, .6), (4, 0, .8), (5, 12, .6), (6, 7, .8), (7, 10, .6)]]
    melody = {2: [(0, 69, .8), (2, 72, .8), (4, 76, .9)], 3: [(0, 74, .8), (3, 71, .8)], 6: [(0, 69, .8), (2, 72, .8), (4, 77, .9)], 7: [(0, 74, .8), (4, 67, .8)],
              10: [(0, 76, .8), (2, 76, .7), (4, 72, .9)], 11: [(1, 71, .8), (4, 74, .8)], 14: [(0, 81, .7), (4, 76, .8)], 15: [(0, 74, .8), (2, 71, .8), (4, 69, .9)]}
    play(tune, chords, lines, [[(1, .7), (3, .7), (5, .7), (7, .7)]], melody, 1.0)
    for bar in range(tune.bars):
        for step in (0, 2, 4, 6):
            tune.add(bar, step, drum(46, 0.26), 0.5)
            tune.add(bar, step + 1, brush(0.07), 0.16)
        for step in (2, 6):
            tune.add(bar, step, rim(), 0.16)
    return tune.room(0.14)


def album_effects():
    """Sounds of the album: 1971, the allotments, the queue and the disco. Always at the end."""
    def bursts(count, spread, make):
        return mix(*[(rng.uniform(0, spread), make() * rng.uniform(0.3, 1.0)) for _ in range(count)])

    write("wheels", mix(*[(i * 0.085, band(noise(0.07), 500, 2600) * env(int(0.07 * RATE), decay=0.02) * (1.0 if i % 2 else 0.6)) for i in range(9)],
                        (0, band(noise(0.8), 180, 700) * env(int(0.8 * RATE), attack=0.1, decay=0.4) * 0.5),
                        (0.15, sweep(1500, 1720, 0.2) * env(int(0.2 * RATE), attack=0.05, decay=0.08) * 0.12)), 0.5)
    pea = 1 + 0.35 * np.sign(np.sin(2 * np.pi * 34 * t(0.55)))
    write("whistle", (np.sin(2 * np.pi * 2350 * t(0.55)) + 0.5 * np.sin(2 * np.pi * 2480 * t(0.55))) * pea * np.minimum(1, t(0.55) / 0.02), 0.5)
    write("splash", mix((0, band(noise(0.5), 300, 2600) * env(int(0.5 * RATE), attack=0.01, decay=0.14)),
                        (0.05, sweep(420, 130, 0.18) * env(int(0.18 * RATE), decay=0.06) * 0.6),
                        *[(rng.uniform(0.12, 0.42), sweep(700, 1300, 0.05) * env(int(0.05 * RATE), decay=0.02) * 0.2) for _ in range(9)]), 0.7)
    write("spray", band(noise(2.2), 900, 4200) * np.minimum(1, t(2.2) / 0.12) * np.minimum(1, (2.2 - t(2.2)) / 0.4) * (0.75 + 0.25 * np.sin(2 * np.pi * 9 * t(2.2))), 0.42)
    clap = lambda: band(noise(0.05), 800, 3000) * env(int(0.05 * RATE), decay=0.012)
    swell = np.minimum(1, t(1.9) / 0.25) * np.minimum(1, (1.9 - t(1.9)) / 0.9)
    crowd = sum(band(noise(1.9), f * 0.9, f * 1.12) * g for f, g in [(520, 1.0), (760, 0.8), (1150, 0.5)]) * swell
    write("cheer", mix((0, crowd / np.abs(crowd).max()), (0.1, bursts(150, 1.6, clap) * 0.35)), 0.6)
    write("boom", mix((0, sweep(120, 42, 0.5, 0.5) * env(int(0.5 * RATE), decay=0.18)),
                      (0, band(noise(0.35), 150, 1200) * env(int(0.35 * RATE), decay=0.07) * 0.6)), 0.85)
    write("scratch", mix((0, band(noise(0.32), 600, 2400) * np.abs(np.sin(2 * np.pi * 7 * t(0.32)))),
                         (0, sweep(300, 900, 0.32) * np.abs(np.sin(2 * np.pi * 7 * t(0.32))) * 0.4)), 0.5)
    data = disco()
    data *= 10 ** (-27 / 20) / np.sqrt((data ** 2).mean())
    write("music_disco", data, np.abs(data).max())


def market_effects():
    """The night train behind the market. After everything else, so older sounds stay the same."""
    n = int(4.6 * RATE)
    swell = np.minimum(1, t(4.6) / 0.9) * np.minimum(1, (4.6 - t(4.6)) / 1.5)
    clack = lambda: mix((0, band(noise(0.09), 260, 1500) * env(int(0.09 * RATE), decay=0.022)), (0.085, band(noise(0.09), 220, 1200) * env(int(0.09 * RATE), decay=0.02) * 0.8))
    wheels = mix((0, np.zeros(n)), *[(0.25 + i * 0.36, clack()) for i in range(11)])[:n]
    write("train", (band(noise(4.6), 45, 240) * (0.8 + 0.2 * np.sin(2 * np.pi * 5.5 * t(4.6))) * 1.4 + band(noise(4.6), 700, 1900) * 0.12 + wheels * 0.7) * swell, 0.7)
    horn = sum(np.sin(2 * np.pi * f * t(0.95) + 0.6 * np.sin(2 * np.pi * f * t(0.95))) * g for f, g in [(311, 1.0), (392, 0.8), (466, 0.45)])
    write("horn", lowpass(horn, 2200) * np.minimum(1, t(0.95) / 0.06) * np.minimum(1, (0.95 - t(0.95)) / 0.3), 0.45)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    effects()
    for name, build in {"menu": title, "day": day, "night": night, "boss": boss}.items():
        data = build()
        data *= 10 ** (-27 / 20) / np.sqrt((data ** 2).mean())  # The same loudness for every tune.
        write(f"music_{name}", data, np.abs(data).max())
    late_effects()
    album_effects()
    market_effects()
    files = sorted(OUT.glob("*.wav"))
    print(f"{len(files)} files, {sum(f.stat().st_size for f in files) / 1e6:.1f} MB")
