# Shared Blender modeling kit for Dragon Roll Brainrots. Exec'd inside Blender (bpy/bmesh/mathutils).
# Units are Roblox studs (1 Blender unit = 1 stud), Z up. Every model is an Empty named after the model with one
# mesh child per colour region, named "<Model>__<Region>"; Roblox's Import 3D turns that into a Model of MeshParts,
# and build/models.luau renames each to its region and colours it from ModelPalette, so one mesh = one colour.
import math
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler


def rgb(r, g, b):
    return (r / 255, g / 255, b / 255)


def material(name, color, emit=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    lin = tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in color)  # palette is sRGB; Blender wants linear
    bsdf.inputs["Base Color"].default_value = (*lin, 1)
    bsdf.inputs["Roughness"].default_value = 0.55
    if emit:
        bsdf.inputs["Emission Color"].default_value = (*lin, 1)
        bsdf.inputs["Emission Strength"].default_value = emit
    return m


def clear_collection(name):
    col = bpy.data.collections.get(name)
    if col:
        for o in list(col.all_objects):
            bpy.data.objects.remove(o, do_unlink=True)
    else:
        col = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(col)
    return col


def model_root(col, name, location=(0, 0, 0)):
    e = bpy.data.objects.new(name, None)
    e.empty_display_size = 0.5
    e.location = location
    col.objects.link(e)
    return e


# what every mesh looks like in Roblox, filled in by finish() and written out by write_palette()
PALETTE = {}   # model -> region -> {"c": (r, g, b), "neon": bool, "glass": bool, "mat": str | None, "t": float}
PIVOTS = {}    # model -> motor name -> (x, y, z) in Roblox axes, relative to the model's bottom centre
SIZES = {}     # model -> (x, y, z) bounding-box size in Roblox axes (lets the import step undo any unit scaling)
GLASS = {"Dome", "Crystals"}


def finish(col, parent, name, bm, color, emit=0.0, smooth=True, mat=None, t=0.0, glass=False):
    """Turn a bmesh into one named mesh child of `parent` (one colour region)."""
    PALETTE.setdefault(parent.name, {})[name] = {"c": tuple(round(c * 255) for c in color), "neon": emit > 0,
                                                 "glass": glass or name in GLASS, "mat": mat, "t": t}
    me = bpy.data.meshes.new(parent.name + "_" + name)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = smooth
    me.materials.append(material(name + "_" + "%02x%02x%02x" % tuple(int(c * 255) for c in color), color, emit))
    # object names are unique per .blend, so meshes are "<Model>__<Region>"; the game strips the prefix
    o = bpy.data.objects.new(parent.name + "__" + name, me)
    col.objects.link(o)
    o.parent = parent
    return o


# ---------------------------------------------------------------- primitives (all add into an existing bmesh)
def _apply(bm, verts, m):
    bmesh.ops.transform(bm, matrix=m, verts=verts)


def sphere(bm, m, segs=24, rings=12):
    r = bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=1)
    _apply(bm, r["verts"], m)
    return r["verts"]


def cylinder(bm, m, segs=16, cap=True, r1=1.0, r2=1.0):
    """Unit cylinder along Z from z=-1 to z=1 (radii r1 bottom, r2 top), then transformed by m."""
    r = bmesh.ops.create_cone(bm, cap_ends=cap, cap_tris=False, segments=segs, radius1=r1, radius2=r2, depth=2)
    _apply(bm, r["verts"], m)
    return r["verts"]


def box(bm, m):
    r = bmesh.ops.create_cube(bm, size=2)
    _apply(bm, r["verts"], m)
    return r["verts"]


def torus(bm, m, R=1.0, r=0.2, u=32, v=10):
    verts = []
    grid = []
    for i in range(u):
        a = 2 * math.pi * i / u
        ring = []
        for j in range(v):
            b = 2 * math.pi * j / v
            p = Vector(((R + r * math.cos(b)) * math.cos(a), (R + r * math.cos(b)) * math.sin(a), r * math.sin(b)))
            vtx = bm.verts.new(p)
            ring.append(vtx)
            verts.append(vtx)
        grid.append(ring)
    for i in range(u):
        for j in range(v):
            a, b = grid[i][j], grid[(i + 1) % u][j]
            c, d = grid[(i + 1) % u][(j + 1) % v], grid[i][(j + 1) % v]
            bm.faces.new((a, b, c, d))
    _apply(bm, verts, m)
    return verts


