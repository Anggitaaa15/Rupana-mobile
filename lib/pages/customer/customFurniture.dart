
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rupana_mobile/widgets/customTextField.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../service/api.dart';

class Customfurniture extends StatefulWidget {
  const Customfurniture({super.key});

  @override
  State<Customfurniture> createState() => _CustomfurnitureState();
}

class _CustomfurnitureState extends State<Customfurniture> {
  final TextEditingController furnitureNameController =
      TextEditingController();
  final TextEditingController widthController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController lengthController = TextEditingController();
  final TextEditingController colorController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  XFile? selectedImage;
  Uint8List? selectedImageBytes;

  Map<String, dynamic>? product;
  String? productImageUrl;

  String? selectedMaterial;
  String? selectedFinishing;
  String paymentMethod = 'Delivery';

  List<Map<String, dynamic>> categories = [];
  int? selectedCategoryId;
  bool isLoadingCategories = false;
  bool isSubmitting = false;
  bool hasInitializedArguments = false;

  final List<String> materials = [
    'Solid Wood',
    'Plywood',
    'MDF',
    'Particle Board',
    'Stainless Steel',
    'Fabric',
    'Leather',
  ];

  final List<String> finishings = [
    'Natural Wood',
    'Duco',
    'HPL',
    'Melamine',
    'Veneer',
    'Powder Coating',
    'Glossy',
    'Matte',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (hasInitializedArguments) return;

    hasInitializedArguments = true;

    final arguments = ModalRoute.of(context)?.settings.arguments;

    if (arguments is Map<String, dynamic>) {
      product = arguments;
      productImageUrl = product!['imageUrl']?.toString();

      furnitureNameController.text =
          product!['name']?.toString() ?? '';

      widthController.text =
          product!['width']?.toString() ?? '';

      heightController.text =
          product!['height']?.toString() ?? '';

      lengthController.text =
          product!['length']?.toString() ?? '';

      colorController.text =
          product!['color']?.toString() ?? '';

      // Mengambil material dari data produk Catalog.
      final material = (
        product!['material'] ??
        product!['defaultMaterial']
      )?.toString().trim();

      selectedMaterial = materials.cast<String?>().firstWhere(
        (item) => item?.toLowerCase() == material?.toLowerCase(),
        orElse: () => null,
      );

      // Mengambil finishing dari data produk Catalog.
      final finishing = (
        product!['finishing'] ??
        product!['defaultFinishing']
      )?.toString().trim();

      selectedFinishing = finishings.cast<String?>().firstWhere(
        (item) => item?.toLowerCase() == finishing?.toLowerCase(),
        orElse: () => null,
      );
    }

    loadCategories();
  }

