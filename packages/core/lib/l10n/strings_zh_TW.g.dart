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
class StringsZhTw extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsZhTw({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.zhTw,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <zh-TW>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsZhTw _root = this; // ignore: unused_field

	@override 
	StringsZhTw $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsZhTw(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppZhTw app = _StringsAppZhTw._(_root);
	@override late final _StringsCommonZhTw common = _StringsCommonZhTw._(_root);
	@override late final _StringsEmptyStateZhTw emptyState = _StringsEmptyStateZhTw._(_root);
	@override late final _StringsMemoCardZhTw memoCard = _StringsMemoCardZhTw._(_root);
	@override late final _StringsFlashbackZhTw flashback = _StringsFlashbackZhTw._(_root);
	@override late final _StringsSettingsZhTw settings = _StringsSettingsZhTw._(_root);
	@override late final _StringsMemoDetailZhTw memoDetail = _StringsMemoDetailZhTw._(_root);
	@override late final _StringsNotificationsZhTw notifications = _StringsNotificationsZhTw._(_root);
	@override late final _StringsA11yZhTw a11y = _StringsA11yZhTw._(_root);
	@override late final _StringsNavigationZhTw navigation = _StringsNavigationZhTw._(_root);
	@override late final _StringsActionsZhTw actions = _StringsActionsZhTw._(_root);
	@override late final _StringsCompressionZhTw compression = _StringsCompressionZhTw._(_root);
	@override late final _StringsTodayZhTw today = _StringsTodayZhTw._(_root);
	@override late final _StringsTimeZhTw time = _StringsTimeZhTw._(_root);
	@override late final _StringsSortZhTw sort = _StringsSortZhTw._(_root);
	@override late final _StringsFilterZhTw filter = _StringsFilterZhTw._(_root);
	@override late final _StringsBannerZhTw banner = _StringsBannerZhTw._(_root);
	@override late final _StringsImportZhTw import = _StringsImportZhTw._(_root);
	@override late final _StringsWebSettingsZhTw webSettings = _StringsWebSettingsZhTw._(_root);
}

// Path: app
class _StringsAppZhTw extends StringsAppEn {
	_StringsAppZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'AI對話，井然有序';
	@override String get description => '透過自動收集、整理和複習功能，智慧管理您的AI對話。';
}

// Path: common
class _StringsCommonZhTw extends StringsCommonEn {
	_StringsCommonZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get ok => '確定';
	@override String get cancel => '取消';
	@override String get save => '儲存';
	@override String get delete => '刪除';
	@override String get edit => '編輯';
	@override String get close => '關閉';
	@override String get copy => '複製';
	@override String get share => '分享';
	@override String get search => '搜尋';
	@override String get settings => '設定';
	@override String get loading => '載入中...';
	@override String get error => '錯誤';
	@override String get retry => '重試';
	@override String get today => '今天';
	@override String get yesterday => '昨天';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}則訊息',
		other: '${count}則訊息',
	);
}

// Path: emptyState
class _StringsEmptyStateZhTw extends StringsEmptyStateEn {
	_StringsEmptyStateZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get noResults => '找不到結果';
	@override String get error => '發生錯誤';
	@override String get noMemos => '尚無筆記';
	@override String get noMemosDescription => '開始與AI對話，您的筆記將顯示在此處。';
	@override String get startConversation => '開始對話';
}

// Path: memoCard
class _StringsMemoCardZhTw extends StringsMemoCardEn {
	_StringsMemoCardZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get pinned => '已釘選';
	@override String get aiSummary => 'AI摘要';
	@override String get summarized => 'AI已摘要';
	@override String get doubleTapHint => '點兩下開啟';
}

// Path: flashback
class _StringsFlashbackZhTw extends StringsFlashbackEn {
	_StringsFlashbackZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get forgot => '忘記了';
	@override String get hard => '困難';
	@override String get remember => '記得';
	@override String get easy => '簡單';
	@override String get skip => '跳過';
	@override String get seen => '已查看';
	@override String get completed => '🎉 今日複習已完成！';
	@override String get seeYouTomorrow => '明天見';
	@override String get review => '複習';
	@override String get rediscovery => '重新發現';
	@override String get timeCapsule => '時間膠囊';
	@override String get related => '相關';
}

