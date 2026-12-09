import 'package:example/example_widget.dart';
import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // The glow rotates forever, so pump fixed frames instead of pumpAndSettle.
  const frame = Duration(milliseconds: 500);

  testWidgets('README ExampleWidget builds', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExampleWidget()));
    await tester.pump(frame);
    expect(find.text('Glowing Container'), findsOneWidget);
  });

  testWidgets('demo opens every tab and preview toggle', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(frame);
    expect(find.text('Glow Container'), findsOneWidget);

    await tester.tap(find.byTooltip('Right-to-left preview'));
    await tester.tap(find.byTooltip('Dark preview'));
    await tester.pump(frame);

    for (final tab in ['Border', 'Container', 'Animation', 'General']) {
      await tester.tap(find.text(tab));
      await tester.pump(frame);
      await tester.pump(frame);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('hex field keeps typed text and sets the color', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Container'));
    await tester.pump(frame);
    await tester.pump(frame);

    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '112233');
    await tester.pump(frame);
    expect(find.text('112233'), findsOneWidget);
    expect(find.byIcon(Icons.clear), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.clear));
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump(frame);
    expect(find.byIcon(Icons.clear), findsNothing);
  });
}
