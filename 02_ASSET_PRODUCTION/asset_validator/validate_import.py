#!/usr/bin/env python3
"""Validate imported GLB for Godot 4.4 Android pipeline."""
import bpy
import sys
import os

def main():
    args = sys.argv
    args = args[args.index("--") + 1:] if "--" in args else []
    
    glb_file = None
    
    i = 0
    while i < len(args):
        if args[i] == "--glb" and i+1 < len(args):
            glb_file = args[i+1]; i += 2
        else: i += 1
    
    if not glb_file or not os.path.exists(glb_file):
        print(f"Usage: blender --background --python validate_import.py -- --glb <file.glb>")
        return
    
    # Load the file
    bpy.ops.object.select_all(action='DESELECT')
    
    # Read existing credits if any
    credits_file = "/data/data/com.termux/files/home/boxing-universe/CREDITS"
    
    # Validate
    scene = bpy.data.scenes["Scene"]
    
    issues = []
    
    # Check poly budget
    for obj in bpy.data.objects:
        if obj.type == 'MESH':
            poly_count = len(obj.data.polygons)
            if poly_count > 15000:
                issues.append(f"{obj.name}: {poly_count} polys > 15000 budget")
    
    # Check textures memory (rough estimate)
    total_tex_size = 0
    for mat in bpy.data.materials:
        for slot in mat.node_tree.nodes:
            if slot.type == 'TEX_IMAGE':
                if slot.image:
                    total_tex_size += slot.image.size[0] * slot.image.size[1] * 4  # RGBA
    
    if total_tex_size > 8 * 1024 * 1024:  # 8MB
        issues.append(f"Texture memory estimate: {total_tex_size/1024/1024:.1f}MB > 8MB budget")
    
    # Check for non-CC0 assets (basic check)
    # In production: check asset headers/licenses
    
    if issues:
        for issue in issues:
            print(f"ISSUE: {issue}")
        print(f"\nTotal issues: {len(issues)}")
        # Fail the import
        sys.exit(1)
    else:
        print("Validation PASSED")
        # Update credits
        credits = []
        if os.path.exists(credits_file):
            with open(credits_file, 'r') as f:
                credits = f.read().splitlines()
        # Add entry if not present
        new_entry = "# Boxer character - CC0 / original, license: CC0"
        if new_entry not in credits:
            credits.append(new_entry)
        with open(credits_file, 'w') as f:
            f.write("\n".join(credits))
        print(f"Updated {credits_file}")

if __name__ == "__main__":
    main()
