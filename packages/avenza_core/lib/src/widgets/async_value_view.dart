import 'package:avenza_core/src/errors/app_failure.dart';
import 'package:avenza_core/src/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Renders an [AsyncValue] with the shared loading, error, offline and
/// permission-denied views.
///
/// Failure mapping:
/// - [OfflineFailure] → [OfflineView]
/// - [ApiFailure] with 403 → [PermissionDeniedView]
/// - any other [AppFailure] → [ErrorView] with its message (and request ID)
/// - anything else → a generic [ErrorView]
///
/// While refreshing, the previous data stays on screen.
class AsyncValueView<T> extends StatelessWidget {
  /// Creates the view.
  const new({
    required this.value,
    required this.data,
    super.key,
    this.onRetry,
    this.loading = const LoadingView(),
  });

  /// The value to render.
  final AsyncValue<T> value;

  /// Builds the data state.
  final Widget Function(T data) data;

  /// Retry callback for error states.
  final VoidCallback? onRetry;

  /// The loading state.
  final Widget loading;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => loading,
      error: (error, _) => failureView(error, onRetry: onRetry),
    );
  }

  /// Returns the state view for [error].
  static Widget failureView(Object error, {VoidCallback? onRetry}) {
    return switch (error) {
      OfflineFailure() => OfflineView(onRetry: onRetry),
      ApiFailure(isForbidden: true) => const PermissionDeniedView(),
      ApiFailure(:final message, :final requestId) => ErrorView(
        message: message,
        requestId: requestId,
        onRetry: onRetry,
      ),
      UnexpectedFailure(:final message, :final requestId) => ErrorView(
        message: message,
        requestId: requestId,
        onRetry: onRetry,
      ),
      AppFailure(:final message) => ErrorView(
        message: message,
        onRetry: onRetry,
      ),
      _ => ErrorView(
        message: const UnexpectedFailure().message,
        onRetry: onRetry,
      ),
    };
  }
}
