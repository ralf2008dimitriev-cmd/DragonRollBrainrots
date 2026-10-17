# Batch 4: the hub shop and one entrance arch per zone. Run inside Blender after kit.py.
# Conventions as props.py: 1 unit = 1 stud, Z up, pivot at the bottom centre (z = 0), Blender -Y is the model's front
# (Roblox +Z). Arches span the 120-wide path (which runs along Y): their posts / feet stand at x = +-HALF, and z = 0
# is 2 studs below the path surface, where the map puts them. Text (level banners, the shop sign) stays game parts.
import math
import random
import bmesh
from mathutils import Vector, Matrix

col = clear_collection("Structures")
R = Matrix.Rotation
T = Matrix.Translation
HALF = 63.5   # post / foot centre-line distance from the path's centre (the map's archHalf: 120-wide path + 3.5)
RISE = 38.0   # ring arches are half ellipses this tall at the centre line, so the level banner still hangs under the top
PATH = 2.0    # path surface above the model's z = 0


def ellipse(n, a0=0.0, a1=math.pi, out=0.0):
    """n points along the half ellipse (semi-axes HALF across, RISE up) around (0, PATH), pushed `out` along its
    outward normal: [(x, z, normal)]."""
    pts = []
    for i in range(n):
        t = a0 + (a1 - a0) * i / (n - 1)
        nrm = Vector((RISE * math.cos(t), 0, HALF * math.sin(t))).normalized()
        c = Vector((HALF * math.cos(t), 0, PATH + RISE * math.sin(t))) + nrm * out
        pts.append((c.x, c.z, nrm))
    return pts


def half_tube(bm, r, y0=0.0, out=0.0, u=64, v=12):
    """A tube of radius r along the half ellipse (pushed `out` along its normal) at depth y0; ends capped flat at z = PATH."""
    rings = []
    for x, z, nrm in ellipse(u + 1, out=out):
        rings.append([bm.verts.new(Vector((x, y0, z)) + nrm * (r * math.cos(2 * math.pi * j / v)) + Vector((0, r * math.sin(2 * math.pi * j / v), 0)))
                      for j in range(v)])
    for a, b in zip(rings, rings[1:]):
        for j in range(v):
            k = (j + 1) % v
            bm.faces.new((a[j], b[j], b[k], a[k]))
    bm.faces.new(rings[0])
    bm.faces.new(list(reversed(rings[-1])))


def bark_log(bm, length, r, m, seed=0):
    """Capped log along Z (centred), with bark ridges, transformed by m."""
    t = bmesh.new()
    bmesh.ops.create_cone(t, cap_ends=True, cap_tris=False, segments=28, radius1=r, radius2=r, depth=length)
    bmesh.ops.subdivide_edges(t, edges=[e for e in t.edges if abs(e.verts[0].co.z - e.verts[1].co.z) > 1], cuts=int(length / 3))
    for v in t.verts:
        a = math.atan2(v.co.y, v.co.x)
        k = 1 + 0.06 * math.sin(a * 9 + seed) + 0.03 * math.sin(a * 23 + v.co.z * 0.7)
        v.co.x *= k
        v.co.y *= k
    bmesh.ops.transform(t, matrix=m, verts=t.verts)
    merge(bm, t)


def done(root, name, bm, color, **kw):
    """finish() with outward normals (hand-built faces may wind either way)."""
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(col, root, name, bm, color, **kw)


def spread(lo, hi, step):
    """Evenly spaced values from lo to hi, about `step` apart."""
    n = max(1, round((hi - lo) / step))
    return [lo + (hi - lo) * i / n for i in range(n + 1)]


