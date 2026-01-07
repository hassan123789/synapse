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
class StringsRu extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsRu({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ru,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ru>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsRu _root = this; // ignore: unused_field

	@override 
	StringsRu $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsRu(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppRu app = _StringsAppRu._(_root);
	@override late final _StringsCommonRu common = _StringsCommonRu._(_root);
	@override late final _StringsEmptyStateRu emptyState = _StringsEmptyStateRu._(_root);
	@override late final _StringsMemoCardRu memoCard = _StringsMemoCardRu._(_root);
	@override late final _StringsFlashbackRu flashback = _StringsFlashbackRu._(_root);
	@override late final _StringsSettingsRu settings = _StringsSettingsRu._(_root);
	@override late final _StringsMemoDetailRu memoDetail = _StringsMemoDetailRu._(_root);
	@override late final _StringsNotificationsRu notifications = _StringsNotificationsRu._(_root);
	@override late final _StringsA11yRu a11y = _StringsA11yRu._(_root);
	@override late final _StringsNavigationRu navigation = _StringsNavigationRu._(_root);
	@override late final _StringsActionsRu actions = _StringsActionsRu._(_root);
	@override late final _StringsCompressionRu compression = _StringsCompressionRu._(_root);
	@override late final _StringsTodayRu today = _StringsTodayRu._(_root);
	@override late final _StringsTimeRu time = _StringsTimeRu._(_root);
	@override late final _StringsSortRu sort = _StringsSortRu._(_root);
	@override late final _StringsFilterRu filter = _StringsFilterRu._(_root);
	@override late final _StringsBannerRu banner = _StringsBannerRu._(_root);
	@override late final _StringsImportRu import = _StringsImportRu._(_root);
	@override late final _StringsWebSettingsRu webSettings = _StringsWebSettingsRu._(_root);
}

// Path: app
class _StringsAppRu extends StringsAppEn {
	_StringsAppRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'ИИ-разговоры, организованные';
	@override String get description => 'Умно управляйте вашими разговорами с ИИ с помощью функций автоматического сбора, организации и повторения.';
}

// Path: common
class _StringsCommonRu extends StringsCommonEn {
	_StringsCommonRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get ok => 'ОК';
	@override String get cancel => 'Отмена';
	@override String get save => 'Сохранить';
	@override String get delete => 'Удалить';
	@override String get edit => 'Редактировать';
	@override String get close => 'Закрыть';
	@override String get copy => 'Копировать';
	@override String get share => 'Поделиться';
	@override String get search => 'Поиск';
	@override String get settings => 'Настройки';
	@override String get loading => 'Загрузка...';
	@override String get error => 'Ошибка';
	@override String get retry => 'Повторить';
	@override String get today => 'Сегодня';
	@override String get yesterday => 'Вчера';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} сообщение',
		few: '${count} сообщения',
		many: '${count} сообщений',
		other: '${count} сообщений',
	);
}

// Path: emptyState
class _StringsEmptyStateRu extends StringsEmptyStateEn {
	_StringsEmptyStateRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get noResults => 'Результаты не найдены';
	@override String get error => 'Произошла ошибка';
	@override String get noMemos => 'Пока нет заметок';
	@override String get noMemosDescription => 'Начните разговор с ИИ, и ваши заметки появятся здесь.';
	@override String get startConversation => 'Начать разговор';
}

// Path: memoCard
class _StringsMemoCardRu extends StringsMemoCardEn {
	_StringsMemoCardRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get pinned => 'Закреплено';
	@override String get aiSummary => 'Краткое изложение ИИ';
	@override String get summarized => 'Резюмировано ИИ';
	@override String get doubleTapHint => 'Дважды нажмите, чтобы открыть';
}

// Path: flashback
class _StringsFlashbackRu extends StringsFlashbackEn {
	_StringsFlashbackRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get forgot => 'Забыл';
	@override String get hard => 'Сложно';
	@override String get remember => 'Помню';
	@override String get easy => 'Легко';
	@override String get skip => 'Пропустить';
	@override String get seen => 'Просмотрено';
	@override String get completed => '🎉 Сегодняшнее повторение завершено!';
	@override String get seeYouTomorrow => 'До завтра';
	@override String get review => 'Повторить';
	@override String get rediscovery => 'Переоткрытие';
	@override String get timeCapsule => 'Капсула времени';
	@override String get related => 'Связанное';
}

