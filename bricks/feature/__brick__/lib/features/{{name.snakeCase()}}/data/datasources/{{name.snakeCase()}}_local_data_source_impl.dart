import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/data/{{name.snakeCase()}}_data_module.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/data/datasources/{{name.snakeCase()}}_local_data_source.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/data/models/{{name.snakeCase()}}_model.dart';

/// [{{name.pascalCase()}}LocalDataSource] storing JSON in the feature's [KeyValueStorage].
@LazySingleton(as: {{name.pascalCase()}}LocalDataSource)
final class {{name.pascalCase()}}LocalDataSourceImpl implements {{name.pascalCase()}}LocalDataSource {
  /// Creates the data source on top of the feature's [_storage].
  {{name.pascalCase()}}LocalDataSourceImpl(@Named({{name.camelCase()}}Storage) this._storage);

  final KeyValueStorage _storage;

  @override
  Future<Option<{{name.pascalCase()}}Model>> get{{name.pascalCase()}}(String id) async =>
      (await _storage.read(id)).map(
        (raw) => {{name.pascalCase()}}Model.fromJson(jsonDecode(raw) as Map<String, dynamic>),
      );

  @override
  Future<void> save{{name.pascalCase()}}({{name.pascalCase()}}Model model) =>
      _storage.write(model.id, jsonEncode(model.toJson()));
}
