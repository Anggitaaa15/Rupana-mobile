import 'package:flutter/material.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class CustomerProductDetail extends StatelessWidget {
  final Map<String, dynamic> furniture;

  const CustomerProductDetail({
    super.key,
    required this.furniture,
  });

  String formatPrice(dynamic value) {
    final price = int.tryParse(value?.toString() ?? '') ?? 0;

    final formatted = price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp$formatted';
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = furniture['imageUrl']?.toString() ?? '';
    final productName = furniture['name']?.toString() ?? 'Furniture';
    final description = furniture['description']?.toString() ?? '';
    final price = formatPrice(furniture['basePrice']);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // BACK BUTTON
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.gray,
                            width: 0.8,
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          size: 21,
                          color: AppColors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // PRODUCT IMAGE
                    Container(
                      width: double.infinity,
                      height: 290,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F8F8),
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: AppColors.gray,
                          width: 0.8,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: imageUrl.isNotEmpty
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.chair,
                                      size: 85,
                                      color: AppColors.primary,
                                    ),
                                  );
                                },
                              )
                            : const Center(
                                child: Icon(
                                  Icons.chair,
                                  size: 85,
                                  color: AppColors.primary,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // PRODUCT CATEGORY
                    Text(
                      furniture['category']?['name']?.toString() ?? '',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // PRODUCT NAME AND PRICE
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            productName,
                            style: AppTextStyles.heading.copyWith(
                              fontSize: 22,
                              color: AppColors.black,
                            ),
                          ),
                        ),
                        Text(
                          price,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Divider(
                      color: AppColors.gray,
                      thickness: 0.9,
                    ),

                    const SizedBox(height: 12),

                    // DESCRIPTION
                    Text(
                      'Description',
                      style: AppTextStyles.subHeading.copyWith(
                        fontSize: 17,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      description.isNotEmpty ? description : '-',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        height: 1.5,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // SPECIFICATIONS
                    Text(
                      'Specifications',
                      style: AppTextStyles.subHeading.copyWith(
                        fontSize: 17,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _buildSpecification('Width', furniture['width']),
                    _buildSpecification('Height', furniture['height']),
                    _buildSpecification('Length', furniture['length']),
                    _buildSpecification('Material', furniture['material']),
                    _buildSpecification('Finishing', furniture['finishing']),
                    _buildSpecification('Color', furniture['color']),
                  ],
                ),
              ),
            ),

            // CUSTOM NOW BUTTON
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    debugPrint('PRODUCT IMAGE URL: ${furniture['imageUrl']}');
                    Navigator.pushNamed(
                      context,
                      '/customer-custom',
                      arguments: furniture,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: Text(
                    'Custom Now',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SPECIFICATION ITEM
  Widget _buildSpecification(String title, dynamic value) {
    final specification = value?.toString() ?? '';

    if (specification.isEmpty || specification == 'null') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              color: AppColors.black,
            ),
          ),
          Text(
            specification,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
