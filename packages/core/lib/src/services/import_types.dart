/// Import types for Claude/ChatGPT/other AI platform imports
///
/// These types are platform-agnostic and can be used in both Desktop and Web.
library;

/// Import state enum for tracking import progress
enum ImportState { idle, reading, parsing, importing, completed, error }

/// Import progress tracking
class ImportProgress {
  final ImportState state;
  final int totalConversations;
  final int processedConversations;
  final String? currentFile;
  final String? statusMessage;

  const ImportProgress({
    this.state = ImportState.idle,
    this.totalConversations = 0,
    this.processedConversations = 0,
    this.currentFile,
    this.statusMessage,
  });

  /// Check if import is currently active
  bool get isActive =>
      state == ImportState.reading ||
      state == ImportState.parsing ||
      state == ImportState.importing;

  /// Progress percentage (0.0 - 1.0)
  double get progressPercent {
    if (totalConversations == 0) return 0;
    return processedConversations / totalConversations;
  }

  ImportProgress copyWith({
    ImportState? state,
    int? totalConversations,
    int? processedConversations,
    String? currentFile,
    String? statusMessage,
  }) {
    return ImportProgress(
      state: state ?? this.state,
      totalConversations: totalConversations ?? this.totalConversations,
      processedConversations:
          processedConversations ?? this.processedConversations,
      currentFile: currentFile ?? this.currentFile,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }

  static const initial = ImportProgress();
}

/// Import result
class ImportResult<T> {
  final bool success;
  final List<T> memos;
  final List<T> newMemos;
  final List<T> updatedMemos;
  final int skippedCount;
  final String? error;
  final Duration? duration;

  const ImportResult({
    required this.success,
    this.memos = const [],
    this.newMemos = const [],
    this.updatedMemos = const [],
    this.skippedCount = 0,
    this.error,
    this.duration,
  });

  factory ImportResult.failure(String error) {
    return ImportResult(success: false, error: error);
  }

  factory ImportResult.empty() {
    return const ImportResult(success: true, skippedCount: 0);
  }
}

/// Import constants
class ImportConstants {
  /// Maximum file size for web import (10MB)
  static const int maxWebFileSizeBytes = 10 * 1024 * 1024;

  /// Maximum file size for desktop import (100MB)
  static const int maxDesktopFileSizeBytes = 100 * 1024 * 1024;

  /// Batch size for database operations
  static const int batchSize = 100;

  ImportConstants._();
}

/// Import utilities
class ImportUtils {
  /// Format duration for display
  static String formatDuration(Duration duration) {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}秒';
    } else if (duration.inMinutes < 60) {
      return '${duration.inMinutes}分${duration.inSeconds % 60}秒';
    } else {
      return '${duration.inHours}時間${duration.inMinutes % 60}分';
    }
  }

  /// Generate unique ID
  static String generateId() {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch.toRadixString(36);
    final random = (now.microsecond * 1000 + now.millisecond)
        .toRadixString(36)
        .padLeft(4, '0');
    return '$timestamp$random';
  }

  ImportUtils._();
}
