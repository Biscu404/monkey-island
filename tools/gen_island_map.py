#!/usr/bin/env python3
"""Builds scripts/map_data.gd (the whole island, as data) from the island plan.

    python tools/gen_island_map.py            # writes scripts/map_data.gd + docs/maps/walkable-map.png + prints the report
    python tools/gen_island_map.py --check    # report only (no files), non-zero exit if a rule fails

Inputs
  docs/maps/map-schematic.svg   Biscu's level-design schematic (coastline, mountains, forests, rivers, trails)
  docs/maps/island-sites.csv    every site (spawns, water, berries, aircraft ...) in plan units
  the numbers below              what Biscu confirmed on 2026-12-18 (north region, 6 north islands, bigger rounder
                                 lake moved north, wide beaches, 3 southern water spots) and the scale rule of
                                 docs/map-scale-handoff.md

Units: everything here is in PLAN units (1 grid square = 1,500). The game multiplies them by ONE number,
MAP_SCALE in scripts/tune.gd, which this script recommends (route of 93,600 world units = 12 min at 130 u/s).
Needs: shapely (pip install shapely), Pillow.
"""
import csv, json, math, os, re, sys
from shapely.geometry import Polygon, LineString, Point, box, MultiPolygon
from shapely.ops import unary_union
from shapely import affinity

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SVG = os.path.join(ROOT, "docs", "maps", "map-schematic.svg")
CSV = os.path.join(ROOT, "docs", "maps", "island-sites.csv")
OUT_GD = os.path.join(ROOT, "scripts", "map_data.gd")
OUT_PNG = os.path.join(ROOT, "docs", "maps", "walkable-map.png")

K = 15.0                      # svg units -> plan units (100 svg = one 1,500 grid square)
H = 104.0 / 3.0               # one survivor height in world units
ROUTE_WORLD_LEN = 93600.0     # S1 -> S4 walk: 130 u/s * 720 s
BODY_R = 10.0                 # player collision radius (world units)
MIN_PASSAGE = 3.0 * H         # every passage must be at least this wide (world units): about 3 survivors abreast
GRID_W, GRID_H = 24000.0, 16500.0

# ----------------------------------------------------------------------------------------------
#  SVG helpers
# ----------------------------------------------------------------------------------------------

def read_svg():
    return open(SVG, encoding="utf8").read()


def flatten_path(d, steps=10):
    """SVG path data (M L Q C H V Z, abs and rel) -> list of subpaths, each a list of (x, y) in svg units."""
    toks = re.findall(r"[MmLlHhVvQqCcZz]|-?\d*\.?\d+(?:e-?\d+)?", d)
    subs, cur, i, cmd = [], [], 0, None
    x = y = sx = sy = 0.0
    def num():
        nonlocal i
        v = float(toks[i]); i += 1
        return v
    while i < len(toks):
        t = toks[i]
        if re.match(r"[A-Za-z]", t):
            cmd = t; i += 1
            if cmd in "Zz":
                if cur: subs.append(cur); cur = []
                x, y = sx, sy
                continue
        rel = cmd.islower()
        c = cmd.upper()
        if c == "M":
            nx, ny = num(), num()
            if rel: nx += x; ny += y
            if cur: subs.append(cur)
            cur = [(nx, ny)]; x, y = nx, ny; sx, sy = nx, ny
            cmd = "l" if rel else "L"
        elif c == "L":
            nx, ny = num(), num()
            if rel: nx += x; ny += y
            cur.append((nx, ny)); x, y = nx, ny
        elif c == "H":
            nx = num()
            if rel: nx += x
            cur.append((nx, y)); x = nx
        elif c == "V":
            ny = num()
            if rel: ny += y
            cur.append((x, ny)); y = ny
        elif c == "Q":
            x1, y1, nx, ny = num(), num(), num(), num()
            if rel: x1 += x; y1 += y; nx += x; ny += y
            for k in range(1, steps + 1):
                u = k / steps
                cur.append(((1-u)**2*x + 2*(1-u)*u*x1 + u*u*nx, (1-u)**2*y + 2*(1-u)*u*y1 + u*u*ny))
            x, y = nx, ny
        elif c == "C":
            x1, y1, x2, y2, nx, ny = num(), num(), num(), num(), num(), num()
            if rel: x1 += x; y1 += y; x2 += x; y2 += y; nx += x; ny += y
            for k in range(1, steps + 1):
                u = k / steps
                cur.append(((1-u)**3*x + 3*(1-u)**2*u*x1 + 3*(1-u)*u*u*x2 + u**3*nx,
                            (1-u)**3*y + 3*(1-u)**2*u*y1 + 3*(1-u)*u*u*y2 + u**3*ny))
            x, y = nx, ny
    if cur: subs.append(cur)
    return subs


def P(pts):
    """svg-unit points -> plan-unit points."""
    return [(a * K, b * K) for a, b in pts]


def svg_elements(svg):
    out = {}
    for gid, body in re.findall(r'<g id="([^"]+)"[^>]*>(.*?)(?=<g id=|</svg>)', svg, re.S):
        out[gid] = body
    return out


def paths_in(body):
    res = []
    for m in re.finditer(r'<path d="([^"]+)"([^>]*)>', body):
        res.append((m.group(1), m.group(2)))
    return res


