import 'package:app_pelu/screens/login_google.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'pantalla_principal.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  Future<void> _continueWithoutEmail(BuildContext context) async {
    // No guardamos todavía, solo navegamos
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PantallaPrincipal()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              CircleAvatar(
                radius: 40,
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.black
                    : Colors.white,
                child: Image.asset(
                  Theme.of(context).brightness == Brightness.dark
                      ? 'assets/images/aguila_dark.png'
                      : 'assets/images/aguila_light.png',
                  width: 60,
                ),
              ),
              const SizedBox(height: 30),
              Text(
                'Welcome to Peluchin Project',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Where fun meets learning...',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 40),
              Text(
                "Let's Get Started...",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),

              // Botón Google
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.black,
                  backgroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: Colors.black, width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const FaIcon(FontAwesomeIcons.google, color: Colors.red),
                label: Text(
                  'Continue with Google',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const UserRegisGoogle()),
                  );
                },
              ),
              const SizedBox(height: 15),

              // Botón sin correo
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black,
                  backgroundColor: const Color.fromARGB(255, 248, 248, 248),
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: Colors.black, width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  await _continueWithoutEmail(context);
                },
                child: Text(
                  'Continue without email',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
