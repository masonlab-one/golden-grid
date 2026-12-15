# Configure the test run

_Step 2 of 8 in the [reading order](../README.md#reading-order)._

`GoldenMatrix.configure(testMain)` runs a test file (or a whole package, from `flutter_test_config.dart`) inside the
Alchemist configuration the matrix needs.

## Example

Two files at the root of your package's `test/` folder and the package root. After this, every golden test in the
package draws text as blocks, so the committed images match on Linux, macOS and Windows.

`test/flutter_test_config.dart`:

```dart
import 'dart:async';

import 'package:golden_grid/golden_grid.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) => GoldenMatrix.configure(testMain);
```

A team that also checks images on macOS laptops with a different GPU can allow a larger share of changed pixels:

```dart
import 'dart:async';

import 'package:golden_grid/golden_grid.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) =>
    GoldenMatrix.configure(testMain, diffThreshold: 0.02); // 2 % of pixels
```

`dart_test.yaml`, so the runner knows the `golden` tag:

```yaml
tags:
  golden:
```

Then:

```bash
flutter test --update-goldens --tags golden   # write or refresh the images under test/goldens/ci/
flutter test --exclude-tags golden            # fast unit tests only
```

## Flow

```mermaid
sequenceDiagram
    autonumber
    participant FT as flutter test
    participant TC as test/flutter_test_config.dart
    participant GM as GoldenMatrix.configure
    participant AC as AlchemistConfig.runWithConfig
    participant T as Your tests

    FT->>TC: testExecutable(testMain)
    TC->>GM: configure(testMain, diffThreshold?)
    GM->>GM: configOf(diffThreshold)
    Note right of GM: platform goldens off<br/>CI goldens on<br/>threshold: given, else 0 on Linux,<br/>0.01 elsewhere
    GM->>AC: runWithConfig(config, run: testMain)
    AC->>T: run every test in the zone
```

## Why these settings

- **CI goldens only.** Alchemist's CI mode draws text as solid blocks, so images do not depend on installed fonts.
  Platform goldens, which do, are turned off.
- **Exact on Linux.** Images are written on Linux (locally or in CI) and compare with a threshold of 0 there.
- **1% elsewhere.** macOS and Windows rasterisers anti-alias edges slightly differently. `hostTolerance` (0.01) lets
  up to 1% of pixels differ, so developers on those systems can still run the suite.
- Pass `diffThreshold` to override both.

`GoldenMatrix.config` (and `configOf`) return the same configuration for projects that already call
`AlchemistConfig.runWithConfig` themselves.

## The golden tag

`goldenMatrixTest` tags tests with `golden` by default. Declare it in `dart_test.yaml` so the runner accepts it, then
use `--tags golden` or `--exclude-tags golden`.

---

<!-- nav -->
- Previous: [Getting started](../getting-started.md)
- [Documentation home](../README.md)
- Next: [Draw a golden matrix](draw-matrix.md)
