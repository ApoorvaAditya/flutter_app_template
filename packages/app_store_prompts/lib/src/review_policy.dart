import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

/// When the app may ask for a store review. All three thresholds must hold,
/// and the policy itself is validated: at least one launch, a non-negative
/// wait, and a cooldown of at least a day, so the app can never be configured
/// to ask on every launch.
@immutable
final class ReviewPolicy {
  const new _(
    this.minLaunches,
    this.minDaysSinceFirstLaunch,
    this.cooldownDays,
  );

  /// A sensible default: after 10 launches and 7 days, at most every 120
  /// days.
  static const ReviewPolicy standard = ReviewPolicy._(10, 7, 120);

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
      ReviewPolicy._(minLaunches, minDaysSinceFirstLaunch, cooldownDays),
    );
  }

  /// Launches required before the first request.
  final int minLaunches;

  /// Days since the first launch required before the first request.
  final int minDaysSinceFirstLaunch;

  /// Days to wait after a request before asking again.
  final int cooldownDays;
}

/// What is known about the user's history with the app.
@immutable
final class ReviewHistory {
  /// Creates a history. `launches` is never negative.
  const new({
    required this.launches,
    required this.firstLaunch,
    required this.lastRequest,
  });

  /// No launches recorded yet.
  static const ReviewHistory none = ReviewHistory(
    launches: 0,
    firstLaunch: None(),
    lastRequest: None(),
  );

  /// Launches recorded so far.
  final int launches;

  /// When the app was first launched.
  final Option<DateTime> firstLaunch;

  /// When a review was last requested.
  final Option<DateTime> lastRequest;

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
