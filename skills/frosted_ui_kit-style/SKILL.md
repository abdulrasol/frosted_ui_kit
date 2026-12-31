---
name: frosted_ui_kit-style
description: Theme frosted_ui_kit and keep it smooth, including colors, radius, blur strength, scrolling lists, slow devices and high contrast. Use when styling the kit or fixing slow scrolling.
---

# Style and performance

## Theme

Colors come from the app's `ColorScheme`. Register tokens once:

```dart
ThemeData(
  colorScheme: scheme,
  extensions: const [FrostedThemeData(buttonRadius: 20, dialogRadius: 28)],
)
```

Order: widget property, then `FrostedThemeData`, then the default. Prefer tokens over repeating a
property on every widget.

## Rendering mode

Place one scope above `MaterialApp`:

```dart
FrostedAutoPerformance(child: app) // Lowers the blur when frames are slow.
```

Or fix a mode with `FrostedPerformance.fromData(data: FrostedPerformance.balanced, child: app)`.
Without a scope, Android shows no blur at all.

## Blur budget

Each blur costs a copy of the screen. Aim for three on a page: app bar, content, bottom bar.

| Content | Use |
| --- | --- |
| Several cards that do not overlap | Wrap them in one `FrostedGlassGroup` |
| Long lists, or scrolling is slow | Wrap the list in `FrostedSolidScope` |
| Glass inside glass | Nothing. It already uses the outer blur. |

- Cards in a group share a blur only when `sigmaX` and `sigmaY` are equal, so leave them unset.
- Never put overlapping glass in the same group.
- Slide or scale glass. Do not wrap it in `Opacity`, `AnimatedOpacity` or `FadeTransition`.

High contrast is automatic: surfaces turn solid when the platform asks for it.

Measure in profile mode on a real phone. Debug builds and widget tests do not show smoothness.
