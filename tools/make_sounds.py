#!/usr/bin/env python3
"""Cuts and layers the beta sounds from CC0 sources into art/sounds/.
Usage: make_sounds.py DOWNLOADS BATCH1 OUT   (DOWNLOADS: one folder per opengameart page, archives unpacked;
BATCH1: the animal picking batch; OUT: art/sounds). Sources and licences: docs/sound-credits.md."""
import os, subprocess, sys
import numpy as np

R = 44100
DL, B1, OUT = sys.argv[1:4]


def load(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(R), "-f", "f32le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).astype(float)


def filt(x, af):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-f", "f32le", "-ar", str(R), "-ac", "1", "-i", "-", "-af", af,
                          "-ar", str(R), "-f", "f32le", "-"], input=x.astype(np.float32).tobytes(),
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).astype(float)


def f(name):
    return os.path.join(DL, name)


def sfx2(n): return load(f("100-cc0-sfx-2/x/sfx100v2_%s.ogg" % n))
def bfh(n): return load(f("75-cc0-breaking-falling-hit-sfx/x/bfh1_%s.ogg" % n))
def rpg(n): return load(f("80-cc0-rpg-sfx/x/%s.ogg" % n))
def water(n): return load(f("40-cc0-water-splash-slime-sfx/x/%s.ogg" % n))
def steps(n): return load(f("different-steps-on-wood-stone-leaves-gravel-and-mud/x/%s.ogg" % n))
def fanto(n): return load(f("fantozzis-footsteps-grasssand-stone/x/Fantozzi-footsteps/flac/Fantozzi-%s.flac" % n))
def punch(n): return load(f("37-hitspunches/x/hits/hit%02d.mp3.flac" % n))
def block(n): return load(f("10-impactshield-blocks/x/impact.%d.ogg" % n))
def swish(n): return load(f("swishes-sound-pack/x/swishes/swish-%d.wav" % n))
def crunch(n): return load(f("7-eating-crunches/x/crunch.%d.ogg" % n))
def yell(n): return load(f("male-gruntyelling-sounds/x/yelling sounds/%s.wav" % n))
def ui(n): return load(f("interface-sounds/x/Audio/%s.ogg" % n))
def pick(n): return load(os.path.join(B1, n + ".wav"))


def trim(x, db=-40.0):
    if not len(x):
        return x
    th = np.abs(x).max() * 10 ** (db / 20)
    on = np.where(np.abs(x) > th)[0]
    return x[max(0, on[0] - 200):on[-1] + int(.04 * R)]


def fade(x, a=.003, b=.03):
    x = x.copy()
    i, o = min(int(a * R), len(x) // 2), min(int(b * R), len(x) // 2)
    x[:i] *= np.linspace(0, 1, i)
    x[len(x) - o:] *= np.linspace(1, 0, o)
    return x


def pitch(x, semis):
    r = 2 ** (semis / 12)
    return np.interp(np.arange(0, len(x) - 1, r), np.arange(len(x)), x)


def level(x, rms=-18.0, peak=-2.0):
    """Loudest 50 ms at `rms` dB, never peaking over `peak` dB."""
    n = int(.05 * R)
    top = max(np.sqrt((x[i:i + n] ** 2).mean()) for i in range(0, max(1, len(x) - n + 1), n // 2))
    g = min(10 ** (rms / 20) / max(top, 1e-6), 10 ** (peak / 20) / max(np.abs(x).max(), 1e-6))
    return x * g


def mix(*layers):
    """layers: (samples, gain_db, delay_s)."""
    parts = [(int(d * R), x * 10 ** (g / 20)) for x, g, d in layers]
    out = np.zeros(max(at + len(x) for at, x in parts))
    for at, x in parts:
        out[at:at + len(x)] += x
    return out


def n1(x):
    return x / max(np.abs(x).max(), 1e-6)


def segments(x, gap=.18, least=.12):
    h = 441
    e = np.array([np.abs(x[i:i + h]).max() for i in range(0, len(x), h)])
    on = np.where(e > e.max() * .06)[0]
    out = [[on[0], on[0]]]
    for j in on[1:]:
        if j - out[-1][1] > gap * 100:
            out.append([j, j])
        else:
            out[-1][1] = j
    return [x[max(0, a * h - 300):(b + 4) * h] for a, b in out if (b - a) / 100 >= least]


def save(name, x, rms=-18.0, hp=70, length=None, trimmed=True):
    x = filt(x, "highpass=f=%d" % hp)
    if trimmed:
        x = trim(x)
    if length:
        x = x[:int(length * R)]
    x = level(fade(x, .003, min(.08, len(x) / R / 3)), rms)
    path = os.path.join(OUT, name + ".wav")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "1", "-i", "-",
                    "-c:a", "pcm_s16le", path], input=x.astype(np.float32).tobytes(), check=True)


def loop(name, x, rms=-24.0, hp=60, cross=1.0):
    """The end is crossfaded into the start, so it runs round without a seam."""
    x = filt(x, "highpass=f=%d" % hp)
    c = int(cross * R)
    t = np.linspace(0, np.pi / 2, c)
    y = x[:-c].copy()
    y[:c] = y[:c] * np.sin(t) + x[-c:] * np.cos(t)
    y *= min(10 ** (rms / 20) / max(np.sqrt((y ** 2).mean()), 1e-6), .8 / max(np.abs(y).max(), 1e-6))
    path = os.path.join(OUT, "loop", name + ".ogg")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "1", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "4", path], input=y.astype(np.float32).tobytes(), check=True)