# ----------------------------------------------------------------------------------------------
#  The plan
# ----------------------------------------------------------------------------------------------

def jpg(px, py):
    """map-requested.jpg pixel -> plan units (the jpg's grid frame starts at 17,300 and is 117.06 px a square)."""
    return ((px - 17.0) / 117.06 * 1500.0, (py - 300.0) / 117.06 * 1500.0)


def blob(cx, cy, rx, ry, seed, n=28, wob=0.08):
    """A rounded irregular island or lake outline."""
    import random
    rng = random.Random(seed)
    ph = [rng.uniform(0, math.tau) for _ in range(3)]
    pts = []
    for i in range(n):
        a = math.tau * i / n
        r = 1.0 + wob * (math.sin(2 * a + ph[0]) * 0.6 + math.sin(3 * a + ph[1]) * 0.3 + math.sin(5 * a + ph[2]) * 0.2)
        pts.append((cx + math.cos(a) * rx * r, cy + math.sin(a) * ry * r))
    return pts


class Plan:
    pass


def build():
    svg = read_svg()
    g = svg_elements(svg)
    pl = Plan()
    # --- mainland coastline (the schematic's #main path)
    d_main = re.search(r'<path id="main" d="([^"]+)"', svg).group(1)
    main = Polygon(P(flatten_path(d_main, 12)[0])).buffer(0)
    # --- north region (Biscu's red outline on map-requested.jpg) and the north archipelago
    nr_px = [(825, 383), (835, 195), (975, 102), (1163, 66), (1385, 83), (1550, 124), (1678, 230), (1692, 370), (1575, 430), (1380, 395), (1240, 372)]
    north_region = Polygon([jpg(*p) for p in nr_px]).buffer(0)
    pl.north_region_raw = north_region
    # smooth the hand drawn outline a little so it reads as a coast
    north_region = north_region.buffer(250).buffer(-250).buffer(-120).buffer(120)
    islet_px = [(1702, 67, 40, 28), (1760, 160, 52, 36), (1830, 252, 36, 25), (1737, 325, 40, 30), (1818, 406, 32, 22)]
    pl.north_islands = []
    for i, (px, py, rx, ry) in enumerate(islet_px):
        cx, cy = jpg(px, py)
        pl.north_islands.append(Polygon(blob(cx, cy, rx / 117.06 * 1500.0 * 0.82, ry / 117.06 * 1500.0 * 0.82, 40 + i, 18, 0.12)))
    # --- small islands from the schematic (north pair, reef islet, south pair) and the lake islet
    coast_body = g["Coast-and-beaches"]
    islands = []
    for d, attrs in paths_in(coast_body):
        if "F7D997" in attrs and "487F80" in attrs and 'stroke-width="1.7"' in attrs:
            for sub in flatten_path(d):
                if len(sub) >= 3:
                    islands.append(Polygon(P(sub)).buffer(0))
    pl.svg_islands = islands          # 2 north + 1 reef + 2 south ... (some sub shapes)
    hyd = paths_in(g["Hydrology"])
    pl.lake_islet = None
    for d, a in hyd:
        if 'fill="#F7D997"' in a and "064A72" in a:
            pl.lake_islet = Polygon(P(flatten_path(d)[0]))
    # --- lake: bigger, rounder, moved north (centre and radius are the dials)
    pl.lake_c = (11950.0, 6800.0)
    pl.lake_r = 2700.0
    lake = Polygon(blob(pl.lake_c[0], pl.lake_c[1], pl.lake_r, pl.lake_r, 11, 64, 0.035))
    pool = [flatten_path(d)[0] for d, a in hyd if 'fill="#6BBCE0"' in a and "1.7" in a and "stroke-width=\"1.7\"" in a]
    pool_poly = Polygon(P(pool[0])) if pool else None
    pl.lake = unary_union([lake, pool_poly.buffer(0)]) if pool_poly is not None else lake
    # --- terrain polygons
    terr = paths_in(g["Terrain"])
    fills = {}
    for d, a in terr:
        m = re.search(r'fill="(#[0-9A-Fa-f]{6})"', a)
        if m and 'fill="none"' not in a:
            fills.setdefault(m.group(1).upper(), []).append(Polygon(P(flatten_path(d)[0])).buffer(0))
    forests = fills["#85BE8D"]          # Great Forest, East Wood, Small Grove (in file order)
    meadow = fills["#C0DB85"][0]
    ridges = fills["#AFB4AD"]            # Northern Ridge, East Ridge
    volcano = fills["#DA9473"][0]
    pl.forests = {"Great Forest": forests[0], "East Wood": forests[1], "Small Grove": forests[2]}
    pl.meadow = meadow
    pl.ridges = {"Northern Ridge": ridges[0], "East Ridge": ridges[1]}
    pl.volcano = volcano
    # --- rivers (centre lines, svg -> plan). west outlet, east outlet, waterfall stream
    rv = [flatten_path(d)[0] for d, a in hyd if 'stroke="#6BBCE0"' in a and 'stroke-width="17"' in a]
    pl.river_stream, pl.river_west, pl.river_east = [P(r) for r in rv]
    pl.river_w = 17.0 * K
    # --- reef
    reef = paths_in(g["Reef-and-hazards"])
    pl.reef = [Polygon(P(flatten_path(d)[0])) for d, a in reef if "ED8676" in a]
    # --- trails (all of them are decor; the first is the S1 -> S4 trail over the Falls Bridge)
    trails = [flatten_path(d)[0:] for d, a in paths_in(g["Pirate-trails"]) if 'stroke-dasharray' in a]
    pl.trails_raw = []
    for subs in trails:
        for sub in subs:
            pl.trails_raw.append(P(sub))
    pl.main_trail_raw = pl.trails_raw[0]
    pl.crash = [P(flatten_path(d)[0]) for d, a in paths_in(g["Crash-trajectory"]) if "AB2D6B" in a and "stroke-dasharray" in a][0]
    pl.land_main = main
    pl.land_north = north_region
    return pl, g