# ---------------------------------------------------------------- Grassy Base: white garden gate under a flowering garland
def arch_grassy(root):
    rr = random.Random(7)
    bm = bmesh.new()
    for x in (-HALF, HALF):
        rbox(bm, T((x, 0, 2.6)) @ scale(3.3, 3.3, 2.6), 0.3)
    done(root, "Stone", bm, rgb(185, 185, 178))
    bm = bmesh.new()
    for x in (-HALF, HALF):
        rbox(bm, T((x, 0, 23.2)) @ scale(2.3, 2.3, 18.0), 0.25)
        rbox(bm, T((x, 0, 41.9)) @ scale(2.8, 2.8, 0.7), 0.3)
    rbox(bm, T((0, 0, 43.4)) @ scale(HALF + 4.5, 1.9, 1.1), 0.3)
    rbox(bm, T((0, 0, 39.2)) @ scale(HALF - 2.0, 1.3, 0.6), 0.25)
    balusters = spread(-HALF + 12, HALF - 12, 12)
    for x in balusters:
        rbox(bm, T((x, 0, 41.0)) @ scale(0.45, 0.9, 1.6), 0.15)
    done(root, "Frame", bm, rgb(240, 248, 255))
    bm = bmesh.new()
    for s in (-1, 1):
        box(bm, T((s * (HALF - 2.45), 0, 22.0)) @ scale(0.15, 1.5, 16.0))
    box(bm, T((0, 0, 38.45)) @ scale(HALF - 2.6, 1.5, 0.15))
    done(root, "Glow", bm, rgb(0, 225, 255), emit=2.0)
    leaves, petals, centres, grass = bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new()
    for i, x in enumerate(spread(-HALF - 4, HALF + 4, 2.1)):
        lump(leaves, T((x, rr.uniform(-1.4, 1.4), 45.0 + rr.uniform(-0.2, 0.8))) @ scale(2.6, 2.1, 1.4), 40 + i, 0.25, 1, 0.5)
    swags = []  # leafy swags sagging between the balusters, front and back
    xs = [-HALF + 2.3] + balusters + [HALF - 2.3]
    for side in (-1, 1):
        for a, b in zip(xs, xs[1:]):
            for j in range(1, 8):
                t = j / 8
                swags.append((a + (b - a) * t, side * 2.4, 42.4 - 3.6 * 4 * t * (1 - t)))
    for i, (x, y, z) in enumerate(swags):
        lump(leaves, T((x, y, z)) @ scale(1.4, 0.9, 1.2), 140 + i, 0.25, 1, 0.5)
    for s in (-1, 1):
        for k in range(12):
            lump(leaves, T((s * HALF + rr.uniform(-1.4, 1.4), rr.choice((-2.4, 2.4)), 40.5 - k * 2.9)) @ scale(1.5, 0.9, 1.5), 90 + k + (s > 0) * 20, 0.25, 1, 0.5)
        for k in range(6):
            a = 2 * math.pi * k / 6
            lump(grass, T((s * HALF + 3.7 * math.cos(a), 3.7 * math.sin(a), 0.6)) @ scale(1.7, 1.7, 1.0), 200 + k + (s > 0) * 10, 0.3, 1, 0.5)
    blooms = [(x + rr.uniform(-1, 1), rr.choice((-1, 1)) * 3.3, 45.2 + rr.uniform(-0.3, 0.7)) for x in spread(-HALF, HALF, 4.4)]
    blooms += [(x, y * 1.35, z) for (x, y, z) in swags[3::4]]
    for x, y, z in blooms:
        sgn = 1 if y > 0 else -1
        star(petals, T((x, y, z)) @ R(math.pi / 2, 4, "X") @ scale(1.15, 1.15, 1.0), 5, 0.5, 0.2)
        sphere(centres, T((x, y + sgn * 0.2, z)) @ scale(0.45, 0.45, 0.45), 10, 6)
    done(root, "Leaves", leaves, rgb(95, 185, 70))
    done(root, "Grass", grass, rgb(110, 210, 80))
    done(root, "Petals", petals, rgb(255, 125, 175))
    done(root, "FlowerCentres", centres, rgb(255, 215, 70))


