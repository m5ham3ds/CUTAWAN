# CUTAWAN Mobile — canonical phase register

**Last synchronized:** 2026-12-10  
**Repository:** `m5ham3ds/CUTAWAN`  
**Authoritative branch:** `main` only  
**Current mobile app-code SHA:** `45d6d2e8d4b8569950edf8a162d9d1b45b8ec8e5`

This is the current source of truth for the ten-phase CUTAWAN Mobile plan. The active product target is the native Flutter Android app in `mobile/flutter_app/`. The repository also contains a legacy/reference Electron desktop application; the repository's `AGENTS.md` says not to treat that desktop tree as the mobile product or modify it as part of mobile work. Historical implementation notes remain intact; the current register and newest dated records supersede older status snapshots.

## Current repository and CI status — 2026-12-10

| Check | Current verified result |
|---|---|
| Repository / branch | `main` only; latest documentation head is `880a02de23d945b38e68e8373d2f62a0871af421`; latest app-code/build SHA remains `45d6d2e8d4b8569950edf8a162d9d1b45b8ec8e5`. |
| Android [#729](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233) | **Success** on the current SHA. Format, strict Analyze, Flutter tests, ARM64 debug APK build, Media3 parity, WorkManager discovery/media bridge, ordinary process-death recovery and explicit Force Stop/manual-relaunch recovery all passed. |
| Root CI [#828](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48580081275) | **Success** on the latest documentation head: checks, offline media pipeline, Xvfb UI smoke and packaged Apple Silicon inference/export all passed. |
| Branch Policy [#478](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48580081419) | **Success** on the latest documentation head; verified `main` is the only branch. |
| Release [#815](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606165) | Skipped as expected. No signed production release was requested or published. |
| ARM64 debug APK | [Artifact 16360803784](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233/artifacts/16360803784), 63,889,760 bytes; exactly `arm64-v8a`, 10 unique native libraries and no duplicate basenames. This is a debug CI artifact, not a production-signed release. |
| Flutter coverage | [Artifact 16359474653](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48457606233/artifacts/16359474653). |
| Production signing / update safety | **Not accepted.** No owner-controlled release keystore and approved certificate fingerprint were supplied; update-over-install has not been proven. Never uninstall an app containing local projects or credentials as a signing workaround. |

The automated end-to-end WorkManager execution, completed-run idempotent reuse, ordinary process-death recovery and Force Stop/manual-relaunch recovery are recorded in [the December 10 lifecycle acceptance report](PHASE-08-END-TO-END-WORKMANAGER-RECOVERY-2026-12-10.md) and [the Phase 8 pipeline update](08-end-to-end-pipeline-and-export.md). The December 8 coordinator report remains a historical implementation snapshot. Emulator results close automated lifecycle gates only; Phase 8 and its physical-device checklist remain open.

The documentation-only head `880a02d` was also checked by Root CI #828 and Branch Policy #478; both passed. The app-code path has not changed since Android #729 on `45d6d2e`, so that ARM64/emulator result remains the current Android build evidence. Earlier Root CI runs #824–#826 had their Apple Silicon packaging job cancelled by overlapping newer pushes; their other executed jobs passed, and the complete later runs #827 and #828 both passed.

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
| [7](07-ai-providers-and-secure-credentials.md) | Multi-provider AI, persistent model library and task capability controls | OpenAI, Gemini, Hugging Face and OpenAI-compatible text adapters; secure credentials and explicit text/audio consent; separate transcription/annotation preferences; Deepgram word-timed STT; credential-free public discovery; durable local model metadata independent of API keys; visible category filters; normalized modality metadata where supplied; successful text-test proof and fail-closed text annotation routing | Android #676 on `4475e6c` passed 340 Flutter tests and the WorkManager discovery integration; current Android #680 is verifying the new code. Real provider-account/billing, Arabic quality and physical Keystore lifecycle remain open. Model metadata is not proof of account entitlement. Image/video categories are cataloguing only: no dedicated image/video execution adapters are implemented. |
| [8](08-end-to-end-pipeline-and-export.md) | Processing pipeline and verified export | One project-scoped WorkManager request now executes inspection, transcription stage work, candidate discovery, reframe analysis, caption generation and export; native Media3 rendering uses its durable worker and completion receipt. Android #729 passed separate emulator tests for ordinary app-process death and explicit Force Stop followed by manual relaunch. Recovery verified one fully decoded export, preserved record/checkpoints/sidecars and idempotent replay (`newlyRenderedCount=0`, `reusedCount=1`) without duplicating the MP4. | Physical ARM64 real-media playback/decode, fresh transcription accuracy, RTL/crop continuity, notification/cancellation, OEM background limits, physical re-render/cleanup and signing/update-over-install remain open. Emulator fixture transcript is pre-seeded; it is not field acceptance. |
| [9](09-professional-mobile-ui.md) | Professional mobile UI and editor workflows | Dashboard, Create, Jobs, Review, Clip Editor, Caption Studio, Settings, Models and Diagnostics; filmstrip, source-time focus keyframes, sequence composition and visual dip-to-black; responsive/RTL/golden/focus/landscape widget coverage; eight-scenario preview/export parity matrix accepted on emulator | Physical handset visual/accessibility checks remain open. Transition is visual-only (no audio crossfade/full multitrack audio mix); preview animation catalogue is broader than verified native export behavior; real export playback and OEM layout need field evidence |
| [10](10-physical-device-acceptance.md) | Physical-device, security, quality and performance acceptance | Diagnostics snapshot, privacy-filtered versioned field-evidence template, bounded Arabic/English WER/word-time evaluator and candidate/human-selection evaluator are implemented | Preparation only: no confirmed handset report, hash-locked real-media corpus, human-reviewed references/gold moments, physical WER/timing/candidate/crop metrics, sustained PSS/battery/thermal figures, process/SAF/Keystore/consent evidence or reviewer sign-off |

## Current interpretation

- **Phases 1–7:** Core code paths and automated regression coverage exist. They should be described as implementation delivered / automated checks present, not as fully accepted; real-device, provider-account, speech-quality and privacy-security checks remain.
- **Phase 7 Model Center:** The 2026-12-03 implementation adds a credential-independent durable local model library, visible category filters, input/output modality summaries, partial-refresh preservation and task-aware text annotation safeguards. Review requires a saved model with a successful text completion test. Android #667 passed Format, strict analysis, **336/336 Flutter tests**, ARM64 debug APK, Media3/preview-export tests, ARM64-only packaging and APK upload. Provider-account/billing and physical Keystore checks remain open. Image/video classifications do not mean image/video generation works; dedicated adapters are not implemented.
- **Phase 8:** The project-scoped WorkManager task now executes the full post-queue pipeline through caption generation and export, with native Media3 rendering and durable completion. Android #729 on `45d6d2e8d4b8569950edf8a162d9d1b45b8ec8e5` separately passed ordinary process-death and explicit Force Stop/manual-relaunch emulator recovery. The test verifies one full-decode-validated MP4, one stable export record, caption sidecars and all four checkpoints; a completed replay returns zero newly rendered / one reused, with corrected manifest counters and no duplicate. See [the December 10 lifecycle acceptance report](PHASE-08-END-TO-END-WORKMANAGER-RECOVERY-2026-12-10.md). The fixture uses a pre-seeded transcript, so fresh Whisper/Deepgram accuracy is not measured. **Phase 8 remains open** until physical ARM64 real-media, notifications/cancellation, OEM, background, cleanup and signing-safety evidence is recorded.
- **Phase 9:** The mobile screens/editor workflows and the measured emulator pixel-parity matrix are present. The accepted pixel matrix is limited to its eight scenarios and three timestamps each; it does not replace handset visual/accessibility/export playback checks.
- **Phase 10:** Tools to gather and score evidence exist, but they do not run the field tests, supply the reference corpus, set pass thresholds or approve results. Phase 10 acceptance remains blocked by its missing field evidence and Phase 8/9 prerequisites.
- The signing-continuity remediation scaffolding is now present: version `0.2.1+3`, a monotonic version policy, optional manual release signing from protected GitHub Secrets, approved-certificate matching, and signed-APK identity/ABI/native-library verification. No production-signed APK has been built because the owner-controlled keystore Secrets and approved certificate fingerprint are not supplied in this run. The original different-debug-signer evidence remains valid; the installed app's signer is unknown and update-over-install is still NOT ACCEPTED. Never recommend uninstalling an app containing local projects or credentials.
- The active plan still has **ten phases**. The user permitted Phase 10 preparation in parallel on 2026-11-27; that permission does not waive the physical Phase 8/9 prerequisites.

## Current next actions — in dependency order

1. **Phase 7 field/security acceptance:** exercise real provider accounts, consent separation, Arabic speech quality and Android Keystore lifecycle with human-confirmed evidence. The model library and task-compatibility gates are implemented; account access and physical security are not inferred from CI.
2. **Release safety:** resolve persistent Android signing identity and monotonically increasing versionCode; separate CI debug artifacts from distributable builds; prove update-over-install on a device while preserving local projects and settings.
3. **Phase 8 physical acceptance:** automated end-to-end WorkManager execution, idempotent replay and both emulator lifecycle tests are now accepted. The next gate is a safely installable, human-confirmed ARM64 handset session using real permitted media; record full decode/playback, fresh transcription quality, captions/crop, notifications/cancellation, OEM background behavior and per-clip cleanup. Keep the physical checklist `NOT RUN` until that evidence exists.
4. **Physical Phase 8/9 gates:** use a known, safely installable ARM64 build and a human-confirmed handset; record actual SAF/media, background/notifications, full MP4 decode/playback, RTL/LTR, keyboard/focus, large text, landscape/insets and OEM behavior. Do not fill physical evidence from emulator fixtures.
5. **Phase 7 field/security:** test real provider accounts and costs/quotas, separate cloud-text/audio consent, Android Keystore backup/restore/key rotation/revocation and Arabic speech word timing.
6. **Phase 10 quality:** create a licensed SHA-256-locked Arabic/English corpus, human-review word-level references and editorial gold moments, run both evaluators on physical-device results, and record measurements plus limitations. No pass thresholds are inferred by the tools.
7. Review and sign off every physical checklist with the matching build SHA and evidence. Do not mark Phase 8, 9 or 10 complete solely from a green CI run.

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
