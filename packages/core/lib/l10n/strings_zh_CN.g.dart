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
class StringsZhCn extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsZhCn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.zhCn,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <zh-CN>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsZhCn _root = this; // ignore: unused_field

	@override 
	StringsZhCn $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsZhCn(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppZhCn app = _StringsAppZhCn._(_root);
	@override late final _StringsCommonZhCn common = _StringsCommonZhCn._(_root);
	@override late final _StringsEmptyStateZhCn emptyState = _StringsEmptyStateZhCn._(_root);
	@override late final _StringsMemoCardZhCn memoCard = _StringsMemoCardZhCn._(_root);
	@override late final _StringsFlashbackZhCn flashback = _StringsFlashbackZhCn._(_root);
	@override late final _StringsSettingsZhCn settings = _StringsSettingsZhCn._(_root);
	@override late final _StringsMemoDetailZhCn memoDetail = _StringsMemoDetailZhCn._(_root);
	@override late final _StringsNotificationsZhCn notifications = _StringsNotificationsZhCn._(_root);
	@override late final _StringsA11yZhCn a11y = _StringsA11yZhCn._(_root);
	@override late final _StringsNavigationZhCn navigation = _StringsNavigationZhCn._(_root);
	@override late final _StringsActionsZhCn actions = _StringsActionsZhCn._(_root);
	@override late final _StringsCompressionZhCn compression = _StringsCompressionZhCn._(_root);
	@override late final _StringsTodayZhCn today = _StringsTodayZhCn._(_root);
	@override late final _StringsTimeZhCn time = _StringsTimeZhCn._(_root);
	@override late final _StringsSortZhCn sort = _StringsSortZhCn._(_root);
	@override late final _StringsFilterZhCn filter = _StringsFilterZhCn._(_root);
	@override late final _StringsBannerZhCn banner = _StringsBannerZhCn._(_root);
	@override late final _StringsImportZhCn import = _StringsImportZhCn._(_root);
	@override late final _StringsWebSettingsZhCn webSettings = _StringsWebSettingsZhCn._(_root);
}

// Path: app
class _StringsAppZhCn extends StringsAppEn {
	_StringsAppZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'AI对话，井井有条';
	@override String get description => '通过自动收集、整理和复习功能，智能管理您的AI对话。';
}

// Path: common
class _StringsCommonZhCn extends StringsCommonEn {
	_StringsCommonZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get ok => '确定';
	@override String get cancel => '取消';
	@override String get save => '保存';
	@override String get delete => '删除';
	@override String get edit => '编辑';
	@override String get close => '关闭';
	@override String get copy => '复制';
	@override String get share => '分享';
	@override String get search => '搜索';
	@override String get settings => '设置';
	@override String get loading => '加载中...';
	@override String get error => '错误';
	@override String get retry => '重试';
	@override String get today => '今天';
	@override String get yesterday => '昨天';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}条消息',
		other: '${count}条消息',
	);
}

// Path: emptyState
class _StringsEmptyStateZhCn extends StringsEmptyStateEn {
	_StringsEmptyStateZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get noResults => '未找到结果';
	@override String get error => '发生错误';
	@override String get noMemos => '暂无笔记';
	@override String get noMemosDescription => '开始与AI对话，您的笔记将显示在此处。';
	@override String get startConversation => '开始对话';
}

// Path: memoCard
class _StringsMemoCardZhCn extends StringsMemoCardEn {
	_StringsMemoCardZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get pinned => '已固定';
	@override String get aiSummary => 'AI摘要';
	@override String get summarized => 'AI已总结';
	@override String get doubleTapHint => '双击打开';
}

// Path: flashback
class _StringsFlashbackZhCn extends StringsFlashbackEn {
	_StringsFlashbackZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get forgot => '忘记了';
	@override String get hard => '困难';
	@override String get remember => '记得';
	@override String get easy => '简单';
	@override String get skip => '跳过';
	@override String get seen => '已查看';
	@override String get completed => '🎉 今日复习已完成！';
	@override String get seeYouTomorrow => '明天见';
	@override String get review => '复习';
	@override String get rediscovery => '重新发现';
	@override String get timeCapsule => '时间胶囊';
	@override String get related => '相关';
}

