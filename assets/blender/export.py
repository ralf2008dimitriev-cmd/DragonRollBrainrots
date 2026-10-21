# Rebuild every Blender model and export them for Roblox:
#   assets/eggs.fbx, assets/props.fbx, assets/brainrots.fbx, assets/structures.fbx and src/ReplicatedStorage/ModelPalette.lua
# Run inside Blender:  exec(open("<repo>/assets/blender/export.py").read())
import os
import bpy
from mathutils import Vector

ROOT = "/Users/appletest/RobloxProjects/DragonRollBrainrots/"
for f in ("kit.py", "voxel.py", "eggs.py", "props.py", "obstacles.py", "decor.py", "chars.py", "structures.py"):
    exec(open(ROOT + "assets/blender/" + f).read())
for me in list(bpy.data.meshes):
    if me.users == 0:
        bpy.data.meshes.remove(me)

for cname, fbx in (("Eggs", "eggs.fbx"), ("Props", "props.fbx"), ("Brainrots", "brainrots.fbx"), ("Structures", "structures.fbx")):
    c = bpy.data.collections[cname]
    roots = [o for o in c.objects if o.type == "EMPTY"]
    for r in roots:  # bounding box of the model, in the root's own space, as Roblox axes
        lo, hi = Vector((1e9,) * 3), Vector((-1e9,) * 3)
        for ch in r.children:
            for v in ch.data.vertices:
                lo = Vector(map(min, lo, v.co)); hi = Vector(map(max, hi, v.co))
        SIZES[r.name] = (hi.x - lo.x, hi.z - lo.z, hi.y - lo.y)
    saved = {r.name: r.location.copy() for r in roots}
    for r in roots:
        r.location = (0, 0, 0)
    export_fbx(c, ROOT + "assets/" + fbx)
    for r in roots:
        r.location = saved[r.name]
write_palette(ROOT + "src/ReplicatedStorage/ModelPalette.lua")
bpy.ops.wm.save_as_mainfile(filepath=ROOT + "assets/blender/models.blend")
print({f: os.path.getsize(ROOT + "assets/" + f) for f in ("eggs.fbx", "props.fbx", "brainrots.fbx", "structures.fbx")}, "palette models:", len(PALETTE))
