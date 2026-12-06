import 'package:flutter/material.dart';
import '../../theme/appColors.dart';
import 'package:rupana_mobile/pages/craftsman/craftsmanHome.dart';
import 'package:rupana_mobile/pages/craftsman/craftsmanOrder.dart';
import 'package:rupana_mobile/pages/craftsman/craftsmanProfile.dart';

class CraftsmanNavigation extends StatefulWidget {
  const CraftsmanNavigation({super.key});

  @override
  State<CraftsmanNavigation> createState() =>
      _CraftsmanNavigationState();
}

class _CraftsmanNavigationState extends State<CraftsmanNavigation> {
  int currentIndex = 0;

  final List<Widget> pages = [
    CraftsmanHome(),
    CraftsmanOrder(),
    CraftsmanProfile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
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
            label: 'Order',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}