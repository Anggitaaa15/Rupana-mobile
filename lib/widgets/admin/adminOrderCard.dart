import 'package:flutter/material.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class AdminOrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback? onTap;

  const AdminOrderCard({
    super.key,
    required this.order,
    this.onTap,
  });

  String formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return '-';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String getStatusLabel(String? status) {
    switch (status) {
      case 'PENDING_REVIEW':
        return 'Pending Review';
      case 'IN_PRODUCTION':
        return 'In Production';
      case 'COMPLETED':
        return 'Completed';
      case 'READY_TO_SHIP':
        return 'Ready to Ship';
      default:
        return status ?? '-';
    }
  }

  Color getStatusColor(String? status) {
    switch (status) {
      case 'PENDING_REVIEW':
        return const Color(0xFFFFE8B2);
      case 'IN_PRODUCTION':
        return const Color(0xFFD9ECFA);
      case 'COMPLETED':
        return const Color(0xFFDDF3DF);
      case 'READY_TO_SHIP':
        return const Color(0xFFFFF2C2);
      default:
        return AppColors.gray;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = order['status']?.toString();
    final orderType = order['orderType']?.toString();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.gray),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 17,
                  backgroundColor: Color(0xFFF0E8E3),
                  child: Icon(
                    Icons.person,
                    color: AppColors.primary,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Customer #${order['userId'] ?? '-'}',
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '#${order['id'] ?? '-'} • '
                        '${formatDate(order['createdAt'])}',
                        style: AppTextStyles.hint.copyWith(
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    getStatusLabel(status),
                    style: AppTextStyles.body.copyWith(
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        orderType == 'CATALOG'
                            ? 'Catalog Order'
                            : 'Custom Order',
                        style: AppTextStyles.hint.copyWith(
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        order['furnitureName']?.toString() ?? '-',
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'x${order['quantity'] ?? 0}',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 11,
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.primary,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
