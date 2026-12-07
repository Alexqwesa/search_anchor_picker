# Search Anchor Picker example

Demonstrates main pickers, nested `SubPickerTile` menus, async data sources,
single-selection modes, explicit delta persistence, and SearchAnchor-compatible popup
customization.

Run locally with:

```sh
flutter run -d chrome
```

Run the focused bulk-actions and pending-sync demo without changing the test-imported
`main.dart` entrypoint:

```sh
flutter run -d chrome -t lib/main_pending_actions.dart
```

Run the scenario-card gallery (chip fields, nested lists, `onClose` /
`onChange`, per-card code snippets):

```sh
flutter run -d chrome -t lib/main_cards.dart
```

The deployed Card Gallery is available at
https://alexqwesa.github.io/search_anchor_picker/.

To exercise the release gallery in Chrome, run these commands from the example
directory with Chrome, Python 3, and Node.js installed:

```sh
flutter build web --release --no-web-resources-cdn -t lib/main_cards.dart
cd test/browser
npm ci
npm test
```
