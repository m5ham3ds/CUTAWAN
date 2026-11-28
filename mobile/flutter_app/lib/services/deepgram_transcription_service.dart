import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../domain/transcript_contract.dart';
import 'ai_model_gateway.dart';
import 'android_audio_extractor.dart';
import 'whisper_pcm_reader.dart';

class DeepgramModelChoice {
  const DeepgramModelChoice({
    required this.id,
    required this.displayName,
    this.architecture,
    this.languages = const [],
    this.batch,
    this.streaming,
  });

  final String id;
  final String displayName;
  final String? architecture;
  final List<String> languages;
  final bool? batch;
  final bool? streaming;

  factory DeepgramModelChoice.fromJson(Map<String, dynamic> json) {
    final id = json['canonical_name'] as String? ??
        json['name'] as String? ??
        '';
    if (id.trim().isEmpty) {
      throw const FormatException('Deepgram model has no canonical ID.');
    }
    final rawLanguages = json['languages'];
    return DeepgramModelChoice(
      id: id.trim(),
      displayName: json['name'] as String? ?? id,
      architecture: json['architecture'] as String?,
      languages: rawLanguages is List
          ? rawLanguages.whereType<String>().toList(growable: false)
          : const [],
      batch: json['batch'] as bool?,
      streaming: json['streaming'] as bool?,
    );
  }
}

class DeepgramTranscriptionException implements Exception {
  const DeepgramTranscriptionException(this.statusCode, this.code);

  final int statusCode;
  final String? code;

  @override
  String toString() =>
      'Deepgram request failed: HTTP $statusCode'
      '${code == null ? '' : ' ($code)'}';
}

/// Deepgram speech-to-text adapter. Only the extracted WAV audio is uploaded;
/// the source video and all visual frames remain on the device.
class DeepgramTranscriptionService {
  DeepgramTranscriptionService({
    AiCredentialStore? credentials,
    AndroidAudioExtractor? audioExtractor,
    http.Client? client,
  })  : _credentials = credentials ?? AiCredentialStore(),
        _audioExtractor = audioExtractor ?? AndroidAudioExtractor(),
        _client = client ?? http.Client();

  final AiCredentialStore _credentials;
  final AndroidAudioExtractor _audioExtractor;
  final http.Client _client;

