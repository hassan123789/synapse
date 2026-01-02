import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:synapse_core/src/utils/logger/logging.dart';
import 'package:watcher/watcher.dart';

/// Configuration for file watching
class WatcherConfig {
  const WatcherConfig({
    required this.path,
    this.extensions = const ['.json'],
    this.debounce = const Duration(milliseconds: 500),
  });
  final String path;
  final List<String> extensions;
  final Duration debounce;
}

/// Event emitted when files change
class FileChangeEvent {
  const FileChangeEvent({
    required this.path,
    required this.type,
    required this.timestamp,
  });
  final String path;
  final ChangeType type;
  final DateTime timestamp;
}

/// Service to watch file system for AI conversation files
class WatcherService {
  WatcherService(this.configs) {
    _logger.debug('Initialized with ${configs.length} configs');
  }
  final List<WatcherConfig> configs;
  final StreamController<FileChangeEvent> _controller =
      StreamController.broadcast();
  final Logger _logger = Logger.watcher('WatcherService');

  final Map<String, DirectoryWatcher> _watchers = {};
  Timer? _debounceTimer;
  final Set<String> _pendingPaths = {};

  /// Stream of file change events
  Stream<FileChangeEvent> get changes => _controller.stream;

  /// Start watching all configured paths
  Future<void> start() async {
    _logger.info(
      'Starting file watchers',
      data: {
        'configCount': configs.length,
        'paths': configs.map((c) => c.path).toList(),
      },
    );

    for (final config in configs) {
      await _watchPath(config);
    }

    _logger.info('All watchers started successfully');
  }

  Future<void> _watchPath(WatcherConfig config) async {
    final dir = Directory(config.path);
    if (!await dir.exists()) {
      _logger.debug('Creating directory', data: {'path': config.path});
      await dir.create(recursive: true);
    }

    final watcher = DirectoryWatcher(config.path);
    _watchers[config.path] = watcher;
    _logger.debug(
      'Watcher created',
      data: {
        'path': config.path,
        'extensions': config.extensions,
      },
    );

    watcher.events.listen(
      (event) {
        // Filter by extension
        final ext = p.extension(event.path).toLowerCase();
        if (!config.extensions.contains(ext)) return;

        _logger.trace(
          'File event detected',
          data: {
            'path': event.path,
            'type': event.type.toString(),
          },
        );

        // Debounce rapid changes
        _pendingPaths.add(event.path);
        _debounceTimer?.cancel();
        _debounceTimer = Timer(config.debounce, () {
          _logger.debug(
            'Processing ${_pendingPaths.length} pending file changes',
          );
          for (final path in _pendingPaths) {
            _controller.add(
              FileChangeEvent(
                path: path,
                type: event.type,
                timestamp: DateTime.now(),
              ),
            );
          }
          _pendingPaths.clear();
        });
      },
      onError: (Object error, StackTrace stackTrace) {
        _logger.error(
          'Watcher error',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }

  /// Stop watching and cleanup
  Future<void> stop() async {
    _logger.info('Stopping file watchers');
    _debounceTimer?.cancel();
    // Watchers auto-cleanup when their streams are closed
    _watchers.clear();
    await _controller.close();
    _logger.debug('All watchers stopped');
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
      final basePath = p.join(
        home,
        '.config',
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
    }
    return [];
  }
}