# --- animals: the recordings Biscu picked (29 Dec) ---
for name, take in {"hen_cluck": "hen_cluck_C", "hen_squawk_1": "hen_squawk_B", "hen_squawk_2": "hen_squawk_D",
                   "chick_1": "chick_peep_A", "chick_2": "chick_peep_B", "chick_3": "chick_peep_C",
                   "parrot_screech_1": "parrot_screech_A", "parrot_screech_2": "parrot_screech_B",
                   "parrot_chatter_1": "parrot_chatter_A", "parrot_chatter_2": "parrot_chatter_B",
                   "crab_scuttle": "crab_scuttle_A", "crab_snap": "crab_snap_G", "lizard_scurry": "lizard_scurry_B",
                   "hen_wings": "wings_A", "parrot_wings": "parrot_wings_A",
                   "gull_1": "gull_cry_A", "gull_2": "gull_cry_B"}.items():
    save("animals/" + name, pick(take), -18.0, hp=120, trimmed=False)

# --- steps ---
for i, n in enumerate(["SandL1", "SandR1", "SandL2", "SandR2"]):
    save("step/sand_%d" % i, fanto(n), -20, length=.45)
for i, n in enumerate(["StoneL1", "StoneR1", "StoneL2", "StoneR2"]):
    save("step/rock_%d" % i, fanto(n), -20, length=.4)
for i, x in enumerate([sfx2("footstep_01"), sfx2("footstep_02"), pitch(sfx2("footstep_01"), -1.5)]):
    save("step/grass_%d" % i, mix((n1(filt(x, "lowpass=f=4500")), 0, 0), (n1(steps("leaves0%d" % (1 + i % 2))), -14, 0)), -21)
for i, n in enumerate(["leaves01", "leaves02"]):
    save("step/forest_%d" % i, steps(n), -20)
save("step/forest_2", pitch(steps("leaves01"), -2), -20)
for i in range(1, 5):
    save("step/wood_%d" % i, sfx2("footstep_wood_0%d" % i), -20)
for i in range(1, 4):
    save("step/water_%d" % i, sfx2("footstep_wet_0%d" % i), -19)
for i, n in enumerate([3, 7, 11]):
    save("step/swim_%d" % i, mix((n1(water("splash_%02d" % n)), 0, 0)), -22, length=.8)

