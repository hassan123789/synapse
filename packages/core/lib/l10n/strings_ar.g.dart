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
class StringsAr extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsAr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ar,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ar>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsAr _root = this; // ignore: unused_field

	@override 
	StringsAr $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsAr(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppAr app = _StringsAppAr._(_root);
	@override late final _StringsCommonAr common = _StringsCommonAr._(_root);
	@override late final _StringsEmptyStateAr emptyState = _StringsEmptyStateAr._(_root);
	@override late final _StringsMemoCardAr memoCard = _StringsMemoCardAr._(_root);
	@override late final _StringsFlashbackAr flashback = _StringsFlashbackAr._(_root);
	@override late final _StringsSettingsAr settings = _StringsSettingsAr._(_root);
	@override late final _StringsMemoDetailAr memoDetail = _StringsMemoDetailAr._(_root);
	@override late final _StringsNotificationsAr notifications = _StringsNotificationsAr._(_root);
	@override late final _StringsA11yAr a11y = _StringsA11yAr._(_root);
	@override late final _StringsNavigationAr navigation = _StringsNavigationAr._(_root);
	@override late final _StringsActionsAr actions = _StringsActionsAr._(_root);
	@override late final _StringsCompressionAr compression = _StringsCompressionAr._(_root);
	@override late final _StringsTodayAr today = _StringsTodayAr._(_root);
	@override late final _StringsTimeAr time = _StringsTimeAr._(_root);
	@override late final _StringsSortAr sort = _StringsSortAr._(_root);
	@override late final _StringsFilterAr filter = _StringsFilterAr._(_root);
	@override late final _StringsBannerAr banner = _StringsBannerAr._(_root);
	@override late final _StringsImportAr import = _StringsImportAr._(_root);
	@override late final _StringsWebSettingsAr webSettings = _StringsWebSettingsAr._(_root);
}

// Path: app
class _StringsAppAr extends StringsAppEn {
	_StringsAppAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'محادثات الذكاء الاصطناعي، منظمة';
	@override String get description => 'أدر محادثات الذكاء الاصطناعي بذكاء مع ميزات الجمع والتنظيم والمراجعة التلقائية.';
}

// Path: common
class _StringsCommonAr extends StringsCommonEn {
	_StringsCommonAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get ok => 'موافق';
	@override String get cancel => 'إلغاء';
	@override String get save => 'حفظ';
	@override String get delete => 'حذف';
	@override String get edit => 'تعديل';
	@override String get close => 'إغلاق';
	@override String get copy => 'نسخ';
	@override String get share => 'مشاركة';
	@override String get search => 'بحث';
	@override String get settings => 'الإعدادات';
	@override String get loading => 'جارٍ التحميل...';
	@override String get error => 'خطأ';
	@override String get retry => 'إعادة المحاولة';
	@override String get today => 'اليوم';
	@override String get yesterday => 'أمس';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد رسائل',
		one: 'رسالة واحدة',
		two: 'رسالتان',
		few: '${count} رسائل',
		many: '${count} رسالة',
		other: '${count} رسالة',
	);
}

// Path: emptyState
class _StringsEmptyStateAr extends StringsEmptyStateEn {
	_StringsEmptyStateAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get noResults => 'لم يتم العثور على نتائج';
	@override String get error => 'حدث خطأ';
	@override String get noMemos => 'لا توجد مذكرات بعد';
	@override String get noMemosDescription => 'ابدأ محادثة مع الذكاء الاصطناعي، وستظهر مذكراتك هنا.';
	@override String get startConversation => 'ابدأ محادثة';
}

// Path: memoCard
class _StringsMemoCardAr extends StringsMemoCardEn {
	_StringsMemoCardAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get pinned => 'مثبت';
	@override String get aiSummary => 'ملخص الذكاء الاصطناعي';
	@override String get summarized => 'ملخص بواسطة AI';
	@override String get doubleTapHint => 'انقر مرتين للفتح';
}

// Path: flashback
class _StringsFlashbackAr extends StringsFlashbackEn {
	_StringsFlashbackAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get forgot => 'نسيت';
	@override String get hard => 'صعب';
	@override String get remember => 'أتذكر';
	@override String get easy => 'سهل';
	@override String get skip => 'تخطي';
	@override String get seen => 'تمت المشاهدة';
	@override String get completed => '🎉 اكتملت مراجعة اليوم!';
	@override String get seeYouTomorrow => 'نراك غداً';
	@override String get review => 'مراجعة';
	@override String get rediscovery => 'إعادة اكتشاف';
	@override String get timeCapsule => 'كبسولة الزمن';
	@override String get related => 'ذو صلة';
}

// Path: settings
class _StringsSettingsAr extends StringsSettingsEn {
	_StringsSettingsAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الإعدادات';
	@override String get appearance => 'المظهر';
	@override String get theme => 'السمة';
	@override String get themeSystem => 'النظام';
	@override String get themeLight => 'فاتح';
	@override String get themeDark => 'داكن';
	@override String get language => 'اللغة';
	@override String get languageSystem => 'النظام';
	@override late final _StringsSettingsImportAr import = _StringsSettingsImportAr._(_root);
	@override late final _StringsSettingsSyncAr sync = _StringsSettingsSyncAr._(_root);
	@override late final _StringsSettingsAdvancedAr advanced = _StringsSettingsAdvancedAr._(_root);
	@override late final _StringsSettingsAboutAr about = _StringsSettingsAboutAr._(_root);
}

