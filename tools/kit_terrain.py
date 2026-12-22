"""Terrain tiles: pure variants and corner blends. Uses kit_common.

Water is built to be calm: whole-number wave counts per loop, NF=8 frames, drift of at most 2 art px a frame, and
the tileset plays a frame every ~0.5 s, so a full loop takes about 4 s and nothing flickers.
"""
from functools import lru_cache
from kit_common import *

# terrain ids (the Godot terrain set uses the same numbers)
(DEEP, SHALLOWS, WETSAND, SAND_, WIDEBEACH, GRASS_, GRASSD_, FORESTFLOOR, ROCKGROUND, ROCKHIGH,
 LAKE_, SWAMP_, RIVER_) = range(13)
TERRAIN_NAMES = ["deep_sea", "shallows", "wet_sand", "sand", "wide_beach", "grass", "grass_dark", "forest_floor",
                 "rock", "rock_high", "lake", "swamp", "river"]
TERRAIN_COLORS = [WATER[1], WATER[4], WET[1], SAND[2], SAND[3], GRASS[2], GRASSD[2], FOREST[1], ROCK[2], ROCKH[2],
                  LAKE[3], SWAMP[2], WATER[3]]
WATERS = (DEEP, SHALLOWS, LAKE_, SWAMP_, RIVER_)
VARIANTS = {t: 4 for t in range(13)}
VARIANTS.update({GRASS_: 5, GRASSD_: 5, FORESTFLOOR: 5, ROCKGROUND: 6, ROCKHIGH: 6})
NVAR = 4


def _glints(rgb, r, f, n, col=(196, 206, 190)):
    """Sparkles that fade in and out over three frames, so the water twinkles softly instead of flickering."""
    for _ in range(n):
        gx, gy, gs = int(r.integers(0, T)), int(r.integers(0, T)), int(r.integers(0, NF))
        k = (f - gs) % NF
        if k < 3:
            a = (.4, 1.0, .4)[k]
            rgb[gy, gx] = rgb[gy, gx] * (1 - a) + np.array(col, np.float32) * a


def _tile_shift(a, dx, dy):
    return np.roll(np.roll(a, dy, axis=0), dx, axis=1)


