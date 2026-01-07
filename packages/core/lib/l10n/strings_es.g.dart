///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class StringsEs extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsEs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <es>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsEs _root = this; // ignore: unused_field

	@override 
	StringsEs $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsEs(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppEs app = _StringsAppEs._(_root);
	@override late final _StringsCommonEs common = _StringsCommonEs._(_root);
	@override late final _StringsEmptyStateEs emptyState = _StringsEmptyStateEs._(_root);
	@override late final _StringsMemoCardEs memoCard = _StringsMemoCardEs._(_root);
	@override late final _StringsFlashbackEs flashback = _StringsFlashbackEs._(_root);
	@override late final _StringsSettingsEs settings = _StringsSettingsEs._(_root);
	@override late final _StringsMemoDetailEs memoDetail = _StringsMemoDetailEs._(_root);
	@override late final _StringsNotificationsEs notifications = _StringsNotificationsEs._(_root);
	@override late final _StringsA11yEs a11y = _StringsA11yEs._(_root);
	@override late final _StringsNavigationEs navigation = _StringsNavigationEs._(_root);
	@override late final _StringsActionsEs actions = _StringsActionsEs._(_root);
	@override late final _StringsCompressionEs compression = _StringsCompressionEs._(_root);
	@override late final _StringsTodayEs today = _StringsTodayEs._(_root);
	@override late final _StringsTimeEs time = _StringsTimeEs._(_root);
	@override late final _StringsSortEs sort = _StringsSortEs._(_root);
	@override late final _StringsFilterEs filter = _StringsFilterEs._(_root);
	@override late final _StringsBannerEs banner = _StringsBannerEs._(_root);
	@override late final _StringsImportEs import = _StringsImportEs._(_root);
	@override late final _StringsWebSettingsEs webSettings = _StringsWebSettingsEs._(_root);
}

// Path: app
class _StringsAppEs extends StringsAppEn {
	_StringsAppEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'Conversaciones de IA, organizadas';
	@override String get description => 'Gestiona inteligentemente tus conversaciones de IA con funciones de recopilación, organización y revisión automáticas.';
}

// Path: common
class _StringsCommonEs extends StringsCommonEn {
	_StringsCommonEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get ok => 'Aceptar';
	@override String get cancel => 'Cancelar';
	@override String get save => 'Guardar';
	@override String get delete => 'Eliminar';
	@override String get edit => 'Editar';
	@override String get close => 'Cerrar';
	@override String get copy => 'Copiar';
	@override String get share => 'Compartir';
	@override String get search => 'Buscar';
	@override String get settings => 'Configuración';
	@override String get loading => 'Cargando...';
	@override String get error => 'Error';
	@override String get retry => 'Reintentar';
	@override String get today => 'Hoy';
	@override String get yesterday => 'Ayer';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} mensaje',
		other: '${count} mensajes',
	);
}

// Path: emptyState
class _StringsEmptyStateEs extends StringsEmptyStateEn {
	_StringsEmptyStateEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get noResults => 'No se encontraron resultados';
	@override String get error => 'Ocurrió un error';
	@override String get noMemos => 'Aún no hay notas';
	@override String get noMemosDescription => 'Inicia una conversación con IA y tus notas aparecerán aquí.';
	@override String get startConversation => 'Iniciar conversación';
}

// Path: memoCard
class _StringsMemoCardEs extends StringsMemoCardEn {
	_StringsMemoCardEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get pinned => 'Fijado';
	@override String get aiSummary => 'Resumen de IA';
	@override String get summarized => 'Resumido por IA';
	@override String get doubleTapHint => 'Toca dos veces para abrir';
}

// Path: flashback
class _StringsFlashbackEs extends StringsFlashbackEn {
	_StringsFlashbackEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get forgot => 'Olvidé';
	@override String get hard => 'Difícil';
	@override String get remember => 'Recuerdo';
	@override String get easy => 'Fácil';
	@override String get skip => 'Omitir';
	@override String get seen => 'Visto';
	@override String get completed => '🎉 ¡Repaso de hoy completado!';
	@override String get seeYouTomorrow => 'Nos vemos mañana';
	@override String get review => 'Revisar';
	@override String get rediscovery => 'Redescubrimiento';
	@override String get timeCapsule => 'Cápsula del tiempo';
	@override String get related => 'Relacionado';
}

