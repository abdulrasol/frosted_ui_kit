import 'package:material_ui/material_ui.dart';
import 'package:frosted_ui_kit/frosted_ui_kit.dart';

/// A foundational screen wrapper widget providing a consistent layout structure.
///
/// Wraps the content in a [Scaffold] and automatically adds a [FrostedAppBar]
/// at the top unless a custom appbar is provided or [isHideAppbar] is true.
class BaseWidget extends StatefulWidget {
  /// Creates a [BaseWidget] screen wrapper.
  const BaseWidget({
    super.key,
    required this.child,
    this.appbar,
    this.floatingActionButton,
    this.isHideAppbar = false,
    this.hideAppBarOnScroll = false,
    this.appBarScrollBehavior = AppBarScrollBehavior.none,
    this.hideAfter = 16,
    this.showAfter = 8,
    this.showStatusBarGradient = true,
    this.title,
    this.titleWidget,
    this.actions,
    this.backAction,
    this.bottomNavigationBar,
    this.search,
    this.searchHint,
    this.searchOptions = const FrostedSearchOptions(),
  });

  /// The main body content widget displayed in the scaffold body.
  final Widget child;

  /// Optional custom app bar implementing [PreferredSizeWidget].
  /// If null and [isHideAppbar] is false, [FrostedAppBar] is used by default.
  final PreferredSizeWidget? appbar;

  /// When set to true, hides the app bar completely.
  final bool isHideAppbar;

  /// Whether the default floating app bar hides while the body scrolls down.
  ///
  /// When enabled, the app bar is hidden after a downward scroll notification
  /// exceeding [hideAfter] and is shown again after upward movement
  /// exceeding [showAfter]. Boundary overscroll is ignored. The option is disabled by
  /// default to preserve the normal [BaseWidget] behavior.
  ///
  /// This behavior applies to the default floating [FrostedAppBar]. A custom
  /// [appbar] continues to be provided through [Scaffold.appBar] unchanged.
  final bool hideAppBarOnScroll;

  /// Controls the scroll response of the default floating app bar.
  ///
  /// When this is not [AppBarScrollBehavior.none], it takes precedence over
  /// [hideAppBarOnScroll]. The legacy boolean remains available for source
  /// compatibility and maps to [AppBarScrollBehavior.hideAll].
  final AppBarScrollBehavior appBarScrollBehavior;

  /// Downward logical-pixel distance required before hiding the app bar.
  final double hideAfter;

  /// Upward logical-pixel distance required before showing the app bar.
  final double showAfter;

  /// Whether to draw a subtle top gradient behind the system status bar.
  ///
  /// In dark mode the gradient uses the scaffold background color. In light
  /// mode it uses a restrained black tint, becoming darker toward the top and
  /// fading to transparency below the header. This separates system icons
  /// from content scrolling underneath without adding a milky light layer.
  final bool showStatusBarGradient;

  /// Optional floating action button displayed on the scaffold.
  final Widget? floatingActionButton;

  /// Title text string displayed in the default [FrostedAppBar].
  final String? title;

  /// Optional custom title content for the default [FrostedAppBar].
  final Widget? titleWidget;

  /// List of action widgets aligned to the end (right) of the [FrostedAppBar].
  final List<Widget>? actions;

  /// Optional custom back action.
  final VoidCallback? backAction;

  /// Optional bottom navigation bar displayed at the bottom of the screen.
  final Widget? bottomNavigationBar;

  /// Turns on the standard page search of the default [FrostedAppBar].
  ///
  /// The bar adds a search button as its first action; while the search is
  /// open the field replaces the title and the app bar stays visible even when
  /// [appBarScrollBehavior] would hide or collapse it. The page owns the
  /// controller and must dispose it. Ignored when [appbar] or [isHideAppbar]
  /// is used.
  final FrostedSearchController? search;

  /// Placeholder of the search field.
  ///
  /// Resolution order: this value, then [FrostedSearchOptions.hint], then the
  /// localized "Search". An empty string shows no placeholder.
  final String? searchHint;

  /// Optional presentation settings of the search (icons, tooltips, button
  /// placement, custom buttons, text styles, keyboard). Every field is
  /// optional. Ignored when [search] is null.
  final FrostedSearchOptions searchOptions;

  @override
  State<BaseWidget> createState() => _BaseWidgetState();
}

class _BaseWidgetState extends State<BaseWidget> {
  bool _isAppBarVisible = true;
  double _downwardDistance = 0;
  double _upwardDistance = 0;

  AppBarScrollBehavior get _scrollBehavior =>
      widget.appBarScrollBehavior != AppBarScrollBehavior.none
      ? widget.appBarScrollBehavior
      : widget.hideAppBarOnScroll
      ? AppBarScrollBehavior.hideAll
      : AppBarScrollBehavior.none;

