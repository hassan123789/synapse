import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';
import 'package:window_manager/window_manager.dart';
import 'package:windows_single_instance/windows_single_instance.dart';

import 'features/home/home_screen.dart';
import 'providers/memo_providers.dart'
    show
        aiDatabaseProviderOverride,
        flashbackRepoProviderOverride,
        memoRepoProviderOverride,
        memoryEmbeddingRepoProviderOverride,
        memoryEntityRepoProviderOverride,
        memoryFactRepoProviderOverride,
        memoryLinkRepoProviderOverride;
import 'providers/sync_providers.dart';
import 'providers/watcher_providers.dart';
import 'services/auto_start_service.dart';
import 'services/notification_service.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize professional logging system
  await _initializeLogging();

  final appLogger = Logger.app('Main');
  appLogger.info('Synapse AI Memos starting...', data: {'args': args});

  // Ensure single instance (Windows only)
  if (Platform.isWindows) {
    await WindowsSingleInstance.ensureSingleInstance(
      args,
      'synapse_ai_memos_instance',
      onSecondWindow: (args) {
        appLogger.debug('Second instance detected, focusing existing window');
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

  appLogger.info('App initialization complete, launching UI');
  runApp(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          // Enable shared providers to access Desktop database
          aiDatabaseProviderOverride,
          memoRepoProviderOverride,
          flashbackRepoProviderOverride,
          // Memory Agent repositories
          memoryFactRepoProviderOverride,
          memoryEmbeddingRepoProviderOverride,
          memoryLinkRepoProviderOverride,
          memoryEntityRepoProviderOverride,
        ],
        child: const SynapseApp(),
      ),
    ),
  );
}

/// Initialize the professional logging system
Future<void> _initializeLogging() async {
  // Determine log level based on build mode
  final logLevel = kDebugMode ? LogLevel.debug : LogLevel.info;

  // デバッグモード用の出力先リスト
  final List<LogOutput> outputs = [
    ConsoleOutput(),
    MemoryOutput(maxEntries: 500),
  ];

  // プロダクション用のファイル出力を追加
  if (!kDebugMode) {
    try {
      final appDir = await getApplicationSupportDirectory();
      final logsDir = '${appDir.path}${Platform.pathSeparator}logs';
      outputs.add(
        FileOutput(
          directoryPath: logsDir,
          maxFileSize: 5 * 1024 * 1024, // 5MB
          maxFiles: 5,
        ),
      );
    } catch (e) {
      // Fallback: just use console if file logging fails
      debugPrint('Failed to initialize file logging: $e');
    }
  }

  // Initialize the log service with custom outputs
  // Note: outputs パラメータを渡すとデフォルト出力は追加されない
  await LogService.instance.init(minLevel: logLevel, outputs: outputs);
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
      _initializeDriveSync();
      _initializeLocale();
    });
  }

  Future<void> _startWatcher() async {
    final watcher = ref.read(watcherServiceProvider);
    await watcher.start();
  }

  /// Google Drive 自動同期を初期化
  void _initializeDriveSync() {
    // 自動同期トリガーをアクティベート
    ref.read(autoSyncTriggerProvider);

    // セッション復元（サインイン済みの場合は自動で復元）
    ref.read(googleAuthProvider);
  }

  /// 言語設定を初期化
  Future<void> _initializeLocale() async {
    final savedLocale = await ref.read(localeProvider.future);
    if (savedLocale != null) {
      LocaleSettings.instance.setLocale(savedLocale);
    }
    // null の場合は TranslationProvider がデバイスロケールを使用
  }

  @override
  Widget build(BuildContext context) {
    // テーマモード設定を取得（保存された設定またはシステムデフォルト）
    final themeModeAsync = ref.watch(themeModeProvider);
    final themeMode = themeModeAsync.when(
      data: (mode) => mode,
      loading: () => ThemeMode.system,
      error: (_, _) => ThemeMode.system,
    );

    return MaterialApp(
      title: 'Synapse',
      debugShowCheckedModeBanner: false,
      theme: SynapseTheme.light(),
      darkTheme: SynapseTheme.dark(),
      // Windows ハイコントラストモード対応
      highContrastTheme: SynapseTheme.highContrast(),
      highContrastDarkTheme: SynapseTheme.highContrast(),
      themeMode: themeMode,
      // Localization support
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const HomeScreen(),
      // アクセシビリティ: スクリーンリーダー対応
      builder: (context, child) {
        return MediaQuery(
          // テキストスケールの上限を設定（レイアウト崩れ防止）
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.of(
              context,
            ).textScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 2.0),
          ),
          child: child!,
        );
      },
    );
  }
}
