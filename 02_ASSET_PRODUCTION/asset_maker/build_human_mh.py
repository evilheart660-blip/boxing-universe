"""
Realistic boxer generator — Blender headless + MPFB2 (MakeHuman, CC0).

Builds a genuine anatomically-modelled human with real skin textures, the
game_engine (Unreal-style) skeleton, baked PBR (normal + roughness), and a
boxing animation clip library.

Run:
  blender -b --factory-startup --python build_human_mh.py -- \
      --mpfb /tmp/mpfb.zip --skins /tmp/assets --out /tmp/boxer_mh.glb \
      --name boxer --build muscular --skin-tone 3
"""
import bpy, sys, os, glob, importlib, math

# ------------------------------------------------------------------ args
def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    d = {"mpfb": "/tmp/mpfb.zip", "skins": "/tmp/assets", "out": "/tmp/boxer_mh.glb",
         "name": "boxer", "build": "muscular", "skin": "", "tex": "1024",
         "gender": "1.0", "muscle": "0.85", "weight": "0.55", "height": "0.55",
         "african": "0.0", "asian": "0.0", "caucasian": "1.0"}
    i = 0
    while i < len(argv):
        k = argv[i].lstrip("-").replace("-", "_")
        if k in d and i + 1 < len(argv):
            d[k] = argv[i + 1]; i += 2
        else:
            i += 1
    return d

A = parse_args()
MAX_TEX = int(A["tex"])
OUT = A["out"]
print("ARGS", A)

# ------------------------------------------------------------------ empty scene
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete()
for m in list(bpy.data.materials):
    bpy.data.materials.remove(m)

# ------------------------------------------------------------------ install MPFB2
try:
    bpy.ops.extensions.package_install_files(filepath=A["mpfb"], enable_on_install=True,
                                             repo="user_default")
except Exception as e:
    print("install note:", repr(e))

base = next((m for m in list(sys.modules) if m.endswith(".mpfb") or m == "mpfb"), None)
if not base:
    raise SystemExit("MPFB_NOT_LOADED")
print("MPFB_MODULE", base)

HumanService = importlib.import_module(base + ".services.humanservice").HumanService
TargetService = importlib.import_module(base + ".services.targetservice").TargetService

# ------------------------------------------------------------------ create human
# Only keys MPFB2 actually accepts (verified from its property-key error dump).
ALLOWED = {"age", "cupsize", "caucasian", "proportions", "material_source", "muscle",
           "gender", "height", "firmness", "asian", "african", "weight",
           "is_human_project"}
macro = TargetService.get_default_macro_info_dict()
macro = {k: v for k, v in macro.items() if k in ALLOWED}
races = {"african": float(A["african"]), "asian": float(A["asian"]),
         "caucasian": float(A["caucasian"])}
tot = sum(races.values()) or 1.0
macro["race"] = {k: v / tot for k, v in races.items()}
macro["gender"] = float(A["gender"])
macro["age"] = 0.5
macro["muscle"] = float(A["muscle"])
macro["weight"] = float(A["weight"])
macro["height"] = float(A["height"])
macro["proportions"] = 0.5
macro["firmness"] = 0.62
print("MACRO", {k: v for k, v in macro.items() if k != "race"})

human = HumanService.create_human(macro_detail_dict=macro, feet_on_ground=True)
print("HUMAN", human.name, "verts", len(human.data.vertices))

# ------------------------------------------------------------------ rig
HumanService.add_builtin_rig(human, "game_engine")
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
bones = [b.name for b in arm.data.bones]
print("BONES", len(bones), bones)

# ------------------------------------------------------------------ bake macro shape keys
if human.data.shape_keys:
    mix = human.shape_key_add(name="_bake", from_mix=True)
    coords = [v.co.copy() for v in mix.data]
    bpy.context.view_layer.objects.active = human
    bpy.ops.object.shape_key_remove(all=True)
    for i, v in enumerate(human.data.vertices):
        v.co = coords[i]
    print("BAKED_SHAPEKEYS", len(coords))

