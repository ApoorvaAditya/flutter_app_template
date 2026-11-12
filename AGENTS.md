# Template AI Agent Guidelines

Flutter template following Domain-Driven Design (Resocoder style) with Clean
Architecture layers. Goal: **the app can never be in an undefined state and
never crashes on bad data, configuration, storage or network errors.** Every
rule below serves that goal.

Toolchain is pinned with FVM (`.fvmrc`, Flutter 3.50 / Dart 3.14). Always run
tools through it: `fvm flutter ...`, `fvm dart ...`.

## Repository layout

The repo is a **pub workspace**: the app at the root plus packages in
`packages/`, sharing one lockfile.

```
├── lib/                       # the app (see below)
├── packages/
│   └── app_core/              # shared kernel: pure Dart interfaces & types
├── config/<env>.json          # build-time config per environment
├── integration_test/          # end-to-end tests on a real device/desktop
├── test/                      # unit, bloc, widget, golden tests (mirrors lib/)
├── tool/                      # repo scripts (coverage gate, ...)
└── .github/workflows/ci.yml
```

Optional capabilities (analytics, notifications, feature flags, permissions,
...) will live as opt-in packages in `packages/`; the app only depends on the
ones it needs.

### `packages/app_core` (pure Dart, no Flutter)

Everything the app *and* optional packages share: `ValueFailure<T>`,
`UseCase<F, R, P>` / `NoParams`, `AppEnvironment`, `AppInfo`, and the service
interfaces `AppLogger`, `CrashReporter`, `KeyValueStorage(Factory)`,
`SecureStorage`, `ConnectivityService`, `AccessTokenProvider`,
`AppLifecycle`, plus `NetworkFailure`. Import it via the barrel:
`import 'package:app_core/app_core.dart';`.

### `lib/`

```
lib/
├── main.dart                  # calls bootstrap()
├── bootstrap.dart             # composition root
├── app/                       # App widget, router, not-found & startup-error screens
├── config/                    # AppConfig (validated --dart-define values)
├── di/                        # get_it + injectable entry point
├── infrastructure/            # implementations of app_core interfaces
│   ├── app/                   # AppInfo (package_info_plus), AppLifecycle
│   ├── logging/               # console logger, crash-reporting decorator
│   ├── network/               # Dio module, interceptors, guardNetwork, connectivity
│   ├── reporting/             # Sentry / no-op CrashReporter
│   └── storage/               # Hive KeyValueStorage, flutter_secure_storage
├── l10n/                      # arb/ (source), gen/ (generated), helpers
├── theme/                     # AppTheme, AppSpacing, BuildContext extensions
└── features/<feature>/
    ├── domain/{entities,value_objects,failures,repositories}/
    ├── application/           # one file per use case
    ├── data/{datasources,models,repositories}/ + <feature>_data_module.dart
    └── presentation/{bloc,pages,widgets,routes,l10n}/
```

Reference features: `counter` (local data, value-object rules) and `settings`
(app-wide theme/language, consumed by the `App` root).

## Layers

| Layer | Folder | May import | Notes |
|-------|--------|------------|-------|
| Domain | `features/<f>/domain/` | pure Dart, `app_core`, `fpdart`, `freezed_annotation`, `meta` | Entities, value objects, failures, repository interfaces. No Flutter. |
| Application | `features/<f>/application/` | domain, `app_core`, `injectable` | Use cases. No Flutter, no storage/network packages. |
| Data | `features/<f>/data/` | anything except presentation | Data sources, DTOs, repository implementations. **The exception boundary.** |
| Presentation | `features/<f>/presentation/` | application, domain, Flutter | Blocs, pages, widgets, routes, failure→text mapping. |

Dependencies point inward: presentation → application → domain ← data.

## Rules

### 1. Value objects are always valid and never throw

Private constructor + `static create` returning `Either<ValueFailure<T>, VO>`.
Operations that could produce an invalid value also return `Either`. Expose
`canX` getters so the UI can disable impossible actions up front. Annotate
hand-written value objects `@immutable`.

```dart
@immutable
final class CounterValue {
  const CounterValue._(this.value);
  static const CounterValue zero = CounterValue._(0);

  static Either<ValueFailure<int>, CounterValue> create(int input) =>
      switch (input) {
        < min => left(ValueFailure.belowMinimum(failedValue: input, min: min)),
        > max => left(ValueFailure.aboveMaximum(failedValue: input, max: max)),
        _ => right(CounterValue._(input)),
      };

  Either<ValueFailure<int>, CounterValue> increment() => create(value + 1);
}
```

