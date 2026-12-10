> **Latest automated UI/focus acceptance — 2026-12-10:** Android [#730](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48599868588) passed **368/368 Flutter tests**, Format, strict Analyze, ARM64 debug build and the emulator integrations. This run added automated focused-state golden coverage for the Settings reduced-motion SwitchListTile and Models Center category FilterChip, each in light/RTL and dark/LTR. The workflow captured four images and committed them to main in 06535dfea1f0df922c6d3faedc2d5c5772b71d5c: focus-settings-reduce-motion-light-rtl.png, focus-settings-reduce-motion-dark-ltr.png, focus-models-filter-chip-light-rtl.png, and focus-models-filter-chip-dark-ltr.png. Root CI [#831](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48599869018) passed all four jobs; Branch Policy [#481](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48599869139) passed and current branch listing confirms main only. The APK is debug-only and unsigned for production; signing/update-over-install remains blocked. **Phase 9 remains IN PROGRESS:** CI/golden focus coverage does not replace actual handset review of Tab order, rendered focus visibility, RTL/LTR, large text, landscape, system bars/cutouts, OEM behavior and real export playback.

> **Current status correction — synchronized 2026-12-03:** Android [#667](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038) on source/build SHA `03fb80f94f5edd67ffc3c0b9d0e10e896d8b1c8d` passed Format, strict analysis, **336/336 Flutter tests**, ARM64 debug APK, Media3 emulator instrumentation and the eight-scenario preview/export matrix (**24/24** matched-timestamp comparisons). Maximum MAE was **14.07** and maximum worst sampled-patch mean **43.57**, within fixed <24/<48 limits. Exactly `arm64-v8a`, 10 unique native libraries and no duplicate basenames were verified. APK artifact [15674121106](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038/artifacts/15674121106), 63,544,060 bytes. This is emulator/CI evidence for measured cases only. **Phase 9 remains open** for physical ARM64 handset visual/accessibility, hardware keyboard/focus, actual system bars/insets/OEM behavior and real export playback. Audio crossfade/full multitrack mix are not implemented, and native caption export remains narrower than the Studio preview catalogue. The debug APK is not a safe update-over-install until the separate [signing-continuity blocker](PHASE-ANDROID-UPDATE-INSTALLABILITY-AND-SIGNING-2026-11-28.md) is fixed.
---

# Phase 9 — Native Flutter phone app redesign

## Non-negotiable target

This phase applies **only** to `mobile/flutter_app/`, the native Android application implemented in Flutter/Dart. Do not implement the redesign in Electron/React or reuse desktop-only UI code. The root desktop application is outside this phase.

## Objective

Deliver a complete, coherent, modern mobile creator studio. Rebuild the actual screen hierarchy and interactions, not just the theme colors. Preserve domain logic and repositories while replacing presentation with reusable, feature-scoped Flutter widgets.

## Target information architecture

- **Dashboard / Projects:** recent projects, real storage usage, processing overview, quick resume, create-project entry and a polished empty state.
- **Create:** local import, safe direct-video URL import, actual source metadata and preview, output profiles, clip duration/count, caption and speaker options, progressive disclosure for advanced settings.
- **Jobs:** active, queued, failed and completed tasks; real stage/progress, cancel, retry and resume actions bound to durable job records.
- **Review:** candidate preview, time range, score/rationale/provenance, keep/reject/reorder, inspect source and export state.
- **Clip Editor:** real video playback, timeline/filmstrip, draggable trim handles, crop/aspect ratio, manual focus/reframe and transitions. No fake editor controls.
- **Caption Studio:** real preset gallery, font and color controls, word timing, RTL/LTR preview and animated caption examples; persist selections to the project and export contract.
- **AI Center:** installed/downloadable local runtimes and models, provider selection, credentials in secure storage, remote model catalogue, privacy mode and explicit cloud consent.
- **Settings:** storage, performance, language, privacy, export defaults, accessibility, licenses and app diagnostics.

## Visual system

Create a distinct mobile-first design language rather than recoloring the current layout:
- Material 3 foundation with semantic color roles, typography scale, surfaces, gradients only where meaningful, spacing, radii, elevations and responsive breakpoints.
- Strong visual hierarchy, spacious editorial cards, meaningful iconography, polished empty/loading/error states and touch-friendly controls.
- Bottom navigation for top-level destinations and nested routes/sheets for editing and configuration.
- Distinct visual treatment for import, progress, review, editor and caption studio rather than repeating one generic card layout.
- Dark and light themes with system mode; check contrast and selection visibility.
- Arabic RTL and English LTR with correct text direction and mirrored navigation where appropriate.
- Motion: page transition, shared-axis or fade-through navigation, staggered list entrance, progress animation, button/selection feedback, bottom sheets, editor playhead/trim updates and real caption animation previews.
- Honor reduced-motion preferences and avoid motion that delays core actions.

## Open-source research and reuse

Research and evaluate open-source Flutter/Android projects before coding. Prefer components suitable for direct Flutter adaptation, such as video player/trim/timeline/caption editors and animation primitives. For each adopted component:
- Verify repository activity, Flutter/Dart compatibility, Android support and license.
- Reuse focused packages/components rather than copying entire applications.
- Record upstream repository, exact version or commit, license, files adapted and modifications in `mobile/flutter_app/THIRD_PARTY_UI_NOTICES.md`.
- Do not copy incompatible React/Electron UI into Flutter. Cross-platform repositories can be visual/interaction references only.
- Do not add a dependency without checking Android compatibility, maintenance and size impact.

## Architecture

Split `HomeShell` into feature-scoped screens and reusable widgets. Avoid a monolithic `part of` library as the long-term structure. Introduce explicit routing/navigation and clear state ownership. Keep service/repository calls outside presentational widgets where practical. All visible controls must be one of:
1. implemented and testable,
2. disabled with an honest reason and a path to resolve it, or
3. removed.

Preserve schema compatibility and existing project data. Never fabricate AI results or job completion.

## Acceptance tests

- Every primary CTA and interactive control asserts a real state change or service invocation.
- End-to-end navigation and back behavior without losing state.
- Golden/widget tests for dark/light, Arabic/English, RTL/LTR, 320dp and larger screens, landscape, keyboard insets, safe areas and large text.
- Semantics/accessibility labels, focus order and adequate tap targets.
- Test cancellation, failure, retry and process-recovery paths.
- Build ARM64 debug APK in CI. Run physical-device visual and workflow acceptance before declaring complete.

## Current status

The phase has delivered the workflow and responsive UI slices recorded below; the original target remains broader than any single widget-test pass. The phase is **still in progress**, but the early statement that the UI is only an initial shell is no longer an accurate summary of the repository's present state.

**Latest automated baseline:** Mobile Android run [45732357835](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45732357835), run 442, source SHA `846c53c6078691c8af5fe8fe9a07f60823d80ecc`, passed script validation, Flutter Format, strict analysis, **257/257 Flutter tests**, ARM64 debug APK build, Media3 instrumentation, the expanded preview/export pixel-parity matrix (**24/24 comparisons**), ARM64-only/native-library verification and APK upload.

- APK artifact [15078655021](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45732357835/artifacts/15078655021): **60,639,483 bytes**; archive digest `e46e015943ff4476b4f2ccde2c449894f8a1cc90a1c80bf8879c3716449e27ab`. The APK contains exactly `arm64-v8a`, **10 unique native libraries**, all required GGML runtime libraries and no duplicate native-library basenames.
- Coverage artifact [15076684301](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45732357835/artifacts/15076684301): **21,334 bytes**; digest `0e1c362a6ca2441790e86b51e701e2d3dee02e05bcc37cde672e03e70a90bba8`.
- Root CI [45732357805](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45732357805), run 495 — **success** across checks, offline pipeline, Xvfb UI smoke and Apple Silicon packaging.
- Branch Policy [45732357819](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45732357819), run 145 — **success**; `main` is the only branch.
- Root CI artifacts: `smoke-screenshots` [15077027847](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45732357805/artifacts/15077027847) and `mac-package-check` [15076967349](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45732357805/artifacts/15076967349).

The full record of Filmstrip thumbnails, source-time focus keyframes, per-clip black fades and preview crop-geometry correction is in [PHASE-09-CLIP-EDITOR-THUMBNAILS-KEYFRAMES-TRANSITIONS-PREVIEW-GEOMETRY-2026-11-24.md](PHASE-09-CLIP-EDITOR-THUMBNAILS-KEYFRAMES-TRANSITIONS-PREVIEW-GEOMETRY-2026-11-24.md).

**Remaining Phase 9 gates — after Android run 442:**

1. **Physical handset acceptance remains open.** Confirm real Android hardware Tab behavior and visible focus for buttons, text fields, ListTile, SwitchListTile and chips; inspect Arabic RTL/English LTR, enlarged text, portrait/landscape, status/navigation bars, gesture insets, cutouts and OEM behavior. Simulated widget insets, emulator tests and CI do not satisfy this gate.
2. **Editor scope now accepted for the measured automated slice.** Filmstrip thumbnails, source-time focus keyframes, per-clip visual fades, normalized crop alignment, sequence-level video dip-to-black and the documented eight-case/24-frame pixel matrix have automated evidence. The sequence transition is video-only: no audio crossfade or complete multitrack audio mix is claimed. The pixel matrix does not claim coverage of every caption animation, rotated-source class or real-media combination; those remain broader Phase 8/10 media acceptance work.

Android run 442 establishes emulator-level preview/export pixel parity only for the eight cases listed in the dated acceptance record. It does not establish physical-handset acceptance. Do not start Phase 10 until the Phase 9 handset gate is recorded, and do not treat Phase 8 physical-media/background requirements as accepted by CI.

## Clip Editor timeline, keyframes, fades and preview crop geometry — 2026-11-24

The dated acceptance record is [PHASE-09-CLIP-EDITOR-THUMBNAILS-KEYFRAMES-TRANSITIONS-PREVIEW-GEOMETRY-2026-11-24.md](PHASE-09-CLIP-EDITOR-THUMBNAILS-KEYFRAMES-TRANSITIONS-PREVIEW-GEOMETRY-2026-11-24.md). Filmstrip thumbnails, source-time keyframes, clip-local black fade-in/out, and preview crop-geometry alignment are now implemented and accepted by Android run 379 (228/228 tests, ARM64-only APK verification) and CI run 431. This does not establish pixel-measured preview/export parity or physical-device acceptance. True multi-track/sequence composition and clip-to-clip transitions remain open.

## Implementation update — 2026-11-21

A first product-facing redesign slice is delivered in Flutter:

- Five primary destinations: Dashboard, Create, Jobs, Review and Caption Studio.
- Dedicated Dashboard showing project counts/recent projects with working navigation.
- Dedicated Settings route linking to device diagnostics and AI/model/privacy settings.
- A source-backed Clip Editor with playback, source-time trim-range adjustment, title edits and output aspect-ratio changes saved to existing project/candidate contracts.
- Candidate timing is included in caption fingerprints. Changing aspect ratio does not rerun discovery and overwrite manually edited candidate ranges.
- Added tests for candidate trim updates, out-of-source range rejection, Dashboard-to-import navigation and Settings navigation.

**Historical gap snapshot (2026-11-21; superseded in part by later delivery records below):** feature-state extraction from the shared `part` library, filmstrip thumbnails, manual crop/focus keyframes and transitions, caption playback synchronization, exact preview/export parity, complete goldens, accessibility and keyboard/landscape checks, and physical-device acceptance were open at this point. Use the current status above and the later dated delivery records below for the present acceptance state. The centered-crop preview versus saved export reframe limitation remains a known product limitation unless separately resolved.


## Workflow-page implementation — Create and Review — 2026-11-21

This page-by-page delivery uses Ssemble as a **workflow reference only**. No visual skin, brand assets or layout were copied.

### Create page

- The creation interaction is split into source selection and project configuration.
- Source selection supports the Android file picker and the existing direct HTTP/HTTPS video downloader. The selected file is inspected and presented before continuing.
- Project settings are confirmed in a second step: requested clip count, duration mode/custom range, target aspect ratio, output resolution, captions and caption preset/animation.
- Project persistence occurs only after the explicit final create action. The saved project then opens Review.
- The implementation retains safe cleanup of uncommitted SAF grants and app-owned downloads; it does not delete a source referenced by another saved project.
- The former inactive speaker-tracking switch and obsolete “engines not connected” message were removed.
- Accepted Create commit: `4b91efb9ad587bd839b8ff44667a05fe18f4b189`.
- Create verification: Mobile Android run [44909044979](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44909044979), 142/142 Flutter tests, strict analysis, ARM64 build and native package checks passed. APK artifact ID: `14709735177`.

### Review page

- The project card is arranged in workflow order: verified source, analysis progress, discovered clips, and exported files.
- A single primary action starts/resumes the full pipeline. Its current stage and progress are displayed; state belongs to the project being processed.
- Per-stage reruns are under a collapsed manual-tools section rather than competing with the primary workflow.
- Transcript and framing evidence are collapsible. Arabic transcript text renders RTL and Latin transcript text renders LTR.
- Candidate cards show title, score, time range, duration and available rationale, with a direct action to open the existing Clip Editor.
- Export records remain visible with their full-decode validation result.
- Existing Whisper, discovery, Qwen annotation, framing, pipeline, checkpoint and Media3 export services were preserved. This was a presentation/orchestration pass, not a reimplementation of processing algorithms.
- Review status labels are deliberately compact on narrow viewports; detailed task-state copy remains in the Jobs page.
- A dedicated 320dp widget test verifies the staged workflow, manual-tools expansion and no layout exception. Existing empty-state and import/reopen/verify workflow tests were updated to the new labels/actions.
- Accepted Review commit: `cb0ca70b3bc6751b3c245ab576ff021593e20c92`.
- Review verification: Mobile Android run [44923605861](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44923605861), **143/143 Flutter tests passed**, format and `flutter analyze --fatal-infos` passed, ARM64 debug APK built, native package verification passed and APK upload succeeded.
- APK artifact: `cutawan-mobile-arm64-debug`, ID `14715326297`, size 59,041,250 bytes, archive SHA-256 `9e225ad372fcbdbd4f94456b03104ef2f8cd5a59def43013b1bfcac3dd731fb3`.
- ABI verification: exactly `arm64-v8a`; 10 unique native libraries, no duplicate basenames; `libggml-cpu.so`, `libggml.so` and `libggml-base.so` are present.
- Coverage artifact ID: `14715165727`. Root/desktop CI run [44923605965](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44923605965) passed separately.

### Remaining Phase 9 work and exact resume point

- Create and Review are accepted for this workflow slice. Do not repeat them without a regression.
- Review does not yet implement keep/reject/reorder controls. Candidate selection is via opening the Clip Editor.
- Export records are presented with validation status; a dedicated export gallery, share/download interaction and delivery management remain separate work.
- The broader Clip Editor still needs its page-by-page workflow pass (playback/trim, framing/crop, caption edit, save/return) and its narrow-width/accessibility tests.
- Filmstrip thumbnails, manual focus keyframes, transitions, pixel-exact preview/export parity, larger-text/landscape accessibility and physical-device visual acceptance remain open.
- **Next page:** Clip Editor only. Keep the current source-time trim/edit persistence and output invalidation contracts. Do not start Jobs or Caption Studio redesign as part of the Clip Editor pass.


## Clip Editor workflow delivery — 2026-11-21

- Rebuilt `clip_editor_page.dart` as a focused mobile editing flow: selected clip playback, bounded 500ms-minimum source-time trim, title edit, output-ratio selection, framing choices and caption controls.
- The preview uses the original media source and loops/pauses at the candidate boundaries. Supported source forms remain content URI, local file and HTTP/HTTPS video URLs.
- Added aspect choices for portrait 9:16, square 1:1, landscape 16:9 and original.
- Framing choices: automatic (existing analyzed reframe plan), full frame (fit) and manual static focus. Manual focus X/Y is saved per candidate in a separate versioned `clip_edit_<clipId>.json` artifact; the repository confirms the clip belongs to the selected project before writing.
- Caption controls: enable/disable, existing preset and animation identifiers, text/highlight colors, font family/scale, vertical position, uppercase/bold flags and a bounded timing offset. The timing shift is applied to source word times before they are clipped to the candidate window for SRT/ASS and render cues.
- Caption preview is built from saved transcript word timing and follows Arabic RTL / other-language LTR. The export pipeline resolves the same caption style fields and reads per-clip framing overrides. Clip and caption fingerprints include edit settings, preventing old validated exports from being accepted as current after edits.
- Save preserves the candidate ID, writes the modified candidate range/title, stores clip-local framing, saves project preferences and returns to Review. A new processing run is required to create the changed MP4.
- Added tests for override serialization/validation, manual crop aspect ratio and edge clamping, independent per-clip persistence, preference round-trip and subtitle timing offset.
- Final accepted app head: `3c0e7ee077364a980670982671b2c34676dc638a`. Preceding source fixes include repository persistence correction and strict analyzer cleanup; no Create or Review implementation was repeated.
- Mobile Android run [44944753374](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44944753374), run 253 — **success**: format passed, `flutter analyze --fatal-infos` passed, **150/150 Flutter tests passed**, ARM64 debug APK built, ABI check and duplicate-library verification passed, artifact uploaded.
- APK artifact [14723029272](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44944753374/artifacts/14723029272): 59,076,229 bytes; archive SHA-256 `a4e46370c6df2c29d2bc4fe7a6dbf48ad4f4e9edc43831e2f046931dad689f8f`. APK contains only `arm64-v8a`, 10 unique native libraries and no duplicate native basenames.
- Coverage artifact [14723970064](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44944753374/artifacts/14723970064): 15,719 bytes; archive SHA-256 `b9ea9364ffe609a0f9b88183df3ffb2b2d2becebf4174df0a8d2f693af02ed60`.
- Root/desktop CI [44944753329](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44944753329) — success.
- **Not yet complete:** no filmstrip thumbnails; manual focus is a static point, not keyframed; no transition or multitrack editing; preview crop/caption rendering is not pixel-identical to Media3 output; the animation catalogue is broader than the editor's verified visual preview/export parity; physical-device/long-video testing remains open. This page slice therefore remains accepted while broader Phase 9 and Phase 10 remain in progress.
- **Next page:** Caption Studio only. Do not repeat Create, Review or Clip Editor.


## Caption Studio workflow delivery — 2026-11-21

- Reworked `caption_studio_page.dart` into an explicit project-scoped workspace. The project selector reloads the selected project's preferences and saved transcript; save writes only to that project's record. A preference snapshot detects external changes when the page is not dirty.
- Retained the existing 12 caption style preset IDs and 10 motion preview IDs. Style controls include font family/scale, text/highlight/background colors, position, bold/uppercase, caption enablement and word timing offset.
- Split preview motion from MP4 export motion with nullable, backward-compatible `captionPreviewAnimationId` in `ClipPreferences`. The preview keeps the chosen effect on reopen, while export stores only the modes verified by the native MP4 renderer (`static`, `karaoke_fill`). Other effects remain preview-only and safely fall back to Static in MP4; the UI states this explicitly.
- Caption background is now carried through caption style resolution, ASS sidecar style and renderer fingerprint. Clip Editor preview resolves the same saved background preference.
- Timed transcript preview uses saved Whisper word timings and preserves Arabic RTL / other-language LTR. Caption timing offset is persisted and passed through the existing sidecar/export contract.
- Tests cover selected-project ownership and preference save, preview-vs-export motion separation, backwards compatibility of old preference JSON, custom caption background in ASS, updated timed preview and a 320dp RTL narrow viewport.
- Final accepted head: `e2d3c08e9f2d4559cd931f4b461607f6012a2a95`. Earlier test attempts exposed UI-test ordering/expectation issues and were corrected; do not resume from failed runs 44952913543, 44953293933 or 44953561180.
- Mobile Android run [44953830473](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44953830473), run number 257 — **success**: Dart format passed, `flutter analyze --fatal-infos` passed with no issues, **154/154 tests passed**, ARM64 debug APK built, ARM64-only ABI verification passed, duplicate native library check passed and APK uploaded.
- APK artifact [14727205792](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44953830473/artifacts/14727205792): 59,094,264 bytes; archive SHA-256 `366a66f02d012135b0bec933492642c6a487bdd9b1a7a532cd1978b5b5fb1adf`. It contains only `arm64-v8a`, 10 unique native libraries and no duplicate basenames.
- Coverage artifact [14726905907](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44953830473/artifacts/14726905907): 16,294 bytes; archive SHA-256 `13b8639dab36826fd00e3a20f61ef94ad8b2df28e167df63af4c8b66f21119f3`.
- Root/desktop CI [44953830478](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44953830478) — **success**. The packaging, Xvfb UI smoke, typecheck/lint/tests and offline video/caption pipeline jobs passed.
- **Known limits:** the preview animates transcript groups but is not synchronized with live video playback. Export supports only Static and Karaoke Fill; other effects are preview-only, not falsely claimed as rendered in MP4. Caption preview/native overlay parity and physical-device appearance still require visual acceptance.
- **Jobs workflow delivery — 2026-11-22**

- The Jobs screen is now the project/task control centre with status metrics and filters (all, active, completed, attention), search, persisted stage/progress, project identity, storage usage/refresh, open-review/resume routing, cancellation feedback and safe deletion.
- Running tasks cannot be deleted. This is an explicit UI guard; repository deletion is not presented as a way to stop an active render.
- The page uses the existing repository/job contract. It does not claim that rendering continues after Activity/process death, that notifications cancel a live render, or that per-clip retry already exists.
- Added widget coverage for state filters/search, narrow 320dp empty state, running-job cancellation, and active-job delete protection. Updated the import/reopen workflow test to assert the redesigned job status copy.
- Final accepted source head: `580879b5f29ffcbdbe1d2c06a2fc0136b19f180a`.
- Mobile Android run [44963196882](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44963196882), run 261 — **success**: format and strict analysis passed, **157/157 Flutter tests passed**, ARM64 debug APK built, ABI check passed (exactly `arm64-v8a`), 10 unique native libraries verified, APK uploaded.
- APK artifact [14730139932](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44963196882/artifacts/14730139932): 59,106,125 bytes; archive SHA-256 `1d88ab0a23253ed1fe44a0b2de88698baf8924bd8dcf27edc99400d8f888383e`.
- Coverage artifact [14730412759](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44963196882/artifacts/14730412759): 16,873 bytes.
- Root/desktop CI [44963196902](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44963196902), run 303 — **success** across all jobs.
- Jobs is accepted as a **UI workflow slice only**. Phase 8 still owns durable background rendering, process-death recovery of live render work, per-clip retry and output-management acceptance; no background capability is claimed from this page pass.

### Current continuation

The next engineering work returns to **Phase 8** before any further Phase 9 page expansion. Full MediaCodec decode and checkpoint-based deterministic resume are implemented, but live render sessions remain in `MainActivity` memory and are cancelled by `onDestroy`. Implement durable foreground rendering and render-session reconstruction (using WorkManager/foreground execution where supported), then add process-death, notification, cancellation and retry acceptance. Do not repeat Create, Review, Clip Editor, Caption Studio or the accepted Jobs UI slice.


## WorkManager integration and current continuation — 2026-11-22

The Jobs page's original UI-slice evidence is preserved above. The following later implementation supersedes its earlier statement that background rendering/notification cancellation did not exist:

- Project cancellation from Jobs now first persists the cancellation state, then invokes `cancelBackgroundRenderForProject` over the native method channel. Android cancels all WorkManager work tagged for that project, covering queued and running clips.
- WorkManager owns the long-running Media3 render with foreground notification progress and a notification cancellation intent. Durable completion state lets the Flutter pipeline adopt a render finished while the Flutter process was absent.
- The pipeline persists the export record and stage checkpoint before acknowledging the durable completion.
- Latest automated Android gate: run [44970800438](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44970800438), run 267, SHA `645d2d349ecc9fe916b02a219a3ce0139f22b64a` — **success**, **160/160 tests**, ARM64-only APK and 10 unique native libraries with no duplicates. APK artifact [14733448407](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44970800438/artifacts/14733448407).
- Root/desktop CI [44970800462](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44970800462), run 310 — success.

### Phase 9 next engineering slice

Jobs is complete and must not be repeated. Proceed with extracting the shared `HomeShell`/Dart `part of` implementation into feature-scoped screens and reusable components, introducing explicit navigation and clear feature state ownership. Keep the accepted Create, Review, Clip Editor, Caption Studio and Jobs interactions unchanged and protected by the existing workflow tests. Then address export gallery/delivery, semantics/accessibility, dark/light and Arabic RTL/English LTR golden coverage, narrow layouts, keyboard and landscape behavior.

Physical-device lifecycle, media quality, OEM background and preview/export parity gates are still open.

## Dashboard, Settings, Models and Diagnostics responsive slice — 2026-11-22

- The four-page presentation pass is recorded at source SHA `eabc20e3c7494a2030668bcac35a177881821e3b`.
- Dashboard and Settings use centered, max-width layouts, responsive spacing, readable wrapping, and adaptive metric/action cards. Models Center has a compact header and responsive model status/actions; real model integrity checks remain in the production path.
- Settings' appearance description correctly reflects the current system-controlled theme; no fake theme or reduced-motion toggle is presented. A 200%-text narrow-screen overflow caused by a trailing Chip was fixed before final acceptance.
- Diagnostics explicitly separates a baseline device snapshot and a one-install secure-storage canary from media/performance/physical acceptance. It sets `physicalMediaTestsExecuted=false`; media corpus, speech/candidate quality, full decode, sustained performance, process-death, SAF and end-to-end consent tests remain unexecuted/unverified.
- Automated acceptance: Android run [45043179789](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45043179789), run 296 — **success**, **183/183 tests**, Format and strict analysis passed, ARM64 APK built, exactly `arm64-v8a`, 10 unique native libraries and no duplicate basenames; artifact uploaded.
- APK artifact [14763285423](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45043179789/artifacts/14763285423): 60,020,680 bytes; archive SHA-256 `8954f75e5b9e81f611cc52c233b04067b5be81983113d7d14d0250b1c8200308`.
- Coverage artifact [14763115567](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45043179789/artifacts/14763115567): 17,699 bytes.
- Root/desktop CI [45043179788](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45043179788), run 341 — **success** across all required jobs.

### Exact next Phase 9 work

1. Connect Dashboard to the existing `HomeShell.storageUsageBytes` provider (currently passed to Jobs only) with explicit loading/error/unknown states and refresh behavior.
2. Make recent-project actions project-aware: resume/open the correct project workflow rather than sending every recent item to the same generic Review destination.
3. Implement Settings controls only for preferences that have a persisted source of truth; do not expose no-op switches.
4. Add page golden comparisons for light/dark, RTL/LTR and representative widths, then complete physical handset visual review.

Create, Review, Clip Editor, Caption Studio, Jobs, HomeShell extraction and export gallery/delivery remain accepted and must not be repeated.


## Dashboard, Settings and responsive follow-up — 2026-11-23

This record supersedes the older Dashboard/Settings items in the original next-slice checklist. Those items are now implemented and automated-gate accepted; do not repeat them.

- Dashboard reads `HomeShell.storageUsageBytes` and presents a storage card with loading, measured value, read failure and refresh states.
- A recent-project tap is project-aware: `HomeShell` passes the selected ID to `ReviewPage.initialProjectId`; Review places that project first and labels it as selected from Dashboard.
- Settings persists theme mode (`system/light/dark`) and reduced-motion preferences. The widget test verifies interactions with an in-memory store; `app_preferences_store_test.dart` separately verifies disk-backed round-trip and fallback behavior.
- Runs 304/305 timed out in the three Settings widget tests. Diagnostic run 309 showed each affected test stopped at `Directory.systemTemp.createTemp`; filesystem I/O was removed from widget tests without removing real disk-persistence coverage.
- Android run 311 exposed a separate layout issue: `RenderFlex overflowed by 77 pixels on the right` at 320dp/RTL/200% text. The AppBar title now ellipsizes and the appearance-row title uses `Expanded`.
- Android run [45086449500](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45086449500), run 312, SHA `5f0a352417e48a54b9d59b14811563743754f576`: **188/188 tests**, format, strict analysis, ARM64 APK, ABI verification and APK upload all passed.
- APK artifact [14779307711](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45086449500/artifacts/14779307711): 60,029,566 bytes; ZIP SHA-256 `cf48374bfe7020f6cfd7c666e6e9673ea50d9b47f39b2dbc2c925629797bebb4`.
- CI [45086449397](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45086449397), run 359: success.

**Current next Phase 9 slice:** page-level goldens for Dashboard/Settings/Models/Diagnostics, followed by page focus, keyboard, landscape and safe-area coverage. Physical handset UI review remains separate.


## Page-specific keyboard activation — 2026-11-23

- Added `test/page_keyboard_accessibility_test.dart` with one real keyboard action on each responsive page: Dashboard create-project, Settings diagnostics navigation, Models Center local-model recheck, and Device Diagnostics refresh.
- Each test requests focus on the actionable control, verifies that it becomes the primary focus, sends Enter, and asserts the resulting callback or service invocation. Credential/model checks and diagnostics collection are injected fakes; the suite performs no network request and no filesystem operation.
- These tests establish keyboard activation for the four selected actions. They do **not** establish the complete Tab traversal order or prove the visible focus indicator styling on every control; those remain open.
- Android run [45087696784](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45087696784), run 315, source SHA `e3fde4acc0f071f8eaf38e221031e0bd0644b004` — **success**: Format, `flutter analyze --fatal-infos`, **192/192 tests**, ARM64 debug APK, ABI/native-library validation and artifact upload all passed.
- APK artifact [14780067920](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45087696784/artifacts/14780067920): 60,028,683 bytes; ZIP SHA-256 `b316544128f52c01da425ad7db897248a0a2bbbc0bee06df42b9ddf97feb54d8`. Exactly `arm64-v8a`, 10 unique native libraries including GGML, no duplicate basenames.
- Coverage artifact [14780201541](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45087696784/artifacts/14780201541): 18,253 bytes; ZIP SHA-256 `17a35196f30ff45702bddd288e0a81179446a143afab4295047386f66b11e17e`.
- Desktop CI [45087696844](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45087696844), run 362 — **success** across checks, Xvfb UI smoke, offline FFmpeg/caption/render and Apple Silicon package validation.

**Current open Phase 9 work:** page goldens, complete Tab traversal/visible focus, landscape/safe-area, and physical handset visual acceptance. Phase 9 remains in progress.


## Responsive page golden baselines — 2026-11-23

- Added real Flutter-rendered golden PNG baselines for Dashboard, Settings, Models Center and Device Diagnostics. Each page has six variants covering 320/390/720dp, RTL/LTR, light/dark and large text on compact/regular layouts.
- One-time capture used `--update-goldens` only while the first baseline was absent. The runner uploaded the PNGs and committed 24 files to `main` in [commit 18c802456498ac7185d975f68a1d36505c7484da](https://github.com/m5ham3ds/CUTAWAN/commit/18c802456498ac7185d975f68a1d36505c7484da). Future runs leave the capture flag false.
- Capture run [45089102964](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45089102964), run 318 — **196/196 tests**, ARM64 APK and package validation passed. Golden artifact [14781020409](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45089102964/artifacts/14781020409): 676,053 bytes.
- Run [45089841288](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45089841288), run 319, then tested the committed images in normal mode (without `--update-goldens`) — **196/196 tests passed**.
- APK artifact [14780344052](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45089841288/artifacts/14780344052): 60,029,458 bytes; SHA-256 `7b0a49eae512ee4b163efdc38859d9ae71d606b543792b486582ad71c18ffcb0`; exactly `arm64-v8a`, 10 unique native libraries, GGML present, no duplicates.
- Coverage [14780842110](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45089841288/artifacts/14780842110): 18,306 bytes.
- CI [45089841836](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45089841836), run 366 — **success**.

**Remaining Phase 9 gates:** full Tab traversal/visible focus, per-page landscape/safe-area, and physical handset visual review. This golden slice is accepted; Phase 9 remains in progress.


## Natural Tab traversal and focused semantics — 2026-11-23

- Extended `test/page_keyboard_accessibility_test.dart` with four natural Tab traversal checks, one per page. The tests send Tab from the initial page focus state until the representative action reports `SemanticsFlag.isFocused`; they do not call `requestFocus()` for these paths.
- Dashboard: reach the Settings IconButton. Settings: reach the Android diagnostics ListTile. Models Center: reach the local-model refresh TextButton. Device Diagnostics: reach the refresh IconButton.
- Each test asserts Flutter has switched to traditional keyboard highlight mode and that the target semantic node exposes its focused state. Semantics handles are explicitly disposed.
- The first attempts were test-harness issues, not product regressions: `Focus.of` was queried on child widgets without a Focus ancestor, the Models target text was not the intended control, and Semantics handles were left active after early exceptions. The helper now checks the actual focused semantics node and uses stable page-action ancestors.
- Android run [45093466824](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45093466824), run 325, SHA `f4690770873e9362cab5e4c45f7d2649ad1c735f` — **success**: Format, strict analysis, **200/200 tests**, ARM64 APK, ABI-only and native-library duplicate checks, and APK upload all passed.
- APK artifact [14782207705](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45093466824/artifacts/14782207705): 60,027,476 bytes; SHA-256 `6947d92f8022ff3299098a8dab12aef70698fd8534ca941260db1e9e76c2e304`. Exactly `arm64-v8a`, 10 unique libraries, GGML present, no duplicate basenames.
- Coverage artifact [14782512316](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45093466824/artifacts/14782512316): 18,319 bytes; SHA-256 `ee958ac46288236376369faf22a874b9b2c82439cb4c754fc910e3f7093f994c`.
- Desktop CI [45093466603](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45093466603), run 372 — **success** across all required checks.

**Scope limit:** these assertions verify representative Tab reachability, Flutter's keyboard-highlight mode and focused semantics. They do not inventory every Tab stop or measure focus-ring visual contrast; those still require per-control review and physical-device inspection.

### Current remaining Phase 9 gates

- Per-page landscape and system-inset/safe-area checks at compact and wide sizes, with RTL/LTR and enlarged text.
- Full interactive-control Tab order inventory and visual focus-indicator contrast/pixel review.
- Physical handset visual/accessibility review on an actual ARM64 phone.


## Landscape layout and system-inset widget acceptance — 2026-11-23

- Added `test/page_landscape_safe_area_test.dart` with four page-level cases: Dashboard, Settings, Models Center and Device Diagnostics.
- Each page is exercised in two horizontal variants: 720×320 RTL/light/1.5× text with 28dp side, 12dp top and 20dp bottom insets; and 844×390 LTR/dark/1.0× text with 36dp side, 10dp top and 24dp bottom insets.
- The test harness applies the modeled insets to both `MediaQuery.padding` and `viewPadding`, wraps the page in `SafeArea`, and asserts the primary page scrollable and representative page actions remain inside the safe rectangle. All four page tests assert no Flutter exception/overflow.
- Two failed attempts were test-harness issues: theme constructors were placed inside a `const` list (corrected to `final`), and a lazy Settings list tile was accessed before it was built. The final Settings check validates the AppBar title and the settings-list viewport instead of dragging a lazy child in a short landscape window. No production layout code change was required.
- Android run [45096664414](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45096664414), run 330, SHA `91429dce5f4917b75072f54e6b79b231c17649e2` — **success**: Format, strict analysis, **204/204 tests**, ARM64 APK, ABI/native-library verification and upload all passed.
- APK artifact [14783514048](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45096664414/artifacts/14783514048): 60,028,674 bytes; SHA-256 `54b52d795659ac3f699344c63ad77c81ff21fdc60ccd5dbab76cb49e45f43023`. Exactly `arm64-v8a`, 10 unique native libraries including GGML, no duplicate basenames.
- Coverage artifact [14784045542](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45096664414/artifacts/14784045542): 18,526 bytes; SHA-256 `1d533fc46f7cd9241b5bc796f9765cea87a7ae7e069015a33e59e6348508e896`.
- Desktop CI [45096664356](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45096664356), run 377 — **success**.

**Scope limit:** system cutouts/navigation insets are simulated through widget-test MediaQuery values. This is automated layout evidence, not proof of real Android edge-to-edge/OEM handling or physical-device visual acceptance.

### Remaining Phase 9 gates

- Complete interactive-control Tab order inventory and visual focus-indicator contrast/pixel review.
- Physical ARM64 handset landscape/safe-area and visual/accessibility acceptance with actual system bars, gesture insets, cutouts and OEM behavior.


## Extended page-control Tab and focus-outline acceptance — 2026-11-23

- Extended `test/page_keyboard_accessibility_test.dart` so Device Diagnostics reaches the JSON-copy button after the refresh control, and Models Center reaches the removal action for each installed local model plus saved provider-key removal, save settings, fetch models and local-model recheck actions.
- The lazy ListView controls are first brought into the widget tree before their enclosing button finders are resolved; tests then follow the real Tab path and require focused semantics and Flutter's traditional keyboard highlight mode.
- Added `test/focus_indicator_contrast_test.dart`: in light and dark themes, focused IconButton/FilledButton/OutlinedButton/TextButton outlines are at least 2dp and at least 3:1 against the tested surface; focused TextField borders are at least 1.5dp and 3:1 against their input fill/surface.
- Scope limit: the theme test confirms that ListTile/SwitchListTile/chip focus overlays are configured, but it does not measure their final rasterized contrast. The test matrix reaches the listed targets in order; it is not yet a proof that every conditional/future control on every page has been exhaustively enumerated. Physical handset visibility remains unverified.
- Earlier failed attempts were test-harness defects: one local helper was referenced outside its scope, then lazy-list targets were resolved before the children were built. Both were corrected without changing application behavior.
- Mobile Android run [45209870754](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45209870754), run 359, source SHA `0835c19d00cf770c17fa48fd3e8252b2bf77e6a4` — **success**: Dart Format, `flutter analyze --fatal-infos`, **213/213 Flutter tests**, ARM64 debug APK, ABI/native-library checks and artifact upload all passed.
- APK artifact [14836142069](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45209870754/artifacts/14836142069): 60,024,888 bytes; archive SHA-256 `ead7c527999842a831d93a837c0e4a45853b42239fe33c950e01dd6119b2ce66`. The workflow verified exactly `arm64-v8a`, 10 unique native libraries, GGML runtime files present and no duplicate basenames.
- Coverage artifact [14835623220](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45209870754/artifacts/14835623220): 18,639 bytes; SHA-256 `8dff1bb3b1beebda56ce896290871fe1f2a4cdb97bb3653ef038f96de5e3ad93`.
- Root/desktop CI [45209870719](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45209870719), run 408, attempt 2 — **success** across checks, Xvfb, offline FFmpeg/caption/render and Apple Silicon packaging. The initial offline-pipeline job failed during `npm ci` with a transient `onnxruntime-node` network timeout; rerunning only that failed job succeeded, with no source or lockfile edits.
- Branch Policy [45209870742](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45209870742) — **success**; `main` is the only branch.

**Decision:** accept this automated test/focus-contract slice. Phase 9 remains in progress until the remaining conditional-control inventory, raster/visual focus review and actual ARM64 handset visual/accessibility checks are evidenced. Phase 10 must not be treated as accepted or complete from these CI results.


## Latest conditional provider-action keyboard gate — 2026-11-23

- The conditional Models Center action **اختبار النموذج فعلياً** is now exercised after the lazy provider list is scrolled into view and a fake gateway returns one model. The test enters the rendered button through natural Tab focus, sends Enter, and asserts exactly one fake gateway test call.
- The test uses an in-memory credential store, a test-only API key, explicit test consent and a fake `AiModelGateway`; it performs no network request and does not read real user credentials.
- The first failed attempts were test-harness issues, not product regressions: `DropdownButtonFormField`/button wrappers did not expose the semantics/finder shape the test assumed, and the provider controls are in a lazy `ListView`. The final test finds the rendered labels only after `scrollUntilVisible`, taps the already-covered model-fetch action, then tests the conditional model-test button with the composite-focus helper.
- Android run [45267350030](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45267350030), run 366, source SHA `8593354bdaf583178ad4d86c20c6767dcd1b4e0e` — **success**: Dart Format, `flutter analyze --fatal-infos`, **214/214 tests**, Coverage Upload, ARM64 debug APK build, ARM64-only ABI verification, 10 unique native libraries/no duplicate basenames, and APK upload all passed.
- APK artifact [14862589238](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45267350030/artifacts/14862589238): 60,026,013 bytes (artifact archive); SHA-256 `b3a222233501c9f3865cfe35ef48433cbeb83e8d9b3bfafded0b27e1b5f486b8`. Verified ABI: exactly `arm64-v8a`; GGML libraries `libggml-cpu.so`, `libggml.so`, `libggml-base.so` present.
- Coverage artifact [14862963339](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45267350030/artifacts/14862963339): 18,667 bytes; SHA-256 `ad150d6495a3b3985ef36609a8901f9620080afd9f2eaa7b7fbc12c3307f1e0b`.
- Desktop CI [45267349925](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45267349925), run 416 — **success** across checks, Xvfb UI smoke, offline FFmpeg/caption/render pipeline and Apple Silicon package verification.
- Branch Policy [45267349999](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45267349999), run 66 — **success**; `main` is the only branch.

**Decision:** accept this additional automated conditional-action slice. Phase 9 remains open only for the remaining exhaustive Tab-stop review and actual handset visual/accessibility acceptance. Do not start Phase 10 until those Phase 9 device gates have evidence.


## Current Tab target inventory and handset gate — 2026-11-24

- Review of `mobile/flutter_app/test/page_keyboard_accessibility_test.dart` confirms that `fullPageTabOrderTests()` is invoked from the test entry point and contributes to the 214-test Android suite.
- Dashboard target sequence covers Settings, create project, storage refresh, task/project navigation, review/edit, Models Center and the view-all action.
- Settings target sequence covers diagnostics and Models Center routes, system/light/dark theme choices, and the reduced-motion row.
- Models Center coverage includes local model install/removal actions, the segmented mode control, external-cloud consent, provider selection, API-key entry, save/delete, model fetch and local-model refresh. The conditional remote-model test action is separately reached through keyboard focus and activated with Enter using an in-memory credential store and fake gateway.
- Device Diagnostics coverage reaches refresh, opens technical details with Enter, and reaches JSON report copy.
- These tests verify reachability of the declared current page-control targets in the recorded sequence. They do not prove every possible platform/OS focus stop, hardware-keyboard behavior on Android, or visual focus pixel contrast on a physical device.
- The current focus goldens show representative page controls in light/RTL and dark/LTR. Theme assertions measure configured button/input outline widths and 3:1 contrast; ListTile/SwitchListTile/chip rasterized focus appearance is not measured by that unit test.
- Android run [45267350030](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45267350030), run 366, SHA `8593354bdaf583178ad4d86c20c6767dcd1b4e0e` — **success**, **214/214 tests**, strict analysis, ARM64-only APK verification and upload.

**Decision:** accept the automated page-level Tab target inventory as an implemented test slice. It closes the automated inventory item, not Phase 9 as a whole. The remaining Phase 9 work also includes the Clip Editor product gaps listed in the current status (filmstrip/timeline thumbnails, keyframed focus, transitions and preview/export parity), plus physical ARM64 handset verification of actual Tab behavior and rendered focus visibility/contrast, RTL, large text, landscape, system bars/cutouts and OEM behavior. Phase 10 must not start until these remaining gates have evidence.


## Phase 9 clip-sequence dip-to-black transition acceptance — 2026-11-25

- Added a validated sequence-level clip-to-clip dip-to-black transition, with visual fade-out on the outgoing clip and fade-in on the incoming clip. Transition metadata remains attached to the clip boundary; duration and adjacency constraints are validated before export.
- Media3 renders the fade on the final Composition timeline rather than on per-item timestamps. The composition overlay calculates opacity from each frame's presentation timestamp and clears its reusable CanvasOverlay bitmap with PorterDuff.Mode.CLEAR before drawing.
- The clear is required because Media3 CanvasOverlay caches and reuses its backing bitmap and Canvas between getBitmap() calls. Without clearing, a previous fully black frame remains painted over later frames even when the calculated fade opacity decreases.
- The transition is visual-only. It does not crossfade audio and does not implement a full multitrack audio mix.
- Android instrumentation uses a deterministic FFmpeg-generated 160×120, 15fps red-to-blue MP4 and samples five exported frames: before fade-out (200ms), during fade-out (866ms), at the join (1000ms), during fade-in (1133ms), and after the transition (1800ms). All five pixel assertions passed on the Android 15 emulator.
- Mobile Android run [45500607722](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45500607722), run 413, source SHA `1e7f26c71e9b84888eff2dc33bfa6c1315a8ea51` — success: format, strict analysis, 256/256 Flutter tests, ARM64 debug APK build, Media3 instrumentation test, ARM64-only/unique-native-library verification and APK upload all passed.
- APK artifact [14970744768](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45500607722/artifacts/14970744768): 60,128,793 bytes. The workflow verified exactly arm64-v8a, 10 unique native libraries, libggml-cpu.so, libggml.so and libggml-base.so, with no duplicate native-library basenames.
- Coverage artifact [14971206974](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45500607722/artifacts/14971206974): 21,369 bytes.
- Desktop CI [45500607475](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45500607475), run 465 — success across checks, Xvfb UI smoke, offline FFmpeg/caption/render pipeline and Apple Silicon packaging.
- Branch Policy [45500607649](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45500607649), run 115 — success; main is the only branch.

**Decision:** accept the automated clip-sequence transition slice. Phase 9 remains in progress; physical ARM64 handset review is still not evidenced. Next engineering slice: capture and compare the actual Clip Editor preview against the Media3-exported frame at matched timestamps, including crop boundaries, automatic/manual framing, keyframe interpolation, fit gaps, aspect-ratio changes and fade/caption overlays. Do not start Phase 10 until the remaining Phase 9 pixel-parity and handset gates are recorded.


## Preview/export pixel-parity matrix accepted — 2026-11-26

- The previous "pixel-measured preview/export parity is still open" statement above is superseded for the eight measured scenarios by [the 2026-11-26 acceptance record](PHASE-09-PREVIEW-EXPORT-PIXEL-PARITY-ACCEPTANCE-2026-11-26.md).
- Android run [45732357835](https://github.com/m5ham3ds/CUTAWAN/actions/runs/45732357835), run 442, source SHA `846c53c6078691c8af5fe8fe9a07f60823d80ecc`: **24/24 matched-timestamp pixel comparisons passed**. All 257 Flutter tests and the Media3 emulator/instrumentation steps passed; the ARM64-only APK and native-library checks passed; the APK and coverage artifacts were uploaded.
- The measured matrix uses MAE <24 and worst-patch mean <48. The largest recorded pair was MAE 14.07 / worst patch 43.57 at the midpoint of the vertical keyframe pan.
- Current handoff: physical ARM64 handset visual/accessibility acceptance, using the exact APK linked in the acceptance record. Do not mark Phase 9 complete or start Phase 10 until the real-device evidence is recorded.
