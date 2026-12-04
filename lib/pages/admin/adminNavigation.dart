import 'package:flutter/material.dart';
import '../../theme/appColors.dart';

class AdminNavigation extends StatelessWidget {
  final int currentIndex;

  const AdminNavigation({
    super.key,
    required this.currentIndex,
  });

  final List<String> routes = const [
    '/admin-home',
    '/admin-orders',
    '/admin-product',
    '/admin-profile',
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.chair_outlined),
          activeIcon: Icon(Icons.chair),
          label: 'Product',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
      onTap: (index) {
        if (index != currentIndex) {
          Navigator.pushReplacementNamed(
            context,
            routes[index],
          );
        }
      },
    );
  }
}
