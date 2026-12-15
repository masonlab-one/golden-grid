# Release a version

_Step 8 of 8 in the [reading order](../README.md#reading-order)._

How a change reaches pub.dev. Publishing uses pub.dev automated publishing: GitHub's OIDC token proves the workflow, so
no credentials are stored.

## Flow

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Contributor
    actor M as Maintainer
    participant GH as GitHub
    participant CI as ci workflow
    participant RW as release workflow
    participant PUB as pub.dev

    Dev->>GH: Pull request to main
    GH->>CI: format check, analyze, test, publish dry run
    CI-->>GH: required check "flutter"
    M->>GH: Squash-merge
    M->>GH: Create release with tag vX.Y.Z on main
    GH->>RW: push tag vX.Y.Z
    RW->>RW: test job: tag on main, tag matches pubspec version,<br/>analyze, test
    RW-->>M: publish job waits for "pub.dev" environment approval
    M->>RW: Approve
    RW->>PUB: dart pub publish (OIDC)
```

## Before tagging

1. Set `version` in `pubspec.yaml`.
2. Rename `[Unreleased]` in `CHANGELOG.md` to the version and date, and add a fresh `[Unreleased]`.
3. Refresh the example goldens on Linux if rendering changed (`flutter test --update-goldens` in `example/`).
4. Merge to `main`, then create the GitHub release with tag `vX.Y.Z`.

## Guards

- `main` is protected: pull request and the `flutter` check required, no force-push.
- The release refuses tags that are not on `main` or do not match `pubspec.yaml`.
- The `pub.dev` environment needs a maintainer's approval.
- A published pub.dev version cannot be deleted; it can only be retracted within seven days.

---

<!-- nav -->
- Previous: [Architecture](../architecture.md)
- [Documentation home](../README.md)
