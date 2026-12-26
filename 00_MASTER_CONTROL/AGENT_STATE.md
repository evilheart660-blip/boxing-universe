# AGENT_STATE — read this FIRST every work cycle

> Durability rule: chat context gets compacted and loses detail. This file is the
> source of truth. Update it at the end of EVERY work cycle, in the same commit as
> the code change. Never trust a remembered test count — re-run or read the last log.

## Current focus
Phase 02 (Asset Production) + Phase 04 (Character) + Phase 03 (Arena) visual quality.
Target: believable AAA-looking boxing game, not a prototype.

## Verified baseline (update with real numbers only)
- Tests: **54 pass / 0 fail** — last verified run 51962433541
  - Command: `~/bin/box -f ~/bux-audit.sh 25` then grep `TEST SUMMARY`
- Proof renders: 7 PNG at 1280x720 — `~/bin/box -f ~/bux-shots.sh 30 "shots/*.png"`
  - Script must copy PNGs to `${BOX_ROOT}/shots/` (workflow uploads from work/ only)
- Assets present:
  - `02_ASSET_PRODUCTION/assets/boxer_mh.glb` — 36,972 tris, 53 bones, 12 authored clips
  - `02_ASSET_PRODUCTION/assets/crowd.glb` — 912 tris, seated spectator
- Renderer: Godot 4.4.1, Mobile features, 1280x720
- Latest commit: 5be17ed — camera rope collision guard; 05b2f2f graphify graph
- Phase 16 baseline (run 51989435010): draw_calls=314 vs budget 120, prims=151805,
  nodes=160, video_mem=50.6MB. Next 16 step: cut draw calls in arena_builder (shared materials).

## Done (2026-12-26 cycle)
- **scrub_clip blend bug fixed**: play(name, 0.05) then seek() left blend weight=0;
  stop() then play(name, 0.0) forces hard-cut pose. Probe proved hand_l dz=0→0.19.
- **V5 jump + kick**: real JUMP/KICK states with air_y + gravity (26 m/s², jump vel 7.4 m/s).
  Kick: startup/active/recovery, reach 1.55m, damage 11, chip 1.5 through high guard.
  Both drain stamina. Hit detection: guard blocks kick at 0.25x chip, air target misses >0.95m.
  AI uses kick 35% when dist <= 1.6m. HUD has JUMP + KICK buttons. Tests: 9 new assertions.
- Phase 04: clip-driven animation (no procedural bone aim). GLB clips retargeted at runtime
  onto live Skeleton3D. track paths rebuilt from GLB root path to skel path.
- Phase 03: sagging rope tubes, MultiMesh crowd from crowd.glb.
- Phase 01: Jolt physics, mobile renderer, 60 tick.

## Next actions, in order
0. **Phase 16: cut arena draw calls (314 vs budget 120) via shared material cache.**
1. PBR material pass in `boxer_visual.gd` (skin roughness/SSS-ish, glove leather,
   boot metal-free leather, shorts matte) — verify screenshot.
2. ~~Camera rope clip guard~~ done 5be17ed (min lift vs push, ROPE_H + 0.2).
3. Facial detail: blink + brow via extra head-child meshes and bone motion.
4. Crowd per-instance variation (different rotations/heights, not one pose).
5. Lighting: HDRI-less but physically-plausible 3-point + rim, exposure, glow tuning.

## Hard rules (do not relearn these the hard way)
- Never run Godot, Blender, builds or tests on the phone. Sandbox only:
  `~/bin/box -f <script.sh> <min> <artifact_glob>`.
- Sandbox clone flakes often: use `codeload.github.com` tarball with retries, never
  `git clone` inside the sandbox script.
- Artifact upload takes ONE glob. Use `*.glb` or `shots/*.png`, never two paths.
- Workflow uploads from `$GITHUB_WORKSPACE/work` (= `$BOX_ROOT`), not from `/tmp`.
- Ubuntu `blender` package needs `PYTHONPATH=/usr/lib/python3/dist-packages` for numpy.
- Godot 4.4.1 headless has no `get_node_list()` on AnimationNodeStateMachine and no
  `is_state_invalid()`.
- Skeleton bone posing: `set_bone_pose_rotation` is LOCAL; convert global aim with
  parent global rest inverse. Recompute per frame, reset all poses first.
- Push to `origin master` (repo default branch is master, not main).

## Log discipline (keeps context small)
- Never `cat` whole logs into chat. Always `grep -aE "TEST FAIL|TEST SUMMARY|SHOT "` or
  `tail -c 400`.
- Keep tool output under ~2KB so compaction stops eating working state.
