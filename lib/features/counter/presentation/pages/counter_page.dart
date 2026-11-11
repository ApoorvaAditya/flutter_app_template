import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/counter_bloc.dart';
import '../bloc/counter_events.dart';
import '../bloc/counter_states.dart';

/// UI page that displays and interacts with the counter.
/// Uses BLoC pattern for state management.
class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CounterBloc, CounterState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Counter Template'),
            centerTitle: true,
          ),
          body: Center(
            child: switch (state) {
              CounterLoaded() => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Current Value:', style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 20),
                  Text(
                    '${state.counter.currentValue.value}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          context.read<CounterBloc>().add(
                            const DecrementPressed(),
                          );
                        },
                        child: const Text('-'),
                      ),
                      const SizedBox(width: 20),
                      ElevatedButton(
                        onPressed: () {
                          context.read<CounterBloc>().add(
                            const IncrementPressed(),
                          );
                        },
                        child: const Text('+'),
                      ),
                    ],
                  ),
                ],
              ),
              CounterLoading() => const CircularProgressIndicator(),
              CounterError() => Center(
                child: Text(
                  state.errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
              CounterInitial() => const CircularProgressIndicator(),
            },
          ),
        );
      },
    );
  }
}
