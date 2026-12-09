# Search Anchor Picker example

The examples show how to select people, edit directory membership in a nested
`SubPickerTile`, and save the IDs the user added or removed. They also cover
async loading, single selection, and custom popup layouts.

Run locally with:

```sh
flutter run -d chrome
```

To try the bulk selection buttons and see how an external save updates the
open checkboxes, run this separate entrypoint. Tests use `main.dart`.

```sh
flutter run -d chrome -t lib/main_pending_actions.dart
```

Run the scenario-card gallery (chip fields, nested lists, `onClose` /
`onChange`, per-card code snippets):

```sh
flutter run -d chrome -t lib/main_cards.dart
```

[Open the gallery in your browser](https://alexqwesa.github.io/search_anchor_picker/).

To exercise the release gallery in Chrome, run these commands from the example
directory with Chrome, Python 3, and Node.js installed:

```sh
flutter build web --release --no-web-resources-cdn -t lib/main_cards.dart
cd test/browser
npm ci
npm test
```
