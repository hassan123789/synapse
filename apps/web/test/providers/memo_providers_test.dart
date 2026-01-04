import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_web/providers/memo_providers.dart';

void main() {
  group('SortOptionNotifier', () {
    test('初期値は updatedDesc', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final sortOption = container.read(sortOptionProvider);

      expect(sortOption, MemoSortOption.updatedDesc);
    });

    test('set で値を変更できる', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(sortOptionProvider.notifier).set(MemoSortOption.titleAsc);

      expect(container.read(sortOptionProvider), MemoSortOption.titleAsc);
    });
  });

  group('SearchQueryNotifier', () {
    test('初期値は空文字', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final query = container.read(searchQueryProvider);

      expect(query, '');
    });

    test('setImmediate で即座に値を設定', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(searchQueryProvider.notifier).setImmediate('test query');

      expect(container.read(searchQueryProvider), 'test query');
    });

    test('clear で空文字にリセット', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(searchQueryProvider.notifier).setImmediate('test');
      container.read(searchQueryProvider.notifier).clear();

      expect(container.read(searchQueryProvider), '');
    });
  });

  group('DailyFlashbackData', () {
    test('itemCount がアイテム数を返す', () {
      final data = DailyFlashbackData(
        items: [
          FlashbackItem(
            memoId: 'memo1',
            type: FlashbackType.serendipity,
            priority: 1.0,
          ),
          FlashbackItem(
            memoId: 'memo2',
            type: FlashbackType.timeCapsule,
            priority: 0.8,
          ),
        ],
        memos: [],
        generatedAt: DateTime(2024, 1, 1),
      );

      expect(data.itemCount, 2);
    });

    test('getMemo で指定IDのメモを取得', () {
      final now = DateTime(2024, 1, 1);
      final memo = AIMemo(
        id: 'memo1',
        title: 'Test Memo',
        source: const AISource(
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
        ),
        messages: [],
        createdAt: now,
        updatedAt: now,
        capturedAt: now,
      );

      final data = DailyFlashbackData(
        items: [],
        memos: [memo],
        generatedAt: now,
      );

      expect(data.getMemo('memo1'), memo);
      expect(data.getMemo('unknown'), isNull);
    });
  });

  group('FlashbackSessionState', () {
    test('デフォルト値が正しい', () {
      const state = FlashbackSessionState();

      expect(state.currentIndex, 0);
      expect(state.completedMemoIds, isEmpty);
      expect(state.isCompleted, isFalse);
    });

    test('copyWith が正しく動作', () {
      const original = FlashbackSessionState();

      final copied = original.copyWith(
        currentIndex: 5,
        completedMemoIds: {'memo1', 'memo2'},
        isCompleted: true,
      );

      expect(copied.currentIndex, 5);
      expect(copied.completedMemoIds, {'memo1', 'memo2'});
      expect(copied.isCompleted, isTrue);
    });
  });

  group('FlashbackSessionNotifier', () {
    test('初期状態が正しい', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(flashbackSessionProvider);

      expect(state.currentIndex, 0);
      expect(state.isCompleted, isFalse);
    });

    test('reset でセッションをリセット', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // 状態を変更
      container.read(flashbackSessionProvider.notifier).markCompleted();
      expect(container.read(flashbackSessionProvider).isCompleted, isTrue);

      // リセット
      container.read(flashbackSessionProvider.notifier).reset();

      expect(container.read(flashbackSessionProvider).currentIndex, 0);
      expect(container.read(flashbackSessionProvider).isCompleted, isFalse);
    });

    test('markCompleted でセッション完了', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(flashbackSessionProvider.notifier).markCompleted();

      expect(container.read(flashbackSessionProvider).isCompleted, isTrue);
    });
  });
}
