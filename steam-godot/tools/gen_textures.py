#!/usr/bin/env python3
"""Procedural seamless PBR texture generator for the Godot 4.3 Steam port of
`10억 톤 우드칩빼서 클립찾기`.

Generates (all tileable / wrap-around, 1024x1024 unless noted):
  woodchip_albedo.png   woodchip_normal.png   woodchip_roughness.png
  concrete_albedo.png   concrete_normal.png   concrete_roughness.png
  corrugated_albedo.png corrugated_normal.png
  asphalt_albedo.png    asphalt_normal.png    asphalt_roughness.png
  belt_albedo.png       belt_normal.png
  gravel_albedo.png
Run from the godot project root:  python3 tools/gen_textures.py
"""
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "textures")
os.makedirs(OUT, exist_ok=True)


def lcg(seed):
    state = [seed]

    def rnd():
        state[0] = (state[0] * 16807) % 2147483647
        return (state[0] - 1) / 2147483646.0

    return rnd


def periodic_blur(arr, sigma):
    """Gaussian blur with wrap-around borders via FFT."""
    h, w = arr.shape
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.fftfreq(w)[None, :]
    g = np.exp(-2.0 * (math.pi ** 2) * (sigma ** 2) * (fx ** 2 + fy ** 2))
    f = np.fft.fft2(arr)
    return np.real(np.fft.ifft2(f * g))