// Path: settings
class _StringsSettingsZhCn extends StringsSettingsEn {
	_StringsSettingsZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '设置';
	@override String get appearance => '外观';
	@override String get theme => '主题';
	@override String get themeSystem => '系统';
	@override String get themeLight => '浅色';
	@override String get themeDark => '深色';
	@override String get language => '语言';
	@override String get languageSystem => '系统';
	@override late final _StringsSettingsImportZhCn import = _StringsSettingsImportZhCn._(_root);
	@override late final _StringsSettingsSyncZhCn sync = _StringsSettingsSyncZhCn._(_root);
	@override late final _StringsSettingsAdvancedZhCn advanced = _StringsSettingsAdvancedZhCn._(_root);
	@override late final _StringsSettingsAboutZhCn about = _StringsSettingsAboutZhCn._(_root);
}

// Path: memoDetail
class _StringsMemoDetailZhCn extends StringsMemoDetailEn {
	_StringsMemoDetailZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => '对话已复制到剪贴板';
	@override String get copyConversation => '复制对话';
	@override String get originalContent => '原始内容';
	@override String get preview => '预览';
	@override String characters({required Object count}) => '${count}个字符';
}

// Path: notifications
class _StringsNotificationsZhCn extends StringsNotificationsEn {
	_StringsNotificationsZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => '新笔记已添加';
	@override String get syncComplete => '同步完成';
	@override String get syncFailed => '同步失败';
}

// Path: a11y
class _StringsA11yZhCn extends StringsA11yEn {
	_StringsA11yZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get pinButton => '固定';
	@override String get unpinButton => '取消固定';
	@override String get moreOptions => '更多选项';
	@override String get closeDialog => '关闭对话框';
	@override String get searchMemos => '搜索笔记';
	@override String get searchHint => '输入关键词搜索笔记';
	@override String get clearSearch => '清除搜索';
}

// Path: navigation
class _StringsNavigationZhCn extends StringsNavigationEn {
	_StringsNavigationZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get today => '今天';
	@override String get all => '全部';
	@override String get flashback => '复习';
	@override String get discover => '发现';
	@override String get settings => '设置';
}

// Path: actions
class _StringsActionsZhCn extends StringsActionsEn {
	_StringsActionsZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get import => '导入';
	@override String get close => '关闭';
	@override String get copyToClipboard => '复制到剪贴板';
	@override String get copied => '已复制！';
}

// Path: compression
class _StringsCompressionZhCn extends StringsCompressionEn {
	_StringsCompressionZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => '生成压缩提示词';
	@override String get dialogDescription => '生成压缩提示词以将对话上下文传递给其他AI';
	@override String get level => '压缩级别';
	@override String get levelMinimal => '最小';
	@override String get levelBalanced => '平衡';
	@override String get levelAggressive => '激进';
	@override String get format => '格式';
	@override String get preview => '预览';
	@override String get originalTokens => '原始令牌数';
	@override String get compressedTokens => '压缩后';
	@override String get compressionRatio => '压缩率';
	@override String get reductionRate => '减少率';
	@override String characterCount({required Object count}) => '${count}个字符';
}

// Path: today
class _StringsTodayZhCn extends StringsTodayEn {
	_StringsTodayZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => '早上好';
	@override String get greetingAfternoon => '下午好';
	@override String get greetingEvening => '晚上好';
	@override String get totalMemos => '总笔记数';
	@override String get todaysMemos => '今日笔记';
	@override String get pinned => '已固定';
	@override String get flashbackTitle => '今日复习';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}张复习卡片等待中',
		other: '${count}张复习卡片等待中',
	);
	@override String get recentActivity => '最近活动';
}

// Path: time
class _StringsTimeZhCn extends StringsTimeEn {
	_StringsTimeZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get justNow => '刚刚';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}分钟前',
		other: '${count}分钟前',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}小时前',
		other: '${count}小时前',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}天前',
		other: '${count}天前',
	);
}

