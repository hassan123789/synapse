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
class StringsIt extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsIt({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.it,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <it>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsIt _root = this; // ignore: unused_field

	@override 
	StringsIt $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsIt(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppIt app = _StringsAppIt._(_root);
	@override late final _StringsCommonIt common = _StringsCommonIt._(_root);
	@override late final _StringsEmptyStateIt emptyState = _StringsEmptyStateIt._(_root);
	@override late final _StringsMemoCardIt memoCard = _StringsMemoCardIt._(_root);
	@override late final _StringsFlashbackIt flashback = _StringsFlashbackIt._(_root);
	@override late final _StringsSettingsIt settings = _StringsSettingsIt._(_root);
	@override late final _StringsMemoDetailIt memoDetail = _StringsMemoDetailIt._(_root);
	@override late final _StringsNotificationsIt notifications = _StringsNotificationsIt._(_root);
	@override late final _StringsA11yIt a11y = _StringsA11yIt._(_root);
	@override late final _StringsNavigationIt navigation = _StringsNavigationIt._(_root);
	@override late final _StringsActionsIt actions = _StringsActionsIt._(_root);
	@override late final _StringsCompressionIt compression = _StringsCompressionIt._(_root);
	@override late final _StringsTodayIt today = _StringsTodayIt._(_root);
	@override late final _StringsTimeIt time = _StringsTimeIt._(_root);
	@override late final _StringsSortIt sort = _StringsSortIt._(_root);
	@override late final _StringsFilterIt filter = _StringsFilterIt._(_root);
	@override late final _StringsBannerIt banner = _StringsBannerIt._(_root);
	@override late final _StringsImportIt import = _StringsImportIt._(_root);
	@override late final _StringsWebSettingsIt webSettings = _StringsWebSettingsIt._(_root);
}

// Path: app
class _StringsAppIt extends StringsAppEn {
	_StringsAppIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'Conversazioni AI, organizzate';
	@override String get description => 'Gestisci in modo intelligente le tue conversazioni AI con funzioni di raccolta, organizzazione e revisione automatiche.';
}

// Path: common
class _StringsCommonIt extends StringsCommonEn {
	_StringsCommonIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get ok => 'OK';
	@override String get cancel => 'Annulla';
	@override String get save => 'Salva';
	@override String get delete => 'Elimina';
	@override String get edit => 'Modifica';
	@override String get close => 'Chiudi';
	@override String get copy => 'Copia';
	@override String get share => 'Condividi';
	@override String get search => 'Cerca';
	@override String get settings => 'Impostazioni';
	@override String get loading => 'Caricamento...';
	@override String get error => 'Errore';
	@override String get retry => 'Riprova';
	@override String get today => 'Oggi';
	@override String get yesterday => 'Ieri';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} messaggio',
		other: '${count} messaggi',
	);
}

// Path: emptyState
class _StringsEmptyStateIt extends StringsEmptyStateEn {
	_StringsEmptyStateIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get noResults => 'Nessun risultato trovato';
	@override String get error => 'Si è verificato un errore';
	@override String get noMemos => 'Ancora nessuna nota';
	@override String get noMemosDescription => 'Inizia una conversazione con l\'AI e le tue note appariranno qui.';
	@override String get startConversation => 'Inizia conversazione';
}

// Path: memoCard
class _StringsMemoCardIt extends StringsMemoCardEn {
	_StringsMemoCardIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get pinned => 'Fissato';
	@override String get aiSummary => 'Riepilogo AI';
	@override String get summarized => 'Riepilogato da AI';
	@override String get doubleTapHint => 'Tocca due volte per aprire';
}

// Path: flashback
class _StringsFlashbackIt extends StringsFlashbackEn {
	_StringsFlashbackIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get forgot => 'Dimenticato';
	@override String get hard => 'Difficile';
	@override String get remember => 'Ricordo';
	@override String get easy => 'Facile';
	@override String get skip => 'Salta';
	@override String get seen => 'Visto';
	@override String get completed => '🎉 Ripasso di oggi completato!';
	@override String get seeYouTomorrow => 'A domani';
	@override String get review => 'Ripassa';
	@override String get rediscovery => 'Riscoperta';
	@override String get timeCapsule => 'Capsula del tempo';
	@override String get related => 'Correlato';
}

