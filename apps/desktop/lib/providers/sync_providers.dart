import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import '../services/google_auth_service.dart';
import '../services/google_drive_service.dart';
import 'memo_providers.dart';
import 'watcher_providers.dart';

// ============================================================================
// サービスプロバイダー（Singleton の代替）
// ============================================================================

/// GoogleAuthService のプロバイダー
final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  return GoogleAuthService();
});

/// GoogleDriveService のプロバイダー
final googleDriveServiceProvider = Provider<GoogleDriveService>((ref) {
  final authService = ref.watch(googleAuthServiceProvider);
  return GoogleDriveService(authService);
});

// ============================================================================
// 認証・同期状態プロバイダー
// ============================================================================

/// Google アカウント認証状態の Provider
final googleAuthProvider =
    AsyncNotifierProvider<GoogleAuthNotifier, GoogleAccount?>(
  GoogleAuthNotifier.new,
);

/// Google Drive 同期状態の Provider
/// 初期値は idle、その後はストリームを監視
final driveSyncStateProvider = StreamProvider<DriveSyncState>((ref) {
  final driveService = ref.watch(googleDriveServiceProvider);
  return Stream.value(driveService.state)
      .asyncExpand((_) => driveService.stateStream)
      .asBroadcastStream();
});

/// 同期状態（シンプルバージョン）
final currentSyncStateProvider = Provider<DriveSyncState>((ref) {
  final driveService = ref.watch(googleDriveServiceProvider);
  return driveService.state;
});

/// 最後の同期結果の Provider
final lastSyncResultProvider = Provider<SyncResult?>((ref) {
  final driveService = ref.watch(googleDriveServiceProvider);
  return driveService.lastResult;
});

/// Google Drive 接続済みかどうか
final isDriveConnectedProvider = Provider<bool>((ref) {
  final authState = ref.watch(googleAuthProvider);
  return authState.value != null;
});

/// Google アカウント認証を管理する Notifier
class GoogleAuthNotifier extends AsyncNotifier<GoogleAccount?> {
  final _logger = Logger('GoogleAuthNotifier');
  Timer? _periodicSyncTimer;

  GoogleAuthService get _authService => ref.read(googleAuthServiceProvider);
  GoogleDriveService get _driveService => ref.read(googleDriveServiceProvider);

  @override
  Future<GoogleAccount?> build() async {
    // 保存されたセッションを復元
    final restored = await _authService.restoreSession();
    if (restored) {
      final account = _authService.currentAccount;

      // 起動時に自動同期を実行（少し遅延させてUIの準備を待つ）
      Future.delayed(const Duration(seconds: 2), () {
        _performInitialSync();
        _startPeriodicSync();
      });

      return account;
    }
    return null;
  }

