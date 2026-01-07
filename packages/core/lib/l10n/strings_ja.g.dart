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
class StringsJa extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsJa({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ja,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ja>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsJa _root = this; // ignore: unused_field

	@override 
	StringsJa $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsJa(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppJa app = _StringsAppJa._(_root);
	@override late final _StringsCommonJa common = _StringsCommonJa._(_root);
	@override late final _StringsEmptyStateJa emptyState = _StringsEmptyStateJa._(_root);
	@override late final _StringsMemoCardJa memoCard = _StringsMemoCardJa._(_root);
	@override late final _StringsFlashbackJa flashback = _StringsFlashbackJa._(_root);
	@override late final _StringsSettingsJa settings = _StringsSettingsJa._(_root);
	@override late final _StringsMemoDetailJa memoDetail = _StringsMemoDetailJa._(_root);
	@override late final _StringsNotificationsJa notifications = _StringsNotificationsJa._(_root);
	@override late final _StringsA11yJa a11y = _StringsA11yJa._(_root);
	@override late final _StringsNavigationJa navigation = _StringsNavigationJa._(_root);
	@override late final _StringsActionsJa actions = _StringsActionsJa._(_root);
	@override late final _StringsCompressionJa compression = _StringsCompressionJa._(_root);
	@override late final _StringsTodayJa today = _StringsTodayJa._(_root);
	@override late final _StringsTimeJa time = _StringsTimeJa._(_root);
	@override late final _StringsSortJa sort = _StringsSortJa._(_root);
	@override late final _StringsFilterJa filter = _StringsFilterJa._(_root);
	@override late final _StringsBannerJa banner = _StringsBannerJa._(_root);
	@override late final _StringsImportJa import = _StringsImportJa._(_root);
	@override late final _StringsWebSettingsJa webSettings = _StringsWebSettingsJa._(_root);
}

// Path: app
class _StringsAppJa extends StringsAppEn {
	_StringsAppJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'AI会話を整理整頓';
	@override String get description => 'AIとの会話を自動収集・整理し、スマートに管理できるツールです。';
}

// Path: common
class _StringsCommonJa extends StringsCommonEn {
	_StringsCommonJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get ok => 'OK';
	@override String get cancel => 'キャンセル';
	@override String get save => '保存';
	@override String get delete => '削除';
	@override String get edit => '編集';
	@override String get close => '閉じる';
	@override String get copy => 'コピー';
	@override String get share => '共有';
	@override String get search => '検索';
	@override String get settings => '設定';
	@override String get loading => '読み込み中...';
	@override String get error => 'エラー';
	@override String get retry => '再試行';
	@override String get today => '今日';
	@override String get yesterday => '昨日';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件のメッセージ',
		other: '${count}件のメッセージ',
	);
}

// Path: emptyState
class _StringsEmptyStateJa extends StringsEmptyStateEn {
	_StringsEmptyStateJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get noResults => '結果が見つかりません';
	@override String get error => 'エラーが発生しました';
	@override String get noMemos => 'メモがありません';
	@override String get noMemosDescription => 'AIとの会話を始めると、ここにメモが表示されます。';
	@override String get startConversation => '会話を始める';
}

// Path: memoCard
class _StringsMemoCardJa extends StringsMemoCardEn {
	_StringsMemoCardJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get pinned => 'ピン留め済み';
	@override String get aiSummary => 'AI Summary';
	@override String get summarized => 'AI要約済み';
	@override String get doubleTapHint => 'ダブルタップで開く';
}

// Path: flashback
class _StringsFlashbackJa extends StringsFlashbackEn {
	_StringsFlashbackJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get forgot => '忘れた';
	@override String get hard => '難しい';
	@override String get remember => '覚えてる';
	@override String get easy => '簡単';
	@override String get skip => 'スキップ';
	@override String get seen => '見た';
	@override String get completed => '🎉 今日のフラッシュバックは完了！';
	@override String get seeYouTomorrow => 'また明日お会いしましょう';
	@override String get review => '復習';
	@override String get rediscovery => '再発見';
	@override String get timeCapsule => 'タイムカプセル';
	@override String get related => '関連';
}

// Path: settings
class _StringsSettingsJa extends StringsSettingsEn {
	_StringsSettingsJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get title => '設定';
	@override String get appearance => '外観';
	@override String get theme => 'テーマ';
	@override String get themeSystem => 'システム';
	@override String get themeLight => 'ライト';
	@override String get themeDark => 'ダーク';
	@override String get language => '言語';
	@override String get languageSystem => 'システム';
	@override late final _StringsSettingsImportJa import = _StringsSettingsImportJa._(_root);
	@override late final _StringsSettingsSyncJa sync = _StringsSettingsSyncJa._(_root);
	@override late final _StringsSettingsAdvancedJa advanced = _StringsSettingsAdvancedJa._(_root);
	@override late final _StringsSettingsAboutJa about = _StringsSettingsAboutJa._(_root);
}

// Path: memoDetail
class _StringsMemoDetailJa extends StringsMemoDetailEn {
	_StringsMemoDetailJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => '会話をクリップボードにコピーしました';
	@override String get copyConversation => '会話をコピー';
	@override String get originalContent => '元のコンテンツ';
	@override String get preview => 'プレビュー';
	@override String characters({required Object count}) => '${count}文字';
}

// Path: notifications
class _StringsNotificationsJa extends StringsNotificationsEn {
	_StringsNotificationsJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => '新しいメモが追加されました';
	@override String get syncComplete => '同期完了';
	@override String get syncFailed => '同期失敗';
}

// Path: a11y
class _StringsA11yJa extends StringsA11yEn {
	_StringsA11yJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get pinButton => 'ピン留め';
	@override String get unpinButton => 'ピン留め解除';
	@override String get moreOptions => 'その他のオプション';
	@override String get closeDialog => 'ダイアログを閉じる';
	@override String get searchMemos => 'メモを検索';
	@override String get searchHint => 'キーワードを入力してメモを検索します';
	@override String get clearSearch => '検索をクリア';
}

// Path: navigation
class _StringsNavigationJa extends StringsNavigationEn {
	_StringsNavigationJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get today => '今日';
	@override String get all => 'すべて';
	@override String get flashback => 'フラッシュバック';
	@override String get discover => '発見';
	@override String get settings => '設定';
}

// Path: actions
class _StringsActionsJa extends StringsActionsEn {
	_StringsActionsJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get import => 'インポート';
	@override String get close => '閉じる';
	@override String get copyToClipboard => 'クリップボードにコピー';
	@override String get copied => 'コピー完了！';
}

// Path: compression
class _StringsCompressionJa extends StringsCompressionEn {
	_StringsCompressionJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => '圧縮プロンプト生成';
	@override String get dialogDescription => '他のAIに会話コンテキストを引き継ぐための圧縮プロンプトを生成します';
	@override String get level => '圧縮レベル';
	@override String get levelMinimal => '最小';
	@override String get levelBalanced => 'バランス';
	@override String get levelAggressive => '積極的';
	@override String get format => '形式';
	@override String get preview => 'プレビュー';
	@override String get originalTokens => '元のトークン数';
	@override String get compressedTokens => '圧縮後';
	@override String get compressionRatio => '圧縮率';
	@override String get reductionRate => '削減率';
	@override String characterCount({required Object count}) => '${count}文字';
}

// Path: today
class _StringsTodayJa extends StringsTodayEn {
	_StringsTodayJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => 'おはようございます';
	@override String get greetingAfternoon => 'こんにちは';
	@override String get greetingEvening => 'こんばんは';
	@override String get totalMemos => '総メモ数';
	@override String get todaysMemos => '今日のメモ';
	@override String get pinned => 'ピン留め';
	@override String get flashbackTitle => '今日のフラッシュバック';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件の復習カードが待っています',
		other: '${count}件の復習カードが待っています',
	);
	@override String get recentActivity => '最近のアクティビティ';
}

