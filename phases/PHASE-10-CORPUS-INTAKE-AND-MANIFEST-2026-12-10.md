# Phase 10 — corpus intake and SHA-256 manifest validation

**Prepared:** 2026-12-11  
**Latest automated verification:** Android [#734](https://github.com/m5ham3ds/CUTAWAN/actions/runs/48633943720) on SHA 0738105f168356a67888d1a0e76ecd96ea3d7a7d passed **375/375 Flutter tests**, Format, strict Analyze and ARM64 debug build. This verifies the validator/evaluator code only, not any real corpus or field result.
**Status:** Intake validator implemented and covered by the successful Android #734 automated suite; no real corpus or field evidence is included.

## Purpose

The transcript and candidate evaluators already exist. This preparation adds a local-only gate before those evaluators can run: every corpus media file, rights-evidence document, human-reviewed transcript and human-reviewed editorial reference must be present under one private corpus directory and match its declared SHA-256.

The validator emits fixture IDs, hash-check outcomes, aggregate byte counts and missing coverage tags. It never copies absolute paths, filenames, media bytes, transcript text, rights-document content or personal data into the report.

## Run

From the mobile Flutter project directory:

    dart run lib/tooling/phase10/validate_corpus_manifest.dart --input /private/cutawan-corpus/manifest.json --corpus-root /private/cutawan-corpus --output /private/cutawan-corpus/validation-report.json

Use a directory owned by the corpus curator. The manifest must use forward-slash paths relative to that directory. Absolute paths, parent traversal and symlinks resolving outside the corpus root are rejected.

Exit status 0 means the manifest structure, file hashes and required coverage tags are complete. Exit status 2 means the manifest is structurally readable but the corpus is incomplete or has file/review issues. Exit status 65 means invalid arguments or manifest structure. The report is still measurement/preparation output; it does not accept Phase 10 or any prerequisite phase.

## Manifest contract

Schema: org.cutawan.phase10.corpus-manifest, version 1.

Top-level fields: corpusId, corpusVersion and fixtures. Each fixture contains a unique ID, private relative mediaPath, SHA-256, positive durationMs, language (ar, en or none), and one or more coverageTags.

Every fixture must include rights metadata: an enumerated basis (public-domain, creative-commons, written-permission, owned-by-contributor or other-documented), license name, local evidence path and SHA-256, human reviewer ID, UTC review timestamp, reviewStatus=human-reviewed, and attribution metadata. This is a structural check only. It does not inspect the rights document's contents or decide that a license or consent is legally sufficient.

Every speech fixture must include a hash-locked reference transcript whose transcript and word timings have both been human-reviewed. A no-audio fixture must use language=none and must not claim a transcript. Every fixture must include a separate hash-locked, human-reviewed editorial-moment reference for candidate-quality evaluation.

Required human-assigned coverage tags:

- arabic-single-speaker-interview
- arabic-overlapping-multi-speaker
- english-interview-podcast
- gaming-webcam
- screen-demonstration
- speech-light-music-heavy
- portrait
- landscape
- rotated-device-footage
- short-media
- long-media
- partial-corrupt-video
- no-audio-source

These tags are curated labels, not classifier output. The tool does not infer orientation, speech presence, video corruption, media length classes or content category from file bytes. Duration thresholds are deliberately not invented here.

## Verification and privacy boundary

- Media, rights evidence, transcripts and editorial references are hashed from the exact local files.
- Each resolved file must remain inside the supplied corpus root, including after symlink resolution.
- SHA-256 mismatch, missing files, duplicate fixture IDs/media paths/hashes, unreviewed reference records, invalid language/category combinations and missing coverage tags prevent readiness.
- The report omits all private relative and absolute paths and all file contents.
- The validator does not decode media, prove that transcripts are correct, inspect legal permissions, measure Whisper quality, run candidate discovery or generate physical-device evidence.
- The existing WER/timing evaluator and candidate evaluator remain the measurement tools after a real human-reviewed corpus is ready.

## Test evidence

The automated test suite creates temporary text files only to exercise SHA-256 and manifest validation. Those are synthetic unit-test inputs, not media, references, licensing records or acceptance evidence. No corpus file or placeholder transcript has been added to the repository.

Phase 10 remains in preparation. Real licensed media, reviewed word references, reviewed editorial moments and confirmed physical ARM64 measurements must be supplied and independently reviewed. Phase 8 and Phase 9 physical prerequisites remain open.
