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
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(t.webSettings.exportData),
            subtitle: Text(t.webSettings.exportDataDesc),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _exportData(context, ref),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.delete_forever, color: Colors.red.shade400),
            title: Text(
              t.webSettings.deleteAllData,
              style: TextStyle(color: Colors.red.shade400),
            ),
            subtitle: Text(t.webSettings.deleteAllDataDesc),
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