- **Never** add `.unsafe`, public unvalidated constructors, or `!` escapes.
- Entities hold value objects, never raw primitives.
- Adding a `ValueFailure` variant is intentional churn: every exhaustive
  `switch` over it must handle the new case.
- Tests get valid instances via `X.create(v).getOrElse((f) => fail('$f'))`
  (see `test/helpers/fixtures.dart`).

### 2. Errors are values: `Either` and `Option`

- Use cases and repositories return `Future<Either<FeatureFailure, T>>`. Use
  `Unit`/`unit` for "no value".
- Absence is `Option<T>`, not `null`, across layer boundaries.
- Chain with `TaskEither` (`flatMap`/`mapLeft`/`orElse`); handle with
  `match`/`fold` or pattern-match `Left(:value)` / `Right(:value)`.
- Data sources may throw. Repository implementations catch everything
  (`on SpecificException` first, then `on Object catch (error, stackTrace)`),
  log through `AppLogger`, and map to a failure.
- Network calls go through `guardNetwork(() => api.call())`, which maps every
  Dio/parse error to a `NetworkFailure`; feature failures wrap it
  (`XFailure.network(NetworkFailure)`).
- Failures carry no user-facing text; presentation maps them to l10n strings
  (`NetworkFailure.message(l10n)` is shared).
- When a stored value is corrupt, prefer recovering (fall back to defaults,
  overwrite on next save) over blocking the user; still report the failure.

### 3. freezed for all data classes and unions

Use freezed for entities, DTOs, failures, bloc events and states. Never
equatable, never hand-written `==`/`copyWith` (exceptions: single-field value
objects with a private constructor, and `ThemeExtension`s).

```dart
@freezed
abstract class Counter with _$Counter {            // data class → abstract
  const factory Counter({required String id, required CounterValue value}) =
      _Counter;
}

@freezed
sealed class CounterFailure with _$CounterFailure { // union → sealed
  const factory CounterFailure.storage() = CounterStorageFailure;
  const factory CounterFailure.invalidValue(ValueFailure<int> f) =
      CounterInvalidValueFailure;
}
```

Name union variant classes with the feature prefix (`NetworkTimeout`,
`SettingsStorageFailure`) so barrel exports never collide.

**Dart 3.14 syntax:** `dart fix` rewrites constructors to the new forms
(`const new(...)`, `const factory storage() = ...`, `new create() : this(...)`,
empty class bodies as `;`). freezed, injectable and json_serializable support
them; either form is fine in new code.

### 4. Exhaustive `switch`, never `is` chains or `default`

Blocs register one handler and switch over the sealed event:

```dart
on<CounterEvent>(_onEvent, transformer: sequential());

Future<void> _onEvent(CounterEvent event, Emitter<CounterState> emit) =>
    switch (event) {
      CounterStarted() => _onStarted(emit),
      CounterIncrementPressed() => _run(_incrementCounter, emit),
      CounterDecrementPressed() => _run(_decrementCounter, emit),
    };
```

Widgets switch over state:

```dart
builder: (context, state) => switch (state) {
  CounterInitial() || CounterLoading() => const _Loading(),
  CounterLoaded(:final counter) => _Loaded(counter: counter),
  CounterError(:final failure) => _Error(failure: failure),
},
```

`no_default_cases` is enabled so new variants break the build until handled.
Every error state must offer a way out (retry, or keep the last good value
and report the failure, as `SettingsBloc` does).

### 5. Interfaces everywhere, wired by injectable

- Every repository, data source and service is an `abstract interface class`;
  consumers depend only on the interface.
- Shared services: interface in `app_core`, implementation in
  `lib/infrastructure/<area>/` annotated `@LazySingleton(as: Interface)` (or a
  `@module` method when the choice depends on config, e.g. `ReportingModule`).
- Feature code never depends on a library type (`HiveInterface`, `Dio`,
  `FlutterSecureStorage`, Sentry `Hub`, ...). The single exception: Retrofit
  API clients take `Dio`, and they sit behind the feature's data-source
  interface.
- Async setup happens before `runApp` via `@preResolve` module methods or
  `@PostConstruct(preResolve: true)` on an `initialize()` method declared by
  the interface.
- When the production constructor uses globals (`Hive`, `WidgetsBinding`),
  add a `@factoryMethod` named constructor for DI and keep a constructor
  taking the dependencies for tests.
- Don't put `@disposeMethod` on an implementation registered `as:` an
  interface that lacks that method (the generated code will not compile).
- Environment-specific implementations: `@Environment('production')` etc.;
  `configureDependencies` passes `AppConfig.environment`.
- Only `bootstrap.dart` and pages/app root (to create blocs) read `getIt`.

### 6. Storage