# ----------------------------------------------------------------------------------------------
#  Design decisions on top of the schematic (all in plan units / svg units noted)
# ----------------------------------------------------------------------------------------------

# S1 -> S4 route (svg units): the schematic's trail over the Falls Bridge, bent north around the new, bigger lake.
ROUTE_SVG = [(89, 475), (164, 465), (251, 450), (327, 433), (412, 400), (480, 393), (566, 378), (600, 340), (640, 298), (690, 274),
             (708, 253), (741, 251), (772, 251), (800, 254), (850, 262), (905, 278), (949, 322), (1012, 393), (1075, 398), (1141, 429), (1232, 442),
             (1292, 476), (1350, 512), (1405, 551), (1467, 542)]

# wide beaches (svg boxes): south-west hook, and the land south of the Reef Gulf
WIDE_BEACH_SVG = [(90, 735, 340, 995), (880, 790, 1260, 995)]
BEACH_THIN = 17.5 * K
BEACH_WIDE = 70.0 * K

# crossings: (kind, name, river, plan x, plan y, half width along the river in WORLD units)
BRIDGE_HALF_W = 140.0       # a fallen tree: about 8 survivors across
FORD_HALF_W = 320.0         # a ford: a wide shallow
SOUTH_WATER = [("Small Grove spring", 6750.0, 12750.0, 4, "sips", "Steady refill."),
               ("Crash Beach rock pool", 11250.0, 14250.0, 6, "sips", "Rain refill."),
               ("Reef Gulf south spring", 15750.0, 12750.0, 4, "sips", "Steady refill.")]


def read_sites():
    rows = list(csv.DictReader(open(CSV, encoding="utf8")))
    return [dict(type=r["type"], name=r["name"], grid=r["grid"], x=float(r["x_east_from_grid_origin"]), y=float(r["y_south_from_grid_origin"]),
                 cap=r["capacity"], unit=r["unit"], group=r["shared_stock_group"], notes=r["notes"]) for r in rows]


def polys_of(geom):
    if geom.is_empty:
        return []
    if isinstance(geom, Polygon):
        return [geom]
    return [p for p in getattr(geom, "geoms", []) if isinstance(p, Polygon) and not p.is_empty]


def river_poly(line_pts, w):
    return LineString(line_pts).buffer(w / 2.0, cap_style="round", join_style="round", resolution=6)


def ring(poly):
    return [(round(x, 1), round(y, 1)) for x, y in list(poly.exterior.coords)[:-1]]


def simplify(g, tol=18.0):
    return g.simplify(tol, preserve_topology=True)


