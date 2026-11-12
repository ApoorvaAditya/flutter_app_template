import 'dart:typed_data';

import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'file_types.freezed.dart';

/// A file extension without the dot: lowercase letters and digits, 1 to 10
/// characters (`pdf`, `png`).
@immutable
final class FileExtension {
  const new _(this.value);

  static final RegExp _pattern = RegExp(r'^[a-z0-9]{1,10}$');

  /// Validates [input].
  static Either<ValueFailure<String>, FileExtension> create(String input) =>
      _pattern.hasMatch(input)
      ? right(FileExtension._(input))
      : left(ValueFailure.invalidFormat(failedValue: input));

  /// The validated extension.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is FileExtension && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// A maximum file size in bytes: 1 byte to [maxBytes] (100 MB), because a
/// picked file is read fully into memory.
@immutable
final class FileSizeLimit {
  const new _(this.bytes);

  /// The largest limit that can be requested.
  static const int maxBytes = 100 * 1024 * 1024;

  /// Validates [bytes].
  static Either<ValueFailure<int>, FileSizeLimit> create(int bytes) =>
      switch (bytes) {
        < 1 => left(ValueFailure.belowMinimum(failedValue: bytes, min: 1)),
        > maxBytes => left(
          ValueFailure.aboveMaximum(failedValue: bytes, max: maxBytes),
        ),
        _ => right(FileSizeLimit._(bytes)),
      };

  /// The limit in bytes.
  final int bytes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is FileSizeLimit && other.bytes == bytes;

  @override
  int get hashCode => bytes.hashCode;
}

/// A file the user picked, fully read.
@immutable
final class PickedFile {
  /// Creates a picked file.
  const new({required this.name, required this.bytes});

  /// The file name including its extension.
  final String name;

  /// The contents. The size is `bytes.length`: there is no separate size to
  /// disagree with it.
  final Uint8List bytes;
}

/// Why picking a file failed. Cancelling is not a failure (it is `None`).
@freezed
sealed class FilePickFailure with _$FilePickFailure {
  /// The file is larger than the requested limit.
  const factory tooLarge(FileSizeLimit limit) = FileTooLarge;

  /// The platform could not provide the file (permissions, picker error,
  /// unreadable file).
  const factory unavailable() = FileUnavailable;
}
