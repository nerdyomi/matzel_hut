import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/role_select.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