@lru_cache(maxsize=None)
def _water_frame(terr, var, f):
    r = np.random.default_rng(100 + terr * 10 + var)
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    p = f / NF
    seed = 300 + terr * 10 + var
    if terr == RIVER_:
        pal = WATER[1:6]
        fast = _tile_shift(pna(8, 2, seed), 0, 2 * f)                     # streaks falling 2 px a frame
        slow = np.tile(pna(4, 2, seed + 1, 8), (2, 2))                    # half-height pattern, 1 px a frame
        slow = _tile_shift(slow, 0, f)
        v = .46 + .34 * (fast - .5) + .22 * (slow - .5) + .05 * np.sin(2 * np.pi * (xx * 2 / T + var * .25))
        rgb = pick(pal, v, .9)
        t = (yy - 2 * f) * 2 / T + np.abs(xx - 7.5) / T                   # V ripples pointing downstream
        ch = (t % 1.0) < .14
        rgb[ch] = rgb[ch] * .8 + np.array(pal[-1], np.float32) * .2
        foam = (fast > .84) & (bay(T, T) > .45)
        rgb[foam] = rgb[foam] * .45 + np.array(FOAM, np.float32) * .55
        _glints(rgb, r, f, 2)
        return rgb
    pal = {DEEP: WATER[0:4], SHALLOWS: WATER[2:6], LAKE_: LAKE[0:5], SWAMP_: SWAMP}[terr]
    v = np.full((T, T), .5 if terr in (SHALLOWS, SWAMP_) else .42, np.float32)
    amp = 1.0 if terr in (SHALLOWS, SWAMP_) else .75
    for k in range(3):
        kx, ky = int(r.integers(-2, 3)), int(r.integers(-2, 3))
        if kx == 0 and ky == 0:
            kx = 1
        ph = r.random()
        v += (.12, .08, .05)[k] * amp * np.sin(2 * np.pi * (kx * xx / T + ky * yy / T + (1 if k < 2 else -1) * p + ph))
    drift = _tile_shift(np.tile(pna(4, 4, seed + 2, 8), (2, 2)), f, f // 2)       # slow cloudy mottling
    v += .16 * (drift - .5) + .08 * (pn(4, seed) - .5)
    rgb = pick(pal, v, 1.0)
    # long, slow wave lines: one light crest sliding across the tile each loop
    crest = np.sin(2 * np.pi * ((xx + yy * (1 + var % 2)) / T + p + r.random())) + .5 * (pn(2, 400 + var + terr) - .5)
    hi = crest > (1.2 if terr == DEEP else 1.08)
    rgb[hi] = rgb[hi] * .55 + np.array(pal[-1], np.float32) * .45
    if terr == SHALLOWS:
        sand = pn(8, 500 + var) > .56
        rgb[sand] = rgb[sand] * .72 + np.array(SAND[1], np.float32) * .28
    _glints(rgb, r, f, 2 if terr in (DEEP, LAKE_) else 1)
    if terr == SWAMP_:
        _lilies(rgb, var, f)
    return rgb


def water_frame(terr, var, f):
    return _water_frame(terr, var % VARIANTS[terr], f % NF).copy()


def _lilies(rgb, var, f):
    r = np.random.default_rng(900 + var)
    for k in range((0, 1, 0, 2)[var % 4]):
        cx, cy, rad = int(r.integers(4, 12)), int(r.integers(4, 12)), 3 - int(k % 2 == 1)
        bob = int(round(math.sin(2 * math.pi * (f / NF + r.random())) * .6))
        notch = r.random() * 6.28
        for y in range(-rad, rad + 1):
            for x in range(-rad, rad + 1):
                d = x * x + y * y
                if d > rad * rad + 1:
                    continue
                if math.cos(math.atan2(y, x) - notch) > .9 and d > 1:      # the pad's slit
                    continue
                c = LILY[0] if d > (rad - 1) ** 2 else LILY[1] if (x + y) % 3 else LILY[2]
                px, py = cx + x, cy + y + bob
                if 0 <= px < T and 0 <= py < T:
                    rgb[py, px] = c
        if r.random() < .4:                                              # a pink flower
            rgb[cy + bob, cx] = PETAL[1]
            rgb[cy + bob - 1, cx] = PETAL[0]


@lru_cache(maxsize=None)
def _ground_tile(terr, var):
    r = np.random.default_rng(10 + terr * 10 + var)
    if terr in WATERS:
        return water_frame(terr, var, 0)
    s = 40 + terr * 10 + var
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    if terr in (GRASS_, GRASSD_):
        pal, other = (GRASS, GRASSD) if terr == GRASS_ else (GRASSD, GRASS)
        v = .62 + .5 * (pn(8, s) - .5) + .2 * (pn(4, s + 1) - .5)
        rgb = pick(pal, v, 1.2)
        if var >= 1:      # patches of the neighbouring shade: light and dark grass grow into each other
            cut = .8 - .04 * var
            m = pn(8, s + 9) > cut
            rgb[m] = pick(other, v, 1.2)[m]
        for k in range(3):
            x, y = int(r.integers(2, T - 2)), int(r.integers(3, T - 1))
            for j, c in enumerate((pal[1], pal[3], pal[4])):
                rgb[y - j, x + (j - 1)] = c if j else pal[1]
        if var == 3 and terr == GRASS_:
            rgb[int(r.integers(3, 13)), int(r.integers(3, 13))] = (176, 168, 120)
        return rgb
    if terr == SAND_:
        v = .55 + .26 * (pn(8, s) - .5) + .16 * (pn(4, s + 1) - .5) + .06 * np.sin((yy * 2 + xx) * 2 * np.pi / T * 2)
        rgb = pick(SAND, v, 1.0)
        if var > 1:
            rgb[int(r.integers(2, 14)), int(r.integers(2, 14))] = (214, 196, 180)
        return rgb
    if terr == WIDEBEACH:
        v = .72 + .2 * (pn(8, s) - .5) + .07 * np.sin(2 * np.pi * (yy + 3 * pn(8, s + 5)) / T * 2)
        return pick(SAND[1:], v, .9)
    if terr == WETSAND:
        v = .45 + .3 * (pn(8, s) - .5) + .12 * np.sin(2 * np.pi * (xx * 2 + yy) / T) * (pn(4, s + 2) > .4)
        return pick(WET, v, 1.0)
    if terr == FORESTFLOOR:
        v = .5 + .55 * (pn(4, s) - .5) + .25 * (pn(2, s + 1) - .5)
        rgb = pick(FOREST, v, 1.2)
        if var % 2:
            for k in range(3):
                rgb[int(r.integers(1, T - 1)), int(r.integers(1, T - 1))] = TRUNK[1]
        if var == 4:
            m = pn(8, s + 3) > .8
            rgb[m] = pick(GRASSD, v, 1.2)[m]
        return rgb
    return _rock_tile(terr, var, s, r)


def _rock_tile(terr, var, s, r):
    """Six stone patterns per level (slabs, strata, boulders, each twice) that all tile with each other."""
    pal = ROCK if terr == ROCKGROUND else ROCKH
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    kind = var % 3
    tone = (.58 if terr == ROCKGROUND else .74) + .3 * (pn(2, s + 7) - .5) + .12 * (pn(4, s + 8) - .5)
    if kind == 0:         # cracked slabs
        pts = r.random((6, 2)) * T
        best = np.full((T, T), 1e9, np.float32); second = best.copy(); idx = np.zeros((T, T), int)
        for i, (px, py) in enumerate(pts):
            dmin = np.full((T, T), 1e9, np.float32)
            for ox in (-T, 0, T):
                for oy in (-T, 0, T):
                    dmin = np.minimum(dmin, np.hypot(xx + .5 - px - ox, yy + .5 - py - oy))
            upd = dmin < best
            second = np.where(upd, best, np.minimum(second, dmin))
            idx = np.where(upd, i, idx)
            best = np.where(upd, dmin, best)
        v = tone + .12 * (idx / 6 - .5) * 2 + .22 * (pn(4, s) - .5)
        rgb = pick(pal, v, 1.0)
        rgb[(second - best) < 1.1] = pal[0]
    elif kind == 1:       # strata, like layered rock seen from above
        warp = 1.4 * pn(4, s)
        wave = np.sin(2 * np.pi * (yy / T * 3 + warp + .3 * np.sin(2 * np.pi * xx / T)))
        v = tone + .22 * wave + .2 * (pn(4, s + 1) - .5)
        rgb = pick(pal, v, 1.0)
        line = (wave < -.93) & (pn(2, s + 2) > .35)
        rgb[line] = pal[0]
    else:                 # boulders
        rgb = pick(pal, tone + .1 * (pn(4, s) - .5), 1.0)
        for k in range(3):
            cx, cy, rad = r.random() * T, r.random() * T, 3.2 + r.random() * 2.4
            for ox in (-T, 0, T):
                for oy in (-T, 0, T):
                    dx, dy = xx + .5 - cx - ox, yy + .5 - cy - oy
                    d = np.hypot(dx, dy) / rad
                    m = d < 1
                    lit = tone + .4 * (-(dx * -.6 + dy * -.8) / (rad + 1e-6)) * -1 * -1 + .3 * (1 - d) - .1
                    cols = pick(pal, lit, 1.0)
                    cols[d > .8] = pal[0]
                    rgb[m] = cols[m]
    return rgb


def ground_tile(terr, var):
    return _ground_tile(terr, var % VARIANTS[terr]).copy()


# ============================================================ terrain: corner blends
# pairs that can touch, with how the join looks: (a, b, style)
PAIRS = [
    (DEEP, SHALLOWS, "soft"), (SHALLOWS, WETSAND, "foam"), (WETSAND, SAND_, "soft"),
    (WETSAND, WIDEBEACH, "soft"), (SAND_, WIDEBEACH, "soft"), (SAND_, GRASS_, "rim_grass"),
    (WIDEBEACH, GRASS_, "rim_grass"), (GRASS_, GRASSD_, "patch"), (GRASSD_, FORESTFLOOR, "patch"),
    (SAND_, ROCKGROUND, "rim_rock"), (GRASS_, ROCKGROUND, "rim_rock"), (GRASSD_, ROCKGROUND, "rim_rock"),
    (FORESTFLOOR, ROCKGROUND, "rim_rock"), (ROCKGROUND, ROCKHIGH, "rockmix"),
    (LAKE_, WETSAND, "foam_lake"), (LAKE_, SAND_, "foam_lake"), (LAKE_, GRASS_, "foam_lake"),
    (LAKE_, GRASSD_, "foam_lake"), (SWAMP_, GRASSD_, "swamp"), (SWAMP_, FORESTFLOOR, "swamp"),
    (SWAMP_, GRASS_, "swamp"),
    (RIVER_, GRASS_, "river_bank"), (RIVER_, GRASSD_, "river_bank"), (RIVER_, SAND_, "river_bank"),
    (RIVER_, WETSAND, "river_bank"), (RIVER_, FORESTFLOOR, "river_bank"), (RIVER_, ROCKGROUND, "river_bank"),
    (RIVER_, SHALLOWS, "river_mouth"), (RIVER_, LAKE_, "merge"),
]
DIAG = .55          # how much of the corner field is the diamond (45 degree) one; the rest is bilinear (round)


def corner_field(mask):
    """How strongly a tile belongs to terrain b, from its four corners (bits: 1=TL 2=TR 4=BR 8=BL).
    Mixes a bilinear field (round cones) with a diamond one (45 degree chamfers and trapezoids). Both equal the
    straight blend between the two corners along every tile edge, so neighbouring tiles always agree."""
    c = [(mask >> i) & 1 for i in range(4)]
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    u, v = (xx + .5) / T, (yy + .5) / T
    bil = c[0] * (1 - u) * (1 - v) + c[1] * u * (1 - v) + c[2] * u * v + c[3] * (1 - u) * v
    w = [np.clip(1 - (u + v), 0, 1), np.clip(1 - ((1 - u) + v), 0, 1),
         np.clip(1 - ((1 - u) + (1 - v)), 0, 1), np.clip(1 - (u + (1 - v)), 0, 1)]
    nb = sum(c)
    dia = sum(w[i] for i in range(4) if c[i]) if nb <= 2 else 1 - sum(w[i] for i in range(4) if not c[i])
    return (1 - DIAG) * bil + DIAG * dia, u, v


def blend_tile(a, b, mask, f, style):
    """Corner tile: corners with bit set are terrain b, others a."""
    fld, u, v = corner_field(mask)
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    env = np.clip(np.minimum(np.minimum(u, 1 - u), np.minimum(v, 1 - v)) * 5, 0, 1)   # 0 on the edges: neighbours agree
    k = a * 13 + b
    wob = 1.35 if style in ("patch", "soft", "merge", "river_mouth") else 1.0
    fld = fld + wob * (.22 * (pn(4, 900 + k) - .5) + .12 * (pn(2, 950 + k) - .5)) * env
    bayer = bay(T, T)
    A = water_frame(a, 0, f) if a in WATERS else ground_tile(a, 0)
    B = water_frame(b, 0, f) if b in WATERS else ground_tile(b, 0)
    thr = .5
    if style in ("foam", "foam_lake"):
        thr = .5 + .07 * math.sin(2 * math.pi * f / NF)          # the wash eases in and out
    out = np.where((fld > thr)[..., None], B, A)
    d = fld - thr                                                # >0 on the b side
    gy, gx = np.gradient(fld)
    lit = (.6 * gx + .8 * gy) / (np.hypot(gx, gy) + 1e-4)         # +1 where the b edge faces the light (north-west)
    sh = np.array(SHADOW, np.float32)
    if style in ("soft", "merge", "river_mouth"):
        w = .2 if style == "soft" else .34
        zone = np.abs(d) < w
        mix = d / w * .5 + .5
        out = np.where(zone[..., None], np.where((bayer < mix)[..., None], B, A), out)
        if style == "river_mouth":
            fo = zone & (bayer > .6) & (pn(2, 960 + k) > .45)
            out[fo] = out[fo] * .6 + np.array(FOAM, np.float32) * .4
    elif style == "patch":                                        # wide, patchy, noisy: no hard line at all
        w = .42
        zone = np.abs(d) < w
        n2 = (pn(4, 970 + k) - .5) * .5 * env
        mix = np.clip(d / w * .5 + .5 + n2, 0, 1)
        out = np.where(zone[..., None], np.where((bayer < mix)[..., None], B, A), out)
    elif style == "rim_grass":
        rim = (d > 0) & (d < .07)
        out[rim & (bayer > .35)] = GRASS[0]
        fr = (d <= 0) & (d > -.07) & (bayer > .55)
        out[fr] = SAND[1]
    elif style in ("rim_rock", "rockmix"):
        hi = ROCK[4] if style == "rim_rock" else ROCKH[4]
        lo = ROCK[0]
        rim = (d > 0) & (d < (.12 if style == "rim_rock" else .1))
        out[rim & (lit > .25)] = hi
        out[rim & (lit < -.25)] = lo
        out[(d > 0) & (d < .035)] = lo
        # south-facing edges become a real cliff face: a half-tile band of streaked, darker stone under a bright lip
        gyn = gy / (np.hypot(gx, gy) + 1e-4)
        sf = np.clip(-gyn * 1.4, 0, 1)
        fpal = [(34, 32, 34), CLIFF[0], CLIFF[1]] if style == "rim_rock" else [CLIFF[0], CLIFF[1], CLIFF[2]]
        face = (d > 0) & (d < .56) & (sf > .4)
        streak = pn(8, 990 + k)[yy.astype(int) % T, (xx * 1.0).astype(int) % T] + .6 * np.sin(xx * 2.3 + 3 * pn(2, 991))
        fi = np.where(d < .16, 0, np.where(d < .38, 1, 2))
        fi = np.where((streak > .85) & (fi > 0), fi - 1, fi)
        for lvl in range(3):
            out[face & (fi == lvl)] = fpal[lvl]
        out[face & (d > .52)] = (ROCKH[4] if style == 'rim_rock' else ROCKH[3])                               # the sunlit lip along the top
        out[face & (d < .03)] = lo
        cast = (d <= 0) & (d > -.2) & (lit < -.1) & (bayer > .3)         # shadow thrown onto the ground side
        out[cast] = out[cast] * .74 + sh * .26
        edge = (d <= 0) & (d > -.05)
        out[edge] = out[edge] * .85 + sh * .15
        out = np.where(((d > 0) & (d < .22) & (lit > .0) & (bayer > .5))[..., None],
                       out * .93 + np.array(hi, np.float32) * .07, out)
    elif style in ("foam", "foam_lake"):
        water_is_a = a in WATERS
        dw = -d if water_is_a else d                              # >0 into the water
        band = (dw > 0) & (dw < (.09 if style == "foam" else .05))
        out[band & (bayer > (.2 if style == "foam" else .4))] = FOAM
        if style == "foam":
            # the previous wave trails behind, then joins the new one as it comes back in
            lag = .12 + .05 * math.sin(2 * math.pi * (f / NF - .22))
            band2 = (dw > lag) & (dw < lag + .05) & (bayer > .5) & (pn(2, 980) > .3)
            out[band2] = out[band2] * .5 + np.array(FOAM, np.float32) * .5
            wet = (dw < 0) & (dw > -.12)
            out[wet] = out[wet] * .82 + np.array(WET[0], np.float32) * .18
        else:
            wet = (dw < 0) & (dw > -.1)
            out[wet] = out[wet] * .85 + np.array(WET[0], np.float32) * .15
    elif style == "river_bank":
        water_is_a = a in WATERS
        dw = -d if water_is_a else d
        band = (dw > 0) & (dw < .04) & (bayer > .35)
        out[band] = out[band] * .55 + np.array(FOAM, np.float32) * .45
        deep = (dw > .04) & (dw < .12)
        out[deep] = out[deep] * .88 + sh * .12
        wet = (dw < 0) & (dw > -.1) & (bayer > .3)
        out[wet] = out[wet] * .84 + np.array(WET[0], np.float32) * .16
    elif style == "swamp":
        water_is_a = a in WATERS
        dw = -d if water_is_a else d
        mud = (dw < 0) & (dw > -.1) & (bayer > .3)
        out[mud] = out[mud] * .7 + np.array(FOREST[0], np.float32) * .3
        rim = (dw > 0) & (dw < .05) & (bayer > .5)
        out[rim] = out[rim] * .6 + np.array(SWAMP[0], np.float32) * .4
    return out
