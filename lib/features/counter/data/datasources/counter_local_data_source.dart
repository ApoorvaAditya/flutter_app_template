import 'package:fpdart/fpdart.dart';
import 'package:template/features/counter/data/models/counter_model.dart';

/// Local storage contract for counters.
///
/// Implementations may throw; the repository is the boundary that catches
/// everything and maps it to a domain failure.
abstract interface class CounterLocalDataSource {
  /// The stored counter with [id], or `None` when nothing is stored.
  Future<Option<CounterModel>> getCounter(String id);

  /// Stores [model], replacing any previous value with the same id.
  Future<void> saveCounter(CounterModel model);
}
