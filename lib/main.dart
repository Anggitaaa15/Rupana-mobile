
import 'package:flutter/material.dart';

// Admin
import 'package:rupana_mobile/pages/admin/adminNavigation.dart';
import 'package:rupana_mobile/pages/admin/adminOrderDetail.dart';

// Customer
import 'package:rupana_mobile/pages/customer/customFurniture.dart';
import 'package:rupana_mobile/pages/customer/customerHome.dart';
import 'package:rupana_mobile/pages/customer/customerOrderDetail.dart';
import 'package:rupana_mobile/pages/customer/customerOrders.dart';
import 'package:rupana_mobile/pages/customer/customerProductDetail.dart';
import 'package:rupana_mobile/pages/customer/customerProfile.dart';
import 'package:rupana_mobile/pages/customer/furnitureCatalog.dart';

// Craftsman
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
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => Splashscreen(),
        '/login': (context) => Login(),
        '/register': (context) => Register(),

        // Admin
        '/admin-home': (context) => const AdminNavigation(),
        '/admin-order-detail': (context) => AdminOrderDetail(),

        // Customer
        '/customer-home': (context) => Customerhome(),
        '/customer-catalog': (context) => Furniturecatalog(),
        '/customer-detail-product': (context) {
          final furniture = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>;

          return CustomerProductDetail(furniture: furniture);
        },
        '/customer-orders': (context) => Customerorders(),
        '/customer-orders-detail': (context) => CustomerOrderDetail(),
        '/customer-profile': (context) => Customerprofile(),
        '/customer-custom': (context) => Customfurniture(),

        // Craftsman
        '/craftsman-home': (context) => CraftsmanNavigation(),
      },
    );
  }
}
