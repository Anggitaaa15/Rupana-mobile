
import 'package:flutter/material.dart';
import '../../../theme/appColors.dart';

class OrderDetailImage extends StatelessWidget {
  final String? imageUrl;

  const OrderDetailImage({
    super.key,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? Image.network(
              imageUrl!,
              width: 95,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _imagePlaceholder();
              },
            )
          : _imagePlaceholder(),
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
}
