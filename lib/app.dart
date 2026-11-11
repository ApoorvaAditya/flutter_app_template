import 'package:flutter/material.dart';
import 'bootstrap.dart';

/// Main application widget.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DDD Template',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: Bootstrap.createCounterPage(),
    );
  }
}
