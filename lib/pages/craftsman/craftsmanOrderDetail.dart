
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../service/api.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';

class CraftsmanOrderDetail extends StatefulWidget {
  final int orderId;

  const CraftsmanOrderDetail({
    super.key,
    required this.orderId,
  });

  @override
  State<CraftsmanOrderDetail> createState() =>
      _CraftsmanOrderDetailState();
}

class _CraftsmanOrderDetailState extends State<CraftsmanOrderDetail> {
  Map<String, dynamic>? order;
  Map<String, dynamic>? customer;
  List<dynamic> details = [];
  List<dynamic> progress = [];

  final TextEditingController notesController = TextEditingController();
  final ImagePicker imagePicker = ImagePicker();

  XFile? selectedImage;

  bool isLoading = true;
  bool isUpdating = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchOrderDetail();
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  // Mengambil detail pesanan dan riwayat progress.
  Future<void> fetchOrderDetail() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final detailResponse =
          await ApiService.getOrderDetail(widget.orderId);

      final progressResponse =
          await ApiService.getOrderProgress(widget.orderId);

      if (!mounted) return;

      final data = detailResponse['data'] ?? {};

      setState(() {
        order = data['orders'] is Map
            ? Map<String, dynamic>.from(data['orders'])
            : null;

        customer = data['customer'] is Map
            ? Map<String, dynamic>.from(data['customer'])
            : null;

        details = data['details'] is List
            ? data['details']
            : [];

        progress = progressResponse['data'] is List
            ? progressResponse['data']
            : [];

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  String get currentStatus {
    return (order?['status'] ?? '').toString().toUpperCase();
  }

  // Menentukan status progress berikutnya.
  String? get nextProgressStatus {
    if (currentStatus == 'DP_PAID' || currentStatus == 'PAID') {
      return 'IN_PRODUCTION';
    }

    if (currentStatus == 'IN_PRODUCTION') {
      return 'READY_TO_SHIP';
    }

    return null;
  }

  // Membuka kamera belakang untuk mengambil foto furniture.
  Future<void> pickImage() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 80,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.isEmpty) {
        throw Exception('Captured image is empty.');
      }

      setState(() {
        selectedImage = image;
      });
    } catch (e, stackTrace) {
      debugPrint('Camera Error: $e');
      debugPrint('Stack Trace: $stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to capture photo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Mengirim progress pesanan ke backend.
  Future<void> submitProgress() async {
    final status = nextProgressStatus;

    if (status == null) return;

    final notes = notesController.text.trim();

    if (status == 'IN_PRODUCTION' && notes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter progress notes.'),
        ),
      );
      return;
    }

    if (status == 'READY_TO_SHIP' && selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please take the finished furniture photo.'),
        ),
      );
      return;
    }

    setState(() {
      isUpdating = true;
    });

    try {
      await ApiService.updateOrderProgress(
        widget.orderId,
        status,
        notes,
        image: selectedImage,
      );

      if (!mounted) return;

      notesController.clear();

      setState(() {
        selectedImage = null;
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'IN_PRODUCTION'
                ? 'Production progress updated successfully.'
                : 'Order marked as ready to ship.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      await fetchOrderDetail();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Section title menggunakan Playfair Display warna hitam.
  TextStyle get sectionTitleStyle => AppTextStyles.subHeading.copyWith(
        color: AppColors.black,
        fontSize: 17,
      );

  // Informasi utama menggunakan DM Sans warna hitam.
  TextStyle get mainTextStyle => AppTextStyles.body.copyWith(
        color: AppColors.black,
      );

  // Label dan informasi pendukung menggunakan DM Sans abu-abu.
  TextStyle get secondaryTextStyle => AppTextStyles.body.copyWith(
        color: Colors.grey.shade600,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.black,
            size: 19,
          ),
        ),
        title: Text(
          'Order Detail',
          style: AppTextStyles.body.copyWith(
            color: AppColors.black,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
          : errorMessage != null
              ? _buildError()
              : order == null
                  ? _buildError(
                      message: 'Order detail not found.',
                    )
                  : RefreshIndicator(
                      onRefresh: fetchOrderDetail,
                      color: AppColors.primary,
                      child: _buildContent(),
                    ),
    );
  }

  Widget _buildContent() {
    final detail = details.isNotEmpty && details.first is Map
        ? Map<String, dynamic>.from(details.first)
        : <String, dynamic>{};

    final imageUrl = _getImageUrl(detail);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: [
        _buildOrderHeader(),
        const SizedBox(height: 20),
        _buildFurnitureCard(detail, imageUrl),
        const SizedBox(height: 22),
        _buildProgressSection(),
        if (nextProgressStatus != null) ...[
          const SizedBox(height: 22),
          _buildUpdateProgressForm(),
        ],
        const SizedBox(height: 22),
        _buildOrderInformation(detail),
      ],
    );
  }

  Widget _buildOrderHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'ORDER #${order!['id'] ?? widget.orderId}',
          style: AppTextStyles.body.copyWith(
            color: AppColors.black,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF2DF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            currentStatus.replaceAll('_', ' '),
            style: AppTextStyles.body.copyWith(
              color: const Color(0xFFAD702A),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFurnitureCard(
    Map<String, dynamic> detail,
    String? imageUrl,
  ) {
    final furnitureName =
        detail['furnitureName'] ??
        order!['furnitureName'] ??
        'Furniture';

    final quantity =
        detail['quantity'] ?? order!['quantity'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Furniture Details',
            style: sectionTitleStyle,
          ),
          const SizedBox(height: 15),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Container(
                  width: 100,
                  height: 105,
                  color: AppColors.accent,
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.expand();
                          },
                        )
                      : const SizedBox.expand(),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            furnitureName,
                            style: mainTextStyle.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'x$quantity',
                          style: mainTextStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      detail['categoryName'] ??
                          order!['categoryName'] ??
                          '-',
                      style: secondaryTextStyle.copyWith(
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSmallInfo(
                      Icons.person_outline,
                      customer?['username'] ??
                          order!['customerName'] ??
                          '-',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Progress',
            style: sectionTitleStyle,
          ),
          const SizedBox(height: 18),
          if (progress.isEmpty)
            Text(
              'No progress history available.',
              style: secondaryTextStyle.copyWith(
                fontSize: 12,
              ),
            )
          else
            ...List.generate(
              progress.length,
              (index) => _buildProgressItem(
                progress[index],
                index == progress.length - 1,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressItem(dynamic item, bool isLast) {
    final status = item['status'] ?? '-';
    final description = item['description'] ?? '';
    final createdAt = _formatDate(item['createdAt']);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 13,
                height: 13,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.accent,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.toString().replaceAll('_', ' '),
                    style: AppTextStyles.subHeading.copyWith(
                      color: AppColors.black,
                      fontSize: 13,
                    ),
                  ),
                  if (description.toString().isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: mainTextStyle.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 5),
                  Text(
                    createdAt,
                    style: secondaryTextStyle.copyWith(
                      fontSize: 10,
                    ),
                  ),
                  if (item['imageUrl'] != null &&
                      item['imageUrl'].toString().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        item['imageUrl'],
                        width: 125,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateProgressForm() {
    final status = nextProgressStatus!;
    final isReadyToShip = status == 'READY_TO_SHIP';

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Update Progress',
            style: sectionTitleStyle,
          ),
          const SizedBox(height: 6),
          Text(
            isReadyToShip
                ? 'Take a photo of the finished furniture.'
                : 'Add notes about the furniture production progress.',
            style: secondaryTextStyle.copyWith(
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Progress Status',
            style: mainTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.circle,
                  color: AppColors.primary,
                  size: 9,
                ),
                const SizedBox(width: 9),
                Text(
                  status.replaceAll('_', ' '),
                  style: mainTextStyle.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          Text(
            isReadyToShip ? 'Completion Notes' : 'Progress Notes',
            style: mainTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: notesController,
            maxLines: 4,
            minLines: 3,
            style: mainTextStyle.copyWith(
              fontSize: 13,
            ),
            decoration: InputDecoration(
              hintText: isReadyToShip
                  ? 'Enter completion notes (optional)...'
                  : 'Describe the current production progress...',
              hintStyle: AppTextStyles.hint.copyWith(
                fontSize: 12,
              ),
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.brown.withValues(alpha: 0.12),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.brown.withValues(alpha: 0.12),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          if (isReadyToShip) ...[
            const SizedBox(height: 17),
            Text(
              'Finished Furniture Photo',
              style: mainTextStyle.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: isUpdating ? null : pickImage,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.brown.withValues(alpha: 0.15),
                  ),
                ),
                child: selectedImage == null
                    ? Column(
                        children: [
                          const Icon(
                            Icons.camera_alt_outlined,
                            color: AppColors.primary,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Take Furniture Photo',
                            style: mainTextStyle.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Open camera to capture finished furniture',
                            style: secondaryTextStyle.copyWith(
                              fontSize: 10,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: FutureBuilder<Uint8List>(
                              future: selectedImage!.readAsBytes(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  return Image.memory(
                                    snapshot.data!,
                                    width: double.infinity,
                                    height: 180,
                                    fit: BoxFit.cover,
                                  );
                                }

                                return const SizedBox(
                                  height: 180,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.camera_alt_outlined,
                                color: AppColors.primary,
                                size: 17,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  selectedImage!.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: mainTextStyle.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: isUpdating
                                    ? null
                                    : () {
                                        setState(() {
                                          selectedImage = null;
                                        });
                                      },
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isUpdating ? null : submitProgress,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isUpdating
                  ? const SizedBox(
                      width: 21,
                      height: 21,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Update Progress',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInformation(Map<String, dynamic> detail) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Information',
            style: sectionTitleStyle,
          ),
          const SizedBox(height: 15),
          _buildInformationRow(
            'Order ID',
            '#${order!['id'] ?? widget.orderId}',
          ),
          _buildInformationRow(
            'Order Type',
            order!['orderType'] ?? '-',
          ),
          _buildInformationRow(
            'Quantity',
            '${detail['quantity'] ?? order!['quantity'] ?? 0}',
          ),
          _buildInformationRow(
            'Delivery Method',
            order!['deliveryMethod'] ?? '-',
          ),
          _buildInformationRow(
            'Order Date',
            _formatDate(order!['createdAt']),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: secondaryTextStyle.copyWith(
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: mainTextStyle.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallInfo(IconData icon, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 15,
          color: AppColors.primary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mainTextStyle.copyWith(
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildError({String? message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 45,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              message ?? errorMessage ?? 'Failed to load order detail.',
              textAlign: TextAlign.center,
              style: mainTextStyle,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: fetchOrderDetail,
              child: Text(
                'Try Again',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: Colors.brown.withValues(alpha: 0.08),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.035),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // Mengambil URL gambar furniture.
  String? _getImageUrl(Map<String, dynamic> detail) {
    final productImage = detail['productImageUrl'];
    final referenceImage = detail['referenceImageUrl'];

    if (productImage is String && productImage.isNotEmpty) {
      return productImage;
    }

    if (referenceImage is String && referenceImage.isNotEmpty) {
      return referenceImage;
    }

    return null;
  }

  // Mengubah tanggal menjadi format hari/bulan/tahun.
  String _formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return '-';

    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year}';
  }
}
