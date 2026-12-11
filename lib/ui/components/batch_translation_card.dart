// Claude's batch translation at the top of the library: the books in the
// queue, how far the batches are (the API's own count of the requests
// answered), what was left, and the controls to stop or tidy it.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/translation/batch_translation_service.dart';
import 'package:openlib/services/translation/book_translation_service.dart';
import 'package:openlib/services/translation/claude/claude_api.dart';
import 'package:openlib/services/translation/claude/claude_settings.dart';

String batchStageLabel(AppLocalizations l10n, BatchJobStage stage) =>
    switch (stage) {
      BatchJobStage.queued => l10n.batchStageQueued,
      BatchJobStage.preparing => l10n.batchStagePreparing,
      BatchJobStage.translating => l10n.batchStageTranslating,
      BatchJobStage.done => l10n.batchStageDone,
      BatchJobStage.failed => l10n.batchStageFailed,
      BatchJobStage.canceled => l10n.batchStageCanceled,
    };

/// What the batches as a whole are doing, in a line.
String batchStatusLine(AppLocalizations l10n, BatchTranslationService s) {
  final r = s.requests;
  if (r.total > 0) return l10n.batchTranslationRequests(r.finished, r.total);
  if (r.held > 0) return l10n.batchTranslationWaiting(r.held);
  return l10n.batchTranslationPreparing;
}

class BatchTranslationCard extends StatelessWidget {
  const BatchTranslationCard({super.key, this.service});

  /// For tests; the app's otherwise.
  final BatchTranslationService? service;

  Future<void> _stopAll(BuildContext context, BatchTranslationService s) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.batchCancelAll),
        content: Text(l10n.batchCancelAllConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(MaterialLocalizations.of(c).cancelButtonLabel)),
          FilledButton(
              key: const ValueKey('batchCancelAllConfirm'),
              onPressed: () => Navigator.pop(c, true),
              child: Text(MaterialLocalizations.of(c).okButtonLabel)),
        ],
      ),
    );
    if (ok == true) await s.cancelAll();
  }

  @override
  Widget build(BuildContext context) {
    final s = service ?? BatchTranslationService.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final jobs = s.jobs;
        if (jobs.isEmpty) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context);
        final scheme = Theme.of(context).colorScheme;
        final small = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
        final busy = s.active.isNotEmpty;
        final r = s.requests;
        final settings = ClaudeSettings.instance;
        final saved = claudeModels.fold<double>(
            0, (n, m) => n + settings.batchSavedOf(m));
        return Container(
          key: const ValueKey('batchTranslationCard'),
          width: double.infinity,
          margin: const EdgeInsets.only(top: 8, bottom: 8),
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.schedule_send_rounded,
                      size: 18, color: scheme.secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l10n.batchQueueTitle,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                  if (busy)
                    TextButton(
                      key: const ValueKey('batchCancelAll'),
                      onPressed: () => _stopAll(context, s),
                      child: Text(l10n.batchCancelAll),
                    )
                  else
                    TextButton(
                      key: const ValueKey('batchClearFinished'),
                      onPressed: () => unawaited(s.clearFinished()),
                      child: Text(l10n.batchClearFinished),
                    ),
                ],
              ),
              if (busy) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 2),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      key: const ValueKey('batchRequestsProgress'),
                      value: r.total > 0 ? r.finished / r.total : null,
                      minHeight: 5,
                      color: scheme.secondary,
                      backgroundColor: scheme.onSurface.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(batchStatusLine(l10n, s),
                    key: const ValueKey('batchStatusLine'), style: small),
                if (s.lastError != null)
                  Text(l10n.batchApiError,
                      style: small.copyWith(color: scheme.error)),
              ],
              if (saved >= 0.01)
                Text(l10n.batchSaved('\$${saved.toStringAsFixed(2)}'),
                    style: small),
              const SizedBox(height: 4),
              for (final job in jobs.reversed) _JobRow(job: job, service: s),
            ],
          ),
        );
      },
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.job, required this.service});
  final BatchJob job;
  final BatchTranslationService service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final small = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    final icon = switch (job.stage) {
      BatchJobStage.done => job.left > 0
          ? Icons.check_circle_outline_rounded
          : Icons.check_circle_rounded,
      BatchJobStage.failed => Icons.error_outline_rounded,
      BatchJobStage.canceled => Icons.cancel_outlined,
      _ => Icons.hourglass_top_rounded,
    };
    final color = switch (job.stage) {
      BatchJobStage.failed => scheme.error,
      BatchJobStage.done => scheme.secondary,
      _ => scheme.onSurfaceVariant,
    };
    return Padding(
      key: ValueKey('batchJob-${job.fileName}'),
      padding: const EdgeInsets.only(top: 6, right: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                Text(
                  [
                    batchStageLabel(l10n, job.stage),
                    if (job.total > 0)
                      l10n.batchBookProgress(job.done, job.total),
                    if (job.stage == BatchJobStage.done && job.left > 0)
                      l10n.batchTranslationLeft(job.left),
                    if (job.stage == BatchJobStage.failed && job.error != null)
                      job.error!,
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: small,
                ),
              ],
            ),
          ),
          if (!job.stage.over)
            IconButton(
              key: ValueKey('batchCancel-${job.fileName}'),
              visualDensity: VisualDensity.compact,
              tooltip: MaterialLocalizations.of(context).cancelButtonLabel,
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: () => unawaited(service.cancel(job.fileName)),
            )
          else if (job.stage == BatchJobStage.done && job.left > 0)
            TextButton(
              key: ValueKey('batchFinishRest-${job.fileName}'),
              onPressed: () => unawaited(
                  BookTranslationService.instance.prioritize(job.fileName)),
              child: Text(l10n.batchFinishRest),
            ),
        ],
      ),
    );
  }
}
