import 'package:fieldquote_pro_mvp/app.dart';
import 'package:fieldquote_pro_mvp/core/data/fieldquote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('boots full app at 390x844 with zero overflow and navigates all 4 tabs', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = FieldQuoteStore.seeded(
      clock: () => DateTime(2028, 6, 15, 10, 0),
    );
    addTearDown(store.dispose);

    await tester.pumpWidget(FieldQuoteApp(store: store));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Open pipeline'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);

    await tester.tap(find.text('Quotes'));
    await tester.pumpAndSettle();
    expect(find.text('FQ-2048'), findsOneWidget);
    final quotesList = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.text('FQ-2041'),
      300,
      scrollable: quotesList.first,
    );
    expect(find.text('FQ-2041'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Clients'));
    await tester.pumpAndSettle();
    expect(find.text('Harborview Bistro LLC'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Pricebook'));
    await tester.pumpAndSettle();
    expect(find.text('LAB-010'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
