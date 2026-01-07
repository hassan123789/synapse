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
class StringsFr extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsFr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsFr _root = this; // ignore: unused_field

	@override 
	StringsFr $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsFr(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppFr app = _StringsAppFr._(_root);
	@override late final _StringsCommonFr common = _StringsCommonFr._(_root);
	@override late final _StringsEmptyStateFr emptyState = _StringsEmptyStateFr._(_root);
	@override late final _StringsMemoCardFr memoCard = _StringsMemoCardFr._(_root);
	@override late final _StringsFlashbackFr flashback = _StringsFlashbackFr._(_root);
	@override late final _StringsSettingsFr settings = _StringsSettingsFr._(_root);
	@override late final _StringsMemoDetailFr memoDetail = _StringsMemoDetailFr._(_root);
	@override late final _StringsNotificationsFr notifications = _StringsNotificationsFr._(_root);
	@override late final _StringsA11yFr a11y = _StringsA11yFr._(_root);
	@override late final _StringsNavigationFr navigation = _StringsNavigationFr._(_root);
	@override late final _StringsActionsFr actions = _StringsActionsFr._(_root);
	@override late final _StringsCompressionFr compression = _StringsCompressionFr._(_root);
	@override late final _StringsTodayFr today = _StringsTodayFr._(_root);
	@override late final _StringsTimeFr time = _StringsTimeFr._(_root);
	@override late final _StringsSortFr sort = _StringsSortFr._(_root);
	@override late final _StringsFilterFr filter = _StringsFilterFr._(_root);
	@override late final _StringsBannerFr banner = _StringsBannerFr._(_root);
	@override late final _StringsImportFr import = _StringsImportFr._(_root);
	@override late final _StringsWebSettingsFr webSettings = _StringsWebSettingsFr._(_root);
}

// Path: app
class _StringsAppFr extends StringsAppEn {
	_StringsAppFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'Conversations IA, organisées';
	@override String get description => 'Gérez intelligemment vos conversations IA avec des fonctionnalités de collecte, d\'organisation et de révision automatiques.';
}

// Path: common
class _StringsCommonFr extends StringsCommonEn {
	_StringsCommonFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get ok => 'OK';
	@override String get cancel => 'Annuler';
	@override String get save => 'Enregistrer';
	@override String get delete => 'Supprimer';
	@override String get edit => 'Modifier';
	@override String get close => 'Fermer';
	@override String get copy => 'Copier';
	@override String get share => 'Partager';
	@override String get search => 'Rechercher';
	@override String get settings => 'Paramètres';
	@override String get loading => 'Chargement...';
	@override String get error => 'Erreur';
	@override String get retry => 'Réessayer';
	@override String get today => 'Aujourd\'hui';
	@override String get yesterday => 'Hier';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} message',
		other: '${count} messages',
	);
}

// Path: emptyState
class _StringsEmptyStateFr extends StringsEmptyStateEn {
	_StringsEmptyStateFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get noResults => 'Aucun résultat trouvé';
	@override String get error => 'Une erreur s\'est produite';
	@override String get noMemos => 'Pas encore de mémos';
	@override String get noMemosDescription => 'Démarrez une conversation avec l\'IA et vos mémos apparaîtront ici.';
	@override String get startConversation => 'Démarrer une conversation';
}

// Path: memoCard
class _StringsMemoCardFr extends StringsMemoCardEn {
	_StringsMemoCardFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get pinned => 'Épinglé';
	@override String get aiSummary => 'Résumé IA';
	@override String get summarized => 'Résumé par IA';
	@override String get doubleTapHint => 'Appuyez deux fois pour ouvrir';
}

// Path: flashback
class _StringsFlashbackFr extends StringsFlashbackEn {
	_StringsFlashbackFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get forgot => 'Oublié';
	@override String get hard => 'Difficile';
	@override String get remember => 'Je me souviens';
	@override String get easy => 'Facile';
	@override String get skip => 'Passer';
	@override String get seen => 'Vu';
	@override String get completed => '🎉 Révision du jour terminée !';
	@override String get seeYouTomorrow => 'À demain';
	@override String get review => 'Réviser';
	@override String get rediscovery => 'Redécouverte';
	@override String get timeCapsule => 'Capsule temporelle';
	@override String get related => 'Associé';
}