  Future<void> loadCategories() async {
    if (mounted) {
      setState(() {
        isLoadingCategories = true;
      });
    }

    try {
      final response = await ApiService.get('/category');

      final loadedCategories = List<Map<String, dynamic>>.from(
        response['data'],
      );

      int? categoryId;

      if (product != null) {
        // Prioritaskan categoryId dari produk.
        final productCategoryId = int.tryParse(
          product!['categoryId']?.toString() ?? '',
        );

        if (productCategoryId != null) {
          final matchedCategory = loadedCategories.where(
            (category) =>
                int.tryParse(category['id'].toString()) ==
                productCategoryId,
          );

          if (matchedCategory.isNotEmpty) {
            categoryId = productCategoryId;
          }
        }

        // Jika categoryId tidak tersedia, cocokkan berdasarkan nama.
        if (categoryId == null) {
          final productCategory = product!['category'];

          String? categoryName;

          if (productCategory is Map) {
            categoryName =
                productCategory['name']?.toString().trim().toLowerCase();
          } else if (productCategory is String) {
            categoryName = productCategory.trim().toLowerCase();
          }

          // Alternatif jika nama kategori dikirim langsung.
          categoryName ??=
              product!['categoryName']?.toString().trim().toLowerCase();

          if (categoryName != null) {
            for (final category in loadedCategories) {
              final loadedCategoryName =
                  category['name']?.toString().trim().toLowerCase();

              if (loadedCategoryName == categoryName) {
                categoryId = int.tryParse(
                  category['id'].toString(),
                );
                break;
              }
            }
          }
        }
      }

      if (!mounted) return;

      setState(() {
        categories = loadedCategories;
        selectedCategoryId = categoryId;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoadingCategories = false;
        });
      }
    }
  }

  // PILIH GAMBAR REFERENSI
  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();

      setState(() {
        selectedImage = image;
        selectedImageBytes = bytes;
      });
    }
  }

  // HAPUS GAMBAR REFERENSI
  void removeImage() {
    setState(() {
      selectedImage = null;
      selectedImageBytes = null;
    });
  }

  @override
  void dispose() {
    furnitureNameController.dispose();
    widthController.dispose();
    heightController.dispose();
    lengthController.dispose();
    colorController.dispose();
    quantityController.dispose();
    notesController.dispose();
    addressController.dispose();
    super.dispose();
  }

  bool validateForm() {
    // Foto referensi wajib hanya untuk Custom Order biasa.
    if (product == null && selectedImage == null) {
      showMessage('Silakan upload foto furniture');
      return false;
    }

    if (furnitureNameController.text.trim().isEmpty) {
      showMessage('Nama furniture harus diisi');
      return false;
    }

    if (selectedCategoryId == null) {
      showMessage('Silakan pilih kategori');
      return false;
    }

    if (selectedMaterial == null) {
      showMessage('Silakan pilih material');
      return false;
    }

    if (selectedFinishing == null) {
      showMessage('Silakan pilih finishing');
      return false;
    }

    if (widthController.text.trim().isEmpty ||
        heightController.text.trim().isEmpty ||
        lengthController.text.trim().isEmpty) {
      showMessage('Ukuran furniture harus diisi');
      return false;
    }

    if (colorController.text.trim().isEmpty) {
      showMessage('Warna furniture harus diisi');
      return false;
    }

    if (quantityController.text.trim().isEmpty ||
        int.tryParse(quantityController.text.trim()) == null ||
        int.parse(quantityController.text.trim()) <= 0) {
      showMessage('Jumlah harus berupa angka lebih dari 0');
      return false;
    }

    if (paymentMethod == 'Delivery' &&
        addressController.text.trim().isEmpty) {
      showMessage('Alamat pengiriman harus diisi');
      return false;
    }

    return true;
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submitOrder() async {
    if (!validateForm()) return;

    setState(() {
      isSubmitting = true;
    });

    final fields = <String, String>{
      'orderType': product != null ? 'CATALOG' : 'CUSTOM',
      'furnitureName': furnitureNameController.text.trim(),
      'material': selectedMaterial!,
      'finishing': selectedFinishing!,
      'width': widthController.text.trim(),
      'height': heightController.text.trim(),
      'length': lengthController.text.trim(),
      'color': colorController.text.trim(),
      'quantity': quantityController.text.trim(),
      'deliveryMethod':
          paymentMethod == 'Delivery' ? 'DELIVERY' : 'PICKUP',
      'notes': notesController.text.trim(),
    };

    // Kategori hanya dikirim untuk pesanan Custom.
    if (product == null) {
      fields['categoryId'] = selectedCategoryId.toString();
    }

    if (product != null && product!['id'] != null) {
      fields['productId'] = product!['id'].toString();
    }

    if (paymentMethod == 'Delivery') {
      fields['shippingAddress'] = addressController.text.trim();
    }

    try {
      await ApiService.postMultipart(
        '/orders',
        fields,
        selectedImage,
      );

      if (!mounted) return;

      showMessage('Pesanan berhasil dikirim');
      Navigator.pushNamed(context, '/customer-orders');
    } catch (e) {
      if (!mounted) return;

      showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.close,
                            size: 20,
                            color: AppColors.black,
                          ),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Custom Furniture',
                              style: TextStyle(
                                fontFamily: 'Playfair Display',
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // SELECTED CATALOG PRODUCT
                    if (productImageUrl != null &&
                        productImageUrl!.isNotEmpty) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          productImageUrl!,
                          width: double.infinity,
                          height: 270,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // UPLOAD REFERENCE PHOTO
                    // Hanya muncul jika bukan dari Catalog.
                    if (product == null) ...[
                      GestureDetector(
                        onTap: pickImage,
                        child: Container(
                          width: double.infinity,
                          height: 270,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFAFA),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.5),
                              width: 0.8,
                            ),
                          ),
                          child: selectedImageBytes == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.add_photo_alternate,
                                      color: AppColors.primary,
                                      size: 50,
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Upload Reference Photo',
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'JPG, PNG, WEBP',
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.memory(
                                        selectedImageBytes!,
                                        fit: BoxFit.cover,
                                      ),
                                      Positioned(
                                        top: 5,
                                        right: 5,
                                        child: GestureDetector(
                                          onTap: removeImage,
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              size: 18,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],

                    // FURNITURE DETAILS
                    Text(
                      'Furniture Details',
                      style: AppTextStyles.subHeading.copyWith(
                        fontSize: 16,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _buildLabel('Furniture Name'),
                    CustomTextField(
                      hintText: 'Enter furniture name',
                      controller: furnitureNameController,
                    ),

                    const SizedBox(height: 9),

                    _buildLabel('Category'),
                    DropdownButtonFormField<int>(
                      value: selectedCategoryId,
                      isExpanded: true,
                      hint: Text(
                        isLoadingCategories
                            ? 'Loading Category...'
                            : 'Select Category',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 9,
                          color: Colors.black38,
                        ),
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.black,
                        size: 19,
                      ),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 10,
                        ),
                      ),
                      items: categories.map((category) {
                        final categoryName = category['name'].toString();

                        final Map<String, String> categoryTranslations = {
                          'Lemari & Kabinet': 'Wardrobes & Cabinets',
                          'Meja': 'Tables',
                          'Kursi & Sofa': 'Chairs & Sofas',
                          'Tempat Tidur': 'Beds',
                          'Rak & Backdrop': 'Shelves & Backdrops',
                        };

                        return DropdownMenuItem<int>(
                          value: int.tryParse(category['id'].toString()),
                          child: Text(
                            categoryTranslations[categoryName] ??
                                categoryName,
                            style: AppTextStyles.body.copyWith(
                              fontSize: 10,
                              color: AppColors.black,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategoryId = value;
                        });
                      },
                    ),

                    const SizedBox(height: 9),

                    _buildLabel('Material'),
                    _buildDropdown(
                      hint: 'Select Material',
                      value: selectedMaterial,
                      items: materials,
                      onChanged: (value) {
                        setState(() {
                          selectedMaterial = value;
                        });
                      },
                    ),

                    const SizedBox(height: 9),

                    _buildLabel('Finishing'),
                    _buildDropdown(
                      hint: 'Select Finishing',
                      value: selectedFinishing,
                      items: finishings,
                      onChanged: (value) {
                        setState(() {
                          selectedFinishing = value;
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    // DIMENSIONS
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Width (cm)'),
                              CustomTextField(
                                hintText: '0 cm',
                                controller: widthController,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Height (cm)'),
                              CustomTextField(
                                hintText: '0 cm',
                                controller: heightController,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Length (cm)'),
                              CustomTextField(
                                hintText: '0 cm',
                                controller: lengthController,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 9),

                    // COLOR
                    _buildLabel('Color'),
                    CustomTextField(
                      hintText: 'Enter Color',
                      controller: colorController,
                    ),

                    const SizedBox(height: 9),

                    // QUANTITY
                    _buildLabel('Quantity'),
                    CustomTextField(
                      hintText: 'Enter Quantity',
                      controller: quantityController,
                    ),

                    const SizedBox(height: 9),

                    // NOTES
                    _buildLabel('Notes'),
                    TextField(
                      controller: notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Describing additional details (optional)',
                      ),
                    ),

                    const SizedBox(height: 14),

                    // DELIVERY METHOD
                    Text(
                      'Delivery Method',
                      style: AppTextStyles.subHeading.copyWith(
                        fontSize: 13,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Row(
                      children: [
                        _buildPaymentOption('Delivery'),
                        const SizedBox(width: 22),
                        _buildPaymentOption('Pickup'),
                      ],
                    ),

                    if (paymentMethod == 'Delivery') ...[
                      const SizedBox(height: 12),

                      _buildLabel('Shipping Address'),
                      TextField(
                        controller: addressController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Enter your delivery address',
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // PLACE ORDER
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: SizedBox(
                width: double.infinity,
                height: 43,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : submitOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor:
                        AppColors.primary.withValues(alpha: 0.6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : Text(
                          'Place Order',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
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

  // LABEL
  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        label,
        style: AppTextStyles.body.copyWith(
          fontSize: 9,
          color: Colors.black54,
        ),
      ),
    );
  }

  // DROPDOWN
  Widget _buildDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: AppColors.black,
        size: 19,
      ),
      style: AppTextStyles.body.copyWith(
        fontSize: 10,
        color: AppColors.black,
      ),
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 10,
        ),
      ),
      hint: Text(
        hint,
        style: AppTextStyles.body.copyWith(
          fontSize: 9,
          color: Colors.black38,
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  // PAYMENT OPTION
  Widget _buildPaymentOption(String value) {
    return GestureDetector(
      onTap: () {
        setState(() {
          paymentMethod = value;
        });
      },
      child: Row(
        children: [
          Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.black,
                width: 1,
              ),
            ),
            child: paymentMethod == value
                ? Center(
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 7),
          Text(
            value,
            style: AppTextStyles.body.copyWith(
              fontSize: 10,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }
}
