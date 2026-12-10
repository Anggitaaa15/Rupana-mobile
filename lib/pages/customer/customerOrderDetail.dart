
import 'package:flutter/material.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../service/api.dart';
import '../../widgets/customer/order_detail/orderProgressItem.dart';
import '../../widgets/customer/order_detail/detailSection.dart';
import '../../widgets/customer/order_detail/detailInfoRow.dart';
import '../../widgets/customer/order_detail/orderDetailImage.dart';
import '../../service/midtransService.dart';

class CustomerOrderDetail extends StatefulWidget {
  const CustomerOrderDetail({super.key});

  @override
  State<CustomerOrderDetail> createState() =>
      _CustomerOrderDetailState();
}

class _CustomerOrderDetailState extends State<CustomerOrderDetail> {
  bool isLoading = true;
  bool isConfirming = false;
  bool isPaying = false;
  String? errorMessage;

  Map<String, dynamic>? order;
  Map<String, dynamic>? detail;

  List<Map<String, dynamic>> progressList = [];
  List<Map<String, dynamic>> payments = [];

  Map<String, dynamic>? get latestPayment {
    return payments.isNotEmpty ? payments.first : null;
  }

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

  // LOAD ORDER DETAIL
  Future<void> loadOrderDetail(int orderId) async {
    try {
      final response = await ApiService.get('/orders/$orderId');

      final progressResponse =
          await ApiService.get('/order-progress/$orderId');

      final paymentResponse =
          await ApiService.get('/payment/$orderId');

      if (!mounted) return;

      final data = response['data'];

      setState(() {
        errorMessage = null;

        order = Map<String, dynamic>.from(data['orders']);

        final details = data['details'] as List;

        detail = details.isNotEmpty
            ? Map<String, dynamic>.from(details.first)
            : null;

        progressList =
            List<Map<String, dynamic>>.from(progressResponse['data']);

        payments = List<Map<String, dynamic>>.from(
          paymentResponse['data'],
        );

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

  // CONFIRM ORDER RECEIVED
  Future<void> confirmOrderReceived() async {
    final orderId = int.tryParse(order!['id'].toString());

    if (orderId == null) return;

    setState(() {
      isConfirming = true;
    });

    try {
      await ApiService.post(
        '/orders/$orderId/confirm-received',
        {},
      );

      if (!mounted) return;

      await loadOrderDetail(orderId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order successfully completed!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isConfirming = false;
        });
      }
    }
  }

  // SINKRONISASI STATUS PEMBAYARAN
  Future<bool> syncPaymentStatus(
    int orderId,
    String paymentType,
  ) async {
    final expectedStatus = paymentType == 'DP'
        ? ['DP_PAID', 'PAID']
        : ['PAID'];

    for (int attempt = 0; attempt < 5; attempt++) {
      try {
        // Meminta backend mengecek status pembayaran Midtrans
        await ApiService.post(
          '/payment/$orderId/sync',
          {},
        );
      } catch (e) {
        debugPrint('Payment Sync Error: $e');
      }

      if (!mounted) return false;

      // Mengambil ulang data order, progress, dan payment
      await loadOrderDetail(orderId);

      if (!mounted) return false;

      final currentStatus = order?['status']?.toString();

      // Pembayaran sudah berhasil dikonfirmasi
      if (expectedStatus.contains(currentStatus)) {
        return true;
      }

      // Menunggu sebelum mencoba sinkronisasi berikutnya
      if (attempt < 4) {
        await Future.delayed(
          const Duration(seconds: 2),
        );
      }
    }

    return false;
  }

  // CREATE PAYMENT
  Future<void> createPayment(String paymentType) async {
    final orderId = int.tryParse(order!['id'].toString());

    if (orderId == null) return;

    setState(() {
      isPaying = true;
    });

    try {
      // Membuat transaksi pembayaran di backend
      final response = await ApiService.post(
        '/payment/$orderId',
        {
          'paymentType': paymentType,
        },
      );

      final data = response['data'];
      final snapToken = data['snapToken']?.toString();

      if (snapToken == null || snapToken.isEmpty) {
        throw Exception('Snap token tidak ditemukan');
      }

      // Membuka halaman pembayaran Midtrans
      await MidtransService.startPayment(snapToken);

      if (!mounted) return;

      // Sinkronisasi dan refresh status setelah kembali dari Midtrans
      final isPaymentConfirmed = await syncPaymentStatus(
        orderId,
        paymentType,
      );

      if (!mounted) return;

      if (!isPaymentConfirmed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Pembayaran belum terkonfirmasi. '
              'Silakan periksa kembali beberapa saat lagi.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPaying = false;
        });
      }
    }
  }

