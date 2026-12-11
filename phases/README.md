# CUTAWAN Mobile — canonical phase register

**Last synchronized:** 2026-12-11 (after Android #734 / Root CI #835 / Branch Policy #485)  
**Repository:** m5ham3ds/CUTAWAN  
**Authoritative branch:** main only  
**Verified application/test SHA:** 0738105f168356a67888d1a0e76ecd96ea3d7a7d  
**Note:** this is the code/build candidate validated below; this register-only commit does not change app code.

This is the current source of truth for the ten-phase CUTAWAN Mobile plan. The active product target is the native Flutter Android app in `mobile/flutter_app/`. The repository also contains a legacy/reference Electron desktop application; the repository's `AGENTS.md` says not to treat that desktop tree as the mobile product or modify it as part of mobile work. Historical implementation notes remain intact; the current register and newest dated records supersede older status snapshots.

## Current repository and CI status — 2026-12-11

| Check | Current verified result |
|---|---|
| Repository / branch | **main only.** Branch Policy [#485](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48633943816) succeeded on source SHA 0738105f168356a67888d1a0e76ecd96ea3d7a7d; the current branch listing contains only refs/heads/main. |
| Android [#734](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48633943720) | **Success** on 0738105f168356a67888d1a0e76ecd96ea3d7a7d. Format, strict Analyze, **375/375 Flutter tests**, ARM64 debug APK build, preview/export crop integration and all eight preview/export matrix scenarios passed. Headless WorkManager discovery, media bridge, caption/export, ordinary process-death recovery and explicit Force Stop/manual-relaunch recovery passed. |
| Root CI [#835](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48633943705) | **Success** on the same SHA. Checks/typecheck/lint/tests, offline FFmpeg/caption/render pipeline, Xvfb UI smoke and Apple Silicon packaged inference/export all passed. The Apple package checker confirmed both face detectors through the packaged inference child. |
| Branch Policy [#485](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48633943816) | **Success**; main is the only branch. |
| ARM64 debug APK | [Artifact 16451216900](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48633943720/artifacts/16451216900), **63,901,549 bytes**; archive SHA-256 02105e3e6841a1c0fb6e31826e5ad5ce80ae6768401a914c49b5ccd849fabcd6. Verified exactly arm64-v8a, **10 unique native libraries**, no duplicate basenames, and required GGML runtime libraries. Debug CI artifact only; not production-signed. |
| Flutter coverage | [Artifact 16448923839](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48633943720/artifacts/16448923839), **32,472 bytes**. |
| Root CI artifacts | [mac-package-check 16451864289](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48633943705/artifacts/16451864289), 1,249,983 bytes, SHA-256 572999a8fb08a6865163af45887baeb809ae88fc4e4189aeabb49daec0997c23; [smoke-screenshots 16449753032](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48633943705/artifacts/16449753032), 2,970,904 bytes. |
| Production signing / update safety | **Not accepted.** Signed production build and its verification/upload steps were skipped because owner-controlled keystore secrets and the approved certificate fingerprint are not configured. Do not update or uninstall an installed app as a workaround. |

Android #734's test fixtures and emulator integrations are automated evidence, not physical handset acceptance. The process-recovery tests use deterministic media and a pre-seeded transcript; they do not establish fresh speech accuracy, OEM background behavior or safe update-over-install. Phase 8 and Phase 9 physical checklists remain open.

## Historical CI snapshot — 2026-12-03 (superseded)

| Check | Current verified result |
|---|---|
| Application source / branch policy | Current app-code SHA `8094d29437071f13f0baee71fb956e9e71f5484f` is on `main`; branch-policy run [#409](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135896987) confirms `main` is the only branch |
| Android [#670](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135897238) | **In progress** on source SHA `8094d29437071f13f0baee71fb956e9e71f5484f`: release-version policy tests, Format, strict analysis and the Flutter test step passed; ARM64 APK compilation is active and emulator/ABI/upload steps have not completed. |
| Previous accepted Android [#667](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038) baseline | **Success** on `03fb80f`: 336/336 Flutter tests, ARM64 debug APK, Media3/preview-export emulator validation, 24/24 pixel comparisons, ARM64-only package and upload. This remains the last completed Android artifact until #670 finishes. |\n| Android #667 pixel checks | Preview/export integration check passed; the eight-scenario matrix passed **24/24 matched-timestamp comparisons**. Highest MAE was **14.07** and highest worst-patch mean **43.57**, within fixed limits (<24 / <48) |
| Android #667 packaging | Exactly `arm64-v8a`; 10 unique native libraries; no duplicate basenames; `libggml-cpu.so`, `libggml.so` and `libggml-base.so` verified |
| Android #667 APK | [Artifact 15674121106](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038/artifacts/15674121106), 63,544,060 bytes; ZIP SHA-256 `82098396cf9655baa806d71f400c6d6dada61b05839fac550472898322f97e89`; debug CI artifact, not a production-signed release |
| Flutter coverage #667 | [Artifact 15672128256](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038/artifacts/15672128256), 29,446 bytes; ZIP SHA-256 `2ccec62dfe9e65535e5f1cf42e565d1b49354f2472b99ad8ae6162606958c61b` |
| Root CI [#759](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135897144) | **Success**: typecheck, lint, tests, offline FFmpeg/caption/render pipeline, Xvfb UI smoke and packaged Apple Silicon inference/export checks |
| Branch Policy [#409](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47135896987) | **Success**: the workflow confirmed that `main` is the only branch |
| Release workflow | Skipped as expected; no release was requested or published |

The run records were checked at job and step level. The Actions workflows above are successful; the GitHub combined commit-status endpoint returned no status entries, so this register relies on the actual completed workflow runs rather than claiming a separate combined-status result.

**Important boundary:** Android #645 proves that the source formats, analyzes, passes its automated test suite and builds an ARM64 debug artifact, with the listed emulator assertions. It does not prove physical handset acceptance, live provider/account entitlement, production signing, or safe update-over-install.

## Phase matrix

| Phase | Scope | Current implementation state | Remaining acceptance / limitations |
|---|---|---|---|
| [1](01-android-foundation-and-arm64.md) | Native Android foundation and ARM64 | Native Flutter/Material 3 shell, route structure, shared UI, Arabic RTL/English LTR foundation and ARM64 CI/build path are implemented | Install/current-build identity, cold start, navigation, orientation, system bars/insets, keyboard and OEM behavior on a human-confirmed physical handset |
| [2](02-media-ingestion-and-project-lifecycle.md) | Media ingestion and project lifecycle | Local video import through Android picker/SAF, metadata inspection, guarded direct HTTP(S) video-file download, durable project/job/artifact records, cancellation and cleanup are implemented | Real third-party document-provider permission retention across process death/force-stop/relaunch; provider-specific URI behavior and real-network edge cases. Direct-file download is not a social-platform downloader and does not bypass DRM/authentication |
| [3](03-local-whisper-transcription.md) | Local Whisper transcription | User-installed/checksum-verified Whisper model, native audio extraction, bounded PCM handling, 16 kHz mono preparation, chunk planning/overlap policy and word-timed transcript contract are implemented | VAD-backed silence rejection is not accepted as complete; no human-reviewed Arabic/English physical WER/word-time results; long-file memory, speed, battery and thermal behavior need field measurement |
| [4](04-candidate-discovery-and-editorial-evidence.md) | Candidate discovery and editorial evidence | Deterministic word/sentence-time candidate generation, source/duration limits, evidence scoring from available speech/audio RMS/frame-change signals, deduplication and optional constrained Qwen/cloud annotation are implemented | Frame-change is not semantic scene understanding or active-speaker detection; real-media completeness/precision, boundary correctness, duplicate ratio and human keep/repair/reject outcomes remain unmeasured |
| [5](05-face-guided-reframing.md) | Face sampling and crop planning | Bounded face sampling, validated full-timeline reframe plans and native time-ranged crop/fit rendering are implemented | This is not proven active-speaker detection. Real-footage face retention, crop continuity across movement/cuts, difficult scenes and physical ARM64 performance remain unaccepted |
| [6](06-caption-studio-and-timed-preview.md) | Caption Studio and timed preview | Caption style catalogue, preview animation choices, saved preferences, RTL-aware layout and transcript-word-timed caption groups are implemented | Full live-video clock synchronization and full preview/native-export animation parity are not proven. Native MP4 export supports the explicitly verified modes (Static and Karaoke Fill); other preview effects must not be represented as exported effects until connected and verified |
| [7](07-ai-providers-and-secure-credentials.md) | Multi-provider AI, persistent model library and task capability controls | OpenAI, Gemini, Hugging Face and OpenAI-compatible text adapters; secure credentials and explicit text/audio consent; separate transcription/annotation preferences; Deepgram word-timed STT; credential-free public discovery; durable local model metadata independent of API keys; visible category filters; normalized modality metadata where supplied; successful text-test proof and fail-closed text annotation routing | The latest Android #734 suite passed 375/375 Flutter tests. Real provider-account/billing, Arabic quality and physical Keystore lifecycle remain open. Model metadata is not proof of account entitlement. Image/video categories are cataloguing only: no dedicated image/video execution adapters are implemented. |
| [8](08-end-to-end-pipeline-and-export.md) | Processing pipeline and verified export | One project-scoped WorkManager request executes inspection, transcription stage work, candidate discovery, reframe analysis, caption generation and export; native Media3 rendering uses durable worker/completion receipts. Android #734 passed the headless WorkManager media bridge, caption/export and separate ordinary process-death and Force Stop/manual-relaunch recovery integrations. | Physical ARM64 real-media playback/full decode, fresh transcription accuracy, notification/cancellation, OEM background limits, physical re-render/cleanup and signing/update-over-install remain open. Emulator fixtures and pre-seeded transcript are not field acceptance. |
| [9](09-professional-mobile-ui.md) | Professional mobile UI and editor workflows | Dashboard, Create, Jobs, Review, Clip Editor, Caption Studio, Settings, Models and Diagnostics; filmstrip, source-time focus keyframes, sequence composition and visual dip-to-black; responsive/RTL/golden/focus/landscape coverage. Android #734 passed the preview/export crop integration and all eight matrix scenarios. | Physical handset visual/accessibility checks remain open. Transition is visual-only (no audio crossfade/full multitrack audio mix); preview animation catalogue is broader than verified native export behavior; real export playback and OEM layout need field evidence. |
| [10](10-physical-device-acceptance.md) | Physical-device, security, quality and performance acceptance | Diagnostics snapshot, privacy-filtered versioned field-evidence template, bounded Arabic/English WER/word-time evaluator and candidate/human-selection evaluator are implemented | Preparation only: no confirmed handset report, hash-locked real-media corpus, human-reviewed references/gold moments, physical WER/timing/candidate/crop metrics, sustained PSS/battery/thermal figures, process/SAF/Keystore/consent evidence or reviewer sign-off |

## Current interpretation

- **Phases 1–7:** Core code paths and automated regression coverage exist. They are implementation-delivered slices, not fully accepted field releases; real-device, provider-account, Arabic speech-quality and privacy/security evidence remain.
- **Phase 7 Model Center:** Provider adapters, secure credential handling, explicit consent boundaries, task compatibility and durable local model metadata are implemented. Android #734 passed the current 375-test Flutter suite. Provider-account entitlement/billing, Arabic field quality and physical Android Keystore lifecycle remain unverified. Image/video categories do not mean image/video generation adapters are available.
- **Phase 8:** Android #734 passed the current Flutter suite, ARM64 packaging, Media3/WorkManager headless integrations and separate ordinary-process-death and Force Stop/manual-relaunch recovery. The tests use deterministic fixtures and a pre-seeded transcript. **Phase 8 remains open** until physical ARM64 real-media full decode/playback, fresh transcription quality, notification/cancellation, OEM/background behavior, cleanup and signing/update-safety evidence are recorded.
- **Phase 9:** Android #734 passed the current automated suite and eight preview/export matrix scenarios; previous focused-state golden images remain committed. **Phase 9 remains open** for physical handset visual/accessibility, hardware keyboard/focus, RTL/LTR, large text, landscape, system bars/insets/OEM behavior and real export playback.
- **Phase 10:** The diagnostics template, SHA-256 corpus manifest validator and transcript/candidate evaluators are implemented. Android #734's 375-test suite verifies the automated code; no real licensed corpus, human-reviewed reference transcripts/editorial gold moments or field measurements are present. Phase 10 acceptance remains gated by Phase 8/9 physical prerequisites.
- **Release safety:** Version policy, optional manual signing from protected GitHub Secrets, approved-certificate matching and signed-APK verification scaffolding are implemented. No production-signed APK has been built because the owner-controlled keystore secrets and approved certificate fingerprint have not been supplied. The installed app's signer is unknown; update-over-install is NOT ACCEPTED. Never recommend uninstalling an app containing local projects or credentials.
- The active roadmap still has **ten phases**. Phase 10 preparation was permitted in parallel on 2026-11-27; that permission does not waive the Phase 8/9 field prerequisites.

## Current next actions — in dependency order

1. **Release identity and safety:** owner must configure the persistent signing keystore and confirm its approved certificate fingerprint. Then produce and verify a signed ARM64 release and prove update-over-install without losing local projects/settings.
2. **Phase 8 physical acceptance:** on a human-confirmed ARM64 handset and a safely installable build, exercise permitted real media, full audio/video decode, fresh transcription, caption/crop accuracy, notifications/cancellation, background/OEM behavior and per-clip cleanup. Keep unperformed checks NOT RUN.
3. **Phase 9 physical acceptance:** verify RTL/LTR, large text, portrait/landscape, safe areas/system bars/cutouts, hardware-keyboard navigation and visible focus, editor playback and actual rendered export on the handset.
4. **Phase 7 field/security acceptance:** test real provider accounts and quotas, cloud-text/audio consent separation, Arabic word timing, and Android Keystore backup/restore/key rotation/revocation with recorded evidence.
5. **Phase 10 corpus quality:** supply a licensed SHA-256-locked Arabic/English corpus, human-review reference word timings and editorial gold moments, run both evaluators on physical-device results, and record metrics/limitations. No thresholds are inferred by the tooling.
6. Review and sign off each physical checklist against its matching build SHA. Do not mark Phase 8, 9 or 10 complete from green CI alone.

## Detailed phase documents

- [Phase 1 — Android foundation and ARM64](01-android-foundation-and-arm64.md)
- [Phase 2 — media ingestion and project lifecycle](02-media-ingestion-and-project-lifecycle.md)
- [Phase 3 — local Whisper transcription](03-local-whisper-transcription.md)
- [Phase 4 — candidate discovery and editorial evidence](04-candidate-discovery-and-editorial-evidence.md)
- [Phase 5 — face-guided reframing](05-face-guided-reframing.md)
- [Phase 6 — Caption Studio and timed preview](06-caption-studio-and-timed-preview.md)
- [Phase 7 — AI providers and secure credentials](07-ai-providers-and-secure-credentials.md)
- [Phase 8 — end-to-end pipeline and export](08-end-to-end-pipeline-and-export.md)
- [Phase 9 — professional mobile UI](09-professional-mobile-ui.md)
- [Phase 10 — physical-device acceptance](10-physical-device-acceptance.md)

### Detailed acceptance and implementation evidence

- [Phase 7 public catalogue and credential-separation record](PHASE-07-PUBLIC-MODEL-CATALOG-AND-CREDENTIAL-SEPARATION-2026-11-29.md)
- [Phase 7 durable model library and task capability record](PHASE-07-MODEL-LIBRARY-AND-TASK-CAPABILITIES-2026-12-03.md)
- [Phase 8 physical media/WorkManager checklist](PHASE-08-PHYSICAL-MEDIA-AND-WORKMANAGER-ACCEPTANCE-2026-11-26.md)
- [Phase 8 transcription and reframe stage-service extraction record](PHASE-08-TRANSCRIPTION-AND-REFRAME-STAGE-SERVICES-2026-12-04.md)
- [Phase 8 Android media bridge/headless WorkManager acceptance — 2026-12-08](PHASE-08-ANDROID-MEDIA-BRIDGE-2026-12-06.md)
- [Phase 8 project-scoped pre-render WorkManager coordinator — 2026-12-08](PHASE-08-PRE-RENDER-WORKMANAGER-COORDINATOR-2026-12-08.md)
- [Phase 8 WorkManager implementation record](PHASE-08-WORKMANAGER-BACKGROUND-RENDER-RECORD-2026-11-22.md)
- [Phase 9 physical handset checklist](PHASE-09-PHYSICAL-HANDSET-ACCEPTANCE-2026-11-26.md)
- [Phase 9 preview/export pixel-parity acceptance](PHASE-09-PREVIEW-EXPORT-PIXEL-PARITY-ACCEPTANCE-2026-11-26.md)
- [Phase 9 Clip Editor keyframes/transitions/preview geometry](PHASE-09-CLIP-EDITOR-THUMBNAILS-KEYFRAMES-TRANSITIONS-PREVIEW-GEOMETRY-2026-11-24.md)
- [Phase 10 Diagnostics implementation and field-evidence template](PHASE-10-DEVICE-DIAGNOSTICS-IMPLEMENTATION-RECORD-2026-11-21.md)
- [Phase 10 transcription WER/timing evaluator](PHASE-10-TRANSCRIPTION-EVALUATION-TOOL-2026-11-27.md)
- [Phase 10 candidate quality/human-selection evaluator](PHASE-10-CANDIDATE-EVALUATION-TOOL-2026-11-27.md)
- [Phase 3–4 detailed integration record](../docs/mobile/PHASES_3_4_INTEGRATION.md)
- [Phase 5–6 detailed integration record](../docs/mobile/PHASES_5_6_INTEGRATION.md)

## Global engineering constraints

1. The root Electron desktop app is legacy/reference for this mobile roadmap and must remain untouched unless the user explicitly requests desktop work.
2. Only `main` is allowed. Do not create, use or synchronize a secondary branch.
3. Never put an API key in source, assets, project JSON, logs, screenshots, analytics or GitHub Actions output.
4. Cloud calls require explicit user consent. Send only the minimum text/audio needed; do not upload source video by default.
5. Provider model discovery does not guarantee task compatibility, free use, quota, price or account access.
6. Local inference remains supported. Selecting a remote model must not silently uninstall or replace local models.
7. Failure of optional model annotation must preserve deterministic candidates and project artifacts.
8. Candidate IDs, timestamps, project IDs, source evidence and deterministic scores remain app-owned; LLM output is restricted to approved editorial text fields.
9. Export must not report success until the output exists and passes native validation, including full track decode.
10. Physical-device identity and field acceptance require human-confirmed, traceable evidence. Never infer them from CI, an emulator, mocks or a device fingerprint heuristic.

## History and supersession rule

The original sequence was Phases 1–3, then 4–5, then 6–7, then 8, then 9, then 10. Phase 10 preparation may run in parallel as explicitly permitted by the user, but its final acceptance remains dependent on the Phase 8/9 physical evidence. Historical records are retained; this register controls current phase status.
