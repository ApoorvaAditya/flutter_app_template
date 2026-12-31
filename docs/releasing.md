# Releasing

How a release is made, what it checks, and the one-time setup. The workflow is
[`.github/workflows/release.yml`](../.github/workflows/release.yml).

## Versions

The app follows [Semantic Versioning](https://semver.org): `MAJOR.MINOR.PATCH`
plus a build number (`version: 1.2.3+45`) that the stores need to grow with
every upload. Nobody edits it by hand (ADR 0026):

- Pull requests are squash-merged, and their title must be a
  [Conventional Commit](https://www.conventionalcommits.org) (checked by
  `pr-title.yml`): `feat:` for a feature (minor), `fix:` for a bug fix
  (patch), `feat!:` or a `BREAKING CHANGE:` footer for a breaking change
  (major); `docs`, `refactor`, `perf`, `test`, `build`, `ci`, `style`,
  `chore` and `revert` make no release on their own.
- `release-please.yml` keeps a release pull request open on `main`. It sets
  the next version in `pubspec.yaml` (and the build number one higher) and
  writes `CHANGELOG.md`. Merging it tags `v1.2.3` and publishes a GitHub
  release, with the test builds attached (see *Test builds* below).
- `test/architecture/versioning_test.dart` keeps `pubspec.yaml` and
  `.release-please-manifest.json` on the same version.

Release-please needs *Allow GitHub Actions to create and approve pull
requests* turned on in the repository's Settings > Actions > General.

## Merging pull requests

Every pull request lands on `main` as one squashed commit, so the history is a
straight line and each commit is a checked Conventional Commit that
release-please can read:

1. If the branch is behind `main`, rebase it onto `main` (your own branch) or
   merge `main` into it (a branch someone else owns, such as Dependabot's),
   and let the checks run again.
2. Merge with **Squash and merge** once every check passes. The commit title
   is the pull request title; keep it as it is.
3. Delete the branch.

In Settings > General > Pull Requests, set this up once for a new app:

- allow only *Allow squash merging*, with the default commit message set to
  *Pull request title* (or *Pull request title and description*);
- turn off *Allow merge commits* and *Allow rebase merging*;
- turn on *Automatically delete head branches*.

## Test builds

`.github/workflows/test-builds.yml` makes builds people can install without a
store or any signing secret (ADR 0027):

| When | What | Where |
|------|------|-------|
| Every pull request | Android debug APK (development flavor), Android profile APK (staging), web (staging) | the run's artifacts, kept 14 days |
| Every push to `main` | the same, a Linux profile bundle and an iOS simulator app (staging) | the prerelease **main-latest**, replaced each time |
| Every release | the same | attached to the release |

- **Debug APK** (development): for debugging; attach `flutter attach` or
  DevTools to it.
- **Profile APK** (staging): runs about as fast as a store build; for testers.
- Both are signed with the debug key and each flavor has its own application
  id, so they install next to each other and next to the store app, but a
  store refuses them.
- **iOS simulator app**: unzip it and drag it onto a running simulator, or
  `xcrun simctl install booted "<name>.app"`. A build for a real iPhone needs
  signing (TestFlight below).

## Making a store release

1. Merge the release pull request (above). It tags `v1.2.3`.
2. Run the **Release** workflow by hand on that tag (Actions > Release > Run
   workflow, *Use workflow from* the tag). A tag made by a workflow does not
   start other workflows, and a store build is a deliberate step anyway.
   Pushing a tag yourself (`git tag v1.2.3 && git push origin v1.2.3`) still
   starts it too.
3. The workflow runs, in order:
   - **checks**: the whole normal CI (secret scan of the full history,
     formatting, analysis, generated code up to date, tests, goldens, 100%
     coverage for the app and every package, headless end-to-end on Linux);
   - **version**: the tag must equal the `pubspec.yaml` version
     (`tool/check_release_version.dart`);
   - **e2e-android**, **e2e-macos**: the end-to-end flow on an Android emulator
     and on macOS (native Liquid Glass controls);
   - **android**: a signed, obfuscated app bundle (`tool/build_release.dart`),
     R8-shrunk; symbols are uploaded to Sentry if its secrets are set;
   - **ios**: a signed, obfuscated `.ipa`;
   - **release**: both builds attached to a GitHub release with generated notes.
4. **Stores are not touched automatically.** To send the builds to TestFlight
   and the Google Play internal track, run the workflow by hand (Actions >
   Release > Run workflow) with *Upload* ticked. Play uploads land as a draft.

Keep the obfuscation symbols (`android-symbols`, `ios-symbols` artifacts) for
every shipped build: crash stack traces cannot be read without them.

## One-time setup

### Android upload key

```bash
fvm dart run tool/setup_release.dart android-keystore
```

Creates `android/upload-keystore.jks` and `android/key.properties` (random
passwords, never printed; both are gitignored) and prints the `gh secret set`
commands to store them in GitHub. Refuses to overwrite an existing key. **Back
both files up** in a password manager. Enrol the app in Play App Signing in the
Play Console (Google then holds the real signing key; this is only the upload
key).

### iOS signing

1. Create an *Apple Distribution* certificate and an *App Store* provisioning
   profile for the production bundle id (`com.template.template` until you
   rename the app).
2. Export the certificate as `.p12`. Base64 it with `base64 -i cert.p12`.
3. Copy `ios/ExportOptions.plist.example` to `ios/ExportOptions.plist`, set your
   team id and the profile name, and commit it (it has no secrets).
4. Store `IOS_CERTIFICATE_P12_BASE64`, `IOS_CERTIFICATE_PASSWORD` and
   `IOS_PROVISIONING_PROFILE_BASE64` as secrets.
5. For TestFlight upload, create an App Store Connect API key and store
   `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID` and
   `APP_STORE_CONNECT_API_KEY_BASE64` (the `.p8`, base64). The upload uses
   `xcrun altool`; Apple has been moving uploads to other tools, so check it
   still works when you first use it.

### Google Play upload (optional)

Create a service account with release permissions in the Play Console and store
its JSON as `PLAY_SERVICE_ACCOUNT_JSON`. The package name in `release.yml`
(`upload-android`) must match your application id.

### Check the secrets

```bash
fvm dart run tool/setup_release.dart list       # what each secret is for
fvm dart run tool/setup_release.dart secrets    # which are set (read-only, uses gh)
```

## Secret scanning

CI scans the repository history with
[gitleaks](https://github.com/gitleaks/gitleaks) on every push and pull
request, and the release does too (through `checks`). A finding fails the build
and is redacted in the log. If one is real: revoke the secret first, then remove
it from history. To allow a known false positive, add a `.gitleaks.toml`.
Never put secrets in `config/*.json`: they are compiled into the app.

## Not verified here

The workflows could not be run from the machine that wrote them (no GitHub
Actions run, no JDK or Android SDK, no Apple signing identities). They follow
each tool's documented usage, but expect to fix small things on the first run:
do a dry run with a throwaway tag such as `v0.0.1-test` on a branch first
(the version check will fail for it by design, which also proves the gate
works), or run the workflow by hand.
