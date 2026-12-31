import 'package:material_ui/material_ui.dart';
import 'package:frosted_ui_kit/src/shared/widgets/cards.dart';
import 'package:frosted_ui_kit/src/utils/frosted_theme.dart';

/// A glassmorphic list section that groups multiple [FrostedListTile]s together.
class FrostedListSection extends StatelessWidget {
  const FrostedListSection({
    super.key,
    this.header,
    required this.children,
    this.margin = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    this.separatorColor,
    this.sigmaX,
    this.sigmaY,
    this.backgroundColor,
  });

  /// Optional header widget displayed above the section (usually a Text widget).
  final Widget? header;

  /// The list of child tiles, typically [FrostedListTile].
  final List<Widget> children;

  /// Outer margin surrounding the section.
  final EdgeInsetsGeometry margin;

  /// The color of the separator line between tiles.
  final Color? separatorColor;

  /// Horizontal backdrop blur intensity. Defaults to [FrostedThemeData.glassBlur].
  final double? sigmaX;

  /// Vertical backdrop blur intensity. Defaults to [FrostedThemeData.glassBlur].
  final double? sigmaY;

  /// Background color for the glass container.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveSeparatorColor =
        separatorColor ?? theme.dividerColor.withValues(alpha: 0.1);

    return Padding(
      padding: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.only(
                bottom: 8.0,
                left: 16.0,
                right: 16.0,
              ),
              child: header,
            ),
          BlurredCard(
            sigmaX: sigmaX,
            sigmaY: sigmaY,
            color: backgroundColor,
            padding: EdgeInsets.zero,
            margin: EdgeInsets.zero,
            radius: 16.0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.0),
              child: Column(
                children: [
                  for (int i = 0; i < children.length; i++) ...[
                    children[i],
                    if (i < children.length - 1)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: effectiveSeparatorColor,
                        indent: 16,
                        endIndent: 16,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A glassmorphic list tile to be used inside a [FrostedListSection].
class FrostedListTile extends StatelessWidget {
  const FrostedListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.additionalInfo,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.leadingSize = 40.0,
    this.backgroundColor,
    this.selected = false,
    this.selectedColor,
    this.selectedIconColor,
    this.enabled = true,
  });

  /// The primary content of the list tile.
  final Widget title;

  /// Additional content displayed below the title.
  final Widget? subtitle;

  /// A widget to display before the title.
  final Widget? leading;

  /// A widget to display after the title.
  final Widget? trailing;

  /// Additional widget displayed before the trailing widget.
  final Widget? additionalInfo;

  /// Called when the user taps this list tile.
  final VoidCallback? onTap;

  /// Padding around the content of the tile.
  final EdgeInsetsGeometry padding;

  /// The constrained size of the leading widget.
  final double leadingSize;

  /// Background color of the tile (overrides section background if needed).
  final Color? backgroundColor;

  /// Whether this tile represents the currently selected item.
  final bool selected;

  /// Optional fill used for the selected tile state.
  final Color? selectedColor;

  /// Optional foreground color for the leading icon when selected.
  final Color? selectedIconColor;

  /// Whether the tile accepts taps and exposes enabled semantics.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = FrostedThemeData.of(context);
    final accent = selectedColor ?? theme.colorScheme.primary;
    final foreground = selected
        ? (selectedIconColor ?? theme.colorScheme.onPrimary)
        : theme.colorScheme.onSurface;
    final tileColor =
        backgroundColor ??
        (selected ? accent.withValues(alpha: 0.14) : Colors.transparent);

    Widget content = Padding(
      padding: padding,
      child: Row(
        children: [
          if (leading != null) ...[
            SizedBox(
              width: leadingSize,
              height: leadingSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: selected
                      ? accent.withValues(alpha: 0.22)
                      : theme.colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.34,
                        ),
                  borderRadius: BorderRadius.circular(tokens.buttonRadius),
                  border: Border.all(
                    color: (selected ? accent : theme.colorScheme.outline)
                        .withValues(alpha: selected ? 0.42 : 0.16),
                  ),
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: foreground),
                  child: Center(child: leading),
                ),
              ),
            ),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DefaultTextStyle(
                  style: (theme.textTheme.bodyLarge ?? const TextStyle())
                      .copyWith(
                        color: foreground,
                        fontWeight: selected ? FontWeight.w700 : null,
                      ),
                  child: title,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  DefaultTextStyle(
                    style:
                        theme.textTheme.bodyMedium?.copyWith(
                          color: foreground.withValues(alpha: 0.70),
                        ) ??
                        const TextStyle(),
                    child: subtitle!,
                  ),
                ],
              ],
            ),
          ),
          if (additionalInfo != null) ...[
            const SizedBox(width: 8),
            DefaultTextStyle(
              style:
                  theme.textTheme.bodyMedium?.copyWith(
                    color: foreground.withValues(alpha: 0.70),
                  ) ??
                  const TextStyle(),
              child: additionalInfo!,
            ),
          ],
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );

    return Semantics(
      button: onTap != null,
      enabled: enabled,
      selected: selected,
      child: AnimatedContainer(
        duration: tokens.motionDuration,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(tokens.buttonRadius),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(tokens.buttonRadius),
            splashColor: accent.withValues(alpha: 0.14),
            highlightColor: accent.withValues(alpha: 0.08),
            child: content,
          ),
        ),
      ),
    );
  }
}
