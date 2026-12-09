# Technical Overview: Search Anchor Picker

## Architecture

- `GenericSearchAnchorPicker<T, K>` owns popup placement, focus, search loading,
  animation, keyboard handling, related-list status, and callback lifecycle.
- `PickerSelectionSession<K>` owns the open snapshot, current pending IDs, and
  explicit add/remove intent.
- `OverlayBody<T, K>` coordinates filtering and row toggles without choosing the
  surrounding popup surface or list layout. Missing selected rows from
  `initialSelectedItemCache` render in a Selected section (including as a
  fallback under a load error); search applies only to Results.
- Header widgets use `GenericPickerController<T, K>` to read the current
  selection, select or clear several rows, or mirror a change saved elsewhere.
- `SubPickerTile` is the optional nested-picker convenience widget, including
  parent-selection effects.
- Default view widgets, tooltip helpers, field trigger, and feedback UI are exported by
  `package:search_anchor_picker/widgets.dart`.

Never-opened pickers allocate no search, animation, selection-notifier, dynamic
key, or data-listener resources. Popup widgets, overlay entries, dynamic header
keys, and data subscriptions are released on close.

## SearchAnchor parity

The package uses its own `OverlayEntry` because Flutter `SearchAnchor` does not
support nested popup offsets. The view still follows SearchAnchor behavior:

- Explicit view properties override `SearchViewTheme`, which overrides copied
  Material 3 SearchAnchor fallback values.
- Mobile platforms default to full-screen; desktop platforms use an anchored
  popup sized from the anchor and effective view constraints.
- Full-screen mode ignores menu offsets, outer view padding, and popup sides.
- Anchored views support outside-tap closure. Full-screen views have no outside
  region and use the default search field's localized back button instead.
- Desktop placement uses SearchAnchor's left/right and bottom-edge fallback,
  then applies `menuOffset` only on axes with enough screen space.
- The opening animation uses the emphasized SearchAnchor curve and duration.
- The default empty region resolves compact built-in translations from the
  current locale, while text overrides and `emptyBuilder` remain optional.

Flutter's private SearchAnchor default class cannot be reused directly, so the
small public-value resolver is kept in `DefaultPickerView` support code. Parity
tests compare theme resolution, constraints, platform behavior, and placement.

## Loading and lifecycle

Each `PickerConfig` binds to one picker. Use `copyWith` for an unbound copy.
Replacing the config rebinds its controls and any open `Listenable`
subscription. The next opening uses the latest loader.

While open, the picker reloads on a controller refresh, a configured
`Listenable` notification, or a change to `reloadKey`. Multiple key changes
in one frame produce one reload. In `remote` and `hybrid` modes, changing
the query also calls `itemsLoader(context, query)`. Remote search displays
the returned page. Hybrid search filters it with `searchTermsOf`. The default
`local` mode filters the items already loaded.

`queryController` is the field's `TextEditingController`.
`PickerConfig.open` and `close` control the popup. `isAttached` and
`isOpen` report whether the picker is bound and the popup is visible.

Each load receives a generation number. The picker accepts items or errors
only from the latest generation. Removing the overlay on close or disposal
invalidates pending loads. Loading, empty results, and errors with a retry
button each have an optional builder.

Closing waits for pending row and bulk saves, then calls `onClose` with the
session result. The overlay stays visible during the save and ignores
repeated close requests. On success the picker removes the overlay and
releases its resources. On failure it reports the error through `FlutterError`
and lets the user keep editing or close without saving.

## Selection rules

`itemsLoader` supplies rows to display. A selected ID stays selected even
when a search, page change, or load error leaves it out of the results.

`PickerRelatedListItemStatus`, supplied by `relatedListItemStatusOf`, describes
auxiliary-list membership and unselect policy based on related-list usage.
`member`, `notMember`, and `unknown` do not alter pending
IDs. `unknown` preserves uncertainty when an item is absent from a partial
page; an authoritative per-item flag can establish membership without loading
the whole auxiliary list. The optional `relatedListItemStatusListenable`
subscription exists only while open and repaints rows without loading data.

Row taps, `setSelected`, and bulk commands all check the selection policy,
update the checkboxes, and call `onChange` with the affected IDs. A bulk
command produces one delta, which the app can save in one request. A failed
write restores the affected checkboxes. Writes that share an ID run in order.

Each opening starts a session from `initialSelectedIds`. The parent can
replace those IDs while the popup is open. It can also use `syncPending` to
check or uncheck IDs saved elsewhere, leaving the external selection alone.
Both operations update the display and preserve the record of user edits.

`onClose` reports the net user edits against the selection at opening.
Checking and then unchecking a row produces two `onChange` calls and cancels
out at close. Use one of the two callbacks to persist `added` and `removed`.

## Nested menus

`SubPickerTile` forwards the visual builders and SearchAnchor-style view
options. With the default `SubPickerParentSelectionEffect` of `none`, child
membership changes leave the parent selection alone. Use `selectAdded` to
check new members in the parent, `deselectRemoved` to uncheck former members,
or `mirror` for both.
With a child `onClose`, the effect runs once after a successful close-time
save. With only `onChange`, it runs after each accepted change. When both
callbacks are present, the child can call `notifyParent()` after every
successful `onChange` to apply the effect immediately. Otherwise it should
leave that call out for the whole opening.

The parent search field shows a spinner during the child save. On the next
frame, `syncPending` applies the update if the original parent session is
still open. Discarding a failed close skips the deferred update. Changes
already sent to the parent stay checked or unchecked. Each child opening
tracks its own notifications.

The effect updates the parent's checkboxes without generating a parent
`onChange` or `onClose` delta. Apps that store parent selection separately
must also save the parent record and update the IDs used on its next opening.

`SubPickerTile` forwards `onChange` (`PickerDelta`),
`onClose`, `closeSavingBuilder`, `closeSaveFailedBuilder`, and `headerBuilder`.

Nested overlays use no follower layers or permanent trigger keys. This avoids the
paint-transform failures that can occur when editing a search field under a
`CompositedTransformFollower`, and it keeps large closed widget lists inexpensive.
