# Template AI Agent Guidelines

Flutter template following Domain-Driven Design (Resocoder style) with Clean
Architecture layers. Goal: **the app can never be in an undefined state and
never crashes on bad data, storage or network errors.** Every rule below
serves that goal.

Toolchain is pinned with FVM (`.fvmrc`). Always run tools through it:
`fvm flutter ...`, `fvm dart ...`.

## Layers

| Layer | Folder | May import | Notes |
|-------|--------|------------|-------|
| Domain | `features/<f>/domain/` | pure Dart, `fpdart`, `freezed_annotation`, `core/` | Entities, value objects, failures, repository interfaces. No Flutter. |
| Application | `features/<f>/application/` | domain, `injectable` | Use cases. No Flutter, no storage/network packages. |
| Data (infrastructure) | `features/<f>/data/` | anything except presentation | Data sources, DTOs, repository implementations. **The only place exceptions are caught.** |
| Presentation | `features/<f>/presentation/` | application, domain, Flutter | Blocs, pages, widgets, failure→text mapping. |

Dependencies point inward: presentation → application → domain ← data.

## Folder layout

```
lib/
├── main.dart                 # calls bootstrap()
├── bootstrap.dart            # composition root: error handlers, DI, runApp
├── app/                      # App widget, router, not-found & startup-error screens
├── core/                     # shared kernel: pure Dart interfaces & types
│   ├── errors/value_failure.dart
│   ├── logging/app_logger.dart
│   ├── storage/              # KeyValueStorage, KeyValueStorageFactory
│   └── usecase/usecase.dart
├── infrastructure/           # shared implementations of core interfaces
│   ├── logging/console_app_logger.dart
│   └── storage/              # Hive factory + per-box storage
├── di/                       # get_it + injectable config, raw third-party objects
├── l10n/                     # arb/ (source), gen/ (generated), l10n.dart
├── theme/                    # AppTheme, AppSpacing, BuildContext extensions
└── features/<feature>/
    ├── domain/{entities,value_objects,failures,repositories}/
    ├── application/          # one file per use case
    ├── data/{datasources,models,repositories}/ + <f>_data_module.dart
    └── presentation/{bloc,pages,widgets,routes,l10n}/
test/                         # mirrors lib/, plus helpers/
```

## Rules

### 1. Value objects are always valid and never throw

Private constructor + `static create` returning `Either<ValueFailure<T>, VO>`.
Operations that could produce an invalid value also return `Either`. Expose
`canX` getters so the UI can disable impossible actions up front.

```dart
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
- Tests get valid instances via `CounterValue.create(x).getOrElse((f) => fail('$f'))`
  (see `test/helpers/fixtures.dart`).

### 2. Errors are values: `Either` and `Option`

- Use cases and repositories return `Future<Either<FeatureFailure, T>>`. Use
  `Unit`/`unit` for "no value".
- Absence is `Option<T>`, not `null`, across layer boundaries.
- Chain with `TaskEither`/`flatMap`/`mapLeft`; handle with `match`/`fold`.
- Data sources may throw. The repository implementation catches **everything**
  (`on SpecificException` first, then a bare `catch (error, stackTrace)`),
  logs through `AppLogger`, and maps to a failure.
- Failures carry no user-facing text; presentation maps them to l10n strings.

### 3. freezed for all data classes and unions

Use freezed (v3+ syntax) for entities, DTOs, failures, bloc events and states.
Never equatable, never hand-written `==`/`copyWith` (exceptions: single-field
value objects with a private constructor, and `ThemeExtension`s whose
`copyWith`/`lerp` signatures freezed cannot generate).

```dart
@freezed
abstract class Counter with _$Counter {           // data class → abstract
  const factory Counter({required String id, required CounterValue value}) = _Counter;
}

