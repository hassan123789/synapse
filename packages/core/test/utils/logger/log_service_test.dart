import 'dart:async';

import 'package:synapse_core/src/utils/logger/log_entry.dart';
import 'package:synapse_core/src/utils/logger/log_level.dart';
import 'package:synapse_core/src/utils/logger/log_output.dart';
import 'package:synapse_core/src/utils/logger/log_service.dart';
import 'package:synapse_core/src/utils/logger/memory_output.dart';
import 'package:test/test.dart';

/// Mock output for testing
class MockOutput implements LogOutput {
  final List<LogEntry> entries = [];
  bool initialized = false;
  bool disposed = false;
  bool cleared = false;

  @override
  String get name => 'Mock';

  @override
  Future<void> init() async {
    initialized = true;
  }

  @override
  Future<void> output(LogEntry entry) async {
    entries.add(entry);
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }

  @override
  Future<void> clear() async {
    entries.clear();
    cleared = true;
  }
}

/// Mock output that throws on output
class ThrowingOutput implements LogOutput {
  @override
  String get name => 'Throwing';

  @override
  Future<void> init() async {}

  @override
  Future<void> output(LogEntry entry) async {
    throw Exception('Output error');
  }

  @override
  Future<void> dispose() async {}

  @override
  Future<void> clear() async {}
}

