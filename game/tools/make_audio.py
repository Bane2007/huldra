"""Synthesize every sound for Where the Road Was. Run: python game/tools/make_audio.py"""
import os, wave
import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "audio")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)


def t(sec):
    return np.arange(int(sec * SR)) / SR


def lp(x, a):  # one-pole low-pass, a in (0,1): smaller = darker
    y = np.empty_like(x); acc = 0.0
    for i, v in enumerate(x):
        acc += a * (v - acc); y[i] = acc
    return y


def lp_fast(x, a, passes=1):
    # vectorised-ish IIR via scipy-free trick: chunked loop is fine at 22k
    for _ in range(passes):
        x = lp(x, a)
    return x


def hp(x, a):
    return x - lp(x, a)


def env(n, att, rel):
    e = np.ones(n)
    a = int(att * SR); r = int(rel * SR)
    if a: e[:a] = np.linspace(0, 1, a)
    if r: e[-r:] *= np.linspace(1, 0, r)
    return e


def norm(x, peak=0.8):
    m = np.max(np.abs(x)) or 1
    return x / m * peak


def save(name, x, stereo=None):
    if stereo is None:
        data = np.clip(x, -1, 1)
        ch = 1
    else:
        data = np.clip(np.stack([x * stereo[0], x * stereo[1]], 1).ravel(), -1, 1)
        ch = 2
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(ch); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((data * 32767).astype(np.int16).tobytes())


def loopify(x, fade=0.5):
    f = int(fade * SR)
    head = x[:f].copy()
    x = x[f:]
    x[-f:] = x[-f:] * np.linspace(1, 0, f) + head * np.linspace(0, 1, f)
    return x


def noise(sec):
    return rng.uniform(-1, 1, int(sec * SR))


# ---------- rain ----------
def rain(sec, density, bright):
    base = lp_fast(noise(sec), bright, 2)
    base = hp(base, 0.01)
    drops = np.zeros(int(sec * SR))
    for _ in range(int(sec * density)):
        i = rng.integers(0, len(drops) - 400)
        n = rng.integers(60, 300)
        drops[i:i + n] += rng.uniform(0.2, 1) * np.exp(-np.arange(n) / (n / 5)) * rng.uniform(-1, 1, n)
    return loopify(norm(base, 0.5) + norm(lp(drops, 0.5), 0.35))

save("rain_light", norm(rain(10, 60, 0.25), 0.45))
save("rain_heavy", norm(rain(10, 400, 0.45), 0.7))

# ---------- tinnitus ring ----------
x = t(8)
ring = np.sin(2 * np.pi * 6200 * x) * (0.7 + 0.3 * np.sin(2 * np.pi * 0.3 * x))
ring += 0.3 * np.sin(2 * np.pi * 6230 * x)
save("ring", loopify(norm(ring, 0.35)))

# ---------- phone ring: 3 rings, last cut short, dies out ----------
def phone_burst(sec):
    x = t(sec)
    s = np.sin(2 * np.pi * 440 * x) + np.sin(2 * np.pi * 480 * x)
    s *= (np.sin(2 * np.pi * 20 * x) > 0) * 1.0  # bell warble
    s = lp(s, 0.35)
    return s * env(len(x), 0.01, 0.05)

seq = []
for i, dur in enumerate([2.0, 2.0, 0.7]):
    seq.append(phone_burst(dur)); seq.append(np.zeros(int(2.5 * SR)) if i < 2 else np.zeros(int(1.5 * SR)))
ph = np.concatenate(seq)
ph *= np.linspace(1, 0.35, len(ph))  # dies out
ph = ph + 0.25 * np.concatenate([np.zeros(int(0.08 * SR)), ph[:-int(0.08 * SR)]])  # room echo
save("phone", norm(ph, 0.6))

# ---------- whispers ----------
def whisper(sec):
    n = noise(sec)
    n = hp(lp_fast(n, 0.5), 0.15)
    x = t(sec)
    syll = np.clip(np.sin(2 * np.pi * rng.uniform(3, 5) * x + 3 * np.sin(2 * np.pi * 0.7 * x)), 0, 1) ** 2
    return norm(n * syll * env(len(x), 0.3, 0.6), 0.5)

w = whisper(4)
save("whisper_r", w, (0.15, 1.0))
save("whisper_l", whisper(4), (1.0, 0.15))
save("whisper_lr", norm(whisper(6) + whisper(6), 0.6), (1.0, 1.0))

