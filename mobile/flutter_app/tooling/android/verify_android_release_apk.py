#!/usr/bin/env python3
"""Fail-closed checks for CUTAWAN Android release versioning and APK identity."""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path, PurePosixPath
from typing import Iterable

SCRIPT_DIR = Path(__file__).resolve().parent
PROJECT_DIR = SCRIPT_DIR.parents[1]
POLICY_PATH = SCRIPT_DIR / "release_version_policy.json"
PUBSPEC_PATH = PROJECT_DIR / "pubspec.yaml"


class VerificationError(RuntimeError):
    """Raised when a required release invariant is not satisfied."""


def load_policy(path: Path = POLICY_PATH) -> dict:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise VerificationError(f"Cannot read release version policy: {exc}") from exc
    required = {
        "applicationId",
        "lastKnownArtifactVersionCode",
        "expectedVersionName",
        "expectedVersionCode",
        "requiredAbi",
        "expectedNativeLibraryCount",
        "requiredNativeLibraries",
    }
    missing = sorted(required - data.keys())
    if missing:
        raise VerificationError(f"Release policy is missing fields: {missing}")
    if not isinstance(data["requiredNativeLibraries"], list) or not data["requiredNativeLibraries"]:
        raise VerificationError("requiredNativeLibraries must be a non-empty list")
    return data


def parse_pubspec_version(content: str) -> tuple[str, int]:
    match = re.search(r"(?m)^version:\s*([A-Za-z0-9.+-]+)\s*$", content)
    if not match:
        raise VerificationError("pubspec.yaml must contain one valid version field")
    value = match.group(1)
    version = re.fullmatch(r"(?P<name>[0-9]+(?:\.[0-9]+){1,3}(?:[-+][A-Za-z0-9.-]+)?)\+(?P<code>[0-9]+)", value)
    if not version:
        raise VerificationError(
            "Expected pubspec version in '<version-name>+<integer-version-code>' form"
        )
    return version.group("name"), int(version.group("code"))


def validate_version(version_name: str, version_code: int, policy: dict) -> None:
    previous = int(policy["lastKnownArtifactVersionCode"])
    expected_code = int(policy["expectedVersionCode"])
    expected_name = str(policy["expectedVersionName"])
    if version_code <= previous:
        raise VerificationError(
            f"Android versionCode {version_code} must be greater than last known artifact code {previous}"
        )
    if version_code != expected_code:
        raise VerificationError(
            f"pubspec versionCode {version_code} does not match policy {expected_code}"
        )
    if version_name != expected_name:
        raise VerificationError(
            f"pubspec versionName {version_name!r} does not match policy {expected_name!r}"
        )


def normalize_fingerprint(value: str) -> str:
    normalized = re.sub(r"[^0-9a-fA-F]", "", value).lower()
    if not re.fullmatch(r"[0-9a-f]{64}", normalized):
        raise VerificationError("Expected a SHA-256 certificate fingerprint (64 hex digits)")
    return normalized


def validate_native_entries(entries: Iterable[str], policy: dict) -> None:
    paths = [PurePosixPath(item) for item in entries]
    native = [
        path for path in paths
        if len(path.parts) >= 3 and path.parts[0] == "lib" and path.suffix == ".so"
    ]
    abis = {path.parts[1] for path in native}
    required_abi = str(policy["requiredAbi"])
    if abis != {required_abi}:
        raise VerificationError(f"Expected only ABI {required_abi}; found {sorted(abis)}")
    basenames = [path.name for path in native]
    duplicates = sorted({name for name in basenames if basenames.count(name) > 1})
    if duplicates:
        raise VerificationError(f"Duplicate native library basenames: {duplicates}")
    expected_count = int(policy["expectedNativeLibraryCount"])
    if len(native) != expected_count:
        raise VerificationError(
            f"Expected {expected_count} unique ARM64 native libraries; found {len(native)}"
        )
    missing = sorted(set(policy["requiredNativeLibraries"]) - set(basenames))
    if missing:
        raise VerificationError(f"Missing required native libraries: {missing}")


