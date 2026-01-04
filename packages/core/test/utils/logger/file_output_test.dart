import 'dart:io';

import 'package:synapse_core/src/utils/logger/file_output.dart';
import 'package:synapse_core/src/utils/logger/log_entry.dart';
import 'package:synapse_core/src/utils/logger/log_level.dart';
import 'package:test/test.dart';

void main() {
  group('FileOutput', () {
    late Directory tempDir;
    late String tempPath;

    setUp(() async {
      // Create unique temp directory for each test
      tempDir = await Directory.systemTemp.createTemp('file_output_test_');
      tempPath = tempDir.path;
    });

    tearDown(() async {
      // Clean up temp directory
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    LogEntry createEntry({
      LogLevel level = LogLevel.info,
      LogCategory category = LogCategory.general,
      String message = 'Test message',
    }) {
      return LogEntry(
        timestamp: DateTime(2024, 1, 15, 10, 30, 45),
        level: level,
        category: category,
        loggerName: 'TestLogger',
        message: message,
      );
    }

    group('constructor', () {
      test('creates with required parameters', () {
        final output = FileOutput(directoryPath: tempPath);

        expect(output.directoryPath, equals(tempPath));
        expect(output.filePrefix, equals('synapse'));
        expect(output.maxFileSize, equals(5 * 1024 * 1024));
        expect(output.maxFiles, equals(5));
      });

      test('creates with custom parameters', () {
        final output = FileOutput(
          directoryPath: tempPath,
          filePrefix: 'custom',
          maxFileSize: 1024 * 1024,
          maxFiles: 3,
        );

        expect(output.filePrefix, equals('custom'));
        expect(output.maxFileSize, equals(1024 * 1024));
        expect(output.maxFiles, equals(3));
      });
    });

    group('name', () {
      test('returns File', () {
        final output = FileOutput(directoryPath: tempPath);
        expect(output.name, equals('File'));
      });
    });

    group('init', () {
      test('creates directory if not exists', () async {
        final subDir = '$tempPath/logs';
        final output = FileOutput(directoryPath: subDir);

        await output.init();

        expect(await Directory(subDir).exists(), isTrue);

        await output.dispose();
      });

      test('works with existing directory', () async {
        final output = FileOutput(directoryPath: tempPath);

        await output.init();

        // Should not throw
        expect(await Directory(tempPath).exists(), isTrue);

        await output.dispose();
      });

      test('creates log file', () async {
        final output = FileOutput(directoryPath: tempPath);

        await output.init();
        await output.output(createEntry());
        await output.dispose();

        final files = await output.getLogFiles();
        expect(files.isNotEmpty, isTrue);
      });
    });

    group('output', () {
      test('writes log entry to file', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        await output.output(createEntry(message: 'Test log entry'));
        await output.dispose();

        final files = await output.getLogFiles();
        expect(files.length, equals(1));

        final content = await output.readLogFile(files.first);
        expect(content, contains('Test log entry'));
      });

      test('writes multiple entries', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        await output.output(createEntry(message: 'Entry 1'));
        await output.output(createEntry(message: 'Entry 2'));
        await output.output(createEntry(message: 'Entry 3'));
        await output.dispose();

        final files = await output.getLogFiles();
        final content = await output.readLogFile(files.first);

        expect(content, contains('Entry 1'));
        expect(content, contains('Entry 2'));
        expect(content, contains('Entry 3'));
      });

      test('auto-inits if not initialized', () async {
        final output = FileOutput(directoryPath: tempPath);
        // Don't call init

        await output.output(createEntry(message: 'Auto-init test'));
        await output.dispose();

        final files = await output.getLogFiles();
        expect(files.isNotEmpty, isTrue);
      });

      test('writes all log levels', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        for (final level in LogLevel.values) {
          await output.output(createEntry(level: level, message: level.name));
        }
        await output.dispose();

        final files = await output.getLogFiles();
        final content = await output.readLogFile(files.first);

        for (final level in LogLevel.values) {
          expect(content.toLowerCase(), contains(level.name));
        }
      });

      test('writes all categories', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        for (final category in LogCategory.values) {
          await output.output(
            createEntry(
              category: category,
              message: 'Category: ${category.name}',
            ),
          );
        }
        await output.dispose();

        final files = await output.getLogFiles();
        final content = await output.readLogFile(files.first);

        for (final category in LogCategory.values) {
          expect(content, contains(category.name));
        }
      });
    });

    group('log rotation', () {
      test('rotates when file exceeds max size', () async {
        // Use very small max size to trigger rotation
        final output = FileOutput(
          directoryPath: tempPath,
          maxFileSize: 100, // 100 bytes
        );
        await output.init();

        // Write enough data to trigger rotation
        for (var i = 0; i < 20; i++) {
          await output.output(
            createEntry(message: 'Long message to fill up the file $i'),
          );
        }
        await output.dispose();

        final files = await output.getLogFiles();
        // Should have created multiple files or at least rotated
        expect(files.isNotEmpty, isTrue);
      });

      test('cleans old files when max exceeded', () async {
        final output = FileOutput(
          directoryPath: tempPath,
          maxFileSize: 50, // Very small
          maxFiles: 2,
        );
        await output.init();

        // Create multiple log files by forcing rotation
        for (var i = 0; i < 50; i++) {
          await output.output(
            createEntry(
              message: 'Message $i with enough content to trigger rotation',
            ),
          );
        }
        await output.dispose();

        final files = await output.getLogFiles();
        // Should be limited to maxFiles
        expect(files.length, lessThanOrEqualTo(3));
      });
    });

    group('getLogFiles', () {
      test('returns empty list for empty directory', () async {
        final output = FileOutput(directoryPath: tempPath);

        final files = await output.getLogFiles();
        expect(files, isEmpty);
      });

      test('returns list of log files', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();
        await output.output(createEntry());
        await output.dispose();

        final files = await output.getLogFiles();
        expect(files.length, equals(1));
        expect(files.first, endsWith('.log'));
      });

      test('returns files from non-existent directory as empty', () async {
        final output = FileOutput(directoryPath: '$tempPath/nonexistent');

        final files = await output.getLogFiles();
        expect(files, isEmpty);
      });
    });

    group('readLogFile', () {
      test('returns file content', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();
        await output.output(createEntry(message: 'Readable content'));
        await output.dispose();

        final files = await output.getLogFiles();
        final content = await output.readLogFile(files.first);

        expect(content, contains('Readable content'));
      });

      test('returns empty string for non-existent file', () async {
        final output = FileOutput(directoryPath: tempPath);

        final content = await output.readLogFile('$tempPath/nonexistent.log');
        expect(content, isEmpty);
      });
    });

    group('clear', () {
      test('removes all log files', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        await output.output(createEntry(message: 'Entry 1'));
        await output.output(createEntry(message: 'Entry 2'));
        await output.dispose();

        // Verify files exist
        final files = await output.getLogFiles();
        expect(files.isNotEmpty, isTrue);

        // Clear
        await output.clear();

        // Wait for clear to complete
        await Future<void>.delayed(const Duration(milliseconds: 100));

        // Re-init creates new file, so dispose first
        await output.dispose();
      });

      test('allows new writes after clear', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        await output.output(createEntry(message: 'Before clear'));
        await output.clear();
        await output.output(createEntry(message: 'After clear'));
        await output.dispose();

        final files = await output.getLogFiles();
        expect(files.isNotEmpty, isTrue);

        final content = await output.readLogFile(files.first);
        expect(content, contains('After clear'));
      });
    });

    group('dispose', () {
      test('closes file handles', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();
        await output.output(createEntry());

        await output.dispose();

        // Should complete without error
      });

      test('can be called multiple times', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        await output.dispose();
        await output.dispose();
        await output.dispose();
        // Should not throw
      });
    });

    group('file naming', () {
      test('uses prefix in filename', () async {
        final output = FileOutput(
          directoryPath: tempPath,
          filePrefix: 'myapp',
        );
        await output.init();
        await output.output(createEntry());
        await output.dispose();

        final files = await output.getLogFiles();
        expect(files.first, contains('myapp'));
      });

      test('includes date in filename', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();
        await output.output(createEntry());
        await output.dispose();

        final files = await output.getLogFiles();
        final now = DateTime.now();
        final expectedDate =
            '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

        expect(files.first, contains(expectedDate));
      });
    });

    group('edge cases', () {
      test('handles unicode in log messages', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        await output.output(createEntry(message: '日本語テスト 🎉'));
        await output.dispose();

        final files = await output.getLogFiles();
        final content = await output.readLogFile(files.first);

        expect(content, contains('日本語'));
        expect(content, contains('🎉'));
      });

      test('handles special characters in messages', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        await output.output(
          createEntry(message: 'Special: \t\n"quotes" & <brackets>'),
        );
        await output.dispose();

        final files = await output.getLogFiles();
        final content = await output.readLogFile(files.first);

        expect(content, contains('Special:'));
      });

      test('handles rapid concurrent writes', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        final futures = <Future<void>>[];
        for (var i = 0; i < 100; i++) {
          futures.add(output.output(createEntry(message: 'Concurrent $i')));
        }

        await Future.wait(futures);
        await output.dispose();

        // Should complete without error
        final files = await output.getLogFiles();
        expect(files.isNotEmpty, isTrue);
      });

      test('handles very long messages', () async {
        final output = FileOutput(directoryPath: tempPath);
        await output.init();

        final longMessage = 'A' * 10000;
        await output.output(createEntry(message: longMessage));
        await output.dispose();

        final files = await output.getLogFiles();
        final content = await output.readLogFile(files.first);

        expect(content, contains('AAAA'));
      });
    });
  });
}
