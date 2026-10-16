# Batch 2: treadmill, treadmill kiosk, mutation machine, one tree per zone, rock, boulder and log.
# Run inside Blender after kit.py. Conventions: 1 unit = 1 stud, Z up, pivot at the bottom centre (z = 0 is the ground),
# Blender +Y is the model's back (Roblox -Z). Sizes match the gameplay parts the map keeps as colliders.
import math
import random
import bmesh
from mathutils import Vector, Matrix

col = clear_collection("Props")
rng = random.Random(21)
R = Matrix.Rotation
T = Matrix.Translation

METAL, DARK = rgb(200, 200, 210), rgb(38, 38, 44)


# ---------------------------------------------------------------- treadmill (console at +Y; the belt itself stays a game part)
def treadmill(root):
    bm = bmesh.new()
    for x in (-3.6, 3.6):
        rbox(bm, T((x, 0, 0.55)) @ scale(0.45, 7, 0.55), 0.25)
    rbox(bm, T((0, 6.4, 0.75)) @ scale(3.8, 0.9, 0.75), 0.25)
    rbox(bm, T((0, -6.8, 0.4)) @ scale(3.8, 0.35, 0.4), 0.3)
    finish(col, root, "Frame", bm, rgb(150, 100, 60))
    bm = bmesh.new()
    for y in (-6.0, 6.0):
        cylinder(bm, T((0, y, 0.85)) @ R(math.pi / 2, 4, "Y") @ scale(0.3, 0.3, 3.2), 16)
    finish(col, root, "Rollers", bm, rgb(170, 170, 180))
    bm = bmesh.new()
    for x in (-3.5, 3.5):
        tube(bm, (x, 6.2, 1.1), (x * 0.97, 5.6, 5.2), 0.22)
        tube(bm, (x * 0.97, 5.6, 4.0), (x * 0.97, 2.6, 4.0), 0.18)
    tube(bm, (-3.4, 5.6, 5.1), (3.4, 5.6, 5.1), 0.18)
    finish(col, root, "Metal", bm, METAL)
    bm = bmesh.new()
    for x in (-3.4, 3.4):
        tube(bm, (x, 3.5, 4.0), (x, 2.4, 4.0), 0.3, 12)
    finish(col, root, "Grips", bm, DARK)
    console = T((0, 5.9, 5.5)) @ R(math.radians(-25), 4, "X")
    bm = bmesh.new()
    rbox(bm, console @ scale(2.9, 0.35, 0.85), 0.2)
    finish(col, root, "Console", bm, rgb(35, 35, 40))
    bm = bmesh.new()
    box(bm, console @ T((0.4, -0.36, 0.05)) @ scale(1.7, 0.02, 0.5))
    finish(col, root, "Screen", bm, rgb(90, 255, 140), emit=2.0, smooth=False)
    bm = bmesh.new()
    for i, x in enumerate((-2.3, -1.9, -1.5)):
        cylinder(bm, console @ T((x, -0.38, -0.25 + 0.25 * (i % 2))) @ R(math.pi / 2, 4, "X") @ scale(0.13, 0.13, 0.05), 10)
    finish(col, root, "Buttons", bm, rgb(255, 80, 80), emit=1.5)


# ---------------------------------------------------------------- treadmill kiosk (front faces -Y; the sign text stays a game part)
def kiosk(root):
    bm = bmesh.new()
    box(bm, T((0, 0.1, 1.6)) @ scale(3.4, 1.15, 1.6))
    for i in range(5):  # front planks with gaps
        rbox(bm, T((-2.8 + i * 1.4, -1.15, 1.6)) @ scale(0.66, 0.1, 1.6), 0.15)
    finish(col, root, "Counter", bm, rgb(215, 165, 105))
    bm = bmesh.new()
    rbox(bm, T((0, -0.05, 3.32)) @ scale(3.75, 1.45, 0.14), 0.4)
    finish(col, root, "CounterTop", bm, rgb(150, 95, 55))
    bm = bmesh.new()
    for x in (-3.4, 3.4):
        for y in (-1.2, 1.0):
            tube(bm, (x, y, 3.4), (x, y, 7.45 + (0.25 if y > 0 else -0.1)), 0.2)
    finish(col, root, "Posts", bm, rgb(245, 245, 245))
    stripes = (bmesh.new(), bmesh.new())
    slope = math.atan2(0.75, 3.3)
    for i in range(8):
        x = -3.5 + i
        bm = stripes[i % 2]
        box(bm, T((x, -0.35, 7.55)) @ R(-slope, 4, "X") @ scale(0.5, 1.75, 0.08))
        cylinder(bm, T((x, -2.05, 7.2)) @ R(math.pi / 2, 4, "X") @ scale(0.5, 0.5, 0.06), 16)
    finish(col, root, "AwningA", stripes[0], rgb(255, 120, 60))
    finish(col, root, "AwningB", stripes[1], rgb(255, 255, 255))
    bm = bmesh.new()
    rbox(bm, T((0, -0.25, 9.1)) @ scale(3.75, 0.12, 1.45), 0.3)
    for x in (-3.0, 3.0):
        tube(bm, (x, -0.25, 7.7), (x, -0.25, 7.95), 0.12)
    finish(col, root, "SignBoard", bm, rgb(90, 60, 40))
    soles, uppers = bmesh.new(), bmesh.new()
    for (x, y, a) in ((1.7, -0.4, 0.3), (2.6, -0.1, -0.2)):
        m = T((x, y, 3.47)) @ R(a, 4, "Z")
        rbox(soles, m @ scale(0.32, 0.6, 0.07), 0.6)
        rbox(uppers, m @ T((0, 0.08, 0.2)) @ scale(0.28, 0.48, 0.17), 0.7)
    finish(col, root, "ShoeSole", soles, rgb(250, 250, 250))
    finish(col, root, "Shoe", uppers, rgb(230, 50, 60))


