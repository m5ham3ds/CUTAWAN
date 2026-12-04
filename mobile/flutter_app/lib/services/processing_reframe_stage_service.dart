import '../domain/clip_preferences.dart';
import '../domain/project_contract.dart';
import '../domain/reframe_contract.dart';
import 'android_reframe_analysis_service.dart';
import 'local_project_repository.dart';
import 'processing_job_service.dart';

typedef ProcessingReframeAnalyzer = Future<ReframePlan> Function({
  required String sourceUri,
  required int sourceDurationMs,
  required int sourceWidth,
  required int sourceHeight,
  required double targetAspectRatio,
});

/// Reframe analysis, validation and durable artifact persistence.
///
/// This service has no widget state or BuildContext. The default analyzer still
/// uses the Activity-owned media MethodChannel, so it must not be scheduled in
/// a headless worker until that native bridge is moved into a FlutterPlugin.
class ProcessingReframeStageService {
  ProcessingReframeStageService({
    required LocalProjectRepository repository,
    ProcessingJobService? jobs,
    ProcessingReframeAnalyzer? analyzer,
  })  : _repository = repository,
        _jobs = jobs ?? ProcessingJobService(repository: repository),
        _analyzer = analyzer ?? _analyzeWithAndroid;

  final LocalProjectRepository _repository;
  final ProcessingJobService _jobs;
  final ProcessingReframeAnalyzer _analyzer;

  Future<ReframePlan> run({required String projectId}) async {
    final project = await _repository.load(projectId);
    if (project == null) {
      throw StateError('Reframe project does not exist.');
    }

    try {
      if (await _jobs.isCancellationRequested(projectId)) {
        throw const ProcessingCancelled();
      }
      final source = project.source;
      final rotated = source.rotationDegrees.abs() % 180 != 0;
      final sourceWidth = rotated ? source.height : source.width;
      final sourceHeight = rotated ? source.width : source.height;
      if (sourceWidth <= 0 || sourceHeight <= 0 || source.durationMs <= 0) {
        throw const FormatException('Reframe source dimensions or duration are invalid.');
      }
      final targetAspectRatio = switch (project.preferences.aspectRatio) {
        ClipAspectRatio.portrait916 => 9 / 16,
        ClipAspectRatio.square11 => 1.0,
        ClipAspectRatio.landscape169 => 16 / 9,
        ClipAspectRatio.original => sourceWidth / sourceHeight,
      };
      if (!targetAspectRatio.isFinite || targetAspectRatio <= 0) {
        throw const FormatException('Reframe target aspect ratio is invalid.');
      }

      final plan = await _analyzer(
        sourceUri: source.uri,
        sourceDurationMs: source.durationMs,
        sourceWidth: sourceWidth,
        sourceHeight: sourceHeight,
        targetAspectRatio: targetAspectRatio,
      );
      if (await _jobs.isCancellationRequested(projectId)) {
        throw const ProcessingCancelled();
      }
      plan.validate();
      if ((plan.sourceDurationMs - source.durationMs).abs() > 1000) {
        throw const FormatException(
          'Reframe analysis result does not match the project source duration.',
        );
      }
      await _repository.saveReframePlan(projectId, plan);
      return plan;
    } catch (error) {
      if (error is ProcessingCancelled) {
        await _jobs.cancel(projectId);
        rethrow;
      }
      try {
        await _jobs.fail(projectId, stage: 'reframing');
      } catch (_) {
        // Keep the original native/validation failure for the caller.
      }
      rethrow;
    }
  }

  static Future<ReframePlan> _analyzeWithAndroid({
    required String sourceUri,
    required int sourceDurationMs,
    required int sourceWidth,
    required int sourceHeight,
    required double targetAspectRatio,
  }) =>
      const AndroidReframeAnalysisService().analyze(
        sourceUri: sourceUri,
        sourceDurationMs: sourceDurationMs,
        sourceWidth: sourceWidth,
        sourceHeight: sourceHeight,
        targetAspectRatio: targetAspectRatio,
      );
}
