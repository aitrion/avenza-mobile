import 'package:avenza_customer/features/health/data/health_repository.dart';
import 'package:avenza_customer/features/health/domain/health_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The latest API readiness report. Refresh with `ref.invalidate`.
final FutureProvider<HealthReport> healthReportProvider =
    FutureProvider.autoDispose<HealthReport>(
      (ref) => ref.watch(healthRepositoryProvider).fetchReport(),
    );
