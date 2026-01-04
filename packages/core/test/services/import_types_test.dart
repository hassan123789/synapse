import 'package:synapse_core/synapse_core.dart';
import 'package:test/test.dart';

void main() {
  group('ImportState', () {
    test('has all expected values', () {
      expect(ImportState.values, hasLength(6));
      expect(ImportState.idle, isNotNull);
      expect(ImportState.reading, isNotNull);
      expect(ImportState.parsing, isNotNull);
      expect(ImportState.importing, isNotNull);
      expect(ImportState.completed, isNotNull);
      expect(ImportState.error, isNotNull);
    });
  });

  group('ImportProgress', () {
    test('creates with default values', () {
      const progress = ImportProgress();

      expect(progress.state, ImportState.idle);
      expect(progress.totalConversations, 0);
      expect(progress.processedConversations, 0);
      expect(progress.currentFile, isNull);
      expect(progress.statusMessage, isNull);
    });

    test('creates with custom values', () {
      const progress = ImportProgress(
        state: ImportState.parsing,
        totalConversations: 100,
        processedConversations: 50,
        currentFile: 'conversations.json',
        statusMessage: 'Processing...',
      );

      expect(progress.state, ImportState.parsing);
      expect(progress.totalConversations, 100);
      expect(progress.processedConversations, 50);
      expect(progress.currentFile, 'conversations.json');
      expect(progress.statusMessage, 'Processing...');
    });

    group('isActive', () {
      test('returns true for reading state', () {
        const progress = ImportProgress(state: ImportState.reading);
        expect(progress.isActive, isTrue);
      });

      test('returns true for parsing state', () {
        const progress = ImportProgress(state: ImportState.parsing);
        expect(progress.isActive, isTrue);
      });

      test('returns true for importing state', () {
        const progress = ImportProgress(state: ImportState.importing);
        expect(progress.isActive, isTrue);
      });

      test('returns false for idle state', () {
        const progress = ImportProgress(state: ImportState.idle);
        expect(progress.isActive, isFalse);
      });

      test('returns false for completed state', () {
        const progress = ImportProgress(state: ImportState.completed);
        expect(progress.isActive, isFalse);
      });

      test('returns false for error state', () {
        const progress = ImportProgress(state: ImportState.error);
        expect(progress.isActive, isFalse);
      });
    });

    group('progressPercent', () {
      test('returns 0 when totalConversations is 0', () {
        const progress = ImportProgress(
          totalConversations: 0,
          processedConversations: 0,
        );
        expect(progress.progressPercent, 0.0);
      });

      test('returns correct percentage', () {
        const progress = ImportProgress(
          totalConversations: 100,
          processedConversations: 50,
        );
        expect(progress.progressPercent, 0.5);
      });

      test('returns 1.0 when complete', () {
        const progress = ImportProgress(
          totalConversations: 100,
          processedConversations: 100,
        );
        expect(progress.progressPercent, 1.0);
      });

      test('handles partial progress', () {
        const progress = ImportProgress(
          totalConversations: 3,
          processedConversations: 1,
        );
        expect(progress.progressPercent, closeTo(0.333, 0.001));
      });
    });

    group('copyWith', () {
      test('copies with new state', () {
        const original = ImportProgress(state: ImportState.idle);
        final copied = original.copyWith(state: ImportState.parsing);

        expect(copied.state, ImportState.parsing);
        expect(original.state, ImportState.idle);
      });

      test('copies with new totalConversations', () {
        const original = ImportProgress(totalConversations: 10);
        final copied = original.copyWith(totalConversations: 100);

        expect(copied.totalConversations, 100);
        expect(original.totalConversations, 10);
      });

      test('copies with new processedConversations', () {
        const original = ImportProgress(processedConversations: 5);
        final copied = original.copyWith(processedConversations: 50);

        expect(copied.processedConversations, 50);
        expect(original.processedConversations, 5);
      });

      test('copies with new currentFile', () {
        const original = ImportProgress(currentFile: 'old.json');
        final copied = original.copyWith(currentFile: 'new.json');

        expect(copied.currentFile, 'new.json');
        expect(original.currentFile, 'old.json');
      });

      test('copies with new statusMessage', () {
        const original = ImportProgress(statusMessage: 'Starting...');
        final copied = original.copyWith(statusMessage: 'Done!');

        expect(copied.statusMessage, 'Done!');
        expect(original.statusMessage, 'Starting...');
      });

      test('preserves unchanged values', () {
        const original = ImportProgress(
          state: ImportState.parsing,
          totalConversations: 100,
          processedConversations: 50,
          currentFile: 'test.json',
          statusMessage: 'Processing...',
        );
        final copied = original.copyWith(processedConversations: 75);

        expect(copied.state, ImportState.parsing);
        expect(copied.totalConversations, 100);
        expect(copied.processedConversations, 75);
        expect(copied.currentFile, 'test.json');
        expect(copied.statusMessage, 'Processing...');
      });
    });

    test('initial is const with default values', () {
      expect(ImportProgress.initial.state, ImportState.idle);
      expect(ImportProgress.initial.totalConversations, 0);
      expect(ImportProgress.initial.processedConversations, 0);
    });
  });

  group('ImportResult', () {
    test('creates success result', () {
      final result = ImportResult<String>(
        success: true,
        memos: ['memo1', 'memo2'],
        newMemos: ['memo1'],
        updatedMemos: ['memo2'],
        skippedCount: 5,
        duration: const Duration(seconds: 10),
      );

      expect(result.success, isTrue);
      expect(result.memos, hasLength(2));
      expect(result.newMemos, hasLength(1));
      expect(result.updatedMemos, hasLength(1));
      expect(result.skippedCount, 5);
      expect(result.error, isNull);
      expect(result.duration, const Duration(seconds: 10));
    });

    test('creates with default values', () {
      const result = ImportResult<String>(success: true);

      expect(result.success, isTrue);
      expect(result.memos, isEmpty);
      expect(result.newMemos, isEmpty);
      expect(result.updatedMemos, isEmpty);
      expect(result.skippedCount, 0);
      expect(result.error, isNull);
      expect(result.duration, isNull);
    });

    group('failure factory', () {
      test('creates failure result with error', () {
        final result = ImportResult<String>.failure('Something went wrong');

        expect(result.success, isFalse);
        expect(result.error, 'Something went wrong');
        expect(result.memos, isEmpty);
      });

      test('creates failure result with empty error', () {
        final result = ImportResult<String>.failure('');

        expect(result.success, isFalse);
        expect(result.error, '');
      });
    });

    group('empty factory', () {
      test('creates empty success result', () {
        final result = ImportResult<String>.empty();

        expect(result.success, isTrue);
        expect(result.memos, isEmpty);
        expect(result.newMemos, isEmpty);
        expect(result.updatedMemos, isEmpty);
        expect(result.skippedCount, 0);
        expect(result.error, isNull);
      });
    });

    test('works with different generic types', () {
      final intResult = ImportResult<int>(
        success: true,
        memos: [1, 2, 3],
        newMemos: [1, 2],
        updatedMemos: [3],
      );

      expect(intResult.memos, [1, 2, 3]);
      expect(intResult.newMemos, [1, 2]);
      expect(intResult.updatedMemos, [3]);
    });
  });

  group('ImportConstants', () {
    test('maxWebFileSizeBytes is 10MB', () {
      expect(ImportConstants.maxWebFileSizeBytes, 10 * 1024 * 1024);
    });

    test('maxDesktopFileSizeBytes is 100MB', () {
      expect(ImportConstants.maxDesktopFileSizeBytes, 100 * 1024 * 1024);
    });

    test('batchSize is 100', () {
      expect(ImportConstants.batchSize, 100);
    });
  });

  group('ImportUtils', () {
    group('formatDuration', () {
      test('formats seconds only', () {
        const duration = Duration(seconds: 45);
        expect(ImportUtils.formatDuration(duration), '45秒');
      });

      test('formats zero seconds', () {
        const duration = Duration.zero;
        expect(ImportUtils.formatDuration(duration), '0秒');
      });

      test('formats minutes and seconds', () {
        const duration = Duration(minutes: 5, seconds: 30);
        expect(ImportUtils.formatDuration(duration), '5分30秒');
      });

      test('formats minutes with zero seconds', () {
        const duration = Duration(minutes: 3);
        expect(ImportUtils.formatDuration(duration), '3分0秒');
      });

      test('formats hours and minutes', () {
        const duration = Duration(hours: 2, minutes: 15);
        expect(ImportUtils.formatDuration(duration), '2時間15分');
      });

      test('formats hours with zero minutes', () {
        const duration = Duration(hours: 1);
        expect(ImportUtils.formatDuration(duration), '1時間0分');
      });

      test('formats complex duration (hours overrides seconds)', () {
        const duration = Duration(hours: 1, minutes: 30, seconds: 45);
        // When >= 1 hour, only shows hours and minutes
        expect(ImportUtils.formatDuration(duration), '1時間30分');
      });

      test('59 seconds shows as seconds', () {
        const duration = Duration(seconds: 59);
        expect(ImportUtils.formatDuration(duration), '59秒');
      });

      test('60 seconds shows as minutes', () {
        const duration = Duration(seconds: 60);
        expect(ImportUtils.formatDuration(duration), '1分0秒');
      });

      test('59 minutes 59 seconds shows as minutes', () {
        const duration = Duration(minutes: 59, seconds: 59);
        expect(ImportUtils.formatDuration(duration), '59分59秒');
      });

      test('60 minutes shows as hours', () {
        const duration = Duration(minutes: 60);
        expect(ImportUtils.formatDuration(duration), '1時間0分');
      });
    });

    group('generateId', () {
      test('generates non-empty string', () {
        final id = ImportUtils.generateId();
        expect(id, isNotEmpty);
      });

      test('generates unique IDs with delay', () async {
        final ids = <String>[];
        for (var i = 0; i < 10; i++) {
          ids.add(ImportUtils.generateId());
          // Small delay to ensure different timestamps
          await Future<void>.delayed(const Duration(milliseconds: 2));
        }
        // Check all IDs are unique
        final uniqueIds = ids.toSet();
        expect(uniqueIds.length, ids.length);
      });

      test('generates reasonable length IDs', () {
        final id = ImportUtils.generateId();
        expect(id.length, greaterThan(5));
        expect(id.length, lessThan(30));
      });

      test('ID contains only alphanumeric characters', () {
        final id = ImportUtils.generateId();
        expect(id, matches(RegExp(r'^[a-z0-9]+$')));
      });
    });
  });
}
