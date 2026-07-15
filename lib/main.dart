// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、しりとり画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'app/shiritori_screen.dart';

void main() {
  runApp(const ShiritoriApp());
}

class ShiritoriApp extends StatelessWidget {
  const ShiritoriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'しりとり',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const ShiritoriScreen(),
    );
  }
}
