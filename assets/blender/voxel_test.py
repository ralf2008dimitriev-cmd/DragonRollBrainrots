# Self-test for voxel.py. Run inside Blender after kit.py and voxel.py; prints "PASS voxel" or raises.
import bmesh
from mathutils import Matrix, Vector

I = Matrix.Identity(4)


def solid(n, key="Body-Skin_646464"):
    return {(i, j, k): key for i in range(n) for j in range(n) for k in range(n)}


# a ball 2 across sampled 20 voxels tall (0.1 per voxel) fills about 4/3 pi / 0.001 = 4189 cells
ball = inside("ball", I, Vector((2, 2, 2)))
cells, size, origin = voxelize([("Body-Ball_ffffff", ball, shape_bbox(I, Vector((2, 2, 2))))], voxels_tall=20)
assert abs(size - 0.1) < 1e-9, size
assert 3980 <= len(cells) <= 4400, len(cells)

# a later shape wins the cells it shares with an earlier one
box = inside("block", I, Vector((2, 2, 2)))
small = inside("block", I, Vector((1, 1, 1)))
cells, _, _ = voxelize([("Body-A_ffffff", box, shape_bbox(I, Vector((2, 2, 2)))),
                        ("Body-B_000000", small, shape_bbox(I, Vector((1, 1, 1))))], voxels_tall=20)
nb = sum(1 for k in cells.values() if k == "Body-B_000000")
assert nb == 1000, nb

# a wedge holds about half a block of the same size
wedge_t = inside("wedge", I, Vector((2, 2, 2)))
wc, _, _ = voxelize([("Body-W_ffffff", wedge_t, shape_bbox(I, Vector((2, 2, 2))))], voxels_tall=20)
assert 3600 <= len(wc) <= 4400, len(wc)

# halfball: the top half (local y >= 0) of an ellipsoid
half = inside("halfball", I, Vector((2, 2, 2)))
assert half(Vector((0, 0.5, 0))) and not half(Vector((0, -0.5, 0)))

# cylinders: axis along local X, length size.x
cyl = inside("cyl", I, Vector((2, 1, 1)))
assert cyl(Vector((0.9, 0, 0))) and not cyl(Vector((0, 0.9, 0)))

# a solid 3x3x3 block meshes to exactly one quad per side
bm = bmesh.new()
c3 = solid(3)
quads = greedy(set(c3), set(c3), 1.0, Vector((0, 0, 0)), bm)
assert quads == 6, quads
bm.free()

# shading: outer-edge cells darken to x0.78, some face cells speckle to x0.90, deterministic, faces untouched
c10 = solid(10)
base = {"Body-Skin_646464": (100 / 255, 100 / 255, 100 / 255)}
s1, col1 = shade(c10, base, "t")
s2, _ = shade(c10, base, "t")
assert s1 == s2
assert s1[(0, 0, 0)] == "Body-Skin_4e4e4e", s1[(0, 0, 0)]  # corner: 3 empty neighbours, 100 * 0.78 = 78
face_keys = {s1[(5, j, k)] for j in range(1, 9) for k in range(1, 9) for _ in [0]} | {s1[(0, j, k)] for j in range(1, 9) for k in range(1, 9)}
assert "Body-Skin_5a5a5a" in face_keys, face_keys  # 100 * 0.9 = 90
assert s1[(5, 5, 5)] == "Body-Skin_646464"  # hidden inside: untouched
eye, _ = shade(solid(4, "Head-EyeWhite"), {"Head-EyeWhite": (1, 1, 1)}, "t")
assert set(eye.values()) == {"Head-EyeWhite"}
assert abs(col1["Body-Skin_4e4e4e"][0] - 78 / 255) < 1e-6

# saturate: more colourful and a bit brighter, clamped
r, g, b = saturate((0.5, 0.4, 0.3))
assert r > 0.5 and b < 0.3 and max(r, g, b) <= 1
assert saturate((1, 1, 1)) == (1, 1, 1)
print("PASS voxel")