// Path: settings
class _StringsSettingsRu extends StringsSettingsEn {
	_StringsSettingsRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Настройки';
	@override String get appearance => 'Внешний вид';
	@override String get theme => 'Тема';
	@override String get themeSystem => 'Система';
	@override String get themeLight => 'Светлая';
	@override String get themeDark => 'Тёмная';
	@override String get language => 'Язык';
	@override String get languageSystem => 'Система';
	@override late final _StringsSettingsImportRu import = _StringsSettingsImportRu._(_root);
	@override late final _StringsSettingsSyncRu sync = _StringsSettingsSyncRu._(_root);
	@override late final _StringsSettingsAdvancedRu advanced = _StringsSettingsAdvancedRu._(_root);
	@override late final _StringsSettingsAboutRu about = _StringsSettingsAboutRu._(_root);
}

// Path: memoDetail
class _StringsMemoDetailRu extends StringsMemoDetailEn {
	_StringsMemoDetailRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => 'Разговор скопирован в буфер обмена';
	@override String get copyConversation => 'Копировать разговор';
	@override String get originalContent => 'Оригинальное содержимое';
	@override String get preview => 'Предпросмотр';
	@override String characters({required Object count}) => '${count} символов';
}

// Path: notifications
class _StringsNotificationsRu extends StringsNotificationsEn {
	_StringsNotificationsRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => 'Добавлена новая заметка';
	@override String get syncComplete => 'Синхронизация завершена';
	@override String get syncFailed => 'Ошибка синхронизации';
}

// Path: a11y
class _StringsA11yRu extends StringsA11yEn {
	_StringsA11yRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get pinButton => 'Закрепить';
	@override String get unpinButton => 'Открепить';
	@override String get moreOptions => 'Другие опции';
	@override String get closeDialog => 'Закрыть диалог';
	@override String get searchMemos => 'Искать заметки';
	@override String get searchHint => 'Введите ключевые слова для поиска заметок';
	@override String get clearSearch => 'Очистить поиск';
}

// Path: navigation
class _StringsNavigationRu extends StringsNavigationEn {
	_StringsNavigationRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get today => 'Сегодня';
	@override String get all => 'Все';
	@override String get flashback => 'Повторение';
	@override String get discover => 'Открыть';
	@override String get settings => 'Настройки';
}

// Path: actions
class _StringsActionsRu extends StringsActionsEn {
	_StringsActionsRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get import => 'Импорт';
	@override String get close => 'Закрыть';
	@override String get copyToClipboard => 'Копировать в буфер обмена';
	@override String get copied => 'Скопировано!';
}

// Path: compression
class _StringsCompressionRu extends StringsCompressionEn {
	_StringsCompressionRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => 'Создать сжатый промпт';
	@override String get dialogDescription => 'Создайте сжатый промпт для передачи контекста разговора другому ИИ';
	@override String get level => 'Уровень сжатия';
	@override String get levelMinimal => 'Минимальный';
	@override String get levelBalanced => 'Сбалансированный';
	@override String get levelAggressive => 'Агрессивный';
	@override String get format => 'Формат';
	@override String get preview => 'Предпросмотр';
	@override String get originalTokens => 'Исходные токены';
	@override String get compressedTokens => 'Сжато';
	@override String get compressionRatio => 'Коэффициент сжатия';
	@override String get reductionRate => 'Сокращение';
	@override String characterCount({required Object count}) => '${count} символов';
}

// Path: today
class _StringsTodayRu extends StringsTodayEn {
	_StringsTodayRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => 'Доброе утро';
	@override String get greetingAfternoon => 'Добрый день';
	@override String get greetingEvening => 'Добрый вечер';
	@override String get totalMemos => 'Всего заметок';
	@override String get todaysMemos => 'Заметки за сегодня';
	@override String get pinned => 'Закреплено';
	@override String get flashbackTitle => 'Повторение на сегодня';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} карточка для повторения ожидает',
		few: '${count} карточки для повторения ожидают',
		many: '${count} карточек для повторения ожидают',
		other: '${count} карточек для повторения ожидают',
	);
	@override String get recentActivity => 'Недавняя активность';
}