// Path: settings
class _StringsSettingsIt extends StringsSettingsEn {
	_StringsSettingsIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Impostazioni';
	@override String get appearance => 'Aspetto';
	@override String get theme => 'Tema';
	@override String get themeSystem => 'Sistema';
	@override String get themeLight => 'Chiaro';
	@override String get themeDark => 'Scuro';
	@override String get language => 'Lingua';
	@override String get languageSystem => 'Sistema';
	@override late final _StringsSettingsImportIt import = _StringsSettingsImportIt._(_root);
	@override late final _StringsSettingsSyncIt sync = _StringsSettingsSyncIt._(_root);
	@override late final _StringsSettingsAdvancedIt advanced = _StringsSettingsAdvancedIt._(_root);
	@override late final _StringsSettingsAboutIt about = _StringsSettingsAboutIt._(_root);
}

// Path: memoDetail
class _StringsMemoDetailIt extends StringsMemoDetailEn {
	_StringsMemoDetailIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => 'Conversazione copiata negli appunti';
	@override String get copyConversation => 'Copia conversazione';
	@override String get originalContent => 'Contenuto originale';
	@override String get preview => 'Anteprima';
	@override String characters({required Object count}) => '${count} caratteri';
}

// Path: notifications
class _StringsNotificationsIt extends StringsNotificationsEn {
	_StringsNotificationsIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => 'Nuova nota aggiunta';
	@override String get syncComplete => 'Sincronizzazione completata';
	@override String get syncFailed => 'Sincronizzazione fallita';
}

// Path: a11y
class _StringsA11yIt extends StringsA11yEn {
	_StringsA11yIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get pinButton => 'Fissa';
	@override String get unpinButton => 'Rimuovi fissaggio';
	@override String get moreOptions => 'Altre opzioni';
	@override String get closeDialog => 'Chiudi finestra';
	@override String get searchMemos => 'Cerca note';
	@override String get searchHint => 'Inserisci parole chiave per cercare note';
	@override String get clearSearch => 'Cancella ricerca';
}

// Path: navigation
class _StringsNavigationIt extends StringsNavigationEn {
	_StringsNavigationIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get today => 'Oggi';
	@override String get all => 'Tutto';
	@override String get flashback => 'Ripasso';
	@override String get discover => 'Scopri';
	@override String get settings => 'Impostazioni';
}

// Path: actions
class _StringsActionsIt extends StringsActionsEn {
	_StringsActionsIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get import => 'Importa';
	@override String get close => 'Chiudi';
	@override String get copyToClipboard => 'Copia negli appunti';
	@override String get copied => 'Copiato!';
}

// Path: compression
class _StringsCompressionIt extends StringsCompressionEn {
	_StringsCompressionIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => 'Genera prompt compresso';
	@override String get dialogDescription => 'Genera un prompt compresso per trasferire il contesto della conversazione a un\'altra IA';
	@override String get level => 'Livello di compressione';
	@override String get levelMinimal => 'Minimo';
	@override String get levelBalanced => 'Bilanciato';
	@override String get levelAggressive => 'Aggressivo';
	@override String get format => 'Formato';
	@override String get preview => 'Anteprima';
	@override String get originalTokens => 'Token originali';
	@override String get compressedTokens => 'Compresso';
	@override String get compressionRatio => 'Rapporto di compressione';
	@override String get reductionRate => 'Riduzione';
	@override String characterCount({required Object count}) => '${count} caratteri';
}

// Path: today
class _StringsTodayIt extends StringsTodayEn {
	_StringsTodayIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => 'Buongiorno';
	@override String get greetingAfternoon => 'Buon pomeriggio';
	@override String get greetingEvening => 'Buonasera';
	@override String get totalMemos => 'Note totali';
	@override String get todaysMemos => 'Note di oggi';
	@override String get pinned => 'Fissato';
	@override String get flashbackTitle => 'Ripasso di oggi';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} scheda di ripasso in attesa',
		other: '${count} schede di ripasso in attesa',
	);
	@override String get recentActivity => 'Attività recente';
}

