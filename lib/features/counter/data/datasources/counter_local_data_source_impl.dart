import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:template/core/storage/key_value_storage.dart';
import 'package:template/features/counter/data/counter_data_module.dart';
import 'package:template/features/counter/data/datasources/counter_local_data_source.dart';
import 'package:template/features/counter/data/models/counter_model.dart';

/// [CounterLocalDataSource] that stores each counter as JSON in the counter
/// feature's own [KeyValueStorage]. Knows nothing about the storage
/// technology.
@LazySingleton(as: CounterLocalDataSource)
final class CounterLocalDataSourceImpl implements CounterLocalDataSource {
  /// Creates the data source on top of the counter feature's [_storage].
  CounterLocalDataSourceImpl(@Named(counterStorage) this._storage);

  final KeyValueStorage _storage;

  @override
  Future<Option<CounterModel>> getCounter(String id) async =>
      (await _storage.read(id)).map(
        (raw) => CounterModel.fromJson(jsonDecode(raw) as Map<String, dynamic>),
      );

  @override
  Future<void> saveCounter(CounterModel model) =>
      _storage.write(model.id, jsonEncode(model.toJson()));
}
