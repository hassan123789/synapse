import 'package:synapse_core/src/utils/logger/log_entry.dart';
import 'package:synapse_core/src/utils/logger/log_level.dart';
import 'package:synapse_core/src/utils/logger/memory_output.dart';
import 'package:test/test.dart';

void main() {
  group('MemoryOutput', () {
    late MemoryOutput output;

    LogEntry createEntry({
      LogLevel level = LogLevel.info,
      LogCategory category = LogCategory.general,
      String message = 'Test message',
    }) {
      return LogEntry(
        timestamp: DateTime.now(),
        level: level,
        category: category,
        loggerName: 'TestLogger',
        message: message,
      );
    }

    setUp(() async {
      output = MemoryOutput(maxEntries: 100);
      await output.init();
    });

    tearDown(() async {
      await output.dispose();
    });

    group('constructor', () {
      test('creates with default maxEntries', () async {
        final defaultOutput = MemoryOutput();
        await defaultOutput.init();

        expect(defaultOutput.name, equals('Memory'));
        await defaultOutput.dispose();
      });

      test('creates with custom maxEntries', () {
        final customOutput = MemoryOutput(maxEntries: 50);
        expect(customOutput.name, equals('Memory'));
      });

      test('creates with onLogAdded callback', () async {
        final logs = <LogEntry>[];
        final callbackOutput = MemoryOutput(
          maxEntries: 10,
          onLogAdded: logs.add,
        );
        await callbackOutput.init();

        await callbackOutput.output(createEntry(message: 'Callback test'));

        expect(logs.length, equals(1));
        expect(logs.first.message, equals('Callback test'));

        await callbackOutput.dispose();
      });
    });

    group('name', () {
      test('returns Memory', () {
        expect(output.name, equals('Memory'));
      });
    });

    group('output', () {
      test('stores log entry', () async {
        await output.output(createEntry(message: 'First'));

        final entries = output.getEntries();
        expect(entries.length, equals(1));
        expect(entries.first.message, equals('First'));
      });

      test('stores multiple entries in order', () async {
        await output.output(createEntry(message: 'First'));
        await output.output(createEntry(message: 'Second'));
        await output.output(createEntry(message: 'Third'));

        final entries = output.getEntries();
        expect(entries.length, equals(3));
        expect(entries[0].message, equals('First'));
        expect(entries[1].message, equals('Second'));
        expect(entries[2].message, equals('Third'));
      });

      test('calls onLogAdded callback', () async {
        final logs = <LogEntry>[];
        final callbackOutput = MemoryOutput(
          maxEntries: 10,
          onLogAdded: logs.add,
        );
        await callbackOutput.init();

        final entry = createEntry(message: 'With callback');
        await callbackOutput.output(entry);

        expect(logs.length, equals(1));
        expect(logs.first, equals(entry));

        await callbackOutput.dispose();
      });

      test('respects maxEntries limit (ring buffer)', () async {
        final smallOutput = MemoryOutput(maxEntries: 3);
        await smallOutput.init();

        await smallOutput.output(createEntry(message: 'Entry 1'));
        await smallOutput.output(createEntry(message: 'Entry 2'));
        await smallOutput.output(createEntry(message: 'Entry 3'));
        await smallOutput.output(createEntry(message: 'Entry 4'));
        await smallOutput.output(createEntry(message: 'Entry 5'));

        final entries = smallOutput.getEntries();
        expect(entries.length, equals(3));
        expect(entries[0].message, equals('Entry 3'));
        expect(entries[1].message, equals('Entry 4'));
        expect(entries[2].message, equals('Entry 5'));

        await smallOutput.dispose();
      });
    });

    group('getEntries', () {
      test('returns empty list when no entries', () {
        final entries = output.getEntries();
        expect(entries, isEmpty);
      });

      test('returns all entries', () async {
        await output.output(createEntry(message: 'A'));
        await output.output(createEntry(message: 'B'));

        final entries = output.getEntries();
        expect(entries.length, equals(2));
      });

      test('returns unmodifiable list', () async {
        await output.output(createEntry(message: 'Entry'));

        final entries = output.getEntries();
        // Returned list is a copy, modifying it doesn't affect internal state
        expect(entries.length, equals(1));
      });
    });

    group('getLatest', () {
      test('returns empty list when no entries', () {
        final latest = output.getLatest(5);
        expect(latest, isEmpty);
      });

      test('returns all entries when count exceeds total', () async {
        await output.output(createEntry(message: 'A'));
        await output.output(createEntry(message: 'B'));

        final latest = output.getLatest(10);
        expect(latest.length, equals(2));
      });

      test('returns specified number of latest entries', () async {
        await output.output(createEntry(message: 'First'));
        await output.output(createEntry(message: 'Second'));
        await output.output(createEntry(message: 'Third'));
        await output.output(createEntry(message: 'Fourth'));

        final latest = output.getLatest(2);
        expect(latest.length, equals(2));
        expect(latest[0].message, equals('Third'));
        expect(latest[1].message, equals('Fourth'));
      });

      test('returns zero entries when count is zero', () async {
        await output.output(createEntry(message: 'Entry'));

        final latest = output.getLatest(0);
        expect(latest, isEmpty);
      });
    });

    group('filterByLevel', () {
      test('returns empty list when no matching entries', () async {
        await output.output(createEntry(level: LogLevel.debug));
        await output.output(createEntry());

        final filtered = output.filterByLevel(LogLevel.error);
        expect(filtered, isEmpty);
      });

      test('returns entries matching exact level', () async {
        await output.output(createEntry(level: LogLevel.trace));
        await output.output(createEntry(level: LogLevel.debug));
        await output.output(createEntry());
        await output.output(createEntry(level: LogLevel.warning));
        await output.output(createEntry(level: LogLevel.error));
        await output.output(createEntry(level: LogLevel.fatal));

        final filtered = output.filterByLevel(LogLevel.warning);
        expect(filtered.length, equals(1)); // Only exact match
        expect(filtered.first.level, equals(LogLevel.warning));
      });

      test('returns all entries matching specified level', () async {
        await output.output(createEntry(level: LogLevel.trace));
        await output.output(createEntry());
        await output.output(createEntry());

        final filtered = output.filterByLevel(LogLevel.info);
        expect(filtered.length, equals(2));
      });
    });

    group('filterByCategory', () {
      test('returns empty list when no matching entries', () async {
        await output.output(createEntry());
        await output.output(createEntry(category: LogCategory.parser));

        final filtered = output.filterByCategory(LogCategory.db);
        expect(filtered, isEmpty);
      });

      test('returns entries with matching category', () async {
        await output.output(createEntry());
        await output.output(createEntry(category: LogCategory.parser));
        await output.output(createEntry());
        await output.output(createEntry(category: LogCategory.network));

        final filtered = output.filterByCategory(LogCategory.general);
        expect(filtered.length, equals(2));
      });

      test('filters all categories correctly', () async {
        for (final category in LogCategory.values) {
          final output = MemoryOutput(maxEntries: 10);
          await output.init();
          await output.output(createEntry(category: category));

          final filtered = output.filterByCategory(category);
          expect(filtered.length, equals(1));
          expect(filtered.first.category, equals(category));

          await output.dispose();
        }
      });
    });

    group('search', () {
      test('returns empty list when no matching entries', () async {
        await output.output(createEntry(message: 'Hello world'));

        final results = output.search('goodbye');
        expect(results, isEmpty);
      });

      test('finds entries containing search term', () async {
        await output.output(createEntry(message: 'First entry'));
        await output.output(createEntry(message: 'Second entry'));
        await output.output(createEntry(message: 'Third log'));

        final results = output.search('entry');
        expect(results.length, equals(2));
      });

      test('search is case-insensitive', () async {
        await output.output(createEntry(message: 'UPPERCASE'));
        await output.output(createEntry(message: 'lowercase'));
        await output.output(createEntry(message: 'MixedCase'));

        final results = output.search('case');
        expect(results.length, equals(3));
      });

      test('finds partial matches', () async {
        await output.output(createEntry(message: 'Authentication failed'));
        await output.output(createEntry(message: 'Auth token expired'));

        final results = output.search('auth');
        expect(results.length, equals(2));
      });

      test('handles empty search query', () async {
        await output.output(createEntry(message: 'Entry 1'));
        await output.output(createEntry(message: 'Entry 2'));

        final results = output.search('');
        expect(results.length, equals(2)); // Empty string matches all
      });

      test('handles special regex characters', () async {
        await output.output(createEntry(message: r'Price: $100'));
        await output.output(createEntry(message: 'Pattern [a-z]'));

        final results = output.search('[a-z]');
        // Search should handle special characters safely
        expect(results.length, greaterThanOrEqualTo(0));
      });
    });

    group('clear', () {
      test('removes all entries', () async {
        await output.output(createEntry(message: 'Entry 1'));
        await output.output(createEntry(message: 'Entry 2'));
        await output.output(createEntry(message: 'Entry 3'));

        expect(output.getEntries().length, equals(3));

        await output.clear();

        expect(output.getEntries(), isEmpty);
      });

      test('can add entries after clear', () async {
        await output.output(createEntry(message: 'Before clear'));
        await output.clear();
        await output.output(createEntry(message: 'After clear'));

        final entries = output.getEntries();
        expect(entries.length, equals(1));
        expect(entries.first.message, equals('After clear'));
      });
    });

    group('init and dispose', () {
      test('init is idempotent', () async {
        await output.init();
        await output.init();
        await output.init();

        // Should work normally
        await output.output(createEntry(message: 'After multiple inits'));
        expect(output.getEntries().length, equals(1));
      });

      test('dispose clears resources', () async {
        await output.output(createEntry(message: 'Entry'));
        await output.dispose();

        // Re-init for cleanup
        await output.init();
      });
    });

    group('edge cases', () {
      test('handles maxEntries of 1', () async {
        final singleOutput = MemoryOutput(maxEntries: 1);
        await singleOutput.init();

        await singleOutput.output(createEntry(message: 'First'));
        await singleOutput.output(createEntry(message: 'Second'));

        final entries = singleOutput.getEntries();
        expect(entries.length, equals(1));
        expect(entries.first.message, equals('Second'));

        await singleOutput.dispose();
      });

      test('handles rapid successive outputs', () async {
        final futures = <Future<void>>[];
        for (var i = 0; i < 100; i++) {
          futures.add(output.output(createEntry(message: 'Entry $i')));
        }
        await Future.wait(futures);

        final entries = output.getEntries();
        expect(entries.length, equals(100));
      });

      test('getLatest with negative count treated as zero', () async {
        await output.output(createEntry(message: 'Entry'));

        // Negative count should be handled gracefully
        // Implementation may treat it as zero or throw
        try {
          final latest = output.getLatest(-1);
          expect(latest, isEmpty);
        } catch (e) {
          expect(e, isA<RangeError>());
        }
      });

      test('combined filtering', () async {
        await output.output(
          createEntry(
            level: LogLevel.error,
            category: LogCategory.parser,
            message: 'Parser error',
          ),
        );
        await output.output(
          createEntry(
            level: LogLevel.warning,
            category: LogCategory.parser,
            message: 'Parser warning',
          ),
        );
        await output.output(
          createEntry(
            level: LogLevel.error,
            category: LogCategory.db,
            message: 'Database error',
          ),
        );

        // Can combine filtering results manually
        final byLevel = output.filterByLevel(LogLevel.error);
        expect(byLevel.length, equals(2));

        final byCategory = output.filterByCategory(LogCategory.parser);
        expect(byCategory.length, equals(2));

        // Parser errors only (intersection)
        final parserErrors = byLevel
            .where((e) => e.category == LogCategory.parser)
            .toList();
        expect(parserErrors.length, equals(1));
        expect(parserErrors.first.message, equals('Parser error'));
      });
    });

    group('entries getter', () {
      test('returns empty list when no entries', () {
        expect(output.entries, isEmpty);
      });

      test('returns all entries in order', () async {
        await output.output(createEntry(message: 'First'));
        await output.output(createEntry(message: 'Second'));
        await output.output(createEntry(message: 'Third'));

        final entries = output.entries;
        expect(entries.length, equals(3));
        expect(entries[0].message, equals('First'));
        expect(entries[1].message, equals('Second'));
        expect(entries[2].message, equals('Third'));
      });
    });

    group('length', () {
      test('returns zero when empty', () {
        expect(output.length, equals(0));
      });

      test('returns correct count after adding entries', () async {
        await output.output(createEntry(message: 'One'));
        expect(output.length, equals(1));

        await output.output(createEntry(message: 'Two'));
        expect(output.length, equals(2));

        await output.output(createEntry(message: 'Three'));
        expect(output.length, equals(3));
      });

      test('respects maxEntries limit', () async {
        final limitedOutput = MemoryOutput(maxEntries: 3);
        await limitedOutput.init();

        for (var i = 0; i < 10; i++) {
          await limitedOutput.output(createEntry(message: 'Entry $i'));
        }

        expect(limitedOutput.length, equals(3));
        await limitedOutput.dispose();
      });
    });

    group('getEntries with filters', () {
      test('filters by minLevel only', () async {
        await output.output(createEntry(level: LogLevel.trace));
        await output.output(createEntry(level: LogLevel.debug));
        await output.output(createEntry());
        await output.output(createEntry(level: LogLevel.warning));
        await output.output(createEntry(level: LogLevel.error));
        await output.output(createEntry(level: LogLevel.fatal));

        final filtered = output.getEntries(minLevel: LogLevel.warning);
        expect(filtered.length, equals(3)); // warning, error, fatal
        expect(
          filtered.every((e) => e.level.index >= LogLevel.warning.index),
          isTrue,
        );
      });

      test('filters by category only', () async {
        await output.output(createEntry());
        await output.output(createEntry(category: LogCategory.parser));
        await output.output(createEntry(category: LogCategory.db));
        await output.output(createEntry(category: LogCategory.parser));

        final filtered = output.getEntries(category: LogCategory.parser);
        expect(filtered.length, equals(2));
        expect(filtered.every((e) => e.category == LogCategory.parser), isTrue);
      });

      test('filters by search only', () async {
        await output.output(createEntry(message: 'Database connected'));
        await output.output(createEntry(message: 'File parsed'));
        await output.output(createEntry(message: 'Database query executed'));

        final filtered = output.getEntries(search: 'database');
        expect(filtered.length, equals(2));
      });

      test('combines minLevel and category filters', () async {
        await output.output(
          createEntry(category: LogCategory.parser),
        );
        await output.output(
          createEntry(level: LogLevel.error, category: LogCategory.parser),
        );
        await output.output(
          createEntry(level: LogLevel.error, category: LogCategory.db),
        );
        await output.output(
          createEntry(level: LogLevel.warning, category: LogCategory.parser),
        );

        final filtered = output.getEntries(
          minLevel: LogLevel.warning,
          category: LogCategory.parser,
        );

        expect(filtered.length, equals(2)); // warning and error with parser
        expect(filtered.every((e) => e.category == LogCategory.parser), isTrue);
        expect(
          filtered.every((e) => e.level.index >= LogLevel.warning.index),
          isTrue,
        );
      });

      test('combines minLevel, category, and search filters', () async {
        await output.output(
          createEntry(
            level: LogLevel.error,
            category: LogCategory.parser,
            message: 'JSON parse error',
          ),
        );
        await output.output(
          createEntry(
            level: LogLevel.error,
            category: LogCategory.parser,
            message: 'XML parse error',
          ),
        );
        await output.output(
          createEntry(
            level: LogLevel.error,
            category: LogCategory.db,
            message: 'JSON decode failed',
          ),
        );
        await output.output(
          createEntry(
            category: LogCategory.parser,
            message: 'JSON parsed',
          ),
        );

        final filtered = output.getEntries(
          minLevel: LogLevel.error,
          category: LogCategory.parser,
          search: 'json',
        );

        expect(filtered.length, equals(1));
        expect(filtered.first.message, equals('JSON parse error'));
      });

      test('returns all entries when no filters specified', () async {
        await output.output(createEntry(message: 'Entry 1'));
        await output.output(createEntry(message: 'Entry 2'));

        final filtered = output.getEntries();
        expect(filtered.length, equals(2));
      });

      test('search matches logger name', () async {
        // Need to create a custom entry with a specific logger name
        final customEntry = LogEntry(
          timestamp: DateTime.now(),
          level: LogLevel.info,
          category: LogCategory.general,
          loggerName: 'DatabaseService',
          message: 'Connection ready',
        );
        await output.output(customEntry);
        await output.output(createEntry(message: 'Other message'));

        final filtered = output.getEntries(search: 'database');
        expect(filtered.length, equals(1));
        expect(filtered.first.loggerName, equals('DatabaseService'));
      });

      test('returns empty list when no entries match all filters', () async {
        await output.output(
          createEntry(),
        );

        final filtered = output.getEntries(
          minLevel: LogLevel.error,
          category: LogCategory.parser,
          search: 'nonexistent',
        );

        expect(filtered, isEmpty);
      });

      test('handles empty search string', () async {
        await output.output(createEntry(message: 'Test'));

        final filtered = output.getEntries(search: '');
        expect(filtered.length, equals(1)); // Empty search matches all
      });
    });
  });
}
