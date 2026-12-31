import 'package:material_ui/material_ui.dart';
import 'package:frosted_ui_kit/src/shared/widgets/cards.dart';
import 'package:frosted_ui_kit/src/utils/frosted_theme.dart';

/// Controller for managing the active state of [FrostedNavigationButtomBar].
class FrostedNavbarController extends ValueNotifier<int> {
  /// Creates a controller with an optional initial index.
  FrostedNavbarController({int initialIndex = 0}) : super(initialIndex);

  /// Gets the currently selected index.
  int get selectedIndex => value;

  /// Sets the currently selected index.
  set selectedIndex(int newIndex) => value = newIndex;
}

/// A correctly-spelled alias for [FrostedNavigationButtomBar].
///
/// Use this name for new code. The original misspelled class remains public for
/// source compatibility and is intentionally not removed in the 1.x line.
typedef FrostedNavigationBottomBar = FrostedNavigationButtomBar;

/// A glassmorphic bottom navigation bar that wraps a row of [FrostedNavbarItem]s.
class FrostedNavigationButtomBar extends StatefulWidget {
  /// Creates a floating glassmorphic navigation bar.
  const FrostedNavigationButtomBar({
    super.key,
    required this.items,
    required this.controller,
    this.action,
    this.onTabChanged,
  });

  /// The list of items to display in the navigation bar.
  final List<FrostedNavbarItem> items;

  /// Controller managing the active tab state.
  final FrostedNavbarController controller;

  /// Optional action widget (like a FAB) displayed at the end of the bar.
  final Widget? action;

  /// Optional callback executed when any tab is tapped.
  final ValueChanged<int>? onTabChanged;

  @override
  State<FrostedNavigationButtomBar> createState() =>
      _FrostedNavigationButtomBarState();
}

class _FrostedNavigationButtomBarState
    extends State<FrostedNavigationButtomBar> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = FrostedThemeData.of(context);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
        child: RepaintBoundary(
          child: Row(
            children: [
              Expanded(
                child: BlurredCard(
                  borderRadius: BorderRadius.circular(tokens.buttonRadius * 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  border: Border.all(
                    color:
                        tokens.borderColor ??
                        theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                    width: 1,
                  ),
                  sigmaX: tokens.navigationBlur,
                  sigmaY: tokens.navigationBlur,
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(widget.items.length, (index) {
                      return _FrostedNavbarItemWidget(
                        key: widget.items[index].key,
                        item: widget.items[index],
                        index: index,
                        controller: widget.controller,
                        onTabChanged: widget.onTabChanged,
                      );
                    }),
                  ),
                ),
              ),
              if (widget.action != null) ...[
                const SizedBox(width: 8),
                widget.action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A single interactive item data model for [FrostedNavigationButtomBar].
class FrostedNavbarItem {
  /// Creates an item to be displayed in a [FrostedNavigationButtomBar].
  const FrostedNavbarItem({
    required this.icon,
    this.title,
    this.activeIcon,
    this.onTap,
    this.color,
    this.badgeCount,
    this.semanticLabel,
    this.key,
  });

  /// The key for the item.
  final Key? key;

  /// The default icon displayed when the item is not selected.
  final IconData icon;

  /// Icon Color
  final Color? color;

  /// Optional custom icon displayed when the item is selected.
  final IconData? activeIcon;

  /// The text label displayed below the icon.
  final String? title;

  /// Optional badge count to display.
  final int? badgeCount;

  /// Label announced by screen readers. Defaults to [title].
  ///
  /// Provide a localized value for items that show only an icon.
  final String? semanticLabel;

  /// Callback executed when this item is tapped.
  final VoidCallback? onTap;
}

class _FrostedNavbarItemWidget extends StatefulWidget {
  const _FrostedNavbarItemWidget({
    super.key,
    required this.item,
    required this.index,
    required this.controller,
    this.onTabChanged,
  });
  final FrostedNavbarItem item;
  final int index;
  final FrostedNavbarController controller;
  final ValueChanged<int>? onTabChanged;

  @override
  State<_FrostedNavbarItemWidget> createState() =>
      _FrostedNavbarItemWidgetState();
}

class _FrostedNavbarItemWidgetState extends State<_FrostedNavbarItemWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  bool _showFocus = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    _scaleController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _scaleController.reverse();
    _activate();
  }

  /// Selects the item for taps, keyboard activation, and screen readers.
  void _activate() {
    widget.controller.selectedIndex = widget.index;
    widget.item.onTap?.call();
    widget.onTabChanged?.call(widget.index);
  }

  void _handleTapCancel() {
    _scaleController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = theme.colorScheme.primary;
    final inactiveColor =
        widget.item.color ?? theme.colorScheme.onSurfaceVariant;

    return Expanded(
      child: ValueListenableBuilder<int>(
        valueListenable: widget.controller,
        builder: (context, currentIndex, _) {
          final isActive = widget.index == currentIndex;
          final currentColor = isActive ? activeColor : inactiveColor;
          final badge = widget.item.badgeCount ?? 0;

          return _interactive(
            isActive: isActive,
            badge: badge,
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) =>
                  Transform.scale(scale: _scaleAnimation.value, child: child),
              child: AnimatedContainer(
                width: double.infinity,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                // The 2px focus ring is part of the original 5x3 padding.
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 1),
                decoration: BoxDecoration(
                  color: isActive
                      ? activeColor.withValues(alpha: 0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _showFocus ? activeColor : Colors.transparent,
                    width: 2,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
                ),
                child: TweenAnimationBuilder<Color?>(
                  duration: const Duration(milliseconds: 250),
                  tween: ColorTween(end: currentColor),
                  builder: (context, color, _) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.item.badgeCount != null &&
                            widget.item.badgeCount! > 0)
                          Badge(
                            label: Text(widget.item.badgeCount.toString()),
                            backgroundColor: theme.colorScheme.error,
                            child: Icon(
                              isActive
                                  ? (widget.item.activeIcon ?? widget.item.icon)
                                  : widget.item.icon,
                              color: color,
                              size: 24,
                            ),
                          )
                        else
                          Icon(
                            isActive
                                ? (widget.item.activeIcon ?? widget.item.icon)
                                : widget.item.icon,
                            color: color,
                            size: 24,
                          ),

                        if (widget.item.title != null) ...[
                          const SizedBox(height: 4),
                          Flexible(
                            child: Text(
                              widget.item.title!,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: color,
                                fontWeight: isActive
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Adds the button semantics, keyboard focus, and tap handling to [child].
  Widget _interactive({
    required bool isActive,
    required int badge,
    required Widget child,
  }) => Semantics(
    container: true,
    button: true,
    selected: isActive,
    label: widget.item.semanticLabel ?? widget.item.title,
    value: badge > 0 ? '$badge' : null,
    onTap: _activate,
    child: FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (value) => setState(() => _showFocus = value),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _activate(),
        ),
      },
      child: ExcludeSemantics(
        child: GestureDetector(
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          behavior: HitTestBehavior.opaque,
          child: child,
        ),
      ),
    ),
  );
}
