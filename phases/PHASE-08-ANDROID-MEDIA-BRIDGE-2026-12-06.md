# Phase 8 — Android media bridge and headless registration

**Date:** 2026-12-06  
**Repository:** `m5ham3ds/CUTAWAN`  
**Branch policy:** `main` only  
**Starting HEAD:** `9d26c938aea1369b1af54aeb28e7da5010b2e3c7`  
**Status:** The native media bridge and its WorkManager headless audio/reframe execution slice are accepted on `2dbb963`. The project-scoped pre-render coordinator is also implemented and accepted by direct headless integration on `50fb9ea`. Caption/export continuation and physical-device acceptance remain open.

## Previous verified state retained

- The discovery stage was already WorkManager-backed with persisted receipts/checkpoints and a headless integration test.
- Transcription and reframe stage-service extraction was complete and verified by Android #680; the remaining blocker was their reliance on Activity-owned media calls.
- No previous discovery, transcription-service or reframe-service work is repeated here.

## Implementation slice

- Added local Flutter plugin package `packages/cutawan_media_bridge` with a native Android `FlutterPlugin`.
- The plugin uses only the engine application context. It does not keep or cast an Activity and owns a bounded worker executor.
- Added background-capable methods on `com.cutawan.mobile/media_background`: `inspectVideo`, `fingerprintVideo`, `extractAudio`, and `analyzeFaces`.
- Reused the existing metadata, audio decode/WAV, visual sampling, face sampling and SHA-256 algorithms; changed Android access to application context and revalidated persistent SAF grants/app-private file paths before reads.
- Updated Flutter adapters so source inspection/fingerprinting, transcription audio extraction and face/reframe analysis use the plugin channel. Picker invocation, permission acquisition/release and external URL intents stay on the Activity channel.
- Added a WorkManager task that invokes the plugin registration probe from the actual headless engine. The Android integration test waits for that task to succeed before running the existing discovery worker test. The Android emulator workflow runs `bash ../tooling/run_emulator_parity_test.sh`; that existing script executes `flutter test integration_test/processing_discovery_workmanager_test.dart -d emulator-5554 --reporter expanded --dart-define=CUTAWAN_DISABLE_INTRO=true` under a five-minute timeout after the preview/export parity tests. The registration probe is therefore exercised by the existing emulator integration path, without duplicate invocation.
- Added plugin channel tests and updated picker/reframe tests to assert the split channel boundary.

## Safety and execution boundary

- A successful probe is returned only after the native Flutter plugin has attached its channel handler.
- A WorkManager task that cannot invoke the plugin fails; a foreground-only channel test is not substituted for headless registration.
- Long native media loops check thread interruption so engine detachment can request cancellation of the plugin executor.
- This slice makes the required native operations callable headlessly; it does not yet schedule or orchestrate the complete transcription/reframe pipeline. Full-pipeline scheduling/orchestration is subsequent work.
- Force Stop, OEM background restrictions, physical ARM64 real media, notification/cancellation behavior and final output acceptance remain separate device gates.

## CI acceptance

