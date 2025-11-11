import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Determine the current theme brightness
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Adaptive colors
    final bgColor = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF);
    final primaryColor = isDark ? Colors.deepPurpleAccent : Colors.deepPurple;
    final textColor = isDark ? Colors.white70 : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Inicio - Control Principal'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 80,
                color: primaryColor,
              ),
              const SizedBox(height: 20),
              Text(
                '¡Conexión Exitosa!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Ya estás en la pantalla principal de la aplicación. Aquí puedes empezar a controlar tus dispositivos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: textColor.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}