def star(bm, m, points=5, inner=0.45, depth=0.25):
    """Flat star in the XY plane, extruded along Z (centred), then transformed by m."""
    top, bot = [], []
    for i in range(points * 2):
        a = math.pi / 2 + math.pi * i / points
        r = 1.0 if i % 2 == 0 else inner
        top.append(bm.verts.new((r * math.cos(a), r * math.sin(a), depth / 2)))
        bot.append(bm.verts.new((r * math.cos(a), r * math.sin(a), -depth / 2)))
    ct, cb = bm.verts.new((0, 0, depth / 2)), bm.verts.new((0, 0, -depth / 2))
    n = len(top)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((ct, top[i], top[j]))
        bm.faces.new((cb, bot[j], bot[i]))
        bm.faces.new((top[i], bot[i], bot[j], top[j]))
    verts = top + bot + [ct, cb]
    _apply(bm, verts, m)
    return verts


def crystal(bm, m, sides=6, tip=0.6):
    """Hexagonal prism (z 0..1, radius 1) with a pointed tip of height `tip` above it, transformed by m."""
    ring_b = [bm.verts.new((math.cos(2 * math.pi * i / sides), math.sin(2 * math.pi * i / sides), 0)) for i in range(sides)]
    ring_t = [bm.verts.new((math.cos(2 * math.pi * i / sides), math.sin(2 * math.pi * i / sides), 1)) for i in range(sides)]
    apex = bm.verts.new((0, 0, 1 + tip))
    bm.faces.new(list(reversed(ring_b)))
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((ring_b[i], ring_b[j], ring_t[j], ring_t[i]))
        bm.faces.new((ring_t[i], ring_t[j], apex))
    verts = ring_b + ring_t + [apex]
    _apply(bm, verts, m)
    return verts


def merge(dst, src):
    """Append bmesh `src` into bmesh `dst` (src is freed)."""
    me = bpy.data.meshes.new("_merge")
    src.to_mesh(me)
    src.free()
    dst.from_mesh(me)
    bpy.data.meshes.remove(me)


def rbox(bm, m, r=0.1, segs=2):
    """Box of size 2 (like `box`) with rounded edges of radius r (in the box's own units before m), transformed by m."""
    t = bmesh.new()
    bmesh.ops.create_cube(t, size=2)
    bmesh.ops.bevel(t, geom=list(t.edges) + list(t.verts), offset=r, segments=segs, affect="EDGES", profile=0.5)
    bmesh.ops.transform(t, matrix=m, verts=t.verts)
    merge(bm, t)


def lathe(bm, m, profile, segs=24):
    """Revolve a profile [(radius, z), ...] (bottom to top) around Z; closes the ends; transformed by m."""
    rings = []
    for r, z in profile:
        rings.append([bm.verts.new((r * math.cos(2 * math.pi * i / segs), r * math.sin(2 * math.pi * i / segs), z)) for i in range(segs)])
    verts = [v for ring in rings for v in ring]
    for a, b in zip(rings, rings[1:]):
        for i in range(segs):
            j = (i + 1) % segs
            bm.faces.new((a[i], a[j], b[j], b[i]))
    bot = bm.verts.new((0, 0, profile[0][1]))
    top = bm.verts.new((0, 0, profile[-1][1]))
    for i in range(segs):
        j = (i + 1) % segs
        bm.faces.new((bot, rings[0][j], rings[0][i]))
        bm.faces.new((top, rings[-1][i], rings[-1][j]))
    verts += [bot, top]
    _apply(bm, verts, m)
    return verts


