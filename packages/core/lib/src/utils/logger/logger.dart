import 'package:synapse_core/src/utils/logger/log_entry.dart';
import 'package:synapse_core/src/utils/logger/log_level.dart';
import 'package:synapse_core/src/utils/logger/log_service.dart';

/// カテゴリ別ロガー
///
/// 各クラス/モジュールで使用する軽量なロガーインスタンス
class Logger {
  const Logger(this.name, {this.category = LogCategory.general});

  /// ファクトリメソッド（よく使うカテゴリ用）
  factory Logger.app(String name) => Logger(name, category: LogCategory.app);
  factory Logger.db(String name) => Logger(name, category: LogCategory.db);
  factory Logger.parser(String name) =>
      Logger(name, category: LogCategory.parser);
  factory Logger.watcher(String name) =>
      Logger(name, category: LogCategory.watcher);
  factory Logger.ui(String name) => Logger(name, category: LogCategory.ui);
  factory Logger.export(String name) =>
      Logger(name, category: LogCategory.export);

  /// ロガー名（通常はクラス名）
  final String name;

  /// ログカテゴリ
  final LogCategory category;

  /// TRACE レベル
  void trace(String message, {Map<String, dynamic>? data}) {
    _log(LogLevel.trace, message, data: data);
  }

  /// DEBUG レベル
  void debug(String message, {Map<String, dynamic>? data}) {
    _log(LogLevel.debug, message, data: data);
  }

  /// INFO レベル
  void info(String message, {Map<String, dynamic>? data}) {
    _log(LogLevel.info, message, data: data);
  }

  /// WARNING レベル
  void warning(String message, {Object? error, Map<String, dynamic>? data}) {
    _log(LogLevel.warning, message, error: error, data: data);
  }

  /// ERROR レベル
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
  }) {
    _log(
      LogLevel.error,
      message,
      error: error,
      stackTrace: stackTrace,
      data: data,
    );
  }

  /// FATAL レベル
  void fatal(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
  }) {
    _log(
      LogLevel.fatal,
      message,
      error: error,
      stackTrace: stackTrace,
      data: data,
    );
  }

  /// 処理時間を計測するヘルパー
  T measure<T>(String operation, T Function() action) {
    final stopwatch = Stopwatch()..start();
    try {
      final result = action();
      stopwatch.stop();
      debug(
        '$operation completed',
        data: {'duration_ms': stopwatch.elapsedMilliseconds},
      );
      return result;
    } catch (e, st) {
      stopwatch.stop();
      error(
        '$operation failed',
        error: e,
        stackTrace: st,
        data: {'duration_ms': stopwatch.elapsedMilliseconds},
      );
      rethrow;
    }
  }

  /// 非同期処理時間を計測するヘルパー
  Future<T> measureAsync<T>(
    String operation,
    Future<T> Function() action,
  ) async {
    final stopwatch = Stopwatch()..start();
    try {
      final result = await action();
      stopwatch.stop();
      debug(
        '$operation completed',
        data: {'duration_ms': stopwatch.elapsedMilliseconds},
      );
      return result;
    } catch (e, st) {
      stopwatch.stop();
      error(
        '$operation failed',
        error: e,
        stackTrace: st,
        data: {'duration_ms': stopwatch.elapsedMilliseconds},
      );
      rethrow;
    }
  }

  void _log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
  }) {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      category: category,
      loggerName: name,
      message: message,
      error: error,
      stackTrace: stackTrace,
      data: data,
    );

    LogService.instance.log(entry);
  }
}
