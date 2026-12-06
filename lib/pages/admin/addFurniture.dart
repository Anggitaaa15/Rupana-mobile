
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../service/api.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class AddFurniturePage extends StatefulWidget {
  final Map<String, dynamic>? product;

  const AddFurniturePage({
    super.key,
    this.product,
  });

  @override
  State<AddFurniturePage> createState() => _AddFurniturePageState();
}

class _AddFurniturePageState extends State<AddFurniturePage> {
  final ImagePicker imagePicker = ImagePicker();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final widthController = TextEditingController(text: '0');
  final heightController = TextEditingController(text: '0');
  final lengthController = TextEditingController(text: '0');
  final colorController = TextEditingController();

  Uint8List? selectedImage;
  String? selectedImageName;

  List<dynamic> categories = [];

  String? selectedCategory;
  String? selectedMaterial;
  String? selectedFinishing;

  // Pilihan material furniture.
  final List<String> materialOptions = [
    'Solid Wood',
    'Plywood',
    'MDF',
    'Particle Board',
    'Stainless Steel',
    'Fabric',
    'Leather',
  ];

  // Pilihan finishing furniture.
  final List<String> finishingOptions = [
    'Natural Wood',
    'Duco',
    'HPL',
    'Melamine',
    'Veneer',
    'Powder Coating',
    'Glossy',
    'Matte',
  ];

  bool isLoading = false;
  bool isSaving = false;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    if (product != null) {
      nameController.text = product['name']?.toString() ?? '';
      priceController.text = product['basePrice']?.toString() ?? '';
      descriptionController.text =
          product['description']?.toString() ?? '';

      widthController.text = product['width']?.toString() ?? '0';
      heightController.text = product['height']?.toString() ?? '0';
      lengthController.text = product['length']?.toString() ?? '0';

      colorController.text = product['color']?.toString() ?? '';

      selectedCategory = product['categoryId']?.toString();

      selectedMaterial = materialOptions.contains(
        product['defaultMaterial']?.toString(),
      )
          ? product['defaultMaterial'].toString()
          : null;

      selectedFinishing = finishingOptions.contains(
        product['finishing']?.toString(),
      )
          ? product['finishing'].toString()
          : null;
          }

