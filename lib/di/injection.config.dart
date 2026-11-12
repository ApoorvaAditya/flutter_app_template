// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:logger/logger.dart' as _i974;
import 'package:template/core/logging/app_logger.dart' as _i521;
import 'package:template/core/storage/key_value_storage.dart' as _i485;
import 'package:template/core/storage/key_value_storage_factory.dart' as _i326;
import 'package:template/di/register_module.dart' as _i970;
import 'package:template/features/counter/application/decrement_counter.dart'
    as _i436;
import 'package:template/features/counter/application/get_counter.dart'
    as _i947;
import 'package:template/features/counter/application/increment_counter.dart'
    as _i677;
import 'package:template/features/counter/data/counter_data_module.dart'
    as _i105;
import 'package:template/features/counter/data/datasources/counter_local_data_source.dart'
    as _i318;
import 'package:template/features/counter/data/datasources/counter_local_data_source_impl.dart'
    as _i628;
import 'package:template/features/counter/data/repositories/counter_repository_impl.dart'
    as _i922;
import 'package:template/features/counter/domain/repositories/i_counter_repository.dart'
    as _i446;
import 'package:template/features/counter/presentation/bloc/counter_bloc.dart'
    as _i629;
import 'package:template/infrastructure/logging/console_app_logger.dart'
    as _i1044;
import 'package:template/infrastructure/storage/hive_key_value_storage_factory.dart'
    as _i969;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    final counterDataModule = _$CounterDataModule();
    gh.lazySingleton<_i974.Logger>(() => registerModule.logger);
    await gh.singletonAsync<_i326.KeyValueStorageFactory>(() {
      final i = _i969.HiveKeyValueStorageFactory.create();
      return i.initialize().then((_) => i);
    }, preResolve: true);
    await gh.singletonAsync<_i485.KeyValueStorage>(
      () => counterDataModule.counterKeyValueStorage(
        gh<_i326.KeyValueStorageFactory>(),
      ),
      instanceName: 'counter',
      preResolve: true,
    );
    gh.lazySingleton<_i318.CounterLocalDataSource>(
      () => _i628.CounterLocalDataSourceImpl(
        gh<_i485.KeyValueStorage>(instanceName: 'counter'),
      ),
    );
    gh.lazySingleton<_i521.AppLogger>(
      () => _i1044.ConsoleAppLogger(gh<_i974.Logger>()),
    );
    gh.lazySingleton<_i446.ICounterRepository>(
      () => _i922.CounterRepositoryImpl(
        gh<_i318.CounterLocalDataSource>(),
        gh<_i521.AppLogger>(),
      ),
    );
    gh.factory<_i436.DecrementCounter>(
      () => _i436.DecrementCounter(gh<_i446.ICounterRepository>()),
    );
    gh.factory<_i947.GetCounter>(
      () => _i947.GetCounter(gh<_i446.ICounterRepository>()),
    );
    gh.factory<_i677.IncrementCounter>(
      () => _i677.IncrementCounter(gh<_i446.ICounterRepository>()),
    );
    gh.factory<_i629.CounterBloc>(
      () => _i629.CounterBloc(
        gh<_i947.GetCounter>(),
        gh<_i677.IncrementCounter>(),
        gh<_i436.DecrementCounter>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i970.RegisterModule {}

class _$CounterDataModule extends _i105.CounterDataModule {}
