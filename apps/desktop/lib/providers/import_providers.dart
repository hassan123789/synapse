import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import '../services/chatgpt_import_service.dart';
import '../services/claude_desktop_import_service.dart';
import 'memo_providers.dart';

final _logger = Logger('ImportProviders', category: LogCategory.general);

/// Claude Desktop インポートサービスのプロバイダー
final claudeDesktopImportServiceProvider = Provider<ClaudeDesktopImportService>(
  (ref) {
    return ClaudeDesktopImportService();
  },
);

/// インポート進捗のストリームプロバイダー
final importProgressStreamProvider = StreamProvider<ImportProgress>((ref) {
  final service = ref.watch(claudeDesktopImportServiceProvider);
  return service.progressStream;
});

/// 現在のインポート進捗
final importProgressProvider = Provider<ImportProgress>((ref) {
  final asyncProgress = ref.watch(importProgressStreamProvider);
  return asyncProgress.value ?? const ImportProgress();
});

/// インポート処理を実行する Notifier
class ClaudeDesktopImportNotifier extends AsyncNotifier<ImportResult?> {
  @override
  Future<ImportResult?> build() async => null;

  /// ファイルからインポートを実行（スマートマージ対応）
  Future<ImportResult> importFromFile(String filePath) async {
    state = const AsyncLoading();

    try {
      _logger.info('Starting Claude Desktop import from: $filePath');

      final service = ref.read(claudeDesktopImportServiceProvider);
      final db = ref.read(databaseProvider);

      // 既存のメモデータを取得（ID → updated_at のマップ）
      final existingMemos = await db.getAllMemos();
      final existingMemoData = <String, DateTime>{};
      for (final memo in existingMemos) {
        if (memo.source.platform == AIPlatform.claude &&
            memo.source.client == AIClient.desktop) {
          existingMemoData[memo.id] = memo.updatedAt;
        }
      }

      _logger.debug('Found ${existingMemoData.length} existing Claude memos');

      // ファイルを検証
      final isValid = await service.validateFile(filePath);
      if (!isValid) {
        final result = ImportResult.failure('無効なファイル形式です');
        state = AsyncData(result);
        return result;
      }

      // インポート実行（スマートマージ）
      final result = await service.importFromFile(
        filePath,
        existingMemoData: existingMemoData,
      );

      if (result.success) {
        // 新規メモを保存
        if (result.newMemos.isNotEmpty) {
          _logger.info('Saving ${result.newMemos.length} new memos');
          await db.saveAllMemos(result.newMemos);
        }

        // 更新メモを保存（既存を上書き）
        if (result.updatedMemos.isNotEmpty) {
          _logger.info('Updating ${result.updatedMemos.length} existing memos');
          await db.saveAllMemos(result.updatedMemos);
        }

        // メモ一覧を更新
        if (result.memos.isNotEmpty) {
          ref.invalidate(memosProvider);
          ref.invalidate(memosStreamProvider);
        }
      }

      state = AsyncData(result);
      _logger.info(
        'Import completed: ${result.newMemos.length} new, '
        '${result.updatedMemos.length} updated, ${result.skippedCount} skipped',
      );

      return result;
    } catch (e, stack) {
      _logger.error('Import failed', error: e, stackTrace: stack);
      final result = ImportResult.failure(e.toString());
      state = AsyncData(result);
      return result;
    }
  }

  /// 結果をリセット
  void reset() {
    state = const AsyncData(null);
  }
}

/// インポート処理のプロバイダー
final claudeDesktopImportProvider =
    AsyncNotifierProvider<ClaudeDesktopImportNotifier, ImportResult?>(
      ClaudeDesktopImportNotifier.new,
    );

/// Claude Desktop メモ数のプロバイダー
final claudeDesktopMemoCountProvider = FutureProvider<int>((ref) async {
  final memos = await ref.watch(memosProvider.future);
  return memos
      .where(
        (m) =>
            m.source.platform == AIPlatform.claude &&
            m.source.client == AIClient.desktop,
      )
      .length;
});

