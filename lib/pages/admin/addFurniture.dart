
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../service/api.dart';
import '../../widgets/customTextField.dart';

class AddFurniturePage extends StatefulWidget {
  const AddFurniturePage({super.key});

  @override
  State<AddFurniturePage> createState() => _AddFurniturePageState();
}

class _AddFurniturePageState extends State<AddFurniturePage> {
  static const Color burgundy = Color(0xFF5B0F1F);
  static const Color softYellow = Color(0xFFFADFAE);

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final materialController = TextEditingController();
  final finishingController = TextEditingController();
  final widthController = TextEditingController();
  final heightController = TextEditingController();
  final lengthController = TextEditingController();
  final colorController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  List<dynamic> categories = [];
  String? selectedCategoryId;

  Uint8List? imageBytes;
  String? imageName;

  bool isLoadingCategories = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    descriptionController.dispose();
    materialController.dispose();
    finishingController.dispose();
    widthController.dispose();
    heightController.dispose();
    lengthController.dispose();
    colorController.dispose();
    super.dispose();
  }

  Future<void> loadCategories() async {
    try {
      final response = await ApiService.get('/category');
      final data = response['data'];

      if (!mounted) return;

      setState(() {
        if (data is List) {
          categories = data;
        } else if (data is Map && data['categories'] is List) {
          categories = data['categories'];
        }

        isLoadingCategories = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoadingCategories = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat kategori: $error')),
      );
    }
  }

  Future<void> pickImage() async {
    final XFile? image = await imagePicker.pickImage(
      source: ImageSource.gallery,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();

    if (!mounted) return;

    setState(() {
      imageBytes = bytes;
      imageName = image.name;
    });
  }

  Widget buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: burgundy,
          ),
        ),
        const SizedBox(height: 7),
        CustomTextField(
          hintText: hint,
          controller: controller,
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: burgundy,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
            borderRadius: BorderRadius.circular(10),
          ),
          child: isLoadingCategories
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: LinearProgressIndicator(),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedCategoryId,
                    isExpanded: true,
                    hint: const Text(
                      'Select category',
                      style: TextStyle(fontSize: 12),
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category['id'].toString(),
                        child: Text(
                          category['name'] ?? '',
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategoryId = value;
                      });
                    },
                  ),
                ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Furniture Photo',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: burgundy,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: pickImage,
          child: Container(
            width: double.infinity,
            height: 170,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F4F4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: imageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      imageBytes!,
                      fit: BoxFit.contain,
                    ),
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 35,
                        color: burgundy,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tap to upload photo',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Future<void> saveFurniture() async {
    if (nameController.text.trim().isEmpty ||
        selectedCategoryId == null ||
        priceController.text.trim().isEmpty ||
        imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi nama, kategori, harga, dan foto furniture'),
        ),
      );
      return;
    }

    final price = int.tryParse(priceController.text.trim());

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga harus berupa angka lebih dari 0'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final fields = <String, String>{
        'name': nameController.text.trim(),
        'categoryId': selectedCategoryId!,
        'basePrice': price.toString(),
        'description': descriptionController.text.trim(),
        'defaultMaterial': materialController.text.trim(),
        'finishing': finishingController.text.trim(),
        'width': widthController.text.trim(),
        'height': heightController.text.trim(),
        'length': lengthController.text.trim(),
        'color': colorController.text.trim(),
      };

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
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambahkan furniture: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF8),
      appBar: AppBar(
        backgroundColor: burgundy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Add Furniture',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildImagePicker(),

            buildField(
              label: 'Furniture Name',
              hint: 'Enter furniture name',
              controller: nameController,
            ),

            buildCategoryDropdown(),

            buildField(
              label: 'Price',
              hint: 'Enter furniture price',
              controller: priceController,
              keyboardType: TextInputType.number,
            ),

            buildField(
              label: 'Description',
              hint: 'Enter furniture description',
              controller: descriptionController,
            ),

            buildField(
              label: 'Material',
              hint: 'Enter furniture material',
              controller: materialController,
            ),

            buildField(
              label: 'Finishing',
              hint: 'Enter furniture finishing',
              controller: finishingController,
            ),

            const Text(
              'Dimensions',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: burgundy,
              ),
            ),
            const SizedBox(height: 7),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    hintText: 'Width',
                    controller: widthController,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomTextField(
                    hintText: 'Height',
                    controller: heightController,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomTextField(
                    hintText: 'Length',
                    controller: lengthController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            buildField(
              label: 'Color',
              hint: 'Enter furniture color',
              controller: colorController,
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveFurniture,
                style: ElevatedButton.styleFrom(
                  backgroundColor: burgundy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save Furniture',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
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