def find_android_tool(name: str) -> str:
    located = shutil.which(name)
    if located:
        return located
    roots = [os.environ.get("ANDROID_SDK_ROOT"), os.environ.get("ANDROID_HOME")]
    candidates: list[Path] = []
    for root in filter(None, roots):
        sdk = Path(root)
        candidates.extend((sdk / "build-tools").glob(f"*/{name}"))
        candidates.extend((sdk / "cmdline-tools").glob(f"*/bin/{name}"))
    for candidate in sorted(candidates, reverse=True):
        if candidate.is_file():
            return str(candidate)
    raise VerificationError(f"Android SDK tool {name!r} was not found on PATH or in the SDK")


def run_text(command: list[str]) -> str:
    try:
        result = subprocess.run(command, check=True, capture_output=True, text=True)
    except (OSError, subprocess.CalledProcessError) as exc:
        detail = getattr(exc, "stderr", "") or str(exc)
        raise VerificationError(f"Command failed ({command[0]}): {detail.strip()}") from exc
    return result.stdout.strip()


def inspect_manifest(apk: Path) -> tuple[str, str, int]:
    analyzer = find_android_tool("apkanalyzer")
    app_id = run_text([analyzer, "manifest", "application-id", str(apk)])
    version_name = run_text([analyzer, "manifest", "version-name", str(apk)])
    version_code_raw = run_text([analyzer, "manifest", "version-code", str(apk)])
    try:
        version_code = int(version_code_raw)
    except ValueError as exc:
        raise VerificationError(f"APK has an invalid versionCode: {version_code_raw!r}") from exc
    return app_id, version_name, version_code


def verify_apk(apk: Path, policy: dict, expected_fingerprint: str) -> None:
    if not apk.is_file():
        raise VerificationError(f"APK does not exist: {apk}")
    app_id, version_name, version_code = inspect_manifest(apk)
    if app_id != policy["applicationId"]:
        raise VerificationError(
            f"APK applicationId {app_id!r} does not match {policy['applicationId']!r}"
        )
    validate_version(version_name, version_code, policy)

    approved = normalize_fingerprint(expected_fingerprint)
    actual = inspect_signer_fingerprints(apk)
    if actual != {approved}:
        raise VerificationError(
            f"APK signer fingerprint mismatch: expected {approved}, found {sorted(actual)}"
        )

    try:
        with zipfile.ZipFile(apk) as archive:
            validate_native_entries(archive.namelist(), policy)
    except (OSError, zipfile.BadZipFile) as exc:
        raise VerificationError(f"Cannot inspect APK archive: {exc}") from exc

    print(
        "Verified signed ARM64 release APK: "
        f"applicationId={app_id}, version={version_name}+{version_code}, "
        f"certificateSHA256={approved}"
    )


def inspect_signer_fingerprints(apk: Path) -> set[str]:
    if not apk.is_file():
        raise VerificationError(f"APK does not exist: {apk}")
    signer_tool = find_android_tool("apksigner")
    signer_output = run_text([signer_tool, "verify", "--print-certs", str(apk)])
    matches = re.findall(
        r"certificate SHA-256 digest:\\s*([0-9a-fA-F: ]+)", signer_output, re.IGNORECASE
    )
    if not matches:
        raise VerificationError("apksigner did not report a signer SHA-256 certificate fingerprint")
    return {normalize_fingerprint(item) for item in matches}


