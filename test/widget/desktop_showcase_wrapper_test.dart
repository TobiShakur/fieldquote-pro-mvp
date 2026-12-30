import 'package:fieldquote_pro_mvp/core/widgets/desktop_showcase_wrapper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders sidebar and phone bezel on desktop (>=900px) and full-bleed on mobile (<900px)', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DesktopShowcaseWrapper(
          child: Scaffold(body: Text('Inner app content')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tobías Gutiérrez'), findsOneWidget);
    expect(find.text('Mobile Software Engineer'), findsOneWidget);
    expect(find.text('Try in 10s'), findsOneWidget);
    expect(find.text('Inner app content'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    expect(find.text('Try in 10s'), findsNothing);
    expect(find.text('Inner app content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
