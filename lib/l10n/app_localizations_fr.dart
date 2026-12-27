// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'LightLib';

  @override
  String get navHome => 'Accueil';

  @override
  String get navSearch => 'Rechercher';

  @override
  String get navMyLibrary => 'Ma bibliothèque';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get add => 'Ajouter';

  @override
  String get delete => 'Supprimer';

  @override
  String get retry => 'Réessayer';

  @override
  String get advancedSearch => 'Recherche avancée';

  @override
  String get author => 'Auteur';

  @override
  String get publisher => 'Éditeur';

  @override
  String get searchLibraryHint =>
      'Rechercher dans la bibliothèque (titre, auteur, éditeur, année)';

  @override
  String get newCollection => 'Nouvelle collection';

  @override
  String get noResultsFound => 'Aucun résultat trouvé';

  @override
  String resultsFor(String query) {
    return 'Résultats pour « $query »';
  }

  @override
  String get followSystem => 'Suivre le système';

  @override
  String get lightTheme => 'Thème clair';

  @override
  String get darkTheme => 'Thème sombre';

  @override
  String get languageSetting => 'Langue';

  @override
  String get systemLanguage => 'Langue du système';

  @override
  String get enableNotifications => 'Activer les notifications';

  @override
  String get notificationsExplanation =>
      'LightLib a besoin de l\'autorisation de notification pour afficher la progression des téléchargements en arrière-plan. Vous pouvez ainsi suivre vos téléchargements de livres même lorsque l\'application est réduite.';

  @override
  String get maybeLater => 'Peut-être plus tard';

  @override
  String get enable => 'Activer';

  @override
  String get statusUnread => 'Non lu';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get collectionNameHint => 'ex. Favoris, Science-fiction';

  @override
  String get manageCollectionsHint =>
      'Appuyez longuement sur un livre pour gérer ses collections';

  @override
  String get results => 'Résultats';

  @override
  String get loading => 'Chargement...';

  @override
  String get unknown => 'Inconnu';

  @override
  String get about => 'À propos';

  @override
  String get aboutDescription =>
      'Une application open source pour télécharger et lire des livres de bibliothèques parallèles (Anna\'s Archive).';

  @override
  String get aboutForkNote =>
      'Version forkée maintenue par warreth pour un usage personnel et des mises à jour communautaires.';

  @override
  String get aboutOriginalNote =>
      'Application originale de dstark5 (https://github.com/dstark5/Openlib).';

  @override
  String get version => 'Version';

  @override
  String get github => 'Github';

  @override
  String get thisForkByWarreth => 'Ce fork (par warreth)';

  @override
  String get reportAnIssue => 'Signaler un problème';

  @override
  String get originalProject => 'Projet original (par dstark5)';

  @override
  String get licence => 'Licence';

  @override
  String get gplLicense => 'Licence GPL v3.0';

  @override
  String couldNotLaunch(String url) {
    return 'Impossible d\'ouvrir $url';
  }

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get searchProvidersSection => 'Sources de recherche';

  @override
  String get libraryInstancesSection => 'Bibliothèque et instances';

  @override
  String get appearanceSection => 'Apparence';

  @override
  String get generalSection => 'Général';

  @override
  String get readerSection => 'Lecteur';

  @override
  String get advancedSection => 'Avancé';

  @override
  String get backupSection => 'Sauvegarde';

  @override
  String get updatesSection => 'Mises à jour';

  @override
  String get aboutSection => 'À propos';

  @override
  String get archiveInstance => 'Instance d\'archive';

  @override
  String get mirrorsAndProviders => 'Miroirs et sources';

  @override
  String get fontSizeTitle => 'Taille de police';

  @override
  String scaleValue(String value) {
    return 'Échelle : ${value}x';
  }

  @override
  String get preview => 'Aperçu';

  @override
  String get storageLocation => 'Emplacement de stockage';

  @override
  String get openPdfExternally => 'Ouvrir les PDF à l\'extérieur';

  @override
  String get useDefaultPdfViewer => 'Utiliser votre lecteur PDF par défaut';

  @override
  String get openEpubExternally => 'Ouvrir les EPUB à l\'extérieur';

  @override
  String get useDefaultEpubReader => 'Utiliser votre lecteur EPUB par défaut';

  @override
  String get manualDownloadButton => 'Bouton de téléchargement manuel';

  @override
  String get backgroundVerification => 'Vérifier en arrière-plan';

  @override
  String get backgroundVerificationHint =>
      'Résout les vérifications DDoS de façon invisible. Échoue sur certains appareils - désactivez-le pour vérifier dans une fenêtre visible';

  @override
  String get backgroundVerificationFix =>
      'Si la vérification échoue sans arrêt, désactivez « Vérifier en arrière-plan » dans les paramètres - certains appareils ne peuvent pas résoudre les vérifications de façon invisible.';

  @override
  String get showManualDownloadHint =>
      'Afficher le bouton pour lancer les téléchargements manuellement';

  @override
  String get donationKeyTitle => 'Clé de don Anna\'s Archive';

  @override
  String get enterKeyForFasterDownloads =>
      'Saisissez la clé pour des téléchargements plus rapides';

  @override
  String get aboutOpenlib => 'À propos d\'LightLib';

  @override
  String get redoOnboarding => 'Refaire l\'introduction';

  @override
  String get resetAppSetup => 'Réinitialiser la configuration et recommencer';

  @override
  String get exportLogs => 'Exporter les journaux';

  @override
  String get shareDiagnosticLogs =>
      'Partager les journaux de diagnostic (5 dernières min.)';

  @override
  String failedExportLogs(String error) {
    return 'Échec de l\'export des journaux : $error';
  }

  @override
  String get donationKeyDialog => 'Clé de don';

  @override
  String get enterYourKey => 'Saisissez votre clé';

  @override
  String get instanceChanged => 'Instance modifiée avec succès';

  @override
  String rankingFailed(String error) {
    return 'Échec du classement : $error';
  }

  @override
  String get autoRankInstances => 'Classement automatique des instances';

  @override
  String get sortBySpeedOnStartup =>
      'Trier automatiquement par vitesse au démarrage';

  @override
  String get rankInstancesNow => 'Classer les instances maintenant';

  @override
  String onLatestVersion(String version) {
    return 'Vous utilisez la dernière version ($version)';
  }

  @override
  String failedCheckUpdates(String error) {
    return 'Échec de la vérification des mises à jour : $error';
  }

  @override
  String get includeBetaUpdates => 'Inclure les versions bêta';

  @override
  String get getPreReleaseVersions => 'Recevoir les préversions';

  @override
  String get checkForUpdates => 'Vérifier les mises à jour';

  @override
  String get backupSaved => 'Sauvegarde enregistrée';

  @override
  String failedExportBackup(String error) {
    return 'Échec de l\'export de la sauvegarde : $error';
  }

  @override
  String get backupRestored => 'Sauvegarde restaurée';

  @override
  String failedImportBackup(String error) {
    return 'Échec de l\'import de la sauvegarde : $error';
  }

  @override
  String get atLeastOneSource =>
      'Au moins une source de recherche est nécessaire';

  @override
  String rankedFastest(String name, String time) {
    return 'Classé ! Plus rapide : $name (${time}ms)';
  }

  @override
  String get rankingComplete => 'Classement terminé';

  @override
  String get providerSourceOriginal =>
      'Recherché en dernier - protégé par DDoS-Guard';

  @override
  String get providerLibgenCatalog =>
      'Téléchargements rapides et directs - recherché en premier';

  @override
  String get providerZlibMirrors =>
      'Les miroirs tournent ; connexion parfois requise';

  @override
  String get themeTitle => 'Thème';

  @override
  String get saveBackupTitle => 'Enregistrer la sauvegarde';

  @override
  String get pickBackupFile => 'Choisir un fichier de sauvegarde';

  @override
  String get notABackup => 'Ce fichier n\'est pas une sauvegarde LightLib';

  @override
  String get donationKeyHelper =>
      'Utilisée pour des téléchargements plus rapides sur Anna\'s Archive';

  @override
  String get mirrorsTestedRanked => 'Miroirs testés et classés par vitesse';

  @override
  String testingFailed(String error) {
    return 'Échec du test : $error';
  }

  @override
  String get addCustomMirror => 'Ajouter un miroir personnalisé';

  @override
  String get nameLabel => 'Nom';

  @override
  String get nameHint => 'ex. Mon miroir LibGen';

  @override
  String get serviceLabel => 'Service';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://example.com';

  @override
  String get pleaseFillAllFields => 'Veuillez remplir tous les champs';

  @override
  String get enterValidUrl =>
      'Veuillez saisir une URL valide avec http:// ou https://';

  @override
  String get mirrorAdded => 'Miroir ajouté avec succès';

  @override
  String get deleteMirror => 'Supprimer le miroir';

  @override
  String deleteMirrorConfirm(String name) {
    return 'Voulez-vous vraiment supprimer « $name » ?';
  }

  @override
  String get mirrorDeleted => 'Miroir supprimé';

  @override
  String get cannotDeleteDefaultMirrors =>
      'Impossible de supprimer les miroirs par défaut';

  @override
  String get manageMirrors => 'Gérer les miroirs';

  @override
  String get noMirrorsAvailable => 'Aucun miroir disponible';

  @override
  String errorLabel(String error) {
    return 'Erreur : $error';
  }

  @override
  String get addMirror => 'Ajouter un miroir';

  @override
  String get testRankMirrors => 'Tester et classer les miroirs par vitesse';

  @override
  String get unreachable => 'inaccessible';

  @override
  String get open => 'Ouvrir';

  @override
  String get unableToOpenFile => 'Impossible d\'ouvrir le fichier !';

  @override
  String get openInSite => 'Ouvrir sur le site';

  @override
  String get bookDeleted => 'Livre supprimé !';

  @override
  String get deleteBook => 'Supprimer le livre';

  @override
  String get deletePermanentWarning =>
      'Cette action est définitive et ne peut pas être annulée';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get showBlockedContent => 'Afficher le contenu de la page bloquée';

  @override
  String get verifyInBrowser => 'Vérifier dans le navigateur';

  @override
  String get manualVerificationRequired => 'Vérification manuelle requise';

  @override
  String get systemBrowser => 'Navigateur système';

  @override
  String get embeddedBrowser => 'Navigateur intégré';

  @override
  String get unableToOpenVerification =>
      'Impossible d\'ouvrir la page de vérification - aucune URL disponible';

  @override
  String get blockedPageContent => 'Contenu de la page bloquée';

  @override
  String get copiedToClipboard => 'Copié dans le presse-papiers';

  @override
  String get gotIt => 'Compris !';

  @override
  String get copy => 'Copier';

  @override
  String get tryUsingVpn => 'Essayez d\'utiliser un VPN';

  @override
  String get trending => 'Tendances';

  @override
  String get genres => 'Genres';

  @override
  String get copiedBookPath => 'Chemin du livre copié dans le presse-papiers';

  @override
  String get pauseDownload => 'Mettre le téléchargement en pause';

  @override
  String get resumeDownload => 'Reprendre le téléchargement';

  @override
  String get cancelDownload => 'Annuler le téléchargement';

  @override
  String get copiedBookLink => 'Lien du livre copié dans le presse-papiers';

  @override
  String get noMirrors => 'Aucun miroir disponible !';

  @override
  String get downloadLinksFailed =>
      'Impossible de récupérer les liens de téléchargement. Réessayez ou choisissez une autre source.';

  @override
  String get addToMyLibrary => 'Ajouter à ma bibliothèque';

  @override
  String get downloadStartedBackground =>
      'Téléchargement lancé en arrière-plan';

  @override
  String get bookDownloaded => 'Livre téléchargé !';

  @override
  String get selectStorageToContinue =>
      'Veuillez sélectionner un dossier de stockage pour continuer';

  @override
  String get getStarted => 'Commencer';

  @override
  String get next => 'Suivant';

  @override
  String get welcomeTitle => 'Bienvenue sur LightLib';

  @override
  String get welcomeSubtitle =>
      'Japanese light novels as they were written, with a translation beside them. A few choices first.';

  @override
  String get whereToStoreBooks => 'Où devons-nous stocker vos livres ?';

  @override
  String get noPathSelected => 'Aucun chemin sélectionné';

  @override
  String get selectFolder => 'Choisir un dossier';

  @override
  String get storageScanNote =>
      'Nous ne chercherons que des fichiers PDF/EPUB dans ce dossier. Aucun scan récursif des sous-dossiers.';

  @override
  String get automaticUpdates => 'Mises à jour automatiques';

  @override
  String get enableAutoUpdates => 'Activer les mises à jour automatiques';

  @override
  String get autoUpdatesFdroidNote =>
      'Déconseillé si vous avez installé via F-Droid (F-Droid gère les mises à jour).';

  @override
  String get enableBetaUpdatesOnboarding => 'Activer les versions bêta';

  @override
  String get betaUpdatesNote =>
      'Recevoir les préversions (bêta) quand elles sont disponibles.';

  @override
  String get supportAnnasArchive => 'Soutenir Anna\'s Archive';

  @override
  String get donationPitch =>
      'Faire un don à Anna\'s Archive permet des téléchargements plus rapides et les aide à maintenir le service pour tous. Vous pouvez saisir votre clé secrète ci-dessous.';

  @override
  String get annasSecretKey => 'Clé secrète Anna\'s Archive';

  @override
  String get supportThisApp => 'Soutenir cette application';

  @override
  String get sponsorPitch =>
      'Si vous aimez cette application, pensez à soutenir son développement. Cela m\'aide à y consacrer plus de temps !';

  @override
  String get sponsorOnGithub => 'Sponsoriser sur GitHub';

  @override
  String get stayUpdated => 'Rester informé';

  @override
  String get notifyOnComplete =>
      'Être notifié lorsque les téléchargements se terminent.';

  @override
  String get chooseTheme => 'Choisir un thème';

  @override
  String get lightThemeShort => 'Clair';

  @override
  String get darkThemeShort => 'Sombre';

  @override
  String get verifyingAccess => 'Vérification de l\'accès';

  @override
  String get done => 'Terminé';

  @override
  String get nothingToRead => 'Rien à lire sur cette page';

  @override
  String get noVoiceAvailable =>
      'Aucune voix disponible pour la lecture à voix haute';

  @override
  String get pauseReadingAloud => 'Mettre la lecture en pause';

  @override
  String get resumeReadingAloud => 'Lire à voix haute';

  @override
  String get stopReadingAloud => 'Arrêter la lecture';

  @override
  String get speechSpeed => 'Vitesse de la voix';

  @override
  String get decreaseFontSize => 'Réduire la taille de police';

  @override
  String get increaseFontSize => 'Augmenter la taille de police';

  @override
  String get close => 'Fermer';

  @override
  String get sortLibrary => 'Trier la bibliothèque';

  @override
  String get reloadHealthData => 'Recharger les données de santé';

  @override
  String addServiceMirror(String title) {
    return 'Ajouter un miroir $title';
  }

  @override
  String get deleteMirrorTooltip => 'Supprimer le miroir';

  @override
  String get ttsEngineMissing =>
      'Aucun moteur de synthèse vocale trouvé. Installez-en un (ex. Services vocaux) dans les paramètres système.';

  @override
  String get previousPage => 'Page précédente';

  @override
  String get nextPage => 'Page suivante';

  @override
  String searchingOn(String source) {
    return 'Résultats de $source';
  }

  @override
  String get sourceLibgen => 'LibGen';

  @override
  String get sourceZlib => 'Z-Library';

  @override
  String get sourceAnnas => 'Anna\'s Archive';

  @override
  String downloadFrom(String source) {
    return 'Téléchargement depuis $source';
  }

  @override
  String get tryingNextSource =>
      'Aucun résultat ici, essai de la source suivante…';

  @override
  String get slowMirrorsSkipped => 'Utilisation de miroirs plus rapides';

  @override
  String whatsNewTitle(String version) {
    return 'Nouveautés de $version';
  }

  @override
  String get whatsNewIntro =>
      'LightLib a été mis à jour. Voici ce qui a changé.';

  @override
  String get whatsNewTabFeatures => 'Nouvelles fonctionnalités';

  @override
  String get whatsNewTabSources => 'Sources et miroirs';

  @override
  String get whatsNewProvidersHint =>
      'Cette version ajoute de nouveaux fournisseurs de recherche et de nouveaux miroirs. Mettez à jour votre liste pour supprimer les miroirs morts et ajouter les nouveaux ; les trois fournisseurs seront activés.';

  @override
  String get whatsNewUpdateInstances => 'Mettre à jour la liste des miroirs';

  @override
  String get whatsNewInstancesUpdated => 'Liste des miroirs mise à jour';

  @override
  String get whatsNewContinue => 'Continuer';

  @override
  String get whatsNewFeatureSpeed =>
      'Les téléchargements démarrent plus vite : plus de sondage des miroirs, serveurs rapides d\'abord, passerelles IPFS lentes en dernier.';

  @override
  String get whatsNewFeatureSourceLabels =>
      'Chaque résultat de recherche et chaque téléchargement indique maintenant son catalogue d\'origine.';

  @override
  String get whatsNewFeatureCovers =>
      'Les couvertures LibGen manquantes sont récupérées depuis la page détaillée du livre.';

  @override
  String get zlibRecommendationsTitle => 'Vous pourriez aussi aimer';

  @override
  String get zlibRecommendationsLoadMore => 'Charger plus';

  @override
  String get zlibRecommendationsLoadFailed =>
      'Impossible de charger plus de livres';

  @override
  String get searchingSources => 'Recherche…';

  @override
  String searchingSource(String source) {
    return 'Recherche sur $source…';
  }

  @override
  String tryingNextSourceNamed(String previous, String source) {
    return 'Rien sur $previous, essai de $source…';
  }

  @override
  String get translationTranslate => 'Traduire';

  @override
  String get translationShowOriginal => 'Voir l\'original';

  @override
  String get translationNoModel => 'Aucun modèle de traduction installé.';

  @override
  String get translationNoGeminiKey =>
      'Ajoutez une clé API Gemini pour traduire.';

  @override
  String get translationOpenSettings => 'Configurer';

  @override
  String get translationLoadingModel =>
      'Préparation du modèle de traduction… (la première fois peut prendre quelques minutes)';

  @override
  String translationTranslating(int count, String device) {
    return 'Traduction · $count restants · $device';
  }

  @override
  String translationReady(String device) {
    return 'Traduit sur cet appareil · $device';
  }

  @override
  String get translationPaused => 'Traduction en pause';

  @override
  String get translationFailed =>
      'Le modèle de traduction n\'a pas pu s\'exécuter.';

  @override
  String get translationSettingsTitle => 'Traduction sur l\'appareil';

  @override
  String get translationSettingsSubtitle =>
      'Traduire les livres dans le lecteur avec un modèle IA local';

  @override
  String get translationTargetLanguage => 'Traduire en';

  @override
  String get translationModels => 'Modèles';

  @override
  String get translationModelsHint =>
      'LiteRT utilise le GPU et repasse sur le CPU. Le fichier GGUF sert aux téléphones où LiteRT ne marche pas.';

  @override
  String get translationRecommended => 'recommandé';

  @override
  String get translationDownload => 'Télécharger';

  @override
  String translationDownloadConfirm(String size) {
    return 'Cela télécharge $size. Utilisez le Wi-Fi si possible. Le fichier reste sur cet appareil.';
  }

  @override
  String get translationVerifying => 'Vérification du fichier…';

  @override
  String translationDownloadFailed(String error) {
    return 'Échec du téléchargement : $error';
  }

  @override
  String get translationInUse => 'Utilisé';

  @override
  String get translationUse => 'Utiliser';

  @override
  String get translationDeleteConfirm =>
      'Supprimer ce fichier de modèle de l’appareil ?';

  @override
  String get translationImportModel =>
      'Importer un fichier de modèle (.litertlm / .gguf)';

  @override
  String get translationNotAModel =>
      'Choisissez un fichier .litertlm ou .gguf.';

  @override
  String get translationImported => 'Modèle importé et sélectionné.';

  @override
  String get translationImportFailed =>
      'Impossible d\'importer le fichier de modèle.';

  @override
  String get translationBatteryNote =>
      'Seuls les paragraphes à l\'écran et quelques suivants sont traduits, et le résultat est enregistré. La traduction se met en pause en arrière-plan.';

  @override
  String get translationClearCache => 'Supprimer les traductions enregistrées';

  @override
  String get translationCacheCleared => 'Traductions enregistrées supprimées.';

  @override
  String get importBooks => 'Importer EPUB / PDF';

  @override
  String get importBooksFailed =>
      'Impossible d\'ouvrir le sélecteur de fichiers.';

  @override
  String importBooksResult(int imported, int existing, int failed) {
    return 'Ajoutés $imported · déjà présents $existing · échecs $failed';
  }

  @override
  String get translationAutoLibrary =>
      'Traduire les livres de la bibliothèque en arrière-plan';

  @override
  String get translationAutoLibraryHint =>
      'Désactivé tant que vous ne l\'activez pas. Lent et doux : pause après chaque paragraphe, attend pendant la lecture ou si le téléphone chauffe ou manque de batterie, et continue avec une notification quand vous quittez l\'app. Les traductions sont enregistrées à côté de chaque livre.';

  @override
  String get translationBookDone => 'Terminé';

  @override
  String get readerViewOptions => 'Affichage';

  @override
  String get readerLayoutScroll => 'Défilement';

  @override
  String get readerLayoutPagesLtr => 'Pages (gauche à droite)';

  @override
  String get readerLayoutPagesRtl => 'Pages (droite à gauche, manga)';

  @override
  String get readerFonts => 'Polices';

  @override
  String get fontsSettingsSubtitle =>
      'Polices pour le texte coréen, japonais et latin';

  @override
  String get fontsHint =>
      'Chaque écriture a sa police. Les Google Fonts se téléchargent une fois puis fonctionnent hors ligne. Vous pouvez aussi importer un fichier .ttf ou .otf.';

  @override
  String get fontKorean => 'Texte coréen';

  @override
  String get fontJapanese => 'Texte japonais';

  @override
  String get fontLatin => 'Texte latin';

  @override
  String get fontSystem => 'Police du système';

  @override
  String get fontFile => 'fichier';

  @override
  String get fontImport => 'Importer un fichier de police (.ttf / .otf)';

  @override
  String fontImported(String family) {
    return 'Police importée : $family';
  }

  @override
  String get fontImportFailed => 'Impossible d\'importer la police.';

  @override
  String get readerThemesSettings => 'Thèmes et réglages';

  @override
  String get readerThemeOriginal => 'Original';

  @override
  String get readerThemePaper => 'Papier';

  @override
  String get readerThemeCalm => 'Calme';

  @override
  String get readerThemeQuiet => 'Discret';

  @override
  String get readerThemeBold => 'Gras';

  @override
  String get readerThemeNight => 'Nuit';

  @override
  String get readerLayout => 'Mise en page';

  @override
  String get readerLayoutPagesShort => 'Pages';

  @override
  String get readerLayoutMangaShort => 'Manga';

  @override
  String get readerFont => 'Police';

  @override
  String get readerAllFonts => 'Polices par langue';

  @override
  String get readerCustomize => 'Personnaliser';

  @override
  String get readerFontSize => 'Taille du texte';

  @override
  String get readerLineSpacing => 'Interligne';

  @override
  String get readerLetterSpacing => 'Espacement des caractères';

  @override
  String get readerMargins => 'Marges';

  @override
  String get readerJustify => 'Justifier le texte';

  @override
  String get readerBoldText => 'Texte en gras';

  @override
  String get readerReset => 'Réinitialiser';

  @override
  String get readerContents => 'Sommaire';

  @override
  String get libraryContinueReading => 'Reprendre la lecture';

  @override
  String get libraryAllBooks => 'Tous les livres';

  @override
  String libraryBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livres',
      one: '1 livre',
    );
    return '$_temp0';
  }

  @override
  String get libraryNoMatches => 'Aucun livre ne correspond aux filtres';

  @override
  String get libraryEmpty => 'Votre bibliothèque est vide';

  @override
  String get libraryEmptyHint =>
      'Importez vos fichiers EPUB ou PDF pour commencer à lire.';

  @override
  String get bookGenre => 'Genre';

  @override
  String get bookCollections => 'Collections';

  @override
  String get genreAll => 'Tous';

  @override
  String get genreNone => 'Sans genre';

  @override
  String get genreLightNovel => 'Light novel';

  @override
  String get genreComic => 'BD & mangas';

  @override
  String get genreNovel => 'Roman';

  @override
  String get genreEnglishNovel => 'Romans en anglais';

  @override
  String get genreEssay => 'Essai';

  @override
  String get genreScience => 'Sciences';

  @override
  String get genreHumanities => 'Sciences humaines';

  @override
  String get genreBusiness => 'Économie';

  @override
  String get genrePaper => 'Articles scientifiques';

  @override
  String get genreTextbook => 'Manuels';

  @override
  String get genreOther => 'Autre';

  @override
  String get translationLightNovelStyle => 'Style light novel';

  @override
  String get translationLightNovelStyleHint =>
      'Conserve tutoiement et vouvoiement, tics de langage, titres honorifiques et onomatopées. Désactivez pour les essais. Chaque style garde ses propres traductions.';

  @override
  String get libraryBookOptions => 'Options du livre';

  @override
  String get libraryRecentlyAdded => 'Ajoutés récemment';

  @override
  String get libraryReadingNow => 'En cours de lecture';

  @override
  String libraryFinishedCount(int count) {
    return '$count terminés';
  }

  @override
  String get recentSearches => 'Recherches récentes';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String get removeFromHistory => 'Retirer de l\'historique';

  @override
  String get searchHistoryFill => 'Modifier la recherche';

  @override
  String get showMore => 'Afficher plus';

  @override
  String get showLess => 'Afficher moins';

  @override
  String get searchHistorySection => 'Historique de recherche';

  @override
  String get saveSearchHistory => 'Enregistrer l\'historique';

  @override
  String get saveSearchHistoryHint =>
      'Afficher les recherches récentes dans l\'onglet Recherche';

  @override
  String get clearSearchHistory => 'Effacer l\'historique';

  @override
  String savedSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recherches enregistrées',
      one: '1 recherche enregistrée',
      zero: 'Aucune recherche enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get searchHistoryCleared => 'Historique effacé';

  @override
  String get themeSystemShort => 'Système';

  @override
  String get themeLightShort => 'Clair';

  @override
  String get themeDarkShort => 'Sombre';

  @override
  String get recapTitle => 'Bilan de lecture';

  @override
  String get recapCheckpoints => 'Étapes';

  @override
  String get recapBooksUnit => '';

  @override
  String get recapDaysUnit => '';

  @override
  String get recapAllCheckpoints => 'Toutes les étapes atteintes !';

  @override
  String recapToNextCheckpoint(int remaining, int next) {
    return 'Encore $remaining pour atteindre $next';
  }

  @override
  String get recapStreak => 'jours d\'affilée';

  @override
  String get recapStreakStart => 'Lisez aujourd\'hui pour commencer';

  @override
  String recapLongestStreak(int days) {
    return 'Record : $days j';
  }

  @override
  String get recapLastFourWeeks => '4 dernières semaines';

  @override
  String recapReadingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de lecture',
      one: '1 jour de lecture',
    );
    return '$_temp0';
  }

  @override
  String recapMonthTitle(String monthName) {
    return 'Bilan de $monthName';
  }

  @override
  String get recapFinishedThisMonth => 'terminés ce mois-ci';

  @override
  String get recapGenreMix => 'Répartition par genre';

  @override
  String get translationPromptFormat => 'Format d\'instruction';

  @override
  String get translationPromptFormatHint =>
      'Formulation des requêtes pour ce modèle. Les modèles de traduction fonctionnent mieux avec leur format d\'entraînement ; Auto le choisit selon le modèle.';

  @override
  String promptFormatAuto(String format) {
    return 'Auto ($format)';
  }

  @override
  String get promptFormatGeneral => 'Général (Gemma, etc.)';

  @override
  String get promptFormatHyMt => 'Modèle de traduction Hy-MT';

  @override
  String get promptFormatJaKo => 'Modèle de dialogue japonais→coréen';

  @override
  String get promptFormatKoreanOnly =>
      'Ce format ne traduit qu\'en coréen. Pour les autres langues, le format général est utilisé.';

  @override
  String translationSomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragraphes n\'ont pas pu être traduits',
      one: '1 paragraphe n\'a pas pu être traduit',
    );
    return '$_temp0';
  }

  @override
  String get translationReadyPlain => 'Traduit sur l\'appareil';

  @override
  String translationNeedsRam(int gb) {
    return '$gb Go de RAM ou plus';
  }

  @override
  String get translationFaster => 'plus rapide';

  @override
  String get translationChargingOnly => 'Uniquement en charge';

  @override
  String get translationChargingOnlyHint =>
      'Attend un chargeur, pour ne jamais y consacrer la batterie.';

  @override
  String get translationDevice => 'Processeur';

  @override
  String get translationDeviceAuto => 'GPU d\'abord (plus rapide)';

  @override
  String get translationDeviceCpu => 'CPU (GPU laissé à l\'écran)';

  @override
  String get translationDeviceHint =>
      'Si le défilement saccade pendant la traduction, essayez le CPU : plus lent, mais l\'écran garde le GPU.';

  @override
  String get translationNoticeChannel => 'Traduction en arrière-plan';

  @override
  String get translationNoticeTitle =>
      'Traduction des livres de la bibliothèque';

  @override
  String translationNoticeProgress(String title, int percent) {
    return '$title · $percent %';
  }

  @override
  String translationNoticeCount(int done, int total, int book, int books) {
    return '$done/$total paragraphes · livre $book sur $books';
  }

  @override
  String get translationNoticeStop => 'Arrêter';

  @override
  String get translationNoticeDone => 'Traduction de la bibliothèque terminée';

  @override
  String translationNoticeDoneCount(int count) {
    return 'Livres traduits : $count';
  }

  @override
  String get translationWaitReading => 'En attente pendant la lecture';

  @override
  String get translationWaitAppClosed => 'Reprend quand l\'app est ouverte';

  @override
  String get translationWaitWarm => 'Téléphone chaud, en pause';

  @override
  String get translationWaitBattery =>
      'Batterie faible, en pause jusqu\'à la charge';

  @override
  String get translationWaitPowerSave =>
      'Économiseur de batterie activé, en pause';

  @override
  String get translationWaitCharger => 'En attente d\'un chargeur';

  @override
  String get readerWriting => 'Sens du texte';

  @override
  String get readerWritingAuto => 'Livre';

  @override
  String get readerWritingHorizontal => 'Horizontal';

  @override
  String get readerWritingVertical => 'Vertical';

  @override
  String get readerLoadFailed => 'Impossible d\'afficher ce livre.';

  @override
  String get readerOpenSimple => 'Ouvrir dans le lecteur simple';

  @override
  String get ok => 'OK';

  @override
  String get downloadPreparing => 'Préparation…';

  @override
  String get downloadStartedTitle => 'Téléchargement lancé';

  @override
  String get downloadStartedBody =>
      'Il rejoindra votre bibliothèque une fois terminé. La notification affiche la progression.';

  @override
  String get downloadFastBadge => 'Téléchargement rapide';

  @override
  String get downloadNotStartedTitle =>
      'Impossible de lancer le téléchargement';

  @override
  String get updateAvailableTitle => 'Une nouvelle version est disponible';

  @override
  String get updateReadyTitle => 'Mise à jour prête à installer';

  @override
  String get updateChangesTitle => 'Nouveautés';

  @override
  String get updateNoNotes => 'Aucune note de version pour cette build.';

  @override
  String get updateDownloading => 'Téléchargement…';

  @override
  String get updateDownloadFailed =>
      'La mise à jour n\'a pas pu être téléchargée.';

  @override
  String get updateDownloadInstall => 'Télécharger et installer';

  @override
  String updateDownloadInstallSize(String size) {
    return 'Télécharger et installer · $size';
  }

  @override
  String get updateInstallNow => 'Installer maintenant';

  @override
  String get updateLater => 'Plus tard';

  @override
  String get updateViewOnGithub => 'GitHub';

  @override
  String get updateAction => 'Mettre à jour';

  @override
  String get autoDownloadUpdates =>
      'Télécharger les mises à jour automatiquement';

  @override
  String get autoDownloadUpdatesHint =>
      'Les nouvelles builds sont récupérées en Wi-Fi, prêtes à installer';

  @override
  String get releaseHistoryTitle => 'Historique des mises à jour';

  @override
  String get releaseHistoryHint => 'Toutes les builds publiées sur GitHub';

  @override
  String get releaseHistoryFailed =>
      'L\'historique des mises à jour n\'a pas pu être chargé.';

  @override
  String get releaseLatest => 'Dernière';

  @override
  String get releaseInstalled => 'Installée';

  @override
  String get widgetEmptyLibrary =>
      'Les livres ajoutés à votre bibliothèque apparaissent ici';

  @override
  String get widgetNextUp => 'Ensuite';

  @override
  String get glossaryTitle => 'Glossaire';

  @override
  String get glossaryHint =>
      'Toutes les traductions écrivent ces noms et termes ainsi. Touchez-en un pour le modifier.';

  @override
  String get glossaryMaking => 'Lecture du livre pour créer son glossaire…';

  @override
  String get glossaryEmpty =>
      'Pas encore de glossaire. Il est créé quand vous traduisez ce livre.';

  @override
  String get glossaryRemake => 'Recréer';

  @override
  String get glossaryKindPerson => 'Personne';

  @override
  String get glossaryKindPlace => 'Lieu';

  @override
  String get glossaryKindTerm => 'Terme';

  @override
  String get glossaryGenderMale => 'Homme';

  @override
  String get glossaryGenderFemale => 'Femme';

  @override
  String get glossaryGenderUnknown => 'Inconnu';

  @override
  String get glossaryKorean => 'Écrit';

  @override
  String get japanLightNovels => 'Light novels';

  @override
  String get japanNewLiterature => 'Romans web publiés';

  @override
  String get japanManga => 'Mangas';

  @override
  String get storageNotWritable =>
      'Impossible d\'enregistrer des livres dans ce dossier. Choisissez le dossier de l\'app ou un dossier dans Download ou Documents.';

  @override
  String get priorityTranslate => 'Traduire tout le livre';

  @override
  String get priorityTranslateHint =>
      'Avant tout autre livre et sans pause jusqu\'à la fin, même écran éteint. Il ne s\'arrête que si le téléphone chauffe beaucoup.';

  @override
  String get priorityTranslating => 'Traduction prioritaire de ce livre';

  @override
  String get priorityTranslateDone => 'Traduit';

  @override
  String get priorityTranslatePreparing => 'Préparation…';

  @override
  String get priorityTranslateNoModel =>
      'Installez d\'abord un modèle de traduction (Réglages > Traduction sur l\'appareil)';

  @override
  String priorityTranslateProgress(int done, int total, int percent) {
    return '$done/$total paragraphes · $percent %';
  }

  @override
  String translationNoticeBookDone(String title) {
    return '« $title » est traduit';
  }

  @override
  String get coverHide => 'Masquer la couverture';

  @override
  String get coverShow => 'Afficher la couverture';

  @override
  String get coverHideHint =>
      'La bibliothèque, la page du livre et les widgets affichent le titre à la place';

  @override
  String get translationEngine => 'Moteur de traduction';

  @override
  String get translationEngineDevice => 'Sur l\'appareil';

  @override
  String get translationEngineGemini => 'Gemini';

  @override
  String get translationEngineGeminiHint =>
      'Google Gemini traduit via Internet : un livre en quelques minutes, mieux que le modèle du téléphone.';

  @override
  String get geminiKey => 'Clé API';

  @override
  String get geminiKeyHint =>
      'Gratuite sur Google AI Studio (aistudio.google.com/apikey). Jamais dans les sauvegardes ; avec la synchronisation connectée, elle est partagée avec vos autres appareils (Réglages → Synchronisation).';

  @override
  String geminiKeySaved(String hint) {
    return 'Clé enregistrée $hint';
  }

  @override
  String get geminiGetKey => 'Obtenir une clé';

  @override
  String get geminiTest => 'Enregistrer et tester';

  @override
  String get geminiTestOk => 'Connecté';

  @override
  String get geminiTestBadKey => 'La clé ne fonctionne pas';

  @override
  String geminiTestFailed(String error) {
    return 'Connexion impossible : $error';
  }

  @override
  String get geminiModel => 'Modèle';

  @override
  String geminiModelInfo(int rpd, String input, String output) {
    return 'Gratuit : environ $rpd requêtes par jour · payant \$$input / \$$output par million de jetons';
  }

  @override
  String get geminiUsageTitle => 'Utilisation du jour';

  @override
  String geminiUsageResets(String time) {
    return 'Remise à zéro à $time (minuit, heure du Pacifique)';
  }

  @override
  String geminiUsageRequests(int count, int limit) {
    return 'Requêtes $count / $limit';
  }

  @override
  String geminiUsageRequestsEstimate(int count, int limit) {
    return 'Requêtes $count (limite gratuite environ $limit)';
  }

  @override
  String geminiUsageOther(String model, int count, int limit) {
    return '$model : $count / $limit requêtes aujourd\'hui';
  }

  @override
  String geminiUsageTokens(String input, String output) {
    return 'Jetons entrée $input · sortie $output';
  }

  @override
  String geminiUsageParagraphs(int count) {
    return 'Paragraphes traduits $count';
  }

  @override
  String geminiUsageBlocked(int safety, int prohibited) {
    return 'Bloqués par les filtres $safety · refusés par la politique $prohibited';
  }

  @override
  String geminiUsageOnDevice(int count) {
    return 'Traduits sur l\'appareil à la place $count';
  }

  @override
  String get geminiTierFree => 'Niveau gratuit';

  @override
  String get geminiTierPaid => 'Niveau payant';

  @override
  String get geminiTierUnknown =>
      'Niveau encore inconnu (affiché dès qu’une limite est atteinte)';

  @override
  String geminiCost(String cost) {
    return 'Au tarif payant : $cost';
  }

  @override
  String get geminiExhausted =>
      'Le quota du jour est épuisé : l\'appareil traduit jusqu\'à la remise à zéro.';

  @override
  String get geminiSafety => 'Filtres de sécurité';

  @override
  String get geminiSafetyHint =>
      'Pour les livres 15+ ou adultes, laissez-les désactivés. Ce que Google bloque toujours (comme ce qui met des enfants en danger) reste bloqué ; ces paragraphes restent en version originale.';

  @override
  String get geminiHarmHarassment => 'Harcèlement';

  @override
  String get geminiHarmHate => 'Discours haineux';

  @override
  String get geminiHarmSexual => 'Contenu sexuel';

  @override
  String get geminiHarmDangerous => 'Contenu dangereux';

  @override
  String get geminiBlockOff => 'Désactivé';

  @override
  String get geminiBlockOnlyHigh => 'Élevé seulement';

  @override
  String get geminiBlockMedium => 'Moyen et plus';

  @override
  String get geminiBlockLow => 'Faible et plus';

  @override
  String get geminiDeviceFallback =>
      'Continuer sur l\'appareil si Gemini ne peut pas';

  @override
  String get geminiDeviceFallbackHint =>
      'Quota épuisé, un filtre, pas de connexion : seulement ces paragraphes, avec le modèle du téléphone.';

  @override
  String get geminiPolish => 'Assouplir les phrases raides';

  @override
  String get geminiPolishHint =>
      'Les paragraphes qui sonnent traduits mot à mot sont renvoyés une fois à Gemini. Plus de requêtes et de jetons.';

  @override
  String get geminiConcurrency => 'Requêtes simultanées';

  @override
  String get geminiPrivacyNote =>
      'Le texte du livre est envoyé à Google. Au niveau gratuit, Google peut l\'utiliser pour améliorer ses produits ; au niveau payant, non.';

  @override
  String get geminiThinking => 'Réflexion';

  @override
  String get geminiThinkingSpeed => 'Vitesse';

  @override
  String get geminiThinkingBalanced => 'Équilibré';

  @override
  String get geminiThinkingQuality => 'Qualité';

  @override
  String get geminiThinkingHint =>
      'Plus le modèle réfléchit avant de répondre, mieux il rend les nuances, et plus chaque requête est longue et coûteuse (la réflexion est facturée comme sortie).';

  @override
  String get translationClearBook => 'Supprimer les traductions de ce livre';

  @override
  String get translationClearBookConfirm =>
      'Toutes les traductions enregistrées de ce livre sont supprimées. En le lisant ou avec « Traduire tout le livre », il est retraduit.';

  @override
  String get translationClearBookDone => 'Traductions supprimées';

  @override
  String get translationExport => 'Exporter l’EPUB traduit';

  @override
  String get translationExportNone => 'Rien de ce livre n’est encore traduit';

  @override
  String translationExportDone(int translated, int total) {
    return 'EPUB créé avec $translated paragraphes traduits sur $total';
  }

  @override
  String get translationExportFailed => 'Ce livre n’a pas pu être exporté';

  @override
  String get studyTitle => 'Étude';

  @override
  String get studyTranslationLayout => 'Affichage de la traduction';

  @override
  String get studyLayoutReplace => 'À la place';

  @override
  String get studyLayoutBelow => 'En dessous';

  @override
  String get studyLayoutHidden => 'Au toucher';

  @override
  String get studyLayoutHint =>
      'En dessous et Au toucher gardent le livre dans sa langue, la traduction sous chaque paragraphe.';

  @override
  String get studyFurigana => 'Furigana';

  @override
  String get studyFuriganaOff => 'Non';

  @override
  String get studyFuriganaHard => 'Au-dessus de mon niveau';

  @override
  String get studyFuriganaAll => 'Toutes';

  @override
  String get studyLevel => 'Mon niveau';

  @override
  String get studyWordTap => 'Toucher un mot pour son sens';

  @override
  String get studyWordTapHint => 'Les bords tournent toujours les pages.';

  @override
  String get studyTools => 'Outils de mots';

  @override
  String studyToolsDownload(String size) {
    return 'Télécharger ($size)';
  }

  @override
  String get studyToolsWhy =>
      'Les furigana, le toucher des mots et la difficulté d\'un livre demandent un dictionnaire japonais (kuromoji), téléchargé une fois.';

  @override
  String studyToolsDownloading(int percent) {
    return 'Téléchargement… $percent %';
  }

  @override
  String get studyToolsFailed => 'Échec du téléchargement';

  @override
  String get studyToolsReady => 'Prêt';

  @override
  String get studyDifficulty => 'Difficulté de ce livre';

  @override
  String get studyWordBook => 'Carnet de mots';

  @override
  String get studySelectHint =>
      'Appuyez longuement sur le texte pour le sens d\'un mot ou l\'explication d\'une phrase.';

  @override
  String get studyMeaning => 'Sens';

  @override
  String get studyExplain => 'Expliquer';

  @override
  String get studyAddWord => 'Ajouter au carnet';

  @override
  String get studyWordAdded => 'Dans le carnet';

  @override
  String get studyLookingUp => 'Recherche…';

  @override
  String get studyExplaining => 'Explication…';

  @override
  String get studyNoEngine =>
      'Configurez la traduction (un modèle sur le téléphone ou Gemini) pour chercher des mots.';

  @override
  String get studyNoAnswer => 'Pas de réponse.';

  @override
  String get studyOtherMeanings => 'Aussi';

  @override
  String get studyKanji => 'Kanji';

  @override
  String get studyNotOnList => 'Hors JLPT';

  @override
  String get studySentence => 'Phrase';

  @override
  String get studyTranslation => 'Traduction';

  @override
  String get studyWords => 'Mots';

  @override
  String get studyGrammar => 'Grammaire';

  @override
  String get studyNuance => 'Nuance';

  @override
  String studyAnalyzing(int percent) {
    return 'Lecture du livre… $percent %';
  }

  @override
  String get studyAnalysisFailed => 'Le livre n\'a pas pu être lu';

  @override
  String get studyLevelShare => 'Mots par niveau JLPT';

  @override
  String studyHarderShare(int percent, String level) {
    return '$percent % des mots listés dépassent $level';
  }

  @override
  String get studyFrequentHard => 'Mots fréquents au-dessus de votre niveau';

  @override
  String studyTimes(int count) {
    return '$count×';
  }

  @override
  String studyAddAll(int count) {
    return 'Ajouter $count au carnet';
  }

  @override
  String studyAddedCount(int count) {
    return '$count mots ajoutés';
  }

  @override
  String get studyToday => 'Aujourd\'hui';

  @override
  String studyStreak(int days) {
    return '$days jours d\'affilée';
  }

  @override
  String studyLookedUp(int count) {
    return '$count cherchés';
  }

  @override
  String studyExplainedCount(int count) {
    return '$count expliquées';
  }

  @override
  String studyReviewedCount(int count) {
    return '$count révisées';
  }

  @override
  String studyCharsRead(int count) {
    return '$count caractères en VO';
  }

  @override
  String studyDue(int count) {
    return '$count à revoir';
  }

  @override
  String get studyStartReview => 'Réviser';

  @override
  String get studyNothingDue => 'Rien à réviser pour l\'instant';

  @override
  String get studyEmpty => 'Les mots ajoutés en lisant apparaissent ici.';

  @override
  String get studyExportAnki => 'Exporter pour Anki';

  @override
  String get studyShowAnswer => 'Voir la réponse';

  @override
  String get studyAgain => 'Encore';

  @override
  String get studyHard => 'Difficile';

  @override
  String get studyGood => 'Correct';

  @override
  String get studyEasy => 'Facile';

  @override
  String get studyReviewDone => 'Terminé pour l\'instant';

  @override
  String get studyDueNow => 'Maintenant';

  @override
  String get studyNew => 'Nouvelle';

  @override
  String studyMinutes(int count) {
    return '$count min';
  }

  @override
  String studyDays(int count) {
    return '$count j';
  }

  @override
  String studyTotalWords(int count) {
    return '$count mots';
  }

  @override
  String get syncTitle => 'Synchronisation';

  @override
  String get syncHint =>
      'Vos livres, positions de lecture, traductions et glossaires, partagés entre cette app et LightLib web (votre propre projet Supabase).';

  @override
  String get syncSignIn => 'Se connecter avec Google';

  @override
  String get syncSignOut => 'Se déconnecter';

  @override
  String get syncLinkDevice => 'Associer une liseuse à encre électronique';

  @override
  String get syncLinkDeviceCode =>
      'Saisissez ce code dans LightLib E-ink dans les 10 minutes. Il ne sert qu\'une fois, puis l\'appareil reste connecté à ce compte.';

  @override
  String syncLinkDeviceFailed(String error) {
    return 'Impossible de créer le code : $error';
  }

  @override
  String syncSignedInAs(String email) {
    return 'Connecté en tant que $email';
  }

  @override
  String get syncNow => 'Synchroniser maintenant';

  @override
  String get syncRunning => 'Synchronisation…';

  @override
  String get syncAuto => 'Synchroniser automatiquement';

  @override
  String get syncAutoHint =>
      'À l’ouverture de l’app, au retour et après la lecture.';

  @override
  String syncLast(String time, String summary) {
    return 'Dernière synchronisation $time : $summary';
  }

  @override
  String syncNoSpace(int count) {
    return '$count livres non envoyés : stockage plein.';
  }

  @override
  String syncFailed(String error) {
    return 'Échec de la synchronisation : $error';
  }

  @override
  String get syncUnavailable =>
      'La synchronisation n’est pas disponible pour le moment.';

  @override
  String get webAddBooks => 'Ajouter un EPUB';

  @override
  String get webLibraryEmpty =>
      'Aucun livre pour l’instant. Ajoutez des fichiers EPUB ou connectez-vous pour récupérer la bibliothèque du téléphone.';

  @override
  String webAdded(int count) {
    return '$count ajoutés';
  }

  @override
  String get webDeleteBook => 'Supprimer le livre';

  @override
  String webDeleteConfirm(String title) {
    return 'Supprimer « $title » ? Avec la synchronisation, il est aussi supprimé sur vos autres appareils.';
  }

  @override
  String get webCancel => 'Annuler';

  @override
  String get webDelete => 'Supprimer';

  @override
  String syncDeletesHeld(int count) {
    return '$count livres ont disparu ici d’un coup : ils n’ont pas été supprimés sur vos autres appareils.';
  }

  @override
  String get syncNotifyTitle => 'Synchronisation LightLib';

  @override
  String get syncStageChecking => 'Vérification des changements…';

  @override
  String syncStageUploading(int done, int total) {
    return 'Envoi des livres $done/$total';
  }

  @override
  String syncStageDownloading(int done, int total) {
    return 'Téléchargement des livres $done/$total';
  }

  @override
  String syncStageTranslations(int done, int total) {
    return 'Traductions $done/$total';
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
    return 'Livres ↑$up ↓$down · positions ↑$positionsUp ↓$positionsDown · traductions ↑$translationsUp ↓$translationsDown · glossaires ↑$glossariesUp ↓$glossariesDown';
  }

  @override
  String syncUnfinished(int count) {
    return '$count non terminés';
  }

  @override
  String get syncNetworkLost =>
      'La connexion a été coupée avant la fin de la synchronisation. Elle reprendra là la prochaine fois.';

  @override
  String get syncUpToDate => 'Tout est à jour.';

  @override
  String get syncDoneTitle => 'Synchronisation terminée';

  @override
  String get translationSavedOnly =>
      'Les traductions enregistrées jusqu’ici sont affichées. Pour traduire le reste, configurez un moteur de traduction.';

  @override
  String get webFilterAll => 'Tous les livres';

  @override
  String get webFilterReading => 'En cours';

  @override
  String get webFilterDownloaded => 'Dans ce navigateur';

  @override
  String get webFilterFinished => 'Terminés';

  @override
  String get webSearchHint => 'Rechercher un titre ou un auteur';

  @override
  String get webSort => 'Trier';

  @override
  String get webSortRecent => 'Lus récemment';

  @override
  String get webSortTitle => 'Titre';

  @override
  String get webSortAuthor => 'Auteur';

  @override
  String get webSortAdded => 'Ajoutés récemment';

  @override
  String get webContinue => 'Reprendre la lecture';

  @override
  String get webRead => 'Lire';

  @override
  String webBookCount(int count) {
    return '$count livres';
  }

  @override
  String get webNoMatches => 'Aucun livre ne correspond.';

  @override
  String get webDropHere => 'Déposez des fichiers EPUB pour les ajouter';

  @override
  String get webOnAccount => 'Dans votre compte';

  @override
  String get webNotStarted => 'Pas commencé';

  @override
  String webPercentRead(int percent) {
    return '$percent % lu';
  }

  @override
  String webTranslated(int count, String language) {
    return '$count paragraphes traduits ($language)';
  }

  @override
  String get webNoDescription => 'Aucune description.';

  @override
  String get webRemoveCopy => 'Retirer de ce navigateur';

  @override
  String get webRemoveCopyDone =>
      'Retiré de ce navigateur. Il reste dans votre compte.';

  @override
  String get webRemoveCopyNotYet =>
      'Pas encore dans votre compte : synchronisez d\'abord.';

  @override
  String get webDeleteEverywhere => 'Supprimer de la bibliothèque';

  @override
  String webDeleteEverywhereConfirm(String title) {
    return 'Supprimer « $title » de la bibliothèque ? Il sera retiré de tous les appareils.';
  }

  @override
  String get webLoadingBook => 'Chargement…';

  @override
  String get webDownloadingBook => 'Téléchargement…';

  @override
  String get webOpeningBook => 'Ouverture…';

  @override
  String get webLoadFailed => 'Impossible de charger ce livre.';

  @override
  String get webRetry => 'Réessayer';

  @override
  String get webClose => 'Fermer';

  @override
  String get webSignInHint =>
      'Connectez-vous pour voir ici la bibliothèque de votre téléphone.';

  @override
  String webSyncedAt(String time) {
    return 'Synchronisé $time';
  }

  @override
  String get webStorage => 'Stockage dans ce navigateur';

  @override
  String webStorageUsed(String size, int count) {
    return '$size utilisés · $count livres ici';
  }

  @override
  String get webStorageFree => 'Retirer les livres téléchargés';

  @override
  String get webStorageFreeHint =>
      'Les livres restent dans votre compte et se retéléchargent à l\'ouverture.';

  @override
  String webStorageFreed(int count) {
    return '$count retirés de ce navigateur';
  }

  @override
  String get webSectionTranslation => 'Traduction';

  @override
  String get webMore => 'Plus';

  @override
  String get syncGeminiKey => 'Partager la clé Gemini';

  @override
  String get syncGeminiKeyHint =>
      'Vos autres appareils utilisent la même clé. Désactivé : conservée sur cet appareil et retirée du projet.';

  @override
  String get searchHint => 'Titre ou auteur';

  @override
  String get searchEmptyField => 'Saisissez une recherche';

  @override
  String get searchFilters => 'Filtres';

  @override
  String get filterLanguage => 'Langue';

  @override
  String get filterFormat => 'Type de fichier';

  @override
  String get filterSort => 'Trier';

  @override
  String get filterType => 'Genre';

  @override
  String get filterYear => 'Année';

  @override
  String get filterAll => 'Tout';

  @override
  String get filterOther => 'Autres';

  @override
  String get filterReset => 'Réinitialiser';

  @override
  String get filterDone => 'Terminé';

  @override
  String get languageJapanese => 'Japonais';

  @override
  String get languageKorean => 'Coréen';

  @override
  String get languageEnglish => 'Anglais';

  @override
  String get languageChinese => 'Chinois';

  @override
  String get sortRelevant => 'Pertinence';

  @override
  String get sortNewest => 'Plus récents';

  @override
  String get sortOldest => 'Plus anciens';

  @override
  String get sortLargest => 'Plus gros';

  @override
  String get sortSmallest => 'Plus petits';

  @override
  String get typeAnyBook => 'Tous les livres';

  @override
  String get typeUnknownBook => 'Non classé';

  @override
  String get typeFiction => 'Fiction';

  @override
  String get typeNonfiction => 'Non-fiction';

  @override
  String get typeComic => 'BD';

  @override
  String get typeMagazine => 'Magazines';

  @override
  String get typeStandards => 'Normes';

  @override
  String get typeArticle => 'Articles';

  @override
  String get yearBefore1980 => 'Avant 1980';

  @override
  String get searchStoreTitles => 'Titres sur BOOK☆WALKER';

  @override
  String get searchSuggestions => 'Suggestions';

  @override
  String get findOriginalTitle => 'Trouver le titre japonais';

  @override
  String get originalTitleSearching => 'Recherche du titre japonais…';

  @override
  String get originalTitleNone => 'Titre japonais introuvable';

  @override
  String get originalTitleNoEngine =>
      'Configurez la traduction (un modèle sur le téléphone ou Gemini) pour trouver les titres japonais';

  @override
  String get automaticSource => 'Automatique';

  @override
  String get viewSeries => 'Séries';

  @override
  String get viewFiles => 'Fichiers';

  @override
  String resultFileCount(int count) {
    return '$count fichiers';
  }

  @override
  String get otherResults => 'Autres résultats';

  @override
  String get nextPageFailed => 'La page suivante n\'a pas pu être chargée';

  @override
  String get noResultsHint =>
      'Essayez le titre japonais, moins de mots ou une autre source ci-dessus.';

  @override
  String seriesVolumes(int count) {
    return '$count tomes';
  }

  @override
  String seriesOthers(int count) {
    return '+$count autres';
  }

  @override
  String volumeNumber(String number) {
    return 'Tome $number';
  }

  @override
  String get zlibAccountTitle => 'Compte Z-Library';

  @override
  String get zlibAccountSubtitle =>
      'Connectez-vous pour télécharger avec la limite de votre compte';

  @override
  String zlibAccountSignedIn(String name) {
    return 'Connecté : $name';
  }

  @override
  String get zlibAccountWhy =>
      'Sans compte, Z-Library autorise quelques téléchargements par jour et par réseau. Connecté, les livres sont demandés avec votre compte et sa propre limite. Le mot de passe n\'est pas conservé : seulement la session donnée par Z-Library, sur cet appareil.';

  @override
  String get zlibEmail => 'E-mail';

  @override
  String get zlibPassword => 'Mot de passe';

  @override
  String get zlibSignIn => 'Se connecter';

  @override
  String get zlibSigningIn => 'Connexion…';

  @override
  String get zlibSignInBrowser => 'Se connecter dans le navigateur';

  @override
  String get zlibSignOut => 'Se déconnecter';

  @override
  String get zlibSignInFailed =>
      'Connexion impossible. Vérifiez la connexion ou connectez-vous dans le navigateur.';

  @override
  String zlibLimits(int today, int limit) {
    return '$today téléchargements sur $limit aujourd\'hui';
  }

  @override
  String get zlibLimitsUnknown =>
      'Impossible de lire les téléchargements du jour';

  @override
  String get zlibSessionExpired =>
      'Z-Library n\'accepte plus cette session. Déconnectez-vous puis reconnectez-vous.';

  @override
  String get zlibBrowserHint =>
      'Connectez-vous sur cette page ; elle se ferme ensuite.';

  @override
  String syncUnreadable(int count, String names) {
    return '$count livres n’ont pas pu être ouverts et n’ont pas été synchronisés : $names. Leurs fichiers n’ont pas été créés par cette app (une autre app ou une installation précédente les a placés là). Téléchargez-les de nouveau ou ajoutez-les avec Importer EPUB / PDF.';
  }

  @override
  String get syncHeldDelete => 'Supprimer aussi du compte';

  @override
  String get syncHeldFetch => 'Les récupérer ici';

  @override
  String syncHeldDeleteConfirm(int count) {
    return '$count livres seront supprimés du compte et de vos autres appareils. Cette action est irréversible.';
  }

  @override
  String get translationEngineClaude => 'Claude';

  @override
  String get translationEngineClaudeHint =>
      'Claude d\'Anthropic traduit par internet avec votre propre clé API. Payant : ce qu\'un livre consomme est déduit du crédit du compte.';

  @override
  String get claudeKeyHint =>
      'Créée dans la Claude Console (platform.claude.com). Absente des sauvegardes ; avec la synchronisation connectée, elle est partagée avec vos autres appareils (Réglages → Synchronisation pour désactiver).';

  @override
  String get claudeWorkspace => 'ID de l\'espace de travail (facultatif)';

  @override
  String get claudeWorkspaceHint =>
      'Uniquement pour une clé qui n\'est pas liée à un espace de travail (wrkspc_…). Sinon, laissez vide.';

  @override
  String claudeModelInfo(String input, String output) {
    return 'Par million de tokens : \$$input en entrée / \$$output en sortie';
  }

  @override
  String get claudeThinkingHint =>
      '« Vitesse » répond sans réfléchir (Opus et Sonnet 5.6 réfléchissent toujours un peu). Plus il réfléchit, meilleures sont les nuances, plus chaque requête est longue et coûteuse (les tokens de réflexion sont facturés en sortie).';

  @override
  String claudeUsageRequests(int count) {
    return 'Requêtes $count';
  }

  @override
  String claudeUsageRefused(int count) {
    return 'Paragraphes refusés $count';
  }

  @override
  String claudeCostToday(String cost) {
    return 'Coût aujourd\'hui : environ $cost';
  }

  @override
  String claudeUsageOther(String model, int count, String cost) {
    return '$model : $count requêtes aujourd\'hui, environ $cost';
  }

  @override
  String get claudeExhausted =>
      'Le crédit du compte est épuisé. Rechargez-le dans la Claude Console, puis vérifiez de nouveau la clé.';

  @override
  String claudeTestBadKey(String error) {
    return 'La clé ne fonctionne pas : $error';
  }

  @override
  String get claudePolishHint =>
      'Seuls les paragraphes trop littéraux sont renvoyés une fois à Claude pour être lissés. Coûte quelques requêtes et tokens de plus.';

  @override
  String get claudeDeviceFallbackHint =>
      'En cas de problème de connexion, de crédit épuisé ou de refus de Claude, le modèle de l\'appareil traduit ces paragraphes.';

  @override
  String get claudePrivacyNote =>
      'Le texte du livre est envoyé à l\'API d\'Anthropic. Ce qui est utilisé est facturé au compte auquel appartient la clé.';

  @override
  String librarySelected(int count) {
    return '$count sélectionnés';
  }

  @override
  String get librarySelectionTags => 'Étiquettes et genre';

  @override
  String get seriesGroup => 'Regrouper en série';

  @override
  String get seriesUngroup => 'Retirer de la série';

  @override
  String get seriesName => 'Nom de la série';

  @override
  String get seriesNameHint =>
      'Les livres portant le nom d\'une série existante la rejoignent. Les volumes d\'une série partagent les noms fixés par leurs glossaires.';

  @override
  String get seriesSection => 'Séries';

  @override
  String seriesGrouped(int count, String name) {
    return '$count livres regroupés dans « $name »';
  }

  @override
  String seriesUngrouped(int count) {
    return '$count livres retirés de leur série';
  }

  @override
  String get seriesGlossaryShare =>
      'Partager les glossaires au sein d\'une série';

  @override
  String get seriesGlossaryShareHint =>
      'Le glossaire d\'un nouveau volume reprend les noms fixés par les autres volumes de la série, et un nom corrigé dans un volume l\'est dans les autres. Désactivé : chaque volume garde le sien.';

  @override
  String get syncClaudeKey => 'Partager la clé Claude';

  @override
  String get syncClaudeKeyHint =>
      'Vos autres appareils utilisent la même clé et le même espace de travail. Désactivé : conservée sur cet appareil et retirée du projet.';

  @override
  String glossaryRedone(int count) {
    return '$count paragraphes seront retraduits';
  }

  @override
  String get webSelect => 'Sélectionner';

  @override
  String get seriesRename => 'Renommer la série';

  @override
  String get seriesDissolve => 'Dissoudre la série';

  @override
  String get webTranslateWholeHint =>
      'Traduit jusqu’à la fin tant que cet onglet est ouvert, même pendant la lecture.';

  @override
  String get webTranslateNoEngine =>
      'Pour traduire, ajoutez une clé Gemini ou Claude dans les réglages.';

  @override
  String webTranslateStopped(String reason) {
    return 'Traduction arrêtée : $reason';
  }

  @override
  String get redoTranslating => 'Retraduction avec le terme corrigé';

  @override
  String get glossaryRedoScope => 'Retraduire les paragraphes contenant ce mot';

  @override
  String get glossaryRedoNone => 'Non';

  @override
  String get glossaryRedoBook => 'Ce livre';

  @override
  String get glossaryRedoSeries => 'Toute la série';

  @override
  String get glossaryRedoScopeHint =>
      'Seulement ces paragraphes, tout de suite et jusqu’au bout, sans ouvrir le livre. Ce qui n’est pas encore traduit reste tel quel.';

  @override
  String glossaryRedoProgress(int done, int total) {
    return 'Retraduction · $done/$total paragraphes';
  }

  @override
  String get glossaryRedoWaiting => 'En attente de retraduction';

  @override
  String get glossaryRedoNothing =>
      'Rien à retraduire : aucun paragraphe traduit ne contient ce mot.';

  @override
  String glossarySeriesTitle(String name) {
    return 'Glossaire de $name';
  }

  @override
  String get webGlossaryNoBooks =>
      'Aucun volume de cette série n’est dans ce navigateur. Ouvrez-en un d’abord.';

  @override
  String get bookMarkFinished => 'Marquer comme lu';

  @override
  String get bookMarkUnfinished => 'Marquer comme non lu';

  @override
  String get bookReadAgain => 'Relire';

  @override
  String bookContinueFrom(int percent) {
    return 'Reprendre à $percent %';
  }

  @override
  String get bookReadToday => 'Lu aujourd\'hui';

  @override
  String get bookReadYesterday => 'Lu hier';

  @override
  String bookReadDaysAgo(int days) {
    return 'Lu il y a $days jours';
  }

  @override
  String bookFinishedOn(String date) {
    return 'Terminé le $date';
  }

  @override
  String get bookAbout => 'À propos du livre';

  @override
  String get bookNoDescription => 'Pas de description.';

  @override
  String get bookMore => 'Plus';

  @override
  String get bookShare => 'Partager';

  @override
  String bookOpeningAt(int percent) {
    return 'Ouverture à $percent %…';
  }

  @override
  String get bookOpening => 'Ouverture du livre…';

  @override
  String get libraryNowReading => 'En cours de lecture';

  @override
  String get libraryAlsoReading => 'Aussi en cours';

  @override
  String get libraryBackToOverview => 'Retour à l\'aperçu';

  @override
  String get bookFinishedToast => 'Terminé ! Marqué comme lu.';

  @override
  String get readerTwoPages => 'Deux pages côte à côte';

  @override
  String get readerTwoPagesHint =>
      'Sur un écran déplié ou large, en mode pages';

  @override
  String get settingsCatSearch => 'Recherche et téléchargements';

  @override
  String get settingsCatReading => 'Lecture et traduction';

  @override
  String get settingsCatStorage => 'Stockage et synchronisation';

  @override
  String get settingsCatApp => 'Application';

  @override
  String get settingsReaderDefaults => 'Réglages par défaut du lecteur';

  @override
  String get settingsReaderDefaultsHint =>
      'Les mêmes réglages que « Aa » dans le lecteur : ce qui est modifié ici vaut pour tous les livres.';

  @override
  String get einkUsbTitle => 'Liseuse à encre électronique (USB)';

  @override
  String get einkUsbHint =>
      'Pour une liseuse sans réseau. 1. Choisissez des livres et créez un zip. 2. Branchez la liseuse en USB et copiez le zip tel quel à la racine de son stockage (ou dans Download). 3. Dans LightLib E-ink, touchez « Depuis l\'USB ». Ce que vous lisez sur la liseuse y reste.';

  @override
  String get einkUsbReading => 'Livres en cours';

  @override
  String get einkUsbAll => 'Tous';

  @override
  String get einkUsbNone => 'Aucun';

  @override
  String einkUsbSelected(int count, String size) {
    return 'Livres : $count · $size';
  }

  @override
  String get einkUsbTranslated => 'Version traduite s’il y en a une';

  @override
  String get einkUsbTranslatedHint =>
      'Les livres traduits sur votre compte partent traduits (les paragraphes non traduits restent en original).';

  @override
  String einkUsbParagraphs(int count) {
    return 'traduits : $count paragraphes';
  }

  @override
  String get einkUsbMake => 'Créer le zip';

  @override
  String einkUsbMaking(int done, int total) {
    return 'Préparation des livres $done/$total';
  }

  @override
  String einkUsbDone(String name) {
    return '$name est enregistré. Copiez-le tel quel sur la liseuse.';
  }

  @override
  String einkUsbFailed(String error) {
    return 'Impossible de créer le zip : $error';
  }

  @override
  String get einkUsbEmpty =>
      'Aucun livre du compte ici pour l\'instant. Synchronisez d\'abord.';

  @override
  String get einkUsbSignIn => 'Connectez-vous d\'abord dans Synchronisation.';

  @override
  String get einkUsbHintDevice =>
      'Pour une liseuse à encre électronique sans réseau, à partir des livres de ce téléphone : rien n\'est téléchargé. 1. Choisissez des livres et créez un zip (enregistré dans le dossier Download du téléphone). 2. Copiez-le tel quel à la racine du stockage de la liseuse (ou dans son dossier Download), en USB via un ordinateur ou avec un câble OTG. 3. Dans LightLib E-ink, touchez \"Depuis l\'USB\". La position de lecture sur la liseuse y reste.';

  @override
  String get einkUsbTranslatedHintDevice =>
      'Les livres dont des traductions sont enregistrées sur ce téléphone partent traduits (les paragraphes non traduits restent dans l\'original).';

  @override
  String get einkUsbEmptyDevice =>
      'Aucun livre EPUB sur ce téléphone pour l\'instant.';

  @override
  String einkUsbSavedDownloads(String name) {
    return 'Enregistré dans Download sous $name.';
  }

  @override
  String einkUsbSavedApp(String path) {
    return 'Enregistré dans le dossier de l\'app ($path). Partagez-le pour le déplacer.';
  }

  @override
  String get einkUsbShare => 'Partager';

  @override
  String einkUsbMissing(String titles) {
    return 'Laissés de côté (fichier illisible) : $titles';
  }

  @override
  String get einkUsbFilter => 'Titre ou auteur';

  @override
  String get einkUsbTile =>
      'Zip des livres de ce téléphone pour une liseuse sans réseau';

  @override
  String get batchTranslate => 'Traduction par lots';

  @override
  String get batchTranslateChoiceTitle => 'Mode de traduction';

  @override
  String get batchTranslateRealtime => 'Maintenant (temps réel)';

  @override
  String get batchTranslateRealtimeHint =>
      'Lisible au fil de la traduction. Plein tarif.';

  @override
  String get batchTranslateBatch => 'Lot (moitié prix)';

  @override
  String get batchTranslateBatchHint =>
      'API Batch de Claude : moitié prix, en général fini en une heure (24 h au plus). Une notification vous prévient.';

  @override
  String get batchNeedsClaude =>
      'La traduction par lots nécessite Claude avec une clé API.';

  @override
  String batchQueued(int count) {
    return '$count livres ajoutés à la traduction par lots';
  }

  @override
  String get batchQueueTitle => 'Traduction par lots';

  @override
  String batchTranslationNoticeTitle(int count) {
    return 'Traduction par lots · $count livres';
  }

  @override
  String batchTranslationRequests(int done, int total) {
    return '$done requêtes sur $total traitées';
  }

  @override
  String batchTranslationWaiting(int count) {
    return 'Envoi de $count requêtes';
  }

  @override
  String get batchTranslationPreparing =>
      'Préparation des glossaires et des requêtes';

  @override
  String batchTranslationNoticeDone(int count) {
    return 'Traduction par lots terminée · $count livres';
  }

  @override
  String batchTranslationLeft(int count) {
    return '$count paragraphes non traduits';
  }

  @override
  String batchBookProgress(int done, int total) {
    return '$done/$total paragraphes';
  }

  @override
  String get batchStageQueued => 'En attente';

  @override
  String get batchStagePreparing => 'Création du glossaire';

  @override
  String get batchStageTranslating => 'Dans un lot';

  @override
  String get batchStageDone => 'Terminé';

  @override
  String get batchStageFailed => 'Échec';

  @override
  String get batchStageCanceled => 'Annulé';

  @override
  String get batchCancelAll => 'Tout arrêter';

  @override
  String get batchCancelAllConfirm =>
      'Les requêtes déjà traitées sont facturées et conservées. Le reste est annulé.';

  @override
  String get batchClearFinished => 'Effacer les terminés';

  @override
  String get batchFinishRest => 'Traduire le reste maintenant';

  @override
  String batchSaved(String amount) {
    return '$amount économisés aujourd\'hui grâce aux lots';
  }

  @override
  String get batchApiError =>
      'Impossible de joindre l\'API Batch. Nouvel essai en cours.';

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
