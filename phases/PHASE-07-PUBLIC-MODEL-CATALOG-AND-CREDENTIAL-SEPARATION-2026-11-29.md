# Phase 7 — Public model catalogue and credential separation

**Date:** 2026-11-29  
**Branch:** `main` only  
**Relevant source:** `63d20499233715a74aba7e8481d081e41de0fba0`, `215730b50b10a6fcfc475c4388fafb943fb0b80b`, `54284329f0a587055e3dea63fc47a7068d1f1592`

## Delivered

1. **Credential-free public discovery.** When a key-required provider has no saved key, `AiModelGateway.listModels` can query `https://models.dev/api.json` for OpenAI, Google/Gemini and Hugging Face public metadata. Compatible/local endpoints still require a configured endpoint.
2. **Internal modality metadata.** `AiModelChoice` includes category, input modalities and output modalities. The public catalogue parser classifies output as text, image, video, audio, embedding, multimodal or other and reads context length when present.
3. **Credential/model separation.** Removing a provider API key no longer removes the saved model ID. Removing a key from the active remote provider returns execution to local mode.
4. **Partial-response safety.** A model absent from a filtered/partial provider response is not deleted from persisted selection state.
5. **Regression tests.** Tests cover no-key public discovery, image/video classification, context-window metadata, and preserving the saved model after deleting credentials.

## Verification

Android [#645](https://github.com/m5ham3ds/CUTAWAN/actions/runs/46287146341) on source/build SHA `54284329f0a587055e3dea63fc47a7068d1f1592` completed successfully:

- Dart format and `flutter analyze --fatal-infos`.
- **325/325 Flutter tests passed.**
- ARM64 debug APK built; emulator preview/export checks passed.
- APK packaging check found exactly `arm64-v8a`, 10 unique native libraries, no duplicate basenames, and the three expected GGML libraries.
- APK artifact [15321023037](https://github.com/m5ham3ds/CUTAWAN/actions/runs/46287146341/artifacts/15321023037), 63,513,603 bytes.
- Coverage artifact [15320606086](https://github.com/m5ham3ds/CUTAWAN/actions/runs/46287146341/artifacts/15320606086), 28,241 bytes.
- Root CI [#713](https://github.com/m5ham3ds/CUTAWAN/actions/runs/46287146427) and Branch Policy [#363](https://github.com/m5ham3ds/CUTAWAN/actions/runs/46287146364) succeeded.

## Not delivered / not accepted

- No user-facing category browser, tabs, filters or grouped model catalogue.
- No full persistent library of all discovered models independent of provider responses; the persisted selection is separate from the secret.
- No consistent modality parsing for every authenticated provider response.
- No dedicated image-generation or video-generation execution adapter/workflow. Classification metadata is not execution support.
- No complete task-capability compatibility guard covering every task/model combination.
- No real provider-account, billing/quota, Arabic-quality or physical Android Keystore acceptance in this change.
- Public model metadata does not establish account availability, task compatibility, price, free use or quota.

## Next work

1. Implement a durable local model library with provider, ID, metadata, provenance, last-refresh and availability state separate from secrets and remote live results.
2. Normalize capability metadata across public and authenticated provider responses, including unknown/unsupported states rather than defaulting to text without evidence.
3. Add visible category grouping/filtering to Models Center.
4. Add task-level compatibility rules so speech transcription, editorial annotation and future image/video tasks accept only compatible models.
5. Implement image/video provider adapters only as separately tested end-to-end workflows; do not expose a category as executable before it is connected.
6. Add provider-account and consent tests, plus physical Keystore/key rotation/revocation and Arabic speech-quality evaluation.
