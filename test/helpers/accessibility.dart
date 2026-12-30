import 'package:flutter_test/flutter_test.dart';

/// Checks what is on screen against Flutter's accessibility guidelines: tap
/// targets big enough on Android (48×48) and iOS (44×44), a label on
/// everything that can be tapped, and text that contrasts with what is
/// behind it.
///
/// Every screen's tests call it in the light and the dark theme;
/// `test/architecture/accessibility_coverage_test.dart` fails for a screen
/// whose tests do not.
Future<void> expectAccessible(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  // The semantics tree is built on the next frame.
  await tester.pump();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  semantics.dispose();
}