// Path: time
class _StringsTimeRu extends StringsTimeEn {
	_StringsTimeRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get justNow => 'Только что';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} минуту назад',
		few: '${count} минуты назад',
		many: '${count} минут назад',
		other: '${count} минут назад',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} час назад',
		few: '${count} часа назад',
		many: '${count} часов назад',
		other: '${count} часов назад',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} день назад',
		few: '${count} дня назад',
		many: '${count} дней назад',
		other: '${count} дней назад',
	);
}

// Path: sort
class _StringsSortRu extends StringsSortEn {
	_StringsSortRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => 'Обновлено (Новые)';
	@override String get updatedAsc => 'Обновлено (Старые)';
	@override String get createdDesc => 'Создано (Новые)';
	@override String get createdAsc => 'Создано (Старые)';
	@override String get messageCountDesc => 'Сообщения (Больше)';
	@override String get messageCountAsc => 'Сообщения (Меньше)';
	@override String get titleAsc => 'Заголовок (А-Я)';
	@override String get titleDesc => 'Заголовок (Я-А)';
}

// Path: filter
class _StringsFilterRu extends StringsFilterEn {
	_StringsFilterRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get active => 'Активные';
	@override String get archived => 'Архивные';
	@override String get all => 'Все';
	@override String get allSources => 'Все источники';
	@override String get allTime => 'Всё время';
	@override String get today => 'Сегодня';
	@override String get thisWeek => 'На этой неделе';
	@override String get thisMonth => 'В этом месяце';
	@override String get last3Months => 'Последние 3 месяца';
}

// Path: banner
class _StringsBannerRu extends StringsBannerEn {
	_StringsBannerRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 Сегодняшнее повторение';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} элемент',
		few: '${count} элемента',
		many: '${count} элементов',
		other: '${count} элементов',
	);
}

// Path: import
class _StringsImportRu extends StringsImportEn {
	_StringsImportRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Импорт файлов';
	@override String get supportedFormats => 'Поддерживаемые форматы';
	@override String get synapseFormat => 'Формат Synapse';
	@override String get synapseFormatDesc => 'Резервный файл, экспортированный из Synapse';
	@override String get markdownText => 'Markdown / Текст';
	@override String get markdownTextDesc => 'Markdown или текстовый файл в формате разговора';
	@override String get importFromClaude => 'Импорт из Claude';
	@override String get claudeBrowserInstructions => '[Браузер] claude.ai → Настройки → Конфиденциальность → Экспорт данных';
	@override String get claudeDesktopInstructions => '[Десктоп] Вверху слева ☰ → Файл → Настройки → Конфиденциальность → Экспорт данных';
	@override String get selectConversationsJson => 'Выбрать conversations.json';
	@override String get claudeExportFile => 'Файл, экспортированный из Claude';
	@override String get importFromChatGPT => 'Импорт из ChatGPT';
	@override String get chatgptInstructions1 => '1. chatgpt.com → Вверху слева ваше имя → Настройки';
	@override String get chatgptInstructions2 => '2. Управление данными → Экспорт данных';
	@override String get chatgptInstructions3 => '3. Распакуйте ZIP из письма и выберите conversations.json';
	@override String get chatgptExportFile => 'Файл, экспортированный из ChatGPT';
	@override String get otherFiles => 'Другие файлы';
	@override String get jsonMarkdownText => 'Файлы JSON, Markdown, Текст';
	@override String get importing => 'Импорт...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: 'Обработка ${count} файла...',
		few: 'Обработка ${count} файлов...',
		many: 'Обработка ${count} файлов...',
		other: 'Обработка ${count} файлов...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: 'Сохранение ${count} заметки...',
		few: 'Сохранение ${count} заметок...',
		many: 'Сохранение ${count} заметок...',
		other: 'Сохранение ${count} заметок...',
	);
	@override String get importResults => 'Результаты импорта';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} заметка',
		few: '${count} заметки',
		many: '${count} заметок',
		other: '${count} заметок',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} файл с ошибками',
		few: '${count} файла с ошибками',
		many: '${count} файлов с ошибками',
		other: '${count} файлов с ошибками',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} заметка импортирована',
		few: '${count} заметки импортированы',
		many: '${count} заметок импортировано',
		other: '${count} заметок импортировано',
	);
	@override String get couldNotReadFile => 'Не удалось прочитать файл';
	@override String get parseFailed => 'Ошибка анализа';
	@override String get error => 'Ошибка';
	@override String get importFailed => 'Ошибка импорта';
	@override String get parsingClaude => 'Анализ данных Claude...';
	@override String get parsingChatGPT => 'Анализ данных ChatGPT...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => 'Текст';
	@override String get formatUnknown => 'Неизвестно';
}

