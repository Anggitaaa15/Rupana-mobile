
import 'package:flutter/material.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../service/api.dart';
import '../../widgets/admin/adminOrderCard.dart';

class AdminOrder extends StatefulWidget {
  const AdminOrder({super.key});

  @override
  State<AdminOrder> createState() => _AdminOrderState();
}

class _AdminOrderState extends State<AdminOrder> {
  List<Map<String, dynamic>> orders = [];

  bool isLoading = true;
  String? errorMessage;
  String? profileImage;

  String selectedTab = 'All';
  String selectedType = 'All';
  String searchQuery = '';

  final List<String> tabs = [
    'All',
    'Pending',
    'Ongoing',
    'Completed',
    'Cancelled',
  ];

  final List<String> orderTypes = [
    'All',
    'Custom',
    'Catalog',
  ];

  @override
  void initState() {
    super.initState();
    loadOrders();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final response = await ApiService.get('/profile');
      final data = response['data'];

      if (!mounted) return;

      setState(() {
        profileImage = data['profileImage'];
      });
    } catch (e) {
      debugPrint('Gagal memuat profil admin: $e');
    }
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

  bool matchesTab(String status) {
    switch (selectedTab) {
      case 'Pending':
        return [
          'PENDING_REVIEW',
          'WAITING_PAYMENT',
          'DP_PAID',
          'PAID',
        ].contains(status);

      case 'Ongoing':
        return [
          'IN_PRODUCTION',
          'READY_TO_SHIP',
        ].contains(status);

      case 'Completed':
        return status == 'COMPLETED';

      case 'Cancelled':
        return [
          'CANCELLED',
          'REJECTED',
        ].contains(status);

      default:
        return true;
    }
  }

  List<Map<String, dynamic>> get filteredOrders {
    return orders.where((order) {
      final status = order['status']?.toString() ?? '';
      final orderType = order['orderType']?.toString() ?? '';

      final furnitureName =
          order['furnitureName']?.toString().toLowerCase() ?? '';
      final orderId = order['id']?.toString() ?? '';
      final userId = order['userId']?.toString() ?? '';
      final customerName =
          order['customerName']?.toString().toLowerCase() ?? '';

      final keyword = searchQuery.toLowerCase();

      final matchesSearch = furnitureName.contains(keyword) ||
          orderId.contains(keyword) ||
          userId.contains(keyword) ||
          customerName.contains(keyword);

      final matchesType = selectedType == 'All' ||
          (selectedType == 'Custom' && orderType == 'CUSTOM') ||
          (selectedType == 'Catalog' && orderType == 'CATALOG');

      return matchesTab(status) && matchesType && matchesSearch;
    }).toList();
  }

  // TAB STATUS
  Widget buildTab(String tab) {
    final isSelected = selectedTab == tab;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = tab;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? AppColors.primary
                  : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          tab,
          style: AppTextStyles.heading.copyWith(
            fontSize: 15,
            color: isSelected
                ? AppColors.primary
                : AppColors.black,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // FILTER TYPE
  Widget buildTypeFilter(String type) {
    final isSelected = selectedType == type;

    return ChoiceChip(
      label: Text(type),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          selectedType = type;
        });
      },
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.accent,
      labelStyle: AppTextStyles.body.copyWith(
        color: isSelected ? AppColors.white : AppColors.black,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.accent,
        ),
      ),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedOrders = filteredOrders;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 16, 26, 0),
              child: Row(
                children: [
                  Text(
                    'Rupana',
                    style: AppTextStyles.logo.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: const Color(0xFFF0E8E3),
                    backgroundImage:
                        profileImage != null && profileImage!.isNotEmpty
                            ? NetworkImage(profileImage!)
                            : null,
                    child: profileImage == null || profileImage!.isEmpty
                        ? const Icon(
                            Icons.person,
                            color: AppColors.primary,
                            size: 23,
                          )
                        : null,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // TAB STATUS
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: tabs.map((tab) {
                  return buildTab(tab);
                }).toList(),
              ),
            ),

            const SizedBox(height: 18),

            // SEARCH BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search orders...',
                  hintStyle: AppTextStyles.hint.copyWith(
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.gray),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.gray),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // FILTER TYPE
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: orderTypes.map((type) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: buildTypeFilter(type),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            // ORDER LIST
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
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
                      : RefreshIndicator(
                          onRefresh: loadOrders,
                          child: displayedOrders.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    const SizedBox(height: 100),
                                    Center(
                                      child: Text(
                                        'Tidak ada pesanan',
                                        style: AppTextStyles.hint,
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    22,
                                    0,
                                    22,
                                    20,
                                  ),
                                  itemCount: displayedOrders.length,
                                  itemBuilder: (context, index) {
                                    final order = displayedOrders[index];

                                    return AdminOrderCard(
                                      order: order,
                                      onTap: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/admin-order-detail',
                                          arguments: order['id'],
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
