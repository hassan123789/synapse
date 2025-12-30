import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/auto_start_service.dart';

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
    final autoStart = await AutoStartService().isEnabled();
    if (mounted) {
      setState(() {
        _autoStartEnabled = autoStart;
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
      appBar: AppBar(
        title: const Text('設定'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                  onChanged: (value) {
                    setState(() => _minimizeToTray = value);
                    // TODO: Save to preferences
                  },
                  secondary: const Icon(Icons.visibility_off),
                ),
              ],
            ),
          ),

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
                  onChanged: (value) {
                    setState(() => _notificationsEnabled = value);
                    // TODO: Save to preferences
                  },
                  secondary: const Icon(Icons.notifications_active),
                ),
              ],
            ),
          ),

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
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.chat_bubble_outline),
                  title: const Text('Claude Desktop'),
                  subtitle: Text(
                    '未対応',
                    style: theme.textTheme.bodySmall,
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '未対応',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // About Section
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
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('GitHub'),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () {
                    // TODO: Open GitHub URL
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