def normal_from_height(h, strength):
    """Tangent-space (OpenGL, +Y up) normal map from a periodic height field in [0,1]."""
    dx = (np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)) * 0.5 * strength
    dy_img = (np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)) * 0.5 * strength
    nx = -dx
    ny = dy_img  # +Y up in texture space (image y grows downward)
    nz = np.ones_like(h)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz)
    out = np.stack([(nx * inv * 0.5 + 0.5), (ny * inv * 0.5 + 0.5), (nz * inv * 0.5 + 0.5)], axis=-1)
    return (np.clip(out, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8)


def save_rgb(arr, name):
    Image.fromarray(arr.astype(np.uint8), "RGB").save(os.path.join(OUT, name), optimize=True)


def save_gray_as_rgb(arr01, name):
    g = (np.clip(arr01, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8)
    Image.fromarray(np.stack([g, g, g], axis=-1), "RGB").save(os.path.join(OUT, name), optimize=True)


# ---------------------------------------------------------------------------
# WOODCHIP MULCH  (hero texture: 1024 final, drawn at 2048 and downsampled)
# ---------------------------------------------------------------------------
def gen_woodchip():
    S = 2048
    W = 1024
    rnd = lcg(202701)
    albedo = Image.new("RGB", (S, S), (56, 33, 15))
    height = Image.new("L", (S, S), 20)
    da = ImageDraw.Draw(albedo, "RGBA")
    dh = ImageDraw.Draw(height)

    palette = [
        (158, 104, 53), (138, 86, 40), (181, 127, 72), (120, 72, 32),
        (99, 58, 25), (196, 146, 90), (126, 77, 35), (82, 47, 19),
        (70, 39, 16), (61, 33, 11), (168, 114, 61),
        # extra deep walnut / oak mulch tones
        (110, 66, 30), (146, 92, 46), (88, 52, 22), (175, 121, 68),
    ]

    def rot_pts(pts, ang, cx, cy, ox, oy):
        ca, sa = math.cos(ang), math.sin(ang)
        return [(cx + ox + px * ca - py * sa, cy + oy + px * sa + py * ca) for px, py in pts]

    N = 4600
    for i in range(N):
        cx = rnd() * S
        cy = rnd() * S
        w = (8.5 + rnd() * 26.0) * 2.0
        h = (3.4 + rnd() * 10.5) * 2.0
        ang = rnd() * math.pi
        base = palette[int(rnd() * len(palette)) % len(palette)]
        hv = int(78 + (i / N) * 172)
        j1 = (rnd() - 0.5) * 0.22
        j2 = (rnd() - 0.5) * 0.22
        has_edge = rnd() < 0.55
        shape = [
            (-w * 0.52, -h * (0.28 + j1)),
            (-w * 0.08, -h * 0.52),
            (w * 0.48, -h * (0.36 - j2)),
            (w * 0.54, h * 0.30),
            (-w * 0.38, h * 0.52),
        ]
        # extra jagged splinter vertex sometimes
        if rnd() < 0.45:
            shape.insert(3, (w * 0.30, h * 0.52))
        edge_light = rnd() < 0.5
        grain_d = (72, 42, 16, 110)
        grain_l = (255, 232, 190, 70)
        # per-chip slight tone shift across its width (crown light)
        light_rgb = tuple(min(255, int(c * 1.14 + 8)) for c in base)
        dark_rgb = tuple(int(c * 0.86) for c in base)

        for ox in (-S, 0, S):
            if ox + cx < -80 or ox + cx > S + 80:
                continue
            for oy in (-S, 0, S):
                if oy + cy < -80 or oy + cy > S + 80:
                    continue
                px = cx + ox
                py = cy + oy
                # contact AO shadow under the chip
                da.polygon(rot_pts(shape, ang, px, py, 3.2, 3.8), fill=(20, 10, 3, 120))
                # body
                da.polygon(rot_pts(shape, ang, px, py, 0, 0), fill=base + (255,))
                # crown shading: inner highlight streak along the length
                inner = [(x * 0.80, y * 0.52) for x, y in shape]
                da.polygon(rot_pts(inner, ang, px, py, -w * 0.02, -h * 0.06), fill=light_rgb + (120,))
                inner2 = [(x * 0.86, y * 0.34) for x, y in shape]
                da.polygon(rot_pts(inner2, ang, px, py, w * 0.03, h * 0.16), fill=dark_rgb + (95,))
                # bevel highlight on splinter edge
                if has_edge:
                    p1 = (-w * 0.46, -h * 0.32)
                    p2 = (w * 0.42, -h * 0.42)
                    pts = rot_pts([p1, p2], ang, px, py, 0, 0)
                    da.line(pts, fill=(255, 238, 202, 72), width=3)
                # double wood fibre grain lines along the length
                g1 = rot_pts([(-w * 0.42, -h * 0.08), (w * 0.42, (rnd() - 0.5) * 1.8)], ang, px, py, 0, 0)
                da.line(g1, fill=grain_d, width=2)
                g2 = rot_pts([(-w * 0.38, h * 0.14), (w * 0.36, h * 0.14 + (rnd() - 0.5) * 1.4)], ang, px, py, 0, 0)
                da.line(g2, fill=grain_l, width=2)
                if rnd() < 0.6:
                    g3 = rot_pts([(-w * 0.30, (rnd() - 0.5) * h * 0.5), (w * 0.34, (rnd() - 0.5) * h * 0.5)], ang, px, py, 0, 0)
                    da.line(g3, fill=grain_d, width=2)
                # height: raised prism-like chip
                dh.polygon(rot_pts(shape, ang, px, py, 0, 0), fill=hv)
                dh.polygon(rot_pts(inner, ang, px, py, -w * 0.02, -h * 0.05), fill=min(255, hv + 16))

    # fine sawdust & splinter micro-speckles on top
    for i in range(3200):
        sx = rnd() * S
        sy = rnd() * S
        sw = (0.8 + rnd() * 2.4) * 1.6
        sh = (0.7 + rnd() * 1.4) * 1.6
        ang = rnd() * math.pi
        col = (244, 220, 172, 120) if rnd() < 0.48 else (78, 44, 18, 120)
        pts = rot_pts([(-sw, -sh), (sw, -sh), (sw, sh), (-sw, sh)], ang, sx, sy, 0, 0)
        for ox in (-S, 0, S):
            for oy in (-S, 0, S):
                if -20 < sx + ox < S + 20 and -20 < sy + oy < S + 20:
                    da.polygon([(x + ox, y + oy) for x, y in pts], fill=col)

    # downsample (sharp, antialiased)
    albedo = albedo.resize((W, W), Image.LANCZOS)
    height = height.resize((W, W), Image.LANCZOS)
    a = np.asarray(albedo).astype(np.float32) / 255.0
    h = np.asarray(height).astype(np.float32) / 255.0

    rng = np.random.default_rng(20270102)
    # periodic fine sawdust grain noise
    fine = rng.normal(0.0, 1.0, (W, W)).astype(np.float32)
    fine = periodic_blur(fine, 0.7)
    a = np.clip(a + fine[..., None] * 0.012, 0.0, 1.0)

    # ambient occlusion: crevices between chips darken, raised chips brighten
    h_soft = periodic_blur(h, 5.0)
    ao = np.clip(0.62 + 0.55 * h + (h - h_soft) * 1.4, 0.42, 1.18)
    # subtle macro tone breakup (helps break repetition at triplanar scale)
    yy, xx = np.mgrid[0:W, 0:W].astype(np.float32) / W * 2.0 * math.pi
    macro = 0.96 + 0.05 * np.sin(xx * 2.0 + 0.7) * np.cos(yy * 3.0) + 0.03 * np.sin(xx * 5.0 - yy * 4.0)
    a = np.clip(a * (ao * macro)[..., None], 0.0, 1.0)
    save_rgb((a * 255.0 + 0.5), "woodchip_albedo.png")

    # crisp strong relief normal map
    h_relief = np.clip(h + fine * 0.025, 0.0, 1.0)
    nrm = normal_from_height(h_relief, 7.5)
    save_rgb(nrm, "woodchip_normal.png")

    # matte roughness 0.78 ~ 0.96 (never plastic)
    rnoise = periodic_blur(rng.normal(0.0, 1.0, (W, W)).astype(np.float32), 1.2)
    rough = 0.865 - (h - 0.5) * 0.17 + rnoise * 0.035 + (1.0 - h_soft) * 0.05
    rough = np.clip(rough, 0.78, 0.96)
    save_gray_as_rgb(rough, "woodchip_roughness.png")
    print("woodchip: albedo/normal/roughness written; roughness range", float(rough.min()), float(rough.max()))


# ---------------------------------------------------------------------------
# CONCRETE FLOOR SLAB (1024, 4x4 slab joints)
# ---------------------------------------------------------------------------
def gen_concrete():
    S = 1024
    rnd = lcg(77123)
    rng = np.random.default_rng(77123)
    base = np.full((S, S), 132.0, dtype=np.float32)
    # large-scale slow stains / pour patches (periodic)
    low = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 90.0)
    low = low / (np.abs(low).max() + 1e-6)
    mid = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 14.0)
    mid = mid / (np.abs(mid).max() + 1e-6)
    fine = rng.normal(0, 1, (S, S)).astype(np.float32)
    pores = rng.random((S, S)).astype(np.float32)
    v = base + low * 16.0 + mid * 7.0 + fine * 4.5
    v -= (pores < 0.018) * 26.0  # dark pores
    v += (pores > 0.994) * 22.0  # bright aggregate flecks
    # trowel swirls
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32) / S
    swirl = np.sin((xx * 6.0 + np.sin(yy * 8.0 * math.pi) * 0.25) * 2.0 * math.pi) * 2.2
    v += swirl
    # slab expansion joints every 256 px (4x4 slabs, 1.5m per slab at triplanar scale)
    height = np.clip((v - 80.0) / 100.0, 0, 1).astype(np.float32) * 0.55 + 0.35
    joint = np.zeros((S, S), dtype=np.float32)
    for k in range(4):
        p = k * 256
        joint[:, p:p + 4] = 1.0
        joint[p:p + 4, :] = 1.0
    v = v - joint * 34.0
    height = height - joint * 0.30
    # oil / damp patches
    damp = np.clip(periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 45.0) * 4.0, 0, 1)
    v = v - damp * 14.0
    rgb = np.stack([v * 0.985, v * 1.0, v * 1.03], axis=-1) / 255.0
    rgb = np.clip(rgb, 0, 1)
    save_rgb(rgb * 255.0 + 0.5, "concrete_albedo.png")
    save_rgb(normal_from_height(np.clip(height, 0, 1), 5.5), "concrete_normal.png")
    rough = np.clip(0.90 + damp * 0.07 - (v - 132.0) * 0.0006, 0.80, 0.985)
    save_gray_as_rgb(rough, "concrete_roughness.png")
    print("concrete written")


