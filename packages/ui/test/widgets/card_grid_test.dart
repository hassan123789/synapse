import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

void main() {
  group('CardGrid', () {
    late List<AIMemo> testMemos;

    setUp(() {
      testMemos = [
        _createTestMemo('1', 'First Memo'),
        _createTestMemo('2', 'Second Memo'),
        _createTestMemo('3', 'Third Memo'),
      ];
    });

    testWidgets('すべてのメモが表示される', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CardGrid(memos: testMemos),
          ),
        ),
      );

      expect(find.text('First Memo'), findsOneWidget);
      expect(find.text('Second Memo'), findsOneWidget);
      expect(find.text('Third Memo'), findsOneWidget);
    });

    testWidgets('メモをタップすると onMemoTap が呼ばれる', (tester) async {
      AIMemo? tappedMemo;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CardGrid(
              memos: testMemos,
              onMemoTap: (memo) => tappedMemo = memo,
            ),
          ),
        ),
      );

      await tester.tap(find.text('First Memo'));
      await tester.pumpAndSettle();

      expect(tappedMemo?.id, '1');
    });

    testWidgets('空のリストでは何も表示されない', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CardGrid(memos: []),
          ),
        ),
      );

      expect(find.byType(MemoCard), findsNothing);
    });

    testWidgets('minCardWidth を設定できる', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CardGrid(
              memos: testMemos,
              minCardWidth: 300,
            ),
          ),
        ),
      );

      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('spacing を設定できる', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CardGrid(
              memos: testMemos,
              spacing: 24,
            ),
          ),
        ),
      );

      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('レスポンシブレイアウトが適用される', (tester) async {
      // 狭い画面
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CardGrid(
              memos: testMemos,
            ),
          ),
        ),
      );

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      // 400 / 250 = 1.6 → floor = 1, clamp(1, 4) = 1
      expect(delegate.crossAxisCount, 1);
    });
  });

  group('EmptyMemoState', () {
    testWidgets('デフォルトのタイトルが表示される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyMemoState(),
          ),
        ),
      );

      expect(find.text('No memos yet'), findsOneWidget);
    });

    testWidgets('デフォルトのサブタイトルが表示される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyMemoState(),
          ),
        ),
      );

      expect(
        find.text('Start a conversation with an AI to capture it here'),
        findsOneWidget,
      );
    });

    testWidgets('カスタムタイトルを設定できる', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyMemoState(title: 'Custom Title'),
          ),
        ),
      );

      expect(find.text('Custom Title'), findsOneWidget);
    });

    testWidgets('カスタムサブタイトルを設定できる', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyMemoState(subtitle: 'Custom Subtitle'),
          ),
        ),
      );

      expect(find.text('Custom Subtitle'), findsOneWidget);
    });

    testWidgets('カスタムアイコンを設定できる', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyMemoState(icon: Icons.search),
          ),
        ),
      );

      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('デフォルトアイコンは lightbulb_outline', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyMemoState(),
          ),
        ),
      );

      expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
    });
  });
}

AIMemo _createTestMemo(String id, String title) {
  final now = DateTime.now();
  return AIMemo(
    id: id,
    title: title,
    source: const AISource(
      platform: AIPlatform.copilot,
      client: AIClient.vscode,
    ),
    messages: const [
      Message(role: MessageRole.user, content: 'Test message'),
    ],
    createdAt: now,
    updatedAt: now,
    capturedAt: now,
  );
}
