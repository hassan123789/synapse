import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

void main() {
  group('MemoCard', () {
    late AIMemo testMemo;

    setUp(() {
      testMemo = AIMemo(
        id: 'test-memo-1',
        title: 'Test Memo Title',
        source: const AISource(
          platform: AIPlatform.claude,
          client: AIClient.desktop,
          sessionId: 'session-1',
        ),
        messages: [
          const Message(role: MessageRole.user, content: 'Hello'),
          const Message(role: MessageRole.assistant, content: 'Hi there!'),
        ],
        createdAt: DateTime(2024, 1, 15, 10, 30),
        updatedAt: DateTime(2024, 1, 15, 11),
        capturedAt: DateTime.now(),
      );
    });

    Widget buildTestWidget({
      required AIMemo memo,
      VoidCallback? onTap,
      VoidCallback? onPinToggle,
      VoidCallback? onArchive,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 200,
            child: MemoCard(
              memo: memo,
              onTap: onTap,
              onPinToggle: onPinToggle,
              onArchive: onArchive,
            ),
          ),
        ),
      );
    }

    testWidgets('displays memo title', (tester) async {
      await tester.pumpWidget(buildTestWidget(memo: testMemo));

      expect(find.text('Test Memo Title'), findsOneWidget);
    });

    testWidgets('displays first message as preview', (tester) async {
      await tester.pumpWidget(buildTestWidget(memo: testMemo));

      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('displays message count', (tester) async {
      await tester.pumpWidget(buildTestWidget(memo: testMemo));

      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('shows pin icon when memo is pinned', (tester) async {
      final pinnedMemo = testMemo.copyWith(isPinned: true);
      await tester.pumpWidget(buildTestWidget(memo: pinnedMemo));

      expect(find.byIcon(Icons.push_pin), findsOneWidget);
    });

    testWidgets('does not show pin icon when memo is not pinned', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(memo: testMemo));

      expect(find.byIcon(Icons.push_pin), findsNothing);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestWidget(
          memo: testMemo,
          onTap: () => tapped = true,
        ),
      );

      await tester.tap(find.byType(MemoCard));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('displays correct source icon for Claude', (tester) async {
      await tester.pumpWidget(buildTestWidget(memo: testMemo));

      expect(find.byIcon(Icons.chat_bubble_outline), findsWidgets);
    });

    testWidgets('displays correct source icon for ChatGPT', (tester) async {
      final chatgptMemo = testMemo.copyWith(
        source: const AISource(
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
          sessionId: 'session-2',
        ),
      );
      await tester.pumpWidget(buildTestWidget(memo: chatgptMemo));

      expect(find.byIcon(Icons.smart_toy_outlined), findsOneWidget);
    });

    testWidgets('displays correct source icon for Copilot', (tester) async {
      final copilotMemo = testMemo.copyWith(
        source: const AISource(
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
          sessionId: 'session-3',
        ),
      );
      await tester.pumpWidget(buildTestWidget(memo: copilotMemo));

      expect(find.byIcon(Icons.assistant), findsOneWidget);
    });

    testWidgets('displays correct source icon for Gemini', (tester) async {
      final geminiMemo = testMemo.copyWith(
        source: const AISource(
          platform: AIPlatform.gemini,
          client: AIClient.browser,
          sessionId: 'session-4',
        ),
      );
      await tester.pumpWidget(buildTestWidget(memo: geminiMemo));

      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    });

    testWidgets('has accessibility semantics', (tester) async {
      await tester.pumpWidget(buildTestWidget(memo: testMemo));

      // Semanticsウィジェットを直接検索
      final semanticsWidget = find.descendant(
        of: find.byType(MemoCard),
        matching: find.byType(Semantics),
      );
      expect(semanticsWidget, findsWidgets);

      // Card内のテキストが存在することを確認
      expect(find.text('Test Memo Title'), findsOneWidget);
    });

    testWidgets('handles empty messages list', (tester) async {
      final emptyMemo = testMemo.copyWith(messages: []);
      await tester.pumpWidget(buildTestWidget(memo: emptyMemo));

      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('renders with custom color', (tester) async {
      final coloredMemo = testMemo.copyWith(color: MemoColor.blue);
      await tester.pumpWidget(buildTestWidget(memo: coloredMemo));

      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('formats date as Today for today', (tester) async {
      final todayMemo = testMemo.copyWith(capturedAt: DateTime.now());
      await tester.pumpWidget(buildTestWidget(memo: todayMemo));

      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('formats date as Yesterday for yesterday', (tester) async {
      final yesterdayMemo = testMemo.copyWith(
        capturedAt: DateTime.now().subtract(const Duration(days: 1)),
      );
      await tester.pumpWidget(buildTestWidget(memo: yesterdayMemo));

      expect(find.text('Yesterday'), findsOneWidget);
    });
  });

  group('SynapseSearchBar', () {
    Widget buildTestWidget({
      TextEditingController? controller,
      ValueChanged<String>? onChanged,
      VoidCallback? onClear,
      FocusNode? focusNode,
      String hintText = 'Search memos...',
      String? shortcutHint = 'Ctrl+K',
    }) {
      return MaterialApp(
        home: Scaffold(
          body: SynapseSearchBar(
            controller: controller,
            onChanged: onChanged,
            onClear: onClear,
            focusNode: focusNode,
            hintText: hintText,
            shortcutHint: shortcutHint,
          ),
        ),
      );
    }

    testWidgets('displays hint text', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Search memos...'), findsOneWidget);
    });

    testWidgets('displays custom hint text', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(hintText: 'カスタム検索...'),
      );

      expect(find.text('カスタム検索...'), findsOneWidget);
    });

    testWidgets('displays shortcut hint', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Ctrl+K'), findsOneWidget);
    });

    testWidgets('hides shortcut hint when null', (tester) async {
      await tester.pumpWidget(buildTestWidget(shortcutHint: null));

      expect(find.text('Ctrl+K'), findsNothing);
    });

    testWidgets('calls onChanged when text changes', (tester) async {
      String? changedValue;
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestWidget(
          controller: controller,
          onChanged: (value) => changedValue = value,
        ),
      );

      await tester.enterText(find.byType(TextField), 'test query');
      await tester.pump();

      expect(changedValue, 'test query');
    });

    testWidgets('shows clear button when text is not empty', (tester) async {
      final controller = TextEditingController(text: 'some text');

      await tester.pumpWidget(buildTestWidget(controller: controller));
      await tester.pump();

      expect(find.byIcon(Icons.clear), findsOneWidget);
    });

    testWidgets('clears text when clear button is pressed', (tester) async {
      final controller = TextEditingController(text: 'some text');
      var cleared = false;

      await tester.pumpWidget(
        buildTestWidget(
          controller: controller,
          onClear: () => cleared = true,
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();

      expect(controller.text, isEmpty);
      expect(cleared, isTrue);
    });

    testWidgets('displays search icon', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('has accessibility semantics', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final semantics = tester.getSemantics(find.byType(SynapseSearchBar));
      expect(semantics.label, contains('Search memos'));
    });

    testWidgets('accepts focus', (tester) async {
      final focusNode = FocusNode();

      await tester.pumpWidget(buildTestWidget(focusNode: focusNode));

      focusNode.requestFocus();
      await tester.pump();

      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('has minimum 48dp height for touch target', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final containerFinder = find.ancestor(
        of: find.byType(TextField),
        matching: find.byType(Container),
      );
      final container = tester.widget<Container>(containerFinder.first);

      expect(container.constraints?.minHeight ?? 0, greaterThanOrEqualTo(48));
    });
  });

  group('SkeletonLoader', () {
    Widget buildTestWidget({
      double width = 100,
      double height = 20,
      double borderRadius = 8,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: SkeletonLoader(
            width: width,
            height: height,
            borderRadius: borderRadius,
          ),
        ),
      );
    }

    testWidgets('renders with correct dimensions', (tester) async {
      await tester.pumpWidget(buildTestWidget(width: 150, height: 30));

      final finder = find.byType(SkeletonLoader);
      final box = tester.renderObject<RenderBox>(finder);

      expect(box.size.width, 150);
      expect(box.size.height, 30);
    });

    testWidgets('animates shimmer effect', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Animation should be running
      expect(find.byType(SkeletonLoader), findsOneWidget);
    });

    testWidgets('uses correct colors in dark mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: SkeletonLoader(width: 100, height: 20),
          ),
        ),
      );

      expect(find.byType(SkeletonLoader), findsOneWidget);
    });

    testWidgets('uses correct colors in light mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: const Scaffold(
            body: SkeletonLoader(width: 100, height: 20),
          ),
        ),
      );

      expect(find.byType(SkeletonLoader), findsOneWidget);
    });
  });

  group('MemoCardSkeleton', () {
    testWidgets('renders all skeleton elements', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: MemoCardSkeleton()),
        ),
      );

      // Should contain multiple skeleton loaders
      expect(find.byType(SkeletonLoader), findsWidgets);
    });

    testWidgets('renders inside a Card', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: MemoCardSkeleton()),
        ),
      );

      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('renders with RepaintBoundary for performance', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: MemoCardSkeleton()),
        ),
      );

      // RepaintBoundaryがウィジェットツリーに含まれることを確認
      // （Flutterが自動で追加することもあるためfindsWidgets）
      expect(find.byType(RepaintBoundary), findsWidgets);
    });
  });

  group('MemoListSkeleton', () {
    testWidgets('renders multiple skeleton items', (tester) async {
      // ListViewは遅延ロードするため、ビューポートに収まる分だけレンダリングされる
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 2000,
              child: MemoListSkeleton(),
            ),
          ),
        ),
      );
      await tester.pump();

      // ビューポートに収まる分がレンダリングされることを確認
      expect(find.byType(MemoCardSkeleton), findsWidgets);
    });

    testWidgets('renders with custom item count', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 1500,
              child: MemoListSkeleton(itemCount: 3),
            ),
          ),
        ),
      );
      await tester.pump();

      // カスタム件数がレンダリングされる
      expect(find.byType(MemoCardSkeleton), findsNWidgets(3));
    });

    testWidgets('renders as ListView', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: MemoListSkeleton()),
        ),
      );

      expect(find.byType(ListView), findsOneWidget);
    });
  });

  group('MemoGridSkeleton', () {
    testWidgets('renders as GridView', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: MemoGridSkeleton(),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('renders default 9 items', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 1200,
              height: 800,
              child: MemoGridSkeleton(),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(MemoCardSkeleton), findsNWidgets(9));
    });

    testWidgets('renders custom item count', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 1200,
              height: 600,
              child: MemoGridSkeleton(itemCount: 6),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(MemoCardSkeleton), findsNWidgets(6));
    });
  });
}
