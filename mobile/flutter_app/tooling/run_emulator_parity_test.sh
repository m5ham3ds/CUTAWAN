#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ANDROID_DIR="$PROJECT_DIR/android"
ARM64_APK="$PROJECT_DIR/build/app/outputs/flutter-apk/app-debug.apk"

cd "$ANDROID_DIR"
DEBUG_MANIFEST="$PROJECT_DIR/android/app/src/debug/AndroidManifest.xml"
MAIN_MANIFEST="$PROJECT_DIR/android/app/src/main/AndroidManifest.xml"
for manifest in "$MAIN_MANIFEST" "$DEBUG_MANIFEST"; do
  if [[ ! -f "$manifest" ]] || ! grep -q 'android.permission.INTERNET' "$manifest"; then
    echo "Android integration-test VM service requires INTERNET in $manifest." >&2
    exit 1
  fi
done
echo "Verified INTERNET permission in main and debug Android manifests."
./gradlew --no-daemon --stacktrace app:connectedDebugAndroidTest

if [[ ! -s "$ARM64_APK" ]]; then
  echo "Expected the ARM64 debug APK before emulator validation: $ARM64_APK" >&2
  exit 1
fi

ARM64_APK_BACKUP="$(mktemp)"
cp "$ARM64_APK" "$ARM64_APK_BACKUP"
restore_arm64_apk() {
  cp "$ARM64_APK_BACKUP" "$ARM64_APK"
  rm -f "$ARM64_APK_BACKUP"
}
trap restore_arm64_apk EXIT

python3 - <<'PY'
from pathlib import Path

kts = Path("app/build.gradle.kts")
groovy = Path("app/build.gradle")
if kts.is_file():
    path = kts
    old_filter = 'abiFilters.addAll(listOf("arm64-v8a"))'
    new_filter = 'abiFilters.addAll(listOf("x86_64"))'
elif groovy.is_file():
    path = groovy
    old_filter = "abiFilters.addAll(['arm64-v8a'])"
    new_filter = "abiFilters.addAll(['x86_64'])"
else:
    raise SystemExit("Generated Android app Gradle file is missing.")

source = path.read_text()
if source.count(old_filter) != 1:
    raise SystemExit(
        f"Expected one ARM64-only ABI filter in {path}; refusing an unverified test build."
    )
path.write_text(source.replace(old_filter, new_filter, 1))
if new_filter not in path.read_text():
    raise SystemExit("Could not configure the x86_64 emulator test ABI.")
print(f"Configured x86_64-only integration APK in {path}")
PY

EMULATOR_ABI="$(adb -s emulator-5554 shell getprop ro.product.cpu.abi | tr -d '\r')"
echo "Android emulator ABI: $EMULATOR_ABI"
if [[ "$EMULATOR_ABI" != "x86_64" ]]; then
  echo "Expected x86_64 emulator, got: $EMULATOR_ABI" >&2
  exit 1
fi

cd "$PROJECT_DIR"
if timeout 20m flutter test integration_test/clip_preview_export_parity_test.dart -d emulator-5554 --reporter expanded --dart-define=CUTAWAN_DISABLE_INTRO=true; then
  echo "Flutter preview/export pixel parity integration test command completed."
else
  test_status=$?
  echo "Flutter integration test failed; collecting emulator startup diagnostics."
  adb -s emulator-5554 logcat -d -v threadtime | grep -E -i "I/flutter|E/flutter|Dart VM service|VM Service|Observatory|SocketException|Permission denied|AndroidRuntime|FATAL EXCEPTION|UnsatisfiedLinkError|dlopen failed|libflutter|ActivityTaskManager|fatal signal|process.*died" | tail -n 220 || true
  adb -s emulator-5554 shell dumpsys activity activities | tail -n 100 || true
  exit "$test_status"
fi

if timeout 20m flutter test integration_test/clip_preview_export_parity_matrix_test.dart -d emulator-5554 --reporter expanded --dart-define=CUTAWAN_DISABLE_INTRO=true; then
  echo "Flutter preview/export parity matrix integration test command completed."
else
  test_status=$?
  echo "Flutter preview/export parity matrix failed; collecting emulator diagnostics."
  adb -s emulator-5554 logcat -d -v threadtime | grep -E -i "I/flutter|E/flutter|Dart VM service|VM Service|Observatory|SocketException|Permission denied|AndroidRuntime|FATAL EXCEPTION|UnsatisfiedLinkError|dlopen failed|libflutter|ActivityTaskManager|fatal signal|process.*died" | tail -n 220 || true
  adb -s emulator-5554 shell dumpsys activity activities | tail -n 100 || true
  exit "$test_status"
fi
if timeout 5m flutter test integration_test/processing_discovery_workmanager_test.dart -d emulator-5554 --reporter expanded --dart-define=CUTAWAN_DISABLE_INTRO=true; then
  echo "WorkManager discovery background-isolate integration test completed."
else
  test_status=$?
  echo "WorkManager discovery integration test failed; collecting worker and emulator diagnostics."
  adb -s emulator-5554 logcat -d -v threadtime | grep -E -i "WorkManager|WorkerWrapper|cutawan|AndroidRuntime|FATAL EXCEPTION|PlatformException|channel-error|ForegroundService|dataSync" | tail -n 260 || true
  adb -s emulator-5554 shell dumpsys jobscheduler | grep -A 8 -B 3 -i cutawan | tail -n 120 || true
  adb -s emulator-5554 shell dumpsys activity services | grep -A 8 -B 3 -i cutawan | tail -n 120 || true
  exit "$test_status"
fi

if timeout 5m flutter test integration_test/processing_media_bridge_workmanager_test.dart -d emulator-5554 --reporter expanded --dart-define=CUTAWAN_DISABLE_INTRO=true; then
  echo "WorkManager headless audio extraction and face-analysis integration test completed."