  bool _handleScrollNotification(ScrollNotification notification) {
    if (_scrollBehavior == AppBarScrollBehavior.none ||
        notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final metrics = notification.metrics;
    // Keep the header visible throughout top overscroll and its rebound.
    if (metrics.pixels <= metrics.minScrollExtent + widget.showAfter) {
      if (!_isAppBarVisible) setState(() => _isAppBarVisible = true);
      _downwardDistance = 0;
      _upwardDistance = 0;
      return false;
    }
    // Boundary bounce is not an intentional change of scroll direction.
    if (metrics.outOfRange || notification is OverscrollNotification) {
      _downwardDistance = 0;
      _upwardDistance = 0;
      return false;
    }
    if (notification is ScrollStartNotification ||
        notification is ScrollEndNotification) {
      _downwardDistance = 0;
      _upwardDistance = 0;
    }

    final scrollDelta = notification is ScrollUpdateNotification
        ? notification.scrollDelta
        : null;
    if (_scrollBehavior != AppBarScrollBehavior.none && scrollDelta != null) {
      if (scrollDelta > 0) {
        _downwardDistance += scrollDelta;
        _upwardDistance = 0;
      } else if (scrollDelta < 0 && notification.metrics.extentAfter > 0) {
        _upwardDistance += scrollDelta.abs();
        _downwardDistance = 0;
      }

      if (_downwardDistance >= widget.hideAfter && _isAppBarVisible) {
        setState(() => _isAppBarVisible = false);
      } else if (_upwardDistance >= widget.showAfter && !_isAppBarVisible) {
        setState(() => _isAppBarVisible = true);
      }
    }
    return false;
  }

  @override
  void didUpdateWidget(covariant BaseWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_scrollBehavior == AppBarScrollBehavior.none && !_isAppBarVisible) {
      _isAppBarVisible = true;
    }
    if (oldWidget.appBarScrollBehavior != widget.appBarScrollBehavior) {
      _downwardDistance = 0;
      _upwardDistance = 0;
    }
  }

  /// Builds the floating app bar. When a search is attached, only this subtree
  /// listens to it, so opening the search never rebuilds the page body.
  Widget _buildDefaultAppBar() {
    final search = widget.search;
    if (search == null) return _animatedAppBar(searching: false);
    return ValueListenableBuilder<bool>(
      valueListenable: search.isOpen,
      builder: (context, isOpen, _) => _animatedAppBar(searching: isOpen),
    );
  }

  Widget _animatedAppBar({required bool searching}) {
    // The bar must stay reachable while the user searches, even if the list
    // underneath scrolls and the scroll behavior would hide it.
    final hidden =
        _scrollBehavior == AppBarScrollBehavior.hideAll &&
        !_isAppBarVisible &&
        !searching;
    return ExcludeSemantics(
      excluding: hidden,
      child: IgnorePointer(
        ignoring: hidden,
        child: AnimatedSlide(
          offset: hidden ? const Offset(0, -1.2) : Offset.zero,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: hidden ? 0 : 1,
            duration: const Duration(milliseconds: 200),
            child: RepaintBoundary(
              child: FrostedAppBar(
                title: widget.title,
                titleWidget: widget.titleWidget,
                actions: widget.actions,
                backAction: widget.backAction,
                search: widget.search,
                searchHint: widget.searchHint,
                searchOptions: widget.searchOptions,
                titleCollapsed:
                    _scrollBehavior == AppBarScrollBehavior.collapseTitle &&
                    !_isAppBarVisible,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusBarGradientColors = isDark
        ? [
            theme.scaffoldBackgroundColor.withValues(alpha: 0.92),
            theme.scaffoldBackgroundColor.withValues(alpha: 0.52),
            Colors.transparent,
          ]
        : [
            Colors.black.withValues(alpha: 0.50),
            Colors.black.withValues(alpha: 0.40),
            Colors.transparent,
          ];
    return Scaffold(
      extendBody: widget.bottomNavigationBar != null,
      appBar: widget.isHideAppbar ? null : widget.appbar,
      floatingActionButton: widget.floatingActionButton,
      // bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _handleScrollNotification,
            child: widget.child,
          ),

          if (widget.bottomNavigationBar != null)
            Positioned(
              bottom: 0,
              right: context.horizontalPadding,
              left: context.horizontalPadding,
              child: widget.bottomNavigationBar!,
            ),
          if (widget.showStatusBarGradient)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.paddingOf(context).top + kToolbarHeight + 16,
              child: IgnorePointer(
                child: DecoratedBox(
                  key: const ValueKey('base-widget-status-bar-gradient'),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: statusBarGradientColors,
                      stops: const [0, 0.42, 1],
                    ),
                  ),
                ),
              ),
            ),
          // Default floating primary appbar
          if (!widget.isHideAppbar && widget.appbar == null)
            Positioned(top: 0, right: 0, left: 0, child: _buildDefaultAppBar()),
        ],
      ),
    );
  }
}