// Path: settings
class _StringsSettingsZhTw extends StringsSettingsEn {
	_StringsSettingsZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get title => '設定';
	@override String get appearance => '外觀';
	@override String get theme => '主題';
	@override String get themeSystem => '系統';
	@override String get themeLight => '淺色';
	@override String get themeDark => '深色';
	@override String get language => '語言';
	@override String get languageSystem => '系統';
	@override late final _StringsSettingsImportZhTw import = _StringsSettingsImportZhTw._(_root);
	@override late final _StringsSettingsSyncZhTw sync = _StringsSettingsSyncZhTw._(_root);
	@override late final _StringsSettingsAdvancedZhTw advanced = _StringsSettingsAdvancedZhTw._(_root);
	@override late final _StringsSettingsAboutZhTw about = _StringsSettingsAboutZhTw._(_root);
}

// Path: memoDetail
class _StringsMemoDetailZhTw extends StringsMemoDetailEn {
	_StringsMemoDetailZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => '對話已複製到剪貼簿';
	@override String get copyConversation => '複製對話';
	@override String get originalContent => '原始內容';
	@override String get preview => '預覽';
	@override String characters({required Object count}) => '${count}個字元';
}

// Path: notifications
class _StringsNotificationsZhTw extends StringsNotificationsEn {
	_StringsNotificationsZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => '已新增筆記';
	@override String get syncComplete => '同步完成';
	@override String get syncFailed => '同步失敗';
}

// Path: a11y
class _StringsA11yZhTw extends StringsA11yEn {
	_StringsA11yZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get pinButton => '釘選';
	@override String get unpinButton => '取消釘選';
	@override String get moreOptions => '更多選項';
	@override String get closeDialog => '關閉對話方塊';
	@override String get searchMemos => '搜尋筆記';
	@override String get searchHint => '輸入關鍵字搜尋筆記';
	@override String get clearSearch => '清除搜尋';
}

// Path: navigation
class _StringsNavigationZhTw extends StringsNavigationEn {
	_StringsNavigationZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get today => '今天';
	@override String get all => '全部';
	@override String get flashback => '複習';
	@override String get discover => '探索';
	@override String get settings => '設定';
}

// Path: actions
class _StringsActionsZhTw extends StringsActionsEn {
	_StringsActionsZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get import => '匯入';
	@override String get close => '關閉';
	@override String get copyToClipboard => '複製到剪貼簿';
	@override String get copied => '已複製！';
}

// Path: compression
class _StringsCompressionZhTw extends StringsCompressionEn {
	_StringsCompressionZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => '產生壓縮提示詞';
	@override String get dialogDescription => '產生壓縮提示詞以將對話上下文傳遞給其他AI';
	@override String get level => '壓縮級別';
	@override String get levelMinimal => '最小';
	@override String get levelBalanced => '平衡';
	@override String get levelAggressive => '積極';
	@override String get format => '格式';
	@override String get preview => '預覽';
	@override String get originalTokens => '原始權杖數';
	@override String get compressedTokens => '壓縮後';
	@override String get compressionRatio => '壓縮率';
	@override String get reductionRate => '減少率';
	@override String characterCount({required Object count}) => '${count}個字元';
}

// Path: today
class _StringsTodayZhTw extends StringsTodayEn {
	_StringsTodayZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => '早安';
	@override String get greetingAfternoon => '午安';
	@override String get greetingEvening => '晚安';
	@override String get totalMemos => '總筆記數';
	@override String get todaysMemos => '今日筆記';
	@override String get pinned => '已釘選';
	@override String get flashbackTitle => '今日複習';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}張複習卡片等待中',
		other: '${count}張複習卡片等待中',
	);
	@override String get recentActivity => '最近活動';
}

// Path: time
class _StringsTimeZhTw extends StringsTimeEn {
	_StringsTimeZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get justNow => '剛剛';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}分鐘前',
		other: '${count}分鐘前',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}小時前',
		other: '${count}小時前',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}天前',
		other: '${count}天前',
	);
}

