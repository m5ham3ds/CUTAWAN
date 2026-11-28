import 'dart:convert';

import 'package:cutawan_mobile/services/deepgram_transcription_service.dart';
import 'package:cutawan_mobile/domain/transcript_contract.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('Deepgram public STT catalog parses canonical model IDs', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'api.deepgram.com');
      expect(request.url.path, '/v1/models');
      expect(request.headers.containsKey('authorization'), isFalse);
      return http.Response(jsonEncode({
        'stt': [
          {
            'name': 'general',
            'canonical_name': 'nova-3-general',
            'architecture': 'nova3',
            'languages': ['en', 'ar'],
            'batch': true,
            'streaming': true,
          }
        ],
        'tts': <Object?>[],
      }), 200);
    });

    final models = await DeepgramTranscriptionService.listModels(client: client);
    expect(models, hasLength(1));
    expect(models.single.id, 'nova-3-general');
    expect(models.single.architecture, 'nova3');
    expect(models.single.languages, contains('ar'));
    client.close();
  });

  test('Deepgram response becomes ordered, validated word-level transcript', () {
    final transcript = DeepgramTranscriptionService.parseTranscriptResponse(
      {
        'results': {
          'channels': [
            {
              'detected_language': 'ar',
              'alternatives': [
                {
                  'transcript': 'مرحبا بالعالم.',
                  'words': [
                    {
                      'word': 'مرحبا',
                      'punctuated_word': 'مرحبا',
                      'start': 0.15,
                      'end': 0.62,
                      'confidence': 0.98,
                    },
                    {
                      'word': 'بالعالم',
                      'punctuated_word': 'بالعالم.',
                      'start': 0.70,
                      'end': 1.25,
                      'confidence': 0.95,
                    },
                  ],
                }
              ],
            }
          ],
        },
      },
      sourceDurationMs: 3000,
      modelId: 'nova-3',
      audioEnergy: const [
        AudioEnergyWindow(startMs: 0, endMs: 1000, rms: 0.42),
        AudioEnergyWindow(startMs: 1000, endMs: 2000, rms: 0.18),
      ],
    );

    expect(transcript.audioEnergy, hasLength(2));
    expect(transcript.audioEnergy.first.rms, closeTo(0.42, 0.001));
    expect(transcript.language, 'ar');
    expect(transcript.text, 'مرحبا بالعالم.');
    expect(transcript.wordTimingReliable, isTrue);
    expect(transcript.whisperModelId, 'deepgram:nova-3');
    expect(transcript.words.map((word) => word.startMs), [150, 700]);
    expect(transcript.words.map((word) => word.endMs), [620, 1250]);
    expect(transcript.words.first.probability, closeTo(0.98, 0.001));
    expect(transcript.segments, hasLength(1));
    expect(() => transcript.validate(), returnsNormally);
  });

  test('Deepgram parser rejects responses without word timestamps', () {
    expect(
      () => DeepgramTranscriptionService.parseTranscriptResponse(
        {
          'results': {
            'channels': [
              {
                'alternatives': [
                  {'transcript': 'text', 'words': <Object?>[]}
                ]
              }
            ]
          }
        },
        sourceDurationMs: 2000,
        modelId: 'nova-3',
      ),
      throwsA(isA<FormatException>()),
    );
  });
}
