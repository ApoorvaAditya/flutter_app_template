/// Where a number falls against an inclusive range.
///
/// Validators switch on it instead of writing the two comparisons again, so
/// an off-by-one at a boundary is fixed in one place and checked once by
/// `pur` (ADR 0028).
enum RangeCheck {
  /// Smaller than the range's minimum.
  below,

  /// Within the range, both ends included.
  inside,

  /// Larger than the range's maximum.
  above,
}

/// Where [input] falls against [min]..[max], both ends included.
///
/// @requires min <= max
/// @ensures (result == RangeCheck.below) == (input < min)
/// @ensures (result == RangeCheck.above) == (input > max)
/// @ensures (result == RangeCheck.inside) == (min <= input && input <= max)
RangeCheck checkRange(int input, {required int min, required int max}) {
  if (input < min) return RangeCheck.below;
  if (input > max) return RangeCheck.above;
  return RangeCheck.inside;
}