- `KeyValueStorageFactory` initialises the engine once and `open`s one
  `KeyValueStorage` per namespace (one Hive box each).
- Each feature registers its store in `data/<f>_data_module.dart`:

```dart
const String counterStorage = 'counter';

@module
abstract class CounterDataModule {
  @preResolve
  @singleton
  @Named(counterStorage)
  Future<KeyValueStorage> counterKeyValueStorage(KeyValueStorageFactory f) =>
      f.open(counterStorage);
}
```

- The data source takes `@Named(counterStorage) KeyValueStorage`; it never
  sees Hive. Namespaces are lowercase `snake_case`, unique per feature.
- Secrets (tokens, credentials) go in `SecureStorage`, never
  `KeyValueStorage`. Web secure storage is not a hardware enclave.

### 7. Configuration and environments

- Build-time values live in `config/<environment>.json`, passed with
  `--dart-define-from-file`. They are compiled into the binary: **never put
  secrets there.** See `config/README.md`.
- `AppConfig.fromEnvironment()` validates them in bootstrap; invalid config
  shows `StartupErrorApp`. Read config by injecting `AppConfig`, never with
  `String.fromEnvironment` elsewhere.
- VS Code launch configs exist for each environment (`.vscode/launch.json`).
- Native flavors (separate bundle IDs/icons per environment) are not set up
  yet.

### 8. Startup, errors and observability

`bootstrap.dart` order: bind Flutter → global error handlers (console only;
the crash-reporting SDK captures uncaught errors itself) → path URL strategy
on web → validate `AppConfig` → `configureDependencies` (app info, crash
reporter, storage, ...) → `runApp`. Any failure before `runApp` shows
`StartupErrorApp`.

- `AppLogger.error` also sends a report through `CrashReporter`;
  `warning` adds a breadcrumb. Never log tokens, headers, bodies or personal
  data (`LoggingInterceptor` logs method, path and status only).
- Sentry is enabled only when `SENTRY_DSN` is set; otherwise a no-op reporter.
- `AppLifecycle` exposes pause/resume as a stream for features that need it.

### 9. Code generation

| Tool | For |
|------|-----|
| freezed | entities, DTOs, failures, events, states |
| json_serializable | DTO `fromJson`/`toJson` |
| injectable_generator | `di/injection.config.dart` |
| go_router_builder | typed routes |
| retrofit_generator | REST clients |
| gen-l10n | `lib/l10n/gen/` from ARB files |

Generated files are committed; CI fails if they are stale. Keep one watcher
running for the whole workspace:

```bash
fvm dart run build_runner watch --workspace
```

- Restart the watcher after adding a generator package.
- **Stop the watcher before running a one-off `build_runner build`**: running
  both can deadlock.
- `--delete-conflicting-outputs` no longer exists in build_runner 2.16+.
- ARB changes regenerate on `fvm flutter pub get`, or `fvm flutter gen-l10n`.
- Generated files are excluded from analysis, so a compile error in them only
  shows up when tests run.

### 10. Routing: typed routes only

- Each screen gets a `GoRouteData` subclass annotated with `@TypedGoRoute` in
  `features/<f>/presentation/routes/<name>_route.dart`
  (`part '<name>_route.g.dart';`).
- Register the generated `$xxxRoute` getter in `app/app_router.dart`. Don't
  import multiple generated `$appRoutes` lists; they collide.
- Navigate with `const XxxRoute().go(context)` / `.push<void>(context)`. Never
  string paths.
- Unknown locations land on `NotFoundPage`. Web uses path URLs, so the host
  must rewrite unknown paths to `index.html`.

### 11. Theming: no hard-coded styles

- Colours: `context.colorScheme.*` only; the palette comes from
  `AppTheme.seedColor`.
- Text: `context.textTheme.*` only. Spacing: `context.spacing.{xs..xl}`.
- Light, dark and both high-contrast themes; the user's choice comes from the
  settings feature (`ThemePreference` → `ThemeMode`).
- Let Flutter adapt per platform; use `.adaptive` constructors;
  keep `VisualDensity.adaptivePlatformDensity`.
