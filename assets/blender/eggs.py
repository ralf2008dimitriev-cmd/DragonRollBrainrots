# Batch 1: the five themed eggs (one per world). Run inside Blender after kit.py:
#   exec(open(KIT).read()); exec(open(EGGS).read())
# Each egg is 2.6 studs tall (a Medium egg; the game scales Small/Large), pivot at the bottom centre.
import math
import random
import bmesh
from mathutils import Vector, Matrix

H = 2.6
col = clear_collection("Eggs")
egg = Egg(H)
rng = random.Random(5)


def on_surface(az, t, lift=0.0):
    return egg.point(az, t) + egg.normal(az, t) * lift, egg.normal(az, t)


def blob(bm, az, t, sx, sy, sz, spin=0.0, lift=0.0):
    p, n = on_surface(az, t, lift)
    sphere(bm, frame(p, n, spin) @ scale(sx, sy, sz), 16, 8)


def egg_body(root, color):
    bm = bmesh.new()
    egg.body(bm)
    finish(col, root, "Body", bm, color)


# ---------------------------------------------------------------- 1 Grassy Base: cream egg, green spots, a sprout on top
def grassy(root):
    egg_body(root, rgb(255, 245, 220))
    bm = bmesh.new()
    for i in range(13):  # golden-angle spread so spots never bunch up
        az = i * 2.39996
        z = -0.75 + 1.4 * (i + 0.5) / 13
        d = Vector((math.cos(az), math.sin(az), z * 1.1))
        s = rng.uniform(0.16, 0.26)
        wob = rng.uniform(0, 6)
        egg.patch(bm, d, lambda phi, s=s, wob=wob: s * (1 + 0.18 * math.sin(3 * phi + wob)), 0.025, 0.02, 4, 18)
    finish(col, root, "Spots", bm, rgb(140, 210, 100))
    bm = bmesh.new()
    top = Vector((0, 0, H))
    cylinder(bm, Matrix.Translation(top + Vector((0, 0, 0.18))) @ scale(0.05, 0.05, 0.22), 10)
    for side in (-1, 1):
        stem_top = top + Vector((0, 0, 0.38))
        m = Matrix.Translation(stem_top + Vector((side * 0.19, 0, 0.06))) @ Matrix.Rotation(side * -0.55, 4, "Y") @ scale(0.22, 0.14, 0.03)
        sphere(bm, m, 16, 8)
    sphere(bm, Matrix.Translation(top + Vector((0, 0, 0.42))) @ scale(0.07, 0.07, 0.07), 10, 6)
    finish(col, root, "Sprout", bm, rgb(90, 180, 70))


# ---------------------------------------------------------------- 2 Pine Forest: leafy green egg with an acorn cap
def forest(root):
    egg_body(root, rgb(120, 190, 90))
    bm = bmesh.new()
    for i in range(14):
        az = i * (2 * math.pi / 14)
        t = -0.15 + (0.12 if i % 2 else -0.05)
        blob(bm, az, t, 0.34, 0.15, 0.035, spin=0.9 if i % 2 else -0.9, lift=0.01)
    for i in range(6):
        blob(bm, i * 1.05 + 0.4, rng.uniform(-0.75, -0.45), 0.26, 0.12, 0.03, spin=rng.uniform(-1, 1), lift=0.01)
    finish(col, root, "Leaves", bm, rgb(60, 135, 55))
    bm = bmesh.new()
    sphere(bm, Matrix.Translation((0, 0, H - 0.12)) @ scale(0.5, 0.5, 0.26), 24, 12)
    for i in range(12):  # scales on the cap
        a = i * math.pi / 6
        sphere(bm, Matrix.Translation((0.38 * math.cos(a), 0.38 * math.sin(a), H - 0.18)) @ scale(0.1, 0.1, 0.06), 10, 6)
    cylinder(bm, Matrix.Translation((0, 0, H + 0.2)) @ scale(0.05, 0.05, 0.12), 10)
    finish(col, root, "Cap", bm, rgb(125, 85, 50))


