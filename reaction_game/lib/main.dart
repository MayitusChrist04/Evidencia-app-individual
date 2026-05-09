import 'package:flutter/material.dart';
import 'game_page.dart';

void main() {
  runApp(const ReactionGameApp());
}

class ReactionGameApp extends StatelessWidget {
  const ReactionGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reaction Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF378ADD)),
        useMaterial3: true,
      ),
      home: const GamePage(),
    );
  }
}
