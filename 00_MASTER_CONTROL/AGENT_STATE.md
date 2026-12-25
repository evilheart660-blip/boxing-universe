# AGENT_STATE — read this FIRST every work cycle

> Durability rule: chat context gets compacted and loses detail. This file is the
> source of truth. Update it at the end of EVERY work cycle, in the same commit as
> the code change. Never trust a remembered test count — re-run or read the last log.

## Current focus
Phase 02 (Asset Production) + Phase 04 (Character) + Phase 03 (Arena) visual quality.
Target: believable AAA-looking boxing game, not a prototype.

## Verified baseline (update with real numbers only)
- Tests: **45 pass / 0 fail** — last verified run 51766900948
  - Command: `~/bin/box -f ~/bux-test3.sh 15` then grep `TEST SUMMARY`
- Proof renders: 5 PNG at 1280x720 — `~/bin/box -f ~/bux-shots.sh 30 "shots/*.png"`
  - Script must copy PNGs to `${BOX_ROOT}/shots/` (workflow uploads from work/ only)
- Assets present:
  - `02_ASSET_PRODUCTION/assets/boxer.glb` — 14,956 tris, 20 bones, 9 materials
  - `02_ASSET_PRODUCTION/assets/crowd.glb` — 912 tris, seated spectator
- Renderer: Godot 4.4.1, Mobile features, 1280x720

## Done
- Phase 05 animation: one-shot->idle transitions use `SWITCH_MODE_AT_END`
  (IMMEDIATE fired in same advance() as travel and bounced back to idle).
- Phase 04: `boxer_visual.gd` renders the rigged GLB, aims bones in skeleton space;
  per-fighter colours from profile; face/hair weighted 1.0 to `head`.
- Phase 03: ropes are sagging `_tube()` meshes; crowd is a MultiMesh from `crowd.glb`.
- Assets built headlessly in Blender in the sandbox (`bux-build.sh`), downloaded via
  GH artifact, committed into the repo.

## Next actions, in order
1. PBR material pass in `boxer_visual.gd` (skin roughness/SSS-ish, glove leather,
   boot metal-free leather, shorts matte) — verify screenshot.
2. Camera system: gameplay / closeup / punch / arena / ropes modes with smooth blend,
   raycast so the camera never clips ropes.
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
