
import 'package:flutter/material.dart';
import '../../../theme/appColors.dart';
import '../../../theme/appTextStyles.dart';

class OrderProgressItem extends StatelessWidget {
  final String title;
  final String description;
  final String date;
  final int status;
  final bool isLast;
  final String? imageUrl;

  const OrderProgressItem({
    super.key,
    required this.title,
    required this.description,
    required this.date,
    required this.status,
    this.isLast = false,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final circleColor = status == 1
        ? AppColors.secondary
        : status == 2
            ? AppColors.primary
            : status == 3
                ? Colors.red
                : AppColors.gray;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      : status == 3
                          ? const Icon(
                              Icons.close,
                              size: 13,
                              color: AppColors.white,
                            )
                          : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: status == 1
                          ? AppColors.secondary
                          : AppColors.gray,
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
                      color: status == 3
                          ? Colors.red
                          : AppColors.black,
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

                  if (date.isNotEmpty && date != '-') ...[
                    const SizedBox(height: 3),
                    Text(
                      date,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 10,
                        color: Colors.black54,
                      ),
                    ),
                  ],

                  if (imageUrl != null && imageUrl!.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        imageUrl!,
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
}
