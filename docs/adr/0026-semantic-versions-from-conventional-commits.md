# 26. Semantic versions from Conventional Commits

Status: accepted

## Context

The version in `pubspec.yaml` was set by hand before each release, so nothing tied it to what changed, the build number could be forgotten, and there was no changelog. Commit titles already followed Conventional Commits by habit, but nothing checked them.

## Decision

The app follows Semantic Versioning with a build number (`1.2.3+45`). Pull requests are squash-merged, so their title becomes the commit on `main`; `pr-title.yml` (amannn/action-semantic-pull-request) fails a pull request whose title is not a Conventional Commit. release-please (googleapis/release-please-action, release type `dart`) keeps a release pull request open on `main`: it picks the next version from those titles (`fix` patch, `feat` minor, `!` or `BREAKING CHANGE` major), raises the build number by one and writes `CHANGELOG.md`. Merging it tags `vX.Y.Z` and publishes a GitHub release. A test keeps `pubspec.yaml` and the release-please manifest on the same version. The store pipeline (`release.yml`) stays a deliberate step, run on the tag by hand, because it needs the signing secrets and a tag made by a workflow does not start other workflows.

## Consequences

Every release has a version that says what changed and a changelog, and no one edits the version by hand. A pull request title has to be written as a Conventional Commit. Release-please needs the repository setting that lets GitHub Actions open pull requests.
