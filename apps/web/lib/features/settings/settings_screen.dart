import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart' hide SyncStatus;
import 'package:google_sign_in_web/web_only.dart' as gsi_web;

import '../../providers/settings_providers.dart';
import '../../providers/google_drive_providers.dart';

/// UI層のLogger
final _logger = Logger.ui('Settings');

/// 設定画面
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 外観設定
          _SectionHeader(title: '外観'),
          _ThemeModeTile(),
          const Divider(height: 32),

          // 同期設定
          _SectionHeader(title: 'Google Drive同期'),
          _GoogleDriveSyncTile(),
          const Divider(height: 32),

          // データ管理
          _SectionHeader(title: 'データ'),
          _DataManagementTile(),
          const Divider(height: 32),

          // アプリ情報
          _SectionHeader(title: 'アプリ情報'),
          _AppInfoTile(),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}

/// テーマモード設定
class _ThemeModeTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeAsync = ref.watch(themeModeProvider);

    return themeModeAsync.when(
      data: (themeMode) => Card(
        child: ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: const Text('テーマ'),
          subtitle: Text(_getThemeModeLabel(themeMode)),
          trailing: DropdownButton<ThemeMode>(
            value: themeMode,
            underline: const SizedBox(),
            onChanged: (mode) {
              if (mode != null) {
                ref.read(themeModeProvider.notifier).setThemeMode(mode);
              }
            },
            items: const [
              DropdownMenuItem(
                value: ThemeMode.system,
                child: Text('システム'),
              ),
              DropdownMenuItem(
                value: ThemeMode.light,
                child: Text('ライト'),
              ),
              DropdownMenuItem(
                value: ThemeMode.dark,
                child: Text('ダーク'),
              ),
            ],
          ),
        ),
      ),
      loading: () => const Card(
        child: ListTile(
          leading: Icon(Icons.palette_outlined),
          title: Text('テーマ'),
          subtitle: Text('読み込み中...'),
        ),
      ),
      error: (_, __) => const Card(
        child: ListTile(
          leading: Icon(Icons.palette_outlined),
          title: Text('テーマ'),
          subtitle: Text('エラー'),
        ),
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'システム設定に従う',
      ThemeMode.light => 'ライトモード',
      ThemeMode.dark => 'ダークモード',
    };
  }
}

/// Google Drive同期設定
class _GoogleDriveSyncTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(googleAuthStateProvider);

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.cloud_outlined),
            title: const Text('Google Drive'),
            subtitle: authState.when(
              data: (user) =>
                  user != null ? Text('${user.email}でログイン中') : const Text('未接続'),
              loading: () => const Text('確認中...'),
              error: (_, __) => const Text('エラー'),
            ),
            trailing: authState.when(
              data: (user) => user != null
                  ? TextButton(
                      onPressed: () => ref.read(googleAuthStateProvider.notifier).signOut(),
                      child: const Text('ログアウト'),
                    )
                  : gsi_web.renderButton(),
              loading: () => const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (_, __) => gsi_web.renderButton(),
            ),
          ),
          // 同期オプション（ログイン済みの場合）
          authState.when(
            data: (user) {
              if (user == null) return const SizedBox.shrink();
              return Column(
                children: [
                  const Divider(height: 1),
                  _SyncOptionsTile(),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// 同期オプション
class _SyncOptionsTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final autoSyncAsync = ref.watch(autoSyncEnabledProvider);
    final autoSync = autoSyncAsync.value ?? false;

    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.sync),
          title: const Text('自動同期'),
          subtitle: const Text('変更時に自動的に同期'),
          value: autoSync,
          onChanged: autoSyncAsync.isLoading
              ? null
              : (value) {
                  ref.read(autoSyncEnabledProvider.notifier).setEnabled(value);
                },
        ),
        _ManualSyncButton(),
      ],
    );
  }
}

/// 手動同期ボタン（デバウンス付き）
class _ManualSyncButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncStateProvider);
    final isSyncing = syncState.status == SyncStatus.syncing;

    // 同期完了/エラー時にSnackBarを表示
    ref.listen<SyncState>(syncStateProvider, (previous, next) {
      if (previous?.status == SyncStatus.syncing) {
        if (next.status == SyncStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('同期が完了しました'),
              duration: Duration(seconds: 2),
            ),
          );
        } else if (next.status == SyncStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.message ?? '同期エラー'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    });

    return ListTile(
      leading: isSyncing
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.cloud_sync),
      title: const Text('今すぐ同期'),
      subtitle: Text(
        isSyncing
            ? '同期中...'
            : syncState.lastSyncTime != null
                ? '最終同期: ${_formatTime(syncState.lastSyncTime!)}'
                : '手動で同期を実行',
      ),
      trailing: isSyncing ? null : const Icon(Icons.chevron_right),
      onTap: isSyncing
          ? null
          : () {
              _logger.info('Manual sync triggered');
              ref.read(syncStateProvider.notifier).syncWithDebounce();
            },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'たった今';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分前';
    if (diff.inHours < 24) return '${diff.inHours}時間前';
    return '${time.month}/${time.day} ${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }
}

/// データ管理
class _DataManagementTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('データエクスポート'),
            subtitle: const Text('すべてのメモをJSONでエクスポート'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _exportData(context, ref),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.delete_forever, color: Colors.red.shade400),
            title: Text('すべてのデータを削除', style: TextStyle(color: Colors.red.shade400)),
            subtitle: const Text('この操作は取り消せません'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _clearAllData(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    _logger.info('Export data requested');
    // TODO: Implement export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('エクスポート機能は準備中です')),
    );
  }

  Future<void> _clearAllData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('すべてのデータを削除'),
        content: const Text('この操作は取り消せません。本当にすべてのデータを削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _logger.warning('Clearing all data');
      // TODO: Implement clear all data
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('データ削除機能は準備中です')),
        );
      }
    }
  }
}

/// アプリ情報
class _AppInfoTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('バージョン'),
            trailing: Text('0.1.0'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('GitHub'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              // TODO: Open GitHub URL
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: const Text('バグを報告'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              // TODO: Open issue tracker
            },
          ),
        ],
      ),
    );
  }
}
