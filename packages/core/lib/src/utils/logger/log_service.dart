import 'dart:async';

import 'log_entry.dart';
import 'log_level.dart';
import 'log_output.dart';
import 'console_output.dart';
import 'memory_output.dart';

/// 中央ログサービス（シングルトン）
///
/// アプリ全体のログを管理し、複数の出力先に配信
class LogService {
  static LogService? _instance;

  /// シングルトンインスタンス
  static LogService get instance {
    _instance ??= LogService._();
    return _instance!;
  }

  LogService._();

  /// 出力先リスト
  final List<LogOutput> _outputs = [];

  /// 最小ログレベル（これ以上のレベルのみ出力）
  LogLevel _minLevel = LogLevel.debug;

  /// カテゴリ別の最小レベル（オーバーライド用）
  final Map<LogCategory, LogLevel> _categoryLevels = {};

  /// 非同期出力キュー
  final _logQueue = StreamController<LogEntry>.broadcast();

  /// 初期化済みフラグ
  bool _initialized = false;

  /// 最小ログレベルを取得
  LogLevel get minLevel => _minLevel;

  /// 最小ログレベルを設定
  set minLevel(LogLevel level) {
    _minLevel = level;
  }

  /// メモリ出力（UIで使用）
  MemoryOutput? get memoryOutput {
    for (final output in _outputs) {
      if (output is MemoryOutput) return output;
    }
    return null;
  }

  /// 全出力先のリスト（読み取り専用）
  List<LogOutput> get outputs => List.unmodifiable(_outputs);

  /// 初期化
  Future<void> init({
    LogLevel minLevel = LogLevel.debug,
    List<LogOutput>? outputs,
  }) async {
    if (_initialized) return;

    _minLevel = minLevel;

    // デフォルト出力先
    if (outputs == null) {
      _outputs.add(ConsoleOutput());
      _outputs.add(MemoryOutput(maxEntries: 500));
    } else {
      _outputs.addAll(outputs);
    }

    // 各出力先を初期化
    for (final output in _outputs) {
      await output.init();
    }

    // 非同期出力処理
    _logQueue.stream.listen(_processLog);

    _initialized = true;
  }

  /// 出力先を追加
  Future<void> addOutput(LogOutput output) async {
    await output.init();
    _outputs.add(output);
  }

  /// カテゴリ別レベルを設定
  void setCategoryLevel(LogCategory category, LogLevel level) {
    _categoryLevels[category] = level;
  }

  /// ログを記録
  void log(LogEntry entry) {
    // レベルチェック
    final effectiveLevel = _categoryLevels[entry.category] ?? _minLevel;
    if (!entry.level.shouldLog(effectiveLevel)) return;

    // キューに追加（非同期処理）
    _logQueue.add(entry);
  }

  /// ログを同期的に処理（内部用）
  Future<void> _processLog(LogEntry entry) async {
    for (final output in _outputs) {
      try {
        await output.output(entry);
      } catch (e) {
        // 出力エラーは無視（無限ループ防止）
      }
    }
  }

  /// 全ログをクリア
  Future<void> clearAll() async {
    for (final output in _outputs) {
      await output.clear();
    }
  }

  /// クリーンアップ
  Future<void> dispose() async {
    await _logQueue.close();

    for (final output in _outputs) {
      await output.dispose();
    }
    _outputs.clear();
    _initialized = false;
  }

  /// リセット（テスト用）
  static void reset() {
    _instance?.dispose();
    _instance = null;
  }
}
