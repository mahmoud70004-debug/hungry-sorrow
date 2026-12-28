#!/usr/bin/env python3
"""Synthesises the sounds and the soil texture. Standard library only.

Run from the project root: python3 tools/make_assets.py
"""
import math
import random
import struct
import wave
import zlib

RATE = 22050


def lowpass(x, hz):
    a = 1 - math.exp(-2 * math.pi * hz / RATE)
    y, out = 0.0, []
    for v in x:
        y += a * (v - y)
        out.append(y)
    return out


def highpass(x, hz):
    return [a - b for a, b in zip(x, lowpass(x, hz))]


def noise(sec, r):
    return [r.uniform(-1, 1) for _ in range(int(sec * RATE))]


def env(x, attack, decay):
    n = max(1, int(attack * RATE))
    return [v * min(1, i / n) * math.exp(-max(0, i - n) / (decay * RATE)) for i, v in enumerate(x)]


def mix(length, *parts):
    out = [0.0] * int(length * RATE)
    for at, gain, x in parts:
        s = int(at * RATE)
        for i, v in enumerate(x):
            if s + i < len(out):
                out[s + i] += v * gain
    return out


def tone(sec, f0, f1):
    ph, out, n = 0.0, [], int(sec * RATE)
    for i in range(n):
        ph += 2 * math.pi * (f0 + (f1 - f0) * i / n) / RATE
        out.append(math.sin(ph))
    return out


def save(name, x, peak):
    top = max(abs(v) for v in x) or 1
    edge = int(0.004 * RATE)
    n = len(x)
    if not name.endswith("_loop"):
        x = [v * min(1, (n - i) / edge) for i, v in enumerate(x)]
    with wave.open(f"assets/audio/{name}.wav", "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(v / top * peak * 32767)) for v in x))


def loop(x, fade):
    """Crossfades the tail into the head, so the loop point is silent."""
    f = int(fade * RATE)
    head, tail = x[:f], x[-f:]
    return [h * math.sqrt(i / f) + t * math.sqrt(1 - i / f) for i, (h, t) in enumerate(zip(head, tail))] + x[f:-f]


def sounds():
    r = random.Random(3)
    for k in range(3):
        rake = []
        for i, v in enumerate(noise(0.42, r)):
            rake.append(v * (0.35 + 0.65 * abs(math.sin(i / RATE * (52 + 9 * k)))))
        scrape = env(highpass(lowpass(rake, 1500 - 220 * k), 180), 0.05, 0.13)
        thud = env(tone(0.25, 85 - 6 * k, 42), 0.004, 0.07)
        grains = [(0.12 + r.random() * 0.4, r.uniform(0.1, 0.35), env(lowpass(noise(0.03, r), 2600), 0.001, 0.007)) for _ in range(16)]
        save(f"dig_{k}", mix(0.62, (0, 1.6, scrape), (0.05, 0.5, thud), *grains), 0.8)
    grains = [(r.random() ** 1.7 * 1.5, r.uniform(0.2, 1), env(lowpass(noise(0.06, r), r.uniform(500, 2300)), 0.001, 0.013)) for _ in range(110)]
    save("crumble", mix(1.8, (0, 1.4, env(lowpass(noise(1.6, r), 240), 0.03, 0.4)), *grains), 0.75)
    for k in range(2):
        cracks = [(0.01 + r.random() * 0.12, r.uniform(0.4, 1), env(highpass(lowpass(noise(0.08, r), 3200), 420), 0.0005, 0.011)) for _ in range(9)]
        save(f"wood_{k}", mix(0.55, (0, 0.8, env(tone(0.3, 170 - 30 * k, 95), 0.001, 0.05)), *cracks), 0.85)
    for k in range(2):
        wet = env(highpass(lowpass(noise(0.4, r), 850), 130), 0.02, 0.08)
        clicks = [(0.05 + r.random() * 0.25, r.uniform(0.2, 0.6), env(tone(0.03, r.uniform(500, 900), 240), 0.001, 0.006)) for _ in range(7)]
        save(f"feed_{k}", mix(0.5, (0, 1.5, wet), (0.16, 0.9, wet), *clicks), 0.7)
    for k in range(2):
        save(f"crawl_{k}", env(highpass(lowpass(noise(0.3, r), 620 + 120 * k), 90), 0.07, 0.06), 0.4)
    save("step_above", mix(0.6, (0, 1, env(tone(0.3, 72, 40), 0.004, 0.07)), (0, 0.9, env(lowpass(noise(0.4, r), 190), 0.01, 0.08))), 0.8)
    blade = env(lowpass(noise(0.5, r), 460), 0.09, 0.1)
    fall = env(lowpass(noise(0.7, r), 210), 0.01, 0.12)
    save("shovel_above", mix(1.9, (0, 1, blade), (0.95, 2.0, fall), (0.95, 0.5, env(tone(0.3, 62, 38), 0.005, 0.09))), 0.8)
    n = int(11 * RATE)
    rumble = lowpass(lowpass(noise(11, r), 95), 95)
    top = max(map(abs, rumble))
    drone = []
    for i in range(n):
        t = i / RATE
        swell = 0.6 + 0.4 * math.sin(2 * math.pi * t / 5.0)
        drone.append(rumble[i] / top * 0.8 + 0.22 * swell * math.sin(2 * math.pi * 41 * t) + 0.12 * math.sin(2 * math.pi * 43.4 * t))
    save("under_loop", loop(drone, 1.0), 0.55)


def texture(size=64):
    r = random.Random(11)
    total = [[0.0] * size for _ in range(size)]
    for step, gain in ((16, 0.3), (8, 0.25), (4, 0.2), (2, 0.15), (1, 0.28)):
        n = size // step
        g = [[r.random() for _ in range(n)] for _ in range(n)]
        for y in range(size):
            for x in range(size):
                fx, fy = x / step, y / step
                ix, iy = int(fx), int(fy)
                tx, ty = fx - ix, fy - iy
                a = g[iy][ix] * (1 - tx) + g[iy][(ix + 1) % n] * tx
                b = g[(iy + 1) % n][ix] * (1 - tx) + g[(iy + 1) % n][(ix + 1) % n] * tx
                total[y][x] += gain * (a * (1 - ty) + b * ty)
    flat = [v for row in total for v in row]
    lo, hi = min(flat), max(flat)
    rows = b"".join(b"\0" + bytes(int((v - lo) / (hi - lo) * 255) for v in row) for row in total)

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    with open("assets/textures/grit.png", "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 0, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))


sounds()
texture()