// Path: sort
class _StringsSortZhTw extends StringsSortEn {
	_StringsSortZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => '更新時間（最新）';
	@override String get updatedAsc => '更新時間（最舊）';
	@override String get createdDesc => '建立時間（最新）';
	@override String get createdAsc => '建立時間（最舊）';
	@override String get messageCountDesc => '訊息數（最多）';
	@override String get messageCountAsc => '訊息數（最少）';
	@override String get titleAsc => '標題（A-Z）';
	@override String get titleDesc => '標題（Z-A）';
}

// Path: filter
class _StringsFilterZhTw extends StringsFilterEn {
	_StringsFilterZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get active => '進行中';
	@override String get archived => '已封存';
	@override String get all => '全部';
	@override String get allSources => '所有來源';
	@override String get allTime => '全部時間';
	@override String get today => '今天';
	@override String get thisWeek => '本週';
	@override String get thisMonth => '本月';
	@override String get last3Months => '近3個月';
}

// Path: banner
class _StringsBannerZhTw extends StringsBannerEn {
	_StringsBannerZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 今日複習';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}項',
		other: '${count}項',
	);
}

// Path: import
class _StringsImportZhTw extends StringsImportEn {
	_StringsImportZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get title => '匯入檔案';
	@override String get supportedFormats => '支援的格式';
	@override String get synapseFormat => 'Synapse格式';
	@override String get synapseFormatDesc => '從Synapse匯出的備份檔案';
	@override String get markdownText => 'Markdown / 文字';
	@override String get markdownTextDesc => '對話式Markdown或文字檔案';
	@override String get importFromClaude => '從Claude匯入';
	@override String get claudeBrowserInstructions => '[瀏覽器] claude.ai → 設定 → 隱私 → 匯出資料';
	@override String get claudeDesktopInstructions => '[桌面版] 左上角 ☰ → 檔案 → 設定 → 隱私 → 匯出資料';
	@override String get selectConversationsJson => '選擇conversations.json';
	@override String get claudeExportFile => '從Claude匯出的檔案';
	@override String get importFromChatGPT => '從ChatGPT匯入';
	@override String get chatgptInstructions1 => '1. chatgpt.com → 左上角您的名字 → 設定';
	@override String get chatgptInstructions2 => '2. 資料控制 → 匯出資料';
	@override String get chatgptInstructions3 => '3. 解壓縮電子郵件中的ZIP並選擇conversations.json';
	@override String get chatgptExportFile => '從ChatGPT匯出的檔案';
	@override String get otherFiles => '其他檔案';
	@override String get jsonMarkdownText => 'JSON、Markdown、文字檔案';
	@override String get importing => '匯入中...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '正在處理${count}個檔案...',
		other: '正在處理${count}個檔案...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '正在儲存${count}則筆記...',
		other: '正在儲存${count}則筆記...',
	);
	@override String get importResults => '匯入結果';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}則筆記',
		other: '${count}則筆記',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}個檔案有錯誤',
		other: '${count}個檔案有錯誤',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '已匯入${count}則筆記',
		other: '已匯入${count}則筆記',
	);
	@override String get couldNotReadFile => '無法讀取檔案';
	@override String get parseFailed => '解析失敗';
	@override String get error => '錯誤';
	@override String get importFailed => '匯入失敗';
	@override String get parsingClaude => '正在解析Claude資料...';
	@override String get parsingChatGPT => '正在解析ChatGPT資料...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => '文字';
	@override String get formatUnknown => '未知';
}

