<p align="center"><img src="https://raw.githubusercontent.com/masonlab-one/golden-grid/main/assets/logo.png" alt="MasonLab" width="96"></p>

# golden_grid

[![CI](https://github.com/masonlab-one/golden-grid/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/masonlab-one/golden-grid/actions/workflows/ci.yml)
[![pub package](https://img.shields.io/pub/v/golden_grid.svg)](https://pub.dev/packages/golden_grid)
[![pub points](https://img.shields.io/pub/points/golden_grid)](https://pub.dev/packages/golden_grid/score)
[![Flutter](https://img.shields.io/badge/Flutter-3.47%2B-02569B)](https://flutter.dev)
[![License: MIT OR Apache-2.0](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue)](https://github.com/masonlab-one/golden-grid#licence)
[![Docs](https://img.shields.io/badge/docs-docs.masonlab.one-2563EB)](https://docs.masonlab.one/packages/golden-grid/)

One call draws a Flutter widget as a golden matrix: every device frame, light and dark, left to right and right to
left, in one image.

Most layout bugs only show in one cell of that grid: the icon that sits on the wrong side in Arabic or Urdu, the text
that disappears in dark mode, the row that overflows on a narrow phone. A golden test per combination is a lot of
boilerplate, so teams test the light, left-to-right phone and ship the rest blind.

```dart
goldenMatrixTest(
  'plan card',
  fileName: 'plan_card',
  height: 120,
  builder: (_) => const PlanCard(name: 'Pro', price: 'PKR 2,500 / month'),
);
```

writes one image with a row per device and a column per brightness and direction:

![A card on an Android phone and an iPhone, light and dark, English and Urdu](https://raw.githubusercontent.com/masonlab-one/golden-grid/main/example/test/goldens/ci/plan_card.png)

It is built on [Alchemist](https://pub.dev/packages/alchemist) CI goldens, which draw text as blocks, so one set of
committed images works on every host: no font loading, no per-OS golden folders. Write the images on Linux (or in
CI); they compare exactly there, and within 1% of pixels on macOS and Windows, whose rasterisers anti-alias edges
slightly differently. Pass `diffThreshold` to `GoldenMatrix.configure` to change that.

## Install

```bash
flutter pub add dev:golden_grid
```

Needs Flutter 3.47 or later.

## Set up

Add `test/flutter_test_config.dart`, so every test in the package runs with the matrix's Alchemist configuration:

```dart
import 'dart:async';

import 'package:golden_grid/golden_grid.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) => GoldenMatrix.configure(testMain);
```

and declare the `golden` tag in `dart_test.yaml`, so you can run goldens on their own:

```yaml
tags:
  golden:
```

## Use

```dart
void main() {
  goldenMatrixTest(
    'plan card',
    fileName: 'plan_card',
    builder: (_) => const Center(child: PlanCard(name: 'Pro', price: 'PKR 2,500 / month')),
  );
}
```

```bash
flutter test --update-goldens   # write or refresh the images
flutter test                    # compare against them
flutter test --tags golden      # goldens only
flutter test --exclude-tags golden
```

The images go to `goldens/ci/<fileName>.png` next to the test file. Commit them.

### Choose the matrix

The default matrix is every preset device (Android phone, iPhone, Android tablet, iPad), light and dark, in English
and Arabic. Narrow it, or add your own devices and locales:

```dart
const phones = GoldenMatrix(
  devices: GoldenDevice.phones,
  locales: [Locale('en'), Locale('ur')],
);

const foldable = GoldenDevice('foldable', Size(673, 841));

goldenMatrixTest('...', fileName: '...', matrix: phones.copyWith(devices: [foldable]), builder: ...);
```

Any right-to-left language (Arabic, Urdu, Hebrew, Persian, Pashto, Sindhi and others) is drawn right to left.

### Draw inside your app's theme

Each cell is wrapped in a host app. The default is a `MaterialApp` with a plain `ThemeData` of the cell's brightness.
Pass your own theme, use Cupertino, or draw each platform its own way:

```dart
final matrix = GoldenMatrix(
  host: GoldenHost.material(theme: (variant) => AppTheme.of(variant.brightness)),
);

final cupertino = GoldenMatrix(host: GoldenHost.cupertino());

// Cupertino on the iPhone and iPad rows, Material on the Android rows.
final adaptive = GoldenMatrix(host: GoldenHost.adaptive());
```

The device's platform is passed to the Material theme, so platform-adaptive widgets adapt. For anything else (your
own providers, routers or localizations), write a `GoldenHostBuilder`:

```dart
Widget myHost(GoldenVariant variant, Widget child) => ProviderScope(
  child: MaterialApp(
    theme: AppTheme.of(variant.brightness),
    locale: variant.locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Material(child: child),
  ),
);
```

### Options

| Option | What it does |
| --- | --- |
| `height` | Crops each cell to this height. Use it for a lone component; leave it out for full screens. |
| `landscape` | Turns every device a quarter. |
| `interact` | Runs after the first frames: tap, scroll, open a sheet. The result is pumped again before the image. |
| `switchBrightness` | Starts each cell in the other brightness and switches it live, which catches colours cached at build time. |
| `skip`, `tags` | As in `testWidgets`. |

`GoldenMatrix.pump` lets images decode and runs the first frames without waiting to settle, so an endless spinner
doesn't hang the test. Use `OnFirstFrame` to open a dialog, sheet or snack bar the real way:

```dart
goldenMatrixTest(
  'delete dialog',
  fileName: 'delete_dialog',
  builder: (_) => OnFirstFrame(
    action: (context) => showDialog<void>(context: context, builder: (_) => const DeleteDialog()),
    child: const SizedBox.expand(),
  ),
);
```

### Plain widget tests in a device frame

`GoldenMatrix.pumpFrame` pumps a widget in one cell, with the test window set to the device's size, for ordinary
assertions:

```dart
testWidgets('the card stacks its button on a narrow phone', (tester) async {
  await GoldenMatrix.pumpFrame(
    tester,
    const PlanCard(name: 'Pro', price: 'PKR 2,500 / month'),
    variant: const GoldenVariant(device: GoldenDevice.androidPhone, brightness: Brightness.dark, locale: Locale('ur')),
  );
  expect(find.text('Choose'), findsOneWidget);
});
```

## Example

[`example/`](https://github.com/masonlab-one/golden-grid/tree/main/example) holds a widget and its matrix tests.

## Contributing

See [CONTRIBUTING.md](https://github.com/masonlab-one/golden-grid/blob/main/CONTRIBUTING.md). Security issues: see
[SECURITY.md](https://github.com/masonlab-one/golden-grid/blob/main/SECURITY.md).

## Licence

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](https://github.com/masonlab-one/golden-grid/blob/main/LICENSE-APACHE))
- MIT license ([LICENSE-MIT](https://github.com/masonlab-one/golden-grid/blob/main/LICENSE-MIT))

at your option. Unless you explicitly state otherwise, any contribution you submit for inclusion is dual licensed as
above, without any additional terms or conditions.
