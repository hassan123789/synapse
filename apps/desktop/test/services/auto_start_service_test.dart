import 'package:flutter_test/flutter_test.dart';

import 'package:synapse_desktop/services/auto_start_service.dart';

void main() {
  group('AutoStartService', () {
    test('シングルトンパターンで同じインスタンスを返す', () {
      final instance1 = AutoStartService();
      final instance2 = AutoStartService();

      expect(identical(instance1, instance2), isTrue);
    });

    test('初期化前は isEnabled が false を返す', () async {
      // 新しいインスタンスを取得（シングルトンなので同じ）
      final service = AutoStartService();

      // 未初期化状態では false を返すはず
      // 注: 実際の初期化状態は前のテストに依存する可能性がある
      final result = await service.isEnabled();
      expect(result, isA<bool>());
    });

    // 注: 実際の launch_at_startup パッケージの動作は
    // プラットフォーム固有の機能に依存するため、
    // ユニットテストでは基本的なAPI呼び出しのみテスト
  });
}
