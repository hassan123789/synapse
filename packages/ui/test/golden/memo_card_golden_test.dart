import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../helpers/test_theme.dart';

/// Golden Tests for MemoCard widget
///
/// World-class visual regression testing:
/// - Pixel-perfect UI verification
/// - Multi-theme support (Light/Dark/HighContrast)
/// - State variants (pinned, AI summary, colors)
/// - CI/CD friendly (deterministic rendering)
void main() {
  // Test data
  final now = DateTime(2024, 1, 15, 10, 30);

  final baseMemo = AIMemo(
    id: 'test-memo-1',
    title: 'Flutter Performance Optimization',
    source: const AISource(
      platform: AIPlatform.claude,
      client: AIClient.desktop,
      sessionId: 'session-1',
    ),
    messages: [
      const Message(
        role: MessageRole.user,
        content: 'How can I optimize Flutter app performance?',
      ),
      const Message(
        role: MessageRole.assistant,
        content:
            'Here are key strategies for Flutter performance optimization...',
      ),
    ],
    createdAt: now,
    updatedAt: now,
    capturedAt: now,
  );

  final pinnedMemo = baseMemo.copyWith(isPinned: true);

  final aiSummaryMemo = baseMemo.copyWith(
    isSummaryGenerated: true,
    summary:
        'Flutter performance optimization techniques including '
        'widget rebuild prevention, const constructors, and RepaintBoundary.',
    summaryGeneratedAt: now,
  );

  final coloredMemo = baseMemo.copyWith(color: MemoColor.blue);

  // Widget builder for consistent testing
  // Use 500x300 for adequate space to prevent overflow
  // Uses TestTheme to avoid Google Fonts network dependencies
  Widget buildMemoCard(AIMemo memo, {ThemeData? theme}) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? TestTheme.light(),
      home: Scaffold(
        backgroundColor: Colors.grey.shade200,
        body: Center(
          child: SizedBox(
            width: 500,
            height: 300,
            child: MemoCard(memo: memo),
          ),
        ),
      ),
    );
  }

  goldenTest(
    'MemoCard renders correctly in all states',
    fileName: 'memo_card_states',
    builder: () => GoldenTestGroup(
      scenarioConstraints: const BoxConstraints(maxWidth: 520, maxHeight: 320),
      children: [
        GoldenTestScenario(
          name: 'Default',
          child: buildMemoCard(baseMemo),
        ),
        GoldenTestScenario(
          name: 'Pinned',
          child: buildMemoCard(pinnedMemo),
        ),
        GoldenTestScenario(
          name: 'AI Summary',
          child: buildMemoCard(aiSummaryMemo),
        ),
        GoldenTestScenario(
          name: 'Blue Color',
          child: buildMemoCard(coloredMemo),
        ),
      ],
    ),
  );

  goldenTest(
    'MemoCard renders correctly in all themes',
    fileName: 'memo_card_themes',
    builder: () => GoldenTestGroup(
      scenarioConstraints: const BoxConstraints(maxWidth: 520, maxHeight: 320),
      children: [
        GoldenTestScenario(
          name: 'Light Theme',
          child: buildMemoCard(baseMemo, theme: TestTheme.light()),
        ),
        GoldenTestScenario(
          name: 'Dark Theme',
          child: buildMemoCard(baseMemo, theme: TestTheme.dark()),
        ),
        GoldenTestScenario(
          name: 'High Contrast',
          child: buildMemoCard(baseMemo, theme: TestTheme.highContrast()),
        ),
      ],
    ),
  );

  goldenTest(
    'MemoCard renders correctly with different platforms',
    fileName: 'memo_card_platforms',
    builder: () => GoldenTestGroup(
      scenarioConstraints: const BoxConstraints(maxWidth: 520, maxHeight: 320),
      children: [
        GoldenTestScenario(
          name: 'ChatGPT',
          child: buildMemoCard(
            baseMemo.copyWith(
              source: const AISource(
                platform: AIPlatform.chatgpt,
                client: AIClient.browser,
                sessionId: 'session-2',
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'Copilot',
          child: buildMemoCard(
            baseMemo.copyWith(
              source: const AISource(
                platform: AIPlatform.copilot,
                client: AIClient.vscode,
                sessionId: 'session-3',
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'Gemini',
          child: buildMemoCard(
            baseMemo.copyWith(
              source: const AISource(
                platform: AIPlatform.gemini,
                client: AIClient.browser,
                sessionId: 'session-4',
              ),
            ),
          ),
        ),
      ],
    ),
  );

  goldenTest(
    'MemoCard renders with all memo colors',
    fileName: 'memo_card_colors',
    builder: () => GoldenTestGroup(
      scenarioConstraints: const BoxConstraints(maxWidth: 520, maxHeight: 320),
      children: [
        GoldenTestScenario(
          name: 'Red',
          child: buildMemoCard(baseMemo.copyWith(color: MemoColor.red)),
        ),
        GoldenTestScenario(
          name: 'Orange',
          child: buildMemoCard(baseMemo.copyWith(color: MemoColor.orange)),
        ),
        GoldenTestScenario(
          name: 'Yellow',
          child: buildMemoCard(baseMemo.copyWith(color: MemoColor.yellow)),
        ),
        GoldenTestScenario(
          name: 'Green',
          child: buildMemoCard(baseMemo.copyWith(color: MemoColor.green)),
        ),
        GoldenTestScenario(
          name: 'Blue',
          child: buildMemoCard(baseMemo.copyWith(color: MemoColor.blue)),
        ),
        GoldenTestScenario(
          name: 'Purple',
          child: buildMemoCard(baseMemo.copyWith(color: MemoColor.purple)),
        ),
      ],
    ),
  );
}
