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
class StringsDe extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsDe({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.de,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <de>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsDe _root = this; // ignore: unused_field

	@override 
	StringsDe $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsDe(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppDe app = _StringsAppDe._(_root);
	@override late final _StringsCommonDe common = _StringsCommonDe._(_root);
	@override late final _StringsEmptyStateDe emptyState = _StringsEmptyStateDe._(_root);
	@override late final _StringsMemoCardDe memoCard = _StringsMemoCardDe._(_root);
	@override late final _StringsFlashbackDe flashback = _StringsFlashbackDe._(_root);
	@override late final _StringsSettingsDe settings = _StringsSettingsDe._(_root);
	@override late final _StringsMemoDetailDe memoDetail = _StringsMemoDetailDe._(_root);
	@override late final _StringsNotificationsDe notifications = _StringsNotificationsDe._(_root);
	@override late final _StringsA11yDe a11y = _StringsA11yDe._(_root);
	@override late final _StringsNavigationDe navigation = _StringsNavigationDe._(_root);
	@override late final _StringsActionsDe actions = _StringsActionsDe._(_root);
	@override late final _StringsCompressionDe compression = _StringsCompressionDe._(_root);
	@override late final _StringsTodayDe today = _StringsTodayDe._(_root);
	@override late final _StringsTimeDe time = _StringsTimeDe._(_root);
	@override late final _StringsSortDe sort = _StringsSortDe._(_root);
	@override late final _StringsFilterDe filter = _StringsFilterDe._(_root);
	@override late final _StringsBannerDe banner = _StringsBannerDe._(_root);
	@override late final _StringsImportDe import = _StringsImportDe._(_root);
	@override late final _StringsWebSettingsDe webSettings = _StringsWebSettingsDe._(_root);
}

// Path: app
class _StringsAppDe extends StringsAppEn {
	_StringsAppDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'KI-Gespräche, organisiert';
	@override String get description => 'Verwalten Sie Ihre KI-Gespräche intelligent mit automatischer Erfassung, Organisation und Überprüfungsfunktionen.';
}

// Path: common
class _StringsCommonDe extends StringsCommonEn {
	_StringsCommonDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get ok => 'OK';
	@override String get cancel => 'Abbrechen';
	@override String get save => 'Speichern';
	@override String get delete => 'Löschen';
	@override String get edit => 'Bearbeiten';
	@override String get close => 'Schließen';
	@override String get copy => 'Kopieren';
	@override String get share => 'Teilen';
	@override String get search => 'Suchen';
	@override String get settings => 'Einstellungen';
	@override String get loading => 'Laden...';
	@override String get error => 'Fehler';
	@override String get retry => 'Wiederholen';
	@override String get today => 'Heute';
	@override String get yesterday => 'Gestern';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Nachricht',
		other: '${count} Nachrichten',
	);
}

// Path: emptyState
class _StringsEmptyStateDe extends StringsEmptyStateEn {
	_StringsEmptyStateDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get noResults => 'Keine Ergebnisse gefunden';
	@override String get error => 'Ein Fehler ist aufgetreten';
	@override String get noMemos => 'Noch keine Memos';
	@override String get noMemosDescription => 'Starten Sie ein Gespräch mit KI, und Ihre Memos werden hier angezeigt.';
	@override String get startConversation => 'Gespräch starten';
}

// Path: memoCard
class _StringsMemoCardDe extends StringsMemoCardEn {
	_StringsMemoCardDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get pinned => 'Angeheftet';
	@override String get aiSummary => 'KI-Zusammenfassung';
	@override String get summarized => 'KI-zusammengefasst';
	@override String get doubleTapHint => 'Doppeltippen zum Öffnen';
}

// Path: flashback
class _StringsFlashbackDe extends StringsFlashbackEn {
	_StringsFlashbackDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get forgot => 'Vergessen';
	@override String get hard => 'Schwer';
	@override String get remember => 'Erinnern';
	@override String get easy => 'Leicht';
	@override String get skip => 'Überspringen';
	@override String get seen => 'Gesehen';
	@override String get completed => '🎉 Heutiger Rückblick abgeschlossen!';
	@override String get seeYouTomorrow => 'Bis morgen';
	@override String get review => 'Überprüfen';
	@override String get rediscovery => 'Wiederentdeckung';
	@override String get timeCapsule => 'Zeitkapsel';
	@override String get related => 'Verwandt';
}

// Path: settings
class _StringsSettingsDe extends StringsSettingsEn {
	_StringsSettingsDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Einstellungen';
	@override String get appearance => 'Darstellung';
	@override String get theme => 'Design';
	@override String get themeSystem => 'System';
	@override String get themeLight => 'Hell';
	@override String get themeDark => 'Dunkel';
	@override String get language => 'Sprache';
	@override String get languageSystem => 'System';
	@override late final _StringsSettingsImportDe import = _StringsSettingsImportDe._(_root);
	@override late final _StringsSettingsSyncDe sync = _StringsSettingsSyncDe._(_root);
	@override late final _StringsSettingsAdvancedDe advanced = _StringsSettingsAdvancedDe._(_root);
	@override late final _StringsSettingsAboutDe about = _StringsSettingsAboutDe._(_root);
}

// Path: memoDetail
class _StringsMemoDetailDe extends StringsMemoDetailEn {
	_StringsMemoDetailDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => 'Gespräch in Zwischenablage kopiert';
	@override String get copyConversation => 'Gespräch kopieren';
	@override String get originalContent => 'Originalinhalt';
	@override String get preview => 'Vorschau';
	@override String characters({required Object count}) => '${count} Zeichen';
}

// Path: notifications
class _StringsNotificationsDe extends StringsNotificationsEn {
	_StringsNotificationsDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => 'Neues Memo hinzugefügt';
	@override String get syncComplete => 'Synchronisierung abgeschlossen';
	@override String get syncFailed => 'Synchronisierung fehlgeschlagen';
}

// Path: a11y
class _StringsA11yDe extends StringsA11yEn {
	_StringsA11yDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get pinButton => 'Anheften';
	@override String get unpinButton => 'Lösen';
	@override String get moreOptions => 'Weitere Optionen';
	@override String get closeDialog => 'Dialog schließen';
	@override String get searchMemos => 'Memos suchen';
	@override String get searchHint => 'Stichwörter eingeben, um Memos zu suchen';
	@override String get clearSearch => 'Suche löschen';
}

// Path: navigation
class _StringsNavigationDe extends StringsNavigationEn {
	_StringsNavigationDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get today => 'Heute';
	@override String get all => 'Alle';
	@override String get flashback => 'Rückblick';
	@override String get discover => 'Entdecken';
	@override String get settings => 'Einstellungen';
}

// Path: actions
class _StringsActionsDe extends StringsActionsEn {
	_StringsActionsDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get import => 'Importieren';
	@override String get close => 'Schließen';
	@override String get copyToClipboard => 'In Zwischenablage kopieren';
	@override String get copied => 'Kopiert!';
}

// Path: compression
class _StringsCompressionDe extends StringsCompressionEn {
	_StringsCompressionDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => 'Komprimierten Prompt generieren';
	@override String get dialogDescription => 'Generieren Sie einen komprimierten Prompt, um den Gesprächskontext an eine andere KI weiterzugeben';
	@override String get level => 'Komprimierungsstufe';
	@override String get levelMinimal => 'Minimal';
	@override String get levelBalanced => 'Ausgewogen';
	@override String get levelAggressive => 'Aggressiv';
	@override String get format => 'Format';
	@override String get preview => 'Vorschau';
	@override String get originalTokens => 'Original-Token';
	@override String get compressedTokens => 'Komprimiert';
	@override String get compressionRatio => 'Komprimierungsverhältnis';
	@override String get reductionRate => 'Reduzierung';
	@override String characterCount({required Object count}) => '${count} Zeichen';
}

// Path: today
class _StringsTodayDe extends StringsTodayEn {
	_StringsTodayDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => 'Guten Morgen';
	@override String get greetingAfternoon => 'Guten Tag';
	@override String get greetingEvening => 'Guten Abend';
	@override String get totalMemos => 'Gesamte Memos';
	@override String get todaysMemos => 'Heutige Memos';
	@override String get pinned => 'Angeheftet';
	@override String get flashbackTitle => 'Heutiger Rückblick';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Überprüfungskarte wartet',
		other: '${count} Überprüfungskarten warten',
	);
	@override String get recentActivity => 'Letzte Aktivität';
}

