import 'package:flutter/material.dart';
import 'screens/role_select.dart';

void main() {
  runApp(const MatzelHutApp());
}

class MatzelHutApp extends StatelessWidget {
  const MatzelHutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Matzel Hut',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
      home: const RoleSelectScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
