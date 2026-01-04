@TestOn('vm')
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:synapse_web/providers/settings_providers.dart';

void main() {
  group('ThemeModeNotifier', () {
    // 注: SharedPreferences に依存するため、完全なテストは統合テストで行う
    // ここでは Provider の構造のみテスト

    test('themeModeProvider が定義されている', () {
      expect(
        themeModeProvider,
        isA<AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>>(),
      );
    });
  });

  group('AutoSyncEnabledNotifier', () {
    test('autoSyncEnabledProvider が定義されている', () {
      expect(
        autoSyncEnabledProvider,
        isA<AsyncNotifierProvider<AutoSyncEnabledNotifier, bool>>(),
      );
    });
  });

  group('sharedPreferencesProvider', () {
    test('sharedPreferencesProvider が定義されている', () {
      expect(sharedPreferencesProvider, isA<FutureProvider>());
    });
  });
}
