import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import '../controllers/home_controller.dart';

void showQuickSizeSheet(BuildContext context, HomeController controller, ProductModel product) {
  final size = 42.obs;
  final quantity = 1.obs;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(product.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                product.formattedPrice,
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('Pilih Ukuran (EU)', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final option in const [39, 40, 41, 42, 43, 44])
                    ChoiceChip(
                      label: Text('$option'),
                      selected: size.value == option,
                      onSelected: (_) => size.value = option,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Jumlah', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: quantity.value > 1 ? () => quantity.value-- : null,
                  ),
                  Text('${quantity.value}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => quantity.value++,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: Text(
                    'Tambah ke Keranjang • '
                    '${ProductModel.formatRupiah(product.price * quantity.value)}',
                  ),
                  onPressed: () {
                    controller.cartController.addItem(
                      product,
                      quantity: quantity.value,
                      size: '${size.value}',
                    );
                    Navigator.of(sheetContext).pop();
                    Get.snackbar(
                      'Ditambahkan',
                      '${product.name} (Size ${size.value}) masuk ke keranjang!',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppColors.success,
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 12,
                      duration: const Duration(seconds: 2),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
