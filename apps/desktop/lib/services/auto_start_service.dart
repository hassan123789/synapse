import 'dart:io';

import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Service for managing auto-start at login functionality
class AutoStartService {
  static final AutoStartService _instance = AutoStartService._();
  factory AutoStartService() => _instance;
  AutoStartService._();

  bool _isInitialized = false;

  /// Initialize the auto-start service
  Future<void> initialize() async {
    if (_isInitialized) return;
    if (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux) return;

    final packageInfo = await PackageInfo.fromPlatform();

    launchAtStartup.setup(
      appName: packageInfo.appName,
      appPath: Platform.resolvedExecutable,
      // For MSIX packaging support
      packageName: 'io.synapse.desktop',
    );

    _isInitialized = true;
  }

  /// Check if auto-start is enabled
  Future<bool> isEnabled() async {
    if (!_isInitialized) return false;
    return await launchAtStartup.isEnabled();
  }

  /// Enable auto-start at login
  Future<void> enable() async {
    if (!_isInitialized) return;
    await launchAtStartup.enable();
  }

  /// Disable auto-start at login
  Future<void> disable() async {
    if (!_isInitialized) return;
    await launchAtStartup.disable();
  }

  /// Toggle auto-start
  Future<bool> toggle() async {
    final enabled = await isEnabled();
    if (enabled) {
      await disable();
    } else {
      await enable();
    }
    return !enabled;
  }
}