- Import `package:material_ui/material_ui.dart`, not the deprecated
  `package:flutter/material.dart`. Some third-party packages still use the
  legacy library, whose types (`ThemeData`, `MaterialLocalizations`, ...) are
  **different classes**: never pass material_ui objects into their APIs
  (e.g. alchemist's `AlchemistConfig.theme`).

### 12. Accessibility is a first-class requirement

- Every interactive control has a localized label (tooltip on icon buttons).
- Changing values sit in `Semantics(liveRegion: true, label: ...)`; section
  titles use `Semantics(header: true)`.
- Progress indicators get `semanticsLabel`. Disable, don't hide, impossible
  actions.
- Keyboard support on desktop/web: focus + shortcuts for primary actions.
- Survive 2× text: scrollable bodies, `FittedBox(fit: BoxFit.scaleDown)` for
  big numbers. Use `EdgeInsetsDirectional` when sides matter (RTL).
- Text shown in another language than the UI (e.g. language names) gets
  `Text(locale: ...)` so screen readers pronounce it correctly.
- Every screen's widget tests run the tap-target, labeled-tap-target and
  text-contrast guidelines in light and dark themes.

### 13. Internationalization

- Every visible or semantic string is an ARB key in `lib/l10n/arb/app_en.arb`
  with an `@key` description, and exists in every other ARB file.
- Numbers/dates use placeholders with a `format`, never `toString()`.
- Read strings with `context.l10n.key`. App roots use
  `appLocalizationsDelegates`, **not** the generated
  `AppLocalizations.localizationsDelegates` (it still targets the legacy
  Material/Cupertino delegates and breaks non-English locales).
- New locale: add `app_<code>.arb` (including `languageName` written in that
  language) and the code to `CFBundleLocalizations` in the iOS and macOS
  `Info.plist`.

### 14. Doc comments, imports, analysis

- Lints: `very_good_analysis` plus strict analyzer modes. `dart analyze
  --fatal-infos` must be clean.
- Public APIs have `///` docs. Wrap generic types and code in backticks:
  `` `Either<Failure, T>` `` (bare angle brackets are parsed as HTML).
- `package:` imports only. Sort pubspec dependencies alphabetically.
- Justify every `// ignore:` with a comment on the line above.
- After every change:

```bash
fvm dart format lib test integration_test packages tool
fvm dart fix --apply
fvm dart analyze --fatal-infos
fvm flutter test
(cd packages/app_core && fvm dart test)
```

## Testing

| Kind | Tooling | Location |
|------|---------|----------|
| Value objects (examples + properties) | `test`, `dartproptest` (`show Gen, forAll`) | `test/features/<f>/domain/` |
| Use cases | `mocktail` mocks of repository interfaces | `test/features/<f>/application/` |
| Repositories / data sources | `mocktail` mocks of data sources and `KeyValueStorage` | `test/features/<f>/data/` |
| Shared implementations | `mocktail` mocks of the library (`Box`, `Hub`, `Connectivity`, ...); a recording `HttpClientAdapter` for Dio | `test/infrastructure/` |
| Blocs | `bloc_test` + mocked use cases | `test/features/<f>/presentation/bloc/` |
| Widgets + a11y + l10n | `MockBloc`, `tester.pumpApp`, guideline matchers | `test/features/<f>/presentation/pages/` |
| Goldens | `alchemist` CI goldens via `goldenScreen` (`test/helpers/golden.dart`) | `.../pages/goldens/ci/` |
| App root & routing | blocs mocked in `getIt` | `test/app/` |
| Config | `AppConfig.parse` + every `config/*.json` | `test/config/` |
| Integration / E2E | `integration_test`, real app via `bootstrap` | `integration_test/` |
| `app_core` | `package:test` | `packages/app_core/test/` |

- Goldens are CI-mode only (text as blocks, identical on every OS). Update
  after intentional UI changes: `fvm flutter test --update-goldens --tags golden`,
  then look at the PNGs before committing.
- Integration: `fvm flutter test integration_test -d macos` (or linux,
  windows, a device). Real I/O isn't awaited by `pumpAndSettle`: use the
  `pumpUntil`/`pumpUntilFound` helpers; use `pumpAndSettle` after navigation.
- Don't `pumpAndSettle` while a progress indicator is visible.
- `dartproptest` exports its own `Some`/`None`; import it with
  `show Gen, forAll` next to fpdart.
- Coverage gate: `fvm flutter test --coverage && fvm dart run
  tool/check_coverage.dart coverage/lcov.info 85` (generated code excluded).

## CI (`.github/workflows/ci.yml`)

- **verify** (every push/PR): stale-codegen check, format, analyze, `app_core`
  tests, app tests incl. goldens, coverage gate.
- **integration**: Linux desktop under xvfb.
- **build** (main only): web, Android, Linux, Windows, macOS, iOS
  (no codesign) with `config/production.json`.

## References

- [Resocoder DDD course](https://resocoder.com/flutter-firebase-ddd-course-1-domain-driven-design-principles/)
- [Very Good Ventures architecture](https://engineering.verygood.ventures/architecture/)
- [Flutter internationalization](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization)
- [Flutter accessibility](https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility)
