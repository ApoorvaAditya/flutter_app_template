import 'package:fpdart/fpdart.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/data/models/{{name.snakeCase()}}_model.dart';

/// Local storage contract for [{{name.pascalCase()}}Model]s. Implementations may throw.
abstract interface class {{name.pascalCase()}}LocalDataSource {
  /// The stored model with [id], or `None`.
  Future<Option<{{name.pascalCase()}}Model>> get{{name.pascalCase()}}(String id);

  /// Stores [model], replacing any previous one with the same id.
  Future<void> save{{name.pascalCase()}}({{name.pascalCase()}}Model model);
}
