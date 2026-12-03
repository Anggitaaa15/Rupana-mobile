import 'package:flutter/material.dart';
import 'package:rupana_mobile/pages/customer/customFurniture.dart';
import 'package:rupana_mobile/pages/customer/customerHome.dart';
import 'package:rupana_mobile/pages/customer/customerNavigation.dart';
import 'package:rupana_mobile/pages/customer/customerOrders.dart';
import 'package:rupana_mobile/pages/customer/customerProfile.dart';
import 'package:rupana_mobile/pages/customer/furnitureCatalog.dart';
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
        
        '/customer-home': (context) => Customerhome(),
        '/customer-catalog': (context) => Furniturecatalog(),
        '/customer-orders': (context) => Customerorders(),
        '/customer-profile': (context) => Customerprofile(),
        '/customer-custom': (context) => Customfurniture(),
      },
    );
  }
}