# ---------------------------------------------------------------- Pine Forest: log gate, rope lashings, moss, mushrooms, lanterns
def arch_forest(root):
    rr = random.Random(9)
    L = HALF + 5
    bark = bmesh.new()
    for i, x in enumerate((-HALF, HALF)):
        bark_log(bark, 44.0, 2.6, T((x, 0, 22.0)), i)
    bark_log(bark, 2 * L, 2.2, T((0, 0, 44.5)) @ R(math.pi / 2, 4, "Y"), 5)
    done(root, "Bark", bark, rgb(120, 80, 45))
    ends, rings = bmesh.new(), bmesh.new()
    for x in (-L, L):
        cylinder(ends, T((x, 0, 44.5)) @ R(math.pi / 2, 4, "Y") @ scale(2.15, 2.15, 0.07), 28)
        for k in (0.6, 1.2, 1.75):
            torus(rings, T((x + (0.09 if x > 0 else -0.09), 0, 44.5)) @ R(math.pi / 2, 4, "Y"), k, 0.05, 28, 4)
    done(root, "Ends", ends, rgb(225, 185, 135))
    done(root, "Rings", rings, rgb(170, 120, 75))
    lanterns = (-(HALF - 12), HALF - 12)  # outside the level banner hanging in the middle
    rope = bmesh.new()
    for x in (-HALF, HALF):
        for z in (39.6, 40.5, 41.4):
            torus(rope, T((x, 0, z)), 2.8, 0.28, 28, 6)
    for x in lanterns:
        tube(rope, (x, 0, 42.4), (x, 0, 37.4), 0.12, 6)
    done(root, "Rope", rope, rgb(205, 175, 115))
    moss = bmesh.new()
    for i, x in enumerate(spread(-L + 3, L - 3, 5)):
        lump(moss, T((x, rr.uniform(-0.8, 0.8), 46.5)) @ scale(2.8, 2.0, 0.9), 300 + i, 0.25, 1, 0.6)
    for s in (-1, 1):
        for k in range(4):
            a = 2 * math.pi * k / 4 + 0.4
            lump(moss, T((s * HALF + 3.0 * math.cos(a), 3.0 * math.sin(a), 1.2)) @ scale(2.3, 2.3, 1.4), 330 + k + (s > 0) * 5, 0.3, 1, 0.5)
    done(root, "Moss", moss, rgb(110, 170, 70))
    caps, stems = bmesh.new(), bmesh.new()
    for s in (-1, 1):
        for (dx, dy, h, w) in ((4.6, -2.6, 3.6, 2.3), (6.4, 1.2, 2.5, 1.6), (-4.6, -2.0, 3.0, 1.9)):
            x, y = s * HALF + dx * s, dy
            tube(stems, (x, y, 0.0), (x, y, h), 0.22 * w, 10)
            lathe(caps, T((x, y, h - 0.1)), [(1.0 * w, 0), (0.95 * w, 0.3 * w), (0.5 * w, 0.7 * w), (0.01, 0.8 * w)], 18)
            for k in range(3):
                a = 2 * math.pi * k / 3 + s
                sphere(stems, T((x + 0.55 * w * math.cos(a), y + 0.55 * w * math.sin(a), h - 0.1 + 0.55 * w)) @ scale(0.14, 0.14, 0.1), 8, 5)
    done(root, "MushroomCap", caps, rgb(230, 60, 60))
    done(root, "MushroomStem", stems, rgb(250, 240, 220))
    frame_, glow = bmesh.new(), bmesh.new()
    for x in lanterns:
        rbox(frame_, T((x, 0, 37.4)) @ scale(1.8, 1.8, 0.3), 0.3)
        lathe(frame_, T((x, 0, 37.6)), [(1.6, 0), (0.9, 0.9), (0.2, 1.3), (0.01, 1.35)], 4)
        rbox(frame_, T((x, 0, 32.0)) @ scale(2.0, 2.0, 0.35), 0.3)
        for (dx, dy) in ((-1.5, -1.5), (1.5, -1.5), (-1.5, 1.5), (1.5, 1.5)):
            tube(frame_, (x + dx, dy, 32.0), (x + dx, dy, 37.4), 0.2, 6)
        sphere(glow, T((x, 0, 34.7)) @ scale(1.25, 1.25, 1.9), 16, 10)
    done(root, "LanternFrame", frame_, rgb(60, 45, 30))
    pines = bmesh.new()
    for i, x in enumerate(spread(-HALF + 4, HALF - 4, 11)):
        h = rr.uniform(3.2, 4.4)
        x += rr.uniform(-1.5, 1.5)
        y = rr.uniform(-0.6, 0.6)
        for (r, z0, z1) in ((1.7, 0.0, 0.55), (1.3, 0.35, 0.8), (0.85, 0.65, 1.0)):
            cylinder(pines, T((x, y, 46.4 + h * (z0 + z1) / 2)) @ scale(1, 1, h * (z1 - z0) / 2), 12, True, r, 0.05)
    done(root, "Needles", pines, rgb(55, 135, 70))
    done(root, "LanternGlow", glow, rgb(255, 200, 110), emit=3.0)