// Path: time
class _StringsTimeDe extends StringsTimeEn {
	_StringsTimeDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get justNow => 'Gerade eben';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: 'Vor ${count} Minute',
		other: 'Vor ${count} Minuten',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: 'Vor ${count} Stunde',
		other: 'Vor ${count} Stunden',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: 'Vor ${count} Tag',
		other: 'Vor ${count} Tagen',
	);
}

// Path: sort
class _StringsSortDe extends StringsSortEn {
	_StringsSortDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => 'Aktualisiert (Neueste)';
	@override String get updatedAsc => 'Aktualisiert (Älteste)';
	@override String get createdDesc => 'Erstellt (Neueste)';
	@override String get createdAsc => 'Erstellt (Älteste)';
	@override String get messageCountDesc => 'Nachrichten (Meiste)';
	@override String get messageCountAsc => 'Nachrichten (Wenigste)';
	@override String get titleAsc => 'Titel (A-Z)';
	@override String get titleDesc => 'Titel (Z-A)';
}

// Path: filter
class _StringsFilterDe extends StringsFilterEn {
	_StringsFilterDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktiv';
	@override String get archived => 'Archiviert';
	@override String get all => 'Alle';
	@override String get allSources => 'Alle Quellen';
	@override String get allTime => 'Gesamte Zeit';
	@override String get today => 'Heute';
	@override String get thisWeek => 'Diese Woche';
	@override String get thisMonth => 'Diesen Monat';
	@override String get last3Months => 'Letzte 3 Monate';
}

