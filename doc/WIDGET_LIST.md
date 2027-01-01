# Widget List

Generated from the source by `dart run tool/widget_list.dart`. Do not edit by hand.
For examples and every parameter, see the [catalog](FROSTED_UI_KIT.md).

| Widget | Use it for | Required | File |
| --- | --- | --- | --- |
| `AppBottomSheet` | A responsive glass bottom-sheet surface with shared header/body/actions layout. | `child` | `bottom_sheet.dart` |
| `AppButton` | A versatile button widget supporting multiple style variants (`AppButtonStyle.glass`, `AppButtonStyle.colored`, `AppButtonStyle.outlined`, `AppButtonStyle.text`). |  | `buttons.dart` |
| `AppDialog` | A base glassmorphic dialog widget. | `child` | `dialogs.dart` |
| `AppFloatingActionButton` | A flexible glassmorphic floating action button that supports icon-only, text-only, or both (extended). | `onPressed` | `buttons.dart` |
| `AppLoadingIndicator` | A generic glassmorphic loading indicator built on a Lottie animation. |  | `loading.dart` |
| `AppSlidingTabs` | A reusable glassmorphic sliding tabs widget with press and smooth animated slide indicators (RTL aware). | `tabs`, `selectedIndex`, `onTabChanged` | `tabs.dart` |
| `AppTextField` | A modern, customizable glassmorphic text field widget built on `BlurredCard` supporting pre-configured field types, form validation, themed styling, and label/error feedback. |  | `inputs.dart` |
| `BaseWidget` | A foundational screen wrapper widget providing a consistent layout structure. | `child` | `base_widget.dart` |
| `BlurredCard` | A reusable glassmorphic container card with backdrop blur, customizable dimensions, border highlights, background tint, and shadow support. | `child` | `cards.dart` |
| `CircleButton` | A circular glassmorphic button built on `BlurredCard` with customizable blur, border, and color. | `onPressed`, `icon` | `buttons.dart` |
| `FrostLoadingButton` | An animated button that transitions between states managed by an `FrostLoadingButtonController`. | `controller`, `title`, `onPressed` | `loading_button.dart` |
| `FrostedAdaptiveActions` | Responsive two-action footer shared by dialogs and bottom sheets. | `primary` | `adaptive_surface_layout.dart` |
| `FrostedAdaptiveSurfaceLayout` | Shared responsive layout for dialog and bottom-sheet surfaces. | `body` | `adaptive_surface_layout.dart` |
| `FrostedAppBar` | A modern, glassmorphic primary application bar with auto-fitting title and end-aligned actions. |  | `app_bar.dart` |
| `FrostedAsyncButton` | A button that owns the loading, success, and error lifecycle of a Future. | `title`, `onPressed` | `async_button.dart` |
| `FrostedAutoPerformance` | A `FrostedPerformance` scope that lowers the blur when frames are slow. | `child` | `frosted_auto_performance.dart` |
| `FrostedButton` | A concise button API backed by `AppButton` and the shared Frosted theme. | `label`, `onPressed` | `frosted_button.dart` |
| `FrostedGlassGroup` | Lets neighboring glass surfaces share one backdrop blur. | `child` | `glass_group.dart` |
| `FrostedIconButton` | Accessible icon action with a required localized tooltip. | `icon`, `tooltip`, `onPressed` | `frosted_button.dart` |
| `FrostedListSection` | A glassmorphic list section that groups multiple `FrostedListTile`s together. | `children` | `list_tile.dart` |
| `FrostedListTile` | A glassmorphic list tile to be used inside a `FrostedListSection`. | `title` | `list_tile.dart` |
| `FrostedNavigationBottomBar` | A glassmorphic bottom navigation bar that wraps a row of `FrostedNavbarItem`s. | `items`, `controller` | `navigation_bar.dart` |
| `FrostedPerformance` | A global switch controlling the cost of every glass surface in `frosted_ui_kit`. | `child` | `frosted_performance.dart` |
| `FrostedSearchField` | The search field that `FrostedAppBar` shows in place of its title while a `FrostedSearchController` is open. | `controller` | `search_field.dart` |
| `FrostedSolidScope` | Draws every glass surface below it solid. | `child` | `frosted_performance.dart` |
| `FrostedStepper` | A glassmorphic stepper widget. | `controller` | `stepper.dart` |
