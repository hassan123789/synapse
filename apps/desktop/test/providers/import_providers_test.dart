import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_desktop/providers/import_providers.dart';

void main() {
  group('claudeDesktopImportServiceProvider', () {
    test('ClaudeDesktopImportService インスタンスを提供する', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service = container.read(claudeDesktopImportServiceProvider);
      expect(service, isNotNull);
    });
  });

  group('chatGPTImportServiceProvider', () {
    test('ChatGPTImportService インスタンスを提供する', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service = container.read(chatGPTImportServiceProvider);
      expect(service, isNotNull);
    });
  });

  group('importProgressProvider', () {
    test('デフォルトで空の ImportProgress を返す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final progress = container.read(importProgressProvider);
      expect(progress.state, ImportState.idle);
      expect(progress.totalConversations, 0);
      expect(progress.processedConversations, 0);
    });
  });

  group('chatGPTImportProgressProvider', () {
    test('デフォルトで空の ImportProgress を返す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final progress = container.read(chatGPTImportProgressProvider);
      expect(progress.state, ImportState.idle);
      expect(progress.totalConversations, 0);
      expect(progress.processedConversations, 0);
    });
  });

  group('ImportProgress', () {
    test('初期値が正しい', () {
      const progress = ImportProgress();
      expect(progress.state, ImportState.idle);
      expect(progress.totalConversations, 0);
      expect(progress.processedConversations, 0);
    });

    test('copyWith で値を更新できる', () {
      const progress = ImportProgress();
      final updated = progress.copyWith(
        state: ImportState.parsing,
        totalConversations: 100,
        processedConversations: 50,
      );

      expect(updated.state, ImportState.parsing);
      expect(updated.totalConversations, 100);
      expect(updated.processedConversations, 50);
    });

    test('isActive が正しく動作する', () {
      expect(const ImportProgress().isActive, isFalse);
      expect(const ImportProgress(state: ImportState.parsing).isActive, isTrue);
      expect(
        const ImportProgress(state: ImportState.importing).isActive,
        isTrue,
      );
      expect(
        const ImportProgress(state: ImportState.completed).isActive,
        isFalse,
      );
    });

    test('progressPercent が正しく計算される', () {
      expect(const ImportProgress().progressPercent, 0.0);
      expect(
        const ImportProgress(
          totalConversations: 100,
          processedConversations: 50,
        ).progressPercent,
        0.5,
      );
      expect(
        const ImportProgress(
          totalConversations: 100,
          processedConversations: 100,
        ).progressPercent,
        1.0,
      );
    });
  });

  group('ImportResult', () {
    test('success result を作成できる', () {
      final memo = _createTestMemo('1');
      final result = ImportResult<AIMemo>(
        success: true,
        newMemos: [memo],
        updatedMemos: [],
        skippedCount: 0,
        memos: [memo],
      );

      expect(result.success, isTrue);
      expect(result.memos, hasLength(1));
      expect(result.error, isNull);
    });

    test('failure result を作成できる', () {
      final result = ImportResult<AIMemo>(
        success: false,
        error: 'Error message',
      );

      expect(result.success, isFalse);
      expect(result.error, 'Error message');
      expect(result.memos, isEmpty);
    });

    test('newMemos と updatedMemos を設定できる', () {
      final memo1 = _createTestMemo('1');
      final memo2 = _createTestMemo('2');
      final result = ImportResult<AIMemo>(
        success: true,
        newMemos: [memo1],
        updatedMemos: [memo2],
        skippedCount: 0,
        memos: [memo1, memo2],
      );

      expect(result.memos, hasLength(2));
      expect(result.newMemos, hasLength(1));
      expect(result.updatedMemos, hasLength(1));
    });
  });

  group('ImportState', () {
    test('すべての状態が定義されている', () {
      expect(ImportState.values, contains(ImportState.idle));
      expect(ImportState.values, contains(ImportState.reading));
      expect(ImportState.values, contains(ImportState.parsing));
      expect(ImportState.values, contains(ImportState.importing));
      expect(ImportState.values, contains(ImportState.completed));
      expect(ImportState.values, contains(ImportState.error));
    });
  });

  group('Platform filtering logic', () {
    test('Claude Desktop メモのフィルタリング', () {
      final memos = [
        _createTestMemo(
          '1',
          platform: AIPlatform.claude,
          client: AIClient.desktop,
        ),
        _createTestMemo(
          '2',
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
        ),
        _createTestMemo(
          '3',
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
        ),
      ];

      final claudeDesktopMemos = memos
          .where(
            (m) =>
                m.source.platform == AIPlatform.claude &&
                m.source.client == AIClient.desktop,
          )
          .toList();

      expect(claudeDesktopMemos.length, 1);
      expect(claudeDesktopMemos.first.id, '1');
    });

    test('ChatGPT Browser メモのフィルタリング', () {
      final memos = [
        _createTestMemo(
          '1',
          platform: AIPlatform.claude,
          client: AIClient.desktop,
        ),
        _createTestMemo(
          '2',
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
        ),
        _createTestMemo(
          '3',
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
        ),
      ];

      final chatgptMemos = memos
          .where(
            (m) =>
                m.source.platform == AIPlatform.chatgpt &&
                m.source.client == AIClient.browser,
          )
          .toList();

      expect(chatgptMemos.length, 1);
      expect(chatgptMemos.first.id, '2');
    });
  });

  group('ExistingMemoData building', () {
    test('既存メモから ID -> DateTime マップを作成できる', () {
      final memos = [
        _createTestMemo('1'),
        _createTestMemo('2'),
        _createTestMemo('3'),
      ];

      final existingMemoData = <String, DateTime>{};
      for (final memo in memos) {
        existingMemoData[memo.id] = memo.updatedAt;
      }

      expect(existingMemoData.keys, containsAll(['1', '2', '3']));
      expect(existingMemoData.length, 3);
    });

    test('プラットフォームでフィルタリングしてマップを作成できる', () {
      final memos = [
        _createTestMemo(
          '1',
          platform: AIPlatform.claude,
          client: AIClient.desktop,
        ),
        _createTestMemo(
          '2',
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
        ),
      ];

      final existingMemoData = <String, DateTime>{};
      for (final memo in memos) {
        if (memo.source.platform == AIPlatform.claude &&
            memo.source.client == AIClient.desktop) {
          existingMemoData[memo.id] = memo.updatedAt;
        }
      }

      expect(existingMemoData.length, 1);
      expect(existingMemoData.containsKey('1'), isTrue);
      expect(existingMemoData.containsKey('2'), isFalse);
    });
  });
}

AIMemo _createTestMemo(
  String id, {
  AIPlatform platform = AIPlatform.copilot,
  AIClient client = AIClient.desktop,
}) {
  final now = DateTime.now();
  return AIMemo(
    id: id,
    title: 'Test Memo',
    source: AISource(platform: platform, client: client),
    messages: const [Message(role: MessageRole.user, content: 'Test')],
    createdAt: now,
    updatedAt: now,
    capturedAt: now,
  );
}
