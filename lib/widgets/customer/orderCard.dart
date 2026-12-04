import 'package:flutter/material.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderCard({
    super.key,
    required this.order,
  });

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
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${months[parsedDate.month - 1]} ${parsedDate.day}, ${parsedDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    final String status = order['status'] ?? '';
    final int progress = getOrderProgress(status);
    final bool isCancelled = status == 'REJECTED';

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
          if (isCancelled)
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
                formatDate(order['createdAt']?.toString()),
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