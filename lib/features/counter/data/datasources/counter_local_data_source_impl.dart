import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/counter/data/datasources/counter_local_data_source.dart';
import 'package:template/features/counter/data/models/counter_model.dart';

/// Hive-backed [CounterLocalDataSource]. Stores each counter as a JSON string.
@Singleton(as: CounterLocalDataSource)
final class HiveCounterLocalDataSource implements CounterLocalDataSource {
  /// Creates the data source on top of an initialised [_hive] instance.
  HiveCounterLocalDataSource(this._hive);

  static const String _boxName = 'counter_box';

  final HiveInterface _hive;
  Box<String>? _box;

  Box<String> get _openBox =>
      _box ?? (throw StateError('initialize() must be called before use'));

  @override
  @PostConstruct(preResolve: true)
  Future<void> initialize() async {
    if (_box?.isOpen ?? false) return;
    _box = await _hive.openBox<String>(_boxName);
  }

  @override
  Future<Option<CounterModel>> getCounter(String id) async =>
      Option.fromNullable(_openBox.get(id)).map(
        (raw) => CounterModel.fromJson(jsonDecode(raw) as Map<String, dynamic>),
      );

  @override
  Future<void> saveCounter(CounterModel model) =>
      _openBox.put(model.id, jsonEncode(model.toJson()));
}
