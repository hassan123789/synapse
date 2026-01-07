///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef StringsEn = Strings; // ignore: unused_element
class Strings with BaseTranslations<AppLocale, Strings> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Strings.of(context);
	static Strings of(BuildContext context) => InheritedLocaleData.of<AppLocale, Strings>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Strings({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Strings _root = this; // ignore: unused_field

	Strings $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => Strings(meta: meta ?? this.$meta);

	// Translations
	late final StringsAppEn app = StringsAppEn.internal(_root);
	late final StringsCommonEn common = StringsCommonEn.internal(_root);
	late final StringsEmptyStateEn emptyState = StringsEmptyStateEn.internal(_root);
	late final StringsMemoCardEn memoCard = StringsMemoCardEn.internal(_root);
	late final StringsFlashbackEn flashback = StringsFlashbackEn.internal(_root);
	late final StringsSettingsEn settings = StringsSettingsEn.internal(_root);
	late final StringsMemoDetailEn memoDetail = StringsMemoDetailEn.internal(_root);
	late final StringsNotificationsEn notifications = StringsNotificationsEn.internal(_root);
	late final StringsA11yEn a11y = StringsA11yEn.internal(_root);
	late final StringsNavigationEn navigation = StringsNavigationEn.internal(_root);
	late final StringsActionsEn actions = StringsActionsEn.internal(_root);
	late final StringsCompressionEn compression = StringsCompressionEn.internal(_root);
	late final StringsTodayEn today = StringsTodayEn.internal(_root);
	late final StringsTimeEn time = StringsTimeEn.internal(_root);
	late final StringsSortEn sort = StringsSortEn.internal(_root);
	late final StringsFilterEn filter = StringsFilterEn.internal(_root);
	late final StringsBannerEn banner = StringsBannerEn.internal(_root);
	late final StringsImportEn import = StringsImportEn.internal(_root);
	late final StringsWebSettingsEn webSettings = StringsWebSettingsEn.internal(_root);
}

// Path: app
class StringsAppEn {
	StringsAppEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Synapse'
	String get name => 'Synapse';

	/// en: 'AI conversations, organized'
	String get tagline => 'AI conversations, organized';

	/// en: 'Smartly manage your AI conversations with automatic collection, organization, and review features.'
	String get description => 'Smartly manage your AI conversations with automatic collection, organization, and review features.';
}

// Path: common
class StringsCommonEn {
	StringsCommonEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'OK'
	String get ok => 'OK';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Edit'
	String get edit => 'Edit';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Copy'
	String get copy => 'Copy';

	/// en: 'Share'
	String get share => 'Share';

	/// en: 'Search'
	String get search => 'Search';

	/// en: 'Settings'
	String get settings => 'Settings';

	/// en: 'Loading...'
	String get loading => 'Loading...';

	/// en: 'Error'
	String get error => 'Error';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Today'
	String get today => 'Today';

	/// en: 'Yesterday'
	String get yesterday => 'Yesterday';

	/// en: '(one) {$count message} (other) {$count messages}'
	String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} message',
		other: '${count} messages',
	);
}

// Path: emptyState
class StringsEmptyStateEn {
	StringsEmptyStateEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'No results found'
	String get noResults => 'No results found';

	/// en: 'An error occurred'
	String get error => 'An error occurred';

	/// en: 'No memos yet'
	String get noMemos => 'No memos yet';

	/// en: 'Start a conversation with AI, and your memos will appear here.'
	String get noMemosDescription => 'Start a conversation with AI, and your memos will appear here.';

	/// en: 'Start a conversation'
	String get startConversation => 'Start a conversation';
}

// Path: memoCard
class StringsMemoCardEn {
	StringsMemoCardEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Pinned'
	String get pinned => 'Pinned';

	/// en: 'AI Summary'
	String get aiSummary => 'AI Summary';

	/// en: 'AI summarized'
	String get summarized => 'AI summarized';

	/// en: 'Double-tap to open'
	String get doubleTapHint => 'Double-tap to open';
}

// Path: flashback
class StringsFlashbackEn {
	StringsFlashbackEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Forgot'
	String get forgot => 'Forgot';

	/// en: 'Hard'
	String get hard => 'Hard';

	/// en: 'Remember'
	String get remember => 'Remember';

	/// en: 'Easy'
	String get easy => 'Easy';

	/// en: 'Skip'
	String get skip => 'Skip';

	/// en: 'Seen'
	String get seen => 'Seen';

	/// en: '🎉 Today's flashback is complete!'
	String get completed => '🎉 Today\'s flashback is complete!';

