import 'package:flutter_test/flutter_test.dart';

import 'package:synapse_desktop/services/google_auth_service.dart';

void main() {
  group('GoogleAuthConfig', () {
    test('clientId が設定されている', () {
      expect(GoogleAuthConfig.clientId, isNotEmpty);
      expect(
        GoogleAuthConfig.clientId,
        contains('.apps.googleusercontent.com'),
      );
    });

    test('clientSecret が設定されている', () {
      expect(GoogleAuthConfig.clientSecret, isNotEmpty);
    });

    test('redirectUri がlocalhostを使用', () {
      expect(GoogleAuthConfig.redirectUri, contains('localhost'));
      expect(GoogleAuthConfig.redirectUri, contains('oauth2callback'));
    });

    test('必要なスコープが設定されている', () {
      expect(
        GoogleAuthConfig.scopes,
        contains('https://www.googleapis.com/auth/drive.appdata'),
      );
      expect(
        GoogleAuthConfig.scopes,
        contains('https://www.googleapis.com/auth/drive.file'),
      );
      expect(GoogleAuthConfig.scopes, contains('email'));
      expect(GoogleAuthConfig.scopes, contains('profile'));
    });
  });

  group('GoogleAccount', () {
    test('必須フィールドでインスタンス作成', () {
      const account = GoogleAccount(email: 'test@example.com');

      expect(account.email, 'test@example.com');
      expect(account.displayName, isNull);
      expect(account.photoUrl, isNull);
    });

    test('全フィールドでインスタンス作成', () {
      const account = GoogleAccount(
        email: 'test@example.com',
        displayName: 'Test User',
        photoUrl: 'https://example.com/photo.jpg',
      );

      expect(account.email, 'test@example.com');
      expect(account.displayName, 'Test User');
      expect(account.photoUrl, 'https://example.com/photo.jpg');
    });

    test('toJson が正しい Map を返す', () {
      const account = GoogleAccount(
        email: 'test@example.com',
        displayName: 'Test User',
        photoUrl: 'https://example.com/photo.jpg',
      );

      final json = account.toJson();

      expect(json['email'], 'test@example.com');
      expect(json['displayName'], 'Test User');
      expect(json['photoUrl'], 'https://example.com/photo.jpg');
    });

    test('toJson で null フィールドも含まれる', () {
      const account = GoogleAccount(email: 'test@example.com');

      final json = account.toJson();

      expect(json.containsKey('displayName'), isTrue);
      expect(json.containsKey('photoUrl'), isTrue);
      expect(json['displayName'], isNull);
      expect(json['photoUrl'], isNull);
    });

    test('fromJson で正しくパース', () {
      final json = {
        'email': 'test@example.com',
        'displayName': 'Test User',
        'photoUrl': 'https://example.com/photo.jpg',
      };

      final account = GoogleAccount.fromJson(json);

      expect(account.email, 'test@example.com');
      expect(account.displayName, 'Test User');
      expect(account.photoUrl, 'https://example.com/photo.jpg');
    });

    test('fromJson で null フィールドを処理', () {
      final json = {
        'email': 'test@example.com',
        'displayName': null,
        'photoUrl': null,
      };

      final account = GoogleAccount.fromJson(json);

      expect(account.email, 'test@example.com');
      expect(account.displayName, isNull);
      expect(account.photoUrl, isNull);
    });

    test('fromJson で欠落フィールドを処理', () {
      final json = {'email': 'test@example.com'};

      final account = GoogleAccount.fromJson(json);

      expect(account.email, 'test@example.com');
      expect(account.displayName, isNull);
      expect(account.photoUrl, isNull);
    });

    test('toJson と fromJson のラウンドトリップ', () {
      const original = GoogleAccount(
        email: 'test@example.com',
        displayName: 'Test User',
        photoUrl: 'https://example.com/photo.jpg',
      );

      final json = original.toJson();
      final restored = GoogleAccount.fromJson(json);

      expect(restored.email, original.email);
      expect(restored.displayName, original.displayName);
      expect(restored.photoUrl, original.photoUrl);
    });
  });

  group('GoogleAuthService', () {
    late GoogleAuthService service;

    setUp(() {
      service = GoogleAuthService();
    });

    tearDown(() {
      service.dispose();
    });

    test('初期状態では未サインイン', () {
      expect(service.isSignedIn, isFalse);
      expect(service.currentAccount, isNull);
    });

    test('dispose が安全に呼び出せる', () {
      // dispose を複数回呼んでもエラーにならない
      expect(() => service.dispose(), returnsNormally);
      expect(() => service.dispose(), returnsNormally);
    });

    test('authenticatedClient は未サインイン時に null', () async {
      final client = await service.authenticatedClient;
      expect(client, isNull);
    });

    // 注: 実際の OAuth フローは外部依存があるため、
    // ここでは状態管理とデータ変換のテストのみ行う
  });
}
