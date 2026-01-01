import 'package:synapse_core/synapse_core.dart';

/// インポート状態（Claude Desktop / ChatGPT 共通）
enum ImportState {
  idle,
  reading,
  parsing,
  importing,
  completed,
  error,
}

/// インポート進捗（Claude Desktop / ChatGPT 共通）
class ImportProgress {
  final ImportState state;
  final int totalConversations;
  final int processedConversations;
  final int importedMemos;
  final int skippedMemos;
  final String? error;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const ImportProgress({
    this.state = ImportState.idle,
    this.totalConversations = 0,
    this.processedConversations = 0,
    this.importedMemos = 0,
    this.skippedMemos = 0,
    this.error,
    this.startedAt,
    this.completedAt,
  });

  ImportProgress copyWith({
    ImportState? state,
    int? totalConversations,
    int? processedConversations,
    int? importedMemos,
    int? skippedMemos,
    String? error,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return ImportProgress(
      state: state ?? this.state,
      totalConversations: totalConversations ?? this.totalConversations,
      processedConversations:
          processedConversations ?? this.processedConversations,
      importedMemos: importedMemos ?? this.importedMemos,
      skippedMemos: skippedMemos ?? this.skippedMemos,
      error: error ?? this.error,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  double get progressPercent {
    if (totalConversations == 0) return 0;
    return processedConversations / totalConversations;
  }

  Duration? get duration {
    if (startedAt == null) return null;
    final end = completedAt ?? DateTime.now();
    return end.difference(startedAt!);
  }

  bool get isActive =>
      state == ImportState.reading ||
      state == ImportState.parsing ||
      state == ImportState.importing;
}

/// インポート結果（Claude Desktop / ChatGPT 共通）
class ImportResult {
  final bool success;
  final List<AIMemo> newMemos;
  final List<AIMemo> updatedMemos;
  final int skippedCount;
  final String? error;

  const ImportResult({
    required this.success,
    this.newMemos = const [],
    this.updatedMemos = const [],
    this.skippedCount = 0,
    this.error,
  });

  /// 全メモ（新規 + 更新）
  List<AIMemo> get memos => [...newMemos, ...updatedMemos];

  factory ImportResult.success({
    List<AIMemo> newMemos = const [],
    List<AIMemo> updatedMemos = const [],
    int skippedCount = 0,
  }) =>
      ImportResult(
        success: true,
        newMemos: newMemos,
        updatedMemos: updatedMemos,
        skippedCount: skippedCount,
      );

  factory ImportResult.failure(String error) => ImportResult(
        success: false,
        error: error,
      );
}

/// インポート関連の定数
class ImportConstants {
  ImportConstants._();

  /// Isolate で処理するファイルサイズの閾値（5MB）
  static const int isolateThresholdBytes = 5 * 1024 * 1024;

  /// タイトルの最大長
  static const int maxTitleLength = 50;
}

/// インポート関連のユーティリティ
class ImportUtils {
  ImportUtils._();

  /// 一意なIDを生成（Isolate内でも動作）
  static String generateId(String prefix) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = _generateRandomString(8);
    return '${prefix}_${timestamp}_$random';
  }

  /// ランダム文字列を生成（擬似乱数、Isolate対応）
  static String _generateRandomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final seed = DateTime.now().microsecondsSinceEpoch;
    return List.generate(
      length,
      (i) => chars[(seed ~/ (i + 1) + i * 17) % chars.length],
    ).join();
  }
}
