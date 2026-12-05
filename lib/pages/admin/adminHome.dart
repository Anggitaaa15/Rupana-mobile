
import 'package:flutter/material.dart';

import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../service/api.dart';
import '../../widgets/admin/adminStatusCard.dart';
import '../../widgets/admin/adminOrderCard.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  List<Map<String, dynamic>> orders = [];
  bool isLoading = true;
  String? errorMessage;
  String? profileImage;

  @override
  void initState() {
    super.initState();
    loadOrders();
    loadProfile();
  }

  Future<void> loadOrders() async {
    try {
      final response = await ApiService.get('/orders');
      final data = response['data'] as List;

      if (!mounted) return;

      setState(() {
        orders = data
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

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

  int countOrders(String status) {
    return orders.where((order) {
      return order['status'] == status;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final reviewOrders = orders.where((order) {
      return order['status'] == 'PENDING_REVIEW';
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadOrders,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(26, 16, 26, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  children: [
                    Text(
                      'Rupana',
                      style: AppTextStyles.logo.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    ClipOval(
                      child: profileImage != null &&
                              profileImage!.isNotEmpty
                          ? Image.network(
                              profileImage!,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Color(0xFFF0E8E3),
                                  child: Icon(
                                    Icons.person,
                                    color: AppColors.primary,
                                    size: 23,
                                  ),
                                );
                              },
                            )
                          : const CircleAvatar(
                              radius: 20,
                              backgroundColor: Color(0xFFF0E8E3),
                              child: Icon(
                                Icons.person,
                                color: AppColors.primary,
                                size: 23,
                              ),
                            ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Text(
                      'Hello, Admin!',
                      style: AppTextStyles.heading.copyWith(
                        fontSize: 23,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      '👋',
                      style: TextStyle(fontSize: 19),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                if (isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (errorMessage != null)
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Gagal memuat pesanan',
                          style: AppTextStyles.body,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                            });
                            loadOrders();
                          },
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: AdminStatusCard(
                          title: 'Pending Review',
                          count: countOrders('PENDING_REVIEW'),
                          icon: Icons.access_time,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AdminStatusCard(
                          title: 'In Production',
                          count: countOrders('IN_PRODUCTION'),
                          icon: Icons.handyman,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: AdminStatusCard(
                          title: 'Completed',
                          count: countOrders('COMPLETED'),
                          icon: Icons.check_circle_outline,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AdminStatusCard(
                          title: 'Ready to Ship',
                          count: countOrders('READY_TO_SHIP'),
                          icon: Icons.local_shipping,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Orders Need Review',
                    style: AppTextStyles.subHeading.copyWith(
                      fontSize: 20,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 14),

                  if (reviewOrders.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'Belum ada pesanan yang perlu diperiksa',
                          style: AppTextStyles.hint,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ...reviewOrders.map((order) {
                      return AdminOrderCard(
                        order: order,
                        onTap: () {
                          // Navigasi ke detail pesanan ditambahkan nanti.
                        },
                      );
                    }),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
