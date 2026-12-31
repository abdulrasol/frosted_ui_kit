# Migrating from floating_kit

`frosted_ui_kit` is becoming the one interface kit. `floating_kit` stays available in
[flutter_kits](https://github.com/abdulrasol/flutter_kits), so you can move one screen at a
time, or not at all. Both packages work in the same application.

This page lists only what exists today. It is updated with every release.

## What replaces what

Status for `frosted_ui_kit` 2.3.0:

| `floating_kit` | `frosted_ui_kit` | Ready to move? |
| --- | --- | --- |
| `FloatingTabBar` | `FrostedNavigationBottomBar` with `FrostedNavbarController` | Yes |
| `floatingTabBarClearance(context)` | `MediaQuery.paddingOf(context).bottom` below `BaseWidget` | Yes |
| `FloatingRoundButton` | `FrostedIconButton` or `CircleButton` | Yes |
| `FloatingRoundButton(scrolls: true)` | `FrostedSolidScope` around the scrolling content | Yes, since 2.3.0 |
| `FloatingSegments` | `AppSlidingTabs` | Yes |
| `FloatingSurface` | `BlurredCard` | Yes |
| `FloatingStyleScope` | `FrostedPerformance` | Yes, since 2.3.0. `FrostedPerformance.solid` matches the clean style. |
| `FloatingStyleScope.onGlassDetail` | `FrostedAutoPerformance.onChanged` | Yes, since 2.3.0. Save the mode instead of a text value. |
| `showFloatingSheet` | `AppBottomSheet` | Not yet, if you need a tall scrolling sheet that closes when pulled down |
| `Pressable` | None | Not yet. Keep `Pressable`. |

The glass also looks different. `floating_kit` draws liquid glass with a shader, and
`frosted_ui_kit` uses backdrop blur.

## Setup

```yaml
dependencies:
  frosted_ui_kit: ^2.3.0
```

```dart
import 'package:frosted_ui_kit/frosted_ui_kit.dart';
```

Colors come from your `ColorScheme` in both packages. Add `FrostedThemeData.light` and
`FrostedThemeData.dark` to `ThemeData.extensions` to adjust radius and blur.

## Style switch

```dart
// Before
FloatingStyleScope(style: FloatingStyle.clean, child: child)

// After
FrostedPerformance.fromData(data: FrostedPerformance.solid, child: child)
```

Use `FrostedPerformance.full` or `balanced` in place of `FloatingStyle.glass`.

## Tab bar

```dart
// Before
Scaffold(
  extendBody: true,
  body: pages[index],
  bottomNavigationBar: FloatingTabBar(
    selected: index,
    onSelected: select,
    tabs: const [
      (icon: Icons.photo_outlined, activeIcon: Icons.photo, label: 'Photos'),
    ],
  ),
)

// After
BaseWidget(
  isHideAppbar: true,
  bottomNavigationBar: FrostedNavigationBottomBar(
    controller: controller, // FrostedNavbarController, dispose it yourself
    onTabChanged: select,
    items: const [
      FrostedNavbarItem(
        icon: Icons.photo_outlined,
        activeIcon: Icons.photo,
        title: 'Photos',
      ),
    ],
  ),
  child: pages[index],
)
```

The controller holds the selected index. To change the tab from code, set
`controller.selectedIndex`.

Lists without an explicit `padding` leave room for the bar by themselves. Otherwise
replace `floatingTabBarClearance(context)` with `MediaQuery.paddingOf(context).bottom`,
read from a context below `BaseWidget`.

## Round button

```dart
// Before
FloatingRoundButton(icon: Icons.info_outline, label: 'Info', onPressed: open)

// After
FrostedIconButton(icon: Icons.info_outline, tooltip: 'Info', onPressed: open)
```

## Segments

```dart
// Before
FloatingSegments(labels: labels, selected: index, onSelected: select)

// After
AppSlidingTabs(tabs: labels, selectedIndex: index, onTabChanged: select)
```

## Panel

```dart
// Before
FloatingSurface(radius: 20, padding: const EdgeInsets.all(16), child: content)

// After
BlurredCard(radius: 20, padding: const EdgeInsets.all(16), child: content)
```

## Suggested order

1. Add `frosted_ui_kit` next to `floating_kit`.
2. Move panels, segments and round buttons.
3. Move the tab bar and remove manual clearance.
4. Keep `showFloatingSheet` and `Pressable` until this page lists a replacement.
5. Remove the `floating_kit` dependency when nothing imports it.
