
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

  String formatOrderId(dynamic value) {
    if (value == null) return '#RPN-000';

    final id = value.toString().padLeft(3, '0');
    return '#RPN-$id';
  }

  String formatTimeAgo(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return '-';

    final difference = DateTime.now().difference(date);

    if (difference.inDays >= 1) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    }

    if (difference.inHours >= 1) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    }

    if (difference.inMinutes >= 1) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    }

    return 'Just now';
  }

  String getStatusLabel(String? status) {
    switch (status) {
      case 'PENDING_REVIEW':
        return 'Pending review';
      case 'IN_PRODUCTION':
        return 'In Production';
      case 'COMPLETED':
        return 'Completed';
      case 'READY_TO_SHIP':
        return 'Ready to Ship';
      case 'WAITING_PAYMENT':
        return 'Waiting payment';
      case 'DP_PAID':
        return 'DP Paid';
      case 'PAID':
        return 'Paid';
      case 'REJECTED':
        return 'Rejected';
      default:
        return status ?? '-';
    }
  }

  Color getStatusColor(String? status) {
    switch (status) {
      case 'PENDING_REVIEW':
      case 'WAITING_PAYMENT':
        return const Color(0xFFFFE8B2);
      case 'IN_PRODUCTION':
        return const Color(0xFFD9ECFA);
      case 'COMPLETED':
      case 'DP_PAID':
      case 'PAID':
        return const Color(0xFFDDF3DF);
      case 'READY_TO_SHIP':
        return const Color(0xFFFFF2C2);
      case 'REJECTED':
        return const Color(0xFFFFDADA);
      default:
        return AppColors.gray;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = order['status']?.toString();
    final orderType = order['orderType']?.toString();

    final category = order['categoryName']?.toString() ??
        order['category']?.toString() ??
        '';

    final furnitureName =
        order['furnitureName']?.toString() ?? '-';

    final customerName =
        order['customerName']?.toString() ??
        order['user']?['name']?.toString() ??
        'Customer #${order['userId'] ?? '-'}';

    final profileImage =
        order['customerProfileImage']?.toString();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          border: Border.all(
            color: const Color(0xFFDCDCDC),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFF16B6D5),
                  backgroundImage: profileImage != null &&
                          profileImage.isNotEmpty
                      ? NetworkImage(profileImage)
                      : null,
                  child: profileImage == null ||
                          profileImage.isEmpty
                      ? const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 20,
                        )
                      : null,
                  onBackgroundImageError:
                      profileImage != null &&
                              profileImage.isNotEmpty
                          ? (exception, stackTrace) {}
                          : null,
                ),

                const SizedBox(width: 9),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '${formatOrderId(order['id'])} • '
                        '${formatTimeAgo(order['createdAt'])}',
                        style: AppTextStyles.hint.copyWith(
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 5),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(status),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    getStatusLabel(status),
                    style: AppTextStyles.body.copyWith(
                      fontSize: 8,
                    ),
                  ),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(
                height: 1,
                thickness: 0.6,
                color: Color(0xFFECECEC),
              ),
            ),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (category.isNotEmpty)
                        Text(
                          category,
                          style: AppTextStyles.hint.copyWith(
                            fontSize: 9,
                          ),
                        ),

                      Text(
                        furnitureName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      orderType == 'CATALOG'
                          ? 'Catalog Order'
                          : 'Custom Order',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),

                    Text(
                      'x${order['quantity'] ?? 0}',
                      style: AppTextStyles.hint.copyWith(
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