// Path: settings
class _StringsSettingsEs extends StringsSettingsEn {
	_StringsSettingsEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Configuración';
	@override String get appearance => 'Apariencia';
	@override String get theme => 'Tema';
	@override String get themeSystem => 'Sistema';
	@override String get themeLight => 'Claro';
	@override String get themeDark => 'Oscuro';
	@override String get language => 'Idioma';
	@override String get languageSystem => 'Sistema';
	@override late final _StringsSettingsImportEs import = _StringsSettingsImportEs._(_root);
	@override late final _StringsSettingsSyncEs sync = _StringsSettingsSyncEs._(_root);
	@override late final _StringsSettingsAdvancedEs advanced = _StringsSettingsAdvancedEs._(_root);
	@override late final _StringsSettingsAboutEs about = _StringsSettingsAboutEs._(_root);
}

// Path: memoDetail
class _StringsMemoDetailEs extends StringsMemoDetailEn {
	_StringsMemoDetailEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => 'Conversación copiada al portapapeles';
	@override String get copyConversation => 'Copiar conversación';
	@override String get originalContent => 'Contenido original';
	@override String get preview => 'Vista previa';
	@override String characters({required Object count}) => '${count} caracteres';
}

// Path: notifications
class _StringsNotificationsEs extends StringsNotificationsEn {
	_StringsNotificationsEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => 'Nueva nota añadida';
	@override String get syncComplete => 'Sincronización completada';
	@override String get syncFailed => 'Error en la sincronización';
}

// Path: a11y
class _StringsA11yEs extends StringsA11yEn {
	_StringsA11yEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get pinButton => 'Fijar';
	@override String get unpinButton => 'Desfijar';
	@override String get moreOptions => 'Más opciones';
	@override String get closeDialog => 'Cerrar diálogo';
	@override String get searchMemos => 'Buscar notas';
	@override String get searchHint => 'Ingresa palabras clave para buscar notas';
	@override String get clearSearch => 'Limpiar búsqueda';
}

// Path: navigation
class _StringsNavigationEs extends StringsNavigationEn {
	_StringsNavigationEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get today => 'Hoy';
	@override String get all => 'Todo';
	@override String get flashback => 'Repaso';
	@override String get discover => 'Descubrir';
	@override String get settings => 'Configuración';
}

// Path: actions
class _StringsActionsEs extends StringsActionsEn {
	_StringsActionsEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get import => 'Importar';
	@override String get close => 'Cerrar';
	@override String get copyToClipboard => 'Copiar al portapapeles';
	@override String get copied => '¡Copiado!';
}

// Path: compression
class _StringsCompressionEs extends StringsCompressionEn {
	_StringsCompressionEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => 'Generar prompt comprimido';
	@override String get dialogDescription => 'Genera un prompt comprimido para transferir el contexto de la conversación a otra IA';
	@override String get level => 'Nivel de compresión';
	@override String get levelMinimal => 'Mínimo';
	@override String get levelBalanced => 'Equilibrado';
	@override String get levelAggressive => 'Agresivo';
	@override String get format => 'Formato';
	@override String get preview => 'Vista previa';
	@override String get originalTokens => 'Tokens originales';
	@override String get compressedTokens => 'Comprimido';
	@override String get compressionRatio => 'Ratio de compresión';
	@override String get reductionRate => 'Reducción';
	@override String characterCount({required Object count}) => '${count} caracteres';
}

// Path: today
class _StringsTodayEs extends StringsTodayEn {
	_StringsTodayEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => 'Buenos días';
	@override String get greetingAfternoon => 'Buenas tardes';
	@override String get greetingEvening => 'Buenas noches';
	@override String get totalMemos => 'Total de notas';
	@override String get todaysMemos => 'Notas de hoy';
	@override String get pinned => 'Fijado';
	@override String get flashbackTitle => 'Repaso de hoy';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} tarjeta de repaso esperando',
		other: '${count} tarjetas de repaso esperando',
	);
	@override String get recentActivity => 'Actividad reciente';
}

