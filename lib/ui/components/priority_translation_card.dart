// On a library book's page: translate this book first, to the end, so it
// is ready to read later; its progress and why it waits, if it does.

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

// Package imports:
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/translation/batch_translation_service.dart';
import 'package:openlib/services/translation/book_translation_service.dart';
import 'package:openlib/services/translation/translated_epub.dart';
import 'package:openlib/services/translation/translation_cache.dart';
import 'package:openlib/services/translation/translation_engine.dart';
import 'package:openlib/services/translation/translation_estimate.dart';
import 'package:openlib/services/translation/translation_readiness.dart';
import 'package:openlib/services/translation/claude/claude_settings.dart';
import 'package:openlib/services/translation/gemini/gemini_settings.dart';
import 'package:openlib/services/files.dart' show getFilePath;
import 'package:openlib/ui/components/batch_translation_card.dart';
import 'package:openlib/ui/components/snack_bar_widget.dart';

class PriorityTranslationCard extends StatelessWidget {
  const PriorityTranslationCard(
      {super.key, required this.fileName, this.title = ''});

  /// The book's file in the library folder.
  final String fileName;

  /// The book's title, for the exported copy's name.
  final String title;

  Future<void> _start(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final engine =
        await TranslationEngines.cacheModelId().catchError((_) => null);
    if (engine == null) {
      if (context.mounted) {
        showSnackBar(context: context, message: l10n.priorityTranslateNoModel);
      }
      return;
    }
    if (!context.mounted) return;
    // With Claude: now, request by request, or in a batch for half the
    // price.
    var batch = false;
    if (await BatchTranslationService.instance.available()) {
      if (!context.mounted) return;
      final choice = await chooseBatchTranslation(context);
      if (choice == null) return;
      batch = choice;
    }
    // The progress notification needs the permission (Android 13+);
    // without it the work still runs.
    if (Platform.isAndroid) {
      await Permission.notification
          .request()
          .catchError((_) => PermissionStatus.denied);
    }
    if (batch) {
      await BatchTranslationService.instance
          .enqueue([(fileName: fileName, title: title)]);
      if (context.mounted) {
        showSnackBar(context: context, message: l10n.batchQueued(1));
      }
      return;
    }
    await BookTranslationService.instance.prioritize(fileName);
  }

  Future<void> _clear(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.translationClearBook),
        content: Text(l10n.translationClearBookConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(MaterialLocalizations.of(c).cancelButtonLabel)),
          FilledButton(
              key: const ValueKey('translationClearBookConfirm'),
              onPressed: () => Navigator.pop(c, true),
              child: Text(MaterialLocalizations.of(c).okButtonLabel)),
        ],
      ),
    );
    if (ok != true) return;
    final service = BookTranslationService.instance;
    if (service.priorityFile == fileName) await service.cancelPriority();
    await TranslationCache.deleteForBook(fileName).catchError((_) {});
    service.forgetBook(fileName);
    if (context.mounted) {
      showSnackBar(context: context, message: l10n.translationClearBookDone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final service = BookTranslationService.instance;
    final batches = BatchTranslationService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([service, batches]),
      builder: (context, _) {
        final progress = service.progress[fileName];
        final first = service.priorityFile == fileName;
        final batchJob = batches.holds(fileName) ? batches.jobFor(fileName) : null;
        final done = progress?.state == BookTranslationState.done;
        final small = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);

        final Widget body;
        if (batchJob != null) {
          body = Column(
            key: const ValueKey('priorityBatch'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.schedule_send_rounded,
                      size: 18, color: scheme.secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        '${l10n.batchQueueTitle} · '
                        '${batchStageLabel(l10n, batchJob.stage)}',
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                  TextButton(
                    key: const ValueKey('priorityBatchCancel'),
                    onPressed: () => batches.cancel(fileName),
                    child: Text(
                        MaterialLocalizations.of(context).cancelButtonLabel),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: batchJob.total > 0 ? batchJob.fraction : null,
                  minHeight: 5,
                  color: scheme.secondary,
                  backgroundColor: scheme.onSurface.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                  [
                    if (batchJob.total > 0)
                      l10n.batchBookProgress(batchJob.done, batchJob.total),
                    batchStatusLine(l10n, batches),
                  ].join(' · '),
                  style: small),
            ],
          );
        } else if (first) {
          final known = progress != null && progress.total > 0;
          final waiting =
              service.currentFile == fileName ? service.waitText(l10n) : null;
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.translate_rounded,
                      size: 18, color: scheme.secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l10n.priorityTranslating,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                  TextButton(
                    key: const ValueKey('priorityTranslateStop'),
                    onPressed: service.cancelPriority,
                    child: Text(l10n.translationNoticeStop),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: known ? progress.fraction : null,
                  minHeight: 5,
                  color: scheme.secondary,
                  backgroundColor: scheme.onSurface.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                known
                    ? l10n.priorityTranslateProgress(progress.done,
                        progress.total, (progress.fraction * 100).floor())
                    : l10n.priorityTranslatePreparing,
                key: const ValueKey('priorityTranslateProgress'),
                style: small,
              ),
              if (waiting != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(waiting,
                      key: const ValueKey('priorityTranslateWait'),
                      style: small),
                ),
            ],
          );
        } else if (done) {
          body = Row(
            children: [
              Icon(Icons.check_circle_rounded,
                  size: 18, color: scheme.secondary),
              const SizedBox(width: 8),
              Text(l10n.priorityTranslateDone,
                  key: const ValueKey('priorityTranslateDone'),
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          );
        } else {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilledButton.tonalIcon(
                key: const ValueKey('priorityTranslate'),
                onPressed: () => _start(context),
                icon: const Icon(Icons.translate_rounded, size: 18),
                label: Text(l10n.priorityTranslate),
              ),
              const SizedBox(height: 6),
              Text(l10n.priorityTranslateHint, style: small),
              _Estimate(fileName: fileName, style: small),
            ],
          );
        }
        final card = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            body,
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                _ExportButton(fileName: fileName, title: title),
                TextButton.icon(
                  key: const ValueKey('translationClearBook'),
                  onPressed: () => _clear(context),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: Text(l10n.translationClearBook),
                ),
              ],
            ),
          ],
        );
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
          decoration: BoxDecoration(
            color: scheme.onSurface.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
          ),
          child: card,
        );
      },
    );
  }
}

