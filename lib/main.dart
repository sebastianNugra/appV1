import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/firebase_options.dart';
import 'screens/login_page.dart';
import 'screens/menu_page.dart';
import 'screens/pantalla_principal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();
  final bool isProfileComplete = prefs.getBool('isProfileComplete') ?? false;
  final user = FirebaseAuth.instance.currentUser;

  Widget startPage;

  if (isProfileComplete) {
    // Ya completó el perfil con nombre, ir directo a MenuPage
    startPage = const MenuPage();
  } else if (user != null) {
    // Usuario autenticado en Firebase pero no completó el perfil
    startPage = const PantallaPrincipal(showBackButton: false);
  } else {
    // No autenticado y no completó perfil
    startPage = const LoginPage();
  }

  runApp(MyApp(startPage: startPage));
}

class MyApp extends StatelessWidget {
  final Widget startPage;
  const MyApp({super.key, required this.startPage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App Pelu',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system,
      home: startPage,
    );
  }
}