#!/usr/bin/env python3
"""Clean, ZERO-RUST procedural industrial metal textures for the Godot 4.3 build.

Replaces the weathered CC0 scans that read as blood splatter / zombie gore on the clean
factory props (PaintedMetal014 had huge red-brown rust blotches, PaintedMetal009 was half
rust, CorrugatedSteel003 tiled into dark bruised blue-black mottling on the walls).

Generates (all tileable, wrap-around):
  painted_steel_albedo.png / _normal.png / _rough.png   (1024)  clean neutral near-white paint
  painted_yellow_albedo.png / _normal.png / _rough.png  (1024)  same clean paint (separate seed)
  corr_steel_albedo.png / _normal.png / _rough.png      (1024)  clean light-gray corrugated panels

Conventions expected by Main.gd:
  - albedo is a near-white neutral base (mean ~0.94, NO red/brown/orange) so each material's
    albedo_color tint defines the final paint colour exactly.
  - roughness is a fine-grain MULTIPLIER map centred ~0.96 (Main.gd multiplies its target
    roughness by it).
  - normal is only very subtle orange-peel + sparse hairline micro-scratches.

Also brightens steel_bare_albedo.png (ambientCG Metal038) once so its mean sits at ~0.76
(idempotent: skipped when already bright), letting trusses & blades read as crisp steel
instead of pure black.

Run from the godot project root:  python3 tools/gen_clean_metal.py
"""
import math
import os

import numpy as np
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "textures")
os.makedirs(OUT, exist_ok=True)


def periodic_blur(arr, sigma):
    """Gaussian blur with wrap-around borders via FFT."""
    h, w = arr.shape
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.fftfreq(w)[None, :]
    g = np.exp(-2.0 * (math.pi ** 2) * (sigma ** 2) * (fx ** 2 + fy ** 2))
    f = np.fft.fft2(arr)
    return np.real(np.fft.ifft2(f * g))


def norm_std(a):
    return a / (float(a.std()) + 1e-6)


def normal_from_height(h, strength):
    """Tangent-space (OpenGL, +Y up) normal map from a periodic height field in [0,1]."""
    dx = (np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)) * 0.5 * strength
    dy_img = (np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)) * 0.5 * strength
    nx = -dx
    ny = dy_img
    nz = np.ones_like(h)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz)
    out = np.stack([(nx * inv * 0.5 + 0.5), (ny * inv * 0.5 + 0.5), (nz * inv * 0.5 + 0.5)], axis=-1)
    return (np.clip(out, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8)


def save_rgb(arr, name):
    Image.fromarray(np.clip(arr, 0.0, 255.0).astype(np.uint8), "RGB").save(os.path.join(OUT, name), optimize=True)


def save_gray(arr01, name):
    g = (np.clip(arr01, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8)
    Image.fromarray(g, "L").save(os.path.join(OUT, name), optimize=True)


def _micro_scratches(S, seed, count, length):
    """Sparse hairline micro-scratches as a soft [0,1] mask (tileable)."""
    rng = np.random.default_rng(seed)
    img = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(img)
    for _ in range(count):
        x = rng.random() * S
        y = rng.random() * S
        ang = rng.random() * math.pi
        ln = length * (0.4 + rng.random() * 0.9)
        p0 = (x, y)
        p1 = (x + math.cos(ang) * ln, y + math.sin(ang) * ln)
        for ox in (-S, 0, S):
            for oy in (-S, 0, S):
                d.line([(p0[0] + ox, p0[1] + oy), (p1[0] + ox, p1[1] + oy)], fill=255, width=1)
    m = np.asarray(img).astype(np.float32) / 255.0
    return np.clip(periodic_blur(m, 0.55) * 1.15, 0.0, 1.0)


def gen_clean_paint(prefix, seed):
    """Clean factory-painted metal: near-white neutral albedo + fine roughness + faint scratches."""
    S = 1024
    rng = np.random.default_rng(seed)
    peel = norm_std(periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.5))
    fine = norm_std(periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 0.55))
    cloud = norm_std(periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 90.0))
    scratch = _micro_scratches(S, seed + 7, 90, 60.0)

    # ---- albedo: clean neutral near-white paint (tinted per-material in Main.gd). ZERO rust tones.
    v = 0.945 + peel * 0.006 + fine * 0.005 + cloud * 0.010 - scratch * 0.010
    v = np.clip(v, 0.86, 0.995).astype(np.float32)
    rgb = np.stack([v - 0.004, v, v + 0.006], axis=-1)  # very slight cool-neutral, no red/brown bias
    save_rgb(rgb * 255.0 + 0.5, prefix + "_albedo.png")

    # ---- roughness multiplier: fine grain centred 0.96 (range ~0.88..1.0)
    rg = norm_std(periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.9))
    rgh = np.clip(0.960 + rg * 0.020 + peel * 0.007 + scratch * 0.015, 0.87, 1.0)
    save_gray(rgh, prefix + "_rough.png")

    # ---- normal: subtle orange-peel paint skin + sparse hairline micro-scratches only
    h = 0.5 + peel * 0.011 + fine * 0.007 - scratch * 0.050
    nrm = normal_from_height(np.clip(h, 0.0, 1.0), 6.5)
    save_rgb(nrm, prefix + "_normal.png")

    a = rgb.reshape(-1, 3).mean(0)
    print("%s: albedo mean %.3f %.3f %.3f | rough %.3f~%.3f | scratch coverage %.2f%%" % (
        prefix, a[0], a[1], a[2], float(rgh.min()), float(rgh.max()), float((scratch > 0.2).mean()) * 100.0))