def compute():
    pl, g = build()
    sites = read_sites()
    # --- land (mainland + north region). holes (sea pockets) become water.
    # the North Pass leads north between the two ridges; the isthmus carries it across the strait into the north region
    isthmus = Polygon([(13650.0, 800.0), (14550.0, 800.0), (14650.0, 1900.0), (13500.0, 1900.0)])
    land = unary_union([pl.land_main, pl.land_north, isthmus]).buffer(0)
    pl.land = land
    pl.isthmus = isthmus
    nfx, nfy = 17400.0, -1300.0
    pl.forests["North Forest"] = Polygon(blob(nfx, nfy, 2600.0, 1500.0, 77, 26, 0.12))
    land_polys = polys_of(land)
    holes = [Polygon(h) for p in land_polys for h in p.interiors]
    # --- beaches: the green inner polygon is the land pulled in by a thin strip, or a wide one inside the wide-beach boxes
    thin = land.buffer(-BEACH_THIN)
    zone = unary_union([box(a * K, b * K, c * K, d * K) for a, b, c, d in WIDE_BEACH_SVG]).buffer(-700).buffer(700)
    grass = thin
    steps = 6
    for k in range(1, steps + 1):          # the beach widens in steps inside the zones, so the edge is not a straight cut
        zk = zone.buffer((steps - k) * 330.0)
        inner_k = land.buffer(-(BEACH_THIN + (BEACH_WIDE - BEACH_THIN) * k / steps))
        grass = grass.difference(zk.difference(inner_k))
    grass = grass.buffer(150).buffer(-150).buffer(0)
    pl.grass = grass
    # --- rivers: the west and east outlets start at the lake shore; the waterfall stream is as drawn
    lake = pl.lake
    cx, cy = pl.lake_c
    def to_lake(pts, first=True):
        pts = list(pts)
        p0 = pts[0]
        a = math.atan2(p0[1] - cy, p0[0] - cx)
        edge = (cx + math.cos(a) * pl.lake_r * 0.97, cy + math.sin(a) * pl.lake_r * 0.97)
        return [edge] + pts
    rw = to_lake(pl.river_west)
    # the east outlet: drop the part that is inside the lake now
    east_line = LineString(pl.river_east)
    east_out = east_line.difference(lake)
    east_pts = list(east_out.geoms[-1].coords) if hasattr(east_out, "geoms") else list(east_out.coords)
    re_ = to_lake(east_pts)
    pl.rivers = {"stream": pl.river_stream, "west": rw, "east": re_}
    pl.river_polys = {k: river_poly(v, pl.river_w) for k, v in pl.rivers.items()}
    # --- crossings
    def snap_on(river, x, y):
        ln = LineString(pl.rivers[river])
        d = ln.project(Point(x, y))
        p = ln.interpolate(d)
        q = ln.interpolate(min(d + 60.0, ln.length))
        q0 = ln.interpolate(max(d - 60.0, 0))
        tx, ty = q.x - q0.x, q.y - q0.y
        n = math.hypot(tx, ty) or 1.0
        return p.x, p.y, tx / n, ty / n
    S = {s["name"]: s for s in sites}
    fall_x, fall_y = 741 * K, 251 * K      # the Falls Bridge sits on the route where it crosses the stream
    cross = []
    for kind, name, river, sx, sy in [("bridge", "Falls Bridge", "stream", fall_x, fall_y),
                                      ("bridge", "West Bridge", "west", S["West Bridge"]["x"], S["West Bridge"]["y"]),
                                      ("bridge", "Gulf Bridge", "east", S["Gulf Bridge"]["x"], S["Gulf Bridge"]["y"]),
                                      ("ford", "Ford 1", "west", S["Ford 1"]["x"], S["Ford 1"]["y"]),
                                      ("ford", "Ford 2", "west", S["Ford 2"]["x"], S["Ford 2"]["y"]),
                                      ("ford", "Ford 3", "east", S["Ford 3"]["x"], S["Ford 3"]["y"])]:
        px, py, tx, ty = snap_on(river, sx, sy)
        cross.append(dict(kind=kind, name=name, x=px, y=py, tx=tx, ty=ty, half_w=BRIDGE_HALF_W if kind == "bridge" else FORD_HALF_W))
    pl.cross = cross
    return pl, g, sites


def crossing_rect(c, scale, extra=0.0):
    """The passable rectangle of a crossing, in plan units: half_w is along the river, half length reaches both banks."""
    hw = c["half_w"] / scale
    hl = pl_river_w / 2.0 * 1.0 + 420.0 + extra
    tx, ty = c["tx"], c["ty"]
    nx, ny = -ty, tx
    pts = []
    for sx, sy in [(-1, -1), (1, -1), (1, 1), (-1, 1)]:
        pts.append((c["x"] + tx * hw * sx + nx * hl * sy, c["y"] + ty * hw * sx + ny * hl * sy))
    return Polygon(pts)

pl_river_w = 17.0 * K



# ----------------------------------------------------------------------------------------------
#  Walkability, scale, checks
# ----------------------------------------------------------------------------------------------

def blockers(pl, scale):
    """Everything that stops walking, in plan units (river bands already have the crossings cut out)."""
    solid = [*pl.ridges.values(), pl.volcano, pl.lake]
    rivers = unary_union(list(pl.river_polys.values()))
    cuts = unary_union([crossing_rect(c, scale) for c in pl.cross])
    return unary_union(solid + [rivers.difference(cuts)])


ROUTE_ENDS = {}      # filled in by compute_route(): the snapped S1 and S4 spawn positions (plan units)


def route_plan(pl):
    pts = [(x * K, y * K) for x, y in ROUTE_SVG]
    if ROUTE_ENDS:
        pts[0] = ROUTE_ENDS["S1"]
        pts[-1] = ROUTE_ENDS["S4"]
    return pts


def route_len(pts):
    return sum(math.dist(a, b) for a, b in zip(pts, pts[1:]))


def analyse(pl, sites, scale):
    """Returns the report dict. Geometry is scaled to WORLD units for the clearance tests."""
    rep = {}
    walk = pl.land.difference(blockers(pl, scale))
    wk = affinity.scale(walk, xfact=scale, yfact=scale, origin=(0, 0))
    rep["walk_world"] = wk
    r_pass = MIN_PASSAGE / 2.0
    eroded = wk.buffer(-r_pass)
    comps = polys_of(eroded)
    rep["comps"] = comps
    return rep



# ----------------------------------------------------------------------------------------------
#  Overview picture
# ----------------------------------------------------------------------------------------------

