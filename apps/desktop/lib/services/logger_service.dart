import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Log levels for the application
enum LogLevel { debug, info, warning, error }

/// Professional logging service for the application
///
/// - In debug mode: logs to console with colored output
/// - In release mode: only logs warnings and errors
class LoggerService {
  static final LoggerService _instance = LoggerService._();
  factory LoggerService() => _instance;
  LoggerService._();

  /// Minimum log level (can be configured at runtime)
  LogLevel minLevel = kDebugMode ? LogLevel.debug : LogLevel.warning;

  /// Log a debug message (only in debug mode)
  void debug(String message, {String? tag}) {
    _log(LogLevel.debug, message, tag: tag);
  }

  /// Log an info message
  void info(String message, {String? tag}) {
    _log(LogLevel.info, message, tag: tag);
  }

  /// Log a warning message
  void warning(String message, {String? tag, Object? error}) {
    _log(LogLevel.warning, message, tag: tag, error: error);
  }

  /// Log an error message with optional stack trace
  void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.error,
      message,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void _log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level.index < minLevel.index) return;

    final prefix = tag != null ? '[$tag] ' : '';
    final levelEmoji = switch (level) {
      LogLevel.debug => '🐛',
      LogLevel.info => 'ℹ️',
      LogLevel.warning => '⚠️',
      LogLevel.error => '❌',
    };

    final fullMessage = '$levelEmoji $prefix$message';

    if (kDebugMode) {
      // Use developer.log for better DevTools integration
      developer.log(
        fullMessage,
        name: 'Synapse',
        error: error,
        stackTrace: stackTrace,
        level: _levelToInt(level),
      );
    } else if (level.index >= LogLevel.warning.index) {
      // In release, still log warnings and errors
      // ignore: avoid_print
      print(fullMessage);
      if (error != null) {
        // ignore: avoid_print
        print('  Error: $error');
      }
    }
  }

  int _levelToInt(LogLevel level) {
    return switch (level) {
      LogLevel.debug => 500,
      LogLevel.info => 800,
      LogLevel.warning => 900,
      LogLevel.error => 1000,
    };
  }
}

/// Global logger instance for convenience
final logger = LoggerService();
