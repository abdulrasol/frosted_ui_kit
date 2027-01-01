import 'package:material_ui/material_ui.dart';
import 'package:frosted_ui_kit/src/core/l10n/arb/app_localizations.dart';
import 'package:frosted_ui_kit/src/shared/widgets/buttons.dart';
import 'package:frosted_ui_kit/src/shared/widgets/cards.dart';
import 'package:frosted_ui_kit/src/shared/widgets/glass_group.dart';
import 'package:frosted_ui_kit/src/shared/widgets/search.dart';
import 'package:frosted_ui_kit/src/shared/widgets/search_field.dart';
import 'package:frosted_ui_kit/src/shared/widgets/search_options.dart';
import 'package:frosted_ui_kit/src/utils/frosted_theme.dart';

/// Controls how the default app bar reacts to body scrolling.
enum AppBarScrollBehavior {
  /// Keeps the app bar visible.
  none,

  /// Hides the complete floating app bar while scrolling down.
  hideAll,

  /// Keeps the app bar controls visible and collapses its title.
  collapseTitle,
}

/// A modern, glassmorphic primary application bar with auto-fitting title and end-aligned actions.
///
/// ## Search
///
/// Pass a [FrostedSearchController] as [search] to add a standard page search:
///
/// - the bar adds a search button to its trailing actions (first by default;
///   see [FrostedSearchOptions.buttonPlacement]);
/// - while the search is open, the field replaces the title inside the same
///   glass card (so there is still a single backdrop blur), the other actions
///   give way to a close button, and the system back gesture closes the search
///   before the page is left;
/// - typing never rebuilds the page: the controller debounces the query and
///   reports it through [FrostedSearchController.onQuery].
class FrostedAppBar extends StatelessWidget
    with Buttons, Cards
    implements PreferredSizeWidget {
  /// Creates a [FrostedAppBar] with optional title string, custom title widget, leading widget, and actions.
  const FrostedAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions,
    this.backAction,
    this.titleCollapsed = false,
    this.search,
    this.searchHint,
    this.searchOptions = const FrostedSearchOptions(),
    this.sigmaX,
    this.sigmaY,
    this.glassColor,
    this.border,
    this.borderRadius,
    this.padding,
    this.margin,
    this.boxShadow,
  });

  /// Text title displayed inside a blurred glass card.
  final String? title;

  /// Custom widget replacing the default title text card.
  final Widget? titleWidget;

  /// Optional custom leading widget displayed before the title.
  final Widget? leading;

  /// Optional custom back action.
  final VoidCallback? backAction;

  /// Whether the title content should be visually collapsed.
  ///
  /// Leading and action widgets remain available when this is true. The title
  /// is never collapsed while the [search] field is open.
  final bool titleCollapsed;

  /// List of trailing action widgets positioned on the far right.
  final List<Widget>? actions;

  /// Turns the page search on.
  ///
  /// When non-null the bar shows a search button before [actions]; see the
  /// class documentation for the complete behavior. The page owns the
  /// controller and must dispose it.
  final FrostedSearchController? search;

  /// Placeholder of the search field.
  ///
  /// Resolution order: this value, then [FrostedSearchOptions.hint], then the
  /// localized "Search" string of the package. An empty string shows no
  /// placeholder.
  final String? searchHint;

  /// Optional presentation settings of the search: icons, tooltips, button
  /// placement, custom buttons, text styles, and keyboard behavior.
  ///
  /// Every field is optional; the defaults are used for anything left unset.
  /// Ignored when [search] is null.
  final FrostedSearchOptions searchOptions;

  /// Horizontal backdrop blur intensity (defaults to [FrostedThemeData.appBarBlur]).
  final double? sigmaX;

  /// Vertical backdrop blur intensity (defaults to [FrostedThemeData.appBarBlur]).
  final double? sigmaY;

  /// Custom translucent background color tint.
  final Color? glassColor;

  /// Optional custom border decoration override.
  final BoxBorder? border;

  /// Custom border radius geometry.
  final BorderRadiusGeometry? borderRadius;

  /// Inner padding surrounding the title text inside the container.
  final EdgeInsetsGeometry? padding;

  /// Outer margin surrounding the title container card.
  final EdgeInsetsGeometry? margin;

  /// Optional list of box shadows applied to the card container.
  final List<BoxShadow>? boxShadow;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final controller = search;
    if (controller == null) return _buildBar(context, searching: false);
    // Only the bar listens: opening or closing the search never rebuilds the
    // page body.
    return ValueListenableBuilder<bool>(
      valueListenable: controller.isOpen,
      builder: (context, isOpen, _) => PopScope(
        canPop: !isOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.close();
        },
        child: _buildBar(context, searching: isOpen),
      ),
    );
  }

  Widget _buildBar(BuildContext context, {required bool searching}) {
    final theme = Theme.of(context);
    final defaultTitleColor = theme.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.20);
    final canPop = Navigator.of(context).canPop();
    final collapsed = titleCollapsed && !searching;
    return SafeArea(
      top: true,
      bottom: false,
      child: Container(
        margin: const EdgeInsets.all(5),
        // The title and the buttons never overlap, so they share one blur.
        child: FrostedGlassGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                spacing: 8,
                children: [
                  if (leading != null)
                    leading!
                  else if (canPop)
                    backButton(context, onTap: backAction)
                  else
                    const SizedBox.shrink(),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        if (searching)
                          Flexible(
                            child: _buildSearchSurface(
                              context,
                              defaultTitleColor,
                            ),
                          )
                        else if (titleWidget != null)
                          Flexible(
                            fit: FlexFit.loose,
                            child: _CollapsibleTitle(
                              collapsed: collapsed,
                              child: ExcludeSemantics(
                                excluding: collapsed,
                                child: titleWidget!,
                              ),
                            ),
                          )
                        else if (title != null)
                          Flexible(
                            fit: FlexFit.loose,
                            child: _CollapsibleTitle(
                              collapsed: collapsed,
                              child: ExcludeSemantics(
                                excluding: collapsed,
                                child: blurredCard(
                                  padding:
                                      padding ??
                                      const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                  margin: margin,
                                  borderRadius: borderRadius,
                                  border: border,
                                  sigmaX:
                                      sigmaX ??
                                      FrostedThemeData.of(context).appBarBlur,
                                  sigmaY:
                                      sigmaY ??
                                      FrostedThemeData.of(context).appBarBlur,
                                  // Keep the title surface visually aligned with
                                  // water-drop controls on Android, where the
                                  // card fallback intentionally skips blur.
                                  color: glassColor ?? defaultTitleColor,
                                  boxShadow: boxShadow,
                                  height: 48,
                                  context: context,
                                  child: Center(
                                    widthFactor: 1.0,
                                    child: Text(
                                      title!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        ..._buildTrailing(context, searching: searching),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The glass card that holds the search field.
  ///
  /// It reuses the exact surface of the title card, and the field fades in once
  /// when it is mounted. Nothing animates after that, so typing costs no extra
  /// frames.
  Widget _buildSearchSurface(BuildContext context, Color defaultColor) {
    final l10n = FrostedAppLocalizations.of(context);
    final fade = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    return blurredCard(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 14),
      margin: margin,
      borderRadius: borderRadius,
      border: border,
      sigmaX: sigmaX ?? FrostedThemeData.of(context).appBarBlur,
      sigmaY: sigmaY ?? FrostedThemeData.of(context).appBarBlur,
      color: glassColor ?? defaultColor,
      boxShadow: boxShadow,
      height: 48,
      context: context,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: fade,
        builder: (context, opacity, child) =>
            Opacity(opacity: opacity, child: child),
        child: FrostedSearchField(
          controller: search!,
          hint:
              searchHint ?? searchOptions.hint ?? l10n?.searchHint ?? 'Search',
          clearTooltip:
              searchOptions.clearTooltip ?? l10n?.searchClear ?? 'Clear search',
          options: searchOptions,
        ),
      ),
    );
  }

  List<Widget> _buildTrailing(BuildContext context, {required bool searching}) {
    final controller = search;
    final l10n = FrostedAppLocalizations.of(context);
    if (searching) {
      final builder = searchOptions.closeButtonBuilder;
      if (builder != null) return [builder(context, controller!.close)];
      final label =
          searchOptions.closeTooltip ?? l10n?.searchClose ?? 'Close search';
      return [
        circleButton(
          context: context,
          icon: searchOptions.closeIcon ?? Icons.close_rounded,
          onPressed: controller!.close,
          tooltip: label,
          semanticLabel: label,
        ),
      ];
    }
    final hasActions = actions != null && actions!.isNotEmpty;
    if (controller == null && !hasActions) return const [];

    Widget? searchButton;
    if (controller != null) {
      final builder = searchOptions.searchButtonBuilder;
      if (builder != null) {
        searchButton = builder(context, controller.open);
      } else {
        final label = searchOptions.openTooltip ?? l10n?.searchOpen ?? 'Search';
        searchButton = circleButton(
          context: context,
          icon: searchOptions.searchIcon ?? Icons.search_rounded,
          onPressed: controller.open,
          tooltip: label,
          semanticLabel: label,
        );
      }
    }
    final placeFirst =
        searchOptions.buttonPlacement == FrostedSearchButtonPlacement.first;
    return [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (searchButton != null && placeFirst) searchButton,
          if (hasActions) ...actions!,
          if (searchButton != null && !placeFirst) searchButton,
        ],
      ),
    ];
  }
}

/// Slides the title out of the bar instead of fading it, because fading glass
/// needs an extra layer on every frame.
class _CollapsibleTitle extends StatelessWidget {
  const _CollapsibleTitle({required this.collapsed, required this.child});

  final bool collapsed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final distance = MediaQuery.viewPaddingOf(context).top + 72;
    return IgnorePointer(
      ignoring: collapsed,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: collapsed ? 1 : 0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        // Opacity 0 and 1 add no layer. It hides the title once it has left, in
        // case the bar is not at the top of the screen.
        builder: (context, value, child) => Opacity(
          opacity: value == 1 ? 0 : 1,
          child: Transform.translate(
            offset: Offset(0, -distance * value),
            child: child,
          ),
        ),
        child: child,
      ),
    );
  }
}