// Path: memoDetail
class _StringsMemoDetailAr extends StringsMemoDetailEn {
	_StringsMemoDetailAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => 'تم نسخ المحادثة إلى الحافظة';
	@override String get copyConversation => 'نسخ المحادثة';
	@override String get originalContent => 'المحتوى الأصلي';
	@override String get preview => 'معاينة';
	@override String characters({required Object count}) => '${count} حرف';
}

// Path: notifications
class _StringsNotificationsAr extends StringsNotificationsEn {
	_StringsNotificationsAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => 'تمت إضافة مذكرة جديدة';
	@override String get syncComplete => 'اكتملت المزامنة';
	@override String get syncFailed => 'فشلت المزامنة';
}

// Path: a11y
class _StringsA11yAr extends StringsA11yEn {
	_StringsA11yAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get pinButton => 'تثبيت';
	@override String get unpinButton => 'إلغاء التثبيت';
	@override String get moreOptions => 'المزيد من الخيارات';
	@override String get closeDialog => 'إغلاق مربع الحوار';
	@override String get searchMemos => 'البحث في المذكرات';
	@override String get searchHint => 'أدخل كلمات مفتاحية للبحث في المذكرات';
	@override String get clearSearch => 'مسح البحث';
}

// Path: navigation
class _StringsNavigationAr extends StringsNavigationEn {
	_StringsNavigationAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get today => 'اليوم';
	@override String get all => 'الكل';
	@override String get flashback => 'مراجعة';
	@override String get discover => 'اكتشف';
	@override String get settings => 'الإعدادات';
}

// Path: actions
class _StringsActionsAr extends StringsActionsEn {
	_StringsActionsAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get import => 'استيراد';
	@override String get close => 'إغلاق';
	@override String get copyToClipboard => 'نسخ إلى الحافظة';
	@override String get copied => 'تم النسخ!';
}

// Path: compression
class _StringsCompressionAr extends StringsCompressionEn {
	_StringsCompressionAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => 'إنشاء موجه مضغوط';
	@override String get dialogDescription => 'إنشاء موجه مضغوط لنقل سياق المحادثة إلى ذكاء اصطناعي آخر';
	@override String get level => 'مستوى الضغط';
	@override String get levelMinimal => 'أدنى';
	@override String get levelBalanced => 'متوازن';
	@override String get levelAggressive => 'مكثف';
	@override String get format => 'التنسيق';
	@override String get preview => 'معاينة';
	@override String get originalTokens => 'الرموز الأصلية';
	@override String get compressedTokens => 'مضغوط';
	@override String get compressionRatio => 'نسبة الضغط';
	@override String get reductionRate => 'نسبة التخفيض';
	@override String characterCount({required Object count}) => '${count} حرف';
}

// Path: today
class _StringsTodayAr extends StringsTodayEn {
	_StringsTodayAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => 'صباح الخير';
	@override String get greetingAfternoon => 'مساء الخير';
	@override String get greetingEvening => 'مساء الخير';
	@override String get totalMemos => 'إجمالي المذكرات';
	@override String get todaysMemos => 'مذكرات اليوم';
	@override String get pinned => 'مثبت';
	@override String get flashbackTitle => 'مراجعة اليوم';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد بطاقات مراجعة',
		one: 'بطاقة مراجعة واحدة في الانتظار',
		two: 'بطاقتا مراجعة في الانتظار',
		few: '${count} بطاقات مراجعة في الانتظار',
		many: '${count} بطاقة مراجعة في الانتظار',
		other: '${count} بطاقة مراجعة في الانتظار',
	);
	@override String get recentActivity => 'النشاط الأخير';
}

// Path: time
class _StringsTimeAr extends StringsTimeEn {
	_StringsTimeAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get justNow => 'الآن';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'الآن',
		one: 'منذ دقيقة',
		two: 'منذ دقيقتين',
		few: 'منذ ${count} دقائق',
		many: 'منذ ${count} دقيقة',
		other: 'منذ ${count} دقيقة',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'الآن',
		one: 'منذ ساعة',
		two: 'منذ ساعتين',
		few: 'منذ ${count} ساعات',
		many: 'منذ ${count} ساعة',
		other: 'منذ ${count} ساعة',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'اليوم',
		one: 'منذ يوم',
		two: 'منذ يومين',
		few: 'منذ ${count} أيام',
		many: 'منذ ${count} يوم',
		other: 'منذ ${count} يوم',
	);
}

