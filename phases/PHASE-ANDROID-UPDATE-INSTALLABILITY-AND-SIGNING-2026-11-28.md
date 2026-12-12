# Android Update Installability and Signing Continuity — 2026-11-28

## Status

**Original update incompatibility confirmed; release automation is implemented, but production update acceptance remains BLOCKED.**

This report records a verified incompatibility between two APK artifacts produced by the repository's current GitHub Actions workflow. It is a release/installation gate, not a completed fix. Do not mark update installation as accepted until the signing and versioning requirements below have been implemented and an upgrade-over-install test passes.

## Automation implementation update — 2026-12-03

The missing automation identified in the original report has now been added on `main`:

- `mobile/flutter_app/pubspec.yaml` is advanced to `0.2.1+3`; `release_version_policy.json` requires a versionCode above the last inspected artifacts (2) and pins the expected application ID, version and ARM64 native-library set.
- `verify_android_release_apk.py` and its unit tests validate source version policy and, for a signed candidate, APK application ID, version name/code, approved signer SHA-256, ARM64-only packaging, uniqueness/count of native libraries and required inference libraries.
- `generate_android_platform.sh` conditionally injects a persistent Gradle release-signing configuration from environment variables. No keystore or secret is stored in Git.
- The Android workflow has a manual `workflow_dispatch` input `build_signed_release` (default false). It requires the owner to configure GitHub Actions Secrets `CUTAWAN_ANDROID_KEYSTORE_BASE64`, `CUTAWAN_ANDROID_STORE_PASSWORD`, `CUTAWAN_ANDROID_KEY_ALIAS`, `CUTAWAN_ANDROID_KEY_PASSWORD`, and repository variable `CUTAWAN_ANDROID_SIGNING_CERT_SHA256`. It verifies the keystore fingerprint before building and verifies the APK fingerprint before uploading a signed-release artifact.

### Verification at this update

