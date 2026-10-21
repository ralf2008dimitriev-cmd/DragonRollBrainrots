# Voxel decorations for the mountain's five areas (Config.Themes[k].Decor), in the obstacles' chunky style: purely
# visual, placed by build/map.luau along the path's edges and on the wall tops. Blender axes (Z up), pivot at the
# bottom centre, sizes in studs. A "Glow" region lights up (Neon). Run inside Blender after obstacles.py (its build()).
import math
from mathutils import Matrix, Vector

RZ = lambda a: Matrix.Rotation(a, 4, "Z")
RX = lambda a: Matrix.Rotation(a, 4, "X")
RY = lambda a: Matrix.Rotation(a, 4, "Y")
GREEN, DARKGREEN, WOOD, STONE, WHITE = (0.36, 0.74, 0.27), (0.20, 0.51, 0.25), (0.55, 0.36, 0.20), (0.55, 0.53, 0.52), (0.97, 0.98, 1.0)
DECOR = {}


def deco(name, shapes, colors, tall, flat=()):
    build(name, shapes, colors, tall, flat)
    DECOR[name] = TRIS[name]


# ---------------------------------------------------------------- Grassy Base
def flowers():
    shapes = []
    for i, (x, y) in enumerate(((-1.2, -0.8), (0.3, 0.9), (1.3, -0.4), (-0.4, 0.1), (0.8, 1.6), (-1.5, 1.2))):
        h = 0.9 + (i % 3) * 0.3
        shapes.append(("Stem", "block", T((x, y, h / 2)), V(0.18, 0.18, h)))
        shapes.append(("Petal" if i % 2 else "Petal2", "ball", T((x, y, h + 0.15)), V(0.7, 0.7, 0.45)))
        shapes.append(("Center", "ball", T((x, y, h + 0.3)), V(0.25, 0.25, 0.2)))
    deco("Deco_Flowers", shapes, {"Stem": DARKGREEN, "Petal": (0.95, 0.30, 0.35), "Petal2": (1.0, 0.85, 0.25), "Center": (1.0, 0.95, 0.6)}, 8,
         flat=("Center",))


def bush():
    shapes = [("Leaves", "ball", T((0, 0, 1.3)), V(3.2, 3.0, 2.6)), ("Leaves", "ball", T((1.3, 0.4, 0.9)), V(2.2, 2.0, 1.8)),
              ("Leaves", "ball", T((-1.2, -0.3, 0.9)), V(2.2, 2.0, 1.8))]
    for a in range(5):
        shapes.append(("Berry", "ball", T((math.cos(a * 1.3) * 1.4, math.sin(a * 1.3) * 1.3, 1.6 + (a % 2) * 0.5)), V(0.35, 0.35, 0.35)))
    deco("Deco_Bush", shapes, {"Leaves": GREEN, "Berry": (0.85, 0.15, 0.2)}, 10, flat=("Berry",))


def mushroom():
    shapes = [("Stem", "cyl", T((0, 0, 0.9)) @ UPRIGHT, V(1.8, 0.9, 0.9)),
              ("Cap", "halfball", T((0, 0, 1.6)), V(2.6, 2.6, 2.0))]
    for a in range(5):
        shapes.append(("Spot", "ball", T((math.cos(a * 1.26) * 0.8, math.sin(a * 1.26) * 0.8, 2.3 - (a % 2) * 0.15)), V(0.45, 0.45, 0.3)))
    deco("Deco_Mushroom", shapes, {"Stem": (0.98, 0.94, 0.86), "Cap": (0.88, 0.18, 0.15), "Spot": WHITE}, 12, flat=("Spot",))


def fence():
    shapes = []
    for x in (-3.6, -1.2, 1.2, 3.6):
        shapes.append(("Post", "block", T((x, 0, 1.0)), V(0.45, 0.45, 2.0)))
    for z in (0.7, 1.5):
        shapes.append(("Rail", "block", T((0, 0, z)), V(7.6, 0.25, 0.3)))
    deco("Deco_Fence", shapes, {"Post": (0.62, 0.42, 0.25), "Rail": (0.72, 0.52, 0.32)}, 10)


