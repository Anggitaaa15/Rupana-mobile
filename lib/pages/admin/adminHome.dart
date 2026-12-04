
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

  @override
  void initState() {
    super.initState();
    loadOrders();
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
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Rupana',
                      style: AppTextStyles.logo.copyWith(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    const CircleAvatar(
                      radius: 17,
                      backgroundColor: Color(0xFFF0E8E3),
                      child: Icon(
                        Icons.person,
                        color: AppColors.primary,
                        size: 21,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Text(
                      'Hello, Admin!',
                      style: AppTextStyles.heading.copyWith(
                        fontSize: 20,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text('👋'),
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
                      AdminStatusCard(
                        title: 'Pending Review',
                        count: countOrders('PENDING_REVIEW'),
                        icon: Icons.access_time,
                      ),
                      const SizedBox(width: 10),
                      AdminStatusCard(
                        title: 'In Production',
                        count: countOrders('IN_PRODUCTION'),
                        icon: Icons.handyman,
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      AdminStatusCard(
                        title: 'Completed',
                        count: countOrders('COMPLETED'),
                        icon: Icons.check_circle_outline,
                      ),
                      const SizedBox(width: 10),
                      AdminStatusCard(
                        title: 'Ready to Ship',
                        count: countOrders('READY_TO_SHIP'),
                        icon: Icons.local_shipping,
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  Text(
                    'Orders Need Review',
                    style: AppTextStyles.subHeading.copyWith(
                      fontSize: 17,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 12),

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
                          // Navigasi ke detail pesanan ditambahkan
                          // setelah halaman Admin Order Detail dibuat.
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
