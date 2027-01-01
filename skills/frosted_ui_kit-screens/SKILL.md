---
name: frosted_ui_kit-screens
description: Build or change a screen with frosted_ui_kit, such as pages, bottom navigation, buttons, forms, lists, dialogs and sheets. Use when a Flutter app depends on frosted_ui_kit.
---

# Build screens with frosted_ui_kit

1. Import only `package:frosted_ui_kit/frosted_ui_kit.dart`, plus `package:material_ui/material_ui.dart`
   for Material widgets. Never import `package:flutter/material.dart` or `src/` paths.
2. Pick the widget from the table. The full list with required parameters is in `doc/WIDGET_LIST.md`
   of the package.
3. Pass user-facing text already localized, including `tooltip` and `semanticLabel` for icon buttons.
4. Dispose every controller in the widget that created it.

| Need | Use |
| --- | --- |
| Page with app bar | `BaseWidget` |
| Bottom tabs | `FrostedNavigationBottomBar` + `FrostedNavbarController` |
| Page search | `BaseWidget(search: FrostedSearchController(...))` |
| Main, supporting, delete action | `FrostedButton.primary`, `.secondary`, `.destructive` |
| Action that awaits a Future | `FrostedAsyncButton` |
| Icon action | `FrostedIconButton` |
| Panel | `BlurredCard` |
| Settings rows | `FrostedListSection` + `FrostedListTile` |
| Choice between a few views | `AppSlidingTabs` |
| Text, email, password | `AppTextField`, `AppTextField.email`, `AppTextField.password` |
| Dialog, sheet | `AppDialog`, `AppBottomSheet` |

## Page

```dart
BaseWidget(
  title: title,
  bottomNavigationBar: FrostedNavigationBottomBar(
    controller: controller,
    onTabChanged: openTab,
    items: [FrostedNavbarItem(icon: Icons.home, title: homeLabel)],
  ),
  child: Builder(
    builder: (context) => ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        context.topPadding + 16, // The app bar floats over the page.
        16,
        MediaQuery.paddingOf(context).bottom + 16, // So does the bottom bar.
      ),
      children: rows,
    ),
  ),
)
```

The `Builder` matters: the bottom padding is only correct below `BaseWidget`.

## Avoid

- `AuthScreen` without `controller`: it refuses every request. Pass
  `AuthController(repository: ...)`. `AuthController.demo()` accepts anyone, so keep it out of apps.
- The old spellings `CricleButton`, `BluredCard` and `FrostedNavigationButtomBar`.
- Widgets the list does not contain. There is no toast, menu or chip in this version.

Finish with `flutter analyze` and fix every issue.
