
import 'package:flutter/material.dart';
import '../../service/api.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class CraftsmanHome extends StatefulWidget {
  const CraftsmanHome({super.key});

  @override
  State<CraftsmanHome> createState() => _CraftsmanHomeState();
}

class _CraftsmanHomeState extends State<CraftsmanHome> {
  List<dynamic> orders = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  // Mengambil daftar pesanan Craftsman
  Future<void> fetchOrders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.getCraftsmanOrders();

      if (!mounted) return;

      setState(() {
        orders = response['data'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: fetchOrders,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, Craftsman!',
                style: AppTextStyles.heading,
              ),

              const SizedBox(height: 6),

              Text(
                'Manage your furniture production orders.',
                style: AppTextStyles.body,
              ),

              const SizedBox(height: 24),

              // RINGKASAN PESANAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Orders in Production',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      isLoading ? '-' : '${orders.length}',
                      style: AppTextStyles.heading.copyWith(
                        color: AppColors.white,
                        fontSize: 32,
                      ),
                    ),

                    Text(
                      'Furniture orders currently being processed',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Text(
                'Production Orders',
                style: AppTextStyles.subHeading,
              ),

              const SizedBox(height: 14),

              // LOADING
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                )

              // ERROR
              else if (errorMessage != null)
                Center(
                  child: Column(
                    children: [
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body,
                      ),

                      const SizedBox(height: 12),

                      ElevatedButton(
                        onPressed: fetchOrders,
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                )

              // EMPTY
              else if (orders.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 48,
                          color: AppColors.gray,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'No production orders yet',
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                )

              // ORDER LIST
              else
                ...orders.map((order) {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.gray,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order['furnitureName'] ?? 'Furniture Order',
                          style: AppTextStyles.subHeading.copyWith(
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Customer: ${order['customerName'] ?? '-'}',
                          style: AppTextStyles.body,
                        ),

                        const SizedBox(height: 4),

                        Text(
                          'Category: ${order['categoryName'] ?? '-'}',
                          style: AppTextStyles.body,
                        ),

                        const SizedBox(height: 4),

                        Text(
                          'Quantity: ${order['quantity'] ?? '-'}',
                          style: AppTextStyles.body,
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'IN PRODUCTION',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
