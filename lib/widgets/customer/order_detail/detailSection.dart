
import 'package:flutter/material.dart';
import '../../../theme/appColors.dart';
import '../../../theme/appTextStyles.dart';

class DetailSection extends StatelessWidget {
  final String title;
  final Widget child;

  const DetailSection({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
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
}
