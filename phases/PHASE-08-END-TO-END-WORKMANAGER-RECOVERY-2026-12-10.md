# Phase 8 — End-to-end WorkManager execution and lifecycle recovery

**Date:** 2026-12-10  
**Repository:** `m5ham3ds/CUTAWAN`  
**Branch:** `main` only  
**Verified build SHA:** `45d6d2e8d4b8569950edf8a162d9d1b45b8ec8e5`  
**Decision:** The end-to-end WorkManager execution, idempotent completed-run reuse, ordinary process-death recovery and explicit Force Stop/manual-relaunch recovery are accepted by automated Android emulator integration. **Phase 8 remains IN PROGRESS** because no physical ARM64 handset or real-user-media field session has been recorded.

## What the current implementation does

The December 8 coordinator report described only the pre-render stages and a foreground Review handoff. That description is superseded by the current code on `main`.

- `ProcessingPipelineWorkScheduler.scheduleAndWait` registers one unique WorkManager request per project, validates the source fingerprint and bounded, non-secret execution input, and keeps an already-active request rather than creating a duplicate.
- `executeTask` runs source inspection, the transcription stage, candidate discovery, face/reframe analysis and checkpoint verification in the WorkManager task. It then invokes `ProcessingPipelineService` for caption generation and clip rendering.
- Native Media3 rendering is executed by the durable `NativeRenderWorker`. Its completion receipt is consumed only after Flutter has persisted and validated the export record.
- Review now schedules and observes the project WorkManager request; it is not responsible for keeping the caption/export pipeline alive in its foreground widget.
- Re-entering a succeeded unique project task verifies the source, transcript, four stage checkpoints, manifest, records, MP4 hashes/metadata/full-decode evidence and caption sidecars. On a valid replay it returns zero newly exported files and one reused result for this one-clip fixture, preserves the export record, and updates manifest run counters to `newlyRenderedCount=0` and `reusedCount=1`.

This fixes the stale-manifest replay mismatch without regenerating the MP4, rewriting the export record or duplicating the export.

## Lifecycle integration evidence

Android workflow [#729](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233) executed the actual Android emulator integration harness in `tooling/run_emulator_parity_test.sh`. The same deterministic fixture and persisted project are used across the interruption and recovery halves of each test.

### Ordinary app-process death

- The harness starts the real WorkManager/Media3 export and waits for the native worker's explicit lifecycle-ready marker after rendering has begun.
- It invokes Android `am crash` for the CUTAWAN package. This is intentionally distinct from Force Stop.
- The host test runner is restarted while the emulator app data and WorkManager records are retained.
- The resumed task must complete exactly one validated export. The replay then returns zero new exports and one skipped/reused export, with the same durable export record and correct manifest counters.
- The emulator log reports: `WorkManager and Media3 recovered the same export after abrupt process death; the replay produced no duplicate.`

Result: **PASS** — the integration test ended with `All tests passed!`.

### Explicit Android Force Stop and manual relaunch

- A separate invocation waits for the native Media3 worker's Force Stop-ready marker.
- The harness executes `adb shell am force-stop com.m5ham3ds.cutawan_mobile` and verifies that `pidof` no longer returns an app process.
- It explicitly launches the app again with Android's launcher/monkey command, confirms that the process has started, then re-runs the same durable project test.
- Recovery must produce one validated MP4, one export record, full-decode evidence, SRT/ASS sidecars, all four preserved checkpoints and a stable replay with `newlyRenderedCount=0` / `reusedCount=1`.
- The emulator log reports: `WorkManager and Media3 recovered one validated export after explicit Android Force Stop and manual relaunch.`

Result: **PASS** — the integration test ended with `All tests passed!`.

**Important Android behavior:** this test confirms recovery after the package is manually relaunched. It does not claim that Android executes WorkManager jobs while the package remains in the force-stopped state.

### Deterministic-fixture boundary

The integration uses the repository's short H.264/AAC fixture and a deterministic pre-seeded word-timed transcript/checkpoint. This avoids downloading Whisper weights or using paid cloud APIs. It validates the durable orchestration, native-render recovery, full-decode evidence, caption sidecars, checkpoint retention and no-duplicate replay. It does **not** measure fresh Whisper/Deepgram inference accuracy, Arabic/English speech quality or real-user-media behavior.

## Verified GitHub Actions on the same SHA

| Gate | Run | Result |
|---|---:|---|
| Mobile Android (Flutter) | [#729](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233) | **Success** — Format, Analyze, Flutter tests, ARM64 APK, Media3 parity and WorkManager lifecycle integrations |
| Root CI | [#823](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606229) | **Success** — checks, offline media pipeline, Xvfb UI smoke and Apple Silicon inference/export package |
| Branch policy | [#473](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606178) | **Success** — verified `main` is the only branch |
| Release | [#815](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606165) | Skipped as expected; no signed production release was requested |

Android #729 completed all 28 numbered workflow steps that were applicable; the production keystore/signing and signed-release steps were skipped by their explicit manual-release condition. The APK was verified as exactly `arm64-v8a`, with 10 unique native libraries and no duplicate native-library basenames.

### Build artifacts

- ARM64 debug APK: [artifact 16360803784](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233/artifacts/16360803784), 63,889,760 bytes.
- Flutter coverage: [artifact 16359474653](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233/artifacts/16359474653).
- These are CI artifacts; the APK is **not** a production-signed release. Production signing and update-over-install acceptance remain open.

## Earlier build failure and verified correction

Android #727 on `5676508b6d13e9085bb1c74179606b685df79e86` failed at `:app:compileDebugKotlin` because `NativeRenderWorker.kt` referenced an unresolved `BuildConfig`.

Commit [`ce4542352b33c2847a9237a86c92dd5bd797658e`](https://github.com/m5ham3ds/CUTAWAN/commit/ce4542352b33c2847a9237a86c92dd5bd797658e) replaced that dependency with the Android `ApplicationInfo.FLAG_DEBUGGABLE` check. Android #728 then passed, and Android #729 passed on the later lifecycle-test commit. The failure is therefore corrected on the current `main`; no failed job remains on the verified current SHA.

## Remaining Phase 8 acceptance

The physical checklist remains **NOT RUN ON PHYSICAL HARDWARE**. Emulator success must not be copied into physical-device result fields.

Still required on a human-confirmed physical ARM64 handset:

1. Real short/long, portrait/landscape, VFR, rotated, no-audio, silent-audio and corrupt/truncated source fixtures; successful MP4 playback and full decode through end-of-stream.
2. Fresh local Whisper or configured cloud transcription using real speech, including human-reviewed Arabic/English word timing and caption correctness.
3. Crop continuity, subject retention, source-time synchronization, RTL/mixed-script punctuation and subtitle placement in actual exported MP4 files.
4. Background completion, notification visibility and cancellation action, permission-denied behavior, cancellation latency, cleanup and OEM battery/background restrictions.
5. Physical per-clip re-render, peer-export preservation, replacement and retired-output cleanup.
6. Confirmed installed build identity and safe signing/update-over-install behavior. Do not uninstall an app containing local projects or credentials as a signing workaround.

The detailed physical cases and evidence fields remain in [the physical Phase 8 checklist](PHASE-08-PHYSICAL-MEDIA-AND-WORKMANAGER-ACCEPTANCE-2026-11-26.md).

## Next action

The next acceptance action is a physical-device field session using a safely installable build whose signing identity is compatible with the installed app. Until that evidence is recorded, Phase 8 remains open and Phase 9 must not be treated as unblocked. Keep all work on `main` only.
