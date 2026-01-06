import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

void main() {
  group('FlashbackCardWidget', () {
    late AIMemo testMemo;

    setUp(() {
      testMemo = _createTestMemo();
    });

    testWidgets('タイトルが表示される', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 400,
              child: FlashbackCardWidget(
                memo: testMemo,
                type: FlashbackType.spacedRepetition,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Test Memo Title'), findsOneWidget);
    });

    testWidgets('onTap コールバックが呼び出される', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 400,
              child: FlashbackCardWidget(
                memo: testMemo,
                type: FlashbackType.spacedRepetition,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(FlashbackCardWidget));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('spacedRepetition タイプで評価ボタンが表示される', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 500,
              child: FlashbackCardWidget(
                memo: testMemo,
                type: FlashbackType.spacedRepetition,
                onRating: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Forgot'), findsOneWidget);
      expect(find.text('Hard'), findsOneWidget);
      expect(find.text('Remember'), findsOneWidget);
      expect(find.text('Easy'), findsOneWidget);
    });

    testWidgets('onRating がないと評価ボタンは非表示', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 500,
              child: FlashbackCardWidget(
                memo: testMemo,
                type: FlashbackType.spacedRepetition,
                // onRating is null
              ),
            ),
          ),
        ),
      );

      expect(find.text('Forgot'), findsNothing);
    });

    testWidgets('serendipity タイプでは評価ボタンが非表示', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 500,
              child: FlashbackCardWidget(
                memo: testMemo,
                type: FlashbackType.serendipity,
                onRating: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Forgot'), findsNothing);
    });

    testWidgets('カスタムラベルが表示される', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 400,
              child: FlashbackCardWidget(
                memo: testMemo,
                type: FlashbackType.timeCapsule,
                label: '1年前の今日',
              ),
            ),
          ),
        ),
      );

      expect(find.text('1年前の今日'), findsOneWidget);
    });

    testWidgets('日付が正しくフォーマットされる', (tester) async {
      final memoWithDate = _createTestMemo(
        capturedAt: DateTime(2024, 3, 15),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 400,
              child: FlashbackCardWidget(
                memo: memoWithDate,
                type: FlashbackType.spacedRepetition,
              ),
            ),
          ),
        ),
      );

      expect(find.text('2024/3/15'), findsOneWidget);
    });

    testWidgets('メッセージ数が表示される', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 400,
              child: FlashbackCardWidget(
                memo: testMemo,
                type: FlashbackType.spacedRepetition,
              ),
            ),
          ),
        ),
      );

      // testMemo には 2 つのメッセージがある
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('評価ボタンをタップすると onRating が呼ばれる', (tester) async {
      ReviewRating? receivedRating;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 500,
              child: FlashbackCardWidget(
                memo: testMemo,
                type: FlashbackType.spacedRepetition,
                onRating: (rating) => receivedRating = rating,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Easy'));
      await tester.pumpAndSettle();

      expect(receivedRating, ReviewRating.easy);
    });
  });

  group('FlashbackType', () {
    test('すべての FlashbackType が定義されている', () {
      expect(FlashbackType.values, contains(FlashbackType.spacedRepetition));
      expect(FlashbackType.values, contains(FlashbackType.serendipity));
      expect(FlashbackType.values, contains(FlashbackType.timeCapsule));
      expect(FlashbackType.values, contains(FlashbackType.relatedDiscovery));
    });
  });

  group('ReviewRating', () {
    test('すべての ReviewRating が定義されている', () {
      expect(ReviewRating.values, contains(ReviewRating.again));
      expect(ReviewRating.values, contains(ReviewRating.hard));
      expect(ReviewRating.values, contains(ReviewRating.good));
      expect(ReviewRating.values, contains(ReviewRating.easy));
    });
  });
}

AIMemo _createTestMemo({
  DateTime? capturedAt,
}) {
  final now = capturedAt ?? DateTime.now();
  return AIMemo(
    id: 'test-id',
    title: 'Test Memo Title',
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
