# Phase 7 — Multi-provider AI, local/remote selection and secure credentials

## Goal

Allow the user to keep local inference or explicitly choose an external provider/model, save their own API key securely, refresh the models visible to that key and test a selected text model before using it in CUTAWAN.

## Provider architecture

- `AiProviderCatalog`: metadata for OpenAI, Gemini, Hugging Face Inference Providers and generic OpenAI-compatible endpoints.
- `AiCredentialStore`: provider-scoped key, endpoint, selected model, active provider, execution mode and cloud consent.
- `AiSecretStorage`: injectable storage contract for tests.
- `FlutterAiSecretStorage`: Android secure-storage adapter supplied by `flutter_secure_storage`.
- `AiModelGateway`: provider-specific model list, connection test and bounded text-completion calls.
- `LocalEditorialAnnotationService`: same candidate annotation allow-list for local Qwen and remote providers.
- `ModelsPage`: local model installation plus provider selection, key entry/rotation/removal, model discovery, default model, test request and local/remote consent.

## Provider details

### OpenAI

- Base URL is fixed to `https://api.openai.com/v1/`.
- Models: `GET /models` with Bearer key.
- Completion: `POST /chat/completions`.
- Key is never passed in query parameters.

### Gemini

- Base URL is fixed to `https://generativelanguage.googleapis.com/v1beta/`.
- List: `GET /models` with `x-goog-api-key`.
- Completion: try Interactions `POST /interactions`; if the endpoint/model is explicitly unsupported, fall back to `POST /models/{model}:generateContent`.
- Both endpoints use the key header and never place the key in the URI.

### Hugging Face

- Base URL is fixed to `https://router.huggingface.co/v1/`.
- Models: account/router list via `GET /models`.
- Completion: `POST /chat/completions`.
- `providers[].is_free` is treated as upstream metadata, not a blanket guarantee of free service; quota and provider selection may change.

### Compatible endpoint

- User supplies an HTTPS base URL and optional Bearer API key.
- Only the OpenAI-compatible `/models` and `/chat/completions` contract is supported.
- HTTP is accepted only for emulator/local loopback addresses; arbitrary public HTTP endpoints are rejected.
- Proprietary APIs need dedicated adapters in later work.

## Secret and privacy rules

- Save key only in secure storage; never in project preferences/JSON.
- Mask the input field and clear it immediately after save.
- UI shows only that a key is stored, never the stored value.
- Allow replacement and explicit delete.
- Android `allowBackup=false` avoids restoring encrypted settings to a different device without the originating Keystore key.
- Cloud mode remains opt-in; a disabled consent blocks requests.
- Phase 7 only sends short transcript excerpts/candidate IDs for editorial text. Video bytes are never sent by this feature.
- The LLM may change title/hook/summary/explanations for existing candidates only. IDs, times, scores and evidence remain deterministic.
- Errors include HTTP status/provider code only, not raw body contents or secrets.

## Acceptance tests

1. Secure-store adapter saves, reads and deletes provider keys.
2. Reject malformed/oversized key input and arbitrary public HTTP base URLs.
3. OpenAI model discovery and chat completion request paths/headers.
4. Gemini model discovery and Interactions fallback to GenerateContent.
5. Hugging Face model list, context metadata and upstream free indicator.
6. Wrong Gemini host rejected.
7. Remote mode cannot be selected without cloud consent and a stored model.
8. Model annotations preserve IDs, timestamps, scores and evidence.
9. Format/analyze/tests/build and ARM64 native-library assertion on Actions.
10. Physical Android test of Keystore, backup, rotation and deletion remains mandatory.

## Constraints / not claimed

- A model list is not proof that the model supports chat completion or that the account can afford it.
- No static list is claimed to contain all models. The user-visible list is requested from the signed-in account/provider.
- Free status is displayed only where the provider reports it.
- This provider adapter does not cover arbitrary custom API schemas (Anthropic Messages, Cohere, local Ollama native API, etc.) unless they implement the supported OpenAI-compatible API.
- This phase does not cloud-transcribe video/audio or upload video files.
- Secure-storage unit tests with an injected fake do not prove Android Keystore integration on a physical device.

## Next steps

- Add provider-specific error classifications and rate-limit/retry behavior without logging prompt/key contents.
- Add a cancellable model request, timeout and per-provider capability filters.
- Add separate endpoint adapters for any desired proprietary API that is not OpenAI-compatible.
- Add secure-storage instrumented tests on Android device/emulator.
- Integrate selected providers into transcript summarization/clip review only with per-task consent and explicit data preview.


## Verified implementation and build result

