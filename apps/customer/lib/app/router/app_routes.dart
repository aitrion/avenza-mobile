/// Every top-level route of the customer app.
///
/// [requiresAuth] is read by the route guard. The backend still authorises
/// every request; the guard only decides which screen to show.
enum AppRoute {
  home('/', requiresAuth: false),
  signIn('/sign-in', requiresAuth: false);

  new(this.path, {required this.requiresAuth});

  final String path;
  final bool requiresAuth;

  /// The route whose path equals [location], or `null`.
  static AppRoute? fromLocation(String location) {
    for (final route in values) {
      if (route.path == location) return route;
    }
    return null;
  }
}