// Path: time
class _StringsTimeEs extends StringsTimeEn {
	_StringsTimeEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get justNow => 'Ahora mismo';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: 'Hace ${count} minuto',
		other: 'Hace ${count} minutos',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: 'Hace ${count} hora',
		other: 'Hace ${count} horas',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: 'Hace ${count} día',
		other: 'Hace ${count} días',
	);
}

// Path: sort
class _StringsSortEs extends StringsSortEn {
	_StringsSortEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => 'Actualizado (Más reciente)';
	@override String get updatedAsc => 'Actualizado (Más antiguo)';
	@override String get createdDesc => 'Creado (Más reciente)';
	@override String get createdAsc => 'Creado (Más antiguo)';
	@override String get messageCountDesc => 'Mensajes (Más)';
	@override String get messageCountAsc => 'Mensajes (Menos)';
	@override String get titleAsc => 'Título (A-Z)';
	@override String get titleDesc => 'Título (Z-A)';
}

// Path: filter
class _StringsFilterEs extends StringsFilterEn {
	_StringsFilterEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get active => 'Activo';
	@override String get archived => 'Archivado';
	@override String get all => 'Todo';
	@override String get allSources => 'Todas las fuentes';
	@override String get allTime => 'Todo el tiempo';
	@override String get today => 'Hoy';
	@override String get thisWeek => 'Esta semana';
	@override String get thisMonth => 'Este mes';
	@override String get last3Months => 'Últimos 3 meses';
}

// Path: banner
class _StringsBannerEs extends StringsBannerEn {
	_StringsBannerEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 Repaso de hoy';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} elemento',
		other: '${count} elementos',
	);
}

// Path: import
class _StringsImportEs extends StringsImportEn {
	_StringsImportEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importar archivos';
	@override String get supportedFormats => 'Formatos compatibles';
	@override String get synapseFormat => 'Formato Synapse';
	@override String get synapseFormatDesc => 'Archivo de respaldo exportado desde Synapse';
	@override String get markdownText => 'Markdown / Texto';
	@override String get markdownTextDesc => 'Archivo Markdown o texto en formato de conversación';
	@override String get importFromClaude => 'Importar desde Claude';
	@override String get claudeBrowserInstructions => '[Navegador] claude.ai → Configuración → Privacidad → Exportar datos';
	@override String get claudeDesktopInstructions => '[Escritorio] Arriba izquierda ☰ → Archivo → Configuración → Privacidad → Exportar datos';
	@override String get selectConversationsJson => 'Seleccionar conversations.json';
	@override String get claudeExportFile => 'Archivo exportado desde Claude';
	@override String get importFromChatGPT => 'Importar desde ChatGPT';
	@override String get chatgptInstructions1 => '1. chatgpt.com → Arriba izquierda tu nombre → Configuración';
	@override String get chatgptInstructions2 => '2. Control de datos → Exportar datos';
	@override String get chatgptInstructions3 => '3. Extraer ZIP del correo y seleccionar conversations.json';
	@override String get chatgptExportFile => 'Archivo exportado desde ChatGPT';
	@override String get otherFiles => 'Otros archivos';
	@override String get jsonMarkdownText => 'Archivos JSON, Markdown, Texto';
	@override String get importing => 'Importando...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: 'Procesando ${count} archivo...',
		other: 'Procesando ${count} archivos...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: 'Guardando ${count} nota...',
		other: 'Guardando ${count} notas...',
	);
	@override String get importResults => 'Resultados de importación';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} nota',
		other: '${count} notas',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} archivo tuvo errores',
		other: '${count} archivos tuvieron errores',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} nota importada',
		other: '${count} notas importadas',
	);
	@override String get couldNotReadFile => 'No se pudo leer el archivo';
	@override String get parseFailed => 'Error en el análisis';
	@override String get error => 'Error';
	@override String get importFailed => 'Error en la importación';
	@override String get parsingClaude => 'Analizando datos de Claude...';
	@override String get parsingChatGPT => 'Analizando datos de ChatGPT...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => 'Texto';
	@override String get formatUnknown => 'Desconocido';
}