@freezed
sealed class CounterFailure with _$CounterFailure { // union → sealed
  const factory CounterFailure.storage() = CounterStorageFailure;
  const factory CounterFailure.invalidValue(ValueFailure<int> f) = CounterInvalidValueFailure;
}
```

Each feature has its own sealed `XFailure`; shared validation errors use
`ValueFailure<T>` from `core/errors/`.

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
Every error state must offer a way out (e.g. a retry event).

### 5. Interfaces everywhere, wired by injectable

- Every repository, data source and service is an `abstract interface class`;
  consumers depend only on the interface.
- Register implementations with `@Injectable/@LazySingleton/@Singleton(as: Interface)`.
- Cross-feature services (storage, logging, later network, analytics,
  secure storage) follow the same split: interface in `core/<area>/`,
  implementation in `infrastructure/<area>/` annotated `@X(as: Interface)`.
- `di/register_module.dart` (`@module`) is only for raw third-party objects
  the implementations need (e.g. `Logger`). Never expose a library type
  (`HiveInterface`, `Dio`, ...) as a dependency of feature code.
- Services that need async setup expose `Future<void> initialize()` on their
  interface; the implementation annotates it `@PostConstruct(preResolve: true)`
  so `configureDependencies()` awaits it before `runApp`. Backends with no
  setup make it a no-op, so swapping them never touches consumers.
- When the production constructor uses globals (e.g. `Hive`), add a
  `@factoryMethod` named constructor for DI and keep a constructor that takes
  the dependencies for tests.
- Only `bootstrap.dart` and pages (to create blocs) read `getIt` directly.

### 6. Storage: one isolated store per feature

- `KeyValueStorageFactory` (core) initialises the engine once and `open`s a
  `KeyValueStorage` per namespace. The Hive implementation gives every
  namespace its own box.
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

- The feature's data source takes `@Named(counterStorage) KeyValueStorage`.
  It never sees Hive and never prefixes keys.
- All stores are opened by `configureDependencies()` before `runApp`; boxes
  are never reopened on reads/writes.
- Namespaces are lowercase `snake_case` and unique per feature.
- Secrets never go in `KeyValueStorage`; they need a secure-storage
  interface.

### 7. Code generation

| Tool | For |
|------|-----|
| freezed | entities, DTOs, failures, events, states |
| json_serializable | DTO `fromJson`/`toJson` |
| injectable_generator | `di/injection.config.dart` |
| gen-l10n (`flutter: generate: true`) | `lib/l10n/gen/` from ARB files |
| go_router_builder | typed routes (`$xxxRoute`, `$XxxRoute` mixin) |
| retrofit_generator | REST clients (when a remote API is added) |

Keep a watcher running while developing (restart it after adding a new
generator package; builders load only at startup):

```bash
fvm dart run build_runner watch --delete-conflicting-outputs
```

ARB changes regenerate on `fvm flutter pub get`/`run`, or `fvm flutter gen-l10n`.

### 8. Routing: typed routes only

- Each screen gets a `GoRouteData` subclass annotated with `@TypedGoRoute`
  in `features/<f>/presentation/routes/<name>_route.dart`
  (with `part '<name>_route.g.dart';`).
- Register the generated `$xxxRoute` getter in `app/app_router.dart`. Don't
  import multiple generated `$appRoutes` lists; they collide.
- Navigate with `const XxxRoute().go(context)` / `.push(context)`. Never
  `context.go('/literal')` or path constants.
- Path/query parameters are typed constructor fields on the route class.
- Unknown locations land on `NotFoundPage` via `errorBuilder`.

### 9. Theming: no hard-coded styles

- Colours: `context.colorScheme.*` only. The palette comes from
  `AppTheme.seedColor`; change it there.
- Text: `context.textTheme.*` only. No `TextStyle(fontSize: ...)`.
- Spacing: `context.spacing.{xs,sm,md,lg,xl}` (an `AppSpacing` `ThemeExtension`).
  No literal paddings/gaps.
- Provide light, dark and both high-contrast themes (`AppTheme`).
- Let Flutter adapt per platform: don't force `centerTitle`, page transitions,
  fonts or tap-target sizes; use `.adaptive` constructors where available;
  keep `VisualDensity.adaptivePlatformDensity`.
- Import `package:material_ui/material_ui.dart` (not the deprecated
  `package:flutter/material.dart`).

### 10. Accessibility is a first-class requirement

- Every interactive control has a localized label (`tooltip` on icon buttons,
  visible text on others). Icons alone are never the only label.
- Values that change on screen sit in `Semantics(liveRegion: true, label: ...)`;
  merge visually-split text into one meaningful label with `excludeSemantics`.
- Progress indicators get `semanticsLabel`.
- Disable (don't hide) impossible actions so screen readers announce them.
- Support keyboard (desktop/web): focus + shortcuts for primary actions.
- Survive large text: scrollable bodies, `FittedBox(fit: BoxFit.scaleDown)`
  for large numbers.
- Every screen's widget tests run `androidTapTargetGuideline`,
  `iOSTapTargetGuideline`, `labeledTapTargetGuideline` and
  `textContrastGuideline` in light and dark themes.

### 11. Internationalization: no literal user-visible strings

- Every visible or semantic string is an ARB key in `lib/l10n/arb/app_en.arb`
  with an `@key` description; add the same key to every other ARB file.
- Numbers/dates go through placeholders with a `format`
  (e.g. `"format": "decimalPattern"`), never `toString()`.
- Read strings with `context.l10n.key`.
- App roots use `appLocalizationsDelegates` from `l10n/l10n.dart`, **not** the
  generated `AppLocalizations.localizationsDelegates` (it still points at the
  deprecated `flutter_localizations` Material/Cupertino delegates).
- New locales: add `app_<code>.arb` and the code to `CFBundleLocalizations`
  in `ios/Runner/Info.plist` and `macos/Runner/Info.plist`.
- Layouts must work RTL: use `EdgeInsetsDirectional`/`AlignmentDirectional`
  when sides matter.

### 12. Doc comments

- Public APIs have `///` docs (`public_member_api_docs` is on).
- Wrap generic types and code in backticks: `` `Either<Failure, T>` ``, never a
  bare `Either<Failure, T>` (it is parsed as HTML).

