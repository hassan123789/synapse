import 'dart:async';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:http/http.dart' as http;
import 'package:synapse_core/synapse_core.dart';
import 'package:url_launcher/url_launcher.dart';

/// Google Cloud Console で取得した OAuth2 Client ID
///
/// 設定手順:
/// 1. https://console.cloud.google.com/ にアクセス
/// 2. 新規プロジェクト作成 または 既存プロジェクト選択
/// 3. APIs & Services > Library > Google Drive API を有効化
/// 4. APIs & Services > Credentials > Create Credentials > OAuth 2.0 Client ID
/// 5. Application type: Desktop app
/// 6. 作成後、Client ID と Client Secret をここに設定
class GoogleAuthConfig {
  static const String clientId =
      '727517323956-hd283lfpe0q9umb1hg8p3tj50ht4i8vb.apps.googleusercontent.com';
  static const String clientSecret = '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';

  /// Firebase プロジェクトがある場合の redirect URI
  /// Firebase なしの場合は localhost を使用
  static const String redirectUri = 'http://localhost:8080/oauth2callback';

  /// Google Drive API のスコープ
  /// - drive.appdata: アプリ専用の隠しフォルダにのみアクセス
  /// - drive.file: アプリが作成したファイルのみアクセス
  static const List<String> scopes = [
    'https://www.googleapis.com/auth/drive.appdata',
    'https://www.googleapis.com/auth/drive.file',
    'email',
    'profile',
  ];
}

/// Google アカウント情報
class GoogleAccount {
  final String email;
  final String? displayName;
  final String? photoUrl;

  const GoogleAccount({
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
  };

  factory GoogleAccount.fromJson(Map<String, dynamic> json) => GoogleAccount(
    email: json['email'] as String,
    displayName: json['displayName'] as String?,
    photoUrl: json['photoUrl'] as String?,
  );
}

/// Google OAuth2 認証サービス
///
/// Windows デスクトップで Google アカウントにサインインし、
/// Google Drive API にアクセスするための認証を管理します。
class GoogleAuthService {
  static final GoogleAuthService instance = GoogleAuthService._internal();
  GoogleAuthService._internal();

  final _logger = Logger('GoogleAuthService');
  final _secureStorage = const FlutterSecureStorage();

  static const String _accessTokenKey = 'google_access_token';
  static const String _refreshTokenKey = 'google_refresh_token';
  static const String _expiryKey = 'google_token_expiry';
  static const String _accountKey = 'google_account';

  GoogleAccount? _currentAccount;
  auth.AccessCredentials? _credentials;
  http.Client? _httpClient;

  /// 現在サインインしているアカウント
  GoogleAccount? get currentAccount => _currentAccount;

  /// サインイン済みかどうか
  bool get isSignedIn => _currentAccount != null && _credentials != null;

  /// 認証済みの HTTP クライアントを取得
  /// Drive API などで使用する
  Future<http.Client?> get authenticatedClient async {
    if (!isSignedIn) return null;

    // トークンの有効期限をチェック
    if (_credentials != null && _credentials!.accessToken.hasExpired) {
      await _refreshToken();
    }

    if (_credentials == null) return null;

    _httpClient ??= http.Client();
    return auth.authenticatedClient(_httpClient!, _credentials!);
  }

  /// 保存されたトークンから認証状態を復元
  Future<bool> restoreSession() async {
    try {
      final accessToken = await _secureStorage.read(key: _accessTokenKey);
      final refreshToken = await _secureStorage.read(key: _refreshTokenKey);
      final expiryStr = await _secureStorage.read(key: _expiryKey);
      final accountJson = await _secureStorage.read(key: _accountKey);

      if (accessToken == null || refreshToken == null || expiryStr == null) {
        _logger.debug('No saved session found');
        return false;
      }

      final expiry = DateTime.parse(expiryStr);

      _credentials = auth.AccessCredentials(
        auth.AccessToken('Bearer', accessToken, expiry),
        refreshToken,
        GoogleAuthConfig.scopes,
      );

      if (accountJson != null) {
        try {
          final parts = accountJson.split('|');
          if (parts.isNotEmpty) {
            _currentAccount = GoogleAccount(
              email: parts[0],
              displayName: parts.length > 1 ? parts[1] : null,
              photoUrl: parts.length > 2 ? parts[2] : null,
            );
          }
        } catch (e) {
          _logger.warning('Failed to parse account info', error: e);
        }
      }

      // トークンが期限切れなら更新
      if (_credentials!.accessToken.hasExpired) {
        _logger.debug('Token expired, refreshing...');
        await _refreshToken();
      }

      _logger.info('Session restored for ${_currentAccount?.email}');
      return isSignedIn;
    } catch (e, stack) {
      _logger.error('Failed to restore session', error: e, stackTrace: stack);
      return false;
    }
  }

