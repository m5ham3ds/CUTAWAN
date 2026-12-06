# Phase 8 — Android media bridge and headless registration

**Date:** 2026-12-06  
**Repository:** `m5ham3ds/CUTAWAN`  
**Branch policy:** `main` only  
**Starting HEAD:** `9d26c938aea1369b1af54aeb28e7da5010b2e3c7`  
**Status:** Media bridge implementation is committed; the first Android build exposed a Java/Kotlin bytecode-target mismatch, now corrected in a follow-up commit awaiting CI verification.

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

Pending on the latest `main` commit: Flutter format, strict analysis and unit tests; ARM64 debug APK build; Media3 emulator parity; explicit WorkManager headless integration on `emulator-5554`; ARM64 ABI/native-library verification; Root CI; and Branch Policy.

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