	/// en: 'See you again tomorrow'
	String get seeYouTomorrow => 'See you again tomorrow';

	/// en: 'Review'
	String get review => 'Review';

	/// en: 'Rediscovery'
	String get rediscovery => 'Rediscovery';

	/// en: 'Time Capsule'
	String get timeCapsule => 'Time Capsule';

	/// en: 'Related'
	String get related => 'Related';
}

// Path: settings
class StringsSettingsEn {
	StringsSettingsEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Settings'
	String get title => 'Settings';

	/// en: 'Appearance'
	String get appearance => 'Appearance';

	/// en: 'Theme'
	String get theme => 'Theme';

	/// en: 'System'
	String get themeSystem => 'System';

	/// en: 'Light'
	String get themeLight => 'Light';

	/// en: 'Dark'
	String get themeDark => 'Dark';

	/// en: 'Language'
	String get language => 'Language';

	/// en: 'System'
	String get languageSystem => 'System';

	late final StringsSettingsImportEn import = StringsSettingsImportEn.internal(_root);
	late final StringsSettingsSyncEn sync = StringsSettingsSyncEn.internal(_root);
	late final StringsSettingsAdvancedEn advanced = StringsSettingsAdvancedEn.internal(_root);
	late final StringsSettingsAboutEn about = StringsSettingsAboutEn.internal(_root);
}

// Path: memoDetail
class StringsMemoDetailEn {
	StringsMemoDetailEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Conversation copied to clipboard'
	String get copiedToClipboard => 'Conversation copied to clipboard';

	/// en: 'Copy conversation'
	String get copyConversation => 'Copy conversation';

	/// en: 'Original Content'
	String get originalContent => 'Original Content';

	/// en: 'Preview'
	String get preview => 'Preview';

	/// en: '$count characters'
	String characters({required Object count}) => '${count} characters';
}

// Path: notifications
class StringsNotificationsEn {
	StringsNotificationsEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'New memo added'
	String get newMemoAdded => 'New memo added';

	/// en: 'Sync complete'
	String get syncComplete => 'Sync complete';

	/// en: 'Sync failed'
	String get syncFailed => 'Sync failed';
}

// Path: a11y
class StringsA11yEn {
	StringsA11yEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Pin'
	String get pinButton => 'Pin';

	/// en: 'Unpin'
	String get unpinButton => 'Unpin';

	/// en: 'More options'
	String get moreOptions => 'More options';

	/// en: 'Close dialog'
	String get closeDialog => 'Close dialog';

	/// en: 'Search memos'
	String get searchMemos => 'Search memos';

	/// en: 'Enter keywords to search memos'
	String get searchHint => 'Enter keywords to search memos';

	/// en: 'Clear search'
	String get clearSearch => 'Clear search';
}

// Path: navigation
class StringsNavigationEn {
	StringsNavigationEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Today'
	String get today => 'Today';

	/// en: 'All'
	String get all => 'All';

	/// en: 'Flashback'
	String get flashback => 'Flashback';

	/// en: 'Discover'
	String get discover => 'Discover';

	/// en: 'Settings'
	String get settings => 'Settings';
}

// Path: actions
class StringsActionsEn {
	StringsActionsEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Import'
	String get import => 'Import';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Copy to Clipboard'
	String get copyToClipboard => 'Copy to Clipboard';

	/// en: 'Copied!'
	String get copied => 'Copied!';
}

// Path: compression
class StringsCompressionEn {
	StringsCompressionEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Generate Compressed Prompt'
	String get dialogTitle => 'Generate Compressed Prompt';

	/// en: 'Generate a compressed prompt to hand off conversation context to another AI'
	String get dialogDescription => 'Generate a compressed prompt to hand off conversation context to another AI';

	/// en: 'Compression Level'
	String get level => 'Compression Level';

	/// en: 'Minimal'
	String get levelMinimal => 'Minimal';

	/// en: 'Balanced'
	String get levelBalanced => 'Balanced';

	/// en: 'Aggressive'
	String get levelAggressive => 'Aggressive';

	/// en: 'Format'
	String get format => 'Format';

	/// en: 'Preview'
	String get preview => 'Preview';

	/// en: 'Original Tokens'
	String get originalTokens => 'Original Tokens';

	/// en: 'Compressed'
	String get compressedTokens => 'Compressed';

	/// en: 'Compression Ratio'
	String get compressionRatio => 'Compression Ratio';

	/// en: 'Reduction'
	String get reductionRate => 'Reduction';

	/// en: '$count characters'
	String characterCount({required Object count}) => '${count} characters';
}

// Path: today
class StringsTodayEn {
	StringsTodayEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Good morning'
	String get greetingMorning => 'Good morning';