// Path: webSettings
class _StringsWebSettingsZhTw extends StringsWebSettingsEn {
	_StringsWebSettingsZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Google雲端硬碟同步';
	@override String loggedInAs({required Object email}) => '已登入為${email}';
	@override String get notConnected => '未連線';
	@override String get checking => '檢查中...';
	@override String get logout => '登出';
	@override String get autoSync => '自動同步';
	@override String get autoSyncDesc => '有變更時自動同步';
	@override String get syncNow => '立即同步';
	@override String get manualSync => '手動執行同步';
	@override String get lastSync => '上次同步';
	@override String lastSyncTime({required Object time}) => '上次同步：${time}';
	@override String get syncComplete => '同步完成';
	@override String get syncError => '同步錯誤';
	@override String get syncing => '同步中...';
	@override String get justNow => '剛剛';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}分鐘前',
		other: '${count}分鐘前',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}小時前',
		other: '${count}小時前',
	);
	@override String get dataManagement => '資料';
	@override String get exportData => '匯出資料';
	@override String get exportDataDesc => '將所有筆記匯出為JSON';
	@override String get deleteAllData => '刪除所有資料';
	@override String get deleteAllDataTitle => '刪除所有資料';
	@override String get deleteAllDataDesc => '此操作無法復原';
	@override String get deleteAllDataConfirm => '此操作無法復原。確定要刪除所有資料嗎？';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '已匯出${count}則筆記',
		other: '已匯出${count}則筆記',
	);
	@override String exportFailed({required Object error}) => '匯出失敗：${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '已刪除${count}則筆記',
		other: '已刪除${count}則筆記',
	);
	@override String deleteFailed({required Object error}) => '刪除失敗：${error}';
	@override String get appInfo => '關於';
	@override String get version => '版本';
	@override String get privacyPolicy => '隱私權政策';
	@override String get privacyPolicyDesc => '關於個人資料處理';
	@override String get termsOfService => '服務條款';
	@override String get openSourceLicenses => '開放原始碼授權';
	@override String get viewLogs => '檢視紀錄';
	@override String get viewLogsDesc => '檢查應用程式運作紀錄';
	@override String get github => 'GitHub';
	@override String get logViewer => '紀錄檢視器';
	@override String get refresh => '重新整理';
	@override String get clearLogs => '清除紀錄';
	@override String get logsCleared => '紀錄已清除';
	@override String get level => '層級';
	@override String get levelAll => '全部';
	@override String get category => '類別';
	@override String get categoryAll => '全部';
	@override String get searchPlaceholder => '搜尋...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}筆記錄',
		other: '${count}筆記錄',
	);
	@override String get noLogs => '無紀錄';
	@override String get message => '訊息';
	@override String get data => '資料';
	@override String get errorLabel => '錯誤';
	@override String get systemMode => '跟隨系統設定';
	@override String get lightMode => '淺色模式';
	@override String get darkMode => '深色模式';
	@override String dateFormat({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportZhTw extends StringsSettingsImportEn {
	_StringsSettingsImportZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get title => '匯入';
	@override String get claudeImport => '匯入Claude';
	@override String get chatgptImport => '匯入ChatGPT';
	@override String get importedMemos => '已匯入的筆記';
	@override String get selectFileToImport => '選擇要匯入的檔案';
	@override String get importing => '匯入中...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '已匯入${count}則筆記',
		other: '已匯入${count}則筆記',
	);
	@override String get noChanges => '無變更';
	@override String get importFailed => '匯入失敗';
	@override String get importFromClaude => '從Claude匯入聊天記錄';
	@override String get claudeInstructions => '[瀏覽器] claude.ai → 設定 → 隱私 → 匯出資料\n[桌面版] 左上角 ☰ → 檔案 → 設定，或左下角帳戶 → 設定';
	@override String get openSettingsInBrowser => '在瀏覽器中開啟設定';
	@override String get selectClaudeExportFile => '選擇Claude匯出檔案';
}

// Path: settings.sync
class _StringsSettingsSyncZhTw extends StringsSettingsSyncEn {
	_StringsSettingsSyncZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get title => '同步';
	@override String get googleDriveSync => 'Google雲端硬碟同步';
	@override String get autoSync => '自動同步';
	@override String get lastSync => '上次同步';
	@override String get syncNow => '立即同步';
}

// Path: settings.advanced
class _StringsSettingsAdvancedZhTw extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get title => '進階';
	@override String get autoStart => '開機時啟動';
	@override String get minimizeToTray => '最小化至系統匣';
	@override String get notifications => '通知';
}

// Path: settings.about
class _StringsSettingsAboutZhTw extends StringsSettingsAboutEn {
	_StringsSettingsAboutZhTw._(StringsZhTw root) : this._root = root, super.internal(root);

	final StringsZhTw _root; // ignore: unused_field

	// Translations
	@override String get title => '關於';
	@override String get version => '版本';
	@override String get privacy => '隱私權政策';
	@override String get terms => '服務條款';
	@override String get licenses => '開放原始碼授權';
}

