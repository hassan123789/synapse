import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_desktop/providers/memo_providers.dart';

void main() {
  group('SortOptionNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('初期値は updatedDesc', () {
      final sortOption = container.read(sortOptionProvider);
      expect(sortOption, MemoSortOption.updatedDesc);
    });

    test('set() でソートオプションを変更できる', () {
      final notifier = container.read(sortOptionProvider.notifier);
      notifier.set(MemoSortOption.createdDesc);

      expect(container.read(sortOptionProvider), MemoSortOption.createdDesc);
    });

    test('複数回変更できる', () {
      final notifier = container.read(sortOptionProvider.notifier);

      notifier.set(MemoSortOption.titleAsc);
      expect(container.read(sortOptionProvider), MemoSortOption.titleAsc);

      notifier.set(MemoSortOption.titleDesc);
      expect(container.read(sortOptionProvider), MemoSortOption.titleDesc);
    });
  });

  group('SearchQueryNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('初期値は空文字', () {
      final query = container.read(searchQueryProvider);
      expect(query, '');
    });

    test('setImmediate() で即座にクエリを設定できる', () {
      final notifier = container.read(searchQueryProvider.notifier);
      notifier.setImmediate('test query');

      expect(container.read(searchQueryProvider), 'test query');
    });

    test('clear() でクエリをクリアできる', () {
      final notifier = container.read(searchQueryProvider.notifier);
      notifier.setImmediate('test');
      notifier.clear();

      expect(container.read(searchQueryProvider), '');
    });

    test('set() は debounce される', () async {
      final notifier = container.read(searchQueryProvider.notifier);
      notifier.set('debounced query');

      // 即座には反映されない
      expect(container.read(searchQueryProvider), '');

      // 300ms後に反映される
      await Future<void>.delayed(const Duration(milliseconds: 350));
      expect(container.read(searchQueryProvider), 'debounced query');
    });
  });

  group('FilterOptionNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('初期値は active', () {
      final filterOption = container.read(filterOptionProvider);
      expect(filterOption, MemoFilterOption.active);
    });

    test('set() でフィルターオプションを変更できる', () {
      final notifier = container.read(filterOptionProvider.notifier);
      notifier.set(MemoFilterOption.archived);

      expect(container.read(filterOptionProvider), MemoFilterOption.archived);
    });
  });

  group('SourceFilterNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('初期値は all', () {
      final sourceFilter = container.read(sourceFilterProvider);
      expect(sourceFilter, SourceFilterOption.all);
    });

    test('set() でソースフィルターを変更できる', () {
      final notifier = container.read(sourceFilterProvider.notifier);
      notifier.set(SourceFilterOption.copilot);

      expect(container.read(sourceFilterProvider), SourceFilterOption.copilot);
    });
  });

  group('DateRangeFilterNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('初期値は all', () {
      final dateFilter = container.read(dateRangeFilterProvider);
      expect(dateFilter, DateRangeFilterOption.all);
    });

    test('set() で日付範囲フィルターを変更できる', () {
      final notifier = container.read(dateRangeFilterProvider.notifier);
      notifier.set(DateRangeFilterOption.today);

      expect(
        container.read(dateRangeFilterProvider),
        DateRangeFilterOption.today,
      );
    });
  });

  group('DateRangeFilterOption', () {
    test('all は startDate が null', () {
      expect(DateRangeFilterOption.all.startDate, isNull);
    });

    test('today は本日の開始時刻を返す', () {
      final now = DateTime.now();
      final startDate = DateRangeFilterOption.today.startDate!;

      expect(startDate.year, now.year);
      expect(startDate.month, now.month);
      expect(startDate.day, now.day);
      expect(startDate.hour, 0);
      expect(startDate.minute, 0);
      expect(startDate.second, 0);
    });

    test('thisMonth は今月の1日を返す', () {
      final now = DateTime.now();
      final startDate = DateRangeFilterOption.thisMonth.startDate!;

      expect(startDate.year, now.year);
      expect(startDate.month, now.month);
      expect(startDate.day, 1);
    });
  });

  group('SourceFilterOption', () {
    test('all は platform が null', () {
      expect(SourceFilterOption.all.platform, isNull);
    });

    test('copilot は AIPlatform.copilot を返す', () {
      expect(SourceFilterOption.copilot.platform, AIPlatform.copilot);
    });

    test('claudeDesktop は AIPlatform.claude を返す', () {
      expect(SourceFilterOption.claudeDesktop.platform, AIPlatform.claude);
    });

    test('chatgpt は AIPlatform.chatgpt を返す', () {
      expect(SourceFilterOption.chatgpt.platform, AIPlatform.chatgpt);
    });
  });

  group('MemoFilterOption', () {
    setUpAll(() {
      // ローカライズを日本語に設定
      LocaleSettings.setLocale(AppLocale.ja);
    });

    test('ラベルが正しい', () {
      expect(MemoFilterOption.active.label, t.filter.active);
      expect(MemoFilterOption.archived.label, t.filter.archived);
      expect(MemoFilterOption.all.label, t.filter.all);
    });
  });

  group('applyAllFilters', () {
    final testMemos = [
      _createTestMemo(
        id: '1',
        platform: AIPlatform.copilot,
        isArchived: false,
        updatedAt: DateTime.now(),
      ),
      _createTestMemo(
        id: '2',
        platform: AIPlatform.claude,
        isArchived: false,
        updatedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      _createTestMemo(
        id: '3',
        platform: AIPlatform.chatgpt,
        isArchived: true,
        updatedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      _createTestMemo(
        id: '4',
        platform: AIPlatform.copilot,
        isArchived: true,
        updatedAt: DateTime.now(),
      ),
    ];

    test('フィルターなしで全メモを返す', () {
      final result = applyAllFilters(
        testMemos,
        sourceFilter: SourceFilterOption.all,
        dateFilter: DateRangeFilterOption.all,
        archiveFilter: MemoFilterOption.all,
      );

      expect(result.length, 4);
    });

    test('ソースフィルターで絞り込める', () {
      final result = applyAllFilters(
        testMemos,
        sourceFilter: SourceFilterOption.copilot,
        dateFilter: DateRangeFilterOption.all,
        archiveFilter: MemoFilterOption.all,
      );

      expect(result.length, 2);
      expect(
        result.every((m) => m.source.platform == AIPlatform.copilot),
        isTrue,
      );
    });

    test('アーカイブフィルター: active のみ', () {
      final result = applyAllFilters(
        testMemos,
        sourceFilter: SourceFilterOption.all,
        dateFilter: DateRangeFilterOption.all,
        archiveFilter: MemoFilterOption.active,
      );

      expect(result.every((m) => !m.isArchived), isTrue);
    });

    test('アーカイブフィルター: archived のみ', () {
      final result = applyAllFilters(
        testMemos,
        sourceFilter: SourceFilterOption.all,
        dateFilter: DateRangeFilterOption.all,
        archiveFilter: MemoFilterOption.archived,
      );

      expect(result.every((m) => m.isArchived), isTrue);
    });

    test('複数フィルターを組み合わせられる', () {
      final result = applyAllFilters(
        testMemos,
        sourceFilter: SourceFilterOption.copilot,
        dateFilter: DateRangeFilterOption.all,
        archiveFilter: MemoFilterOption.active,
      );

      expect(result.length, 1);
      expect(result.first.id, '1');
    });
  });

  group('DailyFlashbackData', () {
    test('itemCount を正しく返す', () {
      final data = DailyFlashbackData(
        items: const [
          FlashbackItem(
            memoId: '1',
            type: FlashbackType.spacedRepetition,
            priority: 1,
          ),
          FlashbackItem(
            memoId: '2',
            type: FlashbackType.serendipity,
            priority: 2,
          ),
        ],
        memos: const [],
        generatedAt: DateTime(2024, 1, 1),
      );

      expect(data.itemCount, 2);
    });

    test('getMemo で対応するメモを取得できる', () {
      final memo = _createTestMemo(id: 'test-memo');
      final data = DailyFlashbackData(
        items: const [],
        memos: [memo],
        generatedAt: DateTime.now(),
      );

      expect(data.getMemo('test-memo')?.id, 'test-memo');
      expect(data.getMemo('non-existent'), isNull);
    });
  });

  group('FlashbackSessionState', () {
    test('初期値が正しい', () {
      const state = FlashbackSessionState();
      expect(state.currentIndex, 0);
      expect(state.completedMemoIds, isEmpty);
      expect(state.isCompleted, isFalse);
    });

    test('copyWith で値を更新できる', () {
      const state = FlashbackSessionState();
      final updated = state.copyWith(
        currentIndex: 5,
        completedMemoIds: {'memo-1', 'memo-2'},
        isCompleted: true,
      );

      expect(updated.currentIndex, 5);
      expect(updated.completedMemoIds, {'memo-1', 'memo-2'});
      expect(updated.isCompleted, isTrue);
    });

    test('copyWith で部分的に更新できる', () {
      const state = FlashbackSessionState(currentIndex: 3);
      final updated = state.copyWith(isCompleted: true);

      expect(updated.currentIndex, 3);
      expect(updated.isCompleted, isTrue);
    });
  });
}

AIMemo _createTestMemo({
  String id = 'test-id',
  AIPlatform platform = AIPlatform.copilot,
  bool isArchived = false,
  DateTime? updatedAt,
}) {
  final now = updatedAt ?? DateTime.now();
  return AIMemo(
    id: id,
    title: 'Test Memo',
    source: AISource(platform: platform, client: AIClient.desktop),
    messages: const [Message(role: MessageRole.user, content: 'Test')],
    createdAt: now,
    updatedAt: now,
    capturedAt: now,
    isArchived: isArchived,
  );
}