# ------------------------------------------------------------------ real skin texture
skin = A["skin"]
if not skin:
    cands = sorted(glob.glob(os.path.join(A["skins"], "**", "*.mhmat"), recursive=True))
    male = [c for c in cands if "male" in os.path.basename(c).lower() and "female" not in c.lower()]
    pick = male or cands
    skin = pick[0] if pick else ""
    print("SKIN_CANDIDATES", len(cands), "male", len(male))
if skin and os.path.exists(skin):
    try:
        HumanService.set_character_skin(skin, human, skin_type="GAMEENGINE")
        print("SKIN", os.path.basename(skin))
    except Exception as e:
        print("SKIN_FAIL", repr(e))
else:
    print("SKIN_NONE")

# ------------------------------------------------------------------ PBR bake (normal + roughness)
def bake_pbr():
    body = human if human.type == 'MESH' else next(
        (o for o in bpy.data.objects if o.type == 'MESH' and o.data.materials), None)
    if body is None or not body.data.materials:
        print("PBR_SKIP no body material"); return
    scn = bpy.context.scene
    scn.render.engine = 'CYCLES'
    scn.cycles.samples = 8
    scn.cycles.device = 'CPU'
    mat = body.data.materials[0]
    if not mat.use_nodes:
        mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if bsdf is None:
        print("PBR_SKIP no bsdf"); return
    size = min(MAX_TEX, 1024)
    for pass_type, img_name in (("NORMAL", "baked_normal"), ("ROUGHNESS", "baked_rough")):
        img = bpy.data.images.new(img_name, size, size)
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        nt.nodes.active = tex
        bpy.ops.object.select_all(action='DESELECT')
        bpy.context.view_layer.objects.active = body
        body.select_set(True)
        try:
            bpy.ops.object.bake(type=pass_type, use_selected_to_active=False)
        except Exception as e:
            print("PBR_BAKE_FAIL", pass_type, repr(e)); continue
        img.colorspace_settings.name = 'Non-Color'
        if pass_type == "NORMAL":
            nrm = nt.nodes.new("ShaderNodeNormalMap")
            nt.links.new(tex.outputs["Color"], nrm.inputs["Color"])
            nt.links.new(nrm.outputs["Normal"], bsdf.inputs["Normal"])
        else:
            nt.links.new(tex.outputs["Color"], bsdf.inputs["Roughness"])
        print("PBR_BAKED", img_name)
    # glossy skin: lower base roughness a touch, keep energy plausible
    try:
        if "Roughness" in bsdf.inputs and not bsdf.inputs["Roughness"].is_linked:
            bsdf.inputs["Roughness"].default_value = 0.42
        if "Subsurface Weight" in bsdf.inputs:
            bsdf.inputs["Subsurface Weight"].default_value = 0.06
    except Exception:
        pass

bake_pbr()

# ------------------------------------------------------------------ animation library
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode='POSE')
pb = arm.pose.bones
for b in pb:
    b.rotation_mode = 'XYZ'

def find(*cands):
    for c in cands:
        if c in pb:
            return c
    return None

B = {
    "thighL": find("thigh_l", "upperleg_l"), "thighR": find("thigh_r", "upperleg_r"),
    "calfL": find("calf_l", "lowerleg_l"), "calfR": find("calf_r", "lowerleg_r"),
    "footL": find("foot_l"), "footR": find("foot_r"),
    "clavL": find("clavicle_l"), "clavR": find("clavicle_r"),
    "armL": find("upperarm_l"), "armR": find("upperarm_r"),
    "foreL": find("lowerarm_l"), "foreR": find("lowerarm_r"),
    "handL": find("hand_l"), "handR": find("hand_r"),
    "spine1": find("spine_01"), "spine2": find("spine_02", "spine_01"),
    "spine3": find("spine_03", "spine_02"), "neck": find("neck_01"), "head": find("head"),
    "pelvis": find("pelvis"),
}
print("BONEMAP", B)
missing = [k for k, v in B.items() if v is None]
if missing:
    print("BONES_MISSING", missing)

