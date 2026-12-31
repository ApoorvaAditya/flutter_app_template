import 'package:app_core/src/errors/value_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_version.freezed.dart';

/// An app version `major.minor.patch`: three non-negative integers. A build
/// suffix (`1.2.3+45`) or pre-release tag is not part of it. Shared by the
/// update packages (store prompts and desktop updates).
///
/// `copyWith` is disabled: it would let callers skip validation.
@Freezed(copyWith: false)
abstract class AppVersion with _$AppVersion implements Comparable<AppVersion> {
  const new _();

  const factory _internal(int major, int minor, int patch) = _AppVersion;

  static final RegExp _pattern = RegExp(r'^(\d{1,9})\.(\d{1,9})\.(\d{1,9})$');

  /// Parses `1.2.3`; anything else is a failure.
  static Either<ValueFailure<String>, AppVersion> create(String input) {
    final parts = input.trim().split('.');
    final numbers = _pattern.hasMatch(input.trim())
        ? parts.map(int.tryParse).toList()
        : const <int?>[];
    return switch (numbers) {
      [final int major, final int minor, final int patch] => right(
        AppVersion._internal(major, minor, patch),
      ),
      _ => left(ValueFailure.invalidFormat(failedValue: input)),
    };
  }

  /// Orders by major, then minor, then patch.
  @override
  int compareTo(AppVersion other) => _compareParts(
    major,
    minor,
    patch,
    otherMajor: other.major,
    otherMinor: other.minor,
    otherPatch: other.patch,
  );

  /// Whether this version is older than [other].
  bool isBelow(AppVersion other) => compareTo(other) < 0;

  @override
  String toString() => '$major.$minor.$patch';
}

/// -1, 0 or 1 as `major.minor.patch` is older than, the same as or newer than
/// the other version. Plain integers, so `pur` checks the ordering for every
/// input (ADR 0028).
///
/// @ensures result >= -1 && result <= 1
/// @ensures (result == 0) == (major == otherMajor &&
///   minor == otherMinor &&
///   patch == otherPatch)
/// @ensures (result < 0) == (major < otherMajor || (major == otherMajor &&
///   (minor < otherMinor || (minor == otherMinor && patch < otherPatch))))
int _compareParts(
  int major,
  int minor,
  int patch, {
  required int otherMajor,
  required int otherMinor,
  required int otherPatch,
}) {
  if (major != otherMajor) return major < otherMajor ? -1 : 1;
  if (minor != otherMinor) return minor < otherMinor ? -1 : 1;
  if (patch != otherPatch) return patch < otherPatch ? -1 : 1;
  return 0;
}
