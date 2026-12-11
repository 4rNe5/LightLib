// Settings → Sync → E-ink reader (USB): the package for the e-ink reader
// without a network, made on this phone from its own books
// (eink_device_package.dart) - no account and nothing downloaded - and
// saved in the phone's Download folder.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/database.dart';
import 'package:openlib/services/sync/eink_device_package.dart';
import 'package:openlib/services/translation/translation_model_store.dart'
    show translationTargetLanguagePref;
import 'package:openlib/services/translation/translation_models.dart';
import 'package:openlib/ui/components/eink_export_panel.dart';

class EinkExportPage extends StatefulWidget {
  const EinkExportPage({super.key});

  @override
  State<EinkExportPage> createState() => _EinkExportPageState();
}

class _EinkExportPageState extends State<EinkExportPage> {
  List<EinkDeviceBook>? _books;
  String _target = translationLanguages.first.code;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final target = await MyLibraryDb.instance
          .getPreference(translationTargetLanguagePref)
          .catchError((_) => null);
      final books = await einkDeviceBooks();
      if (!mounted) return;
      setState(() {
        _target = languageForCode(target as String?).code;
        _books = books;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<EinkMade> _make(List<EinkChoice> chosen,
      {required void Function(int done, int total) onProgress,
      String? translateTo,
      required String style}) async {
    final ids = {for (final c in chosen) c.id};
    final made = await einkPackageOnDevice(
      [
        for (final b in _books ?? const <EinkDeviceBook>[])
          if (ids.contains(b.book.id)) b.book,
      ],
      translateTo: translateTo,
      style: style,
      onProgress: onProgress,
    );
    final l10n = mounted ? AppLocalizations.of(context) : null;
    final name = p.basename(made.file.path);
    return EinkMade(
      l10n == null
          ? name
          : made.inDownloads
              ? l10n.einkUsbSavedDownloads(name)
              : l10n.einkUsbSavedApp(made.file.path),
      missing: made.report.missing,
      share: () => SharePlus.instance.share(ShareParams(
          files: [XFile(made.file.path, mimeType: 'application/zip')])),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final books = _books;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.einkUsbTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: EinkExportPanel(
                key: const ValueKey('einkExportPanel'),
                hint: l10n.einkUsbHintDevice,
                translatedHint: l10n.einkUsbTranslatedHintDevice,
                blocked: _error != null
                    ? l10n.einkUsbFailed('$_error')
                    : books != null && books.isEmpty
                        ? l10n.einkUsbEmptyDevice
                        : null,
                books: books == null
                    ? null
                    : [
                        for (final b in books)
                          EinkChoice(
                            id: b.book.id,
                            title: b.book.title.isEmpty
                                ? b.book.fileName
                                : b.book.title,
                            author: b.book.author,
                            sizeBytes: b.sizeBytes,
                            fraction: b.reading.finished
                                ? 1
                                : b.reading.fraction,
                            reading: b.reading.started && !b.reading.finished,
                          ),
                      ],
                counts: books == null
                    ? null
                    : (lang, style) =>
                        einkDeviceTranslatedCounts(books, lang, style),
                translateTo: _target,
                lightNovel: TranslationStyle.lightNovel,
                listHeight: MediaQuery.sizeOf(context).height * 0.5,
                make: _make,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