	/// en: 'Good afternoon'
	String get greetingAfternoon => 'Good afternoon';

	/// en: 'Good evening'
	String get greetingEvening => 'Good evening';

	/// en: 'Total Memos'
	String get totalMemos => 'Total Memos';

	/// en: 'Today's Memos'
	String get todaysMemos => 'Today\'s Memos';

	/// en: 'Pinned'
	String get pinned => 'Pinned';

	/// en: 'Today's Flashback'
	String get flashbackTitle => 'Today\'s Flashback';

	/// en: '(one) {$count review card waiting} (other) {$count review cards waiting}'
	String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} review card waiting',
		other: '${count} review cards waiting',
	);

	/// en: 'Recent Activity'
	String get recentActivity => 'Recent Activity';
}

// Path: time
class StringsTimeEn {
	StringsTimeEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Just now'
	String get justNow => 'Just now';

	/// en: '(one) {$count minute ago} (other) {$count minutes ago}'
	String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} minute ago',
		other: '${count} minutes ago',
	);

	/// en: '(one) {$count hour ago} (other) {$count hours ago}'
	String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} hour ago',
		other: '${count} hours ago',
	);

	/// en: '(one) {$count day ago} (other) {$count days ago}'
	String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} day ago',
		other: '${count} days ago',
	);
}

// Path: sort
class StringsSortEn {
	StringsSortEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Updated (Newest)'
	String get updatedDesc => 'Updated (Newest)';

	/// en: 'Updated (Oldest)'
	String get updatedAsc => 'Updated (Oldest)';

	/// en: 'Created (Newest)'
	String get createdDesc => 'Created (Newest)';

	/// en: 'Created (Oldest)'
	String get createdAsc => 'Created (Oldest)';

	/// en: 'Messages (Most)'
	String get messageCountDesc => 'Messages (Most)';

	/// en: 'Messages (Least)'
	String get messageCountAsc => 'Messages (Least)';

	/// en: 'Title (A-Z)'
	String get titleAsc => 'Title (A-Z)';

	/// en: 'Title (Z-A)'
	String get titleDesc => 'Title (Z-A)';
}

// Path: filter
class StringsFilterEn {
	StringsFilterEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'Archived'
	String get archived => 'Archived';

	/// en: 'All'
	String get all => 'All';

	/// en: 'All Sources'
	String get allSources => 'All Sources';

	/// en: 'All Time'
	String get allTime => 'All Time';

	/// en: 'Today'
	String get today => 'Today';

	/// en: 'This Week'
	String get thisWeek => 'This Week';

	/// en: 'This Month'
	String get thisMonth => 'This Month';

	/// en: 'Last 3 Months'
	String get last3Months => 'Last 3 Months';
}

// Path: banner
class StringsBannerEn {
	StringsBannerEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: '🎯 Today's Flashback'
	String get todayFlashback => '🎯 Today\'s Flashback';

	/// en: '(one) {$count item} (other) {$count items}'
	String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} item',
		other: '${count} items',
	);
}

// Path: import
class StringsImportEn {
	StringsImportEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Import Files'
	String get title => 'Import Files';

	/// en: 'Supported Formats'
	String get supportedFormats => 'Supported Formats';

	/// en: 'Synapse Format'
	String get synapseFormat => 'Synapse Format';

	/// en: 'Backup file exported from Synapse'
	String get synapseFormatDesc => 'Backup file exported from Synapse';

	/// en: 'Markdown / Text'
	String get markdownText => 'Markdown / Text';

	/// en: 'Conversation-style Markdown or text file'
	String get markdownTextDesc => 'Conversation-style Markdown or text file';

	/// en: 'Import from Claude'
	String get importFromClaude => 'Import from Claude';

	/// en: '[Browser] claude.ai → Settings → Privacy → Export data'
	String get claudeBrowserInstructions => '[Browser] claude.ai → Settings → Privacy → Export data';

	/// en: '[Desktop] Top-left ☰ → File → Settings → Privacy → Export data'
	String get claudeDesktopInstructions => '[Desktop] Top-left ☰ → File → Settings → Privacy → Export data';

	/// en: 'Select conversations.json'
	String get selectConversationsJson => 'Select conversations.json';

	/// en: 'File exported from Claude'
	String get claudeExportFile => 'File exported from Claude';

	/// en: 'Import from ChatGPT'
	String get importFromChatGPT => 'Import from ChatGPT';

	/// en: '1. chatgpt.com → Top-left your name → Settings'
	String get chatgptInstructions1 => '1. chatgpt.com → Top-left your name → Settings';

