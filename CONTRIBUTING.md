# Contributing

Thanks for helping. A few rules keep the package small and dependable:

1. **Small and dependency-light.** The package depends on Flutter, Alchemist and `intl`. Open an issue before adding a
   dependency.
2. **Tests first.** Every behaviour change comes with a test in `test/`. A change to what is drawn comes with refreshed
   golden images.
3. **Public API.** Every public member has a doc comment (`public_member_api_docs` is on). Removing or changing a
   public member is a breaking change.
4. **Changelog.** Add a line under `[Unreleased]` in `CHANGELOG.md`.
5. **Link the issue.** Write `For #16` on its own line in the pull request, not `Fixes #16`: an issue closes when the
   release with its fix is published, not at merge.

No contributor licence agreement is needed: contributions are accepted under the project's MIT OR Apache-2.0 licence.

## Reporting security issues

See [SECURITY.md](https://github.com/masonlab-one/golden-grid/blob/main/SECURITY.md). Please don't open a public issue.

## Build and test

You need Flutter 3.47 or later.

```sh
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test
(cd example && flutter pub get && flutter analyze && flutter test)
```

After a change to what is drawn, run `flutter test --update-goldens` on Linux (in the package and in `example/`), look
at every changed image, and commit them. CI checks them exactly on Linux and within 1% on Windows.
The `macos` workflow does the same on Intel and Apple silicon Macs after each merge; run it by hand on your
branch if a change may draw differently there.

## Releasing (maintainers)

The full release flow, with the checks each step runs, is in [RELEASING.md](https://github.com/masonlab-one/golden-grid/blob/main/RELEASING.md).

1. Set `version` in `pubspec.yaml`, rename `[Unreleased]` in `CHANGELOG.md` to that version and date, and add a fresh
   `[Unreleased]` section.
2. Merge to `main`, then create a release with a tag `vX.Y.Z` on `main` that matches the pubspec version. The `release`
   workflow checks the tag is on `main`, matches the pubspec and has a changelog section, tests, and publishes to
   pub.dev after the `pub.dev` environment approval.