// Path: settings
class _StringsSettingsFr extends StringsSettingsEn {
	_StringsSettingsFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Paramètres';
	@override String get appearance => 'Apparence';
	@override String get theme => 'Thème';
	@override String get themeSystem => 'Système';
	@override String get themeLight => 'Clair';
	@override String get themeDark => 'Sombre';
	@override String get language => 'Langue';
	@override String get languageSystem => 'Système';
	@override late final _StringsSettingsImportFr import = _StringsSettingsImportFr._(_root);
	@override late final _StringsSettingsSyncFr sync = _StringsSettingsSyncFr._(_root);
	@override late final _StringsSettingsAdvancedFr advanced = _StringsSettingsAdvancedFr._(_root);
	@override late final _StringsSettingsAboutFr about = _StringsSettingsAboutFr._(_root);
}

// Path: memoDetail
class _StringsMemoDetailFr extends StringsMemoDetailEn {
	_StringsMemoDetailFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => 'Conversation copiée dans le presse-papiers';
	@override String get copyConversation => 'Copier la conversation';
	@override String get originalContent => 'Contenu original';
	@override String get preview => 'Aperçu';
	@override String characters({required Object count}) => '${count} caractères';
}

// Path: notifications
class _StringsNotificationsFr extends StringsNotificationsEn {
	_StringsNotificationsFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => 'Nouveau mémo ajouté';
	@override String get syncComplete => 'Synchronisation terminée';
	@override String get syncFailed => 'Échec de la synchronisation';
}

// Path: a11y
class _StringsA11yFr extends StringsA11yEn {
	_StringsA11yFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get pinButton => 'Épingler';
	@override String get unpinButton => 'Désépingler';
	@override String get moreOptions => 'Plus d\'options';
	@override String get closeDialog => 'Fermer la boîte de dialogue';
	@override String get searchMemos => 'Rechercher des mémos';
	@override String get searchHint => 'Entrez des mots-clés pour rechercher des mémos';
	@override String get clearSearch => 'Effacer la recherche';
}

// Path: navigation
class _StringsNavigationFr extends StringsNavigationEn {
	_StringsNavigationFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get today => 'Aujourd\'hui';
	@override String get all => 'Tout';
	@override String get flashback => 'Révision';
	@override String get discover => 'Découvrir';
	@override String get settings => 'Paramètres';
}

// Path: actions
class _StringsActionsFr extends StringsActionsEn {
	_StringsActionsFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get import => 'Importer';
	@override String get close => 'Fermer';
	@override String get copyToClipboard => 'Copier dans le presse-papiers';
	@override String get copied => 'Copié !';
}

// Path: compression
class _StringsCompressionFr extends StringsCompressionEn {
	_StringsCompressionFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => 'Générer un prompt compressé';
	@override String get dialogDescription => 'Générez un prompt compressé pour transmettre le contexte de la conversation à une autre IA';
	@override String get level => 'Niveau de compression';
	@override String get levelMinimal => 'Minimal';
	@override String get levelBalanced => 'Équilibré';
	@override String get levelAggressive => 'Agressif';
	@override String get format => 'Format';
	@override String get preview => 'Aperçu';
	@override String get originalTokens => 'Tokens originaux';
	@override String get compressedTokens => 'Compressé';
	@override String get compressionRatio => 'Taux de compression';
	@override String get reductionRate => 'Réduction';
	@override String characterCount({required Object count}) => '${count} caractères';
}

// Path: today
class _StringsTodayFr extends StringsTodayEn {
	_StringsTodayFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => 'Bonjour';
	@override String get greetingAfternoon => 'Bon après-midi';
	@override String get greetingEvening => 'Bonsoir';
	@override String get totalMemos => 'Total des mémos';
	@override String get todaysMemos => 'Mémos d\'aujourd\'hui';
	@override String get pinned => 'Épinglé';
	@override String get flashbackTitle => 'Révision du jour';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} carte de révision en attente',
		other: '${count} cartes de révision en attente',
	);
	@override String get recentActivity => 'Activité récente';
}

