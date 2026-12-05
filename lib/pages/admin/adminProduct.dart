import 'package:flutter/material.dart';
import '../../service/api.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../widgets/admin/adminProductCard.dart';
import '../../widgets/admin/adminProductCategoryChip.dart';
import 'addFurniture.dart' hide ApiService;

class AdminProduct extends StatefulWidget {
  const AdminProduct({super.key});

  @override
  State<AdminProduct> createState() => _AdminProductState();
}

class _AdminProductState extends State<AdminProduct> {
  final TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> categories = [];

  bool isLoading = true;
  String searchQuery = '';
  int? selectedCategoryId;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final productResponse = await ApiService.get('/furniture');
      final categoryResponse = await ApiService.get('/category');

      final productData = productResponse['data'];
      final categoryData = categoryResponse['data'];

      products = productData is List
          ? List<Map<String, dynamic>>.from(productData)
          : [];

      categories = categoryData is List
          ? List<Map<String, dynamic>>.from(categoryData)
          : [];
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  List<Map<String, dynamic>> get filteredProducts {
    return products.where((product) {
      final name = (product['name'] ?? '').toString().toLowerCase();
      final categoryName =
          (product['categoryName'] ?? '').toString().toLowerCase();

      final query = searchQuery.toLowerCase();

      final matchesSearch =
          name.contains(query) || categoryName.contains(query);

      final productCategoryId =
          int.tryParse(product['categoryId'].toString());

      final matchesCategory = selectedCategoryId == null ||
          productCategoryId == selectedCategoryId;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void showAddMenu() {
    showDialog(
      context: context,
      barrierColor: Colors.black26,
      builder: (dialogContext) {
        return Dialog(
          alignment: Alignment.topRight,
          insetPadding: const EdgeInsets.only(
            top: 65,
            right: 20,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: AppColors.primary),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.add,
                    color: AppColors.black,
                  ),
                  title: Text(
                    'Add Furniture',
                    style: AppTextStyles.body.copyWith(fontSize: 14),
                  ),
                  onTap: () {
                    Navigator.pop(dialogContext);
                    openAddFurniture();
                  },
                ),
                ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.add,
                    color: AppColors.black,
                  ),
                  title: Text(
                    'Add Category',
                    style: AppTextStyles.body.copyWith(fontSize: 14),
                  ),
                  onTap: () {
                    Navigator.pop(dialogContext);
                    showAddCategoryDialog();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ADD CATEGORY
  Future<void> showAddCategoryDialog() async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Add Category',
            style: AppTextStyles.subHeading,
          ),
          content: TextField(
            controller: controller,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              hintText: 'Enter category name',
              hintStyle: AppTextStyles.hint,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: AppTextStyles.body,
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
              ),
              onPressed: () async {
                final name = controller.text.trim();

                if (name.isEmpty) return;

                try {
                  await ApiService.postAuth('/category', {
                    'name': name,
                  });

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  await loadData();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Kategori berhasil ditambahkan'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              },
              child: const Text('Add Category'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  // CATEGORY MENU
  void showCategoryMenu(Map<String, dynamic> category) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.edit_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  'Edit Category',
                  style: AppTextStyles.body,
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showEditCategoryDialog(category);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                title: Text(
                  'Delete Category',
                  style: AppTextStyles.body.copyWith(
                    color: Colors.red,
                  ),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  deleteCategory(category);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // EDIT CATEGORY
  Future<void> showEditCategoryDialog(
    Map<String, dynamic> category,
  ) async {
    final id = category['id'];
    final controller = TextEditingController(
      text: category['name']?.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Edit Category',
            style: AppTextStyles.subHeading,
          ),
          content: TextField(
            controller: controller,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              hintText: 'Enter category name',
              hintStyle: AppTextStyles.hint,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: AppTextStyles.body,
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
              ),
              onPressed: () async {
                final name = controller.text.trim();

                if (name.isEmpty) return;

                try {
                  await ApiService.putAuth('/category/$id', {
                    'name': name,
                  });

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  await loadData();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Kategori berhasil diperbarui'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  // DELETE CATEGORY
  Future<void> deleteCategory(
    Map<String, dynamic> category,
  ) async {
    final id = category['id'];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Delete Category',
            style: AppTextStyles.subHeading,
          ),
          content: Text(
            'Are you sure you want to delete ${category['name']}?',
            style: AppTextStyles.body,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await ApiService.delete('/category/$id');

      if (!mounted) return;

      if (selectedCategoryId == int.tryParse(id.toString())) {
        selectedCategoryId = null;
      }

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kategori berhasil dihapus'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> openAddFurniture() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddFurniturePage(),
      ),
    );

    if (result == true) {
      await loadData();
    }
  }

  Future<void> openEditFurniture(
    Map<String, dynamic> product,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddFurniturePage(
          product: product,
        ),
      ),
    );

    if (result == true) {
      await loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.background,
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
            child: ElevatedButton.icon(
              onPressed: showAddMenu,
              icon: const Icon(Icons.add, size: 18),
              label: Text(
                'Add',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // SEARCH
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() => searchQuery = value);
                  },
                  style: AppTextStyles.body.copyWith(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Search furniture...',
                    hintStyle: AppTextStyles.hint.copyWith(fontSize: 12),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 20,
                      color: AppColors.black,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 11,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // CATEGORY FILTER
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  AdminProductCategoryChip(
                    label: 'All',
                    selected: selectedCategoryId == null,
                    onTap: () {
                      setState(() => selectedCategoryId = null);
                    },
                  ),
                  ...categories.map((category) {
                    final id = int.tryParse(category['id'].toString());

                    return AdminProductCategoryChip(
                      label: category['name'] ?? '',
                      selected: selectedCategoryId == id,
                      onTap: () {
                        setState(() => selectedCategoryId = id);
                      },
                      onLongPress: () {
                        showCategoryMenu(category);
                      },
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // PRODUCT LIST
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : filteredProducts.isEmpty
                      ? Center(
                          child: Text(
                            'No furniture found',
                            style: AppTextStyles.hint,
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              24,
                              2,
                              24,
                              20,
                            ),
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = filteredProducts[index];

                              return AdminProductCard(
                                product: product,
                                onEdit: () => openEditFurniture(product),
                                onDelete: () => deleteProduct(product),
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

  // DELETE FURNITURE
  Future<void> deleteProduct(
    Map<String, dynamic> product,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Delete Furniture',
            style: AppTextStyles.subHeading,
          ),
          content: Text(
            'Are you sure you want to delete ${product['name']}?',
            style: AppTextStyles.body,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await ApiService.delete('/furniture/${product['id']}');
      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Furniture berhasil dihapus'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }
}