// Path: time
class _StringsTimeJa extends StringsTimeEn {
	_StringsTimeJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get justNow => 'たった今';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}分前',
		other: '${count}分前',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}時間前',
		other: '${count}時間前',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}日前',
		other: '${count}日前',
	);
}

// Path: sort
class _StringsSortJa extends StringsSortEn {
	_StringsSortJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => '更新日（新しい順）';
	@override String get updatedAsc => '更新日（古い順）';
	@override String get createdDesc => '作成日（新しい順）';
	@override String get createdAsc => '作成日（古い順）';
	@override String get messageCountDesc => 'メッセージ数（多い順）';
	@override String get messageCountAsc => 'メッセージ数（少ない順）';
	@override String get titleAsc => 'タイトル（A-Z）';
	@override String get titleDesc => 'タイトル（Z-A）';
}

// Path: filter
class _StringsFilterJa extends StringsFilterEn {
	_StringsFilterJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get active => 'アクティブ';
	@override String get archived => 'アーカイブ';
	@override String get all => 'すべて';
	@override String get allSources => 'すべてのソース';
	@override String get allTime => 'すべての期間';
	@override String get today => '今日';
	@override String get thisWeek => '今週';
	@override String get thisMonth => '今月';
	@override String get last3Months => '過去3ヶ月';
}

