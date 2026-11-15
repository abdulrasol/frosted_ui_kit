import 'package:example_app/src/shared/playground_background.dart';
import 'package:frosted_ui_kit/frosted_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

/// Demonstrates the standard page search of [BaseWidget].
///
/// The only thing the page owns is a [FrostedSearchController]. Typing never
/// calls `setState`: the controller waits for a pause (350 ms), trims the text
/// and reports a query only when it changed, so the list below is filtered once
/// per query instead of once per key press.
class SearchCatalog extends StatefulWidget {
  /// Creates the search catalog page.
  const SearchCatalog({super.key});

  @override
  State<SearchCatalog> createState() => _SearchCatalogState();
}

class _SearchCatalogState extends State<SearchCatalog> {
  static final List<String> _invoices = List<String>.generate(
    200,
    (i) => 'Invoice #${1000 + i}  ·  Customer ${i % 17 + 1}',
    growable: false,
  );

  late final FrostedSearchController _search = FrostedSearchController(
    onQuery: _onQuery,
  );

  List<String> _results = _invoices;
  int _queryCalls = 0;
  bool _customized = false;

  /// Every field of [FrostedSearchOptions] is optional. The default options are
  /// used until the switch below applies this custom set.
  static const FrostedSearchOptions _customOptions = FrostedSearchOptions(
    hint: 'Find an invoice or a customer',
    searchIcon: Icons.manage_search_rounded,
    closeIcon: Icons.cancel_outlined,
    fieldIcon: Icons.receipt_long_outlined,
    openTooltip: 'Find invoices',
    closeTooltip: 'Done searching',
    buttonPlacement: FrostedSearchButtonPlacement.last,
    textCapitalization: TextCapitalization.words,
  );

  void _onQuery(String query) {
    final needle = query.toLowerCase();
    setState(() {
      _queryCalls++;
      _results = needle.isEmpty
          ? _invoices
          : _invoices
                .where((item) => item.toLowerCase().contains(needle))
                .toList(growable: false);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return BaseWidget(
      title: 'Search',
      search: _search,
      searchOptions: _customized
          ? _customOptions
          : const FrostedSearchOptions(hint: 'Search invoices'),
      // The bar stays visible while the search is open, even though the list
      // below hides it on scroll.
      appBarScrollBehavior: AppBarScrollBehavior.hideAll,
      child: Stack(
        children: [
          const Positioned.fill(child: PlaygroundBackground()),
          ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 88, 16, 120),
            itemCount: _results.isEmpty ? 1 : _results.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_results.length} results  ·  onQuery called '
                        '$_queryCalls time(s)',
                        style: TextStyle(
                          color: onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Custom icons, texts and placement'),
                        subtitle: const Text(
                          'Applies a FrostedSearchOptions to the app bar',
                        ),
                        value: _customized,
                        onChanged: (value) =>
                            setState(() => _customized = value),
                      ),
                    ],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                // A plain tinted tile keeps a 200-item list cheap: only the
                // app bar owns a backdrop blur.
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: onSurface.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: onSurface.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(_results[index - 1]),
                  ),
                ),
              );
            },
          ),
          if (_results.isEmpty)
            Center(
              child: Text(
                'No invoices match this search.',
                style: TextStyle(color: onSurface.withValues(alpha: 0.7)),
              ),
            ),
        ],
      ),
    );
  }
}
