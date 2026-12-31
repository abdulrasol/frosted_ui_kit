# Migration Guide

This guide describes the safe migration path for existing `frosted_ui_kit`
applications. Deprecated APIs stay available until the next major version, so
migrations can be applied incrementally.

Release sections come first, newest at the top. Coming from the `floating_kit`
package instead? Read [Migrating from floating_kit](MIGRATING_FROM_FLOATING_KIT.md).

## 2.2.0 to 2.2.1

Most applications only need to upgrade the version. Check these points:

| If your application | Then |
| --- | --- |
| Shows `AuthScreen` or `AuthView` without a `controller` | Pass one. Requests are now refused, because the built-in mock accepted any credentials. |
| Calls `AuthController.create()` | Use `AuthController(repository: ...)`. In examples and tests, use `AuthController.demo()`. |
| Adds its own bottom space for the bar inside `BaseWidget` | Remove it where the space is now doubled. |
| Uses an icon-only `AppFloatingActionButton` with a `style` | Check its look. The style and `backgroundColor` were ignored before. |
| Reads `loadingLabel`, `successLabel` or `errorLabel` from a loading button | The type is now `String?`. Null means the localized default. |
| Loads `packages/frosted_ui_kit/assets/brand/frosted_ui_kit_logo.png` | Copy the image into your application. It is no longer bundled. |

### Connect the sign-in screen

```dart
// Before: accepted any email and password.
const AuthScreen()

// After
final controller = AuthController(repository: MyAuthRepository());

AuthScreen(controller: controller)
```

The widget that creates the controller must also dispose it. After a successful
request, the screen now shows its confirmation message. It was cleared too early
before and never appeared.

### Content above the navigation bar

`BaseWidget` now places `bottomNavigationBar` in the scaffold. The body still
extends behind the glass, and its `MediaQuery` bottom padding includes the bar:

- `ListView`, `GridView` and `SafeArea` leave room by themselves.
- A scroll view with an explicit `padding` replaces that room. Read
  `MediaQuery.paddingOf(context).bottom` **below** `BaseWidget`, for example in a
  `Builder`, and add it to your padding.
- The floating button and snack bars sit above the bar.
- The keyboard now covers the bar. Before, the bar moved up with it.

### Margins

`margin` on `BlurredCard`, `CircleButton` and `AppButton` is no longer blurred. Sizes
and positions stay the same.

### Text

The default labels of `AppTextField.email`, `.password` and `.name`, and the status
labels of loading buttons, follow the active locale when
`FrostedAppLocalizations.delegate` is registered. Labels you pass are not changed,
except the exact English defaults (for example `'Email'` on an email field), which are
treated as "not customized".

## Import boundary

Use the package entry point for application code:

```dart
import 'package:frosted_ui_kit/frosted_ui_kit.dart';
```

Do not import `lib/src/...` paths directly. They are implementation details and
may change without preserving private structure.

## Naming corrections

Replace legacy spellings when touching a file:

| Before | After |
| --- | --- |
| `CricleButton` | `CircleButton` |
| `BluredCard` | `BlurredCard` |
| `bluredCard(...)` | `blurredCard(...)` |
| `FrostedNavigationButtomBar` | `FrostedNavigationBottomBar` |

The old names remain available in 2.x and have the same behavior.

## Performance configuration

Wrap the application or a subtree in `FrostedPerformance` when you need an
explicit rendering policy:

```dart
FrostedPerformance.fromData(
  data: FrostedPerformance.android,
  child: MaterialApp(home: MyHomePage()),
)
```

Use `full` for maximum glass fidelity, `balanced` for reduced blur, `android`
for scrolling-heavy Android screens without backdrop readback, and `lite` for
the lowest raster cost. Changing the preset does not change layout or
semantics.

## Buttons

Visual appearance and action meaning are independent. Keep destructive meaning
explicit when changing button styles:

```dart
FrostedButton.destructive(
  label: 'Delete',
  onPressed: deleteItem,
)
```

Use `FrostedAsyncButton` for a Future-returning action when loading, success,
error, repeat-tap prevention, and mounted checks should be managed by the
widget. Keep `FrostLoadingButtonController` for manual state transitions.

## Dialogs and bottom sheets

The shared adaptive surface layout now handles narrow screens, large text,
keyboard insets, scrollable content, and destructive action emphasis. Existing
dialog and bottom-sheet helpers remain source-compatible. Prefer the shared
helpers over direct `showDialog` or `showModalBottomSheet` calls when adopting
the kit's visual and accessibility behavior.

## App bars and navigation

`BaseWidget.hideAppBarOnScroll` and `appBarScrollBehavior` are opt-in. Existing
screens keep the previous always-visible app bar behavior unless a scroll mode
is explicitly selected.

## Release checklist

Before upgrading a production app:

1. Run `flutter analyze` and the application test suite.
2. Check RTL, large text, keyboard, and narrow-screen modal layouts.
3. Run a profile scroll test on representative Android and iOS hardware.
4. Replace deprecation warnings incrementally.
5. Review `CHANGELOG.md` for visual or behavior changes in the target release.
