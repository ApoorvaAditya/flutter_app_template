import 'package:flutter_test/flutter_test.dart';
import 'package:template/app/not_found_page.dart';
import 'package:template/theme/app_theme.dart';

import '../helpers/accessibility.dart';
import '../helpers/pump_app.dart';

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('meets accessibility guidelines ($name)', (tester) async {
      await tester.pumpApp(const NotFoundPage(), theme: theme);
      await tester.pump(const Duration(seconds: 1));
      await expectAccessible(tester);
    });
  }
}
