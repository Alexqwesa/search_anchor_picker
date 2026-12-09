import 'package:flutter/material.dart';
import 'package:search_anchor_picker/search_anchor_picker.dart';

import 'example_card.dart';
import 'people.dart';

/// Default search field reloads [PickerConfig.itemsLoader] with `query`.
class ServerSearchCard extends StatefulWidget {
  const ServerSearchCard({super.key});

  @override
  State<ServerSearchCard> createState() => _ServerSearchCardState();
}

class _ServerSearchCardState extends State<ServerSearchCard> {
  final Set<int> _selected = {1};
  String _lastRequest = 'GET /people?page=1';
  String _lastResult =
      'Ada Lovelace, Alan Turing, Grace Hopper, Katherine Johnson';

  @override
  Widget build(BuildContext context) {
    return ExampleCard(
      title: 'Server search, default search field',
      persist: 'onClose',
      difference:
          'Open the picker to load the first page, from Ada to Katherine. Type “lin” and the fake server returns Linus Torvalds. Try “kernel” to find him by team. In remote mode, itemsLoader receives the query and the picker shows the matches the server returns.\n\n'
          'Ada stays selected as you search. Her cached row under Selected lets you uncheck her without clearing the query. The footer shows the last request and its results.',
      sourceTag: 'server-search-default-search-field',
      footer: Text(
        '$_lastRequest\n→ $_lastResult',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace', height: 1.4),
      ),
      child: /*source:server-search-default-search-field*/
          SearchAnchorPicker<Person>(
            config: peopleConfig(
              title: 'Server search, default search field',
              itemsLoader: _loadPage,
              searchMode: PickerSearchMode.remote,
            ),
            initialSelectedIds: _selected.toList(),
            initialSelectedItemCache: peopleIn(_selected),
            isFullScreen: false,
            viewHintText: 'Search people',
            viewConstraints: popupConstraints,
            onClose: (result) {
              setState(() => applyDelta(_selected, result));
            },
            triggerBuilder: (context, open, _) => peopleFieldTrigger(
              open,
              _selected,
              onDeleted: (id) => setState(() => _selected.remove(id)),
            ),
          ) /*source-end:server-search-default-search-field*/,
    );
  }

  /// Fake GET /people. Invoked by the picker as [PickerConfig.itemsLoader]
  /// on open and whenever the default search field text changes.
  Future<List<Person>> _loadPage(BuildContext context, String query) async {
    final trimmed = query.trim();
    final request = trimmed.isEmpty
        ? 'GET /people?page=1'
        : 'GET /people?q=${Uri.encodeQueryComponent(trimmed)}';
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final results = trimmed.isEmpty
        ? people.take(4).toList()
        : people.where((person) {
            final needle = trimmed.toLowerCase();
            return person.name.toLowerCase().contains(needle) ||
                person.team.toLowerCase().contains(needle);
          }).toList();
    final resultLabel = results.isEmpty
        ? '(empty)'
        : namesOf({for (final person in results) person.id});
    if (context.mounted) {
      setState(() {
        _lastRequest = request;
        _lastResult = resultLabel;
      });
    }
    return results;
  }
}
