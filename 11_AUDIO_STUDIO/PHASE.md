# 11_AUDIO_STUDIO — Audio Studio

**Responsibility.** Crowd, impacts, bell, music, spatial audio. Owns audio_director.gd.

## 1. Input Contract
- Bus layout, impact event list from 07, crowd mood per arena

## 2. Output Contract
- Audio bus tree, procedural/loaded SFX, crowd loop layers, music state machine

## 3. Dependencies
- 01, 07, 03

## 4. Quality Gate
- [ ] No clipping at peak (limiter on master); every combat event has a mapped sound; no missing-stream errors headless

## 5. Integration Contract
- Exposes on_punch(punch, blocked, landed), on_bell(round), set_crowd_intensity(x)

## 6. Revision System
- Audio never blocks gameplay; missing file degrades silently to a generated fallback

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
