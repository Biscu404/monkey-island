#!/usr/bin/env python3
"""Builds scripts/map_data.gd (the whole island, as data) from the island plan.

    python tools/gen_island_map.py            # writes scripts/map_data.gd + docs/maps/walkable-map.png + prints the report
    python tools/gen_island_map.py --check    # report only (no files), non-zero exit if a rule fails

Inputs
  docs/maps/map-reef-gulf.png   Biscu's level design (the island's shape; see trace_map.py and the hand traced lists below)
  docs/maps/island-sites.csv    every site (spawns, water, berries, aircraft ...) in plan units
  the scale rule of docs/map-scale-handoff.md

Units: everything here is in PLAN units (1 grid square = 1,500). The game multiplies them by ONE number,
MAP_SCALE in scripts/tune.gd, which this script recommends (route of 93,600 world units = 12 min at 130 u/s).
Needs: shapely (pip install shapely), Pillow.
"""
import csv, json, math, os, sys
from shapely.geometry import Polygon, LineString, Point, box, MultiPolygon
from shapely.ops import unary_union
from shapely import affinity
from trace_map import trace

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CSV = os.path.join(ROOT, "docs", "maps", "island-sites.csv")
OUT_GD = os.path.join(ROOT, "scripts", "map_data.gd")
OUT_PNG = os.path.join(ROOT, "docs", "maps", "walkable-map.png")

# the level design picture: image pixels -> plan units (column A starts at x=40, row 1 at y=222; a square is ~71.4 px)
def P1(px, py):
    return ((px - 40.0) / 71.35 * 1500.0, (py - 222.0) / 71.4 * 1500.0)


def P(pts):
    return [P1(x, y) for x, y in pts]


H = 104.0 / 3.0               # one survivor height in world units
ROUTE_WORLD_LEN = 93600.0     # S1 -> S4 walk: 130 u/s * 720 s
BODY_R = 10.0                 # player collision radius (world units)
MIN_PASSAGE = 3.0 * H         # every passage must be at least this wide (world units): about 3 survivors abreast

# ----------------------------------------------------------------------------------------------
#  The plan: coast, lake islet rim, ridges and beaches are read from the picture by colour (trace_map.py); the things
#  that colour cannot tell apart are traced by hand below, in IMAGE pixels of docs/maps/map-reef-gulf.png.
# ----------------------------------------------------------------------------------------------

LAKE_PX = [(537, 511), (553, 509), (573, 512), (593, 515), (610, 500), (633, 490), (647, 473), (663, 457), (687, 452), (713, 457),
           (728, 473), (732, 498), (723, 517), (710, 530), (700, 543), (673, 550), (657, 558), (648, 568), (647, 590), (660, 603),
           (677, 613), (680, 620), (663, 625), (643, 615), (620, 613), (610, 627), (603, 650), (593, 673), (577, 687), (553, 690),
           (527, 693), (503, 690), (483, 680), (473, 660), (470, 633), (457, 617), (440, 610), (427, 590), (413, 583), (420, 567),
           (447, 563), (460, 553), (463, 533), (480, 517), (507, 517)]
