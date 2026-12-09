import 'package:flutter/material.dart';

import 'screens/home_shell.dart';

class FruitsPartagesApp extends StatelessWidget {
  const FruitsPartagesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF4C7A34);
    return MaterialApp(
      title: 'Fruits Partagés',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
      ),
      home: const HomeShell(),
    );
  }
}