// Path: sort
class _StringsSortAr extends StringsSortEn {
	_StringsSortAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => 'التحديث (الأحدث)';
	@override String get updatedAsc => 'التحديث (الأقدم)';
	@override String get createdDesc => 'الإنشاء (الأحدث)';
	@override String get createdAsc => 'الإنشاء (الأقدم)';
	@override String get messageCountDesc => 'الرسائل (الأكثر)';
	@override String get messageCountAsc => 'الرسائل (الأقل)';
	@override String get titleAsc => 'العنوان (أ-ي)';
	@override String get titleDesc => 'العنوان (ي-أ)';
}

// Path: filter
class _StringsFilterAr extends StringsFilterEn {
	_StringsFilterAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get active => 'نشط';
	@override String get archived => 'مؤرشف';
	@override String get all => 'الكل';
	@override String get allSources => 'جميع المصادر';
	@override String get allTime => 'كل الأوقات';
	@override String get today => 'اليوم';
	@override String get thisWeek => 'هذا الأسبوع';
	@override String get thisMonth => 'هذا الشهر';
	@override String get last3Months => 'آخر 3 أشهر';
}

// Path: banner
class _StringsBannerAr extends StringsBannerEn {
	_StringsBannerAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 مراجعة اليوم';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد عناصر',
		one: 'عنصر واحد',
		two: 'عنصران',
		few: '${count} عناصر',
		many: '${count} عنصر',
		other: '${count} عنصر',
	);
}

// Path: import
class _StringsImportAr extends StringsImportEn {
	_StringsImportAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'استيراد الملفات';
	@override String get supportedFormats => 'الصيغ المدعومة';
	@override String get synapseFormat => 'صيغة Synapse';
	@override String get synapseFormatDesc => 'ملف نسخة احتياطية مصدّر من Synapse';
	@override String get markdownText => 'Markdown / نص';
	@override String get markdownTextDesc => 'ملف Markdown أو نص بنمط المحادثة';
	@override String get importFromClaude => 'استيراد من Claude';
	@override String get claudeBrowserInstructions => '[المتصفح] claude.ai → الإعدادات → الخصوصية → تصدير البيانات';
	@override String get claudeDesktopInstructions => '[سطح المكتب] أعلى اليسار ☰ → ملف → الإعدادات → الخصوصية → تصدير البيانات';
	@override String get selectConversationsJson => 'اختر conversations.json';
	@override String get claudeExportFile => 'ملف مصدّر من Claude';
	@override String get importFromChatGPT => 'استيراد من ChatGPT';
	@override String get chatgptInstructions1 => '1. chatgpt.com → أعلى اليسار اسمك → الإعدادات';
	@override String get chatgptInstructions2 => '2. التحكم في البيانات → تصدير البيانات';
	@override String get chatgptInstructions3 => '3. فك ضغط ZIP من البريد الإلكتروني واختر conversations.json';
	@override String get chatgptExportFile => 'ملف مصدّر من ChatGPT';
	@override String get otherFiles => 'ملفات أخرى';
	@override String get jsonMarkdownText => 'ملفات JSON, Markdown, نص';
	@override String get importing => 'جارٍ الاستيراد...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد ملفات للمعالجة',
		one: 'جارٍ معالجة ملف واحد...',
		two: 'جارٍ معالجة ملفين...',
		few: 'جارٍ معالجة ${count} ملفات...',
		many: 'جارٍ معالجة ${count} ملف...',
		other: 'جارٍ معالجة ${count} ملف...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد مذكرات للحفظ',
		one: 'جارٍ حفظ مذكرة واحدة...',
		two: 'جارٍ حفظ مذكرتين...',
		few: 'جارٍ حفظ ${count} مذكرات...',
		many: 'جارٍ حفظ ${count} مذكرة...',
		other: 'جارٍ حفظ ${count} مذكرة...',
	);
	@override String get importResults => 'نتائج الاستيراد';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد مذكرات',
		one: 'مذكرة واحدة',
		two: 'مذكرتان',
		few: '${count} مذكرات',
		many: '${count} مذكرة',
		other: '${count} مذكرة',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد ملفات بها أخطاء',
		one: 'ملف واحد به أخطاء',
		two: 'ملفان بهما أخطاء',
		few: '${count} ملفات بها أخطاء',
		many: '${count} ملف به أخطاء',
		other: '${count} ملف به أخطاء',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لم يتم استيراد أي مذكرة',
		one: 'تم استيراد مذكرة واحدة',
		two: 'تم استيراد مذكرتان',
		few: 'تم استيراد ${count} مذكرات',
		many: 'تم استيراد ${count} مذكرة',
		other: 'تم استيراد ${count} مذكرة',
	);
	@override String get couldNotReadFile => 'تعذر قراءة الملف';
	@override String get parseFailed => 'فشل التحليل';
	@override String get error => 'خطأ';
	@override String get importFailed => 'فشل الاستيراد';
	@override String get parsingClaude => 'جارٍ تحليل بيانات Claude...';
	@override String get parsingChatGPT => 'جارٍ تحليل بيانات ChatGPT...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => 'نص';
	@override String get formatUnknown => 'غير معروف';
}

