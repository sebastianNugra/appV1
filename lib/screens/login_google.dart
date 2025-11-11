import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'pantalla_principal.dart';

class UserRegisGoogle extends StatelessWidget {
  const UserRegisGoogle({super.key});

  @override
  Widget build(BuildContext context) {
    final providers = [EmailAuthProvider()];

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SignInScreen(
          providers: providers,
          showAuthActionSwitch: true,
          headerBuilder: (context, constraints, _) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Inicia sesión\n o \nRegístrate con Google',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
            );
          },
          actions: [
            //Registro nuevo
            AuthStateChangeAction<UserCreated>((context, state) async {
              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                await user.sendEmailVerification();

                await showDialog(
                  context: context,
                  builder: (context) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    return AlertDialog(
                      title: Text(
                        'Verifica tu correo',
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      content: Text(
                        'Se ha enviado un correo de verificación.\n\n'
                        'Revisa tu bandeja de entrada o carpeta de spam antes de iniciar sesión.',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop(); // Cierra alerta
                            Navigator.of(context).pop(); // Regresa al SignIn
                          },
                          child: const Text(
                            'OK',
                            style: TextStyle(color: Colors.blue),
                          ),
                        ),
                      ],
                    );
                  },
                );

                await FirebaseAuth.instance.signOut();
              }
            }),

            //Usuario inicia sesión con Google o correo
            AuthStateChangeAction<SignedIn>((context, state) async {
              final user = FirebaseAuth.instance.currentUser;

              if (user != null && user.emailVerified) {
                // NO guardamos isProfileComplete aquí
                // Solo se guarda cuando completa el nombre en PantallaPrincipal

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const PantallaPrincipal()),
                );
              } else if (user != null && !user.emailVerified) {
                await FirebaseAuth.instance.signOut();

                showDialog(
                  context: context,
                  builder: (context) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    return AlertDialog(
                      title: Text(
                        'Email no verificado',
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      content: Text(
                        'Tu correo no ha sido verificado. '
                        'Por favor revisa tu bandeja de entrada o carpeta de spam.',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(
                            'OK',
                            style: TextStyle(color: Colors.blue),
                          ),
                        ),
                      ],
                    );
                  },
                );
              }
            }),
          ],
        ),
      ),
    );
  }
}
