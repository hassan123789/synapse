import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/providers/ai_providers.dart';

// ============================================================================
// Parser Providers
// ============================================================================

/// Claude Parser Provider
final claudeParserProvider = Provider<ClaudeParser>((ref) {
  return ClaudeParser();
});

/// ChatGPT Parser Provider
final chatGPTParserProvider = Provider<ChatGPTParser>((ref) {
  return ChatGPTParser();
});

// ============================================================================
// Import Progress State
// ============================================================================

/// Import progress notifier
class ImportProgressNotifier extends Notifier<ImportProgress> {
  @override
  ImportProgress build() => ImportProgress.initial;

  void update(ImportProgress progress) => state = progress;

  void reset() => state = ImportProgress.initial;
}

/// Progress notifier for Claude import
final claudeImportProgressProvider =
    NotifierProvider<ImportProgressNotifier, ImportProgress>(
      ImportProgressNotifier.new,
    );

/// Progress notifier for ChatGPT import
final chatGPTImportProgressProvider =
    NotifierProvider<ImportProgressNotifier, ImportProgress>(
      ImportProgressNotifier.new,
    );

// ============================================================================
// Import Notifiers
// ============================================================================

/// Claude import notifier - uses shared parser from synapse_core
///
/// Usage:
/// ```dart
/// // Get file content using file_picker (platform-specific)
/// final bytes = await getFileBytes();
/// final content = utf8.decode(bytes);
/// // Import using shared parser
/// final result = await ref.read(claudeImportNotifierProvider.notifier)
///     .importFromContent(content);
/// ```
class ClaudeImportNotifier extends AsyncNotifier<ImportResult<AIMemo>?> {
  static const _logger = Logger('ClaudeImportNotifier');

  @override
  Future<ImportResult<AIMemo>?> build() async => null;

  /// Import from JSON content string
  ///
  /// [content] - The raw JSON string from conversations.json
  /// Returns ImportResult with smart merge info (new/updated/skipped)
  Future<ImportResult<AIMemo>> importFromContent(String content) async {
    _logger.info('Starting Claude import from content');

    final progressNotifier = ref.read(claudeImportProgressProvider.notifier);
    progressNotifier.update(const ImportProgress(state: ImportState.reading));

    try {
      final parser = ref.read(claudeParserProvider);
      final db = ref.read(aiDatabaseProvider);

      // Get existing memo data for smart merge
      final existingMemos = await db.getAllMemos();
      final existingIds = existingMemos
          .where((m) => m.source.platform == AIPlatform.claude)
          .map((m) => m.id)
          .toSet();
      final existingUpdatedAts = Map.fromEntries(
        existingMemos
            .where((m) => m.source.platform == AIPlatform.claude)
            .map((m) => MapEntry(m.id, m.updatedAt)),
      );

      progressNotifier.update(const ImportProgress(state: ImportState.parsing));

      // Parse using shared parser
      final result = parser.parse(
        content,
        existingIds: existingIds,
        existingUpdatedAts: existingUpdatedAts,
      );

      if (!result.success) {
        progressNotifier.update(const ImportProgress(state: ImportState.error));
        state = AsyncValue.data(result);
        return result;
      }

      progressNotifier.update(
        ImportProgress(
          state: ImportState.importing,
          totalConversations:
              result.newMemos.length + result.updatedMemos.length,
        ),
      );

      // Save to database
      var processed = 0;
      for (final memo in [...result.newMemos, ...result.updatedMemos]) {
        await db.upsertMemo(memo);
        processed++;
        progressNotifier.update(
          ref
              .read(claudeImportProgressProvider)
              .copyWith(
                processedConversations: processed,
              ),
        );
      }

      progressNotifier.update(
        const ImportProgress(
          state: ImportState.completed,
        ),
      );

      _logger.info(
        'Claude import completed',
        data: {
          'new': result.newMemos.length,
          'updated': result.updatedMemos.length,
          'skipped': result.skippedCount,
        },
      );

      state = AsyncValue.data(result);
      return result;
    } catch (e, st) {
      _logger.error('Claude import failed', error: e, stackTrace: st);
      progressNotifier.update(const ImportProgress(state: ImportState.error));
      final result = ImportResult<AIMemo>.failure(e.toString());
      state = AsyncValue.data(result);
      return result;
    }
  }
}

