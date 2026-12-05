
import 'package:flutter/material.dart';
import '../../theme/appColors.dart';

class CustomerNavigation extends StatelessWidget {
  final int currentIndex;

  const CustomerNavigation({
    super.key,
    required this.currentIndex,
  });

  final List<String> routes = const [
    '/customer-home',
    '/customer-catalog',
    '/customer-orders',
    '/customer-profile',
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
          icon: Icon(Icons.chair_outlined),
          activeIcon: Icon(Icons.chair),
          label: 'Catalog',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Orders',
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
