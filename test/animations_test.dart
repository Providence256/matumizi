import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/routing/animated_branch_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(Widget child, {bool reduce = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduce),
    child: Scaffold(body: child),
  ),
);

double opacityOf(WidgetTester tester, Finder finder) => tester
    .widget<Opacity>(
      find.ancestor(of: finder, matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('rows fade in, in order, and end fully visible', (tester) async {
    await tester.pumpWidget(
      app(
        Column(
          children: [
            for (var i = 0; i < 3; i++)
              FadeSlideIn(index: i, child: Text('row $i')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));
    // The first row is ahead of the last one.
    expect(
      opacityOf(tester, find.text('row 0')),
      greaterThan(opacityOf(tester, find.text('row 2'))),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      expect(opacityOf(tester, find.text('row $i')), 1);
    }
  });

  testWidgets('amounts count up to the exact value', (tester) async {
    await tester.pumpWidget(
      app(AnimatedAmount(value: 1234.5, format: (v) => v.toStringAsFixed(2))),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('1234.50'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('1234.50'), findsOneWidget);
  });

  testWidgets('fewer animations: everything shows its final state at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Column(
          children: [
            const FadeSlideIn(index: 5, child: Text('row')),
            AnimatedAmount(value: 42, format: (v) => v.toStringAsFixed(0)),
            const AnimatedProgressBar(value: 0.6, color: Colors.green),
          ],
        ),
        reduce: true,
      ),
    );
    await tester.pump();
    expect(opacityOf(tester, find.text('row')), 1);
    expect(find.text('42'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      0.6,
    );
  });

  testWidgets('only the current tab can be tapped', (tester) async {
    var tapped = '';
    await tester.pumpWidget(
      app(
        AnimatedBranchContainer(
          currentIndex: 1,
          children: [
            TextButton(onPressed: () => tapped = 'a', child: const Text('a')),
            TextButton(onPressed: () => tapped = 'b', child: const Text('b')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('b'));
    expect(tapped, 'b');
    // The hidden tab is not on screen at all.
    expect(find.text('a'), findsNothing);
    expect(tapped, 'b');
  });

  // The bug: going back to a tab on the left left the old tab drawn on top
  // (its fade-out was paused), so the screen showed the old tab.
  testWidgets('going back to a tab on the left hides the old one', (
    tester,
  ) async {
    var tapped = '';
    Widget tabs(int current) => app(
      AnimatedBranchContainer(
        currentIndex: current,
        children: [
          TextButton(
            onPressed: () => tapped = 'home',
            child: const Text('home'),
          ),
          TextButton(
            onPressed: () => tapped = 'profile',
            child: const Text('profile'),
          ),
        ],
      ),
    );

    await tester.pumpWidget(tabs(1));
    await tester.pumpAndSettle();
    expect(find.text('profile'), findsOneWidget);

    await tester.pumpWidget(tabs(0));
    await tester.pumpAndSettle();
    // The old tab is gone from the screen, the new one is shown and works.
    expect(find.text('profile'), findsNothing);
    expect(find.text('home'), findsOneWidget);
    await tester.tap(find.text('home'));
    expect(tapped, 'home');

    // And back again.
    await tester.pumpWidget(tabs(1));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsNothing);
    await tester.tap(find.text('profile'));
    expect(tapped, 'profile');
  });

  testWidgets('tabs switch at once when animations are off', (tester) async {
    Widget tabs(int current) => app(
      AnimatedBranchContainer(
        currentIndex: current,
        children: const [Text('home'), Text('profile')],
      ),
      reduce: true,
    );
    await tester.pumpWidget(tabs(1));
    await tester.pumpWidget(tabs(0));
    await tester.pump();
    expect(find.text('profile'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a pressed card removed before the finger lifts: no error', (
    tester,
  ) async {
    final shown = ValueNotifier(true);
    await tester.pumpWidget(
      app(
        ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (context, value, _) => value
              ? const PressableScale(child: Text('card'))
              : const SizedBox(),
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.text('card')),
    );
    await tester.pump();
    // Like a list item scrolled away by a fling while still pressed.
    shown.value = false;
    await tester.pump();
    await finger.up();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
