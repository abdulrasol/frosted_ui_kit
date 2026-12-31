import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui_kit/frosted_ui_kit.dart';

const _debounce = Duration(milliseconds: 350);

void main() {
  group('FrostedSearchController', () {
    late List<String> queries;
    late FrostedSearchController controller;

    setUp(() {
      queries = <String>[];
      controller = FrostedSearchController(onQuery: queries.add);
    });

    tearDown(() => controller.dispose());

    testWidgets('reports a query only after the debounce', (tester) async {
      controller.text.text = 'ab';
      await tester.pump(_debounce - const Duration(milliseconds: 1));
      expect(queries, isEmpty);

      await tester.pump(const Duration(milliseconds: 2));
      expect(queries, <String>['ab']);
      expect(controller.query, 'ab');
    });

    testWidgets('restarts the debounce while the user keeps typing', (
      tester,
    ) async {
      controller.text.text = 'a';
      await tester.pump(const Duration(milliseconds: 200));
      controller.text.text = 'ab';
      await tester.pump(const Duration(milliseconds: 200));
      expect(queries, isEmpty);

      await tester.pump(const Duration(milliseconds: 200));
      expect(queries, <String>['ab']);
    });

    testWidgets('trims the text and never repeats the same query', (
      tester,
    ) async {
      controller.text.text = '  ab ';
      await tester.pump(_debounce);
      controller.text.text = 'ab';
      await tester.pump(_debounce);

      expect(queries, <String>['ab']);
    });

    testWidgets('submit reports at once without waiting', (tester) async {
      controller.text.text = 'abc';
      controller.submit();
      expect(queries, <String>['abc']);

      await tester.pump(_debounce);
      expect(queries, <String>['abc']);
    });

    testWidgets('clear and close report an empty query at once', (
      tester,
    ) async {
      controller.open();
      controller.text.text = 'abc';
      await tester.pump(_debounce);
      expect(queries, <String>['abc']);

      controller.close();
      expect(queries, <String>['abc', '']);
      expect(controller.isOpen.value, isFalse);
      expect(controller.hasText.value, isFalse);

      // An empty field that is closed again is silent.
      controller.close();
      expect(queries, <String>['abc', '']);
    });

    testWidgets('only notifies the direction when the script changes', (
      tester,
    ) async {
      final directions = <TextDirection?>[];
      controller.textDirection.addListener(
        () => directions.add(controller.textDirection.value),
      );

      controller.text.text = 'a';
      controller.text.text = 'ab';
      controller.text.text = 'ab م';
      controller.text.text = '';
      await tester.pump(_debounce);

      expect(directions, <TextDirection?>[TextDirection.ltr, null]);
    });

    test('directionOf follows the first strongly directional letter', () {
      expect(FrostedSearchController.directionOf('مرحبا'), TextDirection.rtl);
      expect(FrostedSearchController.directionOf('hello'), TextDirection.ltr);
      expect(FrostedSearchController.directionOf('12 ب'), TextDirection.rtl);
      expect(FrostedSearchController.directionOf('12 a'), TextDirection.ltr);
      expect(FrostedSearchController.directionOf('123'), isNull);
      expect(FrostedSearchController.directionOf(''), isNull);
    });
  });

  group('BaseWidget search', () {
    late List<String> queries;
    late FrostedSearchController controller;

    setUp(() {
      queries = <String>[];
      controller = FrostedSearchController(onQuery: queries.add);
    });

    tearDown(() => controller.dispose());

    Widget buildScreen({
      AppBarScrollBehavior behavior = AppBarScrollBehavior.none,
      TextDirection? direction,
    }) {
      return MaterialApp(
        builder: direction == null
            ? null
            : (context, child) =>
                  Directionality(textDirection: direction, child: child!),
        home: BaseWidget(
          title: 'Payments',
          search: controller,
          appBarScrollBehavior: behavior,
          actions: const [Icon(Icons.tune)],
          child: ListView.builder(
            itemCount: 40,
            itemBuilder: (context, index) =>
                SizedBox(height: 80, child: Text('Item $index')),
          ),
        ),
      );
    }

    testWidgets('shows a search button before the other actions', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());

      expect(find.byTooltip('Search'), findsOneWidget);
      expect(find.byIcon(Icons.tune), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(
        tester.getTopLeft(find.byTooltip('Search')).dx,
        lessThan(tester.getTopLeft(find.byIcon(Icons.tune)).dx),
      );
    });

    testWidgets('does not add a search button without a controller', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BaseWidget(title: 'Plain', child: SizedBox.expand()),
        ),
      );

      expect(find.byTooltip('Search'), findsNothing);
    });

    testWidgets('opens the field in place of the title and closes it again', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      final surfacesBefore = find.byType(BlurredCard).evaluate().length;

      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Payments'), findsNothing);
      expect(find.byIcon(Icons.tune), findsNothing);
      expect(find.byTooltip('Close search'), findsOneWidget);
      // The field reuses the title surface: no extra glass card is added.
      expect(find.byType(BlurredCard).evaluate().length, surfacesBefore);

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump(_debounce);
      expect(queries, <String>['abc']);
      expect(find.byTooltip('Clear search'), findsOneWidget);

      await tester.tap(find.byTooltip('Close search'));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsNothing);
      expect(find.text('Payments'), findsOneWidget);
      expect(queries, <String>['abc', '']);
    });

    testWidgets('the clear button empties the field and keeps it open', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump(_debounce);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();

      expect(controller.text.text, isEmpty);
      expect(controller.isOpen.value, isTrue);
      expect(queries, <String>['abc', '']);
      expect(find.byTooltip('Clear search'), findsNothing);
    });

    testWidgets('system back closes the search before leaving the page', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      expect(controller.isOpen.value, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(controller.isOpen.value, isFalse);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('keeps the bar visible while searching with hideAll', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildScreen(behavior: AppBarScrollBehavior.hideAll),
      );
      double outerSlide() => tester
          .widget<AnimatedSlide>(find.byType(AnimatedSlide).first)
          .offset
          .dy;

      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pump();
      expect(outerSlide(), lessThan(-1));

      // The scroll already hid the bar, so make it visible again, then open.
      await tester.drag(find.byType(ListView), const Offset(0, 50));
      await tester.pump();
      expect(outerSlide(), 0);

      await tester.tap(find.byTooltip('Search'));
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pump();

      expect(find.byType(TextField), findsOneWidget);
      expect(outerSlide(), 0);
    });

    testWidgets('types Arabic right-to-left and Latin left-to-right', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();

      TextDirection? direction() =>
          tester.widget<TextField>(find.byType(TextField)).textDirection;

      expect(direction(), isNull);
      await tester.enterText(find.byType(TextField), 'مرحبا');
      await tester.pump();
      expect(direction(), TextDirection.rtl);

      await tester.enterText(find.byType(TextField), 'hello');
      await tester.pump();
      expect(direction(), TextDirection.ltr);

      // Let the debounce timer finish so no timer is pending at teardown.
      await tester.pump(const Duration(milliseconds: 400));
    });
  });

  group('FrostedSearchOptions', () {
    late FrostedSearchController controller;

    setUp(() => controller = FrostedSearchController(onQuery: (_) {}));

    tearDown(() => controller.dispose());

    Widget buildScreen(
      FrostedSearchOptions options, {
      String? hint,
      FrostedSearchController? override,
    }) {
      return MaterialApp(
        home: BaseWidget(
          title: 'Payments',
          search: override ?? controller,
          searchHint: hint,
          searchOptions: options,
          actions: const [Icon(Icons.tune)],
          child: const SizedBox.expand(),
        ),
      );
    }

    testWidgets('custom icons and tooltips replace the defaults', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildScreen(
          const FrostedSearchOptions(
            searchIcon: Icons.manage_search_rounded,
            closeIcon: Icons.cancel_outlined,
            fieldIcon: Icons.person_search,
            clearIcon: Icons.backspace_outlined,
            openTooltip: 'Find',
            closeTooltip: 'Done',
            clearTooltip: 'Wipe',
          ),
        ),
      );

      expect(find.byIcon(Icons.manage_search_rounded), findsOneWidget);
      expect(find.byTooltip('Find'), findsOneWidget);
      expect(find.byIcon(Icons.search_rounded), findsNothing);

      await tester.tap(find.byTooltip('Find'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
      expect(find.byTooltip('Done'), findsOneWidget);
      expect(find.byIcon(Icons.person_search), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);
      expect(find.byTooltip('Wipe'), findsOneWidget);

      // Let the debounce timer finish so no timer is pending at teardown.
      await tester.pump(const Duration(milliseconds: 400));
    });

    testWidgets('hint resolves from searchHint, then options, then default', (
      tester,
    ) async {
      String? hintOf() =>
          tester.widget<TextField>(find.byType(TextField)).decoration!.hintText;

      await tester.pumpWidget(buildScreen(const FrostedSearchOptions()));
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      expect(hintOf(), 'Search');
      controller.close();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        buildScreen(const FrostedSearchOptions(hint: 'From options')),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(hintOf(), 'From options');
      controller.close();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        buildScreen(
          const FrostedSearchOptions(hint: 'From options'),
          hint: 'Direct',
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(hintOf(), 'Direct');
      controller.close();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        buildScreen(const FrostedSearchOptions(), hint: ''),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(hintOf(), isNull);
    });

    testWidgets('the field icon and the clear button can be hidden', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildScreen(
          const FrostedSearchOptions(
            showFieldIcon: false,
            showClearButton: false,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();

      expect(find.byIcon(Icons.search_rounded), findsNothing);
      expect(find.byTooltip('Clear search'), findsNothing);
      // The close button of the bar still works.
      await tester.tap(find.byTooltip('Close search'));
      await tester.pumpAndSettle();
      expect(controller.isOpen.value, isFalse);
    });

    testWidgets('the search button can be placed after the actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildScreen(
          const FrostedSearchOptions(
            buttonPlacement: FrostedSearchButtonPlacement.last,
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.byIcon(Icons.tune)).dx,
        lessThan(tester.getTopLeft(find.byTooltip('Search')).dx),
      );
    });

    testWidgets('custom buttons receive the open and close callbacks', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildScreen(
          FrostedSearchOptions(
            searchButtonBuilder: (context, onPressed) => GestureDetector(
              key: const ValueKey('my-search'),
              onTap: onPressed,
              child: const Icon(Icons.abc),
            ),
            closeButtonBuilder: (context, onPressed) => GestureDetector(
              key: const ValueKey('my-close'),
              onTap: onPressed,
              child: const Icon(Icons.done),
            ),
          ),
        ),
      );

      expect(find.byTooltip('Search'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('my-search')));
      await tester.pumpAndSettle();
      expect(controller.isOpen.value, isTrue);

      expect(find.byTooltip('Close search'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('my-close')));
      await tester.pumpAndSettle();
      expect(controller.isOpen.value, isFalse);
    });

    testWidgets('keyboard options reach the text field', (tester) async {
      await tester.pumpWidget(
        buildScreen(
          const FrostedSearchOptions(
            textInputAction: TextInputAction.go,
            keyboardType: TextInputType.number,
            textCapitalization: TextCapitalization.words,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textInputAction, TextInputAction.go);
      expect(field.keyboardType, TextInputType.number);
      expect(field.textCapitalization, TextCapitalization.words);
    });

    testWidgets('autofocus can be turned off on the controller', (
      tester,
    ) async {
      final quiet = FrostedSearchController(onQuery: (_) {}, autofocus: false);
      addTearDown(quiet.dispose);

      await tester.pumpWidget(
        buildScreen(const FrostedSearchOptions(), override: quiet),
      );
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      expect(quiet.isOpen.value, isTrue);
      expect(quiet.focusNode.hasFocus, isFalse);

      await tester.pumpWidget(buildScreen(const FrostedSearchOptions()));
      controller.open();
      await tester.pumpAndSettle();
      expect(controller.focusNode.hasFocus, isTrue);
    });

    test('copyWith keeps unspecified values', () {
      const base = FrostedSearchOptions(
        hint: 'Find',
        showClearButton: false,
        buttonPlacement: FrostedSearchButtonPlacement.last,
      );
      final copy = base.copyWith(searchIcon: Icons.search);

      expect(copy.hint, 'Find');
      expect(copy.showClearButton, isFalse);
      expect(copy.buttonPlacement, FrostedSearchButtonPlacement.last);
      expect(copy.searchIcon, Icons.search);
    });
  });
}
