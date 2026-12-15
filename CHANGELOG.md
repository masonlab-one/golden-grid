# Changelog

All notable changes to this package are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the package uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- Every source file holds one type, checked by a new test. No change to the public API.

## [0.1.1] - 2026-12-14

### Fixed

- `GoldenMatrix.frame` and `GoldenMatrix.pumpFrame` keep the on-screen keyboard insets a test sets on `tester.view`,
  instead of zeroing them, so a widget laid out with the keyboard open draws that way. Goldens that set no insets
  are unchanged ([#3](https://github.com/masonlab-one/golden-grid/issues/3)).

## [0.1.0] - 2026-12-14

### Added

- `goldenMatrixTest`: one Alchemist golden that draws a widget per device, brightness and locale, with `height`,
  `landscape`, `interact` and `switchBrightness`.
- `GoldenMatrix`: the devices, brightnesses, locales and host of a matrix; its CI-only Alchemist `config`,
  `configOf` and `configure` for `flutter_test_config.dart`, exact on Linux and within `hostTolerance` (1%) on
  macOS and Windows; `pump`, `frame` and `pumpFrame`.
- `GoldenDevice` presets: Android phone, iPhone, Android tablet, iPad.
- `GoldenVariant`: one cell, with its text direction and label.
- `GoldenHost.material`, `GoldenHost.cupertino` and `GoldenHost.adaptive`.
- `OnFirstFrame` to open a dialog or sheet in a golden.

[Unreleased]: https://github.com/masonlab-one/golden-grid/compare/v0.1.1...HEAD
[0.1.1]: https://github.com/masonlab-one/golden-grid/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/masonlab-one/golden-grid/releases/tag/v0.1.0
