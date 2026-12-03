import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/services/auth_service.dart';
import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/models/order_model.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

class CourierOption {
  final String name;
  final String estimatedTime;
  final int cost;

  const CourierOption({required this.name, required this.estimatedTime, required this.cost});
}

class CheckoutController extends GetxController {
  static const List<String> validCoupons = ['SMKBISA', 'KICKS10'];
  static const int couponValue = 25000;

  static const List<String> paymentMethods = ['COD (Bayar di Tempat)', 'Transfer Bank'];

  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController addressController;
  late final TextEditingController couponController;

  final selectedCourierIndex = 0.obs;
  final selectedPaymentMethod = 0.obs;
  final isLoading = false.obs;
  final discountAmount = 0.obs;
  final appliedCouponCode = ''.obs;

  final List<CourierOption> courierOptions = const [
    CourierOption(name: 'JNE Reguler', estimatedTime: '2-3 hari kerja', cost: 25000),
    CourierOption(name: 'SiCepat BEST', estimatedTime: '1-2 hari kerja', cost: 22000),
    CourierOption(name: 'GoSend Instant', estimatedTime: 'Tiba hari ini (3-4 jam)', cost: 35000),
  ];

  CartController get cart => Get.find<CartController>();

  int get itemCount => cart.selectedItemCount;
  int get subtotal => cart.subtotal;
  int get tax => cart.tax;
  int get courierFee =>
      cart.selectedItems.isEmpty ? 0 : courierOptions[selectedCourierIndex.value].cost;
  int get promoDiscount => cart.selectedItems.isEmpty ? 0 : discountAmount.value;
  int get grandTotal {
    final total = subtotal + tax + courierFee - promoDiscount;
    return total < 0 ? 0 : total;
  }

  String format(int value) => ProductModel.formatRupiah(value);

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    phoneController = TextEditingController();
    addressController = TextEditingController();
    couponController = TextEditingController();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    couponController.dispose();
    super.onClose();
  }

  void selectCourier(int index) => selectedCourierIndex.value = index;

  void selectPayment(int index) => selectedPaymentMethod.value = index;

  void applyCoupon(String couponCode) {
    final code = couponCode.trim().toUpperCase();
    if (validCoupons.contains(code)) {
      discountAmount.value = couponValue;
      appliedCouponCode.value = code;
      Get.snackbar(
        'Kupon Berhasil Dipasang!',
        'Hemat ${format(couponValue)} untuk pesanan sneakers impianmu.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } else {
      discountAmount.value = 0;
      appliedCouponCode.value = '';
      Get.snackbar(
        'Kupon Tidak Valid',
        'Kode kupon promo tidak ditemukan atau telah kedaluwarsa.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  String? validateName(String? value) {
    if (value == null || value.trim().length < 3) {
      return 'Nama penerima minimal 3 karakter';
    }
    return null;
  }

  String? validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Nomor WhatsApp wajib diisi';
    if (!RegExp(r'^(\+62|62|0)8[0-9]{7,12}$').hasMatch(phone)) {
      return 'Nomor tidak valid (contoh: 081234567890)';
    }
    return null;
  }

  String? validateAddress(String? value) {
    if (value == null || value.trim().length < 10) {
      return 'Alamat lengkap minimal 10 karakter';
    }
    return null;
  }

  Future<void> placeOrder() async {
    final form = formKey.currentState;
    if (form != null && !form.validate()) return;
    if (cart.selectedItems.isEmpty) {
      Get.snackbar(
        'Belum Ada Item Dipilih',
        'Pilih sepatu di keranjang sebelum memesan.',
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    isLoading.value = true;
    try {
      final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch}';
      final order = OrderModel(
        id: orderId,
        userId: AuthService.to.currentUserId.value,
        userEmail: AuthService.to.currentUserEmail.value,
        recipientName: nameController.text.trim(),
        recipientPhone: phoneController.text.trim(),
        shippingAddress: addressController.text.trim(),
        courier: courierOptions[selectedCourierIndex.value].name,
        paymentMethod: paymentMethods[selectedPaymentMethod.value],
        items: cart.selectedItems
            .map(
              (item) => OrderItemModel(
                productId: item.product.id,
                name: item.product.name,
                imageUrl: item.product.imageUrl,
                size: item.selectedSize,
                quantity: item.quantity,
                price: item.product.price,
                totalPrice: item.subtotal,
              ),
            )
            .toList(),
        subtotal: subtotal,
        tax: tax,
        courierFee: courierFee,
        discount: promoDiscount,
        grandTotal: grandTotal,
        createdAt: DateTime.now(),
      );

      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .set(order.toMap())
          .timeout(const Duration(seconds: 15));

      await cart.removeSelectedItemsAsync();

      Get.offNamed(Routes.ORDERS);
      Get.snackbar(
        'Pesanan Berhasil Disimpan',
        'Terima kasih! Pesananmu sudah tercatat di cloud.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } catch (_) {
      Get.snackbar(
        'Gagal Membuat Pesanan',
        'Pesanan belum tersimpan. Periksa koneksi internet lalu coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
