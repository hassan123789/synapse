import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';

/// Flutter test configuration for Golden Tests
///
/// This file is automatically detected by flutter_test
/// and provides configuration for all tests in this package.
///
/// World-class standards:
/// - Pixel-perfect visual regression testing
/// - Cross-platform consistency
/// - CI/CD integration
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Override HTTP client to prevent Google Fonts from making network requests
  // This allows tests to run without network access while silently failing
  // font fetches (widgets will use default system fonts)
  HttpOverrides.global = _TestHttpOverrides();

  // Configure Alchemist for CI-friendly golden tests
  return AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      // Disable platform variants to avoid Windows-specific rendering issues
      // Only use CI variant which is consistent across all platforms
      platformGoldensConfig: const PlatformGoldensConfig(
        enabled: false,
      ),
      // Configure theme variants
      theme: ThemeData.light(),
    ),
    run: testMain,
  );
}

/// Custom HttpOverrides that returns mock responses for font requests
class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _MockHttpClient();
  }
}

/// Mock HTTP client that returns empty responses for all requests
/// This prevents GoogleFonts from throwing exceptions while still
/// allowing tests to run (fonts will fall back to system defaults)
class _MockHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Duration? connectionTimeout;

  @override
  Duration idleTimeout = const Duration(seconds: 15);

  @override
  int? maxConnectionsPerHost;

  @override
  String? userAgent;

  @override
  void addCredentials(
    Uri url,
    String realm,
    HttpClientCredentials credentials,
  ) {}

  @override
  void addProxyCredentials(
    String host,
    int port,
    String realm,
    HttpClientCredentials credentials,
  ) {}

  @override
  set authenticate(
    Future<bool> Function(Uri url, String scheme, String? realm)? f,
  ) {}

  @override
  set authenticateProxy(
    Future<bool> Function(String host, int port, String scheme, String? realm)?
    f,
  ) {}

  @override
  set badCertificateCallback(
    bool Function(X509Certificate cert, String host, int port)? callback,
  ) {}

  @override
  set connectionFactory(
    Future<ConnectionTask<Socket>> Function(
      Uri url,
      String? proxyHost,
      int? proxyPort,
    )?
    f,
  ) {}

  @override
  set findProxy(String Function(Uri url)? f) {}

  @override
  set keyLog(Function(String line)? callback) {}

  @override
  void close({bool force = false}) {}

  @override
  Future<HttpClientRequest> delete(String host, int port, String path) =>
      _mockRequest();

  @override
  Future<HttpClientRequest> deleteUrl(Uri url) => _mockRequest();

  @override
  Future<HttpClientRequest> get(String host, int port, String path) =>
      _mockRequest();

  @override
  Future<HttpClientRequest> getUrl(Uri url) => _mockRequest();

  @override
  Future<HttpClientRequest> head(String host, int port, String path) =>
      _mockRequest();

  @override
  Future<HttpClientRequest> headUrl(Uri url) => _mockRequest();

  @override
  Future<HttpClientRequest> open(
    String method,
    String host,
    int port,
    String path,
  ) => _mockRequest();

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) => _mockRequest();

  @override
  Future<HttpClientRequest> patch(String host, int port, String path) =>
      _mockRequest();

  @override
  Future<HttpClientRequest> patchUrl(Uri url) => _mockRequest();

  @override
  Future<HttpClientRequest> post(String host, int port, String path) =>
      _mockRequest();

  @override
  Future<HttpClientRequest> postUrl(Uri url) => _mockRequest();

  @override
  Future<HttpClientRequest> put(String host, int port, String path) =>
      _mockRequest();

  @override
  Future<HttpClientRequest> putUrl(Uri url) => _mockRequest();

  Future<HttpClientRequest> _mockRequest() async {
    throw const SocketException('Mock: No network in tests');
  }
}