// Path: time
class _StringsTimeIt extends StringsTimeEn {
	_StringsTimeIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get justNow => 'Adesso';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} minuto fa',
		other: '${count} minuti fa',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} ora fa',
		other: '${count} ore fa',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} giorno fa',
		other: '${count} giorni fa',
	);
}

// Path: sort
class _StringsSortIt extends StringsSortEn {
	_StringsSortIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => 'Aggiornato (Più recente)';
	@override String get updatedAsc => 'Aggiornato (Più vecchio)';
	@override String get createdDesc => 'Creato (Più recente)';
	@override String get createdAsc => 'Creato (Più vecchio)';
	@override String get messageCountDesc => 'Messaggi (Più)';
	@override String get messageCountAsc => 'Messaggi (Meno)';
	@override String get titleAsc => 'Titolo (A-Z)';
	@override String get titleDesc => 'Titolo (Z-A)';
}

// Path: filter
class _StringsFilterIt extends StringsFilterEn {
	_StringsFilterIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get active => 'Attivo';
	@override String get archived => 'Archiviato';
	@override String get all => 'Tutto';
	@override String get allSources => 'Tutte le fonti';
	@override String get allTime => 'Tutto il tempo';
	@override String get today => 'Oggi';
	@override String get thisWeek => 'Questa settimana';
	@override String get thisMonth => 'Questo mese';
	@override String get last3Months => 'Ultimi 3 mesi';
}

// Path: banner
class _StringsBannerIt extends StringsBannerEn {
	_StringsBannerIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 Ripasso di oggi';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} elemento',
		other: '${count} elementi',
	);
}

// Path: import
class _StringsImportIt extends StringsImportEn {
	_StringsImportIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importa file';
	@override String get supportedFormats => 'Formati supportati';
	@override String get synapseFormat => 'Formato Synapse';
	@override String get synapseFormatDesc => 'File di backup esportato da Synapse';
	@override String get markdownText => 'Markdown / Testo';
	@override String get markdownTextDesc => 'File Markdown o testo in stile conversazione';
	@override String get importFromClaude => 'Importa da Claude';
	@override String get claudeBrowserInstructions => '[Browser] claude.ai → Impostazioni → Privacy → Esporta dati';
	@override String get claudeDesktopInstructions => '[Desktop] In alto a sinistra ☰ → File → Impostazioni → Privacy → Esporta dati';
	@override String get selectConversationsJson => 'Seleziona conversations.json';
	@override String get claudeExportFile => 'File esportato da Claude';
	@override String get importFromChatGPT => 'Importa da ChatGPT';
	@override String get chatgptInstructions1 => '1. chatgpt.com → In alto a sinistra il tuo nome → Impostazioni';
	@override String get chatgptInstructions2 => '2. Controllo dati → Esporta dati';
	@override String get chatgptInstructions3 => '3. Estrai ZIP dall\'email e seleziona conversations.json';
	@override String get chatgptExportFile => 'File esportato da ChatGPT';
	@override String get otherFiles => 'Altri file';
	@override String get jsonMarkdownText => 'File JSON, Markdown, Testo';
	@override String get importing => 'Importazione...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: 'Elaborazione di ${count} file...',
		other: 'Elaborazione di ${count} file...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: 'Salvataggio di ${count} nota...',
		other: 'Salvataggio di ${count} note...',
	);
	@override String get importResults => 'Risultati importazione';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} nota',
		other: '${count} note',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} file ha avuto errori',
		other: '${count} file hanno avuto errori',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} nota importata',
		other: '${count} note importate',
	);
	@override String get couldNotReadFile => 'Impossibile leggere il file';
	@override String get parseFailed => 'Analisi fallita';
	@override String get error => 'Errore';
	@override String get importFailed => 'Importazione fallita';
	@override String get parsingClaude => 'Analisi dati Claude...';
	@override String get parsingChatGPT => 'Analisi dati ChatGPT...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => 'Testo';
	@override String get formatUnknown => 'Sconosciuto';
}

