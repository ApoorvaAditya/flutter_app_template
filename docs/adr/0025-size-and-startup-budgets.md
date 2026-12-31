# 25. Size and startup budgets

Status: accepted

## Context

Nothing noticed when the app grew. A new dependency can add hundreds of kilobytes to what a browser or phone downloads, and slow work before the first frame makes every launch slower, and both only showed up when someone looked.

## Decision

A `budgets` job in CI builds the web app for release and fails when `main.dart.js` (gzipped, what a browser downloads first) or the assets folder passes its budget, then starts a profile build on Linux three times with `--trace-startup` and fails when the median time to the first rasterized frame passes its budget. The budgets live in `tool/budgets.json` and `tool/check_budgets.dart` checks them; they were set about 15% above today's size, and the startup budget well above today's time on a shared runner (about 0.2 s locally), so that noise does not fail a build but a large regression does. Android and iOS sizes are not measured: a release Android build needs the signing key, and iOS needs a Mac runner and signing.

## Consequences

A change that makes the app much bigger or slower to start fails its pull request, and raising a budget is a visible edit with its reason in the same pull request. The job adds about ten minutes to CI, in parallel with the integration tests.
