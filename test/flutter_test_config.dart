import 'dart:async';

import 'package:alchemist/alchemist.dart';

/// Runs before every test file.
///
/// Golden tests use alchemist's CI mode only: text is drawn as solid blocks,
/// so goldens are identical on macOS, Linux and Windows. Platform goldens
/// (real fonts) differ per OS and are disabled.
///
/// Regenerate after intentional UI changes:
/// `fvm flutter test --update-goldens --tags golden`
Future<void> testExecutable(FutureOr<void> Function() testMain) =>
    AlchemistConfig.runWithConfig(
      // No `theme:` here: alchemist uses the legacy `flutter/material.dart`
      // ThemeData, a different type from material_ui's. Screens get the app
      // theme from `goldenScreen` (test/helpers/golden.dart) instead.
      config: const AlchemistConfig(
        platformGoldensConfig: PlatformGoldensConfig(enabled: false),
      ),
      run: () async {
        await testMain();
      },
    );
