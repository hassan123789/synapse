import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import '../services/claude_desktop_import_service.dart';
import 'memo_providers.dart';

final _logger = Logger('ImportProviders', category: LogCategory.general);

/// Claude Desktop インポートサービスのプロバイダー
final claudeDesktopImportServiceProvider =
    Provider<ClaudeDesktopImportService>((ref) {
  return ClaudeDesktopImportService.instance;
});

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

  /// ファイルからインポートを実行
  Future<ImportResult> importFromFile(String filePath) async {
    state = const AsyncLoading();

    try {
      _logger.info('Starting Claude Desktop import from: $filePath');

      final service = ref.read(claudeDesktopImportServiceProvider);
      final db = ref.read(databaseProvider);

      // 既存のセッションIDを取得（重複防止）
      final existingMemos = await db.getAllMemos();
      final existingSessionIds = existingMemos
          .where((m) => m.source.platform == AIPlatform.claudeDesktop)
          .map((m) => m.id)
          .toSet();

      _logger.debug('Found ${existingSessionIds.length} existing Claude memos');

      // ファイルを検証
      final isValid = await service.validateFile(filePath);
      if (!isValid) {
        final result = ImportResult.failure('無効なファイル形式です');
        state = AsyncData(result);
        return result;
      }

      // インポート実行
      final result = await service.importFromFile(
        filePath,
        existingSessionIds: existingSessionIds,
      );

      if (result.success && result.memos.isNotEmpty) {
        // データベースに保存
        _logger.info('Saving ${result.memos.length} memos to database');
        await db.saveAllMemos(result.memos);

        // メモ一覧を更新
        ref.invalidate(memosProvider);
        ref.invalidate(memosStreamProvider);
      }

      state = AsyncData(result);
      _logger.info('Import completed: ${result.memos.length} imported, ${result.skippedCount} skipped');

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
      .where((m) => m.source.platform == AIPlatform.claudeDesktop)
      .length;
});