# --- work ---
for i in (1, 2, 3):
    save("work/mine_%d" % i, mix((n1(bfh("rock_hit_01")) if i == 1 else n1(rpg("item_stone_0%d" % i)), 0, 0),
                                 (n1(sfx2("metal_hit_0%d" % (1 + i % 2))), -16, 0), (n1(sfx2("stones_0%d" % i)), -12, .03)), -15)
    save("work/dig_%d" % i, mix((n1(steps("gravel")), 0, 0), (n1(pitch(fanto("SandL%d" % i), -3)), -3, .12)), -18)
    save("work/pull_%d" % i, mix((n1(pitch(steps("leaves0%d" % (1 + i % 2)), i - 2)), 0, 0),
                                 (n1(pitch(steps("leaves02"), -4)), -5, .14), (n1(rpg("item_wood_0%d" % i)), -15, .2)), -18)
    save("work/plank_%d" % i, bfh("wood_breaking_0%d" % i), -15, length=1.4)
    save("work/shell_%d" % i, mix((n1(pitch(bfh("wood_hit_0%d" % i), 4)), 0, 0), (n1(pitch(bfh("wood_breaking_04"), 6)), -8, .02)), -16, hp=200, length=.6)
save("work/bounce_1", pitch(bfh("wood_hit_01"), -3), -18, length=.5)
save("work/bounce_2", pitch(bfh("wood_hit_02"), -4), -18, length=.5)
save("work/rockfall", mix((n1(bfh("rock_breaking_01")), 0, 0), (n1(bfh("rock_falling_02")), -3, .15),
                          (n1(bfh("rock_falling_05")), -7, .5)), -14, hp=40)
save("work/creak", mix((n1(pitch(bfh("wood_breaking_02"), -5)), 0, 0), (n1(pitch(bfh("wood_breaking_01"), -7)), -4, .45)), -15, hp=50)
save("work/crash", mix((n1(filt(pitch(bfh("wood_falling_01"), -6), "lowpass=f=5000")), 0, 0),
                       (n1(filt(pitch(bfh("rock_falling_01"), -9), "lowpass=f=700")), -3, .02),
                       (n1(bfh("wood_breaking_03")), -6, .05), (n1(steps("leaves02")), -8, .1),
                       (n1(pitch(steps("leaves01"), -5)), -10, .3)), -12, hp=35)
save("work/splash_big", mix((n1(water("splash_01")), 0, 0), (n1(pitch(water("splash_05"), -5)), -2, .08)), -14, hp=40)
save("work/snare", mix((n1(pitch(bfh("wood_breaking_04"), 3)), 0, 0), (n1(swish(3)), -6, 0), (n1(rpg("item_wood_02")), -5, .1)), -15)
for i in (1, 2):
    save("work/can_%d" % i, mix(*[(n1(pitch(sfx2("metal_hit_0%d" % (1 + (i + k) % 2)), 3 + k)), -3 * (k % 2), .11 * k) for k in range(4)]), -16, hp=250)

# --- fire ---
fire = load(f("fireplace-sound-loop/fire.wav"))
loop("campfire", fire[:20 * R], -26)
loop("grassfire", mix((fire[2 * R:18 * R], 0, 0), (pitch(fire[8 * R:], 4)[:16 * R], -2, 0)), -22, hp=120)
crackle = load(f("fire-crackling/fire-1.wav"))
save("fire/catch", crackle, -18, length=1.2)
rng = np.random.default_rng(1)
hiss = filt(rng.standard_normal(int(1.1 * R)), "highpass=f=2500,lowpass=f=9000") * np.exp(-np.arange(int(1.1 * R)) / (.3 * R))
save("fire/steam", mix((n1(hiss), -6, 0), (n1(crackle[:R]), -10, 0)), -24, hp=300)

# --- fighting ---
for i, (a, b) in enumerate([(1, 1), (5, 2), (9, 3)]):
    save("fight/hit_%d" % i, punch(a), -15, length=.5)
    save("fight/heavy_%d" % i, mix((n1(punch(a + 2)), 0, 0), (n1(pitch(punch(a + 3), -7)), 0, .01), (n1(bfh("hit_0%d" % b)), -9, 0)), -12, hp=40, length=.8)
    save("fight/swing_%d" % i, swish(1 + i * 2), -21, hp=150)
    save("fight/block_%d" % i, mix((n1(block(1 + i * 3)), 0, 0), (n1(bfh("wood_hit_0%d" % (1 + i % 3))), -8, 0)), -15, length=.7)
