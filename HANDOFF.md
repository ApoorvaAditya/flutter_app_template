# Handoff: template guards, CI and releases

State of `flutter_app_template` on 2026-12-31, for a fresh Claude Code
session. Work stopped here at the owner's request; nothing is half-done in
this repo. Read `AGENTS.md` first (section 14 lists every guard), then the
ADRs named below.

## What was added (Dec 30-31)

| ADR | Guard | How it works | Known gaps |
|-----|-------|--------------|------------|
| 0018 | Design values come from the theme | `test/architecture/design_tokens_test.dart` scans UI files and fails on numbers in design constructors and parameters (`EdgeInsets`, `SizedBox`, `Radius`, `Duration`, ...); tokens live in `app_theme` | A number returned from a function or built by arithmetic is not scanned |
| 0019 | Collections in value types are immutable | Value types use `IList`/`ISet`/`IMap` (fast_immutable_collections); `immutable_collections_test.dart` fails on `List`/`Set`/`Map` fields in domain types | No Dart annotation does this; the test is the guard |
| 0020 | Layers point inward | `test/architecture/layers_test.dart` checks imports in `lib/features/*` and the feature brick: domain imports only core packages, presentation never imports data or infrastructure | Packages under `packages/` are not scanned |
| 0021 | No literal text for people | `test/architecture/hardcoded_text_test.dart` fails on letters in `Text`, `TextSpan`, `tooltip:`, `label:`, `hintText:` and similar outside l10n | `error_screen.dart` is allowed (it shows before l10n loads) |
| 0022 | Every screen is checked for accessibility | `expectAccessible(tester)` in `test/helpers/accessibility.dart` runs tap-target, label and contrast guidelines; `accessibility_coverage_test.dart` fails if a page, view or app widget has no test that calls it | Design-system and package widgets are not counted; screen-reader order needs a person |
| 0023 | Function size limits, no unused code | `tool/check_code_metrics.dart` runs dart_code_linter (free fork; DCM needs a paid key): complexity 15, nesting 5, 80 lines; unused files and code in `lib/` and each package | `lib/design_system/**` skipped for unused code; `packages/app_sheets/lib/src/sheet.dart` excluded from metrics (bottom sheet build is complexity 27) |
| 0024 | Mutation testing | `.github/workflows/mutation.yml`, Mondays 06:00 UTC and by hand; configs in `mutation_test.xml` and `packages/app_core/mutation_test.xml`; bar is 80% | Weekly, not per PR. Last scores: app_core 88% (weak spots: `PiiScrubber` patterns, storage defaults, offline cache), app 81% (`CounterId` pattern) |
| 0025 | Size and startup budgets | `budgets` job in `ci.yml`; limits in `tool/budgets.json`, checked by `tool/check_budgets.dart`: gzipped `main.dart.js`, web assets, Linux profile time to first frame (median of 3) | Android and iOS size not measured (a release build needs signing keys; iOS needs a Mac) |
| 0026 | Semantic versions | `pr-title.yml` requires a Conventional Commit PR title; `release-please.yml` keeps a release PR that bumps `pubspec.yaml` (`x.y.z+build`) and writes `CHANGELOG.md`; `versioning_test.dart` keeps pubspec and `.release-please-manifest.json` equal | A tag made by Actions does not start `release.yml`: run the Release workflow by hand on the tag |
| 0027 | Test builds | `test-builds.yml`: every PR gets a debug APK (development), profile APK (staging) and web build as artifacts; `main` adds Linux and an iOS simulator app and republishes the prerelease `main-latest`; a release gets them attached | Debug-signed, so not uploadable to a store |
| 0028 | Contracts on domain rules (advisory) | `tool/check_contracts.sh` runs pur 0.20.0 on `lib/features` and `packages/app_core/lib` in the `contracts` job; findings are warnings, the job never fails; the build_runner builder is off in `build.yaml` | pur reads only plain int/bool/enum functions and no constants, so bounds are repeated as numbers |

Details for releasing are in `docs/releasing.md` (*Versions*, *Merging pull
requests*, *Test builds*, store setup).

## Open pull requests and branches

- **PR #19 `chore(main): release 1.1.0`** (release-please): open on purpose,
  waiting for the owner's decision. Merging it tags `v1.1.0` and publishes a
  GitHub release. GitHub runs no checks on a PR that Actions opened.
- Remote branches left from merged PRs (auto-delete was turned on later):
  `accessibility-every-screen`, `complexity-limits`, `design-tokens-guard`,
  `hardcoded-text`, `immutable-collections`, `layer-rule`, `mutation-testing`,
  `semantic-versioning`, `size-startup-budgets`, `test-builds`,
  `docs/list-pattern-trap`, `fix/list-guard-unnamed-factory` and two
  Dependabot branches. All are merged; they can be deleted.
- No other open PRs. No uncommitted work.

## Not finished

- **Porting the guards to the six apps** (Quotability, Wildlog, Wherelog,
  Chirpdex, Visado, NASA APOD) has not started. The app refactor notes are in
  this project's Claude files at `/mnt/project-files/handoff/app-refactor.md`
  (written for the app repos; it is not in any repo).
- **Android build in PR checks for the apps**: the template has it
  (`test-builds.yml`); Wildlog and Wherelog do not, and their Dependabot
  Android PRs are waiting on it.

## Settings only the owner can change

- On each app repo: Settings > General > Pull Requests: allow only squash
  merging (default message: PR title), turn off merge commits and rebase
  merging, turn on *Automatically delete head branches*. The template already
  auto-deletes branches; check that merge commits and rebase merging are off.
- On each app repo that uses release-please: Settings > Actions > General >
  *Allow GitHub Actions to create and approve pull requests* (done on the
  template).
- Store builds (`release.yml`) need the secrets listed in `docs/releasing.md`:
  Android keystore, iOS certificate and provisioning profile, App Store
  Connect API key, Play service account, `ios/ExportOptions.plist`. Firebase
  App Distribution is not set up. Never put keys in chat or in the repo.

## Working rules

- Small PRs with a Conventional Commit title (`feat:`, `fix:`, `ci:`,
  `docs:`, ...). Add an ADR for each new decision; supersede, don't rewrite.
- Merge as soon as every check passes, without waiting for a review, with
  **Squash and merge** and the PR title as the commit title. Rebase your own
  branch onto `main` first if it is behind; merge `main` into a branch someone
  else owns (Dependabot). Delete the branch after merging.
- CI takes about 20 minutes per run (verify, integration, budgets). Fix a red
  check at its cause; never skip or weaken a test to get green.
- Locally: `fvm flutter test`, `fvm dart analyze`, and
  `fvm dart run tool/check_code_metrics.dart` before pushing. Never edit or
  switch branches in a checkout while a mutation run is going; use a worktree.

## Next step

Decide on PR #19 (release 1.1.0). Then start porting the guards to the apps,
one guard per PR per app, beginning with the layer test and the hardcoded
text check, which need the least app-specific change.
