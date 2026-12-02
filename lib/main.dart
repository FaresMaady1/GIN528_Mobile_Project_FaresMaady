import 'package:flutter/material.dart';

void main() {
  runApp(const PocketPantryApp());
}

/// The root widget of the app. It only sets the theme and the first screen.
class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: Scaffold(
        appBar: AppBar(title: const Text('PocketPantry')),
        body: const Center(child: Text('Your pantry is empty')),
      ),
    );
  }
}