// ========================================
// ChatGPT Import Providers
// ========================================

/// ChatGPT インポートサービスのプロバイダー
final chatGPTImportServiceProvider = Provider<ChatGPTImportService>((ref) {
  return ChatGPTImportService();
});

/// ChatGPT インポート進捗のストリームプロバイダー
final chatGPTImportProgressStreamProvider = StreamProvider<ImportProgress>((
  ref,
) {
  final service = ref.watch(chatGPTImportServiceProvider);
  return service.progressStream;
});

/// 現在のChatGPTインポート進捗
final chatGPTImportProgressProvider = Provider<ImportProgress>((ref) {
  final asyncProgress = ref.watch(chatGPTImportProgressStreamProvider);
  return asyncProgress.value ?? const ImportProgress();
});

/// ChatGPT インポート処理を実行する Notifier
class ChatGPTImportNotifier extends AsyncNotifier<ImportResult<AIMemo>?> {
  @override
  Future<ImportResult<AIMemo>?> build() async => null;

  /// ファイルからインポートを実行（スマートマージ対応）
  Future<ImportResult<AIMemo>> importFromFile(String filePath) async {
    state = const AsyncLoading();

    try {
      _logger.info('Starting ChatGPT import from: $filePath');

      final service = ref.read(chatGPTImportServiceProvider);
      final db = ref.read(databaseProvider);

      // 既存のメモデータを取得（ID → updated_at のマップ）
      final existingMemos = await db.getAllMemos();
      final existingMemoData = <String, DateTime>{};
      for (final memo in existingMemos) {
        if (memo.source.platform == AIPlatform.chatgpt &&
            memo.source.client == AIClient.browser) {
          existingMemoData[memo.id] = memo.updatedAt;
        }
      }

      _logger.debug('Found ${existingMemoData.length} existing ChatGPT memos');

      // ファイルを検証
      final isValid = await service.validateFile(filePath);
      if (!isValid) {
        final result = ImportResult<AIMemo>.failure('無効なファイル形式です');
        state = AsyncData(result);
        return result;
      }

      // インポート実行（スマートマージ）
      final result = await service.importFromFile(
        filePath,
        existingMemoData: existingMemoData,
      );

      if (result.success) {
        // 新規メモを保存
        if (result.newMemos.isNotEmpty) {
          _logger.info('Saving ${result.newMemos.length} new ChatGPT memos');
          await db.saveAllMemos(result.newMemos);
        }

        // 更新メモを保存（既存を上書き）
        if (result.updatedMemos.isNotEmpty) {
          _logger.info(
            'Updating ${result.updatedMemos.length} existing ChatGPT memos',
          );
          await db.saveAllMemos(result.updatedMemos);
        }

        // メモ一覧を更新
        if (result.memos.isNotEmpty) {
          ref.invalidate(memosProvider);
          ref.invalidate(memosStreamProvider);
        }
      }

      state = AsyncData(result);
      _logger.info(
        'ChatGPT import completed: ${result.newMemos.length} new, '
        '${result.updatedMemos.length} updated, ${result.skippedCount} skipped',
      );

      return result;
    } catch (e, stack) {
      _logger.error('ChatGPT import failed', error: e, stackTrace: stack);
      final result = ImportResult<AIMemo>.failure(e.toString());
      state = AsyncData(result);
      return result;
    }
  }

  /// 結果をリセット
  void reset() {
    state = const AsyncData(null);
  }
}

/// ChatGPT インポート処理のプロバイダー
final chatGPTImportProvider =
    AsyncNotifierProvider<ChatGPTImportNotifier, ImportResult<AIMemo>?>(
      ChatGPTImportNotifier.new,
    );

/// ChatGPT メモ数のプロバイダー
final chatGPTMemoCountProvider = FutureProvider<int>((ref) async {
  final memos = await ref.watch(memosProvider.future);
  return memos
      .where(
        (m) =>
            m.source.platform == AIPlatform.chatgpt &&
            m.source.client == AIClient.browser,
      )
      .length;
});
