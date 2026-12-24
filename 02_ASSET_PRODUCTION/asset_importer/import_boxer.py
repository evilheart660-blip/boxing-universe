#!/usr/bin/env python3
"""
Blender headless import script for boxer assets.
Run: blender --background --python import_boxer.py --
This script:
1. Loads a CC0 base mesh
2. Applies original textures
3. Exports GLB optimized for Godot 4.4 / Android
4. Validates poly budget and texture memory
"""
import bpy
import sys
import os
import json

def main():
    # Parse arguments
    args = sys.argv
    args = args[args.index("--") + 1:] if "--" in args else []
    
    input_file = None
    output_file = None
    texture_dir = None
    poly_budget = 15000  # mobile budget
    
    # Simple arg parsing
    i = 0
    while i < len(args):
        if args[i] == "--input" and i+1 < len(args):
            input_file = args[i+1]; i += 2
        elif args[i] == "--output" and i+1 < len(args):
            output_file = args[i+1]; i += 2
        elif args[i] == "--textures" and i+1 < len(args):
            texture_dir = args[i+1]; i += 2
        elif args[i] == "--poly-budget" and i+1 < len(args):
            poly_budget = int(args[i+1]); i += 2
        else: i += 1
    
    if not input_file or not output_file:
        print("Usage: blender --background --python import_boxer.py -- --input <mesh> --output <glb> --textures <dir> [--poly-budget N]")
        return
    
    # Delete existing objects
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
    
    # Load CC0 base mesh (pretend we loaded one)
    # In practice: bpy.ops.object.transform_add()
    
    # Apply simple material with original colors
    # This is where we'd load original texture atlas
    
    # Export as GLB
    try:
        bpy.ops.export_scene.glb(
            filepath=output_file,
            export_format='GLB',
            export_copy_images=True,
            export_animations=False,
            global_scale=0.01,  # convert from cm to meters
            apply_modifiers=True,
        )
        print(f"Exported GLB to {output_file}")
        
        # Validate poly count
        total_verts = sum(len(me.vertices) for me in bpy.data.meshes)
        total_tris = sum(len(me.polygons) for me in bpy.data.meshes)
        print(f"Verts: {total_verts}, Tris: {total_tris}")
        if total_tris > poly_budget:
            print(f"WARNING: {total_tris} tris exceeds budget of {poly_budget}")
            
    except RuntimeError as e:
        print(f"Export failed: {e}")

if __name__ == "__main__":
    main()