def windmill():
    shapes = []
    for i, (z0, z1, r) in enumerate(((0, 4, 3.0), (4, 8, 2.7), (8, 12, 2.4), (12, 15, 2.1))):
        shapes.append(("Wall" if i % 2 == 0 else "Wall2", "cyl", T((0, 0, (z0 + z1) / 2)) @ UPRIGHT, V(z1 - z0, 2 * r, 2 * r)))
    for z0, z1, r in ((15, 16.5, 2.6), (16.5, 18, 1.9), (18, 19.2, 1.1), (19.2, 20, 0.4)):
        shapes.append(("Roof", "cyl", T((0, 0, (z0 + z1) / 2)) @ UPRIGHT, V(z1 - z0, 2 * r, 2 * r)))
    shapes.append(("Door", "block", T((0, -2.95, 1.3)), V(1.4, 0.3, 2.6)))
    hub = V(0, -3.0, 13.0)
    for i in range(4):  # four sails on the front, thick enough to survive the voxel grid
        shapes.append(("Sail", "block", T(hub) @ RY(i * math.pi / 2 + 0.4) @ T((0, 0, 4.2)), V(2.0, 0.9, 7.0)))
    shapes.append(("Hub", "ball", T(hub - V(0, 0.3, 0)), V(1.4, 1.4, 1.4)))
    deco("Deco_Windmill", shapes, {"Wall": (0.97, 0.95, 0.90), "Wall2": (0.92, 0.28, 0.25), "Roof": (0.50, 0.30, 0.20),
                                   "Door": (0.45, 0.30, 0.18), "Sail": (0.95, 0.92, 0.85), "Hub": (0.35, 0.25, 0.18)}, 40)


# ---------------------------------------------------------------- Pine Forest
def small_pine():
    shapes = [("Trunk", "cyl", T((0, 0, 1.0)) @ UPRIGHT, V(2.0, 1.0, 1.0))]
    shapes += tiers("Leaves", ((1.5, 3.3, 2.4), (3.0, 4.8, 1.9), (4.5, 6.0, 1.3), (5.8, 7.0, 0.6)))
    deco("Deco_Pine", shapes, {"Trunk": (0.43, 0.28, 0.18), "Leaves": DARKGREEN}, 16)


def stump():
    deco("Deco_Stump", [("Bark", "cyl", T((0, 0, 0.8)) @ UPRIGHT, V(1.6, 2.6, 2.6)),
                        ("Rings", "cyl", T((0, 0, 1.62)) @ UPRIGHT, V(0.1, 2.1, 2.1)),
                        ("Moss", "ball", T((0.8, 0.5, 1.6)), V(1.0, 0.9, 0.4))],
         {"Bark": (0.45, 0.30, 0.18), "Rings": (0.86, 0.70, 0.48), "Moss": GREEN}, 8, flat=("Rings",))


def log_pile():
    shapes = []
    for i, (y, z) in enumerate(((-1.1, 0.55), (0, 0.55), (1.1, 0.55), (-0.55, 1.5), (0.55, 1.5), (0, 2.45))):
        shapes.append(("Bark", "cyl", T((0, y, z)), V(6.0, 1.1, 1.1)))
        shapes.append(("Ends", "cyl", T((3.0, y, z)), V(0.12, 0.95, 0.95)))
    deco("Deco_LogPile", shapes, {"Bark": (0.47, 0.31, 0.18), "Ends": (0.88, 0.73, 0.53)}, 10, flat=("Ends",))


def campfire():
    shapes = []
    for a in range(8):
        shapes.append(("Stone", "ball", T((math.cos(a * math.pi / 4) * 1.4, math.sin(a * math.pi / 4) * 1.4, 0.3)), V(0.8, 0.8, 0.6)))
    for a in (0.4, 2.0):
        shapes.append(("Log", "cyl", T((0, 0, 0.45)) @ RZ(a), V(2.4, 0.5, 0.5)))
    for i, (x, y, h) in enumerate(((0, 0, 1.6), (0.3, 0.2, 1.1), (-0.3, -0.1, 1.2))):
        shapes.append(("Glow", "block", T((x, y, 0.6 + h / 2)) @ RZ(i), V(0.5, 0.5, h)))
    deco("Deco_Campfire", shapes, {"Stone": STONE, "Log": (0.40, 0.26, 0.15), "Glow": (1.0, 0.55, 0.15)}, 10, flat=("Glow",))


