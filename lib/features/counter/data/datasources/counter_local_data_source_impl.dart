import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/value_objects/counter_value.dart';
import 'counter_local_data_source.dart';

/// Hive implementation of the counter local data source.
/// Implements the abstract contract and handles all Hive-specific operations.
class CounterLocalDataSourceImpl implements CounterLocalDataSource {
  static const String _counterBoxName = 'counter_box';

  @override
  Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_counterBoxName);
  }

  @override
  Future<void> saveCounter(String id, CounterValue value) async {
    final box = Hive.box<String>(_counterBoxName);
    await box.put(id, value.value.toString());
  }

  @override
  Future<Map<String, dynamic>?> getCounter() async {
    final box = Hive.box<String>(_counterBoxName);
    final rawValue = box.get('counter_id');
    if (rawValue == null) return null;
    return {'id': 'counter_id', 'value': int.parse(rawValue)};
  }
}
