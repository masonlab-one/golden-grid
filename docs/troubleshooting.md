# Troubleshooting and FAQ

_Step 8 of 8 in the [reading order](README.md#reading-order)._

Answers to the problems people hit first. Each links to the page with the full detail.

## Goldens pass on my Mac but fail in CI (or the other way round)

Write the images on Linux, the same as CI, and commit those. macOS and Windows draw edges slightly differently, so they
compare with a 1% tolerance and are not the place to write reference images. See
[Configure the test run](flows/configure.md#why-these-settings).

## The text in the images is solid blocks

That is intended. Text is drawn as blocks so images do not depend on the fonts installed on each machine. Layout,
colours, direction and overflow still show.

## A warning that the `golden` tag is not declared

`goldenMatrixTest` tags its tests `golden`. Declare the tag once in `dart_test.yaml`:

```yaml
tags:
  golden:
```

Then `flutter test --tags golden` runs only the goldens, and `--exclude-tags golden` skips them.

## A test hangs or times out

Something animates for ever (a progress indicator, a looping animation). `golden_grid` pumps fixed frames instead of
`pumpAndSettle`, so its own tests do not hang; in your own `interact` code, use `tester.pump(...)` rather than
`pumpAndSettle`. See [Pump, interact and switch brightness](flows/pump-and-interact.md).

## My widget looks unthemed, or localized text is missing

Each cell is drawn inside a default Material host. Pass your app's shell as `host:` (a `GoldenHostBuilder`), so cells
use your theme, localizations and providers. See [Frame one cell](flows/frame-cell.md).

## A dialog or bottom sheet is not in the image

Open it after the first frame with `OnFirstFrame` inside the builder, or with `interact:`. See
[Pump, interact and switch brightness](flows/pump-and-interact.md).

## Where are the images, and how do I see what changed?

Images are written to `goldens/ci/` next to the test file. When a comparison fails, the diff images are written to a
`failures/` folder next to it.

---

<!-- nav -->
- Previous: [API reference](reference.md)
- [Documentation home](README.md)
