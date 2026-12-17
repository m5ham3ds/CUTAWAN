from __future__ import annotations

import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import mock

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


class AndroidSignerInspectionTests(unittest.TestCase):
    FINGERPRINT_ONE = ":".join(["01", "23", "45", "67"] * 16)
    FINGERPRINT_TWO = ":".join(["89", "ab", "cd", "ef"] * 16)

    def inspect_output(self, output: str) -> set[str]:
        with TemporaryDirectory() as temp_dir:
            apk = Path(temp_dir) / "candidate.apk"
            apk.write_bytes(b"test apk")
            with (
                mock.patch.object(verifier, "find_android_tool", return_value="apksigner"),
                mock.patch.object(verifier, "run_text", return_value=output) as run_text,
            ):
                result = verifier.inspect_signer_fingerprints(apk)
            run_text.assert_called_once_with(
                ["apksigner", "verify", "--print-certs", str(apk)]
            )
            return result

    def test_parses_real_apksigner_sha256_digest_format(self):
        output = (
            "Verifies\\n"
            "Verified using v1 scheme (JAR signing): true\\n"
            "Verified using v2 scheme (APK Signature Scheme v2): true\\n"
            "Signer #1 certificate SHA-256 digest: " + self.FINGERPRINT_ONE + "\\n"
        )
        self.assertEqual(
            self.inspect_output(output),
            {"01234567" * 8},
        )

    def test_parses_each_signer_reported_by_apksigner(self):
        output = (
            "Signer #1 certificate SHA-256 digest: " + self.FINGERPRINT_ONE + "\\n"
            "Signer #2 certificate SHA-256 digest: " + self.FINGERPRINT_TWO + "\\n"
        )
        self.assertEqual(
            self.inspect_output(output),
            {"01234567" * 8, "89abcdef" * 8},
        )

    def test_rejects_apksigner_output_without_sha256_digest(self):
        with self.assertRaisesRegex(
            verifier.VerificationError,
            "did not report a signer SHA-256",
        ):
            self.inspect_output("Verifies\\nVerified using v2 scheme: true\\n")


class AndroidUpgradePairTests(unittest.TestCase):
    APPROVED = "a1" * 32

    def validate_pair(self, **overrides):
        values = {
            "baseline_app_id": "com.m5ham3ds.cutawan_mobile",
            "baseline_version_code": 2,
            "baseline_signers": {self.APPROVED},
            "candidate_app_id": "com.m5ham3ds.cutawan_mobile",
            "candidate_version_code": 3,
            "candidate_signers": {self.APPROVED},
            "policy": POLICY,
            "expected_fingerprint": self.APPROVED,
        }
        values.update(overrides)
        verifier.validate_upgrade_pair(**values)

    def test_matching_package_signer_and_higher_version_pass(self):
        self.validate_pair()

    def test_baseline_application_id_must_match_product_identity(self):
        with self.assertRaisesRegex(verifier.VerificationError, "Baseline applicationId"):
            self.validate_pair(baseline_app_id="com.example.other")

    def test_candidate_application_id_must_match_product_identity(self):
        with self.assertRaisesRegex(verifier.VerificationError, "Candidate applicationId"):
            self.validate_pair(candidate_app_id="com.example.other")

    def test_candidate_version_code_must_be_strictly_higher(self):
        for candidate_code in (2, 1):
            with self.subTest(candidate_code=candidate_code):
                with self.assertRaisesRegex(verifier.VerificationError, "greater than baseline"):
                    self.validate_pair(candidate_version_code=candidate_code)

    def test_baseline_signer_must_match_approved_production_certificate(self):
        with self.assertRaisesRegex(verifier.VerificationError, "Baseline APK signer"):
            self.validate_pair(baseline_signers={"b2" * 32})

    def test_candidate_signer_must_match_approved_production_certificate(self):
        with self.assertRaisesRegex(verifier.VerificationError, "Candidate APK signer"):
            self.validate_pair(candidate_signers={"b2" * 32})

    def test_multiple_signers_are_rejected_without_explicit_rotation_support(self):
        with self.assertRaisesRegex(verifier.VerificationError, "Baseline APK signer"):
            self.validate_pair(baseline_signers={self.APPROVED, "b2" * 32})

    def test_fingerprint_set_normalization_applies_to_both_apks(self):
        colon_fingerprint = ":".join(["A1"] * 32)
        self.validate_pair(
            baseline_signers={colon_fingerprint},
            candidate_signers={colon_fingerprint},
        )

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
