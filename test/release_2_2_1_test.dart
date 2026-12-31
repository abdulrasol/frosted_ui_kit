import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui_kit/frosted_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget home, {String locale = 'en'}) => FrostedPerformance.fromData(
  data: FrostedPerformance.full,
  child: MaterialApp(
    locale: Locale(locale),
    localizationsDelegates: FrostedAppLocalizations.localizationsDelegates,
    supportedLocales: FrostedAppLocalizations.supportedLocales,
    home: home,
  ),
);

Widget _center(Widget child) => Scaffold(body: Center(child: child));

void main() {
  group('authentication without a backend', () {
    test('refuses every request', () async {
      final controller = AuthController.unconfigured();
      addTearDown(controller.dispose);

      expect(await controller.login(email: 'a@b.c', password: 'x'), isFalse);
      expect(controller.currentUser, isNull);
      expect(controller.feedback, AuthFeedback.notConfigured);
      expect(await controller.requestPasswordReset(email: 'a@b.c'), isFalse);
      expect(await controller.confirmEmailVerification(token: 't'), isFalse);
      expect(
        await controller.confirmPasswordReset(
          token: 't',
          password: 'p',
          passwordConfirm: 'p',
        ),
        isFalse,
      );
      expect(
        await controller.register(
          const RegisterRequestModel(
            name: 'n',
            email: 'a@b.c',
            password: 'p',
            passwordConfirm: 'p',
          ),
        ),
        isFalse,
      );
    });

    test('the old create() factory no longer accepts credentials', () async {
      // ignore: deprecated_member_use_from_same_package
      final controller = AuthController.create();
      addTearDown(controller.dispose);
      expect(await controller.login(email: 'a@b.c', password: 'x'), isFalse);
    });

    testWidgets('AuthScreen never reports a successful sign-in', (
      tester,
    ) async {
      var signedIn = false;
      await tester.pumpWidget(
        _app(AuthScreen(onLoginSuccess: () => signedIn = true)),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(EditableText).hitTestable();
      await tester.enterText(fields.at(0), 'anyone@example.com');
      await tester.enterText(fields.at(1), 'anything');
      final button = find.widgetWithText(AppButton, 'Sign In').hitTestable();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(signedIn, isFalse);
      expect(find.text('Sign-in is not available yet.'), findsOneWidget);
    });
  });

  group('glass margin', () {
    for (final (name, surface) in <(String, Widget)>[
      (
        'BlurredCard',
        const BlurredCard(
          width: 100,
          height: 100,
          margin: EdgeInsets.all(20),
          child: SizedBox(),
        ),
      ),
      (
        'CircleButton',
        const CircleButton(
          size: 100,
          icon: Icons.add,
          margin: EdgeInsets.all(20),
          onPressed: null,
        ),
      ),
      (
        'waterDrop AppButton',
        const AppButton(
          title: 'x',
          width: 100,
          height: 100,
          style: AppButtonStyle.waterDrop,
          margin: EdgeInsets.all(20),
        ),
      ),
    ]) {
      testWidgets('is not blurred by $name', (tester) async {
        await tester.pumpWidget(_app(_center(surface)));
        expect(
          tester.getSize(find.byType(BackdropFilter)),
          const Size(100, 100),
        );
        expect(
          tester.getSize(find.byWidget(surface)),
          const Size(140, 140),
          reason: 'The outer size must not change.',
        );
      });
    }
  });

  group('FrostedNavigationBottomBar', () {
    late FrostedNavbarController controller;
    late List<int> taps;

    setUp(() {
      controller = FrostedNavbarController();
      taps = [];
    });
    tearDown(() => controller.dispose());

    FrostedNavigationBottomBar bar({Key? key}) => FrostedNavigationBottomBar(
      key: key,
      controller: controller,
      onTabChanged: taps.add,
      items: const [
        FrostedNavbarItem(icon: Icons.home, title: 'Home'),
        FrostedNavbarItem(
          icon: Icons.mail,
          semanticLabel: 'Inbox',
          badgeCount: 3,
        ),
      ],
    );

    testWidgets('exposes buttons with selection to screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_center(bar())));
      final home = tester.getSemantics(find.bySemanticsLabel('Home'));
      final inbox = tester.getSemantics(find.bySemanticsLabel('Inbox'));
      expect(home.flagsCollection.isButton, isTrue);
      expect(home.flagsCollection.isSelected, Tristate.isTrue);
      expect(inbox.flagsCollection.isSelected, Tristate.isFalse);
      expect(inbox.value, '3');

      tester.semantics.tap(find.semantics.byLabel('Inbox'));
      await tester.pumpAndSettle();
      expect(controller.selectedIndex, 1);
      expect(taps, [1]);
      handle.dispose();
    });

    testWidgets('works with the keyboard and with taps', (tester) async {
      await tester.pumpWidget(_app(_center(bar())));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(taps, [1]);
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(taps, [1, 0]);
    });

    testWidgets('accepts a GlobalKey', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(_app(_center(bar(key: key))));
      expect(tester.takeException(), isNull);
      expect(key.currentWidget, isA<FrostedNavigationBottomBar>());
    });
  });

  testWidgets('floating action buttons accept a GlobalKey', (tester) async {
    final icon = GlobalKey();
    final extended = GlobalKey();
    await tester.pumpWidget(
      _app(
        _center(
          Column(
            children: [
              AppFloatingActionButton(
                key: icon,
                icon: Icons.add,
                onPressed: () {},
              ),
              AppFloatingActionButton(
                key: extended,
                title: 'Add',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('BaseWidget keeps content and the button above the bar', (
    tester,
  ) async {
    final controller = FrostedNavbarController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        BaseWidget(
          bottomNavigationBar: FrostedNavigationBottomBar(
            controller: controller,
            items: const [FrostedNavbarItem(icon: Icons.home, title: 'Home')],
          ),
          floatingActionButton: AppFloatingActionButton(
            icon: Icons.add,
            onPressed: () {},
          ),
          child: ListView(
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 50, child: Text('Row $i')),
            ],
          ),
        ),
      ),
    );
    final barTop = tester
        .getTopLeft(find.byType(FrostedNavigationBottomBar))
        .dy;
    expect(barTop, greaterThan(400), reason: 'The bar keeps its own height.');
    expect(
      tester.getBottomLeft(find.byType(AppFloatingActionButton)).dy,
      lessThanOrEqualTo(barTop),
    );
    expect(
      tester.getBottomLeft(find.byType(ListView)).dy,
      600,
      reason: 'Content still extends behind the glass.',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.text('Row 39')).dy,
      lessThanOrEqualTo(barTop),
    );
  });

  testWidgets('a centered bottom widget keeps its natural height', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const BaseWidget(
          bottomNavigationBar: Center(child: SizedBox(height: 40, width: 40)),
          child: SizedBox(),
        ),
      ),
    );
    expect(tester.getSize(find.byType(Center)).height, 40);
  });

  testWidgets('icon-only floating button follows its style and color', (
    tester,
  ) async {
    Future<CircleButton> pump(AppButtonStyle style, [Color? color]) async {
      await tester.pumpWidget(
        _app(
          _center(
            AppFloatingActionButton(
              icon: Icons.add,
              style: style,
              backgroundColor: color,
              onPressed: () {},
            ),
          ),
        ),
      );
      return tester.widget<CircleButton>(find.byType(CircleButton));
    }

    final colored = await pump(AppButtonStyle.colored, Colors.red);
    expect(colored.style, CircleButtonStyle.solid);
    expect(colored.glassColor, Colors.red);

    final outlined = await pump(AppButtonStyle.outlined);
    expect(outlined.glassColor, Colors.transparent);
    expect(outlined.borderColor, isNotNull);

    final text = await pump(AppButtonStyle.text);
    expect(text.glassColor, Colors.transparent);
    expect(text.borderColor, isNull);

    final drop = await pump(AppButtonStyle.waterDrop, Colors.red);
    expect(drop.style, CircleButtonStyle.waterDrop);
    expect(drop.glassColor, Colors.red);

    final glass = await pump(AppButtonStyle.glass);
    expect(glass.style, CircleButtonStyle.waterDrop);
  });

  test('the unused brand image is not bundled into apps', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(
      manifest.listAssets().where((asset) => asset.contains('brand')),
      isEmpty,
    );
  });

  group('Arabic text', () {
    testWidgets('covers preset fields and keeps custom labels', (tester) async {
      await tester.pumpWidget(
        _app(
          _center(
            Column(
              children: [
                AppTextField.email(),
                AppTextField.password(),
                AppTextField.name(),
                AppTextField.email(label: 'Work address'),
              ],
            ),
          ),
          locale: 'ar',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('البريد الإلكتروني'), findsOneWidget);
      expect(find.text('كلمة المرور'), findsOneWidget);
      expect(find.text('الاسم'), findsOneWidget);
      expect(find.text('Work address'), findsOneWidget);
    });

    testWidgets('covers loading button states', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = FrostLoadingButtonController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _center(
            FrostLoadingButton(
              controller: controller,
              title: 'x',
              onPressed: () {},
            ),
          ),
          locale: 'ar',
        ),
      );
      await tester.pumpAndSettle();
      controller.success();
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('اكتمل'), findsOneWidget);
      controller.error();
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('فشلت العملية'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('covers sign-in title and feedback', (tester) async {
      final controller = AuthController.demo();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(AuthScreen(controller: controller), locale: 'ar'),
      );
      await tester.pumpAndSettle();
      expect(find.text('المصادقة'), findsOneWidget);
      final result = controller.login(email: 'a@b.c', password: 'x');
      await tester.pump(const Duration(seconds: 1));
      expect(await result, isTrue);
      await tester.pump();
      expect(find.text('مرحباً بعودتك، Demo User!'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });
}