def gen_clean_corrugated():
    """Clean light-gray corrugated warehouse wall/roof panel (vertical ribs, no mottled streaks)."""
    S = 1024
    rng = np.random.default_rng(90210)
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32) / S
    ribs = 14
    rib = np.sin(xx * ribs * 2.0 * math.pi)                      # ribs run vertically (along Y)
    # subtle vertical brushing streaks (mostly x-dependent) + very soft cloud
    streak_x = norm_std(periodic_blur(rng.normal(0, 1, (1, S)).astype(np.float32), 2.2))
    streak = np.repeat(streak_x, S, axis=0) * (0.75 + 0.25 * np.sin(yy * 2.0 * math.pi + 0.8))
    cloud = norm_std(periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 80.0))
    fine = norm_std(periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 0.7))
    # faint sheet-overlap seam every half tile (horizontal line across the ribs)
    seam = np.exp(-((((yy * 2.0 + 0.5) % 1.0) - 0.5) / 0.006) ** 2).astype(np.float32)

    # ---- albedo: clean light-gray painted panel
    v = 0.855 + rib * 0.030 + streak * 0.012 + cloud * 0.014 + fine * 0.004 - seam * 0.070
    v = np.clip(v, 0.60, 0.97).astype(np.float32)
    rgb = np.stack([v * 0.985, v * 0.997, v * 1.015], axis=-1)
    save_rgb(rgb * 255.0 + 0.5, "corr_steel_albedo.png")

    # ---- normal: crisp sinusoidal corrugation ribs + micro texture
    h = 0.5 + rib * 0.30 + fine * 0.010 + streak * 0.006 - seam * 0.05
    nrm = normal_from_height(np.clip(h, 0.0, 1.0), 5.2)
    save_rgb(nrm, "corr_steel_normal.png")

    # ---- roughness: satin painted panel (~0.55 base) with fine grain
    rg = norm_std(periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.6))
    rgh = np.clip(0.55 + rg * 0.035 + streak * 0.02 + seam * 0.10, 0.42, 0.78)
    save_gray(rgh, "corr_steel_rough.png")
    a = rgb.reshape(-1, 3).mean(0)
    print("corr_steel: albedo mean %.3f %.3f %.3f | rough %.3f~%.3f" % (
        a[0], a[1], a[2], float(rgh.min()), float(rgh.max())))


def brighten_steel_bare(target_mean=0.76):
    """Idempotently brighten the ambientCG Metal038 albedo so steel reads ~0.76 instead of ~0.38."""
    p = os.path.join(OUT, "steel_bare_albedo.png")
    im = Image.open(p).convert("RGB")
    a = np.asarray(im).astype(np.float32) / 255.0
    cur = float(a.mean())
    if cur >= 0.60:
        print("steel_bare_albedo already bright (mean %.3f) — skipped" % cur)
        return
    gain = target_mean / max(cur, 1e-4)
    out = np.clip(a * gain, 0.0, 1.0)
    save_rgb(out * 255.0 + 0.5, "steel_bare_albedo.png")
    b = out.reshape(-1, 3)
    print("steel_bare_albedo: mean %.3f -> %.3f (gain %.2f), std %.3f" % (
        cur, float(b.mean()), gain, float(b.std(0).mean())))


if __name__ == "__main__":
    gen_clean_paint("painted_steel", 20270102)
    gen_clean_paint("painted_yellow", 20270103)
    gen_clean_corrugated()
    brighten_steel_bare(0.76)
    print("CLEAN METAL TEXTURES DONE ->", os.path.normpath(OUT))
