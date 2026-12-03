# Phase 8 — Discovery execution identity and checkpoint invalidation

**Date:** 2026-12-03  
**Repository:** `m5ham3ds/CUTAWAN`  
**Branch:** `main` only  
**Implementation commit:** `8094d29437071f13f0baee71fb956e9e71f5484f`  
**Status:** First hardening slice implemented; automated source checks and tests passed in Android #670. The full Android build is still running; physical-device acceptance remains NOT RUN.

## Problem found

The persisted `discovering` stage fingerprint previously included the clip-count/duration settings but used only a fixed engine label for optional annotation. Changing the requested annotation tool, provider or selected model could therefore leave the previous candidate checkpoint looking current. A resume could reuse candidates produced under a different model configuration.

## Change delivered

The discovery stage fingerprint now additionally includes a sanitized execution descriptor supplied by `ReviewPage` before pipeline execution:

- Selected annotation task tool and legacy execution mode.
- Provider identifier and selected model ID.
- Provider endpoint value, provider-key availability (boolean only), and explicit cloud-text consent state.
- Selected model-library metadata: category, declared input/output modalities, whether capabilities are known, successful text-completion proof, context length, record source and last-seen timestamp.
- The pinned local Qwen model ID/revision/expected SHA-256 and current managed-file availability/size/modified timestamp.
- A fingerprint schema/policy version.

API keys, Deepgram tokens, store passwords and private key material are not read into this descriptor or persisted in stage checkpoints. The stage implementation version was incremented to `evidence-ranking-qwen-optional-v2`.

A unit test verifies that changing the selected model identity changes the discovery stage fingerprint. Existing project/source/preferences and candidate artifact checkpoint checks remain in force.

## Verification evidence

- Android [#670](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135897238), source SHA `8094d29437071f13f0baee71fb956e9e71f5484f`: Python release-policy verifier tests, Dart Format, `flutter analyze --fatal-infos`, and the Flutter test step completed successfully. ARM64 APK compilation is still in progress at the time of this record; emulator, native-library packaging and APK upload are not yet accepted.
- Root CI [#759](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135897144): complete success, including typecheck, lint, tests, offline pipeline, Xvfb UI smoke and Apple Silicon package.
- Branch Policy [#409](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135896987): success; `main` is the only branch.

## Boundaries and remaining Phase 8 work

This change improves invalidation correctness; it does **not** make the pre-render pipeline durable across process death. Inspection, audio extraction/transcription, candidate discovery/annotation and face/reframe analysis are still invoked through closures owned by `ReviewPage` and depend on the Flutter app process. Only native rendering is already WorkManager-backed with durable completion records.

Next engineering package:
1. Extract the inspection, transcription, discovery and reframe operations into app-owned stage services with no `BuildContext` or widget-state dependency.
2. Define durable, serializable job input/output contracts and per-stage recovery semantics; keep user consent and model selection checks inside the executor.
3. Register the required plugins/native media operations in a background Flutter engine or move the relevant native calls behind a background-capable Android plugin. The current activity-owned custom MethodChannel handlers cannot simply be assumed available in a WorkManager background engine.
4. Wire a process-independent scheduler, stage progress, cancellation and idempotent result adoption; test process death, explicit force-stop and relaunch as separate cases.
5. Retain the existing full-decode/manifest gates and run physical ARM64 real-media tests. CI/emulator success does not replace those checks.

**Decision:** Accept this discovery checkpoint hardening slice only after the running Android #670 job completes successfully. Phase 8 remains in progress, not complete.
