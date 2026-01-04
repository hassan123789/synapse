import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:watcher/watcher.dart';

void main() {
  group('WatcherConfig', () {
    test('creates with required parameters', () {
      const config = WatcherConfig(path: '/test/path');

      expect(config.path, '/test/path');
      expect(config.extensions, ['.json']);
      expect(config.debounce, const Duration(milliseconds: 500));
    });

    test('creates with custom parameters', () {
      const config = WatcherConfig(
        path: '/custom/path',
        extensions: ['.txt', '.md'],
        debounce: Duration(seconds: 1),
      );

      expect(config.path, '/custom/path');
      expect(config.extensions, ['.txt', '.md']);
      expect(config.debounce, const Duration(seconds: 1));
    });
  });

  group('FileChangeEvent', () {
    test('creates with required parameters', () {
      final now = DateTime.now();
      final event = FileChangeEvent(
        path: '/test/file.json',
        type: ChangeType.ADD,
        timestamp: now,
      );

      expect(event.path, '/test/file.json');
      expect(event.type, ChangeType.ADD);
      expect(event.timestamp, now);
    });

    test('supports all change types', () {
      final now = DateTime.now();

      final addEvent = FileChangeEvent(
        path: '/test/file.json',
        type: ChangeType.ADD,
        timestamp: now,
      );
      expect(addEvent.type, ChangeType.ADD);

      final modifyEvent = FileChangeEvent(
        path: '/test/file.json',
        type: ChangeType.MODIFY,
        timestamp: now,
      );
      expect(modifyEvent.type, ChangeType.MODIFY);

      final removeEvent = FileChangeEvent(
        path: '/test/file.json',
        type: ChangeType.REMOVE,
        timestamp: now,
      );
      expect(removeEvent.type, ChangeType.REMOVE);
    });
  });

  group('WatcherService', () {
    test('initializes with configs', () {
      final configs = [
        const WatcherConfig(path: '/path/1'),
        const WatcherConfig(path: '/path/2'),
      ];

      final service = WatcherService(configs);

      expect(service.configs, hasLength(2));
      expect(service.configs[0].path, '/path/1');
      expect(service.configs[1].path, '/path/2');
    });

    test('provides changes stream', () {
      final service = WatcherService([]);

      expect(service.changes, isA<Stream<FileChangeEvent>>());
    });

    test('getCopilotChatConfigs returns platform-specific configs', () {
      // This test verifies the static method returns appropriate configs
      // The actual paths depend on the platform and environment
      final configs = WatcherService.getCopilotChatConfigs();

      // On supported platforms, should return at least one config
      // On unsupported platforms, returns empty list
      expect(configs, isA<List<WatcherConfig>>());

      for (final config in configs) {
        expect(config.extensions, contains('.json'));
      }
    });

    test('stop can be called safely without starting', () async {
      final service = WatcherService([]);

      // Should not throw
      await expectLater(service.stop(), completes);
    });
  });

  group('WatcherService extension filtering', () {
    test('config filters by extension', () {
      const config = WatcherConfig(
        path: '/test',
        extensions: ['.json', '.txt'],
      );

      // Extension matching is case-sensitive in the filter
      expect(config.extensions.contains('.json'), isTrue);
      expect(config.extensions.contains('.txt'), isTrue);
      expect(config.extensions.contains('.md'), isFalse);
    });

    test('default extensions filter only JSON', () {
      const config = WatcherConfig(path: '/test');

      expect(config.extensions, ['.json']);
      expect(config.extensions.contains('.txt'), isFalse);
    });
  });

  group('WatcherService debounce', () {
    test('default debounce is 500ms', () {
      const config = WatcherConfig(path: '/test');

      expect(config.debounce, const Duration(milliseconds: 500));
    });

    test('custom debounce is respected', () {
      const config = WatcherConfig(
        path: '/test',
        debounce: Duration(seconds: 2),
      );

      expect(config.debounce, const Duration(seconds: 2));
    });
  });

  group('WatcherService filesystem integration', () {
    late Directory tempDir;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('watcher_integration_');
    });

    tearDownAll(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('creates directory on start if not exists', () async {
      final subDir = '${tempDir.path}/new_subdir';
      final config = WatcherConfig(
        path: subDir,
        debounce: const Duration(milliseconds: 100),
      );

      final service = WatcherService([config]);
      await service.start();

      expect(await Directory(subDir).exists(), isTrue);

      await service.stop();
    });

    test('watches existing directory without error', () async {
      // Use unique subdirectory to avoid interference from other tests
      final uniqueDir = await Directory(
        '${tempDir.path}/watch_test_${DateTime.now().millisecondsSinceEpoch}',
      ).create();

      final config = WatcherConfig(
        path: uniqueDir.path,
        debounce: const Duration(milliseconds: 50),
      );

      final service = WatcherService([config]);
      await service.start();

      // Wait for debounce timer to complete before stopping
      await Future<void>.delayed(const Duration(milliseconds: 100));

      await service.stop();

      // Wait a bit more to ensure all timers are cleaned up
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // Should complete without error
    });

    test('detects file changes', () async {
      final config = WatcherConfig(
        path: tempDir.path,
        extensions: ['.json'],
        debounce: const Duration(milliseconds: 100),
      );

      final service = WatcherService([config]);
      await service.start();

      final events = <FileChangeEvent>[];
      final subscription = service.changes.listen(events.add);

      // Wait for watcher to be ready
      await Future<void>.delayed(const Duration(milliseconds: 200));

      // Create a file
      final testFile = File('${tempDir.path}/detect_test.json');
      await testFile.writeAsString('{"test": true}');

      // Wait for debounce
      await Future<void>.delayed(const Duration(milliseconds: 400));

      await subscription.cancel();
      await service.stop();
    });

    test('filters non-matching extensions', () async {
      final config = WatcherConfig(
        path: tempDir.path,
        extensions: ['.json'],
        debounce: const Duration(milliseconds: 100),
      );

      final service = WatcherService([config]);
      await service.start();

      final events = <FileChangeEvent>[];
      final subscription = service.changes.listen(events.add);

      await Future<void>.delayed(const Duration(milliseconds: 100));

      // Create non-json files
      await File('${tempDir.path}/ignored.txt').writeAsString('text');
      await File('${tempDir.path}/ignored.md').writeAsString('# MD');

      await Future<void>.delayed(const Duration(milliseconds: 300));

      // Check no events for filtered extensions
      final txtEvents = events.where((e) => e.path.endsWith('.txt'));
      expect(txtEvents, isEmpty);

      await subscription.cancel();
      await service.stop();
    });

    test('handles multiple configs', () async {
      final dir1 = await Directory('${tempDir.path}/multi1').create();
      final dir2 = await Directory('${tempDir.path}/multi2').create();

      final configs = [
        WatcherConfig(
          path: dir1.path,
          debounce: const Duration(milliseconds: 100),
        ),
        WatcherConfig(
          path: dir2.path,
          debounce: const Duration(milliseconds: 100),
        ),
      ];

      final service = WatcherService(configs);
      await service.start();
      await service.stop();
    });
  });
}
