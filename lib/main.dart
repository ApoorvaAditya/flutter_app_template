import 'package:flutter/material.dart';
import 'bootstrap.dart';
import 'app.dart';

void main() async {
  // Initialize the application
  await Bootstrap.init();
  
  // Run the app after initialization
  runApp(const App());
}