// Path: time
class _StringsTimeFr extends StringsTimeEn {
	_StringsTimeFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get justNow => 'À l\'instant';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: 'Il y a ${count} minute',
		other: 'Il y a ${count} minutes',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: 'Il y a ${count} heure',
		other: 'Il y a ${count} heures',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: 'Il y a ${count} jour',
		other: 'Il y a ${count} jours',
	);
}

// Path: sort
class _StringsSortFr extends StringsSortEn {
	_StringsSortFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => 'Mis à jour (Plus récent)';
	@override String get updatedAsc => 'Mis à jour (Plus ancien)';
	@override String get createdDesc => 'Créé (Plus récent)';
	@override String get createdAsc => 'Créé (Plus ancien)';
	@override String get messageCountDesc => 'Messages (Plus)';
	@override String get messageCountAsc => 'Messages (Moins)';
	@override String get titleAsc => 'Titre (A-Z)';
	@override String get titleDesc => 'Titre (Z-A)';
}

// Path: filter
class _StringsFilterFr extends StringsFilterEn {
	_StringsFilterFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get active => 'Actif';
	@override String get archived => 'Archivé';
	@override String get all => 'Tout';
	@override String get allSources => 'Toutes les sources';
	@override String get allTime => 'Tout le temps';
	@override String get today => 'Aujourd\'hui';
	@override String get thisWeek => 'Cette semaine';
	@override String get thisMonth => 'Ce mois-ci';
	@override String get last3Months => '3 derniers mois';
}

// Path: banner
class _StringsBannerFr extends StringsBannerEn {
	_StringsBannerFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 Révision du jour';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} élément',
		other: '${count} éléments',
	);
}

// Path: import
class _StringsImportFr extends StringsImportEn {
	_StringsImportFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importer des fichiers';
	@override String get supportedFormats => 'Formats pris en charge';
	@override String get synapseFormat => 'Format Synapse';
	@override String get synapseFormatDesc => 'Fichier de sauvegarde exporté depuis Synapse';
	@override String get markdownText => 'Markdown / Texte';
	@override String get markdownTextDesc => 'Fichier Markdown ou texte de style conversation';
	@override String get importFromClaude => 'Importer depuis Claude';
	@override String get claudeBrowserInstructions => '[Navigateur] claude.ai → Paramètres → Confidentialité → Exporter les données';
	@override String get claudeDesktopInstructions => '[Bureau] En haut à gauche ☰ → Fichier → Paramètres → Confidentialité → Exporter les données';
	@override String get selectConversationsJson => 'Sélectionner conversations.json';
	@override String get claudeExportFile => 'Fichier exporté depuis Claude';
	@override String get importFromChatGPT => 'Importer depuis ChatGPT';
	@override String get chatgptInstructions1 => '1. chatgpt.com → En haut à gauche votre nom → Paramètres';
	@override String get chatgptInstructions2 => '2. Contrôle des données → Exporter les données';
	@override String get chatgptInstructions3 => '3. Extraire le ZIP de l\'e-mail et sélectionner conversations.json';
	@override String get chatgptExportFile => 'Fichier exporté depuis ChatGPT';
	@override String get otherFiles => 'Autres fichiers';
	@override String get jsonMarkdownText => 'Fichiers JSON, Markdown, Texte';
	@override String get importing => 'Importation...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: 'Traitement de ${count} fichier...',
		other: 'Traitement de ${count} fichiers...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: 'Enregistrement de ${count} mémo...',
		other: 'Enregistrement de ${count} mémos...',
	);
	@override String get importResults => 'Résultats de l\'importation';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} mémo',
		other: '${count} mémos',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} fichier a eu des erreurs',
		other: '${count} fichiers ont eu des erreurs',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} mémo importé',
		other: '${count} mémos importés',
	);
	@override String get couldNotReadFile => 'Impossible de lire le fichier';
	@override String get parseFailed => 'Échec de l\'analyse';
	@override String get error => 'Erreur';
	@override String get importFailed => 'Échec de l\'importation';
	@override String get parsingClaude => 'Analyse des données Claude...';
	@override String get parsingChatGPT => 'Analyse des données ChatGPT...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => 'Texte';
	@override String get formatUnknown => 'Inconnu';
}

