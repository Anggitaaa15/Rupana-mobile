import 'package:flutter/material.dart';
import 'package:rupana_mobile/pages/craftsman/craftsmanNavigation.dart';
import 'theme/appTheme.dart';
import 'pages/splashScreen.dart';
import 'pages/login.dart';
import 'pages/register.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rupana',

      // Global Theme
      theme: AppTheme.lightTheme,

      initialRoute: '/',
      routes: {
        '/': (context) => Splashscreen(),
        '/login': (context) => Login(),
        '/register': (context) => Register(),

        // Craftsman
        '/craftsman-home': (context) => CraftsmanNavigation(),
      },
    );
  }
}