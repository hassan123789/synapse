import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart' hide SyncStatus;
import 'package:google_sign_in_web/web_only.dart' as gsi_web;
import 'package:url_launcher/url_launcher.dart';

import '../../providers/settings_providers.dart';
import '../../providers/google_drive_providers.dart';
import '../../providers/memo_providers.dart';

/// UI層のLogger
final _logger = Logger.ui('Settings');

/// 設定画面
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 外観設定
          _SectionHeader(title: '外観'),
          const _ThemeModeTile(),
          const Divider(height: 32),

          // 同期設定
          _SectionHeader(title: 'Google Drive同期'),
          const _GoogleDriveSyncTile(),
          const Divider(height: 32),

          // データ管理
          _SectionHeader(title: 'データ'),
          const _DataManagementTile(),
          const Divider(height: 32),

          // アプリ情報
          _SectionHeader(title: 'アプリ情報'),
          const _AppInfoTile(),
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
  const _ThemeModeTile();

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
              DropdownMenuItem(value: ThemeMode.system, child: Text('システム')),
              DropdownMenuItem(value: ThemeMode.light, child: Text('ライト')),
              DropdownMenuItem(value: ThemeMode.dark, child: Text('ダーク')),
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
      error: (error, _) => const Card(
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
  const _GoogleDriveSyncTile();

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
              data: (user) => user != null
                  ? Text('${user.email}でログイン中')
                  : const Text('未接続'),
              loading: () => const Text('確認中...'),
              error: (error, _) => const Text('エラー'),
            ),
            trailing: authState.when(
              data: (user) => user != null
                  ? TextButton(
                      onPressed: () =>
                          ref.read(googleAuthStateProvider.notifier).signOut(),
                      child: const Text('ログアウト'),
                    )
                  : gsi_web.renderButton(),
              loading: () => const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (error, _) => gsi_web.renderButton(),
            ),
          ),
          // 同期オプション（ログイン済みの場合）
          authState.when(
            data: (user) {
              if (user == null) return const SizedBox.shrink();
              return Column(
                children: [const Divider(height: 1), const _SyncOptionsTile()],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (error, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// 同期オプション
class _SyncOptionsTile extends ConsumerWidget {
  const _SyncOptionsTile();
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

/// 手動同期ボタン（デバウンス付き + プログレスバー表示）
/// NN/g基準: 10秒以上の処理には％表示のプログレスバー必須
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // メインのリストタイル（44pt以上のタッチターゲット）
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isSyncing
                ? null
                : () {
                    _logger.info('Manual sync triggered');
                    ref.read(syncStateProvider.notifier).syncWithDebounce();
                  },
            child: Semantics(
              button: true,
              enabled: !isSyncing,
              label: isSyncing ? '同期中' : '今すぐ同期を実行',
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // アイコン（INP改善: 即座のビジュアルフィードバック）
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: isSyncing
                          ? SizedBox(
                              key: const ValueKey('syncing'),
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                value: syncState.progress > 0
                                    ? syncState.progress
                                    : null,
                              ),
                            )
                          : const Icon(Icons.cloud_sync, key: ValueKey('idle')),
                    ),
                    const SizedBox(width: 16),
                    // コンテンツ
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('今すぐ同期', style: TextStyle(fontSize: 16)),
                          const SizedBox(height: 2),
                          Text(
                            isSyncing
                                ? syncState.progressLabel
                                : syncState.lastSyncTime != null
                                ? '最終同期: ${_formatTime(syncState.lastSyncTime!)}'
                                : '手動で同期を実行',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 矢印アイコン
                    if (!isSyncing) const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ),
        ),
        // プログレスバー（NN/g基準: 視覚的な進捗表示）
        if (isSyncing)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: syncState.progress > 0 ? syncState.progress : null,
                    minHeight: 4,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(syncState.progress * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ],
            ),
          ),
      ],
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
  const _DataManagementTile();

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
            title: Text(
              'すべてのデータを削除',
              style: TextStyle(color: Colors.red.shade400),
            ),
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
    try {
      final db = ref.read(databaseProvider);
      final memos = await db.getAllMemos();

      final exportData = {
        'version': '1.0',
        'exportedAt': DateTime.now().toIso8601String(),
        'memoCount': memos.length,
        'memos': memos.map((m) => m.toJson()).toList(),
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(exportData);
      final bytes = utf8.encode(jsonString);
      final blob = html.Blob([bytes], 'application/json');
      final url = html.Url.createObjectUrlFromBlob(blob);

      html.AnchorElement(href: url)
        ..setAttribute(
          'download',
          'synapse_export_${DateTime.now().millisecondsSinceEpoch}.json',
        )
        ..click();

      html.Url.revokeObjectUrl(url);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${memos.length}件のメモをエクスポートしました'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _logger.error('Export failed', error: e);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('エクスポートに失敗しました: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
      try {
        final db = ref.read(databaseProvider);
        final count = await db.deleteAllMemos();
        ref.invalidate(memosStreamProvider);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$count件のメモを削除しました'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        _logger.error('Clear all data failed', error: e);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('削除に失敗しました: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

/// アプリ情報
class _AppInfoTile extends StatelessWidget {
  const _AppInfoTile();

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
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('プライバシーポリシー'),
            subtitle: const Text('個人情報の取り扱いについて'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _openPrivacyPolicy(),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('利用規約'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _openTermsOfService(),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: const Text('オープンソースライセンス'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLicenses(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: const Text('ログを表示'),
            subtitle: const Text('アプリの動作ログを確認'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLogViewer(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('GitHub'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _openGitHub(),
          ),
        ],
      ),
    );
  }

  Future<void> _openPrivacyPolicy() async {
    final url = Uri.parse(
      'https://github.com/YOUR_USERNAME/synapse/blob/main/PRIVACY.md',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openTermsOfService() async {
    final url = Uri.parse(
      'https://github.com/YOUR_USERNAME/synapse/blob/main/TERMS.md',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _showLicenses(BuildContext context) {
    showLicensePage(
      context: context,
      applicationName: 'Synapse',
      applicationVersion: '0.1.0',
      applicationIcon: const Padding(
        padding: EdgeInsets.all(16),
        child: Icon(Icons.auto_awesome, size: 48),
      ),
    );
  }

  void _showLogViewer(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const _LogViewerScreen()));
  }

  Future<void> _openGitHub() async {
    final url = Uri.parse('https://github.com/YOUR_USERNAME/synapse');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}

/// ログビューア画面
class _LogViewerScreen extends StatefulWidget {
  const _LogViewerScreen();

  @override
  State<_LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends State<_LogViewerScreen> {
  LogLevel? _filterLevel;
  LogCategory? _filterCategory;
  String _searchQuery = '';
  List<LogEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  void _loadLogs() {
    for (final output in LogService.instance.outputs) {
      if (output is MemoryOutput) {
        setState(() {
          _entries = output.getEntries(
            minLevel: _filterLevel,
            category: _filterCategory,
            search: _searchQuery.isEmpty ? null : _searchQuery,
          );
        });
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ログビューア'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLogs,
            tooltip: '更新',
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => _clearLogs(context),
            tooltip: 'ログをクリア',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter bar
          Container(
            padding: const EdgeInsets.all(8),
            color: theme.colorScheme.surfaceContainerHighest,
            child: Row(
              children: [
                // Level filter
                DropdownButton<LogLevel?>(
                  value: _filterLevel,
                  hint: const Text('レベル'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('すべて')),
                    ...LogLevel.values.map(
                      (l) => DropdownMenuItem(
                        value: l,
                        child: Text(l.name.toUpperCase()),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _filterLevel = value);
                    _loadLogs();
                  },
                ),
                const SizedBox(width: 16),
                // Category filter
                DropdownButton<LogCategory?>(
                  value: _filterCategory,
                  hint: const Text('カテゴリ'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('すべて')),
                    ...LogCategory.values.map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.name)),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _filterCategory = value);
                    _loadLogs();
                  },
                ),
                const SizedBox(width: 16),
                // Search
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: '検索...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                      _loadLogs();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text('${_entries.length} 件'),
              ],
            ),
          ),
          // Log list
          Expanded(
            child: _entries.isEmpty
                ? const Center(child: Text('ログがありません'))
                : ListView.builder(
                    itemCount: _entries.length,
                    itemBuilder: (context, index) {
                      // Reverse order (newest first)
                      final entry = _entries[_entries.length - 1 - index];
                      return _LogEntryTile(entry: entry);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _clearLogs(BuildContext context) {
    for (final output in LogService.instance.outputs) {
      if (output is MemoryOutput) {
        output.clear();
        _loadLogs();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ログをクリアしました'),
            backgroundColor: Colors.green,
          ),
        );
        return;
      }
    }
  }
}

/// ログエントリタイル
class _LogEntryTile extends StatelessWidget {
  final LogEntry entry;

  const _LogEntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getLevelColor(entry.level);
    final icon = _getLevelIcon(entry.level);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: ExpansionTile(
        leading: Icon(icon, color: color, size: 20),
        title: Text(
          entry.message,
          style: theme.textTheme.bodyMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${_formatTime(entry.timestamp)} | ${entry.loggerName} [${entry.category.name}]',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('メッセージ: ${entry.message}'),
                if (entry.data != null) ...[
                  const SizedBox(height: 8),
                  Text('データ: ${entry.data}'),
                ],
                if (entry.error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'エラー: ${entry.error}',
                    style: TextStyle(color: Colors.red.shade300),
                  ),
                ],
                if (entry.stackTrace != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      entry.stackTrace.toString(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getLevelColor(LogLevel level) {
    return switch (level) {
      LogLevel.trace => Colors.grey,
      LogLevel.debug => Colors.blue,
      LogLevel.info => Colors.green,
      LogLevel.warning => Colors.orange,
      LogLevel.error => Colors.red,
      LogLevel.fatal => Colors.purple,
    };
  }

  IconData _getLevelIcon(LogLevel level) {
    return switch (level) {
      LogLevel.trace => Icons.remove,
      LogLevel.debug => Icons.bug_report,
      LogLevel.info => Icons.info,
      LogLevel.warning => Icons.warning,
      LogLevel.error => Icons.error,
      LogLevel.fatal => Icons.dangerous,
    };
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:'
        '${time.second.toString().padLeft(2, '0')}.'
        '${time.millisecond.toString().padLeft(3, '0')}';
  }
}
