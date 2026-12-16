import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/app/app.dart';
import 'package:avenza_customer/app/bootstrap.dart';
import 'package:avenza_customer/app/router/app_router.dart';
import 'package:avenza_customer/features/auth/presentation/sign_in_placeholder_screen.dart';
import 'package:avenza_customer/features/health/presentation/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  test('an invalid configuration yields the config error app', () {
    final root = buildRootWidget(() => AppConfig.parse(const {}));

    expect(root, isA<ConfigErrorApp>());
  });

  test('a valid configuration yields the app in a ProviderScope', () {
    final root = buildRootWidget(
      () => AppConfig.parse(const {
        'APP_ENV': 'dev',
        'API_BASE_URL': 'http://localhost:8080',
      }),
    );

    expect(root, isA<ProviderScope>());
  });

  testWidgets('the config error app lists the problems', (tester) async {
    await tester.pumpWidget(
      buildRootWidget(() => AppConfig.parse(const {'APP_ENV': 'dev'})),
    );

    expect(find.text('App configuration is invalid'), findsOneWidget);
    expect(find.textContaining('API_BASE_URL is required.'), findsOneWidget);
  });

  testWidgets('starts on home with the dev banner', (tester) async {
    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(() async => healthyReport),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(Banner), findsOneWidget);
  });

  testWidgets('unknown routes show not found and lead home', (tester) async {
    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(() async => healthyReport),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );

    container.read(appRouterProvider).go('/does-not-exist');
    await tester.pumpAndSettle();
    expect(find.byType(NotFoundScreen), findsOneWidget);

    await tester.tap(find.text('Go to home'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the sign-in placeholder is reachable and leads home', (
    tester,
  ) async {
    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(() async => healthyReport),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );

    container.read(appRouterProvider).go('/sign-in');
    await tester.pumpAndSettle();
    expect(find.byType(SignInPlaceholderScreen), findsOneWidget);

    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