# ---------------------------------------------------------------- Frozen Cliffs: ice ring with crystal clusters, icicles and snow
def arch_ice(root):
    rr = random.Random(11)
    ice = bmesh.new()
    half_tube(ice, 2.7)
    for x in (-HALF, HALF):
        rbox(ice, T((x, 0, 1.9)) @ scale(3.8, 3.4, 1.9), 0.5)
    done(root, "Ice", ice, rgb(185, 230, 255), glass=True)
    crys = bmesh.new()
    for x, z, out in ellipse(26, 0.12, math.pi - 0.12, out=1.0):
        for c in range(rr.choice((2, 3))):
            d = (out + Vector((rr.uniform(-0.4, 0.4), rr.uniform(-0.6, 0.6), rr.uniform(-0.4, 0.4)))).normalized()
            s = rr.uniform(1.0, 1.7)
            crystal(crys, frame(Vector((x, rr.uniform(-1.0, 1.0), z)) - out * 1.4, d) @ scale(1.0 * s, 1.0 * s, 3.8 * s), 6, 0.7)
    done(root, "Crystals", crys, rgb(170, 225, 255))
    icicles = bmesh.new()
    for x, z, out in ellipse(30, 0.25, math.pi - 0.25, out=-2.2):
        if out.z < 0.35:
            continue  # only hang from the upper part of the ring
        L = rr.uniform(3.2, 6.8)
        cylinder(icicles, T((x, rr.uniform(-1.2, 1.2), z - L / 2 + 0.4)) @ scale(0.6, 0.6, L / 2), 8, True, 0.04, 1.0)
    done(root, "Icicles", icicles, rgb(225, 245, 255), glass=True)
    snow = bmesh.new()
    for i, (x, z, out) in enumerate(ellipse(18, 0.45, math.pi - 0.45, out=2.0)):
        lump(snow, frame(Vector((x, 0, z)), out) @ scale(2.7, 2.3, 0.95), 700 + i, 0.3, 1, 0.55)
    done(root, "Snow", snow, rgb(250, 252, 255))
    glow = bmesh.new()
    half_tube(glow, 0.3, out=-2.5, u=72, v=8)
    done(root, "Glow", glow, rgb(140, 235, 255), emit=2.0)