// Path: sort
class _StringsSortZhCn extends StringsSortEn {
	_StringsSortZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => '更新时间（最新）';
	@override String get updatedAsc => '更新时间（最早）';
	@override String get createdDesc => '创建时间（最新）';
	@override String get createdAsc => '创建时间（最早）';
	@override String get messageCountDesc => '消息数（最多）';
	@override String get messageCountAsc => '消息数（最少）';
	@override String get titleAsc => '标题（A-Z）';
	@override String get titleDesc => '标题（Z-A）';
}

// Path: filter
class _StringsFilterZhCn extends StringsFilterEn {
	_StringsFilterZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get active => '活跃';
	@override String get archived => '已归档';
	@override String get all => '全部';
	@override String get allSources => '所有来源';
	@override String get allTime => '全部时间';
	@override String get today => '今天';
	@override String get thisWeek => '本周';
	@override String get thisMonth => '本月';
	@override String get last3Months => '近3个月';
}

// Path: banner
class _StringsBannerZhCn extends StringsBannerEn {
	_StringsBannerZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 今日复习';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}项',
		other: '${count}项',
	);
}

// Path: import
class _StringsImportZhCn extends StringsImportEn {
	_StringsImportZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '导入文件';
	@override String get supportedFormats => '支持的格式';
	@override String get synapseFormat => 'Synapse格式';
	@override String get synapseFormatDesc => '从Synapse导出的备份文件';
	@override String get markdownText => 'Markdown / 文本';
	@override String get markdownTextDesc => '对话式Markdown或文本文件';
	@override String get importFromClaude => '从Claude导入';
	@override String get claudeBrowserInstructions => '[浏览器] claude.ai → 设置 → 隐私 → 导出数据';
	@override String get claudeDesktopInstructions => '[桌面版] 左上角 ☰ → 文件 → 设置 → 隐私 → 导出数据';
	@override String get selectConversationsJson => '选择conversations.json';
	@override String get claudeExportFile => '从Claude导出的文件';
	@override String get importFromChatGPT => '从ChatGPT导入';
	@override String get chatgptInstructions1 => '1. chatgpt.com → 左上角您的名字 → 设置';
	@override String get chatgptInstructions2 => '2. 数据控制 → 导出数据';
	@override String get chatgptInstructions3 => '3. 解压邮件中的ZIP并选择conversations.json';
	@override String get chatgptExportFile => '从ChatGPT导出的文件';
	@override String get otherFiles => '其他文件';
	@override String get jsonMarkdownText => 'JSON、Markdown、文本文件';
	@override String get importing => '导入中...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '正在处理${count}个文件...',
		other: '正在处理${count}个文件...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '正在保存${count}条笔记...',
		other: '正在保存${count}条笔记...',
	);
	@override String get importResults => '导入结果';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}条笔记',
		other: '${count}条笔记',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}个文件有错误',
		other: '${count}个文件有错误',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '已导入${count}条笔记',
		other: '已导入${count}条笔记',
	);
	@override String get couldNotReadFile => '无法读取文件';
	@override String get parseFailed => '解析失败';
	@override String get error => '错误';
	@override String get importFailed => '导入失败';
	@override String get parsingClaude => '正在解析Claude数据...';
	@override String get parsingChatGPT => '正在解析ChatGPT数据...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => '文本';
	@override String get formatUnknown => '未知';
}

