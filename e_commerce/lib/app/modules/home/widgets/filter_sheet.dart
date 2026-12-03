import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import '../controllers/home_controller.dart';

const Map<String, String> _sortOptions = {
  'default': 'Paling Sesuai',
  'price_low': 'Harga: Terendah ke Tertinggi',
  'price_high': 'Harga: Tertinggi ke Terendah',
  'rating': 'Rating Tertinggi',
};

void showFilterSheet(BuildContext context, HomeController controller) {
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
              const Text(
                'Urutkan Produk',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              for (final option in _sortOptions.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option.value),
                  trailing: Icon(
                    controller.sortBy.value == option.key
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: controller.sortBy.value == option.key ? AppColors.primary : Colors.grey,
                  ),
                  onTap: () => controller.setSortBy(option.key),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('Terapkan Filter'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
