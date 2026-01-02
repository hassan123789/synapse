import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:synapse_core/src/utils/logger/log_entry.dart';
import 'package:synapse_core/src/utils/logger/log_level.dart';
import 'package:synapse_core/src/utils/logger/log_output.dart';

/// コンソール出力（デバッグ用）
class ConsoleOutput extends LogOutput {

  ConsoleOutput({
    this.useColors = true,
    this.printToStdout = true,
  });
  /// ANSIカラーを使用するか
  final bool useColors;

  /// ターミナル（stdout）にも出力するか
  final bool printToStdout;

  @override
  String get name => 'Console';

  @override
  Future<void> output(LogEntry entry) async {
    final message = entry.toConsoleString();

    // ターミナル（PowerShell等）への出力
    if (printToStdout) {
      final coloredMessage = useColors
          ? _colorize(message, entry.level)
          : message;

      // debugPrint は長いメッセージも切れずに出力
      if (kDebugMode) {
        debugPrint(coloredMessage);
      } else {
        // リリースモードでは warning 以上のみ stdout に出力
        if (entry.level.value >= LogLevel.warning.value) {
          stdout.writeln(coloredMessage);
        }
      }
    }

    // Note: developer.log は Flutter DevTools 向けだが、debugPrint で十分なので省略
    // 必要な場合のみ有効化（重複出力になるため通常は無効）
  }

  /// ANSIカラーコードでメッセージを色付け
  String _colorize(String message, LogLevel level) {
    // ANSIカラーコード
    const reset = '\x1B[0m';
    final color = switch (level) {
      LogLevel.trace => '\x1B[90m',   // Gray
      LogLevel.debug => '\x1B[36m',   // Cyan
      LogLevel.info => '\x1B[32m',    // Green
      LogLevel.warning => '\x1B[33m', // Yellow
      LogLevel.error => '\x1B[31m',   // Red
      LogLevel.fatal => '\x1B[35m',   // Magenta
    };
    return '$color$message$reset';
  }
}