final claudeImportNotifierProvider =
    AsyncNotifierProvider<ClaudeImportNotifier, ImportResult<AIMemo>?>(
      ClaudeImportNotifier.new,
    );

/// ChatGPT import notifier - uses shared parser from synapse_core
class ChatGPTImportNotifier extends AsyncNotifier<ImportResult<AIMemo>?> {
  static const _logger = Logger(
    'ChatGPTImportNotifier',
  );

  @override
  Future<ImportResult<AIMemo>?> build() async => null;

  /// Import from JSON content string
  ///
  /// [content] - The raw JSON string from conversations.json
  /// Returns ImportResult with smart merge info (new/updated/skipped)
  Future<ImportResult<AIMemo>> importFromContent(String content) async {
    _logger.info('Starting ChatGPT import from content');

    final progressNotifier = ref.read(chatGPTImportProgressProvider.notifier);
    progressNotifier.update(const ImportProgress(state: ImportState.reading));

    try {
      final parser = ref.read(chatGPTParserProvider);
      final db = ref.read(aiDatabaseProvider);

      // Get existing memo data for smart merge
      final existingMemos = await db.getAllMemos();
      final existingIds = existingMemos
          .where((m) => m.source.platform == AIPlatform.chatgpt)
          .map((m) => m.id)
          .toSet();
      final existingUpdatedAts = Map.fromEntries(
        existingMemos
            .where((m) => m.source.platform == AIPlatform.chatgpt)
            .map((m) => MapEntry(m.id, m.updatedAt)),
      );

      progressNotifier.update(const ImportProgress(state: ImportState.parsing));

      // Parse using shared parser
      final result = parser.parse(
        content,
        existingIds: existingIds,
        existingUpdatedAts: existingUpdatedAts,
      );

      if (!result.success) {
        progressNotifier.update(const ImportProgress(state: ImportState.error));
        state = AsyncValue.data(result);
        return result;
      }

      progressNotifier.update(
        ImportProgress(
          state: ImportState.importing,
          totalConversations:
              result.newMemos.length + result.updatedMemos.length,
        ),
      );

      // Save to database
      var processed = 0;
      for (final memo in [...result.newMemos, ...result.updatedMemos]) {
        await db.upsertMemo(memo);
        processed++;
        progressNotifier.update(
          ref
              .read(chatGPTImportProgressProvider)
              .copyWith(
                processedConversations: processed,
              ),
        );
      }

      progressNotifier.update(
        const ImportProgress(
          state: ImportState.completed,
        ),
      );

      _logger.info(
        'ChatGPT import completed',
        data: {
          'new': result.newMemos.length,
          'updated': result.updatedMemos.length,
          'skipped': result.skippedCount,
        },
      );

      state = AsyncValue.data(result);
      return result;
    } catch (e, st) {
      _logger.error('ChatGPT import failed', error: e, stackTrace: st);
      progressNotifier.update(const ImportProgress(state: ImportState.error));
      final result = ImportResult<AIMemo>.failure(e.toString());
      state = AsyncValue.data(result);
      return result;
    }
  }
}

final chatGPTImportNotifierProvider =
    AsyncNotifierProvider<ChatGPTImportNotifier, ImportResult<AIMemo>?>(
      ChatGPTImportNotifier.new,
    );

// ============================================================================
// Memo Count Providers
// ============================================================================

/// Count of Claude memos
final claudeMemoCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(aiDatabaseProvider);
  final memos = await db.getAllMemos();
  return memos.where((m) => m.source.platform == AIPlatform.claude).length;
});

/// Count of ChatGPT memos
final chatGPTMemoCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(aiDatabaseProvider);
  final memos = await db.getAllMemos();
  return memos.where((m) => m.source.platform == AIPlatform.chatgpt).length;
});

/// Total memo count
final totalMemoCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(aiDatabaseProvider);
  final memos = await db.getAllMemos();
  return memos.length;
});
