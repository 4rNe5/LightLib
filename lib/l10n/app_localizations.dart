import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko')
  ];

  /// Application name shown in the app bar and about page
  ///
  /// In en, this message translates to:
  /// **'LightLib'**
  String get appTitle;

  /// Bottom navigation label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation label
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// Bottom navigation label
  ///
  /// In en, this message translates to:
  /// **'My Library'**
  String get navMyLibrary;

  /// Bottom navigation label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Common dismiss button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Common confirm button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Confirm a creation dialog
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Remove item action
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Retry a failed action
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Expandable metadata filter toggle on the search page
  ///
  /// In en, this message translates to:
  /// **'Advanced Search'**
  String get advancedSearch;

  /// Text field label for the author metadata filter
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get author;

  /// Text field label for the publisher metadata filter
  ///
  /// In en, this message translates to:
  /// **'Publisher'**
  String get publisher;

  /// Hint text of the library metadata search box
  ///
  /// In en, this message translates to:
  /// **'Search library (title, author, publisher, year)'**
  String get searchLibraryHint;

  /// Button that opens the tag creation dialog
  ///
  /// In en, this message translates to:
  /// **'New collection'**
  String get newCollection;

  /// Shown when a search or filter returns nothing
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// Title of the results page
  ///
  /// In en, this message translates to:
  /// **'Results for \'{query}\''**
  String resultsFor(String query);

  /// Theme mode choice that follows the OS
  ///
  /// In en, this message translates to:
  /// **'Follow the System'**
  String get followSystem;

  /// Theme mode choice
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get lightTheme;

  /// Theme mode choice
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// Settings row label for the app language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSetting;

  /// Language picker entry that follows the system locale
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemLanguage;

  /// Onboarding notifications switch title
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// Dialog body explaining why notifications are needed
  ///
  /// In en, this message translates to:
  /// **'LightLib needs notification permission to show download progress in the background. This helps you track your book downloads even when the app is minimized.'**
  String get notificationsExplanation;

  /// Deferred consent button in the notification dialog
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get maybeLater;

  /// Confirm button granting a permission
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// Reading status filter chip
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get statusUnread;

  /// Reading status filter chip
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// Reading status filter chip
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// Hint for the new-collection name field
  ///
  /// In en, this message translates to:
  /// **'e.g. Favorites, Sci-Fi'**
  String get collectionNameHint;

  /// Helper text in the collection editor sheet
  ///
  /// In en, this message translates to:
  /// **'Long-press any book to manage its collections'**
  String get manageCollectionsHint;

  /// Page header above search results
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// Placeholder while content loads
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Fallback when a value cannot be read
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// About page title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Short app description on the About page
  ///
  /// In en, this message translates to:
  /// **'An Open source app to download and read books from shadow library (Anna\'s Archive).'**
  String get aboutDescription;

  /// Fork attribution line
  ///
  /// In en, this message translates to:
  /// **'This is a forked version maintained by warreth for personal use and community updates.'**
  String get aboutForkNote;

  /// Upstream attribution line
  ///
  /// In en, this message translates to:
  /// **'Original app by dstark5 (https://github.com/dstark5/Openlib).'**
  String get aboutOriginalNote;

  /// Version section header
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// Github section header
  ///
  /// In en, this message translates to:
  /// **'Github'**
  String get github;

  /// Link label to this fork
  ///
  /// In en, this message translates to:
  /// **'This Fork (by warreth)'**
  String get thisForkByWarreth;

  /// Link label to the issue tracker
  ///
  /// In en, this message translates to:
  /// **'Report An Issue'**
  String get reportAnIssue;

  /// Link label to the upstream project
  ///
  /// In en, this message translates to:
  /// **'Original Project (by dstark5)'**
  String get originalProject;

  /// Licence section header
  ///
  /// In en, this message translates to:
  /// **'Licence'**
  String get licence;

  /// Link label to the licence text
  ///
  /// In en, this message translates to:
  /// **'GPL v3.0 license'**
  String get gplLicense;

  /// Snackbar when opening an external link fails
  ///
  /// In en, this message translates to:
  /// **'Could not launch {url}'**
  String couldNotLaunch(String url);

  /// Settings page header
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Search Providers'**
  String get searchProvidersSection;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Library & Instances'**
  String get libraryInstancesSection;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalSection;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get readerSection;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advancedSection;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupSection;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updatesSection;

  /// Settings section header
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// Settings card title
  ///
  /// In en, this message translates to:
  /// **'Archive Instance'**
  String get archiveInstance;

  /// Settings tile title
  ///
  /// In en, this message translates to:
  /// **'Mirrors & Providers'**
  String get mirrorsAndProviders;

  /// Settings card title
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get fontSizeTitle;

  /// Font scale slider readout
  ///
  /// In en, this message translates to:
  /// **'Scale: {value}x'**
  String scaleValue(String value);

  /// Font scale preview label
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// Settings tile title
  ///
  /// In en, this message translates to:
  /// **'Storage Location'**
  String get storageLocation;

  /// Settings switch tile title
  ///
  /// In en, this message translates to:
  /// **'Open PDF externally'**
  String get openPdfExternally;

  /// Settings switch tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Use your default PDF viewer'**
  String get useDefaultPdfViewer;

  /// Settings switch tile title
  ///
  /// In en, this message translates to:
  /// **'Open EPUB externally'**
  String get openEpubExternally;

  /// Settings switch tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Use your default EPUB reader'**
  String get useDefaultEpubReader;

  /// Settings switch tile title
  ///
  /// In en, this message translates to:
  /// **'Manual Download Button'**
  String get manualDownloadButton;

  /// Background challenge verification toggle
  ///
  /// In en, this message translates to:
  /// **'Verify challenges in background'**
  String get backgroundVerification;

  /// Background challenge verification toggle
  ///
  /// In en, this message translates to:
  /// **'Solve DDoS checks invisibly. Some devices fail this - turn it off to verify in a visible window instead'**
  String get backgroundVerificationHint;

  /// Background challenge verification toggle
  ///
  /// In en, this message translates to:
  /// **'If verification keeps failing, try turning off \"Verify challenges in background\" in Settings - some devices cannot solve checks invisibly.'**
  String get backgroundVerificationFix;

  /// Settings switch tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Show button to manually trigger downloads'**
  String get showManualDownloadHint;

  /// Settings tile title
  ///
  /// In en, this message translates to:
  /// **'Anna\'s Archive Donation Key'**
  String get donationKeyTitle;

  /// Settings tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter key for faster downloads'**
  String get enterKeyForFasterDownloads;

  /// Settings tile title
  ///
  /// In en, this message translates to:
  /// **'About LightLib'**
  String get aboutOpenlib;

  /// Settings tile title
  ///
  /// In en, this message translates to:
  /// **'Redo Onboarding'**
  String get redoOnboarding;

  /// Settings tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Reset app setup and start over'**
  String get resetAppSetup;

  /// Settings tile title
  ///
  /// In en, this message translates to:
  /// **'Export Logs'**
  String get exportLogs;

  /// Settings tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Share diagnostic logs (last 5 min)'**
  String get shareDiagnosticLogs;

  /// Snackbar when log export fails
  ///
  /// In en, this message translates to:
  /// **'Failed to export logs: {error}'**
  String failedExportLogs(String error);

  /// Dialog title for the donation key
  ///
  /// In en, this message translates to:
  /// **'Donation Key'**
  String get donationKeyDialog;

  /// Donation key field hint
  ///
  /// In en, this message translates to:
  /// **'Enter your key'**
  String get enterYourKey;

  /// Snackbar after switching instance
  ///
  /// In en, this message translates to:
  /// **'Instance changed successfully'**
  String get instanceChanged;

  /// Snackbar when instance ranking fails
  ///
  /// In en, this message translates to:
  /// **'Ranking failed: {error}'**
  String rankingFailed(String error);

  /// Settings switch tile title
  ///
  /// In en, this message translates to:
  /// **'Auto-Rank Instances'**
  String get autoRankInstances;

  /// Settings switch tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Automatically sort by speed on startup'**
  String get sortBySpeedOnStartup;

  /// Settings tile title
  ///
  /// In en, this message translates to:
  /// **'Rank Instances Now'**
  String get rankInstancesNow;

  /// Snackbar when no update is available
  ///
  /// In en, this message translates to:
  /// **'You\'re on the latest version ({version})'**
  String onLatestVersion(String version);

  /// Snackbar when the update check fails
  ///
  /// In en, this message translates to:
  /// **'Failed to check for updates: {error}'**
  String failedCheckUpdates(String error);

  /// Settings switch tile title
  ///
  /// In en, this message translates to:
  /// **'Include Beta Updates'**
  String get includeBetaUpdates;

  /// Settings switch tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Get pre-release versions'**
  String get getPreReleaseVersions;

  /// Settings tile title
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkForUpdates;

  /// Snackbar after successful backup export
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// Snackbar when backup export fails
  ///
  /// In en, this message translates to:
  /// **'Failed to export backup: {error}'**
  String failedExportBackup(String error);

  /// Snackbar after successful backup import
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get backupRestored;

  /// Snackbar when backup import fails
  ///
  /// In en, this message translates to:
  /// **'Failed to import backup: {error}'**
  String failedImportBackup(String error);

  /// Snackbar refusing to disable the last provider
  ///
  /// In en, this message translates to:
  /// **'At least one search source is needed'**
  String get atLeastOneSource;

  /// Snackbar summarizing instance ranking
  ///
  /// In en, this message translates to:
  /// **'Ranked! Fastest: {name} ({time}ms)'**
  String rankedFastest(String name, String time);

  /// Snackbar when ranking finds no reachable instance
  ///
  /// In en, this message translates to:
  /// **'Ranking complete'**
  String get rankingComplete;

  /// Anna's Archive provider subtitle
  ///
  /// In en, this message translates to:
  /// **'Searched last - protected by DDoS-Guard'**
  String get providerSourceOriginal;

  /// Libgen provider subtitle
  ///
  /// In en, this message translates to:
  /// **'Fast, direct downloads - searched first'**
  String get providerLibgenCatalog;

  /// Z-Library provider subtitle
  ///
  /// In en, this message translates to:
  /// **'Mirrors rotate; may need a login'**
  String get providerZlibMirrors;

  /// Settings card title
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// Native save dialog title for backups
  ///
  /// In en, this message translates to:
  /// **'Save Backup'**
  String get saveBackupTitle;

  /// Native file picker dialog title
  ///
  /// In en, this message translates to:
  /// **'Pick a backup file'**
  String get pickBackupFile;

  /// Snackbar when an imported file is invalid
  ///
  /// In en, this message translates to:
  /// **'That file is not an LightLib backup'**
  String get notABackup;

  /// Helper text under the donation key field
  ///
  /// In en, this message translates to:
  /// **'Used for faster downloads on Anna\'s Archive'**
  String get donationKeyHelper;

  /// Snackbar after ranking mirrors
  ///
  /// In en, this message translates to:
  /// **'Mirrors tested and ranked by speed'**
  String get mirrorsTestedRanked;

  /// Snackbar when mirror testing fails
  ///
  /// In en, this message translates to:
  /// **'Testing failed: {error}'**
  String testingFailed(String error);

  /// Dialog title for adding a mirror
  ///
  /// In en, this message translates to:
  /// **'Add Custom Mirror'**
  String get addCustomMirror;

  /// Mirror form field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// Mirror name field hint
  ///
  /// In en, this message translates to:
  /// **'e.g., My LibGen mirror'**
  String get nameHint;

  /// Mirror service dropdown label
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get serviceLabel;

  /// Mirror URL field label
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get urlLabel;

  /// Mirror URL field hint
  ///
  /// In en, this message translates to:
  /// **'https://example.com'**
  String get urlHint;

  /// Validation snackbar for the mirror form
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get pleaseFillAllFields;

  /// URL validation snackbar
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL with http:// or https://'**
  String get enterValidUrl;

  /// Snackbar after adding a mirror
  ///
  /// In en, this message translates to:
  /// **'Mirror added successfully'**
  String get mirrorAdded;

  /// Dialog title for deleting a mirror
  ///
  /// In en, this message translates to:
  /// **'Delete Mirror'**
  String get deleteMirror;

  /// Mirror deletion confirmation
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String deleteMirrorConfirm(String name);

  /// Snackbar after deleting a mirror
  ///
  /// In en, this message translates to:
  /// **'Mirror deleted'**
  String get mirrorDeleted;

  /// Snackbar refusing to delete a default mirror
  ///
  /// In en, this message translates to:
  /// **'Cannot delete default mirrors'**
  String get cannotDeleteDefaultMirrors;

  /// Screen title for mirror management
  ///
  /// In en, this message translates to:
  /// **'Manage Mirrors'**
  String get manageMirrors;

  /// Empty state when no mirrors exist
  ///
  /// In en, this message translates to:
  /// **'No mirrors available'**
  String get noMirrorsAvailable;

  /// Generic error display
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorLabel(String error);

  /// Floating action button label
  ///
  /// In en, this message translates to:
  /// **'Add mirror'**
  String get addMirror;

  /// Tooltip for the rank button
  ///
  /// In en, this message translates to:
  /// **'Test & rank mirrors by speed'**
  String get testRankMirrors;

  /// Mirror status when ping fails
  ///
  /// In en, this message translates to:
  /// **'unreachable'**
  String get unreachable;

  /// Open the downloaded file button
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// Snackbar when opening a file fails
  ///
  /// In en, this message translates to:
  /// **'Unable to open file!'**
  String get unableToOpenFile;

  /// Button opening the book page on the source site
  ///
  /// In en, this message translates to:
  /// **'Open in site'**
  String get openInSite;

  /// Snackbar after deleting a book
  ///
  /// In en, this message translates to:
  /// **'Book has been Deleted!'**
  String get bookDeleted;

  /// Delete confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Book'**
  String get deleteBook;

  /// Delete confirmation dialog body
  ///
  /// In en, this message translates to:
  /// **'This is permanent and cannot be undone'**
  String get deletePermanentWarning;

  /// Retry button on the error screen
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Error screen action revealing page HTML
  ///
  /// In en, this message translates to:
  /// **'Show blocked page content'**
  String get showBlockedContent;

  /// Error screen action for manual captcha solving
  ///
  /// In en, this message translates to:
  /// **'Verify in Browser'**
  String get verifyInBrowser;

  /// Dialog title for the verification chooser
  ///
  /// In en, this message translates to:
  /// **'Manual Verification Required'**
  String get manualVerificationRequired;

  /// Verification option label
  ///
  /// In en, this message translates to:
  /// **'System Browser'**
  String get systemBrowser;

  /// Verification option label
  ///
  /// In en, this message translates to:
  /// **'Embedded Browser'**
  String get embeddedBrowser;

  /// Snackbar when the verification URL is missing
  ///
  /// In en, this message translates to:
  /// **'Unable to open verification page - no URL available'**
  String get unableToOpenVerification;

  /// Dialog title showing the blocked page HTML
  ///
  /// In en, this message translates to:
  /// **'Blocked Page Content'**
  String get blockedPageContent;

  /// Snackbar after copying text
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// Reader help overlay dismiss button
  ///
  /// In en, this message translates to:
  /// **'Got it!'**
  String get gotIt;

  /// Copy-to-clipboard button
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// Error screen hint heading
  ///
  /// In en, this message translates to:
  /// **'Try using a VPN'**
  String get tryUsingVpn;

  /// Home page header for the trending tab
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get trending;

  /// Home page header for the genres tab
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get genres;

  /// Snackbar after copying a book's file path
  ///
  /// In en, this message translates to:
  /// **'Copied the book path to your clipboard'**
  String get copiedBookPath;

  /// Tooltip on the pause button
  ///
  /// In en, this message translates to:
  /// **'Pause download'**
  String get pauseDownload;

  /// Tooltip on the resume button
  ///
  /// In en, this message translates to:
  /// **'Resume download'**
  String get resumeDownload;

  /// Tooltip on the cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get cancelDownload;

  /// Snackbar after copying a book link
  ///
  /// In en, this message translates to:
  /// **'Copied the book link to your clipboard'**
  String get copiedBookLink;

  /// Snackbar when no mirror can serve the book
  ///
  /// In en, this message translates to:
  /// **'No mirrors available!'**
  String get noMirrors;

  /// Shown when the manual download page gave no link before its time ran out
  ///
  /// In en, this message translates to:
  /// **'Could not fetch download links. Try again or pick another source.'**
  String get downloadLinksFailed;

  /// Button saving the book to the library
  ///
  /// In en, this message translates to:
  /// **'Add To My Library'**
  String get addToMyLibrary;

  /// Snackbar when a download begins
  ///
  /// In en, this message translates to:
  /// **'Download started in background'**
  String get downloadStartedBackground;

  /// Snackbar when a download completes
  ///
  /// In en, this message translates to:
  /// **'Book has been downloaded!'**
  String get bookDownloaded;

  /// Snackbar when advancing without a folder
  ///
  /// In en, this message translates to:
  /// **'Please select a storage folder to continue'**
  String get selectStorageToContinue;

  /// Final onboarding button
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// Onboarding advance button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Onboarding welcome heading
  ///
  /// In en, this message translates to:
  /// **'Welcome to LightLib'**
  String get welcomeTitle;

  /// welcomeSubtitle
  ///
  /// In en, this message translates to:
  /// **'Japanese light novels as they were written, with a translation beside them. A few choices first.'**
  String get welcomeSubtitle;

  /// Onboarding storage page heading
  ///
  /// In en, this message translates to:
  /// **'Where should we store your books?'**
  String get whereToStoreBooks;

  /// Storage path placeholder
  ///
  /// In en, this message translates to:
  /// **'No path selected'**
  String get noPathSelected;

  /// Storage folder picker button
  ///
  /// In en, this message translates to:
  /// **'Select Folder'**
  String get selectFolder;

  /// Storage folder explanation
  ///
  /// In en, this message translates to:
  /// **'We\'ll only look for PDF/EPUB files in this folder. No recursive scanning of subfolders.'**
  String get storageScanNote;

  /// Onboarding updates page heading
  ///
  /// In en, this message translates to:
  /// **'Automatic Updates'**
  String get automaticUpdates;

  /// Onboarding switch title
  ///
  /// In en, this message translates to:
  /// **'Enable Auto-Updates'**
  String get enableAutoUpdates;

  /// Onboarding switch subtitle
  ///
  /// In en, this message translates to:
  /// **'Not recommended if you installed via F-Droid (F-Droid handles updates).'**
  String get autoUpdatesFdroidNote;

  /// Onboarding switch title
  ///
  /// In en, this message translates to:
  /// **'Enable Beta Updates'**
  String get enableBetaUpdatesOnboarding;

  /// Onboarding switch subtitle
  ///
  /// In en, this message translates to:
  /// **'Get pre-release versions (beta updates) when available.'**
  String get betaUpdatesNote;

  /// Onboarding donation page heading
  ///
  /// In en, this message translates to:
  /// **'Support Anna\'s Archive'**
  String get supportAnnasArchive;

  /// Onboarding donation page body
  ///
  /// In en, this message translates to:
  /// **'Donating to Anna\'s Archive provides faster downloads and helps them keep the service running for everyone. You can enter your secret key below.'**
  String get donationPitch;

  /// Donation key field label on onboarding
  ///
  /// In en, this message translates to:
  /// **'Anna\'s Archive Secret Key'**
  String get annasSecretKey;

  /// Onboarding sponsor page heading
  ///
  /// In en, this message translates to:
  /// **'Support This App'**
  String get supportThisApp;

  /// Onboarding sponsor page body
  ///
  /// In en, this message translates to:
  /// **'If you enjoy this app, consider supporting its development. It helps me dedicate more time to making it better!'**
  String get sponsorPitch;

  /// Sponsor link button
  ///
  /// In en, this message translates to:
  /// **'Sponsor on GitHub'**
  String get sponsorOnGithub;

  /// Onboarding notifications page heading
  ///
  /// In en, this message translates to:
  /// **'Stay Updated'**
  String get stayUpdated;

  /// Onboarding notifications switch subtitle
  ///
  /// In en, this message translates to:
  /// **'Get notified when downloads complete.'**
  String get notifyOnComplete;

  /// Onboarding theme page heading
  ///
  /// In en, this message translates to:
  /// **'Choose a Theme'**
  String get chooseTheme;

  /// Theme card label
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightThemeShort;

  /// Theme card label
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkThemeShort;

  /// AppBar title on the challenge solver screen
  ///
  /// In en, this message translates to:
  /// **'Verifying Access'**
  String get verifyingAccess;

  /// Webview verification finish button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Snackbar when TTS has no text
  ///
  /// In en, this message translates to:
  /// **'Nothing to read on this page'**
  String get nothingToRead;

  /// Snackbar when TTS finds no voice
  ///
  /// In en, this message translates to:
  /// **'No voice available for reading aloud'**
  String get noVoiceAvailable;

  /// TTS pause tooltip
  ///
  /// In en, this message translates to:
  /// **'Pause reading aloud'**
  String get pauseReadingAloud;

  /// TTS start/resume tooltip
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get resumeReadingAloud;

  /// TTS stop tooltip
  ///
  /// In en, this message translates to:
  /// **'Stop reading aloud'**
  String get stopReadingAloud;

  /// TTS speed control tooltip
  ///
  /// In en, this message translates to:
  /// **'Speech speed'**
  String get speechSpeed;

  /// Reader font control tooltip
  ///
  /// In en, this message translates to:
  /// **'Decrease font size'**
  String get decreaseFontSize;

  /// Reader font control tooltip
  ///
  /// In en, this message translates to:
  /// **'Increase font size'**
  String get increaseFontSize;

  /// Dialog dismiss button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Library sort menu tooltip
  ///
  /// In en, this message translates to:
  /// **'Sort library'**
  String get sortLibrary;

  /// Mirror health refresh tooltip
  ///
  /// In en, this message translates to:
  /// **'Reload health data'**
  String get reloadHealthData;

  /// Tooltip for adding a mirror of a given service
  ///
  /// In en, this message translates to:
  /// **'Add a {title} mirror'**
  String addServiceMirror(String title);

  /// Mirror delete button tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete mirror'**
  String get deleteMirrorTooltip;

  /// Snackbar when the device has no TTS engine installed
  ///
  /// In en, this message translates to:
  /// **'No speech engine found. Install one (e.g. Speech Services) in system settings.'**
  String get ttsEngineMissing;

  /// PDF reader previous page button tooltip
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// PDF reader next page button tooltip
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// Header on the search results page naming the catalog that produced the results
  ///
  /// In en, this message translates to:
  /// **'Results from {source}'**
  String searchingOn(String source);

  /// Short source label for Library Genesis results
  ///
  /// In en, this message translates to:
  /// **'LibGen'**
  String get sourceLibgen;

  /// Short source label for Z-Library results
  ///
  /// In en, this message translates to:
  /// **'Z-Library'**
  String get sourceZlib;

  /// Short source label for Anna's Archive results
  ///
  /// In en, this message translates to:
  /// **'Anna\'s Archive'**
  String get sourceAnnas;

  /// Notification/UI text naming the mirror serving the download
  ///
  /// In en, this message translates to:
  /// **'Downloading from {source}'**
  String downloadFrom(String source);

  /// Shown while a search redirects to the next catalog after an empty page
  ///
  /// In en, this message translates to:
  /// **'No results here, trying next source…'**
  String get tryingNextSource;

  /// Tiny hint that slow IPFS mirrors were deprioritized
  ///
  /// In en, this message translates to:
  /// **'Using faster mirrors'**
  String get slowMirrorsSkipped;

  /// Upgrade screen title naming the new version
  ///
  /// In en, this message translates to:
  /// **'What\'s new in {version}'**
  String whatsNewTitle(String version);

  /// One-line intro on the upgrade screen
  ///
  /// In en, this message translates to:
  /// **'LightLib was updated. Here is what changed.'**
  String get whatsNewIntro;

  /// Tab label listing this release's features
  ///
  /// In en, this message translates to:
  /// **'New features'**
  String get whatsNewTabFeatures;

  /// Tab label offering the instance-list update
  ///
  /// In en, this message translates to:
  /// **'Sources & mirrors'**
  String get whatsNewTabSources;

  /// Explains what the instance-list update on upgrade does
  ///
  /// In en, this message translates to:
  /// **'This release adds new search providers and mirrors. Update your list to drop dead mirrors and add the new ones; all three search providers get enabled.'**
  String get whatsNewProvidersHint;

  /// Button that re-syncs the stored mirror list with the shipped defaults
  ///
  /// In en, this message translates to:
  /// **'Update mirror list'**
  String get whatsNewUpdateInstances;

  /// Confirmation after the mirror list was re-synced
  ///
  /// In en, this message translates to:
  /// **'Mirror list updated'**
  String get whatsNewInstancesUpdated;

  /// Button closing the upgrade screen and entering the app
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get whatsNewContinue;

  /// Release note about the download speed fix
  ///
  /// In en, this message translates to:
  /// **'Downloads start faster: no mirror probing, fast hosts first, slow IPFS gateways last.'**
  String get whatsNewFeatureSpeed;

  /// Release note about the source badges
  ///
  /// In en, this message translates to:
  /// **'Every search result and download now shows which catalog it came from.'**
  String get whatsNewFeatureSourceLabels;

  /// Release note about the lazy cover fix
  ///
  /// In en, this message translates to:
  /// **'Missing LibGen covers are fetched from the book\'s detail page.'**
  String get whatsNewFeatureCovers;

  /// Heading of the Z-Library recommended-books mosaic under a book page
  ///
  /// In en, this message translates to:
  /// **'You may be interested in'**
  String get zlibRecommendationsTitle;

  /// Button that loads the next page of Z-Library recommended books
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get zlibRecommendationsLoadMore;

  /// Shown when loading more Z-Library recommendations failed
  ///
  /// In en, this message translates to:
  /// **'Could not load more books'**
  String get zlibRecommendationsLoadFailed;

  /// Results page while a search starts, before a source is known
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searchingSources;

  /// Results page while the first source is searched
  ///
  /// In en, this message translates to:
  /// **'Searching {source}…'**
  String searchingSource(String source);

  /// Results page when a source found nothing and the next one is tried
  ///
  /// In en, this message translates to:
  /// **'Nothing on {previous}, trying {source}…'**
  String tryingNextSourceNamed(String previous, String source);

  /// Reader toolbar: turn translation on
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translationTranslate;

  /// Reader toolbar: turn translation off
  ///
  /// In en, this message translates to:
  /// **'Show original'**
  String get translationShowOriginal;

  /// Snackbar when no translation model is installed
  ///
  /// In en, this message translates to:
  /// **'No translation model installed yet.'**
  String get translationNoModel;

  /// Web reader: translation was turned on but no Gemini API key is saved
  ///
  /// In en, this message translates to:
  /// **'Add a Gemini API key to translate.'**
  String get translationNoGeminiKey;

  /// Snackbar action opening translation settings
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get translationOpenSettings;

  /// translationLoadingModel
  ///
  /// In en, this message translates to:
  /// **'Preparing the translation model… (the first time can take a few minutes)'**
  String get translationLoadingModel;

  /// Reader status while translating
  ///
  /// In en, this message translates to:
  /// **'Translating · {count} left · {device}'**
  String translationTranslating(int count, String device);

  /// Reader status when everything visible is translated
  ///
  /// In en, this message translates to:
  /// **'Translated on this device · {device}'**
  String translationReady(String device);

  /// Reader status while the app is in the background
  ///
  /// In en, this message translates to:
  /// **'Translation paused'**
  String get translationPaused;

  /// Reader status when the model could not run
  ///
  /// In en, this message translates to:
  /// **'The translation model could not run.'**
  String get translationFailed;

  /// Title of the translation settings page
  ///
  /// In en, this message translates to:
  /// **'On-device translation'**
  String get translationSettingsTitle;

  /// Settings tile subtitle for translation
  ///
  /// In en, this message translates to:
  /// **'Translate books in the reader with a local AI model'**
  String get translationSettingsSubtitle;

  /// Label for the target language picker
  ///
  /// In en, this message translates to:
  /// **'Translate into'**
  String get translationTargetLanguage;

  /// Header of the model list
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get translationModels;

  /// Explains the two model files
  ///
  /// In en, this message translates to:
  /// **'LiteRT runs on the GPU and falls back to the CPU. The GGUF file is for phones where LiteRT does not work.'**
  String get translationModelsHint;

  /// Badge on the recommended model
  ///
  /// In en, this message translates to:
  /// **'recommended'**
  String get translationRecommended;

  /// Button: download a model
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get translationDownload;

  /// Dialog before downloading a model
  ///
  /// In en, this message translates to:
  /// **'This downloads {size}. Use Wi-Fi if you can. The file stays on this device.'**
  String translationDownloadConfirm(String size);

  /// Model download: checksum check
  ///
  /// In en, this message translates to:
  /// **'Verifying the file…'**
  String get translationVerifying;

  /// Model download failed
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String translationDownloadFailed(String error);

  /// Chip on the active model
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get translationInUse;

  /// Button: use this model
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get translationUse;

  /// Dialog before deleting a model
  ///
  /// In en, this message translates to:
  /// **'Delete this model file from the device?'**
  String get translationDeleteConfirm;

  /// Button: import a model file
  ///
  /// In en, this message translates to:
  /// **'Import a model file (.litertlm / .gguf)'**
  String get translationImportModel;

  /// The picked file is not a model
  ///
  /// In en, this message translates to:
  /// **'Pick a .litertlm or .gguf file.'**
  String get translationNotAModel;

  /// Model import succeeded
  ///
  /// In en, this message translates to:
  /// **'Model imported and selected.'**
  String get translationImported;

  /// Model import failed
  ///
  /// In en, this message translates to:
  /// **'Could not import the model file.'**
  String get translationImportFailed;

  /// Note about battery use
  ///
  /// In en, this message translates to:
  /// **'Only the paragraphs on screen and a few ahead are translated, and results are saved, so re-reading costs nothing. Translation pauses when the app is in the background.'**
  String get translationBatteryNote;

  /// Button: delete saved translations
  ///
  /// In en, this message translates to:
  /// **'Delete saved translations'**
  String get translationClearCache;

  /// Saved translations deleted
  ///
  /// In en, this message translates to:
  /// **'Saved translations deleted.'**
  String get translationCacheCleared;

  /// Library: import EPUB/PDF files from the device
  ///
  /// In en, this message translates to:
  /// **'Import EPUB / PDF'**
  String get importBooks;

  /// The file picker could not open
  ///
  /// In en, this message translates to:
  /// **'Could not open the file picker.'**
  String get importBooksFailed;

  /// Result of a book import
  ///
  /// In en, this message translates to:
  /// **'Added {imported} · already in library {existing} · failed {failed}'**
  String importBooksResult(int imported, int existing, int failed);

  /// Switch: translate library books in the background
  ///
  /// In en, this message translates to:
  /// **'Translate library books in the background'**
  String get translationAutoLibrary;

  /// translationAutoLibraryHint
  ///
  /// In en, this message translates to:
  /// **'Off unless turned on. Slow and gentle: rests after every paragraph, waits while you read or when the phone is warm or low on battery, and keeps going with a notification after you leave the app. Translations are saved next to each book.'**
  String get translationAutoLibraryHint;

  /// A book is fully translated
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get translationBookDone;

  /// Reader menu: view options
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get readerViewOptions;

  /// Reader layout: continuous scroll
  ///
  /// In en, this message translates to:
  /// **'Scroll'**
  String get readerLayoutScroll;

  /// Reader layout: pages turned left to right
  ///
  /// In en, this message translates to:
  /// **'Pages (left to right)'**
  String get readerLayoutPagesLtr;

  /// Reader layout: pages turned right to left, as in manga
  ///
  /// In en, this message translates to:
  /// **'Pages (right to left, manga style)'**
  String get readerLayoutPagesRtl;

  /// Title of the font settings
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get readerFonts;

  /// Settings tile subtitle for fonts
  ///
  /// In en, this message translates to:
  /// **'Fonts for Korean, Japanese and Latin text'**
  String get fontsSettingsSubtitle;

  /// Explains font options
  ///
  /// In en, this message translates to:
  /// **'Each script uses its own font. Google Fonts download once on first use and then work offline. You can also import a .ttf or .otf file.'**
  String get fontsHint;

  /// Font section: Korean
  ///
  /// In en, this message translates to:
  /// **'Korean text'**
  String get fontKorean;

  /// Font section: Japanese
  ///
  /// In en, this message translates to:
  /// **'Japanese text'**
  String get fontJapanese;

  /// Font section: Latin script
  ///
  /// In en, this message translates to:
  /// **'Latin text'**
  String get fontLatin;

  /// Font option: system font
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get fontSystem;

  /// Marks an imported font
  ///
  /// In en, this message translates to:
  /// **'file'**
  String get fontFile;

  /// Button: import a font file
  ///
  /// In en, this message translates to:
  /// **'Import a font file (.ttf / .otf)'**
  String get fontImport;

  /// Font import succeeded
  ///
  /// In en, this message translates to:
  /// **'Font imported: {family}'**
  String fontImported(String family);

  /// Font import failed
  ///
  /// In en, this message translates to:
  /// **'Could not import the font.'**
  String get fontImportFailed;

  /// readerThemesSettings
  ///
  /// In en, this message translates to:
  /// **'Themes & Settings'**
  String get readerThemesSettings;

  /// readerThemeOriginal
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get readerThemeOriginal;

  /// readerThemePaper
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get readerThemePaper;

  /// readerThemeCalm
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get readerThemeCalm;

  /// readerThemeQuiet
  ///
  /// In en, this message translates to:
  /// **'Quiet'**
  String get readerThemeQuiet;

  /// readerThemeBold
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get readerThemeBold;

  /// readerThemeNight
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get readerThemeNight;

  /// readerLayout
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get readerLayout;

  /// readerLayoutPagesShort
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get readerLayoutPagesShort;

  /// readerLayoutMangaShort
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get readerLayoutMangaShort;

  /// readerFont
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get readerFont;

  /// readerAllFonts
  ///
  /// In en, this message translates to:
  /// **'Fonts for each language'**
  String get readerAllFonts;

  /// readerCustomize
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get readerCustomize;

  /// readerFontSize
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get readerFontSize;

  /// readerLineSpacing
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get readerLineSpacing;

  /// readerLetterSpacing
  ///
  /// In en, this message translates to:
  /// **'Character spacing'**
  String get readerLetterSpacing;

  /// readerMargins
  ///
  /// In en, this message translates to:
  /// **'Margins'**
  String get readerMargins;

  /// readerJustify
  ///
  /// In en, this message translates to:
  /// **'Justify text'**
  String get readerJustify;

  /// readerBoldText
  ///
  /// In en, this message translates to:
  /// **'Bold text'**
  String get readerBoldText;

  /// readerReset
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get readerReset;

  /// readerContents
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get readerContents;

  /// libraryContinueReading
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get libraryContinueReading;

  /// libraryAllBooks
  ///
  /// In en, this message translates to:
  /// **'All books'**
  String get libraryAllBooks;

  /// libraryBookCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 book} other{{count} books}}'**
  String libraryBookCount(int count);

  /// libraryNoMatches
  ///
  /// In en, this message translates to:
  /// **'No books match the current filters'**
  String get libraryNoMatches;

  /// libraryEmpty
  ///
  /// In en, this message translates to:
  /// **'Your library is empty'**
  String get libraryEmpty;

  /// libraryEmptyHint
  ///
  /// In en, this message translates to:
  /// **'Import EPUB or PDF files you have to start reading.'**
  String get libraryEmptyHint;

  /// bookGenre
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get bookGenre;

  /// bookCollections
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get bookCollections;

  /// genreAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get genreAll;

  /// genreNone
  ///
  /// In en, this message translates to:
  /// **'No genre'**
  String get genreNone;

  /// genreLightNovel
  ///
  /// In en, this message translates to:
  /// **'Light novel'**
  String get genreLightNovel;

  /// genreComic
  ///
  /// In en, this message translates to:
  /// **'Comics'**
  String get genreComic;

  /// genreNovel
  ///
  /// In en, this message translates to:
  /// **'Novel'**
  String get genreNovel;

  /// genreEnglishNovel
  ///
  /// In en, this message translates to:
  /// **'English fiction'**
  String get genreEnglishNovel;

  /// genreEssay
  ///
  /// In en, this message translates to:
  /// **'Essay'**
  String get genreEssay;

  /// genreScience
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get genreScience;

  /// genreHumanities
  ///
  /// In en, this message translates to:
  /// **'Humanities'**
  String get genreHumanities;

  /// genreBusiness
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get genreBusiness;

  /// genrePaper
  ///
  /// In en, this message translates to:
  /// **'Papers'**
  String get genrePaper;

  /// genreTextbook
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get genreTextbook;

  /// genreOther
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genreOther;

  /// translationLightNovelStyle
  ///
  /// In en, this message translates to:
  /// **'Light novel style'**
  String get translationLightNovelStyle;

  /// translationLightNovelStyleHint
  ///
  /// In en, this message translates to:
  /// **'Keeps casual and polite speech, character quirks, honorifics and sound words. Turn off for non-fiction. Each style keeps its own translations.'**
  String get translationLightNovelStyleHint;

  /// libraryBookOptions
  ///
  /// In en, this message translates to:
  /// **'Book options'**
  String get libraryBookOptions;

  /// libraryRecentlyAdded
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get libraryRecentlyAdded;

  /// libraryReadingNow
  ///
  /// In en, this message translates to:
  /// **'Reading now'**
  String get libraryReadingNow;

  /// libraryFinishedCount
  ///
  /// In en, this message translates to:
  /// **'{count} finished'**
  String libraryFinishedCount(int count);

  /// recentSearches
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// clearAll
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// removeFromHistory
  ///
  /// In en, this message translates to:
  /// **'Remove from history'**
  String get removeFromHistory;

  /// searchHistoryFill
  ///
  /// In en, this message translates to:
  /// **'Edit this search'**
  String get searchHistoryFill;

  /// showMore
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// showLess
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// searchHistorySection
  ///
  /// In en, this message translates to:
  /// **'Search History'**
  String get searchHistorySection;

  /// saveSearchHistory
  ///
  /// In en, this message translates to:
  /// **'Save search history'**
  String get saveSearchHistory;

  /// saveSearchHistoryHint
  ///
  /// In en, this message translates to:
  /// **'Show recent searches on the Search tab'**
  String get saveSearchHistoryHint;

  /// clearSearchHistory
  ///
  /// In en, this message translates to:
  /// **'Clear search history'**
  String get clearSearchHistory;

  /// savedSearchCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No saved searches} =1{1 saved search} other{{count} saved searches}}'**
  String savedSearchCount(int count);

  /// searchHistoryCleared
  ///
  /// In en, this message translates to:
  /// **'Search history cleared'**
  String get searchHistoryCleared;

  /// themeSystemShort
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystemShort;

  /// themeLightShort
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLightShort;

  /// themeDarkShort
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDarkShort;

  /// recapTitle
  ///
  /// In en, this message translates to:
  /// **'Reading record'**
  String get recapTitle;

  /// recapCheckpoints
  ///
  /// In en, this message translates to:
  /// **'Checkpoints'**
  String get recapCheckpoints;

  /// recapBooksUnit
  ///
  /// In en, this message translates to:
  /// **''**
  String get recapBooksUnit;

  /// recapDaysUnit
  ///
  /// In en, this message translates to:
  /// **''**
  String get recapDaysUnit;

  /// recapAllCheckpoints
  ///
  /// In en, this message translates to:
  /// **'Every checkpoint reached!'**
  String get recapAllCheckpoints;

  /// recapToNextCheckpoint
  ///
  /// In en, this message translates to:
  /// **'{remaining} more to reach {next}'**
  String recapToNextCheckpoint(int remaining, int next);

  /// recapStreak
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get recapStreak;

  /// recapStreakStart
  ///
  /// In en, this message translates to:
  /// **'Read today to start'**
  String get recapStreakStart;

  /// recapLongestStreak
  ///
  /// In en, this message translates to:
  /// **'Best: {days} d'**
  String recapLongestStreak(int days);

  /// recapLastFourWeeks
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get recapLastFourWeeks;

  /// recapReadingDays
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 reading day} other{{days} reading days}}'**
  String recapReadingDays(int days);

  /// recapMonthTitle
  ///
  /// In en, this message translates to:
  /// **'{monthName} recap'**
  String recapMonthTitle(String monthName);

  /// recapFinishedThisMonth
  ///
  /// In en, this message translates to:
  /// **'finished this month'**
  String get recapFinishedThisMonth;

  /// recapGenreMix
  ///
  /// In en, this message translates to:
  /// **'Genre mix'**
  String get recapGenreMix;

  /// translationPromptFormat
  ///
  /// In en, this message translates to:
  /// **'Prompt format'**
  String get translationPromptFormat;

  /// translationPromptFormatHint
  ///
  /// In en, this message translates to:
  /// **'How requests are worded for this model. Dedicated translation models work best with the format they were trained on; Auto picks it from the model.'**
  String get translationPromptFormatHint;

  /// promptFormatAuto
  ///
  /// In en, this message translates to:
  /// **'Auto ({format})'**
  String promptFormatAuto(String format);

  /// promptFormatGeneral
  ///
  /// In en, this message translates to:
  /// **'General (Gemma and others)'**
  String get promptFormatGeneral;

  /// promptFormatHyMt
  ///
  /// In en, this message translates to:
  /// **'Hy-MT translation model'**
  String get promptFormatHyMt;

  /// promptFormatJaKo
  ///
  /// In en, this message translates to:
  /// **'Japanese→Korean dialogue model'**
  String get promptFormatJaKo;

  /// promptFormatKoreanOnly
  ///
  /// In en, this message translates to:
  /// **'This format translates into Korean only. For other languages the general format is used.'**
  String get promptFormatKoreanOnly;

  /// translationSomeFailed
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 paragraph could not be translated} other{{count} paragraphs could not be translated}}'**
  String translationSomeFailed(int count);

  /// translationReadyPlain
  ///
  /// In en, this message translates to:
  /// **'Translated on this device'**
  String get translationReadyPlain;

  /// translationNeedsRam
  ///
  /// In en, this message translates to:
  /// **'RAM {gb} GB or more'**
  String translationNeedsRam(int gb);

  /// translationFaster
  ///
  /// In en, this message translates to:
  /// **'faster'**
  String get translationFaster;

  /// translationChargingOnly
  ///
  /// In en, this message translates to:
  /// **'Only while charging'**
  String get translationChargingOnly;

  /// translationChargingOnlyHint
  ///
  /// In en, this message translates to:
  /// **'Waits for a charger, so the battery is never spent on it.'**
  String get translationChargingOnlyHint;

  /// translationDevice
  ///
  /// In en, this message translates to:
  /// **'Processor'**
  String get translationDevice;

  /// translationDeviceAuto
  ///
  /// In en, this message translates to:
  /// **'GPU first (faster)'**
  String get translationDeviceAuto;

  /// translationDeviceCpu
  ///
  /// In en, this message translates to:
  /// **'CPU (GPU left for the screen)'**
  String get translationDeviceCpu;

  /// translationDeviceHint
  ///
  /// In en, this message translates to:
  /// **'If scrolling stutters while translating, try the CPU: slower, but the screen keeps the GPU.'**
  String get translationDeviceHint;

  /// translationNoticeChannel
  ///
  /// In en, this message translates to:
  /// **'Background translation'**
  String get translationNoticeChannel;

  /// translationNoticeTitle
  ///
  /// In en, this message translates to:
  /// **'Translating library books'**
  String get translationNoticeTitle;

  /// translationNoticeProgress
  ///
  /// In en, this message translates to:
  /// **'{title} · {percent}%'**
  String translationNoticeProgress(String title, int percent);

  /// translationNoticeCount
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} paragraphs · book {book} of {books}'**
  String translationNoticeCount(int done, int total, int book, int books);

  /// translationNoticeStop
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get translationNoticeStop;

  /// translationNoticeDone
  ///
  /// In en, this message translates to:
  /// **'Library translation finished'**
  String get translationNoticeDone;

  /// translationNoticeDoneCount
  ///
  /// In en, this message translates to:
  /// **'Books translated: {count}'**
  String translationNoticeDoneCount(int count);

  /// translationWaitReading
  ///
  /// In en, this message translates to:
  /// **'Waiting while you read'**
  String get translationWaitReading;

  /// translationWaitAppClosed
  ///
  /// In en, this message translates to:
  /// **'Continues when the app is open'**
  String get translationWaitAppClosed;

  /// translationWaitWarm
  ///
  /// In en, this message translates to:
  /// **'Phone is warm, resting'**
  String get translationWaitWarm;

  /// translationWaitBattery
  ///
  /// In en, this message translates to:
  /// **'Battery low, paused until charging'**
  String get translationWaitBattery;

  /// translationWaitPowerSave
  ///
  /// In en, this message translates to:
  /// **'Battery saver is on, paused'**
  String get translationWaitPowerSave;

  /// translationWaitCharger
  ///
  /// In en, this message translates to:
  /// **'Waiting for a charger'**
  String get translationWaitCharger;

  /// readerWriting
  ///
  /// In en, this message translates to:
  /// **'Text direction'**
  String get readerWriting;

  /// readerWritingAuto
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get readerWritingAuto;

  /// readerWritingHorizontal
  ///
  /// In en, this message translates to:
  /// **'Across'**
  String get readerWritingHorizontal;

  /// readerWritingVertical
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get readerWritingVertical;

  /// readerLoadFailed
  ///
  /// In en, this message translates to:
  /// **'This book could not be shown.'**
  String get readerLoadFailed;

  /// readerOpenSimple
  ///
  /// In en, this message translates to:
  /// **'Open in the simple reader'**
  String get readerOpenSimple;

  /// ok
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// downloadPreparing
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get downloadPreparing;

  /// downloadStartedTitle
  ///
  /// In en, this message translates to:
  /// **'Download started'**
  String get downloadStartedTitle;

  /// downloadStartedBody
  ///
  /// In en, this message translates to:
  /// **'It joins your library when it finishes. The notification shows the progress.'**
  String get downloadStartedBody;

  /// downloadFastBadge
  ///
  /// In en, this message translates to:
  /// **'Fast download'**
  String get downloadFastBadge;

  /// downloadNotStartedTitle
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the download'**
  String get downloadNotStartedTitle;

  /// Update sheet title
  ///
  /// In en, this message translates to:
  /// **'A new version is out'**
  String get updateAvailableTitle;

  /// Update sheet title when the APK is downloaded
  ///
  /// In en, this message translates to:
  /// **'Update ready to install'**
  String get updateReadyTitle;

  /// Heading above the change list
  ///
  /// In en, this message translates to:
  /// **'What\'s changed'**
  String get updateChangesTitle;

  /// Shown when a release has no change lines
  ///
  /// In en, this message translates to:
  /// **'No change notes for this build.'**
  String get updateNoNotes;

  /// Progress before the size is known
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get updateDownloading;

  /// Error under the retry button
  ///
  /// In en, this message translates to:
  /// **'The update could not be downloaded.'**
  String get updateDownloadFailed;

  /// Primary button
  ///
  /// In en, this message translates to:
  /// **'Download and install'**
  String get updateDownloadInstall;

  /// Primary button with the APK size
  ///
  /// In en, this message translates to:
  /// **'Download and install · {size}'**
  String updateDownloadInstallSize(String size);

  /// Primary button when downloaded
  ///
  /// In en, this message translates to:
  /// **'Install now'**
  String get updateInstallNow;

  /// Dismiss the update for a day
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// Opens the releases page
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get updateViewOnGithub;

  /// Button on the update banner
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateAction;

  /// Settings switch
  ///
  /// In en, this message translates to:
  /// **'Download updates automatically'**
  String get autoDownloadUpdates;

  /// Settings switch subtitle
  ///
  /// In en, this message translates to:
  /// **'New builds are fetched over Wi-Fi, ready to install'**
  String get autoDownloadUpdatesHint;

  /// Settings tile and page title
  ///
  /// In en, this message translates to:
  /// **'Update history'**
  String get releaseHistoryTitle;

  /// Settings tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Every build released on GitHub'**
  String get releaseHistoryHint;

  /// Error state
  ///
  /// In en, this message translates to:
  /// **'The update history could not be loaded.'**
  String get releaseHistoryFailed;

  /// Badge on the newest release
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get releaseLatest;

  /// Badge on the running build
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get releaseInstalled;

  /// Home-screen widget with an empty library
  ///
  /// In en, this message translates to:
  /// **'Books you add to your library show up here'**
  String get widgetEmptyLibrary;

  /// Home-screen widget: the second book
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get widgetNextUp;

  /// Reader: the book glossary
  ///
  /// In en, this message translates to:
  /// **'Glossary'**
  String get glossaryTitle;

  /// Glossary sheet subtitle
  ///
  /// In en, this message translates to:
  /// **'Every translation writes these names and terms this way. Tap one to change it.'**
  String get glossaryHint;

  /// While the glossary is being made
  ///
  /// In en, this message translates to:
  /// **'Reading the book to make its glossary…'**
  String get glossaryMaking;

  /// Empty glossary
  ///
  /// In en, this message translates to:
  /// **'No glossary yet. It is made when you translate this book.'**
  String get glossaryEmpty;

  /// Remake the glossary (edits kept)
  ///
  /// In en, this message translates to:
  /// **'Make again'**
  String get glossaryRemake;

  /// Glossary kind
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get glossaryKindPerson;

  /// Glossary kind
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get glossaryKindPlace;

  /// Glossary kind
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get glossaryKindTerm;

  /// Glossary gender
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get glossaryGenderMale;

  /// Glossary gender
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get glossaryGenderFemale;

  /// Glossary gender
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get glossaryGenderUnknown;

  /// Glossary edit: the target form
  ///
  /// In en, this message translates to:
  /// **'Written as'**
  String get glossaryKorean;

  /// Home: Japanese light novels
  ///
  /// In en, this message translates to:
  /// **'Light novels'**
  String get japanLightNovels;

  /// Home: Japanese new literature (web novels published as books)
  ///
  /// In en, this message translates to:
  /// **'Web novels in print'**
  String get japanNewLiterature;

  /// Home: Japanese manga
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get japanManga;

  /// Settings/onboarding: the picked storage folder is not writable
  ///
  /// In en, this message translates to:
  /// **'Books can\'t be saved in that folder. Choose the app\'s folder, or one inside Download or Documents.'**
  String get storageNotWritable;

  /// Book page: translate this book first, to the end
  ///
  /// In en, this message translates to:
  /// **'Translate this whole book'**
  String get priorityTranslate;

  /// Book page: what the whole-book translation does
  ///
  /// In en, this message translates to:
  /// **'Before any other book and without resting until it\'s done, also with the screen off. It pauses only if the phone gets very hot.'**
  String get priorityTranslateHint;

  /// Book page / notification: this book is being translated first
  ///
  /// In en, this message translates to:
  /// **'Translating this book first'**
  String get priorityTranslating;

  /// Book page: the whole book is translated
  ///
  /// In en, this message translates to:
  /// **'Translated'**
  String get priorityTranslateDone;

  /// Book page: reading the book before translating
  ///
  /// In en, this message translates to:
  /// **'Getting ready…'**
  String get priorityTranslatePreparing;

  /// Book page: no translation model installed
  ///
  /// In en, this message translates to:
  /// **'Install a translation model first (Settings > On-device translation)'**
  String get priorityTranslateNoModel;

  /// Book page: paragraphs translated so far
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} paragraphs · {percent}%'**
  String priorityTranslateProgress(int done, int total, int percent);

  /// Notification: the book translated first is done
  ///
  /// In en, this message translates to:
  /// **'“{title}” is translated'**
  String translationNoticeBookDone(String title);

  /// Library book: hide its cover everywhere in the app
  ///
  /// In en, this message translates to:
  /// **'Hide cover'**
  String get coverHide;

  /// Library book: show its cover again
  ///
  /// In en, this message translates to:
  /// **'Show cover'**
  String get coverShow;

  /// Library book: what hiding the cover does
  ///
  /// In en, this message translates to:
  /// **'The library, the book page and the home-screen widgets show the title instead'**
  String get coverHideHint;

  /// translationEngine
  ///
  /// In en, this message translates to:
  /// **'Translation engine'**
  String get translationEngine;

  /// translationEngineDevice
  ///
  /// In en, this message translates to:
  /// **'On the device'**
  String get translationEngineDevice;

  /// translationEngineGemini
  ///
  /// In en, this message translates to:
  /// **'Gemini'**
  String get translationEngineGemini;

  /// translationEngineGeminiHint
  ///
  /// In en, this message translates to:
  /// **'Google Gemini translates over the internet: a book in minutes, better than the model on the phone.'**
  String get translationEngineGeminiHint;

  /// geminiKey
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get geminiKey;

  /// geminiKeyHint
  ///
  /// In en, this message translates to:
  /// **'Free from Google AI Studio (aistudio.google.com/apikey). Never in backups; with sync signed in it is shared with your other devices (Settings → Sync).'**
  String get geminiKeyHint;

  /// geminiKeySaved
  ///
  /// In en, this message translates to:
  /// **'Saved key {hint}'**
  String geminiKeySaved(String hint);

  /// geminiGetKey
  ///
  /// In en, this message translates to:
  /// **'Get a key'**
  String get geminiGetKey;

  /// geminiTest
  ///
  /// In en, this message translates to:
  /// **'Save and test'**
  String get geminiTest;

  /// geminiTestOk
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get geminiTestOk;

  /// geminiTestBadKey
  ///
  /// In en, this message translates to:
  /// **'The key doesn\'t work'**
  String get geminiTestBadKey;

  /// geminiTestFailed
  ///
  /// In en, this message translates to:
  /// **'Could not connect: {error}'**
  String geminiTestFailed(String error);

  /// geminiModel
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get geminiModel;

  /// geminiModelInfo
  ///
  /// In en, this message translates to:
  /// **'Free: about {rpd} requests a day · paid \${input} / \${output} per 1M tokens'**
  String geminiModelInfo(int rpd, String input, String output);

  /// geminiUsageTitle
  ///
  /// In en, this message translates to:
  /// **'Today\'s use'**
  String get geminiUsageTitle;

  /// geminiUsageResets
  ///
  /// In en, this message translates to:
  /// **'Resets at {time} (midnight US Pacific)'**
  String geminiUsageResets(String time);

  /// geminiUsageRequests
  ///
  /// In en, this message translates to:
  /// **'Requests {count} / {limit}'**
  String geminiUsageRequests(int count, int limit);

  /// geminiUsageRequestsEstimate
  ///
  /// In en, this message translates to:
  /// **'Requests {count} (free limit about {limit})'**
  String geminiUsageRequestsEstimate(int count, int limit);

  /// geminiUsageOther
  ///
  /// In en, this message translates to:
  /// **'{model}: {count} / {limit} requests today'**
  String geminiUsageOther(String model, int count, int limit);

  /// geminiUsageTokens
  ///
  /// In en, this message translates to:
  /// **'Tokens in {input} · out {output}'**
  String geminiUsageTokens(String input, String output);

  /// geminiUsageParagraphs
  ///
  /// In en, this message translates to:
  /// **'Paragraphs translated {count}'**
  String geminiUsageParagraphs(int count);

  /// geminiUsageBlocked
  ///
  /// In en, this message translates to:
  /// **'Blocked by filters {safety} · refused by policy {prohibited}'**
  String geminiUsageBlocked(int safety, int prohibited);

  /// geminiUsageOnDevice
  ///
  /// In en, this message translates to:
  /// **'Translated on the device instead {count}'**
  String geminiUsageOnDevice(int count);

  /// geminiTierFree
  ///
  /// In en, this message translates to:
  /// **'Free tier'**
  String get geminiTierFree;

  /// geminiTierPaid
  ///
  /// In en, this message translates to:
  /// **'Paid tier'**
  String get geminiTierPaid;

  /// geminiTierUnknown
  ///
  /// In en, this message translates to:
  /// **'Tier not known yet (shown once a limit is reached)'**
  String get geminiTierUnknown;

  /// geminiCost
  ///
  /// In en, this message translates to:
  /// **'At paid prices: {cost}'**
  String geminiCost(String cost);

  /// geminiExhausted
  ///
  /// In en, this message translates to:
  /// **'Today\'s quota is used up: the device translates until it resets.'**
  String get geminiExhausted;

  /// geminiSafety
  ///
  /// In en, this message translates to:
  /// **'Safety filters'**
  String get geminiSafety;

  /// geminiSafetyHint
  ///
  /// In en, this message translates to:
  /// **'For books rated 15+ or adult, leave these off. What Google always blocks (such as anything endangering children) stays blocked whatever is set; such paragraphs stay in the original.'**
  String get geminiSafetyHint;

  /// geminiHarmHarassment
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get geminiHarmHarassment;

  /// geminiHarmHate
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get geminiHarmHate;

  /// geminiHarmSexual
  ///
  /// In en, this message translates to:
  /// **'Sexual content'**
  String get geminiHarmSexual;

  /// geminiHarmDangerous
  ///
  /// In en, this message translates to:
  /// **'Dangerous content'**
  String get geminiHarmDangerous;

  /// geminiBlockOff
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get geminiBlockOff;

  /// geminiBlockOnlyHigh
  ///
  /// In en, this message translates to:
  /// **'High only'**
  String get geminiBlockOnlyHigh;

  /// geminiBlockMedium
  ///
  /// In en, this message translates to:
  /// **'Medium and above'**
  String get geminiBlockMedium;

  /// geminiBlockLow
  ///
  /// In en, this message translates to:
  /// **'Low and above'**
  String get geminiBlockLow;

  /// geminiDeviceFallback
  ///
  /// In en, this message translates to:
  /// **'Continue on the device when Gemini can\'t'**
  String get geminiDeviceFallback;

  /// geminiDeviceFallbackHint
  ///
  /// In en, this message translates to:
  /// **'Quota used up, a filter, no connection: those paragraphs only, with the model on the phone.'**
  String get geminiDeviceFallbackHint;

  /// geminiPolish
  ///
  /// In en, this message translates to:
  /// **'Smooth out stiff sentences'**
  String get geminiPolish;

  /// geminiPolishHint
  ///
  /// In en, this message translates to:
  /// **'Paragraphs that read word for word are sent to Gemini once more. More requests and tokens.'**
  String get geminiPolishHint;

  /// geminiConcurrency
  ///
  /// In en, this message translates to:
  /// **'Requests at once'**
  String get geminiConcurrency;

  /// geminiPrivacyNote
  ///
  /// In en, this message translates to:
  /// **'The book\'s text is sent to Google. On the free tier Google may use it to improve its products; on the paid tier it does not.'**
  String get geminiPrivacyNote;

  /// geminiThinking
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get geminiThinking;

  /// geminiThinkingSpeed
  ///
  /// In en, this message translates to:
  /// **'Speed first'**
  String get geminiThinkingSpeed;

  /// geminiThinkingBalanced
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get geminiThinkingBalanced;

  /// geminiThinkingQuality
  ///
  /// In en, this message translates to:
  /// **'Quality first'**
  String get geminiThinkingQuality;

  /// geminiThinkingHint
  ///
  /// In en, this message translates to:
  /// **'The more the model thinks before answering, the better it handles nuance, and the longer and costlier each request (thinking is billed as output).'**
  String get geminiThinkingHint;

  /// translationClearBook
  ///
  /// In en, this message translates to:
  /// **'Delete this book\'s translations'**
  String get translationClearBook;

  /// translationClearBookConfirm
  ///
  /// In en, this message translates to:
  /// **'Every saved translation of this book is deleted. Reading it or “Translate this whole book” translates it again.'**
  String get translationClearBookConfirm;

  /// translationClearBookDone
  ///
  /// In en, this message translates to:
  /// **'Translations deleted'**
  String get translationClearBookDone;

  /// translationExport
  ///
  /// In en, this message translates to:
  /// **'Export translated EPUB'**
  String get translationExport;

  /// translationExportNone
  ///
  /// In en, this message translates to:
  /// **'Nothing of this book is translated yet'**
  String get translationExportNone;

  /// translationExportDone
  ///
  /// In en, this message translates to:
  /// **'EPUB made with {translated} of {total} paragraphs translated'**
  String translationExportDone(int translated, int total);

  /// translationExportFailed
  ///
  /// In en, this message translates to:
  /// **'This book could not be exported'**
  String get translationExportFailed;

  /// studyTitle
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get studyTitle;

  /// studyTranslationLayout
  ///
  /// In en, this message translates to:
  /// **'Translation shows'**
  String get studyTranslationLayout;

  /// studyLayoutReplace
  ///
  /// In en, this message translates to:
  /// **'In place'**
  String get studyLayoutReplace;

  /// studyLayoutBelow
  ///
  /// In en, this message translates to:
  /// **'Below'**
  String get studyLayoutBelow;

  /// studyLayoutHidden
  ///
  /// In en, this message translates to:
  /// **'Tap to see'**
  String get studyLayoutHidden;

  /// studyLayoutHint
  ///
  /// In en, this message translates to:
  /// **'Below and tap-to-see keep the book in its own language, with the translation under each paragraph.'**
  String get studyLayoutHint;

  /// studyFurigana
  ///
  /// In en, this message translates to:
  /// **'Furigana'**
  String get studyFurigana;

  /// studyFuriganaOff
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get studyFuriganaOff;

  /// studyFuriganaHard
  ///
  /// In en, this message translates to:
  /// **'Above my level'**
  String get studyFuriganaHard;

  /// studyFuriganaAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studyFuriganaAll;

  /// studyLevel
  ///
  /// In en, this message translates to:
  /// **'My level'**
  String get studyLevel;

  /// studyWordTap
  ///
  /// In en, this message translates to:
  /// **'Tap a word for its meaning'**
  String get studyWordTap;

  /// studyWordTapHint
  ///
  /// In en, this message translates to:
  /// **'The page edges still turn pages.'**
  String get studyWordTapHint;

  /// studyTools
  ///
  /// In en, this message translates to:
  /// **'Word tools'**
  String get studyTools;

  /// studyToolsDownload
  ///
  /// In en, this message translates to:
  /// **'Download ({size})'**
  String studyToolsDownload(String size);

  /// studyToolsWhy
  ///
  /// In en, this message translates to:
  /// **'Furigana, word taps and a book\'s difficulty need a Japanese word dictionary (kuromoji), downloaded once.'**
  String get studyToolsWhy;

  /// studyToolsDownloading
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String studyToolsDownloading(int percent);

  /// studyToolsFailed
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get studyToolsFailed;

  /// studyToolsReady
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get studyToolsReady;

  /// studyDifficulty
  ///
  /// In en, this message translates to:
  /// **'This book\'s difficulty'**
  String get studyDifficulty;

  /// studyWordBook
  ///
  /// In en, this message translates to:
  /// **'Word book'**
  String get studyWordBook;

  /// studySelectHint
  ///
  /// In en, this message translates to:
  /// **'Long-press text to see a word\'s meaning or have a sentence explained.'**
  String get studySelectHint;

  /// studyMeaning
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get studyMeaning;

  /// studyExplain
  ///
  /// In en, this message translates to:
  /// **'Explain'**
  String get studyExplain;

  /// studyAddWord
  ///
  /// In en, this message translates to:
  /// **'Add to word book'**
  String get studyAddWord;

  /// studyWordAdded
  ///
  /// In en, this message translates to:
  /// **'In word book'**
  String get studyWordAdded;

  /// studyLookingUp
  ///
  /// In en, this message translates to:
  /// **'Looking it up…'**
  String get studyLookingUp;

  /// studyExplaining
  ///
  /// In en, this message translates to:
  /// **'Explaining…'**
  String get studyExplaining;

  /// studyNoEngine
  ///
  /// In en, this message translates to:
  /// **'Set up translation (a model on the phone or Gemini) to look words up.'**
  String get studyNoEngine;

  /// studyNoAnswer
  ///
  /// In en, this message translates to:
  /// **'No answer came.'**
  String get studyNoAnswer;

  /// studyOtherMeanings
  ///
  /// In en, this message translates to:
  /// **'Also'**
  String get studyOtherMeanings;

  /// studyKanji
  ///
  /// In en, this message translates to:
  /// **'Kanji'**
  String get studyKanji;

  /// studyNotOnList
  ///
  /// In en, this message translates to:
  /// **'Not on JLPT lists'**
  String get studyNotOnList;

  /// studySentence
  ///
  /// In en, this message translates to:
  /// **'Sentence'**
  String get studySentence;

  /// studyTranslation
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get studyTranslation;

  /// studyWords
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get studyWords;

  /// studyGrammar
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get studyGrammar;

  /// studyNuance
  ///
  /// In en, this message translates to:
  /// **'Nuance'**
  String get studyNuance;

  /// studyAnalyzing
  ///
  /// In en, this message translates to:
  /// **'Reading the book… {percent}%'**
  String studyAnalyzing(int percent);

  /// studyAnalysisFailed
  ///
  /// In en, this message translates to:
  /// **'The book could not be read'**
  String get studyAnalysisFailed;

  /// studyLevelShare
  ///
  /// In en, this message translates to:
  /// **'Words by JLPT level'**
  String get studyLevelShare;

  /// studyHarderShare
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the listed words are harder than {level}'**
  String studyHarderShare(int percent, String level);

  /// studyFrequentHard
  ///
  /// In en, this message translates to:
  /// **'Frequent words above your level'**
  String get studyFrequentHard;

  /// studyTimes
  ///
  /// In en, this message translates to:
  /// **'{count}×'**
  String studyTimes(int count);

  /// studyAddAll
  ///
  /// In en, this message translates to:
  /// **'Add {count} to word book'**
  String studyAddAll(int count);

  /// studyAddedCount
  ///
  /// In en, this message translates to:
  /// **'Added {count} words'**
  String studyAddedCount(int count);

  /// studyToday
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get studyToday;

  /// studyStreak
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak'**
  String studyStreak(int days);

  /// studyLookedUp
  ///
  /// In en, this message translates to:
  /// **'{count} looked up'**
  String studyLookedUp(int count);

  /// studyExplainedCount
  ///
  /// In en, this message translates to:
  /// **'{count} explained'**
  String studyExplainedCount(int count);

  /// studyReviewedCount
  ///
  /// In en, this message translates to:
  /// **'{count} reviewed'**
  String studyReviewedCount(int count);

  /// studyCharsRead
  ///
  /// In en, this message translates to:
  /// **'{count} characters in the original'**
  String studyCharsRead(int count);

  /// studyDue
  ///
  /// In en, this message translates to:
  /// **'{count} due'**
  String studyDue(int count);

  /// studyStartReview
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get studyStartReview;

  /// studyNothingDue
  ///
  /// In en, this message translates to:
  /// **'Nothing to review now'**
  String get studyNothingDue;

  /// studyEmpty
  ///
  /// In en, this message translates to:
  /// **'Words you add while reading show here.'**
  String get studyEmpty;

  /// studyExportAnki
  ///
  /// In en, this message translates to:
  /// **'Export for Anki'**
  String get studyExportAnki;

  /// studyShowAnswer
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get studyShowAnswer;

  /// studyAgain
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get studyAgain;

  /// studyHard
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get studyHard;

  /// studyGood
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get studyGood;

  /// studyEasy
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get studyEasy;

  /// studyReviewDone
  ///
  /// In en, this message translates to:
  /// **'Done for now'**
  String get studyReviewDone;

  /// studyDueNow
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get studyDueNow;

  /// studyNew
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get studyNew;

  /// studyMinutes
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String studyMinutes(int count);

  /// studyDays
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String studyDays(int count);

  /// studyTotalWords
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String studyTotalWords(int count);

  /// Settings: heading of the sync section
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// Settings: what sync shares and with what
  ///
  /// In en, this message translates to:
  /// **'Your books, reading positions, translations and glossaries, shared between this app and the LightLib web (your own Supabase project).'**
  String get syncHint;

  /// Settings: button that signs in for sync
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get syncSignIn;

  /// Settings: button that signs out of sync
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get syncSignOut;

  /// Settings, sync: button and dialog title that make a one-time code linking the e-ink reader app to this account
  ///
  /// In en, this message translates to:
  /// **'Link an e-ink reader'**
  String get syncLinkDevice;

  /// Under the code in the link dialog
  ///
  /// In en, this message translates to:
  /// **'Enter this code in LightLib E-ink within 10 minutes. It works once, and that device then stays signed in to this account.'**
  String get syncLinkDeviceCode;

  /// When no link code could be made
  ///
  /// In en, this message translates to:
  /// **'Could not make a code: {error}'**
  String syncLinkDeviceFailed(String error);

  /// Settings: the account sync uses
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String syncSignedInAs(String email);

  /// Button and tooltip that runs a sync now
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// Shown while a sync runs
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncRunning;

  /// Settings: switch for automatic sync
  ///
  /// In en, this message translates to:
  /// **'Sync automatically'**
  String get syncAuto;

  /// Settings: when automatic sync runs
  ///
  /// In en, this message translates to:
  /// **'When the app opens, when you come back to it and after reading.'**
  String get syncAutoHint;

  /// Settings: when the last sync ran and what it moved
  ///
  /// In en, this message translates to:
  /// **'Last sync {time}: {summary}'**
  String syncLast(String time, String summary);

  /// Settings: books not uploaded because the storage is full
  ///
  /// In en, this message translates to:
  /// **'{count} books were not uploaded: the storage is full.'**
  String syncNoSpace(int count);

  /// Settings: the last sync failed
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String syncFailed(String error);

  /// Settings: sync could not start on this device
  ///
  /// In en, this message translates to:
  /// **'Sync is not available right now.'**
  String get syncUnavailable;

  /// Web library: button that adds EPUB files
  ///
  /// In en, this message translates to:
  /// **'Add EPUB'**
  String get webAddBooks;

  /// Web library: shown when it has no books
  ///
  /// In en, this message translates to:
  /// **'No books yet. Add EPUB files, or sign in to bring your library from the phone.'**
  String get webLibraryEmpty;

  /// Web library: how many books were added
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String webAdded(int count);

  /// Web library: menu item and dialog title to delete a book
  ///
  /// In en, this message translates to:
  /// **'Delete book'**
  String get webDeleteBook;

  /// Web library: confirmation before deleting a book
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”? With sync on, it is deleted on your other devices too.'**
  String webDeleteConfirm(String title);

  /// Web library: dialog cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get webCancel;

  /// Web library: dialog delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get webDelete;

  /// Settings: books missing all at once were not deleted elsewhere
  ///
  /// In en, this message translates to:
  /// **'{count} books went missing here at once, so they were not deleted on your other devices.'**
  String syncDeletesHeld(int count);

  /// Notification title while syncing
  ///
  /// In en, this message translates to:
  /// **'LightLib sync'**
  String get syncNotifyTitle;

  /// Sync step: looking for changes
  ///
  /// In en, this message translates to:
  /// **'Checking what changed…'**
  String get syncStageChecking;

  /// Sync step: book files going up
  ///
  /// In en, this message translates to:
  /// **'Uploading books {done}/{total}'**
  String syncStageUploading(int done, int total);

  /// Sync step: book files coming down
  ///
  /// In en, this message translates to:
  /// **'Downloading books {done}/{total}'**
  String syncStageDownloading(int done, int total);

  /// Sync step: translations being merged
  ///
  /// In en, this message translates to:
  /// **'Translations {done}/{total}'**
  String syncStageTranslations(int done, int total);

  /// What a sync sent (up) and received (down)
  ///
  /// In en, this message translates to:
  /// **'Books ↑{up} ↓{down} · positions ↑{positionsUp} ↓{positionsDown} · translations ↑{translationsUp} ↓{translationsDown} · glossaries ↑{glossariesUp} ↓{glossariesDown}'**
  String syncSummary(
      int up,
      int down,
      int positionsUp,
      int positionsDown,
      int translationsUp,
      int translationsDown,
      int glossariesUp,
      int glossariesDown);

  /// How many things a sync run could not finish, after its summary
  ///
  /// In en, this message translates to:
  /// **'{count} not finished'**
  String syncUnfinished(int count);

  /// A sync run that only the network connection stopped
  ///
  /// In en, this message translates to:
  /// **'The connection dropped before sync was done. It goes on from there next time.'**
  String get syncNetworkLost;

  /// A sync that found nothing to move
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date.'**
  String get syncUpToDate;

  /// Notification title when a sync ends
  ///
  /// In en, this message translates to:
  /// **'Sync complete'**
  String get syncDoneTitle;

  /// Reader: translations shown without an engine to make more
  ///
  /// In en, this message translates to:
  /// **'Showing the translations saved so far. To translate the rest, set up a translation engine.'**
  String get translationSavedOnly;

  /// webFilterAll
  ///
  /// In en, this message translates to:
  /// **'All books'**
  String get webFilterAll;

  /// webFilterReading
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get webFilterReading;

  /// webFilterDownloaded
  ///
  /// In en, this message translates to:
  /// **'On this browser'**
  String get webFilterDownloaded;

  /// webFilterFinished
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get webFilterFinished;

  /// webSearchHint
  ///
  /// In en, this message translates to:
  /// **'Search title or author'**
  String get webSearchHint;

  /// webSort
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get webSort;

  /// webSortRecent
  ///
  /// In en, this message translates to:
  /// **'Recently read'**
  String get webSortRecent;

  /// webSortTitle
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get webSortTitle;

  /// webSortAuthor
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get webSortAuthor;

  /// webSortAdded
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get webSortAdded;

  /// webContinue
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get webContinue;

  /// webRead
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get webRead;

  /// webBookCount
  ///
  /// In en, this message translates to:
  /// **'{count} books'**
  String webBookCount(int count);

  /// webNoMatches
  ///
  /// In en, this message translates to:
  /// **'No books match.'**
  String get webNoMatches;

  /// webDropHere
  ///
  /// In en, this message translates to:
  /// **'Drop EPUB files to add them'**
  String get webDropHere;

  /// webOnAccount
  ///
  /// In en, this message translates to:
  /// **'In your account'**
  String get webOnAccount;

  /// webNotStarted
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get webNotStarted;

  /// webPercentRead
  ///
  /// In en, this message translates to:
  /// **'{percent}% read'**
  String webPercentRead(int percent);

  /// webTranslated
  ///
  /// In en, this message translates to:
  /// **'{count} paragraphs translated ({language})'**
  String webTranslated(int count, String language);

  /// webNoDescription
  ///
  /// In en, this message translates to:
  /// **'No description.'**
  String get webNoDescription;

  /// webRemoveCopy
  ///
  /// In en, this message translates to:
  /// **'Remove from this browser'**
  String get webRemoveCopy;

  /// webRemoveCopyDone
  ///
  /// In en, this message translates to:
  /// **'Removed from this browser. It stays in your account.'**
  String get webRemoveCopyDone;

  /// webRemoveCopyNotYet
  ///
  /// In en, this message translates to:
  /// **'Not in your account yet - sync first.'**
  String get webRemoveCopyNotYet;

  /// webDeleteEverywhere
  ///
  /// In en, this message translates to:
  /// **'Delete from library'**
  String get webDeleteEverywhere;

  /// webDeleteEverywhereConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}” from your library? It is removed from every device.'**
  String webDeleteEverywhereConfirm(String title);

  /// webLoadingBook
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get webLoadingBook;

  /// webDownloadingBook
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get webDownloadingBook;

  /// webOpeningBook
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get webOpeningBook;

  /// webLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load this book.'**
  String get webLoadFailed;

  /// webRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get webRetry;

  /// webClose
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get webClose;

  /// webSignInHint
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your phone\'s library here.'**
  String get webSignInHint;

  /// webSyncedAt
  ///
  /// In en, this message translates to:
  /// **'Synced {time}'**
  String webSyncedAt(String time);

  /// webStorage
  ///
  /// In en, this message translates to:
  /// **'Storage on this browser'**
  String get webStorage;

  /// webStorageUsed
  ///
  /// In en, this message translates to:
  /// **'{size} used · {count} books kept here'**
  String webStorageUsed(String size, int count);

  /// webStorageFree
  ///
  /// In en, this message translates to:
  /// **'Remove downloaded books'**
  String get webStorageFree;

  /// webStorageFreeHint
  ///
  /// In en, this message translates to:
  /// **'Books stay in your account and download again when opened.'**
  String get webStorageFreeHint;

  /// webStorageFreed
  ///
  /// In en, this message translates to:
  /// **'{count} removed from this browser'**
  String webStorageFreed(int count);

  /// webSectionTranslation
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get webSectionTranslation;

  /// webMore
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get webMore;

  /// syncGeminiKey
  ///
  /// In en, this message translates to:
  /// **'Share the Gemini key'**
  String get syncGeminiKey;

  /// syncGeminiKeyHint
  ///
  /// In en, this message translates to:
  /// **'Your other devices use the same key. Off: kept on this device and removed from your project.'**
  String get syncGeminiKeyHint;

  /// searchHint
  ///
  /// In en, this message translates to:
  /// **'Title or author (Korean works too)'**
  String get searchHint;

  /// searchEmptyField
  ///
  /// In en, this message translates to:
  /// **'Type something to search for'**
  String get searchEmptyField;

  /// searchFilters
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFilters;

  /// filterLanguage
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get filterLanguage;

  /// filterFormat
  ///
  /// In en, this message translates to:
  /// **'File type'**
  String get filterFormat;

  /// filterSort
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get filterSort;

  /// filterType
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get filterType;

  /// filterYear
  ///
  /// In en, this message translates to:
  /// **'Year published'**
  String get filterYear;

  /// filterAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// filterOther
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get filterOther;

  /// filterReset
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filterReset;

  /// filterDone
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get filterDone;

  /// languageJapanese
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get languageJapanese;

  /// languageKorean
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get languageKorean;

  /// languageEnglish
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// languageChinese
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get languageChinese;

  /// sortRelevant
  ///
  /// In en, this message translates to:
  /// **'Most relevant'**
  String get sortRelevant;

  /// sortNewest
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// sortOldest
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortOldest;

  /// sortLargest
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get sortLargest;

  /// sortSmallest
  ///
  /// In en, this message translates to:
  /// **'Smallest'**
  String get sortSmallest;

  /// typeAnyBook
  ///
  /// In en, this message translates to:
  /// **'Any book'**
  String get typeAnyBook;

  /// typeUnknownBook
  ///
  /// In en, this message translates to:
  /// **'Unclassified'**
  String get typeUnknownBook;

  /// typeFiction
  ///
  /// In en, this message translates to:
  /// **'Fiction'**
  String get typeFiction;

  /// typeNonfiction
  ///
  /// In en, this message translates to:
  /// **'Non-fiction'**
  String get typeNonfiction;

  /// typeComic
  ///
  /// In en, this message translates to:
  /// **'Comics'**
  String get typeComic;

  /// typeMagazine
  ///
  /// In en, this message translates to:
  /// **'Magazines'**
  String get typeMagazine;

  /// typeStandards
  ///
  /// In en, this message translates to:
  /// **'Standards'**
  String get typeStandards;

  /// typeArticle
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get typeArticle;

  /// yearBefore1980
  ///
  /// In en, this message translates to:
  /// **'Before 1980'**
  String get yearBefore1980;

  /// searchStoreTitles
  ///
  /// In en, this message translates to:
  /// **'Titles on BOOK☆WALKER'**
  String get searchStoreTitles;

  /// searchSuggestions
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get searchSuggestions;

  /// findOriginalTitle
  ///
  /// In en, this message translates to:
  /// **'Find the Japanese title'**
  String get findOriginalTitle;

  /// originalTitleSearching
  ///
  /// In en, this message translates to:
  /// **'Looking for the Japanese title…'**
  String get originalTitleSearching;

  /// originalTitleNone
  ///
  /// In en, this message translates to:
  /// **'No Japanese title found'**
  String get originalTitleNone;

  /// originalTitleNoEngine
  ///
  /// In en, this message translates to:
  /// **'Set up translation (a model on the phone or Gemini) to find Japanese titles'**
  String get originalTitleNoEngine;

  /// automaticSource
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automaticSource;

  /// viewSeries
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get viewSeries;

  /// viewFiles
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get viewFiles;

  /// resultFileCount
  ///
  /// In en, this message translates to:
  /// **'{count} files'**
  String resultFileCount(int count);

  /// otherResults
  ///
  /// In en, this message translates to:
  /// **'Other results'**
  String get otherResults;

  /// nextPageFailed
  ///
  /// In en, this message translates to:
  /// **'The next page could not be loaded'**
  String get nextPageFailed;

  /// noResultsHint
  ///
  /// In en, this message translates to:
  /// **'Try the Japanese title, fewer words, or another source above.'**
  String get noResultsHint;

  /// seriesVolumes
  ///
  /// In en, this message translates to:
  /// **'{count} volumes'**
  String seriesVolumes(int count);

  /// seriesOthers
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String seriesOthers(int count);

  /// volumeNumber
  ///
  /// In en, this message translates to:
  /// **'Volume {number}'**
  String volumeNumber(String number);

  /// zlibAccountTitle
  ///
  /// In en, this message translates to:
  /// **'Z-Library account'**
  String get zlibAccountTitle;

  /// zlibAccountSubtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to download with your account\'s limit'**
  String get zlibAccountSubtitle;

  /// zlibAccountSignedIn
  ///
  /// In en, this message translates to:
  /// **'Signed in: {name}'**
  String zlibAccountSignedIn(String name);

  /// zlibAccountWhy
  ///
  /// In en, this message translates to:
  /// **'Without an account Z-Library allows a few downloads a day per network. Signed in, books are asked for as your account, with its own limit. Your password is not kept: only the session Z-Library gives, on this device.'**
  String get zlibAccountWhy;

  /// zlibEmail
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get zlibEmail;

  /// zlibPassword
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get zlibPassword;

  /// zlibSignIn
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get zlibSignIn;

  /// zlibSigningIn
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get zlibSigningIn;

  /// zlibSignInBrowser
  ///
  /// In en, this message translates to:
  /// **'Sign in in the browser instead'**
  String get zlibSignInBrowser;

  /// zlibSignOut
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get zlibSignOut;

  /// zlibSignInFailed
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Check the connection, or sign in in the browser.'**
  String get zlibSignInFailed;

  /// zlibLimits
  ///
  /// In en, this message translates to:
  /// **'{today} of {limit} downloads used today'**
  String zlibLimits(int today, int limit);

  /// zlibLimitsUnknown
  ///
  /// In en, this message translates to:
  /// **'Today\'s downloads could not be read'**
  String get zlibLimitsUnknown;

  /// zlibSessionExpired
  ///
  /// In en, this message translates to:
  /// **'Z-Library no longer accepts this session. Sign out and in again.'**
  String get zlibSessionExpired;

  /// zlibBrowserHint
  ///
  /// In en, this message translates to:
  /// **'Sign in on this page; it closes once you are in.'**
  String get zlibBrowserHint;

  /// Settings: books whose file this app may not open were left out of sync
  ///
  /// In en, this message translates to:
  /// **'{count} books could not be opened and were left out of sync: {names}. Their files were not made by this app (another app or an earlier install put them there). Download them again, or add them with Import EPUB / PDF.'**
  String syncUnreadable(int count, String names);

  /// Settings: delete the held-back books on the account too
  ///
  /// In en, this message translates to:
  /// **'Delete on the account too'**
  String get syncHeldDelete;

  /// Settings: fetch the held-back books to this device again
  ///
  /// In en, this message translates to:
  /// **'Bring them back here'**
  String get syncHeldFetch;

  /// Settings: confirm deleting the held-back books everywhere
  ///
  /// In en, this message translates to:
  /// **'{count} books will be deleted from the account and from your other devices. This cannot be undone.'**
  String syncHeldDeleteConfirm(int count);

  /// translationEngineClaude
  ///
  /// In en, this message translates to:
  /// **'Claude'**
  String get translationEngineClaude;

  /// translationEngineClaudeHint
  ///
  /// In en, this message translates to:
  /// **'Anthropic\'s Claude translates over the internet with your own API key. It is paid: what a book uses comes off the account\'s credit.'**
  String get translationEngineClaudeHint;

  /// claudeKeyHint
  ///
  /// In en, this message translates to:
  /// **'Made in the Claude Console (platform.claude.com). Not in backups; signed in to sync, it is shared with your other devices (Settings → Sync turns that off).'**
  String get claudeKeyHint;

  /// claudeWorkspace
  ///
  /// In en, this message translates to:
  /// **'Workspace ID (optional)'**
  String get claudeWorkspace;

  /// claudeWorkspaceHint
  ///
  /// In en, this message translates to:
  /// **'Only for a key that is not tied to one workspace (wrkspc_…). Leave empty otherwise.'**
  String get claudeWorkspaceHint;

  /// claudeModelInfo
  ///
  /// In en, this message translates to:
  /// **'Per million tokens: \${input} in / \${output} out'**
  String claudeModelInfo(String input, String output);

  /// claudeThinkingHint
  ///
  /// In en, this message translates to:
  /// **'Speed first answers without thinking (Opus and Sonnet 5.6 always think a little). The more it thinks, the better the nuance, the longer each request and the higher the cost (thinking tokens are billed as output).'**
  String get claudeThinkingHint;

  /// claudeUsageRequests
  ///
  /// In en, this message translates to:
  /// **'Requests {count}'**
  String claudeUsageRequests(int count);

  /// claudeUsageRefused
  ///
  /// In en, this message translates to:
  /// **'Paragraphs declined {count}'**
  String claudeUsageRefused(int count);

  /// claudeCostToday
  ///
  /// In en, this message translates to:
  /// **'Cost today about {cost}'**
  String claudeCostToday(String cost);

  /// claudeUsageOther
  ///
  /// In en, this message translates to:
  /// **'{model}: {count} requests today, about {cost}'**
  String claudeUsageOther(String model, int count, String cost);

  /// claudeExhausted
  ///
  /// In en, this message translates to:
  /// **'The account\'s credit is used up. Add credit in the Claude Console, then check the key again.'**
  String get claudeExhausted;

  /// claudeTestBadKey
  ///
  /// In en, this message translates to:
  /// **'The key does not work: {error}'**
  String claudeTestBadKey(String error);

  /// claudePolishHint
  ///
  /// In en, this message translates to:
  /// **'Only paragraphs that read word for word are sent to Claude once more to be smoothed. Costs a few more requests and tokens.'**
  String get claudePolishHint;

  /// claudeDeviceFallbackHint
  ///
  /// In en, this message translates to:
  /// **'When the connection fails, the credit runs out or Claude declines a request, the model on this device translates those paragraphs.'**
  String get claudeDeviceFallbackHint;

  /// claudePrivacyNote
  ///
  /// In en, this message translates to:
  /// **'The book\'s text is sent to Anthropic\'s API. What is used is charged to the account the key belongs to.'**
  String get claudePrivacyNote;

  /// librarySelected
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String librarySelected(int count);

  /// librarySelectionTags
  ///
  /// In en, this message translates to:
  /// **'Tags and genre'**
  String get librarySelectionTags;

  /// seriesGroup
  ///
  /// In en, this message translates to:
  /// **'Group as a series'**
  String get seriesGroup;

  /// seriesUngroup
  ///
  /// In en, this message translates to:
  /// **'Take out of the series'**
  String get seriesUngroup;

  /// seriesName
  ///
  /// In en, this message translates to:
  /// **'Series name'**
  String get seriesName;

  /// seriesNameHint
  ///
  /// In en, this message translates to:
  /// **'Books given the name of a series that exists join that series. The volumes of a series share the names their glossaries settled.'**
  String get seriesNameHint;

  /// seriesSection
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get seriesSection;

  /// seriesGrouped
  ///
  /// In en, this message translates to:
  /// **'{count} books grouped as “{name}”'**
  String seriesGrouped(int count, String name);

  /// seriesUngrouped
  ///
  /// In en, this message translates to:
  /// **'{count} books taken out of their series'**
  String seriesUngrouped(int count);

  /// seriesGlossaryShare
  ///
  /// In en, this message translates to:
  /// **'Share glossaries within a series'**
  String get seriesGlossaryShare;

  /// seriesGlossaryShareHint
  ///
  /// In en, this message translates to:
  /// **'A new volume\'s glossary takes the names the series\' other volumes settled, and a name you correct in one volume is corrected in the others. Off: each volume keeps its own.'**
  String get seriesGlossaryShareHint;

  /// syncClaudeKey
  ///
  /// In en, this message translates to:
  /// **'Share the Claude key'**
  String get syncClaudeKey;

  /// syncClaudeKeyHint
  ///
  /// In en, this message translates to:
  /// **'Your other devices use the same key and workspace. Off: kept on this device and removed from your project.'**
  String get syncClaudeKeyHint;

  /// glossaryRedone
  ///
  /// In en, this message translates to:
  /// **'{count} paragraphs will be translated again'**
  String glossaryRedone(int count);

  /// webSelect
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get webSelect;

  /// seriesRename
  ///
  /// In en, this message translates to:
  /// **'Rename series'**
  String get seriesRename;

  /// seriesDissolve
  ///
  /// In en, this message translates to:
  /// **'Ungroup series'**
  String get seriesDissolve;

  /// webTranslateWholeHint
  ///
  /// In en, this message translates to:
  /// **'Translates to the end while this tab is open, also while you read.'**
  String get webTranslateWholeHint;

  /// webTranslateNoEngine
  ///
  /// In en, this message translates to:
  /// **'Add a Gemini or Claude key in Settings to translate.'**
  String get webTranslateNoEngine;

  /// webTranslateStopped
  ///
  /// In en, this message translates to:
  /// **'Translation stopped: {reason}'**
  String webTranslateStopped(String reason);

  /// redoTranslating
  ///
  /// In en, this message translates to:
  /// **'Translating again with the corrected term'**
  String get redoTranslating;

  /// glossaryRedoScope
  ///
  /// In en, this message translates to:
  /// **'Translate again the paragraphs with this word'**
  String get glossaryRedoScope;

  /// glossaryRedoNone
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get glossaryRedoNone;

  /// glossaryRedoBook
  ///
  /// In en, this message translates to:
  /// **'This book'**
  String get glossaryRedoBook;

  /// glossaryRedoSeries
  ///
  /// In en, this message translates to:
  /// **'Whole series'**
  String get glossaryRedoSeries;

  /// glossaryRedoScopeHint
  ///
  /// In en, this message translates to:
  /// **'Only those paragraphs, now and to the end, without opening the book. What is not translated yet is left alone.'**
  String get glossaryRedoScopeHint;

  /// glossaryRedoProgress
  ///
  /// In en, this message translates to:
  /// **'Translating again · {done}/{total} paragraphs'**
  String glossaryRedoProgress(int done, int total);

  /// glossaryRedoWaiting
  ///
  /// In en, this message translates to:
  /// **'Waiting to translate again'**
  String get glossaryRedoWaiting;

  /// glossaryRedoNothing
  ///
  /// In en, this message translates to:
  /// **'Nothing to translate again: no translated paragraph has this word.'**
  String get glossaryRedoNothing;

  /// glossarySeriesTitle
  ///
  /// In en, this message translates to:
  /// **'{name} glossary'**
  String glossarySeriesTitle(String name);

  /// webGlossaryNoBooks
  ///
  /// In en, this message translates to:
  /// **'No volume of this series is in this browser yet. Open one first.'**
  String get webGlossaryNoBooks;

  /// bookMarkFinished
  ///
  /// In en, this message translates to:
  /// **'Mark as finished'**
  String get bookMarkFinished;

  /// bookMarkUnfinished
  ///
  /// In en, this message translates to:
  /// **'Mark as not finished'**
  String get bookMarkUnfinished;

  /// bookReadAgain
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get bookReadAgain;

  /// bookContinueFrom
  ///
  /// In en, this message translates to:
  /// **'Continue from {percent}%'**
  String bookContinueFrom(int percent);

  /// bookReadToday
  ///
  /// In en, this message translates to:
  /// **'Read today'**
  String get bookReadToday;

  /// bookReadYesterday
  ///
  /// In en, this message translates to:
  /// **'Read yesterday'**
  String get bookReadYesterday;

  /// bookReadDaysAgo
  ///
  /// In en, this message translates to:
  /// **'Read {days} days ago'**
  String bookReadDaysAgo(int days);

  /// bookFinishedOn
  ///
  /// In en, this message translates to:
  /// **'Finished {date}'**
  String bookFinishedOn(String date);

  /// bookAbout
  ///
  /// In en, this message translates to:
  /// **'About this book'**
  String get bookAbout;

  /// bookNoDescription
  ///
  /// In en, this message translates to:
  /// **'No description.'**
  String get bookNoDescription;

  /// bookMore
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get bookMore;

  /// bookShare
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get bookShare;

  /// bookOpeningAt
  ///
  /// In en, this message translates to:
  /// **'Opening at {percent}%…'**
  String bookOpeningAt(int percent);

  /// bookOpening
  ///
  /// In en, this message translates to:
  /// **'Opening the book…'**
  String get bookOpening;

  /// libraryNowReading
  ///
  /// In en, this message translates to:
  /// **'Reading now'**
  String get libraryNowReading;

  /// libraryAlsoReading
  ///
  /// In en, this message translates to:
  /// **'Also reading'**
  String get libraryAlsoReading;

  /// libraryBackToOverview
  ///
  /// In en, this message translates to:
  /// **'Back to the overview'**
  String get libraryBackToOverview;

  /// bookFinishedToast
  ///
  /// In en, this message translates to:
  /// **'Finished! Marked as read.'**
  String get bookFinishedToast;

  /// readerTwoPages
  ///
  /// In en, this message translates to:
  /// **'Two pages side by side'**
  String get readerTwoPages;

  /// readerTwoPagesHint
  ///
  /// In en, this message translates to:
  /// **'On an unfolded or wide screen, when turning pages'**
  String get readerTwoPagesHint;

  /// settingsCatSearch
  ///
  /// In en, this message translates to:
  /// **'Search & downloads'**
  String get settingsCatSearch;

  /// settingsCatReading
  ///
  /// In en, this message translates to:
  /// **'Reading & translation'**
  String get settingsCatReading;

  /// settingsCatStorage
  ///
  /// In en, this message translates to:
  /// **'Storage & sync'**
  String get settingsCatStorage;

  /// settingsCatApp
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsCatApp;

  /// settingsReaderDefaults
  ///
  /// In en, this message translates to:
  /// **'Reader defaults'**
  String get settingsReaderDefaults;

  /// settingsReaderDefaultsHint
  ///
  /// In en, this message translates to:
  /// **'The same settings as Aa in the reader: what is changed here is how every book opens.'**
  String get settingsReaderDefaultsHint;

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'E-ink reader (USB)'**
  String get einkUsbTitle;

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'For an e-ink reader without a network. 1. Choose books and make a zip. 2. Connect the reader by USB and copy the zip as it is to the top of its storage (or its Download folder). 3. In LightLib E-ink, tap \"From USB\". Where you read on the reader stays on the reader.'**
  String get einkUsbHint;

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'Books being read'**
  String get einkUsbReading;

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get einkUsbAll;

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get einkUsbNone;

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'Books: {count} · {size}'**
  String einkUsbSelected(int count, String size);

  /// Web settings: switch - books with translations go to the e-ink reader translated
  ///
  /// In en, this message translates to:
  /// **'Translated copy where there is one'**
  String get einkUsbTranslated;

  /// Web settings: what the e-ink translated-copy switch does
  ///
  /// In en, this message translates to:
  /// **'Books translated on your account go translated (untranslated paragraphs stay in the original).'**
  String get einkUsbTranslatedHint;

  /// Web settings: how much of a book the account has translated
  ///
  /// In en, this message translates to:
  /// **'translated: {count} paragraphs'**
  String einkUsbParagraphs(int count);

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'Make zip'**
  String get einkUsbMake;

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'Packing books {done}/{total}'**
  String einkUsbMaking(int done, int total);

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'{name} is saved. Copy it to the reader as it is.'**
  String einkUsbDone(String name);

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'Could not make the zip: {error}'**
  String einkUsbFailed(String error);

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'The account has no books here yet. Sync first.'**
  String get einkUsbEmpty;

  /// Web settings: making a zip of books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'Sign in under Sync first.'**
  String get einkUsbSignIn;

  /// App settings: making a zip of this phone's books for the e-ink reader without a network
  ///
  /// In en, this message translates to:
  /// **'For an e-ink reader without a network, made from the books on this phone - nothing is downloaded. 1. Choose books and make a zip (saved in the phone\'s Download folder). 2. Copy it as it is to the top of the reader\'s storage (or its Download folder), over USB through a computer or with an OTG cable. 3. In LightLib E-ink, tap \"From USB\". Where you read on the reader stays on the reader.'**
  String get einkUsbHintDevice;

  /// App settings: what the e-ink translated-copy switch does
  ///
  /// In en, this message translates to:
  /// **'Books with translations saved on this phone go translated (untranslated paragraphs stay in the original).'**
  String get einkUsbTranslatedHintDevice;

  /// App settings: the e-ink zip has no books to choose from
  ///
  /// In en, this message translates to:
  /// **'No EPUB books on this phone yet.'**
  String get einkUsbEmptyDevice;

  /// App settings: where the e-ink zip was saved
  ///
  /// In en, this message translates to:
  /// **'Saved in Download as {name}.'**
  String einkUsbSavedDownloads(String name);

  /// App settings: the e-ink zip could not go to Download
  ///
  /// In en, this message translates to:
  /// **'Saved in the app\'s folder ({path}). Share it to move it elsewhere.'**
  String einkUsbSavedApp(String path);

  /// App settings: share the e-ink zip just made
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get einkUsbShare;

  /// Settings: books the e-ink zip could not take
  ///
  /// In en, this message translates to:
  /// **'Left out (file not readable): {titles}'**
  String einkUsbMissing(String titles);

  /// Settings: filter the books of the e-ink zip
  ///
  /// In en, this message translates to:
  /// **'Title or author'**
  String get einkUsbFilter;

  /// App settings: the row that opens the e-ink zip page
  ///
  /// In en, this message translates to:
  /// **'Zip of this phone\'s books for a reader without a network'**
  String get einkUsbTile;

  /// Book page / library selection: translate with Claude batches
  ///
  /// In en, this message translates to:
  /// **'Batch translate'**
  String get batchTranslate;

  /// Choice of how to translate a whole book
  ///
  /// In en, this message translates to:
  /// **'How to translate'**
  String get batchTranslateChoiceTitle;

  /// Choice: translate now, request by request
  ///
  /// In en, this message translates to:
  /// **'Now (real time)'**
  String get batchTranslateRealtime;

  /// What real-time translation means
  ///
  /// In en, this message translates to:
  /// **'Readable as each part is translated. Full price.'**
  String get batchTranslateRealtimeHint;

  /// Choice: translate with the Batch API
  ///
  /// In en, this message translates to:
  /// **'Batch (half price)'**
  String get batchTranslateBatch;

  /// What batch translation means
  ///
  /// In en, this message translates to:
  /// **'Claude\'s Batch API: half the cost, usually done within an hour (24 h at most). You\'re notified when it\'s done.'**
  String get batchTranslateBatchHint;

  /// Batch translation asked for without Claude set up
  ///
  /// In en, this message translates to:
  /// **'Batch translation needs Claude with an API key.'**
  String get batchNeedsClaude;

  /// Snack bar: books added to the batch queue
  ///
  /// In en, this message translates to:
  /// **'{count} books queued for batch translation'**
  String batchQueued(int count);

  /// Library card: the batch translation queue
  ///
  /// In en, this message translates to:
  /// **'Batch translation'**
  String get batchQueueTitle;

  /// Notification title while books are in batches
  ///
  /// In en, this message translates to:
  /// **'Batch translating {count} books'**
  String batchTranslationNoticeTitle(int count);

  /// Batch progress: requests the API has answered
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} requests answered'**
  String batchTranslationRequests(int done, int total);

  /// Batch progress: requests about to be sent
  ///
  /// In en, this message translates to:
  /// **'Sending {count} requests'**
  String batchTranslationWaiting(int count);

  /// Batch progress: glossaries and requests being made
  ///
  /// In en, this message translates to:
  /// **'Preparing glossaries and requests'**
  String get batchTranslationPreparing;

  /// Notification: batch translation finished
  ///
  /// In en, this message translates to:
  /// **'Batch translation finished · {count} books'**
  String batchTranslationNoticeDone(int count);

  /// Paragraphs a batch did not translate
  ///
  /// In en, this message translates to:
  /// **'{count} paragraphs left untranslated'**
  String batchTranslationLeft(int count);

  /// Batch queue: a book's translated paragraphs
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} paragraphs'**
  String batchBookProgress(int done, int total);

  /// Batch queue stage
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get batchStageQueued;

  /// Batch queue stage
  ///
  /// In en, this message translates to:
  /// **'Making glossary'**
  String get batchStagePreparing;

  /// Batch queue stage
  ///
  /// In en, this message translates to:
  /// **'In a batch'**
  String get batchStageTranslating;

  /// Batch queue stage
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get batchStageDone;

  /// Batch queue stage
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get batchStageFailed;

  /// Batch queue stage
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get batchStageCanceled;

  /// Batch queue: stop every batch
  ///
  /// In en, this message translates to:
  /// **'Stop all'**
  String get batchCancelAll;

  /// Confirmation before stopping every batch
  ///
  /// In en, this message translates to:
  /// **'Requests already answered are still billed and kept. The rest is canceled.'**
  String get batchCancelAllConfirm;

  /// Batch queue: remove finished books from the list
  ///
  /// In en, this message translates to:
  /// **'Clear finished'**
  String get batchClearFinished;

  /// Batch queue: translate what a batch left, in real time
  ///
  /// In en, this message translates to:
  /// **'Translate the rest now'**
  String get batchFinishRest;

  /// Batch queue: what batches saved today
  ///
  /// In en, this message translates to:
  /// **'Saved {amount} today with batches'**
  String batchSaved(String amount);

  /// Batch queue: the API could not be reached
  ///
  /// In en, this message translates to:
  /// **'Could not reach the Batch API. Retrying.'**
  String get batchApiError;

  /// translationReadyDone
  ///
  /// In en, this message translates to:
  /// **'Translated'**
  String get translationReadyDone;

  /// translationReadyPercent
  ///
  /// In en, this message translates to:
  /// **'{percent}% translated'**
  String translationReadyPercent(int percent);

  /// seriesTileCount
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} read'**
  String seriesTileCount(int done, int total);

  /// seriesTileNext
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} · next {volume}'**
  String seriesTileNext(int done, int total, String volume);

  /// seriesTranslationSummary
  ///
  /// In en, this message translates to:
  /// **'Translated: {done} of {total} volumes, {going} under way'**
  String seriesTranslationSummary(int done, int total, int going);

  /// seriesMissing
  ///
  /// In en, this message translates to:
  /// **'Not in the library: vol. {volumes}'**
  String seriesMissing(String volumes);

  /// seriesContinueWith
  ///
  /// In en, this message translates to:
  /// **'Read {volume}'**
  String seriesContinueWith(String volume);

  /// clear
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// recapStreakDays
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String recapStreakDays(int count);

  /// libraryEmptyFind
  ///
  /// In en, this message translates to:
  /// **'Find books'**
  String get libraryEmptyFind;

  /// libraryEmptyAccount
  ///
  /// In en, this message translates to:
  /// **'Bring my library from the account'**
  String get libraryEmptyAccount;

  /// translationTranslatingAhead
  ///
  /// In en, this message translates to:
  /// **'Translating · {count} left · next {ahead} paragraphs ready'**
  String translationTranslatingAhead(int count, int ahead);

  /// paragraphMenu
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get paragraphMenu;

  /// paragraphOriginal
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get paragraphOriginal;

  /// paragraphTranslation
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get paragraphTranslation;

  /// paragraphRetranslate
  ///
  /// In en, this message translates to:
  /// **'Translate again'**
  String get paragraphRetranslate;

  /// paragraphFixName
  ///
  /// In en, this message translates to:
  /// **'Fix a name in the glossary'**
  String get paragraphFixName;

  /// paragraphCopyOriginal
  ///
  /// In en, this message translates to:
  /// **'Copy original'**
  String get paragraphCopyOriginal;

  /// paragraphRetranslating
  ///
  /// In en, this message translates to:
  /// **'This paragraph is being translated again'**
  String get paragraphRetranslating;

  /// readerOtherDeviceTitle
  ///
  /// In en, this message translates to:
  /// **'Read further on another device'**
  String get readerOtherDeviceTitle;

  /// readerOtherDeviceBody
  ///
  /// In en, this message translates to:
  /// **'This book was read to {percent}% on another device. Go there?'**
  String readerOtherDeviceBody(int percent);

  /// readerOtherDeviceStay
  ///
  /// In en, this message translates to:
  /// **'Stay here'**
  String get readerOtherDeviceStay;

  /// readerOtherDeviceGo
  ///
  /// In en, this message translates to:
  /// **'Go to {percent}%'**
  String readerOtherDeviceGo(int percent);

  /// readerNextVolume
  ///
  /// In en, this message translates to:
  /// **'Next volume'**
  String get readerNextVolume;

  /// readerNextVolumeRead
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readerNextVolumeRead;

  /// widgetShelfTitle
  ///
  /// In en, this message translates to:
  /// **'Shelf'**
  String get widgetShelfTitle;

  /// estimateNothingLeft
  ///
  /// In en, this message translates to:
  /// **'Everything is translated already'**
  String get estimateNothingLeft;

  /// estimateDevice
  ///
  /// In en, this message translates to:
  /// **'{paragraphs} paragraphs left · on this phone'**
  String estimateDevice(int paragraphs);

  /// estimateCloud
  ///
  /// In en, this message translates to:
  /// **'{paragraphs} paragraphs left · about {requests} requests'**
  String estimateCloud(int paragraphs, int requests);

  /// estimateGeminiFree
  ///
  /// In en, this message translates to:
  /// **'{paragraphs} paragraphs left · about {requests} requests · {days} day(s) of the free quota'**
  String estimateGeminiFree(int paragraphs, int requests, int days);

  /// estimateClaude
  ///
  /// In en, this message translates to:
  /// **'{paragraphs} paragraphs left · about {requests} requests · about {cost}'**
  String estimateClaude(int paragraphs, int requests, String cost);

  /// seriesMissingNext
  ///
  /// In en, this message translates to:
  /// **'{count} not in the library · open {volume}'**
  String seriesMissingNext(int count, String volume);

  /// liveDownloadsTitle
  ///
  /// In en, this message translates to:
  /// **'Downloading books'**
  String get liveDownloadsTitle;

  /// liveDownloadsText
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} books · {percent}%'**
  String liveDownloadsText(int done, int total, int percent);

  /// liveDownloadsChannel
  ///
  /// In en, this message translates to:
  /// **'Download progress'**
  String get liveDownloadsChannel;

  /// liveBatchTitle
  ///
  /// In en, this message translates to:
  /// **'Claude batch translation'**
  String get liveBatchTitle;

  /// liveBatchText
  ///
  /// In en, this message translates to:
  /// **'{done}/{books} books done · {percent}%'**
  String liveBatchText(int done, int books, int percent);

  /// liveBatchChannel
  ///
  /// In en, this message translates to:
  /// **'Batch translation progress'**
  String get liveBatchChannel;

  /// onboardingFeatureTranslate
  ///
  /// In en, this message translates to:
  /// **'Whole books translated ahead - on the phone, with Gemini or with Claude'**
  String get onboardingFeatureTranslate;

  /// onboardingFeatureSync
  ///
  /// In en, this message translates to:
  /// **'Your library, places and translations on every device and the web'**
  String get onboardingFeatureSync;

  /// onboardingFeatureSeries
  ///
  /// In en, this message translates to:
  /// **'Series kept together, read on into the next volume'**
  String get onboardingFeatureSeries;

  /// onboardingBack
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// onboardingSkip
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get onboardingSkip;

  /// onboardingAccountTitle
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get onboardingAccountTitle;

  /// onboardingAccountBody
  ///
  /// In en, this message translates to:
  /// **'Signed in, this phone takes the library, places, translations and API keys your other devices have. You can also do it later in Settings → Sync.'**
  String get onboardingAccountBody;

  /// onboardingEngineTitle
  ///
  /// In en, this message translates to:
  /// **'What translates?'**
  String get onboardingEngineTitle;

  /// onboardingEngineBody
  ///
  /// In en, this message translates to:
  /// **'You can change it any time in Settings → Translation. Signed in, a key you set elsewhere may already be here.'**
  String get onboardingEngineBody;

  /// onboardingEngineDeviceNote
  ///
  /// In en, this message translates to:
  /// **'Translating on the phone needs its model first (a few GB).'**
  String get onboardingEngineDeviceNote;

  /// onboardingEngineDeviceGet
  ///
  /// In en, this message translates to:
  /// **'Get the model'**
  String get onboardingEngineDeviceGet;

  /// onboardingNotifyTitle
  ///
  /// In en, this message translates to:
  /// **'Notifications and updates'**
  String get onboardingNotifyTitle;

  /// onboardingNotifyBody
  ///
  /// In en, this message translates to:
  /// **'Downloads, sync and whole-book translations, while they run and when they end.'**
  String get onboardingNotifyBody;

  /// whatsNewHighlights
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get whatsNewHighlights;

  /// whatsNewReleaseNotes
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get whatsNewReleaseNotes;

  /// whatsNew3Library
  ///
  /// In en, this message translates to:
  /// **'Library: a series is one tile - its page has where you are, the volumes you lack and how far it is translated.'**
  String get whatsNew3Library;

  /// whatsNew3Readiness
  ///
  /// In en, this message translates to:
  /// **'Translation: each book shows how much is translated, the book you read next goes first, and the card says what is left and what it costs.'**
  String get whatsNew3Readiness;

  /// whatsNew3Engines
  ///
  /// In en, this message translates to:
  /// **'Claude whole books in batches at half the price; names kept one way across a series.'**
  String get whatsNew3Engines;

  /// whatsNew3Reader
  ///
  /// In en, this message translates to:
  /// **'Reading: the next volume from the last page, a menu per paragraph (translate again, fix a name, copy), and a question when another device read further.'**
  String get whatsNew3Reader;

  /// whatsNew3Widgets
  ///
  /// In en, this message translates to:
  /// **'Widgets: a shelf of the books you are reading; a tap opens the book itself. Hold the app icon for shortcuts.'**
  String get whatsNew3Widgets;

  /// whatsNew3Live
  ///
  /// In en, this message translates to:
  /// **'Live Updates (Android 16): downloads and batch translations on the lock screen and status bar.'**
  String get whatsNew3Live;

  /// whatsNew3Layout
  ///
  /// In en, this message translates to:
  /// **'Tabs keep their place, grids step around the fold, settings in a new order, and the genre lists of the home page work again.'**
  String get whatsNew3Layout;

  /// onboardingThemeSystem
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get onboardingThemeSystem;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'ja',
        'ko'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
