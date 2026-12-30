# 22. Every screen is checked for accessibility

Status: accepted

## Context

Rule 13 says every screen's widget tests run Flutter's accessibility guidelines in the light and the dark theme. Four screens did, each with its own copy of the checks (some without the iOS tap-target size), while the not-found page and the two error screens had none, and nothing noticed when a new screen came without them.

## Decision

`test/helpers/accessibility.dart` has one `expectAccessible(tester)` that runs all four guidelines: Android and iOS tap-target sizes, labeled tap targets and text contrast. Every screen test, the feature brick's included, calls it, and the not-found page, the startup error app and the error screen now have such tests. `test/architecture/accessibility_coverage_test.dart` fails when a public widget in a feature's `pages/` or `widgets/`, or a screen in `lib/app/`, is not named in a test that calls `expectAccessible`; a page that only provides its view's bloc is covered by the view's tests.

## Consequences

A new screen fails the build until it is checked for tap targets, labels and contrast. The guidelines check what Flutter can measure; screen-reader order and wording still need a person with VoiceOver or TalkBack. The design system's own widgets and the packages' widgets are tested in their own files and are not counted by this check.