// Path: banner
class _StringsBannerJa extends StringsBannerEn {
	_StringsBannerJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 今日のフラッシュバック';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件',
		other: '${count}件',
	);
}

// Path: import
class _StringsImportJa extends StringsImportEn {
	_StringsImportJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get title => 'ファイルをインポート';
	@override String get supportedFormats => '対応フォーマット';
	@override String get synapseFormat => 'Synapse形式';
	@override String get synapseFormatDesc => 'Synapseからエクスポートしたバックアップファイル';
	@override String get markdownText => 'Markdown / テキスト';
	@override String get markdownTextDesc => '会話形式のMarkdownまたはテキストファイル';
	@override String get importFromClaude => 'Claude からインポート';
	@override String get claudeBrowserInstructions => '【ブラウザ版】claude.ai → 設定 → プライバシー → データのエクスポート';
	@override String get claudeDesktopInstructions => '【デスクトップ版】左上☰ → ファイル → 設定 → プライバシー → データのエクスポート';
	@override String get selectConversationsJson => 'conversations.json を選択';
	@override String get claudeExportFile => 'Claudeからエクスポートしたファイル';
	@override String get importFromChatGPT => 'ChatGPT からインポート';
	@override String get chatgptInstructions1 => '1. chatgpt.com → 左上の自分の名前 → 設定';
	@override String get chatgptInstructions2 => '2. データコントロール → データをエクスポート';
	@override String get chatgptInstructions3 => '3. メールで届くZIPを解凍して conversations.json を選択';
	@override String get chatgptExportFile => 'ChatGPTからエクスポートしたファイル';
	@override String get otherFiles => 'その他のファイル';
	@override String get jsonMarkdownText => 'JSON, Markdown, テキストファイル';
	@override String get importing => 'インポート中...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}個のファイルを処理中...',
		other: '${count}個のファイルを処理中...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件のメモを保存中...',
		other: '${count}件のメモを保存中...',
	);
	@override String get importResults => 'インポート結果';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件のメモ',
		other: '${count}件のメモ',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件のファイルでエラーが発生しました',
		other: '${count}件のファイルでエラーが発生しました',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件のメモをインポート',
		other: '${count}件のメモをインポート',
	);
	@override String get couldNotReadFile => 'ファイルを読み取れませんでした';
	@override String get parseFailed => 'パースに失敗しました';
	@override String get error => 'エラー';
	@override String get importFailed => 'インポートに失敗しました';
	@override String get parsingClaude => 'Claude データを解析中...';
	@override String get parsingChatGPT => 'ChatGPT データを解析中...';
	@override String get formatSynapse => 'Synapse形式';
	@override String get formatClaude => 'Claude形式';
	@override String get formatChatGPT => 'ChatGPT形式';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => 'テキスト';
	@override String get formatUnknown => '不明';
}

