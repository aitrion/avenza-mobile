import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/features/health/presentation/health_providers.dart';
import 'package:avenza_customer/features/health/presentation/health_status_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder home screen. Proves the app reaches the API through the
/// shared client by showing `GET /api/v1/health`. Replaced by the real home
/// (shop discovery) in the customer-app phase.
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(healthReportProvider);
    final config = ref.watch(appConfigProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AVENZA')),
      body: SafeArea(
        child: AsyncValueView(
          value: report,
          onRetry: () => ref.invalidate(healthReportProvider),
          loading: const LoadingView(label: 'Checking the API'),
          data: (report) => RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: ListView(
              padding: const EdgeInsets.all(AvenzaSpacing.md),
              children: [HealthStatusCard(report: report, config: config)],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    try {
      ref.invalidate(healthReportProvider);
      await ref.read(healthReportProvider.future);
    } on AppFailure {
      // The failure is now in the provider state and rendered by
      // AsyncValueView; nothing else to do here.
    }
  }
}
