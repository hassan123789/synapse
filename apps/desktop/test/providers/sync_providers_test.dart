import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:synapse_desktop/providers/sync_providers.dart';
import 'package:synapse_desktop/services/google_auth_service.dart';
import 'package:synapse_desktop/services/google_drive_service.dart';

void main() {
  group('Google Auth Service Provider', () {
    test('googleAuthServiceProvider が GoogleAuthService を返す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service = container.read(googleAuthServiceProvider);

      expect(service, isA<GoogleAuthService>());
    });

    test('googleAuthServiceProvider は同じインスタンスを返す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service1 = container.read(googleAuthServiceProvider);
      final service2 = container.read(googleAuthServiceProvider);

      expect(identical(service1, service2), isTrue);
    });
  });

  group('Google Drive Service Provider', () {
    test('googleDriveServiceProvider が GoogleDriveService を返す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service = container.read(googleDriveServiceProvider);

      expect(service, isA<GoogleDriveService>());
    });

    test('googleDriveServiceProvider は同じインスタンスを返す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service1 = container.read(googleDriveServiceProvider);
      final service2 = container.read(googleDriveServiceProvider);

      expect(identical(service1, service2), isTrue);
    });
  });

  group('Drive Sync State', () {
    test('currentSyncStateProvider が DriveSyncState を返す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(currentSyncStateProvider);

      expect(state, isA<DriveSyncState>());
      expect(state, DriveSyncState.idle);
    });
  });

  group('Drive Connected Provider', () {
    test('isDriveConnectedProvider は初期状態で false', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final isConnected = container.read(isDriveConnectedProvider);

      expect(isConnected, isFalse);
    });
  });

  group('Last Sync Result Provider', () {
    test('lastSyncResultProvider は初期状態で null', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final result = container.read(lastSyncResultProvider);

      expect(result, isNull);
    });
  });

  group('Auto Sync Provider', () {
    test('autoSyncEnabledProvider の初期値は true', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final enabled = container.read(autoSyncEnabledProvider);

      expect(enabled, isTrue);
    });

    test('AutoSyncNotifier.toggle が値を反転', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(autoSyncEnabledProvider), isTrue);

      container.read(autoSyncEnabledProvider.notifier).toggle();

      expect(container.read(autoSyncEnabledProvider), isFalse);

      container.read(autoSyncEnabledProvider.notifier).toggle();

      expect(container.read(autoSyncEnabledProvider), isTrue);
    });

    test('AutoSyncNotifier.set が値を設定', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(autoSyncEnabledProvider.notifier).set(false);
      expect(container.read(autoSyncEnabledProvider), isFalse);

      container.read(autoSyncEnabledProvider.notifier).set(true);
      expect(container.read(autoSyncEnabledProvider), isTrue);
    });
  });

  group('_hasUpdatedMemos helper', () {
    // _hasUpdatedMemos は private なので直接テストできないが、
    // autoSyncTriggerProvider を通じて間接的にテストされる

    test('autoSyncTriggerProvider が正常に動作', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Provider を読み取ってもエラーにならない
      expect(() => container.read(autoSyncTriggerProvider), returnsNormally);
    });
  });
}