void main() {
  group('LogService', () {
    setUp(LogService.reset);

    tearDown(LogService.reset);

    group('singleton', () {
      test('returns same instance', () {
        final instance1 = LogService.instance;
        final instance2 = LogService.instance;

        expect(identical(instance1, instance2), isTrue);
      });

      test('reset creates new instance', () async {
        final instance1 = LogService.instance;
        await instance1.init();

        LogService.reset();

        final instance2 = LogService.instance;
        expect(identical(instance1, instance2), isFalse);
      });
    });

    group('init', () {
      test('initializes with default outputs', () async {
        final service = LogService.instance;
        await service.init();

        expect(service.outputs.isNotEmpty, isTrue);
        expect(service.memoryOutput, isNotNull);
      });

      test('initializes with custom outputs', () async {
        final mockOutput = MockOutput();
        final service = LogService.instance;

        await service.init(outputs: [mockOutput]);

        expect(service.outputs.length, equals(1));
        expect(mockOutput.initialized, isTrue);
      });

      test('init is idempotent', () async {
        final mockOutput = MockOutput();
        final service = LogService.instance;

        await service.init(outputs: [mockOutput]);
        await service.init(outputs: [MockOutput()]); // Second call ignored

        // Still only first output
        expect(service.outputs.length, equals(1));
      });

      test('sets minimum log level', () async {
        final service = LogService.instance;
        await service.init(minLevel: LogLevel.warning);

        expect(service.minLevel, equals(LogLevel.warning));
      });

      test('defaults to debug level', () async {
        final service = LogService.instance;
        await service.init(outputs: [MockOutput()]);

        expect(service.minLevel, equals(LogLevel.debug));
      });
    });

    group('log', () {
      test('logs to all outputs', () async {
        final output1 = MockOutput();
        final output2 = MockOutput();
        final service = LogService.instance;

        await service.init(outputs: [output1, output2]);

        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.info,
            category: LogCategory.general,
            loggerName: 'Test',
            message: 'Test message',
          ),
        );

        // Wait for async processing
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(output1.entries.length, equals(1));
        expect(output2.entries.length, equals(1));
      });

      test('respects minimum log level', () async {
        final mockOutput = MockOutput();
        final service = LogService.instance;

        await service.init(minLevel: LogLevel.warning, outputs: [mockOutput]);

        // Debug should be filtered
        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.debug,
            category: LogCategory.general,
            loggerName: 'Test',
            message: 'Debug message',
          ),
        );

        // Warning should pass
        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.warning,
            category: LogCategory.general,
            loggerName: 'Test',
            message: 'Warning message',
          ),
        );

        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(mockOutput.entries.length, equals(1));
        expect(mockOutput.entries.first.level, equals(LogLevel.warning));
      });

      test('handles output errors gracefully', () async {
        final throwingOutput = ThrowingOutput();
        final mockOutput = MockOutput();
        final service = LogService.instance;

        await service.init(outputs: [throwingOutput, mockOutput]);

        // Should not throw
        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.info,
            category: LogCategory.general,
            loggerName: 'Test',
            message: 'Test',
          ),
        );

        await Future<void>.delayed(const Duration(milliseconds: 50));

        // Second output should still receive the log
        expect(mockOutput.entries.length, equals(1));
      });
    });

    group('category levels', () {
      test('setCategoryLevel overrides minimum level', () async {
        final mockOutput = MockOutput();
        final service = LogService.instance;

        await service.init(minLevel: LogLevel.warning, outputs: [mockOutput]);

        // Set parser to debug level
        service.setCategoryLevel(LogCategory.parser, LogLevel.debug);

        // Debug for parser should pass
        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.debug,
            category: LogCategory.parser,
            loggerName: 'Test',
            message: 'Parser debug',
          ),
        );

        // Debug for general should be filtered
        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.debug,
            category: LogCategory.general,
            loggerName: 'Test',
            message: 'General debug',
          ),
        );

        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(mockOutput.entries.length, equals(1));
        expect(mockOutput.entries.first.category, equals(LogCategory.parser));
      });
    });

    group('addOutput', () {
      test('adds and initializes new output', () async {
        final service = LogService.instance;
        await service.init(outputs: [MockOutput()]);

        final newOutput = MockOutput();
        await service.addOutput(newOutput);

        expect(newOutput.initialized, isTrue);
        expect(service.outputs.length, equals(2));
      });

      test('new output receives logs', () async {
        final service = LogService.instance;
        await service.init(outputs: [MockOutput()]);

        final newOutput = MockOutput();
        await service.addOutput(newOutput);

        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.info,
            category: LogCategory.general,
            loggerName: 'Test',
            message: 'Test',
          ),
        );

        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(newOutput.entries.length, equals(1));
      });
    });

    group('memoryOutput', () {
      test('returns MemoryOutput when present', () async {
        final service = LogService.instance;
        await service.init(); // Uses default outputs including MemoryOutput

        expect(service.memoryOutput, isNotNull);
        expect(service.memoryOutput, isA<MemoryOutput>());
      });

      test('returns null when no MemoryOutput', () async {
        final service = LogService.instance;
        await service.init(outputs: [MockOutput()]);

        expect(service.memoryOutput, isNull);
      });
    });

    group('outputs', () {
      test('returns unmodifiable list', () async {
        final service = LogService.instance;
        await service.init(outputs: [MockOutput()]);

        final outputs = service.outputs;
        expect(() => (outputs as List).add(MockOutput()), throwsA(anything));
      });
    });

    group('clearAll', () {
      test('clears all outputs', () async {
        final output1 = MockOutput();
        final output2 = MockOutput();
        final service = LogService.instance;

        await service.init(outputs: [output1, output2]);

        // Add some logs
        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.info,
            category: LogCategory.general,
            loggerName: 'Test',
            message: 'Test',
          ),
        );

        await Future<void>.delayed(const Duration(milliseconds: 50));

        await service.clearAll();

        expect(output1.cleared, isTrue);
        expect(output2.cleared, isTrue);
      });
    });

    group('dispose', () {
      test('disposes all outputs', () async {
        final output1 = MockOutput();
        final output2 = MockOutput();
        final service = LogService.instance;

        await service.init(outputs: [output1, output2]);
        await service.dispose();

        expect(output1.disposed, isTrue);
        expect(output2.disposed, isTrue);
      });

      test('clears outputs list', () async {
        final service = LogService.instance;
        await service.init(outputs: [MockOutput()]);
        await service.dispose();

        expect(service.outputs, isEmpty);
      });

      test('allows re-initialization after dispose', () async {
        LogService.reset();

        final service = LogService.instance;
        await service.init(outputs: [MockOutput()]);
        await service.dispose();

        LogService.reset();
        final newService = LogService.instance;
        await newService.init(outputs: [MockOutput(), MockOutput()]);

        expect(newService.outputs.length, equals(2));
      });
    });

    group('integration', () {
      test('full log workflow', () async {
        final mockOutput = MockOutput();
        final memoryOutput = MemoryOutput(maxEntries: 100);
        final service = LogService.instance;

        await service.init(
          outputs: [mockOutput, memoryOutput],
        );

        // Log different levels
        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.trace,
            category: LogCategory.general,
            loggerName: 'Test',
            message: 'Trace (filtered)',
          ),
        );

        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.debug,
            category: LogCategory.general,
            loggerName: 'Test',
            message: 'Debug',
          ),
        );

        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.info,
            category: LogCategory.parser,
            loggerName: 'Parser',
            message: 'Info',
          ),
        );

        service.log(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.error,
            category: LogCategory.db,
            loggerName: 'DB',
            message: 'Error',
            error: Exception('DB error'),
          ),
        );

        await Future<void>.delayed(const Duration(milliseconds: 100));

        // Trace should be filtered out
        expect(mockOutput.entries.length, equals(3));
        expect(memoryOutput.getEntries().length, equals(3));

        // Verify filtering works on memory output
        final errors = memoryOutput.filterByLevel(LogLevel.error);
        expect(errors.length, equals(1));

        final parserLogs = memoryOutput.filterByCategory(LogCategory.parser);
        expect(parserLogs.length, equals(1));

        await service.dispose();
      });
    });
  });
}
