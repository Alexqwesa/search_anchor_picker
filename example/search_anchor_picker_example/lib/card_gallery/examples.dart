import 'package:flutter/material.dart';
import 'package:search_anchor_picker/search_anchor_picker.dart';

import 'field_relation_card.dart';
import 'nested_card.dart';
import 'people.dart';
import 'server_search_card.dart';
import 'simple_card.dart';

class GallerySection {
  const GallerySection({
    required this.title,
    required this.caption,
    required this.cards,
  });

  final String title;
  final String caption;
  final List<Widget> cards;
}

List<GallerySection> gallerySections() => [
  GallerySection(
    title: 'Selection and row settings',
    caption:
        'Choose when to save, change the row order, or show which people belong to Directory.',
    cards: [
      const SimpleCard(
        title: 'Close save, multi',
        persistLabel: 'onClose',
        difference:
            'Check or uncheck someone, then close the picker. The field chips update when you close.',
        // source:close-save-multi
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'Close save, multi'),
//   initialSelectedIds: selected.toList(),
//   onClose: (result) {
//     selected
//       ..addAll(result.added)
//       ..removeAll(result.removed);
//   },
// );
// source-end:close-save-multi
        sourceTag: 'close-save-multi',
        seed: {1, 3},
      ),
      const SimpleCard(
        title: 'Change save, multi',
        persistLabel: 'onChange',
        difference:
            'Watch the field chips as you check or uncheck someone. Each change saves while the picker is open.',
        // source:change-save-multi
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'Change save, multi'),
//   initialSelectedIds: selected.toList(),
//   onChange: (delta) {
//     selected
//       ..addAll(delta.added)
//       ..removeAll(delta.removed);
//   },
// );
// source-end:change-save-multi
        sourceTag: 'change-save-multi',
        seed: {1, 3},
        persist: Persist.change,
      ),
      const SimpleCard(
        title: 'Single required',
        persistLabel: 'onClose',
        difference:
            'Choose another person to replace the current chip. Tapping the selected person keeps them selected.',
        // source:single-required
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'Single required'),
//   initialSelectedIds: selected.toList(),
//   selectionMode: SelectionMode.single,
//   onClose: (result) {
//     selected
//       ..addAll(result.added)
//       ..removeAll(result.removed);
//   },
// );
// source-end:single-required
        sourceTag: 'single-required',
        seed: {4},
        mode: SelectionMode.single,
      ),
      const SimpleCard(
        title: 'Single optional',
        persistLabel: 'onClose',
        difference:
            'Choose one person, or tap the selected person again to clear the field.',
        // source:single-optional
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'Single optional'),
//   initialSelectedIds: selected.toList(),
//   selectionMode: SelectionMode.singleOptional,
//   onClose: (result) {
//     selected
//       ..addAll(result.added)
//       ..removeAll(result.removed);
//   },
// );
// source-end:single-optional
        sourceTag: 'single-optional',
        seed: {4},
        mode: SelectionMode.singleOptional,
      ),
      const SimpleCard(
        title: 'Selected first',
        persistLabel: 'onClose',
        difference:
            'People selected when you open the picker appear first. Checking another person leaves their row in place.',
        // source:selected-first
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'Selected first', selectedFirst: true),
//   initialSelectedIds: selected.toList(),
//   onClose: (result) {
//     selected
//       ..addAll(result.added)
//       ..removeAll(result.removed);
//   },
// );
// source-end:selected-first
        sourceTag: 'selected-first',
        seed: {8, 12},
      ),
      const SimpleCard(
        title: 'Catalog order',
        persistLabel: 'onClose',
        difference:
            'With selectedFirst set to false, rows keep their catalog order even when you check or uncheck them.',
        // source:catalog-order
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'Catalog order', selectedFirst: false),
//   initialSelectedIds: selected.toList(),
//   onClose: (result) {
//     selected
//       ..addAll(result.added)
//       ..removeAll(result.removed);
//   },
// );
// source-end:catalog-order
        sourceTag: 'catalog-order',
        seed: {8, 12},
        selectedFirst: false,
      ),
      const SimpleCard(
        title: 'Inactive rows',
        persistLabel: 'onClose',
        difference:
            'Alan starts selected and locked. His row is grey, and tapping it leaves him checked.',
        // source:inactive-rows
// SearchAnchorPicker<Person>(
//   config: peopleConfig(
//     title: 'Inactive rows',
//     relatedListItemStatusOf: (person) =>
//         PickerRelatedListItemStatus(selectable: !person.locked),
//   ),
//   initialSelectedIds: selected.toList(),
//   onClose: (result) {
//     selected
//       ..addAll(result.added)
//       ..removeAll(result.removed);
//   },
// );
// source-end:inactive-rows
        sourceTag: 'inactive-rows',
        seed: {1, 2, 3},
        related: RelatedStatus.lockedInactive,
      ),
      const SimpleCard(
        title: 'Inactive rows plus onChange',
        persistLabel: 'selectable + onChange',
        difference:
            'Locked rows ignore taps and bulk commands. Changes to other rows save immediately.',
        // source:inactive-rows-plus-onchange
// SearchAnchorPicker<Person>(
//   config: peopleConfig(
//     relatedListItemStatusOf: (person) =>
//         PickerRelatedListItemStatus(selectable: !person.locked),
//   ),
//   onChange: (delta) { /* write selected */ },
// );
// source-end:inactive-rows-plus-onchange
        sourceTag: 'inactive-rows-plus-onchange',
        seed: {1, 3},
        persist: Persist.change,
        related: RelatedStatus.lockedInactive,
      ),
      const SimpleCard(
        title: 'Related-list icons',
        persistLabel: 'onClose',
        difference:
            'Each row shows a name and team. The person icon shows whether they belong to Directory. The checkbox shows whether you selected them.',
        // source:related-list-icons
// itemBuilder: (context, person, selected, status, source, toggle) {
//   return DefaultPickerItemTile(
//     selected: selected,
//     relatedListItemStatus: status,
//     onToggle: (_) => toggle(),
//     title: Text(person.name),
//     subtitle: Text(person.team),
//     selectionMode: SelectionMode.multi,
//   );
// }
// source-end:related-list-icons
        sourceTag: 'related-list-icons',
        seed: {1, 4},
        related: RelatedStatus.knownDirectory,
        richItemTile: true,
      ),
      const SimpleCard(
        title: 'In-use confirm',
        persistLabel: 'onClose',
        difference:
            'Unchecking a directory member in the list or from a field chip asks for confirmation. Cancel leaves them selected. Katherine is not in the directory and can leave without a prompt.',
        // source:in-use-confirm
// PickerConfig<Person>(
//   relatedListItemStatusOf: (person) => PickerRelatedListItemStatus(
//     unselectPolicy: directory.contains(person.id)
//         ? PickerUnselectPolicy.confirm
//         : PickerUnselectPolicy.allow,
//   ),
// );
// source-end:in-use-confirm
        sourceTag: 'in-use-confirm',
        seed: {1, 2, 5},
        related: RelatedStatus.confirmMember,
      ),
    ],
  ),
  GallerySection(
    title: 'Bulk operations',
    caption:
        'Use selectFiltered and clearFiltered for search matches, or selectLoaded and clearLoaded for the whole page. Each button sends one PickerDelta covering the rows it changed. Save it in one request. Disabled rows stay as they were.',
    cards: [
      const SimpleCard(
        title: 'Bulk: select / clear search results',
        persistLabel: 'onChange',
        difference:
            'Type a name and tap Select results. Only the matches are selected, and the chips update immediately. Clear results unchecks those same matches. An empty search matches everyone on the loaded page.',
        // source:bulk-select-clear-search-results
// SearchAnchorPicker<Person>(
//   onChange: (delta) async {
//     await api.updateMembers(added: delta.added, removed: delta.removed);
//   },
//   headerBuilder: (context, controller, items) => [
//     TextButton(
//       onPressed: controller.selectFiltered,
//       child: const Text('Select results'),
//     ),
//     TextButton(
//       onPressed: controller.clearFiltered,
//       child: const Text('Clear results'),
//     ),
//   ],
// );
// source-end:bulk-select-clear-search-results
        sourceTag: 'bulk-select-clear-search-results',
        seed: {1},
        persist: Persist.change,
        bulk: BulkCommands.filtered,
      ),
      const SimpleCard(
        title: 'Bulk: select / clear all loaded(not just filtered)',
        persistLabel: 'onChange',
        difference:
            'Search for Linus, then tap Select loaded. Everyone from Ada to Radia is selected in a single change. Clear loaded also applies to the whole page while the search is active.',
        // source:bulk-select-clear-all-loaded-not-just-filtered
// headerBuilder: (context, controller, items) => [
//   TextButton(
//     onPressed: controller.selectLoaded,
//     child: const Text('Select loaded'),
//   ),
//   TextButton(
//     onPressed: controller.clearLoaded,
//     child: const Text('Clear loaded'),
//   ),
// ],
// source-end:bulk-select-clear-all-loaded-not-just-filtered
        sourceTag: 'bulk-select-clear-all-loaded-not-just-filtered',
        seed: {1},
        persist: Persist.change,
        bulk: BulkCommands.loaded,
      ),
      const SimpleCard(
        title: 'Bulk + onClose',
        persistLabel: 'onClose',
        difference:
            'The wide header fits four buttons in one row. Try selecting the whole page, then clearing just the search results. Close the picker to save the remaining changes together and update the field chips.',
        // source:bulk-onclose
// SearchAnchorPicker<Person>(
//   viewConstraints: const BoxConstraints(
//     minWidth: 560,
//     maxWidth: 640,
//     minHeight: 320,
//     maxHeight: 520,
//   ),
//   onClose: (result) { /* one net write */ },
//   headerBuilder: (context, controller, items) => [
//     GridView.count(
//       crossAxisCount: 4,
//       shrinkWrap: true,
//       children: [
//         OutlinedButton(
//           onPressed: controller.selectFiltered,
//           child: const Text('Select results'),
//         ),
//         OutlinedButton(
//           onPressed: controller.clearFiltered,
//           child: const Text('Clear results'),
//         ),
//         OutlinedButton(
//           onPressed: controller.selectLoaded,
//           child: const Text('Select loaded'),
//         ),
//         OutlinedButton(
//           onPressed: controller.clearLoaded,
//           child: const Text('Clear loaded'),
//         ),
//       ],
//     ),
//   ],
// );
// source-end:bulk-onclose
        sourceTag: 'bulk-onclose',
        seed: {1},
        wide: true,
        bulk: BulkCommands.all,
        viewConstraints: widePopupConstraints,
      ),
      const SimpleCard(
        title: 'Bulk skips inactive rows',
        persistLabel: 'onChange',
        difference:
            'Try Select results or Select loaded. Alan stays unchecked because his row has selectable set to false.',
        // source:bulk-skips-inactive-rows
// SearchAnchorPicker<Person>(
//   config: peopleConfig(
//     relatedListItemStatusOf: (person) =>
//         PickerRelatedListItemStatus(selectable: !person.locked),
//   ),
//   onChange: (delta) { /* write selected */ },
//   headerBuilder: (context, controller, items) => [
//     TextButton(
//       onPressed: controller.selectFiltered,
//       child: const Text('Select results'),
//     ),
//     TextButton(
//       onPressed: controller.selectLoaded,
//       child: const Text('Select loaded'),
//     ),
//   ],
// );
// source-end:bulk-skips-inactive-rows
        sourceTag: 'bulk-skips-inactive-rows',
        seed: {1, 3},
        persist: Persist.change,
        related: RelatedStatus.lockedInactive,
        bulk: BulkCommands.all,
      ),
      const NestedCard(
        title: 'Unrelated: child bulk commands',
        persistLabel: 'child onChange, parent onClose',
        difference:
            'Directory has Select results / Clear results. Each command is one delta that the child saves immediately. Sublists do not move parent checkboxes.',
        // source:unrelated-child-bulk-commands
// SubPickerTile<Person>(
//   title: 'Directory',
//   onChange: (delta, notifyParent) { /* write the whole delta once */ },
//   headerBuilder: (context, controller, items) => [
//     TextButton(
//       onPressed: controller.selectFiltered,
//       child: const Text('Select results'),
//     ),
//     TextButton(
//       onPressed: controller.clearFiltered,
//       child: const Text('Clear results'),
//     ),
//   ],
// );
// source-end:unrelated-child-bulk-commands
        sourceTag: 'unrelated-child-bulk-commands',
        childBulk: true,
        sublists: 2,
      ),
    ],
  ),
  GallerySection(
    title: 'Styling',
    caption:
        'Try a full-screen picker, change the field layout and empty messages, or customize the saving indicator. These examples save on close unless the card says otherwise.',
    cards: [
      const SimpleCard(
        title: 'Full-screen popup',
        persistLabel: 'onClose',
        difference:
            'This picker opens full screen even on desktop. Use Back to close it.',
        // source:full-screen-popup
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'Full-screen popup'),
//   initialSelectedIds: selected.toList(),
//   isFullScreen: true,
//   onClose: (result) { /* write selected */ },
// );
// source-end:full-screen-popup
        sourceTag: 'full-screen-popup',
        seed: {3},
        fullScreen: true,
      ),
      const NestedCard(
        title: 'Unrelated: anchored nested popups',
        persistLabel: 'onClose',
        difference:
            'The popup opens at the field. Above the people list, open Directory and then Watchlist to compare their sizes and offsets. Tap outside a popup to close it.',
        // source:unrelated-anchored-nested-popups
// SearchAnchorPicker<Person>(
//   isFullScreen: false,
//   viewConstraints: const BoxConstraints(
//     minWidth: 360,
//     maxWidth: 420,
//     minHeight: 320,
//     maxHeight: 480,
//   ),
//   headerBuilder: (context, controller, items) => [
//     SubPickerTile<Person>(
//       title: 'Directory membership',
//       menuOffset: const Offset(24, 36),
//       viewConstraints: const BoxConstraints(
//         minWidth: 240,
//         maxWidth: 280,
//         minHeight: 200,
//         maxHeight: 280,
//       ),
//     ),
//     SubPickerTile<Person>(
//       title: 'Watchlist',
//       menuOffset: const Offset(56, 12),
//       viewConstraints: const BoxConstraints(
//         minWidth: 360,
//         maxWidth: 440,
//         minHeight: 300,
//         maxHeight: 420,
//       ),
//     ),
//   ],
// );
// source-end:unrelated-anchored-nested-popups
        sourceTag: 'unrelated-anchored-nested-popups',
        sublists: 2,
        viewConstraints: BoxConstraints(
          minWidth: 360,
          maxWidth: 420,
          minHeight: 320,
          maxHeight: 480,
        ),
        directoryOffset: Offset(24, 36),
        directoryConstraints: BoxConstraints(
          minWidth: 240,
          maxWidth: 280,
          minHeight: 200,
          maxHeight: 280,
        ),
        watchlistOffset: Offset(56, 12),
        watchlistConstraints: BoxConstraints(
          minWidth: 360,
          maxWidth: 440,
          minHeight: 300,
          maxHeight: 420,
        ),
      ),
      const SimpleCard(
        title: 'Custom empty copy',
        persistLabel: 'onClose',
        difference:
            'emptyText / noResultsText replace the localized defaults. Open shows Custom: No items. Search for zzz to see Custom: No results.',
        // source:custom-empty-copy
// SearchAnchorPicker<Person>(
//   emptyText: 'Custom: No items',
//   noResultsText: 'Custom: No results',
//   onClose: (result) { /* write selected */ },
// );
// source-end:custom-empty-copy
        sourceTag: 'custom-empty-copy',
        emptyText: 'Custom: No items',
        noResultsText: 'Custom: No results',
        emptyCatalog: true,
      ),
      const SimpleCard(
        title: 'Multiline field',
        persistLabel: 'onClose',
        difference:
            'The selected chips wrap onto several lines. Changes appear in the field when you close the picker.',
        // source:multiline-field
// SearchAnchorPicker<Person>(
//   initialSelectedIds: const [1, 3, 4, 6, 7, 8, 9, 10, 11, 12],
//   onClose: (result) { /* write selected */ },
// );
// source-end:multiline-field
        sourceTag: 'multiline-field',
        seed: {1, 3, 4, 6, 7, 8, 9, 10, 11, 12},
      ),
      const SimpleCard(
        title: 'Field without chips',
        persistLabel: 'onClose',
        difference:
            'With showChips set to false, the outlined field hides the selected chips. Tap the field or Add to see who is selected.',
        // source:field-without-chips
// SearchAnchorPicker<Person>(
//   triggerBuilder: (context, open, _) => DefaultPickerFieldTrigger<int>(
//     selectedIds: selected,
//     labelOf: (id) => names[id] ?? '#$id',
//     onOpen: open,
//     onDeleted: selected.remove,
//     showChips: false,
//   ),
//   onClose: (result) { /* write selected */ },
// );
// source-end:field-without-chips
        sourceTag: 'field-without-chips',
        seed: {1, 3},
        showChips: false,
      ),
      const SimpleCard(
        title: 'Custom saving wrap',
        persistLabel: 'onClose (slow)',
        difference:
            'Close the picker after a change. While onClose saves, closeSavingBuilder dims the popup and shows a spinner with “Writing members…” in place of the usual “Saving…” message.',
        // source:custom-saving-wrap
// SearchAnchorPicker<Person>(
//   onClose: (result) async {
//     await Future<void>.delayed(const Duration(milliseconds: 1200));
//     // write selected
//   },
//   closeSavingBuilder: (context, child) => Stack(
//     children: [
//       IgnorePointer(child: child),
//       const Positioned.fill(
//         child: ColoredBox(color: Color(0x73000000)),
//       ),
//       const Center(
//         child: Material(
//           child: Padding(
//             padding: EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 CircularProgressIndicator(),
//                 SizedBox(height: 16),
//                 Text('Writing members…'),
//               ],
//             ),
//           ),
//         ),
//       ),
//     ],
//   ),
// );
// source-end:custom-saving-wrap
        sourceTag: 'custom-saving-wrap',
        seed: {1, 6},
        saveDelay: Duration(milliseconds: 1200),
        customSaving: true,
      ),
    ],
  ),
  GallerySection(
    title: 'Nested list logic',
    caption:
        'In the direct examples, sublist membership determines who appears in the parent. In the reverse examples, checking a parent row changes who appears or can be checked in a sublist. Independent sublists show membership in the subtitle or as extra field chips.',
    cards: [
      const SimpleCard(
        title: 'Selected stay in this open list',
        persistLabel: 'onClose',
        difference:
            'Ada, Linus, and Radia start selected. The catalog runs from Ada to Knuth. The loader adds Linus and Radia so you can still uncheck them.\n\n'
            'Uncheck Radia. Her row stays visible until you close the picker, so you can change your mind. Close and reopen. Her chip and row are gone, while Linus still has both.\n\n'
            'Compare this with Hidden selected ID, which can show Radia under Selected using initialSelectedItemCache.',
        // source:selected-stay-in-this-open-list
// SearchAnchorPicker<Person>(
//   config: peopleConfig(
//     itemsLoader: (_, _) async {
//       final catalog = people.where((p) => p.id <= 6).toList();
//       final extra = people.where(
//         (p) => selected.contains(p.id) && p.id > 6,
//       );
//       return [...extra, ...catalog];
//     },
//   ),
//   initialSelectedIds: selected.toList(),
//   onClose: (result) {
//     selected
//       ..addAll(result.added)
//       ..removeAll(result.removed);
//   },
// );
// source-end:selected-stay-in-this-open-list
        sourceTag: 'selected-stay-in-this-open-list',
        seed: {1, 8, 12},
        includeSelectedInLoad: true,
      ),
      const NestedCard(
        title: 'Direct: sublist uncheck leaves the parent',
        persistLabel: 'child onChange, parent onClose',
        difference:
            'The parent starts with seven people drawn from Directory, Watchlist, and Team. Each sublist has its own catalog. Uncheck a member in a sublist and their parent row and field chip disappear.\n\n'
            'Try Alan in Directory, Linus in Watchlist, or Knuth in Team.',
        // source:direct-sublist-uncheck-leaves-the-parent
// SearchAnchorPicker<Person>(
//   config: peopleConfig(
//     itemsLoader: (_, _) async =>
//         people.where((p) => sublistUnion.contains(p.id)).toList(),
//     reloadKey: {...sublistUnion},
//   ),
//   headerBuilder: (context, controller, items) => [
//     SubPickerTile<Person>(
//       title: 'Directory',
//       parentController: controller,
//       parentSelectionEffect: SubPickerParentSelectionEffect.mirror,
//     ),
//     SubPickerTile<Person>(title: 'Watchlist', /* same effect */),
//     SubPickerTile<Person>(title: 'Team', /* same effect */),
//   ],
// );
// source-end:direct-sublist-uncheck-leaves-the-parent
        sourceTag: 'direct-sublist-uncheck-leaves-the-parent',
        relation: NestedRelation.direct,
        sublists: 3,
      ),
      const NestedCard(
        title: 'Direct: parent-checked stays',
        persistLabel: 'child onChange, parent onClose',
        difference:
            'The parent keeps anyone currently checked there, including people you check during this opening.\n\n'
            'Remove Ada from Directory. Her parent checkbox and chip stay. Remove Linus from Watchlist and he disappears because he was only a Watchlist member. To remove Ada from both, uncheck her in the parent first and then in Directory.',
        // source:direct-parent-checked-stays
// onChange: (delta) {
//   final unionBefore = {...sublistUnion};
//   final pendingNow = {...parent.pendingIds};
//   writeSublist(delta);
//   final stay = {
//     for (final id in pendingNow)
//       if (fieldSelected.contains(id) || !unionBefore.contains(id)) id,
//   };
//   parent.syncPending(
//     added: delta.added,
//     removed: delta.removed.where((id) => !stay.contains(id)),
//   );
// },
// source-end:direct-parent-checked-stays
        sourceTag: 'direct-parent-checked-stays',
        relation: NestedRelation.directStay,
        sublists: 3,
      ),
      const NestedCard(
        title: 'Reverse: parent check appears in sublists',
        persistLabel: 'parent onClose, child onChange',
        difference:
            'The main list has five people, from Ada to Margaret. Each sublist shows only people from its own catalog who are checked in the parent.\n\n'
            'Ada starts in Directory and Katherine in Team. Watchlist starts empty. Check Grace in the parent, then open Watchlist to see her there.',
        // source:reverse-parent-check-appears-in-sublists
// SubPickerTile<Person>(
//   config: peopleConfig(
//     itemsLoader: (_, _) async => people
//         .where((p) =>
//             catalog.contains(p.id) && parent.pendingIds.contains(p.id))
//         .toList(),
//     listenable: parent.pendingIdsListenable,
//   ),
// );
// source-end:reverse-parent-check-appears-in-sublists
        sourceTag: 'reverse-parent-check-appears-in-sublists',
        relation: NestedRelation.reverseAppear,
        sublists: 3,
      ),
      const NestedCard(
        title: 'Reverse: parent check unlocks sublists',
        persistLabel: 'parent onClose, child onChange',
        difference:
            'Each sublist shows its own catalog, but only people checked in the parent can be selected. Ada starts available in Directory and Katherine in Team. Check Alan in the parent to enable his Directory row, or Grace to enable her Watchlist row.',
        // source:reverse-parent-check-unlocks-sublists
// SubPickerTile<Person>(
//   config: peopleConfig(
//     relatedListItemStatusOf: (person) => PickerRelatedListItemStatus(
//       selectable: parent.pendingIds.contains(person.id),
//     ),
//     relatedListItemStatusListenable: parent.pendingIdsListenable,
//   ),
// );
// source-end:reverse-parent-check-unlocks-sublists
        sourceTag: 'reverse-parent-check-unlocks-sublists',
        relation: NestedRelation.reverseAvailable,
        sublists: 3,
      ),
      const NestedCard(
        title: 'Unrelated: sublists in the card subtitle',
        persistLabel: 'parent onClose, child onChange',
        difference:
            'Directory, Watchlist, and Team each have their own catalog. Change a membership and watch the card subtitle update. The main list still runs from Ada to Margaret, and the field chips show the parent selection.',
        // source:unrelated-sublists-in-the-card-subtitle
// headerBuilder: (context, controller, items) => [
//   SubPickerTile<Person>(
//     title: 'Directory',
//     onChange: (delta, notifyParent) { writeDirectory(delta); },
//   ),
//   SubPickerTile<Person>(
//     title: 'Watchlist',
//     onChange: (delta, notifyParent) { writeWatchlist(delta); },
//   ),
//   SubPickerTile<Person>(
//     title: 'Team',
//     onChange: (delta, notifyParent) { writeTeam(delta); },
//   ),
// ];
// source-end:unrelated-sublists-in-the-card-subtitle
        sourceTag: 'unrelated-sublists-in-the-card-subtitle',
        relation: NestedRelation.unrelated,
        sublists: 3,
      ),
      const NestedCard(
        title: 'Unrelated: shared field',
        persistLabel: 'child onChange, parent onClose',
        difference:
            'Check Linus in Watchlist. His chip appears beside Ada and Katherine, even though the main list still runs from Ada to Margaret. This card shows membership in the field instead of a Directory subtitle. Remove his chip or uncheck him in Watchlist to make the same membership change.',
        // source:unrelated-shared-field
// void writeSublist(Set<int> ids, PickerDelta<int> delta) {
//   applyDelta(ids, delta); // same persist as the child onChange
// }
// 
// SubPickerTile<Person>(
//   onChange: (delta, notifyParent) => writeSublist(watchlist, delta),
// );
// // Chip X:
// writeSublist(watchlist, PickerDelta(removed: {id}));
// source-end:unrelated-shared-field
        sourceTag: 'unrelated-shared-field',
        relation: NestedRelation.unrelatedField,
        sublists: 3,
      ),
      const FieldRelationCard(
        title: 'Unrelated: block unselect while on parent',
        persistLabel: 'parent onClose, child onChange',
        difference:
            'Try removing Ada from Directory while she is checked in the parent. Her Directory checkbox stays checked. Alan belongs only to Directory, so you can remove him.\n\n'
            'Watchlist and Team allow removals independently.',
        // source:unrelated-block-unselect-while-on-parent
// relatedListItemStatusOf: (person) => PickerRelatedListItemStatus(
//   unselectPolicy: parent.pendingIds.contains(person.id)
//       ? PickerUnselectPolicy.blocked
//       : PickerUnselectPolicy.allow,
// ),
// source-end:unrelated-block-unselect-while-on-parent
        sourceTag: 'unrelated-block-unselect-while-on-parent',
        sublistUnselect: SublistFieldUnselect.blockIfOnField,
      ),
      const FieldRelationCard(
        title: 'Unrelated: confirm unselect while on parent',
        persistLabel: 'parent onClose, child onChange',
        difference:
            'Remove Ada from Directory to see the confirmation prompt. She is also selected in the parent. Removing Alan takes one tap because he belongs only to Directory.',
        // source:unrelated-confirm-unselect-while-on-parent
// unselectPolicy: parent.pendingIds.contains(person.id)
//     ? PickerUnselectPolicy.confirm
//     : PickerUnselectPolicy.allow,
// source-end:unrelated-confirm-unselect-while-on-parent
        sourceTag: 'unrelated-confirm-unselect-while-on-parent',
        sublistUnselect: SublistFieldUnselect.confirmIfOnField,
      ),
    ],
  ),
  GallerySection(
    title: 'Nested picker structure',
    caption:
        'Open a sublist from the main picker, or open Favorites from inside Directory. The cards show which picker saves each change. See Nested list logic for examples where one list affects another.',
    cards: [
      const NestedCard(
        title: 'Unrelated: nested directory',
        persistLabel: 'onClose (both)',
        difference:
            'Open Directory or Watchlist, change its membership, and close it to save. The parent keeps its own selection.',
        // source:unrelated-nested-directory
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'People'),
//   initialSelectedIds: selected.toList(),
//   onClose: (result) { /* write selected */ },
//   headerBuilder: (context, controller, items) => [
//     SubPickerTile<Person>(
//       title: 'Directory membership',
//       config: directoryConfig,
//       initialSelectedIds: directory.toList(),
//       onClose: (result) { /* write directory */ },
//     ),
//   ],
// );
// source-end:unrelated-nested-directory
        sourceTag: 'unrelated-nested-directory',
        effect: SubPickerParentSelectionEffect.none,
        childPersist: Persist.close,
      ),
      const NestedCard(
        title: 'Unrelated: sibling sublists',
        persistLabel: 'onClose parent, onChange children',
        difference:
            'Directory, Watchlist, and Team are independent SubPickerTiles with different people. None of them changes parent checkboxes.',
        // source:unrelated-sibling-sublists
// headerBuilder: (context, controller, items) => [
//   SubPickerTile<Person>(
//     title: 'Directory membership',
//     config: directoryConfig,
//     initialSelectedIds: directory.toList(),
//     onChange: (delta, notifyParent) { /* write directory */ },
//   ),
//   SubPickerTile<Person>(
//     title: 'Watchlist',
//     config: watchlistConfig,
//     initialSelectedIds: watchlist.toList(),
//     onChange: (delta, notifyParent) { /* write watchlist */ },
//   ),
// ],
// source-end:unrelated-sibling-sublists
        sourceTag: 'unrelated-sibling-sublists',
        sublists: 3,
      ),
      const NestedCard(
        title: 'Unrelated: nested sublist inside sublist',
        persistLabel: 'child onChange, grandchild onChange',
        difference:
            'Open Directory, then open Favorites inside it. Favorites and Directory each save their own membership. Watchlist is another sublist in the main picker.',
        // source:unrelated-nested-sublist-inside-sublist
// SubPickerTile<Person>(
//   title: 'Directory membership',
//   config: directoryConfig,
//   initialSelectedIds: directory.toList(),
//   onChange: (delta, notifyParent) { /* write directory */ },
//   headerBuilder: (context, directoryController, items) => [
//     SubPickerTile<Person>(
//       title: 'Favorites',
//       config: favoritesConfig,
//       initialSelectedIds: favorites.toList(),
//       onChange: (delta, notifyParent) { /* write favorites */ },
//     ),
//   ],
// );
// source-end:unrelated-nested-sublist-inside-sublist
        sourceTag: 'unrelated-nested-sublist-inside-sublist',
        deep: true,
      ),
      const NestedCard(
        title: 'Unrelated: child is single optional',
        persistLabel: 'child onChange, parent onClose',
        difference:
            'The directory sublist allows at most one member. Tapping that row clears it. The parent stays multi-select.',
        // source:unrelated-child-is-single-optional
// SubPickerTile<Person>(
//   title: 'Directory membership',
//   config: directoryConfig,
//   initialSelectedIds: directory.toList(),
//   selectionMode: SelectionMode.singleOptional,
//   onChange: (delta, notifyParent) { /* write directory */ },
// );
// source-end:unrelated-child-is-single-optional
        sourceTag: 'unrelated-child-is-single-optional',
        childMode: SelectionMode.singleOptional,
      ),
      const NestedCard(
        title: 'Unrelated: child blocks in-use',
        persistLabel: 'child onChange, parent onClose',
        difference:
            'Try unchecking Alan or Margaret in Directory. Both are in use. Ada is also protected because she is selected in the parent. You can still add and remove Barbara in Directory and edit the parent normally.',
        // source:unrelated-child-blocks-in-use
// SubPickerTile<Person>(
//   title: 'Directory membership',
//   config: peopleConfig(
//     relatedListItemStatusOf: (person) => PickerRelatedListItemStatus(
//       unselectPolicy: person.inUse || parent.pendingIds.contains(person.id)
//           ? PickerUnselectPolicy.blocked
//           : PickerUnselectPolicy.allow,
//     ),
//     relatedListItemStatusListenable: parent.pendingIdsListenable,
//   ),
//   initialSelectedIds: directory.toList(),
//   onChange: (delta, notifyParent) { /* write directory */ },
// );
// source-end:unrelated-child-blocks-in-use
        sourceTag: 'unrelated-child-blocks-in-use',
        childUnselect: PickerUnselectPolicy.blocked,
      ),
      const NestedCard(
        title: 'Unrelated: child confirms unselect',
        persistLabel: 'child onChange, parent onClose',
        difference:
            'Try removing Ada, who is selected in the parent, or Alan, who is in use. Cancel keeps the Directory row checked. Add and remove Barbara to try the same action without a prompt.',
        // source:unrelated-child-confirms-unselect
// SubPickerTile<Person>(
//   title: 'Directory membership',
//   config: peopleConfig(
//     relatedListItemStatusOf: (person) => PickerRelatedListItemStatus(
//       unselectPolicy: person.inUse || parent.pendingIds.contains(person.id)
//           ? PickerUnselectPolicy.confirm
//           : PickerUnselectPolicy.allow,
//     ),
//     relatedListItemStatusListenable: parent.pendingIdsListenable,
//   ),
//   initialSelectedIds: directory.toList(),
//   onChange: (delta, notifyParent) { /* write directory */ },
// );
// source-end:unrelated-child-confirms-unselect
        sourceTag: 'unrelated-child-confirms-unselect',
        childUnselect: PickerUnselectPolicy.confirm,
      ),
      const NestedCard(
        title: 'Unrelated: child with inactive rows',
        persistLabel: 'child onChange, parent onClose',
        difference:
            'Alan is locked in Directory. You can still change his checkbox in the parent.',
        // source:unrelated-child-with-inactive-rows
// SubPickerTile<Person>(
//   title: 'Directory membership',
//   config: peopleConfig(
//     title: 'Directory',
//     relatedListItemStatusOf: (person) =>
//         PickerRelatedListItemStatus(selectable: !person.locked),
//   ),
//   initialSelectedIds: directory.toList(),
//   onChange: (delta, notifyParent) { /* write directory */ },
// );
// source-end:unrelated-child-with-inactive-rows
        sourceTag: 'unrelated-child-with-inactive-rows',
        childLockedInactive: true,
      ),
      const NestedCard(
        title: 'Unrelated: sublist plus related-list icons',
        persistLabel: 'child onChange, parent onClose',
        difference:
            'Parent rows show directory membership icons. The nested directory still does not move parent checkboxes unless you set an effect.',
        // source:unrelated-sublist-plus-related-list-icons
// SearchAnchorPicker<Person>(
//   config: peopleConfig(
//     relatedListItemStatusOf: (person) => PickerRelatedListItemStatus(
//       auxiliaryMembership: directory.contains(person.id)
//           ? PickerAuxiliaryMembership.member
//           : PickerAuxiliaryMembership.notMember,
//     ),
//   ),
//   headerBuilder: (context, controller, items) => [
//     SubPickerTile<Person>(
//       title: 'Directory membership',
//       config: directoryConfig,
//       initialSelectedIds: directory.toList(),
//       onChange: (delta, notifyParent) { /* write directory */ },
//     ),
//   ],
// );
// source-end:unrelated-sublist-plus-related-list-icons
        sourceTag: 'unrelated-sublist-plus-related-list-icons',
        relatedOnParent: true,
      ),
      const NestedCard(
        title: 'Unrelated: parent close, child change',
        persistLabel: 'parent onClose, child onChange',
        difference:
            'Each tap in Directory saves its membership. Changes to the parent selection appear as chips when you close the parent picker.',
        // source:unrelated-parent-close-child-change
// SearchAnchorPicker<Person>(
//   onClose: (result) { /* write selected */ },
//   headerBuilder: (context, controller, items) => [
//     SubPickerTile<Person>(
//       title: 'Directory membership',
//       config: directoryConfig,
//       initialSelectedIds: directory.toList(),
//       onChange: (delta, notifyParent) { /* write directory */ },
//     ),
//   ],
// );
// source-end:unrelated-parent-close-child-change
        sourceTag: 'unrelated-parent-close-child-change',
      ),
      const NestedCard(
        title: 'Unrelated: parent change, nested independent',
        persistLabel: 'parent onChange, child onChange',
        difference:
            'Both pickers save each tap. Parent taps update the field chips, and Directory taps update only its membership.',
        // source:unrelated-parent-change-nested-independent
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'People'),
//   initialSelectedIds: selected.toList(),
//   onChange: (delta) { /* write selected */ },
//   headerBuilder: (context, controller, items) => [
//     SubPickerTile<Person>(
//       title: 'Directory membership',
//       config: directoryConfig,
//       initialSelectedIds: directory.toList(),
//       onChange: (delta, notifyParent) { /* write directory */ },
//     ),
//   ],
// );
// source-end:unrelated-parent-change-nested-independent
        sourceTag: 'unrelated-parent-change-nested-independent',
        parentPersist: Persist.change,
      ),
      const NestedCard(
        title: 'Direct: mirror plus parent onChange',
        persistLabel: 'parent onChange, child onChange',
        difference:
            'Change a sublist and watch the parent reload with the matching boxes checked or unchecked. Tapping a parent row updates the field immediately. Only taps or bulk commands in the parent trigger its onChange.',
        // source:direct-mirror-plus-parent-onchange
// SearchAnchorPicker<Person>(
//   onChange: (delta) { /* parent row/bulk only */ },
//   headerBuilder: (context, controller, items) => [
//     SubPickerTile<Person>(
//       parentController: controller,
//       parentSelectionEffect: SubPickerParentSelectionEffect.mirror,
//       onChange: (delta, notifyParent) {
//         /* write directory */
//         notifyParent();
//       },
//     ),
//   ],
// );
// source-end:direct-mirror-plus-parent-onchange
        sourceTag: 'direct-mirror-plus-parent-onchange',
        relation: NestedRelation.direct,
        parentPersist: Persist.change,
        sublists: 3,
      ),
    ],
  ),
  GallerySection(
    title: 'Save errors, partial results, and server search',
    caption:
        'Try a failed save or a partial results page. Local search filters the loaded page, remote search fetches matches, and hybrid search also filters those matches. Selected IDs survive a failed load. Supply initialSelectedItemCache to keep their rows visible under Selected.',
    cards: [
      const SimpleCard(
        title: 'API fail close',
        persistLabel: 'onClose throw',
        difference:
            'With “API fail close” checked, change a row and close the picker. Choose Keep editing to return to the list or Close without saving to dismiss it. Closing with no changes succeeds because onClose skips the write when result.isEmpty.',
        // source:api-fail-close
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'API fail close'),
//   initialSelectedIds: selected.toList(),
//   onClose: (result) async {
//     await Future<void>.delayed(const Duration(milliseconds: 700));
//     if (result.isEmpty) return;
//     if (failClose) throw StateError('simulated onClose failure');
//     selected
//       ..addAll(result.added)
//       ..removeAll(result.removed);
//   },
// );
// source-end:api-fail-close
        sourceTag: 'api-fail-close',
        seed: {1},
        failClose: true,
        saveDelay: Duration(milliseconds: 700),
      ),
      const SimpleCard(
        title: 'API fail change',
        persistLabel: 'onChange throw',
        difference:
            'With “API fail change” checked, tap a row. After half a second a snackbar reports the failed save and the checkbox returns to its previous state.',
        // source:api-fail-change
// SearchAnchorPicker<Person>(
//   config: peopleConfig(title: 'API fail change'),
//   initialSelectedIds: selected.toList(),
//   onChange: (delta) async {
//     await Future<void>.delayed(const Duration(milliseconds: 500));
//     if (failChange) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('API fail change')),
//       );
//       throw StateError('simulated onChange failure');
//     }
//     selected
//       ..addAll(delta.added)
//       ..removeAll(delta.removed);
//   },
// );
// source-end:api-fail-change
        sourceTag: 'api-fail-change',
        seed: {1, 3},
        persist: Persist.change,
        failChange: true,
        failSnackbar: true,
        saveDelay: Duration(milliseconds: 500),
      ),
      const SimpleCard(
        title: 'API fail search',
        persistLabel: 'itemsLoader throw',
        difference:
            'With “API fail search” checked, open the picker. After half a second the load fails. Ada and Grace still appear under Selected because initialSelectedItemCache has their records. Turn off the simulated failure and use Retry to load the catalog.',
        // source:api-fail-search
// SearchAnchorPicker<Person>(
//   initialSelectedIds: selected.toList(),
//   initialSelectedItemCache: cachedPeople,
//   onClose: (result) { /* persist result.added / result.removed */ },
// );
// 
// PickerConfig<Person>(
//   itemsLoader: (_, query) async {
//     await Future<void>.delayed(const Duration(milliseconds: 500));
//     if (failSearch) throw StateError('simulated search API failure');
//     return api.searchPeople(query);
//   },
// );
// source-end:api-fail-search
        sourceTag: 'api-fail-search',
        seed: {1, 3},
        failLoad: true,
        selectedItemCache: true,
      ),
      const SimpleCard(
        title: 'API fail close (custom dialog)',
        persistLabel: 'onClose throw',
        difference:
            'Change a row and close the picker to see the custom closeSaveFailedBuilder dialog. Keep editing returns to the list. Close without saving dismisses the popup. With no changes, onClose skips the write and the picker closes normally.',
        // source:api-fail-close-custom-dialog
// SearchAnchorPicker<Person>(
//   onClose: (result) {
//     if (result.isEmpty) return;
//     throw StateError('simulated onClose failure');
//   },
//   closeSaveFailedBuilder: (context, error, stackTrace) async {
//     // Overlay prompt with Keep editing / Close without saving
//     return CloseSaveFailedAction.updateSelection;
//   },
// );
// source-end:api-fail-close-custom-dialog
        sourceTag: 'api-fail-close-custom-dialog',
        seed: {1},
        failClose: true,
        customFail: true,
        saveDelay: Duration(milliseconds: 400),
      ),
      SimpleCard(
        title: 'Hidden selected ID',
        persistLabel: 'onClose',
        difference:
            'Ada and Radia start selected. The first page contains Ada, Alan, Grace, and Katherine. The app keeps Radia’s record so you can try four ways of showing someone outside that page.\n\n'
            '“In list” adds Radia to the loaded rows, even after you uncheck her. “If selected” adds her while she’s selected. “Section” uses initialSelectedItemCache to show her under Selected, where you can undo an uncheck until close. “No” hides her row and keeps her chip.\n\n'
            'A bookmark marks a person the app kept from outside the page. Page rows have a person icon.\n\n'
            'With “Show warning on hidden chip” on, tap the X on Radia’s chip to see the confirmation. Ada is on the page, so her chip needs no confirmation. Turn the warning off to remove an off-page chip immediately.',
        // source:hidden-selected
// // The app keeps the old initial selection. itemsLoader still returns only
// // the page. Inject kept people who are not on that page.
// final page = await itemsLoader(context, query);
// final pageIds = page.map((person) => person.id).toSet();
// final hidden = keptInitialItems.where(
//   (person) => !pageIds.contains(person.id),
// );
//
// List<Person> load() {
//   /*bold=on*/
//   switch (mode) {
//     case HiddenItemsMode.inList:
//       return [...page, ...hidden];
//     case HiddenItemsMode.onlyIfSelected:
//       return [
//         ...page,
//         ...hidden.where((person) => selected.contains(person.id)),
//       ];
//     case HiddenItemsMode.section:
//     case HiddenItemsMode.none:
//       return page;
//   }
//   /*bold=off*/
// }
//
// SearchAnchorPicker<Person>(
//   initialSelectedIds: selected.toList(),
//   initialSelectedItemCache: /*bold=on*/ mode == HiddenItemsMode.section
//       ? keptInitialItems
//       : null, /*bold=off*/
//   itemBuilder: (context, person, selected, status, source, toggle) {
//     final fromCache =
//         source == PickerItemSource.initialSelectedItemCache ||
//         hidden.any((item) => item.id == person.id);
//     /*bold=on*/
//     final keptIcon = fromCache ? Icons.bookmark_outline : Icons.person;
//     /*bold=off*/
//     return DefaultPickerItemTile(
//       selected: selected,
//       relatedListItemStatus: status,
//       onToggle: (_) => toggle(),
//       title: Text(person.name),
//       subtitle: Text(
//         fromCache ? '${person.team} · not from itemsLoader' : person.team,
//       ),
//       leading: Icon(keptIcon),
//       selectionMode: SelectionMode.multi,
//     );
//   },
//   onClose: (result) {
//     selected
//       ..addAll(result.added)
//       ..removeAll(result.removed);
//     // keptInitialItems stays the original list, so In list still injects
//     // Radia after she is unchecked.
//   },
// );
// source-end:hidden-selected
        sourceTag: 'hidden-selected',
        seed: const {1, 12},
        itemsLoader: (_, _) async => people.take(4).toList(),
        hiddenItemsControl: true,
        warnHiddenChip: true,
        visibleCatalogIds: {for (final person in people.take(4)) person.id},
        selectedItemCache: true,
        richItemTile: true,
      ),
      const ServerSearchCard(),
      const NestedCard(
        title: 'Related-list + unknown',
        persistLabel: 'child onClose, parent onClose',
        difference:
            'Directory has confirmed Ada and Margaret as members, so their rows have filled person icons. A search icon means membership is still unknown. You can check or uncheck either kind of row.\n\n'
            'Add Alan in Directory, then close it. He gets a field chip, a checked parent row, and a filled membership icon. Closing Directory without any edits leaves Margaret and Ada as they were.',
        // source:related-list-unknown
// SearchAnchorPicker<Person>(
//   config: peopleConfig(
//     relatedListItemStatusOf: (person) => PickerRelatedListItemStatus(
//       auxiliaryMembership: directory.contains(person.id)
//           ? PickerAuxiliaryMembership.member
//           : PickerAuxiliaryMembership.unknown,
//     ),
//   ),
//   headerBuilder: (context, controller, items) => [
//     SubPickerTile<Person>(
//       title: 'Directory',
//       initialSelectedIds: directory.toList(),
//       onClose: (result) {
//         writeDirectory(result);
//         selected.addAll(result.added);
//         controller.syncPending(added: result.added);
//       },
//     ),
//   ],
// );
// source-end:related-list-unknown
        sourceTag: 'related-list-unknown',
        relatedOnParent: true,
        relatedUnknown: true,
        addChildSelectionToParent: true,
        childPersist: Persist.close,
        directorySeed: pagedDirectoryIds,
        sublists: 1,
      ),
    ],
  ),
];
