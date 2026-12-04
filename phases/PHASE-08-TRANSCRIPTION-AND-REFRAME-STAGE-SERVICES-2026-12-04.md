# Phase 8 — Transcription and reframe stage-service extraction

**Date:** 2026-12-04  
**Repository:** `m5ham3ds/CUTAWAN`  
**Branch policy:** `main` only  
**Implementation HEAD at report time:** `dcd1120a797a3573a772df664533bef62c0af759`  
**Status:** Two stage-service isolation slices implemented. Latest Android verification is running; do not mark these slices accepted until its strict analysis, tests and Android build gates finish.

## Why this work continued from the previous checkpoint

The previous accepted code baseline was `4475e6c216ad7d125fa26e12900eaaf9b8528763`, not the older `2254cf0` snapshot. It already included:
- a background discovery stage service and WorkManager scheduler/dispatcher;
- durable candidate artifact receipt and checkpoint persistence;
- cancellation/recovery handling; and
- an Android emulator integration test that runs discovery in a headless Flutter engine.

Android [#676](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47150260601) completed successfully on that baseline. The Flutter log reported **340 tests passing**, and the WorkManager discovery headless-engine integration passed. That work was not repeated.

## Changes delivered on the current main line

### 1. Transcription service extraction

Commit [`51281639`](https://github.com/m5ham3ds/CUTAWAN/commit/51281639ff481bff17098efcbebd449846296dd2) added `ProcessingTranscriptionStageService` and replaced the direct transcription implementation in `ReviewPage`.

The service:
- has no `BuildContext`, widget state or navigation dependency;
- resolves the current task-specific Whisper/Deepgram choice and checks Deepgram key/audio-consent requirements before cloud transcription;
- accepts the engine identity captured by the pipeline fingerprint and fails closed if the selected engine/model has changed;
- serializes stage-progress writes, checks cancellation before and after native transcription, validates the transcript and saves it to the project repository; and
- records cancellation/failure state without allowing a cancelled result to be adopted.

Commit [`175bec0`](https://github.com/m5ham3ds/CUTAWAN/commit/175bec0768b0da5446e4b8c19d964b6af7763a9b) corrected the three strict-analysis findings reported by Android #677. The three new service tests cover transcript persistence/progress, engine-identity mismatch, and cancellation before result adoption.

### 2. Reframe service extraction

Commit [`865c471`](https://github.com/m5ham3ds/CUTAWAN/commit/865c471c8238d70395592e7f19d0bb73e0d05a9f) added `ProcessingReframeStageService` and routed `ReviewPage` reframe analysis through it. Commit [`dcd1120`](https://github.com/m5ham3ds/CUTAWAN/commit/dcd1120a797a3573a772df664533bef62c0af759) removed the two unused imports reported by the strict analyzer.

The service:
- has no widget state or `BuildContext`;
- calculates source geometry after rotation and uses the selected project aspect ratio;
- validates the analysis plan and checks its source duration before saving `reframe.json`;
- checks cancellation before analysis and again before adopting/persisting its result; and
- records cancellation/failure state.

Two new tests cover rotated dimensions/aspect-ratio calculation and refusal to persist a result after cancellation.

## Critical execution boundary

These extractions make the work independently callable and testable. **They do not make transcription or reframe analysis run in the background yet.**

The default implementations still call native operations through `com.cutawan.mobile/media`:
- `AndroidAudioExtractor.extractAudio`;
- `AndroidReframeAnalysisService.analyzeFaces`;
- source inspection and fingerprinting through `AndroidVideoPicker`.

Those handlers are registered from `MainActivity.configureFlutterEngine`. They cannot be assumed to exist in the separate Flutter engine used by WorkManager. Discovery can run headlessly because its implemented execution path does not depend on those Activity-owned media calls.

Therefore:
- discovery is WorkManager-backed and has an automated headless-engine integration test;
- transcription and reframe are isolated services but are still foreground/Activity-channel dependent;
- source inspection, caption/pipeline coordination and durable full-pipeline scheduling are not yet a single process-independent job; and
- normal process death, force-stop, relaunch and OEM behavior remain separate acceptance cases.

Do not advertise the complete pipeline as continuing after app exit yet.

## CI evidence and corrections

| Run | Result | Meaning |
|---|---|---|
| Android [#676](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47150260601) | Success | Earlier discovery-worker baseline on `4475e6c`; 340 Flutter tests and headless WorkManager discovery integration passed. Not a test of the new service code. |
| Android [#677](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47263637030) | Failed | Strict analysis reported three control-flow brace infos in the new transcription path. Fixed in `175bec0`. |
| Android [#678](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47263923498) | Cancelled | Superseded by a later `main` push; no acceptance result. |
| Android [#679](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47264114854) | Failed | Strict analysis found two unused imports after the reframe extraction. Fixed in `dcd1120`. |
| Android [#680](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47264396167) | In progress at report time | Current verification for `dcd1120`. Strict analysis, Flutter tests, ARM64 APK, emulator and native-library gates are not yet confirmed. |
| Root CI [#767](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47263637284), [#768](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47263923673), [#769](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47264114776) | Success | Root/desktop checks passed on the listed earlier commits; they do not replace Android Flutter validation. |
| Root CI [#770](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47264396152) | In progress at report time | Current root CI verification for `dcd1120`. |
| Branch Policy [#417](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47263637058), [#418](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47263923529), [#419](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47264114849) | Success | Each completed run confirmed `main` is the only branch. |
| Branch Policy [#420](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47264396110) | Queued at report time | Current branch-policy run for `dcd1120`. |

Release workflows #759–#762 were skipped; no signed production APK was produced.

## Next engineering package

1. Move the native media operations needed by the pre-render stages behind a background-capable Android `FlutterPlugin` that uses application context and is registered with both the foreground engine and WorkManager's headless engine. Start with audio extraction, face analysis, video metadata inspection and source fingerprinting. Keep UI-only picker, navigation, permission prompts and external-intent operations in `MainActivity`.
2. Change the Dart adapters to use the new plugin for the headless-capable operations; retain the Activity channel only for UI operations. Add headless integration tests for extraction/transcription and face/reframe execution, including plugin registration and cleanup.
3. Define one serializable project-scoped pipeline request, move orchestration away from Review callbacks, and persist each stage's input fingerprint, output receipt, progress, error and cancellation state. Adopt a result only after its artifact is validated and checkpointed.
4. Verify retry/resume idempotency, ordinary process death, explicit Android force-stop and relaunch separately. Do not conflate force-stop with ordinary process death.
5. Keep physical ARM64 real-media tests, full output decode/playback, OEM background/notification/cancellation checks and Android signing/update-over-install as separate gates.

**Decision:** Phase 8 remains IN PROGRESS. Neither this report nor the service-extraction commits constitute background-pipeline or physical-device acceptance.
