import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_ui/synapse_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'features/home/home_screen.dart';
import 'providers/memo_providers.dart';
import 'providers/watcher_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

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
