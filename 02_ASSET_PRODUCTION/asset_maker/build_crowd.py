"""
Builds a low-poly seated spectator for the crowd (Blender headless).
Voxel-remeshed, ~600 tris, no rig, no textures: the arena instances it with a
MultiMesh and tints it per-instance.

Run: blender -b --factory-startup --python build_crowd.py -- --out /tmp/crowd.glb
"""
import bpy, sys, os
from mathutils import Vector


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = "/tmp/crowd.glb"
    i = 0
    while i < len(argv):
        if argv[i] == "--out":
            out = argv[i + 1]; i += 2
        else:
            i += 1
    return out


OUT = parse_args()


def reset():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)


def ell(name, loc, radii, segs=14, rings=10):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=1.0, location=loc)
    o = bpy.context.active_object
    o.name = name
    o.scale = radii
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    return o


def capsule(name, a, b, r1, r2=None):
    r2 = r1 if r2 is None else r2
    a = Vector(a); b = Vector(b)
    parts = [ell(name + "_a", a, (r1, r1, r1), 12, 8), ell(name + "_b", b, (r2, r2, r2), 12, 8)]
    d = b - a
    if d.length > 1e-4:
        bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=1.0, depth=d.length, location=(a + b) * 0.5)
        c = bpy.context.active_object
        c.scale = ((r1 + r2) * 0.5, (r1 + r2) * 0.5, 1.0)
        c.rotation_mode = "QUATERNION"
        c.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        parts.append(c)
    bpy.ops.object.select_all(action="DESELECT")
    for p in parts:
        p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    o = bpy.context.active_object
    o.name = name
    return o


reset()

# Seated spectator, Z up, faces -Y, hips at seat height 0.45
parts = []
parts.append(ell("pelvis", (0, 0, 0.47), (0.16, 0.13, 0.10)))
parts.append(ell("chest", (0, -0.01, 0.72), (0.17, 0.11, 0.16)))
parts.append(capsule("neck", (0, 0, 0.86), (0, -0.01, 0.93), 0.05))
parts.append(ell("head", (0, -0.02, 1.02), (0.088, 0.098, 0.108)))
parts.append(ell("hair", (0, 0.005, 1.055), (0.092, 0.096, 0.075), 14, 10))
for s in (-1, 1):
    # thighs horizontal (seated), shins down
    parts.append(capsule("thigh_%d" % s, (0.09 * s, 0, 0.45), (0.10 * s, -0.34, 0.44), 0.085, 0.07))
    parts.append(capsule("shin_%d" % s, (0.10 * s, -0.34, 0.44), (0.10 * s, -0.36, 0.06), 0.068, 0.045))
    parts.append(ell("foot_%d" % s, (0.10 * s, -0.42, 0.035), (0.055, 0.11, 0.035), 12, 8))
    # upper arms down at the sides, forearms resting on the thighs
    parts.append(capsule("uarm_%d" % s, (0.17 * s, -0.01, 0.80), (0.20 * s, -0.02, 0.56), 0.058, 0.048))
    parts.append(capsule("farm_%d" % s, (0.20 * s, -0.02, 0.56), (0.17 * s, -0.30, 0.50), 0.048, 0.038))
    parts.append(ell("hand_%d" % s, (0.17 * s, -0.36, 0.48), (0.035, 0.05, 0.03), 10, 6))

bpy.ops.object.select_all(action="DESELECT")
for p in parts:
    p.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.object.join()
body = bpy.context.active_object
body.name = "Spectator"

# unify into a continuous low-poly body
mod = body.modifiers.new("Remesh", "REMESH")
mod.mode = "VOXEL"
mod.voxel_size = 0.035
bpy.ops.object.modifier_apply(modifier=mod.name)
mod = body.modifiers.new("Smooth", "SMOOTH")
mod.factor = 0.5
mod.iterations = 3
bpy.ops.object.modifier_apply(modifier=mod.name)
tris = sum(len(p.vertices) - 2 for p in body.data.polygons)
if tris > 900:
    mod = body.modifiers.new("Decimate", "DECIMATE")
    mod.ratio = 900.0 / tris
    bpy.ops.object.modifier_apply(modifier=mod.name)

m = bpy.data.materials.new("Spectator")
m.use_nodes = True
bsdf = m.node_tree.nodes.get("Principled BSDF")
bsdf.inputs["Base Color"].default_value = (0.5, 0.5, 0.55, 1.0)
bsdf.inputs["Roughness"].default_value = 0.8
body.data.materials.clear()
body.data.materials.append(m)

# seat + backrest included so the crowd looks like seated people on chairs
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, -0.16, 0.38))
seat = bpy.context.active_object
seat.scale = (0.46, 0.42, 0.06)
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
back = bpy.data.materials.new("Seat")
back.use_nodes = True
seat.data.materials.append(back)

tris = 0
for o in bpy.data.objects:
    if o.type == "MESH":
        tris += sum(len(p.vertices) - 2 for p in o.data.polygons)
print("CROWD_TRIS", tris)
print("CROWD_OBJECTS", len([o for o in bpy.data.objects if o.type == "MESH"]))

os.makedirs(os.path.dirname(OUT) or ".", exist_ok=True)
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_apply=True, export_yup=True, export_animations=False)
print("CROWD_EXPORTED", OUT, os.path.getsize(OUT))