- Implementation was committed directly to `main` in `dc81449eda1aedaf8202d0860e593696016ea658`; follow-up fixes repaired Android script generation, Dart types/imports and emulator-local endpoint validation. The final tested source is `4a9c8b3a22c62390ab43d1c5e84e90a7fa16fc95`.
- Mobile Android Actions run: [44767326112](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44767326112) — success.
- Root CI run: [44767326104](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44767326104) — success.
- All **79 Flutter unit/widget tests** passed. Format and static analysis passed with `--fatal-infos`.
- Android platform generation, package resolution and `bash -n` preflight passed.
- ARM64 debug APK built, then the workflow verified `arm64-v8a` as the only packaged ABI, all 10 native library basenames unique, and the Whisper + llama required shared libraries present.
- Extracted APK: 95,279,731 bytes. SHA-256: `47b205348a5731aced8bfd50c56ebb46cbd08e2c6b8b2f8e6e14f9a5e86d31da`.
- Model Center uses `flutter_secure_storage` for credentials and provider preferences. Android backup is disabled by the generation script. Unit tests use a mock secret-store interface; a physical Android Keystore verification is still required.



## Follow-up implementation and latest Android verification — 2026-11-21

The provider and caption follow-up work is now present on `main`:

- `AiCredentialStore.saveExecutionMode('remote')` rejects remote execution unless explicit cloud consent is persisted.
- `readExecutionMode()` repairs a stale persisted remote mode to local if consent is missing (including an interrupted consent-revocation case).
- `AiModelGateway` checks cloud consent before model discovery or completion calls to external providers. The emulator/local loopback compatible endpoint remains available for development without external-cloud consent.
- Deleting a provider key also removes that provider's selected model. When it was the active remote provider, Model Center returns execution to local mode.
- Caption Studio now loads the saved project's transcript word timings, groups the words using the live caption style/font/scale settings and allows selecting a timed group. Without a transcript, it shows an explicit sample-preview notice instead of pretending the sample is synchronized.

