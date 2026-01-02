import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synapse_core/synapse_core.dart';

final _logger = Logger('Settings', category: LogCategory.general);

/// SharedPreferences provider
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((
  ref,
) async {
  return SharedPreferences.getInstance();
});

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

/// Auto-sync enabled provider
class AutoSyncEnabledNotifier extends AsyncNotifier<bool> {
  static const _key = 'auto_sync_enabled';

  @override
  Future<bool> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    return prefs.getBool(_key) ?? false;
  }

  Future<void> setEnabled(bool enabled) async {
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