	/// en: '2. Data controls → Export data'
	String get chatgptInstructions2 => '2. Data controls → Export data';

	/// en: '3. Extract the ZIP from email and select conversations.json'
	String get chatgptInstructions3 => '3. Extract the ZIP from email and select conversations.json';

	/// en: 'File exported from ChatGPT'
	String get chatgptExportFile => 'File exported from ChatGPT';

	/// en: 'Other Files'
	String get otherFiles => 'Other Files';

	/// en: 'JSON, Markdown, Text files'
	String get jsonMarkdownText => 'JSON, Markdown, Text files';

	/// en: 'Importing...'
	String get importing => 'Importing...';

	/// en: '(one) {Processing $count file...} (other) {Processing $count files...}'
	String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: 'Processing ${count} file...',
		other: 'Processing ${count} files...',
	);

	/// en: '(one) {Saving $count memo...} (other) {Saving $count memos...}'
	String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: 'Saving ${count} memo...',
		other: 'Saving ${count} memos...',
	);

	/// en: 'Import Results'
	String get importResults => 'Import Results';

	/// en: '(one) {$count memo} (other) {$count memos}'
	String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} memo',
		other: '${count} memos',
	);

	/// en: '(one) {$count file had errors} (other) {$count files had errors}'
	String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} file had errors',
		other: '${count} files had errors',
	);

	/// en: '(one) {$count memo imported} (other) {$count memos imported}'
	String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} memo imported',
		other: '${count} memos imported',
	);

	/// en: 'Could not read file'
	String get couldNotReadFile => 'Could not read file';

	/// en: 'Parse failed'
	String get parseFailed => 'Parse failed';

	/// en: 'Error'
	String get error => 'Error';

	/// en: 'Import failed'
	String get importFailed => 'Import failed';

	/// en: 'Parsing Claude data...'
	String get parsingClaude => 'Parsing Claude data...';

	/// en: 'Parsing ChatGPT data...'
	String get parsingChatGPT => 'Parsing ChatGPT data...';

	/// en: 'Synapse'
	String get formatSynapse => 'Synapse';

	/// en: 'Claude'
	String get formatClaude => 'Claude';

	/// en: 'ChatGPT'
	String get formatChatGPT => 'ChatGPT';

	/// en: 'Markdown'
	String get formatMarkdown => 'Markdown';

	/// en: 'Text'
	String get formatText => 'Text';

	/// en: 'Unknown'
	String get formatUnknown => 'Unknown';
}

// Path: webSettings
class StringsWebSettingsEn {
	StringsWebSettingsEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Google Drive Sync'
	String get googleDriveSync => 'Google Drive Sync';

	/// en: 'Logged in as $email'
	String loggedInAs({required Object email}) => 'Logged in as ${email}';

	/// en: 'Not connected'
	String get notConnected => 'Not connected';

	/// en: 'Checking...'
	String get checking => 'Checking...';

	/// en: 'Logout'
	String get logout => 'Logout';

	/// en: 'Auto sync'
	String get autoSync => 'Auto sync';

	/// en: 'Sync automatically when changes occur'
	String get autoSyncDesc => 'Sync automatically when changes occur';

	/// en: 'Sync now'
	String get syncNow => 'Sync now';

	/// en: 'Run sync manually'
	String get manualSync => 'Run sync manually';

	/// en: 'Last synced'
	String get lastSync => 'Last synced';

	/// en: 'Last synced: $time'
	String lastSyncTime({required Object time}) => 'Last synced: ${time}';

	/// en: 'Sync complete'
	String get syncComplete => 'Sync complete';

	/// en: 'Sync error'
	String get syncError => 'Sync error';

	/// en: 'Syncing...'
	String get syncing => 'Syncing...';

	/// en: 'Just now'
	String get justNow => 'Just now';

