import 'package:avenza_core/src/config/config_providers.dart';
import 'package:avenza_core/src/network/api_client.dart';
import 'package:avenza_core/src/network/dio_factory.dart';
import 'package:avenza_core/src/session/session.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The single configured [Dio] instance. Prefer [apiClientProvider].
final dioProvider = Provider<Dio>((ref) {
  final dio = createApiDio(
    config: ref.watch(appConfigProvider),
    session: ref.watch(sessionTokenSourceProvider),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// The API client features use to call `/api/v1`.
final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(dioProvider)),
);