// Path: webSettings
class _StringsWebSettingsRu extends StringsWebSettingsEn {
	_StringsWebSettingsRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Синхронизация с Google Диском';
	@override String loggedInAs({required Object email}) => 'Вход выполнен как ${email}';
	@override String get notConnected => 'Не подключено';
	@override String get checking => 'Проверка...';
	@override String get logout => 'Выход';
	@override String get autoSync => 'Автоматическая синхронизация';
	@override String get autoSyncDesc => 'Автоматически синхронизировать при изменениях';
	@override String get syncNow => 'Синхронизировать сейчас';
	@override String get manualSync => 'Запустить синхронизацию вручную';
	@override String get lastSync => 'Последняя синхронизация';
	@override String lastSyncTime({required Object time}) => 'Последняя синхронизация: ${time}';
	@override String get syncComplete => 'Синхронизация завершена';
	@override String get syncError => 'Ошибка синхронизации';
	@override String get syncing => 'Синхронизация...';
	@override String get justNow => 'Только что';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} минуту назад',
		few: '${count} минуты назад',
		many: '${count} минут назад',
		other: '${count} минут назад',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} час назад',
		few: '${count} часа назад',
		many: '${count} часов назад',
		other: '${count} часов назад',
	);
	@override String get dataManagement => 'Данные';
	@override String get exportData => 'Экспорт данных';
	@override String get exportDataDesc => 'Экспортировать все заметки в JSON';
	@override String get deleteAllData => 'Удалить все данные';
	@override String get deleteAllDataTitle => 'Удалить все данные';
	@override String get deleteAllDataDesc => 'Это действие нельзя отменить';
	@override String get deleteAllDataConfirm => 'Это действие нельзя отменить. Вы уверены, что хотите удалить все данные?';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} заметка экспортирована',
		few: '${count} заметки экспортированы',
		many: '${count} заметок экспортировано',
		other: '${count} заметок экспортировано',
	);
	@override String exportFailed({required Object error}) => 'Ошибка экспорта: ${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} заметка удалена',
		few: '${count} заметки удалены',
		many: '${count} заметок удалено',
		other: '${count} заметок удалено',
	);
	@override String deleteFailed({required Object error}) => 'Ошибка удаления: ${error}';
	@override String get appInfo => 'О программе';
	@override String get version => 'Версия';
	@override String get privacyPolicy => 'Политика конфиденциальности';
	@override String get privacyPolicyDesc => 'Об обработке персональных данных';
	@override String get termsOfService => 'Условия использования';
	@override String get openSourceLicenses => 'Лицензии открытого ПО';
	@override String get viewLogs => 'Просмотр логов';
	@override String get viewLogsDesc => 'Проверить логи работы приложения';
	@override String get github => 'GitHub';
	@override String get logViewer => 'Просмотр логов';
	@override String get refresh => 'Обновить';
	@override String get clearLogs => 'Очистить логи';
	@override String get logsCleared => 'Логи очищены';
	@override String get level => 'Уровень';
	@override String get levelAll => 'Все';
	@override String get category => 'Категория';
	@override String get categoryAll => 'Все';
	@override String get searchPlaceholder => 'Поиск...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} запись',
		few: '${count} записи',
		many: '${count} записей',
		other: '${count} записей',
	);
	@override String get noLogs => 'Нет логов';
	@override String get message => 'Сообщение';
	@override String get data => 'Данные';
	@override String get errorLabel => 'Ошибка';
	@override String get systemMode => 'По настройкам системы';
	@override String get lightMode => 'Светлый режим';
	@override String get darkMode => 'Тёмный режим';
	@override String dateFormat({required Object day, required Object month, required Object hour, required Object minute}) => '${day}.${month} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportRu extends StringsSettingsImportEn {
	_StringsSettingsImportRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Импорт';
	@override String get claudeImport => 'Импорт из Claude';
	@override String get chatgptImport => 'Импорт из ChatGPT';
	@override String get importedMemos => 'Импортированные заметки';
	@override String get selectFileToImport => 'Выбрать файл для импорта';
	@override String get importing => 'Импорт...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} заметка импортирована',
		few: '${count} заметки импортированы',
		many: '${count} заметок импортировано',
		other: '${count} заметок импортировано',
	);
	@override String get noChanges => 'Без изменений';
	@override String get importFailed => 'Ошибка импорта';
	@override String get importFromClaude => 'Импортировать историю чата из Claude';
	@override String get claudeInstructions => '[Браузер] claude.ai → Настройки → Конфиденциальность → Экспорт данных\n[Десктоп] Вверху слева ☰ → Файл → Настройки, или внизу слева аккаунт → Настройки';
	@override String get openSettingsInBrowser => 'Открыть настройки в браузере';
	@override String get selectClaudeExportFile => 'Выбрать экспортированный файл Claude';
}

