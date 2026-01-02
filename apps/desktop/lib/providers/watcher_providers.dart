import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:synapse_core/synapse_core.dart';

import '../core/constants.dart';
import '../services/notification_service.dart';
import 'memo_providers.dart';

/// Logger for watcher operations
final _logger = Logger.watcher('CopilotWatcher');

/// Watcher service state
enum WatcherState { stopped, running, error }

/// Watcher状態 Notifier
class WatcherStateNotifier extends Notifier<WatcherState> {
  @override
  WatcherState build() => WatcherState.stopped;

  void set(WatcherState state) => this.state = state;
}

/// Watcher status provider
final watcherStateProvider =
    NotifierProvider<WatcherStateNotifier, WatcherState>(
      WatcherStateNotifier.new,
    );

/// Watcher service provider
final watcherServiceProvider = Provider<CopilotWatcherService>((ref) {
  final repo = ref.watch(memoRepositoryProvider);
  final stateNotifier = ref.read(watcherStateProvider.notifier);

  return CopilotWatcherService(
    repository: repo,
    onStateChange: (state) => stateNotifier.set(state),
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

  // Batch notification support
  final List<String> _pendingNotifications = [];
  Timer? _notificationTimer;

  CopilotWatcherService({required this.repository, this.onStateChange});

  /// Start watching for Copilot Chat files
  ///
  /// Best Practice: DBキャッシュ優先パターン
  /// - 起動時は全ファイルスキャンを行わない（UIブロック回避）
  /// - DBに保存済みのメモを即座に表示
  /// - ウォッチャーで新規変更のみをリアルタイム検出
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

      // 🚀 Best Practice: 初期スキャンを削除
      // - 起動時のUIブロックを完全に回避
      // - 既存メモはDBから即座に表示される
      // - 新規メモはウォッチャーがリアルタイムで検出
      // await _scanExistingFiles(configs);  // 削除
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

    await _processFile(event.path, showNotification: true);
  }

  /// Process a chat session file
  /// Returns true if this was a new memo
  Future<bool> _processFile(
    String filePath, {
    bool showNotification = true,
  }) async {
    try {
      final memo = await _parser.parseCopilotChat(filePath);
      if (memo == null) {
        _logger.trace('Parse returned null for: $filePath');
        return false;
      }

      final sessionId = memo.source.sessionId;
      if (sessionId == null) {
        _logger.debug('No sessionId for: ${memo.title}');
        return false;
      }

      // Skip if already processed
      if (_processedSessions.contains(sessionId)) {
        _logger.trace('Already processed in memory: $sessionId');
        return false;
      }

      // Check if already in DB
      final exists = await repository.existsBySessionId(sessionId);
      if (exists) {
        _processedSessions.add(sessionId);
        _logger.trace('Already in DB: $sessionId - ${memo.title}');
        return false;
      }

      // Save new memo
      await repository.save(memo);
      _processedSessions.add(sessionId);
      _logger.info(
        'NEW memo saved',
        data: {'sessionId': sessionId, 'title': memo.title},
      );

      // Queue notification for batching
      if (showNotification) {
        _queueNotification(memo.title);
      }
      return true;
    } catch (e, stackTrace) {
      _logger.error('Error processing file', error: e, stackTrace: stackTrace);
      return false;
    }
  }

  /// Queue a notification and batch multiple notifications together
  void _queueNotification(String title) {
    _pendingNotifications.add(title);
    _notificationTimer?.cancel();
    _notificationTimer = Timer(
      NotificationConstants.batchDelay,
      _flushNotifications,
    );
  }

  /// Flush pending notifications as a single batch
  Future<void> _flushNotifications() async {
    if (_pendingNotifications.isEmpty) return;

    final count = _pendingNotifications.length;
    final titles = List<String>.from(_pendingNotifications);
    _pendingNotifications.clear();

    if (count == 1) {
      await NotificationService().showNewMemoNotification(
        title: titles.first,
        body: '新しいメモが追加されました',
      );
    } else {
      await NotificationService().showNewMemoNotification(
        title: '$count件のメモが追加されました',
        body: titles.take(3).join('、') + (count > 3 ? ' 他' : ''),
      );
    }
  }

  /// Manual refresh: scan existing files
  ///
  /// 手動リフレッシュ用に公開。起動時には自動実行しない。
  Future<int> scanExistingFiles() async {
    final configs = _getCopilotChatPaths();
    int count = 0;
    for (final config in configs) {
      count += await _scanDirectory(config.path);
    }
    return count;
  }

  /// Recursively scan a directory for chat sessions
  Future<int> _scanDirectory(String dirPath) async {
    int count = 0;
    try {
      final dir = Directory(dirPath);
      if (!await dir.exists()) return 0;

      await for (final entity in dir.list(recursive: true)) {
        if (entity is File &&
            entity.path.endsWith('.json') &&
            entity.path.contains('chatSessions')) {
          final wasNew = await _processFile(
            entity.path,
            showNotification: false,
          );
          if (wasNew) count++;
        }
      }
    } catch (e) {
      _logger.warning(
        'Failed to scan directory',
        data: {'path': dirPath},
        error: e,
      );
    }
    return count;
  }

  /// Get Copilot Chat storage paths for current platform
  List<WatcherConfig> _getCopilotChatPaths() {
    final configs = <WatcherConfig>[];

    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'];
      if (appData != null) {
        // VS Code
        configs.add(
          WatcherConfig(
            path: p.join(appData, 'Code', 'User', 'workspaceStorage'),
          ),
        );
        // VS Code Insiders
        configs.add(
          WatcherConfig(
            path: p.join(
              appData,
              'Code - Insiders',
              'User',
              'workspaceStorage',
            ),
          ),
        );
      }
    } else if (Platform.isMacOS) {
      final home = Platform.environment['HOME'];
      if (home != null) {
        configs.add(
          WatcherConfig(
            path: p.join(
              home,
              'Library',
              'Application Support',
              'Code',
              'User',
              'workspaceStorage',
            ),
          ),
        );
      }
    } else if (Platform.isLinux) {
      final home = Platform.environment['HOME'];
      if (home != null) {
        configs.add(
          WatcherConfig(
            path: p.join(home, '.config', 'Code', 'User', 'workspaceStorage'),
          ),
        );
      }
    }

    // Filter to existing paths
    return configs.where((c) => Directory(c.path).existsSync()).toList();
  }

  /// Get count of processed sessions
  int get processedCount => _processedSessions.length;
}
