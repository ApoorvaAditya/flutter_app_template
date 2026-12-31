# Architecture decision records

Short records of the decisions this template is built on: what the situation was, what was decided, and what follows. They describe the code as it is; when a decision changes, add a new record that supersedes the old one instead of rewriting history.

| # | Decision |
|---|----------|
| 1 | [Clean architecture with DDD layers](0001-clean-architecture-with-ddd-layers.md) |
| 2 | [Make invalid states unrepresentable](0002-make-invalid-states-unrepresentable.md) |
| 3 | [Errors are values: Either, Option and Unit](0003-errors-are-values-either-option-and-unit.md) |
| 4 | [Interfaces everywhere, wired with injectable](0004-interfaces-everywhere-wired-with-injectable.md) |
| 5 | [A pub workspace of opt-in packages](0005-a-pub-workspace-of-opt-in-packages.md) |
| 6 | [Local storage: namespaced key-value stores with versioned data](0006-local-storage-namespaced-key-value-stores-with-versioned-data.md) |
| 7 | [Offline reads fall back to the last good copy](0007-offline-reads-fall-back-to-the-last-good-copy.md) |
| 8 | [Bloc for state, hooks for widget lifecycle](0008-bloc-for-state-hooks-for-widget-lifecycle.md) |
| 9 | [Typed routes, with an auth gate decided by a pure policy](0009-typed-routes-with-an-auth-gate-decided-by-a-pure-policy.md) |
| 10 | [An adaptive design system: native Apple look](0010-an-adaptive-design-system-native-apple-look.md) |
| 11 | [The tooling enforces the rules](0011-the-tooling-enforces-the-rules.md) |
| 12 | [Logs are scrubbed before they are reported, and gated per environment](0012-logs-are-scrubbed-before-they-are-reported-and-gated-per-environment.md) |
| 13 | [One shared refresh when the server answers 401](0013-one-shared-refresh-when-the-server-answers-401.md) |
| 14 | [Time, ids and randomness are interfaces](0014-time-ids-and-randomness-are-interfaces.md) |
| 15 | [Desktop updates from a static HTTPS feed](0015-desktop-updates-from-a-static-https-feed.md) |
| 16 | [Menus, alerts and wheels are Flutter's own](0016-menus-alerts-and-wheels-are-flutters-own.md) |
| 17 | [Pages on sheets are an opt-in package](0017-pages-on-sheets-are-an-opt-in-package.md) |
| 18 | [Every design value is a theme token](0018-every-design-value-is-a-theme-token.md) |
| 19 | [Collections in value types are immutable types](0019-collections-in-value-types-are-immutable-types.md) |
| 20 | [Dependencies point inward, and a test says so](0020-dependencies-point-inward-and-a-test-says-so.md) |
| 21 | [Text for people is never a literal](0021-text-for-people-is-never-a-literal.md) |
| 22 | [Every screen is checked for accessibility](0022-every-screen-is-checked-for-accessibility.md) |
| 23 | [Function size limits and no unused code](0023-function-size-limits-and-no-unused-code.md) |
| 24 | [Mutation testing proves the tests would fail](0024-mutation-testing-proves-the-tests-would-fail.md) |
| 25 | [Size and startup budgets](0025-size-and-startup-budgets.md) |
| 26 | [Semantic versions from Conventional Commits](0026-semantic-versions-from-conventional-commits.md) |
| 27 | [Test builds for every pull request, main and release](0027-test-builds-for-every-pull-request-main-and-release.md) |
| 28 | [Contracts on domain rules, checked by pur (advisory)](0028-contracts-on-domain-rules-checked-by-pur-advisory.md) |

## Adding one

Copy the shape of any record (title, status, context, decision, consequences), number it next, and add it to the table above.
