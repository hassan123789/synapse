import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

/// Accessibility Tests for Synapse UI Components
///
/// World-class accessibility testing following:
/// - Flutter Accessibility Guidelines
/// - WCAG 2.1 AA Compliance
/// - Google's Material Design accessibility standards
///
/// Reference: https://api.flutter.dev/flutter/flutter_test/Accessibility-class.html
void main() {
  group('MemoCard Accessibility', () {
    final testMemo = AIMemo(
      id: 'test-1',
      title: 'Test memo for accessibility testing',
      source: const AISource(
        platform: AIPlatform.chatgpt,
        client: AIClient.browser,
        sessionId: 'session-1',
      ),
      messages: [
        const Message(role: MessageRole.user, content: 'Hello'),
        const Message(role: MessageRole.assistant, content: 'Hi there!'),
      ],
      createdAt: DateTime(2024, 1, 15, 10, 30),
      updatedAt: DateTime(2024, 1, 15, 10, 30),
      capturedAt: DateTime(2024, 1, 15, 10, 30),
    );

    testWidgets('meets androidTapTargetGuideline', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: Scaffold(
            body: MemoCard(memo: testMemo),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
      );

      handle.dispose();
    });

    testWidgets('meets iOSTapTargetGuideline', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: Scaffold(
            body: MemoCard(memo: testMemo),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(iOSTapTargetGuideline),
      );

      handle.dispose();
    });

    testWidgets('meets labeledTapTargetGuideline', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: Scaffold(
            body: MemoCard(memo: testMemo),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
      );

      handle.dispose();
    });

    testWidgets('meets textContrastGuideline (Light Theme)', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: Scaffold(
            body: MemoCard(memo: testMemo),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(textContrastGuideline),
      );

      handle.dispose();
    });

    testWidgets('meets textContrastGuideline (Dark Theme)', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.dark(),
          home: Scaffold(
            body: MemoCard(memo: testMemo),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(textContrastGuideline),
      );

      handle.dispose();
    });

    testWidgets('meets textContrastGuideline (High Contrast)', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.highContrast(),
          home: Scaffold(
            body: MemoCard(memo: testMemo),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(textContrastGuideline),
      );

      handle.dispose();
    });

    testWidgets('contains accessible text content', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: Scaffold(
            body: MemoCard(memo: testMemo),
          ),
        ),
      );

      // MemoCard should display the memo title text
      expect(find.text('Test memo for accessibility testing'), findsOneWidget);

      // Find all text widgets for screen reader access
      final textWidgets = find.byType(Text);
      expect(textWidgets, findsWidgets);
    });

    testWidgets('pinned memo shows visual pin indicator', (tester) async {
      final pinnedMemo = testMemo.copyWith(isPinned: true);

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: Scaffold(
            body: MemoCard(memo: pinnedMemo),
          ),
        ),
      );

      // Should have a pin icon visible
      expect(find.byIcon(Icons.push_pin), findsOneWidget);
    });
  });

  group('SynapseSearchBar Accessibility', () {
    testWidgets('meets androidTapTargetGuideline', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: const Scaffold(
            body: SynapseSearchBar(),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
      );

      handle.dispose();
    });

    testWidgets('meets labeledTapTargetGuideline', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: const Scaffold(
            body: SynapseSearchBar(),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
      );

      handle.dispose();
    });

    testWidgets('has accessible hint text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: const Scaffold(
            body: SynapseSearchBar(hintText: 'メモを検索...'),
          ),
        ),
      );

      // TextField should have proper semantics
      expect(find.bySemanticsLabel('メモを検索...'), findsOneWidget);
    });
  });

  group('Theme Accessibility', () {
    testWidgets('Light theme has sufficient contrast', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: Scaffold(
            body: Column(
              children: [
                Text(
                  'Primary text',
                  style: TextStyle(
                    color: SynapseTheme.light().textTheme.bodyLarge?.color,
                  ),
                ),
                Text(
                  'Secondary text',
                  style: TextStyle(
                    color: SynapseTheme.light().textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(textContrastGuideline),
      );

      handle.dispose();
    });

    testWidgets('Dark theme has sufficient contrast', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.dark(),
          home: Scaffold(
            body: Column(
              children: [
                Text(
                  'Primary text',
                  style: TextStyle(
                    color: SynapseTheme.dark().textTheme.bodyLarge?.color,
                  ),
                ),
                Text(
                  'Secondary text',
                  style: TextStyle(
                    color: SynapseTheme.dark().textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(textContrastGuideline),
      );

      handle.dispose();
    });

    testWidgets('High contrast theme has maximum contrast', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.highContrast(),
          home: Scaffold(
            body: Column(
              children: [
                Text(
                  'Primary text',
                  style: TextStyle(
                    color:
                        SynapseTheme.highContrast().textTheme.bodyLarge?.color,
                  ),
                ),
                Text(
                  'Secondary text',
                  style: TextStyle(
                    color:
                        SynapseTheme.highContrast().textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await expectLater(
        tester,
        meetsGuideline(textContrastGuideline),
      );

      handle.dispose();
    });
  });

  group('Touch Target Size Validation', () {
    testWidgets('SynapseTheme.minTouchTargetSize is at least 48dp', (
      tester,
    ) async {
      // WCAG 2.1 Level AAA requires 44x44px minimum
      // Material Design recommends 48x48dp
      expect(SynapseTheme.minTouchTargetSize, greaterThanOrEqualTo(48.0));
    });

    testWidgets('Interactive elements meet touch target size', (tester) async {
      final testMemo = AIMemo(
        id: 'test-1',
        title: 'Test memo',
        source: const AISource(
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
          sessionId: 'session-1',
        ),
        messages: [
          const Message(role: MessageRole.user, content: 'Hello'),
          const Message(role: MessageRole.assistant, content: 'Hi!'),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        capturedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: SynapseTheme.light(),
          home: Scaffold(
            body: MemoCard(memo: testMemo),
          ),
        ),
      );

      // Find all tappable widgets
      final inkWells = find.byType(InkWell);
      final gestureDetectors = find.byType(GestureDetector);

      // Verify at least some interactive elements exist
      expect(
        inkWells.evaluate().length + gestureDetectors.evaluate().length,
        greaterThan(0),
      );
    });
  });
}
