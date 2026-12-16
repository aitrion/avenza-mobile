import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/app/router/app_routes.dart';
import 'package:avenza_customer/app/router/route_guard.dart';
import 'package:avenza_customer/features/auth/presentation/sign_in_placeholder_screen.dart';
import 'package:avenza_customer/features/health/presentation/home_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  // Re-runs the guard whenever the session changes.
  final session = ValueNotifier(ref.read(sessionStatusProvider));
  ref
    ..listen(sessionStatusProvider, (_, next) => session.value = next)
    ..onDispose(session.dispose);

  final router = GoRouter(
    initialLocation: AppRoute.home.path,
    refreshListenable: session,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) =>
        guardRedirect(location: state.matchedLocation, session: session.value),
    routes: [
      GoRoute(
        name: AppRoute.home.name,
        path: AppRoute.home.path,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        name: AppRoute.signIn.name,
        path: AppRoute.signIn.path,
        builder: (context, state) => const SignInPlaceholderScreen(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
});

class NotFoundScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AVENZA')),
      body: SafeArea(
        child: EmptyView(
          title: 'Page not found',
          message: 'This link does not lead anywhere in the app.',
          icon: Icons.explore_off_outlined,
          action: (
            label: 'Go to home',
            onPressed: () => context.go(AppRoute.home.path),
          ),
        ),
      ),
    );
  }
}