// Path: webSettings
class _StringsWebSettingsEs extends StringsWebSettingsEn {
	_StringsWebSettingsEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Sincronización con Google Drive';
	@override String loggedInAs({required Object email}) => 'Conectado como ${email}';
	@override String get notConnected => 'No conectado';
	@override String get checking => 'Verificando...';
	@override String get logout => 'Cerrar sesión';
	@override String get autoSync => 'Sincronización automática';
	@override String get autoSyncDesc => 'Sincronizar automáticamente cuando haya cambios';
	@override String get syncNow => 'Sincronizar ahora';
	@override String get manualSync => 'Ejecutar sincronización manual';
	@override String get lastSync => 'Última sincronización';
	@override String lastSyncTime({required Object time}) => 'Última sincronización: ${time}';
	@override String get syncComplete => 'Sincronización completada';
	@override String get syncError => 'Error de sincronización';
	@override String get syncing => 'Sincronizando...';
	@override String get justNow => 'Ahora mismo';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: 'Hace ${count} minuto',
		other: 'Hace ${count} minutos',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: 'Hace ${count} hora',
		other: 'Hace ${count} horas',
	);
	@override String get dataManagement => 'Datos';
	@override String get exportData => 'Exportar datos';
	@override String get exportDataDesc => 'Exportar todas las notas como JSON';
	@override String get deleteAllData => 'Eliminar todos los datos';
	@override String get deleteAllDataTitle => 'Eliminar todos los datos';
	@override String get deleteAllDataDesc => 'Esta acción no se puede deshacer';
	@override String get deleteAllDataConfirm => 'Esta acción no se puede deshacer. ¿Estás seguro de que quieres eliminar todos los datos?';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} nota exportada',
		other: '${count} notas exportadas',
	);
	@override String exportFailed({required Object error}) => 'Error en la exportación: ${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} nota eliminada',
		other: '${count} notas eliminadas',
	);
	@override String deleteFailed({required Object error}) => 'Error al eliminar: ${error}';
	@override String get appInfo => 'Acerca de';
	@override String get version => 'Versión';
	@override String get privacyPolicy => 'Política de privacidad';
	@override String get privacyPolicyDesc => 'Sobre el manejo de datos personales';
	@override String get termsOfService => 'Términos de servicio';
	@override String get openSourceLicenses => 'Licencias de código abierto';
	@override String get viewLogs => 'Ver registros';
	@override String get viewLogsDesc => 'Verificar registros de operación de la app';
	@override String get github => 'GitHub';
	@override String get logViewer => 'Visor de registros';
	@override String get refresh => 'Actualizar';
	@override String get clearLogs => 'Limpiar registros';
	@override String get logsCleared => 'Registros limpiados';
	@override String get level => 'Nivel';
	@override String get levelAll => 'Todo';
	@override String get category => 'Categoría';
	@override String get categoryAll => 'Todo';
	@override String get searchPlaceholder => 'Buscar...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} entrada',
		other: '${count} entradas',
	);
	@override String get noLogs => 'Sin registros';
	@override String get message => 'Mensaje';
	@override String get data => 'Datos';
	@override String get errorLabel => 'Error';
	@override String get systemMode => 'Sigue la configuración del sistema';
	@override String get lightMode => 'Modo claro';
	@override String get darkMode => 'Modo oscuro';
	@override String dateFormat({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportEs extends StringsSettingsImportEn {
	_StringsSettingsImportEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importar';
	@override String get claudeImport => 'Importar de Claude';
	@override String get chatgptImport => 'Importar de ChatGPT';
	@override String get importedMemos => 'Notas importadas';
	@override String get selectFileToImport => 'Seleccionar archivo para importar';
	@override String get importing => 'Importando...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count,
		one: '${count} nota importada',
		other: '${count} notas importadas',
	);
	@override String get noChanges => 'Sin cambios';
	@override String get importFailed => 'Error en la importación';
	@override String get importFromClaude => 'Importar historial de chat de Claude';
	@override String get claudeInstructions => '[Navegador] claude.ai → Configuración → Privacidad → Exportar datos\n[Escritorio] Arriba izquierda ☰ → Archivo → Configuración, o abajo izquierda cuenta → Configuración';
	@override String get openSettingsInBrowser => 'Abrir configuración en navegador';
	@override String get selectClaudeExportFile => 'Seleccionar archivo exportado de Claude';
}

// Path: settings.sync
class _StringsSettingsSyncEs extends StringsSettingsSyncEn {
	_StringsSettingsSyncEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sincronización';
	@override String get googleDriveSync => 'Sincronización con Google Drive';
	@override String get autoSync => 'Sincronización automática';
	@override String get lastSync => 'Última sincronización';
	@override String get syncNow => 'Sincronizar ahora';
}

// Path: settings.advanced
class _StringsSettingsAdvancedEs extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Avanzado';
	@override String get autoStart => 'Iniciar al arrancar';
	@override String get minimizeToTray => 'Minimizar a bandeja';
	@override String get notifications => 'Notificaciones';
}