def clear_pose():
    for b in pb:
        b.rotation_euler = (0, 0, 0)
        b.location = (0, 0, 0)

def key(pose_dict, frame):
    for name, rot in pose_dict.items():
        if name in pb:
            pb[name].rotation_euler = rot

ACTION_COUNT = [0]

def author(name, frames, loc_lists=None):
    """frames: list of (frame, {bone_name: (rx,ry,rz)})"""
    clear_pose()
    act = bpy.data.actions.new(name)
    arm.animation_data_create()
    arm.animation_data.action = act
    for f, pose in frames:
        clear_pose()
        for bone_name, rot in pose.items():
            if bone_name in pb:
                pb[bone_name].rotation_euler = rot
        if loc_lists and f in loc_lists:
            for bone_name, loc in loc_lists[f].items():
                if bone_name in pb:
                    pb[bone_name].location = loc
        for b in pb:
            b.keyframe_insert("rotation_euler", frame=f)
            if loc_lists and f in loc_lists:
                b.keyframe_insert("location", frame=f)
    act.use_fake_user = True
    # stash into its own NLA track so glTF exports it as a named animation
    track = arm.animation_data.nla_tracks.new()
    track.name = name
    track.strips.new(name, 1, act)
    arm.animation_data.action = None
    ACTION_COUNT[0] += 1
    print("CLIP", name, "keys", len(frames))

G = B  # shorthand
# Guard stance: hands high, elbows tucked, chin down, slight crouch.
GUARD = {
    G["armL"]: (-0.35, 0.0, 1.05), G["foreL"]: (0.0, -1.75, 0.0),
    G["armR"]: (-0.35, 0.0, -1.05), G["foreR"]: (0.0, 1.75, 0.0),
    G["clavL"]: (0.0, 0.0, 0.18), G["clavR"]: (0.0, 0.0, -0.18),
    G["spine1"]: (0.10, 0.0, 0.0), G["spine2"]: (0.07, 0.0, 0.0),
    G["head"]: (-0.12, 0.0, 0.0),
    G["thighL"]: (-0.16, 0.0, 0.0), G["thighR"]: (-0.16, 0.0, 0.0),
    G["calfL"]: (0.30, 0.0, 0.0), G["calfR"]: (0.30, 0.0, 0.0),
}

def guard_variant(**over):
    p = {k: v for k, v in GUARD.items()}
    p.update(over)
    return p

# idle_guard: breathing bob + weight shift, 60f loop
author("idle_guard", [
    (1,  guard_variant()),
    (16, guard_variant(**{G["spine2"]: (0.04, 0.0, 0.03), G["head"]: (-0.10, 0.05, 0.0),
                          G["calfL"]: (0.33, 0.0, 0.0), G["calfR"]: (0.27, 0.0, 0.0)})),
    (31, guard_variant(**{G["spine2"]: (0.09, 0.0, 0.0), G["head"]: (-0.14, 0.0, 0.0)})),
    (46, guard_variant(**{G["spine2"]: (0.04, 0.0, -0.03), G["head"]: (-0.10, -0.05, 0.0),
                          G["calfL"]: (0.27, 0.0, 0.0), G["calfR"]: (0.33, 0.0, 0.0)})),
    (60, guard_variant()),
])

# jab (left): extend lead arm straight, rotate torso, recover
author("punch_jab", [
    (1,  guard_variant()),
    (4,  guard_variant(**{G["armL"]: (-0.30, 0.0, 1.15), G["foreL"]: (0.0, -2.05, 0.0)})),
    (8,  guard_variant(**{G["armL"]: (0.05, 0.0, 1.42), G["foreL"]: (0.0, -0.10, 0.0),
                          G["clavL"]: (0.0, 0.0, 0.34), G["spine2"]: (0.05, 0.0, -0.20),
                          G["head"]: (-0.14, 0.0, 0.0)})),
    (12, guard_variant(**{G["armL"]: (-0.10, 0.0, 1.30), G["foreL"]: (0.0, -0.85, 0.0)})),
    (20, guard_variant()),
])

