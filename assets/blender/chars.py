# Batch 3: the 21 brainrots in the owner-approved voxel style (docs/superpowers/specs/2026-10-21-voxel-brainrots-design.md).
# Each look keeps the shapes, sizes and Roblox coordinates (Y up, +Z front) ported from build/brainrots.luau, so the
# characters stay the ones players know; Builder samples those shapes on a voxel grid (voxel.py) and adds the big
# features: protruding eyes, brows, cheeks, a toothy grin, white gloves and rounded shoes.
# Groups (Body, Head, WingL, WingR) become the mesh-name prefix "<Group>-<Region>"; build/models.luau rigs them on the
# Head/WingL/WingR joints recorded in PIVOTS. Run inside Blender after kit.py and voxel.py.
import math
import bmesh
from mathutils import Vector, Matrix

col = clear_collection("Brainrots")
RB = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Roblox (x, y, z) -> Blender (x, -z, y)
rad = math.radians
GROUP = {"body": "Body", "head": "Head", "armL": "WingL", "armR": "WingR", "ring": "Ring"}


def V3(x, y, z):
    return Vector((x, y, z))


def C(r, g, b):
    return (r / 255, g / 255, b / 255)


def CF(*a):
    """CFrame.new(x, y, z) / CFrame.new(V3) as a 4x4 matrix in Roblox axes."""
    return Matrix.Translation(a[0] if len(a) == 1 else Vector(a))


def A(rx, ry, rz):
    """CFrame.Angles(rx, ry, rz) = Rx * Ry * Rz."""
    return Matrix.Rotation(rx, 4, "X") @ Matrix.Rotation(ry, 4, "Y") @ Matrix.Rotation(rz, 4, "Z")


def hexc(color):
    return "%02x%02x%02x" % tuple(round(c * 255) for c in color)


