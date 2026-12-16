import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/features/health/domain/health_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads the API readiness report.
class HealthRepository {
  new(this._client);

  final ApiClient _client;

  /// `GET /api/v1/health`.
  ///
  /// The endpoint answers 503 with a normal `{"data": ...}` body when a
  /// dependency is down, so 503 is decoded as a report, not treated as an
  /// error. Throws [AppFailure].
  Future<HealthReport> fetchReport() {
    return _client.getData(
      '/health',
      decode: HealthReport.fromJson,
      acceptStatuses: const {503},
    );
  }
}

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(ref.watch(apiClientProvider)),
);
