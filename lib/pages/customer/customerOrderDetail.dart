
import 'package:flutter/material.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class CustomerOrderDetail extends StatelessWidget {
  const CustomerOrderDetail({super.key});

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
                    onTap: () {
                      Navigator.pop(context);
                    },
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PRODUCT INFORMATION
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            'https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?w=400',
                            width: 95,
                            height: 90,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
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
                            },
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chair & Sofa',
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),

                              const SizedBox(height: 3),

                              Text(
                                'Lounge Chair',
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.black,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                'Rp850.000',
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
                          'x1',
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
                      child: Column(
                        children: [
                          _buildProgressItem(
                            title: 'Order Received',
                            description:
                                'Your order has been received and is under review.',
                            date: '02 Dec 2026 - 09:00 AM',
                            status: 1,
                          ),

                          _buildProgressItem(
                            title: 'Order Approved',
                            description:
                                'Your order has been approved by our admin.',
                            date: '02 Dec 2026 - 11:30 AM',
                            status: 1,
                          ),

                          _buildProgressItem(
                            title: 'Payment Confirmed',
                            description:
                                'Your payment has been successfully confirmed.',
                            date: '02 Dec 2026 - 01:00 PM',
                            status: 1,
                          ),

                          _buildProgressItem(
                            title: 'In Production',
                            description:
                                'Your furniture is currently being crafted.',
                            date: '',
                            status: 2,
                          ),

                          _buildProgressItem(
                            title: 'Ready for Delivery',
                            description:
                                'Your furniture is ready to be delivered or picked up.',
                            date: '',
                            status: 0,
                          ),

                          _buildProgressItem(
                            title: 'Order Completed',
                            description:
                                'Your order has been successfully completed.',
                            date: '',
                            status: 0,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ORDER INFORMATION
                    _buildSection(
                      title: 'Order Information',
                      child: Column(
                        children: [
                          _buildInfoRow('Order ID', '#RPN001'),
                          _buildInfoRow('Order Date', 'Dec 03, 2026'),
                          _buildInfoRow('Order Type', 'Custom order'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // SPECIFICATIONS
                    _buildSection(
                      title: 'Specifications',
                      child: Column(
                        children: [
                          _buildInfoRow('Width', '80 cm'),
                          _buildInfoRow('Height', '90 cm'),
                          _buildInfoRow('Length', '75 cm'),
                          _buildInfoRow('Material', 'Solid Wood'),
                          _buildInfoRow('Finishing', 'Natural Matte'),
                          _buildInfoRow(
                            'Color',
                            'Olive Green & Brown',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // PAYMENT DETAILS
                    _buildSection(
                      title: 'Payment Details',
                      child: Column(
                        children: [
                          _buildInfoRow('Payment Type', 'DP'),
                          _buildInfoRow('Total Price', 'Rp850.000'),
                          _buildInfoRow('DP (20%)', 'Rp170.000'),
                          _buildInfoRow('Remaining', 'Rp680.000'),
                          _buildInfoRow('Payment Status', 'Pending'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // DELIVERY INFORMATION
                    _buildSection(
                      title: 'Delivery Information',
                      child: Column(
                        children: [
                          _buildInfoRow('Delivery Method', 'Delivery'),
                          _buildInfoRow(
                            'Address',
                            'Jl. Contoh No. 12, Jakarta',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SECTION CONTAINER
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

  // ORDER PROGRESS ITEM
  Widget _buildProgressItem({
    required String title,
    required String description,
    required String date,
    required int status,
    bool isLast = false,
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
          // TIMELINE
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

          // PROGRESS INFORMATION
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // INFORMATION ROW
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