	/// en: '(one) {$count minute ago} (other) {$count minutes ago}'
	String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} minute ago',
		other: '${count} minutes ago',
	);

	/// en: '(one) {$count hour ago} (other) {$count hours ago}'
	String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} hour ago',
		other: '${count} hours ago',
	);

	/// en: 'Data'
	String get dataManagement => 'Data';

	/// en: 'Export Data'
	String get exportData => 'Export Data';

	/// en: 'Export all memos as JSON'
	String get exportDataDesc => 'Export all memos as JSON';

	/// en: 'Delete All Data'
	String get deleteAllData => 'Delete All Data';

	/// en: 'Delete All Data'
	String get deleteAllDataTitle => 'Delete All Data';

	/// en: 'This action cannot be undone'
	String get deleteAllDataDesc => 'This action cannot be undone';

	/// en: 'This action cannot be undone. Are you sure you want to delete all data?'
	String get deleteAllDataConfirm => 'This action cannot be undone. Are you sure you want to delete all data?';

	/// en: '(one) {$count memo exported} (other) {$count memos exported}'
	String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} memo exported',
		other: '${count} memos exported',
	);

	/// en: 'Export failed: $error'
	String exportFailed({required Object error}) => 'Export failed: ${error}';

	/// en: '(one) {$count memo deleted} (other) {$count memos deleted}'
	String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} memo deleted',
		other: '${count} memos deleted',
	);

	/// en: 'Delete failed: $error'
	String deleteFailed({required Object error}) => 'Delete failed: ${error}';

	/// en: 'About'
	String get appInfo => 'About';

	/// en: 'Version'
	String get version => 'Version';

	/// en: 'Privacy Policy'
	String get privacyPolicy => 'Privacy Policy';

	/// en: 'About personal data handling'
	String get privacyPolicyDesc => 'About personal data handling';

	/// en: 'Terms of Service'
	String get termsOfService => 'Terms of Service';

	/// en: 'Open Source Licenses'
	String get openSourceLicenses => 'Open Source Licenses';

	/// en: 'View Logs'
	String get viewLogs => 'View Logs';

	/// en: 'Check app operation logs'
	String get viewLogsDesc => 'Check app operation logs';

	/// en: 'GitHub'
	String get github => 'GitHub';

	/// en: 'Log Viewer'
	String get logViewer => 'Log Viewer';

	/// en: 'Refresh'
	String get refresh => 'Refresh';

	/// en: 'Clear logs'
	String get clearLogs => 'Clear logs';

	/// en: 'Logs cleared'
	String get logsCleared => 'Logs cleared';

	/// en: 'Level'
	String get level => 'Level';

	/// en: 'All'
	String get levelAll => 'All';

	/// en: 'Category'
	String get category => 'Category';

	/// en: 'All'
	String get categoryAll => 'All';

	/// en: 'Search...'
	String get searchPlaceholder => 'Search...';

	/// en: '(one) {$count entry} (other) {$count entries}'
	String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} entry',
		other: '${count} entries',
	);

	/// en: 'No logs'
	String get noLogs => 'No logs';

	/// en: 'Message'
	String get message => 'Message';

	/// en: 'Data'
	String get data => 'Data';

	/// en: 'Error'
	String get errorLabel => 'Error';

	/// en: 'Follows system settings'
	String get systemMode => 'Follows system settings';

	/// en: 'Light mode'
	String get lightMode => 'Light mode';

	/// en: 'Dark mode'
	String get darkMode => 'Dark mode';

	/// en: '$month/$day $hour:$minute'
	String dateFormat({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}';
}

// Path: settings.import
class StringsSettingsImportEn {
	StringsSettingsImportEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Import'
	String get title => 'Import';

	/// en: 'Claude Import'
	String get claudeImport => 'Claude Import';

	/// en: 'ChatGPT Import'
	String get chatgptImport => 'ChatGPT Import';

	/// en: 'Imported memos'
	String get importedMemos => 'Imported memos';

	/// en: 'Select file to import'
	String get selectFileToImport => 'Select file to import';

	/// en: 'Importing...'
	String get importing => 'Importing...';

	/// en: '(one) {$count memo imported} (other) {$count memos imported}'
	String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} memo imported',
		other: '${count} memos imported',
	);

	/// en: 'No changes'
	String get noChanges => 'No changes';

	/// en: 'Import failed'
	String get importFailed => 'Import failed';

	/// en: 'Import chat history from Claude'
	String get importFromClaude => 'Import chat history from Claude';

	/// en: '[Browser] claude.ai → Settings → Privacy → Export data [Desktop] Top-left ☰ → File → Settings, or bottom-left account → Settings'
	String get claudeInstructions => '[Browser] claude.ai → Settings → Privacy → Export data\n[Desktop] Top-left ☰ → File → Settings, or bottom-left account → Settings';

	/// en: 'Open settings in browser'
	String get openSettingsInBrowser => 'Open settings in browser';

	/// en: 'Select Claude export file'
	String get selectClaudeExportFile => 'Select Claude export file';
}

// Path: settings.sync
class StringsSettingsSyncEn {
	StringsSettingsSyncEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Sync'
	String get title => 'Sync';

	/// en: 'Google Drive Sync'
	String get googleDriveSync => 'Google Drive Sync';

	/// en: 'Auto sync'
	String get autoSync => 'Auto sync';

	/// en: 'Last synced'
	String get lastSync => 'Last synced';