// Path: webSettings
class _StringsWebSettingsAr extends StringsWebSettingsEn {
	_StringsWebSettingsAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'مزامنة Google Drive';
	@override String loggedInAs({required Object email}) => 'تم تسجيل الدخول كـ ${email}';
	@override String get notConnected => 'غير متصل';
	@override String get checking => 'جارٍ التحقق...';
	@override String get logout => 'تسجيل الخروج';
	@override String get autoSync => 'مزامنة تلقائية';
	@override String get autoSyncDesc => 'مزامنة تلقائياً عند حدوث تغييرات';
	@override String get syncNow => 'مزامنة الآن';
	@override String get manualSync => 'تشغيل المزامنة يدوياً';
	@override String get lastSync => 'آخر مزامنة';
	@override String lastSyncTime({required Object time}) => 'آخر مزامنة: ${time}';
	@override String get syncComplete => 'اكتملت المزامنة';
	@override String get syncError => 'خطأ في المزامنة';
	@override String get syncing => 'جارٍ المزامنة...';
	@override String get justNow => 'الآن';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'الآن',
		one: 'منذ دقيقة',
		two: 'منذ دقيقتين',
		few: 'منذ ${count} دقائق',
		many: 'منذ ${count} دقيقة',
		other: 'منذ ${count} دقيقة',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'الآن',
		one: 'منذ ساعة',
		two: 'منذ ساعتين',
		few: 'منذ ${count} ساعات',
		many: 'منذ ${count} ساعة',
		other: 'منذ ${count} ساعة',
	);
	@override String get dataManagement => 'البيانات';
	@override String get exportData => 'تصدير البيانات';
	@override String get exportDataDesc => 'تصدير جميع المذكرات كـ JSON';
	@override String get deleteAllData => 'حذف جميع البيانات';
	@override String get deleteAllDataTitle => 'حذف جميع البيانات';
	@override String get deleteAllDataDesc => 'لا يمكن التراجع عن هذا الإجراء';
	@override String get deleteAllDataConfirm => 'لا يمكن التراجع عن هذا الإجراء. هل أنت متأكد أنك تريد حذف جميع البيانات؟';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لم يتم تصدير أي مذكرة',
		one: 'تم تصدير مذكرة واحدة',
		two: 'تم تصدير مذكرتان',
		few: 'تم تصدير ${count} مذكرات',
		many: 'تم تصدير ${count} مذكرة',
		other: 'تم تصدير ${count} مذكرة',
	);
	@override String exportFailed({required Object error}) => 'فشل التصدير: ${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لم يتم حذف أي مذكرة',
		one: 'تم حذف مذكرة واحدة',
		two: 'تم حذف مذكرتان',
		few: 'تم حذف ${count} مذكرات',
		many: 'تم حذف ${count} مذكرة',
		other: 'تم حذف ${count} مذكرة',
	);
	@override String deleteFailed({required Object error}) => 'فشل الحذف: ${error}';
	@override String get appInfo => 'حول';
	@override String get version => 'الإصدار';
	@override String get privacyPolicy => 'سياسة الخصوصية';
	@override String get privacyPolicyDesc => 'حول معالجة البيانات الشخصية';
	@override String get termsOfService => 'شروط الخدمة';
	@override String get openSourceLicenses => 'تراخيص المصدر المفتوح';
	@override String get viewLogs => 'عرض السجلات';
	@override String get viewLogsDesc => 'التحقق من سجلات تشغيل التطبيق';
	@override String get github => 'GitHub';
	@override String get logViewer => 'عارض السجلات';
	@override String get refresh => 'تحديث';
	@override String get clearLogs => 'مسح السجلات';
	@override String get logsCleared => 'تم مسح السجلات';
	@override String get level => 'المستوى';
	@override String get levelAll => 'الكل';
	@override String get category => 'الفئة';
	@override String get categoryAll => 'الكل';
	@override String get searchPlaceholder => 'بحث...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لا توجد إدخالات',
		one: 'إدخال واحد',
		two: 'إدخالان',
		few: '${count} إدخالات',
		many: '${count} إدخال',
		other: '${count} إدخال',
	);
	@override String get noLogs => 'لا توجد سجلات';
	@override String get message => 'رسالة';
	@override String get data => 'بيانات';
	@override String get errorLabel => 'خطأ';
	@override String get systemMode => 'يتبع إعدادات النظام';
	@override String get lightMode => 'الوضع الفاتح';
	@override String get darkMode => 'الوضع الداكن';
	@override String dateFormat({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportAr extends StringsSettingsImportEn {
	_StringsSettingsImportAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'استيراد';
	@override String get claudeImport => 'استيراد Claude';
	@override String get chatgptImport => 'استيراد ChatGPT';
	@override String get importedMemos => 'المذكرات المستوردة';
	@override String get selectFileToImport => 'اختر ملفاً للاستيراد';
	@override String get importing => 'جارٍ الاستيراد...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count,
		zero: 'لم يتم استيراد أي مذكرة',
		one: 'تم استيراد مذكرة واحدة',
		two: 'تم استيراد مذكرتان',
		few: 'تم استيراد ${count} مذكرات',
		many: 'تم استيراد ${count} مذكرة',
		other: 'تم استيراد ${count} مذكرة',
	);
	@override String get noChanges => 'لا توجد تغييرات';
	@override String get importFailed => 'فشل الاستيراد';
	@override String get importFromClaude => 'استيراد سجل المحادثات من Claude';
	@override String get claudeInstructions => '[المتصفح] claude.ai → الإعدادات → الخصوصية → تصدير البيانات\n[سطح المكتب] أعلى اليسار ☰ → ملف → الإعدادات، أو أسفل اليسار الحساب → الإعدادات';
	@override String get openSettingsInBrowser => 'فتح الإعدادات في المتصفح';
	@override String get selectClaudeExportFile => 'اختر ملف تصدير Claude';
}

// Path: settings.sync
class _StringsSettingsSyncAr extends StringsSettingsSyncEn {
	_StringsSettingsSyncAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'المزامنة';
	@override String get googleDriveSync => 'مزامنة Google Drive';
	@override String get autoSync => 'مزامنة تلقائية';
	@override String get lastSync => 'آخر مزامنة';
	@override String get syncNow => 'مزامنة الآن';
}

// Path: settings.advanced
class _StringsSettingsAdvancedAr extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'متقدم';
	@override String get autoStart => 'البدء عند تسجيل الدخول';
	@override String get minimizeToTray => 'تصغير إلى شريط المهام';
	@override String get notifications => 'الإشعارات';
}