# ---------------------------------------------------------------- mutation machine (control panel at +Y; core and rings stay game parts)
def machine(root):
    bm = bmesh.new()
    lathe(bm, Matrix(), [(8.2, 0), (8.2, 1.0), (7.6, 1.1), (7.6, 2.0), (7.0, 2.1), (7.0, 3.0), (6.4, 3.1), (6.4, 3.3), (0.01, 3.3)], 48)
    finish(col, root, "Base", bm, rgb(70, 65, 110))
    bm = bmesh.new()
    for z, r in ((1.05, 7.9), (2.05, 7.3), (3.05, 6.7)):
        torus(bm, T((0, 0, z)), r, 0.12, 64, 8)
    finish(col, root, "Trim", bm, rgb(200, 100, 255), emit=2.5)
    bm = bmesh.new()
    sphere(bm, T((0, 0, 8)) @ scale(6, 6, 6), 48, 24)
    finish(col, root, "Dome", bm, rgb(180, 220, 255))
    bm = bmesh.new()
    torus(bm, T((0, 0, 3.4)), 6.0, 0.4, 64, 12)
    lathe(bm, T((0, 0, 13.6)), [(1.9, 0), (1.9, 0.4), (1.2, 0.9), (0.4, 1.2), (0.01, 1.25)], 32)
    tube(bm, (0, 0, 14.6), (0, 0, 16.4), 0.12)
    for a in range(4):
        ang = a * math.pi / 2 + math.pi / 4
        p0 = Vector((7.2 * math.cos(ang), 7.2 * math.sin(ang), 1.5))
        p1 = Vector((7.6 * math.cos(ang), 7.6 * math.sin(ang), 5.0))
        p2 = Vector((5.9 * math.cos(ang), 5.9 * math.sin(ang), 8.5))
        tube(bm, p0, p1, 0.35)
        tube(bm, p1, p2, 0.35)
        sphere(bm, T(p1) @ scale(0.45, 0.45, 0.45), 12, 8)
    finish(col, root, "Brass", bm, rgb(225, 175, 80))
    bm = bmesh.new()
    rbox(bm, T((0, 8.2, 4.5)) @ scale(7.4, 1.6, 1.45), 0.3)
    rbox(bm, T((0, 7.6, 6.15)) @ R(math.radians(30), 4, "X") @ scale(7.0, 1.2, 0.25), 0.4)
    finish(col, root, "Panel", bm, rgb(105, 100, 150))
    bm = bmesh.new()
    sphere(bm, T((0, 0, 16.6)) @ scale(0.4, 0.4, 0.4), 12, 8)
    panel_top = T((0, 7.6, 6.15)) @ R(math.radians(30), 4, "X")
    box(bm, panel_top @ T((-3.2, 0, 0.27)) @ scale(2.2, 0.8, 0.02))
    for i in range(6):
        cylinder(bm, panel_top @ T((0.6 + i * 1.0, 0.1, 0.3)) @ scale(0.28, 0.28, 0.06), 12)
    finish(col, root, "Lights", bm, rgb(90, 220, 255), emit=2.5)


# ---------------------------------------------------------------- trees: trunk 10 tall at the origin (matches the gameplay trunk)
def trunk(bm, top=10.0, base=1.9, mid=1.25, tip=0.8):
    lathe(bm, Matrix(), [(base, 0), (base * 0.85, 0.35), (mid * 1.1, 1.0), (mid, 4.0), (mid * 0.9, 7.5), (tip, top)], 20)


