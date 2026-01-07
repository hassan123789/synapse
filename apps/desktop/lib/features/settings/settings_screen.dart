import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart'
    hide
        flashbackSessionProvider,
        FlashbackSessionNotifier,
        autoSyncEnabledProvider;
import 'package:url_launcher/url_launcher.dart';

import '../../data/database/database.dart';
import '../../providers/memo_providers.dart';
import '../../providers/sync_providers.dart';
import '../../services/auto_start_service.dart';
import '../../services/google_auth_service.dart';
import '../../services/google_drive_service.dart';

/// Provider for auto-start enabled state
final autoStartEnabledProvider = FutureProvider<bool>((ref) async {
  return await AutoStartService().isEnabled();
});

/// Settings screen for app configuration
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

// Preference keys
const _kMinimizeToTray = 'minimize_to_tray';
const _kNotificationsEnabled = 'notifications_enabled';

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _autoStartEnabled = false;
  bool _isLoading = true;
  bool _notificationsEnabled = true;
  bool _minimizeToTray = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final autoStart = await AutoStartService().isEnabled();
    if (mounted) {
      setState(() {
        _autoStartEnabled = autoStart;
        _minimizeToTray = prefs.getBool(_kMinimizeToTray) ?? true;
        _notificationsEnabled = prefs.getBool(_kNotificationsEnabled) ?? true;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleAutoStart(bool value) async {
    setState(() => _isLoading = true);

    if (value) {
      await AutoStartService().enable();
    } else {
      await AutoStartService().disable();
    }

    final newValue = await AutoStartService().isEnabled();
    if (mounted) {
      setState(() {
        _autoStartEnabled = newValue;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.settings.title), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Appearance Section (Theme & Language)
          _buildSectionHeader(context, t.settings.appearance, Icons.palette),
          const SizedBox(height: 8),
          const _AppearanceSection(),

          const SizedBox(height: 24),

          // Startup Section
          _buildSectionHeader(context, 'スタートアップ', Icons.power_settings_new),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('システム起動時に自動で開始'),
                  subtitle: const Text('Windowsログイン時にSynapseを起動します'),
                  value: _autoStartEnabled,
                  onChanged: _isLoading ? null : _toggleAutoStart,
                  secondary: const Icon(Icons.login),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('最小化してトレイに格納'),
                  subtitle: const Text('閉じるボタンでウィンドウを隠します'),
                  value: _minimizeToTray,
                  onChanged: (value) async {
                    setState(() => _minimizeToTray = value);
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool(_kMinimizeToTray, value);
                  },
                  secondary: const Icon(Icons.visibility_off),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Google Drive Sync Section
          _buildSectionHeader(context, 'クラウド同期', Icons.cloud_sync),
          const SizedBox(height: 8),
          const _GoogleDriveSyncSection(),

          const SizedBox(height: 24),

          // Notifications Section
          _buildSectionHeader(context, '通知', Icons.notifications),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('新規メモ通知'),
                  subtitle: const Text('新しいAIメモが検出された時に通知を表示'),
                  value: _notificationsEnabled,
                  onChanged: (value) async {
                    setState(() => _notificationsEnabled = value);
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool(_kNotificationsEnabled, value);
                  },
                  secondary: const Icon(Icons.notifications_active),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // AI Summarization Section
          _buildSectionHeader(context, 'AI 要約', Icons.auto_awesome),
          const SizedBox(height: 8),
          const _AISummarizationSection(),

          const SizedBox(height: 24),

          // AI Memory Section
          const AutoMemoryCreationSection(),

          const SizedBox(height: 24),

          // Watcher Section
          _buildSectionHeader(context, '監視フォルダ', Icons.folder_open),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.assistant),
                  title: const Text('GitHub Copilot Chat'),
                  subtitle: Text(
                    'VS Code workspaceStorage',
                    style: theme.textTheme.bodySmall,
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '監視中',
                      style: TextStyle(color: Colors.green, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Claude Import Section
          _buildSectionHeader(
            context,
            'Claude インポート',
            Icons.chat_bubble_outline,
          ),
          const SizedBox(height: 8),
          const _ClaudeDesktopImportSection(),

          const SizedBox(height: 24),

          // ChatGPT Import Section
          _buildSectionHeader(context, 'ChatGPT インポート', Icons.smart_toy),
          const SizedBox(height: 8),
          const _ChatGPTImportSection(),

          const SizedBox(height: 24),

          // Data Management Section
          _buildSectionHeader(context, 'データ管理', Icons.storage),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                FutureBuilder<int>(
                  future: ref.watch(memoCountProvider.future),
                  builder: (context, snapshot) {
                    final count = snapshot.data ?? 0;
                    return ListTile(
                      leading: const Icon(Icons.article),
                      title: const Text('保存済みメモ'),
                      trailing: Text(
                        '$count 件',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                FutureBuilder<String>(
                  future: SynapseDatabase.getDatabasePath(),
                  builder: (context, snapshot) {
                    return ListTile(
                      leading: const Icon(Icons.folder),
                      title: const Text('データベースの場所'),
                      subtitle: Text(
                        snapshot.data ?? '読み込み中...',
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                Semantics(
                  label: '全データを削除',
                  hint: 'すべてのメモを削除して初期状態に戻します。この操作は取り消せません',
                  button: true,
                  child: ListTile(
                    leading: const Icon(
                      Icons.delete_forever,
                      color: Colors.red,
                    ),
                    title: const Text('ローカルデータを削除'),
                    subtitle: const Text('すべてのメモを削除して初期状態に戻します'),
                    onTap: () => _showDeleteConfirmation(context),
                  ),
                ),
                const Divider(height: 1),
                // Google Drive データ削除
                Consumer(
                  builder: (context, ref, _) {
                    final isConnected = ref.watch(isDriveConnectedProvider);
                    return Semantics(
                      label: 'クラウドデータを削除',
                      hint: 'Google Drive上のSynapseデータを削除します',
                      button: true,
                      child: ListTile(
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
                        onTap: isConnected
                            ? () => _showDriveDeleteConfirmation(context, ref)
                            : null,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Logs Section
          _buildSectionHeader(context, 'ログ', Icons.bug_report),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.visibility),
                  title: const Text('ログを表示'),
                  subtitle: const Text('アプリの動作ログを確認'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showLogViewer(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_sweep),
                  title: const Text('ログをクリア'),
                  subtitle: const Text('メモリ内のログを削除'),
                  onTap: () => _clearLogs(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // About Section - MS Store Policy 10.5.1 準拠
          _buildSectionHeader(context, 'アプリについて', Icons.info_outline),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.sync),
                  title: const Text('バージョン'),
                  trailing: Text(
                    '0.1.0',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ),
                const Divider(height: 1),
                // MS Store Policy 10.5.1: プライバシーポリシーへのリンク必須
                Semantics(
                  label: 'プライバシーポリシー',
                  hint: 'ブラウザでプライバシーポリシーを開きます',
                  button: true,
                  child: ListTile(
                    leading: const Icon(Icons.privacy_tip),
                    title: const Text('プライバシーポリシー'),
                    subtitle: const Text('個人情報の取り扱いについて'),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _openPrivacyPolicy(),
                  ),
                ),
                const Divider(height: 1),
                Semantics(
                  label: '利用規約',
                  hint: 'ブラウザで利用規約を開きます',
                  button: true,
                  child: ListTile(
                    leading: const Icon(Icons.description),
                    title: const Text('利用規約'),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _openTermsOfService(),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.article),
                  title: const Text('オープンソースライセンス'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showLicenses(context),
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
          ),
        ],
      ),
    );
  }

  /// プライバシーポリシーを開く (MS Store Policy 10.5.1)
  Future<void> _openPrivacyPolicy() async {
    final url = Uri.parse(
      'https://github.com/hassan123789/synapse/blob/main/PRIVACY.md',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  /// 利用規約を開く
  Future<void> _openTermsOfService() async {
    final url = Uri.parse(
      'https://github.com/hassan123789/synapse/blob/main/TERMS.md',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  /// オープンソースライセンスを表示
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

  /// GitHubを開く
  Future<void> _openGitHub() async {
    final url = Uri.parse('https://github.com/hassan123789/synapse');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  /// セクションヘッダー - アクセシビリティ対応
  ///
  /// 世界基準: WCAG 2.2 - 1.3.1 Info and Relationships (A)
  /// スクリーンリーダーがセクションの構造を認識できるよう Semantics.header を使用
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Semantics(
      header: true,
      label: title,
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteConfirmation(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Semantics(
          label: '警告: 全データを削除',
          child: const Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 8),
              Text('全データを削除'),
            ],
          ),
        ),
        content: const Text('すべてのメモが完全に削除されます。\nこの操作は取り消せません。\n\n本当に削除しますか？'),
        actions: [
          Semantics(
            label: 'キャンセル',
            hint: '削除せずにダイアログを閉じます',
            button: true,
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('キャンセル'),
            ),
          ),
          Semantics(
            label: '削除する',
            hint: 'すべてのメモを完全に削除します',
            button: true,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('削除する'),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final db = ref.read(databaseProvider);
      final count = await db.deleteAllMemos();
      ref.invalidate(memosStreamProvider);
      ref.invalidate(memoCountProvider);

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('$count 件のメモを削除しました'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _showDriveDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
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
          'Google Drive上のSynapseバックアップデータを削除します。\n\n'
          'ローカルのデータは保持されますが、\n'
          '他のデバイスとの同期データが失われます。\n\n'
          '本当に削除しますか？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('削除する'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final driveService = ref.read(googleDriveServiceProvider);
      final success = await driveService.deleteAllData();

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(success ? 'クラウドデータを削除しました' : 'クラウドデータの削除に失敗しました'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _showLogViewer(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const _LogViewerScreen()));
  }

  void _clearLogs(BuildContext context) {
    // Find MemoryOutput and clear it
    for (final output in LogService.instance.outputs) {
      if (output is MemoryOutput) {
        output.clear();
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

/// Google Drive 同期セクション
class _GoogleDriveSyncSection extends ConsumerStatefulWidget {
  const _GoogleDriveSyncSection();

  @override
  ConsumerState<_GoogleDriveSyncSection> createState() =>
      _GoogleDriveSyncSectionState();
}

class _GoogleDriveSyncSectionState
    extends ConsumerState<_GoogleDriveSyncSection> {
  bool _autoSync = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(googleAuthProvider);
    final syncState = ref.watch(driveSyncStateProvider);
    final isConnected = ref.watch(isDriveConnectedProvider);

    return Card(
      child: Column(
        children: [
          // アカウント接続状態
          authState.when(
            loading: () => const ListTile(
              leading: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              title: Text('接続確認中...'),
            ),
            error: (e, _) => ListTile(
              leading: const Icon(Icons.error, color: Colors.red),
              title: const Text('エラーが発生しました'),
              subtitle: Text(e.toString()),
            ),
            data: (account) => account != null
                ? _buildConnectedTile(account, theme)
                : _buildDisconnectedTile(theme),
          ),

          if (isConnected) ...[
            const Divider(height: 1),
            // 自動同期設定
            SwitchListTile(
              secondary: const Icon(Icons.sync),
              title: const Text('自動同期'),
              subtitle: const Text('メモの変更時に自動でDriveに同期'),
              value: _autoSync,
              onChanged: (value) {
                setState(() => _autoSync = value);
                ref.read(autoSyncEnabledProvider.notifier).set(value);
              },
            ),
            const Divider(height: 1),
            // 同期状態 - loading 時は現在の状態を表示
            syncState.when(
              loading: () => _buildSyncStatusTile(
                ref.read(currentSyncStateProvider),
                theme,
              ),
              error: (e, _) => ListTile(
                leading: const Icon(Icons.cloud_off, color: Colors.red),
                title: const Text('同期エラー'),
                subtitle: Text(e.toString()),
              ),
              data: (state) => _buildSyncStatusTile(state, theme),
            ),
            const Divider(height: 1),
            // 手動同期ボタン
            ListTile(
              leading: const Icon(Icons.cloud_sync),
              title: const Text('今すぐ同期'),
              subtitle: _buildLastSyncText(theme),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _performSync(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConnectedTile(GoogleAccount account, ThemeData theme) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.green.shade100,
        child: const Icon(Icons.check, color: Colors.green),
      ),
      title: Text(account.displayName ?? account.email),
      subtitle: Text(account.email),
      trailing: TextButton(
        onPressed: _showDisconnectDialog,
        child: const Text('連携解除'),
      ),
    );
  }

  Widget _buildDisconnectedTile(ThemeData theme) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Icon(Icons.cloud_off, color: theme.colorScheme.primary),
      ),
      title: const Text('Google Drive に接続'),
      subtitle: const Text('メモをクラウドにバックアップ'),
      trailing: FilledButton.icon(
        onPressed: _connectGoogleDrive,
        icon: const Icon(Icons.login, size: 18),
        label: const Text('接続'),
      ),
    );
  }

  Widget _buildSyncStatusTile(DriveSyncState state, ThemeData theme) {
    IconData icon;
    Color color;
    String text;

    switch (state) {
      case DriveSyncState.idle:
        icon = Icons.cloud_done;
        color = Colors.green;
        text = '同期済み';
      case DriveSyncState.syncing:
        icon = Icons.sync;
        color = Colors.blue;
        text = '同期中...';
      case DriveSyncState.uploading:
        icon = Icons.cloud_upload;
        color = Colors.blue;
        text = 'アップロード中...';
      case DriveSyncState.downloading:
        icon = Icons.cloud_download;
        color = Colors.blue;
        text = 'ダウンロード中...';
      case DriveSyncState.error:
        icon = Icons.cloud_off;
        color = Colors.red;
        text = '同期エラー';
    }

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(text),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          state.name.toUpperCase(),
          style: TextStyle(color: color, fontSize: 12),
        ),
      ),
    );
  }

  Widget? _buildLastSyncText(ThemeData theme) {
    final lastResult = ref.read(lastSyncResultProvider);
    if (lastResult == null) return null;

    final timeAgo = _formatTimeAgo(lastResult.timestamp);
    return Text(
      lastResult.success
          ? '最終同期: $timeAgo'
          : 'エラー: ${lastResult.error ?? "不明"}',
      style: theme.textTheme.bodySmall,
    );
  }

  String _formatTimeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'たった今';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分前';
    if (diff.inHours < 24) return '${diff.inHours}時間前';
    return '${diff.inDays}日前';
  }

  Future<void> _connectGoogleDrive() async {
    await ref.read(googleAuthProvider.notifier).signIn();
  }

  Future<void> _performSync() async {
    await ref.read(memoSyncProvider.notifier).sync();

    if (mounted) {
      final result = ref.read(memoSyncProvider).value;
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.success
                  ? '同期完了: ${result.uploadedCount}件'
                  : 'エラー: ${result.error}',
            ),
            backgroundColor: result.success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showDisconnectDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cloud_off),
            SizedBox(width: 8),
            Text('Google Drive 連携解除'),
          ],
        ),
        content: const Text(
          'Google アカウントとの連携を解除します。\n'
          'ローカルのデータは保持されますが、クラウド同期は停止します。\n\n'
          '続行しますか？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('連携解除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(googleAuthProvider.notifier).signOut();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google Drive との連携を解除しました'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}

/// Claude インポートセクション
class _ClaudeDesktopImportSection extends ConsumerStatefulWidget {
  const _ClaudeDesktopImportSection();

  @override
  ConsumerState<_ClaudeDesktopImportSection> createState() =>
      _ClaudeDesktopImportSectionState();
}

class _ClaudeDesktopImportSectionState
    extends ConsumerState<_ClaudeDesktopImportSection> {
  bool _isImporting = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final importResult = ref.watch(claudeImportNotifierProvider);
    final claudeMemoCount = ref.watch(claudeMemoCountProvider);
    final progress = ref.watch(claudeImportProgressProvider);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 説明セクション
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
                        'Claude からチャット履歴をインポート',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '【ブラウザ版】claude.ai → 設定 → プライバシー → データのエクスポート\n'
                  '【デスクトップ版】左上☰ → ファイル → 設定、または左下アカウント → 設定\n'
                  '          → プライバシー → データのエクスポート',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _openClaudeSettings,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('ブラウザで設定を開く'),
                ),
                const SizedBox(height: 8),
                Text(
                  '→ ダウンロードした conversations.json を下のボタンで選択',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // インポート済みメモ数
          claudeMemoCount.when(
            loading: () => const ListTile(
              leading: Icon(Icons.article),
              title: Text('インポート済みメモ'),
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
            data: (count) => ListTile(
              leading: const Icon(Icons.article),
              title: const Text('インポート済みメモ'),
              trailing: Text(
                '$count 件',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: count > 0 ? Colors.green : theme.hintColor,
                  fontWeight: count > 0 ? FontWeight.bold : null,
                ),
              ),
            ),
          ),

          const Divider(height: 1),

          // インポートボタン / 進捗表示
          if (_isImporting || progress.isActive)
            _buildProgressTile(progress, theme)
          else
            ListTile(
              leading: const Icon(Icons.file_upload),
              title: const Text('ファイルを選択してインポート'),
              subtitle: const Text('conversations.json を選択'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickAndImportFile,
            ),

          // 結果表示
          if (importResult.hasValue && importResult.value != null) ...[
            const Divider(height: 1),
            _buildResultTile(importResult.value!, theme),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressTile(ImportProgress progress, ThemeData theme) {
    final stateText = switch (progress.state) {
      ImportState.reading => 'ファイル読み込み中...',
      ImportState.parsing => 'データ解析中...',
      ImportState.importing => 'インポート中...',
      _ => '処理中...',
    };

    return ListTile(
      leading: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      title: Text(stateText),
      subtitle: progress.totalConversations > 0
          ? LinearProgressIndicator(value: progress.progressPercent)
          : null,
    );
  }

  Widget _buildResultTile(ImportResult result, ThemeData theme) {
    if (result.success) {
      // 結果サマリーを構築
      final parts = <String>[];
      if (result.newMemos.isNotEmpty) {
        parts.add('${result.newMemos.length} 件追加');
      }
      if (result.updatedMemos.isNotEmpty) {
        parts.add('${result.updatedMemos.length} 件更新');
      }
      if (result.skippedCount > 0) {
        parts.add('${result.skippedCount} 件スキップ');
      }

      final totalImported = result.newMemos.length + result.updatedMemos.length;

      return ListTile(
        leading: Icon(
          totalImported > 0 ? Icons.check_circle : Icons.info_outline,
          color: totalImported > 0 ? Colors.green : Colors.blue,
        ),
        title: Text(totalImported > 0 ? '$totalImported 件インポート完了' : '変更なし'),
        subtitle: parts.isNotEmpty ? Text(parts.join(' / ')) : null,
        trailing: TextButton(
          onPressed: () {
            ref.invalidate(claudeImportNotifierProvider);
          },
          child: const Text('閉じる'),
        ),
      );
    } else {
      return ListTile(
        leading: const Icon(Icons.error, color: Colors.red),
        title: const Text('インポート失敗'),
        subtitle: Text(result.error ?? '不明なエラー'),
        trailing: TextButton(
          onPressed: () {
            ref.invalidate(claudeImportNotifierProvider);
          },
          child: const Text('閉じる'),
        ),
      );
    }
  }

  Future<void> _openClaudeSettings() async {
    // Claude のプライバシー設定ページをブラウザで開く
    final url = Uri.parse('https://claude.ai/settings/data-privacy-controls');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _pickAndImportFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        dialogTitle: 'Claude のエクスポートファイルを選択',
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final filePath = result.files.first.path;
      if (filePath == null) {
        return;
      }

      setState(() => _isImporting = true);

      // ファイル内容を読み込み
      final file = File(filePath);
      final content = await file.readAsString();

      final importResult = await ref
          .read(claudeImportNotifierProvider.notifier)
          .importFromContent(content);

      if (mounted) {
        setState(() => _isImporting = false);

        // 結果をスナックバーでも表示
        final messenger = ScaffoldMessenger.of(context);
        if (importResult.success) {
          messenger.showSnackBar(
            SnackBar(
              content: Text('${importResult.memos.length} 件のメモをインポートしました'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          messenger.showSnackBar(
            SnackBar(
              content: Text('インポート失敗: ${importResult.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isImporting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}

/// ChatGPT インポートセクション
class _ChatGPTImportSection extends ConsumerStatefulWidget {
  const _ChatGPTImportSection();

  @override
  ConsumerState<_ChatGPTImportSection> createState() =>
      _ChatGPTImportSectionState();
}

class _ChatGPTImportSectionState extends ConsumerState<_ChatGPTImportSection> {
  bool _isImporting = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final importResult = ref.watch(chatGPTImportNotifierProvider);
    final chatGPTMemoCount = ref.watch(chatGPTMemoCountProvider);
    final progress = ref.watch(chatGPTImportProgressProvider);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 説明セクション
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
                        'ChatGPT からチャット履歴をインポート',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '1. chatgpt.com → 左上の自分の名前 → 設定\n'
                  '2. データコントロール → データをエクスポート\n'
                  '3. メールで届いたダウンロードリンクからZIPを取得\n'
                  '4. 解凍して conversations.json を選択',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _openChatGPTSettings,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('ブラウザで設定を開く'),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // インポート済みメモ数
          chatGPTMemoCount.when(
            loading: () => const ListTile(
              leading: Icon(Icons.article),
              title: Text('インポート済みメモ'),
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
            data: (count) => ListTile(
              leading: const Icon(Icons.article),
              title: const Text('インポート済みメモ'),
              trailing: Text(
                '$count 件',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: count > 0 ? Colors.green : theme.hintColor,
                  fontWeight: count > 0 ? FontWeight.bold : null,
                ),
              ),
            ),
          ),

          const Divider(height: 1),

          // インポートボタン / 進捗表示
          if (_isImporting || progress.isActive)
            _buildProgressTile(progress, theme)
          else
            ListTile(
              leading: const Icon(Icons.file_upload),
              title: const Text('ファイルを選択してインポート'),
              subtitle: const Text('conversations.json を選択'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickAndImportFile,
            ),

          // 結果表示
          if (importResult.hasValue && importResult.value != null) ...[
            const Divider(height: 1),
            _buildResultTile(importResult.value!, theme),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressTile(ImportProgress progress, ThemeData theme) {
    final stateText = switch (progress.state) {
      ImportState.reading => 'ファイル読み込み中...',
      ImportState.parsing => 'データ解析中...',
      ImportState.importing => 'インポート中...',
      _ => '処理中...',
    };

    return ListTile(
      leading: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      title: Text(stateText),
      subtitle: progress.totalConversations > 0
          ? LinearProgressIndicator(value: progress.progressPercent)
          : null,
    );
  }

  Widget _buildResultTile(ImportResult<AIMemo> result, ThemeData theme) {
    if (result.success) {
      // 結果サマリーを構築
      final parts = <String>[];
      if (result.newMemos.isNotEmpty) {
        parts.add('${result.newMemos.length} 件追加');
      }
      if (result.updatedMemos.isNotEmpty) {
        parts.add('${result.updatedMemos.length} 件更新');
      }
      if (result.skippedCount > 0) {
        parts.add('${result.skippedCount} 件スキップ');
      }

      final totalImported = result.newMemos.length + result.updatedMemos.length;

      return ListTile(
        leading: Icon(
          totalImported > 0 ? Icons.check_circle : Icons.info_outline,
          color: totalImported > 0 ? Colors.green : Colors.blue,
        ),
        title: Text(totalImported > 0 ? '$totalImported 件インポート完了' : '変更なし'),
        subtitle: parts.isNotEmpty ? Text(parts.join(' / ')) : null,
        trailing: TextButton(
          onPressed: () {
            ref.invalidate(chatGPTImportNotifierProvider);
          },
          child: const Text('閉じる'),
        ),
      );
    } else {
      return ListTile(
        leading: const Icon(Icons.error, color: Colors.red),
        title: const Text('インポート失敗'),
        subtitle: Text(result.error ?? '不明なエラー'),
        trailing: TextButton(
          onPressed: () {
            ref.invalidate(chatGPTImportNotifierProvider);
          },
          child: const Text('閉じる'),
        ),
      );
    }
  }

  Future<void> _openChatGPTSettings() async {
    // ChatGPT のデータエクスポート設定ページをブラウザで開く
    final url = Uri.parse('https://chatgpt.com/#settings/DataControls');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _pickAndImportFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        dialogTitle: 'ChatGPT のエクスポートファイルを選択',
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final filePath = result.files.first.path;
      if (filePath == null) {
        return;
      }

      setState(() => _isImporting = true);

      // ファイル内容を読み込み
      final file = File(filePath);
      final content = await file.readAsString();

      final importResult = await ref
          .read(chatGPTImportNotifierProvider.notifier)
          .importFromContent(content);

      if (mounted) {
        setState(() => _isImporting = false);

        // 結果をスナックバーでも表示
        final messenger = ScaffoldMessenger.of(context);
        if (importResult.success) {
          messenger.showSnackBar(
            SnackBar(
              content: Text('${importResult.memos.length} 件のメモをインポートしました'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          messenger.showSnackBar(
            SnackBar(
              content: Text('インポート失敗: ${importResult.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isImporting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}

/// Log viewer screen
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
}

/// Single log entry tile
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
                          : () => _saveApiKey(),
                      icon: const Icon(Icons.save, size: 18),
                      label: const Text('保存'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: (!aiConfig.hasApiKey || _isTesting)
                          ? null
                          : () => _testConnection(),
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

          // 一括要約 / 再要約（統合タイル）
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

  /// 一括要約 / 再要約の統合タイル
  /// - 未要約メモがある場合：「一括要約」ボタン
  /// - すべて要約済みの場合：「再要約」ボタン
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
                onPressed: () => _startBatchSummarization(),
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

/// 外観設定セクション（テーマ＆言語）
class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeAsync = ref.watch(themeModeProvider);
    final localeAsync = ref.watch(localeProvider);

    final themeMode = themeModeAsync.value ?? ThemeMode.system;
    final currentLocale = localeAsync.value;

    return Card(
      child: Column(
        children: [
          // Theme selector
          ListTile(
            leading: const Icon(Icons.brightness_6),
            title: Text(t.settings.theme),
            trailing: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto, size: 18),
                  tooltip: t.settings.themeSystem,
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode, size: 18),
                  tooltip: t.settings.themeLight,
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode, size: 18),
                  tooltip: t.settings.themeDark,
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) {
                ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(selection.first);
              },
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          const Divider(height: 1),
          // Language selector
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(t.settings.language),
            trailing: DropdownButton<AppLocale?>(
              value: currentLocale,
              underline: const SizedBox.shrink(),
              items: [
                DropdownMenuItem<AppLocale?>(
                  value: null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.phone_android, size: 18),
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
              onChanged: (locale) {
                ref.read(localeProvider.notifier).setLocale(locale);
              },
            ),
          ),
        ],
      ),
    );
  }
}
