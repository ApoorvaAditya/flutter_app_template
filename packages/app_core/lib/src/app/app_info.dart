import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_info.freezed.dart';

/// Identity and version of the running app binary.
@freezed
abstract class AppInfo with _$AppInfo {
  /// Creates app info.
  const factory({
    required String appName,
    required String packageName,
    required String version,
    required String buildNumber,
  }) = _AppInfo;

  const new _();

  /// `<packageName>@<version>+<buildNumber>`, the release identifier used
  /// by crash reporting.
  String get release => '$packageName@$version+$buildNumber';
}
