import 'package:material_ui/material_ui.dart';
import 'package:frosted_ui_kit/src/shared/widgets/search.dart';
import 'package:frosted_ui_kit/src/shared/widgets/search_options.dart';

/// The search field that [FrostedAppBar] shows in place of its title while a
/// [FrostedSearchController] is open.
///
/// It draws no surface of its own: it is meant to live inside the glass card
/// of the app bar, so a search adds no extra backdrop blur. It contains an
/// optional leading icon, a single-line text field and an optional clear button
/// that is only built while the field has text. Every part can be changed or
/// hidden through [FrostedSearchOptions].
///
/// The text direction follows the typed text (Arabic is right-to-left, Latin
/// left-to-right) and the surrounding [Directionality] while the field is
/// empty, so a mixed-language query never renders mirrored.
///
/// Normally [FrostedAppBar] builds it. Use it on its own only for a search
/// that is not placed in the app bar, and give it a Material ancestor.
class FrostedSearchField extends StatelessWidget {
  /// Creates a search field bound to [controller].
  const FrostedSearchField({
    super.key,
    required this.controller,
    this.hint,
    this.clearTooltip,
    this.options = const FrostedSearchOptions(),
  });

  /// The controller that owns the text, focus and query rules.
  final FrostedSearchController controller;

  /// Placeholder shown while the field is empty. `null` or an empty string
  /// shows none; [FrostedAppBar] resolves the localized default before it
  /// builds the field.
  final String? hint;

  /// Tooltip and semantic label of the clear button.
  final String? clearTooltip;

  /// Presentation settings: icons, styles, keyboard, and which parts are shown.
  final FrostedSearchOptions options;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(
      context,
    ).colorScheme.onSurface.withValues(alpha: 0.6);
    final iconColor = options.iconColor ?? muted;
    final hintText = (hint == null || hint!.isEmpty) ? null : hint;
    return Row(
      children: [
        if (options.showFieldIcon) ...[
          Icon(
            options.fieldIcon ?? Icons.search_rounded,
            size: 20,
            color: iconColor,
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          // Rebuilds only when the script of the text changes, not per key.
          child: ValueListenableBuilder<TextDirection?>(
            valueListenable: controller.textDirection,
            builder: (context, direction, _) => TextField(
              controller: controller.text,
              focusNode: controller.focusNode,
              textDirection: direction,
              textInputAction: options.textInputAction,
              keyboardType: options.keyboardType,
              textCapitalization: options.textCapitalization,
              inputFormatters: options.inputFormatters,
              style: options.textStyle,
              cursorColor: options.cursorColor,
              onSubmitted: (_) => controller.submit(),
              maxLines: 1,
              decoration: InputDecoration.collapsed(
                hintText: hintText,
                hintStyle: options.hintStyle ?? TextStyle(color: muted),
              ),
            ),
          ),
        ),
        if (options.showClearButton)
          ValueListenableBuilder<bool>(
            valueListenable: controller.hasText,
            builder: (context, hasText, _) {
              if (!hasText) return const SizedBox.shrink();
              return IconButton(
                onPressed: controller.clear,
                tooltip: clearTooltip,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 32,
                ),
                icon: Icon(
                  options.clearIcon ?? Icons.close_rounded,
                  size: 18,
                  color: iconColor,
                ),
              );
            },
          ),
      ],
    );
  }
}