def render(pl, sites, scale, path, extra=None, width=1700):
    from PIL import Image, ImageDraw, ImageFont
    x0, y0, x1, y1 = -600.0, -4300.0, 24400.0, 16300.0
    k = width / (x1 - x0)
    W, Hh = width, int((y1 - y0) * k)
    im = Image.new("RGB", (W, Hh), "#a6d4df")
    d = ImageDraw.Draw(im)
    def tp(x, y):
        return ((x - x0) * k, (y - y0) * k)
    def fill(geom, col, outline=None):
        for pg in polys_of(geom):
            d.polygon([tp(*p) for p in pg.exterior.coords], fill=col, outline=outline)
            for h in pg.interiors:
                d.polygon([tp(*p) for p in h.coords], fill="#a6d4df")
    def line(pts, col, w=2):
        d.line([tp(*p) for p in pts], fill=col, width=w, joint="curve")
    fill(pl.land.buffer(450), "#c6e9e7")
    for isl in pl.svg_islands + pl.north_islands:
        fill(isl.buffer(260), "#c6e9e7"); fill(isl, "#f7d997", "#487f80")
    fill(pl.land, "#f7d997", "#487f80")
    fill(pl.grass, "#e2eabd")
    fill(pl.meadow, "#c0db85", "#7b9c4b")
    for f in pl.forests.values():
        fill(f, "#85be8d", "#428861")
    for r in pl.ridges.values():
        fill(r, "#afb4ad", "#657469")
    fill(pl.volcano, "#da9473", "#a75b38")
    for rp in pl.river_polys.values():
        fill(rp, "#6bbce0")
    fill(pl.lake, "#6bbce0", "#064a72")
    if pl.lake_islet is not None:
        fill(pl.lake_islet, "#f7d997", "#064a72")
    for rf in pl.reef:
        fill(rf, "#ed8676")
    for t in pl.trails_raw:
        line(t, "#966232", 1)
    line(route_plan(pl), "#d00000", 3)
    for c in pl.cross:
        rc = crossing_rect(c, scale)
        fill(rc, "#8b5a2b" if c["kind"] == "bridge" else "#bfe3f0", "#000000")
    if extra:
        extra(d, tp, fill)
    for s_ in sites:
        if s_["type"] == "Beach spawn":
            x, y = tp(s_["x"], s_["y"])
            d.ellipse([x - 7, y - 7, x + 7, y + 7], fill="#7a3fc0", outline="white")
            d.text((x + 9, y - 5), s_["name"], fill="#4b1a85")
    im.save(path)
    return im



# ----------------------------------------------------------------------------------------------
#  Placing things, checks, output
# ----------------------------------------------------------------------------------------------

def inside_point(land, x, y, depth):
    """A point on the land `depth` inside the shoreline, close to (x, y)."""
    from shapely.ops import nearest_points
    p = Point(x, y)
    inner = land.buffer(-depth)
    if inner.contains(p) and land.exterior_distance(p) < depth * 3.0 if hasattr(land, "exterior_distance") else False:
        return x, y
    if inner.is_empty:
        inner = land
    q = nearest_points(inner, p)[0]
    return q.x, q.y


def shore_point(land, x, y, depth):
    """Nearest shoreline point to (x, y), moved `depth` towards the land."""
    from shapely.ops import nearest_points
    p = Point(x, y)
    bd = land.boundary
    q = nearest_points(bd, p)[0]
    # inward direction: try both sides of the boundary
    for dx, dy in [(1, 0), (-1, 0), (0, 1), (0, -1), (0.7, 0.7), (-0.7, 0.7), (0.7, -0.7), (-0.7, -0.7)]:
        pass
    best = None
    for ang in range(0, 360, 15):
        a = math.radians(ang)
        c = (q.x + math.cos(a) * depth, q.y + math.sin(a) * depth)
        if land.contains(Point(c)) and land.boundary.distance(Point(c)) > depth * 0.9:
            dd = math.dist(c, (x, y))
            if best is None or dd < best[0]:
                best = (dd, c)
    return best[1] if best else (q.x, q.y)


def place(pl, sites, scale):
    """All the game's positions, in plan units, snapped onto walkable ground."""
    walk = pl.land.difference(blockers(pl, scale))
    out = {}
    S = {s["name"]: s for s in sites}
    spawns = []
    for n in ["S1", "S2", "S3", "S4", "S5", "S6", "S7", "S8"]:
        s = S[n]
        spawns.append(shore_point(pl.land, s["x"], s["y"], 300.0))
    out["spawns"] = spawns
    coco = [S_ for S_ in sites if S_["type"] == "Coconuts"]
    out["palms"] = [shore_point(pl.land, c["x"], c["y"], 330.0) for c in coco]
    out["palm_names"] = [c["name"] for c in coco]
    ck = S["Cockpit"]
    out["wreck"] = shore_point(pl.land, ck["x"], ck["y"], 420.0)
    sp = S["Great Forest spring"]
    out["spring"] = (sp["x"], sp["y"])
    # fishing: the Central Lake spot 4 on the south shore, standing on the shore, float out on the water
    f4 = S["Central Lake spot 4"]
    from shapely.ops import nearest_points
    q = nearest_points(pl.lake.exterior, Point(f4["x"], f4["y"]))[0]
    cx, cy = pl.lake_c
    ux, uy = q.x - cx, q.y - cy
    n = math.hypot(ux, uy)
    ux, uy = ux / n, uy / n
    out["fish_shore"] = (q.x, q.y)
    out["fish_out"] = (ux, uy)          # unit vector pointing away from the lake centre
    return out


