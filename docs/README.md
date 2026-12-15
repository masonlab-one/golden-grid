# golden_grid documentation

How the package works, from first install to every flow inside it. New here? Go to
[Getting started](getting-started.md). The project [README](https://github.com/masonlab-one/golden-grid#readme)
has the short pitch and quick reference.

## Reading order

New to the package? Read [Getting started](getting-started.md) first. It walks the whole journey and links each
step to its flow page; every page ends with links to the previous and next page in this order.

| Step | Page | What it covers |
| --- | --- | --- |
| 1 | [Getting started](getting-started.md) | Start here: install to first end-to-end use, one step at a time, with links to each flow. |
| 2 | [Configure the test run](flows/configure.md) | `GoldenMatrix.configure`: CI goldens and the host tolerance. |
| 3 | [Draw a golden matrix](flows/draw-matrix.md) | `goldenMatrixTest`: from a widget to one image of every variant. |
| 4 | [Frame one cell](flows/frame-cell.md) | `GoldenMatrix.frame`: device size, brightness, direction and the host app. |
| 5 | [Pump, interact and switch brightness](flows/pump-and-interact.md) | What runs before the image is taken. |
| 6 | [Test in a device frame](flows/pump-frame.md) | `GoldenMatrix.pumpFrame` for ordinary widget assertions. |
| 7 | [Architecture](architecture.md) | The types, and how they sit on top of Alchemist and `flutter_test`. |
| 8 | [Release a version](flows/release.md) | How a tag on `main` becomes a package on pub.dev. |

How the package works, from first install to every flow inside it. New here? Go to
[Getting started](getting-started.md). The project [README](https://github.com/masonlab-one/golden-grid#readme)
has the short pitch and quick reference.

- **Golden:** a committed reference image that a test compares against.
- **Variant:** one cell of the matrix: a device, a brightness, a locale and an orientation (`GoldenVariant`).
- **Matrix:** the devices, brightnesses and locales to draw (`GoldenMatrix`).
- **Host:** the app widget each cell is wrapped in (`GoldenHostBuilder`), such as a `MaterialApp`.
- **CI golden:** Alchemist's mode that draws text as blocks, so images match on every machine.
