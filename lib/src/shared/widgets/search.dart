import 'dart:async';

import 'package:flutter/widgets.dart';

/// State and typing rules of a page search, so no page writes its own [Timer]
/// or `setState`.
///
/// Hand it to `BaseWidget(search: ...)` or `FrostedAppBar(search: ...)`. The
/// bar adds a search button as the first action, swaps the title for a search
/// field when the button is tapped, and wires everything to this controller.
///
/// [onQuery] receives the trimmed text:
/// - after [debounce] of no typing,
/// - at once on [submit], [clear] and [close],
/// - never twice in a row with the same text (an empty field that is closed
///   again is silent).
///
/// The page creates the controller once (for example in `initState`) and calls
/// [dispose] when it is done. The high-frequency state ([isOpen], [hasText] and
/// [textDirection]) lives in [ValueNotifier]s, so typing never rebuilds the
/// page: only the small parts of the app bar that listen to them.
///
/// ```dart
/// late final _search = FrostedSearchController(
///   onQuery: (query) => setState(() => _query = query),
/// );
///
/// @override
/// void dispose() {
///   _search.dispose();
///   super.dispose();
/// }
///
/// BaseWidget(title: 'Payments', search: _search, child: ...);
/// ```
class FrostedSearchController {
  /// Creates a search controller that reports queries through [onQuery].
  FrostedSearchController({
    required this.onQuery,
    this.debounce = const Duration(milliseconds: 350),
    this.autofocus = true,
  }) {
    text.addListener(_onTextChanged);
  }

  /// Called with the trimmed query; see the class documentation for when.
  final ValueChanged<String> onQuery;

  /// How long typing must pause before [onQuery] is called.
  final Duration debounce;

  /// Whether [open] focuses the field (and raises the keyboard) automatically.
  ///
  /// Defaults to true. Set it to false to show the field without the keyboard
  /// until the user taps it.
  final bool autofocus;

  /// The text field's controller.
  ///
  /// Setting its text from code (a history tap, a barcode scan) also reaches
  /// [onQuery] through the normal debounce.
  final TextEditingController text = TextEditingController();

  /// The text field's focus node.
  final FocusNode focusNode = FocusNode();

  /// Whether the search field currently replaces the app bar title.
  final ValueNotifier<bool> isOpen = ValueNotifier<bool>(false);

  /// Whether the field is not empty. Drives the visibility of the clear button.
  final ValueNotifier<bool> hasText = ValueNotifier<bool>(false);

  /// Direction of the typed text, or `null` to follow the surrounding
  /// [Directionality].
  ///
  /// The notifier only fires when the direction actually changes, so a long
  /// query of one script notifies once.
  final ValueNotifier<TextDirection?> textDirection =
      ValueNotifier<TextDirection?>(null);

  Timer? _timer;
  String _lastText = '';
  String _lastQuery = '';
  bool _disposed = false;

  /// The last query [onQuery] was given (empty when none was sent yet).
  String get query => _lastQuery;

  /// Resolves the direction of [value] from its first strongly directional
  /// letter: [TextDirection.rtl] for Arabic and Hebrew script,
  /// [TextDirection.ltr] for Latin script, and `null` when there is none.
  @visibleForTesting
  static TextDirection? directionOf(String value) {
    for (final unit in value.runes) {
      final isRtl =
          (unit >= 0x0590 && unit <= 0x08FF) ||
          (unit >= 0xFB1D && unit <= 0xFDFF) ||
          (unit >= 0xFE70 && unit <= 0xFEFF);
      if (isRtl) return TextDirection.rtl;
      final isLatin =
          (unit >= 0x41 && unit <= 0x5A) ||
          (unit >= 0x61 && unit <= 0x7A) ||
          (unit >= 0xC0 && unit <= 0x24F);
      if (isLatin) return TextDirection.ltr;
    }
    return null;
  }

  /// Shows the search field and, when [autofocus] is true, focuses it after the
  /// next frame.
  void open() {
    if (_disposed || isOpen.value) return;
    isOpen.value = true;
    if (!autofocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed && isOpen.value) focusNode.requestFocus();
    });
  }

  /// Empties the field and tells [onQuery] right away, without closing it.
  void clear() {
    if (_disposed) return;
    text.clear();
    _timer?.cancel();
    _emit('');
  }

  /// Clears the field, closes it and drops the keyboard.
  void close() {
    if (_disposed) return;
    clear();
    isOpen.value = false;
    focusNode.unfocus();
  }

  /// Opens the field when it is closed and closes it when it is open.
  void toggle() => isOpen.value ? close() : open();

  /// Handles the keyboard's search key: reports the query without waiting for
  /// the debounce and hides the keyboard.
  void submit() {
    if (_disposed) return;
    _timer?.cancel();
    _emit(text.text.trim());
    focusNode.unfocus();
  }

  void _onTextChanged() {
    final value = text.text;
    // Selection and composing changes also notify; only a change of the text
    // itself is typing.
    if (value == _lastText) return;
    _lastText = value;
    hasText.value = value.isNotEmpty;
    textDirection.value = directionOf(value);
    _timer?.cancel();
    _timer = Timer(debounce, () => _emit(value.trim()));
  }

  void _emit(String value) {
    if (_disposed || value == _lastQuery) return;
    _lastQuery = value;
    onQuery(value);
  }

  /// Releases the timer, controllers and notifiers. The controller must not be
  /// used afterwards.
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    text.removeListener(_onTextChanged);
    text.dispose();
    focusNode.dispose();
    isOpen.dispose();
    hasText.dispose();
    textDirection.dispose();
  }
}
