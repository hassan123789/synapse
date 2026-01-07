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
class StringsKo extends Strings with BaseTranslations<AppLocale, Strings> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	StringsKo({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Strings>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ko,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ko>.
	@override final TranslationMetadata<AppLocale, Strings> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final StringsKo _root = this; // ignore: unused_field

	@override 
	StringsKo $copyWith({TranslationMetadata<AppLocale, Strings>? meta}) => StringsKo(meta: meta ?? this.$meta);

	// Translations
	@override late final _StringsAppKo app = _StringsAppKo._(_root);
	@override late final _StringsCommonKo common = _StringsCommonKo._(_root);
	@override late final _StringsEmptyStateKo emptyState = _StringsEmptyStateKo._(_root);
	@override late final _StringsMemoCardKo memoCard = _StringsMemoCardKo._(_root);
	@override late final _StringsFlashbackKo flashback = _StringsFlashbackKo._(_root);
	@override late final _StringsSettingsKo settings = _StringsSettingsKo._(_root);
	@override late final _StringsMemoDetailKo memoDetail = _StringsMemoDetailKo._(_root);
	@override late final _StringsNotificationsKo notifications = _StringsNotificationsKo._(_root);
	@override late final _StringsA11yKo a11y = _StringsA11yKo._(_root);
	@override late final _StringsNavigationKo navigation = _StringsNavigationKo._(_root);
	@override late final _StringsActionsKo actions = _StringsActionsKo._(_root);
	@override late final _StringsCompressionKo compression = _StringsCompressionKo._(_root);
	@override late final _StringsTodayKo today = _StringsTodayKo._(_root);
	@override late final _StringsTimeKo time = _StringsTimeKo._(_root);
	@override late final _StringsSortKo sort = _StringsSortKo._(_root);
	@override late final _StringsFilterKo filter = _StringsFilterKo._(_root);
	@override late final _StringsBannerKo banner = _StringsBannerKo._(_root);
	@override late final _StringsImportKo import = _StringsImportKo._(_root);
	@override late final _StringsWebSettingsKo webSettings = _StringsWebSettingsKo._(_root);
}

// Path: app
class _StringsAppKo extends StringsAppEn {
	_StringsAppKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get name => 'Synapse';
	@override String get tagline => 'AI 대화, 체계적으로 정리';
	@override String get description => '자동 수집, 정리 및 복습 기능으로 AI 대화를 스마트하게 관리하세요.';
}

// Path: common
class _StringsCommonKo extends StringsCommonEn {
	_StringsCommonKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get ok => '확인';
	@override String get cancel => '취소';
	@override String get save => '저장';
	@override String get delete => '삭제';
	@override String get edit => '편집';
	@override String get close => '닫기';
	@override String get copy => '복사';
	@override String get share => '공유';
	@override String get search => '검색';
	@override String get settings => '설정';
	@override String get loading => '로딩 중...';
	@override String get error => '오류';
	@override String get retry => '다시 시도';
	@override String get today => '오늘';
	@override String get yesterday => '어제';
	@override String messages({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 메시지',
		other: '${count}개 메시지',
	);
}

// Path: emptyState
class _StringsEmptyStateKo extends StringsEmptyStateEn {
	_StringsEmptyStateKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get noResults => '결과를 찾을 수 없습니다';
	@override String get error => '오류가 발생했습니다';
	@override String get noMemos => '아직 메모가 없습니다';
	@override String get noMemosDescription => 'AI와 대화를 시작하면 메모가 여기에 표시됩니다.';
	@override String get startConversation => '대화 시작';
}

// Path: memoCard
class _StringsMemoCardKo extends StringsMemoCardEn {
	_StringsMemoCardKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get pinned => '고정됨';
	@override String get aiSummary => 'AI 요약';
	@override String get summarized => 'AI가 요약함';
	@override String get doubleTapHint => '두 번 탭하여 열기';
}

// Path: flashback
class _StringsFlashbackKo extends StringsFlashbackEn {
	_StringsFlashbackKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get forgot => '잊음';
	@override String get hard => '어려움';
	@override String get remember => '기억남';
	@override String get easy => '쉬움';
	@override String get skip => '건너뛰기';
	@override String get seen => '확인함';
	@override String get completed => '🎉 오늘의 복습 완료!';
	@override String get seeYouTomorrow => '내일 다시 만나요';
	@override String get review => '복습';
	@override String get rediscovery => '재발견';
	@override String get timeCapsule => '타임캡슐';
	@override String get related => '관련';
}

// Path: settings
class _StringsSettingsKo extends StringsSettingsEn {
	_StringsSettingsKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get title => '설정';
	@override String get appearance => '외관';
	@override String get theme => '테마';
	@override String get themeSystem => '시스템';
	@override String get themeLight => '라이트';
	@override String get themeDark => '다크';
	@override String get language => '언어';
	@override String get languageSystem => '시스템';
	@override late final _StringsSettingsImportKo import = _StringsSettingsImportKo._(_root);
	@override late final _StringsSettingsSyncKo sync = _StringsSettingsSyncKo._(_root);
	@override late final _StringsSettingsAdvancedKo advanced = _StringsSettingsAdvancedKo._(_root);
	@override late final _StringsSettingsAboutKo about = _StringsSettingsAboutKo._(_root);
}

// Path: memoDetail
class _StringsMemoDetailKo extends StringsMemoDetailEn {
	_StringsMemoDetailKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get copiedToClipboard => '대화가 클립보드에 복사됨';
	@override String get copyConversation => '대화 복사';
	@override String get originalContent => '원본 콘텐츠';
	@override String get preview => '미리보기';
	@override String characters({required Object count}) => '${count}자';
}

// Path: notifications
class _StringsNotificationsKo extends StringsNotificationsEn {
	_StringsNotificationsKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get newMemoAdded => '새 메모 추가됨';
	@override String get syncComplete => '동기화 완료';
	@override String get syncFailed => '동기화 실패';
}

// Path: a11y
class _StringsA11yKo extends StringsA11yEn {
	_StringsA11yKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get pinButton => '고정';
	@override String get unpinButton => '고정 해제';
	@override String get moreOptions => '더 많은 옵션';
	@override String get closeDialog => '대화 상자 닫기';
	@override String get searchMemos => '메모 검색';
	@override String get searchHint => '키워드를 입력하여 메모 검색';
	@override String get clearSearch => '검색 지우기';
}

// Path: navigation
class _StringsNavigationKo extends StringsNavigationEn {
	_StringsNavigationKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get today => '오늘';
	@override String get all => '전체';
	@override String get flashback => '복습';
	@override String get discover => '발견';
	@override String get settings => '설정';
}

// Path: actions
class _StringsActionsKo extends StringsActionsEn {
	_StringsActionsKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get import => '가져오기';
	@override String get close => '닫기';
	@override String get copyToClipboard => '클립보드에 복사';
	@override String get copied => '복사됨!';
}

// Path: compression
class _StringsCompressionKo extends StringsCompressionEn {
	_StringsCompressionKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get dialogTitle => '압축 프롬프트 생성';
	@override String get dialogDescription => '다른 AI에 대화 컨텍스트를 전달하기 위한 압축 프롬프트를 생성합니다';
	@override String get level => '압축 수준';
	@override String get levelMinimal => '최소';
	@override String get levelBalanced => '균형';
	@override String get levelAggressive => '적극적';
	@override String get format => '형식';
	@override String get preview => '미리보기';
	@override String get originalTokens => '원본 토큰';
	@override String get compressedTokens => '압축됨';
	@override String get compressionRatio => '압축률';
	@override String get reductionRate => '감소율';
	@override String characterCount({required Object count}) => '${count}자';
}

// Path: today
class _StringsTodayKo extends StringsTodayEn {
	_StringsTodayKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get greetingMorning => '좋은 아침입니다';
	@override String get greetingAfternoon => '안녕하세요';
	@override String get greetingEvening => '좋은 저녁입니다';
	@override String get totalMemos => '전체 메모';
	@override String get todaysMemos => '오늘의 메모';
	@override String get pinned => '고정됨';
	@override String get flashbackTitle => '오늘의 복습';
	@override String flashbackSubtitle({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개의 복습 카드가 대기 중',
		other: '${count}개의 복습 카드가 대기 중',
	);
	@override String get recentActivity => '최근 활동';
}

// Path: time
class _StringsTimeKo extends StringsTimeEn {
	_StringsTimeKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get justNow => '방금';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}분 전',
		other: '${count}분 전',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}시간 전',
		other: '${count}시간 전',
	);
	@override String daysAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}일 전',
		other: '${count}일 전',
	);
}

