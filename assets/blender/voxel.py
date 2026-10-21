# Voxel style for the brainrots: sample a model's primitives on a grid (a fixed number of voxels tall, so every
# model gets the same detail), shade the visible cells like the owner-approved spike (darker outer edges, a light
# speckle), and greedy-mesh each colour region into big quads. Region keys keep chars.py's "<Group>-<Name>_<hex>"
# format; a shaded cell just gets the hex of its shaded colour, so export.py and ModelPalette need no changes.
# Run inside Blender after kit.py.
import colorsys
import math
import zlib
from mathutils import Vector

FACE = ("Eye", "Brow", "Mouth", "Teeth", "Tongue", "Cheek")  # same list as BrainrotVisuals.IsFace
UNSHADED = FACE + ("Sole", "Glove")
EDGE, SPECKLE, SPECKLE_SHARE = 0.78, 0.90, 0.30
N6 = ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))


def region_name(key):
    """"Body-Skin_aabbcc_flat" -> "Skin"."""
    return key.split("-", 1)[1].split("_", 1)[0]


def inside(shape, M_inv, size):
    """Inside-test for a Roblox-style primitive. M_inv maps a world point into the part's own frame (Roblox axes)."""
    hx, hy, hz = size.x / 2, size.y / 2, size.z / 2

    def local(p):
        return M_inv @ p
    if shape == "block":
        return lambda p: (lambda q: abs(q.x) <= hx and abs(q.y) <= hy and abs(q.z) <= hz)(local(p))
    if shape == "ball":
        return lambda p: (lambda q: (q.x / hx) ** 2 + (q.y / hy) ** 2 + (q.z / hz) ** 2 <= 1)(local(p))
    if shape == "halfball":  # top half (local y >= 0): the grin, turned upside down by its matrix
        return lambda p: (lambda q: q.y >= 0 and (q.x / hx) ** 2 + (q.y / hy) ** 2 + (q.z / hz) ** 2 <= 1)(local(p))
    if shape in ("cyl", "cylx", "cylz"):  # axis local X, length size.x, diameters size.y / size.z
        return lambda p: (lambda q: abs(q.x) <= hx and (q.y / hy) ** 2 + (q.z / hz) ** 2 <= 1)(local(p))
    if shape == "wedge":  # full bottom and back (+Z), sloping down to the front edge
        return lambda p: (lambda q: abs(q.x) <= hx and abs(q.y) <= hy and abs(q.z) <= hz
                          and (q.y + hy) / (2 * hy) <= (q.z + hz) / (2 * hz))(local(p))
    raise ValueError("unknown shape " + shape)


def shape_bbox(M, size):
    """World-space bounding box (lo, hi) of a primitive of `size` placed by matrix M."""
    pts = [M @ Vector((sx * size.x / 2, sy * size.y / 2, sz * size.z / 2)) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
    return Vector([min(p[n] for p in pts) for n in range(3)]), Vector([max(p[n] for p in pts) for n in range(3)])


def voxelize(shapes, voxels_tall=36):
    """shapes: [(region key, inside-test, (lo, hi))] in draw order; a later shape wins a shared cell.
    Returns ({(i, j, k): key}, voxel size, grid origin). Cell (i, j, k) is centred at origin + (i, j, k, + 0.5) * size."""
    lo = Vector([min(b[0][n] for _, _, b in shapes) for n in range(3)])
    hi = Vector([max(b[1][n] for _, _, b in shapes) for n in range(3)])
    size = (hi.z - lo.z) / voxels_tall
    cells = {}
    for key, test, (a, b) in shapes:
        i0, j0, k0 = (int(math.floor((a[n] - lo[n]) / size)) for n in range(3))
        i1, j1, k1 = (int(math.ceil((b[n] - lo[n]) / size)) for n in range(3))
        for i in range(i0, i1):
            for j in range(j0, j1):
                for k in range(k0, k1):
                    if test(lo + Vector((i + 0.5, j + 0.5, k + 0.5)) * size):
                        cells[(i, j, k)] = key
    return cells, size, lo


def _hex(c):
    return "%02x%02x%02x" % tuple(round(x * 255) for x in c)


def shade(cells, base_colors, seed):
    """Re-key visible cells to shaded regions: outer edges (2+ empty neighbours) x0.78, a seeded 30% of the other
    visible cells x0.90. Face, sole and glove regions stay flat. Returns (cells, {key: colour}) with every key used."""
    out, colors = {}, dict(base_colors)
    for cell, key in cells.items():
        if region_name(key).startswith(UNSHADED):
            out[cell] = key
            continue
        empty = sum(1 for d in N6 if (cell[0] + d[0], cell[1] + d[1], cell[2] + d[2]) not in cells)
        f = 1.0
        if empty >= 2:
            f = EDGE
        elif empty == 1 and zlib.crc32(("%s|%d|%d|%d" % (seed, *cell)).encode()) % 1000 < SPECKLE_SHARE * 1000:
            f = SPECKLE
        if f == 1.0:
            out[cell] = key
            continue
        c = tuple(x * f for x in base_colors[key])
        hx = _hex(base_colors[key])
        k2 = key.replace("_" + hx, "_" + _hex(c), 1) if ("_" + hx) in key else key + "_" + _hex(c)
        colors[k2] = c
        out[cell] = k2
    return out, colors


def greedy(region_cells, occupied, size, origin, bm):
    """Mesh the faces of region_cells whose neighbour isn't in `occupied`, merged into maximal rectangles.
    Returns the quad count."""
    quads = 0
    for axis in range(3):
        u, v = (axis + 1) % 3, (axis + 2) % 3
        for sign in (1, -1):
            slices = {}
            for c in region_cells:
                n = list(c); n[axis] += sign
                if tuple(n) not in occupied:
                    slices.setdefault(c[axis], set()).add((c[u], c[v]))
            for layer, mask in slices.items():
                while mask:
                    a0, b0 = min(mask)
                    a1 = a0
                    while (a1 + 1, b0) in mask:
                        a1 += 1
                    b1 = b0
                    while all((a, b1 + 1) in mask for a in range(a0, a1 + 1)):
                        b1 += 1
                    for a in range(a0, a1 + 1):
                        for b in range(b0, b1 + 1):
                            mask.discard((a, b))
                    plane = layer + (1 if sign > 0 else 0)
                    corners = []
                    for a, b in ((a0, b0), (a1 + 1, b0), (a1 + 1, b1 + 1), (a0, b1 + 1)):
                        p = [0, 0, 0]; p[axis], p[u], p[v] = plane, a, b
                        corners.append(origin + Vector(p) * size)
                    if sign < 0:
                        corners.reverse()  # (u, v, axis) is right-handed, so u x v points +axis
                    bm.faces.new([bm.verts.new(p) for p in corners])
                    quads += 1
    return quads


def saturate(rgb):
    """A bit more colourful and brighter: HSV saturation x1.25, value x1.10, each clamped to 1."""
    h, s, v = colorsys.rgb_to_hsv(*rgb)
    return tuple(colorsys.hsv_to_rgb(h, min(1.0, s * 1.25), min(1.0, v * 1.10)))
