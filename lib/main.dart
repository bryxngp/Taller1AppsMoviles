import 'package:flutter/material.dart';
import 'package:app_11/screens/Bienvenida.dart';
import 'package:app_11/screens/Login.dart';
import 'package:app_11/screens/Catalogo.dart';
import 'package:app_11/screens/Registro.dart';
import 'package:app_11/screens/Reproductor.dart';


void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Up Stream',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF141414),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF9d4edd),
          surface: Color(0xFF1F1F1F),
        ),
      ),
      initialRoute: "/",
      routes: {
        '/': (context) => const Bienvenida(),
        '/login': (context) => const Login(),
        '/catalogo': (context) => const Catalogo(),
        '/registro': (context) => const Registro(),
        '/reproductor': (context) => const Reproductor(),
   
      },
    );
  }
}