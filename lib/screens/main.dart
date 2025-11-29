// FILE: main.dart
import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'alumno_form.dart';
import 'map_screen.dart';
import 'historial_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // THEME BLANCO/NEGRO GLOBAL
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 14),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.black87,
          ),
        ),
      ),

      home: LoginScreen(),
      routes: {
        // Registro
        "/register": (_) => RegisterScreen(),

        // Alumno form: no hace falta extraer argumentos aquí
        // porque AlumnoForm ya lee ModalRoute dentro de su build.
        "/alumno_form": (_) => AlumnoForm(),

        // Mapa: extraemos userId de forma segura (fallback = 0)
        "/mapa": (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final int userId = (args is int) ? args : 0;
          return MapScreen(userId: userId);
        },

        // Historial: extraemos userId de forma segura (fallback = 0)
        "/historial": (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final int userId = (args is int) ? args : 0;
          return HistorialScreen(userId: userId);
        },
      },
    );
  }
}
