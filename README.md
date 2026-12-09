# Search Anchor Picker

A Flutter Material 3 picker with a `SearchAnchor`-style search field. Select
one item or several, or open a nested picker to edit another list.
[Try the picker gallery](https://alexqwesa.github.io/search_anchor_picker/)

[![Tests](https://github.com/Alexqwesa/search_anchor_picker/actions/workflows/publish.yml/badge.svg)](https://github.com/Alexqwesa/search_anchor_picker/actions/workflows/publish.yml)
[![Coverage](https://codecov.io/gh/Alexqwesa/search_anchor_picker/graph/badge.svg)](https://codecov.io/gh/Alexqwesa/search_anchor_picker)
[![pub package](https://img.shields.io/pub/v/search_anchor_picker.svg)](https://pub.dev/packages/search_anchor_picker)
[![pub points](https://img.shields.io/pub/points/search_anchor_picker)](https://pub.dev/packages/search_anchor_picker/score)
[![Live demo](https://img.shields.io/badge/live%20demo-open-blue)](https://alexqwesa.github.io/search_anchor_picker/)

## Features

- SearchAnchor-compatible popup styling and `SearchViewTheme` support.
- Anchored desktop popups and full-screen mobile views by default.
- Multi, single, and single-optional selection modes.
- Nested `SubPickerTile` menus with optional animated offsets.
- Optional selected-first ordering, frozen at open so toggles do not reshuffle
  the list. Default is on (`selectedFirst: true`).
- In `local` mode (the default), typing filters the loaded items. In `remote`
  mode, typing fetches a new page. In `hybrid` mode, it also filters that page.
  Selected items stay selected across searches and pages.
- Save each change in `onChange` or save the additions and removals together in
  `onClose`.
- Optional `PickerUnselectPolicy` (allow / blocked / confirm) per row via
  `relatedListItemStatusOf`.
- Replace individual parts of the popup with builders.
- Triggers need no permanent `GlobalKey`. The picker allocates popup resources
  when it opens.

## Installation

```yaml
dependencies:
  search_anchor_picker: ^0.2.3
```

## Basic picker

```dart
final selectedIds = <int>{};

SearchAnchorPicker<Person>(
  config: PickerConfig<Person>(
    title: 'Pick people',
    searchMode: PickerSearchMode.remote,
    itemsLoader: (context, query) => searchPeople(query),
    idOf: (person) => person.id,
    labelOf: (person) => person.name,
  ),
  initialSelectedIds: selectedIds.toList(),
  onClose: (result) async {
    await api.addPeople(result.added);
    await api.removePeople(result.removed);
  },
  triggerBuilder: (context, open, version) => IconButton(
    tooltip: 'Pick people',
    onPressed: open,
    icon: const Icon(Icons.person_search),
  ),
);
```

Pass your app's selected IDs as `initialSelectedIds`. After a successful
`onClose` save, update those IDs so the next opening shows the saved selection.
If saving fails, the popup lets the user keep editing or close without saving.

If your app already has the selected items, pass them as
`initialSelectedItemCache`. For example, if Ada is selected and a search
returns only Linus, Ada still appears under **Selected**. The query filters
**Results**. If you uncheck Ada, her row stays until close so you can undo.
If `itemsLoader` fails, the cached rows appear below the error. The cache
supplies row data. The IDs to save come from `added` and `removed`.

## Reloading items

You can create `PickerConfig(...)` inline. On a parent rebuild the open picker
uses the new configuration and keeps its loaded items.

One `PickerConfig` instance binds to one picker. A second widget with the
same instance throws. `copyWith()` is an unbound copy, so two pickers can
share loaders via `config.copyWith()`. `open()` / `close()` stay on the
instance that is bound.

To reload an open picker:

- Type or clear the default search field when `searchMode` is `remote` or
  `hybrid` (`itemsLoader` is called with `query`).
- Call `controller.refresh()` from custom popup UI.
- Provide `config.listenable`; notifications reload only while the popup is open.
- Change `config.reloadKey` for declarative revision-based reloads.

```dart
PickerConfig<Person>(
  searchMode: PickerSearchMode.remote,
  reloadKey: resultsRevision,
  listenable: repository.changes,
  itemsLoader: (context, query) => repository.search(query),
  idOf: (person) => person.id,
  labelOf: (person) => person.name,
);
```

A closed picker never subscribes or reloads. Its next open always calls the
latest `itemsLoader` once.

## SearchAnchor styling

The default view resolves values in the same order as Flutter `SearchAnchor`:

1. Explicit picker parameter.
2. `ThemeData.searchViewTheme` / `SearchViewTheme`.
3. Material 3 SearchAnchor defaults.

```dart
SearchAnchorPicker<Person>(
  config: config,
  initialSelectedIds: selectedIds,
  viewHintText: 'Search people',
  viewConstraints: const BoxConstraints(
    minWidth: 420,
    minHeight: 260,
    maxHeight: 560,
  ),
  viewShape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  ),
  viewBackgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
);
```

Supported SearchAnchor-style options include `isFullScreen`, `viewLeading`,
`viewTrailing`, `viewHintText`, surface colors, elevation, side, shape, bar
padding, header styles, divider color, constraints, view padding, `shrinkWrap`,
keyboard configuration, and open/close/change/submit callbacks.

On Android, iOS, and Fuchsia the default view is full screen. Desktop platforms
use an anchored popup. Set `isFullScreen` explicitly to override this behavior.
`menuOffset` only applies to anchored popups and is ignored in full-screen mode.
Anchored popups close when the user taps outside; a full-screen view has no
outside area, so its default search field always provides a localized back
button. Supplying `viewLeading` replaces that button, and a custom
`searchFieldBuilder` replaces the whole field; custom versions must expose the
provided `close` callback when users otherwise have no visible way to leave.
Pass a `TextEditingController` as `queryController` and wire it into a custom
field. The open picker watches `.text`, including changes made in code.
Use `config.open()` and `config.close()` to control it. Check
`config.isAttached` before reading `config.isOpen`.

## Optional default widgets

The core owns search state, selection, popup placement, focus, keyboard handling,
and lifecycle. Visual defaults are exported by both the main package and
`package:search_anchor_picker/widgets.dart`.

Choose the builder for the part you want to change:

- `triggerBuilder`, `headerBuilder`, and `itemBuilder`
- `searchFieldBuilder` and `resultsBuilder`
- `loadingBuilder`, `emptyBuilder`, and `errorBuilder`
- `viewBuilder` and `viewSurfaceBuilder`

Omitting `triggerBuilder` keeps the compact search icon. For a Material text
field with selected chips, pass `DefaultPickerFieldTrigger`:

```dart
SearchAnchorPicker<Person>(
  config: config,
  initialSelectedIds: selectedIds.toList(),
  onClose: (result) async {
    await api.addPeople(result.added);
    await api.removePeople(result.removed);
  },
  triggerBuilder: (context, open, _) => DefaultPickerFieldTrigger<int>(
    selectedIds: selectedIds,
    labelOf: (id) => names[id] ?? '#$id',
    onOpen: open,
    onDeleted: (id) => selectedIds.remove(id),
    selectionMode: SelectionMode.multi,
  ),
);
```

Tapping the field, a chip, or Add / Change opens the picker. Add is used for
multi-select; Change is used for `single` and `singleOptional`. Chip delete
icons call `onDeleted` and do not open the popup. That write is outside the
picker session, so persist it yourself if you also save from `onChange` or
`onClose`. Set `showChips: false` to keep the outlined field and button without
listing selected IDs.

`itemBuilder` receives
`(context, item, isSelected, relatedListItemStatus, source, toggle)`.
`source` is `PickerItemSource.loaded` or
`PickerItemSource.initialSelectedItemCache`. Custom rows can wrap
`DefaultPickerItemTile` with `title` / `subtitle` /
`relatedListItemStatus` instead of replacing the checkbox. Calling
`toggle` still uses the picker's unselect policy and selection logic.

The default empty view localizes “No items” and “No results” for several common
languages using the app's current locale. Set `emptyText` / `noResultsText` to
provide application wording, or use `emptyBuilder` to replace the region.
Default retry and unselect warning/confirmation text uses the same locale set;
Flutter `MaterialLocalizations` supplies back, clear, search, and cancel labels.

To retry a failed load from a custom error message, call `retry`:

```dart
errorBuilder: (context, error, stackTrace, retry) => Center(
  child: FilledButton.icon(
    onPressed: retry,
    icon: const Icon(Icons.refresh),
    label: const Text('Try again'),
  ),
),
```

The default popup widgets are not built while the popup is closed.

## Related-list status and sub-list membership

The checkbox shows who is selected in this picker. To show whether someone
also belongs to a directory, return a `PickerRelatedListItemStatus` from
`relatedListItemStatusOf`. By default, rows omit the membership icon and
allow users to uncheck them.

`auxiliaryMembership` controls the icon. A `member` gets a filled person
icon, a `notMember` an outline, and `unknown` a person with a search mark.
A custom `iconOf` overrides these icons. If the server returns
`isInDirectory` for each person, use that flag even with pagination. If all
you know is that Ada is missing from the current page, use `unknown`.

`unselectPolicy` controls what happens when the user unchecks a row.
`allow` unchecks it, `blocked` keeps it checked and shows a warning, and
`confirm` asks first. Use `unselectWarningBuilder` and
`unselectConfirmationBuilder` to customize that feedback.

Notify `relatedListItemStatusListenable` to redraw the icons and policies
while the popup is open. This leaves the `itemsLoader` results and both
pickers' selections alone. If saving requires a fresh membership check, look
up the IDs in your `onChange` or `onClose` callback and update the directory
there. To change parent checkboxes too, set `SubPickerParentSelectionEffect`
on the `SubPickerTile`.

```dart
PickerConfig<Person>(
  relatedListItemStatusListenable: directoryMembership,
  relatedListItemStatusOf: (person) => PickerRelatedListItemStatus(
    auxiliaryMembership: directoryMembership.value.contains(person.id)
        ? PickerAuxiliaryMembership.member
        : allDirectoryMembershipIdsLoaded
            ? PickerAuxiliaryMembership.notMember
            : PickerAuxiliaryMembership.unknown,
    unselectPolicy: person.isInUse
        ? PickerUnselectPolicy.blocked
        : PickerUnselectPolicy.allow,
  ),
  // itemsLoader, idOf, labelOf, and searchTermsOf...
),
```

## Nested pickers

`SubPickerTile` is an optional convenience widget for sublist membership:

```dart
headerBuilder: (context, controller, items) => [
  SubPickerTile<Person>(
    title: 'Manage directory membership',
    config: directoryConfig,
    initialSelectedIds: directoryIds,
    menuOffset: const Offset(30, 12),
    onClose: (result) async {
      await directoryApi.add(result.added);
      await directoryApi.remove(result.removed);
    },
  ),
],
```

Sub-list membership does not change parent selection by default. Opt in when
child changes should update the open parent's checkboxes:

```dart
SubPickerTile<Person>(
  parentController: controller,
  parentSelectionEffect: SubPickerParentSelectionEffect.deselectRemoved,
  // title, config, initialSelectedIds, and onClose...
)
```

Choose `selectAdded` to check added items, `deselectRemoved` to uncheck removed
items, or `mirror` for both. `none` is the default. The effect applies to
individual rows and bulk changes.

If the child saves in `onClose`, the parent checkboxes update after the save
succeeds. If the child uses only `onChange`, they update after each successful
change. When you supply both callbacks, choose one timing for each opening:
call `notifyParent()` after every successful `onChange` to update immediately,
or leave it out throughout that opening to update once on close.

For example, if checking Ada already saved her membership and notified the
parent, choosing **Close without saving** after a later error leaves Ada
checked. Any changes waiting for that close are discarded. The next time the
child opens, it can notify the parent again.

Parent effects update the open checkboxes through the controller. If the
backend stores parent selection separately, save that record in the child's
callback and update the parent's `initialSelectedIds` for the next opening.
The parent's `onChange` and `onClose` deltas contain only its own edits.
The child `onChange` callback receives `notifyParent` as its second argument:

```dart
onChange: (delta, notifyParent) async {
  await directoryApi.add(delta.added);
  await directoryApi.remove(delta.removed);
  notifyParent(); // every successful onChange, or never in this session
},
onClose: (result) {
  // If notifyParent was never called, parent sync happens here.
},
```

Blocked or cancelled changes leave the parent checkboxes alone. The parent
search field shows a spinner during a child save. Closing the child waits for
its pending `onChange` calls. Use `viewOnClose` to observe the popup closing.

## Server-side search safety

`searchMode` chooses how the default search field works. No custom view is
required.

```dart
final debounce = Debouncer();

Future<List<Person>> searchPeople(String query) {
  if (query.isEmpty) return api.searchPeople(query);
  return debounce.run(() => api.searchPeople(query));
}

SearchAnchorPicker(
  config: PickerConfig(
    searchMode: PickerSearchMode.remote, // reload(query), show that page
    itemsLoader: (context, query) => searchPeople(query),
    // idOf, labelOf...
  ),
  onQueryChanged: (query) {
    // Active query, including programmatic queryController.text writes.
  },
)
```

The open picker sends each text change to a remote `itemsLoader`. To group
keystrokes into one request, wrap the loader or repository call in a
`Debouncer`. Let an empty `query` through immediately so the first page
starts loading as soon as the picker opens. Only the latest result is shown.

```dart
PickerConfig(
  // searchMode: local (default): load once, filter with searchTermsOf
  itemsLoader: (context, query) => catalog,
  searchTermsOf: (person) => [person.name, person.email],
)
```

`hybrid` reloads on each query and filters the returned page locally. Use it
when the server returns more matches than you want to show. In every mode,
a selected ID missing from the current page stays selected.

Header buttons can change the selection:

- `clearLoaded()` / `selectLoaded()`
- `clearFiltered()` / `selectFiltered()`
- `setSelected(id, selected)`

Bulk helpers affect only the current loaded result. Hidden server-side selections
are untouched. Each command reports one delta, the same way a row toggle
reports one.

Use `syncPending(added:, removed:)` when another part of your app has already
saved a change. It checks the added IDs and unchecks the removed IDs in the
open popup. Update your app's `initialSelectedIds` separately for the next
opening. Neither `onChange` nor `onClose` reports the mirrored change again.

## Persistence

Choose one callback to write to your API. Both can observe the same edit.

| When to save | What your callback receives | If the save throws |
| --- | --- | --- |
| `onChange`, after the checkboxes move | One change per accepted row tap or bulk command | The picker restores the affected checkboxes. |
| `onClose`, while the popup is still open | All user additions and removals since opening, with opposite edits cancelled out | The picker reports the error and offers **Keep editing** or **Close without saving**. |

For example, check Ada and then uncheck her. That triggers two `onChange`
calls. At close, Ada appears in neither `added` nor `removed`. If both sets
are empty, skip the write. A parent update to `initialSelectedIds` refreshes
the checkboxes. The selection at opening remains the baseline for user edits.

Apply `added` and `removed` to the IDs your app already holds. A failed load
or an empty search leaves those IDs alone. Send bulk changes in a single
write. Saves for different IDs can finish in any order. A bulk command and a
row tap that touch the same ID run in order.

A blocked or cancelled removal stops before the checkbox moves or
`onChange` runs. Set `PickerUnselectPolicy` in `relatedListItemStatusOf` to
control that behavior. To replace the localized saving indicator or error
prompt, supply `closeSavingBuilder` or `closeSaveFailedBuilder`.

[//]: # (## Todo:)

[//]: # ()
[//]: # (Maybe rename open&#40;&#41; -> openView&#40;&#41;, close&#40;[reason]&#41; -> closeView&#40;selectedText&#41; as in SearchAnchor?)
[//]: # (Minor edge case: anchored popup does not track a trigger that physically moves while the popup is open. maybe just close on change geometry, or use CompositedTransformFollower again?)
## License

MIT