def regions(pl):
    """Named areas for the on-screen label: polygons first, then the nearest labelled point."""
    polys = []
    for n, f in pl.forests.items():
        polys.append((n, f))
    polys += [("Big Berry Meadow", pl.meadow), ("Northern Ridge", pl.ridges["Northern Ridge"]), ("East Ridge", pl.ridges["East Ridge"]),
              ("Volcano", pl.volcano), ("Central Lake", pl.lake), ("North Region", pl.land_north), ("North Pass", pl.isthmus.union(Point(13335, 3075).buffer(900)))]
    return polys


AREA_POINTS = [("Great Forest", 5535, 4635), ("East Wood", 18000, 7155), ("Small Grove", 7290, 12945), ("Crash Beach", 11400, 14760), ("West Notch", 3030, 5000),
               ("West Bay", 3165, 9525), ("Southwest Hook", 3000, 14300), ("Hook Bay", 5500, 14400), ("Reef Gulf", 16320, 10095), ("Gulf Shore", 14500, 12200),
               ("East Coast", 21500, 9200), ("North Pass", 13335, 3075), ("Pirate camp", 4935, 3960), ("Lakeside", 13680, 6165), ("Waterfall", 11100, 3795),
               ("Big Berry Meadow", 8685, 11355), ("South Beach", 7245, 14820), ("Central Plain", 8000, 8000), ("South Meadows", 12000, 12000),
               ("North Archipelago", 22000, 0), ("North Region", 17000, -1000), ("North Bay", 12000, 500), ("Volcano", 16755, 4230), ("Open sea", 12000, 20000)]


def trees_in(poly, spacing, seed):
    import random
    rng = random.Random(seed)
    out = []
    minx, miny, maxx, maxy = poly.bounds
    y = miny
    while y < maxy:
        x = minx
        while x < maxx:
            px, py = x + rng.uniform(-0.4, 0.4) * spacing, y + rng.uniform(-0.4, 0.4) * spacing
            if poly.contains(Point(px, py)):
                out.append((round(px, 0), round(py, 0), round(rng.uniform(0.8, 1.25), 2)))
            x += spacing
        y += spacing
    return out


def fmt_poly(pts):
    if isinstance(pts, Polygon):
        pts = list(pts.exterior.coords)[:-1]
    return "PackedFloat32Array([" + ",".join(f"{x:.1f},{y:.1f}" for x, y in pts) + "])"


def fmt_list(polys):
    if not polys:
        return "[]"
    return "[\n\t" + ",\n\t".join(fmt_poly(p) for p in polys) + ",\n]"


def clean(geom, tol=14.0):
    return [simplify(pg, tol) for pg in polys_of(geom)]


def checks(pl, sites, scale, spots):
    """The rules of the task. Returns (lines, ok)."""
    lines, ok = [], True
    walk = pl.land.difference(blockers(pl, scale))
    wk = affinity.scale(walk, xfact=scale, yfact=scale, origin=(0, 0))
    eroded = wk.buffer(-MIN_PASSAGE / 2.0)
    comps = sorted(polys_of(eroded), key=lambda c: -c.area)
    main_c = comps[0]
    def inw(pt, tol=0.0):
        p_ = Point(pt[0] * scale, pt[1] * scale)
        return main_c.contains(p_) if tol == 0.0 else main_c.distance(p_) <= tol
    def mark(name, good, extra=""):
        nonlocal ok
        ok = ok and good
        lines.append(("PASS  " if good else "FAIL  ") + name + (("  " + extra) if extra else ""))
    for i, sp in enumerate(spots["spawns"]):
        mark(f"spawn S{i + 1} is on walkable ground, in the main connected area (passages >= {MIN_PASSAGE:.0f} wide)", inw(sp))
    targets = [("Great Forest", (5535, 4635)), ("East Wood", (18000, 7155)), ("Small Grove", (7290, 12945)), ("Big Berry Meadow", (8685, 11355)),
               ("Crash Beach", (11400, 14500)), ("West Notch", (3030, 5000)), ("Pirate camp", (4935, 3960)), ("Lakeside", (14900, 6900)),
               ("North Pass", (13335, 3075)), ("North Region", (17000, -600)), ("North Forest", (17400, -1300)), ("Southwest Hook", (3000, 14300)),
               ("Gulf shore", (14500, 12200)), ("East coast", (21500, 9200)), ("Volcano foot", (16755, 6200))]
    for n, pt in targets:
        mark(f"area reachable on foot: {n}", inw(pt))
    for i, pt in enumerate(spots["palms"]):
        mark(f"coconut grove reachable: {spots['palm_names'][i]}", inw(pt))
    mark("cockpit (the wreck) reachable", inw(spots["wreck"]))
    mark("spring reachable", inw(spots["spring"]))
    fs = spots["fish_shore"]; fx, fy = spots["fish_out"]
    mark("fishing stand reachable", inw((fs[0] + fx * 40.0 / scale, fs[1] + fy * 40.0 / scale), 120.0))
    # the S1 -> S4 route must sit inside the passable area with the full passage width
    rt = LineString([(x * scale, y * scale) for x, y in route_plan(pl)])
    outside = rt.difference(main_c.buffer(1.0))
    mark("the whole S1 to S4 route lies inside the passable area", outside.is_empty or outside.length < 1.0,
         "" if outside.is_empty else f"(outside by {outside.length:.0f} units near {tuple(round(v / scale) for v in outside.representative_point().coords[0])})")
    # crossings: each must be a real passage (rect inside the passable area at its centre)
    for c in pl.cross:
        mark(f"crossing {c['name']} is passable", inw((c["x"], c["y"])), f"({'bridge' if c['kind'] == 'bridge' else 'ford'}, {2 * c['half_w']:.0f} wide)")
    # blocked things stay blocked: a ridge point, a lake point, a river point away from crossings
    mark("a mountain, the lake and the sea are not walkable", not wk.contains(Point(pl.ridges['Northern Ridge'].representative_point().x * scale, pl.ridges['Northern Ridge'].representative_point().y * scale))
         and not wk.contains(Point(pl.lake_c[0] * scale, pl.lake_c[1] * scale)) and not wk.contains(Point(-1000, -1000)))
    # which walkable pieces are cut off at the full passage width? (reported, not failed: small corners)
    lost = polys_of(wk.difference(eroded.buffer(MIN_PASSAGE / 2.0 + 1)))
    big_lost = [p for p in lost if p.area > (3 * MIN_PASSAGE) ** 2]
    lines.append(f"info  narrow bits that need squeezing (area > 9 survivors wide): {len(big_lost)}")
    return lines, ok, wk, main_c