// Path: webSettings
class _StringsWebSettingsFr extends StringsWebSettingsEn {
	_StringsWebSettingsFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Synchronisation Google Drive';
	@override String loggedInAs({required Object email}) => 'Connecté en tant que ${email}';
	@override String get notConnected => 'Non connecté';
	@override String get checking => 'Vérification...';
	@override String get logout => 'Déconnexion';
	@override String get autoSync => 'Synchronisation automatique';
	@override String get autoSyncDesc => 'Synchroniser automatiquement lors des modifications';
	@override String get syncNow => 'Synchroniser maintenant';
	@override String get manualSync => 'Exécuter la synchronisation manuellement';
	@override String get lastSync => 'Dernière synchronisation';
	@override String lastSyncTime({required Object time}) => 'Dernière synchronisation : ${time}';
	@override String get syncComplete => 'Synchronisation terminée';
	@override String get syncError => 'Erreur de synchronisation';
	@override String get syncing => 'Synchronisation...';
	@override String get justNow => 'À l\'instant';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: 'Il y a ${count} minute',
		other: 'Il y a ${count} minutes',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: 'Il y a ${count} heure',
		other: 'Il y a ${count} heures',
	);
	@override String get dataManagement => 'Données';
	@override String get exportData => 'Exporter les données';
	@override String get exportDataDesc => 'Exporter tous les mémos au format JSON';
	@override String get deleteAllData => 'Supprimer toutes les données';
	@override String get deleteAllDataTitle => 'Supprimer toutes les données';
	@override String get deleteAllDataDesc => 'Cette action est irréversible';
	@override String get deleteAllDataConfirm => 'Cette action est irréversible. Êtes-vous sûr de vouloir supprimer toutes les données ?';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} mémo exporté',
		other: '${count} mémos exportés',
	);
	@override String exportFailed({required Object error}) => 'Échec de l\'exportation : ${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} mémo supprimé',
		other: '${count} mémos supprimés',
	);
	@override String deleteFailed({required Object error}) => 'Échec de la suppression : ${error}';
	@override String get appInfo => 'À propos';
	@override String get version => 'Version';
	@override String get privacyPolicy => 'Politique de confidentialité';
	@override String get privacyPolicyDesc => 'À propos du traitement des données personnelles';
	@override String get termsOfService => 'Conditions d\'utilisation';
	@override String get openSourceLicenses => 'Licences open source';
	@override String get viewLogs => 'Voir les journaux';
	@override String get viewLogsDesc => 'Vérifier les journaux de fonctionnement de l\'app';
	@override String get github => 'GitHub';
	@override String get logViewer => 'Visionneuse de journaux';
	@override String get refresh => 'Actualiser';
	@override String get clearLogs => 'Effacer les journaux';
	@override String get logsCleared => 'Journaux effacés';
	@override String get level => 'Niveau';
	@override String get levelAll => 'Tout';
	@override String get category => 'Catégorie';
	@override String get categoryAll => 'Tout';
	@override String get searchPlaceholder => 'Rechercher...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} entrée',
		other: '${count} entrées',
	);
	@override String get noLogs => 'Aucun journal';
	@override String get message => 'Message';
	@override String get data => 'Données';
	@override String get errorLabel => 'Erreur';
	@override String get systemMode => 'Suit les paramètres système';
	@override String get lightMode => 'Mode clair';
	@override String get darkMode => 'Mode sombre';
	@override String dateFormat({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportFr extends StringsSettingsImportEn {
	_StringsSettingsImportFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importer';
	@override String get claudeImport => 'Import Claude';
	@override String get chatgptImport => 'Import ChatGPT';
	@override String get importedMemos => 'Mémos importés';
	@override String get selectFileToImport => 'Sélectionner un fichier à importer';
	@override String get importing => 'Importation...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count,
		one: '${count} mémo importé',
		other: '${count} mémos importés',
	);
	@override String get noChanges => 'Aucun changement';
	@override String get importFailed => 'Échec de l\'importation';
	@override String get importFromClaude => 'Importer l\'historique de chat de Claude';
	@override String get claudeInstructions => '[Navigateur] claude.ai → Paramètres → Confidentialité → Exporter les données\n[Bureau] En haut à gauche ☰ → Fichier → Paramètres, ou en bas à gauche compte → Paramètres';
	@override String get openSettingsInBrowser => 'Ouvrir les paramètres dans le navigateur';
	@override String get selectClaudeExportFile => 'Sélectionner le fichier d\'export Claude';
}

// Path: settings.sync
class _StringsSettingsSyncFr extends StringsSettingsSyncEn {
	_StringsSettingsSyncFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Synchronisation';
	@override String get googleDriveSync => 'Synchronisation Google Drive';
	@override String get autoSync => 'Synchronisation automatique';
	@override String get lastSync => 'Dernière synchronisation';
	@override String get syncNow => 'Synchroniser maintenant';
}

// Path: settings.advanced
class _StringsSettingsAdvancedFr extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Avancé';
	@override String get autoStart => 'Démarrer à la connexion';
	@override String get minimizeToTray => 'Réduire dans la barre';
	@override String get notifications => 'Notifications';
}

