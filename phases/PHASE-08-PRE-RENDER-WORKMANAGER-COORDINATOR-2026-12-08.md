# Phase 8 — Project-scoped pre-render WorkManager coordinator acceptance

**Date:** 2026-12-08  
**Repository:** `m5ham3ds/CUTAWAN`  
**Branch:** `main` only  
**Accepted build SHA:** `50fb9eacaf64edd14a78450f449285adb7d8122c`  
**Status:** Pre-render coordinator implementation and headless integration accepted by CI/emulator. Phase 8 remains IN PROGRESS.

## Implementation delivered

- Added a unique one-off WorkManager request per project: `cutawan-pipeline-<projectId>`.
- The serialized input is bounded and limited to project ID, source SHA-256, expected transcription-engine identity and a non-secret JSON execution profile. It does not store API keys, tokens or raw provider endpoints.
- The worker verifies the project/source identity, inspects the source, reuses an existing matching transcript checkpoint when present, runs candidate discovery, performs face/reframe analysis, validates the transcript/candidate/reframe artifacts and discovery receipt, and verifies the four stage fingerprints.
- On success it persists `ProjectJobStatus.prepared`, stage `pipeline_analysis_ready_for_resume` and progress `0.58`.
- Failure and cancellation are routed through the project job service; WorkManager state is queried by project identity.

## Direct Android headless integration

Added `integration_test/processing_pipeline_workmanager_test.dart` and wired it into `tooling/run_emulator_parity_test.sh`.

The test:
1. Starts the real WorkManager dispatcher in the Android app.
2. Copies an 8-second H.264/AAC audio-bearing fixture into app temporary storage and verifies its metadata.
3. Creates a project requesting one 5–6 second candidate.
4. Persists a deterministic word-timed transcript plus a matching `transcribing` checkpoint. This deliberately avoids downloading model weights or calling a paid provider; the test validates orchestration and checkpoint reuse, not fresh Whisper/Deepgram inference quality.
5. Calls the real `ProcessingPipelineWorkScheduler.scheduleAndWait` method.
6. Asserts WorkManager reaches `succeeded`, the project is durably `prepared` at `pipeline_analysis_ready_for_resume`, the transcript/candidates/reframe/receipt are present and valid, the candidate count is one, all four inspection/transcription/discovery/reframe fingerprints match, and the final handoff progress is published.
7. Cancels any remaining unique work and removes the temporary project/fixture in `finally`.

The actual emulator output was:

```text
WorkManager coordinates pre-render stages headlessly and persists verified handoff
00:04 +1: All tests passed!
WorkManager pre-render pipeline coordinator integration test completed.
```

## CI acceptance

| Gate | Result |
|---|---|
| Android [#48095877264](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877264) | **Success** |
| Format / strict Analyze | **Success** |
| Flutter tests | **358/358 passed** |
| ARM64 Debug APK build | **Success** |
| Preview/export parity | **8 scenarios / 24 of 24 timestamp comparisons passed** |
| WorkManager discovery headless integration | **Success** |
| WorkManager media-bridge integration | **Success** |
| New pre-render coordinator headless integration | **Success** |
| ARM64-only packaging | **Success**; exactly `arm64-v8a`, 10 unique libraries, no duplicate basenames |
| Root CI [#48095877133](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877133) | **Success** |
| Branch Policy [#48095877110](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877110) | **Success**; `main` only |
| Release [#48095877463](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877463) | Skipped; no signed production APK built |

### Artifacts

- ARM64 debug APK: [artifact 16184064136](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877264/artifacts/16184064136), **63,850,462 bytes**, ZIP SHA-256 `7bf28e32a4d74a67883de6aa34bfbc9993682421b3897e0c952e6b5d0d84a05c`.
- Flutter coverage: [artifact 16181939109](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877264/artifacts/16181939109), **31,297 bytes**.

## Explicit scope boundaries

This acceptance is for the pre-render analysis coordinator only. After the prepared handoff, Review still continues the existing caption/export pipeline in the foreground, while native Media3 rendering remains in its separate WorkManager foreground worker with durable completion. This is not yet one end-to-end process-independent task from source import to final MP4 delivery.

The integration test does not run a fresh Whisper/Deepgram inference request, measure speech accuracy, simulate app process death or Force Stop, validate OEM battery behavior, or test physical-device notifications/cancellation. The existing physical Phase 8 checklist remains **NOT RUN**.

## Next engineering work

1. Add an idempotent re-entry/retry integration: enqueue the same project again, prove matching checkpoints are reused, no duplicate candidate/export artifacts are produced and stale inputs invalidate only the affected stage.
2. Make the prepared-to-caption/export continuation recoverable after ordinary process death without losing or duplicating native render work.
3. Test explicit Android Force Stop separately from ordinary process death and relaunch.
4. Complete physical ARM64 media/full-decode, notification/cancellation, SAF, OEM, memory/thermal and production signing/update-over-install acceptance.

**Decision:** accept the coordinator code slice and its Android headless integration. Do not close Phase 8 or start Phase 9 from this automated result alone.
