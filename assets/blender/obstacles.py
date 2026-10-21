# Voxel obstacles, in the brainrots' chunky style (voxel.py), replacing the smooth Rock, Boulder, Log and Tree_*
# props of props.py with the same names, footprints and pivots, so build/map.luau's scales still fit the gameplay
# colliders; plus brainrot-world variants map.luau mixes in: Rock_Meatball, Rock_CoffeeCup, Boulder_Pizza,
# Log_Baguette. Blender axes (Z up), pivot at the bottom centre. A "Cap" region stays one flat colour: map.luau tints
# it with the zone's grass. Run inside Blender after kit.py, voxel.py and props.py.
import math
import bmesh
from mathutils import Matrix, Vector

T = Matrix.Translation
RX = lambda a: Matrix.Rotation(a, 4, "X")
RY = lambda a: Matrix.Rotation(a, 4, "Y")
RZ = lambda a: Matrix.Rotation(a, 4, "Z")
UPRIGHT = Matrix.Rotation(-math.pi / 2, 4, "Y")  # a voxel.py cylinder's axis (local X) stood up along Z


def V(x, y, z):
    return Vector((x, y, z))


def build(name, shapes, colors, tall, flat=(), at=(0, 0, 0)):
    """shapes: [(region, shape, matrix, size)] in draw order; colors: region -> rgb (0..1). Regions in `flat` keep one
    colour (no shading); the rest get voxel.py's edge shade and speckle. Every region becomes one mesh."""
    root = model_root(col, name, at)
    keyed = [("P-%s_%s" % (r, _hex(colors[r])), inside(s, M.inverted(), sz), shape_bbox(M, sz)) for r, s, M, sz in shapes]
    cells, size, origin = voxelize(keyed, tall)
    base = {"P-%s_%s" % (r, _hex(c)): c for r, c in colors.items()}
    shaded, cols = shade(cells, base, name)
    for c, k in cells.items():  # flat regions skip the shading
        if region_name(k) in flat:
            shaded[c] = k
    occupied = set(shaded)
    by = {}
    for c, k in shaded.items():
        by.setdefault(k, set()).add(c)
    tris = 0
    for k, cs in by.items():
        region = region_name(k)
        bm = bmesh.new()
        if greedy(cs, occupied, size, origin, bm) == 0:
            bm.free()
            continue
        tris += 2 * len(bm.faces)
        # shaded copies of a region get their own palette entries; a flat region keeps its bare name ("Cap")
        label = region if region in flat else k.split("-", 1)[1]
        emit = 2.5 if region in ("Embers", "Glow") else 0.0
        finish(col, root, label, bm, cols.get(k, base.get(k)), emit=emit, smooth=False)
    TRIS[name] = tris
    for e in PALETTE.get(name, {}).values():  # build/models.luau marks these MeshParts Voxel
        e["voxel"] = True
    return root


TRIS = {}
grey, dark = (0.59, 0.57, 0.55), (0.40, 0.38, 0.37)


# ---------------------------------------------------------------- rocks: 2 across, flat bottom, ~1.6 tall (props.rock)
def rock():
    build("Rock", [
        ("Rock", "ball", T((0, 0, 0.7)), V(2.0, 1.9, 1.5)),
        ("Rock", "ball", T((0.45, 0.3, 0.45)), V(1.2, 1.1, 0.9)),
        ("Rock", "ball", T((-0.5, -0.35, 0.4)), V(1.1, 1.0, 0.8)),
        ("Cap", "ball", T((0.1, -0.1, 1.38)), V(1.3, 1.3, 0.5)),
    ], {"Rock": grey, "Cap": (0.43, 0.69, 0.31)}, 9, flat=("Cap",))


def rock_meatball():  # a giant meatball with a dollop of sauce and a basil leaf
    build("Rock_Meatball", [
        ("Meat", "ball", T((0, 0, 0.8)), V(2.0, 2.0, 1.65)),
        ("Sauce", "ball", T((0, 0, 1.45)), V(1.3, 1.3, 0.55)),
        ("Basil", "ball", T((0.25, 0.1, 1.72)), V(0.55, 0.3, 0.2)),
    ], {"Meat": (0.55, 0.32, 0.20), "Sauce": (0.80, 0.16, 0.10), "Basil": (0.25, 0.62, 0.22)}, 10, flat=("Basil",))


