import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/common_widgets/tablet_frame.dart';

void main() {
  Future<void> pumpAt(
    WidgetTester tester,
    Size points,
    Widget child, {
    double ratio = 2,
  }) async {
    tester.view.physicalSize = points * ratio;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TabletFrame(
        background: Colors.white,
        child: MaterialApp(home: child),
      ),
    );
  }

  /// What the screens see: the size and padding given by the frame.
  MediaQueryData seen(WidgetTester tester) =>
      MediaQuery.of(tester.element(find.byType(Scaffold)));

  testWidgets('a phone is left untouched', (tester) async {
    await pumpAt(tester, const Size(393, 852), const Scaffold());

    expect(seen(tester).size, const Size(393, 852));
    expect(tester.getSize(find.byType(Scaffold)), const Size(393, 852));
  });

  testWidgets('a 13" iPad shows a centred, enlarged phone column', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1032, 1376), const Scaffold());

    final scale = TabletFrame.scaleFor(const Size(1032, 1376));
    // 1032 / 834: below the 1.25 cap.
    expect(scale, closeTo(1.237, 0.001));
    expect(seen(tester).size, Size(TabletFrame.maxContentWidth, 1376 / scale));
    final rect = tester.getRect(find.byType(Scaffold));
    expect(rect.width, TabletFrame.maxContentWidth * scale);
    expect(rect.height, 1376);
    expect(rect.center.dx, 1032 / 2);
  });

  testWidgets('an 11" iPad keeps the phone size', (tester) async {
    await pumpAt(tester, const Size(834, 1194), const Scaffold());

    expect(seen(tester).size, const Size(TabletFrame.maxContentWidth, 1194));
  });

  testWidgets('the safe area is scaled with the column', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 48, bottom: 40);
    await pumpAt(tester, const Size(1032, 1376), const Scaffold());

    // 24 and 20 points on screen, smaller inside the enlarged column.
    final scale = TabletFrame.scaleFor(const Size(1032, 1376));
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
    // Outside the column: nothing there.
    await tester.tapAt(const Offset(20, 700));
    expect(taps, 1);
  });
}
