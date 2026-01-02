import 'dart:io';

import 'package:synapse_core/src/utils/logger/log_entry.dart';
import 'package:synapse_core/src/utils/logger/log_output.dart';

/// ファイル出力（永続化用）
///
/// ログローテーション対応
class FileOutput extends LogOutput {
  FileOutput({
    required this.directoryPath,
    this.filePrefix = 'synapse',
    this.maxFileSize = 5 * 1024 * 1024, // 5MB
    this.maxFiles = 5,
  });

  /// ログディレクトリのパス
  final String directoryPath;

  /// ファイル名プレフィックス
  final String filePrefix;

  /// 1ファイルの最大サイズ（バイト）
  final int maxFileSize;

  /// 保持する最大ファイル数
  final int maxFiles;

  /// 現在のログファイル
  File? _currentFile;

  /// 書き込み用シンク
  IOSink? _sink;

  @override
  String get name => 'File';

  @override
  Future<void> init() async {
    final dir = Directory(directoryPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    await _openLogFile();
  }

  Future<void> _openLogFile() async {
    final now = DateTime.now();
    final fileName =
        '${filePrefix}_${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}.log';

    _currentFile = File('$directoryPath/$fileName');
    _sink = _currentFile!.openWrite(mode: FileMode.append);
  }

  @override
  Future<void> output(LogEntry entry) async {
    if (_sink == null) await init();

    // ログローテーションチェック
    await _checkRotation();

    _sink?.writeln(entry.toFileString());
  }

  Future<void> _checkRotation() async {
    if (_currentFile == null) return;

    try {
      final size = await _currentFile!.length();
      if (size >= maxFileSize) {
        await _rotate();
      }
    } catch (_) {
      // ファイルがまだ存在しない場合は無視
    }
  }

  Future<void> _rotate() async {
    await _sink?.close();

    // 古いファイルを削除
    await _cleanOldFiles();

    // 新しいファイルを開く
    await _openLogFile();
  }

  Future<void> _cleanOldFiles() async {
    final dir = Directory(directoryPath);
    if (!await dir.exists()) return;

    final files = await dir
        .list()
        .where(
          (e) =>
              e is File &&
              e.path.contains(filePrefix) &&
              e.path.endsWith('.log'),
        )
        .cast<File>()
        .toList();

    if (files.length >= maxFiles) {
      // 更新日時でソートして古いものを削除
      files.sort(
        (a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()),
      );

      final toDelete = files.length - maxFiles + 1;
      for (var i = 0; i < toDelete; i++) {
        await files[i].delete();
      }
    }
  }

  @override
  Future<void> dispose() async {
    await _sink?.flush();
    await _sink?.close();
    _sink = null;
    _currentFile = null;
  }

  /// 全ログファイルのパスを取得
  Future<List<String>> getLogFiles() async {
    final dir = Directory(directoryPath);
    if (!await dir.exists()) return [];

    return dir
        .list()
        .where((e) => e is File && e.path.endsWith('.log'))
        .map((e) => e.path)
        .toList();
  }

  /// ログファイルの内容を取得
  Future<String> readLogFile(String path) async {
    final file = File(path);
    if (!await file.exists()) return '';
    return file.readAsString();
  }

  @override
  Future<void> clear() async {
    await dispose();

    final dir = Directory(directoryPath);
    if (await dir.exists()) {
      await for (final file in dir.list()) {
        if (file is File && file.path.endsWith('.log')) {
          await file.delete();
        }
      }
    }

    await init();
  }
}
