## 2.3.0

See the [migration guide](https://github.com/abdulrasol/frosted_ui_kit/blob/main/doc/MIGRATION_GUIDE.md)
for the small visual changes.

* **Performance**: Added `FrostedGlassGroup`, which draws neighboring glass
  surfaces from one shared blur. The app bar uses it for its title and buttons.
* **Performance**: Blur defaults are reduced from seven strengths to two, so
  surfaces can share a blur: `FrostedThemeData.controlBlur` (8) and
  `FrostedThemeData.overlayBlur` (16).
* **Performance**: Added `FrostedSolidScope` and `FrostedPerformance.solid` for
  scrolling content without blur.
* **Performance**: Added `FrostedAutoPerformance`, which lowers the blur when
  frames are slow.
* **Performance**: The app bar and dialogs no longer fade their glass.
* **Accessibility**: Surfaces turn solid when the platform asks for high
  contrast.
* **Theme**: Glass buttons and `FrostedListSection` follow `glassBlur` instead of
  a fixed 10. Their `sigmaX` and `sigmaY` are nullable.
* **AI agents**: Added package skills in `skills/` and a generated
  `doc/WIDGET_LIST.md`, both checked by tests.

## 2.2.1

See the [migration guide](https://github.com/abdulrasol/frosted_ui_kit/blob/main/doc/MIGRATION_GUIDE.md)
before upgrading.

* **Security**: `AuthScreen` and `AuthView` without a `controller` now refuse
  every request. They used an in-memory mock that accepted any credentials.
  `AuthController.create()` behaves the same and is deprecated;
  `AuthController.demo()` is the explicit mock for examples and tests.
* **Fix**: `margin` on `BlurredCard`, `CircleButton` and `AppButton` is no longer
  blurred.
* **Fix**: `BaseWidget` keeps the floating button, snack bars, and the end of
  lists above `bottomNavigationBar`.
* **Fix**: `FrostedNavigationBottomBar` and `AppFloatingActionButton` accept a
  `GlobalKey`. `cricleButton` and `bluredCard` pass their `key` on.
* **Fix**: Icon-only `AppFloatingActionButton` follows `style` and
  `backgroundColor`.
* **Fix**: Sign-in screens show their success message, which was cleared before
  it appeared.
* **Accessibility**: Navigation items are buttons with a selected state for
  screen readers, and work with the keyboard. Added
  `FrostedNavbarItem.semanticLabel` for icon-only items.
* **Localization**: Preset field labels, loading button states, and all sign-in
  messages are available in English and Arabic. Added `AuthController.feedback`.
* **Size**: The 1.5 MB logo is no longer bundled into applications.
* **Docs**: Added `doc/MIGRATING_FROM_FLOATING_KIT.md` and corrected old names.

## 2.2.0

* **Feature**: `BaseWidget` can now shape its top gradient with
  `statusBarGradientAnchor` (`screenTop`, `appBarTop`, `appBarCenter`,
  `appBarBottom`), `statusBarGradientHeight`, `statusBarGradientOpacity` and
  `statusBarGradientColor`. Defaults keep the previous look.

## 2.1.0

* **Feature**: Added a standard page search for the app bar. Pass a
  `FrostedSearchController` as `search` (and optionally `searchHint`) to
  `BaseWidget` or `FrostedAppBar`: the bar adds a search button as its first
  action, the field replaces the title inside the same glass card (no extra
  backdrop blur), the system back gesture closes the search first, and
  `BaseWidget` keeps the bar visible while searching even with `hideAll` or
  `collapseTitle`.
* **Customization**: Every part of the search is optional through
  `FrostedSearchOptions`: placeholder, icons (open, close, field, clear),
  tooltips, hiding the field icon or clear button, button placement
  (`first`/`last`), fully custom open/close buttons, text and hint styles, and
  keyboard settings. `FrostedSearchController(autofocus:)` controls whether
  opening raises the keyboard.
* **Performance**: The controller debounces typing with one `Timer`, reports the
  trimmed query only when it changed, and exposes `isOpen`, `hasText`, and
  `textDirection` as `ValueNotifier`s, so typing never rebuilds the page.
* **Localization**: Added `searchHint`, `searchOpen`, `searchClose`, and
  `searchClear` in English and Arabic.
* **Docs/Example**: Added `doc/FROSTED_SEARCH.md` and the **Search** page in the
  example catalog.

## 2.0.3

* Migrated Cupertino component imports to `package:cupertino_ui` to ensure seamless compatibility with Flutter 3.50+ on CI runners.
* Integrated `material_ui` and `cupertino_ui` localization delegates directly into `FrostedAppLocalizations` to eliminate deprecation warnings on Flutter 3.50+.

## 2.0.2

* Migrated Material component imports to `package:material_ui` to ensure seamless compatibility with Flutter 3.47+ and resolve deprecated member warnings.
* Updated `FrostedAppLocalizations` to properly integrate with `material_ui` and `cupertino_ui` localization delegates across supported locales (Arabic and English).
* Refined example catalog test and runtime dependencies for consistent localization support.

## 2.0.1

* Fixed app-bar flicker during top overscroll by honoring movement thresholds
  and ignoring direction-only, nested and horizontal scroll notifications.
* Unified glass rendering-mode precedence across cards and water-drop controls;
  explicit Full/Balanced now enable Android blur. Local performance scopes are
  captured by dialog and bottom-sheet routes.
* Expanded `cupertino_icons` compatibility to `>=1.0.8 <3.0.0`, including 2.0.0,
  without forcing existing consumers to upgrade immediately.

## 2.0.0

* **Breaking release**: Promoted the modern `Frosted UI Kit` API, theme
  tokens, adaptive modal foundations, performance presets, and accessibility
  improvements to the 2.0 stable line. Deprecated legacy names remain
  available for compatibility and are documented in the migration guide.
* **Branding**: Added the Frosted UI Kit glass-droplet logo and synchronized
  package and example-app brand assets across Android, iOS, macOS, and web.
* **API**: Added `FrostedThemeData`, `FrostedPerformance`, `FrostedButton`,
  `FrostedIconButton`, `FrostedAsyncButton`, and the optional `auth.dart`
  entry point for simpler adoption.
* **Stepper**: Added optional `stepBuilder` support for numbers, icons,
  images, Lottie, or any bounded custom widget, with completed/current/upcoming
  step state and accessibility semantics.
* **Modals**: Unified Dialog and BottomSheet adaptive layout for narrow
  screens, large text, keyboard insets, and destructive actions.
* **UI**: Added selected-state styling for list tiles and tabs, improved
  glass surface consistency, and refined the light/dark visual system.
* **Performance**: Added Android-friendly transparency fallbacks, shared
  surface tokens, repaint isolation, and documented profile baselines for
  Android and iOS.

* **API stability**: Added correctly-spelled `FrostedNavigationBottomBar` and
  deprecated the legacy `CricleButton`, `BluredCard`, and `Cards.bluredCard`
  names without removing them. Existing behavior remains compatible.
* **Tooling**: Added GitHub Actions CI for formatting, analysis, package and
  example tests, and pub package validation.
* **UI fix**: Aligned the default app-bar title surface with the shared
  water-drop control treatment on Android without changing custom colors.

## 1.2.0

* **Modals**: Unified Dialog and BottomSheet header/body/actions layout with responsive action stacking, keyboard-aware sheet sizing, localized default dialog actions, and destructive roles.
* **Performance**: Modal surfaces keep one shared blur, honor `FrostedPerformance.lite`, and use hard-edge sheet clipping by default for lower-end devices.
* **API**: Added `FrostedAsyncButton`, which owns Future loading, success, error, repeat-tap prevention, mounted checks, and optional error reporting without requiring a controller.
* **API**: Added `FrostedActionRole` so primary, secondary, and destructive meaning is independent from `AppButtonStyle`. Added `FrostedButton.destructive` and action-role theme tokens; existing buttons remain primary by default.
* **Feature**: Added `BaseWidget.hideAppBarOnScroll` and `appBarScrollBehavior` (`AppBarScrollBehavior.hideAll`, `AppBarScrollBehavior.collapseTitle`, and `AppBarScrollBehavior.none`) to allow the default floating `FrostedAppBar` to hide or collapse on downward scroll and reappear on upward scroll with smooth transitions and hysteresis control.
* **Feature**: Added subtle status bar background gradient via `BaseWidget.showStatusBarGradient` to improve legibility of system status bar icons when content scrolls underneath.
* **UI**: Refined the light status-bar gradient with a more visible dark tint toward the top instead of adding a pale scaffold-colored veil; dark-mode rendering is unchanged.
* **Fix**: Prevented bottom-edge bounce and ballistic settling from revealing a scroll-hidden app bar; real upward content movement still reveals it.
* **UI**: Introduced `CircleButtonStyle.waterDrop` as the default style for `CircleButton`, featuring a low-sigma liquid glass blur, animated press scaling, tooltips, and full accessibility semantics. Added support for `selected`, `selectedColor`, and `selectedIconColor`.
* **UI**: Added `AppButtonStyle.waterDrop` styling option for `AppButton`.
* **Fix**: Dialogs (`AppDialog`) are now fully keyboard-aware and scrollable with `SingleChildScrollView` constrained by viewport insets, preventing them from being obscured by on-screen keyboards. Added entrance scale/fade animation, `isDestructive` option on warning dialogs, and `autofocus` on input dialogs.
* **Loading UX**: `FrostLoadingButton` now preserves its width while loading by default, utilizes a compact indicator, and exposes accessible state labels (`loadingLabel`, `successLabel`, `errorLabel`). Added `collapseOnLoading: true` for the legacy collapsing behavior.
* **Performance**: Optimized floating navigation bar rendering by isolating repaints with `RepaintBoundary` and refined safe area padding.

## 1.1.5

* **Feature**: Added `Key? key` support to all widgets and mixin generator methods (`appButton`, `textField`, `showAppBottomSheet`, etc.) to fully support in-app tutorials, interactive tours (e.g., `showcaseview`), and automated testing.

## 1.1.4

* **Fix**: Renamed the generated localization class from `AppLocalizations` to `FrostedAppLocalizations` to prevent naming conflicts with applications that import this package and also use their own Flutter localizations.

## 1.1.3

* **UI Polish**: Fixed the Alpha Transparency fallback on Android to use a semi-solid `surface` color (`0.85` opacity) instead of a highly transparent `primaryColor` (`0.15` opacity). This ensures readable text and a luxurious frosted-like feel (similar to Telegram) on low-end devices without hardware blur.

## 1.1.2

* **Fix**: Shortened package description in `pubspec.yaml` to meet pub.dev scoring requirements (under 180 characters) to achieve 160/160 pub points.

## 1.1.1

* **Fix**: Updated README to properly render the demo GIF on pub.dev using standard Markdown and an absolute GitHub raw URL.

## 1.1.0

* **Smart Platform Adaptation**: `BlurredCard` now intelligently auto-adapts to the platform. It uses smooth hardware-accelerated `BackdropFilter` on iOS, and seamlessly falls back to smooth Alpha Transparency (`disableBlur: true`) on Android to maintain Telegram-like 60fps fluidity on all device tiers.
* **Performance Optimizations**: Reduced default blur sigma values to `5.0` and changed default `clipBehavior` to `Clip.hardEdge` for significantly better rendering performance.
* **Feature**: Added `onTabChanged` global callback to `FrostedNavigationButtomBar` for easier tab state management.

## 1.0.2

* Added GIF demo to the pub.dev main page.
* Exported `AuthScreen` as part of the public API and extracted `AuthView` for inline embedding.
* Fixed button animations and padding for `AppButton`, `CricleButton`, and `FrostLoadingButton`.
* Added feature flags and custom widget overrides (e.g., `customLoginButton`) to `AuthScreen` to allow disabling or customizing specific authentication flows.

## 1.0.1

* Updated README with full documentation URL and complete example code.

## 1.0.0

* Initial release of the `frosted_ui_kit` package.
* Added standard UI components: Glass Cards, Action Buttons, Sliding Tabs, Bottom Sheets, Inputs, Dialogs, Loading Indicator, List Tiles, and Stepper.
* Included generic Authentication module UI screens.
