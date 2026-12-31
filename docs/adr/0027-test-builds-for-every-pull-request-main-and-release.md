# 27. Test builds for every pull request, main and release

Status: accepted

## Context

The only builds the pipeline produced were the signed store builds of a release, and the debug builds on `main` that were thrown away after they compiled. A tester, or someone looking into a bug, had to build the app themselves, and a pull request could not be tried on a phone before it merged.

## Decision

`.github/workflows/test-builds.yml` builds an Android debug APK (development flavor), an Android profile APK (staging) and the web app (staging) for every pull request, kept as artifacts of the run for 14 days. On every push to `main` it also builds a Linux profile bundle and an iOS simulator app and publishes them all as the rolling prerelease `main-latest`; for every release made by release-please (ADR 0026) it attaches the same builds to the release. None of it needs an outside account or a signing secret: the APKs are debug-signed, which also lets each flavor install next to the store app, and the simulator app needs no signing. Builds for the stores, TestFlight and Play's internal track stay in `release.yml`, which needs the signing secrets.

## Consequences

Every pull request, `main` and every release can be installed and tried without building it. A debug-signed APK cannot go to a store, and an iOS build for a real device still goes through TestFlight. The builds use CI minutes on every pull request (Android and web only there; Linux and iOS on `main` and releases).
