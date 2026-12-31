# 23. Function size limits and no unused code

Status: accepted

## Context

Nothing limited how much one function does, and code that nothing used anymore stayed and was maintained, tested and read. DCM, the usual tool for both, needs a licence key since dart_code_metrics stopped being free. dart_code_linter is its maintained fork, free under the MIT licence, and runs with this Dart version.

## Decision

`tool/check_code_metrics.dart` runs dart_code_linter in CI (the verify job) and locally. It fails when a function in `lib/` or a package's `lib/` passes the limits in `analysis/strict.yaml`: cyclomatic complexity 15, nesting 5, and 80 source lines (a widget's build method is declarative and runs longer than other code). It also fails on an unused file or unused code in the app and in each package. The app's design system is left out of the unused checks: it is a toolkit for the screens an app adds, and the template's own screens use only part of it. The sheet's build method (ADR 0017) is excluded from the limits with its reason, until its drag tests are split with it.

## Consequences

A function that grows past the limits, or code left behind by a change, fails the pull request where it happens. The run adds about three minutes to CI. An exclusion is a line in `analysis/strict.yaml` with its reason, like an ignore.
