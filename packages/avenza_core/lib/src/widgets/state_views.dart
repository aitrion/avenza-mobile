import 'package:avenza_core/src/theme/avenza_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A labelled action for a state view, for example "Try again".
typedef StateAction = ({String label, VoidCallback onPressed});

/// Centred progress indicator with an accessible label.
class LoadingView extends StatelessWidget {
  /// Creates a loading view. [label] is announced by screen readers.
  const new({super.key, this.label = 'Loading'});

  /// Screen-reader label.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: label,
        liveRegion: true,
        child: const CircularProgressIndicator(),
      ),
    );
  }
}

/// Nothing to show yet, for example an empty list.
class EmptyView extends StatelessWidget {
  /// Creates an empty-state view.
  const new({
    required this.title,
    super.key,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  /// Short headline.
  final String title;

  /// Optional explanation.
  final String? message;

  /// Decorative icon.
  final IconData icon;

  /// Optional action.
  final StateAction? action;

  @override
  Widget build(BuildContext context) {
    return StateMessageView(
      icon: icon,
      title: title,
      message: message,
      action: action,
    );
  }
}

/// Something went wrong. Shows the request ID as a support reference.
class ErrorView extends StatelessWidget {
  /// Creates an error view.
  const new({
    required this.message,
    super.key,
    this.title = 'Something went wrong',
    this.requestId,
    this.onRetry,
  });

  /// Headline.
  final String title;

  /// User-facing explanation.
  final String message;

  /// Request ID to quote to support, if known.
  final String? requestId;

  /// Retry callback. Hides the button when `null`.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    return StateMessageView(
      icon: Icons.error_outline,
      iconColor: Theme.of(context).colorScheme.error,
      title: title,
      message: message,
      footnote: requestId == null ? null : 'Reference: $requestId',
      action: retry == null ? null : (label: 'Try again', onPressed: retry),
    );
  }
}

/// The device could not reach the server.
class OfflineView extends StatelessWidget {
  /// Creates an offline view.
  const new({super.key, this.onRetry});

  /// Retry callback. Hides the button when `null`.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    return StateMessageView(
      icon: Icons.cloud_off_outlined,
      title: "You're offline",
      message: 'Check your internet connection and try again.',
      action: retry == null ? null : (label: 'Try again', onPressed: retry),
    );
  }
}

/// The user is not allowed to see this, either because the API returned 403
/// or because an OS permission (location, notifications) was denied.
///
/// For a denied OS permission, pass an [action] such as "Open settings" or
/// an alternative path (for example "Enter PIN code instead").
class PermissionDeniedView extends StatelessWidget {
  /// Creates a permission-denied view.
  const new({
    super.key,
    this.title = 'Access not allowed',
    this.message = "You don't have permission to view this.",
    this.action,
  });

  /// Headline.
  final String title;

  /// Explanation.
  final String message;

  /// Optional action.
  final StateAction? action;

  @override
  Widget build(BuildContext context) {
    return StateMessageView(
      icon: Icons.lock_outline,
      title: title,
      message: message,
      action: action,
    );
  }
}

/// Shared layout for state views: icon, title, message, footnote and an
/// optional action. Scrolls when the text is scaled up, so it never
/// overflows.
class StateMessageView extends StatelessWidget {
  /// Creates a state message layout.
  const new({
    required this.icon,
    required this.title,
    super.key,
    this.message,
    this.footnote,
    this.action,
    this.iconColor,
  });

  /// Decorative icon, excluded from semantics.
  final IconData icon;

  /// Icon colour. Defaults to the secondary colour.
  final Color? iconColor;

  /// Headline, exposed to screen readers as a header.
  final String title;

  /// Optional explanation.
  final String? message;

  /// Optional small print, for example a support reference.
  final String? footnote;

  /// Optional action button.
  final StateAction? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final message = this.message;
    final footnote = this.footnote;
    final action = this.action;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AvenzaSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AvenzaSizes.maxContentWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(
                  icon,
                  size: 48,
                  color: iconColor ?? theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(height: AvenzaSpacing.md),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: AvenzaSpacing.sm),
                Text(
                  message,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
              if (footnote != null) ...[
                const SizedBox(height: AvenzaSpacing.smd),
                SelectableText(
                  footnote,
                  style: textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: AvenzaSpacing.lg),
                FilledButton(
                  onPressed: action.onPressed,
                  child: Text(action.label),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