// Path: webSettings
class _StringsWebSettingsIt extends StringsWebSettingsEn {
	_StringsWebSettingsIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Sincronizzazione Google Drive';
	@override String loggedInAs({required Object email}) => 'Connesso come ${email}';
	@override String get notConnected => 'Non connesso';
	@override String get checking => 'Verifica...';
	@override String get logout => 'Disconnetti';
	@override String get autoSync => 'Sincronizzazione automatica';
	@override String get autoSyncDesc => 'Sincronizza automaticamente quando ci sono modifiche';
	@override String get syncNow => 'Sincronizza ora';
	@override String get manualSync => 'Esegui sincronizzazione manuale';
	@override String get lastSync => 'Ultima sincronizzazione';
	@override String lastSyncTime({required Object time}) => 'Ultima sincronizzazione: ${time}';
	@override String get syncComplete => 'Sincronizzazione completata';
	@override String get syncError => 'Errore di sincronizzazione';
	@override String get syncing => 'Sincronizzazione...';
	@override String get justNow => 'Adesso';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} minuto fa',
		other: '${count} minuti fa',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} ora fa',
		other: '${count} ore fa',
	);
	@override String get dataManagement => 'Dati';
	@override String get exportData => 'Esporta dati';
	@override String get exportDataDesc => 'Esporta tutte le note come JSON';
	@override String get deleteAllData => 'Elimina tutti i dati';
	@override String get deleteAllDataTitle => 'Elimina tutti i dati';
	@override String get deleteAllDataDesc => 'Questa azione non può essere annullata';
	@override String get deleteAllDataConfirm => 'Questa azione non può essere annullata. Sei sicuro di voler eliminare tutti i dati?';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} nota esportata',
		other: '${count} note esportate',
	);
	@override String exportFailed({required Object error}) => 'Esportazione fallita: ${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} nota eliminata',
		other: '${count} note eliminate',
	);
	@override String deleteFailed({required Object error}) => 'Eliminazione fallita: ${error}';
	@override String get appInfo => 'Info';
	@override String get version => 'Versione';
	@override String get privacyPolicy => 'Informativa sulla privacy';
	@override String get privacyPolicyDesc => 'Informazioni sul trattamento dei dati personali';
	@override String get termsOfService => 'Termini di servizio';
	@override String get openSourceLicenses => 'Licenze open source';
	@override String get viewLogs => 'Visualizza log';
	@override String get viewLogsDesc => 'Controlla i log di funzionamento dell\'app';
	@override String get github => 'GitHub';
	@override String get logViewer => 'Visualizzatore log';
	@override String get refresh => 'Aggiorna';
	@override String get clearLogs => 'Cancella log';
	@override String get logsCleared => 'Log cancellati';
	@override String get level => 'Livello';
	@override String get levelAll => 'Tutti';
	@override String get category => 'Categoria';
	@override String get categoryAll => 'Tutti';
	@override String get searchPlaceholder => 'Cerca...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} voce',
		other: '${count} voci',
	);
	@override String get noLogs => 'Nessun log';
	@override String get message => 'Messaggio';
	@override String get data => 'Dati';
	@override String get errorLabel => 'Errore';
	@override String get systemMode => 'Segue impostazioni di sistema';
	@override String get lightMode => 'Modalità chiara';
	@override String get darkMode => 'Modalità scura';
	@override String dateFormat({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportIt extends StringsSettingsImportEn {
	_StringsSettingsImportIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importa';
	@override String get claudeImport => 'Importa da Claude';
	@override String get chatgptImport => 'Importa da ChatGPT';
	@override String get importedMemos => 'Note importate';
	@override String get selectFileToImport => 'Seleziona file da importare';
	@override String get importing => 'Importazione...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count,
		one: '${count} nota importata',
		other: '${count} note importate',
	);
	@override String get noChanges => 'Nessuna modifica';
	@override String get importFailed => 'Importazione fallita';
	@override String get importFromClaude => 'Importa cronologia chat da Claude';
	@override String get claudeInstructions => '[Browser] claude.ai → Impostazioni → Privacy → Esporta dati\n[Desktop] In alto a sinistra ☰ → File → Impostazioni, o in basso a sinistra account → Impostazioni';
	@override String get openSettingsInBrowser => 'Apri impostazioni nel browser';
	@override String get selectClaudeExportFile => 'Seleziona file esportato da Claude';
}

// Path: settings.sync
class _StringsSettingsSyncIt extends StringsSettingsSyncEn {
	_StringsSettingsSyncIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sincronizzazione';
	@override String get googleDriveSync => 'Sincronizzazione Google Drive';
	@override String get autoSync => 'Sincronizzazione automatica';
	@override String get lastSync => 'Ultima sincronizzazione';
	@override String get syncNow => 'Sincronizza ora';
}

// Path: settings.advanced
class _StringsSettingsAdvancedIt extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Avanzate';
	@override String get autoStart => 'Avvia all\'accesso';
	@override String get minimizeToTray => 'Riduci a icona nella barra';
	@override String get notifications => 'Notifiche';
}

