
import 'package:flutter/material.dart';
import 'package:rupana_mobile/pages/customer/customerNavigation.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../service/api.dart';

class Customerorders extends StatefulWidget {
  const Customerorders({super.key});

  @override
  State<Customerorders> createState() => _CustomerordersState();
}

class _CustomerordersState extends State<Customerorders> {
  String selectedTab = 'All';

  bool isLoading = true;
  String? errorMessage;
  String? profileImage;

  final List<String> tabs = [
    'All',
    'Ongoing',
    'Completed',
    'Cancelled',
  ];

  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    loadOrders();
    loadProfile();
  }

  // MENGAMBIL DATA PESANAN
  Future<void> loadOrders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.get('/orders');

      if (!mounted) return;

      setState(() {
        orders = List<Map<String, dynamic>>.from(
          response['data'],
        );
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // MENGAMBIL FOTO PROFIL DARI BACKEND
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

  // MENGUBAH STATUS BACKEND MENJADI STATUS TAB
  String getOrderStatus(String status) {
    switch (status) {
      case 'COMPLETED':
        return 'Completed';

      case 'REJECTED':
        return 'Cancelled';

      default:
        return 'Ongoing';
    }
  }

  // MENGUBAH STATUS MENJADI PROGRESS
  int getOrderProgress(String status) {
    switch (status) {
      case 'IN_PRODUCTION':
      case 'READY_TO_SHIP':
        return 1;

      case 'COMPLETED':
        return 2;

      default:
        return 0;
    }
  }

  // FORMAT TANGGAL
  String formatDate(String? date) {
    if (date == null) return '-';

    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return '-';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[parsedDate.month - 1]} ${parsedDate.day}, ${parsedDate.year}';
  }

  List<Map<String, dynamic>> get filteredOrders {
    if (selectedTab == 'All') {
      return orders;
    }

    return orders.where((order) {
      return getOrderStatus(order['status'] ?? '') == selectedTab;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 65,
        titleSpacing: 20,
        title: Row(
          children: [
            Image.asset(
              'assets/rupana_logo_merah.png',
              height: 38,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Text(
              'Rupana',
              style: AppTextStyles.logo.copyWith(
                color: AppColors.primary,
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
                          child: Icon(Icons.person, size: 20),
                        );
                      },
                    )
                  : const CircleAvatar(
                      radius: 20,
                      child: Icon(Icons.person, size: 20),
                    ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          // ORDER TABS
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.gray,
                  width: 0.8,
                ),
              ),
            ),
            child: Row(
              children: tabs.map((tab) {
                final isSelected = selectedTab == tab;

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedTab = tab;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        tab,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.black,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // ORDER LIST
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  )
                : errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body.copyWith(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: loadOrders,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      )
                    : filteredOrders.isEmpty
                        ? Center(
                            child: Text(
                              'No orders found',
                              style: AppTextStyles.body.copyWith(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: loadOrders,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                18,
                                20,
                                20,
                              ),
                              itemCount: filteredOrders.length,
                              itemBuilder: (context, index) {
                                final order = filteredOrders[index];

                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: 15,
                                  ),
                                  child: _buildOrderCard(order),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: const CustomerNavigation(
        currentIndex: 2,
      ),
    );
  }

  // ORDER CARD
  Widget _buildOrderCard(Map<String, dynamic> order) {
    final String status = order['status'] ?? '';
    final String orderStatus = getOrderStatus(status);
    final int progress = getOrderProgress(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.gray,
          width: 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ORDER INFORMATION
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['furnitureName'] ?? 'Furniture',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Order ID: ORD-${order['id']}',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 11,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'x${order['quantity'] ?? 1}',
                style: AppTextStyles.body.copyWith(
                  fontSize: 11,
                  color: AppColors.black,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // ORDER PROGRESS
          if (orderStatus == 'Cancelled')
            Center(
              child: Text(
                'Order Cancelled',
                style: AppTextStyles.body.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            )
          else
            _buildProgress(progress),

          const SizedBox(height: 12),

          // VIEW DETAIL AND DATE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/customer-orders-detail',
                    arguments: order['id'],
                  );
                },
                child: Text(
                  'View Detail',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Text(
                formatDate(order['createdAt']),
                style: AppTextStyles.body.copyWith(
                  fontSize: 10,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // PROGRESS INDICATOR
  Widget _buildProgress(int currentProgress) {
    final List<String> labels = [
      'Received',
      'In Production',
      'Completed',
    ];

    final List<IconData> icons = [
      Icons.check,
      Icons.build,
      Icons.check,
    ];

    return Column(
      children: [
        Row(
          children: List.generate(5, (index) {
            if (index.isEven) {
              final step = index ~/ 2;
              final isCompleted = step <= currentProgress;

              return Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? AppColors.secondary
                      : AppColors.gray,
                ),
                child: Icon(
                  icons[step],
                  size: 12,
                  color: AppColors.white,
                ),
              );
            }

            final step = index ~/ 2;
            final isCompleted = step < currentProgress;

            return Expanded(
              child: Container(
                height: 1.5,
                color: isCompleted
                    ? AppColors.secondary
                    : AppColors.gray,
              ),
            );
          }),
        ),

        const SizedBox(height: 7),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(labels.length, (index) {
            return SizedBox(
              width: 75,
              child: Text(
                labels[index],
                textAlign: index == 0
                    ? TextAlign.left
                    : index == 2
                        ? TextAlign.right
                        : TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  fontSize: 9,
                  color: AppColors.black,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