def rock_coffeecup():  # a giant espresso cup and saucer
    build("Rock_CoffeeCup", [
        ("Saucer", "cyl", UPRIGHT @ T((0.08, 0, 0)), V(0.16, 2.0, 2.0)),
        ("Cup", "cyl", T((0, 0, 0.75)) @ UPRIGHT, V(1.2, 1.35, 1.35)),
        ("Coffee", "cyl", T((0, 0, 1.33)) @ UPRIGHT, V(0.1, 1.1, 1.1)),
        ("Cup", "cyl", T((0.82, 0, 0.8)) @ Matrix.Rotation(math.pi / 2, 4, "X"), V(0.22, 0.6, 0.6)),
    ], {"Saucer": (0.95, 0.95, 0.97), "Cup": (0.98, 0.98, 1.0), "Coffee": (0.36, 0.20, 0.10)}, 9, flat=("Coffee",))


# ---------------------------------------------------------------- boulder: 2 across, centred at z 1 (props.boulder)
def boulder():
    build("Boulder", [
        ("Rock", "ball", T((0, 0, 1.0)), V(2.0, 2.0, 2.0)),
        ("Crack", "block", T((0.55, -0.62, 1.2)) @ Matrix.Rotation(0.7, 4, "Z"), V(0.5, 0.2, 0.12)),
        ("Crack", "block", T((-0.4, 0.68, 0.8)) @ Matrix.Rotation(-0.5, 4, "Z"), V(0.45, 0.2, 0.12)),
    ], {"Rock": (0.53, 0.51, 0.50), "Crack": dark}, 11)


def boulder_pizza():  # a pizza rolled into a ball: crust, cheese drips, pepperoni
    shapes = [("Crust", "ball", T((0, 0, 1.0)), V(2.0, 2.0, 2.0)),
              ("Cheese", "ball", T((0, 0, 1.08)), V(1.9, 1.9, 1.86))]
    for i in range(8):
        a, b = i * 2.39, 0.4 + (i % 3) * 0.45
        d = V(math.cos(a) * math.sin(b + 0.6), math.sin(a) * math.sin(b + 0.6), math.cos(b + 0.6))
        shapes.append(("Pepperoni", "ball", T(V(0, 0, 1.0) + d * 0.93), V(0.42, 0.42, 0.42)))
    build("Boulder_Pizza", shapes, {"Crust": (0.86, 0.58, 0.28), "Cheese": (1.0, 0.82, 0.32), "Pepperoni": (0.75, 0.15, 0.12)}, 12)


# ---------------------------------------------------------------- logs: 33 long along X, radius 1.6, on the ground
def log():
    r, L = 1.6, 33.0
    shapes = [("Bark", "cyl", T((0, 0, r)), V(L, 2 * r, 2 * r)),
              ("Ends", "cyl", T((L / 2 - 0.1, 0, r)), V(0.3, 2 * r * 0.9, 2 * r * 0.9)),
              ("Ends", "cyl", T((-L / 2 + 0.1, 0, r)), V(0.3, 2 * r * 0.9, 2 * r * 0.9)),
              ("Moss", "ball", T((-5, 0.4, 2 * r - 0.1)), V(3.0, 1.6, 0.6)),
              ("Moss", "ball", T((7, -0.3, 2 * r - 0.1)), V(2.4, 1.4, 0.5))]
    build("Log", shapes, {"Bark": (0.47, 0.31, 0.18), "Ends": (0.88, 0.73, 0.53), "Moss": (0.43, 0.67, 0.27)}, 6)


def log_baguette():  # a giant baguette with its slashes
    r, L = 1.6, 33.0
    # a loaf as thick as the log all along, with rounded ends
    shapes = [("Crust", "cyl", T((0, 0, r)), V(L - 2 * r, 2 * r, 2 * r)),
              ("Crust", "ball", T((L / 2 - r, 0, r)), V(2 * r, 2 * r, 2 * r)),
              ("Crust", "ball", T((-L / 2 + r, 0, r)), V(2 * r, 2 * r, 2 * r))]
    for x in (-11, -5.5, 0, 5.5, 11):
        shapes.append(("Crumb", "block", T((x, 0, 2 * r - 0.05)) @ Matrix.Rotation(0.6, 4, "Z"), V(3.4, 0.6, 0.3)))
    build("Log_Baguette", shapes, {"Crust": (0.82, 0.55, 0.25), "Crumb": (0.98, 0.90, 0.70)}, 6, flat=("Crumb",))


# ---------------------------------------------------------------- trees: trunk 10 tall at the origin (props.trunk)
def trunk_shapes(top=10.0, base=1.9, mid=1.25):
    return [("Trunk", "cyl", T((0, 0, top * 0.35)) @ UPRIGHT, V(top * 0.7, 2 * base, 2 * base)),
            ("Trunk", "cyl", T((0, 0, top * 0.75)) @ UPRIGHT, V(top * 0.5, 2 * mid, 2 * mid))]


