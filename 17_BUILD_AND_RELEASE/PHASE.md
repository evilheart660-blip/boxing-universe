# 17_BUILD_AND_RELEASE — Build & Release

**Responsibility.** Android export, versioning, packaging, final build testing.

## 1. Input Contract
- Green build from 15/16, signing config, version number

## 2. Output Contract
- Signed APK/AAB, release notes, version tag, checksummed artifact

## 3. Dependencies
- 14, 15, 16

## 4. Quality Gate
- [ ] Export completes headless with no errors; APK installs and launches on device; version tag matches build

## 5. Integration Contract
- Produces the shippable artifact and its manifest

## 6. Revision System
- Never rebuild over a released tag; a new version number is mandatory for any change

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
