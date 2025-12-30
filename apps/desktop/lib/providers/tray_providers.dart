import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

/// System tray state
final trayManagerProvider = Provider<SynapseTrayManager>((ref) {
  return SynapseTrayManager();
});

/// Manages the system tray icon and menu
class SynapseTrayManager with TrayListener {
  bool _isInitialized = false;
  VoidCallback? onShowWindow;
  VoidCallback? onOpenSettings;
  VoidCallback? onQuit;

  /// Initialize the system tray
  Future<void> init() async {
    if (_isInitialized) return;

    await trayManager.setIcon(_getTrayIconPath());
    await trayManager.setToolTip('Synapse - AI Memos');

    final menu = Menu(
      items: [
        MenuItem(
          key: 'show',
          label: 'Show Synapse',
        ),
        MenuItem(
          key: 'settings',
          label: 'Settings',
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'status',
          label: '● Watching Copilot Chat',
          disabled: true,
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'quit',
          label: 'Quit',
        ),
      ],
    );

    await trayManager.setContextMenu(menu);
    trayManager.addListener(this);
    _isInitialized = true;
  }

  /// Destroy the tray
  Future<void> destroy() async {
    if (!_isInitialized) return;
    trayManager.removeListener(this);
    await trayManager.destroy();
    _isInitialized = false;
  }

  /// Update status in menu
  Future<void> updateStatus(String status) async {
    final menu = Menu(
      items: [
        MenuItem(
          key: 'show',
          label: 'Show Synapse',
        ),
        MenuItem(
          key: 'settings',
          label: 'Settings',
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'status',
          label: status,
          disabled: true,
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'quit',
          label: 'Quit',
        ),
      ],
    );

    await trayManager.setContextMenu(menu);
  }

  @override
  void onTrayIconMouseDown() {
    // Show window on left click
    onShowWindow?.call();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        onShowWindow?.call();
        break;
      case 'settings':
        onShowWindow?.call();
        onOpenSettings?.call();
        break;
      case 'quit':
        onQuit?.call();
        break;
    }
  }

  String _getTrayIconPath() {
    if (Platform.isWindows) {
      return 'assets/icons/tray_icon.ico';
    } else if (Platform.isMacOS) {
      return 'assets/icons/tray_icon.png';
    }
    return 'assets/icons/tray_icon.png';
  }
}

/// Mixin for managing window show/hide with tray
mixin TrayWindowMixin<T extends StatefulWidget> on State<T> {
  late final SynapseTrayManager _trayManager;
  bool _isQuitting = false;

  Future<void> initTray(SynapseTrayManager trayManager) async {
    _trayManager = trayManager;

    _trayManager.onShowWindow = _showWindow;
    _trayManager.onQuit = _quit;

    await _trayManager.init();
  }

  Future<void> _showWindow() async {
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> _quit() async {
    _isQuitting = true;
    await _trayManager.destroy();
    await windowManager.destroy();
  }

  Future<bool> handleWindowClose() async {
    if (_isQuitting) {
      return true; // Allow close
    }
    // Minimize to tray instead of closing
    await windowManager.hide();
    return false; // Prevent close
  }

  Future<void> disposeTray() async {
    await _trayManager.destroy();
  }
}