# ---------------------------------------------------------------- Volcano Ridge: basalt ring with glowing magma veins and drips
def arch_lava(root):
    rr = random.Random(13)
    rock = bmesh.new()
    for i, (x, z, out) in enumerate(ellipse(40, 0.12, math.pi - 0.12)):
        s = rr.uniform(2.6, 3.3)
        lump(rock, T((x, rr.uniform(-0.3, 0.3), z)) @ scale(s, s * 0.95, s), 500 + i, 0.3, 2, 2.0)
    for i, x in enumerate((-HALF, HALF)):
        lump(rock, T((x, 0, 2.4)) @ scale(4.4, 3.9, 3.2), 600 + i, 0.25, 2, 0.72)
    done(root, "Basalt", rock, rgb(55, 40, 38))
    magma = bmesh.new()
    for side in (-1, 1):
        prev = None
        for x, z, out in ellipse(46, 0.16, math.pi - 0.16):
            p = Vector((x, side * 2.55, z)) + out * rr.uniform(-1.4, 1.4)
            if prev:
                tube(magma, prev, p, 0.24, 6)
            prev = p
    for x, z, out in ellipse(11, 0.5, math.pi - 0.5, out=-2.6):
        L = rr.uniform(1.2, 2.4)
        sphere(magma, T((x, rr.uniform(-1, 1), z - L)) @ scale(0.45, 0.45, L), 10, 6)
    done(root, "Magma", magma, rgb(255, 110, 20), emit=3.0)
    glow = bmesh.new()
    half_tube(glow, 0.3, out=-3.3, u=72, v=8)
    done(root, "Glow", glow, rgb(255, 120, 20), emit=2.0)


# ---------------------------------------------------------------- Sky Peak: marble ring with gold bands, a winged star, clouds
def arch_sky(root):
    rr = random.Random(17)
    marble = bmesh.new()
    half_tube(marble, 2.4)
    for x in (-HALF, HALF):
        rbox(marble, T((x, 0, 1.9)) @ scale(3.7, 3.5, 1.9), 0.3)
        cylinder(marble, T((x, 0, 4.15)) @ scale(3.1, 3.1, 0.35), 28)
    done(root, "Marble", marble, rgb(248, 246, 240))
    gold = bmesh.new()
    for y0 in (-2.15, 2.15):
        half_tube(gold, 0.3, y0=y0, out=1.2, u=72, v=8)
        half_tube(gold, 0.3, y0=y0, out=-1.2, u=72, v=8)
    top = PATH + RISE + 2.4
    star(gold, T((0, 0, top + 2.6)) @ R(math.pi / 2, 4, "X") @ scale(2.6, 2.6, 2.4), 5, 0.45, 0.5)
    done(root, "Gold", gold, rgb(255, 205, 80))
    wings = bmesh.new()
    for s in (-1, 1):
        for k in range(5):
            a = math.radians(10 + k * 14)
            length = 5.6 - k * 0.7
            base = Vector((s * 2.2, 0, top + 1.6))
            d = Vector((s * math.cos(a), 0, math.sin(a)))
            lump(wings, frame(base + d * length / 2, d) @ scale(0.8, 0.35, length / 2), 800 + k + (s > 0) * 10, 0.12, 1, 2.0)
    done(root, "Wings", wings, rgb(255, 255, 255))
    clouds = bmesh.new()
    for s in (-1, 1):
        for k in range(7):
            a = 2 * math.pi * k / 7
            r = rr.uniform(1.4, 2.2)
            lump(clouds, T((s * HALF + 4.2 * math.cos(a), 3.6 * math.sin(a), r * 0.6)) @ scale(r, r, r * 0.75), 900 + k + (s > 0) * 10, 0.15, 2, 0.8)
    done(root, "Clouds", clouds, rgb(255, 255, 255))
    glow = bmesh.new()
    half_tube(glow, 0.3, out=-2.6, u=72, v=8)
    done(root, "Glow", glow, rgb(255, 215, 80), emit=2.0)


