import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:search_anchor_picker_example/card_gallery/example_card.dart';
import 'package:search_anchor_picker_example/card_gallery/example_source.dart';
import 'package:search_anchor_picker_example/card_gallery/example_sources.g.dart';
import 'package:search_anchor_picker_example/card_gallery/examples.dart';

void main() {
  testWidgets(
    'each gallery card opens its own readable snippet and returns to the card',
    (tester) async {
      final seen = <String>{};
      for (final card in gallerySections().expand((section) => section.cards)) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: KeyedSubtree(key: ObjectKey(card), child: card),
              ),
            ),
          ),
        );
        final example = tester.widget<ExampleCard>(find.byType(ExampleCard));
        final tag = example.sourceTag!;
        expect(seen.add(tag), isTrue, reason: example.title);
        expect(find.byType(AlertDialog), findsNothing);
        await tester.tap(find.byTooltip('Code snippet'));
        await tester.pumpAndSettle();
        final dialog = find.byType(AlertDialog);
        expect(
          find.descendant(
            of: dialog,
            matching: find.text('${example.title} code snippet'),
          ),
          findsOneWidget,
        );
        final code = tester
            .widget<SelectableText>(
              find.descendant(
                of: dialog,
                matching: find.byType(SelectableText),
              ),
            )
            .textSpan!
            .toPlainText();
        final expected = exampleSourceRuns(
          exampleSources[tag]!,
        ).map((run) => run.text).join();
        expect(code.trim(), isNotEmpty);
        expect(code, expected, reason: tag);
        if (tag == 'server-search-default-search-field') {
          expect(code, contains('itemsLoader: _loadPage'));
        }
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(dialog, findsNothing);
        expect(find.byWidget(example), findsOneWidget);
      }
      expect(seen, exampleSources.keys.toSet());
    },
  );

  test('shared source tags extract and bold a region', () {
    const file = '''
void other() {}

/*source:hidden*/
void load() {
  /*bold=on*/
  return kept;
  /*bold=off*/
}
/*source-end:hidden*/

/*source:hidden*/
Icon(Icons.bookmark_outline)
/*source-end:hidden*/
''';

    final source = extractExampleSource(file, 'hidden');
    expect(source, contains('return kept'));
    expect(source, contains('Icons.bookmark_outline'));
    expect(source, isNot(contains('void other')));

    final runs = exampleSourceRuns(source);
    expect(
      runs.where((run) => run.bold).map((run) => run.text).join(),
      '  return kept;\n',
    );
    expect(runs.any((run) => run.text.contains('/*bold=')), isFalse);
  });
}
