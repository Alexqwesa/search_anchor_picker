---
name: search-anchor-picker
description: Integrate SearchAnchorPicker into a Flutter app, including server-side search, delta persistence, nested pickers, bulk controls, and visual customization.
---

# Search Anchor Picker Consumer Skill

Import `search_anchor_picker` in the widget that opens the picker:

```dart
import 'package:search_anchor_picker/search_anchor_picker.dart';
```

## Choose when to persist

| Use case | API |
| --- | --- |
| Save the whole session delta when the popup closes | `onClose` |
| Save each accepted delta as it happens | `onChange` |
| Nested sublist membership | `SubPickerTile` + `onClose`; call `notifyParent()` after every successful `onChange` for immediate parent sync, or never in that session |
| Bulk user intent in a custom header | Picker controller selection methods |
| Copy an already-persisted change into the open picker's checkboxes | `controller.syncPending(...)` |

Choose one callback to write to the backend. Checking and unchecking the
same person calls `onChange` twice. Those edits cancel out in `onClose`,
which compares user edits with the selection at opening. Skip the write when
both sets are empty. Updating `initialSelectedIds` refreshes the checkboxes
and leaves that baseline in place.

## Basic integration

```dart
final debounce = Debouncer();

Future<List<Person>> searchPeople(String query) {
  if (query.isEmpty) return api.searchPeople(query);
  return debounce.run(() => api.searchPeople(query));
}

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
);
```

After persistence succeeds, update the parent's selected-ID state. That state
becomes the seed for the next open.

## Selection safety

`itemsLoader` supplies the rows for a search or page. Even a stale page, a
load error, or an empty result leaves selected IDs intact. Apply only the
`added` and `removed` IDs reported by your save callback.

Pass the app's last known selection as `initialSelectedIds` while refreshing
it. Passing an empty list clears the visible checkboxes. That external update
does not count as a user removal or change what `onClose` reports.

If the app already has item records for selected IDs, pass them as
`initialSelectedItemCache`. When a page omits one of those people, their row
appears under Selected. If loading fails, the error appears above the cached
rows. Search filters only Results. The cache supplies display data and leaves
selection and `onClose` deltas alone.

`PickerSearchMode` chooses how the default search box works. `local` (default)
calls `itemsLoader` on open and filters the snapshot with `searchTermsOf`.
`remote` reloads with the box text and shows that page as-is (`searchTermsOf`
is unused). `hybrid` reloads, then filters the returned page locally.
Debounce a remote search with `Debouncer` (or an equivalent API gate); the
picker does not. Skip the wait when `query` is empty.

## Save callbacks

`onChange` runs after the checkboxes move. Throw if the write fails so the
picker restores them. To block a removal or ask for confirmation before
the checkbox moves, set `PickerUnselectPolicy` in `relatedListItemStatusOf`.
A blocked or cancelled change makes no save call. A bulk command sends all
affected IDs in one delta, which the callback can save in one request.

The popup stays open while `onClose` saves. If the callback throws, the
picker reports the error and offers Keep editing or Close without saving.
Customize the saving indicator with `closeSavingBuilder` and the error
prompt with `closeSaveFailedBuilder`. Use `viewOnClose` for work that should
run once the popup has closed.

## Item reloads

Do not rely on replacing an inline `PickerConfig(...)` to reload data. Parent
rebuilds rebind the latest configuration but intentionally do not call
`itemsLoader`. One config instance binds to one picker; a second attach
throws. `copyWith()` returns an unbound copy (`open` / `close` stay on the
original).

Use one explicit reload signal:

- Default search-field text when `searchMode` is `remote` or `hybrid`.
- `controller.refresh()` for a command initiated by popup UI.
- `config.listenable` for repository/notifier-driven invalidation. It is
  subscribed only while the picker is open.
- `config.reloadKey` for declarative revisions. Changing its value while open
  reloads once; rebuilding with an equal value does not.

Closed pickers do not reload. Opening always invokes the latest configured
`itemsLoader`, and stale request completions cannot overwrite a newer result.

## Header controller

`headerBuilder` receives a `GenericPickerController<T, K>` containing pending
state and popup commands:

```dart
headerBuilder: (context, controller, items) => [
  TextButton(
    onPressed: controller.selectFiltered,
    child: const Text('Select results'),
  ),
  TextButton(
    onPressed: controller.clearFiltered,
    child: const Text('Clear results'),
  ),
];
```

- `selectLoaded()` and `clearLoaded()` affect all IDs in the current loaded
  result and record explicit deltas.
- `selectFiltered()` and `clearFiltered()` affect loaded IDs matching the current
  query and record explicit deltas. With an empty query, filtered equals loaded.
- A bulk command reaches `onChange` as one delta over every affected ID, not
  one delta per row, so write it as a single request.
- `setSelected(id, selected)` changes one ID and records an explicit delta.
- `pendingIds` is an immutable snapshot; `pendingIdsListenable` supports reactive
  custom header UI.
- `refresh()` reloads items and `close()` closes the current popup.
- `getKey(id)` creates a popup-lifetime key for stateful header children. Do not
  retain the controller or its keys after close.
- Call `syncPending(added:, removed:)` after another part of the app has saved
  a change. In the open picker, it checks `added` IDs and unchecks `removed`
  IDs. An ID in both sets ends up unchecked. Update the app state that supplies
  `initialSelectedIds` separately. Neither `onChange` nor `onClose` reports the
  mirrored change again.

Loaded and filtered commands never touch hidden server-side selections.

## Nested picker

Use `SubPickerTile` when a parent picker contains a secondary membership list:

```dart
headerBuilder: (context, controller, items) => [
  SubPickerTile<Person>(
    title: 'Directory membership',
    config: directoryConfig,
    initialSelectedIds: directoryIds,
    menuOffset: const Offset(30, 12),
    onClose: (result) async {
      await directoryApi.add(result.added);
      await directoryApi.remove(result.removed);
    },
  ),
];
```

Sub-list membership and parent selection are independent by default. Supplying
`parentController` alone does not change that. Opt in when child changes should
update the open parent's checkboxes:

```dart
SubPickerTile<Person>(
  parentController: controller,
  parentSelectionEffect: SubPickerParentSelectionEffect.deselectRemoved,
  onClose: (result) async {
    await directoryApi.add(result.added);
    await directoryApi.remove(result.removed);
  },
)
```

With a child `onClose`, parent checkboxes update once the save succeeds.
With only `onChange`, they update after each accepted change. To update
immediately when using both callbacks, call `notifyParent()` after every
successful `onChange` during that opening. Otherwise leave it out throughout
the opening. Choosing Close without saving skips the deferred update and
preserves changes already sent to the parent.

```dart
onChange: (delta, notifyParent) async {
  await directoryApi.add(delta.added);
  await directoryApi.remove(delta.removed);
  notifyParent();
},
```

Choose `selectAdded` to check additions, `deselectRemoved` to uncheck removals,
or `mirror` to do both. `none` is the default. The effect covers child row
taps and bulk commands. It updates only the open parent's checkboxes. If the
backend stores parent selection separately, save both records in the child's
callback and update the parent's `initialSelectedIds` for the next opening.
The mirrored change produces no parent `onChange` or `onClose` delta.

## Related-list status

By default, a row shows only its own selection and allows removal. Supply
`relatedListItemStatusOf` to show membership in another list or restrict
removal. If that status changes while open, notify
`relatedListItemStatusListenable` to redraw the row.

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
  // data adapters...
)
```

- `auxiliaryMembership` is display only: `member`, `notMember`, or `unknown`.
- Absence from a partial result is `unknown`. An item flag can return
  `member` or `notMember` without loading the whole list. `unknown` is only
  the icon. `onChange` / `onClose` do not receive this status; re-check from
  IDs there if needed, then update the directory and notify its listeners.
- Default icons are filled, outlined, and search-marked person icons. `iconOf`
  takes precedence.
- `allow` unselects, `blocked` keeps selection and shows a warning, `confirm`
  asks first. Replace the default warning and confirmation UI with
  `unselectWarningBuilder` and `unselectConfirmationBuilder`.
- `relatedListItemStatusListenable` redraws while open and does not call
  `itemsLoader`. It is not subscribed while closed.

Desktop submenus may use `menuOffset`. Mobile defaults to a full-screen view;
set `isFullScreen` explicitly only when the application intentionally differs
from SearchAnchor behavior.

Anchored views may close from an outside tap. Full-screen views have no outside
area and use the default localized back button. If you provide `viewLeading`,
keep a visible control that closes the picker. If you replace the complete
search field with `searchFieldBuilder`, wire the builder's `close` callback into
your custom UI and pass the given `TextEditingController` to the field.
The picker watches `.text` while open. Use the builder's `close` or
`config.close()`. `config.isAttached` / `config.isOpen` report bind and
overlay state.

## Visual customization

Prefer explicit SearchAnchor-style properties or `SearchViewTheme` before
replacing widgets. Resolution order is explicit property, theme, then default.

Focused builders replace only their own region:

- `triggerBuilder`, `headerBuilder`, `itemBuilder`
- `searchFieldBuilder`, `resultsBuilder`
- `loadingBuilder`, `emptyBuilder`, `errorBuilder`
- `viewBuilder`, `viewSurfaceBuilder`

Omitting `triggerBuilder` keeps the compact search icon. For an outlined field
with selected chips, use `DefaultPickerFieldTrigger` from `triggerBuilder`.
Tapping the field, a chip, or Add / Change opens the picker. Chip delete calls
`onDeleted` and is not a picker-session delta; persist it yourself. Use
`showChips: false` to hide chips. Multi-select labels the button Add; single
modes label it Change.

```dart
triggerBuilder: (context, open, _) => DefaultPickerFieldTrigger<int>(
  selectedIds: selectedIds,
  labelOf: (id) => names[id] ?? '#$id',
  onOpen: open,
  onDeleted: selectedIds.remove,
),
```

`itemBuilder` receives
`(context, item, isSelected, relatedListItemStatus, source, toggle)`.
Read `relatedListItemStatus` and `source` (`loaded` vs
`initialSelectedItemCache`). Prefer wrapping `DefaultPickerItemTile` with
`title` / `subtitle` instead of replacing the row. The supplied `toggle`
retains the core unselect policy.

The default empty view uses built-in locale-aware “No items” and “No results”
messages. Prefer `emptyText` and `noResultsText` for wording-only overrides; use
`emptyBuilder` when the application needs a different layout or behavior.
Retry and default unselect feedback use the same locale resolver. Back, clear,
search, and cancel labels come from Flutter `MaterialLocalizations`.

Core popup placement, focus, keyboard handling, loading, and selection lifecycle
remain active when a visual builder is supplied. Default and convenience widgets
are also exported from `package:search_anchor_picker/widgets.dart`.

## Integration check

Before finishing a consumer change, verify:

- Closing and reopening uses the latest authoritative selected IDs.
- A partial or empty server response does not remove hidden selections.
- `added` and `removed` update application state independently.
- Rejected optimistic and awaited toggles leave correct checkbox state.
- Nested removals synchronize once and additions follow the intended parent UX.
- Loading, empty, error/retry, Escape/back, and mobile full-screen behavior work.