# ---------------------------------------------------------------- hub shop: market stall (front faces -Y; counter and sign stay game parts)
def shop(root):
    bm = bmesh.new()
    box(bm, T((0, 0.15, 2.0)) @ scale(6.9, 2.35, 2.0))
    for i in range(9):
        rbox(bm, T((-6.2 + i * 1.55, -2.3, 2.0)) @ scale(0.72, 0.1, 2.0), 0.15)
    done(root, "Counter", bm, rgb(215, 165, 105))
    bm = bmesh.new()
    rbox(bm, T((0, -0.05, 4.15)) @ scale(7.4, 2.7, 0.17), 0.4)
    done(root, "CounterTop", bm, rgb(150, 95, 55))
    bm = bmesh.new()
    rbox(bm, T((0, 4.3, 4.6)) @ scale(6.9, 0.25, 4.6), 0.2)
    for z in (3.2, 6.3):
        rbox(bm, T((0, 3.6, z)) @ scale(6.7, 0.75, 0.15), 0.3)
    done(root, "Shelves", bm, rgb(170, 120, 75))
    eggs = [bmesh.new(), bmesh.new(), bmesh.new()]
    for i in range(10):
        e = Egg(1.5)
        t = bmesh.new()
        e.body(t, 16, 10)
        bmesh.ops.transform(t, matrix=T((-5.2 + (i % 5) * 2.6, 3.6, 3.35 + 3.1 * (i // 5))), verts=t.verts)
        merge(eggs[i % 3], t)
    done(root, "EggPink", eggs[0], rgb(255, 130, 180))
    done(root, "EggBlue", eggs[1], rgb(120, 200, 255))
    done(root, "EggGold", eggs[2], rgb(255, 215, 80))
    bm = bmesh.new()
    for x in (-7.4, 7.4):
        tube(bm, (x, -2.6, 4.3), (x, -2.6, 10.1), 0.25)
        tube(bm, (x, 4.45, 0.0), (x, 4.45, 10.9), 0.25)
    for x in (-5.0, 5.0):
        tube(bm, (x, -2.0, 10.3), (x, -2.0, 11.6), 0.18)
    done(root, "Posts", bm, rgb(245, 245, 245))
    stripes = (bmesh.new(), bmesh.new())
    slope = math.atan2(0.9, 7.3)
    for i in range(10):
        x = -7.2 + i * 1.6
        bm = stripes[i % 2]
        box(bm, T((x, 0.95, 10.55)) @ R(-slope, 4, "X") @ scale(0.8, 3.7, 0.1))
        cylinder(bm, T((x, -2.75, 10.05)) @ R(math.pi / 2, 4, "X") @ scale(0.8, 0.8, 0.08), 16)
    done(root, "AwningA", stripes[0], rgb(240, 85, 85))
    done(root, "AwningB", stripes[1], rgb(255, 255, 255))
    coins = bmesh.new()
    rr = random.Random(5)
    for k in range(9):
        cylinder(coins, T((4.2 + rr.uniform(-0.8, 0.8), -0.8 + rr.uniform(-0.6, 0.6), 4.42 + 0.12 * k)) @ R(rr.uniform(-0.2, 0.2), 4, "X") @ scale(0.5, 0.5, 0.06), 16)
    done(root, "Coins", coins, rgb(255, 205, 50))
    crates, bands = bmesh.new(), bmesh.new()
    for (x, z, s) in ((-9.4, 1.2, 1.2), (9.4, 1.2, 1.2), (-9.3, 3.25, 0.85)):
        box(crates, T((x, 0.6, z)) @ scale(s, s, s))
        for dz in (-0.75, 0.75):
            box(bands, T((x, 0.6, z + dz * s)) @ scale(s * 1.03, s * 1.03, 0.1 * s))
    done(root, "Crates", crates, rgb(185, 135, 85))
    done(root, "CrateBands", bands, rgb(120, 85, 50))


MODELS = [("Shop", shop), ("Arch_Grassy", arch_grassy), ("Arch_Forest", arch_forest), ("Arch_Ice", arch_ice),
          ("Arch_Lava", arch_lava), ("Arch_Sky", arch_sky)]
x = 0.0
for name, build in MODELS:
    build(model_root(col, name, (x, -160, 0)))
    x += 150.0
print("structures:", len(MODELS), "meshes:", sum(1 for o in col.objects if o.type == "MESH"),
      "tris:", sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in col.objects if o.type == "MESH"))