# ---------------------------------------------------------------------------
# CORRUGATED STEEL WALL / ROOF (512, vertical ribs along texture Y)
# ---------------------------------------------------------------------------
def gen_corrugated():
    S = 512
    rng = np.random.default_rng(4242)
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32) / S
    ribs = 16  # sinusoidal ribs across x
    rib = np.sin(xx * ribs * 2.0 * math.pi)
    low = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 30.0)
    low /= np.abs(low).max() + 1e-6
    grime = np.clip((yy - 0.62) * 1.6, 0, 1) ** 1.5
    streak = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 2.0)
    v = 122.0 + rib * 20.0 + low * 12.0 + grime * -26.0 + streak * 6.0
    v = np.clip(v, 48, 190)
    rgb = np.stack([v - 6, v + 1, v + 9], axis=-1) / 255.0
    save_rgb(np.clip(rgb, 0, 1) * 255.0 + 0.5, "corrugated_albedo.png")
    h = (rib * 0.5 + 0.5) * 0.75 + 0.12 + low * 0.06
    save_rgb(normal_from_height(np.clip(h, 0, 1), 11.0), "corrugated_normal.png")
    print("corrugated written")


# ---------------------------------------------------------------------------
# ASPHALT ROAD (1024, tire wear tracks along texture Y)
# ---------------------------------------------------------------------------
def gen_asphalt():
    S = 1024
    rng = np.random.default_rng(90913)
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    base = np.full((S, S), 44.0, dtype=np.float32)
    # aggregate speckles: random stones of a few sizes
    stone = rng.random((S, S)).astype(np.float32)
    small = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 0.6)
    v = base + np.where(stone > 0.965, rng.uniform(18, 50, (S, S)), 0).astype(np.float32)
    v = v + np.where(stone < 0.03, -10.0, 0.0).astype(np.float32) + small * 6.0
    # tire wear darker bands at u=0.28 and u=0.72
    wear = np.zeros((S, S), dtype=np.float32)
    for c in (0.28, 0.72):
        d = ((xx / S - c + 0.5) % 1.0 - 0.5) * S
        wear += np.exp(-(d / 58.0) ** 2)
    v = v - wear * 9.0
    # subtle longitudinal streaks + tar cracks
    streak = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.0)
    streak = periodic_blur(streak, 0.0)
    v = v + periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 4.0) * 2.0
    low = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 80.0)
    low /= np.abs(low).max() + 1e-6
    v = v + low * 10.0
    v = np.clip(v, 18, 150)
    rgb = np.stack([v, v + 2, v + 5], axis=-1) / 255.0
    save_rgb(np.clip(rgb, 0, 1) * 255.0 + 0.5, "asphalt_albedo.png")
    h = np.clip(0.5 + (stone - 0.5) * 0.55 + small * 0.25, 0, 1)
    save_rgb(normal_from_height(h, 4.5), "asphalt_normal.png")
    rough = np.clip(0.90 + (stone - 0.5) * 0.05 + wear * 0.04, 0.78, 0.97)
    save_gray_as_rgb(rough, "asphalt_roughness.png")
    print("asphalt written")


