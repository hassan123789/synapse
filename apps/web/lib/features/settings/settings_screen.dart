import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart' hide SyncStatus;
import 'package:synapse_ui/synapse_ui.dart'
    hide
        flashbackSessionProvider,
        FlashbackSessionNotifier,
        autoSyncEnabledProvider;
import 'package:google_sign_in_web/web_only.dart' as gsi_web;
import 'package:url_launcher/url_launcher.dart';

import '../../providers/settings_providers.dart';
import '../../providers/google_drive_providers.dart';
import '../../providers/memo_providers.dart';
import '../import/file_import_screen.dart';

/// UI層のLogger
final _logger = Logger.ui('Settings');

/// 設定画面
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(t.settings.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 外観設定
          _SectionHeader(title: t.settings.appearance),
          const _AppearanceSection(),
          const Divider(height: 32),

          // 同期設定
          _SectionHeader(title: t.webSettings.googleDriveSync),
          const _GoogleDriveSyncTile(),
          const Divider(height: 32),

          // AI 要約
          _SectionHeader(title: 'AI 要約'),
          const _AISummarizationSection(),
          const Divider(height: 32),

          // AI メモリー
          const AutoMemoryCreationSection(),
          const Divider(height: 32),

          // インポート
          _SectionHeader(title: 'インポート'),
          const _ImportSection(),
          const Divider(height: 32),

          // データ管理
          _SectionHeader(title: t.webSettings.dataManagement),
          const _DataManagementTile(),
          const Divider(height: 32),

          // アプリ情報
          _SectionHeader(title: t.webSettings.appInfo),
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

/// 外観設定（テーマ + 言語）
class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeAsync = ref.watch(themeModeProvider);
    final localeAsync = ref.watch(localeProvider);
    final theme = Theme.of(context);

    return Card(
      child: Column(
        children: [
          // テーマ設定
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(t.settings.theme),
            subtitle: themeModeAsync.when(
              data: (mode) => Text(_getThemeModeLabel(mode)),
              loading: () => Text(t.common.loading),
              error: (_, _) => Text(t.common.error),
            ),
            trailing: themeModeAsync.when(
              data: (themeMode) => SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: const Icon(Icons.brightness_auto),
                    label: Text(t.settings.themeSystem),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode),
                    label: Text(t.settings.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode),
                    label: Text(t.settings.themeDark),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selected) {
                  ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(selected.first);
                },
              ),
              loading: () => const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (_, _) => const SizedBox.shrink(),
            ),
          ),
          const Divider(height: 1),
          // 言語設定
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(t.settings.language),
            subtitle: localeAsync.when(
              data: (locale) =>
                  Text(locale?.displayName ?? t.settings.languageSystem),
              loading: () => Text(t.common.loading),
              error: (_, _) => Text(t.common.error),
            ),
            trailing: localeAsync.when(
              data: (selectedLocale) => DropdownButton<AppLocale?>(
                value: selectedLocale,
                underline: const SizedBox(),
                onChanged: (locale) {
                  ref.read(localeProvider.notifier).setLocale(locale);
                },
                items: [
                  DropdownMenuItem<AppLocale?>(
                    value: null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.devices,
                          size: 16,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(t.settings.languageSystem),
                      ],
                    ),
                  ),
                  ...AppLocale.values.map(
                    (locale) => DropdownMenuItem<AppLocale?>(
                      value: locale,
                      child: Text(locale.displayName),
                    ),
                  ),
                ],
              ),
              loading: () => const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (_, _) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => t.settings.themeSystem,
      ThemeMode.light => t.settings.themeLight,
      ThemeMode.dark => t.settings.themeDark,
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
                  ? Text(t.webSettings.loggedInAs(email: user.email))
                  : Text(t.webSettings.notConnected),
              loading: () => Text(t.webSettings.checking),
              error: (error, _) => Text(t.common.error),
            ),
            trailing: authState.when(
              data: (user) => user != null
                  ? TextButton(
                      onPressed: () =>
                          ref.read(googleAuthStateProvider.notifier).signOut(),
                      child: Text(t.webSettings.logout),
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
          title: Text(t.webSettings.autoSync),
          subtitle: Text(t.webSettings.autoSyncDesc),
          value: autoSync,
          onChanged: autoSyncAsync.isLoading
              ? null
              : (value) {
                  ref
                      .read(autoSyncEnabledProvider.notifier)
                      .setEnabled(enabled: value);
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
            SnackBar(
              content: Text(t.webSettings.syncComplete),
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (next.status == SyncStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.message ?? t.webSettings.syncError),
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
              label: isSyncing ? t.webSettings.syncing : t.webSettings.syncNow,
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
                          Text(
                            t.webSettings.syncNow,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isSyncing
                                ? syncState.progressLabel
                                : syncState.lastSyncTime != null
                                ? t.webSettings.lastSyncTime(
                                    time: _formatTime(syncState.lastSyncTime!),
                                  )
                                : t.webSettings.manualSync,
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
    if (diff.inMinutes < 1) return t.webSettings.justNow;
    if (diff.inMinutes < 60) {
      return t.webSettings.minutesAgo(count: diff.inMinutes);
    }
    if (diff.inHours < 24) return t.webSettings.hoursAgo(count: diff.inHours);
    return t.webSettings.dateFormat(
      month: time.month.toString(),
      day: time.day.toString(),
      hour: time.hour.toString(),
      minute: time.minute.toString().padLeft(2, '0'),
    );
  }
}

/// データ管理
class _DataManagementTile extends ConsumerWidget {
  const _DataManagementTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memoCount = ref.watch(memoCountProvider);
    final isConnected = ref.watch(isDriveConnectedProvider);

    return Card(
      child: Column(
        children: [
          // 保存済みメモ数
          memoCount.when(
            data: (count) => ListTile(
              leading: const Icon(Icons.article),
              title: const Text('保存済みメモ'),
              trailing: Text(
                '$count 件',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
              ),
            ),
            loading: () => const ListTile(
              leading: Icon(Icons.article),
              title: Text('保存済みメモ'),
              trailing: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (e, s) => const ListTile(
              leading: Icon(Icons.article),
              title: Text('保存済みメモ'),
              trailing: Text('エラー'),
            ),
          ),
          const Divider(height: 1),
          // データエクスポート
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(t.webSettings.exportData),
            subtitle: Text(t.webSettings.exportDataDesc),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _exportData(context, ref),
          ),
          const Divider(height: 1),
          // ローカルデータ削除
          ListTile(
            leading: Icon(Icons.delete_forever, color: Colors.red.shade400),
            title: Text(
              'ローカルデータを削除',
              style: TextStyle(color: Colors.red.shade400),
            ),
            subtitle: const Text('すべてのメモを削除して初期状態に戻します'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _clearAllData(context, ref),
          ),
          const Divider(height: 1),
          // Google Drive データ削除
          ListTile(
            leading: Icon(
              Icons.cloud_off,
              color: isConnected ? Colors.orange : Colors.grey,
            ),
            title: const Text('クラウドデータを削除'),
            subtitle: Text(
              isConnected
                  ? 'Google Drive上のバックアップを削除'
                  : 'Google Driveに接続されていません',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: isConnected
                ? () => _showDriveDeleteConfirmation(context, ref)
                : null,
          ),
        ],
      ),
    );
  }

  Future<void> _showDriveDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cloud_off, color: Colors.orange),
            SizedBox(width: 8),
            Text('クラウドデータを削除'),
          ],
        ),
        content: const Text(
          'Google Drive上のSynapseバックアップフォルダを削除します。\n\n'
          'ローカルのデータは削除されません。\n'
          'この操作は取り消せません。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.common.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: const Text('削除する'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(googleDriveServiceProvider).deleteAllBackups();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('クラウドデータを削除しました'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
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
            content: Text(t.webSettings.memosExported(count: memos.length)),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _logger.error('Export failed', error: e);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.webSettings.exportFailed(error: e.toString())),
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
        title: Text(t.webSettings.deleteAllDataTitle),
        content: Text(t.webSettings.deleteAllDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.common.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(t.common.delete),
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
              content: Text(t.webSettings.memosDeleted(count: count)),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        _logger.error('Clear all data failed', error: e);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t.webSettings.deleteFailed(error: e.toString())),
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
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(t.webSettings.version),
            trailing: const Text('0.1.0'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(t.webSettings.privacyPolicy),
            subtitle: Text(t.webSettings.privacyPolicyDesc),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _openPrivacyPolicy(),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(t.webSettings.termsOfService),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _openTermsOfService(),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: Text(t.webSettings.openSourceLicenses),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLicenses(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(t.webSettings.viewLogs),
            subtitle: Text(t.webSettings.viewLogsDesc),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLogViewer(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.code),
            title: Text(t.webSettings.github),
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
        title: Text(t.webSettings.logViewer),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLogs,
            tooltip: t.webSettings.refresh,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => _clearLogs(context),
            tooltip: t.webSettings.clearLogs,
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
                  hint: Text(t.webSettings.level),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(t.webSettings.levelAll),
                    ),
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
                  hint: Text(t.webSettings.category),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(t.webSettings.categoryAll),
                    ),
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
                    decoration: InputDecoration(
                      hintText: t.webSettings.searchPlaceholder,
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                      _loadLogs();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(t.webSettings.entries(count: _entries.length)),
              ],
            ),
          ),
          // Log list
          Expanded(
            child: _entries.isEmpty
                ? Center(child: Text(t.webSettings.noLogs))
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
          SnackBar(
            content: Text(t.webSettings.logsCleared),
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
                Text('${t.webSettings.message}: ${entry.message}'),
                if (entry.data != null) ...[
                  const SizedBox(height: 8),
                  Text('${t.webSettings.data}: ${entry.data}'),
                ],
                if (entry.error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${t.webSettings.errorLabel}: ${entry.error}',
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

// ============================================================================
// AI 要約セクション（Desktop と同等機能）
// ============================================================================

/// AI 要約設定セクション
class _AISummarizationSection extends ConsumerStatefulWidget {
  const _AISummarizationSection();

  @override
  ConsumerState<_AISummarizationSection> createState() =>
      _AISummarizationSectionState();
}

class _AISummarizationSectionState
    extends ConsumerState<_AISummarizationSection> {
  final _apiKeyController = TextEditingController();
  bool _obscureApiKey = true;
  bool _isTesting = false;
  bool _isSummarizing = false;

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final aiConfig = ref.watch(aiConfigProvider);
    final unsummarizedCount = ref.watch(unsummarizedMemoCountProvider);
    final batchProgress = ref.watch(batchSummarizationProgressProvider);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 説明
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'AIでチャット履歴を自動要約',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'APIキーを設定すると、インポート時に自動でタイトルと要約を生成します。\n'
                  'Gemini API は Google AI Studio から無料で取得できます。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _openGeminiApiPage,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Google AI Studio でAPIキーを取得'),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // プロバイダー選択
          ListTile(
            leading: const Icon(Icons.smart_toy),
            title: const Text('AIプロバイダー'),
            trailing: DropdownButton<AIProvider>(
              value: aiConfig.provider,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(
                  value: AIProvider.gemini,
                  child: Text('Gemini (推奨)'),
                ),
                DropdownMenuItem(
                  value: AIProvider.openai,
                  child: Text('OpenAI'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(aiConfigProvider.notifier).setProvider(value);
                }
              },
            ),
          ),

          const Divider(height: 1),

          // APIキー入力
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _apiKeyController,
                  obscureText: _obscureApiKey,
                  decoration: InputDecoration(
                    labelText: 'APIキー',
                    hintText: aiConfig.hasApiKey ? '設定済み' : 'APIキーを入力',
                    border: const OutlineInputBorder(),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            _obscureApiKey
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() => _obscureApiKey = !_obscureApiKey);
                          },
                        ),
                        if (_apiKeyController.text.isNotEmpty ||
                            aiConfig.hasApiKey)
                          IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _apiKeyController.clear();
                              ref.read(aiConfigProvider.notifier).clearApiKey();
                            },
                          ),
                      ],
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: _apiKeyController.text.isEmpty
                          ? null
                          : _saveApiKey,
                      icon: const Icon(Icons.save, size: 18),
                      label: const Text('保存'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: (!aiConfig.hasApiKey || _isTesting)
                          ? null
                          : _testConnection,
                      icon: _isTesting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi, size: 18),
                      label: Text(_isTesting ? 'テスト中...' : '接続テスト'),
                    ),
                  ],
                ),
                if (aiConfig.error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    aiConfig.error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ],
            ),
          ),

          const Divider(height: 1),

          // 自動要約設定
          SwitchListTile(
            secondary: const Icon(Icons.auto_mode),
            title: const Text('インポート時に自動要約'),
            subtitle: const Text('新しいメモをインポートした時に自動で要約を生成'),
            value: aiConfig.autoSummarize,
            onChanged: aiConfig.hasApiKey
                ? (value) {
                    ref
                        .read(aiConfigProvider.notifier)
                        .setAutoSummarize(enabled: value);
                  }
                : null,
          ),

          const Divider(height: 1),

          // 一括要約 / 再要約
          unsummarizedCount.when(
            loading: () => const ListTile(
              leading: Icon(Icons.batch_prediction),
              title: Text('未要約メモ'),
              trailing: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (e, _) => ListTile(
              leading: const Icon(Icons.error, color: Colors.red),
              title: const Text('エラー'),
              subtitle: Text(e.toString()),
            ),
            data: (count) => _buildSummarizeTile(
              context,
              theme,
              count,
              aiConfig,
              batchProgress,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarizeTile(
    BuildContext context,
    ThemeData theme,
    int unsummarizedCount,
    AIConfigState aiConfig,
    BatchSummarizationProgress progress,
  ) {
    // 要約中は進捗表示
    if (progress.isActive && progress.state == SummarizationState.summarizing) {
      return ListTile(
        leading: const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        title: Text('要約中: ${progress.current}/${progress.total}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (progress.currentMemoTitle != null)
              Text(
                progress.currentMemoTitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: progress.progressPercent),
          ],
        ),
      );
    }

    final memoCount = ref.watch(memoCountProvider);
    final totalMemos = memoCount.whenOrNull(data: (count) => count) ?? 0;

    // 未要約メモがある場合：一括要約
    if (unsummarizedCount > 0) {
      return ListTile(
        leading: const Icon(Icons.batch_prediction),
        title: const Text('未要約メモを一括要約'),
        subtitle: Text('$unsummarizedCount 件の未要約メモがあります'),
        trailing: aiConfig.hasApiKey && !_isSummarizing
            ? FilledButton(
                onPressed: _startBatchSummarization,
                child: const Text('一括要約'),
              )
            : null,
      );
    }

    // すべて要約済みの場合：再要約
    return ListTile(
      leading: const Icon(Icons.refresh),
      title: const Text('全チャット履歴を再要約'),
      subtitle: Text(
        totalMemos > 0 ? '$totalMemos 件のチャット履歴を再生成します' : 'チャット履歴がありません',
      ),
      trailing: totalMemos > 0 && aiConfig.hasApiKey && !_isSummarizing
          ? OutlinedButton(
              onPressed: () => _startResummarization(totalMemos),
              child: const Text('再要約'),
            )
          : null,
    );
  }

  Future<void> _openGeminiApiPage() async {
    final url = Uri.parse('https://aistudio.google.com/app/apikey');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _saveApiKey() async {
    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) return;

    await ref.read(aiConfigProvider.notifier).setApiKey(apiKey);
    _apiKeyController.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('APIキーを保存しました'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _testConnection() async {
    setState(() => _isTesting = true);

    final success = await ref.read(aiConfigProvider.notifier).testConnection();

    if (mounted) {
      setState(() => _isTesting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? '接続成功！' : '接続に失敗しました'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _startBatchSummarization() async {
    setState(() => _isSummarizing = true);

    try {
      final count = await ref
          .read(batchSummarizationProvider.notifier)
          .summarizeUnsummarized();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$count 件のメモを要約しました'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSummarizing = false);
      }
    }
  }

  Future<void> _startResummarization(int memoCount) async {
    // 確認ダイアログを表示
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.refresh, color: Colors.orange),
            SizedBox(width: 8),
            Text('全チャット履歴を再要約'),
          ],
        ),
        content: Text(
          '$memoCount 件のチャット履歴を再要約します。\n'
          'これにより既存のタイトルと要約が上書きされます。\n\n'
          'APIコストが発生する可能性があります。続行しますか？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('再要約する'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSummarizing = true);

    try {
      final count = await ref
          .read(batchSummarizationProvider.notifier)
          .summarizeAll();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$count 件のチャット履歴を再要約しました'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSummarizing = false);
      }
    }
  }
}

// ============================================================================
// インポートセクション（Desktop と同等機能）
// ============================================================================

/// インポート設定セクション
class _ImportSection extends StatelessWidget {
  const _ImportSection();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          // Claude インポート
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline),
            title: const Text('Claude からインポート'),
            subtitle: const Text('claude.ai のエクスポートファイルを読み込み'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openImportScreen(context),
          ),
          const Divider(height: 1),
          // ChatGPT インポート
          ListTile(
            leading: const Icon(Icons.smart_toy),
            title: const Text('ChatGPT からインポート'),
            subtitle: const Text('chatgpt.com のエクスポートファイルを読み込み'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openImportScreen(context),
          ),
          const Divider(height: 1),
          // その他のインポート
          ListTile(
            leading: const Icon(Icons.upload_file),
            title: const Text('その他のファイル'),
            subtitle: const Text('JSON, Markdown, テキストファイル'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openImportScreen(context),
          ),
        ],
      ),
    );
  }

  void _openImportScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FileImportScreen()),
    );
  }
}
