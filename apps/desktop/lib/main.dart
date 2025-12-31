import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_ui/synapse_ui.dart';
import 'package:window_manager/window_manager.dart';
import 'package:windows_single_instance/windows_single_instance.dart';

import 'features/home/home_screen.dart';
import 'features/settings/settings_screen.dart';
import 'providers/memo_providers.dart';
import 'providers/watcher_providers.dart';
import 'services/auto_start_service.dart';
import 'services/notification_service.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ensure single instance (Windows only)
  if (Platform.isWindows) {
    await WindowsSingleInstance.ensureSingleInstance(
      args,
      'synapse_ai_memos_instance',
      onSecondWindow: (args) {
        // Bring existing window to foreground
        windowManager.show();
        windowManager.focus();
      },
    );
  }

  // Initialize window manager for desktop
  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: Size(1200, 800),
    minimumSize: Size(600, 400),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
    title: 'Synapse',
  );

  // 🚀 並列初期化でパフォーマンス向上
  await Future.wait([
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    }),
    NotificationService().initialize(appName: 'Synapse'),
    AutoStartService().initialize(),
  ]);

  runApp(const ProviderScope(child: SynapseApp()));
}

class SynapseApp extends ConsumerStatefulWidget {
  const SynapseApp({super.key});

  @override
  ConsumerState<SynapseApp> createState() => _SynapseAppState();
}

class _SynapseAppState extends ConsumerState<SynapseApp> {
  @override
  void initState() {
    super.initState();
    // Start watcher after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startWatcher();
    });
  }

  Future<void> _startWatcher() async {
    final watcher = ref.read(watcherServiceProvider);
    await watcher.start();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Synapse',
      debugShowCheckedModeBanner: false,
      theme: SynapseTheme.light(),
      darkTheme: SynapseTheme.dark(),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