# ---------------------------------------------------------------------------
# CONVEYOR CHEVRON RUBBER BELT (512, V-cleats repeated along Y)
# ---------------------------------------------------------------------------
def gen_belt():
    S = 512
    rnd = lcg(31337)
    albedo = Image.new("RGB", (S, S), (31, 35, 40))
    height = Image.new("L", (S, S), 60)
    da = ImageDraw.Draw(albedo, "RGBA")
    dh = ImageDraw.Draw(height)
    # noisy rubber base
    rng = np.random.default_rng(31337)
    noise = rng.normal(0, 9, (S, S))
    base = np.asarray(albedo).astype(np.float32) + noise[..., None]
    albedo = Image.fromarray(np.clip(base, 10, 90).astype(np.uint8), "RGB")
    da = ImageDraw.Draw(albedo, "RGBA")
    cleats = 8
    step = S // cleats
    for k in range(cleats):
        y0 = k * step + 12
        pts = [(26, y0 + step * 0.42), (S / 2, y0), (S - 26, y0 + step * 0.42)]
        for off in (-S, 0, S):
            pp = [(x, y + off) for x, y in pts]
            da.line(pp, fill=(78, 88, 102, 255), width=12, joint="curve")
            da.line(pp, fill=(114, 126, 142, 255), width=4, joint="curve")
            dh.line(pp, fill=235, width=14, joint="curve")
    a = np.asarray(albedo).astype(np.float32) / 255.0
    h = np.asarray(height).astype(np.float32) / 255.0
    save_rgb(a * 255.0 + 0.5, "belt_albedo.png")
    save_rgb(normal_from_height(h, 6.0), "belt_normal.png")
    print("belt written")


# ---------------------------------------------------------------------------
# CRUSHED GRAVEL YARD (512)
# ---------------------------------------------------------------------------
def gen_gravel():
    S = 512
    rng = np.random.default_rng(555777)
    base = np.full((S, S), 122.0, dtype=np.float32)
    low = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 40.0)
    low /= np.abs(low).max() + 1e-6
    stones = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.1) * 26.0
    fine = rng.normal(0, 1, (S, S)).astype(np.float32) * 6.0
    v = np.clip(base + low * 14.0 + stones + fine, 55, 185)
    rgb = np.stack([v + 5, v + 1, v - 7], axis=-1) / 255.0
    save_rgb(np.clip(rgb, 0, 1) * 255.0 + 0.5, "gravel_albedo.png")
    print("gravel written")


if __name__ == "__main__":
    random.seed(1)
    gen_woodchip()
    gen_concrete()
    gen_corrugated()
    gen_asphalt()
    gen_belt()
    gen_gravel()
    print("ALL TEXTURES DONE ->", os.path.normpath(OUT))
