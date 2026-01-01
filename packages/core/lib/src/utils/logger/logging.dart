/// Synapse Logging System
///
/// プロレベルのロギングシステム。複数の出力先、ログレベル、
/// カテゴリ、構造化ログをサポート。
///
/// ## 使用方法
///
/// ```dart
/// // 1. アプリ起動時に初期化
/// await LogService.instance.init(minLevel: LogLevel.debug);
///
/// // 2. ファイル出力を追加（オプション）
/// await LogService.instance.addOutput(
///   FileOutput(directoryPath: '/path/to/logs'),
/// );
///
/// // 3. 各クラスでロガーを作成
/// final _log = Logger.db('MemoRepository');
///
/// // 4. ログを出力
/// _log.info('Memo saved', data: {'id': memo.id});
/// _log.error('Failed to save', error: e, stackTrace: st);
///
/// // 5. 処理時間を計測
/// final result = await _log.measureAsync('fetchMemos', () => repo.getAll());
/// ```
library;

export 'log_level.dart';
export 'log_entry.dart';
export 'log_output.dart';
export 'console_output.dart';
export 'memory_output.dart';
export 'file_output.dart';
export 'log_service.dart';
export 'logger.dart';