Accepted on `2dbb963ee24b3f3101e8ed1688bf4bd74d36dd62`: Android [#47955635395](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635395), Root CI [#47955635330](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635330) and Branch Policy [#47955635432](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635432) succeeded. Android passed Format, strict Analyze, **353/353 Flutter tests**, ARM64 debug build, Media3/preview-export emulator parity, WorkManager discovery and headless media bridge integration, ARM64-only/native-library verification and APK upload. See the 2026-12-08 acceptance record below.

Production release signing remains unavailable unless approved keystore secrets and certificate-continuity inputs are configured. A successful debug APK is not a signed production release.


## CI failure diagnosis and correction — 2026-12-06

Android run #685 passed Flutter format, strict analysis and the complete Flutter test suite, but failed while compiling the new native plugin. Gradle reported that `compileDebugJavaWithJavac` targeted JVM 11 while `compileDebugKotlin` defaulted to JVM 25. This is a plugin Gradle configuration issue, not a Dart test failure or media algorithm failure.

Correction: explicitly set both Java `sourceCompatibility` and `targetCompatibility` to `JavaVersion.VERSION_11`, and set the plugin Kotlin `jvmTarget` to `11`. The change is scoped to the local bridge plugin and aligns it with the generated application module. The corrected build and subsequent emulator/headless integration gates must pass before Phase 8 accepts this bridge.


## AGP 9 follow-up diagnosis and correction — 2026-12-06

The next Android build no longer reported the Java 11 / Kotlin 25 target mismatch. It instead failed during Gradle Kotlin DSL script compilation because AGP 9 deprecates the legacy `Project.android { }` helper and `android.kotlinOptions { }`, while the module still applied `org.jetbrains.kotlin.android` despite AGP 9 built-in Kotlin being enabled by default.

Correction: remove the legacy Kotlin Android plugin, configure the public `com.android.build.api.dsl.LibraryExtension` through `extensions.configure<LibraryExtension> { }`, and keep Java `sourceCompatibility` / `targetCompatibility` at 11. Under AGP 9 built-in Kotlin, Kotlin derives its JVM target from `android.compileOptions.targetCompatibility`; a separate deprecated `kotlinOptions` declaration is not required.

The new Gradle configuration awaits another Android build. Do not accept the bridge until the APK build, emulator parity, WorkManager headless registration and ARM64 library checks all pass.


## Explicit built-in Kotlin target correction — 2026-12-06

Android #687 confirms the legacy DSL problem is gone, but the module's built-in Kotlin compile task still resolved to JVM 25 even though `LibraryExtension.compileOptions.targetCompatibility` is 11. The plugin now explicitly configures built-in Kotlin using `kotlin { compilerOptions { jvmTarget.set(JvmTarget.JVM_11) } }`, following the current Android/Kotlin compiler-options DSL. A fresh APK build is required to verify the Java and Kotlin tasks now agree.



## CI acceptance and failure correction — 2026-12-08

The headless media bridge slice is **ACCEPTED for automated CI/emulator coverage** on `main` SHA `2dbb963ee24b3f3101e8ed1688bf4bd74d36dd62`.

The diagnostic run [#47949913579](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47949913579) persisted the failing substage and exception. The failure occurred after the audio WAV had been extracted: the Dart visual-sample parser rejected nested `Map<Object?, Object?>` values returned by Android's `StandardMessageCodec`. The adapter was corrected to accept platform maps, require string keys, normalize to `Map<String, dynamic>` and then validate each sample. Two unit tests cover both the accepted dynamic-key map and rejection of a non-string key.

Final validation:
- Android [#47955635395](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635395): success; **353 Flutter tests**, strict analysis, ARM64 APK build, emulator preview/export tests, headless discovery and headless audio extraction/face-analysis integrations all passed.
- The WorkManager media bridge test reported: `WorkManager headless audio extraction and face-analysis integration test completed.`
- ABI check found only `arm64-v8a`, 10 unique native libraries and no duplicate basenames.
- Root CI [#47955635330](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635330): success.
- Branch Policy [#47955635432](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635432): success; `main` only.
- ARM64 debug APK: [artifact 16120419837](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47955635395/artifacts/16120419837), 63,843,979 bytes; ZIP SHA-256 `7bccaaa3755b9c4b0fbe18bacc01efc60d71c6c5334a5ef6411090aaec6870fa`.

This accepts the bridge implementation slice, **not Phase 8 as a whole**. Transcription/reframe workers can now access the native media operations headlessly, but full pipeline orchestration is still split between Review/pipeline callbacks and separate workers. One durable project-scoped coordinator with validated stage checkpoints, progress, cancellation, failure state and idempotent resume is the next engineering task.

The physical ARM64 media, process-death vs explicit Force Stop/relaunch, OEM restrictions, notifications/cancellation, sustained-load and real export/playback checklist remains `NOT RUN`. Production release signing and update-over-install remain unaccepted.


## Follow-up — project-scoped pre-render coordinator accepted (2026-12-08)

The coordinator that this report previously listed as the next engineering item has now been implemented and directly exercised on the Android emulator. See [the dedicated coordinator acceptance record](PHASE-08-PRE-RENDER-WORKMANAGER-COORDINATOR-2026-12-08.md) and the updated [Phase 8 pipeline report](08-end-to-end-pipeline-and-export.md).

- Android [#48095877264](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877264) — **success**, 358/358 Flutter tests, Format, strict Analyze, ARM64 build and emulator integrations.
- The test `processing_pipeline_workmanager_test.dart` executed the actual `ProcessingPipelineWorkScheduler` through the headless WorkManager dispatcher and passed source inspection, the valid pre-seeded transcription checkpoint, discovery, reframe, durable artifacts/receipt, four stage fingerprints and the prepared handoff.
- The test uses a deterministic fixture transcript to isolate orchestration. It does not execute a fresh Whisper/Deepgram inference request or validate speech quality.
- The native render worker remains separate; Review still continues the caption/export pipeline after the prepared handoff. The full import-to-MP4 task is not yet one continuous process-independent worker.
- Root CI [#48095877133](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877133) and Branch Policy [#48095877110](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877110) passed. Release workflow [#48095877463](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48095877463) was skipped; no production-signed APK was created.

**Next:** prove idempotent replay/checkpoint reuse, then make the prepared-to-caption/export continuation recoverable after ordinary process death. Force Stop and physical ARM64/OEM/notification/media tests remain distinct NOT-RUN gates.
