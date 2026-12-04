import 'package:flutter/material.dart';
import 'package:rupana_mobile/pages/admin/adminHome.dart';
import 'package:rupana_mobile/pages/admin/adminNavigation.dart';
import 'package:rupana_mobile/pages/admin/adminOrder.dart';
import 'package:rupana_mobile/pages/admin/adminOrderDetail.dart';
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

        // Admin
        '/admin-home': (context) => const AdminNavigation(),
        '/admin-order-detail': (context) => AdminOrderDetail(),
      },
    );
  }
}