### 13. Imports and analysis

- `package:template/...` imports only (`always_use_package_imports`).
- Strict analyzer modes (`strict-casts`, `strict-inference`, `strict-raw-types`).
- After every change:

```bash
fvm dart format lib test
fvm dart fix --apply
fvm dart analyze
fvm flutter test
```

## Testing

| Kind | Tooling | Location |
|------|---------|----------|
| Value objects (examples + properties) | `test`, `dartproptest` | `test/features/<f>/domain/` |
| Use cases | `mocktail` mocks of repository interfaces | `test/features/<f>/application/` |
| Repositories / data sources | `mocktail` mocks of data sources and `KeyValueStorage` | `test/features/<f>/data/` |
| Shared implementations | `mocktail` mocks of the library (`HiveInterface`, `Box`) | `test/infrastructure/` |
| Blocs | `bloc_test` (`blocTest`) + mocked use cases | `test/features/<f>/presentation/bloc/` |
| Widgets + a11y + l10n | `MockBloc`, `tester.pumpApp`, guideline matchers | `test/features/<f>/presentation/pages/` |
| Routing | `createAppRouter(initialLocation:)` + blocs mocked in `getIt` | `test/app/` |
| Goldens | `alchemist` | (not yet added) |
| Integration / E2E | `integration_test` / `patrol` | (not yet added) |

- Mock interfaces with `class _MockX extends Mock implements X {}`; register
  fallback values for `any()` in `setUpAll`.
- Test the failure branches, not just the happy path: every `XFailure` variant
  a repository or use case can return needs a test.
- Use `pumpApp` (`test/helpers/pump_app.dart`) so widgets get the real theme
  and localizations.
- Don't `pumpAndSettle` while a progress indicator is visible (it never
  settles); pump a fixed duration instead.

## References

- [Resocoder DDD course](https://resocoder.com/flutter-firebase-ddd-course-1-domain-driven-design-principles/)
- [Very Good Ventures architecture](https://engineering.verygood.ventures/architecture/)
- [Flutter internationalization](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization)
- [Flutter accessibility](https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility)
