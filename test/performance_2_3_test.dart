import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui_kit/frosted_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(
  Widget home, {
  FrostedPerformanceData data = FrostedPerformance.full,
  bool highContrast = false,
}) => FrostedPerformance.fromData(
  data: data,
  child: MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(highContrast: highContrast),
      child: child!,
    ),
    home: home,
  ),
);

/// Backdrop copies the engine must make: each group and strength counts once.
int _blurs(WidgetTester tester) => tester
    .renderObjectList<RenderBackdropFilter>(find.byType(BackdropFilter))
    .map(
      (r) => r.backdropKey == null ? r : (r.backdropKey, "${r.filterConfig}"),
    )
    .toSet()
    .length;

Widget _cards(int count) => ListView(
  children: [
    for (var i = 0; i < count; i++)
      BlurredCard(height: 60, child: Text('Card $i')),
  ],
);

void main() {
  group('shared blur', () {
    testWidgets('a group draws all cards from one blur', (tester) async {
      await tester.pumpWidget(_app(Scaffold(body: _cards(8))));
      expect(_blurs(tester), 8);
      await tester.pumpWidget(
        _app(Scaffold(body: FrostedGlassGroup(child: _cards(8)))),
      );
      expect(find.byType(BackdropFilter), findsNWidgets(8));
      expect(_blurs(tester), 1);
    });

    testWidgets('a sample screen stays within its blur budget', (tester) async {
      final controller = FrostedNavbarController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          BaseWidget(
            title: 'Photos',
            actions: [
              CircleButton(icon: Icons.search, onPressed: () {}),
              CircleButton(icon: Icons.settings, onPressed: () {}),
            ],
            bottomNavigationBar: FrostedNavigationBottomBar(
              controller: controller,
              items: const [FrostedNavbarItem(icon: Icons.home, title: 'Home')],
            ),
            child: FrostedGlassGroup(child: _cards(8)),
          ),
        ),
      );
      // App bar, page content, navigation bar.
      expect(_blurs(tester), 3);
    });

    test('default strengths come in exactly two values', () {
      const t = FrostedThemeData.defaults;
      expect(
        {t.glassBlur, t.appBarBlur, t.inputBlur, t.tabsBlur},
        {FrostedThemeData.controlBlur},
      );
      expect(
        {t.navigationBlur, t.sheetBlur, t.dialogBlur},
        {FrostedThemeData.overlayBlur},
      );
    });
  });

  group('solid surfaces', () {
    void expectSolid(WidgetTester tester, Type type) {
      expect(find.byType(BackdropFilter), findsNothing);
      final base = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(type),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((base.decoration as BoxDecoration).color!.a, 1);
    }

    testWidgets('FrostedSolidScope covers cards and buttons', (tester) async {
      for (final child in <Widget>[
        const BlurredCard(color: Color(0x22FF0000), child: Text('x')),
        CircleButton(icon: Icons.add, onPressed: () {}),
      ]) {
        await tester.pumpWidget(
          _app(Scaffold(body: FrostedSolidScope(child: child))),
        );
        await tester.pumpAndSettle();
        expectSolid(tester, child.runtimeType);
      }
    });

    testWidgets('high contrast wins over an explicit blur scope', (
      tester,
    ) async {
      const card = Scaffold(body: BlurredCard(child: Text('x')));
      await tester.pumpWidget(_app(card));
      expect(find.byType(BackdropFilter), findsOneWidget);
      await tester.pumpWidget(_app(card, highContrast: true));
      expectSolid(tester, BlurredCard);
    });

    testWidgets('keeps size and position', (tester) async {
      const card = BlurredCard(
        margin: EdgeInsets.all(9),
        padding: EdgeInsets.all(7),
        child: SizedBox(width: 50, height: 40),
      );
      Rect rect() => tester.getRect(find.byWidget(card.child));
      await tester.pumpWidget(_app(const Scaffold(body: Center(child: card))));
      final before = rect();
      await tester.pumpWidget(
        _app(
          const Scaffold(body: Center(child: card)),
          data: FrostedPerformance.solid,
        ),
      );
      await tester.pumpAndSettle();
      expect(rect(), before);
    });
  });

  group('automatic mode', () {
    const fast = Duration(milliseconds: 4);
    const slow = Duration(milliseconds: 40);

    test('budget ignores warm-up and occasional slow frames', () {
      final budget = FrostedFrameBudget(windowSize: 10, warmUpFrames: 5);
      var tripped = false;
      for (var i = 0; i < 5; i++) {
        tripped |= budget.add(slow);
      }
      for (var i = 0; i < 40; i++) {
        tripped |= budget.add(i % 5 == 0 ? slow : fast);
      }
      expect(tripped, isFalse);
      for (var i = 0; i < 10; i++) {
        tripped |= budget.add(slow);
      }
      expect(tripped, isTrue);
    });

    testWidgets('steps down to lite, reports it, and never goes back up', (
      tester,
    ) async {
      final changes = <FrostedPerformanceData>[];
      await tester.pumpWidget(
        FrostedAutoPerformance(
          initial: FrostedPerformance.full,
          onChanged: changes.add,
          child: const MaterialApp(
            home: Scaffold(body: BlurredCard(child: Text('x'))),
          ),
        ),
      );
      final state = tester.state<FrostedAutoPerformanceState>(
        find.byType(FrostedAutoPerformance),
      );
      for (var i = 0; i < 6; i++) {
        state.addRasterTimes(List.filled(120, slow));
        await tester.pump();
      }
      expect(changes, [FrostedPerformance.balanced, FrostedPerformance.lite]);
      expect(find.byType(BackdropFilter), findsNothing);
      state.addRasterTimes(List.filled(400, fast));
      await tester.pump();
      expect(state.data, FrostedPerformance.lite);
    });
  });

  testWidgets('hiding and collapsing the app bar never fades glass', (
    tester,
  ) async {
    for (final behavior in [
      AppBarScrollBehavior.hideAll,
      AppBarScrollBehavior.collapseTitle,
    ]) {
      await tester.pumpWidget(
        _app(
          BaseWidget(
            key: ValueKey(behavior),
            title: 'Title',
            appBarScrollBehavior: behavior,
            child: _cards(40),
          ),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        for (final fade in tester.renderObjectList<RenderOpacity>(
          find.descendant(
            of: find.byType(FrostedAppBar),
            matching: find.byType(Opacity),
          ),
        )) {
          expect(fade.opacity, anyOf(0, 1));
        }
        expect(find.byType(AnimatedOpacity), findsNothing);
      }
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(find.text('Title')).dy, lessThan(0));
    }
  });
}
