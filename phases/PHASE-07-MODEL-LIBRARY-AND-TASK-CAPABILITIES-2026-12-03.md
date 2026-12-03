# Phase 7 — Durable model library, category browsing and task capability gates

**Synchronization date:** 2026-12-03  
**Branch:** `main` only  
**Application source under verification:** `03fb80f94f5edd67ffc3c0b9d0e10e896d8b1c8d`

## Delivered in this engineering slice

### Credential-independent local library

- Added `AiModelLibraryStore` in `mobile/flutter_app/lib/services/ai_model_library_store.dart`.
- Model metadata is persisted as `ai_model_library.json` in the app's application-support directory.
- The library is deliberately separate from the secure credential store: API keys and tokens are never passed into it.
- Each record retains the model/provider ID, label, source, added/last-seen timestamps, category, input/output modalities and available context/inference metadata.
- Writes are serialized and persisted through a temporary file before replacement. The schema is versioned and record count is bounded.
- Refreshes are non-destructive. A partial provider response does not delete models omitted from the response, and a weaker response does not discard richer saved capability metadata.
- Removing a provider key continues to leave model metadata and saved selection intact. Removing a library record is an explicit, separate user action.

### Visible categories and metadata

Models Center now exposes the locally saved catalogue with category filters and model cards. The current categories are:
- Text/chat
- Image generation
- Video generation
- Audio/transcription
- Embeddings
- Multimodal
- Other
- Unknown/unreported

Each card indicates input/output modalities and whether the model is compatible with the current text annotation task, known incompatible, or awaiting a successful text test.

### Task compatibility and execution safeguards

- Added `AiModelTask` descriptors for text annotation, image generation, video generation, audio transcription and embeddings.
- Provider metadata parsing reads explicit input/output modality declarations and Gemini generation-method metadata where available. Unknown data remains unknown rather than being defaulted to text/chat.
- The annotation path in Review requires a saved library record and `textCompletionVerified=true`.
- The gateway's task-aware completion call verifies provider ID, exact model ID and requested task capability before sending a network request.
- A successful text completion test records the text-task proof in the model library. This is not treated as proof for image, video, audio or embedding tasks.

## Verification

Android [#667](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038), source SHA `03fb80f94f5edd67ffc3c0b9d0e10e896d8b1c8d`:

- Dart Format — passed.
- `flutter analyze --fatal-infos` — passed.
- Full Flutter Test step — passed, including model-library persistence, partial refresh, task compatibility, gateway fail-closed behavior and category-filter UI coverage.
- Flutter coverage upload — passed.
- **ARM64 debug APK build, KVM setup and Media3/preview-export emulator verification — passed.** The matrix passed 24/24 timestamp comparisons (maximum MAE 14.07; maximum worst-patch mean 43.57, within <24/<48). ABI verification passed with exactly `arm64-v8a`, 10 unique libraries and no duplicate basenames; the GGML libraries were present. APK artifact [15674121106](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038/artifacts/15674121106), 63,544,060 bytes; coverage artifact [15672128256](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038/artifacts/15672128256).

Root CI [#747](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007584846) — success: TypeScript typecheck/lint/tests, offline FFmpeg/caption/render pipeline, Xvfb UI smoke and Apple Silicon packaging checks.

Branch Policy [#397](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007584769) — success: `main` is the only branch.

## Failure analysis and corrections during this slice

1. Android #662 failed strict analysis because new provider capability parsing used raw `Map` types and the new library had two unbraced conditions. These were corrected with explicit `Map<Object?, Object?>` types and flow-control blocks.
2. Android #664 found one remaining flow-control lint in `ai_model_gateway.dart`. Single-statement branches in that gateway were made explicit blocks. The corrected analyzer then passed in Android #667.
3. Android #665 passed Format/Analyze but failed two widget tests because the expanded Models Center places conditional controls lower in a lazy ListView. The tests now explicitly reveal the model card/test action, and the keyboard test injects an in-memory model store. Android #667's full Flutter Test step passed after these corrections.
4. Android #666 was automatically cancelled by a subsequent push before it could complete; it was not a code/test failure.

## Not delivered / not accepted

- There are no dedicated image-generation or video-generation execution adapters/workflows yet. Categories and task descriptors are metadata and safeguards, not a claim that CUTAWAN can generate images or videos.
- The library stores model metadata; it does not itself install model weights.
- Model metadata does not prove account entitlement, quota, cost, free use or current inference availability.
- The text completion verification applies only to the tested text endpoint/model; it does not authorize unrelated model tasks.
- Real provider-account/billing tests, Arabic speech-quality evaluation, Android Keystore/backup/rotation/revocation and physical-device privacy/consent checks remain open.
- The current CI APK is a debug artifact. Production signing continuity and safe update-over-install remain separate release blockers.

## Next actions

1. Proceed to the cross-cutting Android signing/update-continuity remediation. Keep production signing secrets out of source and do not recommend uninstalling user data as a workaround.
2. Then continue Phase 8 durability work: move pre-render Flutter stages behind durable process-independent execution and test recovery.
3. Keep physical-device Phase 8/9/10 acceptance open; emulator fixtures do not count as real handset evidence.
4. Implement dedicated image/video execution adapters as distinct end-to-end work only when explicitly planned, including model/task compatibility tests and real output validation.