# ---------------------------------------------------------------- Ice
def snowman():
    shapes = [("Snow", "ball", T((0, 0, 1.0)), V(2.2, 2.2, 2.0)), ("Snow", "ball", T((0, 0, 2.6)), V(1.6, 1.6, 1.5)),
              ("Snow", "ball", T((0, 0, 3.7)), V(1.1, 1.1, 1.05)),
              ("Hat", "cyl", T((0, 0, 4.45)) @ UPRIGHT, V(0.7, 0.75, 0.75)), ("Hat", "cyl", T((0, 0, 4.15)) @ UPRIGHT, V(0.1, 1.2, 1.2)),
              ("Scarf", "cyl", T((0, 0, 3.2)) @ UPRIGHT, V(0.35, 1.25, 1.25)),
              ("Carrot", "cyl", T((0, -0.75, 3.7)) @ RZ(math.pi / 2), V(0.7, 0.2, 0.2)),
              ("Coal", "ball", T((-0.22, -0.5, 3.9)), V(0.18, 0.18, 0.18)), ("Coal", "ball", T((0.22, -0.5, 3.9)), V(0.18, 0.18, 0.18))]
    deco("Deco_Snowman", shapes, {"Snow": WHITE, "Hat": (0.12, 0.12, 0.15), "Scarf": (0.85, 0.15, 0.2), "Carrot": (1.0, 0.5, 0.1),
                                  "Coal": (0.1, 0.1, 0.12)}, 14, flat=("Coal", "Carrot"))


def ice_crystal():
    shapes = []
    for i, (x, y, h, a) in enumerate(((0, 0, 4.0, 0), (0.8, 0.3, 2.6, 0.35), (-0.7, -0.2, 2.9, -0.3), (0.1, -0.8, 2.0, 0.25))):
        shapes.append(("Ice" if i % 2 == 0 else "Ice2", "block", T((x, y, h / 2 - 0.2)) @ RX(a) @ RZ(i * 0.7), V(0.8, 0.8, h)))
    deco("Deco_IceCrystal", shapes, {"Ice": (0.62, 0.86, 1.0), "Ice2": (0.78, 0.93, 1.0)}, 12)


def snow_pile():
    deco("Deco_SnowPile", [("Snow", "ball", T((0, 0, 0.3)), V(3.4, 2.6, 1.3)), ("Snow", "ball", T((0.9, 0.5, 0.2)), V(2.0, 1.8, 0.9))],
         {"Snow": WHITE}, 6)


def igloo():
    shapes = [("Snow", "halfball", T((0, 0, 0)), V(9.0, 9.0, 8.0)),
              ("Snow", "cyl", T((0, -4.4, 1.1)) @ RZ(math.pi / 2), V(3.0, 2.8, 2.8)),
              ("Door", "cyl", T((0, -5.9, 1.0)) @ RZ(math.pi / 2), V(0.2, 1.8, 1.8))]
    for z in (1.0, 2.2, 3.2):
        shapes.append(("Line", "cyl", T((0, 0, z)) @ UPRIGHT, V(0.12, 2 * math.sqrt(max(0.1, 4.5 ** 2 * (1 - (z / 4) ** 2)) + 0.05), 2 * math.sqrt(max(0.1, 4.5 ** 2 * (1 - (z / 4) ** 2))) + 0.1)))
    deco("Deco_Igloo", shapes, {"Snow": WHITE, "Door": (0.25, 0.35, 0.5), "Line": (0.80, 0.88, 0.95)}, 18, flat=("Door", "Line"))


# ---------------------------------------------------------------- Lava
def lava_pool():
    deco("Deco_LavaPool", [("Rock", "cyl", T((0, 0, 0.2)) @ UPRIGHT, V(0.4, 5.0, 3.6)),
                           ("Glow", "cyl", T((0, 0, 0.38)) @ UPRIGHT, V(0.1, 4.0, 2.7)),
                           ("Rock", "ball", T((1.9, 0.9, 0.3)), V(1.0, 0.9, 0.7)), ("Rock", "ball", T((-2.0, -0.7, 0.3)), V(1.1, 0.9, 0.7))],
         {"Rock": (0.20, 0.17, 0.17), "Glow": (1.0, 0.45, 0.10)}, 3, flat=("Glow",))  # flat: few voxels tall


def obsidian():
    shapes = []
    for i, (x, y, h, a) in enumerate(((0, 0, 5.0, 0.0), (1.0, 0.4, 3.2, 0.3), (-0.9, 0.2, 3.6, -0.25), (0.2, -0.9, 2.5, 0.2))):
        shapes.append(("Obsidian" if i % 2 == 0 else "Obsidian2", "block", T((x, y, h / 2 - 0.2)) @ RY(a) @ RZ(i * 0.8), V(0.9, 0.9, h)))
    deco("Deco_Obsidian", shapes, {"Obsidian": (0.16, 0.10, 0.22), "Obsidian2": (0.28, 0.16, 0.36)}, 12)