def lump(bm, m, seed, rough=0.22, subdiv=2, flat=0.35):
    """Lumpy rock: an icosphere pushed in and out at random, its bottom sliced flat at z = -flat; transformed by m."""
    import random as _r
    rr = _r.Random(seed)
    t = bmesh.new()
    bmesh.ops.create_icosphere(t, subdivisions=subdiv, radius=1)
    bumps = [(Vector((rr.uniform(-1, 1), rr.uniform(-1, 1), rr.uniform(-1, 1))).normalized(), rr.uniform(-rough, rough)) for _ in range(9)]
    for v in t.verts:
        d = v.co.normalized()
        k = 1 + sum(a * max(0.0, d.dot(c)) ** 3 for c, a in bumps)
        v.co = d * k
        if v.co.z < -flat:
            v.co.z = -flat
    bmesh.ops.transform(t, matrix=m, verts=t.verts)
    merge(bm, t)


def tube(bm, a, b, r, segs=10):
    """Cylinder of radius r from point a to point b."""
    a, b = Vector(a), Vector(b)
    d = b - a
    cylinder(bm, frame((a + b) / 2, d) @ scale(r, r, d.length / 2), segs)


# ---------------------------------------------------------------- placement helpers
def frame(origin, normal, spin=0.0):
    """Matrix whose Z axis points along `normal`, located at `origin`, spun `spin` radians about the normal."""
    z = Vector(normal).normalized()
    ref = Vector((0, 0, 1)) if abs(z.z) < 0.95 else Vector((1, 0, 0))
    x = ref.cross(z).normalized()
    y = z.cross(x)
    rot = Matrix((x, y, z)).transposed().to_4x4()
    return Matrix.Translation(origin) @ rot @ Matrix.Rotation(spin, 4, "Z")


def scale(sx, sy, sz):
    return Matrix.Diagonal((sx, sy, sz, 1))