  /// Google アカウントにサインイン
  /// ブラウザを使用して OAuth2 Authorization Code フローを実行
  Future<GoogleAccount?> signIn() async {
    try {
      _logger.info('Starting Google sign in...');

      // OAuth2 クライアント ID を作成
      final clientId = auth.ClientId(
        GoogleAuthConfig.clientId,
        GoogleAuthConfig.clientSecret,
      );

      // Authorization Code フローでサインイン
      // ブラウザで認証URLを開き、ローカルサーバーでコールバックを受け取る
      final client = await auth.clientViaUserConsent(
        clientId,
        GoogleAuthConfig.scopes,
        (url) async {
          _logger.debug('Opening auth URL in browser...');
          final uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            _logger.error('Could not launch URL: $url');
            throw Exception('Could not open browser for authentication');
          }
        },
      );

      _logger.debug('Got authenticated client, fetching user info...');

      // 認証情報を保存
      _credentials = client.credentials;

      // ユーザー情報を取得
      _currentAccount = await _fetchUserInfo(_credentials!.accessToken.data);

      // セッションを保存
      await _saveSession();

      // HTTP クライアントを保存
      _httpClient = client;

      _logger.info('Signed in as ${_currentAccount?.email}');
      return _currentAccount;
    } on auth.UserConsentException catch (e) {
      _logger.warning('User cancelled sign in: $e');
      return null;
    } catch (e, stack) {
      _logger.error('Sign in failed', error: e, stackTrace: stack);
      return null;
    }
  }

  /// サインアウト
  Future<void> signOut() async {
    try {
      _logger.info('Signing out...');

      // 保存されたトークンを削除
      await _secureStorage.delete(key: _accessTokenKey);
      await _secureStorage.delete(key: _refreshTokenKey);
      await _secureStorage.delete(key: _expiryKey);
      await _secureStorage.delete(key: _accountKey);

      // 状態をクリア
      _currentAccount = null;
      _credentials = null;
      _httpClient?.close();
      _httpClient = null;

      _logger.info('Signed out successfully');
    } catch (e, stack) {
      _logger.error('Sign out failed', error: e, stackTrace: stack);
    }
  }

  /// ユーザー情報を取得
  Future<GoogleAccount?> _fetchUserInfo(String accessToken) async {
    try {
      final client = http.Client();
      final response = await client.get(
        Uri.parse('https://www.googleapis.com/oauth2/v2/userinfo'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      if (response.statusCode == 200) {
        final data = response.body;
        // シンプルなパース (json_serializable を使わない)
        final emailMatch = RegExp(r'"email"\s*:\s*"([^"]+)"').firstMatch(data);
        final nameMatch = RegExp(r'"name"\s*:\s*"([^"]+)"').firstMatch(data);
        final pictureMatch = RegExp(r'"picture"\s*:\s*"([^"]+)"').firstMatch(data);

        return GoogleAccount(
          email: emailMatch?.group(1) ?? 'unknown@gmail.com',
          displayName: nameMatch?.group(1),
          photoUrl: pictureMatch?.group(1),
        );
      }

      client.close();
    } catch (e) {
      _logger.warning('Failed to fetch user info', error: e);
    }
    return null;
  }

  /// トークンをリフレッシュ
  Future<bool> _refreshToken() async {
    if (_credentials?.refreshToken == null) {
      _logger.warning('No refresh token available');
      return false;
    }

    try {
      _logger.debug('Refreshing access token...');

      final client = http.Client();
      _credentials = await auth.refreshCredentials(
        auth.ClientId(
          GoogleAuthConfig.clientId,
          GoogleAuthConfig.clientSecret,
        ),
        _credentials!,
        client,
      );
      client.close();

      await _saveSession();
      _logger.debug('Token refreshed successfully');
      return true;
    } catch (e, stack) {
      _logger.error('Token refresh failed', error: e, stackTrace: stack);
      return false;
    }
  }

  /// セッション情報を安全に保存
  Future<void> _saveSession() async {
    if (_credentials == null) return;

    await _secureStorage.write(
      key: _accessTokenKey,
      value: _credentials!.accessToken.data,
    );

    if (_credentials!.refreshToken != null) {
      await _secureStorage.write(
        key: _refreshTokenKey,
        value: _credentials!.refreshToken!,
      );
    }

    await _secureStorage.write(
      key: _expiryKey,
      value: _credentials!.accessToken.expiry.toIso8601String(),
    );

    if (_currentAccount != null) {
      final accountData = [
        _currentAccount!.email,
        _currentAccount!.displayName ?? '',
        _currentAccount!.photoUrl ?? '',
      ].join('|');
      await _secureStorage.write(key: _accountKey, value: accountData);
    }
  }

  /// リソースを解放
  void dispose() {
    _httpClient?.close();
    _httpClient = null;
  }
}
