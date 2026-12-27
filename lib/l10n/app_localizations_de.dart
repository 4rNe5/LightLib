// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'LightLib';

  @override
  String get navHome => 'Start';

  @override
  String get navSearch => 'Suche';

  @override
  String get navMyLibrary => 'Meine Bibliothek';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get add => 'Hinzufügen';

  @override
  String get delete => 'Löschen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get advancedSearch => 'Erweiterte Suche';

  @override
  String get author => 'Autor';

  @override
  String get publisher => 'Verlag';

  @override
  String get searchLibraryHint =>
      'Bibliothek durchsuchen (Titel, Autor, Verlag, Jahr)';

  @override
  String get newCollection => 'Neue Sammlung';

  @override
  String get noResultsFound => 'Keine Ergebnisse gefunden';

  @override
  String resultsFor(String query) {
    return 'Ergebnisse für \'$query\'';
  }

  @override
  String get followSystem => 'Dem System folgen';

  @override
  String get lightTheme => 'Helles Design';

  @override
  String get darkTheme => 'Dunkles Design';

  @override
  String get languageSetting => 'Sprache';

  @override
  String get systemLanguage => 'Systemstandard';

  @override
  String get enableNotifications => 'Benachrichtigungen aktivieren';

  @override
  String get notificationsExplanation =>
      'LightLib benötigt die Berechtigung für Benachrichtigungen, um den Download-Fortschritt im Hintergrund anzuzeigen. So behalten Sie Ihre Buch-Downloads auch im minimierten Zustand im Blick.';

  @override
  String get maybeLater => 'Vielleicht später';

  @override
  String get enable => 'Aktivieren';

  @override
  String get statusUnread => 'Ungelesen';

  @override
  String get statusInProgress => 'In Bearbeitung';

  @override
  String get statusCompleted => 'Fertig';

  @override
  String get collectionNameHint => 'z. B. Favoriten, Science-Fiction';

  @override
  String get manageCollectionsHint =>
      'Halten Sie ein Buch lange gedrückt, um seine Sammlungen zu verwalten';

  @override
  String get results => 'Ergebnisse';

  @override
  String get loading => 'Wird geladen...';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get about => 'Über';

  @override
  String get aboutDescription =>
      'Eine Open-Source-App zum Herunterladen und Lesen von Büchern aus Schattenbibliotheken (Anna\'s Archive).';

  @override
  String get aboutForkNote =>
      'Dies ist eine Fork-Version, gepflegt von warreth für den persönlichen Gebrauch und Community-Updates.';

  @override
  String get aboutOriginalNote =>
      'Original-App von dstark5 (https://github.com/dstark5/Openlib).';

  @override
  String get version => 'Version';

  @override
  String get github => 'Github';

  @override
  String get thisForkByWarreth => 'Dieser Fork (von warreth)';

  @override
  String get reportAnIssue => 'Problem melden';

  @override
  String get originalProject => 'Original-Projekt (von dstark5)';

  @override
  String get licence => 'Lizenz';

  @override
  String get gplLicense => 'GPL v3.0 Lizenz';

  @override
  String couldNotLaunch(String url) {
    return 'Konnte $url nicht öffnen';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get searchProvidersSection => 'Suchanbieter';

  @override
  String get libraryInstancesSection => 'Bibliothek & Instanzen';

  @override
  String get appearanceSection => 'Erscheinungsbild';

  @override
  String get generalSection => 'Allgemein';

  @override
  String get readerSection => 'Leser';

  @override
  String get advancedSection => 'Erweitert';

  @override
  String get backupSection => 'Sicherung';

  @override
  String get updatesSection => 'Updates';

  @override
  String get aboutSection => 'Über';

  @override
  String get archiveInstance => 'Archiv-Instanz';

  @override
  String get mirrorsAndProviders => 'Spiegel & Anbieter';

  @override
  String get fontSizeTitle => 'Schriftgröße';

  @override
  String scaleValue(String value) {
    return 'Skalierung: ${value}x';
  }

  @override
  String get preview => 'Vorschau';

  @override
  String get storageLocation => 'Speicherort';

  @override
  String get openPdfExternally => 'PDF extern öffnen';

  @override
  String get useDefaultPdfViewer => 'Standard-PDF-Viewer verwenden';

  @override
  String get openEpubExternally => 'EPUB extern öffnen';

  @override
  String get useDefaultEpubReader => 'Standard-EPUB-Reader verwenden';

  @override
  String get manualDownloadButton => 'Manuelle Download-Schaltfläche';

  @override
  String get backgroundVerification => 'Verifizierung im Hintergrund';

  @override
  String get backgroundVerificationHint =>
      'Löst DDoS-Prüfungen unsichtbar. Auf manchen Geräten schlägt das fehl - ausschalten, um stattdessen in einem sichtbaren Fenster zu prüfen';

  @override
  String get backgroundVerificationFix =>
      'Falls die Verifizierung immer wieder fehlschlägt, deaktiviere \"Verifizierung im Hintergrund\" in den Einstellungen - manche Geräte können Prüfungen nicht unsichtbar lösen.';

  @override
  String get showManualDownloadHint =>
      'Schaltfläche zum manuellen Starten von Downloads anzeigen';

  @override
  String get donationKeyTitle => 'Anna\'s Archive Spende-Schlüssel';

  @override
  String get enterKeyForFasterDownloads =>
      'Schlüssel für schnellere Downloads eingeben';

  @override
  String get aboutOpenlib => 'Über LightLib';

  @override
  String get redoOnboarding => 'Onboarding wiederholen';

  @override
  String get resetAppSetup => 'App-Setup zurücksetzen und neu starten';

  @override
  String get exportLogs => 'Protokolle exportieren';

  @override
  String get shareDiagnosticLogs => 'Diagnoseprotokolle teilen (letzte 5 Min.)';

  @override
  String failedExportLogs(String error) {
    return 'Protokolle konnten nicht exportiert werden: $error';
  }

  @override
  String get donationKeyDialog => 'Spende-Schlüssel';

  @override
  String get enterYourKey => 'Schlüssel eingeben';

  @override
  String get instanceChanged => 'Instanz erfolgreich geändert';

  @override
  String rankingFailed(String error) {
    return 'Rangfolge fehlgeschlagen: $error';
  }

  @override
  String get autoRankInstances => 'Instanzen automatisch sortieren';

  @override
  String get sortBySpeedOnStartup =>
      'Beim Start automatisch nach Geschwindigkeit sortieren';

  @override
  String get rankInstancesNow => 'Instanzen jetzt sortieren';

  @override
  String onLatestVersion(String version) {
    return 'Sie nutzen die neueste Version ($version)';
  }

  @override
  String failedCheckUpdates(String error) {
    return 'Update-Prüfung fehlgeschlagen: $error';
  }

  @override
  String get includeBetaUpdates => 'Beta-Updates einbeziehen';

  @override
  String get getPreReleaseVersions => 'Vorabversionen erhalten';

  @override
  String get checkForUpdates => 'Nach Updates suchen';

  @override
  String get backupSaved => 'Sicherung gespeichert';

  @override
  String failedExportBackup(String error) {
    return 'Sicherung konnte nicht exportiert werden: $error';
  }

  @override
  String get backupRestored => 'Sicherung wiederhergestellt';

  @override
  String failedImportBackup(String error) {
    return 'Sicherung konnte nicht importiert werden: $error';
  }

  @override
  String get atLeastOneSource => 'Mindestens eine Suchquelle ist erforderlich';

  @override
  String rankedFastest(String name, String time) {
    return 'Sortiert! Schnellste: $name (${time}ms)';
  }

  @override
  String get rankingComplete => 'Sortierung abgeschlossen';

  @override
  String get providerSourceOriginal =>
      'Wird zuletzt durchsucht - durch DDoS-Guard geschützt';

  @override
  String get providerLibgenCatalog =>
      'Schnelle, direkte Downloads - wird zuerst durchsucht';

  @override
  String get providerZlibMirrors =>
      'Spiegel wechseln; Anmeldung kann nötig sein';

  @override
  String get themeTitle => 'Design';

  @override
  String get saveBackupTitle => 'Sicherung speichern';

  @override
  String get pickBackupFile => 'Sicherungsdatei auswählen';

  @override
  String get notABackup => 'Diese Datei ist keine LightLib-Sicherung';

  @override
  String get donationKeyHelper =>
      'Wird für schnellere Downloads auf Anna\'s Archive verwendet';

  @override
  String get mirrorsTestedRanked =>
      'Spiegel getestet und nach Geschwindigkeit sortiert';

  @override
  String testingFailed(String error) {
    return 'Test fehlgeschlagen: $error';
  }

  @override
  String get addCustomMirror => 'Benutzerdefinierten Spiegel hinzufügen';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameHint => 'z. B. Mein LibGen-Spiegel';

  @override
  String get serviceLabel => 'Dienst';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://example.com';

  @override
  String get pleaseFillAllFields => 'Bitte alle Felder ausfüllen';

  @override
  String get enterValidUrl =>
      'Bitte eine gültige URL mit http:// oder https:// eingeben';

  @override
  String get mirrorAdded => 'Spiegel erfolgreich hinzugefügt';

  @override
  String get deleteMirror => 'Spiegel löschen';

  @override
  String deleteMirrorConfirm(String name) {
    return 'Möchten Sie \"$name\" wirklich löschen?';
  }

  @override
  String get mirrorDeleted => 'Spiegel gelöscht';

  @override
  String get cannotDeleteDefaultMirrors =>
      'Standard-Spiegel können nicht gelöscht werden';

  @override
  String get manageMirrors => 'Spiegel verwalten';

  @override
  String get noMirrorsAvailable => 'Keine Spiegel verfügbar';

  @override
  String errorLabel(String error) {
    return 'Fehler: $error';
  }

  @override
  String get addMirror => 'Spiegel hinzufügen';

  @override
  String get testRankMirrors =>
      'Spiegel testen und nach Geschwindigkeit sortieren';

  @override
  String get unreachable => 'nicht erreichbar';

  @override
  String get open => 'Öffnen';

  @override
  String get unableToOpenFile => 'Datei konnte nicht geöffnet werden!';

  @override
  String get openInSite => 'Auf der Seite öffnen';

  @override
  String get bookDeleted => 'Buch wurde gelöscht!';

  @override
  String get deleteBook => 'Buch löschen';

  @override
  String get deletePermanentWarning =>
      'Dies ist dauerhaft und kann nicht rückgängig gemacht werden';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get showBlockedContent => 'Gesperrten Seiteninhalt anzeigen';

  @override
  String get verifyInBrowser => 'Im Browser verifizieren';

  @override
  String get manualVerificationRequired =>
      'Manuelle Verifizierung erforderlich';

  @override
  String get systemBrowser => 'Systembrowser';

  @override
  String get embeddedBrowser => 'Eingebetteter Browser';

  @override
  String get unableToOpenVerification =>
      'Verifizierungsseite konnte nicht geöffnet werden – keine URL verfügbar';

  @override
  String get blockedPageContent => 'Gesperrter Seiteninhalt';

  @override
  String get copiedToClipboard => 'In die Zwischenablage kopiert';

  @override
  String get gotIt => 'Verstanden!';

  @override
  String get copy => 'Kopieren';

  @override
  String get tryUsingVpn => 'Versuchen Sie ein VPN';

  @override
  String get trending => 'Beliebt';

  @override
  String get genres => 'Genres';

  @override
  String get copiedBookPath => 'Buchpfad in die Zwischenablage kopiert';

  @override
  String get pauseDownload => 'Download anhalten';

  @override
  String get resumeDownload => 'Download fortsetzen';

  @override
  String get cancelDownload => 'Download abbrechen';

  @override
  String get copiedBookLink => 'Buchlink in die Zwischenablage kopiert';

  @override
  String get noMirrors => 'Keine Spiegel verfügbar!';

  @override
  String get downloadLinksFailed =>
      'Download-Links konnten nicht geladen werden. Versuche es erneut oder wähle eine andere Quelle.';

  @override
  String get addToMyLibrary => 'Zu Meiner Bibliothek hinzufügen';

  @override
  String get downloadStartedBackground => 'Download im Hintergrund gestartet';

  @override
  String get bookDownloaded => 'Buch wurde heruntergeladen!';

  @override
  String get selectStorageToContinue =>
      'Bitte wählen Sie einen Speicherordner aus, um fortzufahren';

  @override
  String get getStarted => 'Loslegen';

  @override
  String get next => 'Weiter';

  @override
  String get welcomeTitle => 'Willkommen bei LightLib';

  @override
  String get welcomeSubtitle =>
      'Japanese light novels as they were written, with a translation beside them. A few choices first.';

  @override
  String get whereToStoreBooks => 'Wo sollen Ihre Bücher gespeichert werden?';

  @override
  String get noPathSelected => 'Kein Pfad ausgewählt';

  @override
  String get selectFolder => 'Ordner auswählen';

  @override
  String get storageScanNote =>
      'Wir durchsuchen diesen Ordner nur nach PDF-/EPUB-Dateien. Unterordner werden nicht eingescannt.';

  @override
  String get automaticUpdates => 'Automatische Updates';

  @override
  String get enableAutoUpdates => 'Auto-Updates aktivieren';

  @override
  String get autoUpdatesFdroidNote =>
      'Nicht empfohlen bei Installation über F-Droid (F-Droid verwaltet die Updates).';

  @override
  String get enableBetaUpdatesOnboarding => 'Beta-Updates aktivieren';

  @override
  String get betaUpdatesNote =>
      'Vorabversionen (Beta-Updates) erhalten, wenn verfügbar.';

  @override
  String get supportAnnasArchive => 'Anna\'s Archive unterstützen';

  @override
  String get donationPitch =>
      'Eine Spende an Anna\'s Archive ermöglicht schnellere Downloads und hilft, den Dienst für alle am Laufen zu halten. Sie können Ihren geheimen Schlüssel unten eingeben.';

  @override
  String get annasSecretKey => 'Geheimer Schlüssel von Anna\'s Archive';

  @override
  String get supportThisApp => 'Diese App unterstützen';

  @override
  String get sponsorPitch =>
      'Wenn Ihnen diese App gefällt, ziehen Sie in Betracht, die Entwicklung zu unterstützen. So kann ich mehr Zeit in die Verbesserung stecken!';

  @override
  String get sponsorOnGithub => 'Auf GitHub sponsern';

  @override
  String get stayUpdated => 'Auf dem Laufenden bleiben';

  @override
  String get notifyOnComplete =>
      'Benachrichtigung erhalten, wenn Downloads abgeschlossen sind.';

  @override
  String get chooseTheme => 'Design wählen';

  @override
  String get lightThemeShort => 'Hell';

  @override
  String get darkThemeShort => 'Dunkel';

  @override
  String get verifyingAccess => 'Zugriff wird verifiziert';

  @override
  String get done => 'Fertig';

  @override
  String get nothingToRead => 'Nichts auf dieser Seite zu lesen';

  @override
  String get noVoiceAvailable => 'Keine Stimme für das Vorlesen verfügbar';

  @override
  String get pauseReadingAloud => 'Vorlesen anhalten';

  @override
  String get resumeReadingAloud => 'Vorlesen';

  @override
  String get stopReadingAloud => 'Vorlesen beenden';

  @override
  String get speechSpeed => 'Sprechgeschwindigkeit';

  @override
  String get decreaseFontSize => 'Schriftgröße verkleinern';

  @override
  String get increaseFontSize => 'Schriftgröße vergrößern';

  @override
  String get close => 'Schließen';

  @override
  String get sortLibrary => 'Bibliothek sortieren';

  @override
  String get reloadHealthData => 'Gesundheitsdaten neu laden';

  @override
  String addServiceMirror(String title) {
    return '$title-Spiegel hinzufügen';
  }

  @override
  String get deleteMirrorTooltip => 'Spiegel löschen';

  @override
  String get ttsEngineMissing =>
      'Keine Sprachausgabe-Engine gefunden. Installiere eine (z.B. Sprachdienste) in den Systemeinstellungen.';

  @override
  String get previousPage => 'Vorherige Seite';

  @override
  String get nextPage => 'Nächste Seite';

  @override
  String searchingOn(String source) {
    return 'Ergebnisse von $source';
  }

  @override
  String get sourceLibgen => 'LibGen';

  @override
  String get sourceZlib => 'Z-Library';

  @override
  String get sourceAnnas => 'Anna\'s Archive';

  @override
  String downloadFrom(String source) {
    return 'Download von $source';
  }

  @override
  String get tryingNextSource =>
      'Keine Ergebnisse, nächste Quelle wird versucht…';

  @override
  String get slowMirrorsSkipped => 'Schnellere Spiegel werden verwendet';

  @override
  String whatsNewTitle(String version) {
    return 'Neu in $version';
  }

  @override
  String get whatsNewIntro =>
      'LightLib wurde aktualisiert. Das hat sich geändert.';

  @override
  String get whatsNewTabFeatures => 'Neue Funktionen';

  @override
  String get whatsNewTabSources => 'Quellen & Mirror';

  @override
  String get whatsNewProvidersHint =>
      'Dieses Release fügt neue Suchanbieter und Mirror hinzu. Aktualisiere deine Liste, um tote Mirror zu entfernen und die neuen hinzuzufügen; alle drei Suchanbieter werden aktiviert.';

  @override
  String get whatsNewUpdateInstances => 'Mirror-Liste aktualisieren';

  @override
  String get whatsNewInstancesUpdated => 'Mirror-Liste aktualisiert';

  @override
  String get whatsNewContinue => 'Weiter';

  @override
  String get whatsNewFeatureSpeed =>
      'Downloads starten schneller: keine Mirror-Prüfung mehr, schnelle Hosts zuerst, langsame IPFS-Gateways zuletzt.';

  @override
  String get whatsNewFeatureSourceLabels =>
      'Jedes Suchergebnis und jeder Download zeigt jetzt, aus welchem Katalog er stammt.';

  @override
  String get whatsNewFeatureCovers =>
      'Fehlende LibGen-Cover werden von der Detailseite des Buchs geladen.';

  @override
  String get zlibRecommendationsTitle => 'Das könnte dich auch interessieren';

  @override
  String get zlibRecommendationsLoadMore => 'Mehr laden';

  @override
  String get zlibRecommendationsLoadFailed =>
      'Weitere Bücher konnten nicht geladen werden';

  @override
  String get searchingSources => 'Suche läuft…';

  @override
  String searchingSource(String source) {
    return 'Suche in $source…';
  }

  @override
  String tryingNextSourceNamed(String previous, String source) {
    return 'Nichts in $previous, versuche $source…';
  }

  @override
  String get translationTranslate => 'Übersetzen';

  @override
  String get translationShowOriginal => 'Original anzeigen';

  @override
  String get translationNoModel => 'Noch kein Übersetzungsmodell installiert.';

  @override
  String get translationNoGeminiKey =>
      'Für Übersetzungen einen Gemini-API-Schlüssel hinzufügen.';

  @override
  String get translationOpenSettings => 'Einrichten';

  @override
  String get translationLoadingModel =>
      'Übersetzungsmodell wird vorbereitet… (beim ersten Mal einige Minuten)';

  @override
  String translationTranslating(int count, String device) {
    return 'Übersetze · noch $count · $device';
  }

  @override
  String translationReady(String device) {
    return 'Auf diesem Gerät übersetzt · $device';
  }

  @override
  String get translationPaused => 'Übersetzung pausiert';

  @override
  String get translationFailed => 'Das Übersetzungsmodell konnte nicht laufen.';

  @override
  String get translationSettingsTitle => 'Übersetzung auf dem Gerät';

  @override
  String get translationSettingsSubtitle =>
      'Bücher im Reader mit einem lokalen KI-Modell übersetzen';

  @override
  String get translationTargetLanguage => 'Übersetzen in';

  @override
  String get translationModels => 'Modelle';

  @override
  String get translationModelsHint =>
      'LiteRT läuft auf der GPU und weicht auf die CPU aus. Die GGUF-Datei ist für Geräte, auf denen LiteRT nicht läuft.';

  @override
  String get translationRecommended => 'empfohlen';

  @override
  String get translationDownload => 'Herunterladen';

  @override
  String translationDownloadConfirm(String size) {
    return 'Es werden $size heruntergeladen. Nutze nach Möglichkeit WLAN. Die Datei bleibt auf dem Gerät.';
  }

  @override
  String get translationVerifying => 'Datei wird geprüft…';

  @override
  String translationDownloadFailed(String error) {
    return 'Download fehlgeschlagen: $error';
  }

  @override
  String get translationInUse => 'Aktiv';

  @override
  String get translationUse => 'Verwenden';

  @override
  String get translationDeleteConfirm => 'Diese Modelldatei vom Gerät löschen?';

  @override
  String get translationImportModel =>
      'Modelldatei importieren (.litertlm / .gguf)';

  @override
  String get translationNotAModel => 'Wähle eine .litertlm- oder .gguf-Datei.';

  @override
  String get translationImported => 'Modell importiert und ausgewählt.';

  @override
  String get translationImportFailed =>
      'Die Modelldatei konnte nicht importiert werden.';

  @override
  String get translationBatteryNote =>
      'Übersetzt werden nur die sichtbaren und einige folgende Absätze; Ergebnisse werden gespeichert. Im Hintergrund pausiert die Übersetzung.';

  @override
  String get translationClearCache => 'Gespeicherte Übersetzungen löschen';

  @override
  String get translationCacheCleared => 'Gespeicherte Übersetzungen gelöscht.';

  @override
  String get importBooks => 'EPUB / PDF importieren';

  @override
  String get importBooksFailed =>
      'Die Dateiauswahl konnte nicht geöffnet werden.';

  @override
  String importBooksResult(int imported, int existing, int failed) {
    return 'Hinzugefügt $imported · schon vorhanden $existing · fehlgeschlagen $failed';
  }

  @override
  String get translationAutoLibrary =>
      'Bibliotheksbücher im Hintergrund übersetzen';

  @override
  String get translationAutoLibraryHint =>
      'Aus, bis du es einschaltest. Langsam und schonend: Pause nach jedem Absatz, wartet beim Lesen oder wenn das Gerät warm oder der Akku schwach ist, und läuft mit einer Benachrichtigung weiter, wenn du die App verlässt. Übersetzungen werden neben jedem Buch gespeichert.';

  @override
  String get translationBookDone => 'Fertig';

  @override
  String get readerViewOptions => 'Ansicht';

  @override
  String get readerLayoutScroll => 'Scrollen';

  @override
  String get readerLayoutPagesLtr => 'Seiten (links nach rechts)';

  @override
  String get readerLayoutPagesRtl => 'Seiten (rechts nach links, Manga)';

  @override
  String get readerFonts => 'Schriften';

  @override
  String get fontsSettingsSubtitle =>
      'Schriften für koreanischen, japanischen und lateinischen Text';

  @override
  String get fontsHint =>
      'Jede Schrift nutzt ihre eigene Schriftart. Google Fonts werden einmal geladen und funktionieren danach offline. Du kannst auch eine .ttf- oder .otf-Datei importieren.';

  @override
  String get fontKorean => 'Koreanischer Text';

  @override
  String get fontJapanese => 'Japanischer Text';

  @override
  String get fontLatin => 'Lateinischer Text';

  @override
  String get fontSystem => 'Systemstandard';

  @override
  String get fontFile => 'Datei';

  @override
  String get fontImport => 'Schriftdatei importieren (.ttf / .otf)';

  @override
  String fontImported(String family) {
    return 'Schrift importiert: $family';
  }

  @override
  String get fontImportFailed => 'Die Schrift konnte nicht importiert werden.';

  @override
  String get readerThemesSettings => 'Themen & Einstellungen';

  @override
  String get readerThemeOriginal => 'Original';

  @override
  String get readerThemePaper => 'Papier';

  @override
  String get readerThemeCalm => 'Ruhig';

  @override
  String get readerThemeQuiet => 'Leise';

  @override
  String get readerThemeBold => 'Fett';

  @override
  String get readerThemeNight => 'Nacht';

  @override
  String get readerLayout => 'Layout';

  @override
  String get readerLayoutPagesShort => 'Seiten';

  @override
  String get readerLayoutMangaShort => 'Manga';

  @override
  String get readerFont => 'Schrift';

  @override
  String get readerAllFonts => 'Schriften je Sprache';

  @override
  String get readerCustomize => 'Anpassen';

  @override
  String get readerFontSize => 'Textgröße';

  @override
  String get readerLineSpacing => 'Zeilenabstand';

  @override
  String get readerLetterSpacing => 'Zeichenabstand';

  @override
  String get readerMargins => 'Ränder';

  @override
  String get readerJustify => 'Blocksatz';

  @override
  String get readerBoldText => 'Fetter Text';

  @override
  String get readerReset => 'Zurücksetzen';

  @override
  String get readerContents => 'Inhalt';

  @override
  String get libraryContinueReading => 'Weiterlesen';

  @override
  String get libraryAllBooks => 'Alle Bücher';

  @override
  String libraryBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bücher',
      one: '1 Buch',
    );
    return '$_temp0';
  }

  @override
  String get libraryNoMatches => 'Keine Bücher entsprechen den Filtern';

  @override
  String get libraryEmpty => 'Deine Bibliothek ist leer';

  @override
  String get libraryEmptyHint =>
      'Importiere eigene EPUB- oder PDF-Dateien, um mit dem Lesen zu beginnen.';

  @override
  String get bookGenre => 'Genre';

  @override
  String get bookCollections => 'Sammlungen';

  @override
  String get genreAll => 'Alle';

  @override
  String get genreNone => 'Kein Genre';

  @override
  String get genreLightNovel => 'Light Novel';

  @override
  String get genreComic => 'Comics';

  @override
  String get genreNovel => 'Roman';

  @override
  String get genreEnglishNovel => 'Englische Romane';

  @override
  String get genreEssay => 'Essay';

  @override
  String get genreScience => 'Wissenschaft';

  @override
  String get genreHumanities => 'Geisteswissenschaften';

  @override
  String get genreBusiness => 'Wirtschaft';

  @override
  String get genrePaper => 'Fachartikel';

  @override
  String get genreTextbook => 'Lehrbücher';

  @override
  String get genreOther => 'Sonstiges';

  @override
  String get translationLightNovelStyle => 'Light-Novel-Stil';

  @override
  String get translationLightNovelStyleHint =>
      'Erhält Du- und Sie-Form, Sprechweisen der Figuren, Anreden und Lautmalerei. Für Sachbücher ausschalten. Jeder Stil speichert eigene Übersetzungen.';

  @override
  String get libraryBookOptions => 'Buchoptionen';

  @override
  String get libraryRecentlyAdded => 'Zuletzt hinzugefügt';

  @override
  String get libraryReadingNow => 'Lese ich gerade';

  @override
  String libraryFinishedCount(int count) {
    return '$count beendet';
  }

  @override
  String get recentSearches => 'Letzte Suchen';

  @override
  String get clearAll => 'Alle löschen';

  @override
  String get removeFromHistory => 'Aus dem Verlauf entfernen';

  @override
  String get searchHistoryFill => 'Suche bearbeiten';

  @override
  String get showMore => 'Mehr anzeigen';

  @override
  String get showLess => 'Weniger anzeigen';

  @override
  String get searchHistorySection => 'Suchverlauf';

  @override
  String get saveSearchHistory => 'Suchverlauf speichern';

  @override
  String get saveSearchHistoryHint => 'Letzte Suchen im Suche-Tab anzeigen';

  @override
  String get clearSearchHistory => 'Suchverlauf löschen';

  @override
  String savedSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gespeicherte Suchen',
      one: '1 gespeicherte Suche',
      zero: 'Keine gespeicherten Suchen',
    );
    return '$_temp0';
  }

  @override
  String get searchHistoryCleared => 'Suchverlauf gelöscht';

  @override
  String get themeSystemShort => 'System';

  @override
  String get themeLightShort => 'Hell';

  @override
  String get themeDarkShort => 'Dunkel';

  @override
  String get recapTitle => 'Lesebilanz';

  @override
  String get recapCheckpoints => 'Meilensteine';

  @override
  String get recapBooksUnit => '';

  @override
  String get recapDaysUnit => '';

  @override
  String get recapAllCheckpoints => 'Alle Meilensteine erreicht!';

  @override
  String recapToNextCheckpoint(int remaining, int next) {
    return 'Noch $remaining bis $next';
  }

  @override
  String get recapStreak => 'Tage in Folge';

  @override
  String get recapStreakStart => 'Heute lesen und starten';

  @override
  String recapLongestStreak(int days) {
    return 'Rekord: $days T.';
  }

  @override
  String get recapLastFourWeeks => 'Letzte 4 Wochen';

  @override
  String recapReadingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Lesetage',
      one: '1 Lesetag',
    );
    return '$_temp0';
  }

  @override
  String recapMonthTitle(String monthName) {
    return '$monthName im Rückblick';
  }

  @override
  String get recapFinishedThisMonth => 'diesen Monat beendet';

  @override
  String get recapGenreMix => 'Genre-Mix';

  @override
  String get translationPromptFormat => 'Prompt-Format';

  @override
  String get translationPromptFormatHint =>
      'Wie Anfragen an dieses Modell formuliert werden. Übersetzungsmodelle arbeiten am besten mit ihrem Trainingsformat; Automatisch wählt es anhand des Modells.';

  @override
  String promptFormatAuto(String format) {
    return 'Automatisch ($format)';
  }

  @override
  String get promptFormatGeneral => 'Allgemein (Gemma u. a.)';

  @override
  String get promptFormatHyMt => 'Hy-MT-Übersetzungsmodell';

  @override
  String get promptFormatJaKo => 'Japanisch→Koreanisch-Dialogmodell';

  @override
  String get promptFormatKoreanOnly =>
      'Dieses Format übersetzt nur ins Koreanische. Für andere Sprachen wird das allgemeine Format verwendet.';

  @override
  String translationSomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Absätze konnten nicht übersetzt werden',
      one: '1 Absatz konnte nicht übersetzt werden',
    );
    return '$_temp0';
  }

  @override
  String get translationReadyPlain => 'Auf dem Gerät übersetzt';

  @override
  String translationNeedsRam(int gb) {
    return 'ab $gb GB RAM';
  }

  @override
  String get translationFaster => 'schneller';

  @override
  String get translationChargingOnly => 'Nur beim Laden';

  @override
  String get translationChargingOnlyHint =>
      'Wartet auf ein Ladegerät, damit kein Akku dafür verbraucht wird.';

  @override
  String get translationDevice => 'Prozessor';

  @override
  String get translationDeviceAuto => 'Zuerst GPU (schneller)';

  @override
  String get translationDeviceCpu => 'CPU (GPU bleibt für den Bildschirm)';

  @override
  String get translationDeviceHint =>
      'Ruckelt das Scrollen beim Übersetzen, probiere die CPU: langsamer, aber der Bildschirm behält die GPU.';

  @override
  String get translationNoticeChannel => 'Hintergrundübersetzung';

  @override
  String get translationNoticeTitle => 'Bibliotheksbücher werden übersetzt';

  @override
  String translationNoticeProgress(String title, int percent) {
    return '$title · $percent %';
  }

  @override
  String translationNoticeCount(int done, int total, int book, int books) {
    return '$done/$total Absätze · Buch $book von $books';
  }

  @override
  String get translationNoticeStop => 'Beenden';

  @override
  String get translationNoticeDone => 'Bibliotheksübersetzung fertig';

  @override
  String translationNoticeDoneCount(int count) {
    return 'Übersetzte Bücher: $count';
  }

  @override
  String get translationWaitReading => 'Wartet, während du liest';

  @override
  String get translationWaitAppClosed => 'Geht weiter, wenn die App offen ist';

  @override
  String get translationWaitWarm => 'Gerät ist warm, Pause';

  @override
  String get translationWaitBattery => 'Akku schwach, pausiert bis zum Laden';

  @override
  String get translationWaitPowerSave => 'Energiesparmodus an, pausiert';

  @override
  String get translationWaitCharger => 'Wartet auf ein Ladegerät';

  @override
  String get readerWriting => 'Schreibrichtung';

  @override
  String get readerWritingAuto => 'Buch';

  @override
  String get readerWritingHorizontal => 'Waagerecht';

  @override
  String get readerWritingVertical => 'Senkrecht';

  @override
  String get readerLoadFailed => 'Dieses Buch konnte nicht angezeigt werden.';

  @override
  String get readerOpenSimple => 'Im einfachen Reader öffnen';

  @override
  String get ok => 'OK';

  @override
  String get downloadPreparing => 'Wird vorbereitet…';

  @override
  String get downloadStartedTitle => 'Download gestartet';

  @override
  String get downloadStartedBody =>
      'Es kommt in deine Bibliothek, sobald es fertig ist. Die Benachrichtigung zeigt den Fortschritt.';

  @override
  String get downloadFastBadge => 'Schneller Download';

  @override
  String get downloadNotStartedTitle => 'Download konnte nicht starten';

  @override
  String get updateAvailableTitle => 'Eine neue Version ist da';

  @override
  String get updateReadyTitle => 'Update bereit zur Installation';

  @override
  String get updateChangesTitle => 'Änderungen';

  @override
  String get updateNoNotes => 'Keine Änderungsnotizen für diesen Build.';

  @override
  String get updateDownloading => 'Wird heruntergeladen…';

  @override
  String get updateDownloadFailed =>
      'Das Update konnte nicht heruntergeladen werden.';

  @override
  String get updateDownloadInstall => 'Herunterladen und installieren';

  @override
  String updateDownloadInstallSize(String size) {
    return 'Herunterladen und installieren · $size';
  }

  @override
  String get updateInstallNow => 'Jetzt installieren';

  @override
  String get updateLater => 'Später';

  @override
  String get updateViewOnGithub => 'GitHub';

  @override
  String get updateAction => 'Aktualisieren';

  @override
  String get autoDownloadUpdates => 'Updates automatisch herunterladen';

  @override
  String get autoDownloadUpdatesHint =>
      'Neue Builds werden über WLAN geladen und sind sofort installierbar';

  @override
  String get releaseHistoryTitle => 'Update-Verlauf';

  @override
  String get releaseHistoryHint => 'Jeder auf GitHub veröffentlichte Build';

  @override
  String get releaseHistoryFailed =>
      'Der Update-Verlauf konnte nicht geladen werden.';

  @override
  String get releaseLatest => 'Neueste';

  @override
  String get releaseInstalled => 'Installiert';

  @override
  String get widgetEmptyLibrary =>
      'Bücher aus deiner Bibliothek erscheinen hier';

  @override
  String get widgetNextUp => 'Als Nächstes';

  @override
  String get glossaryTitle => 'Glossar';

  @override
  String get glossaryHint =>
      'Jede Übersetzung schreibt diese Namen und Begriffe so. Tippe zum Ändern.';

  @override
  String get glossaryMaking =>
      'Das Buch wird gelesen, um das Glossar zu erstellen…';

  @override
  String get glossaryEmpty =>
      'Noch kein Glossar. Es entsteht, wenn du dieses Buch übersetzt.';

  @override
  String get glossaryRemake => 'Neu erstellen';

  @override
  String get glossaryKindPerson => 'Person';

  @override
  String get glossaryKindPlace => 'Ort';

  @override
  String get glossaryKindTerm => 'Begriff';

  @override
  String get glossaryGenderMale => 'Männlich';

  @override
  String get glossaryGenderFemale => 'Weiblich';

  @override
  String get glossaryGenderUnknown => 'Unbekannt';

  @override
  String get glossaryKorean => 'Geschrieben als';

  @override
  String get japanLightNovels => 'Light Novels';

  @override
  String get japanNewLiterature => 'Webromane in Buchform';

  @override
  String get japanManga => 'Manga';

  @override
  String get storageNotWritable =>
      'In diesem Ordner können keine Bücher gespeichert werden. Wähle den App-Ordner oder einen Ordner in Download oder Documents.';

  @override
  String get priorityTranslate => 'Ganzes Buch übersetzen';

  @override
  String get priorityTranslateHint =>
      'Vor allen anderen Büchern und ohne Pausen, bis es fertig ist – auch bei ausgeschaltetem Bildschirm. Nur wenn das Telefon sehr heiß wird, hält es kurz an.';

  @override
  String get priorityTranslating => 'Dieses Buch wird zuerst übersetzt';

  @override
  String get priorityTranslateDone => 'Übersetzt';

  @override
  String get priorityTranslatePreparing => 'Wird vorbereitet…';

  @override
  String get priorityTranslateNoModel =>
      'Zuerst ein Übersetzungsmodell installieren (Einstellungen > Übersetzung auf dem Gerät)';

  @override
  String priorityTranslateProgress(int done, int total, int percent) {
    return '$done/$total Absätze · $percent %';
  }

  @override
  String translationNoticeBookDone(String title) {
    return '„$title“ ist übersetzt';
  }

  @override
  String get coverHide => 'Cover ausblenden';

  @override
  String get coverShow => 'Cover anzeigen';

  @override
  String get coverHideHint =>
      'Bibliothek, Buchseite und Startbildschirm-Widgets zeigen stattdessen den Titel';

  @override
  String get translationEngine => 'Übersetzungs-Engine';

  @override
  String get translationEngineDevice => 'Auf dem Gerät';

  @override
  String get translationEngineGemini => 'Gemini';

  @override
  String get translationEngineGeminiHint =>
      'Google Gemini übersetzt über das Internet: ein Buch in Minuten, besser als das Modell auf dem Telefon.';

  @override
  String get geminiKey => 'API-Schlüssel';

  @override
  String get geminiKeyHint =>
      'Kostenlos bei Google AI Studio (aistudio.google.com/apikey). Nie in Backups; mit angemeldeter Synchronisierung wird er mit deinen anderen Geräten geteilt (Einstellungen → Synchronisierung).';

  @override
  String geminiKeySaved(String hint) {
    return 'Gespeicherter Schlüssel $hint';
  }

  @override
  String get geminiGetKey => 'Schlüssel holen';

  @override
  String get geminiTest => 'Speichern und testen';

  @override
  String get geminiTestOk => 'Verbunden';

  @override
  String get geminiTestBadKey => 'Der Schlüssel funktioniert nicht';

  @override
  String geminiTestFailed(String error) {
    return 'Keine Verbindung: $error';
  }

  @override
  String get geminiModel => 'Modell';

  @override
  String geminiModelInfo(int rpd, String input, String output) {
    return 'Kostenlos: etwa $rpd Anfragen am Tag · bezahlt \$$input / \$$output pro 1 Mio. Tokens';
  }

  @override
  String get geminiUsageTitle => 'Heutige Nutzung';

  @override
  String geminiUsageResets(String time) {
    return 'Zurückgesetzt um $time (Mitternacht US-Pazifik)';
  }

  @override
  String geminiUsageRequests(int count, int limit) {
    return 'Anfragen $count / $limit';
  }

  @override
  String geminiUsageRequestsEstimate(int count, int limit) {
    return 'Anfragen $count (kostenloses Limit etwa $limit)';
  }

  @override
  String geminiUsageOther(String model, int count, int limit) {
    return '$model: heute $count / $limit Anfragen';
  }

  @override
  String geminiUsageTokens(String input, String output) {
    return 'Tokens rein $input · raus $output';
  }

  @override
  String geminiUsageParagraphs(int count) {
    return 'Übersetzte Absätze $count';
  }

  @override
  String geminiUsageBlocked(int safety, int prohibited) {
    return 'Von Filtern blockiert $safety · laut Richtlinie abgelehnt $prohibited';
  }

  @override
  String geminiUsageOnDevice(int count) {
    return 'Stattdessen auf dem Gerät übersetzt $count';
  }

  @override
  String get geminiTierFree => 'Kostenlose Stufe';

  @override
  String get geminiTierPaid => 'Bezahlte Stufe';

  @override
  String get geminiTierUnknown =>
      'Stufe noch unbekannt (wird beim ersten Limit angezeigt)';

  @override
  String geminiCost(String cost) {
    return 'Zu Bezahlpreisen: $cost';
  }

  @override
  String get geminiExhausted =>
      'Das heutige Kontingent ist aufgebraucht: bis zum Zurücksetzen übersetzt das Gerät.';

  @override
  String get geminiSafety => 'Sicherheitsfilter';

  @override
  String get geminiSafetyHint =>
      'Für Bücher ab 15 oder für Erwachsene ausgeschaltet lassen. Was Google immer sperrt (etwa alles, was Kinder gefährdet), bleibt gesperrt; solche Absätze bleiben im Original.';

  @override
  String get geminiHarmHarassment => 'Belästigung';

  @override
  String get geminiHarmHate => 'Hassrede';

  @override
  String get geminiHarmSexual => 'Sexuelle Inhalte';

  @override
  String get geminiHarmDangerous => 'Gefährliche Inhalte';

  @override
  String get geminiBlockOff => 'Aus';

  @override
  String get geminiBlockOnlyHigh => 'Nur hoch';

  @override
  String get geminiBlockMedium => 'Mittel und höher';

  @override
  String get geminiBlockLow => 'Niedrig und höher';

  @override
  String get geminiDeviceFallback =>
      'Auf dem Gerät weiter, wenn Gemini nicht kann';

  @override
  String get geminiDeviceFallbackHint =>
      'Kontingent aufgebraucht, ein Filter, keine Verbindung: nur diese Absätze, mit dem Modell auf dem Telefon.';

  @override
  String get geminiPolish => 'Steife Sätze glätten';

  @override
  String get geminiPolishHint =>
      'Absätze, die Wort für Wort übersetzt klingen, gehen noch einmal an Gemini. Mehr Anfragen und Tokens.';

  @override
  String get geminiConcurrency => 'Gleichzeitige Anfragen';

  @override
  String get geminiPrivacyNote =>
      'Der Buchtext wird an Google gesendet. In der kostenlosen Stufe kann Google ihn zur Verbesserung seiner Produkte nutzen, in der bezahlten nicht.';

  @override
  String get geminiThinking => 'Nachdenken';

  @override
  String get geminiThinkingSpeed => 'Tempo zuerst';

  @override
  String get geminiThinkingBalanced => 'Ausgewogen';

  @override
  String get geminiThinkingQuality => 'Qualität zuerst';

  @override
  String get geminiThinkingHint =>
      'Je länger das Modell vor der Antwort nachdenkt, desto besser trifft es Nuancen – und desto länger und teurer wird jede Anfrage (Denken wird als Ausgabe berechnet).';

  @override
  String get translationClearBook => 'Übersetzungen dieses Buchs löschen';

  @override
  String get translationClearBookConfirm =>
      'Alle gespeicherten Übersetzungen dieses Buchs werden gelöscht. Beim Lesen oder mit „Ganzes Buch übersetzen“ wird neu übersetzt.';

  @override
  String get translationClearBookDone => 'Übersetzungen gelöscht';

  @override
  String get translationExport => 'Übersetztes EPUB exportieren';

  @override
  String get translationExportNone =>
      'Von diesem Buch ist noch nichts übersetzt';

  @override
  String translationExportDone(int translated, int total) {
    return 'EPUB mit $translated von $total übersetzten Absätzen erstellt';
  }

  @override
  String get translationExportFailed =>
      'Dieses Buch lässt sich nicht exportieren';

  @override
  String get studyTitle => 'Lernen';

  @override
  String get studyTranslationLayout => 'Übersetzung zeigen';

  @override
  String get studyLayoutReplace => 'Statt Original';

  @override
  String get studyLayoutBelow => 'Darunter';

  @override
  String get studyLayoutHidden => 'Antippen';

  @override
  String get studyLayoutHint =>
      'Darunter und Antippen lassen das Buch in seiner Sprache, mit der Übersetzung unter jedem Absatz.';

  @override
  String get studyFurigana => 'Furigana';

  @override
  String get studyFuriganaOff => 'Aus';

  @override
  String get studyFuriganaHard => 'Über meinem Niveau';

  @override
  String get studyFuriganaAll => 'Alle';

  @override
  String get studyLevel => 'Mein Niveau';

  @override
  String get studyWordTap => 'Wort antippen für die Bedeutung';

  @override
  String get studyWordTapHint => 'Die Seitenränder blättern weiter um.';

  @override
  String get studyTools => 'Wortwerkzeuge';

  @override
  String studyToolsDownload(String size) {
    return 'Laden ($size)';
  }

  @override
  String get studyToolsWhy =>
      'Furigana, Wort-Antippen und die Schwierigkeit eines Buchs brauchen ein japanisches Wörterbuch (kuromoji), einmal geladen.';

  @override
  String studyToolsDownloading(int percent) {
    return 'Wird geladen… $percent %';
  }

  @override
  String get studyToolsFailed => 'Laden fehlgeschlagen';

  @override
  String get studyToolsReady => 'Bereit';

  @override
  String get studyDifficulty => 'Schwierigkeit dieses Buchs';

  @override
  String get studyWordBook => 'Vokabelheft';

  @override
  String get studySelectHint =>
      'Text lange drücken: Bedeutung eines Worts oder Erklärung eines Satzes.';

  @override
  String get studyMeaning => 'Bedeutung';

  @override
  String get studyExplain => 'Erklären';

  @override
  String get studyAddWord => 'Ins Vokabelheft';

  @override
  String get studyWordAdded => 'Im Vokabelheft';

  @override
  String get studyLookingUp => 'Wird nachgeschlagen…';

  @override
  String get studyExplaining => 'Wird erklärt…';

  @override
  String get studyNoEngine =>
      'Richte die Übersetzung ein (Modell auf dem Telefon oder Gemini), um Wörter nachzuschlagen.';

  @override
  String get studyNoAnswer => 'Keine Antwort.';

  @override
  String get studyOtherMeanings => 'Auch';

  @override
  String get studyKanji => 'Kanji';

  @override
  String get studyNotOnList => 'Nicht in JLPT';

  @override
  String get studySentence => 'Satz';

  @override
  String get studyTranslation => 'Übersetzung';

  @override
  String get studyWords => 'Wörter';

  @override
  String get studyGrammar => 'Grammatik';

  @override
  String get studyNuance => 'Nuance';

  @override
  String studyAnalyzing(int percent) {
    return 'Buch wird gelesen… $percent %';
  }

  @override
  String get studyAnalysisFailed => 'Das Buch konnte nicht gelesen werden';

  @override
  String get studyLevelShare => 'Wörter nach JLPT-Stufe';

  @override
  String studyHarderShare(int percent, String level) {
    return '$percent % der gelisteten Wörter sind schwerer als $level';
  }

  @override
  String get studyFrequentHard => 'Häufige Wörter über deinem Niveau';

  @override
  String studyTimes(int count) {
    return '$count×';
  }

  @override
  String studyAddAll(int count) {
    return '$count ins Vokabelheft';
  }

  @override
  String studyAddedCount(int count) {
    return '$count Wörter hinzugefügt';
  }

  @override
  String get studyToday => 'Heute';

  @override
  String studyStreak(int days) {
    return '$days Tage in Folge';
  }

  @override
  String studyLookedUp(int count) {
    return '$count nachgeschlagen';
  }

  @override
  String studyExplainedCount(int count) {
    return '$count erklärt';
  }

  @override
  String studyReviewedCount(int count) {
    return '$count wiederholt';
  }

  @override
  String studyCharsRead(int count) {
    return '$count Zeichen im Original';
  }

  @override
  String studyDue(int count) {
    return '$count fällig';
  }

  @override
  String get studyStartReview => 'Wiederholen';

  @override
  String get studyNothingDue => 'Gerade nichts zu wiederholen';

  @override
  String get studyEmpty =>
      'Wörter, die du beim Lesen hinzufügst, erscheinen hier.';

  @override
  String get studyExportAnki => 'Für Anki exportieren';

  @override
  String get studyShowAnswer => 'Antwort zeigen';

  @override
  String get studyAgain => 'Nochmal';

  @override
  String get studyHard => 'Schwer';

  @override
  String get studyGood => 'Gut';

  @override
  String get studyEasy => 'Leicht';

  @override
  String get studyReviewDone => 'Für jetzt fertig';

  @override
  String get studyDueNow => 'Jetzt';

  @override
  String get studyNew => 'Neu';

  @override
  String studyMinutes(int count) {
    return '$count Min.';
  }

  @override
  String studyDays(int count) {
    return '$count T.';
  }

  @override
  String studyTotalWords(int count) {
    return '$count Wörter';
  }

  @override
  String get syncTitle => 'Synchronisierung';

  @override
  String get syncHint =>
      'Bücher, Lesepositionen, Übersetzungen und Glossare, geteilt zwischen dieser App und LightLib im Web (dein eigenes Supabase-Projekt).';

  @override
  String get syncSignIn => 'Mit Google anmelden';

  @override
  String get syncSignOut => 'Abmelden';

  @override
  String get syncLinkDevice => 'E-Ink-Reader verbinden';

  @override
  String get syncLinkDeviceCode =>
      'Gib diesen Code innerhalb von 10 Minuten in LightLib E-ink ein. Er gilt einmal; das Gerät bleibt danach mit diesem Konto angemeldet.';

  @override
  String syncLinkDeviceFailed(String error) {
    return 'Code konnte nicht erstellt werden: $error';
  }

  @override
  String syncSignedInAs(String email) {
    return 'Angemeldet als $email';
  }

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get syncRunning => 'Wird synchronisiert…';

  @override
  String get syncAuto => 'Automatisch synchronisieren';

  @override
  String get syncAutoHint =>
      'Beim Öffnen, bei der Rückkehr zur App und nach dem Lesen.';

  @override
  String syncLast(String time, String summary) {
    return 'Zuletzt $time: $summary';
  }

  @override
  String syncNoSpace(int count) {
    return '$count Bücher nicht hochgeladen: Speicher voll.';
  }

  @override
  String syncFailed(String error) {
    return 'Synchronisierung fehlgeschlagen: $error';
  }

  @override
  String get syncUnavailable => 'Synchronisierung ist gerade nicht verfügbar.';

  @override
  String get webAddBooks => 'EPUB hinzufügen';

  @override
  String get webLibraryEmpty =>
      'Noch keine Bücher. Füge EPUB-Dateien hinzu oder melde dich an, um deine Bibliothek vom Handy zu holen.';

  @override
  String webAdded(int count) {
    return '$count hinzugefügt';
  }

  @override
  String get webDeleteBook => 'Buch löschen';

  @override
  String webDeleteConfirm(String title) {
    return '„$title“ löschen? Bei aktiver Synchronisierung auch auf deinen anderen Geräten.';
  }

  @override
  String get webCancel => 'Abbrechen';

  @override
  String get webDelete => 'Löschen';

  @override
  String syncDeletesHeld(int count) {
    return '$count Bücher fehlen hier auf einmal; auf deinen anderen Geräten wurden sie nicht gelöscht.';
  }

  @override
  String get syncNotifyTitle => 'LightLib-Synchronisierung';

  @override
  String get syncStageChecking => 'Änderungen werden geprüft…';

  @override
  String syncStageUploading(int done, int total) {
    return 'Bücher werden hochgeladen $done/$total';
  }

  @override
  String syncStageDownloading(int done, int total) {
    return 'Bücher werden geladen $done/$total';
  }

  @override
  String syncStageTranslations(int done, int total) {
    return 'Übersetzungen $done/$total';
  }

  @override
  String syncSummary(
      int up,
      int down,
      int positionsUp,
      int positionsDown,
      int translationsUp,
      int translationsDown,
      int glossariesUp,
      int glossariesDown) {
    return 'Bücher ↑$up ↓$down · Positionen ↑$positionsUp ↓$positionsDown · Übersetzungen ↑$translationsUp ↓$translationsDown · Glossare ↑$glossariesUp ↓$glossariesDown';
  }

  @override
  String syncUnfinished(int count) {
    return '$count nicht abgeschlossen';
  }

  @override
  String get syncNetworkLost =>
      'Die Verbindung brach ab, bevor die Synchronisierung fertig war. Beim nächsten Mal geht es dort weiter.';

  @override
  String get syncUpToDate => 'Alles ist aktuell.';

  @override
  String get syncDoneTitle => 'Synchronisierung abgeschlossen';

  @override
  String get translationSavedOnly =>
      'Die bisher gespeicherten Übersetzungen werden gezeigt. Um den Rest zu übersetzen, richte eine Übersetzungs-Engine ein.';

  @override
  String get webFilterAll => 'Alle Bücher';

  @override
  String get webFilterReading => 'Am Lesen';

  @override
  String get webFilterDownloaded => 'In diesem Browser';

  @override
  String get webFilterFinished => 'Gelesen';

  @override
  String get webSearchHint => 'Titel oder Autor suchen';

  @override
  String get webSort => 'Sortieren';

  @override
  String get webSortRecent => 'Zuletzt gelesen';

  @override
  String get webSortTitle => 'Titel';

  @override
  String get webSortAuthor => 'Autor';

  @override
  String get webSortAdded => 'Zuletzt hinzugefügt';

  @override
  String get webContinue => 'Weiterlesen';

  @override
  String get webRead => 'Lesen';

  @override
  String webBookCount(int count) {
    return '$count Bücher';
  }

  @override
  String get webNoMatches => 'Keine passenden Bücher.';

  @override
  String get webDropHere => 'EPUB-Dateien hier ablegen';

  @override
  String get webOnAccount => 'In deinem Konto';

  @override
  String get webNotStarted => 'Noch nicht begonnen';

  @override
  String webPercentRead(int percent) {
    return '$percent % gelesen';
  }

  @override
  String webTranslated(int count, String language) {
    return '$count Absätze übersetzt ($language)';
  }

  @override
  String get webNoDescription => 'Keine Beschreibung.';

  @override
  String get webRemoveCopy => 'Aus diesem Browser entfernen';

  @override
  String get webRemoveCopyDone =>
      'Aus diesem Browser entfernt. Im Konto bleibt es erhalten.';

  @override
  String get webRemoveCopyNotYet =>
      'Noch nicht im Konto - zuerst synchronisieren.';

  @override
  String get webDeleteEverywhere => 'Aus der Bibliothek löschen';

  @override
  String webDeleteEverywhereConfirm(String title) {
    return '„$title“ aus der Bibliothek löschen? Es wird von allen Geräten entfernt.';
  }

  @override
  String get webLoadingBook => 'Wird geladen…';

  @override
  String get webDownloadingBook => 'Wird heruntergeladen…';

  @override
  String get webOpeningBook => 'Wird geöffnet…';

  @override
  String get webLoadFailed => 'Das Buch konnte nicht geladen werden.';

  @override
  String get webRetry => 'Erneut versuchen';

  @override
  String get webClose => 'Schließen';

  @override
  String get webSignInHint =>
      'Melde dich an, um die Bibliothek deines Handys hier zu sehen.';

  @override
  String webSyncedAt(String time) {
    return 'Synchronisiert $time';
  }

  @override
  String get webStorage => 'Speicher in diesem Browser';

  @override
  String webStorageUsed(String size, int count) {
    return '$size belegt · $count Bücher hier';
  }

  @override
  String get webStorageFree => 'Heruntergeladene Bücher entfernen';

  @override
  String get webStorageFreeHint =>
      'Die Bücher bleiben im Konto und werden beim Öffnen erneut geladen.';

  @override
  String webStorageFreed(int count) {
    return '$count aus diesem Browser entfernt';
  }

  @override
  String get webSectionTranslation => 'Übersetzung';

  @override
  String get webMore => 'Mehr';

  @override
  String get syncGeminiKey => 'Gemini-Schlüssel teilen';

  @override
  String get syncGeminiKeyHint =>
      'Deine anderen Geräte nutzen denselben Schlüssel. Aus: nur auf diesem Gerät, im Projekt wird er gelöscht.';

  @override
  String get searchHint => 'Titel oder Autor';

  @override
  String get searchEmptyField => 'Gib einen Suchbegriff ein';

  @override
  String get searchFilters => 'Filter';

  @override
  String get filterLanguage => 'Sprache';

  @override
  String get filterFormat => 'Dateityp';

  @override
  String get filterSort => 'Sortieren';

  @override
  String get filterType => 'Art';

  @override
  String get filterYear => 'Erscheinungsjahr';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterOther => 'Andere';

  @override
  String get filterReset => 'Zurücksetzen';

  @override
  String get filterDone => 'Fertig';

  @override
  String get languageJapanese => 'Japanisch';

  @override
  String get languageKorean => 'Koreanisch';

  @override
  String get languageEnglish => 'Englisch';

  @override
  String get languageChinese => 'Chinesisch';

  @override
  String get sortRelevant => 'Relevanz';

  @override
  String get sortNewest => 'Neueste';

  @override
  String get sortOldest => 'Älteste';

  @override
  String get sortLargest => 'Größte';

  @override
  String get sortSmallest => 'Kleinste';

  @override
  String get typeAnyBook => 'Alle Bücher';

  @override
  String get typeUnknownBook => 'Ohne Kategorie';

  @override
  String get typeFiction => 'Belletristik';

  @override
  String get typeNonfiction => 'Sachbuch';

  @override
  String get typeComic => 'Comics';

  @override
  String get typeMagazine => 'Zeitschriften';

  @override
  String get typeStandards => 'Normen';

  @override
  String get typeArticle => 'Artikel';

  @override
  String get yearBefore1980 => 'Vor 1980';

  @override
  String get searchStoreTitles => 'Titel bei BOOK☆WALKER';

  @override
  String get searchSuggestions => 'Vorschläge';

  @override
  String get findOriginalTitle => 'Japanischen Titel finden';

  @override
  String get originalTitleSearching => 'Japanischer Titel wird gesucht…';

  @override
  String get originalTitleNone => 'Kein japanischer Titel gefunden';

  @override
  String get originalTitleNoEngine =>
      'Richte die Übersetzung ein (Modell auf dem Telefon oder Gemini), um japanische Titel zu finden';

  @override
  String get automaticSource => 'Automatisch';

  @override
  String get viewSeries => 'Reihen';

  @override
  String get viewFiles => 'Dateien';

  @override
  String resultFileCount(int count) {
    return '$count Dateien';
  }

  @override
  String get otherResults => 'Weitere Ergebnisse';

  @override
  String get nextPageFailed => 'Die nächste Seite konnte nicht geladen werden';

  @override
  String get noResultsHint =>
      'Versuche den japanischen Titel, weniger Wörter oder oben eine andere Quelle.';

  @override
  String seriesVolumes(int count) {
    return '$count Bände';
  }

  @override
  String seriesOthers(int count) {
    return '+$count weitere';
  }

  @override
  String volumeNumber(String number) {
    return 'Band $number';
  }

  @override
  String get zlibAccountTitle => 'Z-Library-Konto';

  @override
  String get zlibAccountSubtitle =>
      'Anmelden, um mit dem Limit deines Kontos zu laden';

  @override
  String zlibAccountSignedIn(String name) {
    return 'Angemeldet: $name';
  }

  @override
  String get zlibAccountWhy =>
      'Ohne Konto erlaubt Z-Library nur wenige Downloads pro Tag und Netzwerk. Angemeldet werden Bücher als dein Konto geladen, mit dessen Limit. Dein Passwort wird nicht gespeichert: nur die Sitzung von Z-Library, auf diesem Gerät.';

  @override
  String get zlibEmail => 'E-Mail';

  @override
  String get zlibPassword => 'Passwort';

  @override
  String get zlibSignIn => 'Anmelden';

  @override
  String get zlibSigningIn => 'Anmeldung…';

  @override
  String get zlibSignInBrowser => 'Stattdessen im Browser anmelden';

  @override
  String get zlibSignOut => 'Abmelden';

  @override
  String get zlibSignInFailed =>
      'Anmeldung fehlgeschlagen. Prüfe die Verbindung oder melde dich im Browser an.';

  @override
  String zlibLimits(int today, int limit) {
    return 'Heute $today von $limit Downloads genutzt';
  }

  @override
  String get zlibLimitsUnknown =>
      'Heutige Downloads konnten nicht gelesen werden';

  @override
  String get zlibSessionExpired =>
      'Z-Library akzeptiert diese Sitzung nicht mehr. Melde dich ab und wieder an.';

  @override
  String get zlibBrowserHint =>
      'Melde dich auf dieser Seite an; sie schließt sich danach.';

  @override
  String syncUnreadable(int count, String names) {
    return '$count Bücher ließen sich nicht öffnen und wurden nicht synchronisiert: $names. Die Dateien stammen nicht von dieser App (von einer anderen App oder einer früheren Installation). Lade sie erneut herunter oder füge sie mit „EPUB / PDF importieren“ hinzu.';
  }

  @override
  String get syncHeldDelete => 'Auch im Konto löschen';

  @override
  String get syncHeldFetch => 'Hierher zurückholen';

  @override
  String syncHeldDeleteConfirm(int count) {
    return '$count Bücher werden im Konto und auf deinen anderen Geräten gelöscht. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get translationEngineClaude => 'Claude';

  @override
  String get translationEngineClaudeHint =>
      'Claude von Anthropic übersetzt über das Internet mit deinem eigenen API-Schlüssel. Kostenpflichtig: Der Verbrauch wird vom Guthaben des Kontos abgezogen.';

  @override
  String get claudeKeyHint =>
      'Wird in der Claude Console (platform.claude.com) erstellt. Nicht in Backups; bei angemeldeter Synchronisierung wird er mit deinen anderen Geräten geteilt (Einstellungen → Synchronisierung schaltet das ab).';

  @override
  String get claudeWorkspace => 'Workspace-ID (optional)';

  @override
  String get claudeWorkspaceHint =>
      'Nur für einen Schlüssel, der an keinen Workspace gebunden ist (wrkspc_…). Sonst leer lassen.';

  @override
  String claudeModelInfo(String input, String output) {
    return 'Pro Million Tokens: \$$input rein / \$$output raus';
  }

  @override
  String get claudeThinkingHint =>
      '„Tempo“ antwortet ohne Nachdenken (Opus und Sonnet 5.6 denken immer ein wenig). Je länger es nachdenkt, desto besser die Nuancen, desto länger dauert jede Anfrage und desto höher die Kosten (Denk-Tokens zählen als Ausgabe).';

  @override
  String claudeUsageRequests(int count) {
    return 'Anfragen $count';
  }

  @override
  String claudeUsageRefused(int count) {
    return 'Abgelehnte Absätze $count';
  }

  @override
  String claudeCostToday(String cost) {
    return 'Kosten heute etwa $cost';
  }

  @override
  String claudeUsageOther(String model, int count, String cost) {
    return '$model: heute $count Anfragen, etwa $cost';
  }

  @override
  String get claudeExhausted =>
      'Das Guthaben des Kontos ist aufgebraucht. Lade es in der Claude Console auf und prüfe den Schlüssel erneut.';

  @override
  String claudeTestBadKey(String error) {
    return 'Der Schlüssel funktioniert nicht: $error';
  }

  @override
  String get claudePolishHint =>
      'Nur wörtlich klingende Absätze gehen noch einmal an Claude und werden geglättet. Kostet ein paar Anfragen und Tokens mehr.';

  @override
  String get claudeDeviceFallbackHint =>
      'Bei Verbindungsproblemen, aufgebrauchtem Guthaben oder wenn Claude eine Anfrage ablehnt, übersetzt das Modell auf dem Gerät diese Absätze.';

  @override
  String get claudePrivacyNote =>
      'Der Text des Buchs wird an die API von Anthropic gesendet. Der Verbrauch wird dem Konto berechnet, zu dem der Schlüssel gehört.';

  @override
  String librarySelected(int count) {
    return '$count ausgewählt';
  }

  @override
  String get librarySelectionTags => 'Tags und Genre';

  @override
  String get seriesGroup => 'Als Reihe gruppieren';

  @override
  String get seriesUngroup => 'Aus der Reihe nehmen';

  @override
  String get seriesName => 'Name der Reihe';

  @override
  String get seriesNameHint =>
      'Bücher mit dem Namen einer vorhandenen Reihe kommen zu dieser Reihe. Die Bände einer Reihe teilen die Namen, die ihre Glossare festgelegt haben.';

  @override
  String get seriesSection => 'Reihen';

  @override
  String seriesGrouped(int count, String name) {
    return '$count Bücher als „$name“ gruppiert';
  }

  @override
  String seriesUngrouped(int count) {
    return '$count Bücher aus ihrer Reihe genommen';
  }

  @override
  String get seriesGlossaryShare => 'Glossare innerhalb einer Reihe teilen';

  @override
  String get seriesGlossaryShareHint =>
      'Das Glossar eines neuen Bands übernimmt die Namen der anderen Bände der Reihe, und ein in einem Band korrigierter Name wird in den anderen korrigiert. Aus: Jeder Band behält sein eigenes.';

  @override
  String get syncClaudeKey => 'Claude-Schlüssel teilen';

  @override
  String get syncClaudeKeyHint =>
      'Deine anderen Geräte nutzen denselben Schlüssel und Workspace. Aus: nur auf diesem Gerät, im Projekt wird er gelöscht.';

  @override
  String glossaryRedone(int count) {
    return '$count Absätze werden neu übersetzt';
  }

  @override
  String get webSelect => 'Auswählen';

  @override
  String get seriesRename => 'Reihe umbenennen';

  @override
  String get seriesDissolve => 'Reihe auflösen';

  @override
  String get webTranslateWholeHint =>
      'Übersetzt bis zum Ende, solange dieser Tab offen ist – auch beim Lesen.';

  @override
  String get webTranslateNoEngine =>
      'Zum Übersetzen in den Einstellungen einen Gemini- oder Claude-Schlüssel eintragen.';

  @override
  String webTranslateStopped(String reason) {
    return 'Übersetzung angehalten: $reason';
  }

  @override
  String get redoTranslating => 'Neuübersetzung mit korrigiertem Begriff';

  @override
  String get glossaryRedoScope => 'Absätze mit diesem Wort neu übersetzen';

  @override
  String get glossaryRedoNone => 'Nein';

  @override
  String get glossaryRedoBook => 'Dieses Buch';

  @override
  String get glossaryRedoSeries => 'Ganze Reihe';

  @override
  String get glossaryRedoScopeHint =>
      'Nur diese Absätze, sofort und bis zum Ende, ohne das Buch zu öffnen. Noch nicht Übersetztes bleibt unberührt.';

  @override
  String glossaryRedoProgress(int done, int total) {
    return 'Neuübersetzung · $done/$total Absätze';
  }

  @override
  String get glossaryRedoWaiting => 'Wartet auf Neuübersetzung';

  @override
  String get glossaryRedoNothing =>
      'Nichts neu zu übersetzen: kein übersetzter Absatz enthält dieses Wort.';

  @override
  String glossarySeriesTitle(String name) {
    return 'Glossar: $name';
  }

  @override
  String get webGlossaryNoBooks =>
      'Kein Band dieser Reihe ist in diesem Browser. Zuerst einen öffnen.';

  @override
  String get bookMarkFinished => 'Als gelesen markieren';

  @override
  String get bookMarkUnfinished => 'Als nicht gelesen markieren';

  @override
  String get bookReadAgain => 'Noch einmal lesen';

  @override
  String bookContinueFrom(int percent) {
    return 'Weiterlesen ab $percent %';
  }

  @override
  String get bookReadToday => 'Heute gelesen';

  @override
  String get bookReadYesterday => 'Gestern gelesen';

  @override
  String bookReadDaysAgo(int days) {
    return 'Vor $days Tagen gelesen';
  }

  @override
  String bookFinishedOn(String date) {
    return 'Gelesen am $date';
  }

  @override
  String get bookAbout => 'Über dieses Buch';

  @override
  String get bookNoDescription => 'Keine Beschreibung.';

  @override
  String get bookMore => 'Mehr';

  @override
  String get bookShare => 'Teilen';

  @override
  String bookOpeningAt(int percent) {
    return 'Öffne bei $percent %…';
  }

  @override
  String get bookOpening => 'Buch wird geöffnet…';

  @override
  String get libraryNowReading => 'Lese ich gerade';

  @override
  String get libraryAlsoReading => 'Lese ich auch';

  @override
  String get libraryBackToOverview => 'Zurück zur Übersicht';

  @override
  String get bookFinishedToast => 'Fertig! Als gelesen markiert.';

  @override
  String get readerTwoPages => 'Zwei Seiten nebeneinander';

  @override
  String get readerTwoPagesHint =>
      'Auf aufgeklapptem oder breitem Bildschirm beim Blättern';

  @override
  String get settingsCatSearch => 'Suche & Downloads';

  @override
  String get settingsCatReading => 'Lesen & Übersetzen';

  @override
  String get settingsCatStorage => 'Speicher & Sync';

  @override
  String get settingsCatApp => 'App';

  @override
  String get settingsReaderDefaults => 'Standardeinstellungen des Readers';

  @override
  String get settingsReaderDefaultsHint =>
      'Dieselben Einstellungen wie „Aa“ im Reader: Was hier geändert wird, gilt für jedes Buch.';

  @override
  String get einkUsbTitle => 'E-Ink-Reader (USB)';

  @override
  String get einkUsbHint =>
      'Für einen E-Ink-Reader ohne Netzwerk. 1. Bücher wählen und ein Zip erstellen. 2. Den Reader per USB verbinden und das Zip unverändert ganz oben in seinen Speicher (oder in den Download-Ordner) kopieren. 3. In LightLib E-ink auf „Von USB“ tippen. Was auf dem Reader gelesen wird, bleibt dort.';

  @override
  String get einkUsbReading => 'Bücher, die gelesen werden';

  @override
  String get einkUsbAll => 'Alle';

  @override
  String get einkUsbNone => 'Keine';

  @override
  String einkUsbSelected(int count, String size) {
    return 'Bücher: $count · $size';
  }

  @override
  String get einkUsbTranslated => 'Übersetzte Fassung, wenn vorhanden';

  @override
  String get einkUsbTranslatedHint =>
      'Bücher mit Übersetzungen im Konto kommen übersetzt (nicht übersetzte Absätze bleiben im Original).';

  @override
  String einkUsbParagraphs(int count) {
    return 'übersetzt: $count Absätze';
  }

  @override
  String get einkUsbMake => 'Zip erstellen';

  @override
  String einkUsbMaking(int done, int total) {
    return 'Bücher werden gepackt $done/$total';
  }

  @override
  String einkUsbDone(String name) {
    return '$name ist gespeichert. Unverändert auf den Reader kopieren.';
  }

  @override
  String einkUsbFailed(String error) {
    return 'Zip konnte nicht erstellt werden: $error';
  }

  @override
  String get einkUsbEmpty =>
      'Noch keine Bücher des Kontos hier. Zuerst synchronisieren.';

  @override
  String get einkUsbSignIn => 'Zuerst unter Synchronisierung anmelden.';

  @override
  String get einkUsbHintDevice =>
      'Für einen E-Ink-Reader ohne Netzwerk, aus den Büchern auf diesem Telefon - nichts wird heruntergeladen. 1. Bücher wählen und ein Zip erstellen (im Download-Ordner des Telefons). 2. Unverändert ganz oben in den Speicher des Readers (oder in seinen Download-Ordner) kopieren, per USB über einen Computer oder mit OTG-Kabel. 3. In LightLib E-ink \"Von USB\" tippen. Die Leseposition auf dem Reader bleibt auf dem Reader.';

  @override
  String get einkUsbTranslatedHintDevice =>
      'Bücher mit auf diesem Telefon gespeicherten Übersetzungen gehen übersetzt (nicht übersetzte Absätze bleiben im Original).';

  @override
  String get einkUsbEmptyDevice => 'Noch keine EPUB-Bücher auf diesem Telefon.';

  @override
  String einkUsbSavedDownloads(String name) {
    return 'Unter Download als $name gespeichert.';
  }

  @override
  String einkUsbSavedApp(String path) {
    return 'Im Ordner der App gespeichert ($path). Zum Verschieben teilen.';
  }

  @override
  String get einkUsbShare => 'Teilen';

  @override
  String einkUsbMissing(String titles) {
    return 'Ausgelassen (Datei nicht lesbar): $titles';
  }

  @override
  String get einkUsbFilter => 'Titel oder Autor';

  @override
  String get einkUsbTile =>
      'Zip der Bücher dieses Telefons für einen Reader ohne Netzwerk';

  @override
  String get batchTranslate => 'Batch-Übersetzung';

  @override
  String get batchTranslateChoiceTitle => 'Wie übersetzen';

  @override
  String get batchTranslateRealtime => 'Sofort (Echtzeit)';

  @override
  String get batchTranslateRealtimeHint =>
      'Sofort lesbar, Stück für Stück. Voller Preis.';

  @override
  String get batchTranslateBatch => 'Batch (halber Preis)';

  @override
  String get batchTranslateBatchHint =>
      'Batch-API von Claude: halbe Kosten, meist in einer Stunde fertig (höchstens 24 h). Du wirst benachrichtigt.';

  @override
  String get batchNeedsClaude =>
      'Batch-Übersetzung braucht Claude mit API-Schlüssel.';

  @override
  String batchQueued(int count) {
    return '$count Bücher zur Batch-Übersetzung hinzugefügt';
  }

  @override
  String get batchQueueTitle => 'Batch-Übersetzung';

  @override
  String batchTranslationNoticeTitle(int count) {
    return 'Batch-Übersetzung · $count Bücher';
  }

  @override
  String batchTranslationRequests(int done, int total) {
    return '$done von $total Anfragen beantwortet';
  }

  @override
  String batchTranslationWaiting(int count) {
    return '$count Anfragen werden gesendet';
  }

  @override
  String get batchTranslationPreparing =>
      'Glossare und Anfragen werden vorbereitet';

  @override
  String batchTranslationNoticeDone(int count) {
    return 'Batch-Übersetzung fertig · $count Bücher';
  }

  @override
  String batchTranslationLeft(int count) {
    return '$count Absätze nicht übersetzt';
  }

  @override
  String batchBookProgress(int done, int total) {
    return '$done/$total Absätze';
  }

  @override
  String get batchStageQueued => 'Wartet';

  @override
  String get batchStagePreparing => 'Glossar wird erstellt';

  @override
  String get batchStageTranslating => 'Im Batch';

  @override
  String get batchStageDone => 'Fertig';

  @override
  String get batchStageFailed => 'Fehlgeschlagen';

  @override
  String get batchStageCanceled => 'Abgebrochen';

  @override
  String get batchCancelAll => 'Alle stoppen';

  @override
  String get batchCancelAllConfirm =>
      'Bereits beantwortete Anfragen werden berechnet und behalten. Der Rest wird abgebrochen.';

  @override
  String get batchClearFinished => 'Fertige entfernen';

  @override
  String get batchFinishRest => 'Rest jetzt übersetzen';

  @override
  String batchSaved(String amount) {
    return 'Heute $amount mit Batches gespart';
  }

  @override
  String get batchApiError =>
      'Batch-API nicht erreichbar. Neuer Versuch läuft.';

  @override
  String get translationReadyDone => 'Translated';

  @override
  String translationReadyPercent(int percent) {
    return '$percent% translated';
  }

  @override
  String seriesTileCount(int done, int total) {
    return '$done/$total read';
  }

  @override
  String seriesTileNext(int done, int total, String volume) {
    return '$done/$total · next $volume';
  }

  @override
  String seriesTranslationSummary(int done, int total, int going) {
    return 'Translated: $done of $total volumes, $going under way';
  }

  @override
  String seriesMissing(String volumes) {
    return 'Not in the library: vol. $volumes';
  }

  @override
  String seriesContinueWith(String volume) {
    return 'Read $volume';
  }

  @override
  String get clear => 'Clear';

  @override
  String recapStreakDays(int count) {
    return '$count-day streak';
  }

  @override
  String get libraryEmptyFind => 'Find books';

  @override
  String get libraryEmptyAccount => 'Bring my library from the account';

  @override
  String translationTranslatingAhead(int count, int ahead) {
    return 'Translating · $count left · next $ahead paragraphs ready';
  }

  @override
  String get paragraphMenu => 'Paragraph';

  @override
  String get paragraphOriginal => 'Original';

  @override
  String get paragraphTranslation => 'Translation';

  @override
  String get paragraphRetranslate => 'Translate again';

  @override
  String get paragraphFixName => 'Fix a name in the glossary';

  @override
  String get paragraphCopyOriginal => 'Copy original';

  @override
  String get paragraphRetranslating =>
      'This paragraph is being translated again';

  @override
  String get readerOtherDeviceTitle => 'Read further on another device';

  @override
  String readerOtherDeviceBody(int percent) {
    return 'This book was read to $percent% on another device. Go there?';
  }

  @override
  String get readerOtherDeviceStay => 'Stay here';

  @override
  String readerOtherDeviceGo(int percent) {
    return 'Go to $percent%';
  }

  @override
  String get readerNextVolume => 'Next volume';

  @override
  String get readerNextVolumeRead => 'Read';

  @override
  String get widgetShelfTitle => 'Shelf';

  @override
  String get estimateNothingLeft => 'Everything is translated already';

  @override
  String estimateDevice(int paragraphs) {
    return '$paragraphs paragraphs left · on this phone';
  }

  @override
  String estimateCloud(int paragraphs, int requests) {
    return '$paragraphs paragraphs left · about $requests requests';
  }

  @override
  String estimateGeminiFree(int paragraphs, int requests, int days) {
    return '$paragraphs paragraphs left · about $requests requests · $days day(s) of the free quota';
  }

  @override
  String estimateClaude(int paragraphs, int requests, String cost) {
    return '$paragraphs paragraphs left · about $requests requests · about $cost';
  }

  @override
  String seriesMissingNext(int count, String volume) {
    return '$count not in the library · open $volume';
  }

  @override
  String get liveDownloadsTitle => 'Downloading books';

  @override
  String liveDownloadsText(int done, int total, int percent) {
    return '$done/$total books · $percent%';
  }

  @override
  String get liveDownloadsChannel => 'Download progress';

  @override
  String get liveBatchTitle => 'Claude batch translation';

  @override
  String liveBatchText(int done, int books, int percent) {
    return '$done/$books books done · $percent%';
  }

  @override
  String get liveBatchChannel => 'Batch translation progress';

  @override
  String get onboardingFeatureTranslate =>
      'Whole books translated ahead - on the phone, with Gemini or with Claude';

  @override
  String get onboardingFeatureSync =>
      'Your library, places and translations on every device and the web';

  @override
  String get onboardingFeatureSeries =>
      'Series kept together, read on into the next volume';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingSkip => 'Later';

  @override
  String get onboardingAccountTitle => 'Your account';

  @override
  String get onboardingAccountBody =>
      'Signed in, this phone takes the library, places, translations and API keys your other devices have. You can also do it later in Settings → Sync.';

  @override
  String get onboardingEngineTitle => 'What translates?';

  @override
  String get onboardingEngineBody =>
      'You can change it any time in Settings → Translation. Signed in, a key you set elsewhere may already be here.';

  @override
  String get onboardingEngineDeviceNote =>
      'Translating on the phone needs its model first (a few GB).';

  @override
  String get onboardingEngineDeviceGet => 'Get the model';

  @override
  String get onboardingNotifyTitle => 'Notifications and updates';

  @override
  String get onboardingNotifyBody =>
      'Downloads, sync and whole-book translations, while they run and when they end.';

  @override
  String get whatsNewHighlights => 'Highlights';

  @override
  String get whatsNewReleaseNotes => 'Release notes';

  @override
  String get whatsNew3Library =>
      'Library: a series is one tile - its page has where you are, the volumes you lack and how far it is translated.';

  @override
  String get whatsNew3Readiness =>
      'Translation: each book shows how much is translated, the book you read next goes first, and the card says what is left and what it costs.';

  @override
  String get whatsNew3Engines =>
      'Claude whole books in batches at half the price; names kept one way across a series.';

  @override
  String get whatsNew3Reader =>
      'Reading: the next volume from the last page, a menu per paragraph (translate again, fix a name, copy), and a question when another device read further.';

  @override
  String get whatsNew3Widgets =>
      'Widgets: a shelf of the books you are reading; a tap opens the book itself. Hold the app icon for shortcuts.';

  @override
  String get whatsNew3Live =>
      'Live Updates (Android 16): downloads and batch translations on the lock screen and status bar.';

  @override
  String get whatsNew3Layout =>
      'Tabs keep their place, grids step around the fold, settings in a new order, and the genre lists of the home page work again.';

  @override
  String get onboardingThemeSystem => 'System';
}
