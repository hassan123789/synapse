import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:synapse_desktop/providers/tray_providers.dart';

void main() {
  group('SynapseTrayManager', () {
    test('trayManagerProvider が SynapseTrayManager を返す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final manager = container.read(trayManagerProvider);

      expect(manager, isA<SynapseTrayManager>());
    });

    test('trayManagerProvider は同じインスタンスを返す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final manager1 = container.read(trayManagerProvider);
      final manager2 = container.read(trayManagerProvider);

      expect(identical(manager1, manager2), isTrue);
    });

    test('コールバックを設定できる', () {
      final manager = SynapseTrayManager();
      var showCalled = false;
      var settingsCalled = false;
      var quitCalled = false;

      manager.onShowWindow = () => showCalled = true;
      manager.onOpenSettings = () => settingsCalled = true;
      manager.onQuit = () => quitCalled = true;

      manager.onShowWindow?.call();
      manager.onOpenSettings?.call();
      manager.onQuit?.call();

      expect(showCalled, isTrue);
      expect(settingsCalled, isTrue);
      expect(quitCalled, isTrue);
    });
  });

  // 注: 実際の tray_manager 操作は Windows 固有の機能に依存するため、
  // ユニットテストではコールバックの設定のみテスト
}