# south enough that its tip is about 7 plank tiles from the south shore: the first big bridge
LAKE_ISLET_PX = [(511, 667.43), (522, 652.43), (540, 647.43), (560, 650.43), (573, 663.43), (570, 675.43), (556, 684.43), (534, 689.43), (519, 682.43)]
RIVERS_PX = {   # centre lines: waterfall stream (source to lake), west outlet and east outlet (lake to sea)
    "stream": [(568, 323), (553, 333), (547, 350), (555, 364), (567, 374), (567, 396), (572, 417), (590, 440), (593, 453),
               (580, 467), (562, 480), (560, 493), (573, 508), (580, 525)],
    "west": [(440, 590), (415, 577), (393, 585), (375, 598), (355, 617), (335, 622), (320, 632), (305, 648), (290, 660), (278, 664)],
    "east": [(660, 607), (690, 601), (713, 599), (733, 600), (745, 614), (759, 622), (767, 627), (783, 640), (797, 658), (808, 676), (813, 688)],
}
RIVER_PX = 19.0
FOREST_PX = {
    "Great Forest": [(253, 427), (293, 423), (308, 402), (352, 403), (363, 423), (403, 418), (380, 450), (390, 473), (377, 510), (352, 543),
                     (317, 540), (295, 565), (267, 562), (258, 540), (230, 527), (220, 503), (193, 498), (230, 453)],
    "East Wood": [(863, 500), (900, 510), (917, 500), (943, 500), (950, 520), (983, 527), (997, 547), (1010, 567), (1008, 587), (983, 613),
                  (980, 627), (937, 630), (917, 617), (897, 637), (890, 637), (863, 608), (847, 607), (860, 580), (833, 560), (850, 527)],
    "Small Grove": [(328, 822), (358, 808), (357, 800), (382, 783), (417, 793), (420, 815), (448, 830), (432, 865), (403, 860), (387, 878),
                    (365, 863), (360, 850), (327, 852)],
}
MEADOW_PX = [(380, 753), (393, 740), (423, 720), (468, 727), (505, 755), (497, 778), (470, 805), (450, 793), (420, 793), (393, 775), (380, 760)]
VOLCANO_PX = [(759, 451), (777, 412), (810, 386), (887, 402), (914, 449), (897, 482), (850, 489), (823, 476), (797, 482)]
REEF_PX = [[(737, 761), (760, 741), (775, 748), (805, 736), (827, 742), (850, 731), (877, 749), (858, 760), (833, 755), (807, 768), (790, 763), (762, 774)],
           [(895, 716), (913, 727), (908, 745), (899, 752), (885, 738)]]
# trails (drawn only). The first one is the S1 -> S4 trail over the Falls Bridge and is also the timed route.
ROUTE_PX = [(101, 561), (170, 552), (218, 541), (270, 522), (330, 507), (380, 503), (415, 462), (455, 417), (475, 390), (523, 372),
            (545, 384), (567, 384), (590, 384), (620, 385), (673, 405), (723, 440), (755, 487), (800, 505), (850, 527), (917, 538),
            (967, 567), (1010, 592), (1038, 614), (1083, 608)]
TRAILS_PX = [
    ROUTE_PX,
    [(202, 427), (245, 431), (282, 413), (313, 424), (330, 440), (336, 470), (340, 503), (362, 510)],            # S2, pirate camp, spring
    [(380, 503), (372, 440), (385, 418), (430, 400), (455, 417)],
    [(467, 362), (467, 385)], [(455, 417), (432, 395)],
    [(687, 308), (686, 345), (673, 381), (673, 405)],                                                             # North Pass
    [(755, 487), (762, 530), (752, 590), (745, 613), (720, 650), (690, 690), (660, 700), (610, 705), (545, 705), (522, 718)],
    [(380, 503), (390, 560), (398, 600), (410, 640), (450, 690), (522, 718)],
    [(218, 541), (240, 578), (268, 590), (305, 593), (340, 593), (355, 617), (362, 665), (402, 705), (450, 690)],
    [(305, 593), (315, 665), (328, 700), (310, 750), (270, 775), (247, 785), (165, 778)],
    [(367, 664), (330, 700)], [(402, 705), (347, 765), (310, 815), (260, 870), (228, 895), (190, 906)],
    [(260, 863), (264, 890)], [(310, 815), (377, 823), (432, 857), (500, 875), (565, 918)],
    [(432, 857), (447, 790)], [(447, 763), (483, 757), (522, 718)], [(483, 757), (525, 775), (568, 820), (562, 918)],
    [(522, 718), (592, 706)], [(592, 706), (594, 760), (575, 825)], [(575, 825), (640, 831)],
    [(40 + 530, 920), (640, 831), (712, 853), (760, 840), (806, 802), (868, 803)],                                # Gulf beach, S6
    [(752, 590), (795, 650), (850, 640), (893, 640)], [(893, 640), (937, 658), (990, 650), (1038, 614)],
    [(937, 658), (990, 648), (1022, 686), (1022, 758)],                                                           # S5
    [(850, 527), (835, 560), (815, 610), (782, 640)], [(917, 538), (921, 575), (921, 605), (893, 640)],
    [(1083, 608), (1055, 575), (1075, 540), (1100, 505), (1068, 463)],                                           # Windward Steps
    [(550, 217), (575, 232), (597, 240)],                                                                          # North Reach debris
]
CRASH_PX = [(467, 362), (470, 420), (482, 473), (497, 560), (519, 706), (528, 775), (547, 835), (562, 918)]