def vent():
    shapes = [("Rock", "cyl", T((0, 0, (z0 + z1) / 2)) @ UPRIGHT, V(z1 - z0, 2 * r, 2 * r))
              for z0, z1, r in ((0, 0.8, 2.2), (0.8, 1.6, 1.7), (1.6, 2.4, 1.2))]
    shapes.append(("Glow", "cyl", T((0, 0, 2.42)) @ UPRIGHT, V(0.1, 1.3, 1.3)))
    deco("Deco_Vent", shapes, {"Rock": (0.24, 0.20, 0.20), "Glow": (1.0, 0.40, 0.08)}, 8, flat=("Glow",))


# ---------------------------------------------------------------- Sky
def cloud():
    deco("Deco_Cloud", [("Cloud", "ball", T((0, 0, 1.4)), V(4.0, 2.8, 2.6)), ("Cloud", "ball", T((1.9, 0.2, 1.0)), V(2.8, 2.2, 2.0)),
                        ("Cloud", "ball", T((-1.9, -0.1, 1.0)), V(2.8, 2.2, 2.0)), ("Cloud", "ball", T((0.6, 0.3, 2.3)), V(2.2, 2.0, 1.8))],
         {"Cloud": WHITE}, 8)


def island():
    shapes = [("Dirt", "halfball", T((0, 0, 2.0)) @ RX(math.pi), V(6.0, 5.4, 4.0)),
              ("Grass", "cyl", T((0, 0, 2.2)) @ UPRIGHT, V(0.5, 6.2, 5.6)),
              ("Trunk", "cyl", T((0.8, 0.4, 3.6)) @ UPRIGHT, V(2.4, 0.5, 0.5)),
              ("Leaves", "ball", T((0.8, 0.4, 5.2)), V(2.4, 2.4, 2.0))]
    deco("Deco_Island", shapes, {"Dirt": (0.55, 0.38, 0.25), "Grass": (0.62, 0.86, 0.45), "Trunk": (0.92, 0.88, 0.78),
                                 "Leaves": (1.0, 0.76, 0.88)}, 18)


def rainbow():
    bands = ("Red", "Orange", "Yellow", "Green", "Blue", "Purple")
    cols = {"Red": (0.95, 0.25, 0.25), "Orange": (1.0, 0.6, 0.2), "Yellow": (1.0, 0.9, 0.3), "Green": (0.4, 0.85, 0.35),
            "Blue": (0.35, 0.6, 1.0), "Purple": (0.65, 0.4, 0.95), "Cloud": WHITE}
    shapes = []
    for b, name in enumerate(bands):
        r = 8.0 - b * 0.7
        for s in range(19):  # a half ring of blocks, each band a little inside the last
            a = math.pi * s / 18
            shapes.append((name, "block", T((math.cos(a) * r, 0, math.sin(a) * r)) @ RY(-a), V(0.75, 0.6, 1.5)))
    for x in (-6.0, 6.0):
        shapes.append(("Cloud", "ball", T((x, 0, 0.6)), V(3.4, 2.4, 2.0)))
    deco("Deco_Rainbow", shapes, cols, 20, flat=bands)


def gold_star():
    deco("Deco_Star", [("Glow", "block", T((0, 0, 1.0)) @ RY(math.pi / 4), V(1.4, 0.4, 1.4)),
                       ("Glow", "block", T((0, 0, 1.0)), V(0.6, 0.4, 2.0)), ("Glow", "block", T((0, 0, 1.0)), V(2.0, 0.4, 0.6))],
         {"Glow": (1.0, 0.85, 0.30)}, 8, flat=("Glow",))


for f in (flowers, bush, mushroom, fence, windmill, small_pine, stump, log_pile, campfire, snowman, ice_crystal, snow_pile, igloo,
          lava_pool, obsidian, vent, cloud, island, rainbow, gold_star):
    f()
for i, name in enumerate(DECOR):
    bpy.data.objects[name].location = (i * 12.0, 120, 0)
print("decor:", DECOR)
assert all(t <= 4000 for t in DECOR.values()), "over 4000 tris: %s" % {n: t for n, t in DECOR.items() if t > 4000}
