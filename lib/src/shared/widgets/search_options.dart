import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Where the search button is placed among the trailing actions of the app bar.
enum FrostedSearchButtonPlacement {
  /// Before the other actions (the default).
  first,

  /// After the other actions.
  last,
}

/// Builds a custom search or close button for the app bar.
///
/// [onPressed] opens (or closes) the search; wire it to your button's tap.
typedef FrostedSearchButtonBuilder =
    Widget Function(BuildContext context, VoidCallback onPressed);

/// Optional presentation settings for the page search of `FrostedAppBar` and
/// `BaseWidget`.
///
/// **Everything is optional.** A `null` value means "use the package default":
/// the default icons, the localized strings of the package (English and
/// Arabic), and the default text styling. Pass only what you want to change:
///
/// ```dart
/// BaseWidget(
///   search: _search,
///   searchOptions: const FrostedSearchOptions(
///     hint: 'Search customers',
///     searchIcon: Icons.manage_search_rounded,
///     showFieldIcon: false,
///     buttonPlacement: FrostedSearchButtonPlacement.last,
///   ),
///   child: ...,
/// )
/// ```
///
/// Options only change how the search looks and which keyboard it uses. How
/// queries are reported (debounce, trimming, de-duplication) belongs to
/// `FrostedSearchController`.
@immutable
class FrostedSearchOptions {
  /// Creates search presentation options. Every argument is optional.
  const FrostedSearchOptions({
    this.hint,
    this.searchIcon,
    this.closeIcon,
    this.fieldIcon,
    this.clearIcon,
    this.showFieldIcon = true,
    this.showClearButton = true,
    this.openTooltip,
    this.closeTooltip,
    this.clearTooltip,
    this.buttonPlacement = FrostedSearchButtonPlacement.first,
    this.searchButtonBuilder,
    this.closeButtonBuilder,
    this.textStyle,
    this.hintStyle,
    this.iconColor,
    this.cursorColor,
    this.textInputAction = TextInputAction.search,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
  });

  /// Placeholder (helper text) shown while the field is empty.
  ///
  /// `null` uses the localized "Search" of the package. An empty string shows no
  /// placeholder at all. A non-null `searchHint` passed directly to the widget
  /// takes precedence over this value.
  final String? hint;

  /// Icon of the button that opens the search in the app bar.
  ///
  /// Defaults to `Icons.search_rounded`. Ignored when [searchButtonBuilder] is
  /// set.
  final IconData? searchIcon;

  /// Icon of the button that closes the search in the app bar.
  ///
  /// Defaults to `Icons.close_rounded`. Ignored when [closeButtonBuilder] is
  /// set.
  final IconData? closeIcon;

  /// Icon shown at the start of the text field.
  ///
  /// Defaults to `Icons.search_rounded`. Use [showFieldIcon] to hide it.
  final IconData? fieldIcon;

  /// Icon of the clear button inside the field.
  ///
  /// Defaults to `Icons.close_rounded`. Use [showClearButton] to hide the
  /// button.
  final IconData? clearIcon;

  /// Whether the field shows its leading icon ([fieldIcon]). Defaults to true.
  final bool showFieldIcon;

  /// Whether the field shows a clear button while it contains text.
  ///
  /// Defaults to true. The close button of the bar still clears and closes the
  /// search when this is false.
  final bool showClearButton;

  /// Tooltip and semantic label of the button that opens the search.
  ///
  /// `null` uses the localized "Search".
  final String? openTooltip;

  /// Tooltip and semantic label of the button that closes the search.
  ///
  /// `null` uses the localized "Close search".
  final String? closeTooltip;

  /// Tooltip and semantic label of the clear button.
  ///
  /// `null` uses the localized "Clear search".
  final String? clearTooltip;

  /// Where the search button goes among the trailing actions. Defaults to
  /// [FrostedSearchButtonPlacement.first].
  final FrostedSearchButtonPlacement buttonPlacement;

  /// Replaces the default search button of the bar.
  ///
  /// The builder receives the callback that opens the search. When set,
  /// [searchIcon] and [openTooltip] are ignored.
  final FrostedSearchButtonBuilder? searchButtonBuilder;

  /// Replaces the default close button of the bar.
  ///
  /// The builder receives the callback that clears and closes the search. When
  /// set, [closeIcon] and [closeTooltip] are ignored.
  final FrostedSearchButtonBuilder? closeButtonBuilder;

  /// Style of the typed text. Defaults to the ambient text style.
  final TextStyle? textStyle;

  /// Style of the placeholder. Defaults to a muted version of the text color.
  final TextStyle? hintStyle;

  /// Color of the field icons. Defaults to a muted version of the text color.
  final Color? iconColor;

  /// Color of the text cursor. Defaults to the theme's cursor color.
  final Color? cursorColor;

  /// Action of the keyboard's action key. Defaults to [TextInputAction.search].
  final TextInputAction textInputAction;

  /// Keyboard type of the field (for example [TextInputType.number] for a
  /// numeric search). Defaults to the platform's text keyboard.
  final TextInputType? keyboardType;

  /// How the keyboard capitalizes the text. Defaults to
  /// [TextCapitalization.none].
  final TextCapitalization textCapitalization;

  /// Optional formatters applied to the typed text.
  final List<TextInputFormatter>? inputFormatters;

  /// Returns a copy with the given fields replaced.
  ///
  /// A field that is not passed keeps its current value, so a `null` argument
  /// cannot be used to clear an optional field; create a new instance for that.
  FrostedSearchOptions copyWith({
    String? hint,
    IconData? searchIcon,
    IconData? closeIcon,
    IconData? fieldIcon,
    IconData? clearIcon,
    bool? showFieldIcon,
    bool? showClearButton,
    String? openTooltip,
    String? closeTooltip,
    String? clearTooltip,
    FrostedSearchButtonPlacement? buttonPlacement,
    FrostedSearchButtonBuilder? searchButtonBuilder,
    FrostedSearchButtonBuilder? closeButtonBuilder,
    TextStyle? textStyle,
    TextStyle? hintStyle,
    Color? iconColor,
    Color? cursorColor,
    TextInputAction? textInputAction,
    TextInputType? keyboardType,
    TextCapitalization? textCapitalization,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return FrostedSearchOptions(
      hint: hint ?? this.hint,
      searchIcon: searchIcon ?? this.searchIcon,
      closeIcon: closeIcon ?? this.closeIcon,
      fieldIcon: fieldIcon ?? this.fieldIcon,
      clearIcon: clearIcon ?? this.clearIcon,
      showFieldIcon: showFieldIcon ?? this.showFieldIcon,
      showClearButton: showClearButton ?? this.showClearButton,
      openTooltip: openTooltip ?? this.openTooltip,
      closeTooltip: closeTooltip ?? this.closeTooltip,
      clearTooltip: clearTooltip ?? this.clearTooltip,
      buttonPlacement: buttonPlacement ?? this.buttonPlacement,
      searchButtonBuilder: searchButtonBuilder ?? this.searchButtonBuilder,
      closeButtonBuilder: closeButtonBuilder ?? this.closeButtonBuilder,
      textStyle: textStyle ?? this.textStyle,
      hintStyle: hintStyle ?? this.hintStyle,
      iconColor: iconColor ?? this.iconColor,
      cursorColor: cursorColor ?? this.cursorColor,
      textInputAction: textInputAction ?? this.textInputAction,
      keyboardType: keyboardType ?? this.keyboardType,
      textCapitalization: textCapitalization ?? this.textCapitalization,
      inputFormatters: inputFormatters ?? this.inputFormatters,
    );
  }
}