# crossings: (kind, name, river, image x, image y). Half width along the river is in WORLD units.
BRIDGE_HALF_W = 140.0       # a fallen tree: about 8 survivors across
FORD_HALF_W = 320.0         # a ford: a wide shallow
CROSSINGS_PX = [("bridge", "Falls Bridge", "stream", 567, 384), ("bridge", "West Bridge", "west", 355, 617),
                ("bridge", "Gulf Bridge", "east", 746, 614), ("ford", "Ford 1", "west", 315, 645),
                ("ford", "Ford 2", "west", 398, 593), ("ford", "Ford 3", "east", 782, 640)]


class Plan:
    pass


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
    t = trace()
    pl = Plan()
    conv = lambda g: Polygon(P(g.exterior.coords)).buffer(0)
    lake = Polygon(P(LAKE_PX)).buffer(250).buffer(-250)
    land = [conv(g) for g in t["land"]]
    pl.land = unary_union([land[0], lake.buffer(100)])
    pl.land = max(polys_of(pl.land), key=lambda p: p.area)
    pl.islands = [i for i in land[1:] if not i.intersects(pl.land)]
    pl.lake = lake.difference(Polygon(P(LAKE_ISLET_PX))) if False else lake
    pl.lake_islet = Polygon(P(LAKE_ISLET_PX))
    c = lake.centroid
    pl.lake_c = (c.x, c.y)
    beach = unary_union([conv(g) for g in t["beach"]]).buffer(30)
    pl.grass = unary_union([pl.land] + pl.islands).difference(beach).buffer(-20).buffer(20)
    ridges = {}
    for g in t["ridge"]:
        rp = conv(g)
        x = rp.centroid.x
        name = "Northern Ridge" if x < P1(640, 0)[0] else ("Windward Steps" if rp.centroid.y > P1(0, 520)[1] else "East Ridge")
        k, n = name, 2
        while k in ridges:
            k, n = "%s %d" % (name, n), n + 1
        ridges[k] = rp
    pl.ridges = ridges
    pl.forests = {n: Polygon(P(v)) for n, v in FOREST_PX.items()}
    pl.meadow = Polygon(P(MEADOW_PX))
    pl.volcano = Polygon(P(VOLCANO_PX))
    pl.reef = [Polygon(P(v)) for v in REEF_PX]
    pl.trails_raw = [P(v) for v in TRAILS_PX]
    pl.crash = P(CRASH_PX)
    pl.rivers = {k: P(v) for k, v in RIVERS_PX.items()}
    pl.river_w = pl_river_w
    pl.river_polys = {k: river_poly(v, pl.river_w) for k, v in pl.rivers.items()}
    cross = []
    for kind, name, river, ix, iy in CROSSINGS_PX:
        ln = LineString(pl.rivers[river])
        d = ln.project(Point(P1(ix, iy)))
        p = ln.interpolate(d)
        q, q0 = ln.interpolate(min(d + 60.0, ln.length)), ln.interpolate(max(d - 60.0, 0))
        tx, ty = q.x - q0.x, q.y - q0.y
        n = math.hypot(tx, ty) or 1.0
        cross.append(dict(kind=kind, name=name, x=p.x, y=p.y, tx=tx / n, ty=ty / n, half_w=BRIDGE_HALF_W if kind == "bridge" else FORD_HALF_W))
    pl.cross = cross
    return pl, None, read_sites()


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