def tree_grassy(root):
    bm = bmesh.new()
    trunk(bm)
    tube(bm, (0, 0, 7.5), (2.2, 0.6, 10.5), 0.45)
    tube(bm, (0, 0, 8.2), (-2.0, -0.8, 10.8), 0.4)
    finish(col, root, "Trunk", bm, rgb(130, 85, 50))
    bm = bmesh.new()
    for i, (x, y, z, s) in enumerate(((0, 0, 12.2, 4.0), (2.6, 0.8, 10.8, 2.9), (-2.5, -0.6, 11.0, 3.0), (0.6, -2.4, 11.2, 2.7),
                                      (-0.8, 2.4, 11.4, 2.8), (1.4, 1.2, 14.0, 2.4), (-1.3, -1.0, 13.8, 2.3))):
        lump(bm, T((x, y, z)) @ scale(s, s, s * 0.9), 100 + i, 0.12, 2, 2.0)
    finish(col, root, "Leaves", bm, rgb(95, 190, 70))


def pine(bm, tiers=((3.0, 7.0, 4.3), (5.6, 9.4, 3.5), (8.2, 11.8, 2.7), (10.6, 14.2, 1.8))):
    for z0, z1, r in tiers:
        lathe(bm, Matrix(), [(r * 0.55, z0), (r, z0 + 0.25), (r * 0.98, z0 + 0.6), (0.01, z1)], 18)


def tree_forest(root):
    bm = bmesh.new()
    trunk(bm, 5.0, 1.6, 1.0, 0.7)
    finish(col, root, "Trunk", bm, rgb(110, 72, 45))
    bm = bmesh.new()
    pine(bm)
    finish(col, root, "Leaves", bm, rgb(50, 130, 65))


def tree_ice(root):
    bm = bmesh.new()
    trunk(bm, 5.0, 1.6, 1.0, 0.7)
    finish(col, root, "Trunk", bm, rgb(110, 85, 70))
    bm = bmesh.new()
    pine(bm)
    finish(col, root, "Leaves", bm, rgb(70, 135, 120))
    bm = bmesh.new()
    for z0, z1, r in ((3.0, 7.0, 4.3), (5.6, 9.4, 3.5), (8.2, 11.8, 2.7), (10.6, 14.2, 1.8)):
        h = z1 - z0
        lathe(bm, Matrix(), [(r * 0.62, z0 + h * 0.42), (r * 0.66, z0 + h * 0.5), (r * 0.3, z0 + h * 0.8), (0.01, z1 + 0.08)], 18)
    finish(col, root, "Snow", bm, rgb(245, 250, 255))


def tree_lava(root):
    bm = bmesh.new()
    trunk(bm, 9.0, 1.8, 1.0, 0.45)
    for (a, z, l) in ((0.3, 5.5, 3.6), (2.4, 6.8, 3.0), (4.2, 4.6, 3.2), (5.4, 7.6, 2.4)):
        p0 = Vector((0, 0, z))
        p1 = p0 + Vector((math.cos(a) * l, math.sin(a) * l, l * 0.8))
        tube(bm, p0, p1, 0.32)
        tube(bm, p1, p1 + Vector((math.cos(a + 0.6) * 1.2, math.sin(a + 0.6) * 1.2, 1.1)), 0.18)
    finish(col, root, "Trunk", bm, rgb(55, 45, 45))
    bm = bmesh.new()
    for c in range(4):
        a = c * math.pi / 2 + 0.4
        z = 0.3
        prev = None
        for s in range(6):
            a += rng.uniform(-0.15, 0.15)
            z += rng.uniform(0.6, 1.0)
            r = 1.2 * (1 - z / 12) + 0.02
            p = Vector((math.cos(a) * r, math.sin(a) * r, z))
            if prev:
                tube(bm, prev, p, 0.07, 6)
            prev = p
    finish(col, root, "Embers", bm, rgb(255, 110, 40), emit=3.0, smooth=False)


def tree_sky(root):
    bm = bmesh.new()
    trunk(bm, 9.5, 1.3, 0.75, 0.5)
    finish(col, root, "Trunk", bm, rgb(235, 225, 200))
    pink, lilac = bmesh.new(), bmesh.new()
    for i, (x, y, z, s) in enumerate(((0, 0, 12.0, 3.4), (2.4, 0.5, 10.6, 2.4), (-2.3, -0.4, 10.8, 2.5), (0.5, -2.2, 11.0, 2.2),
                                      (-0.6, 2.2, 11.2, 2.3), (1.2, 1.0, 13.8, 2.0), (-1.1, -0.9, 13.6, 1.9))):
        lump(pink if i % 2 == 0 else lilac, T((x, y, z)) @ scale(s, s, s * 0.85), 200 + i, 0.08, 2, 2.0)
    finish(col, root, "Leaves", pink, rgb(255, 195, 225))
    finish(col, root, "Leaves2", lilac, rgb(215, 195, 255))


