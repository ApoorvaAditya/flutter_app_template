import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_policy.freezed.dart';

/// When the app may ask for a store review. All three thresholds must hold,
/// and the policy itself is validated: at least one launch, a non-negative
/// wait, and a cooldown of at least a day, so the app can never be configured
/// to ask on every launch.
///
/// `copyWith` is disabled: it would let callers skip validation.
@Freezed(copyWith: false)
abstract class ReviewPolicy with _$ReviewPolicy {
  const new _();

  const factory _internal(
    int minLaunches,
    int minDaysSinceFirstLaunch,
    int cooldownDays,
  ) = _ReviewPolicy;

  /// A sensible default: after 10 launches and 7 days, at most every 120
  /// days.
  static const ReviewPolicy standard = ReviewPolicy._internal(10, 7, 120);

  /// Validates the thresholds.
  static Either<ValueFailure<int>, ReviewPolicy> create({
    required int minLaunches,
    required int minDaysSinceFirstLaunch,
    required int cooldownDays,
  }) {
    if (minLaunches < 1) {
      return left(ValueFailure.belowMinimum(failedValue: minLaunches, min: 1));
    }
    if (minDaysSinceFirstLaunch < 0) {
      return left(
        ValueFailure.belowMinimum(failedValue: minDaysSinceFirstLaunch, min: 0),
      );
    }
    if (cooldownDays < 1) {
      return left(ValueFailure.belowMinimum(failedValue: cooldownDays, min: 1));
    }
    return right(
      ReviewPolicy._internal(
        minLaunches,
        minDaysSinceFirstLaunch,
        cooldownDays,
      ),
    );
  }
}

/// What is known about the user's history with the app.
@freezed
abstract class ReviewHistory with _$ReviewHistory {
  /// Creates a history from the launches recorded, when the app was first
  /// launched and when a review was last requested.
  const factory({
    required int launches,
    required Option<DateTime> firstLaunch,
    required Option<DateTime> lastRequest,
  }) = _ReviewHistory;

  const new _();

  /// No launches recorded yet.
  static const ReviewHistory none = ReviewHistory(
    launches: 0,
    firstLaunch: None(),
    lastRequest: None(),
  );

  /// This history after one more launch at [now].
  ReviewHistory afterLaunch(DateTime now) => ReviewHistory(
    launches: launches + 1,
    firstLaunch: firstLaunch.alt(() => Some(now)),
    lastRequest: lastRequest,
  );

  /// This history after a review request at [now].
  ReviewHistory afterRequest(DateTime now) => ReviewHistory(
    launches: launches,
    firstLaunch: firstLaunch,
    lastRequest: Some(now),
  );
}

/// Whether a review may be requested at [now].
bool mayRequestReview(
  ReviewHistory history,
  ReviewPolicy policy,
  DateTime now,
) {
  final oldEnough = history.firstLaunch.match(
    () => false,
    (first) => now.difference(first).inDays >= policy.minDaysSinceFirstLaunch,
  );
  final cooledDown = history.lastRequest.match(
    () => true,
    (last) => now.difference(last).inDays >= policy.cooldownDays,
  );
  return history.launches >= policy.minLaunches && oldEnough && cooledDown;
}