// Path: sort
class _StringsSortKo extends StringsSortEn {
	_StringsSortKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get updatedDesc => '수정됨 (최신순)';
	@override String get updatedAsc => '수정됨 (오래된순)';
	@override String get createdDesc => '생성됨 (최신순)';
	@override String get createdAsc => '생성됨 (오래된순)';
	@override String get messageCountDesc => '메시지 (많은순)';
	@override String get messageCountAsc => '메시지 (적은순)';
	@override String get titleAsc => '제목 (가-하)';
	@override String get titleDesc => '제목 (하-가)';
}

// Path: filter
class _StringsFilterKo extends StringsFilterEn {
	_StringsFilterKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get active => '활성';
	@override String get archived => '보관됨';
	@override String get all => '전체';
	@override String get allSources => '모든 소스';
	@override String get allTime => '전체 기간';
	@override String get today => '오늘';
	@override String get thisWeek => '이번 주';
	@override String get thisMonth => '이번 달';
	@override String get last3Months => '최근 3개월';
}

// Path: banner
class _StringsBannerKo extends StringsBannerEn {
	_StringsBannerKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get todayFlashback => '🎯 오늘의 복습';
	@override String itemsRemaining({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 항목',
		other: '${count}개 항목',
	);
}

// Path: import
class _StringsImportKo extends StringsImportEn {
	_StringsImportKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get title => '파일 가져오기';
	@override String get supportedFormats => '지원 형식';
	@override String get synapseFormat => 'Synapse 형식';
	@override String get synapseFormatDesc => 'Synapse에서 내보낸 백업 파일';
	@override String get markdownText => 'Markdown / 텍스트';
	@override String get markdownTextDesc => '대화 스타일의 Markdown 또는 텍스트 파일';
	@override String get importFromClaude => 'Claude에서 가져오기';
	@override String get claudeBrowserInstructions => '[브라우저] claude.ai → 설정 → 개인정보 → 데이터 내보내기';
	@override String get claudeDesktopInstructions => '[데스크톱] 왼쪽 상단 ☰ → 파일 → 설정 → 개인정보 → 데이터 내보내기';
	@override String get selectConversationsJson => 'conversations.json 선택';
	@override String get claudeExportFile => 'Claude에서 내보낸 파일';
	@override String get importFromChatGPT => 'ChatGPT에서 가져오기';
	@override String get chatgptInstructions1 => '1. chatgpt.com → 왼쪽 상단 이름 → 설정';
	@override String get chatgptInstructions2 => '2. 데이터 제어 → 데이터 내보내기';
	@override String get chatgptInstructions3 => '3. 이메일에서 ZIP 압축 해제 후 conversations.json 선택';
	@override String get chatgptExportFile => 'ChatGPT에서 내보낸 파일';
	@override String get otherFiles => '기타 파일';
	@override String get jsonMarkdownText => 'JSON, Markdown, 텍스트 파일';
	@override String get importing => '가져오는 중...';
	@override String processingFiles({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 파일 처리 중...',
		other: '${count}개 파일 처리 중...',
	);
	@override String savingMemos({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 메모 저장 중...',
		other: '${count}개 메모 저장 중...',
	);
	@override String get importResults => '가져오기 결과';
	@override String memosCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 메모',
		other: '${count}개 메모',
	);
	@override String filesWithErrors({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 파일에 오류 발생',
		other: '${count}개 파일에 오류 발생',
	);
	@override String memosImported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 메모 가져옴',
		other: '${count}개 메모 가져옴',
	);
	@override String get couldNotReadFile => '파일을 읽을 수 없음';
	@override String get parseFailed => '분석 실패';
	@override String get error => '오류';
	@override String get importFailed => '가져오기 실패';
	@override String get parsingClaude => 'Claude 데이터 분석 중...';
	@override String get parsingChatGPT => 'ChatGPT 데이터 분석 중...';
	@override String get formatSynapse => 'Synapse';
	@override String get formatClaude => 'Claude';
	@override String get formatChatGPT => 'ChatGPT';
	@override String get formatMarkdown => 'Markdown';
	@override String get formatText => '텍스트';
	@override String get formatUnknown => '알 수 없음';
}

// Path: webSettings
class _StringsWebSettingsKo extends StringsWebSettingsEn {
	_StringsWebSettingsKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get googleDriveSync => 'Google 드라이브 동기화';
	@override String loggedInAs({required Object email}) => '${email}(으)로 로그인됨';
	@override String get notConnected => '연결되지 않음';
	@override String get checking => '확인 중...';
	@override String get logout => '로그아웃';
	@override String get autoSync => '자동 동기화';
	@override String get autoSyncDesc => '변경 시 자동으로 동기화';
	@override String get syncNow => '지금 동기화';
	@override String get manualSync => '수동으로 동기화 실행';
	@override String get lastSync => '마지막 동기화';
	@override String lastSyncTime({required Object time}) => '마지막 동기화: ${time}';
	@override String get syncComplete => '동기화 완료';
	@override String get syncError => '동기화 오류';
	@override String get syncing => '동기화 중...';
	@override String get justNow => '방금';
	@override String minutesAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}분 전',
		other: '${count}분 전',
	);
	@override String hoursAgo({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}시간 전',
		other: '${count}시간 전',
	);
	@override String get dataManagement => '데이터';
	@override String get exportData => '데이터 내보내기';
	@override String get exportDataDesc => '모든 메모를 JSON으로 내보내기';
	@override String get deleteAllData => '모든 데이터 삭제';
	@override String get deleteAllDataTitle => '모든 데이터 삭제';
	@override String get deleteAllDataDesc => '이 작업은 취소할 수 없습니다';
	@override String get deleteAllDataConfirm => '이 작업은 취소할 수 없습니다. 모든 데이터를 삭제하시겠습니까?';
	@override String memosExported({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 메모 내보냄',
		other: '${count}개 메모 내보냄',
	);
	@override String exportFailed({required Object error}) => '내보내기 실패: ${error}';
	@override String memosDeleted({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 메모 삭제됨',
		other: '${count}개 메모 삭제됨',
	);
	@override String deleteFailed({required Object error}) => '삭제 실패: ${error}';
	@override String get appInfo => '정보';
	@override String get version => '버전';
	@override String get privacyPolicy => '개인정보 처리방침';
	@override String get privacyPolicyDesc => '개인 데이터 처리에 관하여';
	@override String get termsOfService => '서비스 약관';
	@override String get openSourceLicenses => '오픈 소스 라이선스';
	@override String get viewLogs => '로그 보기';
	@override String get viewLogsDesc => '앱 작동 로그 확인';
	@override String get github => 'GitHub';
	@override String get logViewer => '로그 뷰어';
	@override String get refresh => '새로고침';
	@override String get clearLogs => '로그 지우기';
	@override String get logsCleared => '로그 삭제됨';
	@override String get level => '레벨';
	@override String get levelAll => '전체';
	@override String get category => '카테고리';
	@override String get categoryAll => '전체';
	@override String get searchPlaceholder => '검색...';
	@override String entries({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 항목',
		other: '${count}개 항목',
	);
	@override String get noLogs => '로그 없음';
	@override String get message => '메시지';
	@override String get data => '데이터';
	@override String get errorLabel => '오류';
	@override String get systemMode => '시스템 설정 따르기';
	@override String get lightMode => '라이트 모드';
	@override String get darkMode => '다크 모드';
	@override String dateFormat({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}';
}

// Path: settings.import
class _StringsSettingsImportKo extends StringsSettingsImportEn {
	_StringsSettingsImportKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get title => '가져오기';
	@override String get claudeImport => 'Claude 가져오기';
	@override String get chatgptImport => 'ChatGPT 가져오기';
	@override String get importedMemos => '가져온 메모';
	@override String get selectFileToImport => '가져올 파일 선택';
	@override String get importing => '가져오는 중...';
	@override String importComplete({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count,
		one: '${count}개 메모 가져옴',
		other: '${count}개 메모 가져옴',
	);
	@override String get noChanges => '변경 사항 없음';
	@override String get importFailed => '가져오기 실패';
	@override String get importFromClaude => 'Claude에서 채팅 기록 가져오기';
	@override String get claudeInstructions => '[브라우저] claude.ai → 설정 → 개인정보 → 데이터 내보내기\n[데스크톱] 왼쪽 상단 ☰ → 파일 → 설정, 또는 왼쪽 하단 계정 → 설정';
	@override String get openSettingsInBrowser => '브라우저에서 설정 열기';
	@override String get selectClaudeExportFile => 'Claude 내보내기 파일 선택';
}

// Path: settings.sync
class _StringsSettingsSyncKo extends StringsSettingsSyncEn {
	_StringsSettingsSyncKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get title => '동기화';
	@override String get googleDriveSync => 'Google 드라이브 동기화';
	@override String get autoSync => '자동 동기화';
	@override String get lastSync => '마지막 동기화';
	@override String get syncNow => '지금 동기화';
}

// Path: settings.advanced
class _StringsSettingsAdvancedKo extends StringsSettingsAdvancedEn {
	_StringsSettingsAdvancedKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get title => '고급';
	@override String get autoStart => '로그인 시 시작';
	@override String get minimizeToTray => '트레이로 최소화';
	@override String get notifications => '알림';
}

// Path: settings.about
class _StringsSettingsAboutKo extends StringsSettingsAboutEn {
	_StringsSettingsAboutKo._(StringsKo root) : this._root = root, super.internal(root);

	final StringsKo _root; // ignore: unused_field

	// Translations
	@override String get title => '정보';
	@override String get version => '버전';
	@override String get privacy => '개인정보 처리방침';
	@override String get terms => '서비스 약관';
	@override String get licenses => '오픈 소스 라이선스';
}

/// The flat map containing all translations for locale <ko>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on StringsKo {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.name' => 'Synapse',
			'app.tagline' => 'AI 대화, 체계적으로 정리',
			'app.description' => '자동 수집, 정리 및 복습 기능으로 AI 대화를 스마트하게 관리하세요.',
			'common.ok' => '확인',
			'common.cancel' => '취소',
			'common.save' => '저장',
			'common.delete' => '삭제',
			'common.edit' => '편집',
			'common.close' => '닫기',
			'common.copy' => '복사',
			'common.share' => '공유',
			'common.search' => '검색',
			'common.settings' => '설정',
			'common.loading' => '로딩 중...',
			'common.error' => '오류',
			'common.retry' => '다시 시도',
			'common.today' => '오늘',
			'common.yesterday' => '어제',
			'common.messages' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 메시지', other: '${count}개 메시지', ), 
			'emptyState.noResults' => '결과를 찾을 수 없습니다',
			'emptyState.error' => '오류가 발생했습니다',
			'emptyState.noMemos' => '아직 메모가 없습니다',
			'emptyState.noMemosDescription' => 'AI와 대화를 시작하면 메모가 여기에 표시됩니다.',
			'emptyState.startConversation' => '대화 시작',
			'memoCard.pinned' => '고정됨',
			'memoCard.aiSummary' => 'AI 요약',
			'memoCard.summarized' => 'AI가 요약함',
			'memoCard.doubleTapHint' => '두 번 탭하여 열기',
			'flashback.forgot' => '잊음',
			'flashback.hard' => '어려움',
			'flashback.remember' => '기억남',
			'flashback.easy' => '쉬움',
			'flashback.skip' => '건너뛰기',
			'flashback.seen' => '확인함',
			'flashback.completed' => '🎉 오늘의 복습 완료!',
			'flashback.seeYouTomorrow' => '내일 다시 만나요',
			'flashback.review' => '복습',
			'flashback.rediscovery' => '재발견',
			'flashback.timeCapsule' => '타임캡슐',
			'flashback.related' => '관련',
			'settings.title' => '설정',
			'settings.appearance' => '외관',
			'settings.theme' => '테마',
			'settings.themeSystem' => '시스템',
			'settings.themeLight' => '라이트',
			'settings.themeDark' => '다크',
			'settings.language' => '언어',
			'settings.languageSystem' => '시스템',
			'settings.import.title' => '가져오기',
			'settings.import.claudeImport' => 'Claude 가져오기',
			'settings.import.chatgptImport' => 'ChatGPT 가져오기',
			'settings.import.importedMemos' => '가져온 메모',
			'settings.import.selectFileToImport' => '가져올 파일 선택',
			'settings.import.importing' => '가져오는 중...',
			'settings.import.importComplete' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 메모 가져옴', other: '${count}개 메모 가져옴', ), 
			'settings.import.noChanges' => '변경 사항 없음',
			'settings.import.importFailed' => '가져오기 실패',
			'settings.import.importFromClaude' => 'Claude에서 채팅 기록 가져오기',
			'settings.import.claudeInstructions' => '[브라우저] claude.ai → 설정 → 개인정보 → 데이터 내보내기\n[데스크톱] 왼쪽 상단 ☰ → 파일 → 설정, 또는 왼쪽 하단 계정 → 설정',
			'settings.import.openSettingsInBrowser' => '브라우저에서 설정 열기',
			'settings.import.selectClaudeExportFile' => 'Claude 내보내기 파일 선택',
			'settings.sync.title' => '동기화',
			'settings.sync.googleDriveSync' => 'Google 드라이브 동기화',
			'settings.sync.autoSync' => '자동 동기화',
			'settings.sync.lastSync' => '마지막 동기화',
			'settings.sync.syncNow' => '지금 동기화',
			'settings.advanced.title' => '고급',
			'settings.advanced.autoStart' => '로그인 시 시작',
			'settings.advanced.minimizeToTray' => '트레이로 최소화',
			'settings.advanced.notifications' => '알림',
			'settings.about.title' => '정보',
			'settings.about.version' => '버전',
			'settings.about.privacy' => '개인정보 처리방침',
			'settings.about.terms' => '서비스 약관',
			'settings.about.licenses' => '오픈 소스 라이선스',
			'memoDetail.copiedToClipboard' => '대화가 클립보드에 복사됨',
			'memoDetail.copyConversation' => '대화 복사',
			'memoDetail.originalContent' => '원본 콘텐츠',
			'memoDetail.preview' => '미리보기',
			'memoDetail.characters' => ({required Object count}) => '${count}자',
			'notifications.newMemoAdded' => '새 메모 추가됨',
			'notifications.syncComplete' => '동기화 완료',
			'notifications.syncFailed' => '동기화 실패',
			'a11y.pinButton' => '고정',
			'a11y.unpinButton' => '고정 해제',
			'a11y.moreOptions' => '더 많은 옵션',
			'a11y.closeDialog' => '대화 상자 닫기',
			'a11y.searchMemos' => '메모 검색',
			'a11y.searchHint' => '키워드를 입력하여 메모 검색',
			'a11y.clearSearch' => '검색 지우기',
			'navigation.today' => '오늘',
			'navigation.all' => '전체',
			'navigation.flashback' => '복습',
			'navigation.discover' => '발견',
			'navigation.settings' => '설정',
			'actions.import' => '가져오기',
			'actions.close' => '닫기',
			'actions.copyToClipboard' => '클립보드에 복사',
			'actions.copied' => '복사됨!',
			'compression.dialogTitle' => '압축 프롬프트 생성',
			'compression.dialogDescription' => '다른 AI에 대화 컨텍스트를 전달하기 위한 압축 프롬프트를 생성합니다',
			'compression.level' => '압축 수준',
			'compression.levelMinimal' => '최소',
			'compression.levelBalanced' => '균형',
			'compression.levelAggressive' => '적극적',
			'compression.format' => '형식',
			'compression.preview' => '미리보기',
			'compression.originalTokens' => '원본 토큰',
			'compression.compressedTokens' => '압축됨',
			'compression.compressionRatio' => '압축률',
			'compression.reductionRate' => '감소율',
			'compression.characterCount' => ({required Object count}) => '${count}자',
			'today.greetingMorning' => '좋은 아침입니다',
			'today.greetingAfternoon' => '안녕하세요',
			'today.greetingEvening' => '좋은 저녁입니다',
			'today.totalMemos' => '전체 메모',
			'today.todaysMemos' => '오늘의 메모',
			'today.pinned' => '고정됨',
			'today.flashbackTitle' => '오늘의 복습',
			'today.flashbackSubtitle' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개의 복습 카드가 대기 중', other: '${count}개의 복습 카드가 대기 중', ), 
			'today.recentActivity' => '최근 활동',
			'time.justNow' => '방금',
			'time.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}분 전', other: '${count}분 전', ), 
			'time.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}시간 전', other: '${count}시간 전', ), 
			'time.daysAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}일 전', other: '${count}일 전', ), 
			'sort.updatedDesc' => '수정됨 (최신순)',
			'sort.updatedAsc' => '수정됨 (오래된순)',
			'sort.createdDesc' => '생성됨 (최신순)',
			'sort.createdAsc' => '생성됨 (오래된순)',
			'sort.messageCountDesc' => '메시지 (많은순)',
			'sort.messageCountAsc' => '메시지 (적은순)',
			'sort.titleAsc' => '제목 (가-하)',
			'sort.titleDesc' => '제목 (하-가)',
			'filter.active' => '활성',
			'filter.archived' => '보관됨',
			'filter.all' => '전체',
			'filter.allSources' => '모든 소스',
			'filter.allTime' => '전체 기간',
			'filter.today' => '오늘',
			'filter.thisWeek' => '이번 주',
			'filter.thisMonth' => '이번 달',
			'filter.last3Months' => '최근 3개월',
			'banner.todayFlashback' => '🎯 오늘의 복습',
			'banner.itemsRemaining' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 항목', other: '${count}개 항목', ), 
			'import.title' => '파일 가져오기',
			'import.supportedFormats' => '지원 형식',
			'import.synapseFormat' => 'Synapse 형식',
			'import.synapseFormatDesc' => 'Synapse에서 내보낸 백업 파일',
			'import.markdownText' => 'Markdown / 텍스트',
			'import.markdownTextDesc' => '대화 스타일의 Markdown 또는 텍스트 파일',
			'import.importFromClaude' => 'Claude에서 가져오기',
			'import.claudeBrowserInstructions' => '[브라우저] claude.ai → 설정 → 개인정보 → 데이터 내보내기',
			'import.claudeDesktopInstructions' => '[데스크톱] 왼쪽 상단 ☰ → 파일 → 설정 → 개인정보 → 데이터 내보내기',
			'import.selectConversationsJson' => 'conversations.json 선택',
			'import.claudeExportFile' => 'Claude에서 내보낸 파일',
			'import.importFromChatGPT' => 'ChatGPT에서 가져오기',
			'import.chatgptInstructions1' => '1. chatgpt.com → 왼쪽 상단 이름 → 설정',
			'import.chatgptInstructions2' => '2. 데이터 제어 → 데이터 내보내기',
			'import.chatgptInstructions3' => '3. 이메일에서 ZIP 압축 해제 후 conversations.json 선택',
			'import.chatgptExportFile' => 'ChatGPT에서 내보낸 파일',
			'import.otherFiles' => '기타 파일',
			'import.jsonMarkdownText' => 'JSON, Markdown, 텍스트 파일',
			'import.importing' => '가져오는 중...',
			'import.processingFiles' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 파일 처리 중...', other: '${count}개 파일 처리 중...', ), 
			'import.savingMemos' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 메모 저장 중...', other: '${count}개 메모 저장 중...', ), 
			'import.importResults' => '가져오기 결과',
			'import.memosCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 메모', other: '${count}개 메모', ), 
			'import.filesWithErrors' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 파일에 오류 발생', other: '${count}개 파일에 오류 발생', ), 
			'import.memosImported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 메모 가져옴', other: '${count}개 메모 가져옴', ), 
			'import.couldNotReadFile' => '파일을 읽을 수 없음',
			'import.parseFailed' => '분석 실패',
			'import.error' => '오류',
			'import.importFailed' => '가져오기 실패',
			'import.parsingClaude' => 'Claude 데이터 분석 중...',
			'import.parsingChatGPT' => 'ChatGPT 데이터 분석 중...',
			'import.formatSynapse' => 'Synapse',
			'import.formatClaude' => 'Claude',
			'import.formatChatGPT' => 'ChatGPT',
			'import.formatMarkdown' => 'Markdown',
			'import.formatText' => '텍스트',
			'import.formatUnknown' => '알 수 없음',
			'webSettings.googleDriveSync' => 'Google 드라이브 동기화',
			'webSettings.loggedInAs' => ({required Object email}) => '${email}(으)로 로그인됨',
			'webSettings.notConnected' => '연결되지 않음',
			'webSettings.checking' => '확인 중...',
			'webSettings.logout' => '로그아웃',
			'webSettings.autoSync' => '자동 동기화',
			'webSettings.autoSyncDesc' => '변경 시 자동으로 동기화',
			'webSettings.syncNow' => '지금 동기화',
			'webSettings.manualSync' => '수동으로 동기화 실행',
			'webSettings.lastSync' => '마지막 동기화',
			'webSettings.lastSyncTime' => ({required Object time}) => '마지막 동기화: ${time}',
			'webSettings.syncComplete' => '동기화 완료',
			'webSettings.syncError' => '동기화 오류',
			'webSettings.syncing' => '동기화 중...',
			'webSettings.justNow' => '방금',
			'webSettings.minutesAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}분 전', other: '${count}분 전', ), 
			'webSettings.hoursAgo' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}시간 전', other: '${count}시간 전', ), 
			'webSettings.dataManagement' => '데이터',
			'webSettings.exportData' => '데이터 내보내기',
			'webSettings.exportDataDesc' => '모든 메모를 JSON으로 내보내기',
			'webSettings.deleteAllData' => '모든 데이터 삭제',
			'webSettings.deleteAllDataTitle' => '모든 데이터 삭제',
			'webSettings.deleteAllDataDesc' => '이 작업은 취소할 수 없습니다',
			'webSettings.deleteAllDataConfirm' => '이 작업은 취소할 수 없습니다. 모든 데이터를 삭제하시겠습니까?',
			'webSettings.memosExported' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 메모 내보냄', other: '${count}개 메모 내보냄', ), 
			'webSettings.exportFailed' => ({required Object error}) => '내보내기 실패: ${error}',
			'webSettings.memosDeleted' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 메모 삭제됨', other: '${count}개 메모 삭제됨', ), 
			'webSettings.deleteFailed' => ({required Object error}) => '삭제 실패: ${error}',
			'webSettings.appInfo' => '정보',
			'webSettings.version' => '버전',
			'webSettings.privacyPolicy' => '개인정보 처리방침',
			'webSettings.privacyPolicyDesc' => '개인 데이터 처리에 관하여',
			'webSettings.termsOfService' => '서비스 약관',
			'webSettings.openSourceLicenses' => '오픈 소스 라이선스',
			'webSettings.viewLogs' => '로그 보기',
			'webSettings.viewLogsDesc' => '앱 작동 로그 확인',
			'webSettings.github' => 'GitHub',
			'webSettings.logViewer' => '로그 뷰어',
			'webSettings.refresh' => '새로고침',
			'webSettings.clearLogs' => '로그 지우기',
			'webSettings.logsCleared' => '로그 삭제됨',
			'webSettings.level' => '레벨',
			'webSettings.levelAll' => '전체',
			'webSettings.category' => '카테고리',
			'webSettings.categoryAll' => '전체',
			'webSettings.searchPlaceholder' => '검색...',
			'webSettings.entries' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ko'))(count, one: '${count}개 항목', other: '${count}개 항목', ), 
			'webSettings.noLogs' => '로그 없음',
			'webSettings.message' => '메시지',
			'webSettings.data' => '데이터',
			'webSettings.errorLabel' => '오류',
			'webSettings.systemMode' => '시스템 설정 따르기',
			'webSettings.lightMode' => '라이트 모드',
			'webSettings.darkMode' => '다크 모드',
			'webSettings.dateFormat' => ({required Object month, required Object day, required Object hour, required Object minute}) => '${month}/${day} ${hour}:${minute}',
			_ => null,
		};
	}
}
