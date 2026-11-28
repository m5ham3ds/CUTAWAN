import 'package:flutter/material.dart';

import '../../design/app_palette.dart';
import '../../design/app_tokens.dart';
import '../../domain/project_contract.dart';
import '../../l10n/app_strings.dart';

String formatCutawanBytes(int bytes) {
  if (bytes <= 0) return 'غير متاح';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

class CutawanStatusNote extends StatelessWidget {
  const CutawanStatusNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: palette.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 19,
            color: palette.mutedText,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              cutawanText(context, text),
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String formatCutawanDuration(int milliseconds) {
  final seconds = milliseconds ~/ 1000;
  final minutes = seconds ~/ 60;
  final remainder = seconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:${remainder.toString().padLeft(2, '0')}';
}

class CutawanEyebrow extends StatelessWidget {
  const CutawanEyebrow(this.text, {super.key, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: palette.mutedText),
          const SizedBox(width: 7),
        ],
        Text(
          cutawanText(context, text).toUpperCase(),
          style: AppType.kicker.copyWith(color: palette.mutedText),
        ),
      ],
    );
  }
}

class CutawanPanel extends StatelessWidget {
  const CutawanPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(17),
    this.accent = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: accent ? palette.raisedSurface : palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: palette.hairline),
      ),
      child: child,
    );
  }
}

class CutawanSummaryLine extends StatelessWidget {
  const CutawanSummaryLine({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              cutawanText(context, label),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(width: 12),
          Text(cutawanText(context, value), style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}


String cutawanJobStatusLabel(ProjectJobStatus status) => switch (status) {
  ProjectJobStatus.prepared => 'جاهز للبدء',
  ProjectJobStatus.running => 'قيد التنفيذ',
  ProjectJobStatus.completed => 'مكتمل',
  ProjectJobStatus.cancelled => 'متوقف',
  ProjectJobStatus.failed => 'فشل',
};

String cutawanStageLabel(BuildContext context, String stage) {
  final normalized = stage.toLowerCase().split('_').first;
  final label = switch (normalized) {
    'queued' || 'pending' => 'في قائمة الانتظار',
    'inspecting' || 'measuring' => 'فحص الفيديو',
    'transcribing' || 'extracting' || 'uploading' => 'التفريغ الصوتي',
    'discovering' || 'candidates' => 'اكتشاف المقاطع',
    'reframing' || 'reframe' => 'تحليل التأطير',
    'captioning' => 'إعداد الترجمة',
    'rendering' || 'render' => 'التصدير',
    'validating' || 'verification' => 'التحقق من النتائج',
    'complete' || 'completed' => 'مكتمل',
    'failed' => 'فشل',
    'cancelled' => 'متوقف',
    'source' || 'prepared' => 'جاهز لبدء المعالجة',
    _ => stage,
  };
  return cutawanText(context, label);
}

class CutawanMetricCard extends StatelessWidget {
  const CutawanMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.tint,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final color = tint ?? palette.mutedText;
    return CutawanPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            cutawanText(context, label),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class CutawanStatusBadge extends StatelessWidget {
  const CutawanStatusBadge({
    super.key,
    required this.label,
    required this.status,
  });

  final String label;
  final ProjectJobStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (status) {
      ProjectJobStatus.completed => theme.colorScheme.secondary,
      ProjectJobStatus.running => theme.colorScheme.onSurfaceVariant,
      ProjectJobStatus.failed => theme.colorScheme.error,
      ProjectJobStatus.cancelled => theme.colorScheme.onSurfaceVariant,
      ProjectJobStatus.prepared => theme.colorScheme.tertiary,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.27)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            cutawanText(context, label),
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class CutawanEmptyState extends StatelessWidget {
  const CutawanEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    return CutawanPanel(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: palette.idleFillFaint,
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: Icon(icon, size: 30, color: palette.mutedText),
          ),
          const SizedBox(height: 17),
          Text(
            cutawanText(context, title),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 7),
          Text(
            cutawanText(context, description),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (action != null && onAction != null) ...[
            const SizedBox(height: 19),
            FilledButton.tonal(
              onPressed: onAction,
              child: Text(cutawanText(context, action!)),
            ),
          ],
        ],
      ),
    );
  }
}
