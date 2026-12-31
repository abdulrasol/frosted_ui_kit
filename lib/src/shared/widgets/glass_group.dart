import 'package:material_ui/material_ui.dart';

/// Lets neighboring glass surfaces share one backdrop blur.
///
/// Without it, every surface blurs the page on its own. Inside a group, all
/// surfaces with the same blur strength are drawn from a single blurred copy,
/// which is much cheaper for card lists, chip rows and grids.
///
/// Use it only for surfaces that do not overlap: a surface on top of another
/// one in the same group does not blur the one beneath. Bars that float over
/// the group stay outside, as [BaseWidget] already arranges.
///
/// ```dart
/// FrostedGlassGroup(
///   child: ListView(children: cards),
/// )
/// ```
class FrostedGlassGroup extends StatefulWidget {
  /// Creates a group of non-overlapping glass surfaces.
  const FrostedGlassGroup({super.key, required this.child});

  /// Content that contains the glass surfaces.
  final Widget child;

  @override
  State<FrostedGlassGroup> createState() => _FrostedGlassGroupState();
}

class _FrostedGlassGroupState extends State<FrostedGlassGroup> {
  // Kept across rebuilds, so surfaces are not invalidated by their parent.
  final BackdropKey _key = BackdropKey();

  @override
  Widget build(BuildContext context) =>
      BackdropGroup(backdropKey: _key, child: widget.child);
}