    fetchCategories();
  }

  // MENYESUAIKAN NILAI PRODUK DENGAN PILIHAN DROPDOWN.
  String? normalizeDropdownValue(
    dynamic value,
    List<String> options,
  ) {
    final productValue = value?.toString().trim();

    if (productValue == null || productValue.isEmpty) {
      return null;
    }

    for (final option in options) {
      if (option.toLowerCase() == productValue.toLowerCase()) {
        return option;
      }
    }

    // Jika nilai lama tidak tersedia, tambahkan agar tetap bisa ditampilkan.
    options.add(productValue);

    return productValue;
  }

  // MENGHINDARI ITEM DROPDOWN DUPLIKAT.
  List<String> getUniqueOptions(List<String> options) {
    final uniqueOptions = <String>[];
    final existingValues = <String>{};

    for (final option in options) {
      final normalized = option.trim().toLowerCase();

      if (normalized.isNotEmpty && existingValues.add(normalized)) {
        uniqueOptions.add(option);
      }
    }

    return uniqueOptions;
  }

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

  Future<void> fetchCategories() async {
    setState(() => isLoading = true);

    try {
      final response = await ApiService.get('/category');

      if (!mounted) return;

      if (response['success'] == true) {
        setState(() {
          categories = response['data'] ?? [];
        });
      }
    } catch (e) {
      debugPrint('Gagal mengambil kategori: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> pickImage() async {
    final XFile? image = await imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.rear,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();

    if (!mounted) return;

    final extension = image.name.split('.').last.toLowerCase();

    if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a JPEG, PNG, or WebP image'),
        ),
      );
      return;
    }

    setState(() {
      selectedImage = bytes;
      selectedImageName = image.name;
    });
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.hint.copyWith(
        fontSize: 11,
      ),
      filled: true,
      fillColor: AppColors.gray.withOpacity(0.12),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1,
        ),
      ),
    );
  }

  Widget buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        label,
        style: AppTextStyles.hint.copyWith(
          fontSize: 11,
        ),
      ),
    );
  }

  Widget buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: AppTextStyles.body.copyWith(
            fontSize: 12,
          ),
          decoration: inputDecoration(hint),
        ),
      ],
    );
  }

  Widget buildDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    final uniqueItems = getUniqueOptions(items);

    final validValue = value != null &&
            uniqueItems.where((item) => item == value).length == 1
        ? value
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildLabel(label),
        DropdownButtonFormField<String>(
          value: validValue,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.black,
            size: 22,
          ),
          decoration: inputDecoration(hint),
          style: AppTextStyles.body.copyWith(
            fontSize: 12,
          ),
          items: uniqueItems.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget buildCategoryDropdown() {
    final categoryTranslations = {
      'Lemari & Kabinet': 'Wardrobes & Cabinets',
      'Meja': 'Tables',
      'Kursi & Sofa': 'Chairs & Sofas',
      'Tempat Tidur': 'Beds',
      'Rak & Backdrop': 'Shelves & Backdrops',
    };

    final uniqueCategories = <dynamic>[];
    final existingIds = <String>{};

    for (final category in categories) {
      final id = category['id'].toString();

      if (existingIds.add(id)) {
        uniqueCategories.add(category);
      }
    }

    final categoryIds = uniqueCategories
        .map((category) => category['id'].toString())
        .toList();

    final validCategory = categoryIds.contains(selectedCategory)
        ? selectedCategory
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildLabel('Category'),
        DropdownButtonFormField<String>(
          value: validCategory,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.black,
            size: 22,
          ),
          decoration: inputDecoration('Select category'),
          style: AppTextStyles.body.copyWith(
            fontSize: 12,
          ),
          items: uniqueCategories.map<DropdownMenuItem<String>>((category) {
            final categoryName = category['name'].toString();

            return DropdownMenuItem<String>(
              value: category['id'].toString(),
              child: Text(
                categoryTranslations[categoryName] ?? categoryName,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => selectedCategory = value);
          },
        ),
      ],
    );
  }

  Widget buildImagePicker() {
    return GestureDetector(
      onTap: pickImage,
      child: Container(
        width: double.infinity,
        height: 270,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primary,
            width: 0.8,
          ),
        ),
        child: selectedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.memory(
                  selectedImage!,
                  width: double.infinity,
                  height: 270,
                  fit: BoxFit.cover,
                ),
              )
            : isEditing && widget.product?['imageUrl'] != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.network(
                      widget.product!['imageUrl'],
                      width: double.infinity,
                      height: 270,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const Center(
                          child: Icon(
                            Icons.chair_outlined,
                            size: 60,
                            color: AppColors.primary,
                          ),
                        );
                      },
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_photo_alternate,
                        color: AppColors.primary,
                        size: 60,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Upload Furniture Image',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Choose image',
                        style: AppTextStyles.hint.copyWith(
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget buildDimensionField({
    required String label,
    required TextEditingController controller,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildLabel(label),
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              fontSize: 11,
            ),
            decoration: inputDecoration('').copyWith(
              suffixText: 'cm',
              suffixStyle: AppTextStyles.hint.copyWith(
                fontSize: 10,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.subHeading.copyWith(
        fontSize: 14,
        color: AppColors.black,
      ),
    );
  }

  Future<void> addFurniture() async {
    if ((!isEditing && selectedImage == null) ||
        nameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        selectedCategory == null ||
        selectedMaterial == null ||
        selectedFinishing == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required fields'),
        ),
      );
      return;
    }

    final price = int.tryParse(priceController.text.trim());

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid furniture price'),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final fields = <String, String>{
        'categoryId': selectedCategory!,
        'name': nameController.text.trim(),
        'description': descriptionController.text.trim(),
        'basePrice': price.toString(),
        'defaultMaterial': selectedMaterial!,
        'finishing': selectedFinishing!,
        'width': widthController.text.trim(),
        'height': heightController.text.trim(),
        'length': lengthController.text.trim(),
        'color': colorController.text.trim(),
      };

      final response = isEditing
          ? await ApiService.putMultipart(
              '/furniture/${widget.product!['id']}',
              fields,
              imageBytes: selectedImage,
              fileName: selectedImageName,
            )
          : await ApiService.postMultipart(
              '/furniture',
              fields,
              selectedImage!,
              selectedImageName ?? 'furniture.jpg',
            );

      if (!mounted) return;

      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Furniture successfully updated'
                  : 'Furniture successfully added',
            ),
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message'] ??
                  (isEditing
                      ? 'Failed to update furniture'
                      : 'Failed to add furniture'),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              )
            : Column(
                children: [
                  // HEADER
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.close,
                            size: 23,
                            color: AppColors.black,
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              isEditing ? 'Edit Furniture' : 'Add Furniture',
                              style: AppTextStyles.subHeading.copyWith(
                                fontSize: 17,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 23),
                      ],
                    ),
                  ),

                  // FORM YANG BISA DI-SCROLL
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildImagePicker(),

                          const SizedBox(height: 18),

                          buildSectionTitle('Furniture Details'),

                          const SizedBox(height: 8),

                          buildTextField(
                            label: 'Furniture Name',
                            hint: 'Enter furniture name',
                            controller: nameController,
                          ),

                          const SizedBox(height: 9),

                          buildCategoryDropdown(),

                          const SizedBox(height: 9),

                          buildTextField(
                            label: 'Price',
                            hint: 'Enter furniture price',
                            controller: priceController,
                            keyboardType: TextInputType.number,
                          ),

                          const SizedBox(height: 9),

                          buildTextField(
                            label: 'Description',
                            hint: 'Describe the furniture...',
                            controller: descriptionController,
                            maxLines: 2,
                          ),

                          const SizedBox(height: 9),

                          buildDropdown(
                            label: 'Material',
                            hint: 'Select Material',
                            value: selectedMaterial,
                            items: materialOptions,
                            onChanged: (value) {
                              setState(() => selectedMaterial = value);
                            },
                          ),

                          const SizedBox(height: 9),

                          buildDropdown(
                            label: 'Finishing',
                            hint: 'Select Finishing',
                            value: selectedFinishing,
                            items: finishingOptions,
                            onChanged: (value) {
                              setState(() => selectedFinishing = value);
                            },
                          ),

                          const SizedBox(height: 9),

                          Row(
                            children: [
                              buildDimensionField(
                                label: 'Width (cm)',
                                controller: widthController,
                              ),
                              const SizedBox(width: 7),
                              buildDimensionField(
                                label: 'Height (cm)',
                                controller: heightController,
                              ),
                              const SizedBox(width: 7),
                              buildDimensionField(
                                label: 'Length (cm)',
                                controller: lengthController,
                              ),
                            ],
                          ),

                          const SizedBox(height: 9),

                          buildTextField(
                            label: 'Color',
                            hint: 'Enter Color',
                            controller: colorController,
                          ),

                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),

                  // BUTTON TETAP DI BAWAH LAYAR
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : addFurniture,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                isEditing ? 'Save Changes' : 'Add Furniture',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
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
}