// Path: banner
class _StringsBannerDe extends StringsBannerEn {
	_StringsBannerDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 Heutiger Rückblick';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Element',
		other: '${count} Elemente',
	);
}

// Path: import
class _StringsImportDe extends StringsImportEn {
	_StringsImportDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Dateien importieren';
	@override String get supportedFormats => 'Unterstützte Formate';
	@override String get synapseFormat => 'Synapse-Format';
	@override String get synapseFormatDesc => 'Von Synapse exportierte Sicherungsdatei';
	@override String get markdownText => 'Markdown / Text';
	@override String get markdownTextDesc => 'Gesprächsartige Markdown- oder Textdatei';
	@override String get importFromClaude => 'Von Claude importieren';
	@override String get claudeBrowserInstructions => '[Browser] claude.ai → Einstellungen → Datenschutz → Daten exportieren';
	@override String get claudeDesktopInstructions => '[Desktop] Oben links ☰ → Datei → Einstellungen → Datenschutz → Daten exportieren';
	@override String get selectConversationsJson => 'conversations.json auswählen';
	@override String get claudeExportFile => 'Von Claude exportierte Datei';
	@override String get importFromChatGPT => 'Von ChatGPT importieren';
	@override String get chatgptInstructions1 => '1. chatgpt.com → Oben links Ihr Name → Einstellungen';
	@override String get chatgptInstructions2 => '2. Datensteuerung → Daten exportieren';
	@override String get chatgptInstructions3 => '3. ZIP aus E-Mail entpacken und conversations.json auswählen';
	@override String get chatgptExportFile => 'Von ChatGPT exportierte Datei';
	@override String get otherFiles => 'Andere Dateien';
	@override String get jsonMarkdownText => 'JSON-, Markdown-, Text-Dateien';
	@override String get importing => 'Importieren...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Datei wird verarbeitet...',
		other: '${count} Dateien werden verarbeitet...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Memo wird gespeichert...',
		other: '${count} Memos werden gespeichert...',
	);
	@override String get importResults => 'Importergebnisse';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Memo',
		other: '${count} Memos',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Datei hatte Fehler',
		other: '${count} Dateien hatten Fehler',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Memo importiert',
		other: '${count} Memos importiert',
	);
	@override String get couldNotReadFile => 'Datei konnte nicht gelesen werden';
	@override String get parseFailed => 'Analyse fehlgeschlagen';
	@override String get error => 'Fehler';
	@override String get importFailed => 'Import fehlgeschlagen';
	@override String get parsingClaude => 'Claude-Daten werden analysiert...';
	@override String get parsingChatGPT => 'ChatGPT-Daten werden analysiert...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => 'Text';
	@override String get formatUnknown => 'Unbekannt';
}