// Path: settings.about
class _StringsSettingsAboutAr extends StringsSettingsAboutEn {
	_StringsSettingsAboutAr._(StringsAr root) : this._root = root, super.internal(root);

	final StringsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'حول';
	@override String get version => 'الإصدار';
	@override String get privacy => 'سياسة الخصوصية';
	@override String get terms => 'شروط الخدمة';
	@override String get licenses => 'تراخيص المصدر المفتوح';
}

/// The flat map containing all translations for locale <ar>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsAr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'محادثات الذكاء الاصطناعي، منظمة',
			'app.description' => 'أدر محادثات الذكاء الاصطناعي بذكاء مع ميزات الجمع والتنظيم والمراجعة التلقائية.',
			'common.ok' => 'موافق',
			'common.cancel' => 'إلغاء',
			'common.save' => 'حفظ',
			'common.delete' => 'حذف',
			'common.edit' => 'تعديل',
			'common.close' => 'إغلاق',
			'common.copy' => 'نسخ',
			'common.share' => 'مشاركة',
			'common.search' => 'بحث',
			'common.settings' => 'الإعدادات',
			'common.loading' => 'جارٍ التحميل...',
			'common.error' => 'خطأ',
			'common.retry' => 'إعادة المحاولة',
			'common.today' => 'اليوم',
			'common.yesterday' => 'أمس',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لا توجد رسائل', one: 'رسالة واحدة', two: 'رسالتان', few: '${count} رسائل', many: '${count} رسالة', other: '${count} رسالة', ), 
			'emptyState.noResults' => 'لم يتم العثور على نتائج',
			'emptyState.error' => 'حدث خطأ',
			'emptyState.noMemos' => 'لا توجد مذكرات بعد',
			'emptyState.noMemosDescription' => 'ابدأ محادثة مع الذكاء الاصطناعي، وستظهر مذكراتك هنا.',
			'emptyState.startConversation' => 'ابدأ محادثة',
			'memoCard.pinned' => 'مثبت',
			'memoCard.aiSummary' => 'ملخص الذكاء الاصطناعي',
			'memoCard.summarized' => 'ملخص بواسطة AI',
			'memoCard.doubleTapHint' => 'انقر مرتين للفتح',
			'flashback.forgot' => 'نسيت',
			'flashback.hard' => 'صعب',
			'flashback.remember' => 'أتذكر',
			'flashback.easy' => 'سهل',
			'flashback.skip' => 'تخطي',
			'flashback.seen' => 'تمت المشاهدة',
			'flashback.completed' => '🎉 اكتملت مراجعة اليوم!',
			'flashback.seeYouTomorrow' => 'نراك غداً',
			'flashback.review' => 'مراجعة',
			'flashback.rediscovery' => 'إعادة اكتشاف',
			'flashback.timeCapsule' => 'كبسولة الزمن',
			'flashback.related' => 'ذو صلة',
			'settings.title' => 'الإعدادات',
			'settings.appearance' => 'المظهر',
			'settings.theme' => 'السمة',
			'settings.themeSystem' => 'النظام',
			'settings.themeLight' => 'فاتح',
			'settings.themeDark' => 'داكن',
			'settings.language' => 'اللغة',
			'settings.languageSystem' => 'النظام',
			'settings.import.title' => 'استيراد',
			'settings.import.claudeImport' => 'استيراد Claude',
			'settings.import.chatgptImport' => 'استيراد ChatGPT',
			'settings.import.importedMemos' => 'المذكرات المستوردة',
			'settings.import.selectFileToImport' => 'اختر ملفاً للاستيراد',
			'settings.import.importing' => 'جارٍ الاستيراد...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لم يتم استيراد أي مذكرة', one: 'تم استيراد مذكرة واحدة', two: 'تم استيراد مذكرتان', few: 'تم استيراد ${count} مذكرات', many: 'تم استيراد ${count} مذكرة', other: 'تم استيراد ${count} مذكرة', ), 
			'settings.import.noChanges' => 'لا توجد تغييرات',
			'settings.import.importFailed' => 'فشل الاستيراد',
			'settings.import.importFromClaude' => 'استيراد سجل المحادثات من Claude',
			'settings.import.claudeInstructions' => '[المتصفح] claude.ai → الإعدادات → الخصوصية → تصدير البيانات\n[سطح المكتب] أعلى اليسار ☰ → ملف → الإعدادات، أو أسفل اليسار الحساب → الإعدادات',
			'settings.import.openSettingsInBrowser' => 'فتح الإعدادات في المتصفح',
			'settings.import.selectClaudeExportFile' => 'اختر ملف تصدير Claude',
			'settings.sync.title' => 'المزامنة',
			'settings.sync.googleDriveSync' => 'مزامنة Google Drive',
			'settings.sync.autoSync' => 'مزامنة تلقائية',
			'settings.sync.lastSync' => 'آخر مزامنة',
			'settings.sync.syncNow' => 'مزامنة الآن',
			'settings.advanced.title' => 'متقدم',
			'settings.advanced.autoStart' => 'البدء عند تسجيل الدخول',
			'settings.advanced.minimizeToTray' => 'تصغير إلى شريط المهام',
			'settings.advanced.notifications' => 'الإشعارات',
			'settings.about.title' => 'حول',
			'settings.about.version' => 'الإصدار',
			'settings.about.privacy' => 'سياسة الخصوصية',
			'settings.about.terms' => 'شروط الخدمة',
			'settings.about.licenses' => 'تراخيص المصدر المفتوح',
			'memoDetail.copiedToClipboard' => 'تم نسخ المحادثة إلى الحافظة',
			'memoDetail.copyConversation' => 'نسخ المحادثة',
			'memoDetail.originalContent' => 'المحتوى الأصلي',
			'memoDetail.preview' => 'معاينة',
			'memoDetail.characters' => ({required Object count}) => '${count} حرف',
			'notifications.newMemoAdded' => 'تمت إضافة مذكرة جديدة',
			'notifications.syncComplete' => 'اكتملت المزامنة',
			'notifications.syncFailed' => 'فشلت المزامنة',
			'a11y.pinButton' => 'تثبيت',
			'a11y.unpinButton' => 'إلغاء التثبيت',
			'a11y.moreOptions' => 'المزيد من الخيارات',
			'a11y.closeDialog' => 'إغلاق مربع الحوار',
			'a11y.searchMemos' => 'البحث في المذكرات',
			'a11y.searchHint' => 'أدخل كلمات مفتاحية للبحث في المذكرات',
			'a11y.clearSearch' => 'مسح البحث',
			'navigation.today' => 'اليوم',
			'navigation.all' => 'الكل',
			'navigation.flashback' => 'مراجعة',
			'navigation.discover' => 'اكتشف',
			'navigation.settings' => 'الإعدادات',
			'actions.import' => 'استيراد',
			'actions.close' => 'إغلاق',
			'actions.copyToClipboard' => 'نسخ إلى الحافظة',
			'actions.copied' => 'تم النسخ!',
			'compression.dialogTitle' => 'إنشاء موجه مضغوط',
			'compression.dialogDescription' => 'إنشاء موجه مضغوط لنقل سياق المحادثة إلى ذكاء اصطناعي آخر',
			'compression.level' => 'مستوى الضغط',
			'compression.levelMinimal' => 'أدنى',
			'compression.levelBalanced' => 'متوازن',
			'compression.levelAggressive' => 'مكثف',
			'compression.format' => 'التنسيق',
			'compression.preview' => 'معاينة',
			'compression.originalTokens' => 'الرموز الأصلية',
			'compression.compressedTokens' => 'مضغوط',
			'compression.compressionRatio' => 'نسبة الضغط',
			'compression.reductionRate' => 'نسبة التخفيض',
			'compression.characterCount' => ({required Object count}) => '${count} حرف',
			'today.greetingMorning' => 'صباح الخير',
			'today.greetingAfternoon' => 'مساء الخير',
			'today.greetingEvening' => 'مساء الخير',
			'today.totalMemos' => 'إجمالي المذكرات',
			'today.todaysMemos' => 'مذكرات اليوم',
			'today.pinned' => 'مثبت',
			'today.flashbackTitle' => 'مراجعة اليوم',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لا توجد بطاقات مراجعة', one: 'بطاقة مراجعة واحدة في الانتظار', two: 'بطاقتا مراجعة في الانتظار', few: '${count} بطاقات مراجعة في الانتظار', many: '${count} بطاقة مراجعة في الانتظار', other: '${count} بطاقة مراجعة في الانتظار', ), 
			'today.recentActivity' => 'النشاط الأخير',
			'time.justNow' => 'الآن',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'الآن', one: 'منذ دقيقة', two: 'منذ دقيقتين', few: 'منذ ${count} دقائق', many: 'منذ ${count} دقيقة', other: 'منذ ${count} دقيقة', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'الآن', one: 'منذ ساعة', two: 'منذ ساعتين', few: 'منذ ${count} ساعات', many: 'منذ ${count} ساعة', other: 'منذ ${count} ساعة', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'اليوم', one: 'منذ يوم', two: 'منذ يومين', few: 'منذ ${count} أيام', many: 'منذ ${count} يوم', other: 'منذ ${count} يوم', ), 
			'sort.updatedDesc' => 'التحديث (الأحدث)',
			'sort.updatedAsc' => 'التحديث (الأقدم)',
			'sort.createdDesc' => 'الإنشاء (الأحدث)',
			'sort.createdAsc' => 'الإنشاء (الأقدم)',
			'sort.messageCountDesc' => 'الرسائل (الأكثر)',
			'sort.messageCountAsc' => 'الرسائل (الأقل)',
			'sort.titleAsc' => 'العنوان (أ-ي)',
			'sort.titleDesc' => 'العنوان (ي-أ)',
			'filter.active' => 'نشط',
			'filter.archived' => 'مؤرشف',
			'filter.all' => 'الكل',
			'filter.allSources' => 'جميع المصادر',
			'filter.allTime' => 'كل الأوقات',
			'filter.today' => 'اليوم',
			'filter.thisWeek' => 'هذا الأسبوع',
			'filter.thisMonth' => 'هذا الشهر',
			'filter.last3Months' => 'آخر 3 أشهر',
			'banner.todayFlashback' => '🎯 مراجعة اليوم',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لا توجد عناصر', one: 'عنصر واحد', two: 'عنصران', few: '${count} عناصر', many: '${count} عنصر', other: '${count} عنصر', ), 
			'import.title' => 'استيراد الملفات',
			'import.supportedFormats' => 'الصيغ المدعومة',
			'import.synapseFormat' => 'صيغة Synapse',
			'import.synapseFormatDesc' => 'ملف نسخة احتياطية مصدّر من Synapse',
			'import.markdownText' => 'Markdown / نص',
			'import.markdownTextDesc' => 'ملف Markdown أو نص بنمط المحادثة',
			'import.importFromClaude' => 'استيراد من Claude',
			'import.claudeBrowserInstructions' => '[المتصفح] claude.ai → الإعدادات → الخصوصية → تصدير البيانات',
			'import.claudeDesktopInstructions' => '[سطح المكتب] أعلى اليسار ☰ → ملف → الإعدادات → الخصوصية → تصدير البيانات',
			'import.selectConversationsJson' => 'اختر conversations.json',
			'import.claudeExportFile' => 'ملف مصدّر من Claude',
			'import.importFromChatGPT' => 'استيراد من ChatGPT',
			'import.chatgptInstructions1' => '1. chatgpt.com → أعلى اليسار اسمك → الإعدادات',
			'import.chatgptInstructions2' => '2. التحكم في البيانات → تصدير البيانات',
			'import.chatgptInstructions3' => '3. فك ضغط ZIP من البريد الإلكتروني واختر conversations.json',
			'import.chatgptExportFile' => 'ملف مصدّر من ChatGPT',
			'import.otherFiles' => 'ملفات أخرى',
			'import.jsonMarkdownText' => 'ملفات JSON, Markdown, نص',
			'import.importing' => 'جارٍ الاستيراد...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لا توجد ملفات للمعالجة', one: 'جارٍ معالجة ملف واحد...', two: 'جارٍ معالجة ملفين...', few: 'جارٍ معالجة ${count} ملفات...', many: 'جارٍ معالجة ${count} ملف...', other: 'جارٍ معالجة ${count} ملف...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لا توجد مذكرات للحفظ', one: 'جارٍ حفظ مذكرة واحدة...', two: 'جارٍ حفظ مذكرتين...', few: 'جارٍ حفظ ${count} مذكرات...', many: 'جارٍ حفظ ${count} مذكرة...', other: 'جارٍ حفظ ${count} مذكرة...', ), 
			'import.importResults' => 'نتائج الاستيراد',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لا توجد مذكرات', one: 'مذكرة واحدة', two: 'مذكرتان', few: '${count} مذكرات', many: '${count} مذكرة', other: '${count} مذكرة', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لا توجد ملفات بها أخطاء', one: 'ملف واحد به أخطاء', two: 'ملفان بهما أخطاء', few: '${count} ملفات بها أخطاء', many: '${count} ملف به أخطاء', other: '${count} ملف به أخطاء', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لم يتم استيراد أي مذكرة', one: 'تم استيراد مذكرة واحدة', two: 'تم استيراد مذكرتان', few: 'تم استيراد ${count} مذكرات', many: 'تم استيراد ${count} مذكرة', other: 'تم استيراد ${count} مذكرة', ), 
			'import.couldNotReadFile' => 'تعذر قراءة الملف',
			'import.parseFailed' => 'فشل التحليل',
			'import.error' => 'خطأ',
			'import.importFailed' => 'فشل الاستيراد',
			'import.parsingClaude' => 'جارٍ تحليل بيانات Claude...',
			'import.parsingChatGPT' => 'جارٍ تحليل بيانات ChatGPT...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => 'نص',
			'import.formatUnknown' => 'غير معروف',
			'webSettings.googleDriveSync' => 'مزامنة Google Drive',
			'webSettings.loggedInAs' => ({required Object email}) => 'تم تسجيل الدخول كـ ${email}',
			'webSettings.notConnected' => 'غير متصل',
			'webSettings.checking' => 'جارٍ التحقق...',
			'webSettings.logout' => 'تسجيل الخروج',
			'webSettings.autoSync' => 'مزامنة تلقائية',
			'webSettings.autoSyncDesc' => 'مزامنة تلقائياً عند حدوث تغييرات',
			'webSettings.syncNow' => 'مزامنة الآن',
			'webSettings.manualSync' => 'تشغيل المزامنة يدوياً',
			'webSettings.lastSync' => 'آخر مزامنة',
			'webSettings.lastSyncTime' => ({required Object time}) => 'آخر مزامنة: ${time}',
			'webSettings.syncComplete' => 'اكتملت المزامنة',
			'webSettings.syncError' => 'خطأ في المزامنة',
			'webSettings.syncing' => 'جارٍ المزامنة...',
			'webSettings.justNow' => 'الآن',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'الآن', one: 'منذ دقيقة', two: 'منذ دقيقتين', few: 'منذ ${count} دقائق', many: 'منذ ${count} دقيقة', other: 'منذ ${count} دقيقة', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'الآن', one: 'منذ ساعة', two: 'منذ ساعتين', few: 'منذ ${count} ساعات', many: 'منذ ${count} ساعة', other: 'منذ ${count} ساعة', ), 
			'webSettings.dataManagement' => 'البيانات',
			'webSettings.exportData' => 'تصدير البيانات',
			'webSettings.exportDataDesc' => 'تصدير جميع المذكرات كـ JSON',
			'webSettings.deleteAllData' => 'حذف جميع البيانات',
			'webSettings.deleteAllDataTitle' => 'حذف جميع البيانات',
			'webSettings.deleteAllDataDesc' => 'لا يمكن التراجع عن هذا الإجراء',
			'webSettings.deleteAllDataConfirm' => 'لا يمكن التراجع عن هذا الإجراء. هل أنت متأكد أنك تريد حذف جميع البيانات؟',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لم يتم تصدير أي مذكرة', one: 'تم تصدير مذكرة واحدة', two: 'تم تصدير مذكرتان', few: 'تم تصدير ${count} مذكرات', many: 'تم تصدير ${count} مذكرة', other: 'تم تصدير ${count} مذكرة', ), 
			'webSettings.exportFailed' => ({required Object error}) => 'فشل التصدير: ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لم يتم حذف أي مذكرة', one: 'تم حذف مذكرة واحدة', two: 'تم حذف مذكرتان', few: 'تم حذف ${count} مذكرات', many: 'تم حذف ${count} مذكرة', other: 'تم حذف ${count} مذكرة', ), 
			'webSettings.deleteFailed' => ({required Object error}) => 'فشل الحذف: ${error}',
			'webSettings.appInfo' => 'حول',
			'webSettings.version' => 'الإصدار',
			'webSettings.privacyPolicy' => 'سياسة الخصوصية',
			'webSettings.privacyPolicyDesc' => 'حول معالجة البيانات الشخصية',
			'webSettings.termsOfService' => 'شروط الخدمة',
			'webSettings.openSourceLicenses' => 'تراخيص المصدر المفتوح',
			'webSettings.viewLogs' => 'عرض السجلات',
			'webSettings.viewLogsDesc' => 'التحقق من سجلات تشغيل التطبيق',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => 'عارض السجلات',
			'webSettings.refresh' => 'تحديث',
			'webSettings.clearLogs' => 'مسح السجلات',
			'webSettings.logsCleared' => 'تم مسح السجلات',
			'webSettings.level' => 'المستوى',
			'webSettings.levelAll' => 'الكل',
			'webSettings.category' => 'الفئة',
			'webSettings.categoryAll' => 'الكل',
			'webSettings.searchPlaceholder' => 'بحث...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(count, zero: 'لا توجد إدخالات', one: 'إدخال واحد', two: 'إدخالان', few: '${count} إدخالات', many: '${count} إدخال', other: '${count} إدخال', ), 
			'webSettings.noLogs' => 'لا توجد سجلات',
			'webSettings.message' => 'رسالة',
			'webSettings.data' => 'بيانات',
			'webSettings.errorLabel' => 'خطأ',
			'webSettings.systemMode' => 'يتبع إعدادات النظام',
			'webSettings.lightMode' => 'الوضع الفاتح',
			'webSettings.darkMode' => 'الوضع الداكن',
			'webSettings.dateFormat' => ({required Object day, required Object month, required Object hour, required Object minute}) => '${day}/${month} ${hour}:${minute}',
			_ => null,
		};
	}
}
