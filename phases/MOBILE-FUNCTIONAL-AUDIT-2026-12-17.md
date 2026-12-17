# CUTAWAN Mobile functional audit — 2026-12-17

## Scope and baseline

- Repository: m5ham3ds/CUTAWAN; active product is the native Flutter Android app in mobile/flutter_app/.
- The authoritative branch is main. At audit start, main pointed to e1833f3a1d12b5567f94cecc1eb186dc74869147; no other branch was present.
- Root Electron/React desktop files were not inspected for product changes and are outside this mobile audit scope.
- This audit separates confirmed CI facts, code-level implementation limits and physical-device items that cannot be accepted from CI.

## Verified automation on the audit baseline

- Android #739 (run 48904941366): success on e1833f3. Format, strict flutter analyze, 379/379 Flutter tests, ARM64 debug APK build, Android Keystore instrumentation, preview/export pixel parity, all eight crop matrix cases, WorkManager discovery/media/pipeline tests, abrupt process-death recovery and explicit Force Stop/manual relaunch recovery passed.
- The Force Stop integration recovered one validated export after manual relaunch; the replay did not create a duplicate export.
- APK packaging check passed: ARM64-only and ten unique native libraries with no duplicate basenames. Debug APK artifact 16586338757 was 63,913,797 bytes. It is a debug CI artifact, not a production release.
- Root CI #841 (run 48904941327): success; repository checks, offline FFmpeg/caption/render pipeline, Xvfb UI smoke and packaged Apple Silicon inference/export checks passed.
- Branch Policy #491 (run 48904941318): success; main was the only branch.
- Release #833 was skipped as designed. No owner-provided release keystore and approved production certificate were available; no production-signed artifact was built or uploaded.

## Confirmed code defect found and corrected in this audit

The Android release verifier's signer parser used a raw regular expression with a double-escaped whitespace token (\\\\s). That pattern looked for a literal backslash rather than matching whitespace, so the normal apksigner line `certificate SHA-256 digest: ...` was not recognized. The existing unit tests tested fingerprint normalization and set comparisons but never parsed apksigner output, allowing the defect through.

Correction:

- The regex now matches whitespace with the correct `\\s*` token.
- Added parser tests for a normal apksigner SHA-256 line, multiple signer lines and output that contains no digest.
- Added an Android CI smoke step that runs the parser against the actual ARM64 APK built in the workflow, rather than relying solely on mocked output.
- The Android CI result for this correction must be checked before treating the fix as verified.

## Product capabilities that remain incomplete (not green-lit by CI)

These are explicit implementation/acceptance limits found in the phase records and current source contracts. They are not claimed as fixed by the verifier correction.

1. Speech transcription: local multilingual Whisper and chunked PCM processing are implemented, but VAD-backed silence rejection is not accepted. No human-reviewed Arabic/English WER, word coverage or word-time P95 measurements exist. The WorkManager pipeline integration uses a pre-seeded transcript and therefore does not test fresh speech accuracy.
2. Candidate discovery: scoring uses available speech density, audio RMS and sampled visual frame-change signals. It is not semantic scene understanding. No human-reviewed gold set has established completeness, precision, duplicate ratio or boundary correctness on real clips.
3. Reframing: frontal-face sampling and crop planning are implemented; active-speaker recognition is not. Real footage with movement, scene cuts and multiple speakers has not been accepted on a physical ARM64 handset.
4. Captions: ten animation modes are available in Flutter preview, but the native Media3 export path has only the documented Static and Karaoke Fill behavior. Preview effects such as Word Pop, Bounce, Fade, Slide, Typewriter, Glow Pulse, Highlight Sweep and Staggered Words are not established as matching exported effects. Arabic RTL and mixed-script caption appearance needs human review in exported MP4s.
5. Video processing: deterministic emulator tests cover a known fixture, audio extraction/framing, preview/export pixel comparisons and one WorkManager project. Real long, variable-frame-rate, rotated, silent/no-audio, corrupt/truncated and difficult-media cases still need field fixtures and actual ARM64 full-decode/playback verification.
6. Background jobs: emulator process-death and Force Stop/manual-relaunch tests passed, but notification permission/visibility, cancellation behavior, OEM power management, sustained background operation, battery, memory and thermal behavior are not physically accepted.
7. AI Model Center: text/chat adapters and separate transcription consent paths exist. Catalog categories for image/video do not mean image/video execution adapters are implemented. Real provider account entitlement, quota, billing, network interruption and Arabic language quality remain unverified.
8. Release/update continuity: the current CI artifact is debug-signed. The optional baseline APK checker is not wired into the signed-release workflow, and no `adb install -r` baseline-to-candidate test with persisted app data has been implemented or run. Do not treat the debug artifact as a safe in-place update.

## Test coverage and gaps

- Flutter unit/widget suite: 379 passing on the audit baseline. This demonstrates tested contracts, not every user-visible path or real-media quality.
- Android emulator suite: secure-storage round-trip, deterministic Media3/preview parity, WorkManager discovery, native media bridge, caption/export and recovery. It does not include a new real Whisper transcription session from a physical media file.
- Desktop/root CI: passes its own offline and Xvfb tests; this is not Android phone acceptance.
- The release-signing path did not run. No physical device diagnostics, logcat, real media corpus or failed-operation recording was attached to this audit.

## Disposition

- Confirmed verifier parsing defect: corrected in source and regression coverage added; pending CI proof for the correction.
- Core Flutter and emulator regression gates on the previous baseline: passed.
- Product-wide end-to-end acceptance: **NOT ACCEPTED** until the incomplete real-media, speech, caption, background/OEM and physical-device cases above are tested and any reproduced defects fixed.
- Production release/update safety: **BLOCKED** pending the actual installed/distributed baseline APK, matching persistent owner-controlled signing identity and update-over-install/data-retention evidence.

## Evidence

- Android #739: https://github.com/m5ham3ds/CUTAWAN/actions/runs/48904941366
- Root CI #841: https://github.com/m5ham3ds/CUTAWAN/actions/runs/48904941327
- Branch Policy #491: https://github.com/m5ham3ds/CUTAWAN/actions/runs/48904941318
- Audit baseline commit: https://github.com/m5ham3ds/CUTAWAN/commit/e1833f3a1d12b5567f94cecc1eb186dc74869147