  // SHOW PAYMENT OPTIONS
  Future<void> showPaymentOptions() async {
    final status = order!['status']?.toString();

    // Jika DP sudah dibayar, langsung membayar sisa tagihan
    if (status == 'DP_PAID') {
      await createPayment('REMAINING');
      return;
    }

    if (status != 'WAITING_PAYMENT') return;

    final paymentType = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Payment'),
        content: const Text(
          'Select the payment method you want to use.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'DP'),
            child: const Text('Pay DP (20%)'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'FULL'),
            child: const Text('Pay Full'),
          ),
        ],
      ),
    );

    if (paymentType != null && mounted) {
      await createPayment(paymentType);
    }
  }

  // FORMAT DATE
  String formatDate(String? value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value);

    if (date == null) return '-';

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

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  // FORMAT PRICE
  String formatPrice(dynamic value) {
    final price = int.tryParse(value?.toString() ?? '') ?? 0;

    final formatted = price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp$formatted';
  }

  // STATUS DESCRIPTION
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

  // ORDER PROGRESS
  Widget _buildOrderProgress() {
    final currentStatus = order!['status']?.toString() ?? '';

    if (currentStatus == 'REJECTED') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderProgressItem(
            title: 'Order Received',
            description: 'Your order has been received.',
            date: formatDate(order!['createdAt']?.toString()),
            status: 1,
            isLast: false,
          ),
          OrderProgressItem(
            title: 'Order Rejected',
            description: getStatusDescription('REJECTED'),
            date: '',
            status: 3,
            isLast: true,
          ),
        ],
      );
    }

    int activeIndex;

    switch (currentStatus) {
      case 'PENDING_REVIEW':
        activeIndex = 1;
        break;

      case 'WAITING_PAYMENT':
        activeIndex = 2;
        break;

      case 'DP_PAID':
      case 'PAID':
      case 'IN_PRODUCTION':
        activeIndex = 3;
        break;

      case 'READY_TO_SHIP':
        activeIndex = 4;
        break;

      case 'COMPLETED':
        activeIndex = 6;
        break;

      default:
        activeIndex = 0;
    }

    final milestones = [
      {
        'title': 'Order Received',
        'status': 'PENDING_REVIEW',
        'description':
            'Your order has been received and is under review.',
      },
      {
        'title': 'Order Approved',
        'status': 'WAITING_PAYMENT',
        'description': currentStatus == 'PENDING_REVIEW'
            ? getStatusDescription(currentStatus)
            : 'Your order has been approved by our admin.',
      },
      {
        'title': 'Payment Confirmed',
        'status': 'PAYMENT',
        'description': currentStatus == 'WAITING_PAYMENT'
            ? getStatusDescription(currentStatus)
            : 'Your payment has been successfully confirmed.',
      },
      {
        'title': 'In Production',
        'status': 'IN_PRODUCTION',
        'description':
            'Your furniture is currently being crafted.',
      },
      {
        'title': 'Ready for Delivery',
        'status': 'READY_TO_SHIP',
        'description':
            'Your furniture is ready to be delivered or picked up.',
      },
      {
        'title': 'Order Completed',
        'status': 'COMPLETED',
        'description':
            'Your order has been successfully completed.',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(milestones.length, (index) {
        final milestone = milestones[index];

        final isCompleted = index < activeIndex;
        final isActive = index == activeIndex && activeIndex < 6;

        final progress = _getMilestoneProgress(
          milestone['status']!,
        );

        String date = '';

        if (index == 0) {
          final orderDate = formatDate(
            order!['createdAt']?.toString(),
          );

          date = orderDate == '-' ? '' : orderDate;
        } else if (progress != null) {
          final progressDate = formatDate(
            progress['createdAt']?.toString(),
          );

          date = progressDate == '-' ? '' : progressDate;
        }

        String description = milestone['description']!;

        if (index == 3 && currentStatus == 'IN_PRODUCTION') {
          description = getStatusDescription(currentStatus);
        } else if (index == 4 &&
            currentStatus == 'READY_TO_SHIP') {
          description = getStatusDescription(currentStatus);
        } else if (index == 5 &&
            currentStatus == 'COMPLETED') {
          description = getStatusDescription(currentStatus);
        }

        return OrderProgressItem(
          title: milestone['title']!,
          description: description,
          date: date,
          status: isCompleted ? 1 : isActive ? 2 : 0,
          isLast: index == milestones.length - 1,
          imageUrl: progress?['imageUrl']?.toString(),
        );
      }),
    );
  }

  // GET MILESTONE PROGRESS
  Map<String, dynamic>? _getMilestoneProgress(String status) {
    if (status == 'PAYMENT' ||
        status == 'PENDING_REVIEW' ||
        status == 'WAITING_PAYMENT') {
      return null;
    }

    for (final progress in progressList) {
      if (progress['status']?.toString() == status) {
        return progress;
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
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

            // CONTENT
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

      // BOTTOM PAYMENT BUTTON
      bottomNavigationBar: !isLoading &&
              errorMessage == null &&
              order != null &&
              (order!['status'] == 'WAITING_PAYMENT' ||
                  order!['status'] == 'DP_PAID')
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isPaying
                        ? null
                        : showPaymentOptions,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isPaying
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            order!['status'] == 'DP_PAID'
                                ? 'Pay Remaining'
                                : 'Make Payment',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  // BUILD CONTENT
  Widget _buildContent() {
    final status = order!['status']?.toString() ?? '';

    final imageUrl =
        detail!['referenceImageUrl']?.toString() ??
            detail!['productImageUrl']?.toString();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PRODUCT INFORMATION
          Row(
            children: [
              OrderDetailImage(imageUrl: imageUrl),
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
          DetailSection(
            title: 'Order Progress',
            child: _buildOrderProgress(),
          ),

          // CONFIRM ORDER RECEIVED
          if (status == 'READY_TO_SHIP') ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isConfirming
                    ? null
                    : confirmOrderReceived,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: isConfirming
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Text(
                        'Confirm Order Received',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // ORDER INFORMATION
          DetailSection(
            title: 'Order Information',
            child: Column(
              children: [
                DetailInfoRow(
                  title: 'Order ID',
                  value: '#ORD-${order!['id']}',
                ),
                DetailInfoRow(
                  title: 'Order Date',
                  value: formatDate(order!['createdAt']?.toString()),
                ),
                DetailInfoRow(
                  title: 'Order Type',
                  value: detail!['orderType'] == 'CUSTOM'
                      ? 'Custom order'
                      : 'Catalog order',
                ),
                DetailInfoRow(
                  title: 'Order Status',
                  value: status.replaceAll('_', ' '),
                ),
                DetailInfoRow(
                  title: 'Estimated Days',
                  value: order!['estimatedDays'] == null
                      ? '-'
                      : '${order!['estimatedDays']} days',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // SPECIFICATIONS
          DetailSection(
            title: 'Specifications',
            child: Column(
              children: [
                DetailInfoRow(
                  title: 'Width',
                  value: '${detail!['width'] ?? '-'} cm',
                ),
                DetailInfoRow(
                  title: 'Height',
                  value: '${detail!['height'] ?? '-'} cm',
                ),
                DetailInfoRow(
                  title: 'Length',
                  value: '${detail!['length'] ?? '-'} cm',
                ),
                DetailInfoRow(
                  title: 'Material',
                  value: detail!['material'] ?? '-',
                ),
                DetailInfoRow(
                  title: 'Finishing',
                  value: detail!['finishing'] ?? '-',
                ),
                DetailInfoRow(
                  title: 'Color',
                  value: detail!['color'] ?? '-',
                ),
                DetailInfoRow(
                  title: 'Quantity',
                  value: '${detail!['quantity'] ?? 1}',
                ),
                DetailInfoRow(
                  title: 'Notes',
                  value: detail!['notes'] ?? '-',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // PAYMENT DETAILS
          DetailSection(
            title: 'Payment Details',
            child: Column(
              children: [
                DetailInfoRow(
                  title: 'Total Price',
                  value: formatPrice(order!['totalPrice']),
                ),
                DetailInfoRow(
                  title: 'Payment Type',
                  value: latestPayment?['paymentType'] ?? '-',
                ),
                DetailInfoRow(
                  title: 'Payment Amount',
                  value: latestPayment == null
                      ? '-'
                      : formatPrice(latestPayment!['amount']),
                ),
                DetailInfoRow(
                  title: 'Payment Status',
                  value: latestPayment?['status'] ?? '-',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // DELIVERY INFORMATION
          DetailSection(
            title: 'Delivery Information',
            child: Column(
              children: [
                DetailInfoRow(
                  title: 'Delivery Method',
                  value: order!['deliveryMethod'] == 'DELIVERY'
                      ? 'Delivery'
                      : 'Pickup',
                ),
                DetailInfoRow(
                  title: 'Address',
                  value: order!['shippingAddress'] ?? '-',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
