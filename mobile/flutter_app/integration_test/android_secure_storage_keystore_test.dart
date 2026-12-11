import 'package:cutawan_mobile/services/ai_model_gateway.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Android Keystore-backed storage round-trips and isolates provider credentials',
    (tester) async {
      final completed = await tester.runAsync(() async {
        const openAiProbe = 'cutawan-keystore-integration-probe-openai-v1';
        const geminiProbe = 'cutawan-keystore-integration-probe-gemini-v1';
        const deepgramProbe = 'cutawan-keystore-integration-probe-deepgram-v1';
        final credentials = AiCredentialStore();

        // The emulator is ephemeral, but clear only the exact keys this probe
        // owns before starting so an interrupted previous attempt is harmless.
        await credentials.deleteApiKey(AiProviderId.openAi);
        await credentials.deleteApiKey(AiProviderId.gemini);
        await credentials.deleteDeepgramApiKey();

        try {
          await credentials.saveApiKey(AiProviderId.openAi, openAiProbe);
          await credentials.saveApiKey(AiProviderId.gemini, geminiProbe);
          await credentials.saveDeepgramApiKey(deepgramProbe);

          expect(await credentials.readApiKey(AiProviderId.openAi), openAiProbe);
          expect(await credentials.readApiKey(AiProviderId.gemini), geminiProbe);
          expect(await credentials.readDeepgramApiKey(), deepgramProbe);
          expect(await credentials.hasApiKey(AiProviderId.openAi), isTrue);
          expect(await credentials.hasApiKey(AiProviderId.gemini), isTrue);
          expect(await credentials.hasDeepgramApiKey(), isTrue);

          // Removing one provider must not delete another provider's entry.
          await credentials.deleteApiKey(AiProviderId.openAi);
          expect(await credentials.hasApiKey(AiProviderId.openAi), isFalse);
          expect(await credentials.readApiKey(AiProviderId.gemini), geminiProbe);

          // Text and audio consent are separate persisted controls. A revoked
          // cloud-text consent must fail closed even when remote mode was saved.
          await credentials.saveCloudConsent(true);
          await credentials.saveExecutionMode('remote');
          expect(await credentials.readExecutionMode(), 'remote');
          await credentials.saveAudioCloudConsent(true);
          await credentials.saveCloudConsent(false);

          expect(await credentials.hasCloudConsent(), isFalse);
          expect(await credentials.readExecutionMode(), 'local');
          expect(await credentials.hasAudioCloudConsent(), isTrue);
        } finally {
          await credentials.saveExecutionMode('local');
          await credentials.saveCloudConsent(false);
          await credentials.saveAudioCloudConsent(false);
          await credentials.deleteApiKey(AiProviderId.openAi);
          await credentials.deleteApiKey(AiProviderId.gemini);
          await credentials.deleteDeepgramApiKey();
        }

        expect(await credentials.hasApiKey(AiProviderId.openAi), isFalse);
        expect(await credentials.hasApiKey(AiProviderId.gemini), isFalse);
        expect(await credentials.hasDeepgramApiKey(), isFalse);
        expect(await credentials.hasCloudConsent(), isFalse);
        expect(await credentials.hasAudioCloudConsent(), isFalse);
        expect(await credentials.readExecutionMode(), 'local');
        return true;
      });

      expect(completed, isTrue);
    },
  );
}
