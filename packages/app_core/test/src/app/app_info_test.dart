import 'package:app_core/app_core.dart';
import 'package:test/test.dart';

void main() {
  test('release combines package, version and build number', () {
    const info = AppInfo(
      appName: 'Template',
      packageName: 'com.example.app',
      version: '1.2.3',
      buildNumber: '45',
    );
    expect(info.release, 'com.example.app@1.2.3+45');
  });

  test('AppEnvironment.isProduction', () {
    expect(AppEnvironment.production.isProduction, isTrue);
    expect(AppEnvironment.staging.isProduction, isFalse);
  });
}
