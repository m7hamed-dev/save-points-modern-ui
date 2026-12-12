import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:save_points_snackbar_dialog_bottomsheet/design/color_header_band.dart';
import 'package:save_points_snackbar_dialog_bottomsheet/save_points_snackbar_dialog_bottomsheet.dart';

/// The bottom sheet's layout on a phone: a compact header when there is no
/// icon, a child that fills the sheet when asked, the keyboard, and the
/// close button in a right-to-left app.
void main() {
  Future<void> open(
    WidgetTester tester,
    void Function(BuildContext context) show, {
    TextDirection direction = TextDirection.ltr,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => Directionality(textDirection: direction, child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(onPressed: () => show(context), child: const Text('open')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  double bandHeight(WidgetTester tester) => tester.widget<ColorHeaderBand>(find.byType(ColorHeaderBand)).height;

  testWidgets('no icon: a compact band that holds the title, not an empty swatch', (tester) async {
    await open(
      tester,
      (context) => SavePointsBottomsheet.show(
        context: context,
        title: 'Filter',
        designStyle: ContentDesignStyle.colorHeader,
        child: const Text('body'),
      ),
    );
    expect(bandHeight(tester), ColorHeaderBand.compactHeight);
    // The title is on the band, once.
    expect(find.text('Filter'), findsOneWidget);
    final title = tester.getRect(find.text('Filter'));
    final band = tester.getRect(find.byType(ColorHeaderBand));
    expect(band.contains(title.center), isTrue);
  });

  testWidgets('with an icon: the full band, the title under the icon', (tester) async {
    await open(
      tester,
      (context) => SavePointsBottomsheet.show(
        context: context,
        title: 'Saved',
        icon: Icons.check_rounded,
        designStyle: ContentDesignStyle.colorHeader,
        child: const Text('body'),
      ),
    );
    expect(bandHeight(tester), ColorHeaderBand.defaultHeight);
    expect(tester.getRect(find.text('Saved')).top, greaterThan(tester.getRect(find.byType(ColorHeaderBand)).bottom));
  });

  testWidgets('the close button is at the end: on the left in Arabic', (tester) async {
    await open(
      tester,
      direction: TextDirection.rtl,
      (context) => SavePointsBottomsheet.show(
        context: context,
        title: 'تصفية',
        designStyle: ContentDesignStyle.colorHeader,
        child: const Text('body'),
      ),
    );
    final close = tester.getCenter(find.byIcon(Icons.close_rounded));
    expect(close.dx, lessThan(390 / 2));
    expect(tester.getRect(find.text('تصفية')).center.dx, greaterThan(390 / 2));
  });

  for (final style in ContentDesignStyle.values) {
    testWidgets('expand: the child gets the sheet\'s height, and the keyboard shrinks it (${style.name})', (
      tester,
    ) async {
      await open(
        tester,
        (context) => SavePointsBottomsheet.show(
          context: context,
          title: 'Pick',
          designStyle: style,
          expand: true,
          child: Column(
            children: [
              const TextField(),
              Expanded(
                child: ListView.builder(itemCount: 100, itemBuilder: (_, i) => ListTile(title: Text('row $i'))),
              ),
            ],
          ),
        ),
      );
      final listHeight = tester.getSize(find.byType(ListView)).height;
      expect(listHeight, greaterThan(400));

      // The keyboard comes up: the sheet fits above it, with no overflow.
      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final shrunk = tester.getSize(find.byType(ListView)).height;
      expect(shrunk, lessThan(listHeight));
      expect(tester.getRect(find.byType(ListView)).bottom, lessThanOrEqualTo(844 - 340 + 0.5));
    });
  }

  testWidgets('not expanded: a short child keeps the sheet short', (tester) async {
    await open(
      tester,
      (context) => SavePointsBottomsheet.show(
        context: context,
        designStyle: ContentDesignStyle.colorHeader,
        child: const SizedBox(height: 80, child: Text('short')),
      ),
    );
    final sheetTop = tester.getRect(find.byType(ColorHeaderBand)).top;
    expect(sheetTop, greaterThan(844 / 2));
  });

  testWidgets('the home indicator strip stays clear under the content', (tester) async {
    tester.view.padding = const FakeViewPadding(bottom: 34);
    await open(
      tester,
      (context) => SavePointsBottomsheet.show(
        context: context,
        designStyle: ContentDesignStyle.colorHeader,
        contentPadding: EdgeInsets.zero,
        child: const SizedBox(height: 80, child: Text('short')),
      ),
    );
    expect(tester.getRect(find.text('short')).bottom, lessThanOrEqualTo(844 - 34 + 0.5));
  });

  testWidgets('list tiles in a sheet paint their ink, with no assertion', (tester) async {
    await open(
      tester,
      (context) => SavePointsBottomsheet.show(
        context: context,
        designStyle: ContentDesignStyle.colorHeader,
        child: ListTile(title: const Text('edit'), onTap: () {}),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('edit'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
  });
}
