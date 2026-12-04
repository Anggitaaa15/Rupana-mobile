import 'package:flutter/material.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../service/api.dart';

class CustomerOrderDetail extends StatefulWidget {
  const CustomerOrderDetail({super.key});

  @override
  State<CustomerOrderDetail> createState() => _CustomerOrderDetailState();
}

class _CustomerOrderDetailState extends State<CustomerOrderDetail> {
  bool isLoading = true;
  String? errorMessage;

  Map<String, dynamic>? order;
  Map<String, dynamic>? detail;
  List<Map<String, dynamic>> progressList = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (order == null && isLoading) {
      final orderId = ModalRoute.of(context)?.settings.arguments;

      if (orderId is int) {
        loadOrderDetail(orderId);
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'ID pesanan tidak valid';
        });
      }
    }
  }

  Future<void> loadOrderDetail(int orderId) async {
    try {
      final response = await ApiService.get('/orders/$orderId');
      final progressResponse =
          await ApiService.get('/order-progress/$orderId');

      if (!mounted) return;

      final data = response['data'];

      setState(() {
        order = Map<String, dynamic>.from(data['orders']);

        final details = data['details'] as List;

        detail = details.isNotEmpty
            ? Map<String, dynamic>.from(details.first)
            : null;

        progressList =
            List<Map<String, dynamic>>.from(progressResponse['data']);

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String formatDate(String? value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value);
    if (date == null) return '-';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String formatPrice(dynamic value) {
    final price = int.tryParse(value?.toString() ?? '') ?? 0;
    final formatted = price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp$formatted';
  }

  String getStatusDescription(String status) {
    switch (status) {
      case 'PENDING_REVIEW':
        return 'Your order is waiting for admin review.';
      case 'REJECTED':
        return 'Your order has been rejected.';
      case 'WAITING_PAYMENT':
        return 'Your order has been approved and is waiting for payment.';
      case 'DP_PAID':
        return 'Your down payment has been confirmed.';
      case 'PAID':
        return 'Your payment has been confirmed.';
      case 'IN_PRODUCTION':
        return 'Your furniture is currently being crafted.';
      case 'READY_TO_SHIP':
        return 'Your furniture is ready for delivery or pickup.';
      case 'COMPLETED':
        return 'Your order has been completed.';
      default:
        return 'Order status: $status';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.gray,
                          width: 0.8,
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        size: 20,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Order Detail',
                        style: TextStyle(
                          fontFamily: 'Playfair Display',
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : errorMessage != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body,
                            ),
                          ),
                        )
                      : order == null || detail == null
                          ? Center(
                              child: Text(
                                'Order detail not found',
                                style: AppTextStyles.body,
                              ),
                            )
                          : _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final status = order!['status']?.toString() ?? '';
    final imageUrl = detail!['referenceImageUrl']?.toString();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PRODUCT INFORMATION
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 95,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _imagePlaceholder();
                        },
                      )
                    : _imagePlaceholder(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detail!['orderType'] == 'CUSTOM'
                          ? 'Custom Furniture'
                          : 'Catalog Furniture',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail!['furnitureName'] ?? 'Furniture',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatPrice(detail!['agreedPrice']),
                      style: AppTextStyles.body.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'x${detail!['quantity'] ?? 1}',
                style: AppTextStyles.body.copyWith(
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ORDER PROGRESS
          _buildSection(
            title: 'Order Progress',
            child: progressList.isEmpty
                ? Text(
                    'Progress has not been updated yet.',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(progressList.length, (index) {
                      final progress = progressList[index];
                      final progressStatus =
                          progress['status']?.toString() ?? '';
                      final description =
                          progress['description']?.toString() ?? '';

                      return _buildProgressItem(
                        title: progressStatus.replaceAll('_', ' '),
                        description: description.isNotEmpty
                            ? description
                            : getStatusDescription(progressStatus),
                        date: formatDate(
                          progress['createdAt']?.toString(),
                        ),
                        status: index == progressList.length - 1 ? 2 : 1,
                        isLast: index == progressList.length - 1,
                        imageUrl: progress['imageUrl']?.toString(),
                      );
                    }),
                  ),
          ),

          const SizedBox(height: 16),

          // ORDER INFORMATION
          _buildSection(
            title: 'Order Information',
            child: Column(
              children: [
                _buildInfoRow('Order ID', '#ORD-${order!['id']}'),
                _buildInfoRow(
                  'Order Date',
                  formatDate(order!['createdAt']),
                ),
                _buildInfoRow(
                  'Order Type',
                  detail!['orderType'] == 'CUSTOM'
                      ? 'Custom order'
                      : 'Catalog order',
                ),
                _buildInfoRow(
                  'Order Status',
                  status.replaceAll('_', ' '),
                ),
                _buildInfoRow(
                  'Estimated Days',
                  order!['estimatedDays'] == null
                      ? '-'
                      : '${order!['estimatedDays']} days',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // SPECIFICATIONS
          _buildSection(
            title: 'Specifications',
            child: Column(
              children: [
                _buildInfoRow('Width', '${detail!['width'] ?? '-'} cm'),
                _buildInfoRow('Height', '${detail!['height'] ?? '-'} cm'),
                _buildInfoRow('Length', '${detail!['length'] ?? '-'} cm'),
                _buildInfoRow('Material', detail!['material'] ?? '-'),
                _buildInfoRow('Finishing', detail!['finishing'] ?? '-'),
                _buildInfoRow('Color', detail!['color'] ?? '-'),
                _buildInfoRow('Quantity', '${detail!['quantity'] ?? 1}'),
                _buildInfoRow('Notes', detail!['notes'] ?? '-'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // PAYMENT DETAILS
          _buildSection(
            title: 'Payment Details',
            child: Column(
              children: [
                _buildInfoRow(
                  'Total Price',
                  formatPrice(order!['totalPrice']),
                ),
                _buildInfoRow(
                  'Payment Type',
                  '-',
                ),
                _buildInfoRow(
                  'Payment Status',
                  '-',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // DELIVERY INFORMATION
          _buildSection(
            title: 'Delivery Information',
            child: Column(
              children: [
                _buildInfoRow(
                  'Delivery Method',
                  order!['deliveryMethod'] == 'DELIVERY'
                      ? 'Delivery'
                      : 'Pickup',
                ),
                _buildInfoRow(
                  'Address',
                  order!['shippingAddress'] ?? '-',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 95,
      height: 90,
      color: const Color(0xFFF5EBDD),
      child: const Icon(
        Icons.chair,
        size: 35,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.gray,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.subHeading.copyWith(
              fontSize: 16,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildProgressItem({
    required String title,
    required String description,
    required String date,
    required int status,
    bool isLast = false,
    String? imageUrl,
  }) {
    Color circleColor;

    if (status == 1) {
      circleColor = AppColors.secondary;
    } else if (status == 2) {
      circleColor = AppColors.primary;
    } else {
      circleColor = AppColors.gray;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: circleColor,
                  ),
                  child: status == 1
                      ? const Icon(
                          Icons.check,
                          size: 13,
                          color: AppColors.white,
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: AppColors.gray,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 11,
                      height: 1.35,
                      color: AppColors.black,
                    ),
                  ),
                  if (date.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      date,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 10,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                  if (imageUrl != null && imageUrl.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        imageUrl,
                        width: 150,
                        height: 110,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.body.copyWith(
                fontSize: 12,
                color: AppColors.black,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.body.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}