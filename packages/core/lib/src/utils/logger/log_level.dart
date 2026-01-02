/// ログレベル定義
///
/// 数値が大きいほど重要度が高い
enum LogLevel {
  /// 超詳細デバッグ（メソッド呼び出し、変数値）
  trace(0, '🔬', 'TRACE'),

  /// 開発時デバッグ（パース処理、DB操作詳細）
  debug(1, '🐛', 'DEBUG'),

  /// 通常イベント（アプリ起動、メモ保存）
  info(2, 'ℹ️', 'INFO'),

  /// 潜在的問題（パース失敗、リトライ）
  warning(3, '⚠️', 'WARN'),

  /// エラー（回復可能）
  error(4, '❌', 'ERROR'),

  /// 致命的エラー（アプリクラッシュ）
  fatal(5, '💀', 'FATAL')
  ;

  final int value;
  final String emoji;
  final String label;

  const LogLevel(this.value, this.emoji, this.label);

  /// このレベル以上のログを出力すべきか判定
  bool shouldLog(LogLevel minLevel) => value >= minLevel.value;
}

/// ログカテゴリ定義
enum LogCategory {
  /// アプリケーションライフサイクル
  app('APP'),

  /// データベース操作
  db('DB'),

  /// チャットログパース
  parser('PARSER'),

  /// ファイル監視
  watcher('WATCHER'),

  /// UI操作
  ui('UI'),

  /// エクスポート処理
  export('EXPORT'),

  /// ネットワーク（将来用）
  network('NET'),

  /// その他
  general('GENERAL')
  ;

  final String label;

  const LogCategory(this.label);
}