def report(pl, sites, scale, spots, wk):
    mainland = affinity.scale(pl.land, xfact=scale, yfact=scale, origin=(0, 0))
    b = mainland.bounds
    allb = unary_union([pl.land] + pl.svg_islands + pl.north_islands).bounds
    return {
        "scale": scale,
        "route_len_plan": route_len(route_plan(pl)),
        "route_len_world": route_len(route_plan(pl)) * scale,
        "land_width": (b[2] - b[0]), "land_height": (b[3] - b[1]),
        "all_width": (allb[2] - allb[0]) * scale, "all_height": (allb[3] - allb[1]) * scale,
        "land_area_M": mainland.area / 1e6,
        "walkable_area_M": wk.area / 1e6,
    }


def emit(pl, sites, scale, spots):
    walk_polys = None
    out = []
    def w(line):
        # Packed arrays are built by a constructor call, which GDScript does not accept in a const: use a static var
        if line.startswith("const ") and "PackedFloat32Array" in line:
            line = "static var " + line[6:]
        out.append(line)
    w("extends RefCounted")
    w("## Made by tools/gen_island_map.py from docs/maps/map-schematic.svg + island-sites.csv. Do not edit by hand:")
    w("## change the script (or the plan files) and run it again. All coordinates are PLAN units (1,500 = one grid square);")
    w("## the game multiplies them by T.MAP_SCALE (one number) to get world units. Polygons are flat [x, y, x, y ...] lists.")
    w("")
    L = route_len(route_plan(pl))
    w(f"const ROUTE_PLAN_LEN := {L:.1f}          # S1 to S4 along the trail over the Falls Bridge, in plan units")
    w(f"const RECOMMENDED_SCALE := {scale:.6f}   # 93,600 world units / ROUTE_PLAN_LEN (= 12 minutes at 130 units/s)")
    allg = unary_union([pl.land.buffer(700)] + [i.buffer(700) for i in pl.svg_islands + pl.north_islands])
    b = allg.bounds
    w(f"const BOUNDS := Rect2({b[0]:.0f}, {b[1]:.0f}, {b[2] - b[0]:.0f}, {b[3] - b[1]:.0f})")
    w("")
    w("# --- ground (drawn bottom to top) ---")
    w("const HALO := " + fmt_list(clean(unary_union([pl.land.buffer(520)] + [i.buffer(300) for i in pl.svg_islands + pl.north_islands]), 30)))
    w("const LAND := " + fmt_list(clean(pl.land, 10)))
    w("const ISLETS := " + fmt_list([simplify(i, 6) for i in pl.svg_islands + pl.north_islands]))
    w("const GRASS := " + fmt_list(clean(pl.grass, 14)))
    w("const MEADOW := " + fmt_list(clean(pl.meadow, 8)))
    names = list(pl.forests.keys())
    w("const FOREST_NAMES := " + json.dumps(names))
    w("const FORESTS := " + fmt_list([simplify(pl.forests[n], 8) for n in names]))
    w("const RIDGE_NAMES := " + json.dumps(list(pl.ridges.keys())))
    w("const RIDGES := " + fmt_list([simplify(r, 8) for r in pl.ridges.values()]))
    w("const VOLCANO := " + fmt_poly(list(simplify(pl.volcano, 8).exterior.coords)[:-1]))
    w("const REEF := " + fmt_list([simplify(r, 8) for r in pl.reef]))
    w("const LAKE := " + fmt_poly(list(simplify(pl.lake, 8).exterior.coords)[:-1]))
    w("const LAKE_ISLET := " + fmt_poly(list(pl.lake_islet.exterior.coords)[:-1]))
    w("const RIVER_WIDTH := " + f"{pl.river_w:.1f}")
    w("const CROSS_REACH := 420.0      # a crossing reaches this far (plan units) beyond the river banks on both sides")
    w("const RIVERS := " + fmt_list([[(round(x, 1), round(y, 1)) for x, y in pts] for pts in pl.rivers.values()]) + "   # centre lines: waterfall stream, west outlet, east outlet")
    w("const TRAILS := " + fmt_list(pl.trails_raw))
    w("const CRASH_PATH := " + fmt_poly(pl.crash))
    w("const ROUTE := " + fmt_poly(route_plan(pl)) + "   # S1 -> S4")
    w("")
    w("# --- crossings: [kind, name, x, y, along-river unit x, y, half width in WORLD units] ---")
    w("const CROSSINGS := [")
    for c in pl.cross:
        w(f'\t["{c["kind"]}", "{c["name"]}", {c["x"]:.1f}, {c["y"]:.1f}, {c["tx"]:.4f}, {c["ty"]:.4f}, {c["half_w"]:.0f}],')
    w("]")
    w("")
    w("# --- game spots (plan units) ---")
    w("const SPAWNS := " + fmt_poly(spots["spawns"]) + "   # S1..S8")
    w("const PALMS := " + fmt_poly(spots["palms"]) + "   # the 5 coconut groves")
    w("const PALM_NAMES := " + json.dumps(spots["palm_names"]))
    w(f"const WRECK := Vector2({spots['wreck'][0]:.1f}, {spots['wreck'][1]:.1f})   # the cockpit on Crash Beach")
    w(f"const SPRING := Vector2({spots['spring'][0]:.1f}, {spots['spring'][1]:.1f})   # Great Forest spring")
    w(f"const FISH_SHORE := Vector2({spots['fish_shore'][0]:.1f}, {spots['fish_shore'][1]:.1f})   # Central Lake, south shore")
    w(f"const FISH_OUT := Vector2({spots['fish_out'][0]:.4f}, {spots['fish_out'][1]:.4f})   # points from the lake into the land")
    w("")
    w("# --- planned sites: [type, name, x, y, capacity, unit] (markers only, except what the game already uses) ---")
    w("const SITES := [")
    for s_ in spots["sites"]:
        w(f'\t["{s_[0]}", "{s_[1]}", {s_[2]:.0f}, {s_[3]:.0f}, "{s_[4]}", "{s_[5]}"],')
    w("]")
    w("")
    w("# --- named areas for the on-screen label ---")
    w("const AREA_POLY_NAMES := " + json.dumps([n for n, _ in regions(pl)]))
    w("const AREA_POLYS := " + fmt_list([simplify(pg, 12) for _, g_ in regions(pl) for pg in polys_of(g_)[:1]]))
    w("const AREA_POINTS := " + json.dumps([list(a) for a in AREA_POINTS]))
    w("")
    tr = []
    for i, (n, f) in enumerate(pl.forests.items()):
        tr += trees_in(f, 330.0 if n != "North Forest" else 380.0, 100 + i)
    w("# placeholder trees inside the forests: x, y, size")
    w("const TREES := PackedFloat32Array([" + ",".join(f"{x:.0f},{y:.0f},{z}" for x, y, z in tr) + "])")
    return "\n".join(out) + "\n"


