"""
Procedural boxer builder for Blender (headless).
Builds a rigged, textured-ready humanoid boxer from primitives, voxel-remeshes
it into a continuous organic body, adds an armature with automatic weights and
exports a GLB for Godot 4.4.

Run:  blender -b --python build_boxer.py -- --out /tmp/boxer.glb --name boxer
"""
import bpy, bmesh, math, sys, os
from mathutils import Vector

# ---------------------------------------------------------------- args
def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = "/tmp/boxer.glb"
    name = "boxer"
    i = 0
    while i < len(argv):
        if argv[i] == "--out": out = argv[i + 1]; i += 2
        elif argv[i] == "--name": name = argv[i + 1]; i += 2
        else: i += 1
    return out, name

OUT, NAME = parse_args()

# ---------------------------------------------------------------- helpers
def reset_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for m in list(bpy.data.materials):
        bpy.data.materials.remove(m)

def ellipsoid(name, loc, radii, segs=24, rings=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings, radius=1.0, location=loc)
    o = bpy.context.active_object
    o.name = name
    o.scale = radii
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    return o

def capsule(name, a, b, r1, r2=None):
    """Two spheres + connecting cylinder along segment a..b."""
    r2 = r1 if r2 is None else r2
    a = Vector(a); b = Vector(b)
    parts = [ellipsoid(name + "_a", a, (r1, r1, r1)), ellipsoid(name + "_b", b, (r2, r2, r2))]
    mid = (a + b) * 0.5
    d = b - a
    length = d.length
    if length > 1e-4:
        bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=1.0, depth=length, location=mid)
        cyl = bpy.context.active_object
        cyl.scale = ((r1 + r2) * 0.5, (r1 + r2) * 0.5, 1.0)
        # rotate +Z onto the segment direction
        quat = Vector((0, 0, 1)).rotation_difference(d.normalized())
        cyl.rotation_mode = "QUATERNION"
        cyl.rotation_quaternion = quat
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        parts.append(cyl)
    bpy.ops.object.select_all(action="DESELECT")
    for p in parts: p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    o = bpy.context.active_object
    o.name = name
    return o

def remesh_voxel(o, voxel=0.045, smooth_iters=4, decimate_to=None):
    mod = o.modifiers.new("Remesh", "REMESH")
    mod.mode = "VOXEL"
    mod.voxel_size = voxel
    mod.adaptivity = 0.0
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier=mod.name)
    mod = o.modifiers.new("Smooth", "SMOOTH")
    mod.factor = 0.5
    mod.iterations = smooth_iters
    bpy.ops.object.modifier_apply(modifier=mod.name)
    if decimate_to:
        tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
        if tris > decimate_to:
            mod = o.modifiers.new("Decimate", "DECIMATE")
            mod.ratio = decimate_to / tris
            bpy.ops.object.modifier_apply(modifier=mod.name)
    return o

def mat(name, color, rough=0.5, metal=0.0):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    return m

def assign(o, m):
    o.data.materials.clear()
    o.data.materials.append(m)

def uv_smart(o):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.02)
    bpy.ops.object.mode_set(mode="OBJECT")

# ---------------------------------------------------------------- build body
reset_scene()

M_SKIN = mat("BoxerSkin", (0.30, 0.16, 0.10), rough=0.45)
M_SHORTS = mat("BoxerShorts", (0.05, 0.06, 0.22), rough=0.8)
M_GLOVE = mat("BoxerGlove", (0.55, 0.03, 0.03), rough=0.35)
M_BOOT = mat("BoxerBoot", (0.03, 0.03, 0.03), rough=0.6)
M_TAPE = mat("BoxerTape", (0.85, 0.85, 0.82), rough=0.7)

# Blender Z up, character faces -Y, height ~1.80m
skin_parts = []
# torso
skin_parts.append(ellipsoid("hips",  (0, 0, 0.98), (0.19, 0.13, 0.14)))
skin_parts.append(ellipsoid("waist", (0, 0, 1.12), (0.17, 0.12, 0.13)))
skin_parts.append(ellipsoid("chest", (0, 0, 1.32), (0.24, 0.15, 0.20)))
skin_parts.append(ellipsoid("pec_l", (-0.11, -0.10, 1.36), (0.12, 0.08, 0.09)))
skin_parts.append(ellipsoid("pec_r", ( 0.11, -0.10, 1.36), (0.12, 0.08, 0.09)))
skin_parts.append(ellipsoid("trap",  (0, 0.02, 1.49), (0.20, 0.10, 0.07)))
# neck + head
skin_parts.append(capsule("neck", (0, 0, 1.50), (0, 0, 1.60), 0.065, 0.06))
skin_parts.append(ellipsoid("skull", (0, -0.01, 1.70), (0.095, 0.115, 0.125)))
skin_parts.append(ellipsoid("jaw",   (0, -0.04, 1.63), (0.075, 0.085, 0.06)))
skin_parts.append(ellipsoid("nose",  (0, -0.125, 1.69), (0.018, 0.025, 0.03)))
for s in (-1, 1):
    skin_parts.append(ellipsoid("ear_%d" % s, (0.095 * s, 0.0, 1.69), (0.015, 0.03, 0.04)))
