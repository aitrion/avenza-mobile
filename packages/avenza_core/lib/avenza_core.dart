/// Shared core for the AVENZA Flutter apps: configuration, the API client,
/// typed failures, the session seam, theme tokens and shared state views.
library;

export 'src/config/app_config.dart';
export 'src/config/app_environment.dart';
export 'src/config/config_providers.dart';
export 'src/errors/api_error_code.dart';
export 'src/errors/app_failure.dart';
export 'src/network/api_client.dart';
export 'src/network/api_envelope.dart';
export 'src/network/api_headers.dart';
export 'src/network/network_providers.dart';
export 'src/session/session.dart';
export 'src/state/provider_retry.dart';
export 'src/theme/avenza_status_colors.dart';
export 'src/theme/avenza_theme.dart';
export 'src/theme/avenza_tokens.dart';
export 'src/util/request_id.dart' show generateUuidV4;
export 'src/widgets/async_value_view.dart';
export 'src/widgets/environment_banner.dart';
export 'src/widgets/state_views.dart';
