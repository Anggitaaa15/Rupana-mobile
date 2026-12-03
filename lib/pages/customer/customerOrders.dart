import 'package:flutter/material.dart';
import 'package:rupana_mobile/pages/customer/customerNavigation.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class Customerorders extends StatefulWidget {
  const Customerorders({super.key});

  @override
  State<Customerorders> createState() => _CustomerordersState();
}

class _CustomerordersState extends State<Customerorders> {
  String selectedTab = 'All';

  final List<String> tabs = [
    'All',
    'Ongoing',
    'Completed',
    'Cancelled',
  ];

  final List<Map<String, dynamic>> orders = [
    {
      'name': 'Meja Belajar',
      'orderId': 'ORD-2026-001',
      'quantity': 'x1',
      'date': 'Dec 3, 2026',
      'status': 'Ongoing',
      'progress': 1,
    },
    {
      'name': 'Lounge Chair',
      'orderId': 'ORD-2026-002',
      'quantity': 'x1',
      'date': 'Dec 3, 2026',
      'status': 'Ongoing',
      'progress': 1,
    },
    {
      'name': 'Rak Buku',
      'orderId': 'ORD-2026-003',
      'quantity': 'x1',
      'date': 'Dec 2, 2026',
      'status': 'Completed',
      'progress': 2,
    },
    {
      'name': 'Sofa Minimalist',
      'orderId': 'ORD-2026-004',
      'quantity': 'x1',
      'date': 'Dec 1, 2026',
      'status': 'Cancelled',
      'progress': 0,
    },
  ];

  List<Map<String, dynamic>> get filteredOrders {
    if (selectedTab == 'All') {
      return orders;
    }

    return orders
        .where((order) => order['status'] == selectedTab)
        .toList();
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
              child: Image.network(
                'https://i.pravatar.cc/100?img=47',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const CircleAvatar(
                    radius: 20,
                    child: Icon(Icons.person, size: 20),
                  );
                },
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
            child: filteredOrders.isEmpty
                ? Center(
                    child: Text(
                      'No orders found',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15),
                        child: _buildOrderCard(order),
                      );
                    },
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
    final int progress = order['progress'];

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
                      order['name'],
                      style: AppTextStyles.body.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Order ID: ${order['orderId']}',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 11,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                order['quantity'],
                style: AppTextStyles.body.copyWith(
                  fontSize: 11,
                  color: AppColors.black,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // ORDER PROGRESS
          if (order['status'] == 'Cancelled')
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
                order['date'],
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
