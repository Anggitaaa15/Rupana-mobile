
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../service/api.dart';

class AdminProduct extends StatefulWidget {
  const AdminProduct({super.key});

  @override
  State<AdminProduct> createState() => _AdminProductState();
}

class _AdminProductState extends State<AdminProduct> {
  static const Color burgundy = Color(0xFF5B0F1F);
  static const Color softYellow = Color(0xFFFADFAE);
  static const Color backgroundColor = Color(0xFFFAFAF8);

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
    setState(() => isLoading = true);

    try {
      final productResponse = await ApiService.get('/furniture');
      final categoryResponse = await ApiService.get('/category');

      products = List<Map<String, dynamic>>.from(
        productResponse['data'] ?? [],
      );

      categories = List<Map<String, dynamic>>.from(
        categoryResponse['data'] ?? [],
      );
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

      final matchesSearch = name.contains(searchQuery.toLowerCase()) ||
          categoryName.contains(searchQuery.toLowerCase());

      final matchesCategory = selectedCategoryId == null ||
          product['categoryId'] == selectedCategoryId;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  String formatPrice(dynamic price) {
    final value = int.tryParse(price.toString()) ?? 0;
    final formatted = value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp$formatted';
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
            side: const BorderSide(color: burgundy),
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
                  leading: const Icon(Icons.add, color: Colors.black),
                  title: const Text(
                    'Add Furniture',
                    style: TextStyle(fontSize: 14),
                  ),
                  onTap: () {
                    Navigator.pop(dialogContext);
                    openAddFurniture();
                  },
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.add, color: Colors.black),
                  title: const Text(
                    'Add Category',
                    style: TextStyle(fontSize: 14),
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

  Future<void> showAddCategoryDialog() async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Category'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Enter category name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: burgundy,
                foregroundColor: Colors.white,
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

  Future<void> openAddFurniture() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddFurniturePage(categories: categories),
      ),
    );

