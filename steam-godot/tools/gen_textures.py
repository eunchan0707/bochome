#!/usr/bin/env python3
"""Procedural seamless PBR texture generator for the Godot 4.3 Steam port of
`10억 톤 우드칩빼서 클립찾기`.

Generates (all tileable / wrap-around):
  woodchip_albedo.png   woodchip_normal.png   woodchip_roughness.png   (2048, supersampled 3072 -> 2048)
  concrete_albedo.png   concrete_normal.png   concrete_roughness.png   (2048)
  corrugated_albedo.png corrugated_normal.png                          (512)
  asphalt_albedo.png    asphalt_normal.png    asphalt_roughness.png    (1024, crisp 2-scale aggregate)
  belt_albedo.png       belt_normal.png                                (512)
  gravel_albedo.png                                                    (512)

Photoreal pass (v2):
  - higher-density crisp micro-noise / splinter / fibre / pore / hairline-crack detail
  - multi-scale normal relief (strong but natural, tuned via normal_scale in Main.gd)
  - roughness separation: matte woodchips 0.80-0.96, damp concrete puddle patches 0.08-0.18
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
    Image.fromarray(np.clip(arr, 0.0, 255.0).astype(np.uint8), "RGB").save(os.path.join(OUT, name), optimize=True)


def save_gray(arr01, name):
    """Single-channel (L8) PNG: halves/third the file size; Godot reads RED channel."""
    g = (np.clip(arr01, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8)
    Image.fromarray(g, "L").save(os.path.join(OUT, name), optimize=True)


def wrap_lines_crack(S, seed, count, step_len, width):
    """Tileable random-walk hairline crack mask in [0,1]."""
    rnd = lcg(seed)
    img = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(img)
    for _c in range(count):
        x = rnd() * S
        y = rnd() * S
        ang = rnd() * math.pi * 2.0
        steps = int(40 + rnd() * 80 * (S / 1024.0))
        for _s in range(max(12, steps)):
            ang += (rnd() - 0.5) * 0.85
            nx = x + math.cos(ang) * step_len
            ny = y + math.sin(ang) * step_len
            w = width if rnd() < 0.75 else width + 1
            for ox in (-S, 0, S):
                for oy in (-S, 0, S):
                    if -8 < nx + ox < S + 8 and -8 < ny + oy < S + 8:
                        d.line([(x + ox, y + oy), (nx + ox, ny + oy)], fill=255, width=w)
            x = nx % S
            y = ny % S
    return np.asarray(img).astype(np.float32) / 255.0


# ---------------------------------------------------------------------------
# WOODCHIP MULCH  (hero texture: supersampled 3072 -> 2048 final, crisp splinters)
# ---------------------------------------------------------------------------
def gen_woodchip():
    S = 3072
    W = 2048
    k = S / 2048.0
    rnd = lcg(202701)
    albedo = Image.new("RGB", (S, S), (52, 30, 13))
    height = Image.new("L", (S, S), 18)
    da = ImageDraw.Draw(albedo, "RGBA")
    dh = ImageDraw.Draw(height)

    palette = [
        (158, 104, 53), (138, 86, 40), (181, 127, 72), (120, 72, 32),
        (99, 58, 25), (196, 146, 90), (126, 77, 35), (82, 47, 19),
        (70, 39, 16), (61, 33, 11), (168, 114, 61),
        # extra deep walnut / oak mulch tones
        (110, 66, 30), (146, 92, 46), (88, 52, 22), (175, 121, 68),
        (204, 158, 102), (104, 62, 27), (152, 99, 51),
    ]

    def rot_pts(pts, ang, cx, cy, ox, oy):
        ca, sa = math.cos(ang), math.sin(ang)
        return [(cx + ox + px * ca - py * sa, cy + oy + px * sa + py * ca) for px, py in pts]

    def wpx(v):
        return max(1, int(round(v * k)))

    N = 8200
    for i in range(N):
        cx = rnd() * S
        cy = rnd() * S
        w = (7.2 + rnd() * 24.0) * 2.0 * k
        h = (2.4 + rnd() * 8.8) * 2.0 * k
        ang = rnd() * math.pi
        base = palette[int(rnd() * len(palette)) % len(palette)]
        hv = int(70 + (i / N) * 178)
        j1 = (rnd() - 0.5) * 0.26
        j2 = (rnd() - 0.5) * 0.26
        has_edge = rnd() < 0.6
        shape = [
            (-w * 0.52, -h * (0.28 + j1)),
            (-w * 0.08, -h * 0.52),
            (w * 0.48, -h * (0.36 - j2)),
            (w * 0.54, h * 0.30),
            (-w * 0.38, h * 0.52),
        ]
        # extra jagged splinter vertices sometimes
        if rnd() < 0.5:
            shape.insert(3, (w * 0.30, h * 0.54))
        if rnd() < 0.3:
            shape.insert(1, (-w * 0.26, -h * 0.60))
        edge_light = rnd() < 0.55
        grain_d = (72, 42, 16, 110)
        grain_l = (255, 232, 190, 74)
        # per-chip slight tone shift across its width (crown light)
        light_rgb = tuple(min(255, int(c * 1.14 + 8)) for c in base)
        dark_rgb = tuple(int(c * 0.86) for c in base)

        for ox in (-S, 0, S):
            if ox + cx < -120 or ox + cx > S + 120:
                continue
            for oy in (-S, 0, S):
                if oy + cy < -120 or oy + cy > S + 120:
                    continue
                px = cx + ox
                py = cy + oy
                # contact AO shadow under the chip (slightly offset down-light)
                da.polygon(rot_pts(shape, ang, px, py, 3.4 * k, 4.0 * k), fill=(18, 9, 2, 132))
                # body
                da.polygon(rot_pts(shape, ang, px, py, 0, 0), fill=base + (255,))
                # crown shading: inner highlight streak along the length
                inner = [(x * 0.80, y * 0.52) for x, y in shape]
                da.polygon(rot_pts(inner, ang, px, py, -w * 0.02, -h * 0.06), fill=light_rgb + (122,))
                inner2 = [(x * 0.86, y * 0.34) for x, y in shape]
                da.polygon(rot_pts(inner2, ang, px, py, w * 0.03, h * 0.16), fill=dark_rgb + (98,))
                # bright end-grain tip (freshly broken chip edge)
                if rnd() < 0.55:
                    tip = rot_pts([(w * 0.40, -h * 0.30), (w * 0.55, 0.0), (w * 0.38, h * 0.30)], ang, px, py, 0, 0)
                    da.line(tip, fill=(236, 196, 140, 120), width=wpx(1.6))
                # bevel highlight on splinter edge
                if has_edge:
                    p1 = (-w * 0.46, -h * 0.32)
                    p2 = (w * 0.42, -h * 0.42)
                    pts = rot_pts([p1, p2], ang, px, py, 0, 0)
                    da.line(pts, fill=(255, 238, 202, 76), width=wpx(2.0))
                # double wood fibre grain lines along the length
                g1 = rot_pts([(-w * 0.42, -h * 0.08), (w * 0.42, (rnd() - 0.5) * 1.8)], ang, px, py, 0, 0)
                da.line(g1, fill=grain_d, width=wpx(1.5))
                g2 = rot_pts([(-w * 0.38, h * 0.14), (w * 0.36, h * 0.14 + (rnd() - 0.5) * 1.4)], ang, px, py, 0, 0)
                da.line(g2, fill=grain_l, width=wpx(1.4))
                if rnd() < 0.7:
                    g3 = rot_pts([(-w * 0.30, (rnd() - 0.5) * h * 0.5), (w * 0.34, (rnd() - 0.5) * h * 0.5)], ang, px, py, 0, 0)
                    da.line(g3, fill=grain_d, width=wpx(1.2))
                # crisp micro fibre hairlines (2 per chip)
                for _f in range(2):
                    fy = (rnd() - 0.5) * h * 0.72
                    x0 = -w * (0.30 + rnd() * 0.14)
                    x1 = w * (0.16 + rnd() * 0.24)
                    gf = rot_pts([(x0, fy), (x1, fy + (rnd() - 0.5) * 1.2)], ang, px, py, 0, 0)
                    colf = (255, 224, 178, 88) if rnd() < 0.45 else (66, 38, 14, 96)
                    da.line(gf, fill=colf, width=1)
                # height: raised prism-like chip with crown ridge
                dh.polygon(rot_pts(shape, ang, px, py, 0, 0), fill=hv)
                dh.polygon(rot_pts(inner, ang, px, py, -w * 0.02, -h * 0.05), fill=min(255, hv + 18))

    # ultra-fine loose fibre hairlines across the whole mat
    for _i in range(5200):
        sx = rnd() * S
        sy = rnd() * S
        ang = rnd() * math.pi
        ln = (5.0 + rnd() * 18.0) * k
        col = (248, 224, 178, 62) if rnd() < 0.5 else (64, 36, 14, 78)
        p0 = (sx, sy)
        p1 = (sx + math.cos(ang) * ln, sy + math.sin(ang) * ln)
        for ox in (-S, 0, S):
            for oy in (-S, 0, S):
                if -24 < p1[0] + ox < S + 24 and -24 < p1[1] + oy < S + 24:
                    da.line([(p0[0] + ox, p0[1] + oy), (p1[0] + ox, p1[1] + oy)], fill=col, width=1)

    # fine sawdust & splinter micro-speckles on top
    for _i in range(9000):
        sx = rnd() * S
        sy = rnd() * S
        sw = (0.7 + rnd() * 2.2) * 1.6 * k
        sh = (0.6 + rnd() * 1.3) * 1.6 * k
        ang = rnd() * math.pi
        col = (244, 220, 172, 128) if rnd() < 0.48 else (76, 42, 17, 128)
        pts = rot_pts([(-sw, -sh), (sw, -sh), (sw, sh), (-sw, sh)], ang, sx, sy, 0, 0)
        for ox in (-S, 0, S):
            for oy in (-S, 0, S):
                if -24 < sx + ox < S + 24 and -24 < sy + oy < S + 24:
                    da.polygon([(x + ox, y + oy) for x, y in pts], fill=col)

    # downsample (sharp, antialiased)
    albedo = albedo.resize((W, W), Image.LANCZOS)
    height = height.resize((W, W), Image.LANCZOS)
    a = np.asarray(albedo).astype(np.float32) / 255.0
    h = np.asarray(height).astype(np.float32) / 255.0

    rng = np.random.default_rng(20270102)
    # multi-octave sawdust grain noise (crisp micro + soft fine)
    white = rng.normal(0.0, 1.0, (W, W)).astype(np.float32)
    fine = periodic_blur(white, 0.72)
    micro = periodic_blur(white, 0.34)
    mid = periodic_blur(rng.normal(0.0, 1.0, (W, W)).astype(np.float32), 2.4)
    a = np.clip(a + fine[..., None] * 0.016 + micro[..., None] * 0.011 + mid[..., None] * 0.010, 0.0, 1.0)

    # ambient occlusion: crevices between chips darken strongly, raised chips brighten
    h_soft = periodic_blur(h, 7.0)
    h_wide = periodic_blur(h, 20.0)
    ao = np.clip(0.54 + 0.62 * h + (h - h_soft) * 1.85 + (h_soft - h_wide) * 0.55, 0.34, 1.2)
    # subtle macro tone breakup (helps break repetition at triplanar scale)
    yy, xx = np.mgrid[0:W, 0:W].astype(np.float32) / W * 2.0 * math.pi
    macro = 0.96 + 0.05 * np.sin(xx * 2.0 + 0.7) * np.cos(yy * 3.0) + 0.03 * np.sin(xx * 5.0 - yy * 4.0)
    a = np.clip(a * (ao * macro)[..., None], 0.0, 1.0)
    save_rgb(a * 255.0 + 0.5, "woodchip_albedo.png")

    # crisp strong relief normal map (++ micro fibre relief)
    h_relief = np.clip(h + fine * 0.030 + micro * 0.016 + mid * 0.02, 0.0, 1.0)
    nrm = normal_from_height(h_relief, 13.0)
    save_rgb(nrm, "woodchip_normal.png")

    # matte roughness 0.80 ~ 0.96 (never plastic), micro variation per splinter
    rnoise = periodic_blur(rng.normal(0.0, 1.0, (W, W)).astype(np.float32), 1.3)
    rmicro = periodic_blur(rng.normal(0.0, 1.0, (W, W)).astype(np.float32), 0.5)
    rough = 0.888 - (h - 0.5) * 0.15 + (h - h_soft) * 0.08 + rnoise * 0.045 + rmicro * 0.032 + (1.0 - h_soft) * 0.05
    rough = np.clip(rough, 0.80, 0.96)
    save_gray(rough, "woodchip_roughness.png")
    print("woodchip: 2048 albedo/normal/roughness written; roughness range %.3f ~ %.3f" % (float(rough.min()), float(rough.max())))


# ---------------------------------------------------------------------------
# CONCRETE FLOOR SLAB (2048, 4x4 slab joints, pores + hairline cracks + damp puddles)
# ---------------------------------------------------------------------------
def gen_concrete():
    S = 2048
    sc = S / 1024.0
    rnd = lcg(77123)
    rng = np.random.default_rng(77123)
    base = np.full((S, S), 132.0, dtype=np.float32)
    # large-scale slow stains / pour patches (periodic)
    low = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 95.0 * sc)
    low = low / (np.abs(low).max() + 1e-6)
    mid = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 16.0 * sc)
    mid = mid / (np.abs(mid).max() + 1e-6)
    fine = rng.normal(0, 1, (S, S)).astype(np.float32)
    fsoft = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.1)
    v = base + low * 17.0 + mid * 8.0 + fine * 5.2 + fsoft * 3.4

    # crisp pores (two sizes) + bright aggregate flecks
    pore_seed = rng.random((S, S)).astype(np.float32)
    pores_s = np.clip(periodic_blur((pore_seed < 0.014).astype(np.float32), 0.9 * sc) * 2.6, 0.0, 1.0)
    pores_l = np.clip(periodic_blur((pore_seed < 0.0011).astype(np.float32), 2.2 * sc) * 6.0, 0.0, 1.0)
    pores = np.clip(pores_s + pores_l, 0.0, 1.0)
    fleck = np.clip(periodic_blur((rng.random((S, S)) > 0.9962).astype(np.float32), 1.1 * sc) * 3.0, 0.0, 1.0)
    v = v - pores * 30.0 + fleck * 27.0

    # trowel swirls (scaled)
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32) / S
    swirl = np.sin((xx * 6.0 + np.sin(yy * 8.0 * math.pi) * 0.25) * 2.0 * math.pi) * 2.4
    swirl2 = np.sin((yy * 9.0 + np.sin(xx * 5.0 * math.pi) * 0.18) * 2.0 * math.pi) * 1.5
    v += swirl + swirl2

    # subtle hairline cracks (tileable random walks, kept fine so they read as real slab crazing)
    crack = wrap_lines_crack(S, 9917, 8, 4.2 * sc, max(2, int(round(1.3 * sc))))
    crack = np.clip(periodic_blur(crack, 0.55 * sc) * 1.25, 0.0, 1.0)
    v = v - crack * 15.0

    # height field: aggregate micro relief + pores + cracks
    agg = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.6 * sc)
    height = np.clip((v - 80.0) / 100.0, 0, 1).astype(np.float32) * 0.5 + 0.34
    height = height - pores * 0.30 - crack * 0.22 + fleck * 0.16 + agg * 0.035

    # slab expansion joints every 512 px (4x4 slabs, ~1.1 m per slab at triplanar scale)
    joint = np.zeros((S, S), dtype=np.float32)
    jw = int(round(2.2 * sc))
    for kk in range(4):
        p = kk * (S // 4)
        joint[:, p:p + jw] = 1.0
        joint[p:p + jw, :] = 1.0
    joint = np.clip(periodic_blur(joint, 0.8), 0.0, 1.0)
    v = v - joint * 34.0
    height = height - joint * 0.30

    # damp patches + puddles (low-frequency field, ~14% strong puddle coverage)
    low_wet = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 105.0 * sc)
    low_wet = low_wet / (np.abs(low_wet).max() + 1e-6)
    damp = np.clip((low_wet - 0.05) * 6.0, 0.0, 1.0)
    q_thr = float(np.quantile(low_wet, 0.80))
    q_top = float(np.quantile(low_wet, 0.985))
    puddle = np.clip((low_wet - q_thr) / max(1e-5, q_top - q_thr), 0.0, 1.0)
    puddle = puddle * puddle * (3.0 - 2.0 * puddle)
    wet_break = np.clip(0.86 + periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 9.0 * sc) * 0.3 + mid * 0.1, 0.72, 1.0)
    puddle = np.clip(puddle * wet_break, 0.0, 1.0)

    # albedo: darker damp concrete + slightly cooler puddles, darker cracks/pores
    v = v - damp * 13.0 - puddle * 30.0
    r = v * 0.985 - puddle * 2.0
    g = v * 1.0 + puddle * 1.0
    b = v * 1.025 + puddle * 5.0
    rgb = np.clip(np.stack([r, g, b], axis=-1) / 255.0, 0, 1)
    save_rgb(rgb * 255.0 + 0.5, "concrete_albedo.png")

    # puddles flatten the micro relief (water surface) -> smooth normal
    height_smooth = height * (1.0 - puddle * 0.85) + 0.42 * (puddle * 0.85)
    height_smooth = height_smooth + (fine * 0.012 + fsoft * 0.012) * (1.0 - puddle * 0.9)
    save_rgb(normal_from_height(np.clip(height_smooth, 0, 1), 10.5), "concrete_normal.png")

    # roughness: dry concrete 0.78-0.96, damp 0.55-0.75, puddle cores 0.08-0.18
    rn = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.2)
    r_micro = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 0.45)
    r_dry = np.clip(0.90 + rn * 0.045 - (v - 132.0) * 0.0006 + (fleck - pores) * 0.10, 0.78, 0.965)
    r_damp = np.clip(0.68 + rn * 0.06, 0.55, 0.76)
    r_wet = np.clip(0.125 + r_micro * 0.022 + rn * 0.025 + crack * 0.05, 0.08, 0.18)
    rough = r_dry * (1.0 - damp * 0.5) + r_damp * (damp * 0.5)
    rough = rough * (1.0 - puddle) + r_wet * puddle
    rough = np.clip(rough, 0.08, 0.965)
    save_gray(rough, "concrete_roughness.png")
    print("concrete: 2048 written; roughness %.3f ~ %.3f; puddle coverage ~%.1f%%" % (
        float(rough.min()), float(rough.max()), float((puddle > 0.5).mean()) * 100.0))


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
# ASPHALT ROAD (1024, tire wear tracks + crisp 2-scale aggregate + damp patches)
# ---------------------------------------------------------------------------
def gen_asphalt():
    S = 1024
    rng = np.random.default_rng(90913)
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    base = np.full((S, S), 42.0, dtype=np.float32)
    # crisp 2-scale aggregate: coarse stones + fine grit
    coarse_seed = rng.random((S, S)).astype(np.float32)
    coarse = np.clip(periodic_blur((coarse_seed > 0.925).astype(np.float32), 0.9) * 5.5, 0.0, 1.0)
    grit = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 0.7) * 6.0
    grit2 = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.6) * 4.0
    fine = rng.normal(0, 1, (S, S)).astype(np.float32) * 1.8
    v = base + coarse * 46.0 + grit + grit2 + fine
    v = v + np.where(coarse_seed < 0.035, -12.0, 0.0).astype(np.float32)
    # tire wear darker bands at u=0.28 and u=0.72
    wear = np.zeros((S, S), dtype=np.float32)
    for c in (0.28, 0.72):
        d = ((xx / S - c + 0.5) % 1.0 - 0.5) * S
        wear += np.exp(-(d / 58.0) ** 2)
    v = v - wear * 9.0
    # low-freq tone banding + tar cracks
    low = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 80.0)
    low /= np.abs(low).max() + 1e-6
    v = v + low * 10.0
    crack = wrap_lines_crack(S, 55123, 11, 4.0, 2)
    crack = np.clip(periodic_blur(crack, 0.5) * 1.5, 0.0, 1.0)
    v = v - crack * 20.0

    # damp patches along the wheel ruts / low spots (about 12% coverage)
    low_wet = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 55.0)
    low_wet /= np.abs(low_wet).max() + 1e-6
    q_thr = float(np.quantile(low_wet, 0.80))
    q_top = float(np.quantile(low_wet, 0.985))
    damp = np.clip((low_wet - q_thr) / max(1e-5, q_top - q_thr), 0.0, 1.0)
    damp = damp * damp * (3.0 - 2.0 * damp)
    v = v - damp * 14.0

    v = np.clip(v, 18, 165)
    rgb = np.stack([v - 1, v + 1, v + 5], axis=-1) / 255.0
    rgb[..., 2] += damp * 0.02
    save_rgb(np.clip(rgb, 0, 1) * 255.0 + 0.5, "asphalt_albedo.png")

    # normal: coarse stones bulge + fine grit micro relief, flattened in damp patches
    h = (coarse * 0.62 + grit * 0.022 + grit2 * 0.028 + fine * 0.006 + 0.18)
    h = h * (1.0 - damp * 0.75) + 0.34 * (damp * 0.75)
    h = h - crack * 0.25
    save_rgb(normal_from_height(np.clip(h, 0, 1), 7.5), "asphalt_normal.png")

    # roughness: dry 0.86-0.96, damp wheel-rut patches 0.30-0.48
    rn = periodic_blur(rng.normal(0, 1, (S, S)).astype(np.float32), 1.0)
    r_dry = np.clip(0.905 + rn * 0.035 + (grit / 90.0) + (coarse - 0.5) * 0.05 + wear * 0.02, 0.84, 0.965)
    r_damp = np.clip(0.38 + rn * 0.05 + wear * 0.03, 0.30, 0.48)
    rough = r_dry * (1.0 - damp) + r_damp * damp
    save_gray(rough, "asphalt_roughness.png")
    print("asphalt written; roughness %.3f ~ %.3f; damp coverage ~%.1f%%" % (
        float(rough.min()), float(rough.max()), float((damp > 0.5).mean()) * 100.0))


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
    # NOTE (2027-01-02): woodchip_* and concrete_* are now REAL photo-scanned CC0 PBR textures
    # (ambientCG WoodChips002 / Concrete031, 2K + AO) shipped in textures/ — the old procedural
    # generators below are kept for reference only and are NOT run so they cannot overwrite
    # the photo scans. Use `--procedural-wood-concrete` to regenerate them intentionally.
    import sys
    if "--procedural-wood-concrete" in sys.argv:
        gen_woodchip()
        gen_concrete()
    random.seed(1)
    gen_corrugated()
    gen_asphalt()
    gen_belt()
    gen_gravel()
    print("ALL TEXTURES DONE ->", os.path.normpath(OUT))
