import 'package:synapse_core/src/utils/logger/log_level.dart';

/// 構造化ログエントリ
class LogEntry {
  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.category,
    required this.loggerName,
    required this.message,
    this.error,
    this.stackTrace,
    this.data,
  });

  /// ログ発生時刻
  final DateTime timestamp;

  /// ログレベル
  final LogLevel level;

  /// ログカテゴリ
  final LogCategory category;

  /// ロガー名（クラス名など）
  final String loggerName;

  /// ログメッセージ
  final String message;

  /// エラーオブジェクト（オプション）
  final Object? error;

  /// スタックトレース（オプション）
  final StackTrace? stackTrace;

  /// 追加データ（構造化ログ用）
  final Map<String, dynamic>? data;

  /// コンソール用フォーマット
  String toConsoleString() {
    final time =
        '${timestamp.hour.toString().padLeft(2, '0')}:'
        '${timestamp.minute.toString().padLeft(2, '0')}:'
        '${timestamp.second.toString().padLeft(2, '0')}.'
        '${timestamp.millisecond.toString().padLeft(3, '0')}';

    final buffer = StringBuffer();
    buffer.write(
      '${level.emoji} $time [${category.label}/$loggerName] $message',
    );

    if (data != null && data!.isNotEmpty) {
      buffer.write(' $data');
    }

    if (error != null) {
      buffer.write('\n  Error: $error');
    }

    if (stackTrace != null) {
      buffer.write('\n  StackTrace:\n$stackTrace');
    }

    return buffer.toString();
  }

  /// ファイル用フォーマット（タブ区切り）
  String toFileString() {
    final time = timestamp.toIso8601String();
    final errorStr = error?.toString().replaceAll('\n', r'\n') ?? '';
    final dataStr = data?.toString() ?? '';

    return '$time\t${level.label}\t${category.label}\t$loggerName\t$message\t$errorStr\t$dataStr';
  }

  /// JSON形式
  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'level': level.name,
    'category': category.name,
    'logger': loggerName,
    'message': message,
    if (error != null) 'error': error.toString(),
    if (stackTrace != null) 'stackTrace': stackTrace.toString(),
    if (data != null) 'data': data,
  };

  @override
  String toString() => toConsoleString();
}