// Path: settings.about
class _StringsSettingsAboutEs extends StringsSettingsAboutEn {
	_StringsSettingsAboutEs._(StringsEs root) : this._root = root, super.internal(root);

	final StringsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Acerca de';
	@override String get version => 'Versión';
	@override String get privacy => 'Política de privacidad';
	@override String get terms => 'Términos de servicio';
	@override String get licenses => 'Licencias de código abierto';
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsEs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'Conversaciones de IA, organizadas',
			'app.description' => 'Gestiona inteligentemente tus conversaciones de IA con funciones de recopilación, organización y revisión automáticas.',
			'common.ok' => 'Aceptar',
			'common.cancel' => 'Cancelar',
			'common.save' => 'Guardar',
			'common.delete' => 'Eliminar',
			'common.edit' => 'Editar',
			'common.close' => 'Cerrar',
			'common.copy' => 'Copiar',
			'common.share' => 'Compartir',
			'common.search' => 'Buscar',
			'common.settings' => 'Configuración',
			'common.loading' => 'Cargando...',
			'common.error' => 'Error',
			'common.retry' => 'Reintentar',
			'common.today' => 'Hoy',
			'common.yesterday' => 'Ayer',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} mensaje', other: '${count} mensajes', ), 
			'emptyState.noResults' => 'No se encontraron resultados',
			'emptyState.error' => 'Ocurrió un error',
			'emptyState.noMemos' => 'Aún no hay notas',
			'emptyState.noMemosDescription' => 'Inicia una conversación con IA y tus notas aparecerán aquí.',
			'emptyState.startConversation' => 'Iniciar conversación',
			'memoCard.pinned' => 'Fijado',
			'memoCard.aiSummary' => 'Resumen de IA',
			'memoCard.summarized' => 'Resumido por IA',
			'memoCard.doubleTapHint' => 'Toca dos veces para abrir',
			'flashback.forgot' => 'Olvidé',
			'flashback.hard' => 'Difícil',
			'flashback.remember' => 'Recuerdo',
			'flashback.easy' => 'Fácil',
			'flashback.skip' => 'Omitir',
			'flashback.seen' => 'Visto',
			'flashback.completed' => '🎉 ¡Repaso de hoy completado!',
			'flashback.seeYouTomorrow' => 'Nos vemos mañana',
			'flashback.review' => 'Revisar',
			'flashback.rediscovery' => 'Redescubrimiento',
			'flashback.timeCapsule' => 'Cápsula del tiempo',
			'flashback.related' => 'Relacionado',
			'settings.title' => 'Configuración',
			'settings.appearance' => 'Apariencia',
			'settings.theme' => 'Tema',
			'settings.themeSystem' => 'Sistema',
			'settings.themeLight' => 'Claro',
			'settings.themeDark' => 'Oscuro',
			'settings.language' => 'Idioma',
			'settings.languageSystem' => 'Sistema',
			'settings.import.title' => 'Importar',
			'settings.import.claudeImport' => 'Importar de Claude',
			'settings.import.chatgptImport' => 'Importar de ChatGPT',
			'settings.import.importedMemos' => 'Notas importadas',
			'settings.import.selectFileToImport' => 'Seleccionar archivo para importar',
			'settings.import.importing' => 'Importando...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} nota importada', other: '${count} notas importadas', ), 
			'settings.import.noChanges' => 'Sin cambios',
			'settings.import.importFailed' => 'Error en la importación',
			'settings.import.importFromClaude' => 'Importar historial de chat de Claude',
			'settings.import.claudeInstructions' => '[Navegador] claude.ai → Configuración → Privacidad → Exportar datos\n[Escritorio] Arriba izquierda ☰ → Archivo → Configuración, o abajo izquierda cuenta → Configuración',
			'settings.import.openSettingsInBrowser' => 'Abrir configuración en navegador',
			'settings.import.selectClaudeExportFile' => 'Seleccionar archivo exportado de Claude',
			'settings.sync.title' => 'Sincronización',
			'settings.sync.googleDriveSync' => 'Sincronización con Google Drive',
			'settings.sync.autoSync' => 'Sincronización automática',
			'settings.sync.lastSync' => 'Última sincronización',
			'settings.sync.syncNow' => 'Sincronizar ahora',
			'settings.advanced.title' => 'Avanzado',
			'settings.advanced.autoStart' => 'Iniciar al arrancar',
			'settings.advanced.minimizeToTray' => 'Minimizar a bandeja',
			'settings.advanced.notifications' => 'Notificaciones',
			'settings.about.title' => 'Acerca de',
			'settings.about.version' => 'Versión',
			'settings.about.privacy' => 'Política de privacidad',
			'settings.about.terms' => 'Términos de servicio',
			'settings.about.licenses' => 'Licencias de código abierto',
			'memoDetail.copiedToClipboard' => 'Conversación copiada al portapapeles',
			'memoDetail.copyConversation' => 'Copiar conversación',
			'memoDetail.originalContent' => 'Contenido original',
			'memoDetail.preview' => 'Vista previa',
			'memoDetail.characters' => ({required Object count}) => '${count} caracteres',
			'notifications.newMemoAdded' => 'Nueva nota añadida',
			'notifications.syncComplete' => 'Sincronización completada',
			'notifications.syncFailed' => 'Error en la sincronización',
			'a11y.pinButton' => 'Fijar',
			'a11y.unpinButton' => 'Desfijar',
			'a11y.moreOptions' => 'Más opciones',
			'a11y.closeDialog' => 'Cerrar diálogo',
			'a11y.searchMemos' => 'Buscar notas',
			'a11y.searchHint' => 'Ingresa palabras clave para buscar notas',
			'a11y.clearSearch' => 'Limpiar búsqueda',
			'navigation.today' => 'Hoy',
			'navigation.all' => 'Todo',
			'navigation.flashback' => 'Repaso',
			'navigation.discover' => 'Descubrir',
			'navigation.settings' => 'Configuración',
			'actions.import' => 'Importar',
			'actions.close' => 'Cerrar',
			'actions.copyToClipboard' => 'Copiar al portapapeles',
			'actions.copied' => '¡Copiado!',
			'compression.dialogTitle' => 'Generar prompt comprimido',
			'compression.dialogDescription' => 'Genera un prompt comprimido para transferir el contexto de la conversación a otra IA',
			'compression.level' => 'Nivel de compresión',
			'compression.levelMinimal' => 'Mínimo',
			'compression.levelBalanced' => 'Equilibrado',
			'compression.levelAggressive' => 'Agresivo',
			'compression.format' => 'Formato',
			'compression.preview' => 'Vista previa',
			'compression.originalTokens' => 'Tokens originales',
			'compression.compressedTokens' => 'Comprimido',
			'compression.compressionRatio' => 'Ratio de compresión',
			'compression.reductionRate' => 'Reducción',
			'compression.characterCount' => ({required Object count}) => '${count} caracteres',
			'today.greetingMorning' => 'Buenos días',
			'today.greetingAfternoon' => 'Buenas tardes',
			'today.greetingEvening' => 'Buenas noches',
			'today.totalMemos' => 'Total de notas',
			'today.todaysMemos' => 'Notas de hoy',
			'today.pinned' => 'Fijado',
			'today.flashbackTitle' => 'Repaso de hoy',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} tarjeta de repaso esperando', other: '${count} tarjetas de repaso esperando', ), 
			'today.recentActivity' => 'Actividad reciente',
			'time.justNow' => 'Ahora mismo',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: 'Hace ${count} minuto', other: 'Hace ${count} minutos', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: 'Hace ${count} hora', other: 'Hace ${count} horas', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: 'Hace ${count} día', other: 'Hace ${count} días', ), 
			'sort.updatedDesc' => 'Actualizado (Más reciente)',
			'sort.updatedAsc' => 'Actualizado (Más antiguo)',
			'sort.createdDesc' => 'Creado (Más reciente)',
			'sort.createdAsc' => 'Creado (Más antiguo)',
			'sort.messageCountDesc' => 'Mensajes (Más)',
			'sort.messageCountAsc' => 'Mensajes (Menos)',
			'sort.titleAsc' => 'Título (A-Z)',
			'sort.titleDesc' => 'Título (Z-A)',
			'filter.active' => 'Activo',
			'filter.archived' => 'Archivado',
			'filter.all' => 'Todo',
			'filter.allSources' => 'Todas las fuentes',
			'filter.allTime' => 'Todo el tiempo',
			'filter.today' => 'Hoy',
			'filter.thisWeek' => 'Esta semana',
			'filter.thisMonth' => 'Este mes',
			'filter.last3Months' => 'Últimos 3 meses',
			'banner.todayFlashback' => '🎯 Repaso de hoy',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} elemento', other: '${count} elementos', ), 
			'import.title' => 'Importar archivos',
			'import.supportedFormats' => 'Formatos compatibles',
			'import.synapseFormat' => 'Formato Synapse',
			'import.synapseFormatDesc' => 'Archivo de respaldo exportado desde Synapse',
			'import.markdownText' => 'Markdown / Texto',
			'import.markdownTextDesc' => 'Archivo Markdown o texto en formato de conversación',
			'import.importFromClaude' => 'Importar desde Claude',
			'import.claudeBrowserInstructions' => '[Navegador] claude.ai → Configuración → Privacidad → Exportar datos',
			'import.claudeDesktopInstructions' => '[Escritorio] Arriba izquierda ☰ → Archivo → Configuración → Privacidad → Exportar datos',
			'import.selectConversationsJson' => 'Seleccionar conversations.json',
			'import.claudeExportFile' => 'Archivo exportado desde Claude',
			'import.importFromChatGPT' => 'Importar desde ChatGPT',
			'import.chatgptInstructions1' => '1. chatgpt.com → Arriba izquierda tu nombre → Configuración',
			'import.chatgptInstructions2' => '2. Control de datos → Exportar datos',
			'import.chatgptInstructions3' => '3. Extraer ZIP del correo y seleccionar conversations.json',
			'import.chatgptExportFile' => 'Archivo exportado desde ChatGPT',
			'import.otherFiles' => 'Otros archivos',
			'import.jsonMarkdownText' => 'Archivos JSON, Markdown, Texto',
			'import.importing' => 'Importando...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: 'Procesando ${count} archivo...', other: 'Procesando ${count} archivos...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: 'Guardando ${count} nota...', other: 'Guardando ${count} notas...', ), 
			'import.importResults' => 'Resultados de importación',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} nota', other: '${count} notas', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} archivo tuvo errores', other: '${count} archivos tuvieron errores', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} nota importada', other: '${count} notas importadas', ), 
			'import.couldNotReadFile' => 'No se pudo leer el archivo',
			'import.parseFailed' => 'Error en el análisis',
			'import.error' => 'Error',
			'import.importFailed' => 'Error en la importación',
			'import.parsingClaude' => 'Analizando datos de Claude...',
			'import.parsingChatGPT' => 'Analizando datos de ChatGPT...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => 'Texto',
			'import.formatUnknown' => 'Desconocido',
			'webSettings.googleDriveSync' => 'Sincronización con Google Drive',
			'webSettings.loggedInAs' => ({required Object email}) => 'Conectado como ${email}',
			'webSettings.notConnected' => 'No conectado',
			'webSettings.checking' => 'Verificando...',
			'webSettings.logout' => 'Cerrar sesión',
			'webSettings.autoSync' => 'Sincronización automática',
			'webSettings.autoSyncDesc' => 'Sincronizar automáticamente cuando haya cambios',
			'webSettings.syncNow' => 'Sincronizar ahora',
			'webSettings.manualSync' => 'Ejecutar sincronización manual',
			'webSettings.lastSync' => 'Última sincronización',
			'webSettings.lastSyncTime' => ({required Object time}) => 'Última sincronización: ${time}',
			'webSettings.syncComplete' => 'Sincronización completada',
			'webSettings.syncError' => 'Error de sincronización',
			'webSettings.syncing' => 'Sincronizando...',
			'webSettings.justNow' => 'Ahora mismo',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: 'Hace ${count} minuto', other: 'Hace ${count} minutos', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: 'Hace ${count} hora', other: 'Hace ${count} horas', ), 
			'webSettings.dataManagement' => 'Datos',
			'webSettings.exportData' => 'Exportar datos',
			'webSettings.exportDataDesc' => 'Exportar todas las notas como JSON',
			'webSettings.deleteAllData' => 'Eliminar todos los datos',
			'webSettings.deleteAllDataTitle' => 'Eliminar todos los datos',
			'webSettings.deleteAllDataDesc' => 'Esta acción no se puede deshacer',
			'webSettings.deleteAllDataConfirm' => 'Esta acción no se puede deshacer. ¿Estás seguro de que quieres eliminar todos los datos?',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} nota exportada', other: '${count} notas exportadas', ), 
			'webSettings.exportFailed' => ({required Object error}) => 'Error en la exportación: ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} nota eliminada', other: '${count} notas eliminadas', ), 
			'webSettings.deleteFailed' => ({required Object error}) => 'Error al eliminar: ${error}',
			'webSettings.appInfo' => 'Acerca de',
			'webSettings.version' => 'Versión',
			'webSettings.privacyPolicy' => 'Política de privacidad',
			'webSettings.privacyPolicyDesc' => 'Sobre el manejo de datos personales',
			'webSettings.termsOfService' => 'Términos de servicio',
			'webSettings.openSourceLicenses' => 'Licencias de código abierto',
			'webSettings.viewLogs' => 'Ver registros',
			'webSettings.viewLogsDesc' => 'Verificar registros de operación de la app',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => 'Visor de registros',
			'webSettings.refresh' => 'Actualizar',
			'webSettings.clearLogs' => 'Limpiar registros',
			'webSettings.logsCleared' => 'Registros limpiados',
			'webSettings.level' => 'Nivel',
			'webSettings.levelAll' => 'Todo',
			'webSettings.category' => 'Categoría',
			'webSettings.categoryAll' => 'Todo',
			'webSettings.searchPlaceholder' => 'Buscar...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(count, one: '${count} entrada', other: '${count} entradas', ), 
			'webSettings.noLogs' => 'Sin registros',
			'webSettings.message' => 'Mensaje',
			'webSettings.data' => 'Datos',
			'webSettings.errorLabel' => 'Error',
			'webSettings.systemMode' => 'Sigue la configuración del sistema',
			'webSettings.lightMode' => 'Modo claro',
			'webSettings.darkMode' => 'Modo oscuro',
			'webSettings.dateFormat' => ({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}',
			_ => null,
		};
	}
}