/// Asks how a whole book is translated with Claude: true for a batch,
/// false for now, null when the reader backs out.
Future<bool?> chooseBatchTranslation(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  Widget option(BuildContext c, bool batch) => ListTile(
        key: ValueKey(batch ? 'chooseBatch' : 'chooseRealtime'),
        leading: Icon(
            batch ? Icons.schedule_send_rounded : Icons.bolt_rounded),
        title: Text(batch
            ? l10n.batchTranslateBatch
            : l10n.batchTranslateRealtime),
        subtitle: Text(batch
            ? l10n.batchTranslateBatchHint
            : l10n.batchTranslateRealtimeHint),
        onTap: () => Navigator.pop(c, batch),
      );
  return showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(l10n.batchTranslateChoiceTitle,
                style: Theme.of(c).textTheme.titleMedium),
          ),
          option(c, false),
          option(c, true),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Makes the translated copy and opens the share sheet with it (save to
/// files, send, open in another reading app).
/// What the rest of the book will take, before it is started: paragraphs
/// left, requests, Claude's cost, the days of Gemini's free requests.
class _Estimate extends StatefulWidget {
  const _Estimate({required this.fileName, required this.style});

  final String fileName;
  final TextStyle style;

  @override
  State<_Estimate> createState() => _EstimateState();
}

class _EstimateState extends State<_Estimate> {
  TranslationEstimate? _estimate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await Future.wait([
        ClaudeSettings.instance.load(),
        GeminiSettings.instance.load(),
      ]);
      final readiness = TranslationReadiness.instance;
      await readiness.load();
      if (readiness.of(widget.fileName) == null && !kIsWeb) {
        final path = await getFilePath(widget.fileName);
        await readiness
            .countMissing({widget.fileName: path}, epubParagraphTexts);
      }
      if (!mounted) return;
      setState(() =>
          _estimate = estimateFor(readiness.of(widget.fileName)));
    } catch (_) {
      // Nothing to go by: no line.
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _estimate;
    if (e == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final String text;
    if (e.paragraphs == 0) {
      text = l10n.estimateNothingLeft;
    } else {
      text = switch (e.engine) {
        EstimateEngine.device => l10n.estimateDevice(e.paragraphs),
        EstimateEngine.gemini => e.days == null
            ? l10n.estimateCloud(e.paragraphs, e.requests)
            : l10n.estimateGeminiFree(e.paragraphs, e.requests, e.days!),
        EstimateEngine.claude => l10n.estimateClaude(e.paragraphs, e.requests,
            '\$${e.usd!.toStringAsFixed(e.usd! < 1 ? 2 : 1)}'),
      };
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(text,
          key: const ValueKey('priorityTranslateEstimate'),
          style: widget.style.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}

class _ExportButton extends StatefulWidget {
  const _ExportButton({required this.fileName, required this.title});
  final String fileName;
  final String title;

  @override
  State<_ExportButton> createState() => _ExportButtonState();
}

class _ExportButtonState extends State<_ExportButton> {
  bool _busy = false;

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final out = await exportTranslatedEpub(
          fileName: widget.fileName,
          title: widget.title.isEmpty
              ? p.basenameWithoutExtension(widget.fileName)
              : widget.title);
      if (!mounted) return;
      final file = out.file;
      if (file == null) {
        showSnackBar(
            context: context,
            message: out.total == 0
                ? l10n.translationExportFailed
                : l10n.translationExportNone);
        return;
      }
      showSnackBar(
          context: context,
          message: l10n.translationExportDone(out.translated, out.total));
      await SharePlus.instance.share(ShareParams(
          files: [XFile(file.path, mimeType: 'application/epub+zip')]));
    } catch (_) {
      if (mounted) {
        showSnackBar(context: context, message: l10n.translationExportFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
        key: const ValueKey('translationExport'),
        onPressed: _busy ? null : _export,
        icon: _busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.ios_share, size: 18),
        label: Text(AppLocalizations.of(context).translationExport),
      );
}