// Path: webSettings
class _StringsWebSettingsDe extends StringsWebSettingsEn {
	_StringsWebSettingsDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Google Drive-Synchronisierung';
	@override String loggedInAs({required Object email}) => 'Angemeldet als ${email}';
	@override String get notConnected => 'Nicht verbunden';
	@override String get checking => 'Wird überprüft...';
	@override String get logout => 'Abmelden';
	@override String get autoSync => 'Automatische Synchronisierung';
	@override String get autoSyncDesc => 'Automatisch synchronisieren bei Änderungen';
	@override String get syncNow => 'Jetzt synchronisieren';
	@override String get manualSync => 'Synchronisierung manuell ausführen';
	@override String get lastSync => 'Zuletzt synchronisiert';
	@override String lastSyncTime({required Object time}) => 'Zuletzt synchronisiert: ${time}';
	@override String get syncComplete => 'Synchronisierung abgeschlossen';
	@override String get syncError => 'Synchronisierungsfehler';
	@override String get syncing => 'Synchronisieren...';
	@override String get justNow => 'Gerade eben';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: 'Vor ${count} Minute',
		other: 'Vor ${count} Minuten',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: 'Vor ${count} Stunde',
		other: 'Vor ${count} Stunden',
	);
	@override String get dataManagement => 'Daten';
	@override String get exportData => 'Daten exportieren';
	@override String get exportDataDesc => 'Alle Memos als JSON exportieren';
	@override String get deleteAllData => 'Alle Daten löschen';
	@override String get deleteAllDataTitle => 'Alle Daten löschen';
	@override String get deleteAllDataDesc => 'Diese Aktion kann nicht rückgängig gemacht werden';
	@override String get deleteAllDataConfirm => 'Diese Aktion kann nicht rückgängig gemacht werden. Sind Sie sicher, dass Sie alle Daten löschen möchten?';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Memo exportiert',
		other: '${count} Memos exportiert',
	);
	@override String exportFailed({required Object error}) => 'Export fehlgeschlagen: ${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Memo gelöscht',
		other: '${count} Memos gelöscht',
	);
	@override String deleteFailed({required Object error}) => 'Löschen fehlgeschlagen: ${error}';
	@override String get appInfo => 'Über';
	@override String get version => 'Version';
	@override String get privacyPolicy => 'Datenschutzrichtlinie';
	@override String get privacyPolicyDesc => 'Über die Verarbeitung personenbezogener Daten';
	@override String get termsOfService => 'Nutzungsbedingungen';
	@override String get openSourceLicenses => 'Open-Source-Lizenzen';
	@override String get viewLogs => 'Protokolle anzeigen';
	@override String get viewLogsDesc => 'App-Betriebsprotokolle überprüfen';
	@override String get github => 'GitHub';
	@override String get logViewer => 'Protokollansicht';
	@override String get refresh => 'Aktualisieren';
	@override String get clearLogs => 'Protokolle löschen';
	@override String get logsCleared => 'Protokolle gelöscht';
	@override String get level => 'Stufe';
	@override String get levelAll => 'Alle';
	@override String get category => 'Kategorie';
	@override String get categoryAll => 'Alle';
	@override String get searchPlaceholder => 'Suchen...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Eintrag',
		other: '${count} Einträge',
	);
	@override String get noLogs => 'Keine Protokolle';
	@override String get message => 'Nachricht';
	@override String get data => 'Daten';
	@override String get errorLabel => 'Fehler';
	@override String get systemMode => 'Folgt Systemeinstellungen';
	@override String get lightMode => 'Heller Modus';
	@override String get darkMode => 'Dunkler Modus';
	@override String dateFormat({required Object day, required Object month, required Object hour, required Object minute}) => '${day}.${month} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportDe extends StringsSettingsImportEn {
	_StringsSettingsImportDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importieren';
	@override String get claudeImport => 'Claude-Import';
	@override String get chatgptImport => 'ChatGPT-Import';
	@override String get importedMemos => 'Importierte Memos';
	@override String get selectFileToImport => 'Datei zum Importieren auswählen';
	@override String get importing => 'Importieren...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count,
		one: '${count} Memo importiert',
		other: '${count} Memos importiert',
	);
	@override String get noChanges => 'Keine Änderungen';
	@override String get importFailed => 'Import fehlgeschlagen';
	@override String get importFromClaude => 'Chatverlauf von Claude importieren';
	@override String get claudeInstructions => '[Browser] claude.ai → Einstellungen → Datenschutz → Daten exportieren\n[Desktop] Oben links ☰ → Datei → Einstellungen, oder unten links Konto → Einstellungen';
	@override String get openSettingsInBrowser => 'Einstellungen im Browser öffnen';
	@override String get selectClaudeExportFile => 'Claude-Exportdatei auswählen';
}