class Builder:
    """Collects a look's primitives, then done() voxelizes them (voxel.py) into one mesh per shaded colour region."""

    def __init__(self, name, at):
        self.root = model_root(col, name, at)
        self.regions = {}
        self.pivots = {}
        self.shapes = []  # (key, shape, matrix, size) in draw order
        self.info = {}    # key -> (colour, material, transparency, flat)
        self.eye_specs = []    # (group, centre, gap, d): pixel-art eye stickers stamped in done()
        self.mouth_specs = []  # (group, at, width)

    def region(self, group, name, color, material=None, t=0.0, flat=False):
        base = "Skin" if name == "Part" else name
        key = "%s-%s" % (GROUP[group], base) if base.startswith("Eye") else "%s-%s_%s%s" % (GROUP[group], base, hexc(color), "_flat" if flat else "")
        if key not in self.regions:
            self.regions[key] = {"bm": bmesh.new(), "color": color, "mat": material, "t": t, "flat": flat}
        return self.regions[key]["bm"]

    def add(self, group, shape, size, at, color, material=None, props=None):
        props = props or {}
        cf = at if isinstance(at, Matrix) else CF(at)
        if not isinstance(size, Vector):
            size = V3(size, size, size)
        name = props.get("Name", "Part")
        if name == "Mouth":  # a look's own mouth becomes a toothy grin in the same spot
            self.smile(group, cf.to_translation(), max(size.x, 0.6) * 1.3 / 2.4)  # smile() widens by 2.4
            return
        if shape == "cyl":
            cf = cf @ A(0, 0, rad(90))
        elif shape == "cylz":
            cf = cf @ A(0, rad(90), 0)
        if not name.startswith(FACE + ("Sole", "Glove")):
            color = saturate(color)
        base = "Skin" if name == "Part" else name
        flat = shape == "wedge"
        key = "%s-%s" % (GROUP[group], base) if base.startswith("Eye") else "%s-%s_%s%s" % (GROUP[group], base, hexc(color), "_flat" if flat else "")
        self.info[key] = (color, material, props.get("Transparency", 0.0), flat)
        self.shapes.append((key, shape, RB @ cf, size))

    def ball(self, group, name, pos, dia, color):
        self.add(group, "ball", V3(*dia), pos, color, None, {"Name": name})

    def pivot(self, group, motor, pos):
        self.pivots[motor] = Vector(pos)

    # big cartoon eyes facing +Z, stamped in done() as pixel-art stickers on the front of the head (mirrored, so both
    # match) with brows above and cheeks below unless the look draws its own Brow / Cheek. `iris` is kept for the
    # looks' calls; the sticker pupil is dark.
    def eyes(self, group, center, gap, d, iris=None):
        self.eye_specs.append((group, Vector(center), max(gap * 1.25, d * 1.0), d))

    # open toothy grin on the front face (a sticker too): black half-ellipse, teeth along the top, a tongue below
    def smile(self, group, at, w, tongue=True):
        self.mouth_specs.append((group, Vector(at), w * 2.4))

    def legs(self, spots, top, d, color, shoe=C(230, 40, 50)):
        for x, z in spots:
            self.add("body", "cyl", V3(top - 0.4, d, d), V3(x, 0.4 + (top - 0.4) / 2, z), color)
            # rounded shoe over a flat white sole (laces are thinner than a voxel)
            self.add("body", "block", V3(d + 1.2, 0.18, d + 1.5), V3(x, 0.09, z + 0.3), C(255, 255, 255), None, {"Name": "Sole"})
            self.add("body", "ball", V3(d + 1.2, 0.75, d + 1.6), V3(x, 0.4, z + 0.3), shoe, None, {"Name": "Shoe"})

    # arm hanging from a shoulder (group armL/armR on joint WingL/WingR), ending in a white glove
    def arm(self, side, shoulder, length, d, color, angle=20):
        g = "armL" if side < 0 else "armR"
        self.pivot(g, "WingL" if side < 0 else "WingR", shoulder)
        base = CF(shoulder) @ A(0, 0, rad(angle * side))
        self.add(g, "cyl", V3(length, d, d), base @ CF(0, -length / 2, 0), color)
        hand = base @ CF(0, -length, 0)
        self.add(g, "ball", d * 2.2, hand, C(255, 255, 255), None, {"Name": "Glove"})
        self.add(g, "ball", d * 0.9, hand @ CF(-side * d * 0.8, d * 0.4, d * 0.6), C(255, 255, 255), None, {"Name": "Glove"})
        return g, hand.to_translation()

    def done(self, name):
        if not self.mouth_specs and self.eye_specs:  # every brainrot grins: put one under the eyes
            group, center, g, d = self.eye_specs[-1]
            self.mouth_specs.append((group, center + V3(0, -d * 1.6, 0), g * 1.6 * 2.4))
        clear = {k for k, (_, mat, t, _) in self.info.items() if t > 0 or mat == "Glass" or k in GLASS}
        # see-through first so solid parts win; shades go over the face stickers' column, so they're drawn last
        kept = sorted(self.shapes, key=lambda sh: -1 if sh[0] in clear else 1 if region_name(sh[0]) == "Shades" else 0)
        tall = VOXELS_TALL.get(name, 36)
        top = max(shape_bbox(M, sz)[1].z for _, _, M, sz in kept)
        bottom = min(shape_bbox(M, sz)[0].z for _, _, M, sz in kept)
        least = 1.2 * (top - bottom) / tall  # anything thinner than this would slip between voxel centres
        shapes = []
        for k, shape, M, sz in kept:
            sz = Vector([max(least, c) for c in sz])
            shapes.append((k, inside(shape, M.inverted(), sz), shape_bbox(M, sz)))
        cells, size, origin = voxelize(shapes, tall)
        LOST.extend("%s:%s" % (name, k) for k in {k for k, _, _ in shapes} - set(cells.values()))
        face = self.stamp_face(cells, size, origin, clear, FACES.get(name, {}))
        shaded, colors = shade(cells, {k: v[0] for k, v in self.info.items()}, name)
        shaded.update(face)
        opaque = {c for c, k in cells.items() if k not in clear}  # see-through cells don't hide what's behind them
        by_key, base_of = {}, {}
        for c, k in shaded.items():
            by_key.setdefault(k, set()).add(c)
            base_of[k] = face.get(c) or cells[c]
        lo = Vector((1e9, 1e9, 1e9))
        hi = -lo
        for k, cs in by_key.items():
            _, mat, t, flat = self.info[base_of[k]]
            # the body behind a face sticker stays whole, so a blinking or glancing face never shows a hole
            behind = opaque if k in self.info and region_name(k).startswith(FACE) else opaque - set(face)
            bm = bmesh.new()
            if greedy(cs, behind | cs, size, origin, bm) == 0:
                bm.free()
                continue
            for v in bm.verts:
                lo = Vector(map(min, lo, v.co)); hi = Vector(map(max, hi, v.co))
            finish(col, self.root, k, bm, colors.get(k, self.info[base_of[k]][0]), emit=1.5 if mat == "Neon" else 0.0, smooth=False,
                   mat=mat if mat not in ("Neon", "Glass") else None, t=t, glass=mat == "Glass")
        ref = V3((lo.x + hi.x) / 2, lo.z, -(lo.y + hi.y) / 2)  # bottom centre, back in Roblox axes
        PIVOTS[self.root.name] = {m: tuple(p - ref) for m, p in self.pivots.items()}

    def stamp_face(self, cells, size, origin, clear, style):
        """Pixel-art eyes, brows, cheeks and grin in front of each face's own group, as {cell: key}. Columns are
        mirrored about x = 0 when a face is centred, and every sticker is filled back to the head so it never floats."""
        own = {region_name(k) for k, _, _, _ in self.shapes}
        i0 = round(-origin.x / size)  # x = 0 is the boundary between columns i0 - 1 and i0
        out = {}

        def col_of(p):  # Roblox point -> (i, k) column
            b = RB @ p
            return math.floor((b.x - origin.x) / size), math.floor((b.z - origin.z) / size)

        def key(group, region, color):
            k = "%s-%s" % (GROUP[group], region) if region.startswith("Eye") else "%s-%s_%s" % (GROUP[group], region, hexc(color))
            self.info[k] = (color, None, 0.0, False)
            return k

        # a face can sit on a lightly tinted part (the lion's bulb) but not on glass you see through
        glassy = {k for k in clear if self.info[k][2] >= 0.5 or self.info[k][1] == "Glass" or k in GLASS}

        def place(group, pixels):  # pixels: {(i, k): (front key, cells in front of the plane, key filling behind it)}
            # a face sits on the head or the body (a potato's eyes are on its body), never on an arm
            mine = {c for c, k in cells.items() if k.startswith(("Head-", "Body-")) and k not in glassy}
            if not any((c[0], c[2]) in pixels for c in mine):  # a face on glass (the lion's bulb) sits on the glass
                mine = {c for c, k in cells.items() if k.startswith(("Head-", "Body-"))}
            surf = {}
            for (i, k) in pixels:
                js = [c[1] for c in mine if c[0] == i and c[2] == k]
                surf[(i, k)] = min(js) if js else None
            known = [j for j in surf.values() if j is not None]
            if not known:
                return
            jf = min(known)  # the sticker's plane: just in front of the front-most head cell it covers
            for (i, k), (front, lift, fill) in pixels.items():
                back = (surf[(i, k)] if surf[(i, k)] is not None else jf) - 1
                for j in range(jf - 1 - lift, back + 1):
                    if cells.get((i, j, k)) in (None, *glassy):  # a face shows through a glass helmet
                        out[(i, j, k)] = front if j == jf - 1 - lift else fill

        for group, center, g, d in self.eye_specs:
            n0 = max(5, round(1.8 * d / size)) | 1
            white, pupil, shine = key(group, "EyeWhite", C(255, 255, 255)), key(group, "EyePupil", C(15, 15, 20)), key(group, "EyeShine", C(255, 255, 255))
            lid, lash = key(group, "EyeLid", C(70, 40, 25)), key(group, "EyeLash", C(15, 15, 20))
            brow, cheek = key(group, "Brow", C(90, 45, 15)), key(group, "Cheek", C(255, 105, 150))
            ir, kc = col_of(center + V3(g, 0, 0))
            il = 2 * i0 - 1 - ir if abs(center.x) < 1e-6 else col_of(center - V3(g, 0, 0))[0]
            brows = style.get("brows", "happy")
            for side, ic in ((1, ir), (-1, il)):
                n = n0 + 2 if style.get("derp") and side < 0 else n0  # one eye bigger: a goofy look
                stamp = eye_stamp(n, style.get("eyes", "round"))
                top, bot = max(dv for _, dv in stamp), min(dv for _, dv in stamp)
                px = {}
                for (du, dv), kind in stamp.items():  # white two cells thick, pupil, shine and lid one more in front
                    if kind == "white":
                        px[(ic + du, kc + dv)] = (white, 1, white)
                    elif kind == "lash":
                        px[(ic + du, kc + dv)] = (lash, 1, lash)
                    else:
                        front = {"pupil": pupil, "shine": shine, "lid": lid}[kind]
                        px[(ic + du, kc + dv)] = (front, 2, white) if any(v == "white" for v in stamp.values()) else (front, 1, front)
                if "Brow" not in own and brows != "none":
                    for du in range(-(n // 2), n // 2 + 1):
                        inner = du * side < 0
                        # happy: inner end up; worried: inner end up two; angry: inner end down; raised: the right
                        # brow sits two rows higher; heavy: a thick flat bar
                        tilt = {"happy": 1 if inner else 0, "worried": 2 if inner else 0, "angry": 0 if inner else 1,
                                "raised": 2 if side > 0 else 0, "heavy": 0}[brows]
                        for t in range(2 if n >= 9 or brows == "heavy" else 1):
                            px[(ic + du, kc + top + 2 + t + tilt)] = (brow, 1, brow)
                if "Cheek" not in own and style.get("cheeks", True):
                    for du in (n // 2, n // 2 + 1):
                        px[(ic + side * du, kc + bot - 1)] = (cheek, 0, cheek)
                place(group, px)
        for group, at, W in self.mouth_specs:
            m = max(6, round(W / size))
            ic, kc = col_of(at)
            if abs(at.x) < 1e-6:
                m += m % 2
                left = i0 - m // 2
            else:
                left = ic - m // 2
            stamp = mouth_stamp(m, style.get("mouth", "grin"))
            h = max(dv for _, dv in stamp) + 1
            keys = {"mouth": key(group, "Mouth", C(18, 18, 24)), "teeth": key(group, "Teeth", C(255, 255, 255)), "tongue": key(group, "Tongue", C(230, 60, 80))}
            place(group, {(left + du, kc - h // 2 + dv): (keys[kind], 0, keys[kind]) for (du, dv), kind in stamp.items()})
        return out


# each character's face, picked to suit it (eyes / brows / mouth styles from voxel.py; derp = one eye bigger)
FACES = {
    "SneakerSardine": {"eyes": "round", "brows": "angry", "mouth": "smirk"},     # sporty, confident
    "Toast": {"eyes": "round", "brows": "happy", "mouth": "tongue"},             # jumpy, excited
    "Potato": {"eyes": "sleepy", "brows": "raised", "mouth": "flat"},            # deep in thought
    "PizzaPenguin": {"eyes": "round", "brows": "happy", "mouth": "grin"},        # a proud chef (^ ^ eyes vanish on black)
    "WalkingFridge": {"eyes": "sleepy", "brows": "none", "mouth": "smile"},      # cool and chill
    "BananaBallerina": {"eyes": "lashes", "brows": "happy", "mouth": "smile"},   # graceful
    "NinjaCoffee": {"eyes": "narrow", "brows": "angry", "mouth": "flat", "cheeks": False},  # focused ninja
    "FlipFlopShark": {"eyes": "round", "brows": "angry", "mouth": "shark"},      # toothy
    "WasherCat": {"eyes": "star", "brows": "none", "mouth": "cat"},              # cute cat :3
    "PlaneCroc": {"eyes": "round", "brows": "raised", "mouth": "toothy"},        # daring pilot
    "MelonGorilla": {"eyes": "round", "brows": "angry", "mouth": "toothy", "cheeks": False},  # tough
    "PhoneOctopus": {"eyes": "round", "brows": "raised", "mouth": "o"},          # chatty
    "PastaGiraffe": {"eyes": "round", "brows": "happy", "mouth": "tongue", "derp": True},  # goofy
    "ToasterRhino": {"eyes": "round", "brows": "heavy", "mouth": "buck", "cheeks": False},  # grumpy
    "CactusElephant": {"eyes": "round", "brows": "worried", "mouth": "smile"},   # shy
    "PizzaBomber": {"eyes": "crazy", "brows": "angry", "mouth": "toothy", "cheeks": False},  # wild
    "BulbLion": {"eyes": "round", "brows": "happy", "mouth": "grin"},            # bright idea
    "RocketTurtle": {"eyes": "round", "brows": "none", "mouth": "smirk"},        # cool (wears shades)
    "GalaxyCow": {"eyes": "star", "brows": "worried", "mouth": "o"},             # starstruck
    "LogKing": {"eyes": "crazy", "brows": "heavy", "mouth": "fangs", "cheeks": False},  # creepy
    "LasagnaEmperor": {"eyes": "sleepy", "brows": "raised", "mouth": "smirk"},   # smug
}
VOXELS_TALL = {"PastaGiraffe": 60}  # per-look grid height: the giraffe's head is tiny next to its neck
LOST = []         # "<look>:<region>" for regions too thin to keep a single voxel


looks = {}


def look(f):
    looks[f.__name__] = f
    return f


@look
def SneakerSardine(b):
    body = C(150, 175, 205)
    b.add("body", "block", V3(2, 2.2, 3.6), V3(0, 3.2, 0), body, "Foil")
    b.add("body", "block", V3(1.9, 0.8, 3.4), V3(0, 2.45, 0.05), C(240, 245, 250))
    b.add("body", "block", V3(0.3, 1.8, 1.2), CF(0, 3.6, -2.2) @ A(rad(35), 0, 0), body)
    b.add("body", "block", V3(0.3, 1.8, 1.2), CF(0, 2.8, -2.2) @ A(rad(-35), 0, 0), body)
    for i in range(5):  # scales
        b.add("body", "ball", V3(0.5, 0.5, 0.18), V3(1.01, 3.3 + (i % 2) * 0.45, -1.2 + i * 0.55), C(120, 145, 180), None, {"Name": "Scale"})
        b.add("body", "ball", V3(0.5, 0.5, 0.18), V3(-1.01, 3.3 + (i % 2) * 0.45, -1.2 + i * 0.55), C(120, 145, 180), None, {"Name": "Scale"})
    b.pivot("head", "Head", V3(0, 3.2, 1.6))
    b.add("head", "block", V3(1.9, 2, 1.2), V3(0, 3.3, 2.3), body, "Foil")
    b.eyes("head", V3(0, 3.7, 2.9), 0.5, 0.6)
    b.smile("head", V3(0, 2.85, 2.92), 0.9)
    b.arm(-1, V3(-1.05, 3.3, 0.6), 1.0, 0.3, body, 50)
    b.arm(1, V3(1.05, 3.3, 0.6), 1.0, 0.3, body, 50)
    b.legs([(-0.5, 0), (0.5, 0)], 2.2, 0.35, C(245, 205, 170))


@look
def Toast(b):
    crust, bread = C(170, 110, 60), C(235, 190, 120)
    b.add("body", "block", V3(3.2, 3.2, 0.5), V3(0, 3.3, -0.05), crust)
    b.add("body", "cylz", V3(0.5, 1.8, 1.8), V3(-0.75, 4.9, -0.05), crust)
    b.add("body", "cylz", V3(0.5, 1.8, 1.8), V3(0.75, 4.9, -0.05), crust)
    b.add("body", "block", V3(2.8, 2.9, 0.55), V3(0, 3.3, 0.05), bread)
    b.add("body", "cylz", V3(0.55, 1.45, 1.45), V3(-0.75, 4.85, 0.05), bread)
    b.add("body", "cylz", V3(0.55, 1.45, 1.45), V3(0.75, 4.85, 0.05), bread)
    b.add("body", "block", V3(1.1, 0.12, 0.7), V3(0.4, 5.15, 0.05), C(255, 235, 140), None, {"Name": "Butter"})
    b.pivot("head", "Head", V3(0, 3.6, 0.3))
    b.eyes("head", V3(0, 4.0, 0.4), 0.55, 0.6)
    b.smile("head", V3(0, 3.1, 0.4), 0.8)
    b.add("head", "ball", V3(0.45, 0.35, 0.15), V3(-1, 3.4, 0.38), C(255, 140, 150), None, {"Name": "Cheek"})
    b.add("head", "ball", V3(0.45, 0.35, 0.15), V3(1, 3.4, 0.38), C(255, 140, 150), None, {"Name": "Cheek"})
    b.arm(-1, V3(-1.6, 3.4, 0), 1.3, 0.25, crust, 130)
    b.arm(1, V3(1.6, 3.4, 0), 1.3, 0.25, crust, 130)
    b.legs([(-0.6, 0), (0.6, 0)], 1.8, 0.28, crust, C(60, 120, 230))


@look
def Potato(b):
    skin = C(190, 150, 95)
    b.add("body", "ball", V3(3.4, 3.7, 3.3), V3(0, 2.6, 0), skin, "Sand")
    for o in (V3(1.2, 3.2, 0.9), V3(-1.3, 2.2, 0.8), V3(0.4, 1.4, 1.3), V3(-0.6, 3.8, 0.6)):
        b.add("body", "ball", 0.35, V3(0, 2.6, 0) + o, C(140, 105, 60), None, {"Name": "Spot"})
    b.pivot("head", "Head", V3(0, 3.6, 0))
    b.add("head", "cyl", V3(0.15, 2.4, 2.4), V3(0, 4.25, 0), C(30, 30, 35))
    b.add("head", "cyl", V3(1, 1.5, 1.5), V3(0, 4.8, 0), C(30, 30, 35))
    b.add("head", "cyl", V3(0.25, 1.55, 1.55), V3(0, 4.4, 0), C(200, 40, 40))
    b.eyes("head", V3(0, 3.1, 1.45), 0.5, 0.55)
    b.add("head", "block", V3(0.7, 0.15, 0.15), V3(0, 2.4, 1.6), C(40, 20, 20), None, {"Name": "Mouth"})
    b.add("head", "block", V3(0.5, 0.1, 0.1), CF(-0.5, 3.6, 1.55) @ A(0, 0, rad(-12)), C(60, 40, 25), None, {"Name": "Brow"})
    b.add("head", "block", V3(0.5, 0.1, 0.1), CF(0.5, 3.6, 1.55) @ A(0, 0, rad(12)), C(60, 40, 25), None, {"Name": "Brow"})
    b.arm(-1, V3(-1.6, 2.6, 0.2), 1.1, 0.25, skin, 25)
    b.arm(1, V3(1.6, 2.6, 0.2), 1.0, 0.25, skin, 150)  # hand to chin: thinking
    b.legs([(-0.6, 0), (0.6, 0)], 1.2, 0.28, skin, C(90, 60, 40))


@look
def PizzaPenguin(b):
    black, white = C(30, 30, 40), C(245, 245, 245)
    b.add("body", "ball", V3(3, 3.2, 3), V3(0, 2.3, 0), black)
    b.add("body", "ball", V3(2.4, 2.6, 2.4), V3(0, 2.2, 0.5), white)
    b.add("body", "block", V3(0.8, 0.3, 1.1), V3(-0.6, 0.15, 0.6), C(255, 150, 30))
    b.add("body", "block", V3(0.8, 0.3, 1.1), V3(0.6, 0.15, 0.6), C(255, 150, 30))
    b.add("body", "block", V3(1.6, 0.35, 0.2), V3(0, 3.3, 1.42), C(220, 40, 40), None, {"Name": "Bowtie"})
    b.pivot("head", "Head", V3(0, 3.6, 0))
    b.add("head", "ball", 2.2, V3(0, 4.4, 0), black)
    b.add("head", "ball", V3(1.6, 1.5, 1.4), V3(0, 4.3, 0.45), white)
    b.add("head", "wedge", V3(0.5, 0.35, 0.7), CF(0, 4.1, 1.25) @ A(0, rad(180), 0), C(255, 150, 30))
    b.eyes("head", V3(0, 4.6, 1.05), 0.35, 0.45)
    b.add("head", "cyl", V3(1.2, 1.5, 1.5), V3(0, 5.75, 0), white, "Fabric")
    for x in (-0.45, 0, 0.45):
        b.add("head", "ball", 1.1, V3(x, 6.4, 0), white, "Fabric")
    b.arm(-1, V3(-1.4, 3, 0), 1.3, 0.35, black, 25)
    g, hand = b.arm(1, V3(1.4, 3, 0), 1.0, 0.35, black, 70)
    b.add(g, "cyl", V3(0.2, 2.4, 2.4), hand + V3(0.4, 0.2, 0.4), C(230, 160, 70))
    b.add(g, "cyl", V3(0.22, 2.0, 2.0), hand + V3(0.4, 0.22, 0.4), C(255, 200, 70))
    for i in range(1, 5):
        a = i / 4 * math.pi * 2
        b.add(g, "cyl", V3(0.24, 0.45, 0.45), hand + V3(0.4 + math.cos(a) * 0.55, 0.24, 0.4 + math.sin(a) * 0.55), C(200, 40, 30))


@look
def WalkingFridge(b):
    white = C(235, 240, 245)
    b.add("body", "block", V3(2.6, 4.4, 2.2), V3(0, 3.6, 0), white)
    b.add("body", "block", V3(2.62, 0.12, 2.22), V3(0, 4.4, 0), C(170, 175, 185))
    b.add("body", "block", V3(0.18, 1.2, 0.25), V3(1, 5.0, 1.15), C(160, 165, 175), "Metal")
    b.add("body", "block", V3(0.18, 1.6, 0.25), V3(1, 3.4, 1.15), C(160, 165, 175), "Metal")
    for i, c in enumerate((C(255, 80, 80), C(80, 200, 255), C(255, 220, 60)), 1):
        b.add("body", "block", V3(0.4, 0.4, 0.12), V3(-0.8 + i * 0.4, 2.6 + (i % 2) * 0.4, 1.12), c, None, {"Name": "Magnet"})
    b.pivot("head", "Head", V3(0, 5.2, 0.6))
    b.eyes("head", V3(-0.2, 5.1, 1.15), 0.45, 0.55)
    b.smile("head", V3(-0.2, 4.65, 1.16), 0.6)
    b.arm(-1, V3(-1.35, 4.2, 0), 1.4, 0.3, C(200, 205, 215), 25)
    b.arm(1, V3(1.35, 4.2, 0), 1.4, 0.3, C(200, 205, 215), 25)
    b.legs([(-0.6, 0), (0.6, 0)], 1.4, 0.32, C(200, 205, 215))


@look
def BananaBallerina(b):
    yellow = C(255, 225, 60)
    for i in range(4):
        b.add("body", "block", V3(1.3, 1.1, 1.3), CF(math.sin(i * 0.5) * 0.35, 2.9 + i * 1.0, 0) @ A(0, 0, rad(-i * 7)), yellow)
    b.add("body", "block", V3(0.5, 0.6, 0.5), V3(0.7, 6.8, 0), C(110, 80, 40))
    b.add("body", "cyl", V3(0.5, 3.2, 3.2), V3(0, 2.6, 0), C(255, 150, 200), "Fabric")
    b.add("body", "cyl", V3(0.3, 3.6, 3.6), V3(0, 2.35, 0), C(255, 255, 255), "Fabric")
    for i in range(10):  # tutu ruffles
        a = i / 10 * math.pi * 2
        b.add("body", "ball", V3(0.9, 0.35, 0.9), V3(math.cos(a) * 1.65, 2.45, math.sin(a) * 1.65), C(255, 170, 215), "Fabric", {"Name": "Ruffle"})
    b.pivot("head", "Head", V3(0.3, 4.8, 0))
    b.eyes("head", V3(0.35, 5.1, 0.65), 0.35, 0.45)
    b.add("head", "block", V3(0.4, 0.12, 0.12), V3(0.35, 4.6, 0.7), C(200, 40, 80), None, {"Name": "Mouth"})
    b.add("head", "ball", V3(0.3, 0.22, 0.1), V3(-0.15, 4.75, 0.68), C(255, 140, 150), None, {"Name": "Cheek"})
    b.add("head", "ball", V3(0.3, 0.22, 0.1), V3(0.85, 4.75, 0.68), C(255, 140, 150), None, {"Name": "Cheek"})
    b.arm(-1, V3(-0.6, 4.0, 0), 1.5, 0.22, yellow, 150)
    b.arm(1, V3(0.9, 4.2, 0), 1.5, 0.22, yellow, 150)
    b.legs([(-0.35, 0), (0.35, 0)], 2.3, 0.25, C(255, 220, 230), C(255, 160, 200))


@look
def NinjaCoffee(b):
    b.add("body", "cyl", V3(2.8, 2.6, 2.6), V3(0, 2.8, 0), C(250, 250, 245))
    b.add("body", "cyl", V3(0.15, 2.4, 2.4), V3(0, 4.2, 0), C(110, 65, 35))
    b.add("body", "cyl", V3(0.3, 2.7, 2.7), V3(0, 1.55, 0), C(120, 75, 45), None, {"Name": "Sleeve"})
    b.add("body", "block", V3(0.35, 1.4, 0.35), V3(1.5, 2.9, 0), C(250, 250, 245))
    b.add("body", "block", V3(0.25, 4.5, 0.25), CF(-0.4, 3.4, -1.4) @ A(0, 0, rad(-35)), C(210, 215, 225), "Metal")
    b.add("body", "block", V3(0.5, 0.3, 0.5), CF(0.9, 5.0, -1.4) @ A(0, 0, rad(-35)), C(30, 30, 30))
    for i, x in enumerate((-0.4, 0.3)):  # steam
        b.add("body", "ball", V3(0.5, 0.7, 0.5), V3(x, 4.7 + i * 0.4, 0.2), C(255, 255, 255), None, {"Name": "Steam", "Transparency": 0.4})
    b.pivot("head", "Head", V3(0, 3.6, 0))
    b.add("head", "cyl", V3(0.5, 2.7, 2.7), V3(0, 3.7, 0), C(210, 30, 40), "Fabric")
    b.add("head", "block", V3(0.3, 0.3, 1.4), CF(-0.6, 3.6, -1.8) @ A(rad(-20), 0, 0), C(210, 30, 40), "Fabric")
    b.add("head", "block", V3(0.3, 0.3, 1.2), CF(-0.2, 3.5, -1.8) @ A(rad(-35), 0, 0), C(210, 30, 40), "Fabric")
    b.eyes("head", V3(0, 3.0, 1.3), 0.45, 0.5)
    b.add("head", "block", V3(0.6, 0.15, 0.15), CF(-0.45, 3.4, 1.45) @ A(0, 0, rad(-15)), C(20, 20, 20), None, {"Name": "Brow"})
    b.add("head", "block", V3(0.6, 0.15, 0.15), CF(0.45, 3.4, 1.45) @ A(0, 0, rad(15)), C(20, 20, 20), None, {"Name": "Brow"})
    b.arm(-1, V3(-1.35, 3, 0), 1.2, 0.28, C(30, 30, 35), 30)
    b.arm(1, V3(1.35, 3, 0), 1.2, 0.28, C(30, 30, 35), 30)
    b.legs([(-0.5, 0), (0.5, 0)], 1.5, 0.3, C(30, 30, 35), C(30, 30, 35))


@look
def FlipFlopShark(b):
    blue = C(105, 140, 175)
    b.add("body", "block", V3(2, 2.4, 4.2), V3(0, 3.4, 0), blue)
    b.add("body", "block", V3(1.9, 1, 3.8), V3(0, 2.6, 0.1), C(245, 245, 250))
    b.add("body", "wedge", V3(0.3, 1.6, 1.6), CF(0, 5.3, -0.4), blue)
    b.add("body", "block", V3(0.3, 2, 1.2), CF(0, 3.9, -2.5) @ A(rad(40), 0, 0), blue)
    b.add("body", "block", V3(0.3, 2, 1.2), CF(0, 2.9, -2.5) @ A(rad(-40), 0, 0), blue)
    for x in (-1, 1):  # gills
        for i in range(3):
            b.add("body", "block", V3(0.06, 0.7, 0.08), V3(x * 1.01, 3.6, 1.5 - i * 0.3), C(70, 100, 135), None, {"Name": "Gill"})
    b.pivot("head", "Head", V3(0, 3.4, 1.8))
    b.add("head", "block", V3(1.8, 1.8, 1.4), V3(0, 3.5, 2.6), blue)
    b.eyes("head", V3(0, 4.0, 3.25), 0.55, 0.5)
    for i in range(-3, 4):
        b.add("head", "wedge", V3(0.2, 0.3, 0.2), CF(i * 0.22, 2.95, 3.3) @ A(rad(180), 0, 0), C(255, 255, 255), None, {"Name": "Tooth"})
    b.arm(-1, V3(-1.05, 3.6, 0.8), 1.0, 0.3, blue, 60)
    b.arm(1, V3(1.05, 3.6, 0.8), 1.0, 0.3, blue, 60)
    for x, z in ((-0.6, 0.4), (0.6, 0.4), (0, -0.8)):
        b.add("body", "cyl", V3(2.0, 0.35, 0.35), V3(x, 1.2, z), C(245, 210, 180))
        b.add("body", "block", V3(0.9, 0.12, 1.5), V3(x, 0.06, z + 0.3), C(40, 120, 255), None, {"Name": "FlipFlop"})
        b.add("body", "block", V3(0.7, 0.2, 0.15), V3(x, 0.25, z + 0.5), C(255, 255, 255), None, {"Name": "Strap"})


@look
def WasherCat(b):
    b.add("body", "block", V3(3, 3, 2.6), V3(0, 1.6, 0), C(240, 242, 245))
    b.add("body", "cylz", V3(0.2, 2.1, 2.1), V3(0, 1.5, 1.3), C(160, 165, 175), "Metal")
    b.add("body", "cylz", V3(0.22, 1.6, 1.6), V3(0, 1.5, 1.45), C(120, 190, 255), "Glass", {"Transparency": 0.2})  # a voxel proud of the rim
    b.add("body", "ball", V3(1.1, 0.5, 0.4), V3(0.2, 1.2, 1.1), C(255, 255, 255), None, {"Name": "Suds"})
    b.add("body", "block", V3(3, 0.5, 0.3), V3(0, 2.9, 1.2), C(80, 85, 95))
    b.add("body", "cylz", V3(0.2, 0.35, 0.35), V3(0.9, 2.9, 1.38), C(255, 80, 80))
    b.add("body", "cylz", V3(0.2, 0.35, 0.35), V3(0.4, 2.9, 1.38), C(80, 220, 120))
    b.add("body", "cyl", V3(2.2, 0.35, 0.35), CF(1.4, 2.4, -1.3) @ A(rad(30), 0, rad(-20)), C(245, 150, 60), None, {"Name": "Tail"})
    b.pivot("head", "Head", V3(0, 3.3, 0))
    orange = C(245, 150, 60)
    b.add("head", "block", V3(2.2, 1.8, 1.8), V3(0, 4.1, 0.1), orange)
    b.add("head", "wedge", V3(0.3, 0.8, 0.6), CF(-0.7, 5.3, 0.1) @ A(0, rad(90), 0), orange)
    b.add("head", "wedge", V3(0.3, 0.8, 0.6), CF(0.7, 5.3, 0.1) @ A(0, rad(90), 0), orange)
    b.add("head", "wedge", V3(0.15, 0.5, 0.35), CF(-0.7, 5.25, 0.17) @ A(0, rad(90), 0), C(255, 170, 190), None, {"Name": "InnerEar"})
    b.add("head", "wedge", V3(0.15, 0.5, 0.35), CF(0.7, 5.25, 0.17) @ A(0, rad(90), 0), C(255, 170, 190), None, {"Name": "InnerEar"})
    b.eyes("head", V3(0, 4.35, 1.0), 0.5, 0.55, C(70, 160, 70))
    b.add("head", "ball", V3(0.32, 0.22, 0.15), V3(0, 3.9, 1.05), C(255, 130, 160), None, {"Name": "Nose"})
    for x in (-1, 1):
        for dy in (-0.08, 0.08):
            b.add("head", "block", V3(0.9, 0.05, 0.05), CF(x * 0.9, 3.85 + dy, 1.0) @ A(0, 0, rad(dy * 60 * x)), C(30, 30, 30), None, {"Name": "Whisker"})
    b.arm(-1, V3(-1.0, 3.3, 0.9), 0.6, 0.35, orange, 90)
    b.arm(1, V3(1.0, 3.3, 0.9), 0.6, 0.35, orange, 90)


@look
def PlaneCroc(b):
    green = C(70, 140, 60)
    b.add("body", "block", V3(1.8, 1.6, 5.2), V3(0, 3.0, 0), green)
    b.add("body", "block", V3(1.7, 0.6, 4.8), V3(0, 2.3, 0.1), C(200, 220, 140))
    for i in range(6):  # back ridges
        b.add("body", "wedge", V3(0.5, 0.35, 0.5), CF(0, 3.95, -2.0 + i * 0.75), C(50, 110, 45), None, {"Name": "Ridge"})
    b.add("body", "block", V3(0.25, 1.8, 1.2), V3(0, 4.3, -2.3), C(180, 185, 195), "Metal")
    b.add("body", "block", V3(2.6, 0.2, 0.9), V3(0, 3.4, -2.4), C(180, 185, 195), "Metal")
    for x in (-0.6, 0.6):
        b.add("body", "cyl", V3(1.2, 0.2, 0.2), V3(x, 1.2, 0.8), C(60, 60, 60))
        b.add("body", "cylx", V3(0.3, 0.7, 0.7), V3(x, 0.35, 0.8), C(25, 25, 25))
    b.add("body", "cylx", V3(0.3, 0.7, 0.7), V3(0, 0.35, -1.6), C(25, 25, 25))
    b.add("body", "cyl", V3(2.2, 0.2, 0.2), V3(0, 1.4, -1.6), C(60, 60, 60))
    b.pivot("head", "Head", V3(0, 3.0, 2.4))
    b.add("head", "block", V3(1.4, 0.9, 2.2), V3(0, 2.8, 3.5), green)
    b.add("head", "ball", V3(0.25, 0.18, 0.18), V3(-0.35, 3.25, 4.55), C(30, 60, 30), None, {"Name": "Nostril"})
    b.add("head", "ball", V3(0.25, 0.18, 0.18), V3(0.35, 3.25, 4.55), C(30, 60, 30), None, {"Name": "Nostril"})
    for i in range(-2, 3):
        b.add("head", "wedge", V3(0.2, 0.3, 0.2), CF(i * 0.28, 2.25, 4.4) @ A(rad(180), 0, 0), C(255, 255, 255), None, {"Name": "Tooth"})
    b.eyes("head", V3(0, 3.6, 2.6), 0.45, 0.5, C(200, 160, 40))
    for side in (-1, 1):
        g = "armL" if side < 0 else "armR"
        b.pivot(g, "WingL" if side < 0 else "WingR", V3(side * 0.9, 3.0, 0.2))
        b.add(g, "block", V3(4.2, 0.25, 1.6), V3(side * 3.0, 3.0, 0.2), C(180, 185, 195), "Metal")
        b.add(g, "cylz", V3(1.2, 0.55, 0.55), V3(side * 2.2, 2.7, 0.5), C(60, 60, 70), "Metal")
        b.add(g, "block", V3(0.3, 0.27, 1.62), V3(side * 5.0, 3.0, 0.2), C(230, 40, 40))


@look
def MelonGorilla(b):
    fur = C(60, 60, 70)
    b.add("body", "block", V3(2.8, 2.6, 2), V3(0, 2.9, 0), fur)
    b.add("body", "block", V3(2, 1.8, 0.3), V3(0, 2.9, 1.05), C(120, 115, 125))
    b.add("body", "block", V3(0.8, 1.6, 0.9), V3(-0.7, 0.8, 0), fur)
    b.add("body", "block", V3(0.8, 1.6, 0.9), V3(0.7, 0.8, 0), fur)
    b.pivot("head", "Head", V3(0, 4.2, 0))
    b.add("head", "ball", 2.8, V3(0, 5.3, 0), C(60, 150, 60))
    for i in range(6):
        a = i / 6 * math.pi * 2
        b.add("head", "block", V3(0.18, 2.6, 0.18), CF(V3(math.cos(a) * 1.28, 5.3, math.sin(a) * 1.28)), C(35, 100, 40), None, {"Name": "Stripe"})
    b.add("head", "ball", V3(1.5, 0.8, 0.4), V3(0, 4.7, 1.2), C(230, 50, 60), None, {"Name": "Mouth"})
    for x in (-0.4, 0, 0.4):
        b.add("head", "ball", V3(0.12, 0.22, 0.08), V3(x, 4.75, 1.42), C(20, 20, 20), None, {"Name": "Seed"})
    b.eyes("head", V3(0, 5.6, 1.2), 0.5, 0.55)
    b.arm(-1, V3(-1.6, 3.8, 0), 3.2, 0.6, fur, 15)
    b.arm(1, V3(1.6, 3.8, 0), 3.2, 0.6, fur, 15)


@look
def PhoneOctopus(b):
    pink = C(205, 95, 175)
    for i in range(6):
        a = i / 6 * math.pi * 2 + 0.5
        b.add("body", "cyl", V3(2.4, 0.5, 0.5), CF(math.cos(a) * 1.0, 1.0, math.sin(a) * 1.0) @ A(0, -a, 0) @ A(0, 0, rad(-55)), pink)
        for j in range(3):  # suckers
            b.add("body", "ball", V3(0.2, 0.2, 0.2), CF(math.cos(a) * (1.3 + j * 0.35), 0.75 - j * 0.25, math.sin(a) * (1.3 + j * 0.35)), C(250, 190, 230), None, {"Name": "Sucker"})
    b.pivot("head", "Head", V3(0, 2.2, 0))
    b.add("head", "ball", V3(3.2, 3.4, 3.2), V3(0, 3.6, 0), pink)
    for o in (V3(0.9, 4.6, 0.9), V3(-1.1, 4.0, 0.9), V3(0.2, 5.0, -0.8)):
        b.add("head", "ball", 0.45, o, C(240, 150, 215), None, {"Name": "Spot"})
    b.eyes("head", V3(0, 3.5, 1.4), 0.55, 0.75)
    b.add("head", "ball", V3(0.5, 0.25, 0.15), V3(0, 2.75, 1.5), C(80, 20, 60), None, {"Name": "Mouth"})
    b.arm(-1, V3(-1.4, 2.6, 0.3), 1.6, 0.45, pink, 35)
    g, hand = b.arm(1, V3(1.4, 2.6, 0.3), 1.4, 0.45, pink, 140)
    b.add(g, "block", V3(0.5, 2.2, 0.5), CF(hand + V3(0.2, 0.5, 0.3)) @ A(0, 0, rad(-20)), C(25, 25, 30))
    b.add(g, "block", V3(0.8, 0.5, 0.7), hand + V3(-0.1, 1.5, 0.3), C(25, 25, 30))
    b.add(g, "block", V3(0.8, 0.5, 0.7), hand + V3(0.5, -0.5, 0.3), C(25, 25, 30))


@look
def PastaGiraffe(b):
    y, spot = C(250, 200, 80), C(170, 100, 40)
    b.add("body", "block", V3(2, 1.8, 3.4), V3(0, 3.6, 0), y)
    for o in (V3(1.01, 3.8, 0.6), V3(-1.01, 3.5, -0.6), V3(1.01, 3.3, -1.0), V3(-1.01, 3.9, 0.9), V3(0, 4.51, 0)):
        b.add("body", "ball", V3(0.6, 0.55, 0.6), o, spot, None, {"Name": "Spot"})
    for x, z in ((-0.7, 1.3), (0.7, 1.3), (-0.7, -1.3), (0.7, -1.3)):
        b.add("body", "cyl", V3(2.8, 0.4, 0.4), V3(x, 1.4, z), y)
        b.add("body", "block", V3(0.5, 0.3, 0.5), V3(x, 0.15, z), C(80, 50, 30))
    b.add("body", "cyl", V3(1.2, 0.15, 0.15), CF(0, 3.9, -1.9) @ A(rad(-35), 0, 0), y, None, {"Name": "Tail"})
    b.pivot("head", "Head", V3(0, 4.4, 1.4))
    b.add("head", "block", V3(0.7, 3.6, 0.7), CF(0, 6.0, 1.9) @ A(rad(15), 0, 0), y)
    b.add("head", "block", V3(1.2, 1.1, 1.8), V3(0, 7.8, 2.6), y)
    b.add("head", "cyl", V3(0.6, 0.2, 0.2), V3(-0.35, 8.6, 2.2), spot)
    b.add("head", "cyl", V3(0.6, 0.2, 0.2), V3(0.35, 8.6, 2.2), spot)
    b.eyes("head", V3(0, 8.1, 3.4), 0.35, 0.45)
    for o in (V3(0, 8.5, 2.6), V3(0.4, 8.7, 2.4), V3(-0.4, 8.6, 2.8), V3(0, 9.0, 2.6)):
        b.add("head", "ball", 0.8, o, C(255, 220, 120), "Sand", {"Name": "Pasta"})
    b.add("head", "ball", 0.55, V3(0.1, 9.35, 2.6), C(130, 50, 30), None, {"Name": "Meatball"})


@look
def ToasterRhino(b):
    chrome = C(205, 205, 215)
    b.add("body", "block", V3(3, 2.4, 4), V3(0, 2.5, 0), chrome, "Metal")
    for x in (-0.6, 0.6):
        b.add("body", "block", V3(0.5, 0.1, 2.6), V3(x, 3.72, -0.3), C(30, 30, 30))
        b.add("body", "block", V3(0.35, 1.4, 2.2), V3(x, 4.1, -0.3), C(215, 160, 90), None, {"Name": "Toast"})
    b.add("body", "block", V3(0.3, 0.3, 0.6), V3(1.6, 2.8, -1), C(30, 30, 30))
    b.add("body", "cylx", V3(0.3, 0.45, 0.45), V3(1.65, 2.2, 0.6), C(30, 30, 30), None, {"Name": "Dial"})
    for x, z in ((-1, 1.3), (1, 1.3), (-1, -1.3), (1, -1.3)):
        b.add("body", "block", V3(0.8, 1.3, 0.8), V3(x, 0.65, z), C(130, 130, 140))
    b.pivot("head", "Head", V3(0, 2.8, 2))
    grey = C(130, 130, 140)
    b.add("head", "block", V3(1.8, 1.7, 1.6), V3(0, 2.9, 2.7), grey)
    b.add("head", "wedge", V3(0.5, 1.3, 0.8), CF(0, 3.9, 3.2), C(240, 235, 220), None, {"Name": "Horn"})
    b.add("head", "block", V3(0.3, 0.5, 0.2), V3(-0.7, 3.95, 2.3), grey)
    b.add("head", "block", V3(0.3, 0.5, 0.2), V3(0.7, 3.95, 2.3), grey)
    b.eyes("head", V3(0, 3.3, 3.5), 0.55, 0.45)


@look
def CactusElephant(b):
    b.add("body", "cyl", V3(1.2, 3, 3), V3(0, 0.6, 0), C(200, 100, 60))
    b.add("body", "cyl", V3(0.25, 3.2, 3.2), V3(0, 1.25, 0), C(220, 120, 75), None, {"Name": "PotRim"})
    green = C(80, 160, 70)
    b.add("body", "cyl", V3(3.4, 2.4, 2.4), V3(0, 2.8, 0), green)
    for i in range(16):
        a = i / 16 * math.pi * 2
        b.add("body", "block", V3(0.08, 0.35, 0.08), V3(math.cos(a) * 1.25, 2.0 + (i % 4) * 0.55, math.sin(a) * 1.25), C(255, 255, 230), None, {"Name": "Spine"})
    for side in (-1, 1):
        g = "armL" if side < 0 else "armR"
        b.pivot(g, "WingL" if side < 0 else "WingR", V3(side * 1.2, 2.8, 0))
        b.add(g, "cylx", V3(0.8, 0.7, 0.7), V3(side * 1.6, 2.8, 0), green)
        b.add(g, "cyl", V3(1.4, 0.7, 0.7), V3(side * 2.0, 3.4, 0), green)
    b.pivot("head", "Head", V3(0, 4.4, 0))
    grey = C(150, 155, 170)
    b.add("head", "ball", 2.4, V3(0, 5.3, 0), grey)
    b.add("head", "ball", V3(0.25, 1.9, 1.7), CF(-1.3, 5.3, -0.1) @ A(0, rad(-20), 0), grey)
    b.add("head", "ball", V3(0.25, 1.9, 1.7), CF(1.3, 5.3, -0.1) @ A(0, rad(20), 0), grey)
    b.add("head", "ball", V3(0.15, 1.3, 1.1), CF(-1.42, 5.3, 0.0) @ A(0, rad(-20), 0), C(230, 170, 185), None, {"Name": "InnerEar"})
    b.add("head", "ball", V3(0.15, 1.3, 1.1), CF(1.42, 5.3, 0.0) @ A(0, rad(20), 0), C(230, 170, 185), None, {"Name": "InnerEar"})
    b.add("head", "cylz", V3(0.9, 0.55, 0.55), V3(0, 5.0, 1.4), grey)
    b.add("head", "cyl", V3(1.1, 0.45, 0.45), V3(0, 4.4, 1.8), grey)
    b.eyes("head", V3(0, 5.7, 1.0), 0.45, 0.45)
    for i in range(5):  # flower petals
        a = i / 5 * math.pi * 2
        b.add("head", "ball", V3(0.45, 0.2, 0.45), V3(0.5 + math.cos(a) * 0.3, 6.5, 0.1 + math.sin(a) * 0.3), C(255, 120, 180), None, {"Name": "Flower"})
    b.add("head", "ball", 0.3, V3(0.5, 6.55, 0.1), C(255, 230, 80), None, {"Name": "FlowerHeart"})


@look
def PizzaBomber(b):
    crust, cheese = C(220, 150, 70), C(255, 205, 70)
    b.add("body", "wedge", V3(0.5, 4.2, 1.6), CF(-0.8, 3.6, 0) @ A(0, rad(-90), 0) @ A(rad(180), 0, 0), cheese)
    b.add("body", "wedge", V3(0.5, 4.2, 1.6), CF(0.8, 3.6, 0) @ A(0, rad(90), 0) @ A(rad(180), 0, 0), cheese)
    b.add("body", "cylx", V3(3.4, 0.8, 0.8), V3(0, 5.8, -0.05), crust)
    for o in (V3(-0.6, 4.6, 0.3), V3(0.5, 4.2, 0.3), V3(0, 3.2, 0.3)):
        b.add("body", "cylz", V3(0.15, 0.6, 0.6), o, C(200, 40, 30), None, {"Name": "Pepperoni"})
    b.add("body", "ball", 1.2, V3(0, 0.9, -0.3), C(30, 30, 35), None, {"Name": "Bomb"})
    b.add("body", "block", V3(0.15, 0.5, 0.15), V3(0, 1.6, -0.3), C(240, 200, 80))
    b.add("body", "ball", 0.25, V3(0, 1.9, -0.3), C(255, 140, 40), "Neon", {"Name": "Spark"})
    b.pivot("head", "Head", V3(0, 4.6, 0.3))
    b.eyes("head", V3(0, 5.0, 0.35), 0.45, 0.5)
    b.add("head", "block", V3(0.5, 0.12, 0.12), CF(-0.45, 5.45, 0.45) @ A(0, 0, rad(-20)), C(20, 20, 20), None, {"Name": "Brow"})
    b.add("head", "block", V3(0.5, 0.12, 0.12), CF(0.45, 5.45, 0.45) @ A(0, 0, rad(20)), C(20, 20, 20), None, {"Name": "Brow"})
    for side in (-1, 1):
        g = "armL" if side < 0 else "armR"
        b.pivot(g, "WingL" if side < 0 else "WingR", V3(side * 1.4, 4.6, 0))
        b.add(g, "block", V3(2.4, 0.2, 1.2), V3(side * 2.5, 4.6, 0), C(150, 160, 175), "Metal")
        b.add(g, "cylz", V3(0.6, 0.35, 0.35), V3(side * 2.8, 4.6, 0.9), C(60, 60, 60))
        b.add(g, "block", V3(1.6, 0.1, 0.2), V3(side * 2.8, 4.6, 1.25), C(30, 30, 30), None, {"Name": "Propeller"})


@look
def BulbLion(b):
    orange = C(240, 170, 70)
    b.add("body", "block", V3(2, 1.8, 3.2), V3(0, 2.4, -0.4), orange)
    for x, z in ((-0.6, 0.8), (0.6, 0.8), (-0.6, -1.6), (0.6, -1.6)):
        b.add("body", "block", V3(0.6, 1.5, 0.6), V3(x, 0.75, z), orange)
        b.add("body", "ball", V3(0.75, 0.4, 0.8), V3(x, 0.2, z + 0.15), C(255, 230, 190), None, {"Name": "Paw"})
    b.add("body", "cyl", V3(1.8, 0.2, 0.2), CF(0, 3.0, -2.4) @ A(rad(-40), 0, 0), orange)
    b.add("body", "ball", 0.6, V3(0, 3.8, -2.9), C(140, 80, 30))
    b.pivot("head", "Head", V3(0, 3.4, 1.2))
    for i in range(14):
        a = i / 14 * math.pi * 2
        b.add("head", "ball", 1.1, V3(math.cos(a) * 1.35, 4.6 + math.sin(a) * 1.35, 1.15), C(150, 85, 35), None, {"Name": "Mane"})
    b.add("head", "ball", 2.4, V3(0, 4.6, 1.5), C(255, 245, 160), "Neon", {"Transparency": 0.15, "Name": "Bulb"})
    b.add("head", "cyl", V3(0.9, 1.1, 1.1), V3(0, 3.3, 1.5), C(170, 170, 180), "Metal")
    for i in range(3):  # screw threads
        b.add("head", "cyl", V3(0.12, 1.2, 1.2), V3(0, 3.05 + i * 0.25, 1.5), C(140, 140, 150), "Metal", {"Name": "Thread"})
    b.eyes("head", V3(0, 4.8, 2.6), 0.5, 0.5)
    b.smile("head", V3(0, 4.1, 2.7), 0.7)


@look
def RocketTurtle(b):
    b.add("body", "ball", V3(3.4, 2.8, 3.4), V3(0, 2.0, 0), C(60, 120, 60))
    b.add("body", "block", V3(3.2, 0.6, 3.2), V3(0, 1.0, 0), C(200, 190, 120))
    for i in range(6):
        a = i / 6 * math.pi * 2
        b.add("body", "block", V3(0.7, 0.2, 0.7), CF(math.cos(a) * 1.0, 3.3, math.sin(a) * 1.0) @ A(0, a, 0), C(40, 90, 45), None, {"Name": "Scute"})
    b.add("body", "block", V3(0.8, 0.22, 0.8), V3(0, 3.42, 0), C(40, 90, 45), None, {"Name": "Scute"})
    for x, z in ((-1.2, 1), (1.2, 1), (-1.2, -1), (1.2, -1)):
        b.add("body", "block", V3(0.8, 0.9, 0.8), V3(x, 0.45, z), C(130, 190, 110))
    b.add("body", "cyl", V3(3.2, 1.1, 1.1), CF(0, 4.0, -1.2) @ A(rad(-20), 0, 0), C(240, 240, 245))
    b.add("body", "cyl", V3(0.4, 1.15, 1.15), CF(0, 4.6, -1.0) @ A(rad(-20), 0, 0), C(220, 40, 40), None, {"Name": "Stripe"})
    b.add("body", "wedge", V3(0.2, 0.9, 0.9), CF(-0.6, 3.0, -1.7), C(220, 40, 40))
    b.add("body", "wedge", V3(0.2, 0.9, 0.9), CF(0.6, 3.0, -1.7), C(220, 40, 40))
    b.add("body", "ball", 1.0, CF(0, 5.6, -0.65), C(220, 40, 40))
    b.add("body", "cyl", V3(0.5, 0.8, 0.8), CF(0, 2.5, -1.75) @ A(rad(-20), 0, 0), C(60, 60, 60), "Metal", {"Name": "Nozzle"})
    b.pivot("head", "Head", V3(0, 2.0, 1.6))
    b.add("head", "ball", V3(1.5, 1.4, 1.6), V3(0, 2.3, 2.3), C(130, 190, 110))
    b.eyes("head", V3(0, 2.6, 2.8), 0.35, 0.4)
    b.add("head", "block", V3(1.2, 0.35, 0.12), V3(0, 2.62, 3.05), C(20, 20, 25), "Glass", {"Name": "Shades"})
    b.smile("head", V3(0, 2.1, 3.0), 0.5)


@look
def GalaxyCow(b):
    b.add("body", "block", V3(2.6, 2.2, 3.8), V3(0, 2.8, 0), C(250, 250, 250))
    for o in (V3(1.31, 3.0, 0.6), V3(-1.31, 2.6, -0.8), V3(0.5, 3.91, -1.0), V3(-1.31, 3.2, 1.1)):
        b.add("body", "ball", V3(0.6 if abs(o.x) < 1 else 0.2, 0.8, 0.9), o, C(25, 25, 30), None, {"Name": "Spot"})
    for x, z in ((-0.8, 1.3), (0.8, 1.3), (-0.8, -1.3), (0.8, -1.3)):
        b.add("body", "block", V3(0.6, 1.7, 0.6), V3(x, 0.85, z), C(250, 250, 250))
        b.add("body", "block", V3(0.62, 0.3, 0.62), V3(x, 0.15, z), C(40, 40, 40))
    b.add("body", "ball", V3(0.9, 0.5, 0.7), V3(0, 1.75, -0.4), C(255, 170, 190), None, {"Name": "Udder"})
    b.pivot("ring", "Ring", V3(0, 3.0, 0))  # the ring and its planets spin round the cow (Visuals.IdlePose ring)
    b.add("ring", "cyl", V3(0.12, 8, 8), CF(0, 3.0, 0) @ A(rad(15), 0, rad(10)), C(170, 110, 255), "Neon", {"Transparency": 0.35, "Name": "Ring"})
    for o in (V3(3.6, 5.2, 0), V3(-3.4, 4.6, 1.5), V3(1.0, 6.4, -2.4)):
        b.add("ring", "ball", 0.7, o, C(255, 200, 90), "Neon", {"Name": "Planet"})
    b.pivot("head", "Head", V3(0, 3.2, 1.9))
    b.add("head", "block", V3(1.8, 1.6, 1.5), V3(0, 3.6, 2.5), C(250, 250, 250))
    b.add("head", "block", V3(1.6, 0.7, 0.4), V3(0, 3.1, 3.3), C(255, 170, 190), None, {"Name": "Snout"})
    b.add("head", "ball", V3(0.2, 0.15, 0.1), V3(-0.35, 3.15, 3.52), C(120, 60, 70), None, {"Name": "Nostril"})
    b.add("head", "ball", V3(0.2, 0.15, 0.1), V3(0.35, 3.15, 3.52), C(120, 60, 70), None, {"Name": "Nostril"})
    b.add("head", "block", V3(0.25, 0.7, 0.25), CF(-0.7, 4.6, 2.3) @ A(0, 0, rad(25)), C(240, 230, 200), None, {"Name": "Horn"})
    b.add("head", "block", V3(0.25, 0.7, 0.25), CF(0.7, 4.6, 2.3) @ A(0, 0, rad(-25)), C(240, 230, 200), None, {"Name": "Horn"})
    b.eyes("head", V3(0, 3.95, 3.25), 0.45, 0.45)
    b.add("head", "ball", 2.8, V3(0, 3.7, 2.6), C(190, 230, 255), "Glass", {"Transparency": 0.7, "Name": "Helmet"})


@look
def LogKing(b):
    wood = C(150, 100, 60)
    b.add("body", "cyl", V3(5.2, 2.4, 2.4), V3(0, 3.4, 0), wood, "Wood")
    b.add("body", "cyl", V3(0.1, 2.1, 2.1), V3(0, 6.0, 0), C(215, 175, 120), "Wood")
    for r in (0.35, 0.7):  # growth rings on the top
        b.add("body", "cyl", V3(0.12, r * 2, r * 2), V3(0, 6.02, 0), C(180, 130, 80), None, {"Name": "Rings"})
    b.pivot("head", "Head", V3(0, 4.6, 0))
    b.eyes("head", V3(0, 5.0, 1.2), 0.5, 0.7)
    b.add("head", "ball", V3(1.0, 0.65, 0.3), V3(0, 4.0, 1.15), C(60, 25, 20), None, {"Name": "Mouth"})
    b.add("head", "block", V3(0.6, 0.15, 0.15), CF(-0.5, 5.55, 1.25) @ A(0, 0, rad(-15)), C(60, 35, 20), None, {"Name": "Brow"})
    b.add("head", "block", V3(0.6, 0.15, 0.15), CF(0.5, 5.55, 1.25) @ A(0, 0, rad(15)), C(60, 35, 20), None, {"Name": "Brow"})
    b.add("head", "cyl", V3(0.6, 1.9, 1.9), V3(0, 6.3, 0), C(255, 200, 40), "Foil")
    for i in range(5):
        a = i / 5 * math.pi * 2
        b.add("head", "block", V3(0.3, 0.6, 0.3), V3(math.cos(a) * 0.8, 6.85, math.sin(a) * 0.8), C(255, 200, 40), "Foil")
        b.add("head", "ball", 0.22, V3(math.cos(a) * 0.8, 7.2, math.sin(a) * 0.8), C(80, 200, 255), "Neon", {"Name": "Gem"})
    b.arm(-1, V3(-1.25, 4.2, 0), 1.6, 0.3, wood, 25)
    g, hand = b.arm(1, V3(1.25, 4.2, 0), 1.4, 0.3, wood, 60)
    b.add(g, "cyl", V3(3.2, 0.35, 0.35), CF(hand) @ A(0, 0, rad(-30)) @ CF(0, 1.3, 0), C(200, 160, 110), "Wood")
    b.add(g, "cyl", V3(1.4, 0.6, 0.6), CF(hand) @ A(0, 0, rad(-30)) @ CF(0, 2.6, 0), C(200, 160, 110), "Wood")
    b.legs([(-0.5, 0), (0.5, 0)], 1.0, 0.3, wood, C(30, 30, 30))


@look
def LasagnaEmperor(b):
    layers = (C(250, 215, 120), C(200, 50, 35), C(255, 240, 200))
    for i in range(7):
        b.add("body", "block", V3(3.2, 0.55, 2.6), V3(0, 1.6 + i * 0.55, 0), layers[i % 3])
    for i in range(4):  # sauce drips
        b.add("body", "ball", V3(0.3, 0.5, 0.3), V3(-1.1 + i * 0.75, 5.05 - (i % 2) * 0.3, 1.3), C(200, 50, 35), None, {"Name": "Drip"})
    b.add("body", "block", V3(4, 3.6, 0.2), CF(0, 3.0, -1.5) @ A(rad(-8), 0, 0), C(180, 20, 30), "Fabric")
    b.add("body", "block", V3(4.1, 0.35, 0.25), CF(0, 4.75, -1.25) @ A(rad(-8), 0, 0), C(255, 255, 255), "Fabric", {"Name": "Ermine"})
    b.pivot("head", "Head", V3(0, 4.0, 0))
    b.eyes("head", V3(0, 4.2, 1.35), 0.6, 0.6)
    b.add("head", "block", V3(0.9, 0.15, 0.15), V3(0, 4.85, 1.4), C(20, 20, 20), None, {"Name": "Brow"})
    b.smile("head", V3(0, 3.5, 1.35), 0.9)
    b.add("head", "cyl", V3(0.7, 2.4, 2.4), V3(0, 5.75, 0), C(255, 200, 40), "Foil")
    for i in range(6):
        a = i / 6 * math.pi * 2
        b.add("head", "block", V3(0.35, 0.8, 0.35), V3(math.cos(a) * 1.05, 6.4, math.sin(a) * 1.05), C(255, 200, 40), "Foil")
        b.add("head", "ball", 0.35, V3(math.cos(a) * 1.05, 6.9, math.sin(a) * 1.05), C(60, 140, 255), "Neon", {"Name": "Gem"})
    b.arm(-1, V3(-1.7, 3.8, 0), 1.4, 0.3, C(250, 215, 120), 25)
    g, hand = b.arm(1, V3(1.7, 3.8, 0), 1.2, 0.3, C(250, 215, 120), 40)
    b.add(g, "cyl", V3(3, 0.2, 0.2), hand + V3(0.2, 0.8, 0.3), C(255, 200, 40), "Foil")
    b.add(g, "ball", 0.6, hand + V3(0.2, 2.4, 0.3), C(255, 60, 120), "Neon", {"Name": "Gem"})
    b.legs([(-0.7, 0), (0.7, 0)], 1.4, 0.35, C(250, 215, 120), C(120, 20, 30))


for i, (name, build) in enumerate(looks.items()):
    b = Builder("Brainrot_" + name, ((i % 7) * 9.0, 80 + (i // 7) * 12.0, 0))
    build(b)
    b.done(name)
STATS = {}
for r in (o for o in col.objects if o.type == "EMPTY"):
    ms = [o for o in r.children if o.type == "MESH"]
    STATS[r.name[len("Brainrot_"):]] = (sum(2 * len(o.data.polygons) for o in ms), len(ms))
print("brainrots:", len(looks), "max tris:", max(t for t, _ in STATS.values()), "over 10k:",
      [n for n, (t, _) in STATS.items() if t > 10000], "lost:", LOST)
# Budget and detail are checked, not just printed: every model at most 10k triangles, and only these known regions
# may vanish on the voxel grid (each was looked at: too small to read at this size, nothing a player would miss).
ALLOWED_LOST = {
    "FlipFlopShark:Head-Tooth_ffffff_flat",  # a sliver under the shark sticker grin, which has its own zig-zag teeth
    "LogKing:Body-Rings_c6813d",             # growth rings on the log's top, hidden under the crown
}
over = {n: t for n, (t, _) in STATS.items() if t > 10000}
assert not over, "over the 10k triangle budget: %s" % over
assert set(LOST) <= ALLOWED_LOST, "regions lost on the voxel grid: %s" % sorted(set(LOST) - ALLOWED_LOST)
