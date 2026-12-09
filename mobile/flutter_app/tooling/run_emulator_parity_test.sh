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
  echo "WorkManager caption/export project pipeline failed; collecting worker and emulator diagnostics."
  adb -s emulator-5554 logcat -d -v threadtime | grep -E -i "WorkManager|WorkerWrapper|cutawan|AndroidRuntime|FATAL EXCEPTION|PlatformException|channel-error|ForegroundService|MediaCodec|MediaExtractor|processing.pipeline" | tail -n 320 || true
  adb -s emulator-5554 shell dumpsys jobscheduler | grep -A 8 -B 3 -i cutawan | tail -n 160 || true
  adb -s emulator-5554 shell dumpsys activity services | grep -A 8 -B 3 -i cutawan | tail -n 160 || true
  exit "$test_status"
fi
