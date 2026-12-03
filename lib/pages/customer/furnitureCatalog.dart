import 'package:flutter/material.dart';
import 'package:rupana_mobile/pages/customer/customerNavigation.dart';
import 'package:rupana_mobile/pages/customer/customerProductDetail.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class Furniturecatalog extends StatefulWidget {
  const Furniturecatalog({super.key});

  @override
  State<Furniturecatalog> createState() => _FurniturecatalogState();
}

class _FurniturecatalogState extends State<Furniturecatalog> {
  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Cupboards & Cabinets',
    'Table',
    'Chair & Sofa',
    'Bed',
    'Rack & Backdrop',
  ];

  final List<Map<String, String>> furnitureList = [
    {
      'price': 'Rp650.000',
      'name': 'sofa and shelf',
      'description': 'A cozy sofa with a built-in shelf for extra storage.',
      'category': 'Chair & Sofa',
      'image':
          'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600',
    },
    {
      'price': 'Rp850.000',
      'name': 'Lounge Chair',
      'description': 'A comfortable chair designed for relaxing moments.',
      'category': 'Chair & Sofa',
      'image':
          'https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?w=600',
    },
    {
      'price': 'Rp750.000',
      'name': 'Minimalist Table',
      'description': 'A simple table with a modern and elegant design.',
      'category': 'Table',
      'image':
          'https://images.unsplash.com/photo-1499933374294-4584851497cc?w=600',
    },
    {
      'price': 'Rp950.000',
      'name': 'Wooden Cabinet',
      'description': 'A simple cabinet with spacious storage.',
      'category': 'Cupboards & Cabinets',
      'image':
          'https://images.unsplash.com/photo-1595428774223-ef52624120d2?w=600',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, String>> get filteredFurniture {
    return furnitureList.where((furniture) {
      final matchesCategory = selectedCategory == 'All' ||
          furniture['category'] == selectedCategory;

      final matchesSearch = furniture['name']!
          .toLowerCase()
          .contains(searchController.text.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 65,
        titleSpacing: 20,
        title: Row(
          children: [
            Image.asset(
              'assets/rupana_logo_merah.png',
              height: 38,
              fit: BoxFit.contain,
            ),

            const SizedBox(width: 8),

            Text(
              'Rupana',
              style: AppTextStyles.logo.copyWith(
                color: AppColors.primary,
                fontSize: 25,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: ClipOval(
              child: Image.network(
                'https://i.pravatar.cc/100?img=47',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const CircleAvatar(
                    radius: 20,
                    child: Icon(Icons.person, size: 20),
                  );
                },
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // SEARCH BAR DAN CATEGORY FILTER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: Column(
                children: [
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: AppColors.gray,
                        width: 0.7,
                      ),
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Search furniture...',
                        hintStyle: AppTextStyles.body.copyWith(
                          fontSize: 12,
                          color: Colors.black38,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 20,
                          color: AppColors.black,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // CATEGORY FILTER
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final isSelected =
                            selectedCategory == category;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategory = category;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.accent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              category,
                              style: AppTextStyles.body.copyWith(
                                fontSize: 10,
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // FURNITURE LIST
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
                itemCount: filteredFurniture.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildFurnitureCard(
                      filteredFurniture[index],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: const CustomerNavigation(
        currentIndex: 1,
      ),
    );
  }

  // FURNITURE CARD
  Widget _buildFurnitureCard(Map<String, String> furniture) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CustomerProductDetail(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        height: 115,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: AppColors.gray,
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            // FURNITURE INFORMATION
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    furniture['price']!,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 10,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    furniture['name']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    furniture['description']!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 10,
                      height: 1.2,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // FURNITURE IMAGE
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.network(
                  furniture['image']!,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }

                    return const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFFF5EBDD),
                      child: const Center(
                        child: Icon(
                          Icons.chair,
                          color: AppColors.primary,
                          size: 30,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}