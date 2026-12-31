# 24. Mutation testing proves the tests would fail

Status: accepted

## Context

The app and every package are held to 100% line coverage, but coverage only shows that a line ran in a test, not that a test would fail if the line were wrong. A test without the right assertion covers its code just as well.

## Decision

`mutation_test` (MIT, pure Dart) makes small changes to the code one at a time (a flipped comparison, a negated condition, swapped arguments, a changed number) and checks that a test fails for each. It runs on `app_core` (against `dart test`) and on the app's domain and use cases (against the feature tests), configured by a `mutation_test.xml` in each place, with generated code and test doubles left out. It is too slow for every pull request, so `.github/workflows/mutation.yml` runs it every Monday and by hand, uploads the HTML report, and fails when more than 20% of the changes go unnoticed. The first runs found 88% of the changes in `app_core` and 81% in the app.

## Consequences

Weak tests show up as a red weekly run and a report that points at the exact lines, without slowing pull requests. The undetected changes so far are in `PiiScrubber`'s patterns, the storage interfaces' defaults and `CounterId`'s pattern; they are the first places to add assertions. Some changes cannot be detected at all (an equivalent rewrite), so the bar is 80%, not 100%.