else
  test_status=$?
  echo "WorkManager headless media bridge operation test failed; collecting worker and emulator diagnostics."
  adb -s emulator-5554 logcat -d -v threadtime | grep -E -i "WorkManager|WorkerWrapper|cutawan|AndroidRuntime|FATAL EXCEPTION|PlatformException|channel-error|ForegroundService|MediaCodec|MediaExtractor" | tail -n 260 || true
  adb -s emulator-5554 shell dumpsys jobscheduler | grep -A 8 -B 3 -i cutawan | tail -n 120 || true
  exit "$test_status"
fi

if timeout 15m flutter test integration_test/processing_pipeline_workmanager_test.dart -d emulator-5554 --reporter expanded --dart-define=CUTAWAN_DISABLE_INTRO=true; then
  echo "WorkManager full caption/export project pipeline integration test completed."
else
  test_status=$?
  exit "$test_status"
fi

# Simulate abrupt app-process death while a real native Media3 WorkManager
# export is active. This is intentionally "am crash", not "am force-stop":
# Android's force-stop state is a separate Phase 8 acceptance case.
PROCESS_DEATH_LOG="$(mktemp)"
(
  timeout 180s flutter test integration_test/processing_pipeline_process_death_test.dart -d emulator-5554 --reporter expanded --dart-define=CUTAWAN_DISABLE_INTRO=true --dart-define=CUTAWAN_PROCESS_DEATH_TEST=true
) >"$PROCESS_DEATH_LOG" 2>&1 &
PROCESS_DEATH_TEST_PID=$!
PROCESS_DEATH_READY=0
for attempt in $(seq 1 180); do
  if adb -s emulator-5554 logcat -d -v threadtime | grep -Fq "CUTAWAN_PROCESS_DEATH_NATIVE_READY:"; then
    PROCESS_DEATH_READY=1
    break
  fi
  if ! kill -0 "$PROCESS_DEATH_TEST_PID" 2>/dev/null; then
    break
  fi
  sleep 1
done
if [[ "$PROCESS_DEATH_READY" != "1" ]]; then
  echo "Native Media3 process-death gate was not reached; refusing to claim process-death coverage." >&2
  cat "$PROCESS_DEATH_LOG" || true
  adb -s emulator-5554 logcat -d -v threadtime | grep -E -i "CutawanProcessDeath|WorkManager|WorkerWrapper|AndroidRuntime|FATAL EXCEPTION|Media3|MediaCodec|cutawan" | tail -n 260 || true
  kill "$PROCESS_DEATH_TEST_PID" 2>/dev/null || true
  wait "$PROCESS_DEATH_TEST_PID" 2>/dev/null || true
  rm -f "$PROCESS_DEATH_LOG"
  exit 1
fi

if ! adb -s emulator-5554 shell am crash com.m5ham3ds.cutawan_mobile; then
  echo "Android could not crash the CUTAWAN process for the process-death acceptance test." >&2
  cat "$PROCESS_DEATH_LOG" || true
  kill "$PROCESS_DEATH_TEST_PID" 2>/dev/null || true
  wait "$PROCESS_DEATH_TEST_PID" 2>/dev/null || true
  rm -f "$PROCESS_DEATH_LOG"
  exit 1
fi

# The first Flutter test loses its app VM because the app process was deliberately
# crashed. Reap only the host-side test command; Android app data and WorkManager
# records remain on the emulator for the recovery invocation below.
for attempt in $(seq 1 30); do
  if ! kill -0 "$PROCESS_DEATH_TEST_PID" 2>/dev/null; then break; fi
  sleep 1
done
if kill -0 "$PROCESS_DEATH_TEST_PID" 2>/dev/null; then
  kill "$PROCESS_DEATH_TEST_PID" 2>/dev/null || true
fi
wait "$PROCESS_DEATH_TEST_PID" 2>/dev/null || true

if timeout 15m flutter test integration_test/processing_pipeline_process_death_test.dart -d emulator-5554 --reporter expanded --dart-define=CUTAWAN_DISABLE_INTRO=true --dart-define=CUTAWAN_PROCESS_DEATH_TEST=true; then
  echo "WorkManager and Media3 recovered the same export after abrupt process death; the replay produced no duplicate."
else
  test_status=$?
  echo "Process-death recovery integration failed; collecting worker, completion-store and emulator diagnostics."
  cat "$PROCESS_DEATH_LOG" || true
  adb -s emulator-5554 logcat -d -v threadtime | grep -E -i "CutawanProcessDeath|WorkManager|WorkerWrapper|AndroidRuntime|FATAL EXCEPTION|Media3|MediaCodec|NativeRender|cutawan" | tail -n 360 || true
  adb -s emulator-5554 shell dumpsys jobscheduler | grep -A 8 -B 3 -i cutawan | tail -n 180 || true
  adb -s emulator-5554 shell dumpsys activity services | grep -A 8 -B 3 -i cutawan | tail -n 180 || true
  rm -f "$PROCESS_DEATH_LOG"
  exit "$test_status"
fi
rm -f "$PROCESS_DEATH_LOG"
  adb -s emulator-5554 logcat -d -v threadtime | grep -E -i "WorkManager|WorkerWrapper|cutawan|AndroidRuntime|FATAL EXCEPTION|PlatformException|channel-error|ForegroundService|MediaCodec|MediaExtractor|processing.pipeline" | tail -n 320 || true
  adb -s emulator-5554 shell dumpsys jobscheduler | grep -A 8 -B 3 -i cutawan | tail -n 160 || true
  adb -s emulator-5554 shell dumpsys activity services | grep -A 8 -B 3 -i cutawan | tail -n 160 || true
  exit "$test_status"
fi
