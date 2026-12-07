// ignore_for_file: unnecessary_underscores

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:search_anchor_picker/search_anchor_picker.dart';

void main() {
  testWidgets('an unselectable row is disabled and ignores taps', (
    tester,
  ) async {
    var addedIds = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchAnchorPicker<int>(
            config: PickerConfig(
              itemsLoader: (_, _) async => [1],
              idOf: (item) => item,
              labelOf: (item) => '$item',
              searchTermsOf: (_) => const [],
              relatedListItemStatusOf: (_) =>
                  const PickerRelatedListItemStatus(selectable: false),
            ),
            initialSelectedIds: const [],
            onClose: (result) {
              addedIds = result.added.toList();
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).onChanged,
      isNull,
    );
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      false,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(addedIds, isEmpty);
  });

  testWidgets('bulk commands skip unselectable rows', (tester) async {
    var addedIds = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchAnchorPicker<int>(
            config: PickerConfig(
              itemsLoader: (_, _) async => [1, 2],
              idOf: (item) => item,
              labelOf: (item) => '$item',
              searchTermsOf: (_) => const [],
              relatedListItemStatusOf: (item) =>
                  PickerRelatedListItemStatus(selectable: item != 1),
            ),
            initialSelectedIds: const [],
            headerBuilder: (context, controller, items) => [
              TextButton(
                onPressed: controller.selectLoaded,
                child: const Text('Select all'),
              ),
            ],
            onClose: (result) {
              addedIds = result.added.toList();
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(addedIds, [2]);
  });

  testWidgets('thrown onChange restores the checkbox', (tester) async {
    final errors = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previous);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchAnchorPicker<int>(
            config: PickerConfig(
              itemsLoader: (_, _) async => [1],
              idOf: (item) => item,
              labelOf: (item) => '$item',
              searchTermsOf: (_) => const [],
            ),
            initialSelectedIds: const [],
            onChange: (_) {
              throw StateError('save failed');
            },
            triggerBuilder: (_, open, __) =>
                ElevatedButton(onPressed: open, child: const Text('open')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      false,
    );
    expect(errors, hasLength(1));
  });

  testWidgets(
    'failed onChange rolls back only its own ids after a concurrent success',
    (tester) async {
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);

      final failTwo = Completer<void>();
      final okThree = Completer<void>();
      var addedOnClose = <int>{};
      List<bool?> checks() => tester
          .widgetList<CheckboxListTile>(
            find.byType(CheckboxListTile),
          )
          .map((tile) => tile.value)
          .toList();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchAnchorPicker<int>(
              config: PickerConfig(
                itemsLoader: (_, _) async => [1, 2, 3],
                idOf: (item) => item,
                labelOf: (item) => '$item',
                searchTermsOf: (_) => const [],
              ),
              initialSelectedIds: const [1],
              onChange: (delta) {
                if (delta.added.contains(2)) return failTwo.future;
                if (delta.added.contains(3)) return okThree.future;
              },
              onClose: (result) {
                addedOnClose = result.added;
              },
              triggerBuilder: (_, open, __) =>
                  ElevatedButton(onPressed: open, child: const Text('open')),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(checks(), [true, false, false]);
      await tester.tap(find.text('2'));
      await tester.pump();
      expect(checks(), [true, true, false]);
      await tester.tap(find.text('3'));
      await tester.pump();
      expect(checks(), [true, true, true]);
      okThree.complete();
      await tester.pump();
      expect(checks(), [true, true, true]);
      failTwo.completeError(StateError('save failed'), StackTrace.current);
      await tester.pumpAndSettle();

      expect(checks(), [true, false, true]);
      expect(errors, hasLength(1));

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(addedOnClose, {3});
    },
  );

  testWidgets('a row reversal waits for a bulk save on the same ID', (
    tester,
  ) async {
    final bulk = Completer<void>();
    final row = Completer<void>();
    final changes = <PickerDelta<int>>[];
    final closes = <PickerDelta<int>>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchAnchorPicker<int>(
            config: PickerConfig<int>(
              itemsLoader: (_, _) async => [1, 2],
              idOf: (id) => id,
              labelOf: (id) => 'Item $id',
            ),
            initialSelectedIds: const [],
            headerBuilder: (_, ctl, _) => [
              TextButton(
                onPressed: ctl.selectLoaded,
                child: const Text('Select all'),
              ),
            ],
            onChange: (delta) {
              changes.add(delta);
              return delta.added.isEmpty ? row.future : bulk.future;
            },
            onClose: closes.add,
          ),
        ),
      ),
    );
    Iterable<bool?> checks() => tester
        .widgetList<CheckboxListTile>(
          find.byType(CheckboxListTile),
        )
        .map((tile) => tile.value);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(checks(), [false, false]);
    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    expect(checks(), [true, true]);
    expect(changes.single.added, {1, 2});
    await tester.tap(find.text('Item 2'));
    await tester.pump();
    expect(changes, hasLength(1));
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    expect(closes, isEmpty);
    bulk.complete();
    await tester.pumpAndSettle();
    expect(checks(), [true, false]);
    expect(changes.last.removed, {2});
    row.completeError(StateError('row write failed'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isA<StateError>());
    expect(find.byType(SearchBar), findsNothing);
    expect(closes.single.added, {1, 2});
    expect(closes.single.removed, isEmpty);
  });

  testWidgets('accepted change remains selected and is reported on close', (
    tester,
  ) async {
    var addedIds = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchAnchorPicker<int>(
            config: PickerConfig(
              itemsLoader: (_, _) async => [1],
              idOf: (item) => item,
              labelOf: (item) => '$item',
              searchTermsOf: (_) => const [],
            ),
            initialSelectedIds: const [],
            onClose: (result) {
              addedIds = result.added.toList();
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(addedIds, [1]);
  });
}