# arms (T-pose-ish, slight downward)
for s in (-1, 1):
    sh = (0.26 * s, 0, 1.45)
    el = (0.48 * s, 0, 1.42)
    wr = (0.66 * s, 0, 1.40)
    skin_parts.append(ellipsoid("delt_%d" % s, (0.22 * s, 0, 1.44), (0.095, 0.09, 0.10)))
    skin_parts.append(capsule("upperarm_%d" % s, sh, el, 0.072, 0.055))
    skin_parts.append(capsule("forearm_%d" % s, el, wr, 0.058, 0.040))
# legs
for s in (-1, 1):
    hip = (0.10 * s, 0, 0.92)
    knee = (0.11 * s, 0, 0.52)
    ank = (0.11 * s, 0, 0.09)
    skin_parts.append(capsule("thigh_%d" % s, hip, knee, 0.105, 0.07))
    skin_parts.append(capsule("calf_%d" % s, knee, ank, 0.075, 0.045))

bpy.ops.object.select_all(action="DESELECT")
for p in skin_parts: p.select_set(True)
bpy.context.view_layer.objects.active = skin_parts[0]
bpy.ops.object.join()
body = bpy.context.active_object
body.name = "Body"
remesh_voxel(body, voxel=0.028, smooth_iters=5, decimate_to=8500)
assign(body, M_SKIN)
uv_smart(body)

# ---------------------------------------------------------------- gear
gloves = []
for s in (-1, 1):
    g = ellipsoid("glove_%d" % s, (0.71 * s, -0.02, 1.40), (0.085, 0.095, 0.10))
    cuff = ellipsoid("cuff_%d" % s, (0.63 * s, 0, 1.40), (0.06, 0.06, 0.07))
    bpy.ops.object.select_all(action="DESELECT")
    g.select_set(True); cuff.select_set(True)
    bpy.context.view_layer.objects.active = g
    bpy.ops.object.join()
    g = bpy.context.active_object
    g.name = "Glove_%d" % s
    remesh_voxel(g, voxel=0.02, smooth_iters=3, decimate_to=1100)
    assign(g, M_GLOVE); uv_smart(g)
    gloves.append(g)

boots = []
for s in (-1, 1):
    b = ellipsoid("boot_%d" % s, (0.11 * s, -0.06, 0.05), (0.065, 0.14, 0.055))
    shin = ellipsoid("bootshin_%d" % s, (0.11 * s, 0, 0.16), (0.06, 0.06, 0.10))
    bpy.ops.object.select_all(action="DESELECT")
    b.select_set(True); shin.select_set(True)
    bpy.context.view_layer.objects.active = b
    bpy.ops.object.join()
    b = bpy.context.active_object
    b.name = "Boot_%d" % s
    remesh_voxel(b, voxel=0.018, smooth_iters=2, decimate_to=750)
    assign(b, M_BOOT); uv_smart(b)
    boots.append(b)

# shorts: torso bottom shell
shorts = ellipsoid("shorts_hip", (0, 0, 0.95), (0.205, 0.145, 0.16))
shorts2 = ellipsoid("shorts_l", (-0.10, 0, 0.82), (0.115, 0.125, 0.14))
shorts3 = ellipsoid("shorts_r", ( 0.10, 0, 0.82), (0.115, 0.125, 0.14))
bpy.ops.object.select_all(action="DESELECT")
for p in (shorts, shorts2, shorts3): p.select_set(True)
bpy.context.view_layer.objects.active = shorts
bpy.ops.object.join()
shorts = bpy.context.active_object
shorts.name = "Shorts"
remesh_voxel(shorts, voxel=0.022, smooth_iters=3, decimate_to=1200)
assign(shorts, M_SHORTS); uv_smart(shorts)

# hand wraps
tapes = []
for s in (-1, 1):
    t = ellipsoid("tape_%d" % s, (0.60 * s, 0, 1.40), (0.048, 0.048, 0.052), segs=10, rings=6)
    t.name = "Tape_%d" % s
    assign(t, M_TAPE); uv_smart(t)
    tapes.append(t)

# ---------------------------------------------------------------- face + hair
# Rigid face details bound 100% to the head bone (no heat weighting: tiny
# meshes make bone-heat fail). Eyes, brows, mouth, hair cap.
M_EYE_W = mat("BoxerEyeWhite", (0.92, 0.92, 0.90), rough=0.25)
M_EYE_D = mat("BoxerEyeDark", (0.03, 0.02, 0.02), rough=0.2)
M_LIP = mat("BoxerLip", (0.33, 0.14, 0.13), rough=0.5)
M_HAIR = mat("BoxerHair", (0.06, 0.04, 0.03), rough=0.75)

