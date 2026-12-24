#!/usr/bin/env python3
"""Create StandardMaterial3D resources for Godot 4.4 pipeline."""
import bpy
import sys
import os

def main():
    args = sys.argv
    args = args[args.index("--") + 1:] if "--" in args else []
    
    output_dir = None
    
    i = 0
    while i < len(args):
        if args[i] == "--output" and i+1 < len(args):
            output_dir = args[i+1]; i += 2
        else: i += 1
    
    if not output_dir:
        print("Usage: blender --background --python create_materials.py -- --output <dir>");
        return
    
    os.makedirs(output_dir, exist_ok=True)
    
    # Create a simple StandardMaterial3D equivalent
    # In Godot, this maps to StandardMaterial3D with proper shader settings
    
    # Create a test material
    mat = bpy.data.materials.new(name="BoxerSkin")
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    
    # Set up Principled BSDF
    principled = nodes.get("Principled BSDF")
    if principled:
        # Set base color to skin tone (original, no copyrighted textures)
        principled.inputs['Base Color'].default_value = (0.72, 0.52, 0.38, 1.0)  # skin color
        principled.inputs['Roughness'].default_value = 0.35
        principled.inputs['Metallic'].default_value = 0.0
    
    # Save as .mat resource (Godot format)
    mat_path = os.path.join(output_dir, "BoxerSkin.tres")
    
    # Write Godot-compatible resource
    with open(mat_path, 'w') as f:
        f.write("""[gd_resource type="StandardMaterial3D" load_steps=3 format=2 class="StandardMaterial3D" edit_state="" language="GDScript" generations=3]
[resource]
ambient_color = Vector3(0.0, 0.0, 0.0)
bisotropic_anisotropy = 0.0
clear_coat_roughness = 0.0
clear_coat_weight = 0.0
depth_fade_enabled = false
diffuse_modulation = Vector3(1.0, 1.0, 1.0)
emissive_color = Vector3(0.0, 0.0, 0.0)
emissive_modulation = Vector3(1.0, 1.0, 1.0)
extinction_color = Vector3(0.0, 0.0, 0.0)
gold_tint = 1.0
is_front_facing = true
refraction_cubemap = null
refraction_enabled = false
refraction_weight = 0.0
shadow_mask = 0.0
sheen_color = Vector3(0.0, 0.0, 0.0)
sheen_tint = 0.5
skiing = 0.0
skew = Vector2(0.0, 0.0)
specular = Vector3(0.5, 0.5, 0.5)
specular_tint = 1.0
subsurface_color = Vector3(0.0, 0.0, 0.0)
subsurface_radius = Vector3(0.0, 0.0, 0.0)
subsurface_scale = 1.0
subsurface_method = 0
tangent_space_specular_level = 1.0
thin_walled = false
transmission = 0.0
transmission_weight = 0.0
water_tight = false
[/resource]
[subresource ref_embed=1]""")
    
    print(f"Created material resource: {mat_path}")

if __name__ == "__main__":
    main()