// Path: webSettings
class _StringsWebSettingsJa extends StringsWebSettingsEn {
	_StringsWebSettingsJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Google Drive同期';
	@override String loggedInAs({required Object email}) => '${email}でログイン中';
	@override String get notConnected => '未接続';
	@override String get checking => '確認中...';
	@override String get logout => 'ログアウト';
	@override String get autoSync => '自動同期';
	@override String get autoSyncDesc => '変更時に自動的に同期';
	@override String get syncNow => '今すぐ同期';
	@override String get manualSync => '手動で同期を実行';
	@override String get lastSync => '最終同期';
	@override String lastSyncTime({required Object time}) => '最終同期: ${time}';
	@override String get syncComplete => '同期が完了しました';
	@override String get syncError => '同期エラー';
	@override String get syncing => '同期中';
	@override String get justNow => 'たった今';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}分前',
		other: '${count}分前',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}時間前',
		other: '${count}時間前',
	);
	@override String get dataManagement => 'データ';
	@override String get exportData => 'データエクスポート';
	@override String get exportDataDesc => 'すべてのメモをJSONでエクスポート';
	@override String get deleteAllData => 'すべてのデータを削除';
	@override String get deleteAllDataTitle => 'すべてのデータを削除';
	@override String get deleteAllDataDesc => 'この操作は取り消せません';
	@override String get deleteAllDataConfirm => 'この操作は取り消せません。本当にすべてのデータを削除しますか？';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件のメモをエクスポートしました',
		other: '${count}件のメモをエクスポートしました',
	);
	@override String exportFailed({required Object error}) => 'エクスポートに失敗しました: ${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件のメモを削除しました',
		other: '${count}件のメモを削除しました',
	);
	@override String deleteFailed({required Object error}) => '削除に失敗しました: ${error}';
	@override String get appInfo => 'アプリ情報';
	@override String get version => 'バージョン';
	@override String get privacyPolicy => 'プライバシーポリシー';
	@override String get privacyPolicyDesc => '個人情報の取り扱いについて';
	@override String get termsOfService => '利用規約';
	@override String get openSourceLicenses => 'オープンソースライセンス';
	@override String get viewLogs => 'ログを表示';
	@override String get viewLogsDesc => 'アプリの動作ログを確認';
	@override String get github => 'GitHub';
	@override String get logViewer => 'ログビューア';
	@override String get refresh => '更新';
	@override String get clearLogs => 'ログをクリア';
	@override String get logsCleared => 'ログをクリアしました';
	@override String get level => 'レベル';
	@override String get levelAll => 'すべて';
	@override String get category => 'カテゴリ';
	@override String get categoryAll => 'すべて';
	@override String get searchPlaceholder => '検索...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件',
		other: '${count}件',
	);
	@override String get noLogs => 'ログがありません';
	@override String get message => 'メッセージ';
	@override String get data => 'データ';
	@override String get errorLabel => 'エラー';
	@override String get systemMode => 'システム設定に従う';
	@override String get lightMode => 'ライトモード';
	@override String get darkMode => 'ダークモード';
	@override String dateFormat({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportJa extends StringsSettingsImportEn {
	_StringsSettingsImportJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get title => 'インポート';
	@override String get claudeImport => 'Claude インポート';
	@override String get chatgptImport => 'ChatGPT インポート';
	@override String get importedMemos => 'インポート済みメモ';
	@override String get selectFileToImport => 'ファイルを選択してインポート';
	@override String get importing => 'インポート中...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count,
		one: '${count}件インポート完了',
		other: '${count}件インポート完了',
	);
	@override String get noChanges => '変更なし';
	@override String get importFailed => 'インポート失敗';
	@override String get importFromClaude => 'Claude からチャット履歴をインポート';
	@override String get claudeInstructions => '【ブラウザ版】claude.ai → 設定 → プライバシー → データのエクスポート\n【デスクトップ版】左上☰ → ファイル → 設定、または左下アカウント → 設定';
	@override String get openSettingsInBrowser => 'ブラウザで設定を開く';
	@override String get selectClaudeExportFile => 'Claude のエクスポートファイルを選択';
}

// Path: settings.sync
class _StringsSettingsSyncJa extends StringsSettingsSyncEn {
	_StringsSettingsSyncJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get title => '同期';
	@override String get googleDriveSync => 'Google Drive 同期';
	@override String get autoSync => '自動同期';
	@override String get lastSync => '最終同期';
	@override String get syncNow => '今すぐ同期';
}

// Path: settings.advanced
class _StringsSettingsAdvancedJa extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get title => '詳細設定';
	@override String get autoStart => 'ログイン時に起動';
	@override String get minimizeToTray => 'トレイに最小化';
	@override String get notifications => '通知';
}

