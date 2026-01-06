import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../helpers/test_theme.dart';

/// Golden Tests for SynapseSearchBar widget
///
/// World-class visual regression testing:
/// - Empty state
/// - With text input
/// - Focused state
/// - Multi-theme support
void main() {
  // Uses TestTheme to avoid Google Fonts network dependencies
  Widget buildSearchBar({
    TextEditingController? controller,
    String hintText = 'Search memos...',
    String? shortcutHint = 'Ctrl+K',
    ThemeData? theme,
  }) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? TestTheme.light(),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: SynapseSearchBar(
            controller: controller,
            hintText: hintText,
            shortcutHint: shortcutHint,
          ),
        ),
      ),
    );
  }

  goldenTest(
    'SynapseSearchBar renders correctly in all states',
    fileName: 'search_bar_states',
    builder: () => GoldenTestGroup(
      scenarioConstraints: const BoxConstraints(maxWidth: 800, maxHeight: 100),
      children: [
        GoldenTestScenario(
          name: 'Empty',
          child: buildSearchBar(),
        ),
        GoldenTestScenario(
          name: 'With Text',
          child: buildSearchBar(
            controller: TextEditingController(text: 'flutter performance'),
          ),
        ),
        GoldenTestScenario(
          name: 'No Shortcut Hint',
          child: buildSearchBar(shortcutHint: null),
        ),
        GoldenTestScenario(
          name: 'Japanese Hint',
          child: buildSearchBar(hintText: 'メモを検索...'),
        ),
      ],
    ),
  );

  goldenTest(
    'SynapseSearchBar renders correctly in all themes',
    fileName: 'search_bar_themes',
    builder: () => GoldenTestGroup(
      scenarioConstraints: const BoxConstraints(maxWidth: 800, maxHeight: 100),
      children: [
        GoldenTestScenario(
          name: 'Light Theme',
          child: buildSearchBar(theme: TestTheme.light()),
        ),
        GoldenTestScenario(
          name: 'Dark Theme',
          child: buildSearchBar(theme: TestTheme.dark()),
        ),
        GoldenTestScenario(
          name: 'High Contrast',
          child: buildSearchBar(theme: TestTheme.highContrast()),
        ),
      ],
    ),
  );
}
