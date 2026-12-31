import 'package:material_ui/material_ui.dart';

/// Immutable, resolved performance configuration for every glass surface in
/// `frosted_ui_kit`.
///
/// Obtained through [FrostedPerformance.of]. Widgets never construct this
/// directly; apps configure it by placing a [FrostedPerformance] above their
/// widget tree.
@immutable
class FrostedPerformanceData {
  /// Creates a resolved performance configuration.
  const FrostedPerformanceData({
    this.blurEnabled = true,
    this.blurScale = 1.0,
    this.fallbackOpacity = 0.88,
    this.opaque = false,
  }) : assert(blurScale >= 0.0 && blurScale <= 1.0),
       assert(fallbackOpacity >= 0.0 && fallbackOpacity <= 1.0);

  /// Whether backdrop blur is applied at all.
  ///
  /// When `false`, every glass surface skips its `BackdropFilter` entirely and
  /// falls back to a translucent fill of [fallbackOpacity]. Layout, size and
  /// geometry are unchanged, so turning this off never causes a layout shift.
  ///
  /// This is by far the cheapest configuration and is the recommended setting
  /// for low-end devices.
  final bool blurEnabled;

  /// Multiplier applied to every `sigmaX` / `sigmaY` value in the kit.
  ///
  /// Ranges from `0.0` (no blur) to `1.0` (full designed blur). Lowering the
  /// sigma reduces GPU work while keeping the glass look.
  final double blurScale;

  /// Opacity of the solid fill used when [blurEnabled] is `false` and the
  /// surface has no explicit color, so contrast is preserved without a blur.
  final double fallbackOpacity;

  /// Whether glass surfaces are drawn solid.
  ///
  /// No surface blurs, and every tint is painted over an opaque base, so
  /// nothing behind a surface shows through. Use it for long scrolling lists
  /// ([FrostedSolidScope]) and for people who need stronger contrast.
  final bool opaque;

  /// Returns a copy of this configuration with the given fields replaced.
  FrostedPerformanceData copyWith({
    bool? blurEnabled,
    double? blurScale,
    double? fallbackOpacity,
    bool? opaque,
  }) {
    return FrostedPerformanceData(
      blurEnabled: blurEnabled ?? this.blurEnabled,
      blurScale: blurScale ?? this.blurScale,
      fallbackOpacity: fallbackOpacity ?? this.fallbackOpacity,
      opaque: opaque ?? this.opaque,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FrostedPerformanceData &&
        other.blurEnabled == blurEnabled &&
        other.blurScale == blurScale &&
        other.fallbackOpacity == fallbackOpacity &&
        other.opaque == opaque;
  }

  @override
  int get hashCode =>
      Object.hash(blurEnabled, blurScale, fallbackOpacity, opaque);

  @override
  String toString() =>
      'FrostedPerformanceData(blurEnabled: $blurEnabled, '
      'blurScale: $blurScale, fallbackOpacity: $fallbackOpacity, '
      'opaque: $opaque)';
}

/// A global switch controlling the cost of every glass surface in
/// `frosted_ui_kit`.
///
/// Backdrop blur is the single most expensive operation in this design system:
/// it forces the GPU to read back the already-rendered backdrop, which breaks
/// the tile-based rendering pipeline used by every mobile GPU. On high-end
/// hardware this is unnoticeable; on entry-level and mid-range devices it is
/// the difference between a smooth and a janky screen.
///
/// Place this above [MaterialApp] (or any subtree) to tune or disable the
/// effect at runtime — for a user-facing "lite mode", for the platform
/// accessibility settings, or for a device-tier check:
///
/// ```dart
/// FrostedPerformance(
///   blurEnabled: !MediaQuery.disableAnimationsOf(context) && !liteMode,
///   blurScale: isLowEndDevice ? 0.5 : 1.0,
///   child: MaterialApp(home: MyHomePage()),
/// )
/// ```
///
/// Presets are available as [full], [balanced] and [lite]:
///
/// ```dart
/// FrostedPerformance.fromData(
///   data: FrostedPerformance.lite,
///   child: MaterialApp(home: MyHomePage()),
/// )
/// ```
///
/// When no [FrostedPerformance] is present in the tree, [defaults] is used and
/// all components behave exactly as they did before this widget existed.
class FrostedPerformance extends InheritedTheme {
  /// Creates a performance scope from individual values.
  FrostedPerformance({
    super.key,
    bool blurEnabled = true,
    double blurScale = 1.0,
    double fallbackOpacity = 0.88,
    bool opaque = false,
    required super.child,
  }) : data = FrostedPerformanceData(
         blurEnabled: blurEnabled,
         blurScale: blurScale,
         fallbackOpacity: fallbackOpacity,
         opaque: opaque,
       );

