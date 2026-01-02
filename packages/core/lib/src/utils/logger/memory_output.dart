import 'dart:collection';

import 'package:synapse_core/src/utils/logger/log_entry.dart';
import 'package:synapse_core/src/utils/logger/log_level.dart';
import 'package:synapse_core/src/utils/logger/log_output.dart';

/// メモリ内ログ出力（UIで表示用）
///
/// リングバッファで最新N件のログを保持
class MemoryOutput extends LogOutput {
  MemoryOutput({this.maxEntries = 1000, this.onLogAdded});

  /// 保持する最大ログ数
  final int maxEntries;

  /// ログエントリのリングバッファ
  final Queue<LogEntry> _entries = Queue();

  /// ログ追加時のコールバック
  void Function(LogEntry entry)? onLogAdded;

  @override
  String get name => 'Memory';

  @override
  Future<void> output(LogEntry entry) async {
    _entries.addLast(entry);

    // 最大数を超えたら古いログを削除
    while (_entries.length > maxEntries) {
      _entries.removeFirst();
    }

    onLogAdded?.call(entry);
  }

  /// 全ログを取得
  List<LogEntry> get entries => _entries.toList();

  /// 最新N件を取得
  List<LogEntry> getLatest(int count) {
    final list = _entries.toList();
    if (list.length <= count) return list;
    return list.sublist(list.length - count);
  }

  /// レベルでフィルタ
  List<LogEntry> filterByLevel(LogLevel level) {
    return _entries.where((e) => e.level == level).toList();
  }

  /// カテゴリでフィルタ
  List<LogEntry> filterByCategory(LogCategory category) {
    return _entries.where((e) => e.category == category).toList();
  }

  /// 検索
  List<LogEntry> search(String query) {
    final lowerQuery = query.toLowerCase();
    return _entries
        .where(
          (e) =>
              e.message.toLowerCase().contains(lowerQuery) ||
              e.loggerName.toLowerCase().contains(lowerQuery),
        )
        .toList();
  }

  /// 複合フィルタで取得
  List<LogEntry> getEntries({
    LogLevel? minLevel,
    LogCategory? category,
    String? search,
  }) {
    var result = _entries.toList();

    if (minLevel != null) {
      result = result.where((e) => e.level.index >= minLevel.index).toList();
    }

    if (category != null) {
      result = result.where((e) => e.category == category).toList();
    }

    if (search != null && search.isNotEmpty) {
      final lowerSearch = search.toLowerCase();
      result = result
          .where(
            (e) =>
                e.message.toLowerCase().contains(lowerSearch) ||
                e.loggerName.toLowerCase().contains(lowerSearch),
          )
          .toList();
    }

    return result;
  }

  @override
  Future<void> clear() async {
    _entries.clear();
  }

  /// ログ数
  int get length => _entries.length;
}
