import 'package:flutter_test/flutter_test.dart';

import 'package:synapse_desktop/services/notification_service.dart';
import 'package:synapse_desktop/core/constants.dart';

void main() {
  group('NotificationService', () {
    test('シングルトンパターンで同じインスタンスを返す', () {
      final instance1 = NotificationService();
      final instance2 = NotificationService();

      expect(identical(instance1, instance2), isTrue);
    });

    // 注: 実際の通知表示は local_notifier パッケージに依存するため、
    // ユニットテストでは基本的なAPI呼び出しのみテスト
  });

  group('NotificationConstants', () {
    test('maxBodyLength が正の値', () {
      expect(NotificationConstants.maxBodyLength, greaterThan(0));
    });

    test('batchDelay が正の Duration', () {
      expect(NotificationConstants.batchDelay.inMilliseconds, greaterThan(0));
    });
  });
}
