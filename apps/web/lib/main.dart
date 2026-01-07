import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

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

/// グローバルエラーハンドラー
/// すべての未処理エラーを捕捉してログに記録
class _GlobalErrorHandler {
  static final _logger = Logger('ErrorHandler', category: LogCategory.general);

  /// FlutterError（同期エラー）のハンドラー
  static void onFlutterError(FlutterErrorDetails details) {
    _logger.error(
      'Flutter Error',
      data: {
        'exception': details.exception.toString(),
        'library': details.library ?? 'unknown',
        'context': details.context?.toString() ?? 'unknown',
      },
    );
    // デフォルトの表示も維持（開発時はコンソールに出力）
    FlutterError.presentError(details);
  }

  /// PlatformDispatcher（非同期エラー）のハンドラー
  static bool onPlatformError(Object error, StackTrace stack) {
    _logger.error(
      'Platform Error (async)',
      data: {
        'error': error.toString(),
        'stack': stack.toString().split('\n').take(5).join('\n'),
      },
    );
    // true を返すとエラーが処理済みとなる
    return true;
  }
}

/// アプリ全体のProviderの状態変更をログ出力するObserver
/// デバッグ時のみ有効、パフォーマンス問題の特定に有用
final class _AppProviderObserver extends ProviderObserver {
  final _logger = Logger('RiverpodObserver', category: LogCategory.general);

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    if (kDebugMode) {
      _logger.trace(
        'Provider added',
        data: {
          'provider':
              context.provider.name ?? context.provider.runtimeType.toString(),
        },
      );
    }
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (kDebugMode) {
      // AsyncValueの場合は状態だけログ
      final stateInfo = switch (newValue) {
        AsyncLoading() => 'loading',
        AsyncError(:final error) => 'error: ${error.runtimeType}',
        AsyncData(:final value) => 'data: ${value.runtimeType}',
        _ => newValue.runtimeType.toString(),
      };
      _logger.trace(
        'Provider updated',
        data: {
          'provider':
              context.provider.name ?? context.provider.runtimeType.toString(),
          'state': stateInfo,
        },
      );
    }
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    if (kDebugMode) {
      _logger.trace(
        'Provider disposed',
        data: {
          'provider':
              context.provider.name ?? context.provider.runtimeType.toString(),
        },
      );
    }
  }

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    _logger.error(
      'Provider failed',
      data: {
        'provider':
            context.provider.name ?? context.provider.runtimeType.toString(),
        'error': error.toString(),
      },
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // グローバルエラーハンドラーの設定
  FlutterError.onError = _GlobalErrorHandler.onFlutterError;
  PlatformDispatcher.instance.onError = _GlobalErrorHandler.onPlatformError;

  // Initialize logging for web
  await _initializeLogging();

  final appLogger = Logger.app('Main');
  appLogger.info('Synapse Web starting...');

  // ProviderObserverでデバッグログを有効化
  runApp(
    TranslationProvider(
      child: ProviderScope(
        observers: kDebugMode ? [_AppProviderObserver()] : [],
        overrides: [
          // Enable shared providers to access Web database
          aiDatabaseProviderOverride,
          memoRepoProviderOverride,
          flashbackRepoProviderOverride,
          // Memory Agent repositories
          memoryFactRepoProviderOverride,
          memoryEmbeddingRepoProviderOverride,
          memoryLinkRepoProviderOverride,
          memoryEntityRepoProviderOverride,
        ],
        child: const SynapseWebApp(),
      ),
    ),
  );
}

/// Initialize the logging system for web
Future<void> _initializeLogging() async {
  // Web uses console output only
  final logLevel = kDebugMode ? LogLevel.debug : LogLevel.info;

  await LogService.instance.init(
    minLevel: logLevel,
    outputs: [ConsoleOutput(), MemoryOutput(maxEntries: 500)],
  );
}

/// Synapse Web Application
class SynapseWebApp extends ConsumerStatefulWidget {
  const SynapseWebApp({super.key});

  @override
  ConsumerState<SynapseWebApp> createState() => _SynapseWebAppState();
}

class _SynapseWebAppState extends ConsumerState<SynapseWebApp> {
  @override
  void initState() {
    super.initState();
    _initializeLocale();
  }

  /// Initialize locale from saved preference or use system locale
  Future<void> _initializeLocale() async {
    final savedLocale = await ref.read(localeProvider.future);
    if (savedLocale != null) {
      LocaleSettings.instance.setLocale(savedLocale);
    }
    // If null, TranslationProvider already uses system locale by default
  }

  @override
  Widget build(BuildContext context) {
    final themeModeAsync = ref.watch(themeModeProvider);
    final themeMode = themeModeAsync.value ?? ThemeMode.system;

    return MaterialApp(
      title: 'Synapse',
      debugShowCheckedModeBanner: false,
      theme: SynapseTheme.light(),
      darkTheme: SynapseTheme.dark(),
      themeMode: themeMode,
      // Localization support
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const HomeScreen(),
      // カスタムエラーウィジェット：ビルドエラー時にユーザーフレンドリーな表示
      builder: (context, widget) {
        // エラーウィジェットをカスタマイズ
        ErrorWidget.builder = (FlutterErrorDetails details) {
          return _AppErrorWidget(details: details);
        };
        if (widget != null) return widget;
        throw StateError('widget is null');
      },
    );
  }
}

/// アプリ内エラー表示ウィジェット
/// ユーザーに分かりやすいエラーメッセージとリロードオプションを提供
class _AppErrorWidget extends StatelessWidget {
  const _AppErrorWidget({required this.details});

  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      color: isDark ? const Color(0xFF1a1a2e) : Colors.white,
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              t.common.error,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.common.retry,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  details.exception.toString(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: theme.colorScheme.error,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
