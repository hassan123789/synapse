import 'dart:async';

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