# ---------------------------------------------------------------- rock (diameter 2, flat bottom on the ground), boulder, log
def rock(root):
    bm = bmesh.new()
    lump(bm, T((0, 0, 0.7)), 7, 0.22, 2, 0.7)
    finish(col, root, "Rock", bm, rgb(150, 145, 140))
    bm = bmesh.new()
    lump(bm, T((0.1, -0.1, 1.42)) @ scale(0.62, 0.62, 0.22), 8, 0.15, 2, 0.6)
    finish(col, root, "Cap", bm, rgb(110, 175, 80))


def boulder(root):
    bm = bmesh.new()
    lump(bm, T((0, 0, 1.0)), 9, 0.12, 2, 2.0)
    finish(col, root, "Rock", bm, rgb(135, 130, 128))
    bm = bmesh.new()
    for i in range(5):  # cracks
        a = i * 1.25
        p, q = Vector((math.cos(a), math.sin(a), 1.0)), Vector((math.cos(a + 0.5), math.sin(a + 0.5), 1.35))
        tube(bm, p * 1.01, q * 1.0, 0.04, 6)
    finish(col, root, "Cracks", bm, rgb(85, 80, 80), smooth=False)


def log(root, length=33.0, r=1.6):
    bm = bmesh.new()
    t = bmesh.new()
    res = bmesh.ops.create_cone(t, cap_ends=False, cap_tris=False, segments=28, radius1=r, radius2=r, depth=length)
    for v in t.verts:  # bark ridges
        a = math.atan2(v.co.y, v.co.x)
        k = 1 + 0.06 * math.sin(a * 9) + 0.03 * math.sin(a * 23 + v.co.z)
        v.co.x *= k
        v.co.y *= k
    bmesh.ops.subdivide_edges(t, edges=[e for e in t.edges if abs(e.verts[0].co.z - e.verts[1].co.z) > 1], cuts=10)
    bmesh.ops.transform(t, matrix=T((0, 0, r)) @ R(math.pi / 2, 4, "Y"), verts=t.verts)
    merge(bm, t)
    finish(col, root, "Bark", bm, rgb(120, 80, 45))
    ends, rings = bmesh.new(), bmesh.new()
    for x in (-length / 2, length / 2):
        cylinder(ends, T((x, 0, r)) @ R(math.pi / 2, 4, "Y") @ scale(r * 0.96, r * 0.96, 0.06), 28)
        for rr in (0.45, 0.9, 1.25):
            torus(rings, T((x + (0.07 if x > 0 else -0.07), 0, r)) @ R(math.pi / 2, 4, "Y"), rr * r / 1.6, 0.04, 28, 4)
    finish(col, root, "Ends", ends, rgb(225, 185, 135))
    finish(col, root, "Rings", rings, rgb(170, 120, 75))
    bm = bmesh.new()
    for i, x in enumerate((-9, -2, 6, 12)):
        lump(bm, T((x, 0.2 * (i % 2), r * 2 - 0.15)) @ scale(1.3, 0.9, 0.35), 300 + i, 0.2, 1, 0.6)
    finish(col, root, "Moss", bm, rgb(110, 170, 70))
    caps, stems = bmesh.new(), bmesh.new()
    for i, (x, y) in enumerate(((-5.0, 1.1), (8.5, -1.0))):
        z = r * 2 - 0.2
        tube(stems, (x, y, z - 0.5), (x, y * 1.15, z + 0.55), 0.13, 10)
        lathe(caps, T((x, y * 1.15, z + 0.5)), [(0.6, 0), (0.55, 0.18), (0.3, 0.4), (0.01, 0.46)], 16)
    finish(col, root, "MushroomCap", caps, rgb(230, 60, 60))
    finish(col, root, "MushroomStem", stems, rgb(250, 240, 220))


MODELS = [("Treadmill", treadmill), ("TreadmillKiosk", kiosk), ("MutationMachine", machine),
          ("Tree_Grassy", tree_grassy), ("Tree_Forest", tree_forest), ("Tree_Ice", tree_ice), ("Tree_Lava", tree_lava), ("Tree_Sky", tree_sky),
          ("Rock", rock), ("Boulder", boulder), ("Log", log)]
x = 0.0
for name, build in MODELS:
    build(model_root(col, name, (x, 40, 0)))
    x += 22.0
print("props:", len(MODELS), "meshes:", sum(1 for o in col.objects if o.type == "MESH"),
      "tris:", sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in col.objects if o.type == "MESH"))
