import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

void main() {
  group('FlashbackCardSwiper', () {
    late List<AIMemo> testMemos;

    setUp(() {
      testMemos = [
        _createTestMemo(id: 'memo-1', title: 'Test Memo 1'),
        _createTestMemo(id: 'memo-2', title: 'Test Memo 2'),
        _createTestMemo(id: 'memo-3', title: 'Test Memo 3'),
      ];
    });

    Widget buildApp({
      required List<AIMemo> memos,
      required List<FlashbackItem> items,
      void Function(String memoId, ReviewRating rating)? onRating,
      void Function(AIMemo memo)? onMemoTap,
      VoidCallback? onComplete,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 600,
            child: FlashbackCardSwiper(
              memos: memos,
              items: items,
              onRating: onRating,
              onMemoTap: onMemoTap,
              onComplete: onComplete,
            ),
          ),
        ),
      );
    }

    testWidgets('空のリストで完了メッセージが表示される', (tester) async {
      await tester.pumpWidget(buildApp(memos: testMemos, items: []));

      expect(find.text("🎉 Today's flashback is complete!"), findsOneWidget);
      expect(find.text('See you again tomorrow'), findsOneWidget);
    });

    testWidgets('最初のカードが正しく表示される', (tester) async {
      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.spacedRepetition,
        ),
      ];

      await tester.pumpWidget(buildApp(memos: testMemos, items: items));

      expect(find.text('Test Memo 1'), findsOneWidget);
      expect(find.text('1/1'), findsOneWidget);
    });

    testWidgets('プログレスバーが表示される', (tester) async {
      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.spacedRepetition,
        ),
        const FlashbackItem(
          memoId: 'memo-2',
          type: FlashbackType.spacedRepetition,
        ),
      ];

      await tester.pumpWidget(buildApp(memos: testMemos, items: items));

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
    });

    testWidgets('spacedRepetition タイプで評価ボタンが表示される', (tester) async {
      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.spacedRepetition,
        ),
      ];

      await tester.pumpWidget(buildApp(memos: testMemos, items: items));

      // 評価ボタン（FlashbackCardWidget 内）
      expect(find.text('Forgot'), findsOneWidget);
    });

    testWidgets('非 spacedRepetition タイプでスキップボタンが表示される', (tester) async {
      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.serendipity,
        ),
      ];

      await tester.pumpWidget(buildApp(memos: testMemos, items: items));

      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Seen'), findsOneWidget);
    });

    testWidgets('スキップボタンで次のカードへ移動', (tester) async {
      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.serendipity,
        ),
        const FlashbackItem(
          memoId: 'memo-2',
          type: FlashbackType.serendipity,
        ),
      ];

      await tester.pumpWidget(buildApp(memos: testMemos, items: items));

      expect(find.text('Test Memo 1'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Test Memo 2'), findsOneWidget);
      expect(find.text('2/2'), findsOneWidget);
    });

    testWidgets('見たボタンで onRating が呼ばれる', (tester) async {
      String? ratedMemoId;
      ReviewRating? receivedRating;

      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.serendipity,
        ),
      ];

      await tester.pumpWidget(
        buildApp(
          memos: testMemos,
          items: items,
          onRating: (memoId, rating) {
            ratedMemoId = memoId;
            receivedRating = rating;
          },
        ),
      );

      await tester.tap(find.text('Seen'));
      await tester.pumpAndSettle();

      expect(ratedMemoId, 'memo-1');
      expect(receivedRating, ReviewRating.good);
    });

    testWidgets('すべて完了で onComplete が呼ばれる', (tester) async {
      var completed = false;

      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.serendipity,
        ),
      ];

      await tester.pumpWidget(
        buildApp(
          memos: testMemos,
          items: items,
          onComplete: () => completed = true,
        ),
      );

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(completed, isTrue);
    });

    testWidgets('カードタップで onMemoTap が呼ばれる', (tester) async {
      AIMemo? tappedMemo;

      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.spacedRepetition,
        ),
      ];

      await tester.pumpWidget(
        buildApp(
          memos: testMemos,
          items: items,
          onMemoTap: (memo) => tappedMemo = memo,
        ),
      );

      await tester.tap(find.byType(FlashbackCardWidget));
      await tester.pumpAndSettle();

      expect(tappedMemo?.id, 'memo-1');
    });

    testWidgets('メモが見つからない場合は次のカードへ', (tester) async {
      final items = [
        const FlashbackItem(
          memoId: 'non-existent',
          type: FlashbackType.spacedRepetition,
        ),
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.spacedRepetition,
        ),
      ];

      await tester.pumpWidget(buildApp(memos: testMemos, items: items));
      await tester.pumpAndSettle();

      // 存在しないメモはスキップされ、次のカードが表示される
      expect(find.text('Test Memo 1'), findsOneWidget);
    });

    testWidgets('ラベルが表示される', (tester) async {
      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.timeCapsule,
          label: '1年前の今日',
        ),
      ];

      await tester.pumpWidget(buildApp(memos: testMemos, items: items));

      expect(find.text('1年前の今日'), findsOneWidget);
    });

    testWidgets('複数のカードを順番に表示できる', (tester) async {
      final items = [
        const FlashbackItem(
          memoId: 'memo-1',
          type: FlashbackType.serendipity,
        ),
        const FlashbackItem(
          memoId: 'memo-2',
          type: FlashbackType.serendipity,
        ),
        const FlashbackItem(
          memoId: 'memo-3',
          type: FlashbackType.serendipity,
        ),
      ];

      var completedCount = 0;

      await tester.pumpWidget(
        buildApp(
          memos: testMemos,
          items: items,
          onComplete: () => completedCount++,
        ),
      );

      expect(find.text('1/3'), findsOneWidget);

      // 1st card
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('2/3'), findsOneWidget);

      // 2nd card
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('3/3'), findsOneWidget);

      // 3rd card (last)
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(completedCount, 1);
    });
  });

  group('FlashbackItem', () {
    test('正しく作成される', () {
      const item = FlashbackItem(
        memoId: 'test-memo',
        type: FlashbackType.spacedRepetition,
        label: 'Test Label',
        priority: 1.5,
      );

      expect(item.memoId, 'test-memo');
      expect(item.type, FlashbackType.spacedRepetition);
      expect(item.label, 'Test Label');
      expect(item.priority, 1.5);
    });

    test('すべての FlashbackType が定義されている', () {
      expect(FlashbackType.values, contains(FlashbackType.spacedRepetition));
      expect(FlashbackType.values, contains(FlashbackType.serendipity));
      expect(FlashbackType.values, contains(FlashbackType.timeCapsule));
      expect(FlashbackType.values, contains(FlashbackType.relatedDiscovery));
    });
  });
}

AIMemo _createTestMemo({
  required String id,
  required String title,
}) {
  final now = DateTime.now();
  return AIMemo(
    id: id,
    title: title,
    source: const AISource(
      platform: AIPlatform.copilot,
      client: AIClient.vscode,
    ),
    messages: const [
      Message(role: MessageRole.user, content: 'Hello'),
      Message(role: MessageRole.assistant, content: 'Hi there!'),
    ],
    createdAt: now,
    updatedAt: now,
    capturedAt: now,
  );
}
