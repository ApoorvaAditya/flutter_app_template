# 20. Dependencies point inward, and a test says so

Status: accepted

## Context

The layers (domain, application, data, presentation) and the direction of their dependencies were written down in AGENTS.md, but only Dart's own package boundaries enforced anything. A use case could import a repository implementation, a widget could reach into a data source, or the domain could pick up Flutter, and every check would still pass. Such a shortcut works the day it is written and makes the next change harder.

## Decision

`test/architecture/layers_test.dart` reads the imports of every file under `lib/features/` and of the feature brick, and fails when a layer imports what it may not: the domain only pure Dart (`app_core`, `fpdart`, `freezed_annotation`, `fast_immutable_collections`, `meta` and any feature's domain), the application layer the same plus `injectable` and other use cases, data anything but presentation and the app's UI folders, presentation anything but data and `infrastructure`. An exception is a line in its allowlist with the reason. Like the other architecture tests it is a source scan with no extra tooling, and it reads the package name from `pubspec.yaml` so a renamed app can copy it.

## Consequences

A shortcut across layers fails the build where it is written, and a generated feature starts out right. A real need to cross a layer is a visible, explained exception rather than an accident.