# ---------------------------------------------------------------- egg shape (pivot at the bottom centre)
class Egg:
    """An egg of height h whose width is h / 1.3, narrower toward the top. Surface queries in (azimuth, t)."""

    def __init__(self, h):
        self.h = h
        self.r = h / 1.3 / 2

    def k(self, t):  # radius taper: wider bottom, narrower top
        return 1 - 0.12 * t

    def point(self, az, t):
        """Surface point at azimuth `az` and height parameter t in [-1, 1]."""
        rr = self.r * self.k(t) * math.sqrt(max(0.0, 1 - t * t))
        return Vector((rr * math.cos(az), rr * math.sin(az), (t + 1) * self.h / 2))

    def normal(self, az, t):
        e = 1e-3
        p = self.point(az, t)
        da = self.point(az + e, t) - p
        dt = self.point(az, min(0.999, t + e)) - self.point(az, max(-0.999, t - e))
        n = da.cross(dt)
        n = n.normalized() if n.length > 1e-9 else Vector((0, 0, 1 if t > 0 else -1))
        out = p - Vector((0, 0, self.h / 2))
        return n if n.dot(out) >= 0 else -n

    def body(self, bm, segs=40, rings=24):
        r = bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=1)
        for v in r["verts"]:
            t = v.co.z
            s = self.k(t)
            v.co = Vector((v.co.x * self.r * s, v.co.y * self.r * s, (t + 1) * self.h / 2))
        return r["verts"]

    # implicit shape: F < 0 inside, F = 0 on the shell
    def F(self, q):
        t = (q.z - self.h / 2) / (self.h / 2)
        rr = self.r * self.k(t)
        return (q.x * q.x + q.y * q.y) / (rr * rr) + t * t - 1

    def surf(self, d):
        """Surface point straight out from the egg's centre along direction d."""
        c = Vector((0, 0, self.h / 2))
        d = Vector(d).normalized()
        lo, hi = 0.0, self.h
        for _ in range(32):
            mid = (lo + hi) / 2
            if self.F(c + d * mid) < 0:
                lo = mid
            else:
                hi = mid
        return c + d * lo

    def surf_normal(self, q):
        e = 1e-4
        g = Vector((self.F(q + Vector((e, 0, 0))) - self.F(q - Vector((e, 0, 0))),
                    self.F(q + Vector((0, e, 0))) - self.F(q - Vector((0, e, 0))),
                    self.F(q + Vector((0, 0, e))) - self.F(q - Vector((0, 0, e)))))
        return g.normalized()

    def patch(self, bm, d0, reach, out=0.03, inn=0.02, rings=6, segs=24):
        """Closed patch hugging the shell around direction d0, `out` above and `inn` below the surface.
        reach(phi) gives the patch's size at angle phi (tangent-plane units, ~radians for small values),
        so wavy or dripping edges are just a reach function."""
        d0 = Vector(d0).normalized()
        ref = Vector((0, 0, 1)) if abs(d0.z) < 0.95 else Vector((1, 0, 0))
        u = ref.cross(d0).normalized()
        v = d0.cross(u)

        def at(rho, phi, off):
            w = rho * reach(phi)
            d = d0 + (u * math.cos(phi) + v * math.sin(phi)) * w
            s = self.surf(d)
            return s + self.surf_normal(s) * off

        top_c, bot_c = bm.verts.new(at(0, 0, out)), bm.verts.new(at(0, 0, -inn))
        top = [[bm.verts.new(at(i / rings, 2 * math.pi * j / segs, out)) for j in range(segs)] for i in range(1, rings + 1)]
        bot = [[bm.verts.new(at(i / rings, 2 * math.pi * j / segs, -inn)) for j in range(segs)] for i in range(1, rings + 1)]
        for j in range(segs):
            k = (j + 1) % segs
            bm.faces.new((top_c, top[0][j], top[0][k]))
            bm.faces.new((bot_c, bot[0][k], bot[0][j]))
            for i in range(rings - 1):
                bm.faces.new((top[i][j], top[i + 1][j], top[i + 1][k], top[i][k]))
                bm.faces.new((bot[i][k], bot[i + 1][k], bot[i + 1][j], bot[i][j]))
            bm.faces.new((top[-1][j], bot[-1][j], bot[-1][k], top[-1][k]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)


def write_palette(path):
    """Luau module: Palette[model][region] = { r, g, b, Neon =, Glass =, Material =, Transparency = }, plus _pivots."""
    out = ["-- Generated by assets/blender/export.py: how every mesh of the Blender models looks in Roblox (colour, Neon,",
           "-- Glass, material, transparency) and, for brainrots, where their Head/WingL/WingR joints pivot (studs, relative to",
           "-- the model's bottom centre). build/models.luau applies it to imported MeshParts.", "return {"]
    for model in sorted(PALETTE):
        items = []
        for region in sorted(PALETTE[model]):
            e = PALETTE[model][region]
            extra = (", Neon = true" if e["neon"] else "") + (", Glass = true" if e["glass"] else "")
            extra += (', Material = "%s"' % e["mat"] if e["mat"] else "") + (", Transparency = %g" % e["t"] if e["t"] else "")
            extra += ", Voxel = true" if e.get("voxel") else ""
            items.append('["%s"] = { %d, %d, %d%s }' % (region, *e["c"], extra))
        if model in SIZES:
            items.append("_size = { %.3f, %.3f, %.3f }" % SIZES[model])
        if model in PIVOTS:
            items.append("_pivots = { %s }" % ", ".join("%s = { %.3f, %.3f, %.3f }" % (k, *v) for k, v in sorted(PIVOTS[model].items())))
        out.append("\t%s = { %s }," % (model, ", ".join(items)))
    out.append("}")
    open(path, "w").write("\n".join(out) + "\n")


def export_fbx(col, path):
    """Export every object in the collection to an FBX for Roblox (Y up, -Z forward, 1 unit = 1 stud)."""
    bpy.ops.object.select_all(action="DESELECT")
    for o in col.all_objects:
        o.select_set(True)
    # FBX stores centimetres and Studio reads 1 unit as 1 stud, so scale by 0.01 to land 1 Blender unit on 1 stud
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, apply_unit_scale=True, apply_scale_options="FBX_SCALE_NONE", global_scale=0.01,
                             axis_forward="-Z", axis_up="Y", object_types={"EMPTY", "MESH"}, use_mesh_modifiers=True,
                             mesh_smooth_type="FACE", add_leaf_bones=False, bake_anim=False, path_mode="AUTO")
