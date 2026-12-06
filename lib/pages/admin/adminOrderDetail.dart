
import 'package:flutter/material.dart';

import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../service/api.dart';

class AdminOrderDetail extends StatefulWidget {
  const AdminOrderDetail({super.key});

  @override
  State<AdminOrderDetail> createState() => _AdminOrderDetailState();
}

class _AdminOrderDetailState extends State<AdminOrderDetail> {
  int? orderId;

  Map<String, dynamic>? order;
  Map<String, dynamic>? customer;
  List<dynamic> details = [];
  List<dynamic> payments = [];

  bool isLoading = true;
  bool isSubmitting = false;
  String? errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (orderId == null) {
      final argument = ModalRoute.of(context)?.settings.arguments;

      if (argument is int) {
        orderId = argument;
      } else if (argument is String) {
        orderId = int.tryParse(argument);
      }

      if (orderId != null) {
        loadOrderDetail();
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'ID pesanan tidak ditemukan';
        });
      }
    }
  }

  // Memuat detail pesanan dari API.
  Future<void> loadOrderDetail() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.get('/orders/$orderId');

      final data = response['data'];

      if (!mounted) return;

      setState(() {
        order = Map<String, dynamic>.from(data['orders']);

        customer = data['customer'] == null
            ? null
            : Map<String, dynamic>.from(data['customer']);

        details = data['details'] is List
            ? data['details']
            : [];

        payments = data['payments'] is List
            ? data['payments']
            : [];

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  // Mengubah nilai kosong menjadi teks pengganti.
  String value(dynamic data, {String fallback = '-'}) {
    if (data == null || data.toString().isEmpty) {
      return fallback;
    }

    return data.toString();
  }

  // Mengubah format tanggal.
  String formatDate(dynamic data) {
    if (data == null) return '-';

    try {
      final date = DateTime.parse(data.toString()).toLocal();

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}';
    } catch (_) {
      return '-';
    }
  }

  // Mengubah format harga.
  String formatPrice(dynamic data) {
    if (data == null) return 'Not determined';

    final number = num.tryParse(data.toString());

    if (number == null || number <= 0) {
      return 'Not determined';
    }

    return 'Rp ${number.toStringAsFixed(0)}';
  }

  // Mengubah status pesanan menjadi teks.
  String formatStatus(String? status) {
    switch (status) {
      case 'PENDING_REVIEW':
        return 'Pending Review';
      case 'WAITING_PAYMENT':
        return 'Waiting Payment';
      case 'DP_PAID':
        return 'DP Paid';
      case 'PAID':
        return 'Paid';
      case 'IN_PRODUCTION':
        return 'In Production';
      case 'READY_TO_SHIP':
        return 'Ready to Ship';
      case 'COMPLETED':
        return 'Completed';
      case 'REJECTED':
        return 'Rejected';
      default:
        return value(status);
    }
  }

  // Menentukan warna berdasarkan status pesanan.
  Color statusColor(String? status) {
    switch (status) {
      case 'PENDING_REVIEW':
        return const Color(0xFFFFE7A3);
      case 'IN_PRODUCTION':
        return const Color(0xFFD7EAFE);
      case 'COMPLETED':
        return const Color(0xFFD8F5D5);
      case 'REJECTED':
        return const Color(0xFFFFDADA);
      default:
        return const Color(0xFFECECEC);
    }
  }

  // Menampilkan dialog persetujuan pesanan.
  Future<void> showApproveDialog() async {
    final isCatalog = order?['orderType'] == 'CATALOG';

    final catalogPrice = details.isNotEmpty
        ? details.first['agreedPrice']
        : 0;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => _ApproveOrderDialog(
        isCatalog: isCatalog,
        catalogPrice: catalogPrice,
      ),
    );

    if (!mounted || result == null) return;

    await updateOrder({
      'status': 'WAITING_PAYMENT',
      ...result,
    });
  }

  // Menampilkan dialog penolakan pesanan.
  Future<void> showRejectDialog() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _RejectOrderDialog(),
    );

    if (!mounted || reason == null) return;

    await updateOrder({
      'status': 'REJECTED',
      'adminNotes': reason,
    });
  }

  // Memperbarui status pesanan melalui API.
  Future<void> updateOrder(Map<String, dynamic> body) async {
    if (!mounted) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      await ApiService.putAuth('/orders/$orderId', body);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil diperbarui'),
        ),
      );

      await loadOrderDetail();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // Membuat judul setiap bagian informasi.
  Widget _sectionTitle(String title, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: AppColors.primary, size: 17),
            const SizedBox(width: 7),
          ],
          Text(
            title,
            style: AppTextStyles.subHeading.copyWith(fontSize: 16),
          ),
        ],
      ),
    );
  }

  // Membuat card informasi.
  Widget _infoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: child,
    );
  }

  // Membuat baris informasi.
  Widget _infoRow(String label, dynamic data) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value(data),
              textAlign: TextAlign.right,
              style: AppTextStyles.body.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan informasi customer.
  Widget _buildCustomerInformation() {
    final customerName = customer?['username'];
    final profileImage = customer?['profileImage'];
    final phone = customer?['phone'];
    final address = customer?['address'] ?? order?['shippingAddress'];
    final status = order?['status']?.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Customer Information'),
        _infoCard(
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: const Color(0xFFE8F2F5),
                    backgroundImage:
                        profileImage != null &&
                                profileImage.toString().isNotEmpty
                            ? NetworkImage(profileImage.toString())
                            : null,
                    child: profileImage == null ||
                            profileImage.toString().isEmpty
                        ? const Icon(
                            Icons.person,
                            color: Colors.cyan,
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          value(customerName, fallback: 'Customer'),
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '#RPN-${order?['id']}  •  ${formatDate(order?['createdAt'])}',
                          style: AppTextStyles.hint.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor(status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      formatStatus(status),
                      style: const TextStyle(fontSize: 9),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    value(order?['deliveryMethod']),
                    style: AppTextStyles.body.copyWith(fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  const Icon(
                    Icons.phone_outlined,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      value(phone),
                      style: AppTextStyles.body.copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
              if (order?['deliveryMethod'] == 'DELIVERY') ...[
                const SizedBox(height: 9),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Delivery Address',
                            style: AppTextStyles.body.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            value(address),
                            style: AppTextStyles.hint.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // Menampilkan detail furniture.
  Widget _buildFurnitureCard(Map<String, dynamic> detail) {
    final imageUrl =
        detail['productImageUrl'] ?? detail['referenceImageUrl'];

    return _infoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: imageUrl != null && imageUrl.toString().isNotEmpty
                    ? Image.network(
                        imageUrl.toString(),
                        width: 88,
                        height: 88,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value(detail['categoryName']),
                      style: AppTextStyles.hint.copyWith(fontSize: 10),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value(detail['furnitureName']),
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${value(detail['orderType'])} Order',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          _infoRow('Quantity', detail['quantity']),
          _infoRow('Width', _withUnit(detail['width'], 'cm')),
          _infoRow('Height', _withUnit(detail['height'], 'cm')),
          _infoRow('Length', _withUnit(detail['length'], 'cm')),
          _infoRow('Material', detail['material']),
          _infoRow('Finishing', detail['finishing']),
          _infoRow('Color', detail['color']),
          if (detail['agreedPrice'] != null &&
              detail['agreedPrice'].toString() != '0')
            _infoRow('Agreed Price', formatPrice(detail['agreedPrice'])),
          if (detail['notes'] != null &&
              detail['notes'].toString().isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1),
            ),
            Text(
              'Additional Notes',
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              detail['notes'].toString(),
              style: AppTextStyles.body.copyWith(fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  // Menambahkan satuan pada ukuran furniture.
  String _withUnit(dynamic data, String unit) {
    if (data == null || data.toString().isEmpty) return '-';
    return '$data $unit';
  }

  // Menampilkan gambar pengganti.
  Widget _imagePlaceholder() {
    return Container(
      width: 88,
      height: 88,
      color: const Color(0xFFF2F2F2),
      child: const Icon(
        Icons.chair_outlined,
        size: 35,
        color: Colors.grey,
      ),
    );
  }

  // Menampilkan informasi pembayaran.
  Widget _buildPaymentInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Payment Method',
          icon: Icons.credit_card,
        ),
        _infoCard(
          child: Column(
            children: [
              _infoRow(
                'Total Price',
                formatPrice(order?['totalPrice']),
              ),
              if (payments.isEmpty) ...[
                _infoRow('Payment Type', 'Not available'),
                _infoRow('Payment Status', 'Not available'),
              ] else
                ...payments.map((item) {
                  final payment = Map<String, dynamic>.from(item);

                  return Column(
                    children: [
                      _infoRow('Payment Type', payment['paymentType']),
                      _infoRow('Amount', formatPrice(payment['amount'])),
                      _infoRow('Payment Status', payment['status']),
                    ],
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  // Menampilkan seluruh isi detail pesanan.
  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCustomerInformation(),
          const SizedBox(height: 18),
          _sectionTitle('Furniture Details'),
          if (details.isEmpty)
            _infoCard(
              child: const Text('Detail furniture tidak tersedia'),
            )
          else
            ...details.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildFurnitureCard(
                  Map<String, dynamic>.from(item),
                ),
              ),
            ),
          const SizedBox(height: 6),
          _buildPaymentInformation(),
        ],
      ),
    );
  }

  // Menampilkan tombol approve dan reject.
  Widget _buildBottomActions() {
    if (order?['status'] != 'PENDING_REVIEW') {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 43,
              child: OutlinedButton(
                onPressed: isSubmitting ? null : showRejectDialog,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  '✕  Reject Order',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 9),
            SizedBox(
              width: double.infinity,
              height: 43,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : showApproveDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  '✓  Approved Order',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            if (isSubmitting) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Icon(
              Icons.arrow_back,
              size: 17,
              color: AppColors.black,
            ),
          ),
        ),
        title: Text(
          'Review Order',
          style: AppTextStyles.subHeading.copyWith(
            fontSize: 17,
            color: AppColors.black,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: loadOrderDetail,
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                )
              : order == null
                  ? const Center(child: Text('Pesanan tidak ditemukan'))
                  : _buildContent(),
      bottomNavigationBar:
          order == null ? null : _buildBottomActions(),
    );
  }
}

// Dialog untuk menyetujui pesanan.
class _ApproveOrderDialog extends StatefulWidget {
  final bool isCatalog;
  final dynamic catalogPrice;

  const _ApproveOrderDialog({
    required this.isCatalog,
    required this.catalogPrice,
  });

  @override
  State<_ApproveOrderDialog> createState() => _ApproveOrderDialogState();
}

class _ApproveOrderDialogState extends State<_ApproveOrderDialog> {
  final priceController = TextEditingController();
  final daysController = TextEditingController();
  final notesController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    priceController.dispose();
    daysController.dispose();
    notesController.dispose();
    super.dispose();
  }

  // Membuat field input dialog.
  Widget dialogField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.body),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  // Menampilkan harga Catalog yang sudah ditentukan.
  Widget catalogPriceInfo() {
    final price = num.tryParse(widget.catalogPrice.toString()) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Catalog Price', style: AppTextStyles.body),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F3F1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            'Rp ${price.toStringAsFixed(0)}',
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      title: Text('Approve Order', style: AppTextStyles.subHeading),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isCatalog) ...[
                catalogPriceInfo(),
              ] else ...[
                dialogField(
                  controller: priceController,
                  label: 'Agreed Price',
                  hint: 'Enter agreed price',
                  keyboardType: TextInputType.number,
                  validator: (text) {
                    final price = int.tryParse(text ?? '');

                    if (price == null || price <= 0) {
                      return 'Masukkan harga yang valid';
                    }

                    return null;
                  },
                ),
              ],
              const SizedBox(height: 14),
              dialogField(
                controller: daysController,
                label: 'Estimated Days',
                hint: 'Enter estimated days',
                keyboardType: TextInputType.number,
                validator: (text) {
                  final days = int.tryParse(text ?? '');

                  if (days == null || days <= 0) {
                    return 'Masukkan estimasi hari';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 14),
              dialogField(
                controller: notesController,
                label: 'Admin Notes (Optional)',
                hint: 'Enter notes',
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
          ),
          onPressed: () {
            if (!formKey.currentState!.validate()) return;

            final result = <String, dynamic>{
              'estimatedDays': int.parse(daysController.text),
              'adminNotes': notesController.text.trim(),
            };

            if (!widget.isCatalog) {
              result['agreedPrice'] = int.parse(priceController.text);
            }

            Navigator.pop(context, result);
          },
          child: const Text('Approve'),
        ),
      ],
    );
  }
}

// Dialog untuk menolak pesanan.
class _RejectOrderDialog extends StatefulWidget {
  const _RejectOrderDialog();

  @override
  State<_RejectOrderDialog> createState() => _RejectOrderDialogState();
}

class _RejectOrderDialogState extends State<_RejectOrderDialog> {
  final notesController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      title: Text('Reject Order', style: AppTextStyles.subHeading),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Rejection Reason', style: AppTextStyles.body),
              const SizedBox(height: 6),
              TextFormField(
                controller: notesController,
                maxLines: 3,
                validator: (text) {
                  if (text == null || text.trim().isEmpty) {
                    return 'Alasan penolakan wajib diisi';
                  }

                  return null;
                },
                decoration: InputDecoration(
                  hintText: 'Enter rejection reason',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: AppColors.white,
          ),
          onPressed: () {
            if (!formKey.currentState!.validate()) return;

            Navigator.pop(context, notesController.text.trim());
          },
          child: const Text('Reject'),
        ),
      ],
    );
  }
}
