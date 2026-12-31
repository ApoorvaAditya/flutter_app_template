# 28. Contracts on domain rules, checked by pur (advisory)

Status: accepted

## Context

Tests check the inputs someone thought of. A boundary rule such as "a counter is 0 to 999,999,999, both ends included" or "1.2.10 is newer than 1.2.9" breaks at an input nobody wrote a test for, and mutation testing (ADR 0024) only runs weekly. [pur](https://pub.dev/packages/pur) reads `/// @requires` and `/// @ensures` lines above a Dart function and searches every allowed input for one that breaks them, with no runtime code and nothing generated. It is new (first release December 23, 2026, one publisher), and it covers a small part of Dart: signed 64-bit `int`, `bool` and same-file enums, `if`, early returns, ternaries, comparisons, `+`, `-` and multiplication by a constant. It does not read named constants, fields of freezed classes, strings, doubles, general loops or recursion.

## Decision

pur 0.20.0 is a dev dependency, pinned to the exact version. Contracts go on small, pure rules in the domain layer (`lib/features/*/domain`) and `app_core`. Where a rule sits inside a value object pur cannot read, it moves into a plain `int`/`bool`/enum function that the value object calls:

- `checkRange` (`app_core`, `values/range_check.dart`) says whether a number is below, inside or above an inclusive range. `CounterValue.create` and `PostTitle.create` switch on it.
- `_compareParts` in `AppVersion` orders two versions by major, minor and patch.

The `contracts` job in `ci.yml` runs `tool/check_contracts.sh`, which runs `dart run pur --require-contracts lib/features packages/app_core/lib`. It prints the report, copies it to the job summary and turns each finding into a warning on its line. The step never fails and is not a required check. pur's build_runner builder, which would fail code generation on a broken contract, is turned off in `build.yaml`. Z3 and cvc5 are not installed: the built-in checker is enough for these rules.

## Consequences

A wrong boundary or ordering shows up as a warning with a concrete counterexample on the pull request that introduced it, and nothing is blocked if pur itself is wrong or changes. Bounds in a contract are written as numbers, because pur does not read constants; keep them equal to the constants by hand. Rules with strings, doubles or loops stay covered by tests only. To make contracts blocking later: drop `continue-on-error`, have the script exit with pur's status, commit `pur.lock` (`dart run pur --write-lock`) and add `--check-lock` so a deleted or weakened contract also fails.