  static Future<List<DeepgramModelChoice>> listModels({
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(
            Uri.https('api.deepgram.com', '/v1/models'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw DeepgramTranscriptionException(
          response.statusCode,
          _errorCode(response.body),
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['stt'] is! List) {
        throw const FormatException(
          'Deepgram did not return a speech-to-text model catalog.',
        );
      }
      final models = <DeepgramModelChoice>[];
      for (final item in decoded['stt'] as List) {
        if (item is! Map<String, dynamic>) continue;
        try {
          models.add(DeepgramModelChoice.fromJson(item));
        } on FormatException {
          continue;
        }
      }
      models.sort((a, b) => a.id.compareTo(b.id));
      if (models.isEmpty) {
        throw const FormatException('Deepgram returned no public STT models.');
      }
      return models;
    } finally {
      if (client == null) httpClient.close();
    }
  }

  Future<CutawanTranscript> transcribeVideo({
    required String sourceUri,
    required int sourceDurationMs,
    String? modelId,
    void Function(int percent)? onProgress,
    void Function(String stage, int? percent)? onStage,
  }) async {
    if (sourceDurationMs <= 0) {
      throw const FormatException('Source video duration must be positive.');
    }
    final key = await _credentials.readDeepgramApiKey();
    if (key == null || key.isEmpty) {
      throw StateError('احفظ مفتاح Deepgram من مركز النماذج أولاً.');
    }
    if (!await _credentials.hasAudioCloudConsent()) {
      throw StateError(
        'يتطلب Deepgram موافقة مستقلة لإرسال الصوت المستخرج إلى الخدمة السحابية.',
      );
    }
    final selectedModel = (modelId ?? await _credentials.readDeepgramModel())
        .trim();
    if (selectedModel.isEmpty ||
        selectedModel.length > 128 ||
        RegExp(r'[\x00-\x1F\x7F]').hasMatch(selectedModel)) {
      throw const FormatException('Deepgram model ID is invalid.');
    }

    AudioExtractionResult? extracted;
    WhisperPcmReader? pcmReader;
    final audioEnergy = <AudioEnergyWindow>[];
    try {
      onStage?.call('extracting_audio', 0);
      extracted = await _audioExtractor.extract(sourceUri);
      final audioFile = extracted.wavFile;
      final totalBytes = await audioFile.length();
      if (totalBytes < 44) {
        throw const FormatException('Extracted WAV audio is empty.');
      }

      // Keep the same local RMS evidence used by the Whisper path so candidate
      // discovery does not lose audio-energy ranking when Deepgram is selected.
      onStage?.call('measuring_audio', 0);
      pcmReader = await WhisperPcmReader.open(audioFile);
      final totalSamples = pcmReader.outputSampleCount;
      if (totalSamples <= 0) {
        throw const FormatException('Extracted WAV contains no decodable samples.');
      }
      const windowSamples = WhisperPcmReader.targetSampleRate;
      for (var offset = 0; offset < totalSamples; offset += windowSamples) {
        final count = math.min(windowSamples, totalSamples - offset).toInt();
        final samples = await pcmReader.readSamples(offset, count);
        var sumSquares = 0.0;
        for (final sample in samples) {
          sumSquares += sample * sample;
        }
        final rms = math.sqrt(sumSquares / count)
            .clamp(0.0, 1.0)
            .toDouble();
        final startMs = (offset * 1000 / windowSamples).round();
        final endMs = math
            .min(
              sourceDurationMs,
              ((offset + count) * 1000 / windowSamples).round(),
            )
            .toInt();
        if (endMs > startMs) {
          audioEnergy.add(AudioEnergyWindow(
            startMs: startMs,
            endMs: endMs,
            rms: rms,
          ));
        }
        onProgress?.call(
          (10 + 5 * (offset + count) / totalSamples).round().clamp(0, 15).toInt(),
        );
      }
      await pcmReader.close();
      pcmReader = null;

      final uri = Uri.https('api.deepgram.com', '/v1/listen', {
        'model': selectedModel,
        'smart_format': 'true',
        'punctuate': 'true',
        'utterances': 'true',
        'detect_language': 'true',
      });
      final request = http.StreamedRequest('POST', uri)
        ..followRedirects = false
        ..contentLength = totalBytes
        ..headers.addAll({
          'Authorization': 'Token $key',
          'Content-Type': 'audio/wav',
          'Accept': 'application/json',
        });

      onStage?.call('uploading_audio', 0);
      var sentBytes = 0;
      final responseFuture = _client
          .send(request)
          .timeout(const Duration(minutes: 20));
      try {
        await request.sink.addStream(
          audioFile.openRead().transform(
            StreamTransformer<List<int>, List<int>>.fromHandlers(
              handleData: (chunk, sink) {
                sentBytes += chunk.length;
                onProgress?.call(
                  (15 + sentBytes / totalBytes * 35).round().clamp(15, 50).toInt(),
                );
                sink.add(chunk);
              },
            ),
          ),
        );
        await request.sink.close();
      } catch (_) {
        await request.sink.close();
        rethrow;
      }

      onStage?.call('transcribing_audio', 50);
      final streamed = await responseFuture;
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(minutes: 20));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw DeepgramTranscriptionException(
          response.statusCode,
          _errorCode(response.body),
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Deepgram returned invalid JSON.');
      }
      onProgress?.call(95);
      final transcript = parseTranscriptResponse(
        decoded,
        sourceDurationMs: sourceDurationMs,
        modelId: selectedModel,
        visualSamples: extracted.visualSamples,
        audioEnergy: audioEnergy,
      );
      onProgress?.call(100);
      onStage?.call('transcription_complete', 100);
      return transcript;
    } finally {
      await pcmReader?.close();
      final wav = extracted?.wavFile;
      if (wav != null && await wav.exists()) {
        await wav.delete();
      }
    }
  }

  static CutawanTranscript parseTranscriptResponse(
    Map<String, dynamic> body, {
    required int sourceDurationMs,
    required String modelId,
    List<VisualSceneSample> visualSamples = const [],
    List<AudioEnergyWindow> audioEnergy = const [],
  }) {
    final results = body['results'];
    if (results is! Map<String, dynamic>) {
      throw const FormatException('Deepgram response has no results object.');
    }
    final channels = results['channels'];
    if (channels is! List || channels.isEmpty ||
        channels.first is! Map<String, dynamic>) {
      throw const FormatException('Deepgram response has no audio channel.');
    }
    final channel = channels.first as Map<String, dynamic>;
    final alternatives = channel['alternatives'];
    if (alternatives is! List || alternatives.isEmpty ||
        alternatives.first is! Map<String, dynamic>) {
      throw const FormatException('Deepgram response has no transcript alternative.');
    }
    final alternative = alternatives.first as Map<String, dynamic>;
    final rawWords = alternative['words'];
    if (rawWords is! List) {
      throw const FormatException('Deepgram response has no word timestamps.');
    }

    final words = <TranscriptWord>[];
    for (final raw in rawWords) {
      if (raw is! Map<String, dynamic>) continue;
      final rawText = raw['punctuated_word'] as String? ??
          raw['word'] as String? ??
          '';
      final start = raw['start'];
      final end = raw['end'];
      if (rawText.trim().isEmpty || start is! num || end is! num) continue;
      final startMs = (start * 1000)
          .round()
          .clamp(0, sourceDurationMs - 1)
          .toInt();
      final endMs = (end * 1000)
          .round()
          .clamp(startMs + 1, sourceDurationMs)
          .toInt();
      if (endMs <= startMs) continue;
      final confidence = (raw['confidence'] as num?)?.toDouble() ?? 0;
      words.add(TranscriptWord(
        text: rawText.trim(),
        startMs: startMs,
        endMs: endMs,
        probability: confidence.clamp(0.0, 1.0).toDouble(),
      ));
    }
    words.sort((a, b) => a.startMs.compareTo(b.startMs));
    if (words.isEmpty) {
      throw const FormatException(
        'Deepgram returned no usable word-level timestamps.',
      );
    }

    final segments = _buildSegments(words);
    final text = alternative['transcript'] as String? ??
        segments.map((segment) => segment.text).join(' ');
    final language = alternative['detected_language'] as String? ??
        channel['detected_language'] as String? ??
        'unknown';
    final transcript = CutawanTranscript(
      schemaVersion: CutawanTranscript.currentSchemaVersion,
      language: language,
      text: text.trim(),
      sourceDurationMs: sourceDurationMs,
      createdAtUtc: DateTime.now().toUtc(),
      segments: segments,
      audioEnergy: audioEnergy,
      visualSamples: visualSamples
          .where((sample) => sample.timestampMs <= sourceDurationMs)
          .toList(growable: false),
      wordTimingReliable: segments.isNotEmpty &&
          segments.every((segment) => segment.words.isNotEmpty),
      whisperModelId: 'deepgram:$modelId',
    );
    transcript.validate();
    return transcript;
  }

  static List<TranscriptSegment> _buildSegments(List<TranscriptWord> words) {
    final segments = <TranscriptSegment>[];
    var current = <TranscriptWord>[];

    void flush() {
      if (current.isEmpty) return;
      segments.add(TranscriptSegment(
        text: current.map((word) => word.text).join(' ').trim(),
        startMs: current.first.startMs,
        endMs: current.last.endMs,
        words: List<TranscriptWord>.unmodifiable(current),
      ));
      current = [];
    }

    for (var index = 0; index < words.length; index++) {
      final word = words[index];
      current.add(word);
      final next = index + 1 < words.length ? words[index + 1] : null;
      final sentenceEnd =
          RegExp(r'[.!?؟。！？…]["”’)]*$').hasMatch(word.text.trim());
      final longPause = next != null && next.startMs - word.endMs > 1800;
      if (sentenceEnd || longPause || next == null) flush();
    }
    return segments;
  }

  static String? _errorCode(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['err_code'] ?? decoded['code'];
        if (error is String && error.length <= 80) return error;
        final raw = decoded['err_msg'];
        if (raw is String) {
          final match = RegExp(r'^[A-Z_]+').firstMatch(raw.trim());
          return match?.group(0);
        }
      }
    } on FormatException {
      // Never expose raw provider response bodies or possible echoed tokens.
    }
    return null;
  }

  void close() => _client.close();
}
