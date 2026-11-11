import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'features/counter/data/datasources/counter_local_data_source.dart';
import 'features/counter/data/datasources/counter_local_data_source_impl.dart';
import 'features/counter/data/repositories/counter_repository_impl.dart';
import 'features/counter/domain/repositories/i_counter_repository.dart';
import 'features/counter/application/increment_counter.dart';
import 'features/counter/application/decrement_counter.dart';
import 'features/counter/presentation/bloc/counter_bloc.dart';
import 'features/counter/presentation/pages/counter_page.dart';

/// Bootstrap class that initializes all dependencies and registers them.
/// This is the composition root of the application.
class Bootstrap {
  static final GetIt getIt = GetIt.instance;

  static Future<void> init() async {
    // Ensure Flutter binding is initialized
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize data sources (Hive initialization happens here)
    final localDataSource = CounterLocalDataSourceImpl();
    await localDataSource.initialize();

    // Register dependencies
    _registerDependencies(localDataSource);

    // Create Bloc instance
    getIt.registerFactory<CounterBloc>(
      () => CounterBloc(
        incrementCounter: getIt<IncrementCounter>(),
        decrementCounter: getIt<DecrementCounter>(),
      ),
    );
  }

  static void _registerDependencies(CounterLocalDataSource localDataSource) {
    // Register data sources
    getIt.registerFactory<CounterLocalDataSource>(
      () => localDataSource,
    );

    // Register repository implementation
    getIt.registerFactory<ICounterRepository>(
      () => CounterRepositoryImpl(
        localDataSource: getIt<CounterLocalDataSource>(),
      ),
    );

    // Register use cases
    getIt.registerFactory<IncrementCounter>(
      () => IncrementCounter(
        repository: getIt<ICounterRepository>(),
      ),
    );
    getIt.registerFactory<DecrementCounter>(
      () => DecrementCounter(
        repository: getIt<ICounterRepository>(),
      ),
    );
  }

  static Widget createCounterPage() {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<CounterBloc>(),
        ),
      ],
      child: const CounterPage(),
    );
  }
}
