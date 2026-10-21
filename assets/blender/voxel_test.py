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

# the grid snaps to multiples of the voxel size, so x = 0 (every model's mirror line) is a cell boundary
_, size, origin = voxelize([("Body-Ball_ffffff", ball, shape_bbox(Matrix.Translation((0.37, 0, 0)), Vector((2, 2, 2))))], voxels_tall=20)
for n in range(3):
    assert abs(origin[n] / size - round(origin[n] / size)) < 1e-6, origin

# eye sticker: white ellipse a cell taller than wide, pupil in front, one shine; left-right symmetric except the shine
eye = eye_stamp(7)
whites = {p for p, v in eye.items() if v == "white"}
assert {(-du, dv) for du, dv in eye} == set(eye)  # the outline mirrors; only the shine sits off-centre
assert max(dv for _, dv in eye) - min(dv for _, dv in eye) + 1 == 8
pupil = [p for p, v in eye.items() if v == "pupil"]
assert len(pupil) >= 4 and {(-du, dv) for du, dv in pupil} == set(pupil)
assert sum(1 for v in eye.values() if v == "shine") == 1
assert eye_stamp(5) and len(eye_stamp(11)) > len(eye_stamp(7))

# grin sticker: m cells wide, mirror-symmetric, teeth along the top, tongue in the bottom middle
for m in (8, 9, 12):
    g = mouth_stamp(m)
    us = [du for du, _ in g]
    assert max(us) - min(us) + 1 == m, (m, us)
    assert {(m - 1 - du, dv) for du, dv in g} == set(g)
    top = max(dv for _, dv in g)
    assert any(v == "teeth" and dv >= top - 1 for (_, dv), v in g.items())
    assert all(abs(du - (m - 1) / 2) <= m / 4 for (du, _), v in g.items() if v == "tongue")

# surface: the front-most (smallest j) cell of a column, None when the column is empty
assert surface({(0, 3, 0), (0, 5, 0)}, 0, 0) == 3 and surface({(0, 3, 0)}, 1, 0) is None
print("PASS voxel stickers")

# face styles: every eye and mouth style draws something; all but the lopsided ones mirror left-right
for style in EYE_STYLES:
    e = eye_stamp(9, style)
    assert e, style
    assert {(-du, dv) for du, dv in e} == set(e), style  # the outline mirrors; a shine sits inside it
assert all(v != "white" for v in eye_stamp(9, "happy").values())  # ^ ^ closed happy eyes: no white
assert any(v == "lid" for v in eye_stamp(9, "sleepy").values())
assert sum(1 for v in eye_stamp(9, "crazy").values() if v == "pupil") < sum(1 for v in eye_stamp(9).values() if v == "pupil")
for style in MOUTH_STYLES:
    g = mouth_stamp(10, style)
    assert g, style
    us = [du for du, _ in g]
    assert min(us) >= 0 and max(us) <= 9, (style, us)
    if style != "smirk":
        assert {(9 - du, dv) for du, dv in g} == set(g), style
s = mouth_stamp(10, "smirk")
assert {(9 - du, dv) for du, dv in s} != set(s)
assert any(v == "teeth" for v in mouth_stamp(10, "shark").values())
assert any(v == "tongue" and dv < 0 for (_, dv), v in mouth_stamp(10, "tongue").items())  # sticks out below
print("PASS voxel face styles")
