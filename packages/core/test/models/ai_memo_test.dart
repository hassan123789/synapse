import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('AIMemo', () {
    late AIMemo sampleMemo;
    late DateTime now;

    setUp(() {
      now = DateTime(2024, 1, 15, 10, 30);
      sampleMemo = AIMemo(
        id: 'memo-123',
        title: 'Test Memo',
        source: const AISource(
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
          sessionId: 'session-456',
          model: 'gpt-4',
        ),
        messages: [
          const Message(role: MessageRole.user, content: 'Hello'),
          const Message(role: MessageRole.assistant, content: 'Hi there!'),
        ],
        createdAt: now,
        updatedAt: now,
        capturedAt: now,
        tags: ['test', 'sample'],
        color: MemoColor.blue,
        isPinned: true,
        syncStatus: SyncStatus.synced,
        lastSyncedAt: now,
      );
    });

    group('fromJson/toJson', () {
      test(
        'should serialize and deserialize with all fields via JSON string',
        () {
          // Use jsonEncode/jsonDecode for realistic serialization round-trip
          final jsonString = jsonEncode(sampleMemo.toJson());
          final json = jsonDecode(jsonString) as Map<String, dynamic>;
          final restored = AIMemo.fromJson(json);

          expect(restored.id, 'memo-123');
          expect(restored.title, 'Test Memo');
          expect(restored.source.platform, AIPlatform.copilot);
          expect(restored.source.sessionId, 'session-456');
          expect(restored.messages, hasLength(2));
          expect(restored.tags, ['test', 'sample']);
          expect(restored.color, MemoColor.blue);
          expect(restored.isPinned, isTrue);
          expect(restored.isArchived, isFalse);
          expect(restored.syncStatus, SyncStatus.synced);
          expect(restored.lastSyncedAt, now);
        },
      );

      test(
        'should serialize and deserialize with defaults via JSON string',
        () {
          final minimalMemo = AIMemo(
            id: 'minimal-123',
            title: 'Minimal',
            source: const AISource(
              platform: AIPlatform.other,
              client: AIClient.other,
            ),
            messages: [],
            createdAt: now,
            updatedAt: now,
            capturedAt: now,
          );

          // Use jsonEncode/jsonDecode for realistic serialization round-trip
          final jsonString = jsonEncode(minimalMemo.toJson());
          final json = jsonDecode(jsonString) as Map<String, dynamic>;
          final restored = AIMemo.fromJson(json);

          expect(restored.tags, isEmpty);
          expect(restored.color, MemoColor.none);
          expect(restored.isPinned, isFalse);
          expect(restored.isArchived, isFalse);
          expect(restored.syncStatus, SyncStatus.local);
          expect(restored.lastSyncedAt, isNull);
          expect(restored.summary, isNull);
        },
      );
    });

    group('copyWith', () {
      test('should create a copy with updated title', () {
        final updated = sampleMemo.copyWith(title: 'New Title');

        expect(sampleMemo.title, 'Test Memo');
        expect(updated.title, 'New Title');
        expect(updated.id, sampleMemo.id);
        expect(updated.messages, sampleMemo.messages);
      });

      test('should create a copy with updated pin status', () {
        final unpinned = sampleMemo.copyWith(isPinned: false);

        expect(sampleMemo.isPinned, isTrue);
        expect(unpinned.isPinned, isFalse);
      });

      test('should create a copy with new tags', () {
        final updated = sampleMemo.copyWith(tags: ['new', 'tags']);

        expect(sampleMemo.tags, ['test', 'sample']);
        expect(updated.tags, ['new', 'tags']);
      });
    });

    group('equality', () {
      test('should be equal when all fields match', () {
        final memo1 = AIMemo(
          id: 'same-id',
          title: 'Same Title',
          source: const AISource(
            platform: AIPlatform.copilot,
            client: AIClient.vscode,
          ),
          messages: [],
          createdAt: now,
          updatedAt: now,
          capturedAt: now,
        );
        final memo2 = AIMemo(
          id: 'same-id',
          title: 'Same Title',
          source: const AISource(
            platform: AIPlatform.copilot,
            client: AIClient.vscode,
          ),
          messages: [],
          createdAt: now,
          updatedAt: now,
          capturedAt: now,
        );

        expect(memo1, equals(memo2));
        expect(memo1.hashCode, equals(memo2.hashCode));
      });

      test('should not be equal when id differs', () {
        final memo1 = sampleMemo.copyWith(id: 'id-1');
        final memo2 = sampleMemo.copyWith(id: 'id-2');

        expect(memo1, isNot(equals(memo2)));
      });
    });
  });

  group('MemoColor', () {
    test('should have expected values', () {
      expect(MemoColor.values, hasLength(7));
      expect(MemoColor.values, contains(MemoColor.none));
      expect(MemoColor.values, contains(MemoColor.red));
      expect(MemoColor.values, contains(MemoColor.orange));
      expect(MemoColor.values, contains(MemoColor.yellow));
      expect(MemoColor.values, contains(MemoColor.green));
      expect(MemoColor.values, contains(MemoColor.blue));
      expect(MemoColor.values, contains(MemoColor.purple));
    });
  });

  group('SyncStatus', () {
    test('should have expected values', () {
      expect(SyncStatus.values, hasLength(3));
      expect(SyncStatus.values, contains(SyncStatus.local));
      expect(SyncStatus.values, contains(SyncStatus.synced));
      expect(SyncStatus.values, contains(SyncStatus.pending));
    });
  });

  group('AI Summary fields', () {
    late DateTime now;

    setUp(() {
      now = DateTime(2024, 1, 15, 10, 30);
    });

    test('should have isSummaryGenerated default to false', () {
      final memo = AIMemo(
        id: 'memo-1',
        title: 'Test',
        source: const AISource(
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
        ),
        messages: [],
        createdAt: now,
        updatedAt: now,
        capturedAt: now,
      );

      expect(memo.isSummaryGenerated, isFalse);
      expect(memo.summaryGeneratedAt, isNull);
    });

    test('should serialize and deserialize AI summary fields', () {
      final summaryTime = DateTime(2024, 1, 15, 12);
      final memo = AIMemo(
        id: 'memo-1',
        title: 'AI Generated Title',
        summary: '【意図】テスト。【主要トピック】Flutter',
        source: const AISource(
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
        ),
        messages: [],
        createdAt: now,
        updatedAt: now,
        capturedAt: now,
        isSummaryGenerated: true,
        summaryGeneratedAt: summaryTime,
      );

      // Use jsonEncode/jsonDecode for realistic serialization round-trip
      final jsonString = jsonEncode(memo.toJson());
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final restored = AIMemo.fromJson(json);

      expect(restored.isSummaryGenerated, isTrue);
      expect(restored.summaryGeneratedAt, summaryTime);
      expect(restored.summary, contains('【意図】'));
    });

    test('should copyWith AI summary fields', () {
      final memo = AIMemo(
        id: 'memo-1',
        title: 'Original Title',
        source: const AISource(
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
        ),
        messages: [],
        createdAt: now,
        updatedAt: now,
        capturedAt: now,
      );

      expect(memo.isSummaryGenerated, isFalse);

      final summaryTime = DateTime.now();
      final updated = memo.copyWith(
        title: 'AI Generated Title',
        summary: 'AI generated summary',
        isSummaryGenerated: true,
        summaryGeneratedAt: summaryTime,
      );

      expect(updated.title, 'AI Generated Title');
      expect(updated.summary, 'AI generated summary');
      expect(updated.isSummaryGenerated, isTrue);
      expect(updated.summaryGeneratedAt, summaryTime);

      // Original should be unchanged
      expect(memo.isSummaryGenerated, isFalse);
      expect(memo.summaryGeneratedAt, isNull);
    });
  });
}
