# Getting started

_Step 1 of 8 in the [reading order](README.md#reading-order)._

Start here. This page takes a Flutter package from install to committed golden images for every device, brightness
and direction, and links each step to the page that explains it in depth. Read it top to bottom once; then use the
flow pages as reference.

## Requirements

- Flutter 3.47 or later (Dart 3.13 or later).
- Linux to write the reference images, locally or in CI.

## The journey

```mermaid
flowchart LR
    S1["1. Install"] --> S2["2. Configure"]
    S2 --> S3["3. Write a matrix test"]
    S3 --> S4["4. Write the images"]
    S4 --> S5["5. Compare in CI"]
    S5 --> S6["6. Narrow, theme, interact"]
```

## 1. Install

```bash
flutter pub add dev:golden_grid
```

## 2. Configure the test run once

`test/flutter_test_config.dart`:

```dart
import 'dart:async';

import 'package:golden_grid/golden_grid.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) => GoldenMatrix.configure(testMain);
```

and declare `tags: golden:` in `dart_test.yaml`. Why CI goldens and the 1% host tolerance:
[Configure the test run](flows/configure.md).

## 3. Write a matrix test

```dart
goldenMatrixTest('plan card', fileName: 'plan_card', height: 120, builder: (_) => const PlanCard());
```

How the grid of cells is built: [Draw a golden matrix](flows/draw-matrix.md). What each cell holds:
[Frame one cell](flows/frame-cell.md).

## 4. Write the images, on Linux

```bash
flutter test --update-goldens
```

Commit `test/goldens/ci/plan_card.png`.

## 5. Compare in CI

```bash
flutter test
```

Exact on Linux, within 1% of pixels on macOS and Windows.

## 6. Narrow the matrix, use your theme, open dialogs

Pass a `GoldenMatrix` with fewer devices or your own `GoldenHost`, open a dialog with `OnFirstFrame`, or catch cached
colours with `switchBrightness`: [Pump, interact and switch brightness](flows/pump-and-interact.md). For ordinary
assertions in a device frame: [Test in a device frame](flows/pump-frame.md).

## Where to go next

- Every public type in one place: [API reference](reference.md).

---

<!-- nav -->
- [Documentation home](README.md)
- Next: [Configure the test run](flows/configure.md)
