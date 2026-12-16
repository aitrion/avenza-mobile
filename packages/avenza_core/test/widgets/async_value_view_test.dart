import 'package:avenza_core/avenza_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, AsyncValue<String> value) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AsyncValueView<String>(
          value: value,
          data: Text.new,
          onRetry: () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders data', (tester) async {
    await _pump(tester, const AsyncData('hello'));
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('renders loading', (tester) async {
    await _pump(tester, const AsyncLoading());
    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('maps OfflineFailure to OfflineView', (tester) async {
    await _pump(tester, const AsyncError(OfflineFailure(), StackTrace.empty));
    expect(find.byType(OfflineView), findsOneWidget);
  });

  testWidgets('maps 403 to PermissionDeniedView', (tester) async {
    await _pump(
      tester,
      const AsyncError(
        ApiFailure(statusCode: 403, code: 'forbidden', message: 'No.'),
        StackTrace.empty,
      ),
    );
    expect(find.byType(PermissionDeniedView), findsOneWidget);
  });

  testWidgets('maps ApiFailure to ErrorView with message and reference', (
    tester,
  ) async {
    await _pump(
      tester,
      const AsyncError(
        ApiFailure(
          statusCode: 409,
          code: 'conflict',
          message: 'Already exists.',
          requestId: 'req-1',
        ),
        StackTrace.empty,
      ),
    );
    expect(find.text('Already exists.'), findsOneWidget);
    expect(find.text('Reference: req-1'), findsOneWidget);
  });

  testWidgets('maps TimeoutFailure to ErrorView with its message', (
    tester,
  ) async {
    await _pump(tester, const AsyncError(TimeoutFailure(), StackTrace.empty));
    expect(find.text(const TimeoutFailure().message), findsOneWidget);
  });

  testWidgets('maps unknown errors to a generic ErrorView', (tester) async {
    await _pump(tester, AsyncError(StateError('boom'), StackTrace.empty));
    expect(find.text(const UnexpectedFailure().message), findsOneWidget);
    expect(find.textContaining('boom'), findsNothing);
  });

  testWidgets('EnvironmentBanner marks dev and hides in prod', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: EnvironmentBanner(
          environment: AppEnvironment.dev,
          child: SizedBox.expand(),
        ),
      ),
    );
    expect(find.byType(Banner), findsOneWidget);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: EnvironmentBanner(
          environment: AppEnvironment.prod,
          child: SizedBox.expand(),
        ),
      ),
    );
    expect(find.byType(Banner), findsNothing);
  });
}
