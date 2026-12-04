
import 'package:flutter/material.dart';
import 'package:rupana_mobile/pages/customer/customerNavigation.dart';
import 'package:rupana_mobile/service/api.dart';

import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../widgets/customer/orderCard.dart';
import '../../widgets/customer/headerButton.dart';
import '../../widgets/customer/furnitureCard.dart';

class Customerhome extends StatefulWidget {
  const Customerhome({super.key});

  @override
  State<Customerhome> createState() => _CustomerhomeState();
}

class _CustomerhomeState extends State<Customerhome> {
  final TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>> furnitureList = [];
  List<Map<String, dynamic>> orderList = [];

  bool isLoading = true;
  String? errorMessage;
  String? profileImage;

  @override
  void initState() {
    super.initState();
    loadHomeData();
    loadProfile();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Mengambil data furniture dan pesanan dari backend
  Future<void> loadHomeData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        ApiService.get('/furniture'),
        ApiService.get('/orders'),
      ]);

      if (!mounted) return;

      setState(() {
        furnitureList = List<Map<String, dynamic>>.from(
          results[0]['data'],
        );

        orderList = List<Map<String, dynamic>>.from(
          results[1]['data'],
        );

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // Navigasi ke halaman lain
  void navigateTo(String route) {
    Navigator.pushNamed(context, route);
  }

  // Mengambil pesanan yang tidak ditolak
  Map<String, dynamic>? get activeOrder {
    final orders = orderList.where(
      (order) => order['status'] != 'REJECTED',
    );

    return orders.isEmpty ? null : orders.first;
  }

  // Mengambil foto profil dari backend
  Future<void> loadProfile() async {
    try {
      final response = await ApiService.get('/profile');

      if (!mounted) return;

      setState(() {
        profileImage = response['data']['profileImage']?.toString();
      });
    } catch (e) {
      // Foto profil tidak tersedia.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 65,
        titleSpacing: 20,
        title: Row(
          children: [
            Image.asset(
              'assets/rupana_logo_putih.png',
              height: 38,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Text(
              'Rupana',
              style: AppTextStyles.logo.copyWith(
                color: AppColors.white,
                fontSize: 25,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: ClipOval(
              child: profileImage != null && profileImage!.isNotEmpty
                  ? Image.network(
                      profileImage!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person, color: Colors.grey),
                        );
                      },
                    )
                  : const CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, color: Colors.grey),
                    ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER BURGUNDY
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, Customer! 👋',
                      style: AppTextStyles.heading.copyWith(
                        color: AppColors.white,
                        fontSize: 22,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // SEARCH BAR
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextField(
                        controller: searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search furniture...',
                          prefixIcon: Icon(Icons.search, size: 21),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                        onSubmitted: (value) {
                          navigateTo('/customer-catalog');
                        },
                      ),
                    ),

                    const SizedBox(height: 14),

                    // CUSTOM AND CATALOG BUTTONS
                    Row(
                      children: [
                        Expanded(
                          child: HeaderButton(
                            icon: Icons.design_services,
                            label: 'Custom',
                            onTap: () => navigateTo('/customer-custom'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: HeaderButton(
                            icon: Icons.chair,
                            label: 'Catalog',
                            onTap: () => navigateTo('/customer-catalog'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Create your own furniture from scratch or '
                      'customize an existing design from our catalog.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // YOUR ORDER SECTION
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Order',
                          style: AppTextStyles.subHeading.copyWith(
                            color: AppColors.black,
                            fontSize: 20,
                          ),
                        ),

                        GestureDetector(
                          onTap: () {
                            navigateTo('/customer-orders');
                          },
                          child: Text(
                            'View All',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ORDER CARD
                    if (isLoading)
                      const Center(
                        child: CircularProgressIndicator(),
                      )
                    else if (errorMessage != null)
                      Center(
                        child: Column(
                          children: [
                            Text(
                              'Failed to load orders',
                              style: AppTextStyles.body,
                            ),
                            TextButton(
                              onPressed: loadHomeData,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      )
                    else if (activeOrder == null)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('You have no active orders yet.'),
                        ),
                      )
                    else
                      OrderCard(order: activeOrder!),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // OUR COLLECTION SECTION
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Our Collection',
                      style: AppTextStyles.subHeading.copyWith(
                        color: AppColors.black,
                        fontSize: 20,
                      ),
                    ),

                    const SizedBox(height: 14),

                    if (isLoading)
                      const Center(
                        child: CircularProgressIndicator(),
                      )
                    else if (errorMessage != null)
                      const Center(
                        child: Text('Failed to load furniture collection'),
                      )
                    else if (furnitureList.isEmpty)
                      const Center(
                        child: Text('No furniture available'),
                      )
                    else
                      ...furnitureList
                          .where(
                            (furniture) =>
                                furniture['isAvailable'] == true,
                          )
                          .map((furniture) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: FurnitureCard(
                            furniture: furniture,
                          ),
                        );
                      }),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: const CustomerNavigation(
        currentIndex: 0,
      ),
    );
  }
}