def all_sites(pl, sites, spots):
    out = []
    skip = {"Pier"}
    for s_ in sites:
        if s_["type"] in skip or s_["type"] == "Beach spawn":
            continue
        x, y = s_["x"], s_["y"]
        if s_["type"] == "Fishing" and s_["name"].startswith("Central Lake"):
            from shapely.ops import nearest_points
            q = nearest_points(pl.lake.exterior, Point(x, y))[0]
            x, y = q.x, q.y
        if s_["type"] == "Bridge":
            continue
        if s_["type"] in ("Berries", "Crab rocks", "Coconuts") and pl.lake.contains(Point(x, y)):
            from shapely.ops import nearest_points
            q = nearest_points(pl.lake.exterior, Point(x, y))[0]
            cx, cy = pl.lake_c
            ux, uy = q.x - cx, q.y - cy
            n = math.hypot(ux, uy)
            x, y = q.x + ux / n * 380.0, q.y + uy / n * 380.0
        out.append((s_["type"], s_["name"], x, y, s_["cap"], s_["unit"]))
    for n, x, y, cap, unit, note in SOUTH_WATER:
        out.append(("Drinking water", n, x, y, str(cap), unit))
    return out


if __name__ == "__main__":
    check_only = "--check" in sys.argv
    pl, g, sites = compute()
    spots = place(pl, sites, 4.0)
    ROUTE_ENDS["S1"], ROUTE_ENDS["S4"] = spots["spawns"][0], spots["spawns"][3]
    pts = route_plan(pl)
    L = route_len(pts)
    scale = ROUTE_WORLD_LEN / L
    spots = place(pl, sites, scale)
    spots["sites"] = all_sites(pl, sites, spots)
    lines, ok, wk, main_c = checks(pl, sites, scale, spots)
    rep = report(pl, sites, scale, spots, wk)
    for l in lines:
        print(l)
    print(json.dumps({k: (round(v, 3) if isinstance(v, float) else v) for k, v in rep.items()}, indent=1))
    if not check_only:
        open(OUT_GD, "w", encoding="utf8").write(emit(pl, sites, scale, spots))
        def extra(d, tp, fill):
            for i, sp in enumerate(spots["spawns"]):
                pass
        render(pl, sites, scale, OUT_PNG, extra)
        print("wrote", OUT_GD, "and", OUT_PNG)
    sys.exit(0 if ok else 1)
