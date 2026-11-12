import 'package:flutter_test/flutter_test.dart';
import 'package:template/theme/app_spacing.dart';

void main() {
  const a = AppSpacing.regular;
  const b = AppSpacing(xs: 8, sm: 16, md: 32, lg: 48, xl: 64);

  test('copyWith replaces only the given values', () {
    final copy = a.copyWith(md: 20);
    expect(copy.md, 20);
    expect([copy.xs, copy.sm, copy.lg, copy.xl], [a.xs, a.sm, a.lg, a.xl]);
    expect(a.copyWith().md, a.md);
  });

  test('lerp interpolates every value and tolerates null', () {
    final mid = a.lerp(b, 0.5);
    expect([mid.xs, mid.sm, mid.md, mid.lg, mid.xl], [6, 12, 24, 36, 48]);
    expect(a.lerp(null, 0.5), same(a));
  });
}