// Path: settings.about
class _StringsSettingsAboutJa extends StringsSettingsAboutEn {
	_StringsSettingsAboutJa._(StringsJa root) : this._root = root, super.internal(root);

	final StringsJa _root; // ignore: unused_field

	// Translations
	@override String get title => 'このアプリについて';
	@override String get version => 'バージョン';
	@override String get privacy => 'プライバシーポリシー';
	@override String get terms => '利用規約';
	@override String get licenses => 'オープンソースライセンス';
}

/// The flat map containing all translations for locale <ja>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsJa {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'AI会話を整理整頓',
			'app.description' => 'AIとの会話を自動収集・整理し、スマートに管理できるツールです。',
			'common.ok' => 'OK',
			'common.cancel' => 'キャンセル',
			'common.save' => '保存',
			'common.delete' => '削除',
			'common.edit' => '編集',
			'common.close' => '閉じる',
			'common.copy' => 'コピー',
			'common.share' => '共有',
			'common.search' => '検索',
			'common.settings' => '設定',
			'common.loading' => '読み込み中...',
			'common.error' => 'エラー',
			'common.retry' => '再試行',
			'common.today' => '今日',
			'common.yesterday' => '昨日',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件のメッセージ', other: '${count}件のメッセージ', ), 
			'emptyState.noResults' => '結果が見つかりません',
			'emptyState.error' => 'エラーが発生しました',
			'emptyState.noMemos' => 'メモがありません',
			'emptyState.noMemosDescription' => 'AIとの会話を始めると、ここにメモが表示されます。',
			'emptyState.startConversation' => '会話を始める',
			'memoCard.pinned' => 'ピン留め済み',
			'memoCard.aiSummary' => 'AI Summary',
			'memoCard.summarized' => 'AI要約済み',
			'memoCard.doubleTapHint' => 'ダブルタップで開く',
			'flashback.forgot' => '忘れた',
			'flashback.hard' => '難しい',
			'flashback.remember' => '覚えてる',
			'flashback.easy' => '簡単',
			'flashback.skip' => 'スキップ',
			'flashback.seen' => '見た',
			'flashback.completed' => '🎉 今日のフラッシュバックは完了！',
			'flashback.seeYouTomorrow' => 'また明日お会いしましょう',
			'flashback.review' => '復習',
			'flashback.rediscovery' => '再発見',
			'flashback.timeCapsule' => 'タイムカプセル',
			'flashback.related' => '関連',
			'settings.title' => '設定',
			'settings.appearance' => '外観',
			'settings.theme' => 'テーマ',
			'settings.themeSystem' => 'システム',
			'settings.themeLight' => 'ライト',
			'settings.themeDark' => 'ダーク',
			'settings.language' => '言語',
			'settings.languageSystem' => 'システム',
			'settings.import.title' => 'インポート',
			'settings.import.claudeImport' => 'Claude インポート',
			'settings.import.chatgptImport' => 'ChatGPT インポート',
			'settings.import.importedMemos' => 'インポート済みメモ',
			'settings.import.selectFileToImport' => 'ファイルを選択してインポート',
			'settings.import.importing' => 'インポート中...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件インポート完了', other: '${count}件インポート完了', ), 
			'settings.import.noChanges' => '変更なし',
			'settings.import.importFailed' => 'インポート失敗',
			'settings.import.importFromClaude' => 'Claude からチャット履歴をインポート',
			'settings.import.claudeInstructions' => '【ブラウザ版】claude.ai → 設定 → プライバシー → データのエクスポート\n【デスクトップ版】左上☰ → ファイル → 設定、または左下アカウント → 設定',
			'settings.import.openSettingsInBrowser' => 'ブラウザで設定を開く',
			'settings.import.selectClaudeExportFile' => 'Claude のエクスポートファイルを選択',
			'settings.sync.title' => '同期',
			'settings.sync.googleDriveSync' => 'Google Drive 同期',
			'settings.sync.autoSync' => '自動同期',
			'settings.sync.lastSync' => '最終同期',
			'settings.sync.syncNow' => '今すぐ同期',
			'settings.advanced.title' => '詳細設定',
			'settings.advanced.autoStart' => 'ログイン時に起動',
			'settings.advanced.minimizeToTray' => 'トレイに最小化',
			'settings.advanced.notifications' => '通知',
			'settings.about.title' => 'このアプリについて',
			'settings.about.version' => 'バージョン',
			'settings.about.privacy' => 'プライバシーポリシー',
			'settings.about.terms' => '利用規約',
			'settings.about.licenses' => 'オープンソースライセンス',
			'memoDetail.copiedToClipboard' => '会話をクリップボードにコピーしました',
			'memoDetail.copyConversation' => '会話をコピー',
			'memoDetail.originalContent' => '元のコンテンツ',
			'memoDetail.preview' => 'プレビュー',
			'memoDetail.characters' => ({required Object count}) => '${count}文字',
			'notifications.newMemoAdded' => '新しいメモが追加されました',
			'notifications.syncComplete' => '同期完了',
			'notifications.syncFailed' => '同期失敗',
			'a11y.pinButton' => 'ピン留め',
			'a11y.unpinButton' => 'ピン留め解除',
			'a11y.moreOptions' => 'その他のオプション',
			'a11y.closeDialog' => 'ダイアログを閉じる',
			'a11y.searchMemos' => 'メモを検索',
			'a11y.searchHint' => 'キーワードを入力してメモを検索します',
			'a11y.clearSearch' => '検索をクリア',
			'navigation.today' => '今日',
			'navigation.all' => 'すべて',
			'navigation.flashback' => 'フラッシュバック',
			'navigation.discover' => '発見',
			'navigation.settings' => '設定',
			'actions.import' => 'インポート',
			'actions.close' => '閉じる',
			'actions.copyToClipboard' => 'クリップボードにコピー',
			'actions.copied' => 'コピー完了！',
			'compression.dialogTitle' => '圧縮プロンプト生成',
			'compression.dialogDescription' => '他のAIに会話コンテキストを引き継ぐための圧縮プロンプトを生成します',
			'compression.level' => '圧縮レベル',
			'compression.levelMinimal' => '最小',
			'compression.levelBalanced' => 'バランス',
			'compression.levelAggressive' => '積極的',
			'compression.format' => '形式',
			'compression.preview' => 'プレビュー',
			'compression.originalTokens' => '元のトークン数',
			'compression.compressedTokens' => '圧縮後',
			'compression.compressionRatio' => '圧縮率',
			'compression.reductionRate' => '削減率',
			'compression.characterCount' => ({required Object count}) => '${count}文字',
			'today.greetingMorning' => 'おはようございます',
			'today.greetingAfternoon' => 'こんにちは',
			'today.greetingEvening' => 'こんばんは',
			'today.totalMemos' => '総メモ数',
			'today.todaysMemos' => '今日のメモ',
			'today.pinned' => 'ピン留め',
			'today.flashbackTitle' => '今日のフラッシュバック',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件の復習カードが待っています', other: '${count}件の復習カードが待っています', ), 
			'today.recentActivity' => '最近のアクティビティ',
			'time.justNow' => 'たった今',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}分前', other: '${count}分前', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}時間前', other: '${count}時間前', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}日前', other: '${count}日前', ), 
			'sort.updatedDesc' => '更新日（新しい順）',
			'sort.updatedAsc' => '更新日（古い順）',
			'sort.createdDesc' => '作成日（新しい順）',
			'sort.createdAsc' => '作成日（古い順）',
			'sort.messageCountDesc' => 'メッセージ数（多い順）',
			'sort.messageCountAsc' => 'メッセージ数（少ない順）',
			'sort.titleAsc' => 'タイトル（A-Z）',
			'sort.titleDesc' => 'タイトル（Z-A）',
			'filter.active' => 'アクティブ',
			'filter.archived' => 'アーカイブ',
			'filter.all' => 'すべて',
			'filter.allSources' => 'すべてのソース',
			'filter.allTime' => 'すべての期間',
			'filter.today' => '今日',
			'filter.thisWeek' => '今週',
			'filter.thisMonth' => '今月',
			'filter.last3Months' => '過去3ヶ月',
			'banner.todayFlashback' => '🎯 今日のフラッシュバック',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件', other: '${count}件', ), 
			'import.title' => 'ファイルをインポート',
			'import.supportedFormats' => '対応フォーマット',
			'import.synapseFormat' => 'Synapse形式',
			'import.synapseFormatDesc' => 'Synapseからエクスポートしたバックアップファイル',
			'import.markdownText' => 'Markdown / テキスト',
			'import.markdownTextDesc' => '会話形式のMarkdownまたはテキストファイル',
			'import.importFromClaude' => 'Claude からインポート',
			'import.claudeBrowserInstructions' => '【ブラウザ版】claude.ai → 設定 → プライバシー → データのエクスポート',
			'import.claudeDesktopInstructions' => '【デスクトップ版】左上☰ → ファイル → 設定 → プライバシー → データのエクスポート',
			'import.selectConversationsJson' => 'conversations.json を選択',
			'import.claudeExportFile' => 'Claudeからエクスポートしたファイル',
			'import.importFromChatGPT' => 'ChatGPT からインポート',
			'import.chatgptInstructions1' => '1. chatgpt.com → 左上の自分の名前 → 設定',
			'import.chatgptInstructions2' => '2. データコントロール → データをエクスポート',
			'import.chatgptInstructions3' => '3. メールで届くZIPを解凍して conversations.json を選択',
			'import.chatgptExportFile' => 'ChatGPTからエクスポートしたファイル',
			'import.otherFiles' => 'その他のファイル',
			'import.jsonMarkdownText' => 'JSON, Markdown, テキストファイル',
			'import.importing' => 'インポート中...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}個のファイルを処理中...', other: '${count}個のファイルを処理中...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件のメモを保存中...', other: '${count}件のメモを保存中...', ), 
			'import.importResults' => 'インポート結果',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件のメモ', other: '${count}件のメモ', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件のファイルでエラーが発生しました', other: '${count}件のファイルでエラーが発生しました', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件のメモをインポート', other: '${count}件のメモをインポート', ), 
			'import.couldNotReadFile' => 'ファイルを読み取れませんでした',
			'import.parseFailed' => 'パースに失敗しました',
			'import.error' => 'エラー',
			'import.importFailed' => 'インポートに失敗しました',
			'import.parsingClaude' => 'Claude データを解析中...',
			'import.parsingChatGPT' => 'ChatGPT データを解析中...',
			'import.formatSynapse' => 'Synapse形式',
			'import.formatClaude' => 'Claude形式',
			'import.formatChatGPT' => 'ChatGPT形式',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => 'テキスト',
			'import.formatUnknown' => '不明',
			'webSettings.googleDriveSync' => 'Google Drive同期',
			'webSettings.loggedInAs' => ({required Object email}) => '${email}でログイン中',
			'webSettings.notConnected' => '未接続',
			'webSettings.checking' => '確認中...',
			'webSettings.logout' => 'ログアウト',
			'webSettings.autoSync' => '自動同期',
			'webSettings.autoSyncDesc' => '変更時に自動的に同期',
			'webSettings.syncNow' => '今すぐ同期',
			'webSettings.manualSync' => '手動で同期を実行',
			'webSettings.lastSync' => '最終同期',
			'webSettings.lastSyncTime' => ({required Object time}) => '最終同期: ${time}',
			'webSettings.syncComplete' => '同期が完了しました',
			'webSettings.syncError' => '同期エラー',
			'webSettings.syncing' => '同期中',
			'webSettings.justNow' => 'たった今',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}分前', other: '${count}分前', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}時間前', other: '${count}時間前', ), 
			'webSettings.dataManagement' => 'データ',
			'webSettings.exportData' => 'データエクスポート',
			'webSettings.exportDataDesc' => 'すべてのメモをJSONでエクスポート',
			'webSettings.deleteAllData' => 'すべてのデータを削除',
			'webSettings.deleteAllDataTitle' => 'すべてのデータを削除',
			'webSettings.deleteAllDataDesc' => 'この操作は取り消せません',
			'webSettings.deleteAllDataConfirm' => 'この操作は取り消せません。本当にすべてのデータを削除しますか？',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件のメモをエクスポートしました', other: '${count}件のメモをエクスポートしました', ), 
			'webSettings.exportFailed' => ({required Object error}) => 'エクスポートに失敗しました: ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件のメモを削除しました', other: '${count}件のメモを削除しました', ), 
			'webSettings.deleteFailed' => ({required Object error}) => '削除に失敗しました: ${error}',
			'webSettings.appInfo' => 'アプリ情報',
			'webSettings.version' => 'バージョン',
			'webSettings.privacyPolicy' => 'プライバシーポリシー',
			'webSettings.privacyPolicyDesc' => '個人情報の取り扱いについて',
			'webSettings.termsOfService' => '利用規約',
			'webSettings.openSourceLicenses' => 'オープンソースライセンス',
			'webSettings.viewLogs' => 'ログを表示',
			'webSettings.viewLogsDesc' => 'アプリの動作ログを確認',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => 'ログビューア',
			'webSettings.refresh' => '更新',
			'webSettings.clearLogs' => 'ログをクリア',
			'webSettings.logsCleared' => 'ログをクリアしました',
			'webSettings.level' => 'レベル',
			'webSettings.levelAll' => 'すべて',
			'webSettings.category' => 'カテゴリ',
			'webSettings.categoryAll' => 'すべて',
			'webSettings.searchPlaceholder' => '検索...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(count, one: '${count}件', other: '${count}件', ), 
			'webSettings.noLogs' => 'ログがありません',
			'webSettings.message' => 'メッセージ',
			'webSettings.data' => 'データ',
			'webSettings.errorLabel' => 'エラー',
			'webSettings.systemMode' => 'システム設定に従う',
			'webSettings.lightMode' => 'ライトモード',
			'webSettings.darkMode' => 'ダークモード',
			'webSettings.dateFormat' => ({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}',
			_ => null,
		};
	}
}
