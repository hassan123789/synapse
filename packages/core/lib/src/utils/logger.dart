import 'dart:developer' as developer;

/// Log levels for the application
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

/// Simple logging service for core package
///
/// Can be replaced with a more sophisticated logger in the app layer
class Logger {
  const Logger(this.name, {this.enabled = true});
  final String name;
  final bool enabled;

  void debug(String message) => _log(LogLevel.debug, message);
  void info(String message) => _log(LogLevel.info, message);
  void warning(String message, {Object? error}) =>
      _log(LogLevel.warning, message, error: error);
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(LogLevel.error, message, error: error, stackTrace: stackTrace);

  void _log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!enabled) return;

    final prefix = switch (level) {
      LogLevel.debug => '🐛',
      LogLevel.info => 'ℹ️',
      LogLevel.warning => '⚠️',
      LogLevel.error => '❌',
    };

    developer.log(
      '$prefix [$name] $message',
      name: 'Synapse',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