// Path: settings.about
class _StringsSettingsAboutFr extends StringsSettingsAboutEn {
	_StringsSettingsAboutFr._(StringsFr root) : this._root = root, super.internal(root);

	final StringsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'À propos';
	@override String get version => 'Version';
	@override String get privacy => 'Politique de confidentialité';
	@override String get terms => 'Conditions d\'utilisation';
	@override String get licenses => 'Licences open source';
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsFr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'Conversations IA, organisées',
			'app.description' => 'Gérez intelligemment vos conversations IA avec des fonctionnalités de collecte, d\'organisation et de révision automatiques.',
			'common.ok' => 'OK',
			'common.cancel' => 'Annuler',
			'common.save' => 'Enregistrer',
			'common.delete' => 'Supprimer',
			'common.edit' => 'Modifier',
			'common.close' => 'Fermer',
			'common.copy' => 'Copier',
			'common.share' => 'Partager',
			'common.search' => 'Rechercher',
			'common.settings' => 'Paramètres',
			'common.loading' => 'Chargement...',
			'common.error' => 'Erreur',
			'common.retry' => 'Réessayer',
			'common.today' => 'Aujourd\'hui',
			'common.yesterday' => 'Hier',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} message', other: '${count} messages', ), 
			'emptyState.noResults' => 'Aucun résultat trouvé',
			'emptyState.error' => 'Une erreur s\'est produite',
			'emptyState.noMemos' => 'Pas encore de mémos',
			'emptyState.noMemosDescription' => 'Démarrez une conversation avec l\'IA et vos mémos apparaîtront ici.',
			'emptyState.startConversation' => 'Démarrer une conversation',
			'memoCard.pinned' => 'Épinglé',
			'memoCard.aiSummary' => 'Résumé IA',
			'memoCard.summarized' => 'Résumé par IA',
			'memoCard.doubleTapHint' => 'Appuyez deux fois pour ouvrir',
			'flashback.forgot' => 'Oublié',
			'flashback.hard' => 'Difficile',
			'flashback.remember' => 'Je me souviens',
			'flashback.easy' => 'Facile',
			'flashback.skip' => 'Passer',
			'flashback.seen' => 'Vu',
			'flashback.completed' => '🎉 Révision du jour terminée !',
			'flashback.seeYouTomorrow' => 'À demain',
			'flashback.review' => 'Réviser',
			'flashback.rediscovery' => 'Redécouverte',
			'flashback.timeCapsule' => 'Capsule temporelle',
			'flashback.related' => 'Associé',
			'settings.title' => 'Paramètres',
			'settings.appearance' => 'Apparence',
			'settings.theme' => 'Thème',
			'settings.themeSystem' => 'Système',
			'settings.themeLight' => 'Clair',
			'settings.themeDark' => 'Sombre',
			'settings.language' => 'Langue',
			'settings.languageSystem' => 'Système',
			'settings.import.title' => 'Importer',
			'settings.import.claudeImport' => 'Import Claude',
			'settings.import.chatgptImport' => 'Import ChatGPT',
			'settings.import.importedMemos' => 'Mémos importés',
			'settings.import.selectFileToImport' => 'Sélectionner un fichier à importer',
			'settings.import.importing' => 'Importation...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} mémo importé', other: '${count} mémos importés', ), 
			'settings.import.noChanges' => 'Aucun changement',
			'settings.import.importFailed' => 'Échec de l\'importation',
			'settings.import.importFromClaude' => 'Importer l\'historique de chat de Claude',
			'settings.import.claudeInstructions' => '[Navigateur] claude.ai → Paramètres → Confidentialité → Exporter les données\n[Bureau] En haut à gauche ☰ → Fichier → Paramètres, ou en bas à gauche compte → Paramètres',
			'settings.import.openSettingsInBrowser' => 'Ouvrir les paramètres dans le navigateur',
			'settings.import.selectClaudeExportFile' => 'Sélectionner le fichier d\'export Claude',
			'settings.sync.title' => 'Synchronisation',
			'settings.sync.googleDriveSync' => 'Synchronisation Google Drive',
			'settings.sync.autoSync' => 'Synchronisation automatique',
			'settings.sync.lastSync' => 'Dernière synchronisation',
			'settings.sync.syncNow' => 'Synchroniser maintenant',
			'settings.advanced.title' => 'Avancé',
			'settings.advanced.autoStart' => 'Démarrer à la connexion',
			'settings.advanced.minimizeToTray' => 'Réduire dans la barre',
			'settings.advanced.notifications' => 'Notifications',
			'settings.about.title' => 'À propos',
			'settings.about.version' => 'Version',
			'settings.about.privacy' => 'Politique de confidentialité',
			'settings.about.terms' => 'Conditions d\'utilisation',
			'settings.about.licenses' => 'Licences open source',
			'memoDetail.copiedToClipboard' => 'Conversation copiée dans le presse-papiers',
			'memoDetail.copyConversation' => 'Copier la conversation',
			'memoDetail.originalContent' => 'Contenu original',
			'memoDetail.preview' => 'Aperçu',
			'memoDetail.characters' => ({required Object count}) => '${count} caractères',
			'notifications.newMemoAdded' => 'Nouveau mémo ajouté',
			'notifications.syncComplete' => 'Synchronisation terminée',
			'notifications.syncFailed' => 'Échec de la synchronisation',
			'a11y.pinButton' => 'Épingler',
			'a11y.unpinButton' => 'Désépingler',
			'a11y.moreOptions' => 'Plus d\'options',
			'a11y.closeDialog' => 'Fermer la boîte de dialogue',
			'a11y.searchMemos' => 'Rechercher des mémos',
			'a11y.searchHint' => 'Entrez des mots-clés pour rechercher des mémos',
			'a11y.clearSearch' => 'Effacer la recherche',
			'navigation.today' => 'Aujourd\'hui',
			'navigation.all' => 'Tout',
			'navigation.flashback' => 'Révision',
			'navigation.discover' => 'Découvrir',
			'navigation.settings' => 'Paramètres',
			'actions.import' => 'Importer',
			'actions.close' => 'Fermer',
			'actions.copyToClipboard' => 'Copier dans le presse-papiers',
			'actions.copied' => 'Copié !',
			'compression.dialogTitle' => 'Générer un prompt compressé',
			'compression.dialogDescription' => 'Générez un prompt compressé pour transmettre le contexte de la conversation à une autre IA',
			'compression.level' => 'Niveau de compression',
			'compression.levelMinimal' => 'Minimal',
			'compression.levelBalanced' => 'Équilibré',
			'compression.levelAggressive' => 'Agressif',
			'compression.format' => 'Format',
			'compression.preview' => 'Aperçu',
			'compression.originalTokens' => 'Tokens originaux',
			'compression.compressedTokens' => 'Compressé',
			'compression.compressionRatio' => 'Taux de compression',
			'compression.reductionRate' => 'Réduction',
			'compression.characterCount' => ({required Object count}) => '${count} caractères',
			'today.greetingMorning' => 'Bonjour',
			'today.greetingAfternoon' => 'Bon après-midi',
			'today.greetingEvening' => 'Bonsoir',
			'today.totalMemos' => 'Total des mémos',
			'today.todaysMemos' => 'Mémos d\'aujourd\'hui',
			'today.pinned' => 'Épinglé',
			'today.flashbackTitle' => 'Révision du jour',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} carte de révision en attente', other: '${count} cartes de révision en attente', ), 
			'today.recentActivity' => 'Activité récente',
			'time.justNow' => 'À l\'instant',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: 'Il y a ${count} minute', other: 'Il y a ${count} minutes', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: 'Il y a ${count} heure', other: 'Il y a ${count} heures', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: 'Il y a ${count} jour', other: 'Il y a ${count} jours', ), 
			'sort.updatedDesc' => 'Mis à jour (Plus récent)',
			'sort.updatedAsc' => 'Mis à jour (Plus ancien)',
			'sort.createdDesc' => 'Créé (Plus récent)',
			'sort.createdAsc' => 'Créé (Plus ancien)',
			'sort.messageCountDesc' => 'Messages (Plus)',
			'sort.messageCountAsc' => 'Messages (Moins)',
			'sort.titleAsc' => 'Titre (A-Z)',
			'sort.titleDesc' => 'Titre (Z-A)',
			'filter.active' => 'Actif',
			'filter.archived' => 'Archivé',
			'filter.all' => 'Tout',
			'filter.allSources' => 'Toutes les sources',
			'filter.allTime' => 'Tout le temps',
			'filter.today' => 'Aujourd\'hui',
			'filter.thisWeek' => 'Cette semaine',
			'filter.thisMonth' => 'Ce mois-ci',
			'filter.last3Months' => '3 derniers mois',
			'banner.todayFlashback' => '🎯 Révision du jour',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} élément', other: '${count} éléments', ), 
			'import.title' => 'Importer des fichiers',
			'import.supportedFormats' => 'Formats pris en charge',
			'import.synapseFormat' => 'Format Synapse',
			'import.synapseFormatDesc' => 'Fichier de sauvegarde exporté depuis Synapse',
			'import.markdownText' => 'Markdown / Texte',
			'import.markdownTextDesc' => 'Fichier Markdown ou texte de style conversation',
			'import.importFromClaude' => 'Importer depuis Claude',
			'import.claudeBrowserInstructions' => '[Navigateur] claude.ai → Paramètres → Confidentialité → Exporter les données',
			'import.claudeDesktopInstructions' => '[Bureau] En haut à gauche ☰ → Fichier → Paramètres → Confidentialité → Exporter les données',
			'import.selectConversationsJson' => 'Sélectionner conversations.json',
			'import.claudeExportFile' => 'Fichier exporté depuis Claude',
			'import.importFromChatGPT' => 'Importer depuis ChatGPT',
			'import.chatgptInstructions1' => '1. chatgpt.com → En haut à gauche votre nom → Paramètres',
			'import.chatgptInstructions2' => '2. Contrôle des données → Exporter les données',
			'import.chatgptInstructions3' => '3. Extraire le ZIP de l\'e-mail et sélectionner conversations.json',
			'import.chatgptExportFile' => 'Fichier exporté depuis ChatGPT',
			'import.otherFiles' => 'Autres fichiers',
			'import.jsonMarkdownText' => 'Fichiers JSON, Markdown, Texte',
			'import.importing' => 'Importation...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: 'Traitement de ${count} fichier...', other: 'Traitement de ${count} fichiers...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: 'Enregistrement de ${count} mémo...', other: 'Enregistrement de ${count} mémos...', ), 
			'import.importResults' => 'Résultats de l\'importation',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} mémo', other: '${count} mémos', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} fichier a eu des erreurs', other: '${count} fichiers ont eu des erreurs', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} mémo importé', other: '${count} mémos importés', ), 
			'import.couldNotReadFile' => 'Impossible de lire le fichier',
			'import.parseFailed' => 'Échec de l\'analyse',
			'import.error' => 'Erreur',
			'import.importFailed' => 'Échec de l\'importation',
			'import.parsingClaude' => 'Analyse des données Claude...',
			'import.parsingChatGPT' => 'Analyse des données ChatGPT...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => 'Texte',
			'import.formatUnknown' => 'Inconnu',
			'webSettings.googleDriveSync' => 'Synchronisation Google Drive',
			'webSettings.loggedInAs' => ({required Object email}) => 'Connecté en tant que ${email}',
			'webSettings.notConnected' => 'Non connecté',
			'webSettings.checking' => 'Vérification...',
			'webSettings.logout' => 'Déconnexion',
			'webSettings.autoSync' => 'Synchronisation automatique',
			'webSettings.autoSyncDesc' => 'Synchroniser automatiquement lors des modifications',
			'webSettings.syncNow' => 'Synchroniser maintenant',
			'webSettings.manualSync' => 'Exécuter la synchronisation manuellement',
			'webSettings.lastSync' => 'Dernière synchronisation',
			'webSettings.lastSyncTime' => ({required Object time}) => 'Dernière synchronisation : ${time}',
			'webSettings.syncComplete' => 'Synchronisation terminée',
			'webSettings.syncError' => 'Erreur de synchronisation',
			'webSettings.syncing' => 'Synchronisation...',
			'webSettings.justNow' => 'À l\'instant',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: 'Il y a ${count} minute', other: 'Il y a ${count} minutes', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: 'Il y a ${count} heure', other: 'Il y a ${count} heures', ), 
			'webSettings.dataManagement' => 'Données',
			'webSettings.exportData' => 'Exporter les données',
			'webSettings.exportDataDesc' => 'Exporter tous les mémos au format JSON',
			'webSettings.deleteAllData' => 'Supprimer toutes les données',
			'webSettings.deleteAllDataTitle' => 'Supprimer toutes les données',
			'webSettings.deleteAllDataDesc' => 'Cette action est irréversible',
			'webSettings.deleteAllDataConfirm' => 'Cette action est irréversible. Êtes-vous sûr de vouloir supprimer toutes les données ?',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} mémo exporté', other: '${count} mémos exportés', ), 
			'webSettings.exportFailed' => ({required Object error}) => 'Échec de l\'exportation : ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} mémo supprimé', other: '${count} mémos supprimés', ), 
			'webSettings.deleteFailed' => ({required Object error}) => 'Échec de la suppression : ${error}',
			'webSettings.appInfo' => 'À propos',
			'webSettings.version' => 'Version',
			'webSettings.privacyPolicy' => 'Politique de confidentialité',
			'webSettings.privacyPolicyDesc' => 'À propos du traitement des données personnelles',
			'webSettings.termsOfService' => 'Conditions d\'utilisation',
			'webSettings.openSourceLicenses' => 'Licences open source',
			'webSettings.viewLogs' => 'Voir les journaux',
			'webSettings.viewLogsDesc' => 'Vérifier les journaux de fonctionnement de l\'app',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => 'Visionneuse de journaux',
			'webSettings.refresh' => 'Actualiser',
			'webSettings.clearLogs' => 'Effacer les journaux',
			'webSettings.logsCleared' => 'Journaux effacés',
			'webSettings.level' => 'Niveau',
			'webSettings.levelAll' => 'Tout',
			'webSettings.category' => 'Catégorie',
			'webSettings.categoryAll' => 'Tout',
			'webSettings.searchPlaceholder' => 'Rechercher...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(count, one: '${count} entrée', other: '${count} entrées', ), 
			'webSettings.noLogs' => 'Aucun journal',
			'webSettings.message' => 'Message',
			'webSettings.data' => 'Données',
			'webSettings.errorLabel' => 'Erreur',
			'webSettings.systemMode' => 'Suit les paramètres système',
			'webSettings.lightMode' => 'Mode clair',
			'webSettings.darkMode' => 'Mode sombre',
			'webSettings.dateFormat' => ({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}',
			_ => null,
		};
	}
}