  /// Creates a performance scope from an existing [FrostedPerformanceData],
  /// typically one of the [full] / [balanced] / [lite] presets.
  const FrostedPerformance.fromData({
    super.key,
    required this.data,
    required super.child,
  });

  /// The resolved configuration exposed to descendants.
  final FrostedPerformanceData data;

  /// Configuration used when no [FrostedPerformance] exists in the tree.
  ///
  /// Identical to [full], preserving the original look of the kit.
  static const FrostedPerformanceData defaults = FrostedPerformanceData();

  /// Full designed blur. Recommended for flagship devices and desktop.
  static const FrostedPerformanceData full = FrostedPerformanceData();

  /// Half-strength blur. Scales blur sigma by half; actual rendering cost depends on the scene.
  /// Recommended default for mid-range Android hardware.
  static const FrostedPerformanceData balanced = FrostedPerformanceData(
    blurScale: 0.5,
  );

  /// No backdrop blur at all — translucent fills only.
  ///
  /// The cheapest configuration. Recommended for entry-level devices and when
  /// the platform requests reduced motion or reduced transparency.
  static const FrostedPerformanceData lite = FrostedPerformanceData(
    blurEnabled: false,
  );

  /// Android-oriented preset for scrolling-heavy screens.
  ///
  /// Keeps translucent surfaces, borders, layout, and semantics while
  /// removing the backdrop readback that is commonly the dominant raster cost
  /// on mid-range Android GPUs. It is separate from [balanced] for backwards
  /// compatibility.
  static const FrostedPerformanceData android = FrostedPerformanceData(
    blurEnabled: false,
    fallbackOpacity: 0.84,
  );

  /// Solid surfaces: no blur and nothing showing through.
  static const FrostedPerformanceData solid = FrostedPerformanceData(
    blurEnabled: false,
    opaque: true,
  );

  /// Returns the nearest [FrostedPerformanceData], or [defaults] when none is
  /// present. Establishes a dependency so descendants rebuild on change.
  ///
  /// When the platform asks for high contrast, the result is always
  /// [FrostedPerformanceData.opaque], whatever the scope says.
  static FrostedPerformanceData of(BuildContext context) {
    final data = maybeOf(context) ?? defaults;
    return !data.opaque && (MediaQuery.maybeHighContrastOf(context) ?? false)
        ? data.copyWith(opaque: true)
        : data;
  }

  /// Resolves blur consistently for all glass components.
  ///
  /// An explicit performance scope overrides the automatic Android fallback.
  /// A local opt-out and global disabled/zero-scale settings always win.
  static bool shouldBlur(BuildContext context, {bool? disableBlur}) {
    final explicit = maybeOf(context);
    final settings = of(context);
    return settings.blurEnabled &&
        !settings.opaque &&
        settings.blurScale > 0 &&
        !(disableBlur ??
            (explicit == null &&
                Theme.of(context).platform == TargetPlatform.android));
  }

  /// Returns the nearest [FrostedPerformanceData], or `null` when none is
  /// present in the tree.
  static FrostedPerformanceData? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<FrostedPerformance>()
        ?.data;
  }

  /// Preserves a local rendering mode when Flutter captures themes for a route.
  @override
  Widget wrap(BuildContext context, Widget child) =>
      FrostedPerformance.fromData(data: data, child: child);

  @override
  bool updateShouldNotify(FrostedPerformance oldWidget) =>
      data != oldWidget.data;
}

/// Draws every glass surface below it solid.
///
/// Wrap long scrolling content whose items use glass widgets. Solid items cost
/// no blur, while bars and dialogs outside the scope keep their glass:
///
/// ```dart
/// FrostedSolidScope(
///   child: ListView.builder(itemBuilder: buildCard),
/// )
/// ```
class FrostedSolidScope extends StatelessWidget {
  /// Creates a scope of solid surfaces.
  const FrostedSolidScope({super.key, required this.child});

  /// Content whose glass surfaces are drawn solid.
  final Widget child;

  @override
  Widget build(BuildContext context) => FrostedPerformance.fromData(
    data: FrostedPerformance.of(context).copyWith(opaque: true),
    child: child,
  );
}
