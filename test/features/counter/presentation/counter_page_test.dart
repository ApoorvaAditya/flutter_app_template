import 'package:flutter_test/flutter_test.dart';
import 'package:template/features/counter/presentation/pages/counter_page.dart';

void main() {
  testWidgets('CounterPage can be instantiated', (WidgetTester tester) async {
    // Just verify it can be created without errors
    final page = const CounterPage();
    expect(page, isA<CounterPage>());
  });
}
