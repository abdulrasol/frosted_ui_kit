# Page Search in the App Bar

`FrostedSearchController` adds a standard, lightweight page search to
`FrostedAppBar` and `BaseWidget`. The page passes one controller; the bar adds a
search button, swaps the title for a search field when it is tapped, and the
controller reports debounced queries back to the page.

Available since `frosted_ui_kit` 2.1.0. It is opt-in: screens that do not pass a
`search` controller render and behave exactly as before.

**Everything about the search is optional and customizable.** The only required
piece is the controller's `onQuery` callback. Icons, tooltips, the placeholder
(helper text), the button placement, the buttons themselves, text styling, and
keyboard behavior all have sensible defaults and can be overridden one by one
through [`FrostedSearchOptions`](#customization-with-frostedsearchoptions).

## Quick start

```dart
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  late final FrostedSearchController _search = FrostedSearchController(
    onQuery: (query) => setState(() => _query = query),
  );
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      title: 'Payments',
      search: _search,
      searchHint: 'Search payments',
      child: PaymentsList(query: _query),
    );
  }
}
```

`FrostedAppBar(search: ...)` accepts the same parameters when you build the bar
yourself.

## What the bar does

- Adds a search button as the **first** trailing action, before `actions`
  (configurable: `FrostedSearchOptions.buttonPlacement`).
- While the search is open the field replaces the title **inside the same glass
  card**, so the bar still owns a single backdrop blur. The other actions give
  way to a close button.
- The system back gesture (and the Android back button) closes the search
  first; only the next back leaves the page.
- With `AppBarScrollBehavior.hideAll` or `collapseTitle`, `BaseWidget` keeps the
  bar fully visible while the search is open, so the field never scrolls away.
- The field direction follows the typed text: Arabic or Hebrew script is
  right-to-left, Latin script is left-to-right, and an empty field follows the
  surrounding `Directionality`.

## Query rules

`FrostedSearchController.onQuery` receives the **trimmed** text:

| Event | When `onQuery` is called |
| --- | --- |
| Typing | After `debounce` (default 350 ms) without further typing |
| Keyboard search key (`submit`) | Immediately |
| Clear button / `clear()` | Immediately, with an empty string |
| Close button / `close()` | Immediately, with an empty string |

It is never called twice in a row with the same text, so closing an empty search
is silent.

## API

### `FrostedSearchController`

| Member | Description |
| --- | --- |
| `FrostedSearchController({required onQuery, debounce, autofocus})` | Creates the controller. `debounce` defaults to 350 ms; `autofocus` (default `true`) controls whether `open()` focuses the field and raises the keyboard. |
| `text` | The `TextEditingController` of the field. Setting its text from code also reaches `onQuery`. |
| `focusNode` | The `FocusNode` of the field. |
| `isOpen` | `ValueNotifier<bool>`: whether the field replaces the title. |
| `hasText` | `ValueNotifier<bool>`: whether the field is not empty. |
| `textDirection` | `ValueNotifier<TextDirection?>`: direction of the typed text. |
| `query` | The last query given to `onQuery`. |
| `open()` / `close()` / `toggle()` | Show, hide, or flip the field. `close()` clears it first. |
| `clear()` | Empties the field without closing it. |
| `submit()` | Reports the query now and hides the keyboard. |
| `dispose()` | Releases the timer, controllers, and notifiers. Call it from `State.dispose`. |

### New parameters

| Widget | Parameter | Description |
| --- | --- | --- |
| `BaseWidget` | `search` | Turns the search on for the default app bar. |
| `BaseWidget` | `searchHint` | Shortcut for the placeholder (helper text). Wins over `searchOptions.hint`. |
| `BaseWidget` | `searchOptions` | Optional presentation settings; see below. |
| `FrostedAppBar` | `search` | Turns the search on. |
| `FrostedAppBar` | `searchHint` | Shortcut for the placeholder. |
| `FrostedAppBar` | `searchOptions` | Optional presentation settings; see below. |

`search` is ignored when `BaseWidget` is given its own `appbar` or
`isHideAppbar` is true.

## Customization with `FrostedSearchOptions`

`FrostedSearchOptions` is an immutable, `const`-friendly object. **Every field is
optional**: `null` means "use the package default", so you pass only what you
want to change.

```dart
BaseWidget(
  title: 'Customers',
  search: _search,
  searchOptions: const FrostedSearchOptions(
    hint: 'Search by name or phone',
    searchIcon: Icons.manage_search_rounded,
    showFieldIcon: false,
    keyboardType: TextInputType.phone,
    buttonPlacement: FrostedSearchButtonPlacement.last,
  ),
  child: ...,
)
```

### Text and tooltips

| Option | Default | Description |
| --- | --- | --- |
| `hint` | Localized "Search" | Placeholder (helper text) of the empty field. An empty string shows no placeholder. |
| `openTooltip` | Localized "Search" | Tooltip and semantic label of the button that opens the search. |
| `closeTooltip` | Localized "Close search" | Tooltip and semantic label of the close button. |
| `clearTooltip` | Localized "Clear search" | Tooltip and semantic label of the clear button inside the field. |

Placeholder resolution order: `searchHint` passed to the widget, then
`FrostedSearchOptions.hint`, then the localized default.

### Icons and visibility

| Option | Default | Description |
| --- | --- | --- |
| `searchIcon` | `Icons.search_rounded` | Icon of the button that opens the search. |
| `closeIcon` | `Icons.close_rounded` | Icon of the button that closes the search. |
| `fieldIcon` | `Icons.search_rounded` | Leading icon inside the field. |
| `clearIcon` | `Icons.close_rounded` | Icon of the clear button inside the field. |
| `showFieldIcon` | `true` | Set to `false` to hide the leading icon of the field. |
| `showClearButton` | `true` | Set to `false` to hide the clear button. The bar's close button still clears and closes. |

### Buttons

| Option | Default | Description |
| --- | --- | --- |
| `buttonPlacement` | `FrostedSearchButtonPlacement.first` | `first` puts the search button before the other actions, `last` after them. |
| `searchButtonBuilder` | `null` | Replaces the search button. Receives a callback that opens the search; `searchIcon` and `openTooltip` are then ignored. |
| `closeButtonBuilder` | `null` | Replaces the close button. Receives a callback that clears and closes the search; `closeIcon` and `closeTooltip` are then ignored. |

```dart
searchOptions: FrostedSearchOptions(
  searchButtonBuilder: (context, onPressed) => FrostedIconButton(
    icon: Icons.filter_alt_outlined,
    tooltip: 'Search payments',
    onPressed: onPressed,
  ),
),
```

### Text styling and keyboard

| Option | Default | Description |
| --- | --- | --- |
| `textStyle` | Ambient text style | Style of the typed text. |
| `hintStyle` | Muted text color | Style of the placeholder. |
| `iconColor` | Muted text color | Color of the field icons. |
| `cursorColor` | Theme cursor color | Color of the text cursor. |
| `textInputAction` | `TextInputAction.search` | Action key of the keyboard. |
| `keyboardType` | Platform text keyboard | For example `TextInputType.number` for a numeric search. |
| `textCapitalization` | `TextCapitalization.none` | Keyboard capitalization. |
| `inputFormatters` | `null` | Formatters applied to the typed text. |

### Behavior

Behavior options live on the controller, not on `FrostedSearchOptions`:

| Option | Default | Description |
| --- | --- | --- |
| `debounce` | 350 ms | Pause in typing before `onQuery` is called. |
| `autofocus` | `true` | Whether `open()` focuses the field. Use `false` to show the field without raising the keyboard. |

To reuse the same settings across screens, keep one `const` options object and
adjust it with `copyWith`:

```dart
const base = FrostedSearchOptions(showFieldIcon: false);
final withHint = base.copyWith(hint: 'Search payments');
```

`copyWith` keeps a field when the argument is omitted, so it cannot reset an
optional field to `null`; create a new instance for that.

## Performance notes

The feature is designed to cost almost nothing while idle and while typing:

- **One backdrop blur.** The field lives in the existing title card. It follows
  `FrostedPerformance` (`blurEnabled`, `blurScale`) and the Android alpha
  fallback automatically.
- **No page rebuilds.** `isOpen`, `hasText`, and `textDirection` are
  `ValueNotifier`s listened to only by the small parts of the bar that need
  them. The `BaseWidget` body is never rebuilt by opening, closing, or typing.
- **No per-key work in your page.** One `Timer` debounces typing, and
  `onQuery` fires only when the trimmed text changed. Your `setState` runs once
  per query, not once per key.
- **No per-key rebuild of the field.** The text direction notifier fires only
  when the script changes.
- **One short animation.** The field fades in once (160 ms, skipped when the
  platform disables animations). Nothing animates while typing, and the card
  width is not animated.
- **Built on demand.** The `TextField` exists only while the search is open.

For long lists, filter in `onQuery` (or ask your repository) and keep the result
in state, rather than filtering inside `build`.

## Localization

The default hint and the tooltips use the package localization keys
`searchHint`, `searchOpen`, `searchClose`, and `searchClear` (English and
Arabic). Without `FrostedAppLocalizations` in the widget tree, English fallbacks
are used. Pass `searchHint`, or the `hint`, `openTooltip`, `closeTooltip`, and
`clearTooltip` options, to override any of them (for example, to use your own
app's localized strings).

## Migrating a hand-written search

Before:

```dart
// A text field in the body, setState on every key press.
AppTextField(
  controller: _controller,
  onChanged: (_) => setState(() {}),
)
```

After:

```dart
late final _search = FrostedSearchController(
  onQuery: (query) => setState(() => _query = query),
);

BaseWidget(search: _search, title: 'Payments', child: ...)
```

Remove the body text field, your own `Timer` or debouncer, and the
`TextEditingController` the page used to own.

## Example

See `example/lib/src/screens/search_catalog.dart` (catalog entry **Search**) for
a runnable page that filters 200 items and shows how many times `onQuery` was
called.
