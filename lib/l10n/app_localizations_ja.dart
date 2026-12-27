// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'LightLib';

  @override
  String get navHome => 'ホーム';

  @override
  String get navSearch => '検索';

  @override
  String get navMyLibrary => 'マイライブラリ';

  @override
  String get navSettings => '設定';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get add => '追加';

  @override
  String get delete => '削除';

  @override
  String get retry => '再試行';

  @override
  String get advancedSearch => '詳細検索';

  @override
  String get author => '著者';

  @override
  String get publisher => '出版社';

  @override
  String get searchLibraryHint => 'ライブラリを検索(タイトル・著者・出版社・年)';

  @override
  String get newCollection => '新しいコレクション';

  @override
  String get noResultsFound => '見つかりませんでした';

  @override
  String resultsFor(String query) {
    return '「$query」の検索結果';
  }

  @override
  String get followSystem => 'システムに合わせる';

  @override
  String get lightTheme => 'ライトテーマ';

  @override
  String get darkTheme => 'ダークテーマ';

  @override
  String get languageSetting => '言語';

  @override
  String get systemLanguage => 'システムのデフォルト';

  @override
  String get enableNotifications => '通知を有効にする';

  @override
  String get notificationsExplanation =>
      'バックグラウンドでダウンロードの進行状況を表示するには通知の許可が必要です。アプリを閉じていてもダウンロード状況を確認できます。';

  @override
  String get maybeLater => 'あとで';

  @override
  String get enable => '有効にする';

  @override
  String get statusUnread => '未読';

  @override
  String get statusInProgress => '読書中';

  @override
  String get statusCompleted => '読了';

  @override
  String get collectionNameHint => '例:お気に入り、SF';

  @override
  String get manageCollectionsHint => '本を長押しするとコレクションを管理できます';

  @override
  String get results => '結果';

  @override
  String get loading => '読み込み中...';

  @override
  String get unknown => '不明';

  @override
  String get about => 'このアプリについて';

  @override
  String get aboutDescription =>
      'シャドウライブラリ(Anna\'s Archive)から本をダウンロードして読めるオープンソースアプリです。';

  @override
  String get aboutForkNote => 'warreth が個人利用とコミュニティ向けの更新のために管理しているフォーク版です。';

  @override
  String get aboutOriginalNote =>
      'オリジナルのアプリ:dstark5(https://github.com/dstark5/Openlib)。';

  @override
  String get version => 'バージョン';

  @override
  String get github => 'GitHub';

  @override
  String get thisForkByWarreth => 'このフォーク(warreth)';

  @override
  String get reportAnIssue => '問題を報告';

  @override
  String get originalProject => 'オリジナルプロジェクト(dstark5)';

  @override
  String get licence => 'ライセンス';

  @override
  String get gplLicense => 'GPL v3.0 ライセンス';

  @override
  String couldNotLaunch(String url) {
    return '$url を開けませんでした';
  }

  @override
  String get settingsTitle => '設定';

  @override
  String get searchProvidersSection => '検索ソース';

  @override
  String get libraryInstancesSection => 'ライブラリとインスタンス';

  @override
  String get appearanceSection => '外観';

  @override
  String get generalSection => '一般';

  @override
  String get readerSection => 'リーダー';

  @override
  String get advancedSection => '詳細';

  @override
  String get backupSection => 'バックアップ';

  @override
  String get updatesSection => 'アップデート';

  @override
  String get aboutSection => 'このアプリについて';

  @override
  String get archiveInstance => 'Archive インスタンス';

  @override
  String get mirrorsAndProviders => 'ミラーとソース';

  @override
  String get fontSizeTitle => '文字サイズ';

  @override
  String scaleValue(String value) {
    return '倍率:${value}x';
  }

  @override
  String get preview => 'プレビュー';

  @override
  String get storageLocation => '保存先';

  @override
  String get openPdfExternally => 'PDFを外部アプリで開く';

  @override
  String get useDefaultPdfViewer => '既定のPDFビューアを使う';

  @override
  String get openEpubExternally => 'EPUBを外部アプリで開く';

  @override
  String get useDefaultEpubReader => '既定のEPUBリーダーを使う';

  @override
  String get manualDownloadButton => '手動ダウンロードボタン';

  @override
  String get backgroundVerification => 'バックグラウンドで認証を処理';

  @override
  String get backgroundVerificationHint =>
      'DDoS チェックを見えないところで処理します。失敗する端末もあるので、その場合はオフにして画面上で認証してください';

  @override
  String get backgroundVerificationFix =>
      '認証が何度も失敗する場合は、設定の「バックグラウンドで認証を処理」をオフにしてみてください。見えない状態では処理できない端末があります。';

  @override
  String get showManualDownloadHint => 'ダウンロードを手動で始めるボタンを表示';

  @override
  String get donationKeyTitle => 'Anna\'s Archive 寄付キー';

  @override
  String get enterKeyForFasterDownloads => '高速ダウンロード用のキーを入力';

  @override
  String get aboutOpenlib => 'LightLib について';

  @override
  String get redoOnboarding => '初期設定をやり直す';

  @override
  String get resetAppSetup => 'アプリの設定をリセットして最初から';

  @override
  String get exportLogs => 'ログを書き出す';

  @override
  String get shareDiagnosticLogs => '診断ログを共有(直近5分)';

  @override
  String failedExportLogs(String error) {
    return 'ログを書き出せませんでした:$error';
  }

  @override
  String get donationKeyDialog => '寄付キー';

  @override
  String get enterYourKey => 'キーを入力';

  @override
  String get instanceChanged => 'インスタンスを変更しました';

  @override
  String rankingFailed(String error) {
    return 'ランキングに失敗しました:$error';
  }

  @override
  String get autoRankInstances => 'インスタンスを自動ランキング';

  @override
  String get sortBySpeedOnStartup => '起動時に速度順で自動並べ替え';

  @override
  String get rankInstancesNow => '今すぐランキング';

  @override
  String onLatestVersion(String version) {
    return '最新バージョンです($version)';
  }

  @override
  String failedCheckUpdates(String error) {
    return 'アップデートを確認できませんでした:$error';
  }

  @override
  String get includeBetaUpdates => 'ベータ版のアップデートを含める';

  @override
  String get getPreReleaseVersions => 'プレリリース版を受け取る';

  @override
  String get checkForUpdates => 'アップデートを確認';

  @override
  String get backupSaved => 'バックアップを保存しました';

  @override
  String failedExportBackup(String error) {
    return 'バックアップを書き出せませんでした:$error';
  }

  @override
  String get backupRestored => 'バックアップを復元しました';

  @override
  String failedImportBackup(String error) {
    return 'バックアップを読み込めませんでした:$error';
  }

  @override
  String get atLeastOneSource => '検索ソースが少なくとも1つ必要です';

  @override
  String rankedFastest(String name, String time) {
    return '完了!最速:$name(${time}ms)';
  }

  @override
  String get rankingComplete => 'ランキング完了';

  @override
  String get providerSourceOriginal => '最後に検索 - DDoS-Guard で保護';

  @override
  String get providerLibgenCatalog => '高速な直接ダウンロード - 最初に検索';

  @override
  String get providerZlibMirrors => 'ミラーが変わることがあり、ログインが必要な場合あり';

  @override
  String get themeTitle => 'テーマ';

  @override
  String get saveBackupTitle => 'バックアップを保存';

  @override
  String get pickBackupFile => 'バックアップファイルを選択';

  @override
  String get notABackup => 'LightLib のバックアップファイルではありません';

  @override
  String get donationKeyHelper => 'Anna\'s Archive で高速ダウンロードに使われます';

  @override
  String get mirrorsTestedRanked => 'ミラーをテストして速度順に並べました';

  @override
  String testingFailed(String error) {
    return 'テストに失敗しました:$error';
  }

  @override
  String get addCustomMirror => 'カスタムミラーを追加';

  @override
  String get nameLabel => '名前';

  @override
  String get nameHint => '例:自分の LibGen ミラー';

  @override
  String get serviceLabel => 'サービス';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://example.com';

  @override
  String get pleaseFillAllFields => 'すべての項目を入力してください';

  @override
  String get enterValidUrl => 'http:// または https:// で始まる正しいURLを入力してください';

  @override
  String get mirrorAdded => 'ミラーを追加しました';

  @override
  String get deleteMirror => 'ミラーを削除';

  @override
  String deleteMirrorConfirm(String name) {
    return '「$name」を削除しますか?';
  }

  @override
  String get mirrorDeleted => 'ミラーを削除しました';

  @override
  String get cannotDeleteDefaultMirrors => '既定のミラーは削除できません';

  @override
  String get manageMirrors => 'ミラーの管理';

  @override
  String get noMirrorsAvailable => '利用できるミラーがありません';

  @override
  String errorLabel(String error) {
    return 'エラー:$error';
  }

  @override
  String get addMirror => 'ミラーを追加';

  @override
  String get testRankMirrors => 'ミラーの速度をテストして並べ替え';

  @override
  String get unreachable => '接続不可';

  @override
  String get open => '開く';

  @override
  String get unableToOpenFile => 'ファイルを開けません!';

  @override
  String get openInSite => 'サイトで開く';

  @override
  String get bookDeleted => '本を削除しました!';

  @override
  String get deleteBook => '本を削除';

  @override
  String get deletePermanentWarning => '完全に削除され、元に戻せません';

  @override
  String get tryAgain => 'もう一度';

  @override
  String get showBlockedContent => 'ブロックされたページの内容を表示';

  @override
  String get verifyInBrowser => 'ブラウザで認証';

  @override
  String get manualVerificationRequired => '手動での認証が必要です';

  @override
  String get systemBrowser => 'システムブラウザ';

  @override
  String get embeddedBrowser => '内蔵ブラウザ';

  @override
  String get unableToOpenVerification => '認証ページを開けません - URLがありません';

  @override
  String get blockedPageContent => 'ブロックされたページの内容';

  @override
  String get copiedToClipboard => 'クリップボードにコピーしました';

  @override
  String get gotIt => 'OK!';

  @override
  String get copy => 'コピー';

  @override
  String get tryUsingVpn => 'VPN を試してください';

  @override
  String get trending => 'トレンド';

  @override
  String get genres => 'ジャンル';

  @override
  String get copiedBookPath => '本のパスをクリップボードにコピーしました';

  @override
  String get pauseDownload => 'ダウンロードを一時停止';

  @override
  String get resumeDownload => 'ダウンロードを再開';

  @override
  String get cancelDownload => 'ダウンロードをキャンセル';

  @override
  String get copiedBookLink => '本のリンクをクリップボードにコピーしました';

  @override
  String get noMirrors => '利用できるミラーがありません!';

  @override
  String get downloadLinksFailed =>
      'ダウンロードリンクを取得できませんでした。もう一度試すか、別のソースを選んでください。';

  @override
  String get addToMyLibrary => 'マイライブラリに追加';

  @override
  String get downloadStartedBackground => 'バックグラウンドでダウンロードを開始しました';

  @override
  String get bookDownloaded => '本をダウンロードしました!';

  @override
  String get selectStorageToContinue => '続けるには保存フォルダを選んでください';

  @override
  String get getStarted => 'はじめる';

  @override
  String get next => '次へ';

  @override
  String get welcomeTitle => 'LightLib へようこそ';

  @override
  String get welcomeSubtitle => '日本のライトノベルを原文のまま、翻訳と一緒に。始める前にいくつか決めましょう。';

  @override
  String get whereToStoreBooks => '本をどこに保存しますか?';

  @override
  String get noPathSelected => 'パスが選ばれていません';

  @override
  String get selectFolder => 'フォルダを選択';

  @override
  String get storageScanNote => 'このフォルダ内の PDF/EPUB ファイルだけを探します。サブフォルダは検索しません。';

  @override
  String get automaticUpdates => '自動アップデート';

  @override
  String get enableAutoUpdates => '自動アップデートを有効にする';

  @override
  String get autoUpdatesFdroidNote =>
      'F-Droid でインストールした場合はおすすめしません(F-Droid が更新を管理します)。';

  @override
  String get enableBetaUpdatesOnboarding => 'ベータ版のアップデートを有効にする';

  @override
  String get betaUpdatesNote => 'プレリリース版(ベータ)が出たら受け取ります。';

  @override
  String get supportAnnasArchive => 'Anna\'s Archive を支援';

  @override
  String get donationPitch =>
      'Anna\'s Archive に寄付すると高速ダウンロードが使え、みんなのためのサービス運営を支えられます。下に秘密キーを入力できます。';

  @override
  String get annasSecretKey => 'Anna\'s Archive 秘密キー';

  @override
  String get supportThisApp => 'このアプリを支援';

  @override
  String get sponsorPitch => 'このアプリを気に入っていただけたら、開発を支援してください。より良くするための時間を作れます!';

  @override
  String get sponsorOnGithub => 'GitHub でスポンサー';

  @override
  String get stayUpdated => 'お知らせを受け取る';

  @override
  String get notifyOnComplete => 'ダウンロードが終わったら通知します。';

  @override
  String get chooseTheme => 'テーマを選ぶ';

  @override
  String get lightThemeShort => 'ライト';

  @override
  String get darkThemeShort => 'ダーク';

  @override
  String get verifyingAccess => 'アクセスを確認中';

  @override
  String get done => '完了';

  @override
  String get nothingToRead => 'このページには読み上げる内容がありません';

  @override
  String get noVoiceAvailable => '読み上げに使える音声がありません';

  @override
  String get pauseReadingAloud => '読み上げを一時停止';

  @override
  String get resumeReadingAloud => '読み上げ';

  @override
  String get stopReadingAloud => '読み上げを停止';

  @override
  String get speechSpeed => '読み上げ速度';

  @override
  String get decreaseFontSize => '文字を小さく';

  @override
  String get increaseFontSize => '文字を大きく';

  @override
  String get close => '閉じる';

  @override
  String get sortLibrary => 'ライブラリを並べ替え';

  @override
  String get reloadHealthData => '状態を再読み込み';

  @override
  String addServiceMirror(String title) {
    return '$title のミラーを追加';
  }

  @override
  String get deleteMirrorTooltip => 'ミラーを削除';

  @override
  String get ttsEngineMissing =>
      '音声エンジンが見つかりません。システム設定でインストールしてください(例:Speech Services)。';

  @override
  String get previousPage => '前のページ';

  @override
  String get nextPage => '次のページ';

  @override
  String searchingOn(String source) {
    return '$source の検索結果';
  }

  @override
  String get sourceLibgen => 'LibGen';

  @override
  String get sourceZlib => 'Z-Library';

  @override
  String get sourceAnnas => 'Anna\'s Archive';

  @override
  String downloadFrom(String source) {
    return '$source からダウンロード中';
  }

  @override
  String get tryingNextSource => '見つからないため次のソースを検索中…';

  @override
  String get slowMirrorsSkipped => '速いミラーを使用中';

  @override
  String whatsNewTitle(String version) {
    return '$version の新機能';
  }

  @override
  String get whatsNewIntro => 'LightLib がアップデートされました。変更点をお知らせします。';

  @override
  String get whatsNewTabFeatures => '新機能';

  @override
  String get whatsNewTabSources => 'ソースとミラー';

  @override
  String get whatsNewProvidersHint =>
      'このバージョンで検索ソースとミラーが追加されました。リストを更新すると使えないミラーが外れて新しいミラーが入り、3つの検索ソースがすべて有効になります。';

  @override
  String get whatsNewUpdateInstances => 'ミラーリストを更新';

  @override
  String get whatsNewInstancesUpdated => 'ミラーリストを更新しました';

  @override
  String get whatsNewContinue => '続ける';

  @override
  String get whatsNewFeatureSpeed =>
      'ダウンロードの開始が速くなりました:ミラーの事前確認なしで速いホストから、遅い IPFS ゲートウェイは最後に。';

  @override
  String get whatsNewFeatureSourceLabels => '検索結果とダウンロードに、どのカタログから来たかが表示されます。';

  @override
  String get whatsNewFeatureCovers => 'LibGen の表紙がない場合は本の詳細ページから取得します。';

  @override
  String get zlibRecommendationsTitle => 'こちらもおすすめ';

  @override
  String get zlibRecommendationsLoadMore => 'もっと見る';

  @override
  String get zlibRecommendationsLoadFailed => '本をこれ以上読み込めませんでした';

  @override
  String get searchingSources => '検索中…';

  @override
  String searchingSource(String source) {
    return '$source を検索中…';
  }

  @override
  String tryingNextSourceNamed(String previous, String source) {
    return '$previous で見つからないため $source を検索中…';
  }

  @override
  String get translationTranslate => '翻訳';

  @override
  String get translationShowOriginal => '原文を表示';

  @override
  String get translationNoModel => '翻訳モデルがまだインストールされていません。';

  @override
  String get translationNoGeminiKey => '翻訳するには Gemini API キーを登録してください。';

  @override
  String get translationOpenSettings => '設定';

  @override
  String get translationLoadingModel => '翻訳モデルを準備中…(初回は数分かかることがあります)';

  @override
  String translationTranslating(int count, String device) {
    return '翻訳中 · 残り $count 段落 · $device';
  }

  @override
  String translationReady(String device) {
    return '端末で翻訳済み · $device';
  }

  @override
  String get translationPaused => '翻訳を一時停止中';

  @override
  String get translationFailed => '翻訳モデルを実行できませんでした。';

  @override
  String get translationSettingsTitle => '端末内翻訳';

  @override
  String get translationSettingsSubtitle => '端末内のAIモデルでリーダーの本を翻訳';

  @override
  String get translationTargetLanguage => '翻訳先の言語';

  @override
  String get translationModels => 'モデル';

  @override
  String get translationModelsHint =>
      'LiteRT は GPU で動き、だめなら CPU に切り替えます。GGUF ファイルは LiteRT が動かない端末向けです。';

  @override
  String get translationRecommended => 'おすすめ';

  @override
  String get translationDownload => 'ダウンロード';

  @override
  String translationDownloadConfirm(String size) {
    return '$size をダウンロードします。できれば Wi-Fi を使ってください。ファイルはこの端末にだけ保存されます。';
  }

  @override
  String get translationVerifying => 'ファイルを確認中…';

  @override
  String translationDownloadFailed(String error) {
    return 'ダウンロードに失敗しました:$error';
  }

  @override
  String get translationInUse => '使用中';

  @override
  String get translationUse => '使う';

  @override
  String get translationDeleteConfirm => 'このモデルファイルを端末から削除しますか?';

  @override
  String get translationImportModel => 'モデルファイルを読み込む(.litertlm / .gguf)';

  @override
  String get translationNotAModel => '.litertlm か .gguf ファイルを選んでください。';

  @override
  String get translationImported => 'モデルを読み込んで選択しました。';

  @override
  String get translationImportFailed => 'モデルファイルを読み込めませんでした。';

  @override
  String get translationBatteryNote =>
      '読書中は画面に表示されている段落から先に翻訳し、結果は保存されるので読み返すときはすぐに表示されます。アプリがバックグラウンドにあるときは翻訳を止めます。';

  @override
  String get translationClearCache => '保存した翻訳を削除';

  @override
  String get translationCacheCleared => '保存した翻訳を削除しました。';

  @override
  String get importBooks => 'EPUB / PDF を読み込む';

  @override
  String get importBooksFailed => 'ファイル選択を開けませんでした。';

  @override
  String importBooksResult(int imported, int existing, int failed) {
    return '追加 $imported 冊 · 登録済み $existing 冊 · 失敗 $failed 冊';
  }

  @override
  String get translationAutoLibrary => 'ライブラリの本をバックグラウンドで翻訳';

  @override
  String get translationAutoLibraryHint =>
      'オンにしたときだけ動作します。1段落ごとに休みながらゆっくり翻訳し、読書中や端末が熱いとき、バッテリーが少ないときは待機します。アプリを離れても通知とともに続きます。翻訳は各本の隣に保存されます。';

  @override
  String get translationBookDone => '完了';

  @override
  String get readerViewOptions => '表示';

  @override
  String get readerLayoutScroll => 'スクロール';

  @override
  String get readerLayoutPagesLtr => 'ページめくり(左→右)';

  @override
  String get readerLayoutPagesRtl => 'ページめくり(右→左・マンガ式)';

  @override
  String get readerFonts => 'フォント';

  @override
  String get fontsSettingsSubtitle => '韓国語・日本語・ラテン文字のフォント';

  @override
  String get fontsHint =>
      '文字ごとに別のフォントを使います。Google Fonts は最初に一度ダウンロードすれば、あとはオフラインでも使えます。.ttf/.otf ファイルを読み込むこともできます。';

  @override
  String get fontKorean => '韓国語のフォント';

  @override
  String get fontJapanese => '日本語のフォント';

  @override
  String get fontLatin => 'ラテン文字のフォント';

  @override
  String get fontSystem => 'システムのデフォルト';

  @override
  String get fontFile => 'ファイル';

  @override
  String get fontImport => 'フォントファイルを読み込む(.ttf / .otf)';

  @override
  String fontImported(String family) {
    return 'フォントを読み込みました:$family';
  }

  @override
  String get fontImportFailed => 'フォントを読み込めませんでした。';

  @override
  String get readerThemesSettings => 'テーマと設定';

  @override
  String get readerThemeOriginal => 'オリジナル';

  @override
  String get readerThemePaper => 'ペーパー';

  @override
  String get readerThemeCalm => 'カーム';

  @override
  String get readerThemeQuiet => 'クワイエット';

  @override
  String get readerThemeBold => 'ボールド';

  @override
  String get readerThemeNight => 'ナイト';

  @override
  String get readerLayout => '表示方式';

  @override
  String get readerLayoutPagesShort => 'ページ';

  @override
  String get readerLayoutMangaShort => '右綴じ';

  @override
  String get readerFont => 'フォント';

  @override
  String get readerAllFonts => '言語別フォント設定';

  @override
  String get readerCustomize => 'カスタマイズ';

  @override
  String get readerFontSize => '文字サイズ';

  @override
  String get readerLineSpacing => '行間';

  @override
  String get readerLetterSpacing => '字間';

  @override
  String get readerMargins => '余白';

  @override
  String get readerJustify => '両端揃え';

  @override
  String get readerBoldText => '太字テキスト';

  @override
  String get readerReset => 'リセット';

  @override
  String get readerContents => '目次';

  @override
  String get libraryContinueReading => '続きを読む';

  @override
  String get libraryAllBooks => 'すべての本';

  @override
  String libraryBookCount(int count) {
    return '$count冊';
  }

  @override
  String get libraryNoMatches => '条件に合う本がありません';

  @override
  String get libraryEmpty => 'ライブラリは空です';

  @override
  String get libraryEmptyHint => 'お手持ちのEPUB・PDFファイルを読み込んで読み始めましょう。';

  @override
  String get bookGenre => 'ジャンル';

  @override
  String get bookCollections => 'コレクション';

  @override
  String get genreAll => 'すべて';

  @override
  String get genreNone => '未設定';

  @override
  String get genreLightNovel => 'ライトノベル';

  @override
  String get genreComic => 'コミック';

  @override
  String get genreNovel => '小説';

  @override
  String get genreEnglishNovel => '英語小説';

  @override
  String get genreEssay => 'エッセイ';

  @override
  String get genreScience => '科学';

  @override
  String get genreHumanities => '人文';

  @override
  String get genreBusiness => 'ビジネス';

  @override
  String get genrePaper => '論文';

  @override
  String get genreTextbook => '学習・教材';

  @override
  String get genreOther => 'その他';

  @override
  String get translationLightNovelStyle => 'ライトノベル文体';

  @override
  String get translationLightNovelStyleHint =>
      'タメ口・敬語、キャラ固有の口調、呼称、擬音を活かします。ノンフィクションではオフにしてください。文体ごとに翻訳は別に保存されます。';

  @override
  String get libraryBookOptions => '本の設定';

  @override
  String get libraryRecentlyAdded => '最近追加';

  @override
  String get libraryReadingNow => '読書中';

  @override
  String libraryFinishedCount(int count) {
    return '$count冊読了';
  }

  @override
  String get recentSearches => '最近の検索';

  @override
  String get clearAll => 'すべて削除';

  @override
  String get removeFromHistory => '履歴から削除';

  @override
  String get searchHistoryFill => '検索語を編集';

  @override
  String get showMore => 'もっと見る';

  @override
  String get showLess => '閉じる';

  @override
  String get searchHistorySection => '検索履歴';

  @override
  String get saveSearchHistory => '検索履歴を保存';

  @override
  String get saveSearchHistoryHint => '検索タブに最近の検索を表示します';

  @override
  String get clearSearchHistory => '検索履歴を消去';

  @override
  String savedSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '保存された検索 $count件',
      zero: '保存された検索はありません',
    );
    return '$_temp0';
  }

  @override
  String get searchHistoryCleared => '検索履歴を消去しました';

  @override
  String get themeSystemShort => 'システム';

  @override
  String get themeLightShort => 'ライト';

  @override
  String get themeDarkShort => 'ダーク';

  @override
  String get recapTitle => '読書記録';

  @override
  String get recapCheckpoints => '読了チェックポイント';

  @override
  String get recapBooksUnit => '冊';

  @override
  String get recapDaysUnit => '日';

  @override
  String get recapAllCheckpoints => 'すべてのチェックポイントを達成！';

  @override
  String recapToNextCheckpoint(int remaining, int next) {
    return '$next冊まであと$remaining冊';
  }

  @override
  String get recapStreak => '連続読書';

  @override
  String get recapStreakStart => '今日読んで始めよう';

  @override
  String recapLongestStreak(int days) {
    return '最長 $days日';
  }

  @override
  String get recapLastFourWeeks => '直近4週間';

  @override
  String recapReadingDays(int days) {
    return '読書日 $days日';
  }

  @override
  String recapMonthTitle(String monthName) {
    return '$monthNameのまとめ';
  }

  @override
  String get recapFinishedThisMonth => '今月の読了';

  @override
  String get recapGenreMix => 'ジャンル構成';

  @override
  String get translationPromptFormat => 'プロンプト形式';

  @override
  String get translationPromptFormatHint =>
      'このモデルへの依頼の書き方です。翻訳専用モデルは学習時と同じ形式で最も良く動きます。自動はモデルに合わせて選びます。';

  @override
  String promptFormatAuto(String format) {
    return '自動（$format）';
  }

  @override
  String get promptFormatGeneral => '汎用（Gemma など）';

  @override
  String get promptFormatHyMt => 'Hy-MT 翻訳モデル';

  @override
  String get promptFormatJaKo => '日→韓 台詞翻訳モデル';

  @override
  String get promptFormatKoreanOnly => 'この形式は韓国語にのみ翻訳します。他の言語には汎用形式を使います。';

  @override
  String translationSomeFailed(int count) {
    return '翻訳できなかった段落 $count件';
  }

  @override
  String get translationReadyPlain => '端末で翻訳済み';

  @override
  String translationNeedsRam(int gb) {
    return 'RAM ${gb}GB以上';
  }

  @override
  String get translationFaster => '高速';

  @override
  String get translationChargingOnly => '充電中のみ';

  @override
  String get translationChargingOnlyHint => '充電器がつながるまで待ち、バッテリーを使いません。';

  @override
  String get translationDevice => '演算装置';

  @override
  String get translationDeviceAuto => 'GPU優先(速い)';

  @override
  String get translationDeviceCpu => 'CPU(GPUは画面用に空ける)';

  @override
  String get translationDeviceHint =>
      '翻訳中に画面がカクつくならCPUを試してください。遅くなりますが、GPUを画面描画に残します。';

  @override
  String get translationNoticeChannel => 'バックグラウンド翻訳';

  @override
  String get translationNoticeTitle => 'ライブラリの本を翻訳中';

  @override
  String translationNoticeProgress(String title, int percent) {
    return '$title · $percent%';
  }

  @override
  String translationNoticeCount(int done, int total, int book, int books) {
    return '$done/$total 段落 · $books冊中$book冊目';
  }

  @override
  String get translationNoticeStop => '停止';

  @override
  String get translationNoticeDone => 'ライブラリの翻訳が完了';

  @override
  String translationNoticeDoneCount(int count) {
    return '翻訳済みの本 $count冊';
  }

  @override
  String get translationWaitReading => '読書中のため待機中';

  @override
  String get translationWaitAppClosed => 'アプリを開くと再開';

  @override
  String get translationWaitWarm => '端末が熱いため休憩中';

  @override
  String get translationWaitBattery => 'バッテリー残量不足、充電で再開';

  @override
  String get translationWaitPowerSave => '省電力モードのため一時停止';

  @override
  String get translationWaitCharger => '充電器の接続待ち';

  @override
  String get readerWriting => '組み方向';

  @override
  String get readerWritingAuto => '本の設定';

  @override
  String get readerWritingHorizontal => '横書き';

  @override
  String get readerWritingVertical => '縦書き';

  @override
  String get readerLoadFailed => 'この本を表示できませんでした。';

  @override
  String get readerOpenSimple => 'シンプルリーダーで開く';

  @override
  String get ok => 'OK';

  @override
  String get downloadPreparing => '準備中…';

  @override
  String get downloadStartedTitle => 'ダウンロードを開始しました';

  @override
  String get downloadStartedBody => '完了するとライブラリに追加されます。進行状況は通知で確認できます。';

  @override
  String get downloadFastBadge => '高速ダウンロード';

  @override
  String get downloadNotStartedTitle => 'ダウンロードを開始できませんでした';

  @override
  String get updateAvailableTitle => '新しいバージョンがあります';

  @override
  String get updateReadyTitle => 'アップデートの準備ができました';

  @override
  String get updateChangesTitle => '変更点';

  @override
  String get updateNoNotes => 'このビルドの変更点はありません。';

  @override
  String get updateDownloading => 'ダウンロード中…';

  @override
  String get updateDownloadFailed => 'アップデートをダウンロードできませんでした。';

  @override
  String get updateDownloadInstall => 'ダウンロードしてインストール';

  @override
  String updateDownloadInstallSize(String size) {
    return 'ダウンロードしてインストール · $size';
  }

  @override
  String get updateInstallNow => '今すぐインストール';

  @override
  String get updateLater => 'あとで';

  @override
  String get updateViewOnGithub => 'GitHub';

  @override
  String get updateAction => 'アップデート';

  @override
  String get autoDownloadUpdates => 'アップデートを自動でダウンロード';

  @override
  String get autoDownloadUpdatesHint => 'Wi-Fi で新しいビルドを先に取得し、すぐインストールできます';

  @override
  String get releaseHistoryTitle => 'アップデート履歴';

  @override
  String get releaseHistoryHint => 'GitHub で公開されたすべてのビルド';

  @override
  String get releaseHistoryFailed => 'アップデート履歴を読み込めませんでした。';

  @override
  String get releaseLatest => '最新';

  @override
  String get releaseInstalled => '使用中';

  @override
  String get widgetEmptyLibrary => 'ライブラリに追加した本がここに表示されます';

  @override
  String get widgetNextUp => '次の本';

  @override
  String get glossaryTitle => '用語集';

  @override
  String get glossaryHint => '翻訳はいつもこの表記を使います。タップして修正できます。';

  @override
  String get glossaryMaking => '本を読んで用語集を作成中…';

  @override
  String get glossaryEmpty => 'まだ用語集がありません。この本を翻訳すると作成されます。';

  @override
  String get glossaryRemake => '作り直す';

  @override
  String get glossaryKindPerson => '人物';

  @override
  String get glossaryKindPlace => '場所';

  @override
  String get glossaryKindTerm => '用語';

  @override
  String get glossaryGenderMale => '男';

  @override
  String get glossaryGenderFemale => '女';

  @override
  String get glossaryGenderUnknown => '不明';

  @override
  String get glossaryKorean => '翻訳での表記';

  @override
  String get japanLightNovels => 'ライトノベル';

  @override
  String get japanNewLiterature => '新文芸';

  @override
  String get japanManga => 'マンガ';

  @override
  String get storageNotWritable =>
      'そのフォルダには保存できません。アプリのフォルダか、Download・Documents内のフォルダを選んでください。';

  @override
  String get priorityTranslate => 'この本を最後まで翻訳';

  @override
  String get priorityTranslateHint =>
      'ほかの本より先に、終わるまで休まず翻訳します。画面を消しても続き、本体がかなり熱くなったときだけ一時停止します。';

  @override
  String get priorityTranslating => 'この本を優先して翻訳中';

  @override
  String get priorityTranslateDone => '翻訳済み';

  @override
  String get priorityTranslatePreparing => '準備中…';

  @override
  String get priorityTranslateNoModel => '先に翻訳モデルをインストールしてください（設定 > 端末内翻訳）';

  @override
  String priorityTranslateProgress(int done, int total, int percent) {
    return '$done/$total 段落 · $percent%';
  }

  @override
  String translationNoticeBookDone(String title) {
    return '「$title」の翻訳が完了';
  }

  @override
  String get coverHide => '表紙を隠す';

  @override
  String get coverShow => '表紙を表示';

  @override
  String get coverHideHint => '本棚、本の画面、ホーム画面ウィジェットで表紙の代わりにタイトルを表示します';

  @override
  String get translationEngine => '翻訳エンジン';

  @override
  String get translationEngineDevice => '端末';

  @override
  String get translationEngineGemini => 'Gemini';

  @override
  String get translationEngineGeminiHint =>
      'Google Gemini がインターネット経由で翻訳します。1冊数分、端末のモデルより高品質。';

  @override
  String get geminiKey => 'APIキー';

  @override
  String get geminiKeyHint =>
      'Google AI Studio（aistudio.google.com/apikey）で無料発行。バックアップには含まれず、同期にログインするとほかの端末と共有されます（設定 → 同期でオフにできます）。';

  @override
  String geminiKeySaved(String hint) {
    return '保存済みのキー $hint';
  }

  @override
  String get geminiGetKey => 'キーを取得';

  @override
  String get geminiTest => '保存して接続確認';

  @override
  String get geminiTestOk => '接続しました';

  @override
  String get geminiTestBadKey => 'キーが無効です';

  @override
  String geminiTestFailed(String error) {
    return '接続できません: $error';
  }

  @override
  String get geminiModel => 'モデル';

  @override
  String geminiModelInfo(int rpd, String input, String output) {
    return '無料: 1日約$rpd回 · 有料 100万トークンあたり \$$input / \$$output';
  }

  @override
  String get geminiUsageTitle => '今日の使用量';

  @override
  String geminiUsageResets(String time) {
    return '$timeにリセット（米国太平洋時間の0時）';
  }

  @override
  String geminiUsageRequests(int count, int limit) {
    return 'リクエスト $count / $limit回';
  }

  @override
  String geminiUsageRequestsEstimate(int count, int limit) {
    return 'リクエスト $count回（無料枠は約$limit回）';
  }

  @override
  String geminiUsageOther(String model, int count, int limit) {
    return '$model: 今日のリクエスト $count / $limit回';
  }

  @override
  String geminiUsageTokens(String input, String output) {
    return 'トークン 入力 $input · 出力 $output';
  }

  @override
  String geminiUsageParagraphs(int count) {
    return '翻訳した段落 $count';
  }

  @override
  String geminiUsageBlocked(int safety, int prohibited) {
    return 'フィルターでブロック $safety · ポリシーで拒否 $prohibited';
  }

  @override
  String geminiUsageOnDevice(int count) {
    return '端末で代わりに翻訳 $count';
  }

  @override
  String get geminiTierFree => '無料枠';

  @override
  String get geminiTierPaid => '有料枠';

  @override
  String get geminiTierUnknown => '枠は未確認（上限に達すると表示）';

  @override
  String geminiCost(String cost) {
    return '有料料金での目安 $cost';
  }

  @override
  String get geminiExhausted => '今日の上限に達しました。リセットまで端末で翻訳を続けます。';

  @override
  String get geminiSafety => '安全フィルター';

  @override
  String get geminiSafetyHint =>
      '15歳以上・成人向けの本は「ブロックしない」がおすすめです。児童の安全など Google が常にブロックする内容は設定に関係なくブロックされ、その段落は原文のまま残ります。';

  @override
  String get geminiHarmHarassment => '嫌がらせ';

  @override
  String get geminiHarmHate => 'ヘイトスピーチ';

  @override
  String get geminiHarmSexual => '性的な内容';

  @override
  String get geminiHarmDangerous => '危険な内容';

  @override
  String get geminiBlockOff => 'ブロックしない';

  @override
  String get geminiBlockOnlyHigh => '高のみ';

  @override
  String get geminiBlockMedium => '中以上';

  @override
  String get geminiBlockLow => '低以上';

  @override
  String get geminiDeviceFallback => 'Gemini が使えないときは端末で続ける';

  @override
  String get geminiDeviceFallbackHint =>
      '上限・フィルター・接続の問題のとき、その段落だけ端末のモデルで翻訳します。';

  @override
  String get geminiPolish => '直訳調の段落を整える';

  @override
  String get geminiPolishHint =>
      '直訳調が強い段落だけ、もう一度Geminiに送って自然な文に直します。リクエストとトークンが少し増えます。';

  @override
  String get geminiConcurrency => '同時リクエスト';

  @override
  String get geminiPrivacyNote =>
      '本文が Google に送信されます。無料枠では Google の製品改善に使われることがあり、有料枠では使われません。';

  @override
  String get geminiThinking => '思考の量';

  @override
  String get geminiThinkingSpeed => '速度優先';

  @override
  String get geminiThinkingBalanced => 'バランス';

  @override
  String get geminiThinkingQuality => '品質優先';

  @override
  String get geminiThinkingHint =>
      '答える前に長く考えるほどニュアンスをよく汲み取りますが、リクエストごとの時間と費用が増えます（思考トークンは出力料金）。';

  @override
  String get translationClearBook => 'この本の翻訳を削除';

  @override
  String get translationClearBookConfirm =>
      'この本に保存された翻訳をすべて削除します。読み直すか「この本を最後まで翻訳」で改めて翻訳します。';

  @override
  String get translationClearBookDone => '翻訳を削除しました';

  @override
  String get translationExport => '翻訳版EPUBを書き出す';

  @override
  String get translationExportNone => 'この本はまだ翻訳されていません';

  @override
  String translationExportDone(int translated, int total) {
    return '$total段落中$translated段落を翻訳したEPUBを作成しました';
  }

  @override
  String get translationExportFailed => 'この本は書き出せません';

  @override
  String get studyTitle => '学習';

  @override
  String get studyTranslationLayout => '訳の表示';

  @override
  String get studyLayoutReplace => '原文の代わり';

  @override
  String get studyLayoutBelow => '原文の下';

  @override
  String get studyLayoutHidden => 'タップで表示';

  @override
  String get studyLayoutHint => '原文の下・タップで表示では本は原文のまま、段落ごとに下へ訳が付きます。';

  @override
  String get studyFurigana => 'ふりがな';

  @override
  String get studyFuriganaOff => 'オフ';

  @override
  String get studyFuriganaHard => 'レベル以上';

  @override
  String get studyFuriganaAll => 'すべて';

  @override
  String get studyLevel => '自分のレベル';

  @override
  String get studyWordTap => '単語をタップして意味を見る';

  @override
  String get studyWordTapHint => '画面の両端はそのままページをめくります。';

  @override
  String get studyTools => '単語ツール';

  @override
  String studyToolsDownload(String size) {
    return 'ダウンロード（$size）';
  }

  @override
  String get studyToolsWhy =>
      'ふりがな・単語タップ・難易度には日本語の形態素辞書（kuromoji）が必要で、一度だけダウンロードします。';

  @override
  String studyToolsDownloading(int percent) {
    return 'ダウンロード中… $percent%';
  }

  @override
  String get studyToolsFailed => 'ダウンロードできませんでした';

  @override
  String get studyToolsReady => '準備完了';

  @override
  String get studyDifficulty => 'この本の難易度';

  @override
  String get studyWordBook => '単語帳';

  @override
  String get studySelectHint => '文字を長押しで選ぶと、単語の意味や文の解説が見られます。';

  @override
  String get studyMeaning => '意味';

  @override
  String get studyExplain => '文の解説';

  @override
  String get studyAddWord => '単語帳に追加';

  @override
  String get studyWordAdded => '単語帳にあり';

  @override
  String get studyLookingUp => '調べています…';

  @override
  String get studyExplaining => '解説しています…';

  @override
  String get studyNoEngine => '単語を調べるには翻訳（端末のモデルかGemini）を設定してください。';

  @override
  String get studyNoAnswer => '答えが返りませんでした。';

  @override
  String get studyOtherMeanings => 'ほかの意味';

  @override
  String get studyKanji => '漢字';

  @override
  String get studyNotOnList => 'JLPT外';

  @override
  String get studySentence => '文';

  @override
  String get studyTranslation => '訳';

  @override
  String get studyWords => '単語';

  @override
  String get studyGrammar => '文法';

  @override
  String get studyNuance => 'ニュアンス';

  @override
  String studyAnalyzing(int percent) {
    return '本を読んでいます… $percent%';
  }

  @override
  String get studyAnalysisFailed => '本を読めませんでした';

  @override
  String get studyLevelShare => 'JLPTレベル別の単語';

  @override
  String studyHarderShare(int percent, String level) {
    return 'JLPTの単語の$percent%が$levelより難しい';
  }

  @override
  String get studyFrequentHard => 'よく出るレベル以上の単語';

  @override
  String studyTimes(int count) {
    return '$count回';
  }

  @override
  String studyAddAll(int count) {
    return '$count語を単語帳に追加';
  }

  @override
  String studyAddedCount(int count) {
    return '$count語を追加しました';
  }

  @override
  String get studyToday => '今日';

  @override
  String studyStreak(int days) {
    return '$days日連続';
  }

  @override
  String studyLookedUp(int count) {
    return '調べた単語 $count';
  }

  @override
  String studyExplainedCount(int count) {
    return '解説 $count';
  }

  @override
  String studyReviewedCount(int count) {
    return '復習 $count';
  }

  @override
  String studyCharsRead(int count) {
    return '原文 $count字';
  }

  @override
  String studyDue(int count) {
    return '$count枚';
  }

  @override
  String get studyStartReview => '復習';

  @override
  String get studyNothingDue => '今は復習するカードがありません';

  @override
  String get studyEmpty => '読みながら追加した単語がここに出ます。';

  @override
  String get studyExportAnki => 'Ankiへ書き出す';

  @override
  String get studyShowAnswer => '答えを見る';

  @override
  String get studyAgain => 'もう一度';

  @override
  String get studyHard => '難しい';

  @override
  String get studyGood => '普通';

  @override
  String get studyEasy => '簡単';

  @override
  String get studyReviewDone => '今日の復習は終わり';

  @override
  String get studyDueNow => '今';

  @override
  String get studyNew => '新規';

  @override
  String studyMinutes(int count) {
    return '$count分';
  }

  @override
  String studyDays(int count) {
    return '$count日';
  }

  @override
  String studyTotalWords(int count) {
    return '$count語';
  }

  @override
  String get syncTitle => '同期';

  @override
  String get syncHint =>
      '本・読んだ位置・翻訳・用語集を、このアプリとLightLib Webで共有します(自分のSupabaseプロジェクト)。';

  @override
  String get syncSignIn => 'Googleでログイン';

  @override
  String get syncSignOut => 'ログアウト';

  @override
  String get syncLinkDevice => '電子ペーパー端末を連携';

  @override
  String get syncLinkDeviceCode =>
      '10分以内にLightLib E-inkでこのコードを入力してください。一度だけ使え、その端末はこのアカウントでログインしたままになります。';

  @override
  String syncLinkDeviceFailed(String error) {
    return 'コードを作成できませんでした: $error';
  }

  @override
  String syncSignedInAs(String email) {
    return '$email でログイン中';
  }

  @override
  String get syncNow => '今すぐ同期';

  @override
  String get syncRunning => '同期中…';

  @override
  String get syncAuto => '自動で同期';

  @override
  String get syncAutoHint => 'アプリを開いたとき、戻ったとき、読み終えたとき。';

  @override
  String syncLast(String time, String summary) {
    return '前回の同期 $time: $summary';
  }

  @override
  String syncNoSpace(int count) {
    return '容量がいっぱいのため $count 冊はアップロードできませんでした。';
  }

  @override
  String syncFailed(String error) {
    return '同期に失敗しました: $error';
  }

  @override
  String get syncUnavailable => '今は同期を使えません。';

  @override
  String get webAddBooks => 'EPUBを追加';

  @override
  String get webLibraryEmpty => 'まだ本がありません。EPUBを追加するか、ログインしてスマホの本棚を取り込んでください。';

  @override
  String webAdded(int count) {
    return '$count 冊追加';
  }

  @override
  String get webDeleteBook => '本を削除';

  @override
  String webDeleteConfirm(String title) {
    return '「$title」を削除しますか?同期中は他の端末からも削除されます。';
  }

  @override
  String get webCancel => 'キャンセル';

  @override
  String get webDelete => '削除';

  @override
  String syncDeletesHeld(int count) {
    return 'この端末で $count 冊が一度に消えたため、他の端末では削除していません。';
  }

  @override
  String get syncNotifyTitle => 'LightLib 同期';

  @override
  String get syncStageChecking => '変更を確認中…';

  @override
  String syncStageUploading(int done, int total) {
    return '本をアップロード中 $done/$total';
  }

  @override
  String syncStageDownloading(int done, int total) {
    return '本をダウンロード中 $done/$total';
  }

  @override
  String syncStageTranslations(int done, int total) {
    return '翻訳 $done/$total';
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
    return '本 ↑$up ↓$down · 位置 ↑$positionsUp ↓$positionsDown · 翻訳 ↑$translationsUp ↓$translationsDown · 用語集 ↑$glossariesUp ↓$glossariesDown';
  }

  @override
  String syncUnfinished(int count) {
    return '$count 件が未完了';
  }

  @override
  String get syncNetworkLost => 'ネットワーク接続が切れたため、同期を完了できませんでした。次の同期で続きから行います。';

  @override
  String get syncUpToDate => 'すべて最新です。';

  @override
  String get syncDoneTitle => '同期完了';

  @override
  String get translationSavedOnly =>
      'これまでに保存された翻訳を表示しています。残りを翻訳するには翻訳エンジンを設定してください。';

  @override
  String get webFilterAll => 'すべて';

  @override
  String get webFilterReading => '読書中';

  @override
  String get webFilterDownloaded => 'このブラウザにある本';

  @override
  String get webFilterFinished => '読了';

  @override
  String get webSearchHint => 'タイトル・著者を検索';

  @override
  String get webSort => '並べ替え';

  @override
  String get webSortRecent => '最近読んだ順';

  @override
  String get webSortTitle => 'タイトル順';

  @override
  String get webSortAuthor => '著者順';

  @override
  String get webSortAdded => '追加した順';

  @override
  String get webContinue => '続きを読む';

  @override
  String get webRead => '読む';

  @override
  String webBookCount(int count) {
    return '$count冊';
  }

  @override
  String get webNoMatches => '該当する本がありません。';

  @override
  String get webDropHere => 'EPUB ファイルをドロップして追加';

  @override
  String get webOnAccount => 'アカウントに保管';

  @override
  String get webNotStarted => '未読';

  @override
  String webPercentRead(int percent) {
    return '$percent% 読了';
  }

  @override
  String webTranslated(int count, String language) {
    return '翻訳 $count 段落を保存済み（$language）';
  }

  @override
  String get webNoDescription => '紹介文がありません。';

  @override
  String get webRemoveCopy => 'このブラウザから削除';

  @override
  String get webRemoveCopyDone => 'このブラウザから削除しました。アカウントには残っています。';

  @override
  String get webRemoveCopyNotYet => 'まだアカウントにありません。先に同期してください。';

  @override
  String get webDeleteEverywhere => 'ライブラリから削除';

  @override
  String webDeleteEverywhereConfirm(String title) {
    return '「$title」をライブラリから削除しますか？すべての端末から消えます。';
  }

  @override
  String get webLoadingBook => '読み込み中…';

  @override
  String get webDownloadingBook => 'ダウンロード中…';

  @override
  String get webOpeningBook => '開いています…';

  @override
  String get webLoadFailed => 'この本を読み込めませんでした。';

  @override
  String get webRetry => '再試行';

  @override
  String get webClose => '閉じる';

  @override
  String get webSignInHint => 'ログインするとスマホのライブラリがここに表示されます。';

  @override
  String webSyncedAt(String time) {
    return '$time に同期';
  }

  @override
  String get webStorage => 'このブラウザの保存容量';

  @override
  String webStorageUsed(String size, int count) {
    return '$size 使用中 · 保存した本 $count 冊';
  }

  @override
  String get webStorageFree => 'ダウンロードした本を削除';

  @override
  String get webStorageFreeHint => '本はアカウントに残り、開くときにもう一度ダウンロードされます。';

  @override
  String webStorageFreed(int count) {
    return '$count 冊をこのブラウザから削除しました';
  }

  @override
  String get webSectionTranslation => '翻訳';

  @override
  String get webMore => 'その他';

  @override
  String get syncGeminiKey => 'Gemini キーを同期';

  @override
  String get syncGeminiKeyHint =>
      'ほかの端末でも同じキーを使います。オフにするとこの端末だけに保存し、プロジェクトのキーは削除します。';

  @override
  String get searchHint => '作品名・作者（韓国語でも）';

  @override
  String get searchEmptyField => '検索語を入力してください';

  @override
  String get searchFilters => 'フィルター';

  @override
  String get filterLanguage => '言語';

  @override
  String get filterFormat => 'ファイル形式';

  @override
  String get filterSort => '並び順';

  @override
  String get filterType => '種類';

  @override
  String get filterYear => '出版年';

  @override
  String get filterAll => 'すべて';

  @override
  String get filterOther => 'その他';

  @override
  String get filterReset => 'リセット';

  @override
  String get filterDone => '完了';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageKorean => '韓国語';

  @override
  String get languageEnglish => '英語';

  @override
  String get languageChinese => '中国語';

  @override
  String get sortRelevant => '関連度順';

  @override
  String get sortNewest => '新しい順';

  @override
  String get sortOldest => '古い順';

  @override
  String get sortLargest => '大きい順';

  @override
  String get sortSmallest => '小さい順';

  @override
  String get typeAnyBook => 'すべての本';

  @override
  String get typeUnknownBook => '分類なし';

  @override
  String get typeFiction => '小説';

  @override
  String get typeNonfiction => 'ノンフィクション';

  @override
  String get typeComic => '漫画';

  @override
  String get typeMagazine => '雑誌';

  @override
  String get typeStandards => '規格文書';

  @override
  String get typeArticle => '論文';

  @override
  String get yearBefore1980 => '1980年以前';

  @override
  String get searchStoreTitles => 'BOOK☆WALKERの作品';

  @override
  String get searchSuggestions => '検索候補';

  @override
  String get findOriginalTitle => '日本の原題を探す';

  @override
  String get originalTitleSearching => '原題を探しています…';

  @override
  String get originalTitleNone => '原題が見つかりませんでした';

  @override
  String get originalTitleNoEngine => '原題を探すには翻訳（端末のモデルかGemini）を設定してください';

  @override
  String get automaticSource => '自動';

  @override
  String get viewSeries => 'シリーズ';

  @override
  String get viewFiles => 'ファイル';

  @override
  String resultFileCount(int count) {
    return '$count件';
  }

  @override
  String get otherResults => 'その他の結果';

  @override
  String get nextPageFailed => '次のページを読み込めませんでした';

  @override
  String get noResultsHint => '日本語の原題や短い検索語、または上で別のソースを試してください。';

  @override
  String seriesVolumes(int count) {
    return '$count巻';
  }

  @override
  String seriesOthers(int count) {
    return 'ほか$count';
  }

  @override
  String volumeNumber(String number) {
    return '$number巻';
  }

  @override
  String get zlibAccountTitle => 'Z-Libraryアカウント';

  @override
  String get zlibAccountSubtitle => 'ログインすると自分のアカウントの上限でダウンロードします';

  @override
  String zlibAccountSignedIn(String name) {
    return 'ログイン中: $name';
  }

  @override
  String get zlibAccountWhy =>
      'アカウントなしではZ-Libraryはネットワークごとに1日数冊までです。ログインすると自分のアカウントとして取得し、その上限が適用されます。パスワードは保存せず、Z-Libraryが発行したセッションだけをこの端末に保管します。';

  @override
  String get zlibEmail => 'メール';

  @override
  String get zlibPassword => 'パスワード';

  @override
  String get zlibSignIn => 'ログイン';

  @override
  String get zlibSigningIn => 'ログイン中…';

  @override
  String get zlibSignInBrowser => 'ブラウザでログイン';

  @override
  String get zlibSignOut => 'ログアウト';

  @override
  String get zlibSignInFailed => 'ログインできませんでした。接続を確認するか、ブラウザでログインしてください。';

  @override
  String zlibLimits(int today, int limit) {
    return '今日 $today / $limit 冊';
  }

  @override
  String get zlibLimitsUnknown => '今日のダウンロード数を取得できませんでした';

  @override
  String get zlibSessionExpired => 'セッションが無効になりました。ログアウトして再度ログインしてください。';

  @override
  String get zlibBrowserHint => 'このページでログインすると自動で閉じます。';

  @override
  String syncUnreadable(int count, String names) {
    return '$count 冊はファイルを開けないため同期から外しました: $names。このアプリが作ったファイルではありません(他のアプリや以前のインストールが置いたもの)。もう一度ダウンロードするか、ライブラリの「EPUB / PDF を読み込む」で入れ直してください。';
  }

  @override
  String get syncHeldDelete => 'アカウントからも削除';

  @override
  String get syncHeldFetch => 'この端末に戻す';

  @override
  String syncHeldDeleteConfirm(int count) {
    return '$count 冊をアカウントと他の端末からも削除します。元に戻せません。';
  }

  @override
  String get translationEngineClaude => 'Claude';

  @override
  String get translationEngineClaudeHint =>
      'Anthropic の Claude が自分の API キーでインターネット経由で翻訳します。有料で、使った分がアカウントのクレジットから引かれます。';

  @override
  String get claudeKeyHint =>
      'Claude Console (platform.claude.com) で作成します。バックアップには入らず、同期にログインするとほかの端末と共有されます（設定 → 同期でオフにできます）。';

  @override
  String get claudeWorkspace => 'ワークスペース ID（任意）';

  @override
  String get claudeWorkspaceHint =>
      'キーが特定のワークスペースに紐づいていない場合だけ入力します (wrkspc_…)。それ以外は空のままで。';

  @override
  String claudeModelInfo(String input, String output) {
    return '100万トークンあたり 入力 \$$input / 出力 \$$output';
  }

  @override
  String get claudeThinkingHint =>
      '速度優先は考えずにすぐ答えます（Opus と Sonnet 5.6 は常に少し考えます）。長く考えるほどニュアンスが良くなりますが、リクエストごとの時間と費用が増えます（思考トークンは出力料金）。';

  @override
  String claudeUsageRequests(int count) {
    return 'リクエスト $count回';
  }

  @override
  String claudeUsageRefused(int count) {
    return '拒否された段落 $count';
  }

  @override
  String claudeCostToday(String cost) {
    return '今日の料金 約 $cost';
  }

  @override
  String claudeUsageOther(String model, int count, String cost) {
    return '$model: 今日のリクエスト $count回、約 $cost';
  }

  @override
  String get claudeExhausted =>
      'アカウントのクレジットを使い切りました。Claude Console でチャージしてから、キーをもう一度確認してください。';

  @override
  String claudeTestBadKey(String error) {
    return 'キーが使えません: $error';
  }

  @override
  String get claudePolishHint =>
      '直訳調の強い段落だけを Claude にもう一度送り、自然に直します。リクエストとトークンが少し増えます。';

  @override
  String get claudeDeviceFallbackHint =>
      '接続の問題、クレジット切れ、Claude がリクエストを断った場合、その段落だけ端末のモデルが翻訳します。';

  @override
  String get claudePrivacyNote =>
      '本の本文が Anthropic の API に送信されます。使った分は、キーが属するアカウントに課金されます。';

  @override
  String librarySelected(int count) {
    return '$count冊を選択';
  }

  @override
  String get librarySelectionTags => 'タグ・ジャンル';

  @override
  String get seriesGroup => 'シリーズにまとめる';

  @override
  String get seriesUngroup => 'シリーズから外す';

  @override
  String get seriesName => 'シリーズ名';

  @override
  String get seriesNameHint =>
      '既にあるシリーズと同じ名前にすると、そのシリーズに加わります。同じシリーズの本は、用語集で決めた名前を共有します。';

  @override
  String get seriesSection => 'シリーズ';

  @override
  String seriesGrouped(int count, String name) {
    return '$count冊を「$name」にまとめました';
  }

  @override
  String seriesUngrouped(int count) {
    return '$count冊をシリーズから外しました';
  }

  @override
  String get seriesGlossaryShare => 'シリーズ内で用語集を共有';

  @override
  String get seriesGlossaryShareHint =>
      '新しい巻の用語集が同じシリーズの他の巻で決めた名前を引き継ぎ、ある巻で直した名前・用語が他の巻にも自動で反映されます。オフにすると巻ごとに別々です。';

  @override
  String get syncClaudeKey => 'Claude キーを同期';

  @override
  String get syncClaudeKeyHint =>
      'ほかの端末でも同じキーとワークスペースを使います。オフにするとこの端末だけに保存し、プロジェクトのキーは削除します。';

  @override
  String glossaryRedone(int count) {
    return '$count段落を翻訳し直します';
  }

  @override
  String get webSelect => '選択';

  @override
  String get seriesRename => 'シリーズ名を変更';

  @override
  String get seriesDissolve => 'シリーズを解除';

  @override
  String get webTranslateWholeHint => 'このタブを開いている間、最後まで翻訳します。読書中も続きます。';

  @override
  String get webTranslateNoEngine => '翻訳するには設定で Gemini か Claude のキーを入れてください。';

  @override
  String webTranslateStopped(String reason) {
    return '翻訳が止まりました: $reason';
  }

  @override
  String get redoTranslating => '修正した用語で再翻訳中';

  @override
  String get glossaryRedoScope => 'この語がある段落を再翻訳';

  @override
  String get glossaryRedoNone => 'しない';

  @override
  String get glossaryRedoBook => 'この本';

  @override
  String get glossaryRedoSeries => 'シリーズ全体';

  @override
  String get glossaryRedoScopeHint =>
      'その段落だけを今すぐ、本を開かなくても最後まで再翻訳します。未翻訳の段落はそのままです。';

  @override
  String glossaryRedoProgress(int done, int total) {
    return '再翻訳中 · $done/$total 段落';
  }

  @override
  String get glossaryRedoWaiting => '再翻訳待ち';

  @override
  String get glossaryRedoNothing => '再翻訳する段落がありません。この語がある翻訳済みの段落がありません。';

  @override
  String glossarySeriesTitle(String name) {
    return '$name の用語集';
  }

  @override
  String get webGlossaryNoBooks => 'このブラウザーにはこのシリーズの本がまだありません。先に開いてください。';

  @override
  String get bookMarkFinished => '読了にする';

  @override
  String get bookMarkUnfinished => '読了を解除';

  @override
  String get bookReadAgain => 'もう一度読む';

  @override
  String bookContinueFrom(int percent) {
    return '$percent%から続きを読む';
  }

  @override
  String get bookReadToday => '今日読んだ';

  @override
  String get bookReadYesterday => '昨日読んだ';

  @override
  String bookReadDaysAgo(int days) {
    return '$days日前に読んだ';
  }

  @override
  String bookFinishedOn(String date) {
    return '$date 読了';
  }

  @override
  String get bookAbout => '作品紹介';

  @override
  String get bookNoDescription => '紹介文がありません。';

  @override
  String get bookMore => 'その他';

  @override
  String get bookShare => '共有';

  @override
  String bookOpeningAt(int percent) {
    return '$percent%の位置を開いています…';
  }

  @override
  String get bookOpening => '本を開いています…';

  @override
  String get libraryNowReading => 'いま読んでいる本';

  @override
  String get libraryAlsoReading => 'ほかに読んでいる本';

  @override
  String get libraryBackToOverview => '概要に戻る';

  @override
  String get bookFinishedToast => '読了！読み終えた本にしました。';

  @override
  String get readerTwoPages => '見開きで表示';

  @override
  String get readerTwoPagesHint => '開いた画面や広い画面でページめくりのとき';

  @override
  String get settingsCatSearch => '検索・ダウンロード';

  @override
  String get settingsCatReading => '読書・翻訳';

  @override
  String get settingsCatStorage => '保存・同期';

  @override
  String get settingsCatApp => 'アプリ情報';

  @override
  String get settingsReaderDefaults => 'ビューアの基本設定';

  @override
  String get settingsReaderDefaultsHint =>
      'ビューアの「Aa」と同じ設定です。ここで変えると、すべての本がその設定で開きます。';

  @override
  String get einkUsbTitle => '電子ペーパー端末（USB）';

  @override
  String get einkUsbHint =>
      'ネットワークのない電子ペーパー端末向けです。1. 本を選んでzipを作ります。2. 端末をUSBでつなぎ、ストレージの一番上（またはDownloadフォルダ）にzipをそのままコピーします。3. LightLib E-inkで「USBから取り込む」を押します。端末で読んだ位置は端末にだけ残ります。';

  @override
  String get einkUsbReading => '読書中の本';

  @override
  String get einkUsbAll => 'すべて';

  @override
  String get einkUsbNone => '選択解除';

  @override
  String einkUsbSelected(int count, String size) {
    return '$count冊 · $size';
  }

  @override
  String get einkUsbTranslated => '翻訳があれば翻訳版で';

  @override
  String get einkUsbTranslatedHint => 'アカウントに翻訳がある本は翻訳版で入れます(未翻訳の段落は原文のまま)。';

  @override
  String einkUsbParagraphs(int count) {
    return '翻訳 $count段落';
  }

  @override
  String get einkUsbMake => 'zipを作成';

  @override
  String einkUsbMaking(int done, int total) {
    return '本を詰めています $done/$total';
  }

  @override
  String einkUsbDone(String name) {
    return '$nameを保存しました。端末にそのままコピーしてください。';
  }

  @override
  String einkUsbFailed(String error) {
    return 'zipを作成できませんでした: $error';
  }

  @override
  String get einkUsbEmpty => 'アカウントの本の一覧がまだありません。先に同期してください。';

  @override
  String get einkUsbSignIn => '先に同期でログインしてください。';

  @override
  String get einkUsbHintDevice =>
      'ネットワークのない電子ペーパー端末向けです。このスマホにある本から作り、何もダウンロードしません。1. 本を選んでzipを作ります（スマホのDownloadフォルダに保存）。2. PC経由またはOTGで、端末のストレージの一番上（またはDownloadフォルダ）にzipをそのままコピーします。3. LightLib E-inkで「USBから取り込む」を押します。端末で読んだ位置は端末にだけ残ります。';

  @override
  String get einkUsbTranslatedHintDevice =>
      'このスマホに翻訳が保存されている本は翻訳版で入れます（未翻訳の段落は原文のまま）。';

  @override
  String get einkUsbEmptyDevice => 'このスマホにはまだEPUBの本がありません。';

  @override
  String einkUsbSavedDownloads(String name) {
    return 'Downloadフォルダに$nameとして保存しました。';
  }

  @override
  String einkUsbSavedApp(String path) {
    return 'アプリのフォルダに保存しました（$path）。共有で別の場所に移してください。';
  }

  @override
  String get einkUsbShare => '共有';

  @override
  String einkUsbMissing(String titles) {
    return 'ファイルを読めず入らなかった本: $titles';
  }

  @override
  String get einkUsbFilter => 'タイトル・著者で検索';

  @override
  String get einkUsbTile => 'ネットワークのない端末に入れるzipを、このスマホの本で作ります';

  @override
  String get batchTranslate => 'バッチ翻訳';

  @override
  String get batchTranslateChoiceTitle => '翻訳方式';

  @override
  String get batchTranslateRealtime => '今すぐ（リアルタイム）';

  @override
  String get batchTranslateRealtimeHint => '訳された所からすぐ読めます。通常料金。';

  @override
  String get batchTranslateBatch => 'バッチ（半額）';

  @override
  String get batchTranslateBatchHint =>
      'Claude の Batch API：費用は半分、通常1時間以内（最大24時間）。終わったら通知します。';

  @override
  String get batchNeedsClaude => 'バッチ翻訳は Claude（APIキー設定済み）でのみ使えます。';

  @override
  String batchQueued(int count) {
    return '$count冊をバッチ翻訳に追加しました';
  }

  @override
  String get batchQueueTitle => 'バッチ翻訳';

  @override
  String batchTranslationNoticeTitle(int count) {
    return 'バッチ翻訳中・$count冊';
  }

  @override
  String batchTranslationRequests(int done, int total) {
    return 'リクエスト $done/$total 件処理済み';
  }

  @override
  String batchTranslationWaiting(int count) {
    return 'リクエスト $count 件を送信中';
  }

  @override
  String get batchTranslationPreparing => '用語集とリクエストを準備中';

  @override
  String batchTranslationNoticeDone(int count) {
    return 'バッチ翻訳完了・$count冊';
  }

  @override
  String batchTranslationLeft(int count) {
    return '未翻訳の段落が $count 件残っています';
  }

  @override
  String batchBookProgress(int done, int total) {
    return '$done/$total 段落';
  }

  @override
  String get batchStageQueued => '待機中';

  @override
  String get batchStagePreparing => '用語集を作成中';

  @override
  String get batchStageTranslating => 'バッチ処理中';

  @override
  String get batchStageDone => '完了';

  @override
  String get batchStageFailed => '失敗';

  @override
  String get batchStageCanceled => 'キャンセル';

  @override
  String get batchCancelAll => 'すべて停止';

  @override
  String get batchCancelAllConfirm => '処理済みのリクエストは課金され、結果は保存されます。残りはキャンセルされます。';

  @override
  String get batchClearFinished => '完了分を消去';

  @override
  String get batchFinishRest => '残りを今すぐ翻訳';

  @override
  String batchSaved(String amount) {
    return '今日バッチで $amount 節約';
  }

  @override
  String get batchApiError => 'Batch API に接続できません。再試行中。';

  @override
  String get translationReadyDone => '翻訳済み';

  @override
  String translationReadyPercent(int percent) {
    return '$percent%翻訳済み';
  }

  @override
  String seriesTileCount(int done, int total) {
    return '$done/$total巻 読了';
  }

  @override
  String seriesTileNext(int done, int total, String volume) {
    return '$done/$total · 次は$volume';
  }

  @override
  String seriesTranslationSummary(int done, int total, int going) {
    return '翻訳済み $done/$total巻 · 進行中 $going巻';
  }

  @override
  String seriesMissing(String volumes) {
    return 'ライブラリにない巻: $volumes巻';
  }

  @override
  String seriesContinueWith(String volume) {
    return '$volumeを読む';
  }

  @override
  String get clear => 'クリア';

  @override
  String recapStreakDays(int count) {
    return '$count日連続';
  }

  @override
  String get libraryEmptyFind => '本を探す';

  @override
  String get libraryEmptyAccount => 'アカウントからライブラリを読み込む';

  @override
  String translationTranslatingAhead(int count, int ahead) {
    return '翻訳中 · 残り$count段落 · 先の$ahead段落は準備済み';
  }

  @override
  String get paragraphMenu => 'この段落';

  @override
  String get paragraphOriginal => '原文';

  @override
  String get paragraphTranslation => '翻訳';

  @override
  String get paragraphRetranslate => 'もう一度翻訳';

  @override
  String get paragraphFixName => '用語集で名前を直す';

  @override
  String get paragraphCopyOriginal => '原文をコピー';

  @override
  String get paragraphRetranslating => 'この段落をもう一度翻訳します';

  @override
  String get readerOtherDeviceTitle => '別の端末で先まで読んでいます';

  @override
  String readerOtherDeviceBody(int percent) {
    return '別の端末で$percent%まで読んでいます。そこへ移動しますか？';
  }

  @override
  String get readerOtherDeviceStay => 'ここから続ける';

  @override
  String readerOtherDeviceGo(int percent) {
    return '$percent%へ移動';
  }

  @override
  String get readerNextVolume => '次の巻';

  @override
  String get readerNextVolumeRead => '読む';

  @override
  String get widgetShelfTitle => '本棚';

  @override
  String get estimateNothingLeft => 'すべて翻訳済み';

  @override
  String estimateDevice(int paragraphs) {
    return '残り$paragraphs段落 · 端末で翻訳';
  }

  @override
  String estimateCloud(int paragraphs, int requests) {
    return '残り$paragraphs段落 · リクエスト約$requests回';
  }

  @override
  String estimateGeminiFree(int paragraphs, int requests, int days) {
    return '残り$paragraphs段落 · リクエスト約$requests回 · 無料枠で約$days日';
  }

  @override
  String estimateClaude(int paragraphs, int requests, String cost) {
    return '残り$paragraphs段落 · リクエスト約$requests回 · 約$cost';
  }

  @override
  String seriesMissingNext(int count, String volume) {
    return 'ライブラリにない$count巻 · $volumeから開く';
  }

  @override
  String get liveDownloadsTitle => '本をダウンロード中';

  @override
  String liveDownloadsText(int done, int total, int percent) {
    return '$done/$total冊 · $percent%';
  }

  @override
  String get liveDownloadsChannel => 'ダウンロードの進行';

  @override
  String get liveBatchTitle => 'Claudeバッチ翻訳';

  @override
  String liveBatchText(int done, int books, int percent) {
    return '$done/$books冊完了 · $percent%';
  }

  @override
  String get liveBatchChannel => 'バッチ翻訳の進行';

  @override
  String get onboardingFeatureTranslate => '本を丸ごと先に翻訳 - 端末・Gemini・Claudeから選択';

  @override
  String get onboardingFeatureSync => '本棚・読んだ位置・翻訳をすべての端末とWebで';

  @override
  String get onboardingFeatureSeries => 'シリーズでまとめて次の巻へ続けて読む';

  @override
  String get onboardingBack => '戻る';

  @override
  String get onboardingSkip => 'あとで';

  @override
  String get onboardingAccountTitle => 'アカウント';

  @override
  String get onboardingAccountBody =>
      'ログインすると、他の端末の本棚・位置・翻訳・APIキーを取り込みます。あとで設定 → 同期からでも大丈夫です。';

  @override
  String get onboardingEngineTitle => '何で翻訳しますか？';

  @override
  String get onboardingEngineBody =>
      '設定 → 翻訳でいつでも変えられます。ログイン済みなら、他の端末のキーがもう入っているかもしれません。';

  @override
  String get onboardingEngineDeviceNote => '端末での翻訳には、先にモデル（数GB）のダウンロードが必要です。';

  @override
  String get onboardingEngineDeviceGet => 'モデルを入手';

  @override
  String get onboardingNotifyTitle => '通知とアップデート';

  @override
  String get onboardingNotifyBody => 'ダウンロード・同期・本の一括翻訳の進み具合と完了をお知らせします。';

  @override
  String get whatsNewHighlights => '主な変更';

  @override
  String get whatsNewReleaseNotes => 'リリースノート';

  @override
  String get whatsNew3Library => '本棚：シリーズは1枠に。シリーズのページで続き・抜けている巻・翻訳状況が見られます。';

  @override
  String get whatsNew3Readiness =>
      '翻訳：本ごとに翻訳の進み具合を表示し、次に読む本から翻訳。残りと費用の目安も表示します。';

  @override
  String get whatsNew3Engines => 'Claudeの一括翻訳をバッチで半額に。シリーズ全体で名前の表記をひとつに。';

  @override
  String get whatsNew3Reader =>
      '読書：最後のページから次の巻へ、段落ごとのメニュー（再翻訳・名前の修正・コピー）、他の端末で先まで読んだときの確認。';

  @override
  String get whatsNew3Widgets =>
      'ウィジェット：読書中の本棚ウィジェット、タップですぐ本が開きます。アプリアイコン長押しでショートカット。';

  @override
  String get whatsNew3Live =>
      'ライブアップデート（Android 16）：ダウンロードと一括翻訳の進み具合をロック画面とステータスバーに。';

  @override
  String get whatsNew3Layout =>
      'タブを切り替えても画面はそのまま、グリッドは折り目を避け、設定の並びを整理、ホームのジャンル一覧を修復。';

  @override
  String get onboardingThemeSystem => 'システム';
}
