// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:hive/hive.dart' as _i979;
import 'package:hive_flutter/hive_flutter.dart' as _i986;
import 'package:injectable/injectable.dart' as _i526;
import 'package:logger/logger.dart' as _i974;
import 'package:template/core/logging/app_logger.dart' as _i521;
import 'package:template/core/logging/console_app_logger.dart' as _i857;
import 'package:template/di/register_module.dart' as _i969;
import 'package:template/features/counter/application/decrement_counter.dart'
    as _i436;
import 'package:template/features/counter/application/get_counter.dart'
    as _i947;
import 'package:template/features/counter/application/increment_counter.dart'
    as _i677;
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

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.singletonAsync<_i986.HiveInterface>(
      () => registerModule.hive(),
      preResolve: true,
    );
    gh.lazySingleton<_i974.Logger>(() => registerModule.logger);
    await gh.singletonAsync<_i318.CounterLocalDataSource>(() {
      final i = _i628.HiveCounterLocalDataSource(gh<_i979.HiveInterface>());
      return i.initialize().then((_) => i);
    }, preResolve: true);
    gh.lazySingleton<_i521.AppLogger>(
      () => _i857.ConsoleAppLogger(gh<_i974.Logger>()),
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

class _$RegisterModule extends _i969.RegisterModule {}
