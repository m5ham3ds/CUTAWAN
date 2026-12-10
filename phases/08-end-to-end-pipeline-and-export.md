> **Latest verification — 2026-12-10 (Android #730):** The mobile workflow passed on test/build SHA de9f1b258ab0aa8410cb182331ee73dea80b60bd. It passed **368/368 Flutter tests**, Format, strict Analyze, ARM64 debug APK build and package verification. The eight-scenario preview/export matrix passed **24/24 matched-timestamp comparisons** with the unchanged MAE <24 / worst-patch <48 limits (maximum 14.07 / 43.57). Separate headless WorkManager integrations passed for discovery, audio extraction/face analysis, full caption/export, abrupt process-death recovery, and explicit Android Force Stop followed by manual relaunch. The recovery checks retained one validated export, record/checkpoints/sidecars and idempotent replay without duplicate MP4 output. APK artifact [16431937308](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48599868588/artifacts/16431937308), **63,902,319 bytes**, archive SHA-256 e259e81926a21dfb23c8cdadbff4d2ab0cd59dc042d15e35e641b141c52e35e2; exactly arm64-v8a, 10 unique native libraries, no duplicate basenames. Root CI [#831](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48599869018) and Branch Policy [#481](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48599869139) passed; main is the only branch. The workflow-generated focus golden commit moved main to 06535dfea1f0df922c6d3faedc2d5c5772b71d5c after the Android run began; this added only four PNG goldens, not app source changes. Signed production build was skipped because no owner-approved persistent keystore/certificate secrets were provided. **Phase 8 remains IN PROGRESS:** all lifecycle results above are emulator evidence using deterministic fixtures and a pre-seeded transcript; physical real-media, fresh transcription quality, notification/cancellation, OEM behavior, physical playback/full decode, output cleanup and signing/update-over-install remain open.

> **Latest update — 2026-12-10:** Current mobile build SHA is `45d6d2e8d4b8569950edf8a162d9d1b45b8ec8e5` on `main` only. Android [#729](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233), Root CI [#823](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606229) and Branch Policy [#473](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606178) all passed. Android passed Format, strict Analyze, Flutter tests, ARM64 APK packaging, preview/export parity, WorkManager discovery/media bridge, and separate emulator integrations for abrupt app-process death and explicit Force Stop followed by manual relaunch. The lifecycle tests recovered one fully validated export, retained its record/checkpoints and sidecars, and verified an idempotent replay (`newlyRenderedCount=0`, `reusedCount=1`) without duplicating the MP4. APK artifact [16360803784](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233/artifacts/16360803784), 63,889,760 bytes; exactly `arm64-v8a`, 10 unique native libraries, no duplicate basenames. The fixture uses a deterministic pre-seeded transcript, so fresh transcription accuracy is not claimed. Physical ARM64 media/OEM/notification/cancellation and production signing/update safety remain NOT ACCEPTED.

> **Historical snapshot — 2026-12-03:** The discovery checkpoint fingerprint hardening at `8094d29437071f13f0baee71fb956e9e71f5484f` was verified by Android #670 and later Android #676 at descendant code. This historical note is retained; it is not the current CI status.

## Objective

Convert the current domain foundations into a usable pipeline that produces individually playable, verified video clips.

## Work packages

1. Persisted job state machine: queued, inspecting, extracting, transcribing, discovering, annotating, reframing, captioning, rendering, validating, complete, failed, cancelled.
2. Per-stage checkpoints and artifact fingerprints (source SHA, model/version, configuration, prompt version, edit revision).
3. Cancellation, resume after process death, retry only the failed stage and progress notifications.
4. Native Android rendering decision: evaluate a supported FFmpegKit alternative or an owned FFmpeg build with legally compatible codecs and ARM64 binaries; record licenses and build reproducibility.
5. Use candidate time ranges and crop plans to render clips without altering the source project; maintain timestamp mapping.
6. Generate ASS/SRT caption artifacts from transcript word times, with RTL punctuation and mixed-script support.
7. Share one caption layout/style model between preview and rendered output; compare with golden images.
8. Validate every output via a second metadata probe and complete decode, duration and dimensions.
9. Provide per-clip re-render, output location, failure detail and cleanup.
10. Export bundle/sidecar metadata after video validation.

## Required gates

- Fixture videos (short/long, portrait/landscape, audio-only, no speech, corrupt source).
- Boundary and source-time correctness, audio presence, frame dimensions, and full decode.
- Interrupt/cancel/relaunch/resume at every stage.
- Disk preflight, bounded concurrency, temporary artifact cleanup.
- Arabic/English/RTL subtitle golden set.
- Physical ARM64 execution, memory/thermal/load and background-notification tests.

## Restrictions

No UI may state an export succeeded until a real output file exists and passes validation. The current phase 3–6 candidate and reframe artifacts are not final video files.

## Implementation update — 2026-11-21

**Status: substantial native render path implemented; phase not yet accepted.** The earlier description that Media3 applied trim/aspect-fit only is superseded by the current Android source.

### Implemented path

- Persisted job state, per-stage SHA-256 fingerprints/checkpoints, artifact path/symlink containment, source fingerprinting, progress, cancellation, disk preflight, and project export records/manifest remain in the Flutter pipeline.
- `ProcessingPipelineService` builds a per-clip reframe timeline by intersecting the saved `ReframePlan` with each candidate range and converting it to clip-relative milliseconds.
- The same service builds caption style payloads and per-clip timed word cues, and includes both reframe segments and caption cues in the render-stage fingerprint.
- `VideoExportService.renderClip` sends `reframeShots`, timed `captionCues`, caption style and animation ID to Android, polls progress, handles cancellation/timeout and requires validated output metadata.
- Android `MainActivity.startRender` parses and validates the clip-relative reframe and caption data, sets Media3 clipping positions, constructs a `MatrixTransformation`, adds the aspect-ratio `Presentation`, and attaches a `TimedCaptionOverlay` through `OverlayEffect` when timed cues are provided.
- `createReframeTransformation` selects the segment using Media3 presentation time and applies either a safe `fit` transform or the segment's normalized crop region. The current path therefore consumes time-varying reframe segments; it is not limited to a static aspect-fit.
- `TimedCaptionOverlay` chooses the active cue from presentation time and draws text with Android `CanvasOverlay`/RTL-first `StaticLayout`, style colors, outline, shadow, highlight box and timed karaoke word emphasis. This path burns caption text into the rendered MP4; SRT/ASS sidecars are also retained for interchange.
- Native result validation checks the output exists, size, duration, dimensions and video metadata, then computes/publishes the output SHA-256 and records the result.

### Remaining acceptance blockers

- No representative physical-device fixture run has yet proved crop framing continuity, subject placement, subtitle baseline, RTL punctuation/mixed-script rendering or source-time synchronization in the actual MP4.
- Android `TimedCaptionOverlay` currently implements timed `karaoke_fill` word emphasis. The full range of Flutter Studio preview animation IDs is not yet pixel/behavior parity in the native renderer.
- Caption Studio's Flutter preview and Android CanvasOverlay use separate layout/font implementations; a golden/pixel-identical visual comparison is not in place.
- Output validation probes the file/metadata and video track; it does **not** yet fully decode every output frame and audio packet to end-of-stream.
- Historical snapshot dated 2026-11-21: render sessions were then held in an Activity-owned in-memory map. This blocker was superseded by the WorkManager foreground-render/durable-completion implementation recorded below on 2026-11-22; it is not the current architecture.
- At this 2026-11-21 snapshot, per-clip retry/manual re-render and output management were still open. The targeted re-render/cleanup implementation is recorded in the 2026-11-26 addendum below.
- Fixture coverage still needs short/long, portrait/landscape, VFR, audio-only/no-speech, silence, corrupt/truncated source, scene cuts, missing-face intervals and Arabic/English/RTL cases.
- Physical ARM64 testing for memory/thermal/load, audio presence, frame decode, output duration/dimensions and Android OEM/background restrictions has not been completed.

### Automated evidence available on 2026-11-21

- Android run [44857222277](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44857222277) on SHA `80e182ba840f3dc0b6e9039d39877179cb142a3e` passed: Format, Analyze, 129 Flutter tests, ARM64 APK build, ABI/native-library assertion and APK upload.
- This is compile/unit/packaging evidence. It is not a physical-device render, full-decode or process-death acceptance result.

Do not mark Phase 8 accepted until the remaining full-decode, output-fixture, background/process-death and physical-device gates pass.


## Phase 8 implementation update — full decode and deterministic recovery

**Code delivered on main; physical/background acceptance is still open.**

- The native Android output gate now enumerates every audio/video track and decodes each selected track with MediaCodec through its end-of-stream flag before publishing an MP4.
- Validation counts decoded output buffers/bytes without retaining frame data, rejects a track that produces no decoded output, and enforces a 30-minute safety deadline for each track decode.
- Both the immediate render path and persisted-export revalidation use the same full-decode routine. A SHA-256/metadata match alone can no longer mark an output as verified.
- Flutter's `VideoExportResult` rejects payloads without `fullyDecodeValidated=true`, a positive decoded video-buffer count, and decoded audio output where an audio track exists. The pipeline stores the full-decode evidence in each export record and labels the manifest validation contract.
- A recovered interrupted job now retains the exact prior stage in `interrupted_after_process_death:<stage>`, rather than losing the recovery location. The existing pipeline rechecks its SHA/configuration checkpoints and fully revalidates previously exported MP4s before skipping them; only missing or invalid clip outputs are rendered again.
- Added Flutter tests that reject metadata-only render results and assert that interrupted-stage context survives recovery.

### Still open before Phase 8 acceptance

- MediaCodec full-decode must be exercised on real ARM64 fixtures and devices, including VFR, long files, no-audio, silent audio, rotated footage and deliberately truncated/corrupt output.
- Historical snapshot dated 2026-11-21: foreground/background WorkManager execution and process-death handoff had not yet been implemented at that point. This was superseded by the 2026-11-22 WorkManager implementation below. Real-device process-death/force-stop and OEM acceptance remain open.
- In this 2026-11-21 snapshot, per-clip retry/export management UI was still open. Targeted re-render/cleanup was implemented on 2026-11-26; physical export delivery, notification/cancellation, subtitle/crop continuity and device acceptance remain open.
- Caption overlay styling still does not match every Flutter preview animation/pixel layout.


## Full media decode implementation status — 2026-11-21

- Android output validation now decodes every selected video and audio track through MediaCodec to its end-of-stream marker before publishing an export.
- Resume verification performs the same full decode; metadata and SHA equality alone no longer accept an export.
- Flutter validates the native full-decode evidence and the pipeline persists decoded buffer counts in export records/manifests.
- Automated gate passed on Mobile Android workflow 44865751038 (Phase 8 full-decode patch), and the subsequent Stage 9/10 ARM64 build workflows also passed.
- Physical codec/format acceptance is still open: VFR, long duration, rotated input, silent/no-audio, AAC/other audio tracks and corrupt/truncated MP4 fixtures must be tested on actual ARM64 devices.
- Historical status dated 2026-11-21: WorkManager notification cancellation and durable completion handoff were not implemented in that snapshot. The following 2026-11-22 section supersedes this; the current code uses NativeRenderWorker, foreground progress/cancellation and durable completion records. Physical-device behavior remains unverified.


## WorkManager foreground rendering and durable completion — 2026-11-22

**Automated implementation delivered on main; physical-device acceptance remains open.**

- Extracted the native Media3 transform from the Activity-owned session into `NativeRenderEngine`; `NativeRenderWorker` executes project render requests through WorkManager's long-running foreground execution path.
- Work requests are serialized through unique work; requests carry validated project/clip identity and are tagged by project so a Jobs cancellation can stop queued and active work for that project.
- The worker publishes foreground progress notifications with a system cancellation action, and stores durable completion JSON tied to render identity/project so Flutter can recover a render completed while its process was absent.
- `MainActivity` now enqueues/queries/cancels WorkManager jobs and exposes project-active, completed-render and acknowledge-completion method-channel operations. It no longer depends on an Activity-owned render-session map for background work.
- Flutter's export service reads completed WorkManager output; the pipeline verifies it, saves the export record and checkpoint, and only then acknowledges/deletes the durable completion. This preserves the completion if the app process exits between render completion and Flutter persistence.
- Job recovery checks native WorkManager state before classifying a project as interrupted. The Jobs cancellation action persists cancellation and calls the native project-tag cancellation bridge.
- Android platform generation adds WorkManager 2.12.0, its required foreground-service manifest declarations/permissions and validates these generated declarations in CI.

### Automated evidence — 2026-11-22

- Android run [44970800438](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44970800438), run 267, source SHA `645d2d349ecc9fe916b02a219a3ce0139f22b64a` — **success**.
- Format, strict analysis, **160/160 Flutter tests**, Android platform generation, ARM64 debug APK build, ARM64-only assertion, 10-unique-native-library/no-duplicate assertion and APK upload all passed.
- APK artifact [14733448407](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44970800438/artifacts/14733448407), 59,996,128 bytes; archive SHA-256 `e7bf5a4a700b6c828d434c90667d3387ef26194c341d3c1bc42a2f8a72f440b5`.
- Root/desktop CI [44970800462](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44970800462), run 310 — **success** across checks, UI smoke, offline media pipeline and Apple Silicon package validation.

### Remaining acceptance gates

- Test background completion and relaunch recovery on a physical ARM64 handset; separately test ordinary process death versus explicit Android force-stop (force-stop may defer scheduled work until the app is launched again).
- Confirm notification visibility/action, app notification permission behavior, foreground execution, OEM battery restrictions, cancellation latency and cleanup during long-running renders.
- Exercise representative real media fixtures (long/VFR/rotated/no-audio/silent/corrupt/truncated), fully decoded audio/video outputs, crop continuity and Arabic/English subtitle timing/placement.
- Targeted per-clip re-render and retired-output cleanup were added on 2026-11-26 (see the addendum below). Full physical export delivery/cleanup and complete caption-animation preview/native parity remain open.

**Decision:** accept the WorkManager/background-render code slice as passing automated gates. Do not mark Phase 8 globally complete until the physical-device and remaining product/media acceptance items above are satisfied.


## Current status clarification — 2026-11-23

The three historical bullets above that describe an Activity-owned render map or state that WorkManager was not implemented are dated snapshots from 2026-11-21. They are **superseded** by the 2026-11-22 section titled “WorkManager foreground rendering and durable completion” and must not be used as the current implementation status.

Current source uses `NativeRenderEngine` and `NativeRenderWorker` through WorkManager long-running foreground work, project-tagged cancellation, progress/cancel notification, and durable completion handoff. Flutter validates and persists the export/checkpoint before acknowledging the durable completion.

Phase 8 is still not globally accepted: physical ARM64 background/relaunch/force-stop/OEM tests, notification and cancellation behavior, real media fixture/decode/crop/caption evidence, and complete on-device export/cleanup acceptance remain open. Targeted per-clip re-render code and its direct integration test are recorded below.


## Targeted per-clip re-render and retired-output cleanup — 2026-11-26

**Decision: accept the automated product-code slice; physical export/lifecycle acceptance remains open.**

- The Review page now exposes a per-candidate export/re-export action. It calls the existing processing pipeline with an explicit `onlyClipId`, not a separate renderer or a parallel export implementation.
- The pipeline rejects a requested clip ID that is not in the project's candidate set.
- For every non-target clip, the pipeline fails closed unless a checkpoint matches the current source/configuration/edit fingerprint, the saved export record has full-decode evidence, and Android's `verifyExport` confirms the existing file's SHA, dimensions, duration and full-decode evidence. A stale/edited/missing peer export requires a full-project resume rather than silently preserving it.
- The requested clip bypasses its prior render checkpoint and is freshly rendered. The new full-decode-validated export record is persisted before the previous public MediaStore URI is removed.
- If Android cannot delete a replaced export, its URI is retained in `supersededOutputUris`; Review exposes a cleanup action so the user can retry. Deleting the current export also attempts to clean any retained superseded URIs before deleting its record.
- Commit `43defa873129b59530211a37f565b099147de5b7` introduced the code; commits `5de39d437a7b47f9f35a21b2153d9d35b6f12f49`, `730f3c41ea79b1f11f0c266fa5217f321f635b30` and `8bd9d5fb1534dc0da52d6b8af484059873f5c397` fixed strict Dart analysis findings before acceptance.
- Android #446 on product source SHA `8bd9d5fb1534dc0da52d6b8af484059873f5c397` passed format, strict analysis, 257/257 Flutter tests, ARM64 APK build, Media3 emulator/parity checks, ARM64-only and native-library checks, and APK upload. Root CI #502 and Branch Policy #152 also passed.
- A direct integration test was added in test-only commit `83053e7284e9225a94797d82020235b1914563d1`. It seeds two clips and proves that the target clip alone is rendered, the untouched peer is reverified and retained, and only the target's previous output is deleted. Android [#447](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45859864265) completed successfully: strict analysis, **258/258 Flutter tests**, ARM64 APK build, Media3 emulator instrumentation, both preview/export integration tests, all **24/24** pixel comparisons across eight scenarios, ARM64-only packaging and APK upload passed. The maximum MAE / worst sampled patch mean remained **14.07 / 43.57**, below the unchanged **24 / 48** limits. The APK artifact is [15138487911](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45859864265/artifacts/15138487911), 60,653,801 bytes; artifact ZIP SHA-256 `26e96cec9449b249bc1cf0a7d60e6caf62c535be7a1456d270a33b541898333f`. It contains only `arm64-v8a`, ten unique native libraries and no duplicate basenames. Root CI [#505](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45860851357) and Branch Policy [#155](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45860851360) also passed on the preceding documentation baseline. The test-only commit does not change product application source (`8bd9d5f`).
- This is automated evidence only. Physical ARM64 re-render/peer-preservation/old-output cleanup, WorkManager process-death/force-stop, notification/cancellation and real-media format acceptance remain field gates.



The complete device-level checklist is maintained in [`PHASE-08-PHYSICAL-MEDIA-AND-WORKMANAGER-ACCEPTANCE-2026-11-26.md`](PHASE-08-PHYSICAL-MEDIA-AND-WORKMANAGER-ACCEPTANCE-2026-11-26.md). All field items remain `NOT RUN` until a physical ARM64 handset report is attached.

## Implementation addendum — provider-aware stages and render notification navigation (2026-11-28)

**The provider-aware transcription/annotation wiring and Android notification navigation are committed to `main`. The new Android workflow is pending; physical-device acceptance is not claimed.**

### Pipeline integration

- The pipeline now resolves a transcription engine from the task-specific preference and passes that engine identity into the transcription checkpoint fingerprint.
- Whisper remains the local speech path. Deepgram is an optional cloud speech path that receives only the extracted WAV audio after its independent user-consent gate.
- Candidate discovery continues to use the existing deterministic transcript/audio/visual evidence. The selected annotation tool (automatic, local Qwen or the selected cloud model) may add approved editorial annotations only; it cannot replace candidate IDs, source timestamps, ranking evidence or project-owned artifacts.
- Optional model annotation failure does not stop deterministic discovery or discard its candidates.

### Android notification permission and render deep link

- Added a native method-channel request for Android 13+ `POST_NOTIFICATIONS` permission. The app asks when a user starts a processing action; denying notifications does not block that action.
- The existing `NativeRenderWorker` foreground notification now includes an explicit PendingIntent carrying the project ID.
- Tapping the render notification launches or resumes CUTAWAN and routes to Review, with the project identified by that notification moved to the top of the review list. Both cold-start and warm-intent navigation are wired through a dedicated channel.
- The notification continues to expose WorkManager's cancellation action and the worker's render progress.

### Important execution boundary — full-pipeline background work is still open

This update does **not** claim that every stage now survives application exit:

- The current WorkManager worker owns the native Media3 rendering/export stage and its durable completion handoff.
- The Flutter/Dart orchestration before rendering (source inspection, transcription, candidate discovery/annotation, reframe analysis and caption/pipeline coordination) is still invoked by the Review screen's in-process pipeline callbacks.
- Therefore the new notification/deep-link behavior covers the persistent native render worker. It does not yet provide a durable WorkManager job or progress notification for every earlier stage, and it cannot guarantee those earlier stages continue if Android terminates the app process.
- Closing/minimizing the app must not be represented as a successful full-pipeline background run until those earlier stages have been moved behind a durable, process-independent job boundary and tested for process death/relaunch. This is a remaining Phase 8 implementation item, not a physical-device-only checkbox.

### Required next implementation and acceptance

1. Move the complete stage orchestration and its inputs/checkpoints behind a durable Android background job contract. It must not depend on a live Review widget or an Activity-owned Dart callback.
2. Persist stage/progress/error/cancellation state for every stage and publish a single project-scoped foreground notification that is updated as the job advances.
3. Add notification deep links for both active full-pipeline jobs and native render completion; tapping must reopen the correct project's current stage, not merely the general review list.
4. Test leave-app, screen-off, activity recreation, process death, relaunch/recovery, user cancellation, notification denial, Android OEM battery policies and long-running source media on a physical ARM64 handset.
5. Keep provider consent explicit: a background retry must re-check the relevant audio/text consent and must not silently fall back from local to cloud after a failure.
6. Keep the separate persistent signing identity/version-code/update-over-install gate open until its required APK evidence passes.

The implementation and UI tests added in this update cover selection persistence, model ID retrieval, transcript parsing and navigation plumbing. They do not substitute for the above durable full-pipeline worker or handset acceptance.


> **Android bridge follow-up — 2026-12-06:** Android #685 passed Flutter Format, strict Analyze and tests, but the ARM64 debug build failed because the local plugin's Java compile task targeted JVM 11 while Kotlin defaulted to JVM 25. Explicit Java/Kotlin target 11 values were added to the plugin's Gradle configuration. The fix awaits a fresh Android build and emulator WorkManager registration test; do not mark the bridge accepted before those gates pass.


> **AGP 9 compatibility correction — 2026-12-06:** The JVM mismatch fix was followed by Gradle script compilation errors because the plugin still applied `org.jetbrains.kotlin.android` and used legacy `android { }` / `kotlinOptions` DSL. AGP 9 enables built-in Kotlin by default. The plugin now removes the old Kotlin plugin, configures the public `LibraryExtension` via `extensions.configure`, and sets Java compile compatibility to 11 so built-in Kotlin inherits the same target. A fresh Android run must validate APK compilation and the WorkManager headless integration before Phase 8 is accepted.


> **Explicit Kotlin compiler target follow-up — 2026-12-06:** Android #687 passed the new AGP 9 Gradle DSL but built-in Kotlin still emitted JVM target 25 while Java remained 11. The local plugin now explicitly sets `kotlin.compilerOptions.jvmTarget` to `JvmTarget.JVM_11` using the modern compiler options DSL. The next Android run must confirm that the two compile tasks now agree, then pass emulator/headless registration and ABI gates.



## Android media bridge and WorkManager headless acceptance — 2026-12-08

**Decision: accept the native media-bridge and headless-stage code slice on automated CI/emulator gates. Phase 8 remains IN PROGRESS.**

### Failure diagnosis and correction

- Android [#47949913579](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47949913579) on diagnostic SHA `0ea9094` first exposed a failure in the `audio_extraction` substage. The persisted exception was `FormatException: Visual sample must be a JSON object.`
- Native audio decoding and WAV creation had completed; the Dart adapter rejected nested maps returned by Android `StandardMessageCodec` because it required `Map<String, dynamic>` where the platform decoder may provide `Map<Object?, Object?>`.
- Commit [`69c64cf`](https://github.com/m5ham3ds/CUTAWAN/commit/69c64cf643fee33d1e86851ed58e20f3d2b002be) normalized platform maps only after validating that each map key is a string, then parsed the normalized payload through `VisualSceneSample.fromJson`. It added two tests: accept dynamically typed platform maps and reject non-string keys. Commit [`2dbb963`](https://github.com/m5ham3ds/CUTAWAN/commit/2dbb963ee24b3f3101e8ed1688bf4bd74d36dd62) removed an unused import before final strict-analysis acceptance.

### Verified CI evidence on `2dbb963`

| Gate | Verified result |
|---|---|
| Android [#47955635395](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635395) | **Success** |
| Format / strict Analyze | **Success**; `flutter analyze --fatal-infos` reported no issues |
| Flutter tests | **353/353 passed**, including both `android_audio_extractor_test.dart` cases |
| ARM64 debug APK | **Built successfully** |
| Preview/export emulator parity | Direct pixel check passed; matrix passed **8/8 scenarios and 24/24 timestamp comparisons**. Maximum MAE / worst-patch mean: **14.07 / 43.57**, within the existing **24 / 48** limits |
| WorkManager discovery integration | **Success** in a headless Flutter engine |
| WorkManager media-bridge integration | **Success**: headless engine registered the plugin, inspected the video, fingerprinted the source, extracted WAV audio and completed face/reframe analysis |
| Native package verification | **Success**: exactly `arm64-v8a`, 10 unique native libraries, no duplicate basenames; `libggml-cpu.so`, `libggml.so` and `libggml-base.so` present |
| Root CI [#47955635330](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635330) | **Success** across checks, UI smoke, offline pipeline and packaged Apple Silicon inference/export |
| Branch Policy [#47955635432](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635432) | **Success**; `main` is the only branch |

### Build artifact

- [ARM64 debug APK artifact 16120419837](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635395/artifacts/16120419837)
- Uploaded size: **63,843,979 bytes**
- Artifact ZIP SHA-256: `7bccaaa3755b9c4b0fbe18bacc01efc60d71c6c5334a5ef6411090aaec6870fa`
- [Flutter coverage artifact 16121146521](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635395/artifacts/16121146521), 30,930 bytes
- This is a **debug CI APK**, not a production-signed release. Release signing and update-over-install continuity remain unaccepted.

### Remaining Phase 8 boundary

The plugin's media operations are headless-capable and the separate transcription/reframe WorkManager workers have passed this emulator integration. The entire pipeline is **not yet one durable project-scoped WorkManager job**: orchestration and stage handoffs still need to be consolidated, with persisted per-stage receipts, fingerprints, progress, cancellation, failure details and idempotent resume.

The [physical Phase 8 acceptance checklist](PHASE-08-PHYSICAL-MEDIA-AND-WORKMANAGER-ACCEPTANCE-2026-11-26.md) remains **NOT RUN**. CI/emulator evidence does not substitute for physical ARM64 real-media tests, ordinary process death, explicit Android Force Stop and relaunch, OEM background limits, notifications/cancellation, playback/full-decode, or real export/cleanup sign-off.

**Next implementation:** build the single project-scoped WorkManager pipeline coordinator and resume contract. Do not start Phase 9 or mark Phase 8 complete until this orchestration work and the required device evidence are accepted.


## Project-scoped pre-render WorkManager coordinator — accepted 2026-12-08

**Implementation commits:** `6a8795a`, `0ad060f`, `4eaa40f`, with the headless integration and analyzer/CI corrections culminating in `50fb9eacaf64edd14a78450f449285adb7d8122c`.

### Delivered and directly exercised

- Added one unique WorkManager job per project: `cutawan-pipeline-<projectId>`, with validated project identity, source SHA-256, expected transcription-engine ID and a bounded JSON execution profile. Credentials, tokens and raw provider endpoints are not serialized into WorkManager input.
- The headless task runs source inspection, verifies/reuses a valid transcription checkpoint, executes candidate discovery, executes face/reframe analysis, validates the persisted transcript/candidates/reframe plan/discovery receipt, checks all four stage fingerprints and commits the project as `prepared` / `pipeline_analysis_ready_for_resume` at progress 0.58.
- The Android emulator integration test `processing_pipeline_workmanager_test.dart` starts the actual dispatcher, schedules the actual coordinator, then reads the durable project state and artifacts from the repository. Its final result was `WorkManager coordinates pre-render stages headlessly and persists verified handoff` — **All tests passed** (one integration test).
- The test creates an 8-second audio-bearing H.264/AAC fixture. It writes a deterministic word-timed transcript and matching valid transcription checkpoint first, so the coordinator runs real inspection/discovery/reframe stages without downloading Whisper weights or calling paid cloud APIs. It proves orchestration and checkpoint reuse, not fresh transcription inference or speech accuracy.

### Verified CI on the accepted SHA

| Gate | Result |
|---|---|
| Android [#48095877264](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877264) | **Success**; 358/358 Flutter tests, Format, strict Analyze, ARM64 build, emulator instrumentation and all headless integrations passed |
| New pre-render coordinator integration | **Success**; WorkManager task completed, artifacts/receipt and four stage checkpoints validated, prepared handoff persisted |
| Preview/export parity | **Success**; 8 scenarios × 3 timestamps = 24/24 comparisons, unchanged limits; maximum MAE 14.07 / worst patch 43.57 |
| WorkManager discovery integration | **Success** in headless Flutter engine |
| Media bridge integration | **Success**; headless metadata inspection, source fingerprint, audio extraction and face analysis |
| APK package verification | **Success**; exactly `arm64-v8a`, 10 unique native libraries, no duplicate basenames |
| Root CI [#48095877133](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877133) | **Success** |
| Branch Policy [#48095877110](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877110) | **Success**; `main` only |

### Build artifacts

- ARM64 debug APK: [artifact 16184064136](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877264/artifacts/16184064136), 63,850,462 bytes; artifact ZIP SHA-256 `7bf28e32a4d74a67883de6aa34bfbc9993682421b3897e0c952e6b5d0d84a05c`.
- Flutter coverage: [artifact 16181939109](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877264/artifacts/16181939109), 31,297 bytes.
- This is a debug APK, not a production-signed release. Signed-release and update-over-install checks were skipped and remain blocked on the persistent approved signing identity/certificate.

### Boundaries and next work

- This coordinator owns the pre-render analysis stages only. After it commits `prepared`, Review still resumes the existing `ProcessingPipelineService` for caption generation and export. Native Media3 rendering remains owned by its separate WorkManager foreground worker and durable completion handoff. This is not yet one uninterrupted, process-independent WorkManager request from import through final MP4 delivery.
- The new integration did not simulate app-process death or force-stop, did not run fresh Whisper/Deepgram transcription and did not use real user media. It must not be treated as physical-device acceptance.
- **Next engineering slice:** add an explicit idempotent re-entry/retry test for this coordinator (including reuse of the existing four checkpoints without duplicating artifacts), then make the prepared-to-caption/export continuation recoverable after ordinary process death. Test Force Stop separately. Keep the physical Phase 8 checklist `NOT RUN` until a human-confirmed handset session supplies evidence; do not start Phase 9 or close Phase 8 based on this CI result alone.


## End-to-end WorkManager execution and lifecycle recovery — 2026-12-10

**Decision: accept the project pipeline's automated emulator lifecycle slice. Phase 8 remains IN PROGRESS.** This section supersedes the December 8 boundary statement that caption/export continuation still runs through the foreground Review pipeline.

- `ProcessingPipelineWorkScheduler.executeTask` now performs source inspection, transcription, candidate discovery, reframe analysis and checkpoint verification in the project-scoped WorkManager request, then calls `ProcessingPipelineService` for caption generation and video export. Review schedules/observes that work; the widget is not the execution owner.
- The native Media3 renderer remains a durable `NativeRenderWorker`. Its completion receipt and export record are persisted and validated before acknowledgement.
- A completed unique request is reused only after verifying the source, project state, transcript, four stage fingerprints, candidates, reframe/receipt, MP4 hash/metadata/full-decode evidence and caption sidecars. A successful replay preserves the existing export record and MP4 while resetting per-run manifest counters to zero newly rendered and the verified reused count.
- Android #729 passed two distinct lifecycle integrations. The ordinary process-death case used `adb shell am crash` while a native Media3 export was active. The separate Force Stop case used `adb shell am force-stop`, confirmed the app PID was gone, manually relaunched the package, and then verified recovery. Both reported `All tests passed!`.
- Each recovery assertion required one completed validated export, one export record, positive full-decode evidence, caption sidecars, retained checkpoints, and a completed replay with zero newly rendered / one reused result. No duplicate MP4 was generated.
- Root CI #823 and Branch Policy #473 passed on the same SHA; Branch Policy verified `main` is the only branch. The debug APK artifact is [16360803784](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233/artifacts/16360803784).

**Evidence boundary:** these are CI/emulator results using the deterministic short fixture and a pre-seeded word-timed transcript. They do not prove fresh Whisper/Deepgram quality, real-user-media behavior, physical handset codec playback, OEM background compliance, notification/cancellation behavior or physical export cleanup. Force Stop recovery is proven only after manual relaunch; it does not claim work runs while Android keeps the package force-stopped.

The [physical Phase 8 checklist](PHASE-08-PHYSICAL-MEDIA-AND-WORKMANAGER-ACCEPTANCE-2026-11-26.md) therefore remains **NOT RUN ON PHYSICAL HARDWARE**. The December 8 coordinator report's old “next engineering slice” (idempotent replay and process-death/Force Stop recovery) is superseded for automated emulator coverage by this record. The next acceptance gate is a safely installable, human-confirmed physical ARM64 handset session with real media, background/OEM, notification/cancellation, playback/decode, crop/caption and targeted re-render/cleanup evidence. Do not close Phase 8 or treat Phase 9 as unblocked from emulator success alone.