# cross (right): hip + torso rotation, rear hand drives through
author("punch_cross", [
    (1,  guard_variant()),
    (5,  guard_variant(**{G["armR"]: (-0.30, 0.0, -1.15), G["foreR"]: (0.0, 2.05, 0.0),
                          G["spine2"]: (0.05, 0.0, 0.16)})),
    (10, guard_variant(**{G["armR"]: (0.10, 0.0, -1.48), G["foreR"]: (0.0, 0.15, 0.0),
                          G["clavR"]: (0.0, 0.0, -0.36), G["spine2"]: (0.06, 0.0, -0.42),
                          G["spine1"]: (0.10, 0.0, -0.16), G["head"]: (-0.10, 0.10, 0.0),
                          G["thighR"]: (-0.34, 0.0, 0.0), G["calfR"]: (0.44, 0.0, 0.0)})),
    (16, guard_variant(**{G["armR"]: (-0.12, 0.0, -1.28), G["foreR"]: (0.0, 0.95, 0.0)})),
    (26, guard_variant()),
])

# hook (left): horizontal arc, elbow bent ~90
author("punch_hook", [
    (1,  guard_variant()),
    (5,  guard_variant(**{G["armL"]: (-0.20, 0.0, 1.30), G["foreL"]: (0.0, -1.90, 0.0),
                          G["spine2"]: (0.05, 0.0, 0.22)})),
    (11, guard_variant(**{G["armL"]: (-0.55, 0.0, 1.55), G["foreL"]: (0.0, -1.55, 0.0),
                          G["clavL"]: (0.0, 0.0, 0.30), G["spine2"]: (0.06, 0.0, -0.48),
                          G["spine1"]: (0.10, 0.0, -0.18), G["head"]: (-0.10, 0.08, 0.0)})),
    (18, guard_variant(**{G["armL"]: (-0.40, 0.0, 1.25), G["foreL"]: (0.0, -1.80, 0.0)})),
    (28, guard_variant()),
])

# uppercut (right): drop then drive up
author("punch_uppercut", [
    (1,  guard_variant()),
    (6,  guard_variant(**{G["armR"]: (0.30, 0.0, -0.85), G["foreR"]: (0.0, 1.30, 0.0),
                          G["calfR"]: (0.44, 0.0, 0.0), G["spine2"]: (0.18, 0.0, 0.10)})),
    (12, guard_variant(**{G["armR"]: (0.55, 0.0, -0.42), G["foreR"]: (0.0, 2.10, 0.0),
                          G["clavR"]: (0.0, 0.0, -0.30), G["spine2"]: (-0.10, 0.0, -0.18),
                          G["head"]: (-0.20, 0.0, 0.0), G["calfR"]: (0.16, 0.0, 0.0)})),
    (20, guard_variant(**{G["armR"]: (0.20, 0.0, -0.80), G["foreR"]: (0.0, 1.60, 0.0)})),
    (30, guard_variant()),
])

# kick (front leg raise + snap)
author("kick_front", [
    (1,  guard_variant()),
    (7,  guard_variant(**{G["thighR"]: (1.25, 0.0, 0.0), G["calfR"]: (1.10, 0.0, 0.0),
                          G["spine1"]: (0.24, 0.0, 0.0), G["armL"]: (-0.55, 0.0, 0.85),
                          G["armR"]: (-0.55, 0.0, -0.85)})),
    (13, guard_variant(**{G["thighR"]: (1.62, 0.0, 0.0), G["calfR"]: (0.10, 0.0, 0.0),
                          G["footR"]: (0.35, 0.0, 0.0), G["spine1"]: (0.30, 0.0, 0.0),
                          G["armL"]: (-0.70, 0.0, 0.70), G["armR"]: (-0.70, 0.0, -0.70)})),
    (20, guard_variant(**{G["thighR"]: (1.05, 0.0, 0.0), G["calfR"]: (0.85, 0.0, 0.0)})),
    (30, guard_variant()),
])