# ---------------------------------------------------------------- 3 Frozen Cliffs: frosted egg with ice crystals
def ice(root):
    egg_body(root, rgb(170, 225, 255))
    bm = bmesh.new()
    drips = [rng.uniform(0.0, 0.35) for _ in range(9)]
    def frost_reach(phi):
        x = (phi / (2 * math.pi)) * 9
        i = int(x) % 9
        f = x - int(x)
        return 1.0 + 0.06 * math.sin(phi * 13) + drips[i] * 1.4 * max(0.0, math.sin(math.pi * f)) ** 6
    egg.patch(bm, (0, 0, 1), frost_reach, 0.05, 0.02, 10, 90)
    finish(col, root, "Frost", bm, rgb(245, 250, 255))
    bm = bmesh.new()
    for g in range(5):  # clusters of upright ice crystals growing from the lower half
        base_az = g * (2 * math.pi / 5) + 0.3
        for c in range(3):
            az = base_az + (c - 1) * 0.16
            t = -0.55 + 0.08 * (c % 2)
            p, n = on_surface(az, t, -0.1)
            out = Vector((n.x, n.y, 0)).normalized()
            tilt = (out * (0.35 + 0.15 * c) + Vector((0, 0, 1))).normalized()
            r = 0.07 + 0.025 * (2 - abs(c - 1))
            crystal(bm, frame(p, tilt, rng.uniform(0, 1)) @ scale(r, r, 0.22 + 0.14 * (c == 1)), 6, 0.9)
    finish(col, root, "Crystals", bm, rgb(200, 240, 255), smooth=False)


# ---------------------------------------------------------------- 4 Volcano Ridge: basalt egg with glowing cracks
def lava(root):
    egg_body(root, rgb(62, 46, 46))
    bm = bmesh.new()
    def seg(a, b, w):
        d = b[0] - a[0]
        mid = (a[0] + b[0]) / 2
        nn = (a[1] + b[1]).normalized()
        x = d.normalized()
        y = nn.cross(x).normalized()
        z = x.cross(y)
        rot = Matrix((x, y, z)).transposed().to_4x4()
        box(bm, Matrix.Translation(mid) @ rot @ scale(d.length / 2 + w * 0.6, w, 0.025))
    def crack(az, t, steps, w, branch):
        prev = on_surface(az, t, 0.0)
        for i in range(steps):
            az += rng.uniform(-0.22, 0.22)
            t = min(0.86, t + rng.uniform(0.1, 0.17))
            cur = on_surface(az, t, 0.0)
            seg(prev, cur, w)
            if branch and i in (2, 4):
                crack(az, t, 3, w * 0.6, False)
            prev = cur
    for c in range(6):
        crack(c * (2 * math.pi / 6) + rng.uniform(-0.25, 0.25), rng.uniform(-0.92, -0.7), 11, 0.03, True)
    finish(col, root, "Cracks", bm, rgb(255, 110, 40), emit=3.0, smooth=False)
    bm = bmesh.new()
    egg.patch(bm, (0, 0, 1), lambda phi: 0.34 + 0.05 * math.sin(phi * 5) + 0.22 * max(0.0, math.sin(phi * 4 + 0.5)) ** 8, 0.03, 0.02, 6, 64)
    finish(col, root, "Magma", bm, rgb(255, 170, 60), emit=4.0)


# ---------------------------------------------------------------- 5 Sky Peak: golden egg with stars, a halo and wings
def celestial(root):
    egg_body(root, rgb(255, 240, 160))
    bm = bmesh.new()
    for i in range(9):
        az = i * 2.2 + rng.uniform(-0.2, 0.2)
        t = rng.uniform(-0.6, 0.65)
        p, n = on_surface(az, t, 0.005)
        s = rng.uniform(0.11, 0.17)
        star(bm, frame(p, n, rng.uniform(0, 1)) @ scale(s, s, 0.25), 5, 0.45, 0.25)
    finish(col, root, "Stars", bm, rgb(255, 250, 205), emit=2.0, smooth=False)
    bm = bmesh.new()
    torus(bm, Matrix.Translation((0, 0, H + 0.32)) @ Matrix.Rotation(0.18, 4, "X"), 0.46, 0.055, 36, 10)
    finish(col, root, "Halo", bm, rgb(255, 205, 70), emit=2.5)
    bm = bmesh.new()
    for side in (-1, 1):
        p, n = on_surface(0 if side > 0 else math.pi, 0.1, -0.05)
        for f, ang in enumerate((0.35, 0.8, 1.25)):
            length = 0.5 - f * 0.08
            d = Vector((side * math.cos(ang), 0, math.sin(ang)))
            c = p + d * length * 0.9
            rot = Matrix.Rotation(-side * (math.pi / 2 - ang), 4, "Y")
            sphere(bm, Matrix.Translation(c) @ rot @ scale(0.17, 0.05, length), 16, 8)
    finish(col, root, "Wings", bm, rgb(255, 255, 255))


THEMES = [("Egg_Grassy", grassy), ("Egg_Forest", forest), ("Egg_Ice", ice), ("Egg_Lava", lava), ("Egg_Celestial", celestial)]
for i, (name, build) in enumerate(THEMES):
    build(model_root(col, name, (i * 4.0, 0, 0)))
print("eggs:", [o.name for o in col.objects if o.type == "EMPTY"], "meshes:", sum(1 for o in col.objects if o.type == "MESH"),
      "tris:", sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in col.objects if o.type == "MESH"))
