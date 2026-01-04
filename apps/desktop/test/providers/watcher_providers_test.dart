import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:synapse_desktop/providers/watcher_providers.dart';

void main() {
  group('WatcherState', () {
    test('全ての状態が定義されている', () {
      expect(WatcherState.values, contains(WatcherState.stopped));
      expect(WatcherState.values, contains(WatcherState.running));
      expect(WatcherState.values, contains(WatcherState.error));
    });
  });

  group('WatcherStateNotifier', () {
    test('初期状態は stopped', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(watcherStateProvider);

      expect(state, WatcherState.stopped);
    });

    test('set で状態を変更できる', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(watcherStateProvider.notifier).set(WatcherState.running);
      expect(container.read(watcherStateProvider), WatcherState.running);

      container.read(watcherStateProvider.notifier).set(WatcherState.error);
      expect(container.read(watcherStateProvider), WatcherState.error);

      container.read(watcherStateProvider.notifier).set(WatcherState.stopped);
      expect(container.read(watcherStateProvider), WatcherState.stopped);
    });
  });

  // 注: CopilotWatcherService は外部ファイルシステムに依存するため、
  // 詳細なテストは統合テストで行う
  // ここでは Provider の基本動作のみテスト
}