save("fight/parry", mix((n1(pitch(block(2), 4)), 0, 0), (n1(sfx2("metal_hit_01")), -10, 0)), -14, length=.8)
save("fight/guardbreak", mix((n1(bfh("wood_breaking_01")), 0, 0), (n1(punch(14)), -2, 0), (n1(pitch(block(5), -5)), -5, .02)), -13, length=1.0)
save("fight/dodge", pitch(swish(8), -3), -22, hp=150)
save("fight/immune", filt(punch(20), "lowpass=f=900"), -22)
save("fight/charge", mix((n1(filt(pitch(swish(10), -9), "lowpass=f=2500")), 0, 0), (n1(rpg("item_wood_01")), -10, .25)), -22)
save("fight/down", mix((n1(pitch(punch(8), -6)), 0, 0), (n1(filt(bfh("falling_01"), "lowpass=f=3000")), -6, .08), (n1(yell("3grunt4")), -8, 0)), -15, hp=45, length=1.2)

# --- voices ---
for i, n in enumerate(["3grunt1", "3grunt2", "3grunt3", "3grunt5"]):
    save("voice/yelp_%d" % i, yell(n), -17, length=.7)
for i, n in enumerate(["1yell2", "1yell5", "3yell3"]):
    save("voice/help_%d" % i, yell(n), -15, length=1.6)
for i, (n, s) in enumerate([("3grunt6", 3), ("3grunt2", 5), ("3grunt3", 2)]):
    save("voice/talk_%d" % i, filt(pitch(yell(n), s)[:int(.16 * R)], "lowpass=f=1800"), -24)

# --- hands and screens ---
for i in (1, 2, 3):
    save("item/eat_%d" % i, mix((n1(crunch(i)), 0, 0), (n1(crunch(i + 2)), -2, .32), (n1(crunch(i + 4)), -5, .62)), -19)
    save("item/pickup_%d" % i, rpg("item_misc_0%d" % i), -22, length=.5)
    save("item/drop_%d" % i, mix((n1(filt(pitch(bfh("wood_hit_0%d" % i), -2), "lowpass=f=2500")), 0, 0)), -24, length=.35)
save("item/drink", mix(*[(n1(pitch(water("bubble_0%d" % (1 + k % 3)), -4)[:int(.22 * R)]), -2 * (k % 2), .27 * k) for k in range(4)]), -21)
save("item/craft", mix((n1(rpg("item_wood_01")), 0, 0), (n1(rpg("item_stone_02")), -3, .28), (n1(rpg("item_wood_03")), -2, .55),
                       (n1(bfh("wood_hit_03")), -6, .8)), -19)
save("item/click", np.concatenate([ui("click_002"), np.zeros(int(.12 * R))]), -24, hp=150, trimmed=False)

# --- the places ---
waves = [load(f("beach-ocean-waves/wave_0%d_cc0-18363__jasinski__alkaibeach.flac" % i)) for i in (1, 2, 3, 4)]
waves += [load(f("water-waves/wave_0%d_cc0-11505__transitking__wavesound.flac" % i)) for i in (2, 3)]
waves = [n1(fade(w, .4, .6)) for w in waves]
at, parts = 0.0, []
for k in (0, 4, 1, 3, 5, 2, 0, 3):
    parts.append((waves[k], 0, at))
    at += len(waves[k]) / R - .7
loop("waves", mix(*parts), -24)
# a slow breeze made from noise: the free wind files found were all whooshes
t = np.arange(24 * R) / R
base = rng.standard_normal(len(t))
air = filt(base, "highpass=f=120,lowpass=f=700") * (.65 + .35 * np.sin(2 * np.pi * t / 7.7) * np.sin(2 * np.pi * t / 11.3 + 1))
loop("wind", air, -34)
leaves = filt(base, "highpass=f=1800,lowpass=f=6500") * np.clip(np.sin(2 * np.pi * t / 8.9) + np.sin(2 * np.pi * t / 5.3), 0, None) ** 2
loop("forest", mix((n1(air), -6, 0), (n1(leaves), -10, 0)), -33)
loop("night", load(f("crickets-ambient-noise-loopable/crickets-oneloop.mp3")), -32, hp=300)
loop("river", water("loop_water_01"), -28)