- Implementation commit: `1622f750bbc1700cfb769483dfe563e238b1ba14`; release-verifier regex correction: `6602ef840ba4a49b0364e16c3fcccdd811b9e3e6`.
- The corrected release-policy verifier step, Dart Format, strict analysis and Flutter tests have passed in Android [#670](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135897238) on source SHA `8094d29437071f13f0baee71fb956e9e71f5484f). The ARM64 debug APK build is still in progress; emulator/ABI/upload steps are not yet complete.
- Root CI [#759](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135897144) succeeded.
- Branch Policy [#409](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135896987) succeeded and confirmed `main` is the only branch.

### What is not yet solved

- The signed-release lane has **not** been executed: no owner-controlled keystore Secrets or approved certificate fingerprint were supplied for this run.
- No production-signed APK or update-over-install test has been produced.
- The installed handset's current signing-certificate fingerprint remains unknown. The historical debug APK fingerprints above remain different and cannot be treated as a persistent production signer.
- Even after a new keystore is configured, it can update the installed app only if its signer is compatible with that installed package (or a separately verified Android key-rotation lineage applies). Do not uninstall or clear app data to bypass this check.
- The fixed source version policy is for the next candidate `0.2.1+3`; after a production release is actually distributed, advance the policy's last-distributed and next-version values before another release.

The code scaffolding therefore closes the **missing automation configuration** subtask, but the **production update-release gate remains BLOCKED** until a persistent key is approved, a signed APK passes verification, and update-over-install/data-retention acceptance is demonstrated safely.

## User impact

A new CUTAWAN APK is expected to update the app already installed on the phone. Requiring the user to uninstall the old app first is unacceptable: Android removes the app's private data on uninstall, which can destroy local projects, settings, credentials, and other app-owned state. Reinstallation is not a valid update procedure or workaround for release acceptance.

## Repository and build evidence

- Repository: `m5ham3ds/CUTAWAN`
- Branch: `main` only
- Current source commit: `c5d0d8729dc08a1333a9616818bbb5b700b28fa8`
- Current Android workflow: [run 490 / run ID 46089582143](https://github.com/m5ham3ds/CUTAWAN/actions/runs/46089582143) — completed successfully.
- Current artifact: [`cutawan-mobile-arm64-debug`, artifact 15241001194](https://github.com/m5ham3ds/CUTAWAN/actions/runs/46089582143/artifacts/15241001194).
- Previous comparison artifact: [`cutawan-mobile-arm64-debug`, artifact 15231197350](https://github.com/m5ham3ds/CUTAWAN/actions/runs/46065622887/artifacts/15231197350), from source commit `716408d244b688f028bececf5f72b9e356cee8e0`.

Both artifacts were downloaded and the embedded `app-debug.apk` files were inspected. Their Android manifests report the same application identity and version:

| APK metadata | Previous artifact 15231197350 | Current artifact 15241001194 |
|---|---|---|
| Application ID | `com.m5ham3ds.cutawan_mobile` | `com.m5ham3ds.cutawan_mobile` |
| Version name | `0.2.0` | `0.2.0` |
| Version code | `2` | `2` |
| Build type | Debug (`debuggable=true`) | Debug (`debuggable=true`) |
| Signing certificate subject | `CN=Android Debug, O=Android, C=US` | `CN=Android Debug, O=Android, C=US` |
| Signing certificate SHA-256 | `b0ee238aec107aa86a33281dcbbf3339d0e4a843addd47352a3dd1813f9fa2d2` | `788da6f3c5b598e26f11637774d6d2b6e4a1067622f970e1c69909d88b4675a2` |

**The signing-certificate fingerprints do not match.** The two APKs therefore do not have the same Android signing identity. A package already installed with the previous certificate cannot be updated in place by the current APK under the same application ID; Android rejects an update signed by a different certificate (commonly reported as `INSTALL_FAILED_UPDATE_INCOMPATIBLE`). This is a concrete, artifact-level explanation for the reported need to uninstall before installing a newer build when the installed copy was signed by the earlier artifact's key.

The exact installation error shown by the user's handset was not captured in this investigation. The incompatibility between these two repository APKs is nevertheless directly verified from their signing certificates; a physical-device upgrade test is still required after remediation.

## Confirmed configuration gap

The current workflow at `.github/workflows/mobile-android.yml`:

1. Runs on a fresh `ubuntu-latest` hosted runner.
2. Generates the Android project during CI using `flutter create --platforms=android --org com.m5ham3ds --project-name cutawan_mobile .`.
3. Builds the distributable artifact using `flutter build apk --debug --target-platform android-arm64`.
4. Uploads that debug APK as `cutawan-mobile-arm64-debug`.

The Android project is generated instead of being retained as a checked-in, release-configured Android project. The generator `mobile/flutter_app/tooling/generate_android_platform.sh` contains no persistent release-keystore configuration or stable signing-certificate check. There is no repository-managed signing identity wired into this APK job. Consequently the default Android debug signing identity is not guaranteed to persist between clean hosted runners; the different certificate fingerprints above prove that it did not persist for the two compared artifacts.

The source `mobile/flutter_app/pubspec.yaml` currently declares `version: 0.2.0+2`. The built manifests confirm that both artifacts use version name `0.2.0` and version code `2`. This is a separate versioning defect/risk: the installed-version sequence is not advanced for new builds. A device with a higher installed version code may reject an older APK as a downgrade, and a release process must never ship a new update with an untracked or regressing version code. The equal version code is not the certificate mismatch demonstrated above; it must be fixed as an independent release requirement.

## Required remediation — mandatory acceptance criteria

All criteria below are required. A successful compile, unit-test suite, emulator smoke test, or APK upload alone does not satisfy this gate.

### 1. Preserve application identity

- Keep the production `applicationId` permanently set to `com.m5ham3ds.cutawan_mobile` for all update builds.
- Add a CI assertion that reads the built APK manifest and fails if the application ID changes unexpectedly.
- Do not create a separate `.debug` application ID for the artifact intended to update the installed production app.
- Preserve compatible minimum-SDK and ABI requirements; an ARM64-only build is acceptable for the stated ARM64 target, but ABI packaging is not a substitute for signing continuity.

### 2. Use one persistent production signing identity

- Stop distributing per-run debug-signed APKs as the normal user update.
- Create or select one durable Android upload/release keystore and use it for every production APK update.
- Store the keystore and passwords only in protected GitHub Actions secrets (for example, a base64-encoded keystore, store password, key alias, and key password). Reconstruct the keystore in the runner without printing secret values.
- Never commit the keystore, passwords, signing properties, or private key material to Git.
- Back up the keystore securely outside the repository. Losing it can permanently block ordinary updates signed with that identity.
- Add an explicit signing-certificate fingerprint verification step. CI must fail before artifact upload if the built APK certificate differs from the approved production fingerprint.
- Do not rotate the signing certificate casually. Any planned key rotation must use and verify Android's supported signing-key rotation/lineage process and be tested against the installed release.

### 3. Make version codes monotonically increase

- Replace the unchanged `0.2.0+2` release value with a controlled release-versioning policy.
- Every production update must have a version code strictly greater than the highest version code previously distributed to users.
- Keep the human-readable version name intentional and traceable to the release.
- Add a CI check that fails if the candidate version code is equal to or lower than the recorded latest production version code.
- Do not rely on an arbitrary CI run identifier unless it is proven to be a valid, bounded, monotonic Android version code for every release and rerun.

### 4. Prove update-over-install behavior

Add an automated Android emulator upgrade test to the release gate:

1. Install the last accepted production APK as the baseline.
2. Create and persist a non-sensitive app-owned test marker (and, where safe, a test project fixture).
3. Install the candidate APK over the existing package using update semantics (for example, `adb install -r candidate.apk`); do not uninstall, clear app data, or change the application ID.
4. Assert that installation succeeds, the package remains `com.m5ham3ds.cutawan_mobile`, the signing certificate is the approved certificate, and the candidate version code is higher.
5. Launch the updated app and verify that the persisted marker/project fixture remains present.
6. Retain the install output and test evidence as workflow artifacts. The test must fail the release if the old app must be removed first or app-owned data disappears.

The test must use a baseline artifact signed with the same production key as the candidate. Emulator success is an automated gate; final OEM/handset acceptance must still be recorded separately.

### 5. Separate CI validation APKs from user-distributable releases

- Debug APKs may remain available for internal diagnostics only when clearly labeled and never presented as the supported in-place update for the production app.
- The user-downloadable APK must be the consistently signed, version-incremented production artifact.
- Do not publish or upload a release artifact until package identity, signing identity, version monotonicity, ARM64 packaging, and upgrade-over-install checks all pass.

## Explicit non-causes / boundaries

- The ARM64-only packaging check does not explain a signature mismatch.
- The successful workflow conclusion only proves that the configured build and test steps completed; it does not prove that one APK can update another.
- The manifest's `android:allowBackup="false"` setting is not the cause of the APK signer mismatch. It is a separate app-data backup policy.
- Do not ask users to uninstall the previous app or clear its storage as a workaround.

## Current disposition

- **Artifact-level signing continuity: FAILED / confirmed.**
- **Application ID continuity between the two inspected APKs: PASSED.**
- **Version-code advancement: FAILED / not implemented (both inspected APKs are code 2).**
- **Automated update-over-install test: NOT IMPLEMENTED.**
- **Physical handset update acceptance: NOT RUN.**
- **Production update release gate: BLOCKED.**

This issue remains open until the mandatory remediation and tests above are implemented, reviewed, and evidenced. This documentation commit records and prioritizes the issue only; it does not modify the Android build configuration or claim the update problem is fixed.


## Upgrade-pair metadata and signer preflight — 2026-12-12

The release verifier now accepts an optional `--baseline-apk` alongside `--apk`. It reads both manifests and both APK signer certificates, then rejects an update pair unless:

- Both packages retain the approved application ID `com.m5ham3ds.cutawan_mobile`.
- The baseline and candidate both use exactly the owner-approved production SHA-256 certificate.
- The candidate version code is strictly greater than the baseline version code.
- Multiple or mismatched signer fingerprints are rejected. Key rotation is not implicitly accepted.

Eight new unit tests cover compatible pairs, changed package IDs, equal/decreasing version codes, wrong baseline/candidate signers, multiple signers and fingerprint normalization.

This is a **pre-install metadata/signature guard**, not the complete update acceptance test.

### Still blocked / not claimed

- The owner must supply the persistent keystore, passwords and approved certificate fingerprint.
- The APK that matches the app currently installed/distributed must be supplied as the baseline. The installed handset's signer is not inferred from a CI debug APK.
- The emulator `adb install -r` test with an app-owned persisted marker/project fixture has **not yet been implemented or run**.
- Physical handset update-over-install and local-data retention remain **NOT RUN**.

Do not upload a signed release or represent update continuity as accepted until the pair preflight and install/data-retention test run against the approved baseline.