// Path: settings.sync
class _StringsSettingsSyncRu extends StringsSettingsSyncEn {
	_StringsSettingsSyncRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Синхронизация';
	@override String get googleDriveSync => 'Синхронизация с Google Диском';
	@override String get autoSync => 'Автоматическая синхронизация';
	@override String get lastSync => 'Последняя синхронизация';
	@override String get syncNow => 'Синхронизировать сейчас';
}

// Path: settings.advanced
class _StringsSettingsAdvancedRu extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Дополнительно';
	@override String get autoStart => 'Запускать при входе';
	@override String get minimizeToTray => 'Сворачивать в трей';
	@override String get notifications => 'Уведомления';
}

// Path: settings.about
class _StringsSettingsAboutRu extends StringsSettingsAboutEn {
	_StringsSettingsAboutRu._(StringsRu root) : this._root = root, super.internal(root);

	final StringsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'О программе';
	@override String get version => 'Версия';
	@override String get privacy => 'Политика конфиденциальности';
	@override String get terms => 'Условия использования';
	@override String get licenses => 'Лицензии открытого ПО';
}

/// The flat map containing all translations for locale <ru>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsRu {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'ИИ-разговоры, организованные',
			'app.description' => 'Умно управляйте вашими разговорами с ИИ с помощью функций автоматического сбора, организации и повторения.',
			'common.ok' => 'ОК',
			'common.cancel' => 'Отмена',
			'common.save' => 'Сохранить',
			'common.delete' => 'Удалить',
			'common.edit' => 'Редактировать',
			'common.close' => 'Закрыть',
			'common.copy' => 'Копировать',
			'common.share' => 'Поделиться',
			'common.search' => 'Поиск',
			'common.settings' => 'Настройки',
			'common.loading' => 'Загрузка...',
			'common.error' => 'Ошибка',
			'common.retry' => 'Повторить',
			'common.today' => 'Сегодня',
			'common.yesterday' => 'Вчера',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} сообщение', few: '${count} сообщения', many: '${count} сообщений', other: '${count} сообщений', ), 
			'emptyState.noResults' => 'Результаты не найдены',
			'emptyState.error' => 'Произошла ошибка',
			'emptyState.noMemos' => 'Пока нет заметок',
			'emptyState.noMemosDescription' => 'Начните разговор с ИИ, и ваши заметки появятся здесь.',
			'emptyState.startConversation' => 'Начать разговор',
			'memoCard.pinned' => 'Закреплено',
			'memoCard.aiSummary' => 'Краткое изложение ИИ',
			'memoCard.summarized' => 'Резюмировано ИИ',
			'memoCard.doubleTapHint' => 'Дважды нажмите, чтобы открыть',
			'flashback.forgot' => 'Забыл',
			'flashback.hard' => 'Сложно',
			'flashback.remember' => 'Помню',
			'flashback.easy' => 'Легко',
			'flashback.skip' => 'Пропустить',
			'flashback.seen' => 'Просмотрено',
			'flashback.completed' => '🎉 Сегодняшнее повторение завершено!',
			'flashback.seeYouTomorrow' => 'До завтра',
			'flashback.review' => 'Повторить',
			'flashback.rediscovery' => 'Переоткрытие',
			'flashback.timeCapsule' => 'Капсула времени',
			'flashback.related' => 'Связанное',
			'settings.title' => 'Настройки',
			'settings.appearance' => 'Внешний вид',
			'settings.theme' => 'Тема',
			'settings.themeSystem' => 'Система',
			'settings.themeLight' => 'Светлая',
			'settings.themeDark' => 'Тёмная',
			'settings.language' => 'Язык',
			'settings.languageSystem' => 'Система',
			'settings.import.title' => 'Импорт',
			'settings.import.claudeImport' => 'Импорт из Claude',
			'settings.import.chatgptImport' => 'Импорт из ChatGPT',
			'settings.import.importedMemos' => 'Импортированные заметки',
			'settings.import.selectFileToImport' => 'Выбрать файл для импорта',
			'settings.import.importing' => 'Импорт...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} заметка импортирована', few: '${count} заметки импортированы', many: '${count} заметок импортировано', other: '${count} заметок импортировано', ), 
			'settings.import.noChanges' => 'Без изменений',
			'settings.import.importFailed' => 'Ошибка импорта',
			'settings.import.importFromClaude' => 'Импортировать историю чата из Claude',
			'settings.import.claudeInstructions' => '[Браузер] claude.ai → Настройки → Конфиденциальность → Экспорт данных\n[Десктоп] Вверху слева ☰ → Файл → Настройки, или внизу слева аккаунт → Настройки',
			'settings.import.openSettingsInBrowser' => 'Открыть настройки в браузере',
			'settings.import.selectClaudeExportFile' => 'Выбрать экспортированный файл Claude',
			'settings.sync.title' => 'Синхронизация',
			'settings.sync.googleDriveSync' => 'Синхронизация с Google Диском',
			'settings.sync.autoSync' => 'Автоматическая синхронизация',
			'settings.sync.lastSync' => 'Последняя синхронизация',
			'settings.sync.syncNow' => 'Синхронизировать сейчас',
			'settings.advanced.title' => 'Дополнительно',
			'settings.advanced.autoStart' => 'Запускать при входе',
			'settings.advanced.minimizeToTray' => 'Сворачивать в трей',
			'settings.advanced.notifications' => 'Уведомления',
			'settings.about.title' => 'О программе',
			'settings.about.version' => 'Версия',
			'settings.about.privacy' => 'Политика конфиденциальности',
			'settings.about.terms' => 'Условия использования',
			'settings.about.licenses' => 'Лицензии открытого ПО',
			'memoDetail.copiedToClipboard' => 'Разговор скопирован в буфер обмена',
			'memoDetail.copyConversation' => 'Копировать разговор',
			'memoDetail.originalContent' => 'Оригинальное содержимое',
			'memoDetail.preview' => 'Предпросмотр',
			'memoDetail.characters' => ({required Object count}) => '${count} символов',
			'notifications.newMemoAdded' => 'Добавлена новая заметка',
			'notifications.syncComplete' => 'Синхронизация завершена',
			'notifications.syncFailed' => 'Ошибка синхронизации',
			'a11y.pinButton' => 'Закрепить',
			'a11y.unpinButton' => 'Открепить',
			'a11y.moreOptions' => 'Другие опции',
			'a11y.closeDialog' => 'Закрыть диалог',
			'a11y.searchMemos' => 'Искать заметки',
			'a11y.searchHint' => 'Введите ключевые слова для поиска заметок',
			'a11y.clearSearch' => 'Очистить поиск',
			'navigation.today' => 'Сегодня',
			'navigation.all' => 'Все',
			'navigation.flashback' => 'Повторение',
			'navigation.discover' => 'Открыть',
			'navigation.settings' => 'Настройки',
			'actions.import' => 'Импорт',
			'actions.close' => 'Закрыть',
			'actions.copyToClipboard' => 'Копировать в буфер обмена',
			'actions.copied' => 'Скопировано!',
			'compression.dialogTitle' => 'Создать сжатый промпт',
			'compression.dialogDescription' => 'Создайте сжатый промпт для передачи контекста разговора другому ИИ',
			'compression.level' => 'Уровень сжатия',
			'compression.levelMinimal' => 'Минимальный',
			'compression.levelBalanced' => 'Сбалансированный',
			'compression.levelAggressive' => 'Агрессивный',
			'compression.format' => 'Формат',
			'compression.preview' => 'Предпросмотр',
			'compression.originalTokens' => 'Исходные токены',
			'compression.compressedTokens' => 'Сжато',
			'compression.compressionRatio' => 'Коэффициент сжатия',
			'compression.reductionRate' => 'Сокращение',
			'compression.characterCount' => ({required Object count}) => '${count} символов',
			'today.greetingMorning' => 'Доброе утро',
			'today.greetingAfternoon' => 'Добрый день',
			'today.greetingEvening' => 'Добрый вечер',
			'today.totalMemos' => 'Всего заметок',
			'today.todaysMemos' => 'Заметки за сегодня',
			'today.pinned' => 'Закреплено',
			'today.flashbackTitle' => 'Повторение на сегодня',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} карточка для повторения ожидает', few: '${count} карточки для повторения ожидают', many: '${count} карточек для повторения ожидают', other: '${count} карточек для повторения ожидают', ), 
			'today.recentActivity' => 'Недавняя активность',
			'time.justNow' => 'Только что',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} минуту назад', few: '${count} минуты назад', many: '${count} минут назад', other: '${count} минут назад', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} час назад', few: '${count} часа назад', many: '${count} часов назад', other: '${count} часов назад', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} день назад', few: '${count} дня назад', many: '${count} дней назад', other: '${count} дней назад', ), 
			'sort.updatedDesc' => 'Обновлено (Новые)',
			'sort.updatedAsc' => 'Обновлено (Старые)',
			'sort.createdDesc' => 'Создано (Новые)',
			'sort.createdAsc' => 'Создано (Старые)',
			'sort.messageCountDesc' => 'Сообщения (Больше)',
			'sort.messageCountAsc' => 'Сообщения (Меньше)',
			'sort.titleAsc' => 'Заголовок (А-Я)',
			'sort.titleDesc' => 'Заголовок (Я-А)',
			'filter.active' => 'Активные',
			'filter.archived' => 'Архивные',
			'filter.all' => 'Все',
			'filter.allSources' => 'Все источники',
			'filter.allTime' => 'Всё время',
			'filter.today' => 'Сегодня',
			'filter.thisWeek' => 'На этой неделе',
			'filter.thisMonth' => 'В этом месяце',
			'filter.last3Months' => 'Последние 3 месяца',
			'banner.todayFlashback' => '🎯 Сегодняшнее повторение',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} элемент', few: '${count} элемента', many: '${count} элементов', other: '${count} элементов', ), 
			'import.title' => 'Импорт файлов',
			'import.supportedFormats' => 'Поддерживаемые форматы',
			'import.synapseFormat' => 'Формат Synapse',
			'import.synapseFormatDesc' => 'Резервный файл, экспортированный из Synapse',
			'import.markdownText' => 'Markdown / Текст',
			'import.markdownTextDesc' => 'Markdown или текстовый файл в формате разговора',
			'import.importFromClaude' => 'Импорт из Claude',
			'import.claudeBrowserInstructions' => '[Браузер] claude.ai → Настройки → Конфиденциальность → Экспорт данных',
			'import.claudeDesktopInstructions' => '[Десктоп] Вверху слева ☰ → Файл → Настройки → Конфиденциальность → Экспорт данных',
			'import.selectConversationsJson' => 'Выбрать conversations.json',
			'import.claudeExportFile' => 'Файл, экспортированный из Claude',
			'import.importFromChatGPT' => 'Импорт из ChatGPT',
			'import.chatgptInstructions1' => '1. chatgpt.com → Вверху слева ваше имя → Настройки',
			'import.chatgptInstructions2' => '2. Управление данными → Экспорт данных',
			'import.chatgptInstructions3' => '3. Распакуйте ZIP из письма и выберите conversations.json',
			'import.chatgptExportFile' => 'Файл, экспортированный из ChatGPT',
			'import.otherFiles' => 'Другие файлы',
			'import.jsonMarkdownText' => 'Файлы JSON, Markdown, Текст',
			'import.importing' => 'Импорт...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: 'Обработка ${count} файла...', few: 'Обработка ${count} файлов...', many: 'Обработка ${count} файлов...', other: 'Обработка ${count} файлов...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: 'Сохранение ${count} заметки...', few: 'Сохранение ${count} заметок...', many: 'Сохранение ${count} заметок...', other: 'Сохранение ${count} заметок...', ), 
			'import.importResults' => 'Результаты импорта',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} заметка', few: '${count} заметки', many: '${count} заметок', other: '${count} заметок', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} файл с ошибками', few: '${count} файла с ошибками', many: '${count} файлов с ошибками', other: '${count} файлов с ошибками', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} заметка импортирована', few: '${count} заметки импортированы', many: '${count} заметок импортировано', other: '${count} заметок импортировано', ), 
			'import.couldNotReadFile' => 'Не удалось прочитать файл',
			'import.parseFailed' => 'Ошибка анализа',
			'import.error' => 'Ошибка',
			'import.importFailed' => 'Ошибка импорта',
			'import.parsingClaude' => 'Анализ данных Claude...',
			'import.parsingChatGPT' => 'Анализ данных ChatGPT...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => 'Текст',
			'import.formatUnknown' => 'Неизвестно',
			'webSettings.googleDriveSync' => 'Синхронизация с Google Диском',
			'webSettings.loggedInAs' => ({required Object email}) => 'Вход выполнен как ${email}',
			'webSettings.notConnected' => 'Не подключено',
			'webSettings.checking' => 'Проверка...',
			'webSettings.logout' => 'Выход',
			'webSettings.autoSync' => 'Автоматическая синхронизация',
			'webSettings.autoSyncDesc' => 'Автоматически синхронизировать при изменениях',
			'webSettings.syncNow' => 'Синхронизировать сейчас',
			'webSettings.manualSync' => 'Запустить синхронизацию вручную',
			'webSettings.lastSync' => 'Последняя синхронизация',
			'webSettings.lastSyncTime' => ({required Object time}) => 'Последняя синхронизация: ${time}',
			'webSettings.syncComplete' => 'Синхронизация завершена',
			'webSettings.syncError' => 'Ошибка синхронизации',
			'webSettings.syncing' => 'Синхронизация...',
			'webSettings.justNow' => 'Только что',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} минуту назад', few: '${count} минуты назад', many: '${count} минут назад', other: '${count} минут назад', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} час назад', few: '${count} часа назад', many: '${count} часов назад', other: '${count} часов назад', ), 
			'webSettings.dataManagement' => 'Данные',
			'webSettings.exportData' => 'Экспорт данных',
			'webSettings.exportDataDesc' => 'Экспортировать все заметки в JSON',
			'webSettings.deleteAllData' => 'Удалить все данные',
			'webSettings.deleteAllDataTitle' => 'Удалить все данные',
			'webSettings.deleteAllDataDesc' => 'Это действие нельзя отменить',
			'webSettings.deleteAllDataConfirm' => 'Это действие нельзя отменить. Вы уверены, что хотите удалить все данные?',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} заметка экспортирована', few: '${count} заметки экспортированы', many: '${count} заметок экспортировано', other: '${count} заметок экспортировано', ), 
			'webSettings.exportFailed' => ({required Object error}) => 'Ошибка экспорта: ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} заметка удалена', few: '${count} заметки удалены', many: '${count} заметок удалено', other: '${count} заметок удалено', ), 
			'webSettings.deleteFailed' => ({required Object error}) => 'Ошибка удаления: ${error}',
			'webSettings.appInfo' => 'О программе',
			'webSettings.version' => 'Версия',
			'webSettings.privacyPolicy' => 'Политика конфиденциальности',
			'webSettings.privacyPolicyDesc' => 'Об обработке персональных данных',
			'webSettings.termsOfService' => 'Условия использования',
			'webSettings.openSourceLicenses' => 'Лицензии открытого ПО',
			'webSettings.viewLogs' => 'Просмотр логов',
			'webSettings.viewLogsDesc' => 'Проверить логи работы приложения',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => 'Просмотр логов',
			'webSettings.refresh' => 'Обновить',
			'webSettings.clearLogs' => 'Очистить логи',
			'webSettings.logsCleared' => 'Логи очищены',
			'webSettings.level' => 'Уровень',
			'webSettings.levelAll' => 'Все',
			'webSettings.category' => 'Категория',
			'webSettings.categoryAll' => 'Все',
			'webSettings.searchPlaceholder' => 'Поиск...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} запись', few: '${count} записи', many: '${count} записей', other: '${count} записей', ), 
			'webSettings.noLogs' => 'Нет логов',
			'webSettings.message' => 'Сообщение',
			'webSettings.data' => 'Данные',
			'webSettings.errorLabel' => 'Ошибка',
			'webSettings.systemMode' => 'По настройкам системы',
			'webSettings.lightMode' => 'Светлый режим',
			'webSettings.darkMode' => 'Тёмный режим',
			'webSettings.dateFormat' => ({required Object day, required Object month, required Object hour, required Object minute}) => '${day}.${month} ${hour}:${minute}',
			_ => null,
		};
	}
}