# ---------- impacts ----------
def thud(freq, sec, nz=0.3):
    x = t(sec)
    f = freq * (1 + 1.5 * np.exp(-x * 30))
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x * 9)
    s += nz * lp(noise(sec), 0.3) * np.exp(-x * 40)
    return s

save("knock", norm(np.concatenate([thud(90, 0.25, 0.6), np.zeros(int(0.12 * SR)), thud(85, 0.35, 0.6)]), 0.9))
save("slam", norm(thud(50, 1.2, 0.8) + 0.4 * lp(noise(1.2), 0.1) * np.exp(-t(1.2) * 3), 0.9))
save("hit", norm(thud(60, 0.6, 1.0), 0.9))  # smash-text hit
crunch = lp(noise(0.5), 0.6) * np.exp(-t(0.5) * 12) * (rng.uniform(0, 1, int(0.5 * SR)) > 0.6)
save("hammer", norm(thud(70, 0.8, 0.9) + np.pad(crunch, (0, int(0.3 * SR))) * 0.8, 0.95))

# ---------- creak ----------
x = t(1.6)
f = 90 + 40 * np.sin(2 * np.pi * 0.9 * x) + 15 * rng.standard_normal(len(x)).cumsum() / 300
saw = ((np.cumsum(f) / SR) % 1) * 2 - 1
save("creak", norm(lp(saw, 0.2) * env(len(x), 0.1, 0.4) * (0.6 + 0.4 * (rng.uniform(0, 1, len(x)) > 0.5)), 0.6))

# ---------- tyre screech + crash ----------
x = t(1.8)
scr = np.sin(2 * np.pi * np.cumsum(1800 + 400 * np.sin(2 * np.pi * 7 * x)) / SR) * 0.4 + hp(noise(1.8), 0.3) * 0.6
scr *= env(len(x), 0.05, 0.1)
cr = thud(40, 2.0, 1.0) + lp(noise(2.0), 0.4) * np.exp(-t(2.0) * 2.5) * 0.8
glass = np.zeros(int(2.0 * SR))
for _ in range(30):
    i = rng.integers(int(0.1 * SR), int(1.6 * SR)); n = 500
    glass[i:i + n] += np.sin(2 * np.pi * rng.uniform(3000, 7000) * t(n / SR)) * np.exp(-np.arange(n) / 80) * 0.3
save("crash", norm(np.concatenate([scr, cr + glass]), 0.95))

# ---------- screams ----------
def scream(sec, base, cut=None):
    x = t(sec)
    f = base * (1 + 0.15 * np.sin(2 * np.pi * 6 * x)) * (1 + 0.3 * np.sin(np.pi * x / sec))
    saw = ((np.cumsum(f) / SR) % 1) * 2 - 1
    s = lp(saw, 0.25) + 0.3 * hp(noise(sec), 0.2)
    s *= env(len(x), 0.04, 0.3)
    if cut:
        s[int(cut * SR):] = 0
    return norm(s, 0.8)

save("scream1", scream(1.4, 520))
save("scream2", scream(1.0, 430) * 0.7)
save("scream3", scream(1.2, 380, cut=0.45))

# ---------- heartbeat ----------
hb = np.concatenate([thud(45, 0.18, 0.1), np.zeros(int(0.12 * SR)), thud(40, 0.25, 0.1), np.zeros(int(0.6 * SR))])
save("heartbeat", norm(hb, 0.9))

# ---------- music beds ----------
x = t(12)
drone = sum(np.sin(2 * np.pi * f0 * x + p) for f0, p in [(55, 0), (55.4, 1), (82.4, 2), (110.7, 0.5)])
drone *= 0.7 + 0.3 * np.sin(2 * np.pi * 0.08 * x)
save("drone", loopify(norm(drone + 0.1 * lp(noise(12), 0.02), 0.45)))

tense = sum(np.sin(2 * np.pi * f0 * x) for f0 in (73.4, 77.8, 155.6, 164.8))
tense *= 0.5 + 0.5 * (np.sin(2 * np.pi * 1.6 * x) > 0.6)
save("tense", loopify(norm(lp(tense, 0.2) + 0.08 * hp(noise(12), 0.3) * np.sin(2 * np.pi * 0.25 * x), 0.5)))

x = t(6)
chord = sum(np.sin(2 * np.pi * f0 * x) * np.exp(-x * 0.4) for f0 in (130.8, 164.8, 196.0, 261.6))
save("resolve", norm(chord * env(len(x), 1.5, 2), 0.5))

x = t(10)
hum = sum(np.sin(2 * np.pi * f0 * x) for f0 in (30, 30.3, 45, 60.2)) + 0.4 * lp(noise(10), 0.01)
save("hum", loopify(norm(hum, 0.7)))