// Path: settings.about
class _StringsSettingsAboutIt extends StringsSettingsAboutEn {
	_StringsSettingsAboutIt._(StringsIt root) : this._root = root, super.internal(root);

	final StringsIt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Info';
	@override String get version => 'Versione';
	@override String get privacy => 'Informativa sulla privacy';
	@override String get terms => 'Termini di servizio';
	@override String get licenses => 'Licenze open source';
}

/// The flat map containing all translations for locale <it>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsIt {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'Conversazioni AI, organizzate',
			'app.description' => 'Gestisci in modo intelligente le tue conversazioni AI con funzioni di raccolta, organizzazione e revisione automatiche.',
			'common.ok' => 'OK',
			'common.cancel' => 'Annulla',
			'common.save' => 'Salva',
			'common.delete' => 'Elimina',
			'common.edit' => 'Modifica',
			'common.close' => 'Chiudi',
			'common.copy' => 'Copia',
			'common.share' => 'Condividi',
			'common.search' => 'Cerca',
			'common.settings' => 'Impostazioni',
			'common.loading' => 'Caricamento...',
			'common.error' => 'Errore',
			'common.retry' => 'Riprova',
			'common.today' => 'Oggi',
			'common.yesterday' => 'Ieri',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} messaggio', other: '${count} messaggi', ), 
			'emptyState.noResults' => 'Nessun risultato trovato',
			'emptyState.error' => 'Si è verificato un errore',
			'emptyState.noMemos' => 'Ancora nessuna nota',
			'emptyState.noMemosDescription' => 'Inizia una conversazione con l\'AI e le tue note appariranno qui.',
			'emptyState.startConversation' => 'Inizia conversazione',
			'memoCard.pinned' => 'Fissato',
			'memoCard.aiSummary' => 'Riepilogo AI',
			'memoCard.summarized' => 'Riepilogato da AI',
			'memoCard.doubleTapHint' => 'Tocca due volte per aprire',
			'flashback.forgot' => 'Dimenticato',
			'flashback.hard' => 'Difficile',
			'flashback.remember' => 'Ricordo',
			'flashback.easy' => 'Facile',
			'flashback.skip' => 'Salta',
			'flashback.seen' => 'Visto',
			'flashback.completed' => '🎉 Ripasso di oggi completato!',
			'flashback.seeYouTomorrow' => 'A domani',
			'flashback.review' => 'Ripassa',
			'flashback.rediscovery' => 'Riscoperta',
			'flashback.timeCapsule' => 'Capsula del tempo',
			'flashback.related' => 'Correlato',
			'settings.title' => 'Impostazioni',
			'settings.appearance' => 'Aspetto',
			'settings.theme' => 'Tema',
			'settings.themeSystem' => 'Sistema',
			'settings.themeLight' => 'Chiaro',
			'settings.themeDark' => 'Scuro',
			'settings.language' => 'Lingua',
			'settings.languageSystem' => 'Sistema',
			'settings.import.title' => 'Importa',
			'settings.import.claudeImport' => 'Importa da Claude',
			'settings.import.chatgptImport' => 'Importa da ChatGPT',
			'settings.import.importedMemos' => 'Note importate',
			'settings.import.selectFileToImport' => 'Seleziona file da importare',
			'settings.import.importing' => 'Importazione...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} nota importata', other: '${count} note importate', ), 
			'settings.import.noChanges' => 'Nessuna modifica',
			'settings.import.importFailed' => 'Importazione fallita',
			'settings.import.importFromClaude' => 'Importa cronologia chat da Claude',
			'settings.import.claudeInstructions' => '[Browser] claude.ai → Impostazioni → Privacy → Esporta dati\n[Desktop] In alto a sinistra ☰ → File → Impostazioni, o in basso a sinistra account → Impostazioni',
			'settings.import.openSettingsInBrowser' => 'Apri impostazioni nel browser',
			'settings.import.selectClaudeExportFile' => 'Seleziona file esportato da Claude',
			'settings.sync.title' => 'Sincronizzazione',
			'settings.sync.googleDriveSync' => 'Sincronizzazione Google Drive',
			'settings.sync.autoSync' => 'Sincronizzazione automatica',
			'settings.sync.lastSync' => 'Ultima sincronizzazione',
			'settings.sync.syncNow' => 'Sincronizza ora',
			'settings.advanced.title' => 'Avanzate',
			'settings.advanced.autoStart' => 'Avvia all\'accesso',
			'settings.advanced.minimizeToTray' => 'Riduci a icona nella barra',
			'settings.advanced.notifications' => 'Notifiche',
			'settings.about.title' => 'Info',
			'settings.about.version' => 'Versione',
			'settings.about.privacy' => 'Informativa sulla privacy',
			'settings.about.terms' => 'Termini di servizio',
			'settings.about.licenses' => 'Licenze open source',
			'memoDetail.copiedToClipboard' => 'Conversazione copiata negli appunti',
			'memoDetail.copyConversation' => 'Copia conversazione',
			'memoDetail.originalContent' => 'Contenuto originale',
			'memoDetail.preview' => 'Anteprima',
			'memoDetail.characters' => ({required Object count}) => '${count} caratteri',
			'notifications.newMemoAdded' => 'Nuova nota aggiunta',
			'notifications.syncComplete' => 'Sincronizzazione completata',
			'notifications.syncFailed' => 'Sincronizzazione fallita',
			'a11y.pinButton' => 'Fissa',
			'a11y.unpinButton' => 'Rimuovi fissaggio',
			'a11y.moreOptions' => 'Altre opzioni',
			'a11y.closeDialog' => 'Chiudi finestra',
			'a11y.searchMemos' => 'Cerca note',
			'a11y.searchHint' => 'Inserisci parole chiave per cercare note',
			'a11y.clearSearch' => 'Cancella ricerca',
			'navigation.today' => 'Oggi',
			'navigation.all' => 'Tutto',
			'navigation.flashback' => 'Ripasso',
			'navigation.discover' => 'Scopri',
			'navigation.settings' => 'Impostazioni',
			'actions.import' => 'Importa',
			'actions.close' => 'Chiudi',
			'actions.copyToClipboard' => 'Copia negli appunti',
			'actions.copied' => 'Copiato!',
			'compression.dialogTitle' => 'Genera prompt compresso',
			'compression.dialogDescription' => 'Genera un prompt compresso per trasferire il contesto della conversazione a un\'altra IA',
			'compression.level' => 'Livello di compressione',
			'compression.levelMinimal' => 'Minimo',
			'compression.levelBalanced' => 'Bilanciato',
			'compression.levelAggressive' => 'Aggressivo',
			'compression.format' => 'Formato',
			'compression.preview' => 'Anteprima',
			'compression.originalTokens' => 'Token originali',
			'compression.compressedTokens' => 'Compresso',
			'compression.compressionRatio' => 'Rapporto di compressione',
			'compression.reductionRate' => 'Riduzione',
			'compression.characterCount' => ({required Object count}) => '${count} caratteri',
			'today.greetingMorning' => 'Buongiorno',
			'today.greetingAfternoon' => 'Buon pomeriggio',
			'today.greetingEvening' => 'Buonasera',
			'today.totalMemos' => 'Note totali',
			'today.todaysMemos' => 'Note di oggi',
			'today.pinned' => 'Fissato',
			'today.flashbackTitle' => 'Ripasso di oggi',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} scheda di ripasso in attesa', other: '${count} schede di ripasso in attesa', ), 
			'today.recentActivity' => 'Attività recente',
			'time.justNow' => 'Adesso',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} minuto fa', other: '${count} minuti fa', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} ora fa', other: '${count} ore fa', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} giorno fa', other: '${count} giorni fa', ), 
			'sort.updatedDesc' => 'Aggiornato (Più recente)',
			'sort.updatedAsc' => 'Aggiornato (Più vecchio)',
			'sort.createdDesc' => 'Creato (Più recente)',
			'sort.createdAsc' => 'Creato (Più vecchio)',
			'sort.messageCountDesc' => 'Messaggi (Più)',
			'sort.messageCountAsc' => 'Messaggi (Meno)',
			'sort.titleAsc' => 'Titolo (A-Z)',
			'sort.titleDesc' => 'Titolo (Z-A)',
			'filter.active' => 'Attivo',
			'filter.archived' => 'Archiviato',
			'filter.all' => 'Tutto',
			'filter.allSources' => 'Tutte le fonti',
			'filter.allTime' => 'Tutto il tempo',
			'filter.today' => 'Oggi',
			'filter.thisWeek' => 'Questa settimana',
			'filter.thisMonth' => 'Questo mese',
			'filter.last3Months' => 'Ultimi 3 mesi',
			'banner.todayFlashback' => '🎯 Ripasso di oggi',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} elemento', other: '${count} elementi', ), 
			'import.title' => 'Importa file',
			'import.supportedFormats' => 'Formati supportati',
			'import.synapseFormat' => 'Formato Synapse',
			'import.synapseFormatDesc' => 'File di backup esportato da Synapse',
			'import.markdownText' => 'Markdown / Testo',
			'import.markdownTextDesc' => 'File Markdown o testo in stile conversazione',
			'import.importFromClaude' => 'Importa da Claude',
			'import.claudeBrowserInstructions' => '[Browser] claude.ai → Impostazioni → Privacy → Esporta dati',
			'import.claudeDesktopInstructions' => '[Desktop] In alto a sinistra ☰ → File → Impostazioni → Privacy → Esporta dati',
			'import.selectConversationsJson' => 'Seleziona conversations.json',
			'import.claudeExportFile' => 'File esportato da Claude',
			'import.importFromChatGPT' => 'Importa da ChatGPT',
			'import.chatgptInstructions1' => '1. chatgpt.com → In alto a sinistra il tuo nome → Impostazioni',
			'import.chatgptInstructions2' => '2. Controllo dati → Esporta dati',
			'import.chatgptInstructions3' => '3. Estrai ZIP dall\'email e seleziona conversations.json',
			'import.chatgptExportFile' => 'File esportato da ChatGPT',
			'import.otherFiles' => 'Altri file',
			'import.jsonMarkdownText' => 'File JSON, Markdown, Testo',
			'import.importing' => 'Importazione...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: 'Elaborazione di ${count} file...', other: 'Elaborazione di ${count} file...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: 'Salvataggio di ${count} nota...', other: 'Salvataggio di ${count} note...', ), 
			'import.importResults' => 'Risultati importazione',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} nota', other: '${count} note', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} file ha avuto errori', other: '${count} file hanno avuto errori', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} nota importata', other: '${count} note importate', ), 
			'import.couldNotReadFile' => 'Impossibile leggere il file',
			'import.parseFailed' => 'Analisi fallita',
			'import.error' => 'Errore',
			'import.importFailed' => 'Importazione fallita',
			'import.parsingClaude' => 'Analisi dati Claude...',
			'import.parsingChatGPT' => 'Analisi dati ChatGPT...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => 'Testo',
			'import.formatUnknown' => 'Sconosciuto',
			'webSettings.googleDriveSync' => 'Sincronizzazione Google Drive',
			'webSettings.loggedInAs' => ({required Object email}) => 'Connesso come ${email}',
			'webSettings.notConnected' => 'Non connesso',
			'webSettings.checking' => 'Verifica...',
			'webSettings.logout' => 'Disconnetti',
			'webSettings.autoSync' => 'Sincronizzazione automatica',
			'webSettings.autoSyncDesc' => 'Sincronizza automaticamente quando ci sono modifiche',
			'webSettings.syncNow' => 'Sincronizza ora',
			'webSettings.manualSync' => 'Esegui sincronizzazione manuale',
			'webSettings.lastSync' => 'Ultima sincronizzazione',
			'webSettings.lastSyncTime' => ({required Object time}) => 'Ultima sincronizzazione: ${time}',
			'webSettings.syncComplete' => 'Sincronizzazione completata',
			'webSettings.syncError' => 'Errore di sincronizzazione',
			'webSettings.syncing' => 'Sincronizzazione...',
			'webSettings.justNow' => 'Adesso',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} minuto fa', other: '${count} minuti fa', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} ora fa', other: '${count} ore fa', ), 
			'webSettings.dataManagement' => 'Dati',
			'webSettings.exportData' => 'Esporta dati',
			'webSettings.exportDataDesc' => 'Esporta tutte le note come JSON',
			'webSettings.deleteAllData' => 'Elimina tutti i dati',
			'webSettings.deleteAllDataTitle' => 'Elimina tutti i dati',
			'webSettings.deleteAllDataDesc' => 'Questa azione non può essere annullata',
			'webSettings.deleteAllDataConfirm' => 'Questa azione non può essere annullata. Sei sicuro di voler eliminare tutti i dati?',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} nota esportata', other: '${count} note esportate', ), 
			'webSettings.exportFailed' => ({required Object error}) => 'Esportazione fallita: ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} nota eliminata', other: '${count} note eliminate', ), 
			'webSettings.deleteFailed' => ({required Object error}) => 'Eliminazione fallita: ${error}',
			'webSettings.appInfo' => 'Info',
			'webSettings.version' => 'Versione',
			'webSettings.privacyPolicy' => 'Informativa sulla privacy',
			'webSettings.privacyPolicyDesc' => 'Informazioni sul trattamento dei dati personali',
			'webSettings.termsOfService' => 'Termini di servizio',
			'webSettings.openSourceLicenses' => 'Licenze open source',
			'webSettings.viewLogs' => 'Visualizza log',
			'webSettings.viewLogsDesc' => 'Controlla i log di funzionamento dell\'app',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => 'Visualizzatore log',
			'webSettings.refresh' => 'Aggiorna',
			'webSettings.clearLogs' => 'Cancella log',
			'webSettings.logsCleared' => 'Log cancellati',
			'webSettings.level' => 'Livello',
			'webSettings.levelAll' => 'Tutti',
			'webSettings.category' => 'Categoria',
			'webSettings.categoryAll' => 'Tutti',
			'webSettings.searchPlaceholder' => 'Cerca...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(count, one: '${count} voce', other: '${count} voci', ), 
			'webSettings.noLogs' => 'Nessun log',
			'webSettings.message' => 'Messaggio',
			'webSettings.data' => 'Dati',
			'webSettings.errorLabel' => 'Errore',
			'webSettings.systemMode' => 'Segue impostazioni di sistema',
			'webSettings.lightMode' => 'Modalità chiara',
			'webSettings.darkMode' => 'Modalità scura',
			'webSettings.dateFormat' => ({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}',
			_ => null,
		};
	}
}
