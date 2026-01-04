import 'package:synapse_core/src/utils/logger/log_entry.dart';
import 'package:synapse_core/src/utils/logger/log_level.dart';
import 'package:test/test.dart';

void main() {
  group('LogEntry', () {
    final baseTimestamp = DateTime(2024, 1, 15, 10, 30, 45, 123);

    LogEntry createEntry({
      DateTime? timestamp,
      LogLevel level = LogLevel.info,
      LogCategory category = LogCategory.general,
      String loggerName = 'TestLogger',
      String message = 'Test message',
      Object? error,
      StackTrace? stackTrace,
      Map<String, dynamic>? data,
    }) {
      return LogEntry(
        timestamp: timestamp ?? baseTimestamp,
        level: level,
        category: category,
        loggerName: loggerName,
        message: message,
        error: error,
        stackTrace: stackTrace,
        data: data,
      );
    }

    group('constructor', () {
      test('creates entry with all fields', () {
        final error = Exception('Test error');
        final stackTrace = StackTrace.current;
        final data = {'key': 'value', 'count': 42};

        final entry = LogEntry(
          timestamp: baseTimestamp,
          level: LogLevel.error,
          category: LogCategory.parser,
          loggerName: 'ParserTest',
          message: 'Parser failed',
          error: error,
          stackTrace: stackTrace,
          data: data,
        );

        expect(entry.timestamp, equals(baseTimestamp));
        expect(entry.level, equals(LogLevel.error));
        expect(entry.category, equals(LogCategory.parser));
        expect(entry.loggerName, equals('ParserTest'));
        expect(entry.message, equals('Parser failed'));
        expect(entry.error, equals(error));
        expect(entry.stackTrace, equals(stackTrace));
        expect(entry.data, equals(data));
      });

      test('creates entry with minimal fields', () {
        final entry = createEntry();

        expect(entry.timestamp, equals(baseTimestamp));
        expect(entry.level, equals(LogLevel.info));
        expect(entry.category, equals(LogCategory.general));
        expect(entry.loggerName, equals('TestLogger'));
        expect(entry.message, equals('Test message'));
        expect(entry.error, isNull);
        expect(entry.stackTrace, isNull);
        expect(entry.data, isNull);
      });
    });

    group('toConsoleString', () {
      test('formats basic log entry', () {
        final entry = createEntry(
          message: 'Basic message',
        );

        final result = entry.toConsoleString();

        expect(result, contains('ℹ️'));
        expect(result, contains('[GENERAL/TestLogger]'));
        expect(result, contains('Basic message'));
        expect(result, contains('10:30:45.123'));
      });

      test('includes error when present', () {
        final entry = createEntry(
          level: LogLevel.error,
          message: 'Error occurred',
          error: Exception('Specific error'),
        );

        final result = entry.toConsoleString();

        expect(result, contains('❌'));
        expect(result, contains('Error occurred'));
        expect(result, contains('Exception: Specific error'));
      });

      test('includes stack trace when present', () {
        final entry = createEntry(
          level: LogLevel.error,
          message: 'Stack trace test',
          stackTrace: StackTrace.fromString('at line 42'),
        );

        final result = entry.toConsoleString();

        expect(result, contains('at line 42'));
      });

      test('includes data when present', () {
        final entry = createEntry(
          message: 'With data',
          data: {'userId': 123, 'action': 'save'},
        );

        final result = entry.toConsoleString();

        expect(result, contains('userId'));
        expect(result, contains('123'));
        expect(result, contains('action'));
        expect(result, contains('save'));
      });

      test('formats all log levels with correct emoji', () {
        final levelEmojis = {
          LogLevel.trace: '🔬',
          LogLevel.debug: '🐛',
          LogLevel.info: 'ℹ️',
          LogLevel.warning: '⚠️',
          LogLevel.error: '❌',
          LogLevel.fatal: '💀',
        };

        for (final level in LogLevel.values) {
          final entry = createEntry(level: level);
          final result = entry.toConsoleString();
          expect(result, contains(levelEmojis[level]));
        }
      });

      test('formats all categories correctly', () {
        for (final category in LogCategory.values) {
          final entry = createEntry(category: category);
          final result = entry.toConsoleString();
          // Category label should appear
          expect(result, contains(category.label));
        }
      });
    });

    group('toFileString', () {
      test('formats basic log entry for file', () {
        final entry = createEntry(
          level: LogLevel.warning,
          message: 'File log message',
        );

        final result = entry.toFileString();

        expect(result, contains('WARN'));
        expect(result, contains('TestLogger'));
        expect(result, contains('File log message'));
        expect(result, contains('2024-01-15'));
      });

      test('includes full timestamp', () {
        final entry = createEntry();

        final result = entry.toFileString();

        expect(result, contains('2024-01-15'));
        expect(result, contains('10:30:45'));
      });

      test('includes category label', () {
        final entry = createEntry(category: LogCategory.db);

        final result = entry.toFileString();

        expect(result, contains('DB'));
      });

      test('handles error', () {
        final entry = createEntry(
          level: LogLevel.error,
          error: StateError('Invalid state'),
        );

        final result = entry.toFileString();

        expect(result, contains('Bad state: Invalid state'));
      });

      test('handles data', () {
        final entry = createEntry(
          data: {'filename': 'test.json', 'size': 1024},
        );

        final result = entry.toFileString();

        expect(result, contains('filename'));
        expect(result, contains('test.json'));
      });
    });

    group('toJson', () {
      test('serializes all fields', () {
        final entry = createEntry(
          category: LogCategory.network,
          message: 'JSON test',
        );

        final json = entry.toJson();

        expect(json['timestamp'], isA<String>());
        expect(json['level'], equals('info'));
        expect(json['category'], equals('network'));
        expect(json['logger'], equals('TestLogger'));
        expect(json['message'], equals('JSON test'));
      });

      test('includes optional fields when present', () {
        final entry = createEntry(
          error: Exception('JSON error'),
          data: {'key': 'value'},
        );

        final json = entry.toJson();

        expect(json['error'], contains('Exception: JSON error'));
        expect(json['data'], equals({'key': 'value'}));
      });

      test('excludes null optional fields', () {
        final entry = createEntry();

        final json = entry.toJson();

        expect(json.containsKey('error'), isFalse);
        expect(json.containsKey('stackTrace'), isFalse);
        expect(json.containsKey('data'), isFalse);
      });

      test('serializes stack trace as string', () {
        final stackTrace = StackTrace.fromString('frame 1\nframe 2');
        final entry = createEntry(stackTrace: stackTrace);

        final json = entry.toJson();

        expect(json['stackTrace'], contains('frame 1'));
        expect(json['stackTrace'], contains('frame 2'));
      });

      test('preserves data types in JSON', () {
        final entry = createEntry(
          data: {
            'string': 'text',
            'number': 42,
            'double': 3.14,
            'boolean': true,
            'list': [1, 2, 3],
            'nested': {'inner': 'value'},
          },
        );

        final json = entry.toJson();
        final data = json['data'] as Map<String, dynamic>;

        expect(data['string'], equals('text'));
        expect(data['number'], equals(42));
        expect(data['double'], equals(3.14));
        expect(data['boolean'], equals(true));
        expect(data['list'], equals([1, 2, 3]));
        expect(data['nested'], equals({'inner': 'value'}));
      });

      test('timestamp is ISO 8601 format', () {
        final entry = createEntry();
        final json = entry.toJson();

        final timestampStr = json['timestamp'] as String;
        final parsed = DateTime.parse(timestampStr);

        expect(parsed.year, equals(2024));
        expect(parsed.month, equals(1));
        expect(parsed.day, equals(15));
      });
    });

    group('edge cases', () {
      test('handles empty message', () {
        final entry = createEntry(message: '');

        expect(entry.toConsoleString(), isNotEmpty);
        expect(entry.toFileString(), isNotEmpty);
        expect(entry.toJson()['message'], equals(''));
      });

      test('handles very long message', () {
        final longMessage = 'A' * 10000;
        final entry = createEntry(message: longMessage);

        expect(entry.toConsoleString(), contains('AAAA'));
        expect(entry.toFileString(), contains('AAAA'));
        expect(entry.toJson()['message'], equals(longMessage));
      });

      test('handles special characters in message', () {
        final entry = createEntry(
          message: 'Line1\nLine2\tTabbed\rCarriage"Quoted"',
        );

        final json = entry.toJson();
        expect(json['message'], contains('\n'));
        expect(json['message'], contains('\t'));
      });

      test('handles unicode in message', () {
        final entry = createEntry(message: '日本語テスト 🎉 emoji');

        expect(entry.toConsoleString(), contains('日本語'));
        expect(entry.toConsoleString(), contains('🎉'));
        expect(entry.toFileString(), contains('日本語'));
        expect(entry.toJson()['message'], contains('emoji'));
      });

      test('handles null error with non-null stack trace', () {
        final entry = createEntry(
          stackTrace: StackTrace.current,
        );

        final json = entry.toJson();
        expect(json.containsKey('stackTrace'), isTrue);
        expect(json.containsKey('error'), isFalse);
      });

      test('handles complex error types', () {
        final entry = createEntry(
          error: const FormatException('Invalid format', 'source', 42),
        );

        final result = entry.toConsoleString();
        expect(result, contains('Invalid format'));
      });

      test('handles empty data map', () {
        final entry = createEntry(data: {});

        final json = entry.toJson();
        expect(json['data'], equals({}));
      });

      test('handles logger name with special characters', () {
        final entry = createEntry(
          loggerName: 'My.Logger::Special_Name',
        );

        expect(
          entry.toConsoleString(),
          contains('My.Logger::Special_Name'),
        );
      });
    });

    group('equality', () {
      test('identical entries have same output', () {
        final entry1 = createEntry();
        final entry2 = createEntry();

        expect(entry1.toConsoleString(), equals(entry2.toConsoleString()));
        expect(entry1.toFileString(), equals(entry2.toFileString()));
        expect(entry1.toJson().toString(), equals(entry2.toJson().toString()));
      });
    });
  });
}