# ---------- warped jingle: "Brown. Beans. Best. Bought..." never resolves ----------
notes = [392, 330, 349, 294]
parts = []
for i, f0 in enumerate(notes):
    d = 0.7
    xx = t(d)
    fw = f0 * 0.62 * (1 + 0.02 * np.sin(2 * np.pi * 3 * xx))  # slowed, warbling tape
    s = np.sin(2 * np.pi * np.cumsum(fw) / SR) + 0.4 * np.sin(4 * np.pi * np.cumsum(fw) / SR)
    parts.append(s * env(len(xx), 0.02, 0.3)); parts.append(np.zeros(int(0.35 * SR)))
jg = np.concatenate(parts)
jg = lp(jg, 0.15) + 0.05 * noise(len(jg) / SR)
save("jingle", norm(jg, 0.5))

# ---------- foley ----------
save("step", norm(lp(noise(0.12), 0.3) * np.exp(-t(0.12) * 40), 0.4))
save("step_wood", norm(thud(140, 0.15, 0.5), 0.4))
x = t(0.6)
lighter = np.concatenate([hp(noise(0.03), 0.5) * 0.9, lp(noise(0.57), 0.2) * env(int(0.57 * SR), 0.05, 0.3) * 0.5])
save("lighter", norm(lighter, 0.6))
x = t(0.5)
can = np.sin(2 * np.pi * 2200 * x) * (rng.uniform(0, 1, len(x)) > 0.7) * np.exp(-x * 2) + 0.3 * hp(noise(0.5), 0.3)
save("can", norm(can, 0.4))
x = t(2)
scrape = hp(lp_fast(noise(2), 0.3), 0.05) * (0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 1.2 * x)))
save("scrape", loopify(norm(scrape, 0.45), 0.3))
save("click", norm(hp(noise(0.02), 0.5), 0.5))
save("fail", norm(np.sin(2 * np.pi * 110 * t(0.25)) * np.exp(-t(0.25) * 10), 0.5))
save("good", norm(np.sin(2 * np.pi * 330 * t(0.15)) * np.exp(-t(0.15) * 15), 0.4))

# ---------- scare kit ----------
x = t(1.3)
sting = sum(((np.cumsum(f0 * (1 + 0.04 * np.sin(2 * np.pi * 9 * x))) / SR) % 1 * 2 - 1) for f0 in (1210, 1290, 1850, 2400))
sting = lp(sting, 0.5) + 0.5 * hp(noise(1.3), 0.2)
save("stinger", norm(sting * np.exp(-x * 2.2) * env(len(x), 0.005, 0.2), 0.95))
x = t(2.5)
boom = np.sin(2 * np.pi * np.cumsum(32 + 60 * np.exp(-x * 6)) / SR) * np.exp(-x * 1.6) + 0.5 * lp(noise(2.5), 0.03) * np.exp(-x * 2)
save("boom", norm(boom, 0.95))
x = t(4.0)
cyc = np.sin(2 * np.pi * x / 2.0)
breath = lp_fast(noise(4.0), 0.25) * (np.abs(cyc) ** 1.5) * (0.6 + 0.4 * (cyc > 0))
save("breath", loopify(norm(breath, 0.5), 0.2))

# ---------- ethereal choir (formant "aah" pad, slow swell) ----------
x = t(14)
choir = np.zeros(len(x))
for f0, ph in [(220, 0), (277.2, 1.1), (329.6, 2.3), (440, 0.4), (219.2, 3.0)]:
    vib = 1 + 0.006 * np.sin(2 * np.pi * (4.5 + ph * 0.3) * x + ph)
    saw = ((np.cumsum(f0 * vib) / SR) % 1) * 2 - 1
    choir += saw
air = lp(choir, 0.12) - 0.6 * lp(choir, 0.03)          # crude formant band
choir = air * (0.6 + 0.4 * np.sin(2 * np.pi * 0.07 * x)) + 0.06 * hp(lp(noise(14), 0.3), 0.1)
save("choir", loopify(norm(choir, 0.5), 1.0))

# ---------- dialogue beeps (smooth sine, envelope) ----------
for name, f0 in [("beep_ezra", 210), ("beep_wade", 300), ("beep_june", 150), ("beep_sys", 520)]:
    x = t(0.05)
    save(name, norm(np.sin(2 * np.pi * f0 * x) * np.sin(np.pi * x / 0.05), 0.3))

print("ok", len(os.listdir(OUT)), "files in", os.path.abspath(OUT))
