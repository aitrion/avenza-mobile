import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/app/router/app_routes.dart';

/// Decides whether navigation to [location] must be redirected.
///
/// Returns the location to go to instead, or `null` to allow navigation.
/// Pure and synchronous so it is easy to test. [requiresAuth] defaults to the
/// flag declared on [AppRoute]. The backend still authorises every request;
/// this only decides which screen to show.
String? guardRedirect({
  required String location,
  required SessionStatus session,
  bool Function(String location) requiresAuth = routeRequiresAuth,
}) {
  final signedIn = session == SessionStatus.signedIn;
  if (requiresAuth(location) && !signedIn) {
    final from = Uri.encodeQueryComponent(location);
    return '${AppRoute.signIn.path}?from=$from';
  }
  if (location == AppRoute.signIn.path && signedIn) return AppRoute.home.path;
  return null;
}

/// Whether the route at [location] is marked `requiresAuth`. Unknown
/// locations are allowed through so the not-found page can render.
bool routeRequiresAuth(String location) =>
    AppRoute.fromLocation(location)?.requiresAuth ?? false;
