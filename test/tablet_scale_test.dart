import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/common_widgets/tablet_scale.dart';

void main() {
  Future<void> pumpAt(WidgetTester tester, Size points, Widget home) async {
    tester.view.physicalSize = points * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TabletScale(child: MaterialApp(home: home)));
  }

  /// What the screens see: the size and padding given above them.
  MediaQueryData seen(WidgetTester tester) =>
      MediaQuery.of(tester.element(find.byType(Scaffold)));

  group('TabletScale', () {
    testWidgets('a phone is left untouched', (tester) async {
      await pumpAt(tester, const Size(393, 852), const Scaffold());

      expect(seen(tester).size, const Size(393, 852));
    });

    testWidgets('an 11" iPad keeps the phone size', (tester) async {
      await pumpAt(tester, const Size(834, 1194), const Scaffold());

      expect(seen(tester).size, const Size(834, 1194));
    });

    testWidgets('a 13" iPad draws everything larger, across the screen', (
      tester,
    ) async {
      await pumpAt(tester, const Size(1032, 1376), const Scaffold());

      final scale = TabletScale.scaleFor(const Size(1032, 1376));
      // 1032 / 834: below the 1.25 cap.
      expect(scale, closeTo(1.237, 0.001));
      expect(seen(tester).size, const Size(1032, 1376) / scale);
      expect(
        tester.getRect(find.byType(Scaffold)),
        Offset.zero & const Size(1032, 1376),
      );
    });

    testWidgets('the safe area is scaled too', (tester) async {
      tester.view.padding = const FakeViewPadding(top: 48, bottom: 40);
      await pumpAt(tester, const Size(1032, 1376), const Scaffold());

      // 24 and 20 points on screen, smaller inside the enlarged app.
      final scale = TabletScale.scaleFor(const Size(1032, 1376));
      expect(
        seen(tester).padding,
        EdgeInsets.only(top: 24 / scale, bottom: 20 / scale),
      );
    });

    testWidgets('taps reach the right control', (tester) async {
      var taps = 0;
      await pumpAt(
        tester,
        const Size(1032, 1376),
        Scaffold(
          body: Align(
            alignment: Alignment.bottomRight,
            child: TextButton(onPressed: () => taps++, child: const Text('Go')),
          ),
        ),
      );

      await tester.tap(find.text('Go'));
      expect(taps, 1);
    });
  });

  group('TabletColumn', () {
    testWidgets('a phone is left untouched', (tester) async {
      await pumpAt(
        tester,
        const Size(393, 852),
        const TabletColumn(child: Scaffold()),
      );

      expect(seen(tester).size, const Size(393, 852));
    });

    testWidgets('a tablet shows the screen in a centred column', (
      tester,
    ) async {
      await pumpAt(
        tester,
        const Size(1194, 834),
        const TabletColumn(child: Scaffold()),
      );

      expect(seen(tester).size, const Size(TabletColumn.maxWidth, 834));
      final rect = tester.getRect(find.byType(Scaffold));
      expect(rect.width, TabletColumn.maxWidth);
      expect(rect.center.dx, 1194 / 2);
    });
  });
}
