import '../../domain/value_objects/counter_value.dart';

/// Abstract data source interface for counter local storage.
/// All implementations must provide this interface.
abstract class CounterLocalDataSource {
  /// Initializes the data source (Hive requires initialization before use).
  Future<void> initialize();

  /// Saves the counter to local storage.
  Future<void> saveCounter(String id, CounterValue value);

  /// Retrieves the counter from local storage.
  Future<Map<String, dynamic>?> getCounter();
}
