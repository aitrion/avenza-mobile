import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/features/health/domain/health_report.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the API readiness report. Status is conveyed by text and icon, not
/// colour alone.
class HealthStatusCard extends StatelessWidget {
  const new({required this.report, required this.config, super.key});

  final HealthReport report;
  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = AvenzaStatusColors.of(context);
    final (label, icon, color) = switch (report.status) {
      HealthStatus.ok => ('Operational', Icons.check_circle, status.success),
      HealthStatus.unavailable => (
        'Degraded',
        Icons.warning_amber_rounded,
        status.warning,
      ),
      HealthStatus.unknown => (
        'Unknown',
        Icons.help_outline,
        theme.colorScheme.secondary,
      ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AvenzaSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text('API status', style: theme.textTheme.titleMedium),
            ),
            const SizedBox(height: AvenzaSpacing.smd),
            Row(
              children: [
                ExcludeSemantics(child: Icon(icon, color: color)),
                const SizedBox(width: AvenzaSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleLarge?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AvenzaSpacing.md),
            _Detail(label: 'Version', value: report.version),
            _Detail(label: 'Uptime', value: _formatUptime(report.uptime)),
            for (final MapEntry(:key, :value) in report.checks.entries)
              _Detail(
                label: _capitalise(key),
                value:
                    '${value.status.name} · ${value.latency.inMilliseconds} ms',
              ),
            const Divider(height: AvenzaSpacing.lg),
            _Detail(label: 'Environment', value: config.environment.name),
            if (!config.environment.isProduction)
              _Detail(label: 'API', value: config.apiBaseUrl.toString()),
          ],
        ),
      ),
    );
  }

  static String _formatUptime(Duration uptime) {
    final hours = uptime.inHours;
    final minutes = uptime.inMinutes.remainder(60);
    final seconds = uptime.inSeconds.remainder(60);
    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m ${seconds}s';
    return '${seconds}s';
  }

  static String _capitalise(String value) =>
      value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
}

class _Detail extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AvenzaSpacing.xs),
      child: MergeSemantics(
        child: Wrap(
          spacing: AvenzaSpacing.sm,
          children: [
            Text('$label:', style: textTheme.bodyMedium),
            Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