    if (result == true) {
      loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
              child: Row(
                children: [
                  Image.asset(
                    'assets/rupana_logo_merah.png',
                    height: 38,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: showAddMenu,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: burgundy,
                      foregroundColor: Colors.white,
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
                ],
              ),
            ),

            // Search
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() => searchQuery = value);
                  },
                  decoration: const InputDecoration(
                    hintText: 'Search furniture...',
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Category filter
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  categoryChip(
                    label: 'All',
                    selected: selectedCategoryId == null,
                    onTap: () {
                      setState(() => selectedCategoryId = null);
                    },
                  ),
                  ...categories.map((category) {
                    final id = int.tryParse(category['id'].toString());

                    return categoryChip(
                      label: category['name'] ?? '',
                      selected: selectedCategoryId == id,
                      onTap: () {
                        setState(() => selectedCategoryId = id);
                      },
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Product list
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: burgundy,
                      ),
                    )
                  : filteredProducts.isEmpty
                      ? const Center(
                          child: Text(
                            'No furniture found',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : RefreshIndicator(
                          color: burgundy,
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

                              return productCard(product);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget categoryChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 5),
        padding: const EdgeInsets.symmetric(horizontal: 15),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? burgundy : softYellow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : burgundy,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget productCard(Map<String, dynamic> product) {
    return Container(
      height: 105,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFBDBDBD)),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formatPrice(product['basePrice']),
                  style: const TextStyle(
                    color: burgundy,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product['name'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  product['description'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          SizedBox(
            width: 90,
            height: 75,
            child: product['imageUrl'] != null
                ? Image.network(
                    product['imageUrl'],
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.chair_outlined,
                        size: 45,
                        color: Colors.grey,
                      );
                    },
                  )
                : const Icon(
                    Icons.chair_outlined,
                    size: 45,
                    color: Colors.grey,
                  ),
          ),
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            iconSize: 19,
            onSelected: (value) {
              if (value == 'delete') {
                deleteProduct(product);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> deleteProduct(Map<String, dynamic> product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Furniture'),
          content: Text(
            'Are you sure you want to delete ${product['name']}?',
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
        const SnackBar(content: Text('Furniture berhasil dihapus')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }
}

// ======================================================
// ADD FURNITURE PAGE
// ======================================================

class AddFurniturePage extends StatefulWidget {
  final List<Map<String, dynamic>> categories;

  const AddFurniturePage({
    super.key,
    required this.categories,
  });

  @override
  State<AddFurniturePage> createState() => _AddFurniturePageState();
}

class _AddFurniturePageState extends State<AddFurniturePage> {
  static const Color burgundy = Color(0xFF5B0F1F);
  static const Color backgroundColor = Color(0xFFFAFAF8);

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final widthController = TextEditingController();
  final heightController = TextEditingController();
  final lengthController = TextEditingController();
  final colorController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  Uint8List? imageBytes;
  String? imageName;

  int? selectedCategoryId;
  String? selectedMaterial;
  String? selectedFinishing;

  bool isSubmitting = false;

  final List<String> materials = [
    'Kayu Jati',
    'Kayu Mahoni',
    'MDF',
    'Multipleks',
  ];

  final List<String> finishings = [
    'Natural',
    'Melamin',
    'Duco',
    'HPL',
  ];

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    descriptionController.dispose();
    widthController.dispose();
    heightController.dispose();
    lengthController.dispose();
    colorController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final pickedImage = await imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedImage == null) return;

    final bytes = await pickedImage.readAsBytes();

    if (!mounted) return;

    setState(() {
      imageBytes = bytes;
      imageName = pickedImage.name;
    });
  }

  Future<void> submitFurniture() async {
    if (!formKey.currentState!.validate()) return;

    if (imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto furniture wajib diunggah'),
        ),
      );
      return;
    }

    if (selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kategori wajib dipilih'),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final fields = <String, String>{
        'categoryId': selectedCategoryId.toString(),
        'name': nameController.text.trim(),
        'description': descriptionController.text.trim(),
        'basePrice': priceController.text.trim(),
      };

      if (selectedMaterial != null) {
        fields['defaultMaterial'] = selectedMaterial!;
      }

      if (selectedFinishing != null) {
        fields['finishing'] = selectedFinishing!;
      }

      if (colorController.text.trim().isNotEmpty) {
        fields['color'] = colorController.text.trim();
      }

      if (widthController.text.trim().isNotEmpty) {
        fields['width'] = widthController.text.trim();
      }

      if (heightController.text.trim().isNotEmpty) {
        fields['height'] = heightController.text.trim();
      }

      if (lengthController.text.trim().isNotEmpty) {
        fields['length'] = lengthController.text.trim();
      }

      await ApiService.postMultipart(
        '/furniture',
        fields,
        imageBytes!,
        imageName ?? 'furniture.jpg',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Furniture berhasil ditambahkan'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Form(
          key: formKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                    const Spacer(),
                    const Text(
                      'Add Furniture',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Playfair Display',
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 5, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Upload image
                      GestureDetector(
                        onTap: pickImage,
                        child: Container(
                          width: double.infinity,
                          height: 115,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: burgundy,
                              width: 0.8,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: imageBytes == null
                              ? const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate,
                                      size: 34,
                                      color: burgundy,
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      'Upload Furniture Image',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Choose image',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.memory(
                                    imageBytes!,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Furniture Details',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Playfair Display',
                        ),
                      ),

                      const SizedBox(height: 12),

                      formLabel('Furniture Name'),
                      textField(
                        controller: nameController,
                        hint: 'Enter furniture name',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama furniture wajib diisi';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      formLabel('Category'),
                      dropdownField<int>(
                        value: selectedCategoryId,
                        hint: 'Select category',
                        items: widget.categories.map((category) {
                          final id = int.tryParse(
                            category['id'].toString(),
                          );

                          return DropdownMenuItem<int>(
                            value: id,
                            child: Text(category['name'] ?? ''),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => selectedCategoryId = value);
                        },
                      ),

                      const SizedBox(height: 12),

                      formLabel('Price'),
                      textField(
                        controller: priceController,
                        hint: 'Enter furniture price',
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final price = int.tryParse(value ?? '');

                          if (price == null || price <= 0) {
                            return 'Harga harus lebih dari 0';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      formLabel('Description'),
                      textField(
                        controller: descriptionController,
                        hint: 'Describe the furniture...',
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Deskripsi wajib diisi';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      formLabel('Material'),
                      dropdownField<String>(
                        value: selectedMaterial,
                        hint: 'Select Material',
                        items: materials.map((material) {
                          return DropdownMenuItem(
                            value: material,
                            child: Text(material),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => selectedMaterial = value);
                        },
                      ),

                      const SizedBox(height: 12),

                      formLabel('Finishing'),
                      dropdownField<String>(
                        value: selectedFinishing,
                        hint: 'Select Finishing',
                        items: finishings.map((finishing) {
                          return DropdownMenuItem(
                            value: finishing,
                            child: Text(finishing),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => selectedFinishing = value);
                        },
                      ),

                      const SizedBox(height: 12),

                      // Dimensions
                      Row(
                        children: [
                          Expanded(
                            child: dimensionField(
                              'Width (cm)',
                              widthController,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: dimensionField(
                              'Height (cm)',
                              heightController,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: dimensionField(
                              'Length (cm)',
                              lengthController,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      formLabel('Color'),
                      textField(
                        controller: colorController,
                        hint: 'Enter Color',
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: isSubmitting ? null : submitFurniture,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: burgundy,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Add Furniture',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget formLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget textField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 11,
          color: Colors.grey,
        ),
        filled: true,
        fillColor: const Color(0xFFF4F4F4),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: burgundy),
        ),
        errorStyle: const TextStyle(fontSize: 10),
      ),
    );
  }

  Widget dropdownField<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down),
      style: const TextStyle(
        color: Colors.black,
        fontSize: 11,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF4F4F4),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 2,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: burgundy),
        ),
      ),
      hint: Text(
        hint,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.grey,
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  Widget dimensionField(
    String label,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 10),
          decoration: InputDecoration(
            hintText: '0 cm',
            hintStyle: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
            filled: true,
            fillColor: const Color(0xFFF4F4F4),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
