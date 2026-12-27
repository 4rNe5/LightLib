// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'LightLib';

  @override
  String get navHome => 'Inicio';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navMyLibrary => 'Mi biblioteca';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get add => 'Añadir';

  @override
  String get delete => 'Eliminar';

  @override
  String get retry => 'Reintentar';

  @override
  String get advancedSearch => 'Búsqueda avanzada';

  @override
  String get author => 'Autor';

  @override
  String get publisher => 'Editorial';

  @override
  String get searchLibraryHint =>
      'Buscar en la biblioteca (título, autor, editorial, año)';

  @override
  String get newCollection => 'Nueva colección';

  @override
  String get noResultsFound => 'No se encontraron resultados';

  @override
  String resultsFor(String query) {
    return 'Resultados para «$query»';
  }

  @override
  String get followSystem => 'Seguir el sistema';

  @override
  String get lightTheme => 'Tema claro';

  @override
  String get darkTheme => 'Tema oscuro';

  @override
  String get languageSetting => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del sistema';

  @override
  String get enableNotifications => 'Activar notificaciones';

  @override
  String get notificationsExplanation =>
      'LightLib necesita el permiso de notificaciones para mostrar el progreso de las descargas en segundo plano. Así puedes seguir tus descargas de libros aunque la aplicación esté minimizada.';

  @override
  String get maybeLater => 'Quizás más tarde';

  @override
  String get enable => 'Activar';

  @override
  String get statusUnread => 'Sin leer';

  @override
  String get statusInProgress => 'En progreso';

  @override
  String get statusCompleted => 'Completado';

  @override
  String get collectionNameHint => 'p. ej., Favoritos, Ciencia ficción';

  @override
  String get manageCollectionsHint =>
      'Mantén pulsado un libro para gestionar sus colecciones';

  @override
  String get results => 'Resultados';

  @override
  String get loading => 'Cargando...';

  @override
  String get unknown => 'Desconocido';

  @override
  String get about => 'Acerca de';

  @override
  String get aboutDescription =>
      'Una aplicación de código abierto para descargar y leer libros de bibliotecas en la sombra (Anna\'s Archive).';

  @override
  String get aboutForkNote =>
      'Versión bifurcada mantenida por warreth para uso personal y actualizaciones de la comunidad.';

  @override
  String get aboutOriginalNote =>
      'Aplicación original de dstark5 (https://github.com/dstark5/Openlib).';

  @override
  String get version => 'Versión';

  @override
  String get github => 'Github';

  @override
  String get thisForkByWarreth => 'Este fork (por warreth)';

  @override
  String get reportAnIssue => 'Informar de un problema';

  @override
  String get originalProject => 'Proyecto original (por dstark5)';

  @override
  String get licence => 'Licencia';

  @override
  String get gplLicense => 'Licencia GPL v3.0';

  @override
  String couldNotLaunch(String url) {
    return 'No se pudo abrir $url';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get searchProvidersSection => 'Fuentes de búsqueda';

  @override
  String get libraryInstancesSection => 'Biblioteca e instancias';

  @override
  String get appearanceSection => 'Apariencia';

  @override
  String get generalSection => 'General';

  @override
  String get readerSection => 'Lector';

  @override
  String get advancedSection => 'Avanzado';

  @override
  String get backupSection => 'Copia de seguridad';

  @override
  String get updatesSection => 'Actualizaciones';

  @override
  String get aboutSection => 'Acerca de';

  @override
  String get archiveInstance => 'Instancia de archivo';

  @override
  String get mirrorsAndProviders => 'Espejos y fuentes';

  @override
  String get fontSizeTitle => 'Tamaño de letra';

  @override
  String scaleValue(String value) {
    return 'Escala: ${value}x';
  }

  @override
  String get preview => 'Vista previa';

  @override
  String get storageLocation => 'Ubicación de almacenamiento';

  @override
  String get openPdfExternally => 'Abrir PDF externamente';

  @override
  String get useDefaultPdfViewer => 'Usar tu visor PDF predeterminado';

  @override
  String get openEpubExternally => 'Abrir EPUB externamente';

  @override
  String get useDefaultEpubReader => 'Usar tu lector EPUB predeterminado';

  @override
  String get manualDownloadButton => 'Botón de descarga manual';

  @override
  String get backgroundVerification => 'Verificar en segundo plano';

  @override
  String get backgroundVerificationHint =>
      'Resuelve comprobaciones DDoS de forma invisible. En algunos dispositivos falla - desactívalo para verificar en una ventana visible';

  @override
  String get backgroundVerificationFix =>
      'Si la verificación sigue fallando, desactiva \"Verificar en segundo plano\" en Ajustes: algunos dispositivos no pueden resolver comprobaciones de forma invisible.';

  @override
  String get showManualDownloadHint =>
      'Mostrar botón para iniciar descargas manualmente';

  @override
  String get donationKeyTitle => 'Clave de donación de Anna\'s Archive';

  @override
  String get enterKeyForFasterDownloads =>
      'Introduce la clave para descargas más rápidas';

  @override
  String get aboutOpenlib => 'Acerca de LightLib';

  @override
  String get redoOnboarding => 'Repetir la introducción';

  @override
  String get resetAppSetup => 'Restablecer la configuración y empezar de nuevo';

  @override
  String get exportLogs => 'Exportar registros';

  @override
  String get shareDiagnosticLogs =>
      'Compartir registros de diagnóstico (últimos 5 min)';

  @override
  String failedExportLogs(String error) {
    return 'Error al exportar registros: $error';
  }

  @override
  String get donationKeyDialog => 'Clave de donación';

  @override
  String get enterYourKey => 'Introduce tu clave';

  @override
  String get instanceChanged => 'Instancia cambiada correctamente';

  @override
  String rankingFailed(String error) {
    return 'Error al clasificar: $error';
  }

  @override
  String get autoRankInstances => 'Clasificar instancias automáticamente';

  @override
  String get sortBySpeedOnStartup =>
      'Ordenar automáticamente por velocidad al iniciar';

  @override
  String get rankInstancesNow => 'Clasificar instancias ahora';

  @override
  String onLatestVersion(String version) {
    return 'Ya tienes la última versión ($version)';
  }

  @override
  String failedCheckUpdates(String error) {
    return 'Error al buscar actualizaciones: $error';
  }

  @override
  String get includeBetaUpdates => 'Incluir versiones beta';

  @override
  String get getPreReleaseVersions => 'Obtener versiones preliminares';

  @override
  String get checkForUpdates => 'Buscar actualizaciones';

  @override
  String get backupSaved => 'Copia de seguridad guardada';

  @override
  String failedExportBackup(String error) {
    return 'Error al exportar la copia: $error';
  }

  @override
  String get backupRestored => 'Copia de seguridad restaurada';

  @override
  String failedImportBackup(String error) {
    return 'Error al importar la copia: $error';
  }

  @override
  String get atLeastOneSource => 'Se necesita al menos una fuente de búsqueda';

  @override
  String rankedFastest(String name, String time) {
    return '¡Clasificado! Más rápida: $name (${time}ms)';
  }

  @override
  String get rankingComplete => 'Clasificación completada';

  @override
  String get providerSourceOriginal =>
      'Se busca al final - protegido por DDoS-Guard';

  @override
  String get providerLibgenCatalog =>
      'Descargas rápidas y directas - se busca primero';

  @override
  String get providerZlibMirrors =>
      'Los espejos rotan; puede requerir inicio de sesión';

  @override
  String get themeTitle => 'Tema';

  @override
  String get saveBackupTitle => 'Guardar copia de seguridad';

  @override
  String get pickBackupFile => 'Elegir un archivo de copia';

  @override
  String get notABackup =>
      'Ese archivo no es una copia de seguridad de LightLib';

  @override
  String get donationKeyHelper =>
      'Se usa para descargas más rápidas en Anna\'s Archive';

  @override
  String get mirrorsTestedRanked =>
      'Espejos probados y clasificados por velocidad';

  @override
  String testingFailed(String error) {
    return 'Error al probar: $error';
  }

  @override
  String get addCustomMirror => 'Añadir espejo personalizado';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get nameHint => 'p. ej., Mi espejo de LibGen';

  @override
  String get serviceLabel => 'Servicio';

  @override
  String get urlLabel => 'URL';

  @override
  String get urlHint => 'https://example.com';

  @override
  String get pleaseFillAllFields => 'Rellena todos los campos';

  @override
  String get enterValidUrl => 'Introduce una URL válida con http:// o https://';

  @override
  String get mirrorAdded => 'Espejo añadido correctamente';

  @override
  String get deleteMirror => 'Eliminar espejo';

  @override
  String deleteMirrorConfirm(String name) {
    return '¿Seguro que quieres eliminar «$name»?';
  }

  @override
  String get mirrorDeleted => 'Espejo eliminado';

  @override
  String get cannotDeleteDefaultMirrors =>
      'No se pueden eliminar los espejos predeterminados';

  @override
  String get manageMirrors => 'Gestionar espejos';

  @override
  String get noMirrorsAvailable => 'No hay espejos disponibles';

  @override
  String errorLabel(String error) {
    return 'Error: $error';
  }

  @override
  String get addMirror => 'Añadir espejo';

  @override
  String get testRankMirrors => 'Probar y clasificar espejos por velocidad';

  @override
  String get unreachable => 'inaccesible';

  @override
  String get open => 'Abrir';

  @override
  String get unableToOpenFile => '¡No se pudo abrir el archivo!';

  @override
  String get openInSite => 'Abrir en el sitio';

  @override
  String get bookDeleted => '¡Libro eliminado!';

  @override
  String get deleteBook => 'Eliminar libro';

  @override
  String get deletePermanentWarning =>
      'Esto es permanente y no se puede deshacer';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get showBlockedContent => 'Mostrar contenido de la página bloqueada';

  @override
  String get verifyInBrowser => 'Verificar en el navegador';

  @override
  String get manualVerificationRequired => 'Verificación manual requerida';

  @override
  String get systemBrowser => 'Navegador del sistema';

  @override
  String get embeddedBrowser => 'Navegador integrado';

  @override
  String get unableToOpenVerification =>
      'No se pudo abrir la página de verificación - no hay URL disponible';

  @override
  String get blockedPageContent => 'Contenido de la página bloqueada';

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get gotIt => '¡Entendido!';

  @override
  String get copy => 'Copiar';

  @override
  String get tryUsingVpn => 'Prueba a usar una VPN';

  @override
  String get trending => 'Tendencias';

  @override
  String get genres => 'Géneros';

  @override
  String get copiedBookPath => 'Ruta del libro copiada al portapapeles';

  @override
  String get pauseDownload => 'Pausar descarga';

  @override
  String get resumeDownload => 'Reanudar descarga';

  @override
  String get cancelDownload => 'Cancelar descarga';

  @override
  String get copiedBookLink => 'Enlace del libro copiado al portapapeles';

  @override
  String get noMirrors => '¡No hay espejos disponibles!';

  @override
  String get downloadLinksFailed =>
      'No se pudieron obtener los enlaces de descarga. Inténtalo de nuevo o elige otra fuente.';

  @override
  String get addToMyLibrary => 'Añadir a mi biblioteca';

  @override
  String get downloadStartedBackground => 'Descarga iniciada en segundo plano';

  @override
  String get bookDownloaded => '¡Libro descargado!';

  @override
  String get selectStorageToContinue =>
      'Selecciona una carpeta de almacenamiento para continuar';

  @override
  String get getStarted => 'Comenzar';

  @override
  String get next => 'Siguiente';

  @override
  String get welcomeTitle => 'Bienvenido a LightLib';

  @override
  String get welcomeSubtitle =>
      'Japanese light novels as they were written, with a translation beside them. A few choices first.';

  @override
  String get whereToStoreBooks => '¿Dónde guardamos tus libros?';

  @override
  String get noPathSelected => 'Ninguna ruta seleccionada';

  @override
  String get selectFolder => 'Elegir carpeta';

  @override
  String get storageScanNote =>
      'Solo buscaremos archivos PDF/EPUB en esta carpeta. No se escanean subcarpetas.';

  @override
  String get automaticUpdates => 'Actualizaciones automáticas';

  @override
  String get enableAutoUpdates => 'Activar actualizaciones automáticas';

  @override
  String get autoUpdatesFdroidNote =>
      'No se recomienda si instalaste desde F-Droid (F-Droid gestiona las actualizaciones).';

  @override
  String get enableBetaUpdatesOnboarding => 'Activar versiones beta';

  @override
  String get betaUpdatesNote =>
      'Recibir versiones preliminares (beta) cuando estén disponibles.';

  @override
  String get supportAnnasArchive => 'Apoyar a Anna\'s Archive';

  @override
  String get donationPitch =>
      'Donar a Anna\'s Archive permite descargas más rápidas y les ayuda a mantener el servicio para todos. Puedes introducir tu clave secreta abajo.';

  @override
  String get annasSecretKey => 'Clave secreta de Anna\'s Archive';

  @override
  String get supportThisApp => 'Apoyar esta aplicación';

  @override
  String get sponsorPitch =>
      'Si te gusta esta aplicación, considera apoyar su desarrollo. ¡Me ayuda a dedicar más tiempo a mejorarla!';

  @override
  String get sponsorOnGithub => 'Patrocinar en GitHub';

  @override
  String get stayUpdated => 'Mantente al día';

  @override
  String get notifyOnComplete => 'Recibir aviso cuando terminen las descargas.';

  @override
  String get chooseTheme => 'Elige un tema';

  @override
  String get lightThemeShort => 'Claro';

  @override
  String get darkThemeShort => 'Oscuro';

  @override
  String get verifyingAccess => 'Verificando acceso';

  @override
  String get done => 'Hecho';

  @override
  String get nothingToRead => 'Nada que leer en esta página';

  @override
  String get noVoiceAvailable => 'No hay voz disponible para leer en voz alta';

  @override
  String get pauseReadingAloud => 'Pausar lectura en voz alta';

  @override
  String get resumeReadingAloud => 'Leer en voz alta';

  @override
  String get stopReadingAloud => 'Detener lectura en voz alta';

  @override
  String get speechSpeed => 'Velocidad del habla';

  @override
  String get decreaseFontSize => 'Reducir tamaño de letra';

  @override
  String get increaseFontSize => 'Aumentar tamaño de letra';

  @override
  String get close => 'Cerrar';

  @override
  String get sortLibrary => 'Ordenar biblioteca';

  @override
  String get reloadHealthData => 'Recargar datos de salud';

  @override
  String addServiceMirror(String title) {
    return 'Añadir un espejo de $title';
  }

  @override
  String get deleteMirrorTooltip => 'Eliminar espejo';

  @override
  String get ttsEngineMissing =>
      'No se encontró ningún motor de síntesis de voz. Instala uno (p. ej. Servicios de voz) en los ajustes del sistema.';

  @override
  String get previousPage => 'Página anterior';

  @override
  String get nextPage => 'Página siguiente';

  @override
  String searchingOn(String source) {
    return 'Resultados de $source';
  }

  @override
  String get sourceLibgen => 'LibGen';

  @override
  String get sourceZlib => 'Z-Library';

  @override
  String get sourceAnnas => 'Anna\'s Archive';

  @override
  String downloadFrom(String source) {
    return 'Descargando desde $source';
  }

  @override
  String get tryingNextSource =>
      'Sin resultados aquí, probando la siguiente fuente…';

  @override
  String get slowMirrorsSkipped => 'Usando espejos más rápidos';

  @override
  String whatsNewTitle(String version) {
    return 'Novedades de $version';
  }

  @override
  String get whatsNewIntro =>
      'LightLib se ha actualizado. Esto es lo que cambió.';

  @override
  String get whatsNewTabFeatures => 'Nuevas funciones';

  @override
  String get whatsNewTabSources => 'Fuentes y mirrors';

  @override
  String get whatsNewProvidersHint =>
      'Esta versión añade nuevos proveedores de búsqueda y mirrors. Actualiza tu lista para eliminar los mirrors muertos y añadir los nuevos; los tres proveedores quedarán activados.';

  @override
  String get whatsNewUpdateInstances => 'Actualizar lista de mirrors';

  @override
  String get whatsNewInstancesUpdated => 'Lista de mirrors actualizada';

  @override
  String get whatsNewContinue => 'Continuar';

  @override
  String get whatsNewFeatureSpeed =>
      'Las descargas empiezan más rápido: sin sondear mirrors, servidores rápidos primero y las puertas IPFS lentas al final.';

  @override
  String get whatsNewFeatureSourceLabels =>
      'Cada resultado de búsqueda y cada descarga muestra ahora de qué catálogo proviene.';

  @override
  String get whatsNewFeatureCovers =>
      'Las portadas de LibGen que faltan se obtienen de la página de detalle del libro.';

  @override
  String get zlibRecommendationsTitle => 'También te puede interesar';

  @override
  String get zlibRecommendationsLoadMore => 'Cargar más';

  @override
  String get zlibRecommendationsLoadFailed =>
      'No se pudieron cargar más libros';

  @override
  String get searchingSources => 'Buscando…';

  @override
  String searchingSource(String source) {
    return 'Buscando en $source…';
  }

  @override
  String tryingNextSourceNamed(String previous, String source) {
    return 'Nada en $previous, probando $source…';
  }

  @override
  String get translationTranslate => 'Traducir';

  @override
  String get translationShowOriginal => 'Ver original';

  @override
  String get translationNoModel =>
      'Aún no hay ningún modelo de traducción instalado.';

  @override
  String get translationNoGeminiKey =>
      'Añade una clave de API de Gemini para traducir.';

  @override
  String get translationOpenSettings => 'Configurar';

  @override
  String get translationLoadingModel =>
      'Preparando el modelo de traducción… (la primera vez puede tardar unos minutos)';

  @override
  String translationTranslating(int count, String device) {
    return 'Traduciendo · quedan $count · $device';
  }

  @override
  String translationReady(String device) {
    return 'Traducido en este dispositivo · $device';
  }

  @override
  String get translationPaused => 'Traducción en pausa';

  @override
  String get translationFailed => 'El modelo de traducción no pudo ejecutarse.';

  @override
  String get translationSettingsTitle => 'Traducción en el dispositivo';

  @override
  String get translationSettingsSubtitle =>
      'Traduce libros en el lector con un modelo de IA local';

  @override
  String get translationTargetLanguage => 'Traducir a';

  @override
  String get translationModels => 'Modelos';

  @override
  String get translationModelsHint =>
      'LiteRT usa la GPU y recurre a la CPU. El archivo GGUF es para móviles donde LiteRT no funciona.';

  @override
  String get translationRecommended => 'recomendado';

  @override
  String get translationDownload => 'Descargar';

  @override
  String translationDownloadConfirm(String size) {
    return 'Se descargarán $size. Usa Wi-Fi si puedes. El archivo se queda en este dispositivo.';
  }

  @override
  String get translationVerifying => 'Verificando el archivo…';

  @override
  String translationDownloadFailed(String error) {
    return 'La descarga falló: $error';
  }

  @override
  String get translationInUse => 'En uso';

  @override
  String get translationUse => 'Usar';

  @override
  String get translationDeleteConfirm =>
      '¿Borrar este archivo de modelo del dispositivo?';

  @override
  String get translationImportModel =>
      'Importar un archivo de modelo (.litertlm / .gguf)';

  @override
  String get translationNotAModel => 'Elige un archivo .litertlm o .gguf.';

  @override
  String get translationImported => 'Modelo importado y seleccionado.';

  @override
  String get translationImportFailed =>
      'No se pudo importar el archivo de modelo.';

  @override
  String get translationBatteryNote =>
      'Solo se traducen los párrafos en pantalla y algunos siguientes, y el resultado se guarda. La traducción se pausa en segundo plano.';

  @override
  String get translationClearCache => 'Borrar traducciones guardadas';

  @override
  String get translationCacheCleared => 'Traducciones guardadas borradas.';

  @override
  String get importBooks => 'Importar EPUB / PDF';

  @override
  String get importBooksFailed => 'No se pudo abrir el selector de archivos.';

  @override
  String importBooksResult(int imported, int existing, int failed) {
    return 'Añadidos $imported · ya en la biblioteca $existing · fallidos $failed';
  }

  @override
  String get translationAutoLibrary =>
      'Traducir los libros de la biblioteca en segundo plano';

  @override
  String get translationAutoLibraryHint =>
      'Desactivado hasta que lo actives. Lento y suave: descansa tras cada párrafo, espera mientras lees o si el teléfono está caliente o con poca batería, y sigue con una notificación al salir de la app. Las traducciones se guardan junto a cada libro.';

  @override
  String get translationBookDone => 'Listo';

  @override
  String get readerViewOptions => 'Vista';

  @override
  String get readerLayoutScroll => 'Desplazamiento';

  @override
  String get readerLayoutPagesLtr => 'Páginas (izquierda a derecha)';

  @override
  String get readerLayoutPagesRtl => 'Páginas (derecha a izquierda, manga)';

  @override
  String get readerFonts => 'Fuentes';

  @override
  String get fontsSettingsSubtitle =>
      'Fuentes para texto coreano, japonés y latino';

  @override
  String get fontsHint =>
      'Cada escritura usa su propia fuente. Las Google Fonts se descargan una vez y luego funcionan sin conexión. También puedes importar un archivo .ttf u .otf.';

  @override
  String get fontKorean => 'Texto coreano';

  @override
  String get fontJapanese => 'Texto japonés';

  @override
  String get fontLatin => 'Texto latino';

  @override
  String get fontSystem => 'Predeterminada del sistema';

  @override
  String get fontFile => 'archivo';

  @override
  String get fontImport => 'Importar un archivo de fuente (.ttf / .otf)';

  @override
  String fontImported(String family) {
    return 'Fuente importada: $family';
  }

  @override
  String get fontImportFailed => 'No se pudo importar la fuente.';

  @override
  String get readerThemesSettings => 'Temas y ajustes';

  @override
  String get readerThemeOriginal => 'Original';

  @override
  String get readerThemePaper => 'Papel';

  @override
  String get readerThemeCalm => 'Calma';

  @override
  String get readerThemeQuiet => 'Silencio';

  @override
  String get readerThemeBold => 'Negrita';

  @override
  String get readerThemeNight => 'Noche';

  @override
  String get readerLayout => 'Diseño';

  @override
  String get readerLayoutPagesShort => 'Páginas';

  @override
  String get readerLayoutMangaShort => 'Manga';

  @override
  String get readerFont => 'Fuente';

  @override
  String get readerAllFonts => 'Fuentes por idioma';

  @override
  String get readerCustomize => 'Personalizar';

  @override
  String get readerFontSize => 'Tamaño del texto';

  @override
  String get readerLineSpacing => 'Interlineado';

  @override
  String get readerLetterSpacing => 'Espaciado entre caracteres';

  @override
  String get readerMargins => 'Márgenes';

  @override
  String get readerJustify => 'Justificar texto';

  @override
  String get readerBoldText => 'Texto en negrita';

  @override
  String get readerReset => 'Restablecer';

  @override
  String get readerContents => 'Índice';

  @override
  String get libraryContinueReading => 'Seguir leyendo';

  @override
  String get libraryAllBooks => 'Todos los libros';

  @override
  String libraryBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros',
      one: '1 libro',
    );
    return '$_temp0';
  }

  @override
  String get libraryNoMatches => 'Ningún libro coincide con los filtros';

  @override
  String get libraryEmpty => 'Tu biblioteca está vacía';

  @override
  String get libraryEmptyHint =>
      'Importa tus archivos EPUB o PDF para empezar a leer.';

  @override
  String get bookGenre => 'Género';

  @override
  String get bookCollections => 'Colecciones';

  @override
  String get genreAll => 'Todos';

  @override
  String get genreNone => 'Sin género';

  @override
  String get genreLightNovel => 'Novela ligera';

  @override
  String get genreComic => 'Cómics';

  @override
  String get genreNovel => 'Novela';

  @override
  String get genreEnglishNovel => 'Novela en inglés';

  @override
  String get genreEssay => 'Ensayo';

  @override
  String get genreScience => 'Ciencia';

  @override
  String get genreHumanities => 'Humanidades';

  @override
  String get genreBusiness => 'Negocios';

  @override
  String get genrePaper => 'Artículos científicos';

  @override
  String get genreTextbook => 'Libros de texto';

  @override
  String get genreOther => 'Otros';

  @override
  String get translationLightNovelStyle => 'Estilo de novela ligera';

  @override
  String get translationLightNovelStyleHint =>
      'Conserva el registro formal e informal, las muletillas de los personajes, los honoríficos y las onomatopeyas. Desactívalo para no ficción. Cada estilo guarda sus propias traducciones.';

  @override
  String get libraryBookOptions => 'Opciones del libro';

  @override
  String get libraryRecentlyAdded => 'Añadidos recientemente';

  @override
  String get libraryReadingNow => 'Leyendo ahora';

  @override
  String libraryFinishedCount(int count) {
    return '$count terminados';
  }

  @override
  String get recentSearches => 'Búsquedas recientes';

  @override
  String get clearAll => 'Borrar todo';

  @override
  String get removeFromHistory => 'Quitar del historial';

  @override
  String get searchHistoryFill => 'Editar búsqueda';

  @override
  String get showMore => 'Mostrar más';

  @override
  String get showLess => 'Mostrar menos';

  @override
  String get searchHistorySection => 'Historial de búsqueda';

  @override
  String get saveSearchHistory => 'Guardar historial de búsqueda';

  @override
  String get saveSearchHistoryHint =>
      'Mostrar búsquedas recientes en la pestaña Buscar';

  @override
  String get clearSearchHistory => 'Borrar historial de búsqueda';

  @override
  String savedSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count búsquedas guardadas',
      one: '1 búsqueda guardada',
      zero: 'Sin búsquedas guardadas',
    );
    return '$_temp0';
  }

  @override
  String get searchHistoryCleared => 'Historial borrado';

  @override
  String get themeSystemShort => 'Sistema';

  @override
  String get themeLightShort => 'Claro';

  @override
  String get themeDarkShort => 'Oscuro';

  @override
  String get recapTitle => 'Registro de lectura';

  @override
  String get recapCheckpoints => 'Hitos';

  @override
  String get recapBooksUnit => '';

  @override
  String get recapDaysUnit => '';

  @override
  String get recapAllCheckpoints => '¡Todos los hitos logrados!';

  @override
  String recapToNextCheckpoint(int remaining, int next) {
    return 'Faltan $remaining para $next';
  }

  @override
  String get recapStreak => 'días seguidos';

  @override
  String get recapStreakStart => 'Lee hoy para empezar';

  @override
  String recapLongestStreak(int days) {
    return 'Récord: $days d';
  }

  @override
  String get recapLastFourWeeks => 'Últimas 4 semanas';

  @override
  String recapReadingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días de lectura',
      one: '1 día de lectura',
    );
    return '$_temp0';
  }

  @override
  String recapMonthTitle(String monthName) {
    return 'Resumen de $monthName';
  }

  @override
  String get recapFinishedThisMonth => 'terminados este mes';

  @override
  String get recapGenreMix => 'Mezcla de géneros';

  @override
  String get translationPromptFormat => 'Formato de instrucciones';

  @override
  String get translationPromptFormatHint =>
      'Cómo se redactan las peticiones para este modelo. Los modelos de traducción funcionan mejor con el formato con el que se entrenaron; Automático lo elige según el modelo.';

  @override
  String promptFormatAuto(String format) {
    return 'Automático ($format)';
  }

  @override
  String get promptFormatGeneral => 'General (Gemma y otros)';

  @override
  String get promptFormatHyMt => 'Modelo de traducción Hy-MT';

  @override
  String get promptFormatJaKo => 'Modelo de diálogo japonés→coreano';

  @override
  String get promptFormatKoreanOnly =>
      'Este formato solo traduce al coreano. Para otros idiomas se usa el formato general.';

  @override
  String translationSomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron traducir $count párrafos',
      one: 'No se pudo traducir 1 párrafo',
    );
    return '$_temp0';
  }

  @override
  String get translationReadyPlain => 'Traducido en el dispositivo';

  @override
  String translationNeedsRam(int gb) {
    return 'RAM de $gb GB o más';
  }

  @override
  String get translationFaster => 'más rápido';

  @override
  String get translationChargingOnly => 'Solo mientras se carga';

  @override
  String get translationChargingOnlyHint =>
      'Espera a un cargador, para no gastar batería en ello.';

  @override
  String get translationDevice => 'Procesador';

  @override
  String get translationDeviceAuto => 'GPU primero (más rápido)';

  @override
  String get translationDeviceCpu => 'CPU (la GPU queda para la pantalla)';

  @override
  String get translationDeviceHint =>
      'Si el desplazamiento se entrecorta al traducir, prueba la CPU: más lenta, pero la pantalla conserva la GPU.';

  @override
  String get translationNoticeChannel => 'Traducción en segundo plano';

  @override
  String get translationNoticeTitle => 'Traduciendo libros de la biblioteca';

  @override
  String translationNoticeProgress(String title, int percent) {
    return '$title · $percent %';
  }

  @override
  String translationNoticeCount(int done, int total, int book, int books) {
    return '$done/$total párrafos · libro $book de $books';
  }

  @override
  String get translationNoticeStop => 'Detener';

  @override
  String get translationNoticeDone => 'Traducción de la biblioteca terminada';

  @override
  String translationNoticeDoneCount(int count) {
    return 'Libros traducidos: $count';
  }

  @override
  String get translationWaitReading => 'Esperando mientras lees';

  @override
  String get translationWaitAppClosed => 'Continúa cuando la app esté abierta';

  @override
  String get translationWaitWarm => 'El teléfono está caliente, en pausa';

  @override
  String get translationWaitBattery => 'Batería baja, en pausa hasta cargar';

  @override
  String get translationWaitPowerSave => 'Ahorro de batería activado, en pausa';

  @override
  String get translationWaitCharger => 'Esperando un cargador';

  @override
  String get readerWriting => 'Dirección del texto';

  @override
  String get readerWritingAuto => 'Libro';

  @override
  String get readerWritingHorizontal => 'Horizontal';

  @override
  String get readerWritingVertical => 'Vertical';

  @override
  String get readerLoadFailed => 'No se pudo mostrar este libro.';

  @override
  String get readerOpenSimple => 'Abrir en el lector simple';

  @override
  String get ok => 'Aceptar';

  @override
  String get downloadPreparing => 'Preparando…';

  @override
  String get downloadStartedTitle => 'Descarga iniciada';

  @override
  String get downloadStartedBody =>
      'Se añadirá a tu biblioteca al terminar. La notificación muestra el progreso.';

  @override
  String get downloadFastBadge => 'Descarga rápida';

  @override
  String get downloadNotStartedTitle => 'No se pudo iniciar la descarga';

  @override
  String get updateAvailableTitle => 'Hay una nueva versión';

  @override
  String get updateReadyTitle => 'Actualización lista para instalar';

  @override
  String get updateChangesTitle => 'Cambios';

  @override
  String get updateNoNotes => 'Esta compilación no tiene notas de cambios.';

  @override
  String get updateDownloading => 'Descargando…';

  @override
  String get updateDownloadFailed => 'No se pudo descargar la actualización.';

  @override
  String get updateDownloadInstall => 'Descargar e instalar';

  @override
  String updateDownloadInstallSize(String size) {
    return 'Descargar e instalar · $size';
  }

  @override
  String get updateInstallNow => 'Instalar ahora';

  @override
  String get updateLater => 'Más tarde';

  @override
  String get updateViewOnGithub => 'GitHub';

  @override
  String get updateAction => 'Actualizar';

  @override
  String get autoDownloadUpdates => 'Descargar actualizaciones automáticamente';

  @override
  String get autoDownloadUpdatesHint =>
      'Las nuevas compilaciones se descargan por Wi-Fi, listas para instalar';

  @override
  String get releaseHistoryTitle => 'Historial de actualizaciones';

  @override
  String get releaseHistoryHint =>
      'Todas las compilaciones publicadas en GitHub';

  @override
  String get releaseHistoryFailed =>
      'No se pudo cargar el historial de actualizaciones.';

  @override
  String get releaseLatest => 'Más reciente';

  @override
  String get releaseInstalled => 'Instalada';

  @override
  String get widgetEmptyLibrary =>
      'Los libros que añadas a tu biblioteca aparecerán aquí';

  @override
  String get widgetNextUp => 'Siguiente';

  @override
  String get glossaryTitle => 'Glosario';

  @override
  String get glossaryHint =>
      'Todas las traducciones escriben así estos nombres y términos. Toca uno para cambiarlo.';

  @override
  String get glossaryMaking => 'Leyendo el libro para crear su glosario…';

  @override
  String get glossaryEmpty =>
      'Aún no hay glosario. Se crea al traducir este libro.';

  @override
  String get glossaryRemake => 'Volver a crear';

  @override
  String get glossaryKindPerson => 'Persona';

  @override
  String get glossaryKindPlace => 'Lugar';

  @override
  String get glossaryKindTerm => 'Término';

  @override
  String get glossaryGenderMale => 'Hombre';

  @override
  String get glossaryGenderFemale => 'Mujer';

  @override
  String get glossaryGenderUnknown => 'Desconocido';

  @override
  String get glossaryKorean => 'Se escribe';

  @override
  String get japanLightNovels => 'Novelas ligeras';

  @override
  String get japanNewLiterature => 'Novelas web publicadas';

  @override
  String get japanManga => 'Manga';

  @override
  String get storageNotWritable =>
      'No se pueden guardar libros en esa carpeta. Elige la carpeta de la app o una dentro de Download o Documents.';

  @override
  String get priorityTranslate => 'Traducir el libro entero';

  @override
  String get priorityTranslateHint =>
      'Antes que cualquier otro libro y sin descansos hasta terminar, también con la pantalla apagada. Solo se detiene si el teléfono se calienta mucho.';

  @override
  String get priorityTranslating => 'Traduciendo este libro primero';

  @override
  String get priorityTranslateDone => 'Traducido';

  @override
  String get priorityTranslatePreparing => 'Preparando…';

  @override
  String get priorityTranslateNoModel =>
      'Instala primero un modelo de traducción (Ajustes > Traducción en el dispositivo)';

  @override
  String priorityTranslateProgress(int done, int total, int percent) {
    return '$done/$total párrafos · $percent %';
  }

  @override
  String translationNoticeBookDone(String title) {
    return '«$title» está traducido';
  }

  @override
  String get coverHide => 'Ocultar portada';

  @override
  String get coverShow => 'Mostrar portada';

  @override
  String get coverHideHint =>
      'La biblioteca, la página del libro y los widgets muestran el título en su lugar';

  @override
  String get translationEngine => 'Motor de traducción';

  @override
  String get translationEngineDevice => 'En el dispositivo';

  @override
  String get translationEngineGemini => 'Gemini';

  @override
  String get translationEngineGeminiHint =>
      'Google Gemini traduce por internet: un libro en minutos, mejor que el modelo del teléfono.';

  @override
  String get geminiKey => 'Clave de API';

  @override
  String get geminiKeyHint =>
      'Gratis en Google AI Studio (aistudio.google.com/apikey). Nunca en copias de seguridad; con la sincronización iniciada se comparte con tus otros dispositivos (Ajustes → Sincronización).';

  @override
  String geminiKeySaved(String hint) {
    return 'Clave guardada $hint';
  }

  @override
  String get geminiGetKey => 'Obtener clave';

  @override
  String get geminiTest => 'Guardar y probar';

  @override
  String get geminiTestOk => 'Conectado';

  @override
  String get geminiTestBadKey => 'La clave no funciona';

  @override
  String geminiTestFailed(String error) {
    return 'No se pudo conectar: $error';
  }

  @override
  String get geminiModel => 'Modelo';

  @override
  String geminiModelInfo(int rpd, String input, String output) {
    return 'Gratis: unas $rpd solicitudes al día · de pago \$$input / \$$output por 1 M de tokens';
  }

  @override
  String get geminiUsageTitle => 'Uso de hoy';

  @override
  String geminiUsageResets(String time) {
    return 'Se reinicia a las $time (medianoche del Pacífico de EE. UU.)';
  }

  @override
  String geminiUsageRequests(int count, int limit) {
    return 'Solicitudes $count / $limit';
  }

  @override
  String geminiUsageRequestsEstimate(int count, int limit) {
    return 'Solicitudes $count (límite gratis unas $limit)';
  }

  @override
  String geminiUsageOther(String model, int count, int limit) {
    return '$model: hoy $count / $limit solicitudes';
  }

  @override
  String geminiUsageTokens(String input, String output) {
    return 'Tokens entrada $input · salida $output';
  }

  @override
  String geminiUsageParagraphs(int count) {
    return 'Párrafos traducidos $count';
  }

  @override
  String geminiUsageBlocked(int safety, int prohibited) {
    return 'Bloqueados por filtros $safety · rechazados por política $prohibited';
  }

  @override
  String geminiUsageOnDevice(int count) {
    return 'Traducidos en el dispositivo $count';
  }

  @override
  String get geminiTierFree => 'Nivel gratuito';

  @override
  String get geminiTierPaid => 'Nivel de pago';

  @override
  String get geminiTierUnknown =>
      'Nivel aún desconocido (se muestra al llegar a un límite)';

  @override
  String geminiCost(String cost) {
    return 'A precios de pago: $cost';
  }

  @override
  String get geminiExhausted =>
      'La cuota de hoy se agotó: el dispositivo traduce hasta que se reinicie.';

  @override
  String get geminiSafety => 'Filtros de seguridad';

  @override
  String get geminiSafetyHint =>
      'Para libros +15 o para adultos, déjalos desactivados. Lo que Google siempre bloquea (como lo que pone en peligro a menores) sigue bloqueado; esos párrafos quedan en el original.';

  @override
  String get geminiHarmHarassment => 'Acoso';

  @override
  String get geminiHarmHate => 'Discurso de odio';

  @override
  String get geminiHarmSexual => 'Contenido sexual';

  @override
  String get geminiHarmDangerous => 'Contenido peligroso';

  @override
  String get geminiBlockOff => 'Desactivado';

  @override
  String get geminiBlockOnlyHigh => 'Solo alto';

  @override
  String get geminiBlockMedium => 'Medio y superior';

  @override
  String get geminiBlockLow => 'Bajo y superior';

  @override
  String get geminiDeviceFallback =>
      'Seguir en el dispositivo si Gemini no puede';

  @override
  String get geminiDeviceFallbackHint =>
      'Cuota agotada, un filtro, sin conexión: solo esos párrafos, con el modelo del teléfono.';

  @override
  String get geminiPolish => 'Pulir frases rígidas';

  @override
  String get geminiPolishHint =>
      'Los párrafos que suenan traducidos palabra por palabra se envían otra vez a Gemini. Más solicitudes y tokens.';

  @override
  String get geminiConcurrency => 'Solicitudes a la vez';

  @override
  String get geminiPrivacyNote =>
      'El texto del libro se envía a Google. En el nivel gratuito Google puede usarlo para mejorar sus productos; en el de pago no.';

  @override
  String get geminiThinking => 'Razonamiento';

  @override
  String get geminiThinkingSpeed => 'Velocidad';

  @override
  String get geminiThinkingBalanced => 'Equilibrado';

  @override
  String get geminiThinkingQuality => 'Calidad';

  @override
  String get geminiThinkingHint =>
      'Cuanto más piensa el modelo antes de responder, mejor capta los matices, y más tarda y cuesta cada solicitud (el razonamiento se cobra como salida).';

  @override
  String get translationClearBook => 'Borrar las traducciones de este libro';

  @override
  String get translationClearBookConfirm =>
      'Se borran todas las traducciones guardadas de este libro. Al leerlo o con «Traducir el libro entero» se traduce de nuevo.';

  @override
  String get translationClearBookDone => 'Traducciones borradas';

  @override
  String get translationExport => 'Exportar EPUB traducido';

  @override
  String get translationExportNone => 'Aún no hay nada traducido de este libro';

  @override
  String translationExportDone(int translated, int total) {
    return 'EPUB creado con $translated de $total párrafos traducidos';
  }

  @override
  String get translationExportFailed => 'No se pudo exportar este libro';

  @override
  String get studyTitle => 'Estudio';

  @override
  String get studyTranslationLayout => 'Mostrar traducción';

  @override
  String get studyLayoutReplace => 'En su lugar';

  @override
  String get studyLayoutBelow => 'Debajo';

  @override
  String get studyLayoutHidden => 'Al tocar';

  @override
  String get studyLayoutHint =>
      'Debajo y Al tocar dejan el libro en su idioma, con la traducción bajo cada párrafo.';

  @override
  String get studyFurigana => 'Furigana';

  @override
  String get studyFuriganaOff => 'No';

  @override
  String get studyFuriganaHard => 'Sobre mi nivel';

  @override
  String get studyFuriganaAll => 'Todas';

  @override
  String get studyLevel => 'Mi nivel';

  @override
  String get studyWordTap => 'Tocar una palabra para ver su significado';

  @override
  String get studyWordTapHint => 'Los bordes siguen pasando página.';

  @override
  String get studyTools => 'Herramientas de palabras';

  @override
  String studyToolsDownload(String size) {
    return 'Descargar ($size)';
  }

  @override
  String get studyToolsWhy =>
      'Furigana, tocar palabras y la dificultad de un libro necesitan un diccionario japonés (kuromoji), descargado una vez.';

  @override
  String studyToolsDownloading(int percent) {
    return 'Descargando… $percent %';
  }

  @override
  String get studyToolsFailed => 'No se pudo descargar';

  @override
  String get studyToolsReady => 'Listo';

  @override
  String get studyDifficulty => 'Dificultad de este libro';

  @override
  String get studyWordBook => 'Vocabulario';

  @override
  String get studySelectHint =>
      'Mantén pulsado el texto para ver el significado de una palabra o la explicación de una frase.';

  @override
  String get studyMeaning => 'Significado';

  @override
  String get studyExplain => 'Explicar';

  @override
  String get studyAddWord => 'Añadir al vocabulario';

  @override
  String get studyWordAdded => 'En el vocabulario';

  @override
  String get studyLookingUp => 'Buscando…';

  @override
  String get studyExplaining => 'Explicando…';

  @override
  String get studyNoEngine =>
      'Configura la traducción (un modelo en el teléfono o Gemini) para buscar palabras.';

  @override
  String get studyNoAnswer => 'No llegó respuesta.';

  @override
  String get studyOtherMeanings => 'También';

  @override
  String get studyKanji => 'Kanji';

  @override
  String get studyNotOnList => 'Fuera del JLPT';

  @override
  String get studySentence => 'Frase';

  @override
  String get studyTranslation => 'Traducción';

  @override
  String get studyWords => 'Palabras';

  @override
  String get studyGrammar => 'Gramática';

  @override
  String get studyNuance => 'Matiz';

  @override
  String studyAnalyzing(int percent) {
    return 'Leyendo el libro… $percent %';
  }

  @override
  String get studyAnalysisFailed => 'No se pudo leer el libro';

  @override
  String get studyLevelShare => 'Palabras por nivel JLPT';

  @override
  String studyHarderShare(int percent, String level) {
    return 'El $percent % de las palabras listadas supera $level';
  }

  @override
  String get studyFrequentHard => 'Palabras frecuentes sobre tu nivel';

  @override
  String studyTimes(int count) {
    return '$count×';
  }

  @override
  String studyAddAll(int count) {
    return 'Añadir $count al vocabulario';
  }

  @override
  String studyAddedCount(int count) {
    return '$count palabras añadidas';
  }

  @override
  String get studyToday => 'Hoy';

  @override
  String studyStreak(int days) {
    return '$days días seguidos';
  }

  @override
  String studyLookedUp(int count) {
    return '$count buscadas';
  }

  @override
  String studyExplainedCount(int count) {
    return '$count explicadas';
  }

  @override
  String studyReviewedCount(int count) {
    return '$count repasadas';
  }

  @override
  String studyCharsRead(int count) {
    return '$count caracteres en original';
  }

  @override
  String studyDue(int count) {
    return '$count pendientes';
  }

  @override
  String get studyStartReview => 'Repasar';

  @override
  String get studyNothingDue => 'Nada que repasar ahora';

  @override
  String get studyEmpty => 'Las palabras que añadas al leer aparecen aquí.';

  @override
  String get studyExportAnki => 'Exportar para Anki';

  @override
  String get studyShowAnswer => 'Mostrar respuesta';

  @override
  String get studyAgain => 'Otra vez';

  @override
  String get studyHard => 'Difícil';

  @override
  String get studyGood => 'Bien';

  @override
  String get studyEasy => 'Fácil';

  @override
  String get studyReviewDone => 'Listo por ahora';

  @override
  String get studyDueNow => 'Ahora';

  @override
  String get studyNew => 'Nueva';

  @override
  String studyMinutes(int count) {
    return '$count min';
  }

  @override
  String studyDays(int count) {
    return '$count d';
  }

  @override
  String studyTotalWords(int count) {
    return '$count palabras';
  }

  @override
  String get syncTitle => 'Sincronización';

  @override
  String get syncHint =>
      'Tus libros, posiciones de lectura, traducciones y glosarios, compartidos entre esta app y LightLib web (tu propio proyecto de Supabase).';

  @override
  String get syncSignIn => 'Iniciar sesión con Google';

  @override
  String get syncSignOut => 'Cerrar sesión';

  @override
  String get syncLinkDevice => 'Vincular un lector de tinta electrónica';

  @override
  String get syncLinkDeviceCode =>
      'Introduce este código en LightLib E-ink en los próximos 10 minutos. Sirve una vez y ese dispositivo seguirá conectado a esta cuenta.';

  @override
  String syncLinkDeviceFailed(String error) {
    return 'No se pudo crear el código: $error';
  }

  @override
  String syncSignedInAs(String email) {
    return 'Sesión iniciada como $email';
  }

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncRunning => 'Sincronizando…';

  @override
  String get syncAuto => 'Sincronizar automáticamente';

  @override
  String get syncAutoHint =>
      'Al abrir la app, al volver a ella y después de leer.';

  @override
  String syncLast(String time, String summary) {
    return 'Última sincronización $time: $summary';
  }

  @override
  String syncNoSpace(int count) {
    return '$count libros no se subieron: el almacenamiento está lleno.';
  }

  @override
  String syncFailed(String error) {
    return 'Error de sincronización: $error';
  }

  @override
  String get syncUnavailable => 'La sincronización no está disponible ahora.';

  @override
  String get webAddBooks => 'Añadir EPUB';

  @override
  String get webLibraryEmpty =>
      'Aún no hay libros. Añade archivos EPUB o inicia sesión para traer tu biblioteca del móvil.';

  @override
  String webAdded(int count) {
    return '$count añadidos';
  }

  @override
  String get webDeleteBook => 'Eliminar libro';

  @override
  String webDeleteConfirm(String title) {
    return '¿Eliminar «$title»? Con la sincronización activa, también se elimina en tus otros dispositivos.';
  }

  @override
  String get webCancel => 'Cancelar';

  @override
  String get webDelete => 'Eliminar';

  @override
  String syncDeletesHeld(int count) {
    return 'Faltan $count libros aquí a la vez, así que no se eliminaron en tus otros dispositivos.';
  }

  @override
  String get syncNotifyTitle => 'Sincronización de LightLib';

  @override
  String get syncStageChecking => 'Comprobando cambios…';

  @override
  String syncStageUploading(int done, int total) {
    return 'Subiendo libros $done/$total';
  }

  @override
  String syncStageDownloading(int done, int total) {
    return 'Descargando libros $done/$total';
  }

  @override
  String syncStageTranslations(int done, int total) {
    return 'Traducciones $done/$total';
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
    return 'Libros ↑$up ↓$down · posiciones ↑$positionsUp ↓$positionsDown · traducciones ↑$translationsUp ↓$translationsDown · glosarios ↑$glossariesUp ↓$glossariesDown';
  }

  @override
  String syncUnfinished(int count) {
    return '$count sin terminar';
  }

  @override
  String get syncNetworkLost =>
      'Se perdió la conexión antes de terminar la sincronización. Continuará desde ahí la próxima vez.';

  @override
  String get syncUpToDate => 'Todo está al día.';

  @override
  String get syncDoneTitle => 'Sincronización completa';

  @override
  String get translationSavedOnly =>
      'Se muestran las traducciones guardadas hasta ahora. Para traducir el resto, configura un motor de traducción.';

  @override
  String get webFilterAll => 'Todos';

  @override
  String get webFilterReading => 'Leyendo';

  @override
  String get webFilterDownloaded => 'En este navegador';

  @override
  String get webFilterFinished => 'Terminados';

  @override
  String get webSearchHint => 'Buscar título o autor';

  @override
  String get webSort => 'Ordenar';

  @override
  String get webSortRecent => 'Leídos recientemente';

  @override
  String get webSortTitle => 'Título';

  @override
  String get webSortAuthor => 'Autor';

  @override
  String get webSortAdded => 'Añadidos recientemente';

  @override
  String get webContinue => 'Seguir leyendo';

  @override
  String get webRead => 'Leer';

  @override
  String webBookCount(int count) {
    return '$count libros';
  }

  @override
  String get webNoMatches => 'Ningún libro coincide.';

  @override
  String get webDropHere => 'Suelta archivos EPUB para añadirlos';

  @override
  String get webOnAccount => 'En tu cuenta';

  @override
  String get webNotStarted => 'Sin empezar';

  @override
  String webPercentRead(int percent) {
    return '$percent % leído';
  }

  @override
  String webTranslated(int count, String language) {
    return '$count párrafos traducidos ($language)';
  }

  @override
  String get webNoDescription => 'Sin descripción.';

  @override
  String get webRemoveCopy => 'Quitar de este navegador';

  @override
  String get webRemoveCopyDone =>
      'Quitado de este navegador. Sigue en tu cuenta.';

  @override
  String get webRemoveCopyNotYet =>
      'Aún no está en tu cuenta: sincroniza primero.';

  @override
  String get webDeleteEverywhere => 'Eliminar de la biblioteca';

  @override
  String webDeleteEverywhereConfirm(String title) {
    return '¿Eliminar «$title» de la biblioteca? Se quita de todos los dispositivos.';
  }

  @override
  String get webLoadingBook => 'Cargando…';

  @override
  String get webDownloadingBook => 'Descargando…';

  @override
  String get webOpeningBook => 'Abriendo…';

  @override
  String get webLoadFailed => 'No se pudo cargar este libro.';

  @override
  String get webRetry => 'Reintentar';

  @override
  String get webClose => 'Cerrar';

  @override
  String get webSignInHint =>
      'Inicia sesión para ver aquí la biblioteca de tu teléfono.';

  @override
  String webSyncedAt(String time) {
    return 'Sincronizado $time';
  }

  @override
  String get webStorage => 'Almacenamiento en este navegador';

  @override
  String webStorageUsed(String size, int count) {
    return '$size en uso · $count libros aquí';
  }

  @override
  String get webStorageFree => 'Quitar los libros descargados';

  @override
  String get webStorageFreeHint =>
      'Los libros siguen en tu cuenta y se descargan de nuevo al abrirlos.';

  @override
  String webStorageFreed(int count) {
    return '$count quitados de este navegador';
  }

  @override
  String get webSectionTranslation => 'Traducción';

  @override
  String get webMore => 'Más';

  @override
  String get syncGeminiKey => 'Compartir la clave de Gemini';

  @override
  String get syncGeminiKeyHint =>
      'Tus otros dispositivos usan la misma clave. Desactivado: solo en este dispositivo y se borra del proyecto.';

  @override
  String get searchHint => 'Título o autor';

  @override
  String get searchEmptyField => 'Escribe algo para buscar';

  @override
  String get searchFilters => 'Filtros';

  @override
  String get filterLanguage => 'Idioma';

  @override
  String get filterFormat => 'Tipo de archivo';

  @override
  String get filterSort => 'Ordenar';

  @override
  String get filterType => 'Tipo';

  @override
  String get filterYear => 'Año';

  @override
  String get filterAll => 'Todo';

  @override
  String get filterOther => 'Otros';

  @override
  String get filterReset => 'Restablecer';

  @override
  String get filterDone => 'Listo';

  @override
  String get languageJapanese => 'Japonés';

  @override
  String get languageKorean => 'Coreano';

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get languageChinese => 'Chino';

  @override
  String get sortRelevant => 'Relevancia';

  @override
  String get sortNewest => 'Más recientes';

  @override
  String get sortOldest => 'Más antiguos';

  @override
  String get sortLargest => 'Más grandes';

  @override
  String get sortSmallest => 'Más pequeños';

  @override
  String get typeAnyBook => 'Cualquier libro';

  @override
  String get typeUnknownBook => 'Sin clasificar';

  @override
  String get typeFiction => 'Ficción';

  @override
  String get typeNonfiction => 'No ficción';

  @override
  String get typeComic => 'Cómics';

  @override
  String get typeMagazine => 'Revistas';

  @override
  String get typeStandards => 'Normas';

  @override
  String get typeArticle => 'Artículos';

  @override
  String get yearBefore1980 => 'Antes de 1980';

  @override
  String get searchStoreTitles => 'Títulos en BOOK☆WALKER';

  @override
  String get searchSuggestions => 'Sugerencias';

  @override
  String get findOriginalTitle => 'Buscar el título japonés';

  @override
  String get originalTitleSearching => 'Buscando el título japonés…';

  @override
  String get originalTitleNone => 'No se encontró el título japonés';

  @override
  String get originalTitleNoEngine =>
      'Configura la traducción (un modelo en el teléfono o Gemini) para buscar títulos japoneses';

  @override
  String get automaticSource => 'Automático';

  @override
  String get viewSeries => 'Series';

  @override
  String get viewFiles => 'Archivos';

  @override
  String resultFileCount(int count) {
    return '$count archivos';
  }

  @override
  String get otherResults => 'Otros resultados';

  @override
  String get nextPageFailed => 'No se pudo cargar la página siguiente';

  @override
  String get noResultsHint =>
      'Prueba con el título japonés, menos palabras u otra fuente arriba.';

  @override
  String seriesVolumes(int count) {
    return '$count volúmenes';
  }

  @override
  String seriesOthers(int count) {
    return '+$count más';
  }

  @override
  String volumeNumber(String number) {
    return 'Volumen $number';
  }

  @override
  String get zlibAccountTitle => 'Cuenta de Z-Library';

  @override
  String get zlibAccountSubtitle =>
      'Inicia sesión para descargar con el límite de tu cuenta';

  @override
  String zlibAccountSignedIn(String name) {
    return 'Sesión iniciada: $name';
  }

  @override
  String get zlibAccountWhy =>
      'Sin cuenta, Z-Library permite pocas descargas al día por red. Con la sesión iniciada, los libros se piden como tu cuenta, con su propio límite. La contraseña no se guarda: solo la sesión que da Z-Library, en este dispositivo.';

  @override
  String get zlibEmail => 'Correo';

  @override
  String get zlibPassword => 'Contraseña';

  @override
  String get zlibSignIn => 'Iniciar sesión';

  @override
  String get zlibSigningIn => 'Iniciando sesión…';

  @override
  String get zlibSignInBrowser => 'Iniciar sesión en el navegador';

  @override
  String get zlibSignOut => 'Cerrar sesión';

  @override
  String get zlibSignInFailed =>
      'No se pudo iniciar sesión. Comprueba la conexión o inicia sesión en el navegador.';

  @override
  String zlibLimits(int today, int limit) {
    return 'Hoy $today de $limit descargas usadas';
  }

  @override
  String get zlibLimitsUnknown => 'No se pudieron leer las descargas de hoy';

  @override
  String get zlibSessionExpired =>
      'Z-Library ya no acepta esta sesión. Cierra sesión y vuelve a entrar.';

  @override
  String get zlibBrowserHint =>
      'Inicia sesión en esta página; se cierra al entrar.';

  @override
  String syncUnreadable(int count, String names) {
    return '$count libros no se pudieron abrir y quedaron fuera de la sincronización: $names. Sus archivos no los creó esta app (los puso otra app o una instalación anterior). Descárgalos de nuevo o añádelos con Importar EPUB / PDF.';
  }

  @override
  String get syncHeldDelete => 'Eliminar también de la cuenta';

  @override
  String get syncHeldFetch => 'Traerlos de vuelta aquí';

  @override
  String syncHeldDeleteConfirm(int count) {
    return '$count libros se eliminarán de la cuenta y de tus otros dispositivos. No se puede deshacer.';
  }

  @override
  String get translationEngineClaude => 'Claude';

  @override
  String get translationEngineClaudeHint =>
      'Claude de Anthropic traduce por internet con tu propia clave de API. Es de pago: lo que gasta un libro se descuenta del crédito de la cuenta.';

  @override
  String get claudeKeyHint =>
      'Se crea en la Claude Console (platform.claude.com). No entra en las copias de seguridad; con la sincronización iniciada se comparte con tus otros dispositivos (Ajustes → Sincronización lo desactiva).';

  @override
  String get claudeWorkspace => 'ID del espacio de trabajo (opcional)';

  @override
  String get claudeWorkspaceHint =>
      'Solo para una clave que no esté ligada a un espacio de trabajo (wrkspc_…). Si no, déjalo vacío.';

  @override
  String claudeModelInfo(String input, String output) {
    return 'Por millón de tokens: \$$input de entrada / \$$output de salida';
  }

  @override
  String get claudeThinkingHint =>
      '«Velocidad» responde sin pensar (Opus y Sonnet 5.6 siempre piensan un poco). Cuanto más piensa, mejor el matiz, más tarda cada petición y más cuesta (los tokens de pensamiento se cobran como salida).';

  @override
  String claudeUsageRequests(int count) {
    return 'Peticiones $count';
  }

  @override
  String claudeUsageRefused(int count) {
    return 'Párrafos rechazados $count';
  }

  @override
  String claudeCostToday(String cost) {
    return 'Coste de hoy: unos $cost';
  }

  @override
  String claudeUsageOther(String model, int count, String cost) {
    return '$model: $count peticiones hoy, unos $cost';
  }

  @override
  String get claudeExhausted =>
      'El crédito de la cuenta se ha agotado. Añade crédito en la Claude Console y vuelve a comprobar la clave.';

  @override
  String claudeTestBadKey(String error) {
    return 'La clave no funciona: $error';
  }

  @override
  String get claudePolishHint =>
      'Solo los párrafos que suenan literales se envían otra vez a Claude para pulirlos. Cuesta algunas peticiones y tokens más.';

  @override
  String get claudeDeviceFallbackHint =>
      'Si falla la conexión, se agota el crédito o Claude rechaza una petición, el modelo del dispositivo traduce esos párrafos.';

  @override
  String get claudePrivacyNote =>
      'El texto del libro se envía a la API de Anthropic. Lo que se usa se cobra a la cuenta a la que pertenece la clave.';

  @override
  String librarySelected(int count) {
    return '$count seleccionados';
  }

  @override
  String get librarySelectionTags => 'Etiquetas y género';

  @override
  String get seriesGroup => 'Agrupar como serie';

  @override
  String get seriesUngroup => 'Sacar de la serie';

  @override
  String get seriesName => 'Nombre de la serie';

  @override
  String get seriesNameHint =>
      'Los libros con el nombre de una serie que ya existe se unen a ella. Los volúmenes de una serie comparten los nombres fijados en sus glosarios.';

  @override
  String get seriesSection => 'Series';

  @override
  String seriesGrouped(int count, String name) {
    return '$count libros agrupados como «$name»';
  }

  @override
  String seriesUngrouped(int count) {
    return '$count libros sacados de su serie';
  }

  @override
  String get seriesGlossaryShare => 'Compartir glosarios dentro de una serie';

  @override
  String get seriesGlossaryShareHint =>
      'El glosario de un volumen nuevo toma los nombres fijados en los demás volúmenes de la serie, y un nombre que corriges en uno se corrige en los otros. Desactivado: cada volumen conserva el suyo.';

  @override
  String get syncClaudeKey => 'Compartir la clave de Claude';

  @override
  String get syncClaudeKeyHint =>
      'Tus otros dispositivos usan la misma clave y el mismo espacio de trabajo. Desactivado: solo en este dispositivo y se borra del proyecto.';

  @override
  String glossaryRedone(int count) {
    return 'Se volverán a traducir $count párrafos';
  }

  @override
  String get webSelect => 'Seleccionar';

  @override
  String get seriesRename => 'Renombrar serie';

  @override
  String get seriesDissolve => 'Deshacer serie';

  @override
  String get webTranslateWholeHint =>
      'Traduce hasta el final mientras esta pestaña esté abierta, también mientras lees.';

  @override
  String get webTranslateNoEngine =>
      'Para traducir, añade una clave de Gemini o Claude en Ajustes.';

  @override
  String webTranslateStopped(String reason) {
    return 'La traducción se detuvo: $reason';
  }

  @override
  String get redoTranslating => 'Retraduciendo con el término corregido';

  @override
  String get glossaryRedoScope => 'Retraducir los párrafos con esta palabra';

  @override
  String get glossaryRedoNone => 'No';

  @override
  String get glossaryRedoBook => 'Este libro';

  @override
  String get glossaryRedoSeries => 'Toda la serie';

  @override
  String get glossaryRedoScopeHint =>
      'Solo esos párrafos, ahora y hasta el final, sin abrir el libro. Lo que aún no está traducido se deja como está.';

  @override
  String glossaryRedoProgress(int done, int total) {
    return 'Retraduciendo · $done/$total párrafos';
  }

  @override
  String get glossaryRedoWaiting => 'En espera de retraducir';

  @override
  String get glossaryRedoNothing =>
      'Nada que retraducir: ningún párrafo traducido contiene esta palabra.';

  @override
  String glossarySeriesTitle(String name) {
    return 'Glosario de $name';
  }

  @override
  String get webGlossaryNoBooks =>
      'Ningún volumen de esta serie está en este navegador. Abre uno primero.';

  @override
  String get bookMarkFinished => 'Marcar como leído';

  @override
  String get bookMarkUnfinished => 'Marcar como no leído';

  @override
  String get bookReadAgain => 'Leer de nuevo';

  @override
  String bookContinueFrom(int percent) {
    return 'Continuar desde el $percent %';
  }

  @override
  String get bookReadToday => 'Leído hoy';

  @override
  String get bookReadYesterday => 'Leído ayer';

  @override
  String bookReadDaysAgo(int days) {
    return 'Leído hace $days días';
  }

  @override
  String bookFinishedOn(String date) {
    return 'Terminado el $date';
  }

  @override
  String get bookAbout => 'Sobre este libro';

  @override
  String get bookNoDescription => 'Sin descripción.';

  @override
  String get bookMore => 'Más';

  @override
  String get bookShare => 'Compartir';

  @override
  String bookOpeningAt(int percent) {
    return 'Abriendo en el $percent %…';
  }

  @override
  String get bookOpening => 'Abriendo el libro…';

  @override
  String get libraryNowReading => 'Leyendo ahora';

  @override
  String get libraryAlsoReading => 'También leyendo';

  @override
  String get libraryBackToOverview => 'Volver al resumen';

  @override
  String get bookFinishedToast => '¡Terminado! Marcado como leído.';

  @override
  String get readerTwoPages => 'Dos páginas a la vez';

  @override
  String get readerTwoPagesHint =>
      'En pantalla desplegada o ancha, al pasar páginas';

  @override
  String get settingsCatSearch => 'Búsqueda y descargas';

  @override
  String get settingsCatReading => 'Lectura y traducción';

  @override
  String get settingsCatStorage => 'Almacenamiento y sincronización';

  @override
  String get settingsCatApp => 'Aplicación';

  @override
  String get settingsReaderDefaults => 'Ajustes predeterminados del lector';

  @override
  String get settingsReaderDefaultsHint =>
      'Los mismos ajustes que «Aa» en el lector: lo que cambies aquí se aplica a todos los libros.';

  @override
  String get einkUsbTitle => 'Lector de tinta electrónica (USB)';

  @override
  String get einkUsbHint =>
      'Para un lector sin red. 1. Elige libros y crea un zip. 2. Conecta el lector por USB y copia el zip tal cual en la raíz de su almacenamiento (o en Download). 3. En LightLib E-ink, toca «Desde USB». Lo que leas en el lector se queda en el lector.';

  @override
  String get einkUsbReading => 'Libros en lectura';

  @override
  String get einkUsbAll => 'Todos';

  @override
  String get einkUsbNone => 'Ninguno';

  @override
  String einkUsbSelected(int count, String size) {
    return 'Libros: $count · $size';
  }

  @override
  String get einkUsbTranslated => 'Versión traducida si la hay';

  @override
  String get einkUsbTranslatedHint =>
      'Los libros con traducciones en tu cuenta van traducidos (los párrafos sin traducir quedan en el original).';

  @override
  String einkUsbParagraphs(int count) {
    return 'traducidos: $count párrafos';
  }

  @override
  String get einkUsbMake => 'Crear zip';

  @override
  String einkUsbMaking(int done, int total) {
    return 'Empaquetando libros $done/$total';
  }

  @override
  String einkUsbDone(String name) {
    return '$name guardado. Cópialo tal cual al lector.';
  }

  @override
  String einkUsbFailed(String error) {
    return 'No se pudo crear el zip: $error';
  }

  @override
  String get einkUsbEmpty =>
      'Aún no hay libros de la cuenta aquí. Sincroniza primero.';

  @override
  String get einkUsbSignIn => 'Inicia sesión primero en Sincronización.';

  @override
  String get einkUsbHintDevice =>
      'Para un lector de tinta electrónica sin red, con los libros de este teléfono: no se descarga nada. 1. Elige libros y crea un zip (se guarda en la carpeta Download del teléfono). 2. Cópialo tal cual a la raíz del almacenamiento del lector (o a su carpeta Download), por USB a través de un ordenador o con un cable OTG. 3. En LightLib E-ink, toca \"Desde USB\". Lo que leas en el lector se queda en el lector.';

  @override
  String get einkUsbTranslatedHintDevice =>
      'Los libros con traducciones guardadas en este teléfono van traducidos (los párrafos sin traducir quedan en el original).';

  @override
  String get einkUsbEmptyDevice => 'Aún no hay libros EPUB en este teléfono.';

  @override
  String einkUsbSavedDownloads(String name) {
    return 'Guardado en Download como $name.';
  }

  @override
  String einkUsbSavedApp(String path) {
    return 'Guardado en la carpeta de la app ($path). Compártelo para moverlo.';
  }

  @override
  String get einkUsbShare => 'Compartir';

  @override
  String einkUsbMissing(String titles) {
    return 'Omitidos (archivo ilegible): $titles';
  }

  @override
  String get einkUsbFilter => 'Título o autor';

  @override
  String get einkUsbTile =>
      'Zip con los libros de este teléfono para un lector sin red';

  @override
  String get batchTranslate => 'Traducción por lotes';

  @override
  String get batchTranslateChoiceTitle => 'Cómo traducir';

  @override
  String get batchTranslateRealtime => 'Ahora (tiempo real)';

  @override
  String get batchTranslateRealtimeHint =>
      'Se puede leer a medida que se traduce. Precio completo.';

  @override
  String get batchTranslateBatch => 'Lote (mitad de precio)';

  @override
  String get batchTranslateBatchHint =>
      'API Batch de Claude: mitad de coste, suele terminar en una hora (24 h como máximo). Te avisamos al terminar.';

  @override
  String get batchNeedsClaude =>
      'La traducción por lotes requiere Claude con clave API.';

  @override
  String batchQueued(int count) {
    return '$count libros añadidos a la traducción por lotes';
  }

  @override
  String get batchQueueTitle => 'Traducción por lotes';

  @override
  String batchTranslationNoticeTitle(int count) {
    return 'Traduciendo por lotes · $count libros';
  }

  @override
  String batchTranslationRequests(int done, int total) {
    return '$done de $total solicitudes respondidas';
  }

  @override
  String batchTranslationWaiting(int count) {
    return 'Enviando $count solicitudes';
  }

  @override
  String get batchTranslationPreparing => 'Preparando glosarios y solicitudes';

  @override
  String batchTranslationNoticeDone(int count) {
    return 'Traducción por lotes terminada · $count libros';
  }

  @override
  String batchTranslationLeft(int count) {
    return '$count párrafos sin traducir';
  }

  @override
  String batchBookProgress(int done, int total) {
    return '$done/$total párrafos';
  }

  @override
  String get batchStageQueued => 'En cola';

  @override
  String get batchStagePreparing => 'Creando glosario';

  @override
  String get batchStageTranslating => 'En lote';

  @override
  String get batchStageDone => 'Terminado';

  @override
  String get batchStageFailed => 'Error';

  @override
  String get batchStageCanceled => 'Cancelado';

  @override
  String get batchCancelAll => 'Detener todo';

  @override
  String get batchCancelAllConfirm =>
      'Las solicitudes ya respondidas se cobran y se conservan. El resto se cancela.';

  @override
  String get batchClearFinished => 'Quitar terminados';

  @override
  String get batchFinishRest => 'Traducir el resto ahora';

  @override
  String batchSaved(String amount) {
    return 'Hoy has ahorrado $amount con lotes';
  }

  @override
  String get batchApiError =>
      'No se pudo conectar con la API Batch. Reintentando.';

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