  /// 定期同期を開始（5分ごと）
  void _startPeriodicSync() {
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (_authService.isSignedIn) {
        _logger.debug('Periodic sync triggered');
        ref.read(memoSyncProvider.notifier).sync();
      }
    });
  }

  /// Google アカウントにサインイン
  Future<void> signIn() async {
    state = const AsyncValue.loading();

    try {
      final account = await _authService.signIn();
      state = AsyncValue.data(account);

      // サインイン成功したら初回同期と定期同期を開始
      if (account != null) {
        await _performInitialSync();
        _startPeriodicSync();
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// サインアウト
  Future<void> signOut() async {
    try {
      _periodicSyncTimer?.cancel();
      await _authService.signOut();
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// 初回同期を実行
  ///
  /// 3層データソース同期 (ベストプラクティス):
  /// 1. VS Code Copilot Chat (読み取り専用) → DBに追加
  /// 2. Google Drive ↔ ローカルDB マージ (LWW)
  /// 3. マージ結果を両方に保存
  Future<void> _performInitialSync() async {
    try {
      // ステップ1: VS Code Copilot Chatから新しいセッションをスキャン
      final watcher = ref.read(watcherServiceProvider);
      final newCount = await watcher.scanExistingFiles();
      if (newCount > 0) {
        _logger.info('Imported $newCount new memos from VS Code');
      }

      // ステップ2: ローカルDBのメモを取得
      final db = ref.read(databaseProvider);
      final localMemos = await db.getAllMemos();

      // ステップ3: Drive と同期 (マージ + LWW)
      final merged = await _driveService.syncMemos(localMemos);

      if (merged != null && merged.isNotEmpty) {
        // ステップ4: マージ結果をローカルに保存
        await db.saveAllMemos(merged);

        // UI を更新
        ref.invalidate(memosStreamProvider);
        _logger.info('Initial sync completed: ${merged.length} memos');
      }
    } catch (e) {
      // 同期エラーはログに記録するが、サインイン自体は成功扱い
      _logger.error('Initial sync failed', error: e);
    }
  }
}

/// メモ同期 Notifier
class MemoSyncNotifier extends AsyncNotifier<SyncResult?> {
  final _logger = Logger('MemoSyncNotifier');

  GoogleDriveService get _driveService => ref.read(googleDriveServiceProvider);

  @override
  Future<SyncResult?> build() async => null;

  /// 手動で同期を実行
  Future<void> sync() async {
    if (!_driveService.isAvailable) {
      state = AsyncValue.data(
        SyncResult.failure('Google アカウントにサインインしていません'),
      );
      return;
    }

    state = const AsyncValue.loading();

    try {
      final db = ref.read(databaseProvider);
      final localMemos = await db.getAllMemos();

      final merged = await _driveService.syncMemos(localMemos);

      if (merged != null) {
        // マージ結果をローカルに保存
        await db.saveAllMemos(merged);

        // UI を更新
        ref.invalidate(memosStreamProvider);

        state = AsyncValue.data(_driveService.lastResult);
        _logger.info('Sync completed: ${merged.length} memos');
      } else {
        state = AsyncValue.data(
          SyncResult.failure('同期に失敗しました'),
        );
      }
    } catch (e, stack) {
      _logger.error('Sync failed', error: e, stackTrace: stack);
      state = AsyncValue.data(SyncResult.failure(e.toString()));
    }
  }

  /// メモを Drive にアップロード (ローカル → Drive)
  Future<void> upload() async {
    if (!_driveService.isAvailable) return;

    state = const AsyncValue.loading();

    try {
      final db = ref.read(databaseProvider);
      final localMemos = await db.getAllMemos();

      final result = await _driveService.uploadMemos(localMemos);
      state = AsyncValue.data(result);
    } catch (e, stack) {
      _logger.error('Upload failed', error: e, stackTrace: stack);
      state = AsyncValue.data(SyncResult.failure(e.toString()));
    }
  }

  /// Drive からメモをダウンロード (Drive → ローカル)
  Future<void> download() async {
    if (!_driveService.isAvailable) return;

    state = const AsyncValue.loading();

    try {
      final memos = await _driveService.downloadMemos();

      if (memos != null) {
        final db = ref.read(databaseProvider);

        await db.saveAllMemos(memos);

        ref.invalidate(memosStreamProvider);
        state = AsyncValue.data(_driveService.lastResult);
      } else {
        state = AsyncValue.data(SyncResult.failure('ダウンロードに失敗しました'));
      }
    } catch (e, stack) {
      _logger.error('Download failed', error: e, stackTrace: stack);
      state = AsyncValue.data(SyncResult.failure(e.toString()));
    }
  }
}

/// メモ同期の Provider
final memoSyncProvider =
    AsyncNotifierProvider<MemoSyncNotifier, SyncResult?>(
  MemoSyncNotifier.new,
);

/// 自動同期を有効にするかどうかの設定
class AutoSyncNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
  void set(bool value) => state = value;
}

final autoSyncEnabledProvider = NotifierProvider<AutoSyncNotifier, bool>(
  AutoSyncNotifier.new,
);

/// メモ変更時に自動で同期をトリガーする Provider
/// memo_providers の Stream を監視して変更があれば同期
final autoSyncTriggerProvider = Provider<void>((ref) {
  final autoSyncEnabled = ref.watch(autoSyncEnabledProvider);
  final isConnected = ref.watch(isDriveConnectedProvider);

  if (!autoSyncEnabled || !isConnected) return;

  // memosStreamProvider を監視
  ref.listen<AsyncValue<List<AIMemo>>>(
    memosStreamProvider,
    (previous, next) {
      // 初回ロードや同じデータは無視
      if (previous == null) return;

      final prevMemos = previous.value;
      final nextMemos = next.value;

      if (prevMemos == null || nextMemos == null) return;

      // メモ数が変化したか、更新されたメモがあるかチェック
      if (prevMemos.length != nextMemos.length ||
          _hasUpdatedMemos(prevMemos, nextMemos)) {
        // デバウンスして同期（頻繁な呼び出しを防ぐ）
        Future.delayed(const Duration(seconds: 2), () {
          ref.read(memoSyncProvider.notifier).upload();
        });
      }
    },
    fireImmediately: false,
  );
});

/// メモが更新されたかチェック
bool _hasUpdatedMemos(List<AIMemo> prev, List<AIMemo> next) {
  // 簡易的に最新のupdatedAtを比較
  if (next.isEmpty) return false;

  final prevLatest = prev.isEmpty
      ? DateTime(2000)
      : prev.map((m) => m.updatedAt).reduce((a, b) => a.isAfter(b) ? a : b);
  final nextLatest =
      next.map((m) => m.updatedAt).reduce((a, b) => a.isAfter(b) ? a : b);

  return nextLatest.isAfter(prevLatest);
}