def validate_upgrade_pair(
    baseline_app_id: str,
    baseline_version_code: int,
    baseline_signers: Iterable[str],
    candidate_app_id: str,
    candidate_version_code: int,
    candidate_signers: Iterable[str],
    policy: dict,
    expected_fingerprint: str,
) -> None:
    """Fail closed unless the baseline can be updated by this candidate."""
    expected_app_id = str(policy["applicationId"])
    if baseline_app_id != expected_app_id:
        raise VerificationError(
            f"Baseline applicationId {baseline_app_id!r} does not match {expected_app_id!r}"
        )
    if candidate_app_id != expected_app_id:
        raise VerificationError(
            f"Candidate applicationId {candidate_app_id!r} does not match {expected_app_id!r}"
        )
    if baseline_version_code <= 0:
        raise VerificationError("Baseline APK has an invalid non-positive versionCode")
    if candidate_version_code <= baseline_version_code:
        raise VerificationError(
            f"Candidate versionCode {candidate_version_code} must be greater than baseline versionCode {baseline_version_code}"
        )

    approved = normalize_fingerprint(expected_fingerprint)
    baseline_fingerprint_set = {normalize_fingerprint(value) for value in baseline_signers}
    candidate_fingerprint_set = {normalize_fingerprint(value) for value in candidate_signers}
    if baseline_fingerprint_set != {approved}:
        raise VerificationError(
            "Baseline APK signer does not match the approved production certificate: "
            f"expected {approved}, found {sorted(baseline_fingerprint_set)}"
        )
    if candidate_fingerprint_set != {approved}:
        raise VerificationError(
            "Candidate APK signer does not match the approved production certificate: "
            f"expected {approved}, found {sorted(candidate_fingerprint_set)}"
        )


def verify_upgrade_pair(
    baseline_apk: Path,
    candidate_apk: Path,
    policy: dict,
    expected_fingerprint: str,
) -> None:
    if not baseline_apk.is_file():
        raise VerificationError(f"Baseline APK does not exist: {baseline_apk}")
    if not candidate_apk.is_file():
        raise VerificationError(f"Candidate APK does not exist: {candidate_apk}")
    baseline_app_id, baseline_name, baseline_code = inspect_manifest(baseline_apk)
    candidate_app_id, candidate_name, candidate_code = inspect_manifest(candidate_apk)
    validate_upgrade_pair(
        baseline_app_id=baseline_app_id,
        baseline_version_code=baseline_code,
        baseline_signers=inspect_signer_fingerprints(baseline_apk),
        candidate_app_id=candidate_app_id,
        candidate_version_code=candidate_code,
        candidate_signers=inspect_signer_fingerprints(candidate_apk),
        policy=policy,
        expected_fingerprint=expected_fingerprint,
    )
    print(
        "Verified Android upgrade pair preflight: "
        f"{baseline_name}+{baseline_code} -> {candidate_name}+{candidate_code}; "
        f"applicationId={candidate_app_id}"
    )

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-only", action="store_true", help="validate pubspec version and policy only")
    parser.add_argument("--apk", type=Path, help="release APK to inspect")
    parser.add_argument(
        "--baseline-apk",
        type=Path,
        help="last accepted production APK; preflight-checks package, signer and increasing version code",
    )
    parser.add_argument(
        "--expected-cert-sha256",
        default=os.environ.get("CUTAWAN_ANDROID_SIGNING_CERT_SHA256", ""),
        help="approved signing certificate SHA-256 fingerprint",
    )
    args = parser.parse_args()

    try:
        policy = load_policy()
        content = PUBSPEC_PATH.read_text(encoding="utf-8")
        version_name, version_code = parse_pubspec_version(content)
        validate_version(version_name, version_code, policy)
        print(f"Verified source version policy: {version_name}+{version_code}")
        if args.source_only:
            if args.apk or args.baseline_apk:
                raise VerificationError("--source-only cannot be combined with APK arguments")
            return 0
        if not args.apk:
            raise VerificationError("Pass --apk for signed APK verification, or --source-only")
        if not args.expected_cert_sha256:
            raise VerificationError("Approved CUTAWAN_ANDROID_SIGNING_CERT_SHA256 is required")
        verify_apk(args.apk, policy, args.expected_cert_sha256)
        if args.baseline_apk:
            verify_upgrade_pair(
                args.baseline_apk,
                args.apk,
                policy,
                args.expected_cert_sha256,
            )
        return 0
    except (OSError, VerificationError) as exc:
        print(f"Android release verification failed: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