pl_river_w = RIVER_PX / 71.35 * 1500.0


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
    pts = P(ROUTE_PX)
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
    x0, y0, x1, y1 = P1(40, 79) + P1(1182, 1008)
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
    for isl in pl.islands:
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
    """The spot nearest to (x, y) that is at least `depth` in from the shoreline."""
    from shapely.ops import nearest_points
    q = nearest_points(land.buffer(-depth), Point(x, y))[0]
    return (q.x, q.y)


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
    ux, uy = max(((math.cos(math.radians(a)), math.sin(math.radians(a))) for a in range(0, 360, 10)),
                 key=lambda u: (not pl.lake.contains(Point(q.x + u[0] * 120, q.y + u[1] * 120)),
                                Point(q.x + u[0] * 200, q.y + u[1] * 200).distance(pl.lake)))
    out["fish_shore"] = (q.x, q.y)
    out["fish_out"] = (ux, uy)          # unit vector pointing away from the lake centre
    return out


def regions(pl):
    """Named areas for the on-screen label: polygons first, then the nearest labelled point."""
    polys = [(n, f) for n, f in pl.forests.items()]
    polys += [("Big Berry Meadow", pl.meadow)] + [(n.rstrip(" 0123456789"), r) for n, r in pl.ridges.items()]
    polys += [("Volcano", pl.volcano), ("Central Lake", pl.lake)]
    return polys


AREA_POINTS = [(n,) + tuple(round(v) for v in P1(x, y)) for n, x, y in [('Great Forest', 307, 480), ('East Wood', 915, 560), ('Small Grove', 385, 835), ('Crash Beach', 555, 945), ('West Notch', 150, 470), ('West Bay', 190, 690), ('Southwest Hook', 170, 900), ('Hook Bay', 305, 930), ('Reef Gulf', 810, 710), ('Gulf Beach', 745, 860), ('East Coast', 1050, 660), ('North Pass', 685, 365), ('Pirate camp', 282, 412), ('Lakeside', 700, 590), ('Waterfall', 585, 400), ('Big Berry Meadow', 440, 760), ('South Beach', 450, 935), ('Central Plain', 430, 660), ('South Meadows', 620, 780), ('Whistling Keys', 950, 160), ('North Reach', 625, 225), ('Windward Steps', 1100, 510), ('Volcano', 835, 440), ('Open sea', 600, 1100)]]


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
    targets = [(n, P1(x, y)) for n, x, y in [("Great Forest", 307, 480), ("East Wood", 915, 560), ("Small Grove", 385, 835), ("Big Berry Meadow", 440, 760),
               ("Crash Beach", 540, 905), ("West Notch", 180, 470), ("Pirate camp", 282, 420), ("Lakeside", 700, 570), ("North Pass", 687, 340),
               ("North Reach", 625, 225), ("Crash path coast", 330, 325), ("Southwest Hook", 170, 778), ("Gulf beach", 745, 840),
               ("East coast", 1050, 660), ("Volcano foot", 835, 510), ("Windward Steps", 1090, 570)]]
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
    allb = unary_union([pl.land] + pl.islands).bounds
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
    w("## Made by tools/gen_island_map.py from docs/maps/map-reef-gulf.png + island-sites.csv. Do not edit by hand:")
    w("## change the script (or the plan files) and run it again. All coordinates are PLAN units (1,500 = one grid square);")
    w("## the game multiplies them by T.MAP_SCALE (one number) to get world units. Polygons are flat [x, y, x, y ...] lists.")
    w("")
    L = route_len(route_plan(pl))
    w(f"const ROUTE_PLAN_LEN := {L:.1f}          # S1 to S4 along the trail over the Falls Bridge, in plan units")
    w(f"const RECOMMENDED_SCALE := {scale:.6f}   # 93,600 world units / ROUTE_PLAN_LEN (= 12 minutes at 130 units/s)")
    allg = unary_union([pl.land.buffer(700)] + [i.buffer(700) for i in pl.islands])
    b = allg.bounds
    w(f"const BOUNDS := Rect2({b[0]:.0f}, {b[1]:.0f}, {b[2] - b[0]:.0f}, {b[3] - b[1]:.0f})")
    w("")
    w("# --- ground (drawn bottom to top) ---")
    w("const HALO := " + fmt_list(clean(unary_union([pl.land.buffer(520)] + [i.buffer(300) for i in pl.islands]), 30)))
    w("const LAND := " + fmt_list(clean(pl.land, 10)))
    w("const ISLETS := " + fmt_list([simplify(i, 6) for i in pl.islands]))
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
        tr += trees_in(f, 330.0, 100 + i)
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
