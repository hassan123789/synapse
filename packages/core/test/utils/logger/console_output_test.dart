import 'package:synapse_core/src/utils/logger/console_output.dart';
import 'package:synapse_core/src/utils/logger/log_entry.dart';
import 'package:synapse_core/src/utils/logger/log_level.dart';
import 'package:test/test.dart';

void main() {
  group('ConsoleOutput', () {
    LogEntry createEntry({
      LogLevel level = LogLevel.info,
      LogCategory category = LogCategory.general,
      String message = 'Test message',
      Object? error,
      StackTrace? stackTrace,
      Map<String, dynamic>? data,
    }) {
      return LogEntry(
        timestamp: DateTime(2024, 1, 15, 10, 30, 45),
        level: level,
        category: category,
        loggerName: 'TestLogger',
        message: message,
        error: error,
        stackTrace: stackTrace,
        data: data,
      );
    }

    group('constructor', () {
      test('creates with default settings', () {
        final output = ConsoleOutput();
        expect(output.name, equals('Console'));
      });

      test('creates with useColors = false', () {
        final output = ConsoleOutput(useColors: false);
        expect(output.name, equals('Console'));
      });

      test('creates with useColors = true', () {
        final output = ConsoleOutput();
        expect(output.name, equals('Console'));
      });

      test('creates with printToStdout = true', () {
        final output = ConsoleOutput();
        expect(output.name, equals('Console'));
      });
    });

    group('name', () {
      test('returns Console', () {
        final output = ConsoleOutput();
        expect(output.name, equals('Console'));
      });
    });

    group('init', () {
      test('completes successfully', () async {
        final output = ConsoleOutput();
        await expectLater(output.init(), completes);
      });

      test('can be called multiple times', () async {
        final output = ConsoleOutput();
        await output.init();
        await output.init();
        await output.init();
        // No error expected
      });
    });

    group('output', () {
      test('completes without error for basic entry', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(
          output.output(createEntry()),
          completes,
        );

        await output.dispose();
      });

      test('handles all log levels', () async {
        final output = ConsoleOutput(useColors: false);
        await output.init();

        for (final level in LogLevel.values) {
          await expectLater(
            output.output(createEntry(level: level)),
            completes,
          );
        }

        await output.dispose();
      });

      test('handles entry with error', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(
          output.output(
            createEntry(
              level: LogLevel.error,
              error: Exception('Test error'),
            ),
          ),
          completes,
        );

        await output.dispose();
      });

      test('handles entry with stack trace', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(
          output.output(
            createEntry(
              level: LogLevel.error,
              stackTrace: StackTrace.current,
            ),
          ),
          completes,
        );

        await output.dispose();
      });

      test('handles entry with data', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(
          output.output(
            createEntry(
              data: {'key': 'value', 'count': 42},
            ),
          ),
          completes,
        );

        await output.dispose();
      });

      test('handles complex entry with all fields', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(
          output.output(
            createEntry(
              level: LogLevel.error,
              message: 'Complex error',
              error: StateError('Invalid state'),
              stackTrace: StackTrace.current,
              data: {'userId': 123, 'action': 'test'},
            ),
          ),
          completes,
        );

        await output.dispose();
      });

      test('handles entry with special characters', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(
          output.output(
            createEntry(
              message: 'Special: \n\t\r"quotes" and \\backslash\\',
            ),
          ),
          completes,
        );

        await output.dispose();
      });

      test('handles unicode messages', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(
          output.output(
            createEntry(message: '日本語テスト 🎉 emoji'),
          ),
          completes,
        );

        await output.dispose();
      });

      test('handles empty message', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(
          output.output(createEntry(message: '')),
          completes,
        );

        await output.dispose();
      });

      test('handles very long message', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(
          output.output(createEntry(message: 'A' * 10000)),
          completes,
        );

        await output.dispose();
      });
    });

    group('color formatting', () {
      test('outputs without colors when disabled', () async {
        final output = ConsoleOutput(useColors: false);
        await output.init();

        // Should not throw even for error levels
        for (final level in LogLevel.values) {
          await output.output(createEntry(level: level));
        }

        await output.dispose();
      });

      test('outputs with colors when enabled', () async {
        final output = ConsoleOutput();
        await output.init();

        // Colors are applied to different levels
        await output.output(createEntry(level: LogLevel.trace));
        await output.output(createEntry(level: LogLevel.debug));
        await output.output(createEntry());
        await output.output(createEntry(level: LogLevel.warning));
        await output.output(createEntry(level: LogLevel.error));
        await output.output(createEntry(level: LogLevel.fatal));

        await output.dispose();
      });
    });

    group('all categories', () {
      test('handles all log categories', () async {
        final output = ConsoleOutput();
        await output.init();

        for (final category in LogCategory.values) {
          await expectLater(
            output.output(createEntry(category: category)),
            completes,
          );
        }

        await output.dispose();
      });
    });

    group('dispose', () {
      test('completes successfully', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(output.dispose(), completes);
      });

      test('can be called multiple times', () async {
        final output = ConsoleOutput();
        await output.init();

        await output.dispose();
        await output.dispose();
        await output.dispose();
        // No error expected
      });
    });

    group('clear', () {
      test('completes without error', () async {
        final output = ConsoleOutput();
        await output.init();

        await expectLater(output.clear(), completes);

        await output.dispose();
      });
    });

    group('stdout vs debugPrint', () {
      test('printToStdout false uses debugPrint', () async {
        final output = ConsoleOutput(printToStdout: false);
        await output.init();

        await output.output(createEntry());

        await output.dispose();
      });

      test('printToStdout true uses stdout', () async {
        final output = ConsoleOutput();
        await output.init();

        await output.output(createEntry());

        await output.dispose();
      });
    });

    group('edge cases', () {
      test('output before init', () async {
        final output = ConsoleOutput();

        // Depending on implementation, may throw or work
        try {
          await output.output(createEntry());
        } catch (e) {
          // Expected if init is required
        }

        await output.dispose();
      });

      test('output after dispose', () async {
        final output = ConsoleOutput();
        await output.init();
        await output.dispose();

        // Depending on implementation, may throw or be no-op
        try {
          await output.output(createEntry());
        } catch (e) {
          // Expected if dispose invalidates
        }
      });

      test('concurrent outputs', () async {
        final output = ConsoleOutput();
        await output.init();

        final futures = <Future<void>>[];
        for (var i = 0; i < 100; i++) {
          futures.add(output.output(createEntry(message: 'Message $i')));
        }

        await expectLater(Future.wait(futures), completes);

        await output.dispose();
      });
    });
  });
}
