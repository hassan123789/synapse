import 'dart:async';
import 'dart:io';
import 'package:watcher/watcher.dart';
import 'package:path/path.dart' as p;

/// Configuration for file watching
class WatcherConfig {
  final String path;
  final List<String> extensions;
  final Duration debounce;

  const WatcherConfig({
    required this.path,
    this.extensions = const ['.json'],
    this.debounce = const Duration(milliseconds: 500),
  });
}

/// Event emitted when files change
class FileChangeEvent {
  final String path;
  final ChangeType type;
  final DateTime timestamp;

  const FileChangeEvent({
    required this.path,
    required this.type,
    required this.timestamp,
  });
}

/// Service to watch file system for AI conversation files
class WatcherService {
  final List<WatcherConfig> configs;
  final StreamController<FileChangeEvent> _controller =
      StreamController.broadcast();

  final Map<String, DirectoryWatcher> _watchers = {};
  Timer? _debounceTimer;
  final Set<String> _pendingPaths = {};

  WatcherService(this.configs);

  /// Stream of file change events
  Stream<FileChangeEvent> get changes => _controller.stream;

  /// Start watching all configured paths
  Future<void> start() async {
    for (final config in configs) {
      await _watchPath(config);
    }
  }

  Future<void> _watchPath(WatcherConfig config) async {
    final dir = Directory(config.path);
    if (!await dir.exists()) {
      // Create directory if it doesn't exist
      await dir.create(recursive: true);
    }

    final watcher = DirectoryWatcher(config.path);
    _watchers[config.path] = watcher;

    watcher.events.listen((event) {
      // Filter by extension
      final ext = p.extension(event.path).toLowerCase();
      if (!config.extensions.contains(ext)) return;

      // Debounce rapid changes
      _pendingPaths.add(event.path);
      _debounceTimer?.cancel();
      _debounceTimer = Timer(config.debounce, () {
        for (final path in _pendingPaths) {
          _controller.add(FileChangeEvent(
            path: path,
            type: event.type,
            timestamp: DateTime.now(),
          ));
        }
        _pendingPaths.clear();
      });
    });
  }

  /// Stop watching and cleanup
  Future<void> stop() async {
    _debounceTimer?.cancel();
    for (final watcher in _watchers.values) {
      // Watchers auto-cleanup when their streams are closed
    }
    _watchers.clear();
    await _controller.close();
  }

  /// Get default Copilot Chat paths based on platform
  static List<WatcherConfig> getCopilotChatConfigs() {
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'] ?? '';
      final basePath = p.join(appData, 'Code', 'User', 'workspaceStorage');
      return [
        WatcherConfig(
          path: basePath,
          extensions: ['.json'],
        ),
      ];
    } else if (Platform.isMacOS) {
      final home = Platform.environment['HOME'] ?? '';
      final basePath = p.join(
        home,
        'Library',
        'Application Support',
        'Code',
        'User',
        'workspaceStorage',
      );
      return [
        WatcherConfig(
          path: basePath,
          extensions: ['.json'],
        ),
      ];
    } else if (Platform.isLinux) {
      final home = Platform.environment['HOME'] ?? '';
      final basePath = p.join(home, '.config', 'Code', 'User', 'workspaceStorage');
      return [
        WatcherConfig(
          path: basePath,
          extensions: ['.json'],
        ),
      ];
    }
    return [];
  }
}