# jump (crouch, extend, land)
author("jump_air", [
    (1,  guard_variant()),
    (5,  guard_variant(**{G["thighL"]: (-0.55, 0.0, 0.0), G["thighR"]: (-0.55, 0.0, 0.0),
                          G["calfL"]: (0.95, 0.0, 0.0), G["calfR"]: (0.95, 0.0, 0.0),
                          G["spine1"]: (0.28, 0.0, 0.0)})),
    (11, guard_variant(**{G["thighL"]: (0.15, 0.0, 0.0), G["thighR"]: (0.15, 0.0, 0.0),
                          G["calfL"]: (0.05, 0.0, 0.0), G["calfR"]: (0.05, 0.0, 0.0),
                          G["spine1"]: (-0.05, 0.0, 0.0),
                          G["armL"]: (-0.15, 0.0, 1.25), G["armR"]: (-0.15, 0.0, -1.25)})),
    (18, guard_variant(**{G["thighL"]: (-0.40, 0.0, 0.0), G["thighR"]: (-0.40, 0.0, 0.0),
                          G["calfL"]: (0.70, 0.0, 0.0), G["calfR"]: (0.70, 0.0, 0.0)})),
    (26, guard_variant()),
])

# dodge back/slip: lean torso away, small step
author("dodge_slip", [
    (1,  guard_variant()),
    (7,  guard_variant(**{G["spine1"]: (0.32, 0.14, 0.0), G["spine2"]: (0.20, 0.10, 0.0),
                          G["head"]: (-0.05, 0.20, 0.0),
                          G["thighL"]: (-0.30, 0.0, 0.0), G["calfL"]: (0.55, 0.0, 0.0)})),
    (14, guard_variant(**{G["spine1"]: (0.24, 0.10, 0.0), G["spine2"]: (0.14, 0.06, 0.0)})),
    (22, guard_variant()),
])

# hurt reaction: head snaps back, guard breaks
author("take_hit", [
    (1,  guard_variant()),
    (4,  guard_variant(**{G["spine2"]: (-0.18, 0.0, 0.12), G["head"]: (0.34, 0.10, 0.0),
                          G["armL"]: (-0.10, 0.0, 1.30), G["armR"]: (-0.10, 0.0, -1.30),
                          G["foreL"]: (0.0, -1.15, 0.0), G["foreR"]: (0.0, 1.15, 0.0)})),
    (10, guard_variant(**{G["spine2"]: (-0.06, 0.0, 0.05), G["head"]: (0.12, 0.0, 0.0)})),
    (20, guard_variant()),
])

# knockdown: collapse to canvas, then hold
author("knock_down", [
    (1,  guard_variant()),
    (8,  guard_variant(**{G["spine1"]: (0.45, 0.0, 0.10), G["head"]: (0.30, 0.0, 0.0),
                          G["thighL"]: (-0.60, 0.0, 0.0), G["thighR"]: (-0.60, 0.0, 0.0),
                          G["calfL"]: (1.10, 0.0, 0.0), G["calfR"]: (1.10, 0.0, 0.0)})),
    (18, guard_variant(**{G["pelvis"]: (1.45, 0.0, 0.0), G["spine1"]: (0.20, 0.0, 0.0),
                          G["thighL"]: (-0.85, 0.0, 0.0), G["thighR"]: (-0.70, 0.0, 0.0),
                          G["calfL"]: (1.30, 0.0, 0.0), G["calfR"]: (1.10, 0.0, 0.0),
                          G["armL"]: (-0.10, 0.0, 1.45), G["armR"]: (-0.10, 0.0, -1.45)})),
    (40, guard_variant(**{G["pelvis"]: (1.45, 0.0, 0.0), G["spine1"]: (0.20, 0.0, 0.0),
                          G["thighL"]: (-0.85, 0.0, 0.0), G["thighR"]: (-0.70, 0.0, 0.0),
                          G["calfL"]: (1.30, 0.0, 0.0), G["calfR"]: (1.10, 0.0, 0.0),
                          G["armL"]: (-0.10, 0.0, 1.45), G["armR"]: (-0.10, 0.0, -1.45)})),
])

