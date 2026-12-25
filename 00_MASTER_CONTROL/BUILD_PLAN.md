# BUILD PLAN — Boxing Universe (autonomous, phase-wise)

Owner: lead game dev agent. No user questions: pick, execute, verify, record.
State file: `00_MASTER_CONTROL/AGENT_STATE.md` (read first, update every cycle).

## Non-negotiables
- Real assets only: CC0/generated **MakeHuman (MPFB2)** humans, mocap (CMU BVH),
  real arena geometry. No primitive-built placeholder fighters.
- Every cycle ends with: tests run + proof renders captured + inspected + state updated.
- All heavy work in the GitHub sandbox (`~/bin/box`). Phone: reads, small edits, commits.

## Phase sequence (visual/AAA first, gameplay integrated per phase)

### V0 — Asset pipeline (MPFB2 + mocap)      [IN PROGRESS]
- Sandbox: Blender 4.2 LTS tarball (apt 4.0 cannot run MPFB2) + MPFB2 zip.
- Generate CC0 human: athletic boxer macros, real skin texture, `game_engine` rig.
- Export `02_ASSET_PRODUCTION/assets/boxer_mh.glb`.
- Gate: GLB loads in Godot, skeleton has >30 bones, skin material with texture,
  boxer_visual.gd drives it, tests still pass, closeup render shows a real human.

### V1 — Character variants
- 4 fighters from MPFB2 (body build, skin tone, hair) → distinct roster visuals.
- Gate: 4 GLBs, roster mapping, wide render shows 4 distinct fighters.

### V2 — Mocap animation (CMU BVH)
- Fetch BVH clips (idle guard, jab/punch, hook, kick, jog, knockdown).
- Retarget to MPFB2 rig at runtime (bone aim), AnimationTree blend space.
- Gate: idle→punch→idle blends smoothly; no snap; footwork moves with locomotion.

### V3 — Arena + lighting realism
- Modeled ring (posts, turnbuckles, multi-rope, canvas texture), tiered crowd,
  spot light rig with shadows, fog + glow, color grade.
- Gate: arena render reads as a real venue; no discard-looking flat shapes.

### V4 — Camera + HUD (sketch-driven)
- Camera modes: wide broadcast / closeup / punch / arena / ropes with smooth blend
  and rope collision raycast.
- HUD per user sketches: user avatar + HP (default 200; Hard/Brutal/Aggressive
  variants), enemy HP + avatar, pause → lobby & resume, bottom-left RUN + joystick,
  bottom-right fist (punch) / jump / kick buttons.
- Gate: screenshots show sketch-matching HUD; all buttons wired to real actions.

### V5 — Gameplay depth
- Jump + kick as real fighter states with hit detection, stamina, combos, AI.
- Gate: functional tests cover jump/kick/pause/HP variants; all pass.

### V6 — Audio + polish + release build
- Punch/thud/bell/crowd SFX, music, export presets (Android/desktop).
- Gate: exported build runs; final proof sheet.
