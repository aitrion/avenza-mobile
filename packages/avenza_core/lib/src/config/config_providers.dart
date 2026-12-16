import 'package:avenza_core/src/config/app_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The validated build-time configuration.
///
/// Apps must override this in their root `ProviderScope` with the value
/// returned by `AppConfig.fromEnvironment()`. Reading it without an override
/// is a programming error.
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError(
    'appConfigProvider must be overridden in the root ProviderScope.',
  ),
);
