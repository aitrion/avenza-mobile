import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/app/router/app_routes.dart';
import 'package:avenza_customer/app/router/route_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every route is public in the foundation', () {
    for (final route in AppRoute.values) {
      expect(route.requiresAuth, isFalse, reason: route.name);
    }
  });

  test('allows public routes for every session state', () {
    for (final session in SessionStatus.values) {
      expect(
        guardRedirect(location: AppRoute.home.path, session: session),
        isNull,
      );
    }
  });

  test('lets unknown locations through to the not-found page', () {
    expect(
      guardRedirect(location: '/nope', session: SessionStatus.signedOut),
      isNull,
    );
  });

  test('sends signed-out users from protected routes to sign-in', () {
    bool protected(String location) => location == '/orders';

    expect(
      guardRedirect(
        location: '/orders',
        session: SessionStatus.signedOut,
        requiresAuth: protected,
      ),
      '/sign-in?from=%2Forders',
    );
    expect(
      guardRedirect(
        location: '/orders',
        session: SessionStatus.unknown,
        requiresAuth: protected,
      ),
      '/sign-in?from=%2Forders',
    );
    expect(
      guardRedirect(
        location: '/orders',
        session: SessionStatus.signedIn,
        requiresAuth: protected,
      ),
      isNull,
    );
  });

  test('sends signed-in users away from sign-in', () {
    expect(
      guardRedirect(
        location: AppRoute.signIn.path,
        session: SessionStatus.signedIn,
      ),
      AppRoute.home.path,
    );
    expect(
      guardRedirect(
        location: AppRoute.signIn.path,
        session: SessionStatus.signedOut,
      ),
      isNull,
    );
  });

  test('fromLocation matches exact paths only', () {
    expect(AppRoute.fromLocation('/'), AppRoute.home);
    expect(AppRoute.fromLocation('/sign-in'), AppRoute.signIn);
    expect(AppRoute.fromLocation('/sign-in/x'), isNull);
  });
}