// Path: settings.sync
class _StringsSettingsSyncDe extends StringsSettingsSyncEn {
	_StringsSettingsSyncDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Synchronisierung';
	@override String get googleDriveSync => 'Google Drive-Synchronisierung';
	@override String get autoSync => 'Automatische Synchronisierung';
	@override String get lastSync => 'Zuletzt synchronisiert';
	@override String get syncNow => 'Jetzt synchronisieren';
}

// Path: settings.advanced
class _StringsSettingsAdvancedDe extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Erweitert';
	@override String get autoStart => 'Bei Anmeldung starten';
	@override String get minimizeToTray => 'In Taskleiste minimieren';
	@override String get notifications => 'Benachrichtigungen';
}

// Path: settings.about
class _StringsSettingsAboutDe extends StringsSettingsAboutEn {
	_StringsSettingsAboutDe._(StringsDe root) : this._root = root, super.internal(root);

	final StringsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Über';
	@override String get version => 'Version';
	@override String get privacy => 'Datenschutzrichtlinie';
	@override String get terms => 'Nutzungsbedingungen';
	@override String get licenses => 'Open-Source-Lizenzen';
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsDe {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'KI-Gespräche, organisiert',
			'app.description' => 'Verwalten Sie Ihre KI-Gespräche intelligent mit automatischer Erfassung, Organisation und Überprüfungsfunktionen.',
			'common.ok' => 'OK',
			'common.cancel' => 'Abbrechen',
			'common.save' => 'Speichern',
			'common.delete' => 'Löschen',
			'common.edit' => 'Bearbeiten',
			'common.close' => 'Schließen',
			'common.copy' => 'Kopieren',
			'common.share' => 'Teilen',
			'common.search' => 'Suchen',
			'common.settings' => 'Einstellungen',
			'common.loading' => 'Laden...',
			'common.error' => 'Fehler',
			'common.retry' => 'Wiederholen',
			'common.today' => 'Heute',
			'common.yesterday' => 'Gestern',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Nachricht', other: '${count} Nachrichten', ), 
			'emptyState.noResults' => 'Keine Ergebnisse gefunden',
			'emptyState.error' => 'Ein Fehler ist aufgetreten',
			'emptyState.noMemos' => 'Noch keine Memos',
			'emptyState.noMemosDescription' => 'Starten Sie ein Gespräch mit KI, und Ihre Memos werden hier angezeigt.',
			'emptyState.startConversation' => 'Gespräch starten',
			'memoCard.pinned' => 'Angeheftet',
			'memoCard.aiSummary' => 'KI-Zusammenfassung',
			'memoCard.summarized' => 'KI-zusammengefasst',
			'memoCard.doubleTapHint' => 'Doppeltippen zum Öffnen',
			'flashback.forgot' => 'Vergessen',
			'flashback.hard' => 'Schwer',
			'flashback.remember' => 'Erinnern',
			'flashback.easy' => 'Leicht',
			'flashback.skip' => 'Überspringen',
			'flashback.seen' => 'Gesehen',
			'flashback.completed' => '🎉 Heutiger Rückblick abgeschlossen!',
			'flashback.seeYouTomorrow' => 'Bis morgen',
			'flashback.review' => 'Überprüfen',
			'flashback.rediscovery' => 'Wiederentdeckung',
			'flashback.timeCapsule' => 'Zeitkapsel',
			'flashback.related' => 'Verwandt',
			'settings.title' => 'Einstellungen',
			'settings.appearance' => 'Darstellung',
			'settings.theme' => 'Design',
			'settings.themeSystem' => 'System',
			'settings.themeLight' => 'Hell',
			'settings.themeDark' => 'Dunkel',
			'settings.language' => 'Sprache',
			'settings.languageSystem' => 'System',
			'settings.import.title' => 'Importieren',
			'settings.import.claudeImport' => 'Claude-Import',
			'settings.import.chatgptImport' => 'ChatGPT-Import',
			'settings.import.importedMemos' => 'Importierte Memos',
			'settings.import.selectFileToImport' => 'Datei zum Importieren auswählen',
			'settings.import.importing' => 'Importieren...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Memo importiert', other: '${count} Memos importiert', ), 
			'settings.import.noChanges' => 'Keine Änderungen',
			'settings.import.importFailed' => 'Import fehlgeschlagen',
			'settings.import.importFromClaude' => 'Chatverlauf von Claude importieren',
			'settings.import.claudeInstructions' => '[Browser] claude.ai → Einstellungen → Datenschutz → Daten exportieren\n[Desktop] Oben links ☰ → Datei → Einstellungen, oder unten links Konto → Einstellungen',
			'settings.import.openSettingsInBrowser' => 'Einstellungen im Browser öffnen',
			'settings.import.selectClaudeExportFile' => 'Claude-Exportdatei auswählen',
			'settings.sync.title' => 'Synchronisierung',
			'settings.sync.googleDriveSync' => 'Google Drive-Synchronisierung',
			'settings.sync.autoSync' => 'Automatische Synchronisierung',
			'settings.sync.lastSync' => 'Zuletzt synchronisiert',
			'settings.sync.syncNow' => 'Jetzt synchronisieren',
			'settings.advanced.title' => 'Erweitert',
			'settings.advanced.autoStart' => 'Bei Anmeldung starten',
			'settings.advanced.minimizeToTray' => 'In Taskleiste minimieren',
			'settings.advanced.notifications' => 'Benachrichtigungen',
			'settings.about.title' => 'Über',
			'settings.about.version' => 'Version',
			'settings.about.privacy' => 'Datenschutzrichtlinie',
			'settings.about.terms' => 'Nutzungsbedingungen',
			'settings.about.licenses' => 'Open-Source-Lizenzen',
			'memoDetail.copiedToClipboard' => 'Gespräch in Zwischenablage kopiert',
			'memoDetail.copyConversation' => 'Gespräch kopieren',
			'memoDetail.originalContent' => 'Originalinhalt',
			'memoDetail.preview' => 'Vorschau',
			'memoDetail.characters' => ({required Object count}) => '${count} Zeichen',
			'notifications.newMemoAdded' => 'Neues Memo hinzugefügt',
			'notifications.syncComplete' => 'Synchronisierung abgeschlossen',
			'notifications.syncFailed' => 'Synchronisierung fehlgeschlagen',
			'a11y.pinButton' => 'Anheften',
			'a11y.unpinButton' => 'Lösen',
			'a11y.moreOptions' => 'Weitere Optionen',
			'a11y.closeDialog' => 'Dialog schließen',
			'a11y.searchMemos' => 'Memos suchen',
			'a11y.searchHint' => 'Stichwörter eingeben, um Memos zu suchen',
			'a11y.clearSearch' => 'Suche löschen',
			'navigation.today' => 'Heute',
			'navigation.all' => 'Alle',
			'navigation.flashback' => 'Rückblick',
			'navigation.discover' => 'Entdecken',
			'navigation.settings' => 'Einstellungen',
			'actions.import' => 'Importieren',
			'actions.close' => 'Schließen',
			'actions.copyToClipboard' => 'In Zwischenablage kopieren',
			'actions.copied' => 'Kopiert!',
			'compression.dialogTitle' => 'Komprimierten Prompt generieren',
			'compression.dialogDescription' => 'Generieren Sie einen komprimierten Prompt, um den Gesprächskontext an eine andere KI weiterzugeben',
			'compression.level' => 'Komprimierungsstufe',
			'compression.levelMinimal' => 'Minimal',
			'compression.levelBalanced' => 'Ausgewogen',
			'compression.levelAggressive' => 'Aggressiv',
			'compression.format' => 'Format',
			'compression.preview' => 'Vorschau',
			'compression.originalTokens' => 'Original-Token',
			'compression.compressedTokens' => 'Komprimiert',
			'compression.compressionRatio' => 'Komprimierungsverhältnis',
			'compression.reductionRate' => 'Reduzierung',
			'compression.characterCount' => ({required Object count}) => '${count} Zeichen',
			'today.greetingMorning' => 'Guten Morgen',
			'today.greetingAfternoon' => 'Guten Tag',
			'today.greetingEvening' => 'Guten Abend',
			'today.totalMemos' => 'Gesamte Memos',
			'today.todaysMemos' => 'Heutige Memos',
			'today.pinned' => 'Angeheftet',
			'today.flashbackTitle' => 'Heutiger Rückblick',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Überprüfungskarte wartet', other: '${count} Überprüfungskarten warten', ), 
			'today.recentActivity' => 'Letzte Aktivität',
			'time.justNow' => 'Gerade eben',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: 'Vor ${count} Minute', other: 'Vor ${count} Minuten', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: 'Vor ${count} Stunde', other: 'Vor ${count} Stunden', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: 'Vor ${count} Tag', other: 'Vor ${count} Tagen', ), 
			'sort.updatedDesc' => 'Aktualisiert (Neueste)',
			'sort.updatedAsc' => 'Aktualisiert (Älteste)',
			'sort.createdDesc' => 'Erstellt (Neueste)',
			'sort.createdAsc' => 'Erstellt (Älteste)',
			'sort.messageCountDesc' => 'Nachrichten (Meiste)',
			'sort.messageCountAsc' => 'Nachrichten (Wenigste)',
			'sort.titleAsc' => 'Titel (A-Z)',
			'sort.titleDesc' => 'Titel (Z-A)',
			'filter.active' => 'Aktiv',
			'filter.archived' => 'Archiviert',
			'filter.all' => 'Alle',
			'filter.allSources' => 'Alle Quellen',
			'filter.allTime' => 'Gesamte Zeit',
			'filter.today' => 'Heute',
			'filter.thisWeek' => 'Diese Woche',
			'filter.thisMonth' => 'Diesen Monat',
			'filter.last3Months' => 'Letzte 3 Monate',
			'banner.todayFlashback' => '🎯 Heutiger Rückblick',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Element', other: '${count} Elemente', ), 
			'import.title' => 'Dateien importieren',
			'import.supportedFormats' => 'Unterstützte Formate',
			'import.synapseFormat' => 'Synapse-Format',
			'import.synapseFormatDesc' => 'Von Synapse exportierte Sicherungsdatei',
			'import.markdownText' => 'Markdown / Text',
			'import.markdownTextDesc' => 'Gesprächsartige Markdown- oder Textdatei',
			'import.importFromClaude' => 'Von Claude importieren',
			'import.claudeBrowserInstructions' => '[Browser] claude.ai → Einstellungen → Datenschutz → Daten exportieren',
			'import.claudeDesktopInstructions' => '[Desktop] Oben links ☰ → Datei → Einstellungen → Datenschutz → Daten exportieren',
			'import.selectConversationsJson' => 'conversations.json auswählen',
			'import.claudeExportFile' => 'Von Claude exportierte Datei',
			'import.importFromChatGPT' => 'Von ChatGPT importieren',
			'import.chatgptInstructions1' => '1. chatgpt.com → Oben links Ihr Name → Einstellungen',
			'import.chatgptInstructions2' => '2. Datensteuerung → Daten exportieren',
			'import.chatgptInstructions3' => '3. ZIP aus E-Mail entpacken und conversations.json auswählen',
			'import.chatgptExportFile' => 'Von ChatGPT exportierte Datei',
			'import.otherFiles' => 'Andere Dateien',
			'import.jsonMarkdownText' => 'JSON-, Markdown-, Text-Dateien',
			'import.importing' => 'Importieren...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Datei wird verarbeitet...', other: '${count} Dateien werden verarbeitet...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Memo wird gespeichert...', other: '${count} Memos werden gespeichert...', ), 
			'import.importResults' => 'Importergebnisse',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Memo', other: '${count} Memos', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Datei hatte Fehler', other: '${count} Dateien hatten Fehler', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Memo importiert', other: '${count} Memos importiert', ), 
			'import.couldNotReadFile' => 'Datei konnte nicht gelesen werden',
			'import.parseFailed' => 'Analyse fehlgeschlagen',
			'import.error' => 'Fehler',
			'import.importFailed' => 'Import fehlgeschlagen',
			'import.parsingClaude' => 'Claude-Daten werden analysiert...',
			'import.parsingChatGPT' => 'ChatGPT-Daten werden analysiert...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => 'Text',
			'import.formatUnknown' => 'Unbekannt',
			'webSettings.googleDriveSync' => 'Google Drive-Synchronisierung',
			'webSettings.loggedInAs' => ({required Object email}) => 'Angemeldet als ${email}',
			'webSettings.notConnected' => 'Nicht verbunden',
			'webSettings.checking' => 'Wird überprüft...',
			'webSettings.logout' => 'Abmelden',
			'webSettings.autoSync' => 'Automatische Synchronisierung',
			'webSettings.autoSyncDesc' => 'Automatisch synchronisieren bei Änderungen',
			'webSettings.syncNow' => 'Jetzt synchronisieren',
			'webSettings.manualSync' => 'Synchronisierung manuell ausführen',
			'webSettings.lastSync' => 'Zuletzt synchronisiert',
			'webSettings.lastSyncTime' => ({required Object time}) => 'Zuletzt synchronisiert: ${time}',
			'webSettings.syncComplete' => 'Synchronisierung abgeschlossen',
			'webSettings.syncError' => 'Synchronisierungsfehler',
			'webSettings.syncing' => 'Synchronisieren...',
			'webSettings.justNow' => 'Gerade eben',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: 'Vor ${count} Minute', other: 'Vor ${count} Minuten', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: 'Vor ${count} Stunde', other: 'Vor ${count} Stunden', ), 
			'webSettings.dataManagement' => 'Daten',
			'webSettings.exportData' => 'Daten exportieren',
			'webSettings.exportDataDesc' => 'Alle Memos als JSON exportieren',
			'webSettings.deleteAllData' => 'Alle Daten löschen',
			'webSettings.deleteAllDataTitle' => 'Alle Daten löschen',
			'webSettings.deleteAllDataDesc' => 'Diese Aktion kann nicht rückgängig gemacht werden',
			'webSettings.deleteAllDataConfirm' => 'Diese Aktion kann nicht rückgängig gemacht werden. Sind Sie sicher, dass Sie alle Daten löschen möchten?',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Memo exportiert', other: '${count} Memos exportiert', ), 
			'webSettings.exportFailed' => ({required Object error}) => 'Export fehlgeschlagen: ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Memo gelöscht', other: '${count} Memos gelöscht', ), 
			'webSettings.deleteFailed' => ({required Object error}) => 'Löschen fehlgeschlagen: ${error}',
			'webSettings.appInfo' => 'Über',
			'webSettings.version' => 'Version',
			'webSettings.privacyPolicy' => 'Datenschutzrichtlinie',
			'webSettings.privacyPolicyDesc' => 'Über die Verarbeitung personenbezogener Daten',
			'webSettings.termsOfService' => 'Nutzungsbedingungen',
			'webSettings.openSourceLicenses' => 'Open-Source-Lizenzen',
			'webSettings.viewLogs' => 'Protokolle anzeigen',
			'webSettings.viewLogsDesc' => 'App-Betriebsprotokolle überprüfen',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => 'Protokollansicht',
			'webSettings.refresh' => 'Aktualisieren',
			'webSettings.clearLogs' => 'Protokolle löschen',
			'webSettings.logsCleared' => 'Protokolle gelöscht',
			'webSettings.level' => 'Stufe',
			'webSettings.levelAll' => 'Alle',
			'webSettings.category' => 'Kategorie',
			'webSettings.categoryAll' => 'Alle',
			'webSettings.searchPlaceholder' => 'Suchen...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(count, one: '${count} Eintrag', other: '${count} Einträge', ), 
			'webSettings.noLogs' => 'Keine Protokolle',
			'webSettings.message' => 'Nachricht',
			'webSettings.data' => 'Daten',
			'webSettings.errorLabel' => 'Fehler',
			'webSettings.systemMode' => 'Folgt Systemeinstellungen',
			'webSettings.lightMode' => 'Heller Modus',
			'webSettings.darkMode' => 'Dunkler Modus',
			'webSettings.dateFormat' => ({required Object day, required Object month, required Object hour, required Object minute}) => '${day}.${month} ${hour}:${minute}',
			_ => null,
		};
	}
}
