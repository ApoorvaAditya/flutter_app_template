import 'package:app_core/src/errors/value_failure.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// An absolute `http` or `https` URL with a host.
///
/// Relative URLs, other schemes and unparsable strings cannot be
/// represented.
@immutable
final class HttpUrl {
  const new _(this.uri);

  /// Validates [input].
  static Either<ValueFailure<String>, HttpUrl> create(String input) {
    final uri = Uri.tryParse(input);
    final valid =
        uri != null &&
        uri.host.isNotEmpty &&
        (uri.isScheme('http') || uri.isScheme('https'));
    return valid
        ? right(HttpUrl._(uri))
        : left(ValueFailure.invalidFormat(failedValue: input));
  }

  /// The validated URL.
  final Uri uri;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is HttpUrl && other.uri == uri;

  @override
  int get hashCode => uri.hashCode;

  @override
  String toString() => uri.toString();
}
