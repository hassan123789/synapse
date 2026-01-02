@TestOn('vm')
library;

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:synapse_core/synapse_core.dart';

/// Find the fixtures directory regardless of current working directory
String _findFixturesPath() {
  // Try relative to current directory first (when run from packages/core)
  var fixturesPath = p.join(Directory.current.path, 'test', 'fixtures');
  if (Directory(fixturesPath).existsSync()) {
    return fixturesPath;
  }

  // Try relative to packages/core (when run from workspace root)
  fixturesPath = p.join(
    Directory.current.path,
    'packages',
    'core',
    'test',
    'fixtures',
  );
  if (Directory(fixturesPath).existsSync()) {
    return fixturesPath;
  }

  // Fallback: search up from script location
  var dir = Directory.current;
  while (dir.path != dir.parent.path) {
    final testDir = Directory(
      p.join(dir.path, 'packages', 'core', 'test', 'fixtures'),
    );
    if (testDir.existsSync()) {
      return testDir.path;
    }
    dir = dir.parent;
  }

  throw StateError('Could not find test fixtures directory');
}

void main() {
  late ParserService parserService;
  late String fixturesPath;

  setUp(() {
    parserService = ParserService();
    fixturesPath = _findFixturesPath();
  });

  group('ParserService', () {
    group('parseCopilotChat', () {
      test('should parse valid session with all fields', () async {
        final filePath = p.join(fixturesPath, 'valid_copilot_session.json');
        final memo = await parserService.parseCopilotChat(filePath);

        expect(memo, isNotNull);
        expect(memo!.title, 'Test Conversation');
        expect(memo.source.platform, AIPlatform.copilot);
        expect(memo.source.client, AIClient.vscode);
        expect(memo.source.sessionId, 'test-session-123');
        expect(memo.source.model, 'gpt-4');
        expect(
          memo.messages,
          hasLength(4),
        ); // 2 user + 2 assistant (one combined)
      });

      test('should parse minimal session without optional fields', () async {
        final filePath = p.join(fixturesPath, 'minimal_copilot_session.json');
        final memo = await parserService.parseCopilotChat(filePath);

        expect(memo, isNotNull);
        expect(memo!.source.sessionId, 'minimal-session');
        expect(memo.messages, hasLength(2)); // 1 user + 1 assistant
        // Title should be extracted from first user message
        expect(memo.title, 'Simple question');
      });

      test('should return null for session without sessionId', () async {
        final filePath = p.join(fixturesPath, 'invalid_copilot_session.json');
        final memo = await parserService.parseCopilotChat(filePath);

        expect(memo, isNull);
      });

      test('should return null for empty requests', () async {
        final filePath = p.join(fixturesPath, 'empty_copilot_session.json');
        final memo = await parserService.parseCopilotChat(filePath);

        expect(memo, isNull);
      });

      test('should return null for non-existent file', () async {
        final filePath = p.join(fixturesPath, 'non_existent.json');
        final memo = await parserService.parseCopilotChat(filePath);

        expect(memo, isNull);
      });

      test('should skip internal response kinds', () async {
        final filePath = p.join(fixturesPath, 'skip_kinds_session.json');
        final memo = await parserService.parseCopilotChat(filePath);

        expect(memo, isNotNull);
        expect(memo!.messages, hasLength(2)); // 1 user + 1 assistant

        // Find the assistant message
        final assistantMessage = memo.messages.firstWhere(
          (m) => m.role == MessageRole.assistant,
        );

        // Should only contain the two text responses, not the skipped kinds
        expect(assistantMessage.content, contains('MCP stands for'));
        expect(assistantMessage.content, contains("It's a protocol"));
        expect(
          assistantMessage.content,
          isNot(contains('Starting MCP servers')),
        );
        expect(assistantMessage.content, isNot(contains('Preparing tool')));
        expect(assistantMessage.content, isNot(contains('Tool result')));
        expect(assistantMessage.content, isNot(contains('internal thinking')));
      });

      test('should combine multiple text responses', () async {
        final filePath = p.join(fixturesPath, 'valid_copilot_session.json');
        final memo = await parserService.parseCopilotChat(filePath);

        expect(memo, isNotNull);

        // The second request has multiple text responses that should be combined
        final assistantMessages = memo!.messages
            .where((m) => m.role == MessageRole.assistant)
            .toList();

        // Last assistant message should be combined
        final lastAssistant = assistantMessages.last;
        expect(lastAssistant.content, contains('Flutter is a cross-platform'));
        expect(lastAssistant.content, contains('build apps for mobile'));
      });
    });

    group('extractTitle', () {
      test('should extract title from first user message', () {
        final messages = [
          const Message(
            role: MessageRole.user,
            content: 'How do I use async/await?',
          ),
          const Message(role: MessageRole.assistant, content: 'Here is how...'),
        ];

        final title = parserService.extractTitle(messages);

        expect(title, 'How do I use async/await?');
      });

      test('should truncate long titles', () {
        final longContent = 'A' * 100;
        final messages = [
          Message(role: MessageRole.user, content: longContent),
        ];

        final title = parserService.extractTitle(messages, maxLength: 50);

        expect(title.length, 50);
        expect(title, endsWith('...'));
      });

      test('should collapse whitespace in title', () {
        final messages = [
          const Message(
            role: MessageRole.user,
            content: 'How   do I\n\nuse   Flutter?',
          ),
        ];

        final title = parserService.extractTitle(messages);

        expect(title, 'How do I use Flutter?');
      });

      test('should throw StateError for empty messages', () {
        // The implementation uses orElse: () => messages.first
        // which throws StateError on empty list
        expect(() => parserService.extractTitle([]), throwsStateError);
      });
    });
  });
}
