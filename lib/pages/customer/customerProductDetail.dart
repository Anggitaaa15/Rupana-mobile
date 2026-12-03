
import 'package:flutter/material.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class CustomerProductDetail extends StatelessWidget {
  const CustomerProductDetail({super.key});

  @override
  Widget build(BuildContext context) {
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
                        child: Image.network(
                          'https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?w=800',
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
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // PRODUCT NAME AND PRICE
                    Text(
                      'Chair & Sofa',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Lounge Chair',
                            style: AppTextStyles.heading.copyWith(
                              fontSize: 22,
                              color: AppColors.black,
                            ),
                          ),
                        ),
                        Text(
                          'Rp850.000',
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
                      'A comfortable wooden lounge chair with a soft upholstered cushion, designed to create a cozy space for relaxing.',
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

                    _buildSpecification('Width', '80 cm'),
                    _buildSpecification('Height', '90 cm'),
                    _buildSpecification('Length', '75 cm'),
                    _buildSpecification('Material', 'Solid Wood'),
                    _buildSpecification('Finishing', 'Natural Matte'),
                    _buildSpecification('Color', 'Olive Green & Brown'),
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
                    Navigator.pushNamed(context, '/customer-custom');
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
  Widget _buildSpecification(String title, String value) {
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
            value,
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