// Path: webSettings
class _StringsWebSettingsZhCn extends StringsWebSettingsEn {
	_StringsWebSettingsZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Google云端硬盘同步';
	@override String loggedInAs({required Object email}) => '已登录为${email}';
	@override String get notConnected => '未连接';
	@override String get checking => '检查中...';
	@override String get logout => '退出登录';
	@override String get autoSync => '自动同步';
	@override String get autoSyncDesc => '有更改时自动同步';
	@override String get syncNow => '立即同步';
	@override String get manualSync => '手动运行同步';
	@override String get lastSync => '上次同步';
	@override String lastSyncTime({required Object time}) => '上次同步：${time}';
	@override String get syncComplete => '同步完成';
	@override String get syncError => '同步错误';
	@override String get syncing => '同步中...';
	@override String get justNow => '刚刚';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}分钟前',
		other: '${count}分钟前',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}小时前',
		other: '${count}小时前',
	);
	@override String get dataManagement => '数据';
	@override String get exportData => '导出数据';
	@override String get exportDataDesc => '将所有笔记导出为JSON';
	@override String get deleteAllData => '删除所有数据';
	@override String get deleteAllDataTitle => '删除所有数据';
	@override String get deleteAllDataDesc => '此操作无法撤销';
	@override String get deleteAllDataConfirm => '此操作无法撤销。确定要删除所有数据吗？';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '已导出${count}条笔记',
		other: '已导出${count}条笔记',
	);
	@override String exportFailed({required Object error}) => '导出失败：${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '已删除${count}条笔记',
		other: '已删除${count}条笔记',
	);
	@override String deleteFailed({required Object error}) => '删除失败：${error}';
	@override String get appInfo => '关于';
	@override String get version => '版本';
	@override String get privacyPolicy => '隐私政策';
	@override String get privacyPolicyDesc => '关于个人数据处理';
	@override String get termsOfService => '服务条款';
	@override String get openSourceLicenses => '开源许可证';
	@override String get viewLogs => '查看日志';
	@override String get viewLogsDesc => '检查应用运行日志';
	@override String get github => 'GitHub';
	@override String get logViewer => '日志查看器';
	@override String get refresh => '刷新';
	@override String get clearLogs => '清除日志';
	@override String get logsCleared => '日志已清除';
	@override String get level => '级别';
	@override String get levelAll => '全部';
	@override String get category => '类别';
	@override String get categoryAll => '全部';
	@override String get searchPlaceholder => '搜索...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}条记录',
		other: '${count}条记录',
	);
	@override String get noLogs => '无日志';
	@override String get message => '消息';
	@override String get data => '数据';
	@override String get errorLabel => '错误';
	@override String get systemMode => '跟随系统设置';
	@override String get lightMode => '浅色模式';
	@override String get darkMode => '深色模式';
	@override String dateFormat({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportZhCn extends StringsSettingsImportEn {
	_StringsSettingsImportZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '导入';
	@override String get claudeImport => '导入Claude';
	@override String get chatgptImport => '导入ChatGPT';
	@override String get importedMemos => '已导入的笔记';
	@override String get selectFileToImport => '选择要导入的文件';
	@override String get importing => '导入中...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '已导入${count}条笔记',
		other: '已导入${count}条笔记',
	);
	@override String get noChanges => '无变化';
	@override String get importFailed => '导入失败';
	@override String get importFromClaude => '从Claude导入聊天记录';
	@override String get claudeInstructions => '[浏览器] claude.ai → 设置 → 隐私 → 导出数据\n[桌面版] 左上角 ☰ → 文件 → 设置，或左下角账户 → 设置';
	@override String get openSettingsInBrowser => '在浏览器中打开设置';
	@override String get selectClaudeExportFile => '选择Claude导出文件';
}

// Path: settings.sync
class _StringsSettingsSyncZhCn extends StringsSettingsSyncEn {
	_StringsSettingsSyncZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '同步';
	@override String get googleDriveSync => 'Google云端硬盘同步';
	@override String get autoSync => '自动同步';
	@override String get lastSync => '上次同步';
	@override String get syncNow => '立即同步';
}

// Path: settings.advanced
class _StringsSettingsAdvancedZhCn extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '高级';
	@override String get autoStart => '开机启动';
	@override String get minimizeToTray => '最小化到托盘';
	@override String get notifications => '通知';
}

// Path: settings.about
class _StringsSettingsAboutZhCn extends StringsSettingsAboutEn {
	_StringsSettingsAboutZhCn._(StringsZhCn root) : this._root = root, super.internal(root);

	final StringsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '关于';
	@override String get version => '版本';
	@override String get privacy => '隐私政策';
	@override String get terms => '服务条款';
	@override String get licenses => '开源许可证';
}

