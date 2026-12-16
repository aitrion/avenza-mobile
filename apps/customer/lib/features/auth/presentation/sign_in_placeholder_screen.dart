import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/app/router/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Target of the route guard for protected routes. The real sign-in flow
/// (email OTP) is built in the identity phase.
class SignInPlaceholderScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: EmptyView(
          title: 'Sign-in is not available yet',
          message: 'Accounts arrive in a later release.',
          icon: Icons.person_outline,
          action: (
            label: 'Back to home',
            onPressed: () => context.go(AppRoute.home.path),
          ),
        ),
      ),
    );
  }
}
