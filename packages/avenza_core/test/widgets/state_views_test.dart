import 'package:avenza_core/avenza_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child, {double textScale = 1}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAvenzaLightTheme(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  testWidgets('LoadingView exposes an accessible label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const LoadingView(label: 'Checking API'));

    expect(find.bySemanticsLabel('Checking API'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('ErrorView shows the message, reference and retry', (
    tester,
  ) async {
    var retries = 0;
    await _pump(
      tester,
      ErrorView(
        message: 'Could not load shops.',
        requestId: 'req-42',
        onRetry: () => retries++,
      ),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Could not load shops.'), findsOneWidget);
    expect(find.text('Reference: req-42'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });

  testWidgets('ErrorView hides retry without a callback', (tester) async {
    await _pump(tester, const ErrorView(message: 'Nope.'));

    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('OfflineView offers retry', (tester) async {
    var retries = 0;
    await _pump(tester, OfflineView(onRetry: () => retries++));

    expect(find.text("You're offline"), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });

  testWidgets('PermissionDeniedView supports an alternative action', (
    tester,
  ) async {
    var tapped = false;
    await _pump(
      tester,
      PermissionDeniedView(
        title: 'Location is off',
        message: 'You can still find shops by PIN code.',
        action: (label: 'Enter PIN code', onPressed: () => tapped = true),
      ),
    );

    await tester.tap(find.text('Enter PIN code'));
    expect(tapped, isTrue);
  });

  testWidgets('EmptyView renders title and message', (tester) async {
    await _pump(
      tester,
      const EmptyView(title: 'No shops yet', message: 'Try another PIN code.'),
    );

    expect(find.text('No shops yet'), findsOneWidget);
    expect(find.text('Try another PIN code.'), findsOneWidget);
  });

  testWidgets('state titles are exposed as headers', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const EmptyView(title: 'No orders'));

    expect(
      tester.getSemantics(find.text('No orders')),
      matchesSemantics(label: 'No orders', isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('state views meet accessibility guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, ErrorView(message: 'Could not load.', onRetry: () {}));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  testWidgets('state views do not overflow at 2x text size', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(
      tester,
      ErrorView(
        message:
            'A long explanation that wraps over several lines on a '
            'small phone when the user has a large text size.',
        requestId: 'y8xusZxIBvaE6jRS561dWFqlRgSvGDrTEVuoNitDxUI',
        onRetry: () {},
      ),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
  });
}