Automated evidence:
- Mobile Android run [44857222277](https://github.com/m5ham3ds/CUTAWAN/actions/runs/44857222277) on SHA `80e182ba840f3dc0b6e9039d39877179cb142a3e` — success.
- **129 Flutter tests** passed; Format and `flutter analyze --fatal-infos` passed.
- ARM64 debug APK built; the APK contained only `arm64-v8a`, with 10 unique native library basenames and no duplicate native libraries.
- APK artifact ID `14687879427`, size 57,695,187 bytes, archive SHA-256 `c7e914e2bd3f6bc6f97acf58b56d7835c4886449963723eac5ff215e70484d47`.

Still required before Phase 7 device acceptance: verify real Android Keystore encryption, backup behavior, key rotation/deletion and remote-consent interaction on an Android device. Mock-store unit tests and CI compilation are not substitutes for those checks.

## Implementation addendum — task-level routing, direct IDs and Deepgram (2026-11-28)

**Code committed to `main`; the matching ARM64 workflow is pending. This addendum records code, not physical/account acceptance.**

### Task-level tool selection

- `AiCredentialStore` persists separate preferences for `transcription` and `annotation`; both default to `auto`.
- Transcription can explicitly select on-device Whisper or cloud Deepgram. In automatic mode, the pipeline prefers installed local Whisper and uses Deepgram only when Whisper is unavailable and both the Deepgram credential and the separate audio-consent flag are present.
- Editorial annotation can explicitly select local Qwen or the selected cloud provider. Automatic mode uses local Qwen when installed, and otherwise uses the cloud model only when the provider model, credential/configuration and text-consent gate are ready.
- Changing either task selection requires an explicit confirmation dialog. The two tasks are independent.
- The transcription-engine identity is included in the transcription checkpoint fingerprint so a saved Whisper transcript is not silently reused after choosing Deepgram (or vice versa).
- Candidate discovery remains deterministic. If optional Qwen/cloud annotation fails, the deterministic candidate set is retained and the error is surfaced.

### Exact model-ID resolution

The Models Center now accepts an exact model ID even when a provider's account-wide list cannot be fetched or does not show that entry:

- OpenAI: retrieve `/models/{model_id}` on the fixed OpenAI API host.
- Gemini: retrieve `/models/{model_id}` from the fixed `v1beta` Generative Language API host; the `models/` resource prefix is normalized.
- Hugging Face: retrieve the exact `owner/model` Hub record with inference metadata using `/api/models/{owner}/{model}?expand=inference`. The ID is then available for the usual model completion test; a Hub record alone does not prove that it is currently routable or supports chat completion.
- OpenAI-compatible services: retrieve `/models/{model_id}` against the configured endpoint, including an endpoint value currently entered in the screen.

The user should run **اختبار الاتصال** after locating a model. Discovering model metadata is not a guarantee of chat-task compatibility, quota, price or account entitlement.

### Deepgram speech-to-text

- Added `DeepgramTranscriptionService` as a distinct speech transcription adapter, not as an editorial-annotation provider.
- The Models Center stores the Deepgram API key using the same secure credential storage boundary and supports model-ID editing/catalog selection.
- Public STT catalog discovery calls `GET https://api.deepgram.com/v1/models`; Deepgram documents that this public catalog endpoint does not require a key and returns canonical model names. See [Deepgram Model Metadata](https://developers.deepgram.com/guides/fundamentals/model-metadata).
- A transcription request requires both a saved key and a separate user consent for audio upload. It uses the `Authorization: Token` header and sends only the extracted WAV bytes to `/v1/listen`; the original video is not uploaded. Deepgram's authentication format is documented at [Deepgram Authentication](https://developers.deepgram.com/guides/fundamentals/authenticating).
- The response parser converts Deepgram's word-level `start`, `end` and confidence values into CUTAWAN's transcript contract, rebuilds sentence/pause segments, and retains the on-device visual samples returned by audio extraction.
- Temporary WAV audio is deleted after the request, including failed requests. Provider response bodies and tokens are not written to logs.

### New automated coverage

- Task preference defaults, separate stored choices, and invalid task/tool combinations.
- Deepgram API-key/model storage and separate audio consent isolation.
- Direct ID retrieval for OpenAI, Gemini, Hugging Face and a configured local compatible endpoint.
- Deepgram public model catalog parsing, word-level timing conversion, contract validation, and rejection of responses without word timings.

### Boundaries still open

- The Deepgram catalog lists public STT models. Private custom project models and project-specific model metadata are not yet exposed by the UI.
- No production Deepgram, OpenAI, Gemini or Hugging Face account/key has been used for real-billing acceptance in this code change. Model access, language quality (especially Arabic), rate limits and costs require account-level testing.
- The current adapter treats Deepgram output as a word-timed transcript. It does not yet attach speaker diarization to the transcript contract.
- Physical Android Keystore/key-rotation, audio-consent revocation during an in-flight upload, network interruption, long-file memory/thermal behavior and real Arabic word-time accuracy remain acceptance work.



## Implementation addendum — public model catalog and credential separation (2026-11-29)

The following changes are implemented on `main` in commits `63d2049`, `215730b` and `5428432`:

- When a required provider key is absent, model discovery can read the public Models.dev catalog for OpenAI, Google/Gemini and Hugging Face. This does not require entering an API key merely to inspect public model metadata.
- `AiModelChoice` now carries an internal category and input/output modality metadata for entries parsed from that public catalog. Categories include text, image, video, audio, embedding, multimodal and other.
- Removing an OpenAI/Gemini/Hugging Face provider key now deletes only the credential. The saved selected model ID remains stored; if that provider was actively executing remotely, execution returns to local mode.
- A filtered or partial provider response no longer deletes the saved selected-model ID simply because that ID is absent from the latest response.
- Automated tests cover public catalog discovery without credentials, image/video output classification, context metadata and preservation of the selected model after credential deletion.

### Verified automation

Android [#645](https://github.com/m5ham3ds/CUTAWAN/actions/runs/46287146341), source/build SHA `54284329f0a587055e3dea63fc47a7068d1f1592`, passed Format, strict `flutter analyze --fatal-infos`, **325/325 Flutter tests**, ARM64 APK build, Android emulator preview/export checks, ARM64-only native packaging and artifact upload. This validates the current source in CI and the tested emulator scenarios; it is not physical-device or live-account acceptance.

### Explicit limitations — do not mark Phase 7 complete

- The Models page still presents provider models in a flat selection list. The category enum/metadata is not yet a user-facing category browser, filter or grouped catalogue.
- Modality metadata is currently populated by the public Models.dev parser. Authenticated provider responses still need consistent capability normalization; Gemini's list path currently keeps only the model name/ID and supported generation methods.
- The selected model ID is preserved separately from credentials, but there is not yet a complete durable user-owned library containing every discovered model and its metadata independently of the provider's live catalogue.
- A public catalogue entry is descriptive metadata only. It does not prove that a user's account can call the model, that it supports the required task, or that it is free, available, affordable or within quota.
- The image/video category labels do **not** mean that image or video generation is implemented. The current remote completion gateway is for text/chat-style work and editorial annotation; dedicated image/video execution adapters and workflows are not present.
- Model-to-task compatibility enforcement still needs to be completed before allowing all categories to be selected for transcription, annotation or other task slots.
- Production provider-account/billing tests, Arabic transcription quality, Android Keystore lifecycle/backup/rotation/revocation and consent behavior during in-flight requests remain open.

See [the focused implementation record](PHASE-07-PUBLIC-MODEL-CATALOG-AND-CREDENTIAL-SEPARATION-2026-11-29.md) for the precise scope and follow-up work.


## Implementation addendum — durable model library, category UI and task capability enforcement (2026-12-03)

The Phase 7 Model Center engineering slice is now implemented on `main` in the commits leading to application SHA `03fb80f94f5edd67ffc3c0b9d0e10e896d8b1c8d`:

- Added `AiModelLibraryStore`, which persists model metadata locally in the app's application-support directory, separately from API keys/tokens and provider preferences. Records include provider/model ID, display label, source, input/output modalities, category, context metadata and timestamps. No credential material is accepted by this store.
- Refresh is non-destructive: provider responses only update returned models; omitted records are retained. Existing richer metadata and successful text-test proof survive a later partial response.
- Models Center now displays a saved-model library with visible category filters (text/chat, image, video, audio, embeddings, multimodal, other and unknown), input/output modality summaries, task-compatibility state and an explicit remove-from-library action.
- Provider public and authenticated model metadata parsing now normalizes explicit modality fields where available. Unknown capabilities stay unknown instead of being silently assumed to be chat/text.
- Added task definitions for text annotation, image generation, video generation, audio transcription and embeddings. The current annotation workflow is protected by the text-compatibility gate: a model must be saved in the local library and must have passed a successful text completion test before Review can send annotation prompts to it.
- The gateway also checks provider identity, model ID and task capability when the caller supplies a required task. The Review path supplies this evidence before requesting cloud annotation.
- Exact model-ID discovery and provider catalog refresh both save metadata to the durable library; removing provider credentials remains independent from deleting a library record.

### Automated verification state at synchronization

- Android [#667](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038), source/build SHA `03fb80f94f5edd67ffc3c0b9d0e10e896d8b1c8d`: Format, strict `flutter analyze --fatal-infos`, **336/336 Flutter tests**, ARM64 debug APK, KVM, Media3/preview-export emulator checks, ARM64-only/native-library verification and APK upload all **passed**. APK artifact [15674121106](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038/artifacts/15674121106); coverage artifact [15672128256](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007585038/artifacts/15672128256). Root CI #747 and Branch Policy #397 also passed.
- Root CI [#747](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007584846) — **success** across checks, TypeScript typecheck/lint/tests, offline media pipeline, Xvfb UI smoke and Apple Silicon packaging.
- Branch Policy [#397](https://github.com/m5ham3ds/CUTAWAN/actions/runs/47007584769) — **success**, confirming `main` is the only branch.

During this slice, two successive Android runs exposed issues which were corrected before the current run:
1. Strict analysis identified raw `Map` types and missing flow-control braces. Those were made explicit; Android #667's analyzer now passes.
2. Two widget tests assumed controls in the expanded Model Center's lazy list were already built. The tests now reveal/scroll to the conditional model card and test button, and the keyboard test injects an in-memory model library. The current full Flutter Test step passes.

### Boundaries still open — do not mark Phase 7 fully accepted

- The library stores model metadata and selections; it does not download/install provider model weights. Local Whisper/Qwen model lifecycle remains a separate feature.
- Public or authenticated metadata still does not prove account entitlement, actual provider availability, billing/quota, or cost.
- A text completion test proves only the tested text request path for that provider/model at that time. It does not prove support for unrelated tasks.
- Image/video/audio/embedding classifications and task descriptors are present, but dedicated image-generation and video-generation execution adapters and complete end-to-end workflows are **not implemented**. The current Models Center only assigns the text-annotation model to the editorial annotation workflow.
- Real provider-account/billing tests, Arabic speech quality, Android Keystore backup/restore/key rotation/revocation and physical-device consent tests remain open.
- Android #667's current-source debug artifact passed ARM64 packaging and emulator checks; this is still **not** a production-signed release. The separate signing-continuity blocker remains open.

See [the durable model-library and task-capability implementation record](PHASE-07-MODEL-LIBRARY-AND-TASK-CAPABILITIES-2026-12-03.md).


## Provider failure classification and safe catalog retry — 2026-12-12

The Model Center gateway now maps provider failures into distinct authentication, permission, model-not-found, rate-limit, quota, invalid-request, service-unavailable and unknown categories. Only sanitized error identifiers are retained for classification; raw provider response bodies are not surfaced in exception text.

Model discovery and exact lookup use bounded retries for safe GET requests only, with at most two retries and a bounded `Retry-After` delay. Billable completion POST requests are deliberately not retried automatically, avoiding duplicate provider usage or charges. Four new tests cover GET retry success, bounded service retries, Gemini quota classification and no automatic retry of completion POST.

Android #738 on SHA `d7462d0` passed the full **379/379 Flutter test suite**, including the provider gateway tests, plus the Android Keystore integration. This accepts the automated provider-error handling slice only.

Still open: real provider-account/billing/quota validation, Arabic transcription quality, and physical-device Keystore backup/restore/key rotation/revocation and consent lifecycle evidence. Provider metadata remains neither proof of entitlement nor proof of free inference.