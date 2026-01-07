import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synapse_core/synapse_core.dart';

const _logger = Logger('Settings');

/// SharedPreferences provider
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((
  ref,
) async {
  return SharedPreferences.getInstance();
});

// =============================================================================
// Theme Provider
// =============================================================================

/// Theme mode provider
class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  Future<ThemeMode> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    final value = prefs.getString(_key);
    _logger.debug('Loading theme mode', data: {'value': value});
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _logger.info('Setting theme mode', data: {'mode': mode.name});
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(_key, mode.name);
    state = AsyncData(mode);
  }
}

final themeModeProvider = AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

// =============================================================================
// Locale Provider
// =============================================================================

/// Locale provider - null means use system locale
class LocaleNotifier extends AsyncNotifier<AppLocale?> {
  static const _key = 'app_locale';

  @override
  Future<AppLocale?> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    final value = prefs.getString(_key);
    _logger.debug('Loading locale', data: {'value': value});
    if (value == null) return null; // System locale
    // Find matching AppLocale
    for (final locale in AppLocale.values) {
      if (locale.name == value) {
        return locale;
      }
    }
    return null;
  }

  Future<void> setLocale(AppLocale? locale) async {
    _logger.info('Setting locale', data: {'locale': locale?.name ?? 'system'});
    final prefs = await ref.read(sharedPreferencesProvider.future);
    if (locale == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, locale.name);
    }
    state = AsyncData(locale);

    // Update slang locale
    if (locale != null) {
      await LocaleSettings.instance.setLocale(locale);
    } else {
      // Reset to device locale
      await LocaleSettings.instance.useDeviceLocale();
    }
  }
}

final localeProvider = AsyncNotifierProvider<LocaleNotifier, AppLocale?>(
  LocaleNotifier.new,
);

// =============================================================================
// Auto Sync Provider
// =============================================================================

/// Auto-sync enabled provider
class AutoSyncEnabledNotifier extends AsyncNotifier<bool> {
  static const _key = 'auto_sync_enabled';

  @override
  Future<bool> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    return prefs.getBool(_key) ?? false;
  }

  Future<void> setEnabled({required bool enabled}) async {
    _logger.info('Setting auto sync', data: {'enabled': enabled});
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(_key, enabled);
    state = AsyncData(enabled);
  }
}

final autoSyncEnabledProvider =
    AsyncNotifierProvider<AutoSyncEnabledNotifier, bool>(
      AutoSyncEnabledNotifier.new,
    );

// =============================================================================
// Helper Extensions
// =============================================================================

/// Helper extension for AppLocale display names
extension AppLocaleDisplayName on AppLocale {
  String get displayName => switch (this) {
    AppLocale.en => 'English',
    AppLocale.ja => '日本語',
    AppLocale.zhCn => '简体中文',
    AppLocale.zhTw => '繁體中文',
    AppLocale.ko => '한국어',
    AppLocale.es => 'Español',
    AppLocale.fr => 'Français',
    AppLocale.de => 'Deutsch',
    AppLocale.pt => 'Português',
    AppLocale.it => 'Italiano',
    AppLocale.ru => 'Русский',
    AppLocale.ar => 'العربية',
  };
}
