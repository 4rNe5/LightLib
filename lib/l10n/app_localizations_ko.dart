// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'LightLib';

  @override
  String get navHome => '홈';

  @override
  String get navSearch => '검색';

  @override
  String get navMyLibrary => '내 서재';

  @override
  String get navSettings => '설정';

  @override
  String get cancel => '취소';

  @override
  String get save => '저장';

  @override
  String get add => '추가';

  @override
  String get delete => '삭제';

  @override
  String get retry => '다시 시도';

  @override
  String get advancedSearch => '상세 검색';

  @override
  String get author => '저자';

  @override
  String get publisher => '출판사';

  @override
  String get searchLibraryHint => '서재 검색 (제목, 저자, 출판사, 연도)';

  @override
  String get newCollection => '새 컬렉션';

  @override
  String get noResultsFound => '검색 결과가 없습니다';

  @override
  String resultsFor(String query) {
    return '\'$query\' 검색 결과';
  }

  @override
  String get followSystem => '시스템 설정 따르기';

  @override
  String get lightTheme => '라이트 테마';

  @override
  String get darkTheme => '다크 테마';

  @override
  String get languageSetting => '언어';

  @override
  String get systemLanguage => '시스템 기본값';

  @override
  String get enableNotifications => '알림 켜기';

  @override
  String get notificationsExplanation =>
      '백그라운드에서 다운로드 진행 상황을 보여 주려면 알림 권한이 필요합니다. 앱을 내려 두어도 책 다운로드 상황을 확인할 수 있습니다.';

  @override
  String get maybeLater => '나중에';

  @override
  String get enable => '켜기';

  @override
  String get statusUnread => '안 읽음';

  @override
  String get statusInProgress => '읽는 중';

  @override
  String get statusCompleted => '다 읽음';

  @override
  String get collectionNameHint => '예: 즐겨찾기, SF';

  @override
  String get manageCollectionsHint => '책을 길게 누르면 컬렉션을 관리할 수 있습니다';

  @override
  String get results => '결과';

  @override
  String get loading => '불러오는 중...';

  @override
  String get unknown => '알 수 없음';

  @override
  String get about => '정보';

  @override
  String get aboutDescription =>
      '섀도 라이브러리(Anna\'s Archive)에서 책을 내려받아 읽는 오픈 소스 앱입니다.';

  @override
  String get aboutForkNote => 'warreth가 개인 용도와 커뮤니티 업데이트를 위해 관리하는 포크 버전입니다.';

  @override
  String get aboutOriginalNote =>
      '원작 앱: dstark5 (https://github.com/dstark5/Openlib).';

  @override
  String get version => '버전';

  @override
  String get github => 'GitHub';

  @override
  String get thisForkByWarreth => '이 포크 (warreth)';

  @override
  String get reportAnIssue => '문제 신고';

  @override
  String get originalProject => '원본 프로젝트 (dstark5)';

  @override
  String get licence => '라이선스';

  @override
  String get gplLicense => 'GPL v3.0 라이선스';

  @override
  String couldNotLaunch(String url) {
    return '$url을(를) 열 수 없습니다';
  }

  @override
  String get settingsTitle => '설정';

  @override
  String get searchProvidersSection => '검색 소스';

  @override
  String get libraryInstancesSection => '라이브러리 및 인스턴스';

  @override
  String get appearanceSection => '화면';

  @override
  String get generalSection => '일반';

  @override
  String get readerSection => '리더';

  @override
  String get advancedSection => '고급';

  @override
  String get backupSection => '백업';

  @override
  String get updatesSection => '업데이트';

  @override
  String get aboutSection => '정보';

  @override
  String get archiveInstance => 'Archive 인스턴스';

  @override
  String get mirrorsAndProviders => '미러 및 소스';

  @override
  String get fontSizeTitle => '글자 크기';

  @override
  String scaleValue(String value) {
    return '배율: ${value}x';
  }

  @override
  String get preview => '미리보기';

  @override
  String get storageLocation => '저장 위치';

  @override
  String get openPdfExternally => 'PDF를 외부 앱으로 열기';

  @override
  String get useDefaultPdfViewer => '기본 PDF 뷰어 사용';

  @override
  String get openEpubExternally => 'EPUB을 외부 앱으로 열기';

  @override
  String get useDefaultEpubReader => '기본 EPUB 리더 사용';

  @override
  String get manualDownloadButton => '수동 다운로드 버튼';

  @override
  String get backgroundVerification => '백그라운드에서 확인 처리';

  @override
  String get backgroundVerificationHint =>
      'DDoS 확인을 보이지 않게 처리합니다. 일부 기기에서는 실패하니, 그럴 때는 끄고 창에서 직접 확인하세요';

  @override
  String get backgroundVerificationFix =>
      '확인이 계속 실패하면 설정에서 \"백그라운드에서 확인 처리\"를 꺼 보세요. 일부 기기는 보이지 않는 상태로 확인을 처리하지 못합니다.';

  @override
  String get showManualDownloadHint => '다운로드를 직접 시작하는 버튼 표시';

  @override
  String get donationKeyTitle => 'Anna\'s Archive 후원 키';

  @override
  String get enterKeyForFasterDownloads => '더 빠른 다운로드를 위해 키 입력';

  @override
  String get aboutOpenlib => 'LightLib 정보';

  @override
  String get redoOnboarding => '초기 설정 다시 하기';

  @override
  String get resetAppSetup => '앱 설정을 초기화하고 처음부터 시작';

  @override
  String get exportLogs => '로그 내보내기';

  @override
  String get shareDiagnosticLogs => '진단 로그 공유 (최근 5분)';

  @override
  String failedExportLogs(String error) {
    return '로그를 내보내지 못했습니다: $error';
  }

  @override
  String get donationKeyDialog => '후원 키';

  @override
  String get enterYourKey => '키를 입력하세요';

  @override
  String get instanceChanged => '인스턴스를 변경했습니다';

  @override
  String rankingFailed(String error) {
    return '순위 매기기 실패: $error';
  }

  @override
  String get autoRankInstances => '인스턴스 자동 순위';

  @override
  String get sortBySpeedOnStartup => '시작할 때 속도순으로 자동 정렬';

  @override
  String get rankInstancesNow => '지금 순위 매기기';

  @override
  String onLatestVersion(String version) {
    return '최신 버전입니다 ($version)';
  }

  @override
  String failedCheckUpdates(String error) {
    return '업데이트를 확인하지 못했습니다: $error';
  }

  @override
  String get includeBetaUpdates => '베타 업데이트 포함';

  @override
  String get getPreReleaseVersions => '정식 출시 전 버전 받기';

  @override
  String get checkForUpdates => '업데이트 확인';

  @override
  String get backupSaved => '백업을 저장했습니다';

  @override
  String failedExportBackup(String error) {
    return '백업을 내보내지 못했습니다: $error';
  }

  @override
  String get backupRestored => '백업을 복원했습니다';

  @override
  String failedImportBackup(String error) {
    return '백업을 가져오지 못했습니다: $error';
  }

  @override
  String get atLeastOneSource => '검색 소스가 하나 이상 필요합니다';

  @override
  String rankedFastest(String name, String time) {
    return '순위 완료! 가장 빠름: $name (${time}ms)';
  }

  @override
  String get rankingComplete => '순위 매기기 완료';

  @override
  String get providerSourceOriginal => '마지막에 검색 - DDoS-Guard로 보호됨';

  @override
  String get providerLibgenCatalog => '빠른 직접 다운로드 - 가장 먼저 검색';

  @override
  String get providerZlibMirrors => '미러가 바뀔 수 있고 로그인이 필요할 수 있음';

  @override
  String get themeTitle => '테마';

  @override
  String get saveBackupTitle => '백업 저장';

  @override
  String get pickBackupFile => '백업 파일 선택';

  @override
  String get notABackup => 'LightLib 백업 파일이 아닙니다';

  @override
  String get donationKeyHelper => 'Anna\'s Archive에서 더 빠르게 내려받는 데 쓰입니다';

  @override
  String get mirrorsTestedRanked => '미러를 테스트하고 속도순으로 정렬했습니다';

  @override
  String testingFailed(String error) {
    return '테스트 실패: $error';
  }

  @override
  String get addCustomMirror => '사용자 미러 추가';

  @override
  String get nameLabel => '이름';

  @override
  String get nameHint => '예: 내 LibGen 미러';

  @override
  String get serviceLabel => '서비스';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://example.com';

  @override
  String get pleaseFillAllFields => '모든 항목을 입력하세요';

  @override
  String get enterValidUrl => 'http:// 또는 https://로 시작하는 올바른 URL을 입력하세요';

  @override
  String get mirrorAdded => '미러를 추가했습니다';

  @override
  String get deleteMirror => '미러 삭제';

  @override
  String deleteMirrorConfirm(String name) {
    return '\"$name\"을(를) 삭제할까요?';
  }

  @override
  String get mirrorDeleted => '미러를 삭제했습니다';

  @override
  String get cannotDeleteDefaultMirrors => '기본 미러는 삭제할 수 없습니다';

  @override
  String get manageMirrors => '미러 관리';

  @override
  String get noMirrorsAvailable => '사용 가능한 미러가 없습니다';

  @override
  String errorLabel(String error) {
    return '오류: $error';
  }

  @override
  String get addMirror => '미러 추가';

  @override
  String get testRankMirrors => '미러 속도 테스트 및 정렬';

  @override
  String get unreachable => '연결 불가';

  @override
  String get open => '열기';

  @override
  String get unableToOpenFile => '파일을 열 수 없습니다!';

  @override
  String get openInSite => '사이트에서 열기';

  @override
  String get bookDeleted => '책을 삭제했습니다!';

  @override
  String get deleteBook => '책 삭제';

  @override
  String get deletePermanentWarning => '영구적으로 삭제되며 되돌릴 수 없습니다';

  @override
  String get tryAgain => '다시 시도';

  @override
  String get showBlockedContent => '차단된 페이지 내용 보기';

  @override
  String get verifyInBrowser => '브라우저에서 확인';

  @override
  String get manualVerificationRequired => '직접 확인이 필요합니다';

  @override
  String get systemBrowser => '시스템 브라우저';

  @override
  String get embeddedBrowser => '내장 브라우저';

  @override
  String get unableToOpenVerification => '확인 페이지를 열 수 없습니다 - URL이 없습니다';

  @override
  String get blockedPageContent => '차단된 페이지 내용';

  @override
  String get copiedToClipboard => '클립보드에 복사했습니다';

  @override
  String get gotIt => '알겠어요!';

  @override
  String get copy => '복사';

  @override
  String get tryUsingVpn => 'VPN을 사용해 보세요';

  @override
  String get trending => '인기';

  @override
  String get genres => '장르';

  @override
  String get copiedBookPath => '책 경로를 클립보드에 복사했습니다';

  @override
  String get pauseDownload => '다운로드 일시정지';

  @override
  String get resumeDownload => '다운로드 재개';

  @override
  String get cancelDownload => '다운로드 취소';

  @override
  String get copiedBookLink => '책 링크를 클립보드에 복사했습니다';

  @override
  String get noMirrors => '사용 가능한 미러가 없습니다!';

  @override
  String get downloadLinksFailed => '다운로드 링크를 받지 못했습니다. 다시 시도하거나 다른 소스를 고르세요.';

  @override
  String get addToMyLibrary => '내 서재에 추가';

  @override
  String get downloadStartedBackground => '백그라운드에서 다운로드를 시작했습니다';

  @override
  String get bookDownloaded => '책을 내려받았습니다!';

  @override
  String get selectStorageToContinue => '계속하려면 저장 폴더를 선택하세요';

  @override
  String get getStarted => '시작하기';

  @override
  String get next => '다음';

  @override
  String get welcomeTitle => 'LightLib에 오신 것을 환영합니다';

  @override
  String get welcomeSubtitle =>
      '일본 라이트노벨을 원문 그대로, 번역과 함께 읽어요. 몇 가지만 정하고 시작할게요.';

  @override
  String get whereToStoreBooks => '책을 어디에 저장할까요?';

  @override
  String get noPathSelected => '선택한 경로가 없습니다';

  @override
  String get selectFolder => '폴더 선택';

  @override
  String get storageScanNote => '이 폴더에서 PDF/EPUB 파일만 찾습니다. 하위 폴더는 검색하지 않습니다.';

  @override
  String get automaticUpdates => '자동 업데이트';

  @override
  String get enableAutoUpdates => '자동 업데이트 켜기';

  @override
  String get autoUpdatesFdroidNote =>
      'F-Droid로 설치했다면 권장하지 않습니다 (F-Droid가 업데이트를 관리합니다).';

  @override
  String get enableBetaUpdatesOnboarding => '베타 업데이트 켜기';

  @override
  String get betaUpdatesNote => '정식 출시 전 버전(베타)이 나오면 받습니다.';

  @override
  String get supportAnnasArchive => 'Anna\'s Archive 후원';

  @override
  String get donationPitch =>
      'Anna\'s Archive에 후원하면 더 빠르게 내려받을 수 있고, 모두를 위한 서비스 운영에 도움이 됩니다. 아래에 비밀 키를 입력할 수 있습니다.';

  @override
  String get annasSecretKey => 'Anna\'s Archive 비밀 키';

  @override
  String get supportThisApp => '이 앱 후원하기';

  @override
  String get sponsorPitch =>
      '앱이 마음에 드셨다면 개발을 후원해 주세요. 앱을 더 낫게 만드는 데 시간을 쓸 수 있게 됩니다!';

  @override
  String get sponsorOnGithub => 'GitHub에서 후원';

  @override
  String get stayUpdated => '소식 받기';

  @override
  String get notifyOnComplete => '다운로드가 끝나면 알림을 받습니다.';

  @override
  String get chooseTheme => '테마 선택';

  @override
  String get lightThemeShort => '라이트';

  @override
  String get darkThemeShort => '다크';

  @override
  String get verifyingAccess => '접근 확인 중';

  @override
  String get done => '완료';

  @override
  String get nothingToRead => '이 페이지에는 읽을 내용이 없습니다';

  @override
  String get noVoiceAvailable => '소리 내어 읽기에 쓸 음성이 없습니다';

  @override
  String get pauseReadingAloud => '읽어 주기 일시정지';

  @override
  String get resumeReadingAloud => '소리 내어 읽기';

  @override
  String get stopReadingAloud => '읽어 주기 중지';

  @override
  String get speechSpeed => '읽기 속도';

  @override
  String get decreaseFontSize => '글자 작게';

  @override
  String get increaseFontSize => '글자 크게';

  @override
  String get close => '닫기';

  @override
  String get sortLibrary => '서재 정렬';

  @override
  String get reloadHealthData => '상태 정보 새로고침';

  @override
  String addServiceMirror(String title) {
    return '$title 미러 추가';
  }

  @override
  String get deleteMirrorTooltip => '미러 삭제';

  @override
  String get ttsEngineMissing =>
      '음성 엔진이 없습니다. 시스템 설정에서 설치해 주세요 (예: Speech Services).';

  @override
  String get previousPage => '이전 페이지';

  @override
  String get nextPage => '다음 페이지';

  @override
  String searchingOn(String source) {
    return '$source 검색 결과';
  }

  @override
  String get sourceLibgen => 'LibGen';

  @override
  String get sourceZlib => 'Z-Library';

  @override
  String get sourceAnnas => 'Anna\'s Archive';

  @override
  String downloadFrom(String source) {
    return '$source에서 내려받는 중';
  }

  @override
  String get tryingNextSource => '결과가 없어 다음 소스를 찾는 중…';

  @override
  String get slowMirrorsSkipped => '더 빠른 미러 사용 중';

  @override
  String whatsNewTitle(String version) {
    return '$version의 새로운 점';
  }

  @override
  String get whatsNewIntro => 'LightLib가 업데이트되었습니다. 바뀐 점을 알려 드릴게요.';

  @override
  String get whatsNewTabFeatures => '새 기능';

  @override
  String get whatsNewTabSources => '소스 및 미러';

  @override
  String get whatsNewProvidersHint =>
      '이번 버전에서 검색 소스와 미러가 추가되었습니다. 목록을 업데이트하면 죽은 미러는 빠지고 새 미러가 들어가며, 세 가지 검색 소스가 모두 켜집니다.';

  @override
  String get whatsNewUpdateInstances => '미러 목록 업데이트';

  @override
  String get whatsNewInstancesUpdated => '미러 목록을 업데이트했습니다';

  @override
  String get whatsNewContinue => '계속';

  @override
  String get whatsNewFeatureSpeed =>
      '다운로드가 더 빨리 시작됩니다: 미러 탐색 없이 빠른 호스트부터, 느린 IPFS 게이트웨이는 마지막에.';

  @override
  String get whatsNewFeatureSourceLabels =>
      '모든 검색 결과와 다운로드에 어느 카탈로그에서 왔는지 표시됩니다.';

  @override
  String get whatsNewFeatureCovers => 'LibGen 표지가 없으면 책 상세 페이지에서 가져옵니다.';

  @override
  String get zlibRecommendationsTitle => '이런 책은 어떠세요';

  @override
  String get zlibRecommendationsLoadMore => '더 보기';

  @override
  String get zlibRecommendationsLoadFailed => '책을 더 불러오지 못했습니다';

  @override
  String get searchingSources => '검색 중…';

  @override
  String searchingSource(String source) {
    return '$source 검색 중…';
  }

  @override
  String tryingNextSourceNamed(String previous, String source) {
    return '$previous에 결과가 없어 $source 검색 중…';
  }

  @override
  String get translationTranslate => '번역';

  @override
  String get translationShowOriginal => '원문 보기';

  @override
  String get translationNoModel => '아직 번역 모델이 설치되지 않았습니다.';

  @override
  String get translationNoGeminiKey => '번역하려면 Gemini API 키를 넣어 주세요.';

  @override
  String get translationOpenSettings => '설정';

  @override
  String get translationLoadingModel => '번역 모델 준비 중… (처음 한 번은 몇 분 걸릴 수 있어요)';

  @override
  String translationTranslating(int count, String device) {
    return '번역 중 · 남은 문단 $count · $device';
  }

  @override
  String translationReady(String device) {
    return '기기에서 번역됨 · $device';
  }

  @override
  String get translationPaused => '번역 일시정지';

  @override
  String get translationFailed => '번역 모델을 실행하지 못했습니다.';

  @override
  String get translationSettingsTitle => '기기 내 번역';

  @override
  String get translationSettingsSubtitle => '기기 안의 AI 모델로 리더에서 책을 번역';

  @override
  String get translationTargetLanguage => '번역할 언어';

  @override
  String get translationModels => '모델';

  @override
  String get translationModelsHint =>
      'LiteRT는 GPU에서 실행되고 안 되면 CPU로 전환합니다. GGUF 파일은 LiteRT가 동작하지 않는 기기용입니다.';

  @override
  String get translationRecommended => '권장';

  @override
  String get translationDownload => '다운로드';

  @override
  String translationDownloadConfirm(String size) {
    return '$size를 내려받습니다. 가능하면 Wi-Fi를 쓰세요. 파일은 이 기기에만 저장됩니다.';
  }

  @override
  String get translationVerifying => '파일 확인 중…';

  @override
  String translationDownloadFailed(String error) {
    return '다운로드 실패: $error';
  }

  @override
  String get translationInUse => '사용 중';

  @override
  String get translationUse => '사용';

  @override
  String get translationDeleteConfirm => '이 모델 파일을 기기에서 삭제할까요?';

  @override
  String get translationImportModel => '모델 파일 가져오기 (.litertlm / .gguf)';

  @override
  String get translationNotAModel => '.litertlm 또는 .gguf 파일을 선택하세요.';

  @override
  String get translationImported => '모델을 가져와서 선택했습니다.';

  @override
  String get translationImportFailed => '모델 파일을 가져오지 못했습니다.';

  @override
  String get translationBatteryNote =>
      '읽는 중에는 화면에 보이는 문단부터 먼저 번역하고, 결과는 저장되어 다시 읽을 때는 바로 표시됩니다. 앱이 백그라운드에 있으면 번역을 멈춥니다.';

  @override
  String get translationClearCache => '저장된 번역 삭제';

  @override
  String get translationCacheCleared => '저장된 번역을 삭제했습니다.';

  @override
  String get importBooks => 'EPUB / PDF 가져오기';

  @override
  String get importBooksFailed => '파일 선택기를 열 수 없습니다.';

  @override
  String importBooksResult(int imported, int existing, int failed) {
    return '추가 $imported권 · 이미 있음 $existing권 · 실패 $failed권';
  }

  @override
  String get translationAutoLibrary => '서재의 책을 백그라운드에서 번역';

  @override
  String get translationAutoLibraryHint =>
      '켜야만 동작합니다. 문단마다 쉬어 가며 천천히 번역하고, 책을 읽는 중이거나 기기가 뜨겁거나 배터리가 부족하면 기다립니다. 앱을 나가도 알림과 함께 계속됩니다. 번역은 각 책 옆에 저장됩니다.';

  @override
  String get translationBookDone => '완료';

  @override
  String get readerViewOptions => '보기';

  @override
  String get readerLayoutScroll => '스크롤';

  @override
  String get readerLayoutPagesLtr => '페이지 넘기기 (왼쪽→오른쪽)';

  @override
  String get readerLayoutPagesRtl => '페이지 넘기기 (오른쪽→왼쪽, 만화식)';

  @override
  String get readerFonts => '글꼴';

  @override
  String get fontsSettingsSubtitle => '한국어·일본어·라틴 문자 글꼴';

  @override
  String get fontsHint =>
      '문자마다 다른 글꼴을 씁니다. Google Fonts는 처음 쓸 때 한 번 내려받고, 그 뒤로는 오프라인에서도 쓸 수 있습니다. .ttf/.otf 파일을 직접 가져올 수도 있습니다.';

  @override
  String get fontKorean => '한국어 글꼴';

  @override
  String get fontJapanese => '일본어 글꼴';

  @override
  String get fontLatin => '라틴 문자 글꼴';

  @override
  String get fontSystem => '시스템 기본';

  @override
  String get fontFile => '파일';

  @override
  String get fontImport => '글꼴 파일 가져오기 (.ttf / .otf)';

  @override
  String fontImported(String family) {
    return '글꼴을 가져왔습니다: $family';
  }

  @override
  String get fontImportFailed => '글꼴을 가져오지 못했습니다.';

  @override
  String get readerThemesSettings => '테마 및 설정';

  @override
  String get readerThemeOriginal => '기본';

  @override
  String get readerThemePaper => '종이';

  @override
  String get readerThemeCalm => '차분함';

  @override
  String get readerThemeQuiet => '고요함';

  @override
  String get readerThemeBold => '굵게';

  @override
  String get readerThemeNight => '야간';

  @override
  String get readerLayout => '보기 방식';

  @override
  String get readerLayoutPagesShort => '페이지';

  @override
  String get readerLayoutMangaShort => '만화식';

  @override
  String get readerFont => '글꼴';

  @override
  String get readerAllFonts => '언어별 글꼴 설정';

  @override
  String get readerCustomize => '사용자화';

  @override
  String get readerFontSize => '글자 크기';

  @override
  String get readerLineSpacing => '줄 간격';

  @override
  String get readerLetterSpacing => '자간';

  @override
  String get readerMargins => '여백';

  @override
  String get readerJustify => '양쪽 정렬';

  @override
  String get readerBoldText => '굵은 텍스트';

  @override
  String get readerReset => '초기화';

  @override
  String get readerContents => '목차';

  @override
  String get libraryContinueReading => '이어 읽기';

  @override
  String get libraryAllBooks => '모든 책';

  @override
  String libraryBookCount(int count) {
    return '$count권';
  }

  @override
  String get libraryNoMatches => '조건에 맞는 책이 없습니다';

  @override
  String get libraryEmpty => '서재가 비어 있습니다';

  @override
  String get libraryEmptyHint => '가지고 있는 EPUB·PDF 파일을 가져와 읽기 시작하세요.';

  @override
  String get bookGenre => '장르';

  @override
  String get bookCollections => '컬렉션';

  @override
  String get genreAll => '전체';

  @override
  String get genreNone => '미지정';

  @override
  String get genreLightNovel => '라이트노벨';

  @override
  String get genreComic => '코믹스';

  @override
  String get genreNovel => '소설';

  @override
  String get genreEnglishNovel => '영문 소설';

  @override
  String get genreEssay => '에세이';

  @override
  String get genreScience => '과학';

  @override
  String get genreHumanities => '인문';

  @override
  String get genreBusiness => '경제·경영';

  @override
  String get genrePaper => '논문';

  @override
  String get genreTextbook => '학습·교재';

  @override
  String get genreOther => '기타';

  @override
  String get translationLightNovelStyle => '라이트노벨 문체';

  @override
  String get translationLightNovelStyleHint =>
      '반말·존댓말, 캐릭터 고유 말투, 호칭, 의성어를 살리고 지문은 \'-다\'체로 씁니다. 비문학 책은 끄세요. 문체별 번역은 따로 저장됩니다.';

  @override
  String get libraryBookOptions => '책 설정';

  @override
  String get libraryRecentlyAdded => '최근 추가';

  @override
  String get libraryReadingNow => '읽는 중';

  @override
  String libraryFinishedCount(int count) {
    return '$count권 완독';
  }

  @override
  String get recentSearches => '최근 검색';

  @override
  String get clearAll => '전체 삭제';

  @override
  String get removeFromHistory => '기록에서 삭제';

  @override
  String get searchHistoryFill => '검색어 수정';

  @override
  String get showMore => '더 보기';

  @override
  String get showLess => '접기';

  @override
  String get searchHistorySection => '검색 기록';

  @override
  String get saveSearchHistory => '검색 기록 저장';

  @override
  String get saveSearchHistoryHint => '검색 탭에 최근 검색어를 표시합니다';

  @override
  String get clearSearchHistory => '검색 기록 지우기';

  @override
  String savedSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '저장된 검색어 $count개',
      zero: '저장된 검색어 없음',
    );
    return '$_temp0';
  }

  @override
  String get searchHistoryCleared => '검색 기록을 지웠습니다';

  @override
  String get themeSystemShort => '시스템';

  @override
  String get themeLightShort => '라이트';

  @override
  String get themeDarkShort => '다크';

  @override
  String get recapTitle => '독서 기록';

  @override
  String get recapCheckpoints => '완독 체크포인트';

  @override
  String get recapBooksUnit => '권';

  @override
  String get recapDaysUnit => '일';

  @override
  String get recapAllCheckpoints => '모든 체크포인트 달성!';

  @override
  String recapToNextCheckpoint(int remaining, int next) {
    return '$next권까지 $remaining권 남음';
  }

  @override
  String get recapStreak => '연속 독서';

  @override
  String get recapStreakStart => '오늘 읽고 시작해요';

  @override
  String recapLongestStreak(int days) {
    return '최장 $days일';
  }

  @override
  String get recapLastFourWeeks => '최근 4주';

  @override
  String recapReadingDays(int days) {
    return '독서일 $days일';
  }

  @override
  String recapMonthTitle(String monthName) {
    return '$monthName 리캡';
  }

  @override
  String get recapFinishedThisMonth => '이번 달 완독';

  @override
  String get recapGenreMix => '장르 구성';

  @override
  String get translationPromptFormat => '프롬프트 형식';

  @override
  String get translationPromptFormatHint =>
      '이 모델에 요청을 보내는 방식입니다. 번역 전용 모델은 학습 때와 같은 형식에서 품질이 가장 좋습니다. 자동은 모델에 맞춰 고릅니다.';

  @override
  String promptFormatAuto(String format) {
    return '자동 ($format)';
  }

  @override
  String get promptFormatGeneral => '일반 (Gemma 등)';

  @override
  String get promptFormatHyMt => 'Hy-MT 번역 모델';

  @override
  String get promptFormatJaKo => '일→한 대사 번역 모델';

  @override
  String get promptFormatKoreanOnly => '이 형식은 한국어로만 번역합니다. 다른 언어로는 일반 형식을 씁니다.';

  @override
  String translationSomeFailed(int count) {
    return '번역하지 못한 문단 $count개';
  }

  @override
  String get translationReadyPlain => '기기에서 번역됨';

  @override
  String translationNeedsRam(int gb) {
    return 'RAM ${gb}GB 이상';
  }

  @override
  String get translationFaster => '더 빠름';

  @override
  String get translationChargingOnly => '충전 중에만';

  @override
  String get translationChargingOnlyHint => '충전기가 연결될 때까지 기다려 배터리를 쓰지 않습니다.';

  @override
  String get translationDevice => '연산 장치';

  @override
  String get translationDeviceAuto => 'GPU 우선 (더 빠름)';

  @override
  String get translationDeviceCpu => 'CPU (GPU는 화면용으로 비움)';

  @override
  String get translationDeviceHint =>
      '번역 중 화면이 끊기면 CPU를 써 보세요. 느리지만 GPU를 화면 그리기에 남겨 둡니다.';

  @override
  String get translationNoticeChannel => '백그라운드 번역';

  @override
  String get translationNoticeTitle => '서재의 책 번역 중';

  @override
  String translationNoticeProgress(String title, int percent) {
    return '$title · $percent%';
  }

  @override
  String translationNoticeCount(int done, int total, int book, int books) {
    return '$done/$total 문단 · $books권 중 $book번째';
  }

  @override
  String get translationNoticeStop => '중지';

  @override
  String get translationNoticeDone => '서재 번역 완료';

  @override
  String translationNoticeDoneCount(int count) {
    return '번역된 책 $count권';
  }

  @override
  String get translationWaitReading => '책을 읽는 동안 대기 중';

  @override
  String get translationWaitAppClosed => '앱을 열면 이어서 번역';

  @override
  String get translationWaitWarm => '기기가 뜨거워 쉬는 중';

  @override
  String get translationWaitBattery => '배터리 부족, 충전 시 재개';

  @override
  String get translationWaitPowerSave => '절전 모드라 일시정지';

  @override
  String get translationWaitCharger => '충전기 연결 대기 중';

  @override
  String get readerWriting => '글 방향';

  @override
  String get readerWritingAuto => '책 설정';

  @override
  String get readerWritingHorizontal => '가로쓰기';

  @override
  String get readerWritingVertical => '세로쓰기';

  @override
  String get readerLoadFailed => '이 책을 표시하지 못했습니다.';

  @override
  String get readerOpenSimple => '기본 리더로 열기';

  @override
  String get ok => '확인';

  @override
  String get downloadPreparing => '준비 중…';

  @override
  String get downloadStartedTitle => '다운로드를 시작했어요';

  @override
  String get downloadStartedBody => '완료되면 내 서재에 추가돼요. 진행 상황은 알림에서 볼 수 있어요.';

  @override
  String get downloadFastBadge => '빠른 다운로드';

  @override
  String get downloadNotStartedTitle => '다운로드를 시작하지 못했어요';

  @override
  String get updateAvailableTitle => '새 버전이 나왔어요';

  @override
  String get updateReadyTitle => '업데이트 준비 완료';

  @override
  String get updateChangesTitle => '변경 사항';

  @override
  String get updateNoNotes => '이 빌드의 변경 사항이 없어요.';

  @override
  String get updateDownloading => '다운로드 중…';

  @override
  String get updateDownloadFailed => '업데이트를 다운로드하지 못했어요.';

  @override
  String get updateDownloadInstall => '다운로드 및 설치';

  @override
  String updateDownloadInstallSize(String size) {
    return '다운로드 및 설치 · $size';
  }

  @override
  String get updateInstallNow => '지금 설치';

  @override
  String get updateLater => '나중에';

  @override
  String get updateViewOnGithub => 'GitHub';

  @override
  String get updateAction => '업데이트';

  @override
  String get autoDownloadUpdates => '업데이트 자동 다운로드';

  @override
  String get autoDownloadUpdatesHint => 'Wi-Fi에서 새 빌드를 미리 받아 바로 설치할 수 있게 해요';

  @override
  String get releaseHistoryTitle => '업데이트 기록';

  @override
  String get releaseHistoryHint => 'GitHub에 릴리스된 모든 빌드';

  @override
  String get releaseHistoryFailed => '업데이트 기록을 불러오지 못했어요.';

  @override
  String get releaseLatest => '최신';

  @override
  String get releaseInstalled => '사용 중';

  @override
  String get widgetEmptyLibrary => '서재에 책을 추가하면 여기에 표시돼요';

  @override
  String get widgetNextUp => '다음 책';

  @override
  String get glossaryTitle => '용어집';

  @override
  String get glossaryHint => '번역은 항상 이 표기를 씁니다. 눌러서 고칠 수 있어요.';

  @override
  String get glossaryMaking => '책을 읽고 용어집을 만드는 중…';

  @override
  String get glossaryEmpty => '아직 용어집이 없어요. 이 책을 번역하면 만들어져요.';

  @override
  String get glossaryRemake => '다시 만들기';

  @override
  String get glossaryKindPerson => '인물';

  @override
  String get glossaryKindPlace => '장소';

  @override
  String get glossaryKindTerm => '용어';

  @override
  String get glossaryGenderMale => '남';

  @override
  String get glossaryGenderFemale => '여';

  @override
  String get glossaryGenderUnknown => '모름';

  @override
  String get glossaryKorean => '번역 표기';

  @override
  String get japanLightNovels => '라이트노벨';

  @override
  String get japanNewLiterature => '웹소설 출간작';

  @override
  String get japanManga => '만화';

  @override
  String get storageNotWritable =>
      '그 폴더에는 책을 저장할 수 없어요. 앱 폴더나 Download·Documents 안의 폴더를 골라 주세요.';

  @override
  String get priorityTranslate => '이 책 끝까지 번역';

  @override
  String get priorityTranslateHint =>
      '다른 책보다 먼저, 끝날 때까지 쉬지 않고 번역합니다. 화면을 꺼도 계속되고, 기기가 많이 뜨거워질 때만 잠시 멈춥니다.';

  @override
  String get priorityTranslating => '이 책 우선 번역 중';

  @override
  String get priorityTranslateDone => '번역 완료';

  @override
  String get priorityTranslatePreparing => '준비 중…';

  @override
  String get priorityTranslateNoModel => '번역 모델을 먼저 설치하세요 (설정 > 기기 내 번역)';

  @override
  String priorityTranslateProgress(int done, int total, int percent) {
    return '$done/$total 문단 · $percent%';
  }

  @override
  String translationNoticeBookDone(String title) {
    return '‘$title’ 번역 완료';
  }

  @override
  String get coverHide => '표지 가리기';

  @override
  String get coverShow => '표지 보이기';

  @override
  String get coverHideHint => '서재, 책 화면, 홈 화면 위젯에 표지 대신 제목을 보여줍니다';

  @override
  String get translationEngine => '번역 엔진';

  @override
  String get translationEngineDevice => '기기';

  @override
  String get translationEngineGemini => 'Gemini';

  @override
  String get translationEngineGeminiHint =>
      'Google Gemini가 인터넷으로 번역합니다. 한 권에 몇 분, 기기 모델보다 높은 품질.';

  @override
  String get geminiKey => 'API 키';

  @override
  String get geminiKeyHint =>
      'Google AI Studio(aistudio.google.com/apikey)에서 무료로 발급. 백업에는 들어가지 않고, 동기화에 로그인하면 내 다른 기기와 공유됩니다(설정 → 동기화에서 끌 수 있음).';

  @override
  String geminiKeySaved(String hint) {
    return '저장된 키 $hint';
  }

  @override
  String get geminiGetKey => '키 발급받기';

  @override
  String get geminiTest => '저장 후 연결 확인';

  @override
  String get geminiTestOk => '연결됨';

  @override
  String get geminiTestBadKey => '키가 올바르지 않습니다';

  @override
  String geminiTestFailed(String error) {
    return '연결 실패: $error';
  }

  @override
  String get geminiModel => '모델';

  @override
  String geminiModelInfo(int rpd, String input, String output) {
    return '무료: 하루 약 $rpd회 · 유료 100만 토큰당 \$$input / \$$output';
  }

  @override
  String get geminiUsageTitle => '오늘 사용량';

  @override
  String geminiUsageResets(String time) {
    return '$time에 초기화 (미국 태평양 자정)';
  }

  @override
  String geminiUsageRequests(int count, int limit) {
    return '요청 $count / $limit회';
  }

  @override
  String geminiUsageRequestsEstimate(int count, int limit) {
    return '요청 $count회 (무료 한도 약 $limit회)';
  }

  @override
  String geminiUsageOther(String model, int count, int limit) {
    return '$model: 오늘 요청 $count / $limit회';
  }

  @override
  String geminiUsageTokens(String input, String output) {
    return '토큰 입력 $input · 출력 $output';
  }

  @override
  String geminiUsageParagraphs(int count) {
    return '번역 문단 $count';
  }

  @override
  String geminiUsageBlocked(int safety, int prohibited) {
    return '필터 막힘 $safety · 정책 차단 $prohibited';
  }

  @override
  String geminiUsageOnDevice(int count) {
    return '기기 번역으로 대체 $count';
  }

  @override
  String get geminiTierFree => '무료 등급';

  @override
  String get geminiTierPaid => '유료 등급';

  @override
  String get geminiTierUnknown => '등급 확인 전 (한도에 닿으면 자동 확인)';

  @override
  String geminiCost(String cost) {
    return '유료 기준 예상 비용 $cost';
  }

  @override
  String get geminiExhausted => '오늘 한도를 다 썼습니다. 초기화될 때까지 기기 번역으로 이어갑니다.';

  @override
  String get geminiSafety => '안전 필터';

  @override
  String get geminiSafetyHint =>
      '15세·성인 등급 책은 \'차단 안 함\'을 권장합니다. 아동 안전처럼 구글이 항상 막는 내용은 설정과 관계없이 차단되며, 그런 문단은 원문으로 남습니다.';

  @override
  String get geminiHarmHarassment => '괴롭힘';

  @override
  String get geminiHarmHate => '혐오 발언';

  @override
  String get geminiHarmSexual => '성적인 내용';

  @override
  String get geminiHarmDangerous => '위험한 내용';

  @override
  String get geminiBlockOff => '차단 안 함';

  @override
  String get geminiBlockOnlyHigh => '높음만 차단';

  @override
  String get geminiBlockMedium => '중간 이상 차단';

  @override
  String get geminiBlockLow => '낮음 이상 차단';

  @override
  String get geminiDeviceFallback => '안 될 때 기기 번역으로 이어가기';

  @override
  String get geminiDeviceFallbackHint =>
      '한도 초과·필터·연결 문제일 때 그 문단만 기기 모델이 번역합니다.';

  @override
  String get geminiPolish => '번역투 문단 다듬기';

  @override
  String get geminiPolishHint =>
      '직역투가 짙은 문단만 Gemini에 한 번 더 보내 자연스럽게 고칩니다. 요청과 토큰이 조금 더 듭니다.';

  @override
  String get geminiConcurrency => '동시 요청';

  @override
  String get geminiPrivacyNote =>
      '책 본문이 Google로 전송됩니다. 무료 등급에서는 Google 제품 개선에 쓰일 수 있고, 유료 등급에서는 쓰이지 않습니다.';

  @override
  String get geminiThinking => '생각 비중';

  @override
  String get geminiThinkingSpeed => '속도 우선';

  @override
  String get geminiThinkingBalanced => '균형';

  @override
  String get geminiThinkingQuality => '퀄리티 우선';

  @override
  String get geminiThinkingHint =>
      '답하기 전에 더 오래 생각할수록 뉘앙스를 잘 살리지만, 요청마다 시간이 더 걸리고 비용도 늘어납니다 (생각 토큰은 출력 요금).';

  @override
  String get translationClearBook => '이 책 번역 지우기';

  @override
  String get translationClearBookConfirm =>
      '이 책에 저장된 번역을 모두 지웁니다. 다시 읽거나 ‘이 책 끝까지 번역’을 누르면 새로 번역합니다.';

  @override
  String get translationClearBookDone => '번역을 지웠습니다';

  @override
  String get translationExport => '번역본 EPUB 내보내기';

  @override
  String get translationExportNone => '아직 번역된 문단이 없습니다';

  @override
  String translationExportDone(int translated, int total) {
    return '번역된 문단 $translated/$total개가 들어간 EPUB을 만들었습니다';
  }

  @override
  String get translationExportFailed => '이 책은 내보낼 수 없습니다';

  @override
  String get studyTitle => '학습';

  @override
  String get studyTranslationLayout => '번역 보기';

  @override
  String get studyLayoutReplace => '원문 대신';

  @override
  String get studyLayoutBelow => '원문 아래';

  @override
  String get studyLayoutHidden => '탭하면 보기';

  @override
  String get studyLayoutHint =>
      '원문 아래·탭하면 보기에서는 책이 원문 그대로 남고, 문단마다 아래에 번역이 붙습니다.';

  @override
  String get studyFurigana => '후리가나';

  @override
  String get studyFuriganaOff => '끄기';

  @override
  String get studyFuriganaHard => '내 수준 이상';

  @override
  String get studyFuriganaAll => '모두';

  @override
  String get studyLevel => '내 수준';

  @override
  String get studyWordTap => '단어를 탭해 뜻 보기';

  @override
  String get studyWordTapHint => '화면 양쪽 끝은 그대로 페이지를 넘깁니다.';

  @override
  String get studyTools => '단어 도구';

  @override
  String studyToolsDownload(String size) {
    return '받기 ($size)';
  }

  @override
  String get studyToolsWhy =>
      '후리가나·단어 탭·난이도 보기에는 일본어 형태소 사전(kuromoji)이 필요해 한 번 받습니다.';

  @override
  String studyToolsDownloading(int percent) {
    return '받는 중… $percent%';
  }

  @override
  String get studyToolsFailed => '받지 못했습니다';

  @override
  String get studyToolsReady => '준비됨';

  @override
  String get studyDifficulty => '이 책 난이도';

  @override
  String get studyWordBook => '단어장';

  @override
  String get studySelectHint => '글자를 길게 눌러 선택하면 단어 뜻이나 문장 해설을 볼 수 있습니다.';

  @override
  String get studyMeaning => '뜻';

  @override
  String get studyExplain => '문장 해설';

  @override
  String get studyAddWord => '단어장에 추가';

  @override
  String get studyWordAdded => '단어장에 있음';

  @override
  String get studyLookingUp => '뜻을 찾는 중…';

  @override
  String get studyExplaining => '해설을 만드는 중…';

  @override
  String get studyNoEngine => '단어를 찾으려면 번역(휴대폰 모델이나 Gemini)을 설정하세요.';

  @override
  String get studyNoAnswer => '답을 받지 못했습니다.';

  @override
  String get studyOtherMeanings => '다른 뜻';

  @override
  String get studyKanji => '한자';

  @override
  String get studyNotOnList => 'JLPT 목록 외';

  @override
  String get studySentence => '문장';

  @override
  String get studyTranslation => '번역';

  @override
  String get studyWords => '단어';

  @override
  String get studyGrammar => '문법';

  @override
  String get studyNuance => '뉘앙스';

  @override
  String studyAnalyzing(int percent) {
    return '책을 읽는 중… $percent%';
  }

  @override
  String get studyAnalysisFailed => '책을 읽지 못했습니다';

  @override
  String get studyLevelShare => 'JLPT 단계별 단어';

  @override
  String studyHarderShare(int percent, String level) {
    return 'JLPT 단어의 $percent%가 $level보다 어렵습니다';
  }

  @override
  String get studyFrequentHard => '자주 나오는 내 수준 이상 단어';

  @override
  String studyTimes(int count) {
    return '$count회';
  }

  @override
  String studyAddAll(int count) {
    return '$count개 단어장에 추가';
  }

  @override
  String studyAddedCount(int count) {
    return '단어 $count개를 추가했습니다';
  }

  @override
  String get studyToday => '오늘';

  @override
  String studyStreak(int days) {
    return '$days일 연속';
  }

  @override
  String studyLookedUp(int count) {
    return '찾은 단어 $count';
  }

  @override
  String studyExplainedCount(int count) {
    return '해설 $count';
  }

  @override
  String studyReviewedCount(int count) {
    return '복습 $count';
  }

  @override
  String studyCharsRead(int count) {
    return '원문 $count자';
  }

  @override
  String studyDue(int count) {
    return '$count장';
  }

  @override
  String get studyStartReview => '복습';

  @override
  String get studyNothingDue => '지금 복습할 카드가 없습니다';

  @override
  String get studyEmpty => '읽으면서 추가한 단어가 여기에 나옵니다.';

  @override
  String get studyExportAnki => 'Anki로 내보내기';

  @override
  String get studyShowAnswer => '정답 보기';

  @override
  String get studyAgain => '다시';

  @override
  String get studyHard => '어려움';

  @override
  String get studyGood => '알맞음';

  @override
  String get studyEasy => '쉬움';

  @override
  String get studyReviewDone => '오늘 복습 끝';

  @override
  String get studyDueNow => '지금';

  @override
  String get studyNew => '새 카드';

  @override
  String studyMinutes(int count) {
    return '$count분';
  }

  @override
  String studyDays(int count) {
    return '$count일';
  }

  @override
  String studyTotalWords(int count) {
    return '단어 $count개';
  }

  @override
  String get syncTitle => '동기화';

  @override
  String get syncHint =>
      '책, 읽던 위치, 번역, 용어집을 이 앱과 LightLib 웹이 함께 씁니다(내 Supabase 프로젝트).';

  @override
  String get syncSignIn => 'Google로 로그인';

  @override
  String get syncSignOut => '로그아웃';

  @override
  String get syncLinkDevice => '전자잉크 리더 연결';

  @override
  String get syncLinkDeviceCode =>
      '10분 안에 LightLib E-ink에 이 코드를 입력하세요. 한 번만 쓸 수 있고, 그 기기는 이후 이 계정으로 계속 로그인됩니다.';

  @override
  String syncLinkDeviceFailed(String error) {
    return '코드를 만들지 못했습니다: $error';
  }

  @override
  String syncSignedInAs(String email) {
    return '$email(으)로 로그인됨';
  }

  @override
  String get syncNow => '지금 동기화';

  @override
  String get syncRunning => '동기화 중…';

  @override
  String get syncAuto => '자동 동기화';

  @override
  String get syncAutoHint => '앱을 열 때, 다시 돌아올 때, 읽기를 마칠 때.';

  @override
  String syncLast(String time, String summary) {
    return '마지막 동기화 $time: $summary';
  }

  @override
  String syncNoSpace(int count) {
    return '저장 공간이 차서 $count권은 올리지 못했습니다.';
  }

  @override
  String syncFailed(String error) {
    return '동기화 실패: $error';
  }

  @override
  String get syncUnavailable => '지금은 동기화를 쓸 수 없습니다.';

  @override
  String get webAddBooks => 'EPUB 추가';

  @override
  String get webLibraryEmpty =>
      '아직 책이 없습니다. EPUB 파일을 추가하거나, 로그인해 폰의 서재를 가져오세요.';

  @override
  String webAdded(int count) {
    return '$count권 추가됨';
  }

  @override
  String get webDeleteBook => '책 삭제';

  @override
  String webDeleteConfirm(String title) {
    return '“$title”을(를) 삭제할까요? 동기화 중이면 다른 기기에서도 지워집니다.';
  }

  @override
  String get webCancel => '취소';

  @override
  String get webDelete => '삭제';

  @override
  String syncDeletesHeld(int count) {
    return '이 기기에서 $count권이 한꺼번에 사라져, 다른 기기에서는 지우지 않았습니다.';
  }

  @override
  String get syncNotifyTitle => 'LightLib 동기화';

  @override
  String get syncStageChecking => '바뀐 내용 확인 중…';

  @override
  String syncStageUploading(int done, int total) {
    return '책 올리는 중 $done/$total';
  }

  @override
  String syncStageDownloading(int done, int total) {
    return '책 받는 중 $done/$total';
  }

  @override
  String syncStageTranslations(int done, int total) {
    return '번역 $done/$total';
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
    return '책 ↑$up ↓$down · 위치 ↑$positionsUp ↓$positionsDown · 번역 ↑$translationsUp ↓$translationsDown · 용어집 ↑$glossariesUp ↓$glossariesDown';
  }

  @override
  String syncUnfinished(int count) {
    return '$count건은 끝내지 못함';
  }

  @override
  String get syncNetworkLost => '네트워크 연결이 끊겨 동기화를 마치지 못했습니다. 다음 동기화 때 이어서 합니다.';

  @override
  String get syncUpToDate => '모두 최신 상태입니다.';

  @override
  String get syncDoneTitle => '동기화 완료';

  @override
  String get translationSavedOnly =>
      '지금까지 저장된 번역을 보여 줍니다. 나머지를 번역하려면 번역 엔진을 설정하세요.';

  @override
  String get webFilterAll => '전체';

  @override
  String get webFilterReading => '읽는 중';

  @override
  String get webFilterDownloaded => '이 브라우저에 있음';

  @override
  String get webFilterFinished => '다 읽음';

  @override
  String get webSearchHint => '제목, 저자 검색';

  @override
  String get webSort => '정렬';

  @override
  String get webSortRecent => '최근 읽은 순';

  @override
  String get webSortTitle => '제목순';

  @override
  String get webSortAuthor => '저자순';

  @override
  String get webSortAdded => '최근 추가순';

  @override
  String get webContinue => '이어 읽기';

  @override
  String get webRead => '책 읽기';

  @override
  String webBookCount(int count) {
    return '$count권';
  }

  @override
  String get webNoMatches => '찾는 책이 없습니다.';

  @override
  String get webDropHere => 'EPUB 파일을 놓으면 추가됩니다';

  @override
  String get webOnAccount => '계정에 보관됨';

  @override
  String get webNotStarted => '아직 읽지 않음';

  @override
  String webPercentRead(int percent) {
    return '$percent% 읽음';
  }

  @override
  String webTranslated(int count, String language) {
    return '번역 $count문단 저장됨 ($language)';
  }

  @override
  String get webNoDescription => '책 소개가 없습니다.';

  @override
  String get webRemoveCopy => '이 브라우저에서 파일 지우기';

  @override
  String get webRemoveCopyDone => '이 브라우저에서 지웠습니다. 계정에는 남아 있습니다.';

  @override
  String get webRemoveCopyNotYet => '아직 계정에 올라가지 않았습니다. 먼저 동기화하세요.';

  @override
  String get webDeleteEverywhere => '서재에서 삭제';

  @override
  String webDeleteEverywhereConfirm(String title) {
    return '“$title”을(를) 서재에서 삭제할까요? 모든 기기에서 지워집니다.';
  }

  @override
  String get webLoadingBook => '불러오는 중…';

  @override
  String get webDownloadingBook => '책 받는 중…';

  @override
  String get webOpeningBook => '여는 중…';

  @override
  String get webLoadFailed => '책을 불러오지 못했습니다.';

  @override
  String get webRetry => '다시 시도';

  @override
  String get webClose => '닫기';

  @override
  String get webSignInHint => '로그인하면 폰의 서재가 여기에 보입니다.';

  @override
  String webSyncedAt(String time) {
    return '$time 동기화됨';
  }

  @override
  String get webStorage => '이 브라우저 저장 공간';

  @override
  String webStorageUsed(String size, int count) {
    return '$size 사용 중 · 받은 책 $count권';
  }

  @override
  String get webStorageFree => '받은 책 파일 모두 지우기';

  @override
  String get webStorageFreeHint => '책은 계정에 남아 있고, 열 때 다시 받습니다.';

  @override
  String webStorageFreed(int count) {
    return '$count권을 이 브라우저에서 지웠습니다';
  }

  @override
  String get webSectionTranslation => '번역';

  @override
  String get webMore => '더 보기';

  @override
  String get syncGeminiKey => 'Gemini 키 동기화';

  @override
  String get syncGeminiKeyHint =>
      '내 다른 기기에서도 같은 키를 씁니다. 끄면 이 기기에만 두고 프로젝트에 올린 키는 지웁니다.';

  @override
  String get searchHint => '작품명·작가 (한국어도 OK)';

  @override
  String get searchEmptyField => '검색어를 입력하세요';

  @override
  String get searchFilters => '필터';

  @override
  String get filterLanguage => '언어';

  @override
  String get filterFormat => '파일 형식';

  @override
  String get filterSort => '정렬';

  @override
  String get filterType => '종류';

  @override
  String get filterYear => '출간 연도';

  @override
  String get filterAll => '전체';

  @override
  String get filterOther => '기타';

  @override
  String get filterReset => '초기화';

  @override
  String get filterDone => '완료';

  @override
  String get languageJapanese => '일본어';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => '영어';

  @override
  String get languageChinese => '중국어';

  @override
  String get sortRelevant => '관련도순';

  @override
  String get sortNewest => '최신순';

  @override
  String get sortOldest => '오래된 순';

  @override
  String get sortLargest => '큰 파일순';

  @override
  String get sortSmallest => '작은 파일순';

  @override
  String get typeAnyBook => '모든 책';

  @override
  String get typeUnknownBook => '분류 없음';

  @override
  String get typeFiction => '소설';

  @override
  String get typeNonfiction => '비소설';

  @override
  String get typeComic => '만화';

  @override
  String get typeMagazine => '잡지';

  @override
  String get typeStandards => '표준 문서';

  @override
  String get typeArticle => '논문';

  @override
  String get yearBefore1980 => '1980년 이전';

  @override
  String get searchStoreTitles => 'BOOK☆WALKER 작품';

  @override
  String get searchSuggestions => '추천 검색어';

  @override
  String get findOriginalTitle => '일본 원제 찾기';

  @override
  String get originalTitleSearching => '원제를 찾는 중…';

  @override
  String get originalTitleNone => '원제를 찾지 못했습니다';

  @override
  String get originalTitleNoEngine => '원제를 찾으려면 번역(휴대폰 모델이나 Gemini)을 설정하세요';

  @override
  String get automaticSource => '자동';

  @override
  String get viewSeries => '시리즈';

  @override
  String get viewFiles => '파일';

  @override
  String resultFileCount(int count) {
    return '파일 $count개';
  }

  @override
  String get otherResults => '그 밖의 결과';

  @override
  String get nextPageFailed => '다음 페이지를 불러오지 못했습니다';

  @override
  String get noResultsHint => '일본어 원제나 더 짧은 검색어, 또는 위에서 다른 출처를 골라 보세요.';

  @override
  String seriesVolumes(int count) {
    return '$count권';
  }

  @override
  String seriesOthers(int count) {
    return '기타 $count';
  }

  @override
  String volumeNumber(String number) {
    return '$number권';
  }

  @override
  String get zlibAccountTitle => 'Z-Library 계정';

  @override
  String get zlibAccountSubtitle => '로그인하면 내 계정의 한도로 받습니다';

  @override
  String zlibAccountSignedIn(String name) {
    return '로그인됨: $name';
  }

  @override
  String get zlibAccountWhy =>
      '계정 없이는 Z-Library가 네트워크당 하루 몇 권만 허용합니다. 로그인하면 내 계정으로 받아서 계정의 한도가 적용됩니다. 비밀번호는 저장하지 않고, Z-Library가 준 로그인 세션만 이 기기에 보관합니다.';

  @override
  String get zlibEmail => '이메일';

  @override
  String get zlibPassword => '비밀번호';

  @override
  String get zlibSignIn => '로그인';

  @override
  String get zlibSigningIn => '로그인 중…';

  @override
  String get zlibSignInBrowser => '브라우저로 로그인';

  @override
  String get zlibSignOut => '로그아웃';

  @override
  String get zlibSignInFailed => '로그인하지 못했습니다. 연결을 확인하거나 브라우저로 로그인해 보세요.';

  @override
  String zlibLimits(int today, int limit) {
    return '오늘 $today / $limit권 받음';
  }

  @override
  String get zlibLimitsUnknown => '오늘 받은 수를 읽지 못했습니다';

  @override
  String get zlibSessionExpired => '세션이 만료되었습니다. 로그아웃한 뒤 다시 로그인하세요.';

  @override
  String get zlibBrowserHint => '이 페이지에서 로그인하면 자동으로 닫힙니다.';

  @override
  String syncUnreadable(int count, String names) {
    return '$count권은 파일을 열 수 없어 동기화에서 빠졌습니다: $names. 이 앱이 만든 파일이 아니어서입니다(다른 앱이나 이전 설치본이 넣은 파일). 다시 받거나, 서재의 EPUB / PDF 가져오기로 넣으세요.';
  }

  @override
  String get syncHeldDelete => '계정에서도 지우기';

  @override
  String get syncHeldFetch => '이 기기로 다시 받기';

  @override
  String syncHeldDeleteConfirm(int count) {
    return '$count권을 계정과 다른 기기에서도 지웁니다. 되돌릴 수 없습니다.';
  }

  @override
  String get translationEngineClaude => 'Claude';

  @override
  String get translationEngineClaudeHint =>
      'Anthropic의 Claude가 내 API 키로 인터넷을 통해 번역합니다. 유료이며, 쓴 만큼 계정 크레딧에서 빠집니다.';

  @override
  String get claudeKeyHint =>
      'Claude Console(platform.claude.com)에서 만듭니다. 백업에는 들어가지 않고, 동기화에 로그인하면 내 다른 기기와 공유됩니다(설정 → 동기화에서 끌 수 있음).';

  @override
  String get claudeWorkspace => '워크스페이스 ID (선택)';

  @override
  String get claudeWorkspaceHint =>
      '키가 한 워크스페이스에 묶여 있지 않을 때만 적습니다 (wrkspc_…). 그 외에는 비워 둡니다.';

  @override
  String claudeModelInfo(String input, String output) {
    return '100만 토큰당 입력 \$$input / 출력 \$$output';
  }

  @override
  String get claudeThinkingHint =>
      '속도 우선은 생각 없이 바로 답합니다(Opus와 Sonnet 5.6은 항상 조금 생각합니다). 더 생각할수록 뉘앙스를 잘 살리지만 요청마다 시간이 더 걸리고 비용도 늘어납니다 (생각 토큰은 출력 요금).';

  @override
  String claudeUsageRequests(int count) {
    return '요청 $count회';
  }

  @override
  String claudeUsageRefused(int count) {
    return '거절된 문단 $count';
  }

  @override
  String claudeCostToday(String cost) {
    return '오늘 요금 약 $cost';
  }

  @override
  String claudeUsageOther(String model, int count, String cost) {
    return '$model: 오늘 요청 $count회, 약 $cost';
  }

  @override
  String get claudeExhausted =>
      '계정 크레딧을 다 썼습니다. Claude Console에서 충전한 뒤 키를 다시 확인하세요.';

  @override
  String claudeTestBadKey(String error) {
    return '키를 쓸 수 없습니다: $error';
  }

  @override
  String get claudePolishHint =>
      '직역투가 짙은 문단만 Claude에 한 번 더 보내 자연스럽게 고칩니다. 요청과 토큰이 조금 더 듭니다.';

  @override
  String get claudeDeviceFallbackHint =>
      '연결 문제, 크레딧 소진, Claude가 요청을 거절한 경우 그 문단만 기기 모델이 번역합니다.';

  @override
  String get claudePrivacyNote =>
      '책 본문이 Anthropic의 API로 전송됩니다. 쓴 만큼 키가 속한 계정에 요금이 부과됩니다.';

  @override
  String librarySelected(int count) {
    return '$count권 선택';
  }

  @override
  String get librarySelectionTags => '태그·장르';

  @override
  String get seriesGroup => '시리즈로 묶기';

  @override
  String get seriesUngroup => '시리즈에서 빼기';

  @override
  String get seriesName => '시리즈 이름';

  @override
  String get seriesNameHint =>
      '이미 있는 시리즈와 같은 이름을 쓰면 그 시리즈에 합쳐집니다. 같은 시리즈의 책은 용어집에서 정한 이름을 함께 씁니다.';

  @override
  String get seriesSection => '시리즈';

  @override
  String seriesGrouped(int count, String name) {
    return '$count권을 ‘$name’ 시리즈로 묶었습니다';
  }

  @override
  String seriesUngrouped(int count) {
    return '$count권을 시리즈에서 뺐습니다';
  }

  @override
  String get seriesGlossaryShare => '시리즈 용어집 공유';

  @override
  String get seriesGlossaryShareHint =>
      '새 권의 용어집이 같은 시리즈 다른 권에서 정한 이름을 이어받고, 한 권에서 고친 이름·용어가 다른 권에도 자동으로 반영됩니다. 끄면 권마다 따로 둡니다.';

  @override
  String get syncClaudeKey => 'Claude 키 동기화';

  @override
  String get syncClaudeKeyHint =>
      '내 다른 기기에서도 같은 키와 워크스페이스를 씁니다. 끄면 이 기기에만 두고 프로젝트에 올린 키는 지웁니다.';

  @override
  String glossaryRedone(int count) {
    return '$count문단을 다시 번역합니다';
  }

  @override
  String get webSelect => '선택';

  @override
  String get seriesRename => '시리즈 이름 바꾸기';

  @override
  String get seriesDissolve => '시리즈 풀기';

  @override
  String get webTranslateWholeHint =>
      '이 탭이 열려 있는 동안 끝까지 번역합니다. 책을 읽는 중에도 계속됩니다.';

  @override
  String get webTranslateNoEngine => '번역하려면 설정에서 Gemini나 Claude 키를 넣어 주세요.';

  @override
  String webTranslateStopped(String reason) {
    return '번역이 멈췄습니다: $reason';
  }

  @override
  String get redoTranslating => '고친 용어로 다시 번역 중';

  @override
  String get glossaryRedoScope => '이 단어가 나온 문단 다시 번역';

  @override
  String get glossaryRedoNone => '안 함';

  @override
  String get glossaryRedoBook => '이 책';

  @override
  String get glossaryRedoSeries => '시리즈 전체';

  @override
  String get glossaryRedoScopeHint =>
      '그 문단만 지금 바로, 책을 열지 않아도 끝까지 다시 번역합니다. 아직 번역하지 않은 문단은 그대로 둡니다.';

  @override
  String glossaryRedoProgress(int done, int total) {
    return '다시 번역 중 · $done/$total문단';
  }

  @override
  String get glossaryRedoWaiting => '다시 번역 대기 중';

  @override
  String get glossaryRedoNothing => '다시 번역할 문단이 없습니다: 이 단어가 나온 번역된 문단이 없어요.';

  @override
  String glossarySeriesTitle(String name) {
    return '$name 용어집';
  }

  @override
  String get webGlossaryNoBooks =>
      '이 브라우저에 받은 권이 없어 용어집을 열 수 없습니다. 책을 한 번 열어 주세요.';

  @override
  String get bookMarkFinished => '완독 표시';

  @override
  String get bookMarkUnfinished => '완독 해제';

  @override
  String get bookReadAgain => '다시 읽기';

  @override
  String bookContinueFrom(int percent) {
    return '$percent%부터 이어 읽기';
  }

  @override
  String get bookReadToday => '오늘 읽음';

  @override
  String get bookReadYesterday => '어제 읽음';

  @override
  String bookReadDaysAgo(int days) {
    return '$days일 전에 읽음';
  }

  @override
  String bookFinishedOn(String date) {
    return '$date 완독';
  }

  @override
  String get bookAbout => '책 소개';

  @override
  String get bookNoDescription => '소개가 없습니다.';

  @override
  String get bookMore => '더 보기';

  @override
  String get bookShare => '공유';

  @override
  String bookOpeningAt(int percent) {
    return '$percent% 지점을 펼치는 중…';
  }

  @override
  String get bookOpening => '책을 펼치는 중…';

  @override
  String get libraryNowReading => '지금 읽는 책';

  @override
  String get libraryAlsoReading => '함께 읽는 책';

  @override
  String get libraryBackToOverview => '요약으로 돌아가기';

  @override
  String get bookFinishedToast => '완독! 다 읽은 책으로 표시했어요.';

  @override
  String get readerTwoPages => '두 쪽 나란히 보기';

  @override
  String get readerTwoPagesHint => '펼친 화면이나 넓은 화면에서 쪽 넘김으로 읽을 때';

  @override
  String get settingsCatSearch => '검색·다운로드';

  @override
  String get settingsCatReading => '읽기·번역';

  @override
  String get settingsCatStorage => '저장·동기화';

  @override
  String get settingsCatApp => '앱 정보';

  @override
  String get settingsReaderDefaults => '뷰어 기본 설정';

  @override
  String get settingsReaderDefaultsHint =>
      '뷰어의 Aa 설정과 같은 값입니다. 여기서 바꾸면 모든 책이 그렇게 열립니다.';

  @override
  String get einkUsbTitle => '전자잉크 리더 (USB)';

  @override
  String get einkUsbHint =>
      '네트워크가 없는 전자잉크 리더용입니다. 1. 책을 골라 zip을 만듭니다. 2. 리더를 USB로 연결해 저장소 맨 위(또는 Download 폴더)에 zip 파일을 그대로 복사합니다. 3. LightLib E-ink에서 \'USB에서 가져오기\'를 누릅니다. 리더에서 읽은 위치는 리더에만 남습니다.';

  @override
  String get einkUsbReading => '읽는 중인 책';

  @override
  String get einkUsbAll => '모두';

  @override
  String get einkUsbNone => '모두 해제';

  @override
  String einkUsbSelected(int count, String size) {
    return '$count권 · $size';
  }

  @override
  String get einkUsbTranslated => '번역본이 있으면 번역본으로';

  @override
  String get einkUsbTranslatedHint =>
      '계정에 번역이 있는 책은 번역본으로 넣습니다 (번역 안 된 문단은 원문 그대로).';

  @override
  String einkUsbParagraphs(int count) {
    return '번역 $count문단';
  }

  @override
  String get einkUsbMake => 'zip 만들기';

  @override
  String einkUsbMaking(int done, int total) {
    return '책 담는 중 $done/$total';
  }

  @override
  String einkUsbDone(String name) {
    return '$name을 저장했습니다. 리더에 그대로 복사하세요.';
  }

  @override
  String einkUsbFailed(String error) {
    return 'zip을 만들지 못했습니다: $error';
  }

  @override
  String get einkUsbEmpty => '아직 계정의 책 목록이 없습니다. 먼저 동기화하세요.';

  @override
  String get einkUsbSignIn => '먼저 동기화에서 로그인하세요.';

  @override
  String get einkUsbHintDevice =>
      '네트워크가 없는 전자잉크 리더용입니다. 이 휴대폰에 있는 책으로 만들며 아무것도 내려받지 않습니다. 1. 책을 골라 zip을 만듭니다 (휴대폰 Download 폴더에 저장). 2. PC를 거치거나 OTG로 리더 저장소 맨 위(또는 Download 폴더)에 zip을 그대로 복사합니다. 3. LightLib E-ink에서 \'USB에서 가져오기\'를 누릅니다. 리더에서 읽은 위치는 리더에만 남습니다.';

  @override
  String get einkUsbTranslatedHintDevice =>
      '이 기기에 저장된 번역이 있는 책은 번역본으로 넣습니다 (번역 안 된 문단은 원문 그대로).';

  @override
  String get einkUsbEmptyDevice => '이 기기에 EPUB 책이 아직 없습니다.';

  @override
  String einkUsbSavedDownloads(String name) {
    return 'Download 폴더에 $name으로 저장했습니다.';
  }

  @override
  String einkUsbSavedApp(String path) {
    return '앱 폴더에 저장했습니다 ($path). 공유로 다른 곳에 옮기세요.';
  }

  @override
  String get einkUsbShare => '공유';

  @override
  String einkUsbMissing(String titles) {
    return '파일을 읽지 못해 빠진 책: $titles';
  }

  @override
  String get einkUsbFilter => '제목·작가 검색';

  @override
  String get einkUsbTile => '네트워크 없는 리더에 넣을 zip을 이 기기의 책으로 만듭니다';

  @override
  String get batchTranslate => '배치 번역';

  @override
  String get batchTranslateChoiceTitle => '번역 방식';

  @override
  String get batchTranslateRealtime => '지금 바로 (실시간)';

  @override
  String get batchTranslateRealtimeHint => '번역되는 대로 바로 읽을 수 있어요. 정가.';

  @override
  String get batchTranslateBatch => '배치 (반값)';

  @override
  String get batchTranslateBatchHint =>
      'Claude Batch API: 비용 절반, 보통 1시간 안(최대 24시간)에 끝나요. 끝나면 알림으로 알려 드려요.';

  @override
  String get batchNeedsClaude => '배치 번역은 Claude(API 키 설정)에서만 쓸 수 있어요.';

  @override
  String batchQueued(int count) {
    return '배치 번역에 $count권을 넣었어요';
  }

  @override
  String get batchQueueTitle => '배치 번역';

  @override
  String batchTranslationNoticeTitle(int count) {
    return '배치 번역 중 · $count권';
  }

  @override
  String batchTranslationRequests(int done, int total) {
    return '요청 $done/$total개 처리됨';
  }

  @override
  String batchTranslationWaiting(int count) {
    return '요청 $count개 보내는 중';
  }

  @override
  String get batchTranslationPreparing => '용어집·요청 준비 중';

  @override
  String batchTranslationNoticeDone(int count) {
    return '배치 번역 완료 · $count권';
  }

  @override
  String batchTranslationLeft(int count) {
    return '번역 안 된 문단 $count개 남음';
  }

  @override
  String batchBookProgress(int done, int total) {
    return '$done/$total 문단';
  }

  @override
  String get batchStageQueued => '대기';

  @override
  String get batchStagePreparing => '용어집 준비';

  @override
  String get batchStageTranslating => '배치 처리 중';

  @override
  String get batchStageDone => '완료';

  @override
  String get batchStageFailed => '실패';

  @override
  String get batchStageCanceled => '취소됨';

  @override
  String get batchCancelAll => '모두 중지';

  @override
  String get batchCancelAllConfirm => '이미 처리된 요청은 과금되고 결과는 보관돼요. 나머지는 취소됩니다.';

  @override
  String get batchClearFinished => '끝난 항목 지우기';

  @override
  String get batchFinishRest => '남은 문단 실시간 번역';

  @override
  String batchSaved(String amount) {
    return '오늘 배치로 $amount 절약';
  }

  @override
  String get batchApiError => 'Batch API에 연결하지 못했어요. 다시 시도 중.';

  @override
  String get translationReadyDone => '번역 완료';

  @override
  String translationReadyPercent(int percent) {
    return '$percent% 번역됨';
  }

  @override
  String seriesTileCount(int done, int total) {
    return '$done/$total권 읽음';
  }

  @override
  String seriesTileNext(int done, int total, String volume) {
    return '$done/$total · 다음 $volume';
  }

  @override
  String seriesTranslationSummary(int done, int total, int going) {
    return '번역 완료 $done/$total권 · 진행 중 $going권';
  }

  @override
  String seriesMissing(String volumes) {
    return '서재에 없는 권: $volumes권';
  }

  @override
  String seriesContinueWith(String volume) {
    return '$volume 읽기';
  }

  @override
  String get clear => '지우기';

  @override
  String recapStreakDays(int count) {
    return '$count일 연속';
  }

  @override
  String get libraryEmptyFind => '책 찾기';

  @override
  String get libraryEmptyAccount => '계정에서 서재 불러오기';

  @override
  String translationTranslatingAhead(int count, int ahead) {
    return '번역 중 · 남은 문단 $count · 앞 $ahead문단 준비됨';
  }

  @override
  String get paragraphMenu => '이 문단';

  @override
  String get paragraphOriginal => '원문';

  @override
  String get paragraphTranslation => '번역';

  @override
  String get paragraphRetranslate => '다시 번역';

  @override
  String get paragraphFixName => '용어집에서 이름 고치기';

  @override
  String get paragraphCopyOriginal => '원문 복사';

  @override
  String get paragraphRetranslating => '이 문단을 다시 번역합니다';

  @override
  String get readerOtherDeviceTitle => '다른 기기에서 더 읽었어요';

  @override
  String readerOtherDeviceBody(int percent) {
    return '다른 기기에서 $percent%까지 읽었어요. 그 위치로 갈까요?';
  }

  @override
  String get readerOtherDeviceStay => '여기서 계속';

  @override
  String readerOtherDeviceGo(int percent) {
    return '$percent%로 이동';
  }

  @override
  String get readerNextVolume => '다음 권';

  @override
  String get readerNextVolumeRead => '바로 읽기';

  @override
  String get widgetShelfTitle => '책장';

  @override
  String get estimateNothingLeft => '이미 모두 번역됨';

  @override
  String estimateDevice(int paragraphs) {
    return '남은 문단 $paragraphs개 · 기기에서 번역';
  }

  @override
  String estimateCloud(int paragraphs, int requests) {
    return '남은 문단 $paragraphs개 · 요청 약 $requests회';
  }

  @override
  String estimateGeminiFree(int paragraphs, int requests, int days) {
    return '남은 문단 $paragraphs개 · 요청 약 $requests회 · 무료 한도로 약 $days일';
  }

  @override
  String estimateClaude(int paragraphs, int requests, String cost) {
    return '남은 문단 $paragraphs개 · 요청 약 $requests회 · 약 $cost';
  }

  @override
  String seriesMissingNext(int count, String volume) {
    return '서재에 없는 $count권 · $volume부터 열기';
  }

  @override
  String get liveDownloadsTitle => '책 다운로드';

  @override
  String liveDownloadsText(int done, int total, int percent) {
    return '$done/$total권 · $percent%';
  }

  @override
  String get liveDownloadsChannel => '다운로드 진행';

  @override
  String get liveBatchTitle => 'Claude 배치 번역';

  @override
  String liveBatchText(int done, int books, int percent) {
    return '$done/$books권 완료 · $percent%';
  }

  @override
  String get liveBatchChannel => '배치 번역 진행';

  @override
  String get onboardingFeatureTranslate =>
      '책 전체를 미리 번역 - 기기, Gemini, Claude 중에서';

  @override
  String get onboardingFeatureSync => '서재·읽던 위치·번역을 기기와 웹 어디서나';

  @override
  String get onboardingFeatureSeries => '시리즈로 묶고 다음 권까지 이어 읽기';

  @override
  String get onboardingBack => '이전';

  @override
  String get onboardingSkip => '나중에';

  @override
  String get onboardingAccountTitle => '계정 연결';

  @override
  String get onboardingAccountBody =>
      '로그인하면 다른 기기의 서재·읽던 위치·번역·API 키를 가져와요. 나중에 설정 → 동기화에서 해도 돼요.';

  @override
  String get onboardingEngineTitle => '무엇으로 번역할까요?';

  @override
  String get onboardingEngineBody =>
      '언제든 설정 → 번역에서 바꿀 수 있어요. 계정을 연결했다면 다른 기기의 키가 이미 들어와 있을 수 있어요.';

  @override
  String get onboardingEngineDeviceNote => '기기 번역은 모델(수 GB)을 먼저 내려받아야 해요.';

  @override
  String get onboardingEngineDeviceGet => '모델 받기';

  @override
  String get onboardingNotifyTitle => '알림과 업데이트';

  @override
  String get onboardingNotifyBody => '다운로드·동기화·책 전체 번역의 진행과 완료를 알려 줘요.';

  @override
  String get whatsNewHighlights => '주요 변경';

  @override
  String get whatsNewReleaseNotes => '릴리스 노트';

  @override
  String get whatsNew3Library =>
      '서재: 시리즈가 한 칸으로 묶여요. 시리즈 페이지에서 이어 읽기, 빠진 권, 번역 현황을 봐요.';

  @override
  String get whatsNew3Readiness =>
      '번역: 책마다 번역된 정도가 보이고, 다음에 읽을 책부터 번역해요. 남은 양과 예상 비용도 알려 줘요.';

  @override
  String get whatsNew3Engines =>
      'Claude 책 전체 번역을 배치로 절반 가격에, 시리즈 전체에서 이름 표기를 하나로.';

  @override
  String get whatsNew3Reader =>
      '읽기: 마지막 페이지에서 다음 권 바로 열기, 문단 메뉴(다시 번역·이름 고치기·복사), 다른 기기에서 더 읽었으면 물어봐요.';

  @override
  String get whatsNew3Widgets =>
      '위젯: 읽는 책 책장 위젯, 탭하면 바로 읽기. 앱 아이콘을 길게 누르면 바로가기.';

  @override
  String get whatsNew3Live =>
      '라이브 업데이트(Android 16): 다운로드와 일괄 번역 진행을 잠금화면·상태 표시줄에.';

  @override
  String get whatsNew3Layout =>
      '탭을 옮겨도 화면이 그대로, 그리드가 폴더블 접힌 곳을 피하고, 설정 순서 정리, 홈의 장르별 목록 복구.';

  @override
  String get onboardingThemeSystem => '시스템';
}