def tiers(region, levels):  # a stepped pine: each tier a squat cylinder, narrower going up
    return [(region, "cyl", T((0, 0, (z0 + z1) / 2)) @ UPRIGHT, V(z1 - z0, 2 * r, 2 * r)) for z0, z1, r in levels]


PINE = ((3.0, 6.0, 4.3), (5.6, 8.4, 3.5), (8.2, 10.6, 2.7), (10.6, 12.6, 1.8), (12.6, 14.2, 0.9))


def tree_grassy():
    leaves = [("Leaves", "ball", T((x, y, z)), V(s, s, s * 0.9) * 2)
              for x, y, z, s in ((0, 0, 12.2, 4.0), (2.6, 0.8, 10.8, 2.9), (-2.5, -0.6, 11.0, 3.0), (0.6, -2.4, 11.2, 2.7),
                                 (-0.8, 2.4, 11.4, 2.8), (1.4, 1.2, 14.0, 2.4))]
    build("Tree_Grassy", trunk_shapes() + leaves, {"Trunk": (0.51, 0.33, 0.20), "Leaves": (0.37, 0.75, 0.27)}, 22)


def tree_forest():
    build("Tree_Forest", trunk_shapes(5.0, 1.6, 1.0) + tiers("Leaves", PINE), {"Trunk": (0.43, 0.28, 0.18), "Leaves": (0.20, 0.51, 0.25)}, 22)


def tree_ice():
    snow = [("Snow", "cyl", T((0, 0, z1 - 0.15)) @ UPRIGHT, V(0.5, 2 * r * 0.75, 2 * r * 0.75)) for z0, z1, r in PINE]
    build("Tree_Ice", trunk_shapes(5.0, 1.6, 1.0) + tiers("Leaves", PINE) + snow,
          {"Trunk": (0.43, 0.33, 0.27), "Leaves": (0.27, 0.53, 0.47), "Snow": (0.96, 0.98, 1.0)}, 22, flat=("Snow",))


def tree_lava():
    shapes = trunk_shapes(9.0, 1.8, 1.0)
    for a, z, l in ((0.3, 5.5, 3.6), (2.4, 6.8, 3.0), (4.2, 4.6, 3.2), (5.4, 7.6, 2.4)):
        d = V(math.cos(a), math.sin(a), 0.8).normalized()
        mid = V(0, 0, z) + d * l / 2
        rot = d.to_track_quat("X", "Z").to_matrix().to_4x4()
        shapes.append(("Trunk", "cyl", T(mid) @ rot, V(l, 1.1, 1.1)))
    for i in range(10):
        a = i * 0.63
        shapes.append(("Embers", "block", T((math.cos(a) * 1.1, math.sin(a) * 1.1, 1.0 + i * 0.85)), V(0.35, 0.35, 0.35)))
    build("Tree_Lava", shapes, {"Trunk": (0.22, 0.18, 0.18), "Embers": (1.0, 0.43, 0.16)}, 20, flat=("Embers",))


def tree_sky():
    puffs = [("Leaves" if i % 2 == 0 else "Leaves2", "ball", T((x, y, z)), V(s, s, s * 0.85) * 2)
             for i, (x, y, z, s) in enumerate(((0, 0, 12.0, 3.4), (2.4, 0.5, 10.6, 2.4), (-2.3, -0.4, 10.8, 2.5),
                                               (0.5, -2.2, 11.0, 2.2), (-0.6, 2.2, 11.2, 2.3), (1.2, 1.0, 13.8, 2.0)))]
    build("Tree_Sky", trunk_shapes(9.5, 1.3, 0.75) + puffs,
          {"Trunk": (0.92, 0.88, 0.78), "Leaves": (1.0, 0.76, 0.88), "Leaves2": (0.84, 0.76, 1.0)}, 22)


# ---------------------------------------------------------------- giants: 2 across like the rocks (map.luau scales them by
# the collider), one per area (Config.Themes[k].Giant)
def giant_mushroom():
    shapes = [("Stem", "cyl", T((0, 0, 0.6)) @ UPRIGHT, V(1.2, 0.8, 0.8)),
              ("Cap", "halfball", T((0, 0, 1.05)), V(2.0, 2.0, 1.3))]
    for a in range(6):
        shapes.append(("Spot", "ball", T((math.cos(a * 1.05) * 0.62, math.sin(a * 1.05) * 0.62, 1.48 - (a % 2) * 0.08)), V(0.32, 0.32, 0.22)))
    build("Giant_Mushroom", shapes, {"Stem": (0.98, 0.94, 0.86), "Cap": (0.88, 0.18, 0.15), "Spot": (0.97, 0.98, 1.0)}, 14, flat=("Spot",))


