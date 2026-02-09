import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <--- Faltava este import!
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'tela_inicio.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AutonomoDriveApp());
}

class AutonomoDriveApp extends StatelessWidget {
  const AutonomoDriveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Instrutor Autônomo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // Removemos todos os 'const' daqui de baixo para o erro sumir
      home: FirebaseAuth.instance.currentUser == null 
          ? LoginScreen() 
          : TelaInicio(),
    );
  }
}