/// The flat map containing all translations for locale <zh-CN>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsZhCn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'AI对话，井井有条',
			'app.description' => '通过自动收集、整理和复习功能，智能管理您的AI对话。',
			'common.ok' => '确定',
			'common.cancel' => '取消',
			'common.save' => '保存',
			'common.delete' => '删除',
			'common.edit' => '编辑',
			'common.close' => '关闭',
			'common.copy' => '复制',
			'common.share' => '分享',
			'common.search' => '搜索',
			'common.settings' => '设置',
			'common.loading' => '加载中...',
			'common.error' => '错误',
			'common.retry' => '重试',
			'common.today' => '今天',
			'common.yesterday' => '昨天',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}条消息', other: '${count}条消息', ), 
			'emptyState.noResults' => '未找到结果',
			'emptyState.error' => '发生错误',
			'emptyState.noMemos' => '暂无笔记',
			'emptyState.noMemosDescription' => '开始与AI对话，您的笔记将显示在此处。',
			'emptyState.startConversation' => '开始对话',
			'memoCard.pinned' => '已固定',
			'memoCard.aiSummary' => 'AI摘要',
			'memoCard.summarized' => 'AI已总结',
			'memoCard.doubleTapHint' => '双击打开',
			'flashback.forgot' => '忘记了',
			'flashback.hard' => '困难',
			'flashback.remember' => '记得',
			'flashback.easy' => '简单',
			'flashback.skip' => '跳过',
			'flashback.seen' => '已查看',
			'flashback.completed' => '🎉 今日复习已完成！',
			'flashback.seeYouTomorrow' => '明天见',
			'flashback.review' => '复习',
			'flashback.rediscovery' => '重新发现',
			'flashback.timeCapsule' => '时间胶囊',
			'flashback.related' => '相关',
			'settings.title' => '设置',
			'settings.appearance' => '外观',
			'settings.theme' => '主题',
			'settings.themeSystem' => '系统',
			'settings.themeLight' => '浅色',
			'settings.themeDark' => '深色',
			'settings.language' => '语言',
			'settings.languageSystem' => '系统',
			'settings.import.title' => '导入',
			'settings.import.claudeImport' => '导入Claude',
			'settings.import.chatgptImport' => '导入ChatGPT',
			'settings.import.importedMemos' => '已导入的笔记',
			'settings.import.selectFileToImport' => '选择要导入的文件',
			'settings.import.importing' => '导入中...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '已导入${count}条笔记', other: '已导入${count}条笔记', ), 
			'settings.import.noChanges' => '无变化',
			'settings.import.importFailed' => '导入失败',
			'settings.import.importFromClaude' => '从Claude导入聊天记录',
			'settings.import.claudeInstructions' => '[浏览器] claude.ai → 设置 → 隐私 → 导出数据\n[桌面版] 左上角 ☰ → 文件 → 设置，或左下角账户 → 设置',
			'settings.import.openSettingsInBrowser' => '在浏览器中打开设置',
			'settings.import.selectClaudeExportFile' => '选择Claude导出文件',
			'settings.sync.title' => '同步',
			'settings.sync.googleDriveSync' => 'Google云端硬盘同步',
			'settings.sync.autoSync' => '自动同步',
			'settings.sync.lastSync' => '上次同步',
			'settings.sync.syncNow' => '立即同步',
			'settings.advanced.title' => '高级',
			'settings.advanced.autoStart' => '开机启动',
			'settings.advanced.minimizeToTray' => '最小化到托盘',
			'settings.advanced.notifications' => '通知',
			'settings.about.title' => '关于',
			'settings.about.version' => '版本',
			'settings.about.privacy' => '隐私政策',
			'settings.about.terms' => '服务条款',
			'settings.about.licenses' => '开源许可证',
			'memoDetail.copiedToClipboard' => '对话已复制到剪贴板',
			'memoDetail.copyConversation' => '复制对话',
			'memoDetail.originalContent' => '原始内容',
			'memoDetail.preview' => '预览',
			'memoDetail.characters' => ({required Object count}) => '${count}个字符',
			'notifications.newMemoAdded' => '新笔记已添加',
			'notifications.syncComplete' => '同步完成',
			'notifications.syncFailed' => '同步失败',
			'a11y.pinButton' => '固定',
			'a11y.unpinButton' => '取消固定',
			'a11y.moreOptions' => '更多选项',
			'a11y.closeDialog' => '关闭对话框',
			'a11y.searchMemos' => '搜索笔记',
			'a11y.searchHint' => '输入关键词搜索笔记',
			'a11y.clearSearch' => '清除搜索',
			'navigation.today' => '今天',
			'navigation.all' => '全部',
			'navigation.flashback' => '复习',
			'navigation.discover' => '发现',
			'navigation.settings' => '设置',
			'actions.import' => '导入',
			'actions.close' => '关闭',
			'actions.copyToClipboard' => '复制到剪贴板',
			'actions.copied' => '已复制！',
			'compression.dialogTitle' => '生成压缩提示词',
			'compression.dialogDescription' => '生成压缩提示词以将对话上下文传递给其他AI',
			'compression.level' => '压缩级别',
			'compression.levelMinimal' => '最小',
			'compression.levelBalanced' => '平衡',
			'compression.levelAggressive' => '激进',
			'compression.format' => '格式',
			'compression.preview' => '预览',
			'compression.originalTokens' => '原始令牌数',
			'compression.compressedTokens' => '压缩后',
			'compression.compressionRatio' => '压缩率',
			'compression.reductionRate' => '减少率',
			'compression.characterCount' => ({required Object count}) => '${count}个字符',
			'today.greetingMorning' => '早上好',
			'today.greetingAfternoon' => '下午好',
			'today.greetingEvening' => '晚上好',
			'today.totalMemos' => '总笔记数',
			'today.todaysMemos' => '今日笔记',
			'today.pinned' => '已固定',
			'today.flashbackTitle' => '今日复习',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}张复习卡片等待中', other: '${count}张复习卡片等待中', ), 
			'today.recentActivity' => '最近活动',
			'time.justNow' => '刚刚',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}分钟前', other: '${count}分钟前', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}小时前', other: '${count}小时前', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}天前', other: '${count}天前', ), 
			'sort.updatedDesc' => '更新时间（最新）',
			'sort.updatedAsc' => '更新时间（最早）',
			'sort.createdDesc' => '创建时间（最新）',
			'sort.createdAsc' => '创建时间（最早）',
			'sort.messageCountDesc' => '消息数（最多）',
			'sort.messageCountAsc' => '消息数（最少）',
			'sort.titleAsc' => '标题（A-Z）',
			'sort.titleDesc' => '标题（Z-A）',
			'filter.active' => '活跃',
			'filter.archived' => '已归档',
			'filter.all' => '全部',
			'filter.allSources' => '所有来源',
			'filter.allTime' => '全部时间',
			'filter.today' => '今天',
			'filter.thisWeek' => '本周',
			'filter.thisMonth' => '本月',
			'filter.last3Months' => '近3个月',
			'banner.todayFlashback' => '🎯 今日复习',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}项', other: '${count}项', ), 
			'import.title' => '导入文件',
			'import.supportedFormats' => '支持的格式',
			'import.synapseFormat' => 'Synapse格式',
			'import.synapseFormatDesc' => '从Synapse导出的备份文件',
			'import.markdownText' => 'Markdown / 文本',
			'import.markdownTextDesc' => '对话式Markdown或文本文件',
			'import.importFromClaude' => '从Claude导入',
			'import.claudeBrowserInstructions' => '[浏览器] claude.ai → 设置 → 隐私 → 导出数据',
			'import.claudeDesktopInstructions' => '[桌面版] 左上角 ☰ → 文件 → 设置 → 隐私 → 导出数据',
			'import.selectConversationsJson' => '选择conversations.json',
			'import.claudeExportFile' => '从Claude导出的文件',
			'import.importFromChatGPT' => '从ChatGPT导入',
			'import.chatgptInstructions1' => '1. chatgpt.com → 左上角您的名字 → 设置',
			'import.chatgptInstructions2' => '2. 数据控制 → 导出数据',
			'import.chatgptInstructions3' => '3. 解压邮件中的ZIP并选择conversations.json',
			'import.chatgptExportFile' => '从ChatGPT导出的文件',
			'import.otherFiles' => '其他文件',
			'import.jsonMarkdownText' => 'JSON、Markdown、文本文件',
			'import.importing' => '导入中...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '正在处理${count}个文件...', other: '正在处理${count}个文件...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '正在保存${count}条笔记...', other: '正在保存${count}条笔记...', ), 
			'import.importResults' => '导入结果',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}条笔记', other: '${count}条笔记', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}个文件有错误', other: '${count}个文件有错误', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '已导入${count}条笔记', other: '已导入${count}条笔记', ), 
			'import.couldNotReadFile' => '无法读取文件',
			'import.parseFailed' => '解析失败',
			'import.error' => '错误',
			'import.importFailed' => '导入失败',
			'import.parsingClaude' => '正在解析Claude数据...',
			'import.parsingChatGPT' => '正在解析ChatGPT数据...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => '文本',
			'import.formatUnknown' => '未知',
			'webSettings.googleDriveSync' => 'Google云端硬盘同步',
			'webSettings.loggedInAs' => ({required Object email}) => '已登录为${email}',
			'webSettings.notConnected' => '未连接',
			'webSettings.checking' => '检查中...',
			'webSettings.logout' => '退出登录',
			'webSettings.autoSync' => '自动同步',
			'webSettings.autoSyncDesc' => '有更改时自动同步',
			'webSettings.syncNow' => '立即同步',
			'webSettings.manualSync' => '手动运行同步',
			'webSettings.lastSync' => '上次同步',
			'webSettings.lastSyncTime' => ({required Object time}) => '上次同步：${time}',
			'webSettings.syncComplete' => '同步完成',
			'webSettings.syncError' => '同步错误',
			'webSettings.syncing' => '同步中...',
			'webSettings.justNow' => '刚刚',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}分钟前', other: '${count}分钟前', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}小时前', other: '${count}小时前', ), 
			'webSettings.dataManagement' => '数据',
			'webSettings.exportData' => '导出数据',
			'webSettings.exportDataDesc' => '将所有笔记导出为JSON',
			'webSettings.deleteAllData' => '删除所有数据',
			'webSettings.deleteAllDataTitle' => '删除所有数据',
			'webSettings.deleteAllDataDesc' => '此操作无法撤销',
			'webSettings.deleteAllDataConfirm' => '此操作无法撤销。确定要删除所有数据吗？',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '已导出${count}条笔记', other: '已导出${count}条笔记', ), 
			'webSettings.exportFailed' => ({required Object error}) => '导出失败：${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '已删除${count}条笔记', other: '已删除${count}条笔记', ), 
			'webSettings.deleteFailed' => ({required Object error}) => '删除失败：${error}',
			'webSettings.appInfo' => '关于',
			'webSettings.version' => '版本',
			'webSettings.privacyPolicy' => '隐私政策',
			'webSettings.privacyPolicyDesc' => '关于个人数据处理',
			'webSettings.termsOfService' => '服务条款',
			'webSettings.openSourceLicenses' => '开源许可证',
			'webSettings.viewLogs' => '查看日志',
			'webSettings.viewLogsDesc' => '检查应用运行日志',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => '日志查看器',
			'webSettings.refresh' => '刷新',
			'webSettings.clearLogs' => '清除日志',
			'webSettings.logsCleared' => '日志已清除',
			'webSettings.level' => '级别',
			'webSettings.levelAll' => '全部',
			'webSettings.category' => '类别',
			'webSettings.categoryAll' => '全部',
			'webSettings.searchPlaceholder' => '搜索...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}条记录', other: '${count}条记录', ), 
			'webSettings.noLogs' => '无日志',
			'webSettings.message' => '消息',
			'webSettings.data' => '数据',
			'webSettings.errorLabel' => '错误',
			'webSettings.systemMode' => '跟随系统设置',
			'webSettings.lightMode' => '浅色模式',
			'webSettings.darkMode' => '深色模式',
			'webSettings.dateFormat' => ({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}',
			_ => null,
		};
	}
}
