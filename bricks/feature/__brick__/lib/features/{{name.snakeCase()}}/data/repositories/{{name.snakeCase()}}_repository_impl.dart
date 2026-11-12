import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/data/datasources/{{name.snakeCase()}}_local_data_source.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/data/models/{{name.snakeCase()}}_model.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/domain/failures/{{name.snakeCase()}}_failure.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/domain/repositories/i_{{name.snakeCase()}}_repository.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/domain/value_objects/{{name.snakeCase()}}_id.dart';

/// [I{{name.pascalCase()}}Repository] backed by a [{{name.pascalCase()}}LocalDataSource]. Exception
/// boundary: catches everything and maps it to [{{name.pascalCase()}}Failure].
@LazySingleton(as: I{{name.pascalCase()}}Repository)
final class {{name.pascalCase()}}RepositoryImpl implements I{{name.pascalCase()}}Repository {
  /// Creates the repository.
  {{name.pascalCase()}}RepositoryImpl(this._localDataSource, this._logger);

  final {{name.pascalCase()}}LocalDataSource _localDataSource;
  final AppLogger _logger;

  @override
  Future<Either<{{name.pascalCase()}}Failure, Option<{{name.pascalCase()}}>>> get{{name.pascalCase()}}() async {
    try {
      final stored = await _localDataSource.get{{name.pascalCase()}}({{name.pascalCase()}}Id.primary.value);
      return stored.match<Either<{{name.pascalCase()}}Failure, Option<{{name.pascalCase()}}>>>(
        () => right(const None()),
        (model) => model
            .toDomain()
            .toEither(() {
              _logger.warning('Stored {{name.sentenceCase()}} is invalid: $model');
              return const {{name.pascalCase()}}Failure.corruptedData();
            })
            .map(Some.new),
      );
    } on FormatException catch (error, stackTrace) {
      _logger.error(
        'Stored {{name.sentenceCase()}} is unreadable',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const {{name.pascalCase()}}Failure.corruptedData());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Failed to read {{name.sentenceCase()}}',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const {{name.pascalCase()}}Failure.storage());
    }
  }

  @override
  Future<Either<{{name.pascalCase()}}Failure, Unit>> save{{name.pascalCase()}}({{name.pascalCase()}} value) async {
    try {
      await _localDataSource.save{{name.pascalCase()}}({{name.pascalCase()}}Model.fromDomain(value));
      return right(unit);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Failed to save {{name.sentenceCase()}}',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const {{name.pascalCase()}}Failure.storage());
    }
  }
}
