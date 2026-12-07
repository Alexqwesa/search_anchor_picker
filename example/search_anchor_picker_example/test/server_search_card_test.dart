import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:search_anchor_picker_example/card_gallery/server_search_card.dart';

void main() {
  testWidgets(
    'remote search preserves a missing selection across pages and reopen',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ServerSearchCard()),
          ),
        ),
      );
      Finder chip(String name) => find.widgetWithText(InputChip, name);
      Finder row(String name) => find.widgetWithText(CheckboxListTile, name);
      bool? checked(String name) =>
          tester.widget<CheckboxListTile>(row(name)).value;
      expect(chip('Ada Lovelace'), findsOneWidget);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(checked('Ada Lovelace'), isTrue);
      expect(row('Alan Turing'), findsOneWidget);
      expect(row('Linus Torvalds'), findsNothing);

      await tester.enterText(find.byType(SearchBar), 'kernel');
      await tester.pumpAndSettle();
      expect(
        find.text('GET /people?q=kernel\n→ Linus Torvalds'),
        findsOneWidget,
      );
      expect(row('Alan Turing'), findsNothing);
      expect(checked('Ada Lovelace'), isTrue);
      expect(checked('Linus Torvalds'), isFalse);
      await tester.tap(row('Linus Torvalds'));
      await tester.pumpAndSettle();
      expect(checked('Linus Torvalds'), isTrue);
      expect(chip('Linus Torvalds'), findsNothing);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.textContaining('GET /people?page=1\n'), findsOneWidget);
      expect(checked('Ada Lovelace'), isTrue);
      expect(row('Alan Turing'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchBar), findsNothing);
      expect(chip('Ada Lovelace'), findsOneWidget);
      expect(chip('Linus Torvalds'), findsOneWidget);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(checked('Ada Lovelace'), isTrue);
      expect(checked('Linus Torvalds'), isTrue);
    },
  );
}
