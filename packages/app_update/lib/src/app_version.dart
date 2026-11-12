import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_version.freezed.dart';

/// An app version `major.minor.patch`: three non-negative integers. A build
/// suffix (`1.2.3+45`) or pre-release tag is not part of it.
///
/// `copyWith` is disabled: it would let callers skip validation.
@Freezed(copyWith: false)
abstract class AppVersion with _$AppVersion implements Comparable<AppVersion> {
  const new _();

  const factory _internal(int major, int minor, int patch) = _AppVersion;

  static final RegExp _pattern = RegExp(r'^(\d{1,9})\.(\d{1,9})\.(\d{1,9})$');

  /// Parses `1.2.3`; anything else is a failure.
  static Either<ValueFailure<String>, AppVersion> create(String input) {
    final match = _pattern.firstMatch(input.trim());
    return match == null
        ? left(ValueFailure.invalidFormat(failedValue: input))
        : right(
            AppVersion._internal(
              int.parse(match[1]!),
              int.parse(match[2]!),
              int.parse(match[3]!),
            ),
          );
  }

  /// Orders by major, then minor, then patch.
  @override
  int compareTo(AppVersion other) {
    final byMajor = major.compareTo(other.major);
    if (byMajor != 0) return byMajor;
    final byMinor = minor.compareTo(other.minor);
    return byMinor != 0 ? byMinor : patch.compareTo(other.patch);
  }

  /// Whether this version is older than [other].
  bool isBelow(AppVersion other) => compareTo(other) < 0;

  @override
  String toString() => '$major.$minor.$patch';
}