# victory: arms overhead
author("victory", [
    (1,  guard_variant()),
    (10, guard_variant(**{G["armL"]: (0.10, 0.0, 2.55), G["armR"]: (0.10, 0.0, -2.55),
                          G["foreL"]: (0.0, -0.35, 0.0), G["foreR"]: (0.0, 0.35, 0.0),
                          G["spine2"]: (-0.10, 0.0, 0.0), G["head"]: (-0.25, 0.0, 0.0)})),
    (22, guard_variant(**{G["armL"]: (0.10, 0.0, 2.45), G["armR"]: (0.10, 0.0, -2.45),
                          G["foreL"]: (0.0, -0.50, 0.0), G["foreR"]: (0.0, 0.50, 0.0),
                          G["spine2"]: (-0.08, 0.0, 0.0), G["head"]: (-0.22, 0.0, 0.0)})),
    (34, guard_variant(**{G["armL"]: (0.10, 0.0, 2.55), G["armR"]: (0.10, 0.0, -2.55),
                          G["foreL"]: (0.0, -0.35, 0.0), G["foreR"]: (0.0, 0.35, 0.0),
                          G["spine2"]: (-0.10, 0.0, 0.0), G["head"]: (-0.25, 0.0, 0.0)})),
])

# footwork shuffle: lateral steps with guard held
author("footwork", [
    (1,  guard_variant()),
    (8,  guard_variant(**{G["thighL"]: (-0.05, 0.0, 0.10), G["calfL"]: (0.16, 0.0, 0.0),
                          G["thighR"]: (-0.28, 0.0, -0.10), G["calfR"]: (0.48, 0.0, 0.0),
                          G["spine2"]: (0.06, 0.0, 0.05)})),
    (16, guard_variant(**{G["thighL"]: (-0.26, 0.0, 0.10), G["calfL"]: (0.44, 0.0, 0.0),
                          G["thighR"]: (-0.06, 0.0, -0.10), G["calfR"]: (0.18, 0.0, 0.0),
                          G["spine2"]: (0.06, 0.0, -0.05)})),
    (24, guard_variant()),
])

bpy.context.scene.frame_start = 1
bpy.context.scene.frame_end = 60
bpy.ops.object.mode_set(mode='OBJECT')
print("CLIPS_TOTAL", ACTION_COUNT[0])

# ------------------------------------------------------------------ downscale textures
for img in list(bpy.data.images):
    w, h = img.size
    if w and h and max(w, h) > MAX_TEX:
        s = MAX_TEX / max(w, h)
        img.scale(int(w * s), int(h * s))

# ------------------------------------------------------------------ export
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format='GLB',
    export_animations=True,
    export_animation_mode='ACTIONS',
    export_yup=True,
    export_skins=True,
    export_morph=True,
    export_apply=False,
)
print("EXPORTED", OUT)

# ------------------------------------------------------------------ report
import struct, json
d = open(OUT, "rb").read()
clen = struct.unpack("<I", d[12:16])[0]
j = json.loads(d[20:20 + clen])
acc = j.get("accessors", [])
tris = 0
for m in j.get("meshes", []):
    for pr in m.get("primitives", []):
        if "indices" in pr:
            tris += acc[pr["indices"]]["count"] // 3
print("GLB_REPORT size=%d meshes=%d nodes=%d skins=%d materials=%d anims=%d tris=%d images=%d" % (
    len(d), len(j.get("meshes", [])), len(j.get("nodes", [])), len(j.get("skins", [])),
    len(j.get("materials", [])), len(j.get("animations", [])), tris, len(j.get("images", []))))
print("GLB_ANIM_NAMES", [a.get("name") for a in j.get("animations", [])])
if j.get("skins"):
    print("GLB_JOINTS", len(j["skins"][0].get("joints", [])))