face_parts = []
for s in (-1, 1):
    w = ellipsoid("eye_w_%d" % s, (0.037 * s, -0.104, 1.712), (0.020, 0.011, 0.014), segs=16, rings=10)
    assign(w, M_EYE_W); face_parts.append(w)
    d = ellipsoid("eye_d_%d" % s, (0.037 * s, -0.113, 1.712), (0.010, 0.006, 0.010), segs=12, rings=8)
    assign(d, M_EYE_D); face_parts.append(d)
    b = ellipsoid("brow_%d" % s, (0.040 * s, -0.108, 1.739), (0.024, 0.007, 0.006), segs=12, rings=8)
    b.rotation_euler = (0.0, 0.16 * s, 0.0)
    bpy.context.view_layer.objects.active = b; b.select_set(True)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    assign(b, M_EYE_D); face_parts.append(b)

mouth = ellipsoid("mouth", (0.0, -0.112, 1.640), (0.028, 0.008, 0.007), segs=14, rings=8)
assign(mouth, M_LIP); face_parts.append(mouth)

bpy.ops.object.select_all(action="DESELECT")
for p in face_parts: p.select_set(True)
bpy.context.view_layer.objects.active = face_parts[0]
bpy.ops.object.join()
face_detail = bpy.context.active_object
face_detail.name = "FaceDetail"

# hair cap: sits on the skull, pulled back so the face stays clear
hair = ellipsoid("Hair", (0.0, 0.012, 1.737), (0.101, 0.112, 0.078), segs=28, rings=18)
assign(hair, M_HAIR)

# ---------------------------------------------------------------- armature
bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
arm = bpy.context.active_object
arm.name = "BoxerRig"
eb = arm.data.edit_bones
for b in list(eb): eb.remove(b)

def bone(name, head, tail, parent=None):
    b = eb.new(name)
    b.head = head; b.tail = tail
    if parent: b.parent = eb[parent]
    return b

bone("root",  (0, 0, 0.0), (0, 0, 0.2))
bone("hips",  (0, 0, 0.95), (0, 0, 1.10), "root")
bone("spine", (0, 0, 1.10), (0, 0, 1.32), "hips")
bone("chest", (0, 0, 1.32), (0, 0, 1.50), "spine")
bone("neck",  (0, 0, 1.50), (0, 0, 1.60), "chest")
bone("head",  (0, 0, 1.60), (0, 0, 1.82), "neck")
for s, sfx in ((-1, ".R"), (1, ".L")):
    bone("shoulder" + sfx, (0.06 * s, 0, 1.46), (0.26 * s, 0, 1.45), "chest")
    bone("upperarm" + sfx, (0.26 * s, 0, 1.45), (0.48 * s, 0, 1.42), "shoulder" + sfx)
    bone("forearm" + sfx,  (0.48 * s, 0, 1.42), (0.66 * s, 0, 1.40), "upperarm" + sfx)
    bone("hand" + sfx,     (0.66 * s, 0, 1.40), (0.80 * s, -0.02, 1.40), "forearm" + sfx)
    bone("thigh" + sfx,    (0.10 * s, 0, 0.92), (0.11 * s, 0, 0.52), "hips")
    bone("shin" + sfx,     (0.11 * s, 0, 0.52), (0.11 * s, 0, 0.09), "thigh" + sfx)
    bone("foot" + sfx,     (0.11 * s, 0, 0.09), (0.11 * s, -0.16, 0.03), "shin" + sfx)
bpy.ops.object.mode_set(mode="OBJECT")

# ---------------------------------------------------------------- skin
meshes = [body] + gloves + boots + [shorts] + tapes
for o in meshes:
    o.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active = arm
# automatic weights need only mesh + armature selected
bpy.ops.object.parent_set(type="ARMATURE_AUTO")

# Face detail + hair are rigid children of the head bone: bone-heat weighting
# fails on tiny disjoint meshes, so bind them with weight 1.0 to "head".
for o in (face_detail, hair):
    vg = o.vertex_groups.new(name="head")
    vg.add(range(len(o.data.vertices)), 1.0, "REPLACE")
    mod = o.modifiers.new("Armature", "ARMATURE")
    mod.object = arm
    o.parent = arm

# ---------------------------------------------------------------- stats + export
tris = 0
for o in bpy.data.objects:
    if o.type == "MESH":
        tris += sum(len(p.vertices) - 2 for p in o.data.polygons)
print("BOXER_TRIS", tris)
print("BOXER_BONES", len(arm.data.bones))

os.makedirs(os.path.dirname(OUT) or ".", exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    export_apply=True,
    export_yup=True,
    export_skins=True,
    export_animations=False,
)
print("BOXER_EXPORTED", OUT, os.path.getsize(OUT))