	/// en: 'Sync now'
	String get syncNow => 'Sync now';
}

// Path: settings.advanced
class StringsSettingsAdvancedEn {
	StringsSettingsAdvancedEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'Advanced'
	String get title => 'Advanced';

	/// en: 'Start at login'
	String get autoStart => 'Start at login';

	/// en: 'Minimize to tray'
	String get minimizeToTray => 'Minimize to tray';

	/// en: 'Notifications'
	String get notifications => 'Notifications';
}

// Path: settings.about
class StringsSettingsAboutEn {
	StringsSettingsAboutEn.internal(this._root);

	final Strings _root; // ignore: unused_field

	// Translations

	/// en: 'About'
	String get title => 'About';

	/// en: 'Version'
	String get version => 'Version';

	/// en: 'Privacy Policy'
	String get privacy => 'Privacy Policy';

	/// en: 'Terms of Service'
	String get terms => 'Terms of Service';

	/// en: 'Open Source Licenses'
	String get licenses => 'Open Source Licenses';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Strings {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'AI conversations, organized',
			'app.description' => 'Smartly manage your AI conversations with automatic collection, organization, and review features.',
			'common.ok' => 'OK',
			'common.cancel' => 'Cancel',
			'common.save' => 'Save',
			'common.delete' => 'Delete',
			'common.edit' => 'Edit',
			'common.close' => 'Close',
			'common.copy' => 'Copy',
			'common.share' => 'Share',
			'common.search' => 'Search',
			'common.settings' => 'Settings',
			'common.loading' => 'Loading...',
			'common.error' => 'Error',
			'common.retry' => 'Retry',
			'common.today' => 'Today',
			'common.yesterday' => 'Yesterday',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} message', other: '${count} messages', ), 
			'emptyState.noResults' => 'No results found',
			'emptyState.error' => 'An error occurred',
			'emptyState.noMemos' => 'No memos yet',
			'emptyState.noMemosDescription' => 'Start a conversation with AI, and your memos will appear here.',
			'emptyState.startConversation' => 'Start a conversation',
			'memoCard.pinned' => 'Pinned',
			'memoCard.aiSummary' => 'AI Summary',
			'memoCard.summarized' => 'AI summarized',
			'memoCard.doubleTapHint' => 'Double-tap to open',
			'flashback.forgot' => 'Forgot',
			'flashback.hard' => 'Hard',
			'flashback.remember' => 'Remember',
			'flashback.easy' => 'Easy',
			'flashback.skip' => 'Skip',
			'flashback.seen' => 'Seen',
			'flashback.completed' => '🎉 Today\'s flashback is complete!',
			'flashback.seeYouTomorrow' => 'See you again tomorrow',
			'flashback.review' => 'Review',
			'flashback.rediscovery' => 'Rediscovery',
			'flashback.timeCapsule' => 'Time Capsule',
			'flashback.related' => 'Related',
			'settings.title' => 'Settings',
			'settings.appearance' => 'Appearance',
			'settings.theme' => 'Theme',
			'settings.themeSystem' => 'System',
			'settings.themeLight' => 'Light',
			'settings.themeDark' => 'Dark',
			'settings.language' => 'Language',
			'settings.languageSystem' => 'System',
			'settings.import.title' => 'Import',
			'settings.import.claudeImport' => 'Claude Import',
			'settings.import.chatgptImport' => 'ChatGPT Import',
			'settings.import.importedMemos' => 'Imported memos',
			'settings.import.selectFileToImport' => 'Select file to import',
			'settings.import.importing' => 'Importing...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} memo imported', other: '${count} memos imported', ), 
			'settings.import.noChanges' => 'No changes',
			'settings.import.importFailed' => 'Import failed',
			'settings.import.importFromClaude' => 'Import chat history from Claude',
			'settings.import.claudeInstructions' => '[Browser] claude.ai → Settings → Privacy → Export data\n[Desktop] Top-left ☰ → File → Settings, or bottom-left account → Settings',
			'settings.import.openSettingsInBrowser' => 'Open settings in browser',
			'settings.import.selectClaudeExportFile' => 'Select Claude export file',
			'settings.sync.title' => 'Sync',
			'settings.sync.googleDriveSync' => 'Google Drive Sync',
			'settings.sync.autoSync' => 'Auto sync',
			'settings.sync.lastSync' => 'Last synced',
			'settings.sync.syncNow' => 'Sync now',
			'settings.advanced.title' => 'Advanced',
			'settings.advanced.autoStart' => 'Start at login',
			'settings.advanced.minimizeToTray' => 'Minimize to tray',
			'settings.advanced.notifications' => 'Notifications',
			'settings.about.title' => 'About',
			'settings.about.version' => 'Version',
			'settings.about.privacy' => 'Privacy Policy',
			'settings.about.terms' => 'Terms of Service',
			'settings.about.licenses' => 'Open Source Licenses',
			'memoDetail.copiedToClipboard' => 'Conversation copied to clipboard',
			'memoDetail.copyConversation' => 'Copy conversation',
			'memoDetail.originalContent' => 'Original Content',
			'memoDetail.preview' => 'Preview',
			'memoDetail.characters' => ({required Object count}) => '${count} characters',
			'notifications.newMemoAdded' => 'New memo added',
			'notifications.syncComplete' => 'Sync complete',
			'notifications.syncFailed' => 'Sync failed',
			'a11y.pinButton' => 'Pin',
			'a11y.unpinButton' => 'Unpin',
			'a11y.moreOptions' => 'More options',
			'a11y.closeDialog' => 'Close dialog',
			'a11y.searchMemos' => 'Search memos',
			'a11y.searchHint' => 'Enter keywords to search memos',
			'a11y.clearSearch' => 'Clear search',
			'navigation.today' => 'Today',
			'navigation.all' => 'All',
			'navigation.flashback' => 'Flashback',
			'navigation.discover' => 'Discover',
			'navigation.settings' => 'Settings',
			'actions.import' => 'Import',
			'actions.close' => 'Close',
			'actions.copyToClipboard' => 'Copy to Clipboard',
			'actions.copied' => 'Copied!',
			'compression.dialogTitle' => 'Generate Compressed Prompt',
			'compression.dialogDescription' => 'Generate a compressed prompt to hand off conversation context to another AI',
			'compression.level' => 'Compression Level',
			'compression.levelMinimal' => 'Minimal',
			'compression.levelBalanced' => 'Balanced',
			'compression.levelAggressive' => 'Aggressive',
			'compression.format' => 'Format',
			'compression.preview' => 'Preview',
			'compression.originalTokens' => 'Original Tokens',
			'compression.compressedTokens' => 'Compressed',
			'compression.compressionRatio' => 'Compression Ratio',
			'compression.reductionRate' => 'Reduction',
			'compression.characterCount' => ({required Object count}) => '${count} characters',
			'today.greetingMorning' => 'Good morning',
			'today.greetingAfternoon' => 'Good afternoon',
			'today.greetingEvening' => 'Good evening',
			'today.totalMemos' => 'Total Memos',
			'today.todaysMemos' => 'Today\'s Memos',
			'today.pinned' => 'Pinned',
			'today.flashbackTitle' => 'Today\'s Flashback',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} review card waiting', other: '${count} review cards waiting', ), 
			'today.recentActivity' => 'Recent Activity',
			'time.justNow' => 'Just now',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} minute ago', other: '${count} minutes ago', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} hour ago', other: '${count} hours ago', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} day ago', other: '${count} days ago', ), 
			'sort.updatedDesc' => 'Updated (Newest)',
			'sort.updatedAsc' => 'Updated (Oldest)',
			'sort.createdDesc' => 'Created (Newest)',
			'sort.createdAsc' => 'Created (Oldest)',
			'sort.messageCountDesc' => 'Messages (Most)',
			'sort.messageCountAsc' => 'Messages (Least)',
			'sort.titleAsc' => 'Title (A-Z)',
			'sort.titleDesc' => 'Title (Z-A)',
			'filter.active' => 'Active',
			'filter.archived' => 'Archived',
			'filter.all' => 'All',
			'filter.allSources' => 'All Sources',
			'filter.allTime' => 'All Time',
			'filter.today' => 'Today',
			'filter.thisWeek' => 'This Week',
			'filter.thisMonth' => 'This Month',
			'filter.last3Months' => 'Last 3 Months',
			'banner.todayFlashback' => '🎯 Today\'s Flashback',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} item', other: '${count} items', ), 
			'import.title' => 'Import Files',
			'import.supportedFormats' => 'Supported Formats',
			'import.synapseFormat' => 'Synapse Format',
			'import.synapseFormatDesc' => 'Backup file exported from Synapse',
			'import.markdownText' => 'Markdown / Text',
			'import.markdownTextDesc' => 'Conversation-style Markdown or text file',
			'import.importFromClaude' => 'Import from Claude',
			'import.claudeBrowserInstructions' => '[Browser] claude.ai → Settings → Privacy → Export data',
			'import.claudeDesktopInstructions' => '[Desktop] Top-left ☰ → File → Settings → Privacy → Export data',
			'import.selectConversationsJson' => 'Select conversations.json',
			'import.claudeExportFile' => 'File exported from Claude',
			'import.importFromChatGPT' => 'Import from ChatGPT',
			'import.chatgptInstructions1' => '1. chatgpt.com → Top-left your name → Settings',
			'import.chatgptInstructions2' => '2. Data controls → Export data',
			'import.chatgptInstructions3' => '3. Extract the ZIP from email and select conversations.json',
			'import.chatgptExportFile' => 'File exported from ChatGPT',
			'import.otherFiles' => 'Other Files',
			'import.jsonMarkdownText' => 'JSON, Markdown, Text files',
			'import.importing' => 'Importing...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: 'Processing ${count} file...', other: 'Processing ${count} files...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: 'Saving ${count} memo...', other: 'Saving ${count} memos...', ), 
			'import.importResults' => 'Import Results',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} memo', other: '${count} memos', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} file had errors', other: '${count} files had errors', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} memo imported', other: '${count} memos imported', ), 
			'import.couldNotReadFile' => 'Could not read file',
			'import.parseFailed' => 'Parse failed',
			'import.error' => 'Error',
			'import.importFailed' => 'Import failed',
			'import.parsingClaude' => 'Parsing Claude data...',
			'import.parsingChatGPT' => 'Parsing ChatGPT data...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => 'Text',
			'import.formatUnknown' => 'Unknown',
			'webSettings.googleDriveSync' => 'Google Drive Sync',
			'webSettings.loggedInAs' => ({required Object email}) => 'Logged in as ${email}',
			'webSettings.notConnected' => 'Not connected',
			'webSettings.checking' => 'Checking...',
			'webSettings.logout' => 'Logout',
			'webSettings.autoSync' => 'Auto sync',
			'webSettings.autoSyncDesc' => 'Sync automatically when changes occur',
			'webSettings.syncNow' => 'Sync now',
			'webSettings.manualSync' => 'Run sync manually',
			'webSettings.lastSync' => 'Last synced',
			'webSettings.lastSyncTime' => ({required Object time}) => 'Last synced: ${time}',
			'webSettings.syncComplete' => 'Sync complete',
			'webSettings.syncError' => 'Sync error',
			'webSettings.syncing' => 'Syncing...',
			'webSettings.justNow' => 'Just now',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} minute ago', other: '${count} minutes ago', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} hour ago', other: '${count} hours ago', ), 
			'webSettings.dataManagement' => 'Data',
			'webSettings.exportData' => 'Export Data',
			'webSettings.exportDataDesc' => 'Export all memos as JSON',
			'webSettings.deleteAllData' => 'Delete All Data',
			'webSettings.deleteAllDataTitle' => 'Delete All Data',
			'webSettings.deleteAllDataDesc' => 'This action cannot be undone',
			'webSettings.deleteAllDataConfirm' => 'This action cannot be undone. Are you sure you want to delete all data?',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} memo exported', other: '${count} memos exported', ), 
			'webSettings.exportFailed' => ({required Object error}) => 'Export failed: ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} memo deleted', other: '${count} memos deleted', ), 
			'webSettings.deleteFailed' => ({required Object error}) => 'Delete failed: ${error}',
			'webSettings.appInfo' => 'About',
			'webSettings.version' => 'Version',
			'webSettings.privacyPolicy' => 'Privacy Policy',
			'webSettings.privacyPolicyDesc' => 'About personal data handling',
			'webSettings.termsOfService' => 'Terms of Service',
			'webSettings.openSourceLicenses' => 'Open Source Licenses',
			'webSettings.viewLogs' => 'View Logs',
			'webSettings.viewLogsDesc' => 'Check app operation logs',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => 'Log Viewer',
			'webSettings.refresh' => 'Refresh',
			'webSettings.clearLogs' => 'Clear logs',
			'webSettings.logsCleared' => 'Logs cleared',
			'webSettings.level' => 'Level',
			'webSettings.levelAll' => 'All',
			'webSettings.category' => 'Category',
			'webSettings.categoryAll' => 'All',
			'webSettings.searchPlaceholder' => 'Search...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} entry', other: '${count} entries', ), 
			'webSettings.noLogs' => 'No logs',
			'webSettings.message' => 'Message',
			'webSettings.data' => 'Data',
			'webSettings.errorLabel' => 'Error',
			'webSettings.systemMode' => 'Follows system settings',
			'webSettings.lightMode' => 'Light mode',
			'webSettings.darkMode' => 'Dark mode',
			'webSettings.dateFormat' => ({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}',
			_ => null,
		};
	}
}
