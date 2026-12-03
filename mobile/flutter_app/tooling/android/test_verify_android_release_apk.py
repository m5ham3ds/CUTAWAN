from __future__ import annotations

import unittest

import verify_android_release_apk as verifier


POLICY = {
    "applicationId": "com.m5ham3ds.cutawan_mobile",
    "lastKnownArtifactVersionCode": 2,
    "expectedVersionName": "0.2.1",
    "expectedVersionCode": 3,
    "requiredAbi": "arm64-v8a",
    "expectedNativeLibraryCount": 6,
    "requiredNativeLibraries": ["libwhisper_flutter.so", "libggml-base.so"],
}


class AndroidReleasePolicyTests(unittest.TestCase):
    def test_parse_pubspec_version(self):
        self.assertEqual(
            verifier.parse_pubspec_version("name: cutawan_mobile\nversion: 0.2.1+3\n"),
            ("0.2.1", 3),
        )

    def test_parse_pubspec_version_rejects_missing_build_number(self):
        with self.assertRaises(verifier.VerificationError):
            verifier.parse_pubspec_version("version: 0.2.1\n")

    def test_current_policy_version_is_accepted(self):
        verifier.validate_version("0.2.1", 3, POLICY)

    def test_version_code_must_advance(self):
        with self.assertRaisesRegex(verifier.VerificationError, "greater than"):
            verifier.validate_version("0.2.1", 2, POLICY)

    def test_version_code_must_match_policy(self):
        with self.assertRaisesRegex(verifier.VerificationError, "does not match policy"):
            verifier.validate_version("0.2.1", 4, POLICY)

    def test_version_name_must_match_policy(self):
        with self.assertRaisesRegex(verifier.VerificationError, "does not match policy"):
            verifier.validate_version("0.2.2", 3, POLICY)

    def test_fingerprint_normalizes_colons_spaces_and_case(self):
        expected = "A1" * 32
        actual = ":".join(["A1"] * 32)
        self.assertEqual(verifier.normalize_fingerprint(actual), expected.lower())

    def test_fingerprint_rejects_wrong_length(self):
        with self.assertRaises(verifier.VerificationError):
            verifier.normalize_fingerprint("ab:cd")

    def test_arm64_library_set_is_accepted(self):
        names = [
            f"lib/arm64-v8a/lib{name}.so"
            for name in ("one", "two", "three", "four", "five", "six")
        ]
        names.extend(["lib/arm64-v8a/libwhisper_flutter.so", "lib/arm64-v8a/libggml-base.so"])
        test_policy = {**POLICY, "expectedNativeLibraryCount": len(names)}
        verifier.validate_native_entries(names, test_policy)

    def test_wrong_abi_is_rejected(self):
        names = [f"lib/armeabi-v7a/lib{i}.so" for i in range(6)]
        with self.assertRaisesRegex(verifier.VerificationError, "Expected only ABI"):
            verifier.validate_native_entries(names, POLICY)

    def test_duplicate_native_basename_is_rejected(self):
        names = [f"lib/arm64-v8a/lib{i}.so" for i in range(5)]
        names.extend(["lib/arm64-v8a/libsame.so", "lib/arm64-v8a/libsame.so"])
        with self.assertRaisesRegex(verifier.VerificationError, "Duplicate"):
            verifier.validate_native_entries(names, POLICY)

    def test_missing_required_library_is_rejected(self):
        names = [f"lib/arm64-v8a/lib{i}.so" for i in range(6)]
        with self.assertRaisesRegex(verifier.VerificationError, "Missing required"):
            verifier.validate_native_entries(names, POLICY)


if __name__ == "__main__":
    unittest.main()