def giant_stump():
    shapes = [("Bark", "cyl", T((0, 0, 0.6)) @ UPRIGHT, V(1.2, 1.7, 1.7)),
              ("Rings", "cyl", T((0, 0, 1.21)) @ UPRIGHT, V(0.06, 1.4, 1.4)),
              ("Moss", "ball", T((0.5, 0.3, 1.2)), V(0.7, 0.6, 0.25))]
    for a in range(5):  # roots spreading out to the full 2 across
        shapes.append(("Bark", "block", T((math.cos(a * 1.26) * 0.75, math.sin(a * 1.26) * 0.75, 0.18)) @ RZ(a * 1.26), V(0.55, 0.3, 0.36)))
    build("Giant_Stump", shapes, {"Bark": (0.45, 0.30, 0.18), "Rings": (0.86, 0.70, 0.48), "Moss": (0.43, 0.67, 0.27)}, 12, flat=("Rings",))


def giant_iceberg():
    shapes = []
    for i, (x, y, h, a) in enumerate(((0, 0, 2.2, 0.0), (0.45, 0.3, 1.5, 0.3), (-0.5, -0.2, 1.7, -0.25), (0.1, -0.5, 1.2, 0.2), (-0.3, 0.5, 1.0, -0.3))):
        shapes.append(("Ice" if i % 2 == 0 else "Ice2", "block", T((x, y, h / 2)) @ RX(a * 0.5) @ RZ(i * 0.7), V(0.9, 0.9, h)))
    shapes.append(("Snow", "ball", T((0, 0, 2.15)), V(0.7, 0.7, 0.35)))
    build("Giant_Iceberg", shapes, {"Ice": (0.62, 0.86, 1.0), "Ice2": (0.80, 0.94, 1.0), "Snow": (0.97, 0.98, 1.0)}, 14, flat=("Snow",))


def giant_volcano():
    shapes = [("Rock", "cyl", T((0, 0, (z0 + z1) / 2)) @ UPRIGHT, V(z1 - z0, 2 * r, 2 * r))
              for z0, z1, r in ((0, 0.4, 1.0), (0.4, 0.8, 0.82), (0.8, 1.2, 0.64), (1.2, 1.5, 0.5))]
    shapes.append(("Glow", "cyl", T((0, 0, 1.52)) @ UPRIGHT, V(0.06, 0.7, 0.7)))
    for a in (0.3, 2.4, 4.4):  # lava running down the sides
        shapes.append(("Glow", "block", T((math.cos(a) * 0.62, math.sin(a) * 0.62, 0.95)) @ RZ(a) @ RY(0.7), V(0.14, 0.18, 0.9)))
    build("Giant_Volcano", shapes, {"Rock": (0.24, 0.20, 0.20), "Glow": (1.0, 0.42, 0.08)}, 12, flat=("Glow",))


def giant_cloud():
    build("Giant_Cloud", [("Cloud", "ball", T((0, 0, 0.75)), V(1.6, 1.5, 1.5)), ("Cloud", "ball", T((0.5, 0.2, 0.55)), V(1.1, 1.1, 1.1)),
                          ("Cloud", "ball", T((-0.55, -0.1, 0.55)), V(1.1, 1.0, 1.0)), ("Cloud", "ball", T((0.15, 0.1, 1.25)), V(0.9, 0.9, 0.8))],
          {"Cloud": (0.97, 0.98, 1.0)}, 12)


# the smooth props of the same names go; everything else in Props stays
REPLACED = ("Rock", "Boulder", "Log", "Tree_Grassy", "Tree_Forest", "Tree_Ice", "Tree_Lava", "Tree_Sky")
for name in REPLACED:
    old = bpy.data.objects.get(name)
    if old:
        for ch in list(old.children):
            PALETTE.get(name, {}).clear()
            bpy.data.objects.remove(ch)
        bpy.data.objects.remove(old)
for f in (rock, rock_meatball, rock_coffeecup, boulder, boulder_pizza, log, log_baguette,
          tree_grassy, tree_forest, tree_ice, tree_lava, tree_sky,
          giant_mushroom, giant_stump, giant_iceberg, giant_volcano, giant_cloud):
    f()
# lay the new ones out in a row above the other props, for looking at them
for i, name in enumerate(TRIS):
    bpy.data.objects[name].location = (i * 14.0, 80, 0)
print("obstacles:", TRIS)
assert all(t <= 4000 for t in TRIS.values()), "over 4000 tris: %s" % {n: t for n, t in TRIS.items() if t > 4000}
