# feature brick

Generates a complete feature in the shape described by `AGENTS.md`: always-valid
value objects, a sealed failure, a repository behind an interface with its own
storage box, use cases, a bloc whose states make "empty" explicit, a view with
accessibility, l10n and design-system (`Adaptive*`) widgets, a typed route, and tests for every layer.

```bash
fvm dart pub global activate mason_cli   # once
fvm dart pub global run mason_cli:mason get
fvm dart pub global run mason_cli:mason make feature --name "note" \
    --package <pubspec name>
```

The generated code **does not compile until it is wired in**, so nothing can be
forgotten. The compiler errors point at the three steps below:

1. Add the namespace to `lib/infrastructure/storage/app_storage_namespace.dart`:
   `note,`
2. Add the ARB keys printed by the brick to every `lib/l10n/arb/app_*.arb`.
3. Register `$noteRoute` in `lib/app/app_router.dart`.

Then:

```bash
fvm dart run build_runner build --workspace   # or keep the watcher running
fvm flutter gen-l10n
fvm dart fix --apply    # sorts imports for your package name, applies the
                        # current Dart syntax to the generated code
fvm dart analyze --fatal-infos
fvm flutter test
```

Run mason through FVM (`fvm dart pub global run mason_cli:mason ...`): the
`mason` shim on your PATH uses your global Dart, which may be too old.
