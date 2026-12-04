import 'package:flutter/material.dart';
import 'package:rupana_mobile/pages/customer/customerNavigation.dart';
import 'package:rupana_mobile/pages/customer/customerProductDetail.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../service/api.dart';

class Furniturecatalog extends StatefulWidget {
  const Furniturecatalog({super.key});

  @override
  State<Furniturecatalog> createState() => _FurniturecatalogState();
}

class _FurniturecatalogState extends State<Furniturecatalog> {
  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';

  bool isLoading = true;
  String? errorMessage;
  String? profileImage;

  List<Map<String, dynamic>> furnitureList = [];
  List<Map<String, dynamic>> categoryList = [];

  final List<String> categories = [
    'All',
    'Cupboards & Cabinets',
    'Table',
    'Chair & Sofa',
    'Bed',
    'Rack & Backdrop',
  ];

  @override
  void initState() {
    super.initState();
    loadFurniture();
    loadProfile();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadFurniture() async {
    try {
      final responses = await Future.wait([
        ApiService.get('/furniture'),
        ApiService.get('/category'),
      ]);

      if (!mounted) return;

      setState(() {
        furnitureList = List<Map<String, dynamic>>.from(
          responses[0]['data'],
        ).where((furniture) {
          return furniture['isAvailable'] == true;
        }).toList();

        categoryList = List<Map<String, dynamic>>.from(
          responses[1]['data'],
        );

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> loadProfile() async {
    try {
      final response = await ApiService.get('/profile');

      if (!mounted) return;

      setState(() {
        profileImage = response['data']['profileImage']?.toString();
      });
    } catch (e) {
      // Foto profil tidak tersedia.
    }
  }

  String getCategoryName(dynamic categoryId) {
    final category = categoryList.firstWhere(
      (item) => item['id'].toString() == categoryId.toString(),
      orElse: () => {},
    );

    final name = category['name']?.toString() ?? '';

    switch (name) {
      case 'Lemari & Kabinet':
        return 'Cupboards & Cabinets';
      case 'Meja':
        return 'Table';
      case 'Kursi & Sofa':
        return 'Chair & Sofa';
      case 'Tempat Tidur':
        return 'Bed';
      case 'Rak':
        return 'Rack & Backdrop';
      default:
        return name;
    }
  }

  String getCategoryImage(String category) {
    switch (category) {
      case 'Cupboards & Cabinets':
        return 'https://images.unsplash.com/photo-1595428774223-ef52624120d2?w=100';
      case 'Table':
        return 'https://images.unsplash.com/photo-1499933374294-4584851497cc?w=100';
      case 'Chair & Sofa':
        return 'https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?w=100';
      case 'Bed':
        return 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=100';
      case 'Rack & Backdrop':
        return 'https://images.unsplash.com/photo-1594620302200-9a762244a156?w=100';
      default:
        return '';
    }
  }

  String formatPrice(dynamic value) {
    final price = int.tryParse(value?.toString() ?? '') ?? 0;

    final formatted = price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp$formatted';
  }

  List<Map<String, dynamic>> get filteredFurniture {
    return furnitureList.where((furniture) {
      final categoryName = getCategoryName(furniture['categoryId']);

      final matchesCategory = selectedCategory == 'All' ||
          categoryName == selectedCategory;

      final matchesSearch = (furniture['name']?.toString() ?? '')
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
              child: profileImage != null && profileImage!.isNotEmpty
                  ? Image.network(
                      profileImage!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _profilePlaceholder();
                      },
                    )
                  : _profilePlaceholder(),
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
                        final isSelected = selectedCategory == category;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategory = category;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.accent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (category != 'All') ...[
                                  ClipOval(
                                    child: Image.network(
                                      getCategoryImage(category),
                                      width: 22,
                                      height: 22,
                                      fit: BoxFit.cover,
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) {
                                        return const Icon(
                                          Icons.chair,
                                          size: 18,
                                          color: AppColors.primary,
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  category,
                                  style: AppTextStyles.body.copyWith(
                                    fontSize: 10,
                                    color: isSelected
                                        ? AppColors.white
                                        : AppColors.black,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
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
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : errorMessage != null
                      ? Center(
                          child: Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body,
                          ),
                        )
                      : filteredFurniture.isEmpty
                          ? Center(
                              child: Text(
                                'No furniture found',
                                style: AppTextStyles.body,
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                0,
                                20,
                                15,
                              ),
                              itemCount: filteredFurniture.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: 12,
                                  ),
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

  // PROFILE PLACEHOLDER
  Widget _profilePlaceholder() {
    return Container(
      width: 40,
      height: 40,
      color: const Color(0xFFF5EBDD),
      child: const Icon(
        Icons.person,
        size: 22,
        color: AppColors.primary,
      ),
    );
  }

  // FURNITURE CARD
  Widget _buildFurnitureCard(Map<String, dynamic> furniture) {
    final imageUrl = furniture['imageUrl']?.toString() ?? '';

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
                    formatPrice(furniture['basePrice']),
                    style: AppTextStyles.body.copyWith(
                      fontSize: 10,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    furniture['name']?.toString() ?? 'Furniture',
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
                    furniture['description']?.toString() ?? '',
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
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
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
                          return _imagePlaceholder();
                        },
                      )
                    : _imagePlaceholder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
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
  }
}