/// The flat map containing all translations for locale <zh-TW>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsZhTw {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'AI對話，井然有序',
			'app.description' => '透過自動收集、整理和複習功能，智慧管理您的AI對話。',
			'common.ok' => '確定',
			'common.cancel' => '取消',
			'common.save' => '儲存',
			'common.delete' => '刪除',
			'common.edit' => '編輯',
			'common.close' => '關閉',
			'common.copy' => '複製',
			'common.share' => '分享',
			'common.search' => '搜尋',
			'common.settings' => '設定',
			'common.loading' => '載入中...',
			'common.error' => '錯誤',
			'common.retry' => '重試',
			'common.today' => '今天',
			'common.yesterday' => '昨天',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}則訊息', other: '${count}則訊息', ), 
			'emptyState.noResults' => '找不到結果',
			'emptyState.error' => '發生錯誤',
			'emptyState.noMemos' => '尚無筆記',
			'emptyState.noMemosDescription' => '開始與AI對話，您的筆記將顯示在此處。',
			'emptyState.startConversation' => '開始對話',
			'memoCard.pinned' => '已釘選',
			'memoCard.aiSummary' => 'AI摘要',
			'memoCard.summarized' => 'AI已摘要',
			'memoCard.doubleTapHint' => '點兩下開啟',
			'flashback.forgot' => '忘記了',
			'flashback.hard' => '困難',
			'flashback.remember' => '記得',
			'flashback.easy' => '簡單',
			'flashback.skip' => '跳過',
			'flashback.seen' => '已查看',
			'flashback.completed' => '🎉 今日複習已完成！',
			'flashback.seeYouTomorrow' => '明天見',
			'flashback.review' => '複習',
			'flashback.rediscovery' => '重新發現',
			'flashback.timeCapsule' => '時間膠囊',
			'flashback.related' => '相關',
			'settings.title' => '設定',
			'settings.appearance' => '外觀',
			'settings.theme' => '主題',
			'settings.themeSystem' => '系統',
			'settings.themeLight' => '淺色',
			'settings.themeDark' => '深色',
			'settings.language' => '語言',
			'settings.languageSystem' => '系統',
			'settings.import.title' => '匯入',
			'settings.import.claudeImport' => '匯入Claude',
			'settings.import.chatgptImport' => '匯入ChatGPT',
			'settings.import.importedMemos' => '已匯入的筆記',
			'settings.import.selectFileToImport' => '選擇要匯入的檔案',
			'settings.import.importing' => '匯入中...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '已匯入${count}則筆記', other: '已匯入${count}則筆記', ), 
			'settings.import.noChanges' => '無變更',
			'settings.import.importFailed' => '匯入失敗',
			'settings.import.importFromClaude' => '從Claude匯入聊天記錄',
			'settings.import.claudeInstructions' => '[瀏覽器] claude.ai → 設定 → 隱私 → 匯出資料\n[桌面版] 左上角 ☰ → 檔案 → 設定，或左下角帳戶 → 設定',
			'settings.import.openSettingsInBrowser' => '在瀏覽器中開啟設定',
			'settings.import.selectClaudeExportFile' => '選擇Claude匯出檔案',
			'settings.sync.title' => '同步',
			'settings.sync.googleDriveSync' => 'Google雲端硬碟同步',
			'settings.sync.autoSync' => '自動同步',
			'settings.sync.lastSync' => '上次同步',
			'settings.sync.syncNow' => '立即同步',
			'settings.advanced.title' => '進階',
			'settings.advanced.autoStart' => '開機時啟動',
			'settings.advanced.minimizeToTray' => '最小化至系統匣',
			'settings.advanced.notifications' => '通知',
			'settings.about.title' => '關於',
			'settings.about.version' => '版本',
			'settings.about.privacy' => '隱私權政策',
			'settings.about.terms' => '服務條款',
			'settings.about.licenses' => '開放原始碼授權',
			'memoDetail.copiedToClipboard' => '對話已複製到剪貼簿',
			'memoDetail.copyConversation' => '複製對話',
			'memoDetail.originalContent' => '原始內容',
			'memoDetail.preview' => '預覽',
			'memoDetail.characters' => ({required Object count}) => '${count}個字元',
			'notifications.newMemoAdded' => '已新增筆記',
			'notifications.syncComplete' => '同步完成',
			'notifications.syncFailed' => '同步失敗',
			'a11y.pinButton' => '釘選',
			'a11y.unpinButton' => '取消釘選',
			'a11y.moreOptions' => '更多選項',
			'a11y.closeDialog' => '關閉對話方塊',
			'a11y.searchMemos' => '搜尋筆記',
			'a11y.searchHint' => '輸入關鍵字搜尋筆記',
			'a11y.clearSearch' => '清除搜尋',
			'navigation.today' => '今天',
			'navigation.all' => '全部',
			'navigation.flashback' => '複習',
			'navigation.discover' => '探索',
			'navigation.settings' => '設定',
			'actions.import' => '匯入',
			'actions.close' => '關閉',
			'actions.copyToClipboard' => '複製到剪貼簿',
			'actions.copied' => '已複製！',
			'compression.dialogTitle' => '產生壓縮提示詞',
			'compression.dialogDescription' => '產生壓縮提示詞以將對話上下文傳遞給其他AI',
			'compression.level' => '壓縮級別',
			'compression.levelMinimal' => '最小',
			'compression.levelBalanced' => '平衡',
			'compression.levelAggressive' => '積極',
			'compression.format' => '格式',
			'compression.preview' => '預覽',
			'compression.originalTokens' => '原始權杖數',
			'compression.compressedTokens' => '壓縮後',
			'compression.compressionRatio' => '壓縮率',
			'compression.reductionRate' => '減少率',
			'compression.characterCount' => ({required Object count}) => '${count}個字元',
			'today.greetingMorning' => '早安',
			'today.greetingAfternoon' => '午安',
			'today.greetingEvening' => '晚安',
			'today.totalMemos' => '總筆記數',
			'today.todaysMemos' => '今日筆記',
			'today.pinned' => '已釘選',
			'today.flashbackTitle' => '今日複習',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}張複習卡片等待中', other: '${count}張複習卡片等待中', ), 
			'today.recentActivity' => '最近活動',
			'time.justNow' => '剛剛',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}分鐘前', other: '${count}分鐘前', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}小時前', other: '${count}小時前', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}天前', other: '${count}天前', ), 
			'sort.updatedDesc' => '更新時間（最新）',
			'sort.updatedAsc' => '更新時間（最舊）',
			'sort.createdDesc' => '建立時間（最新）',
			'sort.createdAsc' => '建立時間（最舊）',
			'sort.messageCountDesc' => '訊息數（最多）',
			'sort.messageCountAsc' => '訊息數（最少）',
			'sort.titleAsc' => '標題（A-Z）',
			'sort.titleDesc' => '標題（Z-A）',
			'filter.active' => '進行中',
			'filter.archived' => '已封存',
			'filter.all' => '全部',
			'filter.allSources' => '所有來源',
			'filter.allTime' => '全部時間',
			'filter.today' => '今天',
			'filter.thisWeek' => '本週',
			'filter.thisMonth' => '本月',
			'filter.last3Months' => '近3個月',
			'banner.todayFlashback' => '🎯 今日複習',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}項', other: '${count}項', ), 
			'import.title' => '匯入檔案',
			'import.supportedFormats' => '支援的格式',
			'import.synapseFormat' => 'Synapse格式',
			'import.synapseFormatDesc' => '從Synapse匯出的備份檔案',
			'import.markdownText' => 'Markdown / 文字',
			'import.markdownTextDesc' => '對話式Markdown或文字檔案',
			'import.importFromClaude' => '從Claude匯入',
			'import.claudeBrowserInstructions' => '[瀏覽器] claude.ai → 設定 → 隱私 → 匯出資料',
			'import.claudeDesktopInstructions' => '[桌面版] 左上角 ☰ → 檔案 → 設定 → 隱私 → 匯出資料',
			'import.selectConversationsJson' => '選擇conversations.json',
			'import.claudeExportFile' => '從Claude匯出的檔案',
			'import.importFromChatGPT' => '從ChatGPT匯入',
			'import.chatgptInstructions1' => '1. chatgpt.com → 左上角您的名字 → 設定',
			'import.chatgptInstructions2' => '2. 資料控制 → 匯出資料',
			'import.chatgptInstructions3' => '3. 解壓縮電子郵件中的ZIP並選擇conversations.json',
			'import.chatgptExportFile' => '從ChatGPT匯出的檔案',
			'import.otherFiles' => '其他檔案',
			'import.jsonMarkdownText' => 'JSON、Markdown、文字檔案',
			'import.importing' => '匯入中...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '正在處理${count}個檔案...', other: '正在處理${count}個檔案...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '正在儲存${count}則筆記...', other: '正在儲存${count}則筆記...', ), 
			'import.importResults' => '匯入結果',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}則筆記', other: '${count}則筆記', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}個檔案有錯誤', other: '${count}個檔案有錯誤', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '已匯入${count}則筆記', other: '已匯入${count}則筆記', ), 
			'import.couldNotReadFile' => '無法讀取檔案',
			'import.parseFailed' => '解析失敗',
			'import.error' => '錯誤',
			'import.importFailed' => '匯入失敗',
			'import.parsingClaude' => '正在解析Claude資料...',
			'import.parsingChatGPT' => '正在解析ChatGPT資料...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => '文字',
			'import.formatUnknown' => '未知',
			'webSettings.googleDriveSync' => 'Google雲端硬碟同步',
			'webSettings.loggedInAs' => ({required Object email}) => '已登入為${email}',
			'webSettings.notConnected' => '未連線',
			'webSettings.checking' => '檢查中...',
			'webSettings.logout' => '登出',
			'webSettings.autoSync' => '自動同步',
			'webSettings.autoSyncDesc' => '有變更時自動同步',
			'webSettings.syncNow' => '立即同步',
			'webSettings.manualSync' => '手動執行同步',
			'webSettings.lastSync' => '上次同步',
			'webSettings.lastSyncTime' => ({required Object time}) => '上次同步：${time}',
			'webSettings.syncComplete' => '同步完成',
			'webSettings.syncError' => '同步錯誤',
			'webSettings.syncing' => '同步中...',
			'webSettings.justNow' => '剛剛',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}分鐘前', other: '${count}分鐘前', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}小時前', other: '${count}小時前', ), 
			'webSettings.dataManagement' => '資料',
			'webSettings.exportData' => '匯出資料',
			'webSettings.exportDataDesc' => '將所有筆記匯出為JSON',
			'webSettings.deleteAllData' => '刪除所有資料',
			'webSettings.deleteAllDataTitle' => '刪除所有資料',
			'webSettings.deleteAllDataDesc' => '此操作無法復原',
			'webSettings.deleteAllDataConfirm' => '此操作無法復原。確定要刪除所有資料嗎？',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '已匯出${count}則筆記', other: '已匯出${count}則筆記', ), 
			'webSettings.exportFailed' => ({required Object error}) => '匯出失敗：${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '已刪除${count}則筆記', other: '已刪除${count}則筆記', ), 
			'webSettings.deleteFailed' => ({required Object error}) => '刪除失敗：${error}',
			'webSettings.appInfo' => '關於',
			'webSettings.version' => '版本',
			'webSettings.privacyPolicy' => '隱私權政策',
			'webSettings.privacyPolicyDesc' => '關於個人資料處理',
			'webSettings.termsOfService' => '服務條款',
			'webSettings.openSourceLicenses' => '開放原始碼授權',
			'webSettings.viewLogs' => '檢視紀錄',
			'webSettings.viewLogsDesc' => '檢查應用程式運作紀錄',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => '紀錄檢視器',
			'webSettings.refresh' => '重新整理',
			'webSettings.clearLogs' => '清除紀錄',
			'webSettings.logsCleared' => '紀錄已清除',
			'webSettings.level' => '層級',
			'webSettings.levelAll' => '全部',
			'webSettings.category' => '類別',
			'webSettings.categoryAll' => '全部',
			'webSettings.searchPlaceholder' => '搜尋...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}筆記錄', other: '${count}筆記錄', ), 
			'webSettings.noLogs' => '無紀錄',
			'webSettings.message' => '訊息',
			'webSettings.data' => '資料',
			'webSettings.errorLabel' => '錯誤',
			'webSettings.systemMode' => '跟隨系統設定',
			'webSettings.lightMode' => '淺色模式',
			'webSettings.darkMode' => '深色模式',
			'webSettings.dateFormat' => ({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}',
			_ => null,
		};
	}
}
