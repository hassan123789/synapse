import 'package:flutter_test/flutter_test.dart';

import 'package:synapse_desktop/services/google_drive_service.dart';

void main() {
  group('DriveSyncState', () {
    test('全ての状態が定義されている', () {
      expect(DriveSyncState.values, contains(DriveSyncState.idle));
      expect(DriveSyncState.values, contains(DriveSyncState.syncing));
      expect(DriveSyncState.values, contains(DriveSyncState.uploading));
      expect(DriveSyncState.values, contains(DriveSyncState.downloading));
      expect(DriveSyncState.values, contains(DriveSyncState.error));
    });
  });

  group('SyncResult', () {
    test('success factory が正しく動作', () {
      final result = SyncResult.success(uploadedCount: 5, downloadedCount: 3);

      expect(result.success, isTrue);
      expect(result.uploadedCount, 5);
      expect(result.downloadedCount, 3);
      expect(result.error, isNull);
      expect(result.timestamp, isNotNull);
    });

    test('success factory のデフォルト値', () {
      final result = SyncResult.success();

      expect(result.success, isTrue);
      expect(result.uploadedCount, 0);
      expect(result.downloadedCount, 0);
    });

    test('failure factory が正しく動作', () {
      final result = SyncResult.failure('テストエラー');

      expect(result.success, isFalse);
      expect(result.error, 'テストエラー');
      expect(result.uploadedCount, 0);
      expect(result.downloadedCount, 0);
      expect(result.timestamp, isNotNull);
    });

    test('constructor が正しく動作', () {
      final timestamp = DateTime(2024, 1, 1);
      final result = SyncResult(
        success: true,
        uploadedCount: 10,
        downloadedCount: 5,
        timestamp: timestamp,
      );

      expect(result.success, isTrue);
      expect(result.uploadedCount, 10);
      expect(result.downloadedCount, 5);
      expect(result.timestamp, timestamp);
    });
  });

  group('GoogleDriveService (Unit Tests)', () {
    // 注: GoogleDriveService は外部APIに依存するため、
    // 実際の同期テストは統合テストで行う
    // ここでは状態管理とヘルパーメソッドのテストのみ

    test('SyncResult timestamp は現在時刻に近い', () {
      final before = DateTime.now();
      final result = SyncResult.success();
      final after = DateTime.now();

      expect(
        result.timestamp.isAfter(before.subtract(const Duration(seconds: 1))),
        isTrue,
      );
      expect(
        result.timestamp.isBefore(after.add(const Duration(seconds: 1))),
        isTrue,
      );
    });

    test('SyncResult failure は success = false', () {
      final result = SyncResult.failure('エラー');

      expect(result.success, isFalse);
      expect(result.error, isNotNull);
    });

    test('SyncResult success は error = null', () {
      final result = SyncResult.success();

      expect(result.success, isTrue);
      expect(result.error, isNull);
    });
  });
}
