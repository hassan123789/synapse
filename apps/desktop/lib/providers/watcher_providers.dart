import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:path/path.dart' as p;
import 'package:synapse_core/synapse_core.dart';

import '../services/notification_service.dart';
import 'memo_providers.dart';

/// Watcher service state
enum WatcherState {
  stopped,
  running,
  error,
}

/// Watcher status provider
final watcherStateProvider = StateProvider<WatcherState>((ref) => WatcherState.stopped);

/// Watcher service provider
final watcherServiceProvider = Provider<CopilotWatcherService>((ref) {
  final repo = ref.watch(memoRepositoryProvider);
  final stateNotifier = ref.read(watcherStateProvider.notifier);

  return CopilotWatcherService(
    repository: repo,
    onStateChange: (state) => stateNotifier.state = state,
  );
});

/// Service that watches Copilot Chat files and saves new conversations
class CopilotWatcherService {
  final MemoRepository repository;
  final void Function(WatcherState state)? onStateChange;

  WatcherService? _watcher;
  final ParserService _parser = ParserService();
  StreamSubscription? _subscription;

  // Track processed files to avoid duplicates
  final Set<String> _processedSessions = {};

  CopilotWatcherService({
    required this.repository,
    this.onStateChange,
  });

  /// Start watching for Copilot Chat files
  Future<void> start() async {
    if (_watcher != null) return;

    try {
      final configs = _getCopilotChatPaths();
      if (configs.isEmpty) {
        onStateChange?.call(WatcherState.error);
        return;
      }

      _watcher = WatcherService(configs);

      _subscription = _watcher!.changes.listen(_handleFileChange);

      await _watcher!.start();
      onStateChange?.call(WatcherState.running);

      // Initial scan of existing files
      await _scanExistingFiles(configs);
    } catch (e) {
      onStateChange?.call(WatcherState.error);
    }
  }

  /// Stop watching
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    await _watcher?.stop();
    _watcher = null;
    onStateChange?.call(WatcherState.stopped);
  }

  /// Handle file change events
  Future<void> _handleFileChange(FileChangeEvent event) async {
    // Only process .json files in chatSessions folders
    if (!event.path.endsWith('.json')) return;
    if (!event.path.contains('chatSessions')) return;

    await _processFile(event.path);
  }

  /// Process a chat session file
  Future<void> _processFile(String filePath) async {
    try {
      final memo = await _parser.parseCopilotChat(filePath);
      if (memo == null) return;

      final sessionId = memo.source.sessionId;
      if (sessionId == null) return;

      // Skip if already processed
      if (_processedSessions.contains(sessionId)) return;

      // Check if already in DB
      final exists = await repository.existsBySessionId(sessionId);
      if (exists) {
        _processedSessions.add(sessionId);
        return;
      }

      // Save new memo
      await repository.save(memo);
      _processedSessions.add(sessionId);

      // Show notification for newly detected memo
      await NotificationService().showNewMemoNotification(
        title: memo.title,
        body: memo.messages.isNotEmpty
            ? memo.messages.first.content
            : 'New AI memo captured',
      );
    } catch (e) {
      // Log error silently
    }
  }

  /// Scan existing files on startup
  Future<void> _scanExistingFiles(List<WatcherConfig> configs) async {
    for (final config in configs) {
      await _scanDirectory(config.path);
    }
  }

  /// Recursively scan a directory for chat sessions
  Future<void> _scanDirectory(String dirPath) async {
    try {
      final dir = Directory(dirPath);
      if (!await dir.exists()) return;

      await for (final entity in dir.list(recursive: true)) {
        if (entity is File &&
            entity.path.endsWith('.json') &&
            entity.path.contains('chatSessions')) {
          await _processFile(entity.path);
        }
      }
    } catch (e) {
      // Permission errors, etc.
    }
  }

  /// Get Copilot Chat storage paths for current platform
  List<WatcherConfig> _getCopilotChatPaths() {
    final configs = <WatcherConfig>[];

    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'];
      if (appData != null) {
        // VS Code
        configs.add(WatcherConfig(
          path: p.join(appData, 'Code', 'User', 'workspaceStorage'),
        ));
        // VS Code Insiders
        configs.add(WatcherConfig(
          path: p.join(appData, 'Code - Insiders', 'User', 'workspaceStorage'),
        ));
      }
    } else if (Platform.isMacOS) {
      final home = Platform.environment['HOME'];
      if (home != null) {
        configs.add(WatcherConfig(
          path: p.join(home, 'Library', 'Application Support', 'Code', 'User', 'workspaceStorage'),
        ));
      }
    } else if (Platform.isLinux) {
      final home = Platform.environment['HOME'];
      if (home != null) {
        configs.add(WatcherConfig(
          path: p.join(home, '.config', 'Code', 'User', 'workspaceStorage'),
        ));
      }
    }

    // Filter to existing paths
    return configs.where((c) => Directory(c.path).existsSync()).toList();
  }

  /// Get count of processed sessions
  int get processedCount => _processedSessions.length;
}
