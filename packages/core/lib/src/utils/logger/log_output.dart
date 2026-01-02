import 'package:synapse_core/src/utils/logger/log_entry.dart';

/// ログ出力先の抽象インターフェース
abstract class LogOutput {
  /// 出力先の名前
  String get name;

  /// ログを出力
  Future<void> output(LogEntry entry);

  /// 初期化
  Future<void> init() async {}

  /// クリーンアップ
  Future<void> dispose() async {}

  /// ログをクリア（対応している場合）
  Future<void> clear() async {}
}
